-- Garden-Me server relay.
-- RSG Core remains responsible for the /me command.  This resource only
-- relays the sender's bubble to other clients; received bubbles are not relayed
-- again, which prevents loops between clients.
local lastRelay = {}
local MIN_INTERVAL = 500 -- milliseconds

GardenSrv.event('garden-me:relay', function(src, message)
    if not src or type(message) ~= 'string' then return end
    message = message:sub(1, 220)
    if message == '' then return end

    local now = GetGameTimer()
    if lastRelay[src] and now - lastRelay[src] < MIN_INTERVAL then return end
    lastRelay[src] = now

    for _, target in ipairs(GetPlayers()) do
        local id = tonumber(target)
        if id and id ~= src then TriggerClientEvent('garden-me:show', id, src, message) end
    end
end)

AddEventHandler('playerDropped', function()
    lastRelay[tonumber(source) or source] = nil
end)
