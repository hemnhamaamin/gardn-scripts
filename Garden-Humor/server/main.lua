-- Garden-Humor authoritative state, persistence and rate limits.
local lastTick, lastEvent = {}, {}

local function staff(src)
    if GardenSrv.isAdmin(src, 'admin') then return true end
    local data = GardenSrv.data(src)
    local job = data and data.job and data.job.name
    for _, group in ipairs(Config.AdminGroups or {}) do
        if GardenCore and GardenCore.Functions and GardenCore.Functions.HasPermission then
            local ok, allowed = pcall(function() return GardenCore.Functions.HasPermission(src, group) end)
            if ok and allowed then return true end
        end
    end
    for _, allowedJob in ipairs(Config.AdminJobs or {}) do if job == allowedJob then return true end end
    return false
end

local function setState(src, key, value)
    local ok = pcall(function() Player(src).state:set(key, value, true) end)
    if not ok then TriggerClientEvent('gardenhumor:sync', src, key, value) end
end

local function value(src)
    local meta = GardenSrv.meta(src)
    return math.max(0, math.min(100, tonumber(meta.humor) or Config.Start))
end

local function save(src, current)
    current = math.max(0, math.min(100, tonumber(current) or Config.Start))
    GardenSrv.setMeta(src, 'humor', current)
    setState(src, 'humor', current)
    return current
end

local function sync(src)
    if not src then return end
    setState(src, 'humor', value(src))
end

GardenSrv.event('gardenhumor:ready', function(src) sync(src) end)
GardenSrv.event('gardenhumor:lang', function(src, lang)
    if lang == 'pt' or lang == 'en' then GardenSrv.setMeta(src, 'humorLang', lang) end
end)

GardenSrv.event('gardenhumor:tick', function(src, delta)
    if not src then return end
    delta = tonumber(delta) or 0
    local now = GetGameTimer()
    -- The client samples once per minute.  Reject bursts and clamp each sample
    -- to Config.MaxPerMinute so a modified client cannot invent large changes.
    if lastTick[src] and now - lastTick[src] < 55000 then return end
    lastTick[src] = now
    local limit = tonumber(Config.MaxPerMinute) or 4
    delta = math.max(-limit, math.min(limit, delta))
    save(src, value(src) + delta)
end)

local function applyEvent(src, name)
    if not src or type(name) ~= 'string' then return false end
    local rule = (Config.Events or {})[name]
    if not rule then return false end
    local now = os.time()
    local key = src .. ':' .. name
    if lastEvent[key] and now - lastEvent[key] < (tonumber(rule.wait) or 60) then return false end
    lastEvent[key] = now
    save(src, value(src) + (tonumber(rule.add) or 0))
    return true
end

GardenSrv.event('gardenhumor:event', applyEvent)

GardenSrv.callback('gardenhumor:set', function(src, amount)
    if not staff(src) then return false, 'Sem permissão.' end
    amount = math.max(0, math.min(100, tonumber(amount) or Config.Start))
    save(src, amount)
    return true, 'Humor atualizado.'
end)

-- Small, validated API for other Garden resources (for example, Sono's buff
-- penalty).  It uses the same clamp and persistence path as client updates.
exports('Adjust', function(src, delta, reason)
    src = tonumber(src)
    delta = tonumber(delta) or 0
    if not src or delta == 0 then return false end
    save(src, value(src) + delta)
    if reason then GardenSrv.log(('humor adjusted for %s: %s'):format(src, tostring(reason))) end
    return value(src)
end)
exports('Get', function(src)
    src = tonumber(src)
    return src and value(src) or nil
end)
exports('ApplyEvent', function(src, name) return applyEvent(tonumber(src), name) end)

AddEventHandler('playerDropped', function()
    local src = tonumber(source) or source
    lastTick[src] = nil
    local prefix = tostring(src) .. ':'
    for key in pairs(lastEvent) do if tostring(key):sub(1, #prefix) == prefix then lastEvent[key] = nil end end
end)
