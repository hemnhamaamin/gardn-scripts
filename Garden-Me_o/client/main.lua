---------------------------------------------------------------------------
-- Garden-Me · balão flutuante do /me (Garden UI)
-- O rsg-core manda 'RSGCore:Command:ShowMe3D'; o texto antigo dele é desligado pelo state gardenMe.
---------------------------------------------------------------------------
LocalPlayer.state:set('gardenMe', true, false)

local Bubbles = {}   -- [id] = { player, msg, untilT }
local nextId = 0
local running = false

local function headPos(ped)
    local bone = GetEntityBoneIndexByName(ped, 'skel_head')
    local c = (bone and bone ~= -1) and GetWorldPositionOfEntityBone(ped, bone) or GetEntityCoords(ped) + vector3(0.0, 0.0, 0.7)
    return c + vector3(0.0, 0.0, Config.HeadOffset)
end

local function loop()
    if running then return end
    running = true
    CreateThread(function()
        while next(Bubbles) do
            local now = GetGameTimer()
            local me = PlayerPedId()
            local myPos = GetEntityCoords(me)
            local out, per = {}, {}
            for id, b in pairs(Bubbles) do
                if now > b.untilT then
                    Bubbles[id] = nil
                else
                    local ped = GetPlayerPed(b.player)
                    if ped and ped ~= 0 and DoesEntityExist(ped) and (ped ~= me or Config.ShowSelf) then
                        local hp = headPos(ped)
                        local d = #(hp - myPos)
                        local visible = d <= Config.Distance and (ped == me or not Config.NeedSight or HasEntityClearLosToEntity(me, ped, 17))
                        if visible then
                            local on, sx, sy = GetScreenCoordFromWorldCoord(hp.x, hp.y, hp.z)
                            if on then
                                per[b.player] = (per[b.player] or 0) + 1
                                out[#out + 1] = { id = id, x = sx, y = sy, msg = b.msg, d = d, left = b.untilT - now, start = b.start }
                            end
                        end
                    end
                end
            end
            SendNUIMessage({ action = 'frame', list = out })
            Wait(0)
        end
        SendNUIMessage({ action = 'frame', list = {} })
        running = false
    end)
end

-- o rsg-core só manda pra quem está a 20 m na hora; quem chega depois recebe pelo Garden-Me (raio maior)
local seen = {}   -- [sender..msg] = hora, evita balão repetido
local function showBubble(senderId, msg, relay)
    msg = tostring(msg or ''):sub(1, 220)
    local key = tostring(senderId) .. '|' .. msg
    local now0 = GetGameTimer()
    if seen[key] and now0 - seen[key] < 3000 then return end
    seen[key] = now0
    for k, t in pairs(seen) do if now0 - t > 10000 then seen[k] = nil end end
    if relay and senderId == GetPlayerServerId(PlayerId()) then TriggerServerEvent('garden-me:relay', msg) end
    local player = GetPlayerFromServerId(senderId)
    if player == -1 then return end
    -- morto ou desacordado não pensa em voz alta: o balão não aparece para ninguém
    local ped = GetPlayerPed(player)
    if Player(senderId).state.gardenDown or (ped ~= 0 and IsEntityDead(ped)) then
        if player == PlayerId() then
            TriggerEvent('ox_lib:notify', { description = Config.Language == 'en' and 'You cannot use /me while unconscious.' or 'Você não pode usar o /me desacordado.', type = 'error' })
        end
        return
    end
    -- limita balões por pessoa (some o mais antigo)
    local mine = {}
    for id, b in pairs(Bubbles) do if b.player == player then mine[#mine + 1] = { id = id, t = b.start } end end
    table.sort(mine, function(a, z) return a.t < z.t end)
    while #mine >= Config.MaxPerPlayer do Bubbles[table.remove(mine, 1).id] = nil end
    nextId = nextId + 1
    local now = GetGameTimer()
    Bubbles[nextId] = { player = player, msg = msg, untilT = now + Config.Duration, start = now }
    loop()
end

RegisterNetEvent('RSGCore:Command:ShowMe3D', function(senderId, msg) showBubble(senderId, msg, true) end)
RegisterNetEvent('garden-me:show', function(senderId, msg) showBubble(senderId, msg, false) end)

CreateThread(function()
    Wait(1000)
    SendNUIMessage({ action = 'config', lang = Config.Language, duration = Config.Duration })
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then LocalPlayer.state:set('gardenMe', false, false) end
end)
