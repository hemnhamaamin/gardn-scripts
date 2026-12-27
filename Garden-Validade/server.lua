-- Garden-Validade server: category-based item shelf life.
-- Expiry is stored in item.info under a Garden namespace.  The inventory owns
-- the item; this resource only adds metadata and removes expired stacks.
local EXPIRY = 'garden_expiry'
local CATEGORY = 'garden_expiry_category'
local scanning = false
local scanQueued = false

local function number(value, fallback)
    value = tonumber(value)
    return value == nil and fallback or value
end

local function matches(text, pattern)
    if type(text) ~= 'string' or type(pattern) ~= 'string' then return false end
    local ok, result = pcall(function() return text:find(pattern) end)
    return ok and result ~= nil
end

local function protectedItem(name)
    for _, pattern in ipairs(Config.Protect or {}) do
        if matches(name, pattern) then return true end
    end
    return false
end

-- Config words are prefixes by default.  Words of at most three characters,
-- and words ending in $, must end at a word boundary; this prevents "can"
-- from matching "candy" and "gin" from matching "ginseng".
local function wordMatch(text, word)
    if type(text) ~= 'string' or type(word) ~= 'string' then return false end
    local exact = word:sub(-1) == '$'
    if exact then word = word:sub(1, -2) end
    word = word:lower()
    if word == '' then return false end
    local normalized = ' ' .. text:lower():gsub('[_%-%.]', ' ') .. ' '
    local start = 1
    while true do
        local first, last = normalized:find(word, start, true)
        if not first then return false end
        local before = normalized:sub(first - 1, first - 1)
        local after = normalized:sub(last + 1, last + 1)
        local boundaryBefore = before == '' or not before:match('[%w_]')
        local boundaryAfter = after == '' or not after:match('[%w_]')
        if boundaryBefore and (not exact and #word > 3 or boundaryAfter) then return true end
        start = first + 1
    end
end

local function categoryFor(item)
    if type(item) ~= 'table' then return false end
    local name = tostring(item.name or ''):lower()
    if name == '' then return false end
    local override = (Config.Override or {})[name]
    if override ~= nil then return override end
    if protectedItem(name) then return false end

    local label = tostring(item.label or ''):lower()
    local image = tostring(item.image or ''):lower()
    local searchable = name .. ' ' .. label .. ' ' .. image
    for _, rule in ipairs(Config.Rules or {}) do
        if type(rule) == 'table' and matches(name, rule[1]) then return rule[2] end
    end
    for category, words in pairs(Config.Words or {}) do
        for _, word in ipairs(words) do
            if wordMatch(searchable, word) then return category end
        end
    end
    for _, word in ipairs(Config.FallbackFood or {}) do
        if wordMatch(searchable, word) then return 'comida' end
    end
    return 'outros'
end

local function hoursFor(category)
    if category == false or category == nil then return false end
    if type(category) == 'number' then
        return math.max(0, math.min(number(Config.MaxHours, 168), category))
    end
    if type(category) ~= 'string' then return false end
    local hours = (Config.Hours or {})[category]
    if hours == false or hours == nil then return false end
    hours = tonumber(hours)
    if hours == nil then return false end -- unknown category: never delete data
    return math.max(0, math.min(number(Config.MaxHours, 168), hours))
end

local function itemInfo(item)
    if type(item.info) == 'table' then return GardenSrv.copy(item.info) end
    if type(item.info) == 'string' and item.info ~= '' then
        local ok, decoded = pcall(json.decode, item.info)
        if ok and type(decoded) == 'table' then return decoded end
    end
    return {}
end

local function setInfo(src, item, info, offline)
    if offline then
        if GetResourceState('Garden-UI') ~= 'started' then return false end
        local ok, result = pcall(function()
            return exports['Garden-UI']:SetItemInfo(tostring(src), item.slot, info)
        end)
        return ok and result ~= false
    end
    if GardenInv and GardenInv.SetItemData then
        local ok, result = pcall(function()
            return GardenInv:SetItemData(src, item.name, 'info', info, item.slot)
        end)
        if ok then return result ~= false end
    end
    if GetResourceState('Garden-UI') ~= 'started' then return false end
    local id = GardenSrv.citizenId(src)
    local ok, result = pcall(function() return exports['Garden-UI']:SetItemInfo(id, item.slot, info) end)
    return ok and result ~= false
end

local function removeItem(src, item, offline)
    local amount = math.max(1, math.floor(number(item.amount or item.count, 1)))
    if offline then
        if GetResourceState('Garden-UI') ~= 'started' then return false end
        local ok, result = pcall(function()
            return exports['Garden-UI']:RemoveItem(tostring(src), item.name, amount, item.slot)
        end)
        return ok and result ~= false
    end
    if GardenInv and GardenInv.RemoveItem then
        local ok, result = pcall(function()
            return GardenInv:RemoveItem(src, item.name, amount, item.slot)
        end)
        if ok then return result ~= false end
    end
    return GardenSrv.removeItem(src, item.name, amount, item.slot)
end

local function processItem(src, item, now, stats, offline)
    if type(item) ~= 'table' or not item.name then return end
    stats.seen = stats.seen + 1
    local category = categoryFor(item)
    local hours = hoursFor(category)
    local info = itemInfo(item)

    if hours == false then
        if info[EXPIRY] ~= nil or info[CATEGORY] ~= nil then
            info[EXPIRY] = nil
            info[CATEGORY] = nil
            if setInfo(src, item, info, offline) then stats.adjusted = stats.adjusted + 1 end
        end
        return
    end

    local expires = number(info[EXPIRY], nil)
    if not expires then
        expires = now + hours * 3600
        info[EXPIRY] = expires
        info[CATEGORY] = tostring(category)
        if setInfo(src, item, info, offline) then stats.adjusted = stats.adjusted + 1 end
    elseif expires > now + number(Config.MaxHours, 168) * 3600 then
        expires = now + number(Config.MaxHours, 168) * 3600
        info[EXPIRY] = expires
        info[CATEGORY] = tostring(category)
        if setInfo(src, item, info, offline) then stats.adjusted = stats.adjusted + 1 end
    end

    if expires <= now then
        if removeItem(src, item, offline) then stats.expired = stats.expired + 1 end
    end
end

local function processInventory(src, items, now, stats, offline)
    for _, item in pairs(items or {}) do processItem(src, item, now, stats, offline) end
end

local function processOnline(now, stats)
    for _, player in ipairs(GetPlayers()) do
        local src = tonumber(player)
        if src then processInventory(src, GardenSrv.items(src), now, stats, false) end
    end
end

local function processOffline(now, stats)
    -- RSG's inventory owns offline decay.  The Garden-UI store is the
    -- standalone offline inventory, so only scan it in standalone mode.
    if GardenFW == 'rsg' or GardenFW == 'vorp' or GetResourceState('Garden-UI') ~= 'started' then return end
    local ok, ids = pcall(function() return exports['Garden-UI']:PlayerIds() end)
    if not ok or type(ids) ~= 'table' then return end
    for _, id in ipairs(ids) do
        local recordOk, record = pcall(function() return exports['Garden-UI']:PlayerRecord(id) end)
        if recordOk and type(record) == 'table' then
            processInventory(id, record.items, now, stats, true)
        end
    end
end

local function scan(includeOffline)
    if scanning then
        scanQueued = true
        return false
    end
    scanning = true
    scanQueued = false
    local stats = { seen = 0, adjusted = 0, expired = 0 }
    local now = os.time()
    local ok, err = pcall(function()
        processOnline(now, stats)
        if includeOffline then processOffline(now, stats) end
    end)
    scanning = false
    if not ok then
        GardenSrv.log('expiry scan failed: ' .. tostring(err))
        return false
    end

    local report = ('items=%d adjusted=%d expired=%d time=%s'):format(
        stats.seen, stats.adjusted, stats.expired, os.date('!%Y-%m-%dT%H:%M:%SZ')
    )
    local saved = pcall(function()
        return SaveResourceFile(GetCurrentResourceName(), 'relatorio.txt', report .. '\n', -1)
    end)
    if not saved then GardenSrv.log(report) end
    return true
end

local function queueScan()
    if scanQueued then return end
    scanQueued = true
    SetTimeout(1000, function()
        scanQueued = false
        scan(false)
    end)
end

GardenSrv.callback('garden-validade:check', function(src)
    if not GardenSrv.isAdmin(src, 'admin') then return false end
    return scan(true)
end)

-- VORP emits the item-use event with an explicit payload rather than using
-- the global source. Process that stack immediately so expiry metadata is
-- present before the next inventory read; periodic scans remain the fallback.
AddEventHandler('vorp_inventory:Server:OnItemUse', function(data)
    if type(data) ~= 'table' then return end
    local src = tonumber(data.source)
    local raw = data.item
    if not src or type(raw) ~= 'table' then return end
    local item = {
        name = raw.name or raw.item,
        label = raw.label,
        image = raw.image,
        amount = raw.count or raw.amount,
        count = raw.count or raw.amount,
        slot = raw.id or raw.mainid,
        id = raw.id,
        info = type(raw.metadata) == 'table' and raw.metadata or raw.info,
    }
    local stats = { seen = 0, adjusted = 0, expired = 0 }
    processItem(src, item, os.time(), stats, false)
end)

-- Legacy event names are retained for older inventory builds. Current RSG/VORP
-- sources use the periodic scan and/or the VORP item-use event above.
for _, event in ipairs({
    'rsg-inventory:server:AddItem',
    'rsg-inventory:server:RemoveItem',
    'rsg-inventory:server:SetItemData',
    'rsg-inventory:server:UpdateItem',
    'vorp_inventory:itemAdded',
    'vorp_inventory:itemRemoved',
    'vorp_inventory:Server:OnItemCreated',
    'vorp_inventory:Server:OnItemRemoved',
}) do
    GardenSrv.event(event, queueScan)
end

CreateThread(function()
    Wait(5000)
    while true do
        scan(false)
        Wait(60000)
        scan(true)
        Wait(300000)
    end
end)

exports('CheckPlayer', function(src)
    src = tonumber(src)
    if not src then return false end
    local stats = { seen = 0, adjusted = 0, expired = 0 }
    processInventory(src, GardenSrv.items(src), os.time(), stats, false)
    return stats
end)
exports('CheckAll', function() return scan(true) end)
exports('Category', function(item) return categoryFor(item) end)
exports('ExpiryHours', function(category) return hoursFor(category) end)
