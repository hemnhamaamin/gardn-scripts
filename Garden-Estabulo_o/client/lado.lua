-- ============================================================================
--  Garden-Estabulo · /lado · montaria de lado (sidesaddle) · 06/12
--  Em cima do cavalo, /lado liga e desliga o assento de lado (as duas pernas
--  do mesmo lado, como as damas montavam em 1888). Usa as animações do próprio
--  jogo (veh_horseback@seat_rear@female) e acompanha o passo do cavalo:
--  parado, meio galope e galope, subida, descida e curvas.
--  /lado            liga/desliga (lado esquerdo, o tradicional)
--  /lado direita    liga do lado direito · /lado esquerda volta para o esquerdo
--  Sidesaddle riding: /lado toggles it, /lado right|left picks the side.
-- ============================================================================
local KVP = 'garden_lado'
local side = GetResourceKvpString(KVP)            -- nil = desligado · 'left' | 'right'
if side ~= 'left' and side ~= 'right' then side = nil end
local playing                                     -- dict|clip que está tocando
local FLAGS = 17                                  -- repete e mantém o corpo preso à sela

local function en() return GES.en and GES.en() end
local function say(pt, en_, kind) GES.notify(en() and en_ or pt, kind or 'inform') end

local function fullyMounted(ped)
    return IsPedOnMount(ped) and Citizen.InvokeNative(0x95CBC65780DE7EB1, ped, false)   -- _IS_PED_FULLY_ON_MOUNT
end

local function loadDict(d)
    if not DoesAnimDictExist(d) then return false end
    if HasAnimDictLoaded(d) then return true end
    RequestAnimDict(d)
    local t = GetGameTimer() + 1500
    while not HasAnimDictLoaded(d) and GetGameTimer() < t do Wait(10) end
    return HasAnimDictLoaded(d)
end

-- escolhe dicionário e clipe pelo movimento do cavalo, com recuo para o que existir
-- 06/12 · na garupa vale a escolha do ALT (normal ou de lado); na sela vale o /lado
GES.garupaLado = nil                              -- nil = sentado normal · 'left' | 'right'
local function isPassenger(ped, mount)
    local r = Citizen.InvokeNative(0xB676EFDA03DADA52, mount, false)   -- _GET_RIDER_OF_MOUNT
    return r and r ~= 0 and r ~= ped
end
local function effSide(ped, mount)
    if isPassenger(ped, mount) then return GES.garupaLado end
    return side
end

local function pick(mount, side)
    local v = GetEntitySpeedVector(mount, true)           -- x lado · y frente · z sobe/desce
    local gait = (v.y < 0.6) and 'idle' or ((v.y < 7.0) and 'canter' or 'gallop')
    local slope = (v.z > 0.6 and '@slope@up') or (v.z < -0.6 and '@slope@down') or ''
    local clip = 'move'
    if gait == 'idle' then clip = 'idle'
    elseif v.x > 1.2 then clip = 'turn_r2' elseif v.x < -1.2 then clip = 'turn_l2' end
    local base = ('veh_horseback@seat_rear@female@%s@normal@'):format(side)
    local tries = { { base .. gait .. slope, clip }, { base .. gait, clip }, { base .. gait, gait == 'idle' and 'idle' or 'move' }, { base .. 'idle', 'idle' } }
    for _, t in ipairs(tries) do
        if loadDict(t[1]) then return t[1], t[2] end
    end
end

local function stop()
    if playing then
        local ped = PlayerPedId()
        StopAnimTask(ped, playing[1], playing[2], 1.0)
        playing = nil
    end
end

CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local mount = fullyMounted(ped) and not IsEntityDead(ped) and GetMount(ped) or nil
        local s = (mount and mount ~= 0) and effSide(ped, mount) or nil
        if s then
            sleep = 120
            do
                local d, c = pick(mount, s)
                if d and (not playing or playing[1] ~= d or playing[2] ~= c or not IsEntityPlayingAnim(ped, d, c, 3)) then
                    if playing and (playing[1] ~= d or playing[2] ~= c) then StopAnimTask(ped, playing[1], playing[2], 1.0) end
                    TaskPlayAnim(ped, d, c, 2.0, 2.0, -1, FLAGS, 0.0, false, false, false, '', false)
                    playing = { d, c }
                end
            end
        elseif playing then
            stop()
        end
        Wait(sleep)
    end
end)

RegisterCommand('lado', function(_, args)
    local a = (args[1] or ''):lower()
    local want
    if a == 'direita' or a == 'direito' or a == 'right' or a == 'd' or a == 'r' then want = 'right'
    elseif a == 'esquerda' or a == 'esquerdo' or a == 'left' or a == 'e' or a == 'l' then want = 'left' end
    if want then side = want
    elseif side then side = nil
    else side = 'left' end
    stop()
    if side then
        SetResourceKvp(KVP, side)
        local lado = side == 'left' and (en() and 'left' or 'esquerdo') or (en() and 'right' or 'direito')
        say(('Montaria de lado ligada (lado %s). /lado de novo desliga.'):format(lado), ('Sidesaddle on (%s side). /lado again turns it off.'):format(lado), 'success')
        if not IsPedOnMount(PlayerPedId()) then say('Vale quando você subir no cavalo.', 'It starts when you get on a horse.') end
    else
        DeleteResourceKvp(KVP)
        say('Montaria de lado desligada.', 'Sidesaddle off.')
    end
end, false)
TriggerEvent('chat:addSuggestion', '/lado', 'Montar de lado no cavalo (liga/desliga) · Sidesaddle (toggle)', { { name = 'lado', help = 'esquerda | direita (opcional)' } })

AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then stop() end end)
