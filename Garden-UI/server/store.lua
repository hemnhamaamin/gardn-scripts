-- Persistent standalone storage used by Garden-UI/bridge/core.lua.
-- RSG and VORP bypass this store; standalone mode uses these KVP records.
GardenStore = GardenStore or {}
local STORE = 'gardenui:store:'
local INDEX = STORE .. 'index'
local ITEMS = STORE .. 'items'
local USABLE = STORE .. 'usable'

local function decode(raw, fallback)
    if not raw or raw == '' then return fallback end
    local ok, value = pcall(json.decode, raw)
    return ok and type(value) == 'table' and value or fallback
end

local function read(key, fallback) return decode(GetResourceKvpString(key), fallback) end
local function write(key, value)
    local ok, encoded = pcall(json.encode, value)
    if not ok or type(encoded) ~= 'string' then return false end
    return pcall(SetResourceKvp, key, encoded)
end
local function clone(value)
    if type(value) ~= 'table' then return value end
    local out = {}
    for k, v in pairs(value) do out[k] = clone(v) end
    return out
end
local function sameValue(a, b, seen)
    if type(a) ~= type(b) then return false end
    if type(a) ~= 'table' then return a == b end
    if seen[a] and seen[a] == b then return true end
    seen[a] = b
    for k, v in pairs(a) do
        if not sameValue(v, b[k], seen) then return false end
    end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end
local function sameInfo(a, b)
    return sameValue(type(a) == 'table' and a or {}, type(b) == 'table' and b or {}, {})
end

local function blank(id)
    local starting = tonumber(Config and Config.StandaloneStartMoney) or 50
    return {
        id = id,
        money = { cash = starting, bank = 0, gold = 0, bloodmoney = 0 },
        metadata = {},
        items = {},
    }
end

local function keyFor(id) return STORE .. tostring(id) end
local function isStash(id) return tostring(id or ''):sub(1, 6) == 'stash:' end

local function normalizeItem(item, slot)
    if type(item) ~= 'table' or not item.name then return nil end
    local amount = math.max(0, math.floor(tonumber(item.amount or item.count) or 1))
    if amount == 0 then return nil end
    item.name = tostring(item.name)
    item.label = item.label or item.name
    item.amount = amount
    item.count = amount
    item.slot = tonumber(item.slot or slot) or tonumber(slot) or 1
    item.info = type(item.info) == 'table' and item.info or {}
    item.weight = tonumber(item.weight) or 0
    item.type = item.type or 'item'
    item.image = item.image or (item.name .. '.png')
    return item
end

local function normalize(record, id)
    if type(record) ~= 'table' then record = blank(id) end
    record.id = id
    record.money = type(record.money) == 'table' and record.money or {}
    for _, kind in ipairs({ 'cash', 'bank', 'gold', 'bloodmoney' }) do
        record.money[kind] = math.max(0, tonumber(record.money[kind]) or (kind == 'cash' and ((Config and Config.StandaloneStartMoney) or 50) or 0))
    end
    record.metadata = type(record.metadata) == 'table' and record.metadata or {}
    local oldItems = type(record.items) == 'table' and record.items or {}
    record.items = {}
    local used = {}
    local entries = {}
    for k, value in pairs(oldItems) do entries[#entries + 1] = { key = k, value = value } end
    table.sort(entries, function(a, b)
        local ai = tonumber(a.value and a.value.slot or a.key) or 0
        local bi = tonumber(b.value and b.value.slot or b.key) or 0
        return ai < bi
    end)
    for _, entry in ipairs(entries) do
        local item = normalizeItem(entry.value, entry.key)
        if item then
            local slot = item.slot
            while used[slot] do slot = slot + 1 end
            item.slot = slot
            used[slot] = true
            record.items[slot] = item
        end
    end
    return record
end

local function load(id, create)
    if id == nil or id == '' then return nil end
    id = tostring(id)
    local record = read(keyFor(id), nil)
    if not record and create then record = blank(id) end
    if not record then return nil end
    record = normalize(record, id)
    return record
end

local function save(record)
    if type(record) ~= 'table' or not record.id then return false end
    if not write(keyFor(record.id), normalize(record, record.id)) then return false end
    if not isStash(record.id) then
        local index = read(INDEX, {})
        local found = false
        for _, id in ipairs(index) do if tostring(id) == tostring(record.id) then found = true break end end
        if not found then index[#index + 1] = record.id end
        if not write(INDEX, index) then return false end
    end
    return true
end

local function denseItems(record)
    local out = {}
    if not record then return out end
    for _, item in pairs(record.items or {}) do out[#out + 1] = clone(item) end
    table.sort(out, function(a, b) return (a.slot or 0) < (b.slot or 0) end)
    return out
end

local function itemDefinition(name)
    local definitions = read(ITEMS, {})
    return definitions[name]
end

local function fillDefinition(item, name)
    local def = itemDefinition(name) or {}
    item.label = item.label or def.label or name
    item.weight = item.weight or def.weight or 0
    item.type = item.type or def.type or 'item'
    item.image = item.image or def.image or (name .. '.png')
    return item
end

function GardenStore.GetItems(id)
    return denseItems(load(id, false))
end

function GardenStore.GetMoney(id)
    local record = load(id, true)
    return record and clone(record.money) or { cash = 0, bank = 0, gold = 0, bloodmoney = 0 }
end

function GardenStore.AddMoney(id, kind, amount)
    if id == nil or kind == nil then return false end
    amount = tonumber(amount) or 0
    if amount == 0 then return true end
    kind = tostring(kind)
    local record = load(id, true)
    if not record then return false end
    local balance = (tonumber(record.money[kind]) or 0) + amount
    -- A failed debit must not silently clamp to zero and report success.
    if balance < 0 then return false end
    record.money[kind] = balance
    if not save(record) then return false end
    return record.money[kind]
end

function GardenStore.GetMeta(id)
    local record = load(id, true)
    return record and clone(record.metadata) or {}
end

function GardenStore.SetMeta(id, key, value)
    if id == nil or not key or key == '' then return false end
    local record = load(id, true)
    if not record then return false end
    if value == nil then record.metadata[key] = nil else record.metadata[key] = clone(value) end
    return save(record)
end

function GardenStore.AddItem(id, name, amount, info)
    if id == nil or not name or name == '' then return false end
    amount = math.floor(tonumber(amount) or 1)
    if amount <= 0 then return false end
    local record = load(id, true)
    if not record then return false end
    local target
    local cleanInfo = type(info) == 'table' and clone(info) or {}
    for _, item in pairs(record.items) do
        -- Metadata is part of stack identity. In particular, two newspaper
        -- editions or two crop qualities must never overwrite one another.
        if item.name == name and sameInfo(item.info, cleanInfo) then target = item break end
    end
    if target then
        target.amount = (target.amount or 0) + amount
        target.count = target.amount
        if next(cleanInfo) then target.info = clone(cleanInfo) end
    else
        local slot = 1
        while record.items[slot] do slot = slot + 1 end
        target = normalizeItem({
            name = name,
            amount = amount,
            count = amount,
            slot = slot,
            info = cleanInfo,
        }, slot)
        fillDefinition(target, name)
        record.items[slot] = target
    end
    return save(record)
end

function GardenStore.RemoveItem(id, name, amount, slot)
    if id == nil or not name or name == '' then return false end
    amount = math.floor(tonumber(amount) or 1)
    if amount <= 0 then return false end
    local record = load(id, true)
    if not record then return false end
    local wantedSlot = tonumber(slot)
    local matches = {}
    local total = 0
    for s, item in pairs(record.items) do
        if item.name == name and (not wantedSlot or s == wantedSlot or item.slot == wantedSlot) then
            matches[#matches + 1] = item
            total = total + (item.amount or 0)
        end
    end
    if total < amount then return false end
    table.sort(matches, function(a, b) return (a.slot or 0) < (b.slot or 0) end)
    local left = amount
    for _, item in ipairs(matches) do
        local take = math.min(left, item.amount or 0)
        item.amount = (item.amount or 0) - take
        item.count = item.amount
        left = left - take
        if item.amount <= 0 then record.items[item.slot] = nil end
        if left <= 0 then break end
    end
    return save(record)
end

function GardenStore.SetItemInfo(id, slot, info)
    local record = load(id, true)
    if not record then return false end
    slot = tonumber(slot)
    for s, item in pairs(record.items) do
        if s == slot or item.slot == slot then
            item.info = type(info) == 'table' and clone(info) or {}
            return save(record)
        end
    end
    return false
end

function GardenStore.ClearItems(id)
    local record = load(id, true)
    if not record then return false end
    record.items = {}
    return save(record)
end

function GardenStore.RegisterItems(definitions)
    if type(definitions) ~= 'table' then return false end
    local current = read(ITEMS, {})
    for name, definition in pairs(definitions) do
        if name and type(definition) == 'table' then current[name] = clone(definition) end
    end
    return write(ITEMS, current)
end

function GardenStore.ItemDef(name) return itemDefinition(name) end
function GardenStore.AllItems() return clone(read(ITEMS, {})) end

function GardenStore.MarkUsable(name)
    if not name or name == '' then return false end
    local usable = read(USABLE, {})
    usable[name] = true
    return write(USABLE, usable)
end

function GardenStore.IsUsable(name)
    return read(USABLE, {})[name] == true
end

function GardenStore.UseItem(src, name, slot)
    if not src or not name then return false end
    local id = GardenStore and (function()
        if GardenCore and GardenCore.Functions and GardenCore.Functions.GetPlayer then
            local ok, player = pcall(function() return GardenCore.Functions.GetPlayer(src) end)
            if ok and player then return (player.PlayerData or player).citizenid end
        end
        local license = GetPlayerIdentifierByType and GetPlayerIdentifierByType(src, 'license')
        return license and ('lic:' .. license) or ('src:' .. tostring(src))
    end)()
    if not id then return false end
    local record = load(id, true)
    if not record then return false end
    local found
    for _, item in pairs(record.items) do
        if item.name == name and (not slot or item.slot == tonumber(slot)) then found = item break end
    end
    if not found or not GardenStore.IsUsable(name) then return false end
    TriggerEvent('garden:core:use:' .. name, src, clone(found))
    return true
end

function GardenStore.PlayerRecord(id) return load(id, true) end
function GardenStore.PlayerIds()
    local ids = read(INDEX, {})
    local out = {}
    for _, id in ipairs(ids) do out[#out + 1] = id end
    return out
end

function GardenStore.DeleteRecord(id)
    if id == nil then return false end
    SetResourceKvp(keyFor(id), '')
    local index = read(INDEX, {})
    for i = #index, 1, -1 do if tostring(index[i]) == tostring(id) then table.remove(index, i) end end
    write(INDEX, index)
    return true
end
