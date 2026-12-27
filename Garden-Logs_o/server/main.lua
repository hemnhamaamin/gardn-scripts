-- Garden Logs: bounded batches, opt-in Discord delivery and server events.
local queue, sent, failed = {}, 0, 0
local lastError = ''
local flushing = false

local function settings() return (Config and Config.Server) or {} end
local function destination()
    local s = settings()
    if type(s.BotUrl) == 'string' and s.BotUrl ~= '' then return s.BotUrl, tostring(s.BotToken or '') end
    for _, url in ipairs(s.Webhooks or {}) do
        if type(url) == 'string' and url ~= '' then return url, '' end
    end
    return nil, ''
end

local function post(url, token, payload)
    if not url or url == '' then return false end
    local headers = { ['Content-Type'] = 'application/json' }
    if token ~= '' then headers.Authorization = 'Bearer ' .. token end
    local ok = pcall(function()
        PerformHttpRequest(url, function(status)
            if status >= 200 and status < 300 then
                sent = sent + #payload.logs
            else
                failed = failed + #payload.logs
                lastError = ('HTTP %s'):format(tostring(status))
            end
            flushing = false
        end, 'POST', json.encode(payload), headers)
    end)
    if not ok then
        failed = failed + #payload.logs
        lastError = 'request failed'
        flushing = false
    end
    return ok
end

local function flush()
    if flushing or #queue == 0 then return end
    local url, token = destination()
    if not url then return end -- keep the bounded queue until delivery is configured
    flushing = true
    local batch = { logs = {} }
    while #queue > 0 and #batch.logs < (tonumber(Config.MaxBatch) or 50) do
        batch.logs[#batch.logs + 1] = table.remove(queue, 1)
    end
    if not post(url, token, batch) then
        -- Put the batch back at the front if the request could not be started.
        for i = #batch.logs, 1, -1 do table.insert(queue, 1, batch.logs[i]) end
    end
end

local function add(kind, data)
    if not Config.Auto or Config.Auto[kind] == false then return end
    data = type(data) == 'table' and data or {}
    data.kind = kind
    data.time = os.date('!%Y-%m-%dT%H:%M:%SZ')
    data.server = Config.ServerName
    queue[#queue + 1] = data
    while #queue > 500 do table.remove(queue, 1) end
    SetTimeout(tonumber(Config.FlushInterval) or 3000, flush)
end

function Log(message, data)
    add('custom', { message = tostring(message or ''), data = data })
    return true
end
function LogError(message, data)
    add('error', { message = tostring(message or ''), data = data })
    return true
end
function PlayerInfo(src)
    src = tonumber(src)
    if not src then return nil end
    local player = GardenSrv.player(src)
    local data = player and (player.PlayerData or player) or {}
    return {
        source = src,
        name = GetPlayerName(src),
        citizenid = data.citizenid,
        license = data.license,
        job = data.job,
        money = data.money,
    }
end

exports('Log', Log)
exports('LogError', LogError)
exports('PlayerInfo', PlayerInfo)

GardenSrv.command('logtest', function(src)
    if not GardenSrv.isAdmin(src, 'admin') then return GardenSrv.notify(src, 'Sem permissão.', 'error') end
    add('test', { source = src, message = 'Garden Logs test' })
    GardenSrv.notify(src, 'Test log queued.', 'success')
end, true)
GardenSrv.command('logstatus', function(src)
    if not GardenSrv.isAdmin(src, 'admin') then return GardenSrv.notify(src, 'Sem permissão.', 'error') end
    GardenSrv.notify(src, ('Queue: %d · Sent: %d · Failed: %d · Last error: %s'):format(
        #queue, sent, failed, lastError ~= '' and lastError or 'none'
    ), 'info', 7000)
end, true)

AddEventHandler('playerJoining', function()
    add('entrada', { source = tonumber(source), name = GetPlayerName(source) })
end)
AddEventHandler('playerDropped', function()
    local src = tonumber(source) or source
    add('saida', { source = src, name = GetPlayerName(src), reason = 'disconnected' })
end)
GardenSrv.event('Garden-Logs:server:died', function(src, killer, cause, model, position)
    add('morte', { source = src, killer = killer, cause = cause, model = model, position = position })
end)
GardenSrv.event('Garden-Logs:server:revived', function(src)
    add('reviver', { source = src })
end)
GardenSrv.localEvent('RSGCore:Server:OnMoneyChange', function(src, kind, amount, action, reason)
    if math.abs(tonumber(amount) or 0) >= (tonumber(Config.MoneyMin) or 50) then
        local ignored = false
        for _, ignoredReason in ipairs(Config.MoneyIgnoreReasons or {}) do
            if reason == ignoredReason then ignored = true break end
        end
        if not ignored then add('dinheiro', { source = src, type = kind, amount = amount, action = action, reason = reason }) end
    end
end)
GardenSrv.localEvent('RSGCore:Server:OnJobUpdate', function(src, job)
    add('job', { source = src, job = job })
end)
AddEventHandler('onResourceStart', function(resource)
    if Config.Auto.recursos then add('recursos', { resource = resource, action = 'started' }) end
end)
AddEventHandler('onResourceStop', function(resource)
    if Config.Auto.recursos then add('recursos', { resource = resource, action = 'stopped' }) end
end)
