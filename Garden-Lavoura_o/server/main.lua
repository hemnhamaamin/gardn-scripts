-- Garden Lavoura server: persistent fields, crop growth, tools, rentals and farm store.
local WORLD_KEY = 'lavoura:world'
local busy = {}

local function num(value, fallback) value = tonumber(value); return value == nil and fallback or value end
local function text(value, max) return tostring(value or ''):sub(1, max or 200) end
local function clamp(value, min, max) return math.max(min, math.min(max, value)) end
local function list(map, field)
    local out = {}
    for _, value in pairs(map or {}) do if type(value) == 'table' then out[#out + 1] = value end end
    table.sort(out, function(a, b)
        return num(a[field or 'id'] or a.id or a.number, 0) < num(b[field or 'id'] or b.id or b.number, 0)
    end)
    return out
end
local function find(map, id, field)
    for _, value in pairs(map or {}) do
        if type(value) == 'table' and tostring(value[field or 'id'] or value.id or value.number) == tostring(id) then return value end
    end
    return nil
end
local function remove(map, id, field)
    for key, value in pairs(map or {}) do
        if type(value) == 'table' and tostring(value[field or 'id'] or value.id or value.number) == tostring(id) then map[key] = nil return true end
    end
    return false
end
local function nextId(map, field)
    local highest = 0
    for _, value in pairs(map or {}) do highest = math.max(highest, num(value[field or 'id'] or value.id or value.number, 0)) end
    return highest + 1
end
local function roundMoney(value) return math.max(0.01, math.floor((tonumber(value) or 0) * 100 + 0.5) / 100) end

local function priceDay() return os.date('!%Y-%m-%d') end
local function priceSeed(day, crop)
    local seed = 17
    for i = 1, #(day .. crop) do seed = (seed * 131 + (day .. crop):byte(i)) % 1000003 end
    return seed
end
local function updatePrices(value)
    local day = priceDay()
    local changed = value.priceDay ~= day
    value.priceDay = day
    value.prices = type(value.prices) == 'table' and value.prices or {}
    for id, crop in pairs(Config.Crops or {}) do
        local base = math.max(0.01, num(crop.price, 0.1))
        local old = value.prices[id]
        if changed or type(old) ~= 'table' or old.day ~= day then
            local swing = ((priceSeed(day, id) % 2001) - 1000) / 1000
            local today = roundMoney(base * (1 + swing * num(Config.PriceSwing, 25) / 100))
            value.prices[id] = { day = day, base = base, today = today }
            changed = true
        else
            old.base, old.today = base, num(old.today, base)
        end
    end
    return changed
end

local function blankRow(row)
    return { row = row, state = 'wild', water = 0, fert = false, weeds = false, crop = nil, growth = 0, pct = 0 }
end
local function normalizeField(field)
    field.rows = math.floor(clamp(num(field.rows, 4), 1, 20))
    field.cols = math.floor(clamp(num(field.cols, 6), 1, 16))
    field.gap = clamp(num(field.gap, 1.6), 0.8, 4)
    field.mode = field.mode == 'job' and 'job' or field.mode == 'rent' and 'rent' or 'public'
    local oldRows = type(field.rowsData) == 'table' and field.rowsData or {}
    field.rowsData = {}
    -- JSON objects reload numeric keys as strings. Rebuild the row map from
    -- each row's stable row number/key instead of losing planted crops on load.
    for key, data in pairs(oldRows) do
        if type(data) == 'table' then
            local row = tonumber(data.row or key)
            if row and row >= 1 and row <= field.rows and field.rowsData[row] == nil then
                data.row = row
                field.rowsData[row] = data
            end
        end
    end
    for row = 1, field.rows do
        local data = field.rowsData[row] or blankRow(row)
        data.row = row
        local validState = { wild = true, tilled = true, planted = true, ripe = true, rotten = true, harvested = true }
        if not validState[data.state] then data.state = 'wild' end
        data.water = clamp(num(data.water, 0), 0, 100)
        data.fert = data.fert == true
        data.weeds = data.weeds == true
        data.growth = clamp(num(data.growth, data.pct or 0), 0, 100)
        data.pct = math.floor(data.growth)
        field.rowsData[row] = data
    end
    if field.mode == 'rent' and num(field['until'], 0) <= os.time() then field.renter, field.renter_name, field['until'] = nil, nil, nil end
    return field
end
local function world()
    local value = GardenSrv.dataGet(WORLD_KEY, nil)
    if type(value) ~= 'table' then value = {} end
    value.fields = type(value.fields) == 'table' and value.fields or {}
    value.stores = type(value.stores) == 'table' and value.stores or {}
    value.stats = type(value.stats) == 'table' and value.stats or {}
    value.log = type(value.log) == 'table' and value.log or {}
    for _, field in pairs(value.fields) do normalizeField(field) end
    if not value.lastTick then value.lastTick = os.time() end
    updatePrices(value)
    return value
end
local function save(value) return GardenSrv.dataSet(WORLD_KEY, value) end

local function nameOf(src)
    local data = GardenSrv.data(src)
    return GetPlayerName(src) or (data and data.name) or ('Player ' .. tostring(src))
end
local function langOf(src)
    local meta = GardenSrv.meta(src)
    return meta.lvLang == 'en' and 'en' or (meta.lvLang == 'pt' and 'pt' or (Config.Language or 'pt'))
end
local function say(src, pt, en) GardenSrv.notify(src, langOf(src) == 'en' and en or pt, 'info') end
local function logAction(src, action, info)
    local value = world()
    value.log[#value.log + 1] = { at = os.time(), who = nameOf(src), action = text(action, 40), info = text(info, 180) }
    while #value.log > 100 do table.remove(value.log, 1) end
    save(value)
end
local function staff(src) return GardenSrv.staff(src, Config) end
local function jobName(src)
    local data = GardenSrv.data(src)
    return data and data.job and data.job.name or nil
end

local function broadcastAll(value)
    value = value or world()
    local fields, stores = list(value.fields), list(value.stores)
    for _, player in ipairs(GetPlayers()) do TriggerClientEvent('lv:all', tonumber(player), fields, stores) end
end
local function broadcastField(field)
    for _, player in ipairs(GetPlayers()) do TriggerClientEvent('lv:field', tonumber(player), field) end
end

local function updateGrowth(value, now)
    now = now or os.time()
    local tick = math.max(1, num(Config.TickSeconds, 60))
    local last = num(value.lastTick, now)
    local elapsed = math.max(0, now - last)
    local steps = math.floor(elapsed / tick)
    local changed = false
    if steps > 0 then
        local minutes = steps * tick / 60
        for _, field in pairs(value.fields) do
            for row = 1, field.rows do
                local data = field.rowsData[row]
                if data and data.state == 'planted' then
                    local crop = Config.Crops[data.crop]
                    data.water = clamp(num(data.water, 0) - num(Config.WaterDecay, 4) * minutes, 0, 100)
                    if crop and data.water > 0 then
                        local rate = 100 / math.max(1, num(crop.grow, 30))
                        if data.fert then rate = rate * num(Config.FertBoost, 1.3) end
                        data.growth = clamp(num(data.growth, 0) + rate * minutes, 0, 100)
                        data.pct = math.floor(data.growth)
                    end
                    local chance = 1 - (1 - clamp(num(Config.WeedChance, 3) / 100, 0, 1)) ^ minutes
                    if not data.weeds and math.random() < chance then data.weeds = true end
                    if data.growth >= 100 then
                        data.state, data.ripeAt, data.pct = 'ripe', now, 100
                    end
                    changed = true
                elseif data and data.state == 'ripe' and now - num(data.ripeAt, now) >= num(Config.RotMinutes, 60) * 60 then
                    data.state = 'rotten'
                    changed = true
                end
            end
        end
        value.lastTick = last + steps * tick
    end
    -- Rotting is time-based even when a server was offline between ticks.
    for _, field in pairs(value.fields) do
        for row = 1, field.rows do
            local data = field.rowsData[row]
            if data and data.state == 'ripe' and now - num(data.ripeAt, now) >= num(Config.RotMinutes, 60) * 60 then
                data.state = 'rotten'; changed = true
            end
        end
    end
    return changed
end

local function nearField(src, field)
    local position = GardenSrv.position(src)
    if not position or not field or not num(field.x) or not num(field.y) or not num(field.z) then return false end
    local gap = num(field.gap, 1.6)
    local radius = math.max(4, ((num(field.rows, 1) + num(field.cols, 1)) * gap) / 2 + 2)
    local dx, dy = position.x - num(field.x), position.y - num(field.y)
    return dx * dx + dy * dy <= radius * radius and math.abs(position.z - num(field.z)) <= 3.0
end

-- The client selects a row by the nearest plant. Check the whole row segment,
-- rather than trusting a field id/row pair from a modified NUI callback.
local function nearFieldRow(src, field, row)
    if not nearField(src, field) or not row or row < 1 or row > num(field.rows, 0) then return false end
    local position = GardenSrv.position(src)
    local rad = math.rad(num(field.h, 0))
    local fx, fy = -math.sin(rad), math.cos(rad)
    local rx, ry = math.cos(rad), math.sin(rad)
    local gap = num(field.gap, 1.6)
    local cols = math.max(1, num(field.cols, 1))
    local sx = num(field.x) + rx * (row - 1) * gap
    local sy = num(field.y) + ry * (row - 1) * gap
    local ex = sx + fx * (cols - 1) * gap
    local ey = sy + fy * (cols - 1) * gap
    local vx, vy = ex - sx, ey - sy
    local length2 = vx * vx + vy * vy
    local t = length2 > 0 and ((position.x - sx) * vx + (position.y - sy) * vy) / length2 or 0
    t = math.max(0, math.min(1, t))
    local dx, dy = position.x - (sx + vx * t), position.y - (sy + vy * t)
    return dx * dx + dy * dy <= 4.0
end

local function canAccess(src, field)
    if staff(src) then return true end
    if field.mode == 'public' then return true end
    if field.mode == 'job' then
        local job = jobName(src)
        for allowed in tostring(field.jobs or ''):gmatch('([^,]+)') do
            allowed = allowed:match('^%s*(.-)%s*$')
            if allowed == job then return true end
        end
        return false
    end
    return field.renter and GardenSrv.citizenId(src) == tostring(field.renter) and num(field['until'], 0) > os.time()
end
local function tools(src)
    return {
        hoe = GardenSrv.itemCount(src, 'lv_hoe'), water = GardenSrv.itemCount(src, 'lv_water'),
        bucket = GardenSrv.itemCount(src, 'lv_bucket'), fert = GardenSrv.itemCount(src, 'lv_fertilizer'),
    }
end
local function cropChoices(src)
    local out = {}
    for id, crop in pairs(Config.Crops or {}) do
        out[#out + 1] = {
            id = id, seed = crop.seed, item = crop.item, pt = crop.pt, en = crop.en,
            grow = num(crop.grow, 30), have = GardenSrv.itemCount(src, crop.seed),
        }
    end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end
local function fieldInfo(src, id, value)
    value = value or world()
    local field = find(value.fields, id)
    if not field then return nil end
    normalizeField(field)
    local cid = GardenSrv.citizenId(src)
    local rows = {}
    for row = 1, field.rows do
        local data = field.rowsData[row] or blankRow(row)
        rows[#rows + 1] = {
            row = row, state = data.state, crop = data.crop, water = num(data.water, 0),
            fert = data.fert == true, weeds = data.weeds == true, pct = math.floor(num(data.growth, data.pct or 0)),
            who = data.who,
        }
    end
    return {
        id = field.id, name = field.name, mode = field.mode, jobs = field.jobs, rent = num(field.rent, 0),
        renter = field.renter, renter_name = field.renter_name, ['until'] = field['until'],
        mine = field.renter ~= nil and cid == tostring(field.renter), can = canAccess(src, field),
        days = Config.RentDays or { 1, 3, 7 }, rows = field.rows, cols = field.cols,
        rowsData = rows, crops = cropChoices(src), tools = tools(src), money = Config.MoneyLabel or '$',
    }
end
local function centralPayload(src, value)
    value = value or world()
    updatePrices(value)
    local prices = {}
    for id, crop in pairs(Config.Crops or {}) do
        local price = value.prices[id] or {}
        prices[#prices + 1] = {
            id = id, item = crop.item, pt = crop.pt, en = crop.en, grow = num(crop.grow, 30),
            yield = num(crop.yield, 1), base = num(crop.price, 0.1), today = num(price.today, num(crop.price, 0.1)),
        }
    end
    table.sort(prices, function(a, b) return a.id < b.id end)
    local stats = {}
    for _, stat in pairs(value.stats) do stats[#stats + 1] = GardenSrv.copy(stat) end
    table.sort(stats, function(a, b)
        if num(a.earned, 0) == num(b.earned, 0) then return num(a.rows, 0) > num(b.rows, 0) end
        return num(a.earned, 0) > num(b.earned, 0)
    end)
    return {
        fields = list(value.fields), stores = list(value.stores), models = Config.StoreModels or {},
        prices = prices, stats = stats, log = GardenSrv.copy(value.log), money = Config.MoneyLabel or '$',
    }
end
local function nearestStore(src, value)
    local stores = list(value.stores)
    if #stores == 0 then return nil end
    local position = GardenSrv.position(src)
    if not position then return nil end
    local best, distance
    for _, store in ipairs(stores) do
        local dx, dy, dz = position.x - num(store.x, 0), position.y - num(store.y, 0), position.z - num(store.z, 0)
        local d = math.sqrt(dx * dx + dy * dy + dz * dz)
        if not distance or d < distance then best, distance = store, d end
    end
    return distance <= 4.0 and best or nil
end
local function storePayload(src, value, store)
    value = value or world()
    updatePrices(value)
    store = store or nearestStore(src, value)
    if not store then return nil end
    local shop = {}
    for _, item in ipairs(Config.ShopItems or {}) do
        local definition = (Config.Items or {})[item] or {}
        shop[#shop + 1] = {
            item = item, label = definition[Config.Language or 'pt'] or definition.pt or item,
            price = num(definition.price, 0), have = GardenSrv.itemCount(src, item),
        }
    end
    local buy = {}
    for id, crop in pairs(Config.Crops or {}) do
        local price = value.prices[id] or {}
        buy[#buy + 1] = {
            id = id, item = crop.item, label = langOf(src) == 'en' and crop.en or crop.pt,
            price = num(price.today, num(crop.price, 0.1)), base = num(crop.price, 0.1),
            have = GardenSrv.itemCount(src, crop.item),
        }
    end
    table.sort(buy, function(a, b) return a.id < b.id end)
    return {
        label = store.label, cash = GardenSrv.money(src, Config.Money or 'cash'),
        shop = shop, buy = buy, money = Config.MoneyLabel or '$',
    }
end

local function registerItems()
    if not Config.CreateItems or not GardenItems then return end
    for name, definition in pairs(Config.Items or {}) do
        if type(definition) == 'table' then
            local normalized = GardenSrv.copy(definition)
            normalized.label = normalized.label or definition[Config.Language or 'pt'] or definition.pt or name
            normalized.weight = normalized.weight or definition.w or 0
            normalized.image = normalized.image or (name .. '.png')
            local ok = pcall(function() return GardenItems:AddItem(name, normalized) end)
            if not ok and GardenItems.AddItem then pcall(function() return GardenItems.AddItem(name, normalized) end) end
        end
    end
end

GardenSrv.event('lv:hello', function(src)
    local value = world()
    TriggerClientEvent('lv:all', src, list(value.fields), list(value.stores))
end)
GardenSrv.event('lv:lang', function(src, lang)
    if lang == 'pt' or lang == 'en' then GardenSrv.setMeta(src, 'lvLang', lang) end
end)
GardenSrv.callback('lv:pos', function(src) return GardenSrv.position(src) end)

GardenSrv.callback('lv:fieldInfo', function(src, id) return fieldInfo(src, id) end)
GardenSrv.callback('lv:store', function(src)
    local value = world()
    return storePayload(src, value, nearestStore(src, value))
end)

local function validAction(field, row, action)
    local data = field.rowsData[row]
    if not data then return false end
    if action == 'hoe' then return data.state == 'wild' or data.state == 'harvested' or data.state == 'rotten' end
    if action == 'sow' then return data.state == 'tilled' end
    if action == 'water' then return data.state == 'planted' and num(data.water, 0) < 100 end
    if action == 'fert' then return data.state == 'planted' and not data.fert end
    if action == 'weed' then return (data.state == 'planted' or data.state == 'ripe') and data.weeds == true end
    if action == 'harvest' then return data.state == 'ripe' end
    return false
end
local function requiredItem(action, field, crop)
    if action == 'hoe' then return 'lv_hoe', 1 end
    if action == 'sow' then local c = Config.Crops[crop]; return c and c.seed, field.cols end
    if action == 'water' then return 'lv_water', 1 end
    if action == 'fert' then return 'lv_fertilizer', 1 end
    return nil, 0
end
GardenSrv.callback('lv:start', function(src, fieldId, row, action, crop)
    if busy[src] then return nil end
    local value = world()
    local field = find(value.fields, fieldId)
    row = math.floor(num(row, -1))
    if not field or not canAccess(src, field) or not nearFieldRow(src, field, row) or not validAction(field, row, action) then return nil end
    if action == 'sow' and not Config.Crops[crop] then return nil end
    local item, amount = requiredItem(action, field, crop)
    if item and not GardenSrv.hasItem(src, item, amount) then return nil end
    busy[src] = { field = field.id, row = row, action = action, crop = crop, expires = os.time() + 180 }
    return { scenario = (Config.Scenarios or {})[action], game = (Config.Minigames or {})[action], cols = field.cols }
end)

local function statFor(value, src)
    local cid = GardenSrv.citizenId(src)
    local stat = value.stats[cid]
    if type(stat) ~= 'table' then stat = { cid = cid, name = nameOf(src), rows = 0, items = 0, earned = 0, last = 0 }; value.stats[cid] = stat end
    stat.name, stat.last = nameOf(src), os.time()
    return stat
end
GardenSrv.callback('lv:done', function(src, fieldId, row, ok)
    local pending = busy[src]
    busy[src] = nil
    if not ok or not pending or pending.field ~= fieldId or pending.row ~= row or pending.expires < os.time() then return false end
    local value = world()
    local field = find(value.fields, fieldId)
    if not field or not canAccess(src, field) or not nearFieldRow(src, field, row) or not validAction(field, row, pending.action) then return false end
    local data = field.rowsData[row]
    local action, crop = pending.action, pending.crop
    local harvestedItem, harvestedAmount
    local now = os.time()
    if action == 'hoe' then
        if not GardenSrv.hasItem(src, 'lv_hoe', 1) then return false end
        data.state, data.crop, data.water, data.fert, data.weeds = 'tilled', nil, 0, false, false
        data.growth, data.pct, data.who, data.ripeAt = 0, 0, nil, nil
    elseif action == 'sow' then
        local definition = Config.Crops[crop]
        if not definition or data.state ~= 'tilled' or not GardenSrv.removeItem(src, definition.seed, field.cols) then return false end
        data.state, data.crop, data.water, data.fert, data.weeds = 'planted', crop, 0, false, false
        data.growth, data.pct, data.who, data.plantedAt, data.ripeAt = 0, 0, nameOf(src), now, nil
    elseif action == 'water' then
        if data.state ~= 'planted' or not GardenSrv.removeItem(src, 'lv_water', 1) then return false end
        if not GardenSrv.addItem(src, 'lv_bucket', 1, {}) then GardenSrv.addItem(src, 'lv_water', 1, {}) return false end
        data.water = clamp(num(data.water, 0) + num(Config.WaterPerUse, 60), 0, 100)
    elseif action == 'fert' then
        if data.state ~= 'planted' or data.fert or not GardenSrv.removeItem(src, 'lv_fertilizer', 1) then return false end
        data.fert = true
    elseif action == 'weed' then
        data.weeds = false
    elseif action == 'harvest' then
        local definition = Config.Crops[data.crop]
        harvestedItem = definition and definition.item
        if not definition or data.state ~= 'ripe' then return false end
        local stars = 1 + (data.fert and 1 or 0) + (num(data.water, 0) >= 80 and 1 or 0) + (not data.weeds and 1 or 0)
        local amount = math.max(1, math.floor(num(definition.yield, 1) * field.cols + (stars >= 3 and 1 or 0) + (stars >= 4 and 1 or 0)))
        harvestedAmount = amount
        if not GardenSrv.addItem(src, definition.item, amount, { quality = stars, field = field.id, row = row }) then return false end
        local stat = statFor(value, src)
        stat.rows = num(stat.rows, 0) + 1
        stat.items = num(stat.items, 0) + amount
        data.state, data.crop, data.water, data.fert, data.weeds = 'harvested', nil, 0, false, false
        data.growth, data.pct, data.who, data.ripeAt = 0, 0, nameOf(src), nil
    else
        return false
    end
    save(value)
    if action == 'harvest' then logAction(src, 'harvest', ('%s x%d'):format(harvestedItem, harvestedAmount)) end
    broadcastField(field)
    return true
end)

GardenSrv.callback('lv:fill', function(src)
    if not GardenSrv.hasItem(src, 'lv_bucket', 1) then return false end
    local ped = GetPlayerPed and GetPlayerPed(src)
    if not ped or not IsEntityInWater then return false end
    local ok, inWater = pcall(function() return IsEntityInWater(ped) end)
    -- IsEntityInWater is client-only on some RedM builds. Never treat an
    -- unavailable/failed server-side check as proof that filling is allowed.
    if not ok or not inWater then return false end
    if not GardenSrv.removeItem(src, 'lv_bucket', 1) then return false end
    if not GardenSrv.addItem(src, 'lv_water', 1, {}) then GardenSrv.addItem(src, 'lv_bucket', 1, {}) return false end
    return true
end)

GardenSrv.callback('lv:buy', function(src, item, amount)
    local value = world()
    if not nearestStore(src, value) then return nil end
    local definition = (Config.Items or {})[item]
    amount = math.floor(num(amount, 0))
    local allowed = false
    for _, shopItem in ipairs(Config.ShopItems or {}) do if shopItem == item then allowed = true break end end
    if not allowed or not definition or amount < 1 or amount > 50 then return storePayload(src, value) end
    local price = num(definition.price, 0) * amount
    if price > 0 and not GardenSrv.removeMoney(src, Config.Money or 'cash', price, 'farm store') then return storePayload(src, value) end
    if not GardenSrv.addItem(src, item, amount, {}) then
        if price > 0 then GardenSrv.addMoney(src, Config.Money or 'cash', price, 'farm store refund') end
        return storePayload(src, value)
    end
    return storePayload(src, value)
end)
GardenSrv.callback('lv:sell', function(src, item, amount)
    local value = world(); updatePrices(value)
    if not nearestStore(src, value) then return nil end
    local cropId
    for id, crop in pairs(Config.Crops or {}) do if crop.item == item then cropId = id break end end
    amount = math.floor(num(amount, 0))
    if not cropId or amount < 1 or not GardenSrv.hasItem(src, item, amount) then return storePayload(src, value) end
    local price = num((value.prices[cropId] or {}).today, num((Config.Crops[cropId] or {}).price, 0.1)) * amount
    if not GardenSrv.removeItem(src, item, amount) then return storePayload(src, value) end
    if not GardenSrv.addMoney(src, Config.Money or 'cash', price, 'crop sale') then
        GardenSrv.addItem(src, item, amount, {}); return storePayload(src, value)
    end
    local stat = statFor(value, src)
    stat.earned = num(stat.earned, 0) + price
    save(value)
    logAction(src, 'crop_sale', ('%s x%d'):format(item, amount))
    return storePayload(src, value)
end)
GardenSrv.callback('lv:rent', function(src, id, days)
    local value = world(); local field = find(value.fields, id)
    days = math.floor(num(days, 0))
    local allowed = false
    for _, day in ipairs(Config.RentDays or {}) do if day == days then allowed = true break end end
    if not field or field.mode ~= 'rent' or not allowed then return false end
    if not staff(src) and not nearField(src, field) then return false end
    if field.renter and num(field['until'], 0) > os.time() and GardenSrv.citizenId(src) ~= tostring(field.renter) then return false end
    local price = num(field.rent, 0) * days
    if price > 0 and not GardenSrv.removeMoney(src, Config.Money or 'cash', price, 'field rent') then return false end
    field.renter, field.renter_name = GardenSrv.citizenId(src), nameOf(src)
    field['until'] = os.time() + days * 86400
    save(value); broadcastField(field); logAction(src, 'rent', ('%s · %d days'):format(field.name, days))
    return true
end)

GardenSrv.callback('lv:fieldSave', function(src, data)
    if not staff(src) or type(data) ~= 'table' then return nil end
    local x, y, z = num(data.x, nil), num(data.y, nil), num(data.z, nil)
    if not x or not y or not z then return nil end
    local value = world()
    local id = num(data.id, nil)
    local field = id and find(value.fields, id) or nil
    if not field then id = nextId(value.fields); field = { id = id, rowsData = {} }; value.fields[id] = field end
    field.name = text(data.name or field.name or 'Field', 60)
    field.rows = math.floor(clamp(num(data.rows, 4), 1, 20))
    field.cols = math.floor(clamp(num(data.cols, 6), 1, 16))
    field.gap = clamp(num(data.gap, 1.6), 0.8, 4)
    field.mode = data.mode == 'job' and 'job' or data.mode == 'rent' and 'rent' or 'public'
    field.jobs = text(data.jobs or field.jobs or '', 200)
    field.rent = math.max(0, num(data.rent, 0))
    field.blip = data.blip ~= false
    field.x, field.y, field.z, field.h = x, y, z, num(data.h, 0)
    for row = 1, field.rows do if type(field.rowsData[row]) ~= 'table' then field.rowsData[row] = blankRow(row) end end
    normalizeField(field)
    save(value); broadcastAll(value); logAction(src, 'field_save', field.name)
    return centralPayload(src, value)
end)
GardenSrv.callback('lv:fieldReset', function(src, id)
    if not staff(src) then return nil end
    local value = world(); local field = find(value.fields, id)
    if field then for row = 1, field.rows do field.rowsData[row] = blankRow(row) end end
    save(value); if field then broadcastField(field) end; logAction(src, 'field_reset', tostring(id))
    return centralPayload(src, value)
end)
GardenSrv.callback('lv:ripen', function(src, id)
    if not staff(src) then return nil end
    local value = world(); local field = find(value.fields, id)
    if field then
        for row = 1, field.rows do
            local data = field.rowsData[row]
            if data and data.state == 'planted' then data.state, data.growth, data.pct, data.ripeAt = 'ripe', 100, 100, os.time() end
        end
    end
    save(value); if field then broadcastField(field) end; logAction(src, 'field_ripen', tostring(id))
    return centralPayload(src, value)
end)
GardenSrv.callback('lv:evict', function(src, id)
    if not staff(src) then return nil end
    local value = world(); local field = find(value.fields, id)
    if field then field.renter, field.renter_name, field['until'] = nil, nil, nil end
    save(value); if field then broadcastField(field) end; logAction(src, 'rent_evict', tostring(id))
    return centralPayload(src, value)
end)
GardenSrv.callback('lv:fieldDel', function(src, id)
    if not staff(src) then return nil end
    local value = world(); remove(value.fields, id); save(value); broadcastAll(value); logAction(src, 'field_delete', tostring(id))
    return centralPayload(src, value)
end)
GardenSrv.callback('lv:storeSave', function(src, data)
    if not staff(src) or type(data) ~= 'table' then return nil end
    local x, y, z = num(data.x, nil), num(data.y, nil), num(data.z, nil)
    if not x or not y or not z then return nil end
    local value = world(); local id = num(data.id, nil); local store = id and find(value.stores, id) or nil
    if not store then id = nextId(value.stores); store = { id = id }; value.stores[id] = store end
    store.label = text(data.label or store.label or 'Farm store', 60)
    store.model = text(data.model or store.model or (Config.StoreModels or {})[1] or '', 100)
    store.blip = data.blip ~= false
    store.x, store.y, store.z, store.h = x, y, z, num(data.h, 0)
    save(value); broadcastAll(value); logAction(src, 'store_save', store.label)
    return centralPayload(src, value)
end)
GardenSrv.callback('lv:storeDel', function(src, id)
    if not staff(src) then return nil end
    local value = world(); remove(value.stores, id); save(value); broadcastAll(value); logAction(src, 'store_delete', tostring(id))
    return centralPayload(src, value)
end)
GardenSrv.callback('lv:central', function(src)
    if not staff(src) then return nil end
    return centralPayload(src)
end)

GardenSrv.command(Config.AdminCommand or 'lavoura', function(src)
    if not staff(src) then say(src, 'Sem permissão.', 'No permission.') return end
    TriggerClientEvent('lv:open', src, 'central', centralPayload(src))
end, false)
GardenSrv.command(Config.LangCommand or 'lavoura_idioma', function(src) TriggerClientEvent('lv:toggleLang', src) end, false)

registerItems()
CreateThread(function()
    while true do
        Wait(math.max(1000, num(Config.TickSeconds, 60) * 1000))
        local value = world()
        local changed = updateGrowth(value)
        if updatePrices(value) then changed = true end
        if changed then save(value); broadcastAll(value) end
    end
end)
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then busy = {} end
end)
