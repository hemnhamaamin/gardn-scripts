-- Garden-Sono persistent sleep state and staff-managed extra beds.
local BEDS_KEY = 'beds'
local pendingSleep = {}

local function staff(src)
    if GardenSrv.isAdmin(src, 'admin') then return true end
    local data = GardenSrv.data(src)
    local job = data and data.job and data.job.name
    for _, allowedJob in ipairs(Config.AdminJobs or {}) do if job == allowedJob then return true end end
    for _, group in ipairs(Config.AdminGroups or {}) do
        if GardenCore and GardenCore.Functions and GardenCore.Functions.HasPermission then
            local ok, allowed = pcall(function() return GardenCore.Functions.HasPermission(src, group) end)
            if ok and allowed then return true end
        end
    end
    return false
end

local function beds()
    local value = GardenSrv.dataGet(BEDS_KEY, { models = {}, points = {} })
    if type(value) ~= 'table' then value = {} end
    value.models = type(value.models) == 'table' and value.models or {}
    value.points = type(value.points) == 'table' and value.points or {}
    return value
end
local function saveBeds(value) return GardenSrv.dataSet(BEDS_KEY, value) end

local function setState(src, key, value)
    local ok = pcall(function() Player(src).state:set(key, value, true) end)
    if not ok then TriggerClientEvent('gardensono:sync', src, key, value) end
end

local function clamp(value) return math.max(0, math.min(100, tonumber(value) or Config.Start)) end

local function current(src)
    src = tonumber(src)
    if not src then return 0 end
    local meta = GardenSrv.meta(src)
    local now = os.time()
    local updated = tonumber(meta.sonoUpdated) or now
    local buffUntil = tonumber(meta.sonoBuffUntil) or 0
    local currentValue = tonumber(meta.sono) or Config.Start

    -- Time covered by a buff is not awake time.  Move the timestamp to the
    -- buff end when it expires, rather than applying one large decay afterwards.
    if buffUntil > updated then updated = math.min(now, buffUntil) end
    if now > updated and now > buffUntil then
        local hours = (now - updated) / 3600
        local duration = math.max(0.1, tonumber(Config.HoursAwake) or 3)
        currentValue = currentValue - hours * (100 / duration)
    end
    currentValue = clamp(currentValue)
    GardenSrv.setMeta(src, 'sono', currentValue)
    GardenSrv.setMeta(src, 'sonoUpdated', now)
    setState(src, 'sono', currentValue)
    setState(src, 'sonoBuff', now <= buffUntil)
    return currentValue
end

local function sendBeds(src)
    local value = beds()
    if src then
        TriggerClientEvent('gardensono:beds', src, value)
    else
        for _, player in ipairs(GetPlayers()) do TriggerClientEvent('gardensono:beds', tonumber(player), value) end
    end
    return value
end

GardenSrv.event('gardensono:ready', function(src)
    current(src)
    sendBeds(src)
end)
GardenSrv.event('gardensono:lang', function(src, lang)
    if lang == 'pt' or lang == 'en' then GardenSrv.setMeta(src, 'sonoLang', lang) end
end)

GardenSrv.callback('gardensono:beds', function(src) return sendBeds(src) end)
GardenSrv.callback('gardensono:isStaff', function(src) return staff(src) end)

GardenSrv.callback('gardensono:canSleep', function(src, kind)
    if kind ~= 'nap' and kind ~= 'night' then return false, 'Invalid sleep type.' end
    if pendingSleep[src] then return false, 'A sleep session is already active.' end
    local meta = GardenSrv.meta(src)
    local own = meta.sonoOwnBed == true
    local rule = kind == 'night' and Config.Night or Config.Nap
    local key = 'sonoCooldown-' .. kind
    local last = tonumber(meta[key]) or 0
    local wait = (own and (rule.cooldownOwn or rule.cooldown) or rule.cooldown) * 60
    if os.time() - last < wait then return false, 'You need to rest before sleeping again.' end
    pendingSleep[src] = { kind = kind, notBefore = os.time() + (tonumber(rule.secs) or 10) }
    return true
end)

GardenSrv.callback('gardensono:slept', function(src, kind, position)
    if kind ~= 'nap' and kind ~= 'night' then return false, 'Invalid sleep type.' end
    local pending = pendingSleep[src]
    if not pending or pending.kind ~= kind then return false, 'Sleep session expired.' end
    if os.time() + 2 < pending.notBefore then return false, 'Sleep session is not complete.' end
    pendingSleep[src] = nil

    local meta = GardenSrv.meta(src)
    local own = meta.sonoOwnBed == true
    local rule = kind == 'night' and Config.Night or Config.Nap
    local value = kind == 'night' and (own and rule.own or rule.set) or math.min(100, current(src) + (own and rule.own or rule.add))
    value = clamp(value)
    GardenSrv.setMeta(src, 'sono', value)
    GardenSrv.setMeta(src, 'sonoUpdated', os.time())
    GardenSrv.setMeta(src, 'sonoCooldown-' .. kind, os.time())
    setState(src, 'sono', value)

    if GetResourceState('Garden-Humor') == 'started' then
        pcall(function()
            return exports['Garden-Humor']:ApplyEvent(src, kind == 'night' and 'sleep' or 'nap')
        end)
    else
        -- Compatibility with installations that do not start Garden-Humor.
        TriggerEvent('gardenhumor:event', src, kind == 'night' and 'sleep' or 'nap')
    end
    return true, kind == 'night' and 'You slept through the night.' or 'You feel rested.'
end)

GardenSrv.event('gardensono:used', function(src, name)
    local rule = (Config.Buffs or {})[name]
    if not src or type(name) ~= 'string' or not rule then return end
    local meta = GardenSrv.meta(src)
    local untilTime = math.max(tonumber(meta.sonoBuffUntil) or 0, os.time()) + (tonumber(rule.mins) or 0) * 60
    GardenSrv.setMeta(src, 'sonoBuffUntil', untilTime)
    GardenSrv.setMeta(src, 'sonoUpdated', os.time())
    local value = clamp((tonumber(meta.sono) or current(src)) + (tonumber(rule.add) or 0))
    GardenSrv.setMeta(src, 'sono', value)
    setState(src, 'sono', value)
    setState(src, 'sonoBuff', true)

    if rule.after and tonumber(rule.mins) then
        SetTimeout(tonumber(rule.mins) * 60000, function()
            if not GetPlayerName(src) then return end
            if GetResourceState('Garden-Humor') == 'started' then
                pcall(function() return exports['Garden-Humor']:Adjust(src, rule.after, 'buff_end') end)
            end
        end)
    end
end)

GardenSrv.callback('gardensono:set', function(src, value)
    if not staff(src) then return false, 'Sem permissão.' end
    value = clamp(value)
    GardenSrv.setMeta(src, 'sono', value)
    GardenSrv.setMeta(src, 'sonoUpdated', os.time())
    setState(src, 'sono', value)
    return true, 'Sono atualizado.'
end)

GardenSrv.callback('gardensono:addModel', function(src, hash, hex)
    if not staff(src) then return false, 'Sem permissão.' end
    hash = tonumber(hash)
    if not hash and type(hex) == 'string' then hash = tonumber(hex:sub(1, 2) == '0x' and hex:sub(3) or hex, 16) end
    if not hash or hash <= 0 then return false, 'Invalid model.' end
    local value = beds()
    for _, model in ipairs(value.models) do if tonumber(model.hash) == hash then return true, 'Bed already registered.' end end
    value.models[#value.models + 1] = { hash = hash, name = tostring(hex or hash):sub(1, 80) }
    saveBeds(value)
    sendBeds()
    return true, 'Bed model added.'
end)

GardenSrv.callback('gardensono:addPoint', function(src, label, position)
    if not staff(src) then return false, 'Sem permissão.' end
    position = type(position) == 'table' and position or nil
    if not position and GetPlayerPed then
        local ok, ped = pcall(function() return GetPlayerPed(src) end)
        if ok and ped then
            local coordsOk, coords = pcall(function() return GetEntityCoords(ped) end)
            if coordsOk and coords then position = { x = coords.x, y = coords.y, z = coords.z } end
        end
    end
    if not position or not tonumber(position.x) or not tonumber(position.y) or not tonumber(position.z) then
        return false, 'Unable to determine bed position.'
    end
    local value = beds()
    value.points[#value.points + 1] = {
        id = #value.points + 1,
        label = tostring(label or ''):sub(1, 60),
        x = tonumber(position.x), y = tonumber(position.y), z = tonumber(position.z),
        h = tonumber(position.h) or 0,
    }
    saveBeds(value)
    sendBeds()
    return true, 'Bed point added.'
end)

GardenSrv.callback('gardensono:del', function(src, kind, id)
    if not staff(src) then return false, 'Sem permissão.' end
    local value = beds()
    if kind == 'model' then
        for i = #value.models, 1, -1 do if tostring(value.models[i].hash) == tostring(id) then table.remove(value.models, i) end end
    elseif kind == 'point' then
        for i = #value.points, 1, -1 do if tostring(value.points[i].id) == tostring(id) then table.remove(value.points, i) end end
        for i, point in ipairs(value.points) do point.id = i end
    else
        return false, 'Invalid bed type.'
    end
    saveBeds(value)
    sendBeds()
    return true, 'Bed removed.'
end)

AddEventHandler('playerDropped', function() pendingSleep[tonumber(source) or source] = nil end)

CreateThread(function()
    while true do
        Wait(60000)
        for _, player in ipairs(GetPlayers()) do current(tonumber(player)) end
    end
end)
