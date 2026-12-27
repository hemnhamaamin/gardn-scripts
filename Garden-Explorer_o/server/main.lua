-- Garden-Explorer server: persistent map journals, discoveries and staff world settings.
local WORLD_KEY = 'world'
local PLAYERS_KEY = 'players'

local function num(value, fallback) value = tonumber(value); return value == nil and fallback or value end
local function clamp(value, min, max) return math.max(min, math.min(max, value)) end
local function text(value, max) return tostring(value or ''):sub(1, max or 100) end

local function playerIndex()
    local index = GardenSrv.dataGet(PLAYERS_KEY, {})
    if type(index) ~= 'table' then index = {} end
    return index
end

local function stateKey(cid) return 'player:' .. tostring(cid) end
local function blankPlayer(cid)
    return { cid = tostring(cid), cells = {}, found = {}, districts = {}, towns = {}, lang = Config.Language or 'pt' }
end
local function playerState(cid)
    cid = tostring(cid or '')
    if cid == '' then return nil end
    local state = GardenSrv.dataGet(stateKey(cid), nil)
    if type(state) ~= 'table' then state = blankPlayer(cid) end
    state.cid = cid
    state.cells = type(state.cells) == 'table' and state.cells or {}
    state.found = type(state.found) == 'table' and state.found or {}
    state.districts = type(state.districts) == 'table' and state.districts or {}
    state.towns = type(state.towns) == 'table' and state.towns or {}
    state.lang = state.lang == 'en' and 'en' or 'pt'
    return state
end
local function savePlayer(state)
    if type(state) ~= 'table' or not state.cid then return false end
    local ok = GardenSrv.dataSet(stateKey(state.cid), state)
    if not ok then return false end
    local index = playerIndex()
    index[state.cid] = { name = state.name or index[state.cid] and index[state.cid].name or state.cid, updated = os.time() }
    return GardenSrv.dataSet(PLAYERS_KEY, index)
end

local function defaultSettings()
    return {
        enabled = Config.Enabled ~= false,
        explore = Config.Explore ~= false,
        manualTrail = Config.ManualTrail == true,
        trailRadius = num(Config.TrailRadius, 120),
        unknownHint = Config.ShowUnknownHint ~= false,
    }
end
local function world()
    local value = GardenSrv.dataGet(WORLD_KEY, nil)
    if type(value) ~= 'table' then value = {} end
    value.areas = type(value.areas) == 'table' and value.areas or {}
    value.marks = type(value.marks) == 'table' and value.marks or {}
    value.settings = type(value.settings) == 'table' and value.settings or defaultSettings()
    local defaults = defaultSettings()
    for key, default in pairs(defaults) do if value.settings[key] == nil then value.settings[key] = default end end
    value.log = type(value.log) == 'table' and value.log or {}
    return value
end
local function saveWorld(value) return GardenSrv.dataSet(WORLD_KEY, value) end

local function listValues(list)
    local out = {}
    for _, value in pairs(list or {}) do out[#out + 1] = value end
    table.sort(out, function(a, b) return num(a.id, 0) < num(b.id, 0) end)
    return out
end
-- JSON object keys are strings after a KVP round trip. Locate by the stable
-- id field, not by assuming that the map key is still a number.
local function findEntry(map, id)
    if id == nil then return nil, nil end
    for key, value in pairs(map or {}) do
        if type(value) == 'table' and tostring(value.id) == tostring(id) then return key, value end
    end
    return nil, nil
end
local function deleteEntry(map, id)
    local key = findEntry(map, id)
    if key == nil then return false end
    map[key] = nil
    return true
end
local function nextEntryId(map)
    local highest = 0
    for _, value in pairs(map or {}) do
        if type(value) == 'table' then highest = math.max(highest, math.floor(num(value.id, 0))) end
    end
    return highest + 1
end

local function fixedAreas()
    local out = {}
    for i, area in ipairs(Config.RevealedAreas or {}) do
        if type(area) == 'table' and num(area.x) and num(area.y) and num(area.z) then
            out[#out + 1] = {
                name = text(area.name or ('Area ' .. i), 60), x = num(area.x), y = num(area.y), z = num(area.z),
                radius = math.max(1, num(area.radius, 300)), fixed = true,
            }
        end
    end
    return out
end
local function allAreas(value)
    local out = fixedAreas()
    for _, area in ipairs(listValues(value.areas)) do out[#out + 1] = area end
    return out
end
local function allMarks(value)
    local out = {}
    for _, mark in ipairs(listValues(value.marks)) do
        local copy = GardenSrv.copy(mark)
        copy.count = 0
        out[#out + 1] = copy
    end
    return out
end
local function worldPayload(value)
    value = value or world()
    return { areas = allAreas(value), marks = allMarks(value), settings = GardenSrv.copy(value.settings) }
end
local function broadcastWorld()
    local payload = worldPayload()
    for _, player in ipairs(GetPlayers()) do TriggerClientEvent('exp:world', tonumber(player), payload) end
end
local function logAction(src, action, info)
    local value = world()
    value.log[#value.log + 1] = {
        at = os.time(), who = GetPlayerName(src) or tostring(src), action = text(action, 40), info = text(info, 160),
    }
    while #value.log > 100 do table.remove(value.log, 1) end
    saveWorld(value)
end

local function staff(src) return GardenSrv.staff(src, Config) end

local function rankFor(km)
    local ranks = Config.Ranks or {}
    local rank = 1
    for i, entry in ipairs(ranks) do if km >= num(entry.km, 0) then rank = i end end
    return rank
end
local function countMap(value) local n = 0; for _ in pairs(value or {}) do n = n + 1 end; return n end
local function kmFor(state) return countMap(state.cells) * num(Config.CellSize, 60)^2 / 1000000 end

local function onlineSource(cid)
    for _, player in ipairs(GetPlayers()) do
        local src = tonumber(player)
        if src and GardenSrv.citizenId(src) == tostring(cid) then return src end
    end
    return nil
end

local function rankedPlayers()
    local index = playerIndex()
    local out = {}
    for cid, entry in pairs(index) do
        local state = playerState(cid)
        if state then
            state.name = entry.name or state.name or cid
            out[#out + 1] = {
                cid = cid, name = state.name, state = state, total = countMap(state.cells), km = kmFor(state),
                finds = countMap(state.found), districts = countMap(state.districts), src = onlineSource(cid),
            }
        end
    end
    table.sort(out, function(a, b)
        if a.km == b.km then return a.finds > b.finds end
        return a.km > b.km
    end)
    for i, entry in ipairs(out) do entry.pos = i; entry.rank = rankFor(entry.km) end
    return out
end

local function journal(src)
    local cid = GardenSrv.citizenId(src)
    local state = playerState(cid)
    if not state then return nil end
    local data = world()
    state.name = GetPlayerName(src) or state.name or cid
    savePlayer(state)
    local km = kmFor(state)
    local rank = rankFor(km)
    local ranks = {}
    for _, entry in ipairs(Config.Ranks or {}) do ranks[#ranks + 1] = { km = num(entry.km, 0), label = entry[Config.Language == 'en' and 'en' or 'pt'] or entry.pt or entry.en } end
    local nextRank = ranks[rank + 1]

    local districts, towns = {}, {}
    for _, entry in ipairs(Config.Districts or {}) do
        districts[#districts + 1] = { id = entry.id, label = entry[Config.Language == 'en' and 'en' or 'pt'] or entry.pt, at = state.districts[entry.id] }
    end
    for _, entry in ipairs(Config.Towns or {}) do
        towns[#towns + 1] = { id = entry.id, label = entry[Config.Language == 'en' and 'en' or 'pt'] or entry.pt, at = state.towns[entry.id] }
    end
    local marks = {}
    for _, mark in ipairs(listValues(data.marks)) do
        marks[#marks + 1] = {
            id = mark.id, name = mark.name, hint = Config.ShowUnknownHint and mark.hint or nil,
            radius = mark.radius, money = num(mark.money, 0), item = mark.item, item_n = num(mark.item_n, 0),
            at = state.found[tostring(mark.id)],
        }
    end
    local players = rankedPlayers()
    local top, position = {}, nil
    for i, entry in ipairs(players) do
        if entry.cid == tostring(cid) then position = i end
        if i <= 20 then top[#top + 1] = { name = entry.name, cid = entry.cid, total = entry.total, km = entry.km, finds = entry.finds, rank = entry.rank } end
    end
    return {
        me = {
            name = state.name, cid = cid, total = countMap(state.cells), km = km, districts = countMap(state.districts),
            towns = countMap(state.towns), finds = countMap(state.found), rank = rank,
            rankLabel = (ranks[rank] or {}).label or '', baseKm = (ranks[rank] or {}).km or 0,
            nextKm = nextRank and nextRank.km or nil, pos = position,
        },
        districts = districts, towns = towns, marks = marks, ranks = ranks, top = top, money = Config.MoneyLabel or '$',
    }
end

local function adminData(src)
    if not staff(src) then return nil end
    local value = world()
    local players = rankedPlayers()
    local playerList = {}
    for _, entry in ipairs(players) do
        playerList[#playerList + 1] = {
            name = entry.name, cid = entry.cid, src = entry.src, km = entry.km, total = entry.total,
            districts = entry.districts, finds = entry.finds,
        }
    end
    local marks = allMarks(value)
    for _, mark in ipairs(marks) do
        for cid, state in pairs(playerIndex()) do
            local player = playerState(cid)
            if player and player.found[tostring(mark.id)] then mark.count = mark.count + 1 end
        end
    end
    return {
        areas = allAreas(value), marks = marks, players = playerList, settings = GardenSrv.copy(value.settings),
        log = GardenSrv.copy(value.log), districts = #(Config.Districts or {}), towns = #(Config.Towns or {}),
        money = Config.MoneyLabel or '$',
    }
end

local function sendData(src)
    local cid = GardenSrv.citizenId(src)
    local state = playerState(cid)
    if not state then return end
    state.name = GetPlayerName(src) or state.name
    savePlayer(state)
    local value = world()
    local found, foundAt = {}, {}
    for id, at in pairs(state.found) do found[#found + 1] = id; foundAt[id] = at end
    TriggerClientEvent('exp:data', src, {
        cells = state.cells, found = found, foundAt = foundAt, districts = state.districts, towns = state.towns,
        areas = allAreas(value), marks = allMarks(value), settings = value.settings, coreReveals = false,
    })
end

GardenSrv.event('exp:load', function(src) sendData(src) end)
GardenSrv.event('exp:lang', function(src, lang)
    if lang ~= 'pt' and lang ~= 'en' then return end
    local state = playerState(GardenSrv.citizenId(src))
    if state then state.lang = lang; savePlayer(state) end
end)
local function finiteCoordinate(value)
    value = tonumber(value)
    return value and value == value and math.abs(value) < 1000000 and value or nil
end

GardenSrv.event('exp:save', function(src, cells)
    if type(cells) ~= 'table' then return end
    local state = playerState(GardenSrv.citizenId(src))
    if not state then return end
    local maxCells = math.max(1, math.floor(num(Config.MaxCells, 30000)))
    local count = countMap(state.cells)
    -- Cells are a journal, not a client-owned replacement document. Merge only
    -- valid new entries and never let a partial/older client packet erase progress.
    for key, value in pairs(cells) do
        if count >= maxCells then break end
        if type(value) == 'table' then
            local x, y, z = finiteCoordinate(value[1]), finiteCoordinate(value[2]), finiteCoordinate(value[3])
            local k = tostring(key)
            if x and y and z and k ~= '' and state.cells[k] == nil then
                state.cells[k] = { math.floor(x), math.floor(y), math.floor(z) }
                count = count + 1
            end
        end
    end
    savePlayer(state)
end)
GardenSrv.event('exp:visit', function(src, kind, id)
    if kind ~= 'district' and kind ~= 'town' then return end
    local collection = kind == 'district' and Config.Districts or Config.Towns
    local valid = false
    for _, entry in ipairs(collection or {}) do if entry.id == id then valid = true break end end
    if not valid then return end
    local state = playerState(GardenSrv.citizenId(src))
    if not state then return end
    local target = kind == 'district' and state.districts or state.towns
    if not target[id] then target[id] = os.time(); savePlayer(state) end
end)
local discoveryPending = {}
local function distanceTo(position, point)
    if not position or not point then return nil end
    local dx, dy, dz = position.x - num(point.x, 0), position.y - num(point.y, 0), position.z - num(point.z, 0)
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

GardenSrv.event('exp:discover', function(src, id)
    local value = world()
    local _, mark = findEntry(value.marks, id)
    if not mark then return end
    local state = playerState(GardenSrv.citizenId(src))
    if not state then return end
    if state.found[tostring(mark.id)] then
        -- Heal a client that missed the original confirmation packet without
        -- granting the reward a second time.
        TriggerClientEvent('exp:found', src, mark.id, mark.name)
        return
    end
    -- The client supplies only the id. Read the server-side ped position and
    -- reject remote/replayed discovery requests instead of trusting a claim.
    local position = GardenSrv.position(src)
    local distance = distanceTo(position, mark)
    if not distance or distance > math.max(1, num(mark.radius, 25)) + 2 then return end
    local pendingKey = tostring(src) .. ':' .. tostring(mark.id)
    if discoveryPending[pendingKey] then return end
    discoveryPending[pendingKey] = true

    local money = math.max(0, num(mark.money, 0))
    local itemName = mark.item ~= '' and mark.item or nil
    local itemAmount = math.max(0, math.floor(num(mark.item_n, 0)))
    local moneyGiven, itemGiven = false, false
    local function rollback()
        if itemGiven then GardenSrv.removeItem(src, itemName, itemAmount) end
        if moneyGiven then GardenSrv.removeMoney(src, Config.Money or 'cash', money, 'explorer discovery rollback') end
    end
    local ok = true
    if money > 0 then
        moneyGiven = GardenSrv.addMoney(src, Config.Money or 'cash', money, 'explorer discovery') == true
        ok = moneyGiven
    end
    if ok and itemName and itemAmount > 0 then
        itemGiven = GardenSrv.addItem(src, itemName, itemAmount, nil) == true
        ok = itemGiven
    end
    if ok then
        state.found[tostring(mark.id)] = os.time()
        ok = savePlayer(state)
    end
    if not ok then rollback() end
    discoveryPending[pendingKey] = nil
    if ok then TriggerClientEvent('exp:found', src, mark.id, mark.name) end
end)

GardenSrv.callback('exp:journal', function(src) return journal(src) end)
GardenSrv.callback('exp:admin', function(src) return adminData(src) end)

local function validPosition(data)
    return type(data) == 'table' and num(data.x) and num(data.y) and num(data.z)
end
GardenSrv.callback('exp:areaSave', function(src, data)
    if not staff(src) or not validPosition(data) then return nil end
    local value = world()
    local id = num(data.id, nil)
    local _, area = findEntry(value.areas, id)
    if not area then
        id = nextEntryId(value.areas)
        area = { id = id }
        value.areas[id] = area
    end
    area.name = text(data.name or area.name or 'Area', 60)
    area.x, area.y, area.z = num(data.x), num(data.y), num(data.z)
    area.radius = clamp(num(data.radius, 300), 1, 5000)
    saveWorld(value)
    logAction(src, 'area_save', area.name)
    broadcastWorld()
    return adminData(src)
end)
GardenSrv.callback('exp:areaDel', function(src, id)
    if not staff(src) then return nil end
    local value = world()
    if not deleteEntry(value.areas, id) then return adminData(src) end
    saveWorld(value)
    logAction(src, 'area_delete', tostring(id))
    broadcastWorld()
    return adminData(src)
end)
GardenSrv.callback('exp:markSave', function(src, data)
    if not staff(src) or not validPosition(data) then return nil end
    local value = world()
    local id = num(data.id, nil)
    local _, mark = findEntry(value.marks, id)
    if not mark then
        id = nextEntryId(value.marks)
        mark = { id = id }
        value.marks[id] = mark
    end
    mark.name = text(data.name or mark.name or 'Discovery', 60)
    mark.hint = text(data.hint or mark.hint or '', 160)
    mark.x, mark.y, mark.z = num(data.x), num(data.y), num(data.z)
    mark.radius = clamp(num(data.radius, 25), 1, 500)
    mark.money = math.max(0, num(data.money, 0))
    mark.item = text(data.item or mark.item or '', 60)
    mark.item_n = math.max(0, math.floor(num(data.item_n, 0)))
    saveWorld(value)
    logAction(src, 'mark_save', mark.name)
    broadcastWorld()
    return adminData(src)
end)
GardenSrv.callback('exp:markDel', function(src, id)
    if not staff(src) then return nil end
    local value = world()
    deleteEntry(value.marks, id)
    saveWorld(value)
    logAction(src, 'mark_delete', tostring(id))
    broadcastWorld()
    return adminData(src)
end)
GardenSrv.callback('exp:resetPlayer', function(src, cid)
    if not staff(src) or not cid then return nil end
    GardenSrv.dataDelete(stateKey(cid))
    local index = playerIndex(); index[tostring(cid)] = nil; GardenSrv.dataSet(PLAYERS_KEY, index)
    local target = onlineSource(cid)
    if target then TriggerClientEvent('exp:wipe', target) end
    logAction(src, 'player_reset', tostring(cid))
    return adminData(src)
end)
GardenSrv.callback('exp:setSave', function(src, settings)
    if not staff(src) or type(settings) ~= 'table' then return nil end
    local value = world()
    for _, key in ipairs({ 'enabled', 'explore', 'manualTrail', 'unknownHint' }) do
        if type(settings[key]) == 'boolean' then value.settings[key] = settings[key] end
    end
    value.settings.trailRadius = clamp(num(settings.trailRadius, value.settings.trailRadius), 1, 2000)
    saveWorld(value)
    logAction(src, 'settings_save', 'world settings')
    broadcastWorld()
    for _, player in ipairs(GetPlayers()) do TriggerClientEvent('exp:reapply', tonumber(player)) end
    return adminData(src)
end)

GardenSrv.command(Config.JournalCommand or 'diario', function(src)
    TriggerClientEvent('exp:openJournal', src)
end, false)
GardenSrv.command(Config.LangCommand or 'explorer_idioma', function(src)
    TriggerClientEvent('exp:toggleLang', src)
end, false)
GardenSrv.command(Config.AdminCommand or 'explorer', function(src)
    local data = adminData(src)
    if not data then GardenSrv.notify(src, 'Sem permissão.', 'error') return end
    TriggerClientEvent('exp:openAdmin', src, data)
end, false)
