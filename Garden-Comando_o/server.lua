-- Garden-Comando server-side suggestion registry.
-- The shipped client executes commands locally and filters Config.Player.  This
-- registry also lets other Garden resources publish validated suggestions and
-- query the same resource/job filtering without sending chat messages.
local registered = {}

local function resourceStarted(name)
    if not name or name == '' then return true end
    if GetResourceState(name) == 'started' then return true end
    for i = 0, GetNumResources() - 1 do
        local resource = GetResourceByFindIndex(i)
        if resource and resource:sub(1, #name) == name and GetResourceState(resource) == 'started' then return true end
    end
    return false
end

local function jobOf(src)
    local player = GardenSrv.player(src)
    local data = player and (player.PlayerData or player) or {}
    return data.job and data.job.name or nil
end

local function allowed(entry, src)
    if not entry or type(entry.cmd) ~= 'string' or entry.cmd == '' then return false end
    if not resourceStarted(entry.res) then return false end
    if type(entry.jobs) == 'table' and #entry.jobs > 0 then
        local job = jobOf(src)
        for _, allowedJob in ipairs(entry.jobs) do if job == allowedJob then return true end end
        return false
    end
    return true
end

local function cleanEntry(entry)
    if type(entry) ~= 'table' or type(entry.cmd) ~= 'string' then return nil end
    local cmd = entry.cmd:gsub('^/+', ''):sub(1, 40)
    if cmd == '' or cmd:find('%s') then return nil end
    return {
        cmd = cmd,
        res = entry.res,
        pt = tostring(entry.pt or ''),
        en = tostring(entry.en or ''),
        jobs = type(entry.jobs) == 'table' and GardenSrv.copy(entry.jobs) or nil,
    }
end

GardenSrv.event('garden-comando:register', function(src, entry)
    if not src or not GardenSrv.isAdmin(src, 'admin') then return end
    local clean = cleanEntry(entry)
    if not clean then return end
    registered[clean.cmd] = clean
end)

GardenSrv.event('garden-comando:unregister', function(src, command)
    if not src or not GardenSrv.isAdmin(src, 'admin') then return end
    registered[tostring(command or ''):gsub('^/+', '')] = nil
end)

local function getCommands(src)
    src = tonumber(src)
    local out, seen = {}, {}
    local function add(entry)
        if not entry or seen[entry.cmd] or not allowed(entry, src) then return end
        seen[entry.cmd] = true
        out[#out + 1] = entry
    end
    for _, entry in ipairs(Config.Player or {}) do add(entry) end
    for _, entry in pairs(registered) do add(entry) end
    return out
end

GardenSrv.callback('garden-comando:list', function(src) return getCommands(src) end)
exports('GetCommands', getCommands)

AddEventHandler('onResourceStop', function(resource)
    for key, entry in pairs(registered) do if entry.res == resource then registered[key] = nil end end
end)
