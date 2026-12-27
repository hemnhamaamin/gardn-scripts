-- ============================================================================
--  Garden Logs · cliente (só detecta morte e revive e avisa o servidor)
-- ============================================================================
local dead = false

local function isDeadNow(ped)
    if IsEntityDead(ped) then return true end
    local st = LocalPlayer and LocalPlayer.state
    if st and (st.isDead or st.dead) then return true end
    return false
end

CreateThread(function()
    while true do
        Wait(750)
        local ped = PlayerPedId()
        local now = isDeadNow(ped)
        if now and not dead then
            dead = true
            local killerEnt = GetPedSourceOfDeath(ped)
            local cause = GetPedCauseOfDeath(ped)
            local killerId, killerModel = nil, nil
            if killerEnt and killerEnt ~= 0 and killerEnt ~= ped then
                if IsPedAPlayer(killerEnt) then
                    killerId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(killerEnt))
                else
                    killerModel = GetEntityModel(killerEnt)
                end
            end
            local c = GetEntityCoords(ped)
            TriggerServerEvent('Garden-Logs:server:died', killerId, cause, killerModel, { x = c.x, y = c.y, z = c.z })
        elseif not now and dead then
            dead = false
            TriggerServerEvent('Garden-Logs:server:revived')
        end
    end
end)
