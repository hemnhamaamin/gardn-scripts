-- ============================================================================
--  Garden-Ilegal · itens do laboratório clandestino (28/11) · efeitos no cliente
--  Tônico do Fôlego · Óleo de Dedos · Clorofórmio de Bolso · Láudano Caseiro
--  (Sabão de Soda fica em client/crime.lua, junto das pistas; Antídoto é só no servidor.)
--  Valores em Config.LabItems.
-- ============================================================================
local LI = Config.LabItems or {}
local function en() return GIL.lang() == 'en' end

GIL.oilUses = 0          -- furtos de bolso que ainda saem com a barra mais lenta (client/crime.lua › simpleGame)

-- Tônico do Fôlego: corre sem cansar por um tempo
local folegoTok = 0
local function folego(secs)
    folegoTok = folegoTok + 1
    local tok = folegoTok
    local fin = GetGameTimer() + (tonumber(secs) or 60) * 1000
    GIL.notify(en() and ('Your lungs open up. No tiring for %d seconds.'):format(secs) or ('O peito abre. Você não cansa por %d segundos.'):format(secs), 'success')
    CreateThread(function()
        while tok == folegoTok and GetGameTimer() < fin do
            local ped = PlayerPedId()
            pcall(function() Citizen.InvokeNative(0xC6258F41D86676E0, ped, 1, 100) end)       -- núcleo de fôlego cheio
            pcall(function() Citizen.InvokeNative(0xC3D4B754C0E86B9E, ped, 100.0) end)        -- barra de fôlego cheia
            Wait(500)
        end
        if tok == folegoTok then GIL.notify(en() and 'The tonic wore off.' or 'O efeito do tônico passou.', 'info') end
    end)
end

-- Clorofórmio de Bolso: apaga o NPC mais perto. Quem está apagado não vira testemunha.
local busy = false
local function cloro()
    if busy then return end
    local C = LI.Cloroformio or {}
    local R = C.Dist or 2.2
    local me = PlayerPedId()
    local pc = GetEntityCoords(me)
    local best, bd
    for _, ped in ipairs(GetGamePool('CPed')) do
        -- só gente comum da rua: não vale em jogador, em quem já está caído, a cavalo, nem em NPC de script (patrulha, vendedores)
        if ped ~= me and not IsPedAPlayer(ped) and IsPedHuman(ped) and not IsEntityDead(ped) and not IsPedRagdoll(ped)
            and not IsPedOnMount(ped) and not IsEntityAMissionEntity(ped) then
            local d = #(pc - GetEntityCoords(ped))
            if d <= R and (not bd or d < bd) then best, bd = ped, d end
        end
    end
    if not best then GIL.notify(en() and 'Get right next to someone first.' or 'Chegue bem perto de alguém primeiro.', 'error') return end
    busy = true
    TaskTurnPedToFaceEntity(me, best, 600)
    Wait(700)
    if not DoesEntityExist(best) or #(GetEntityCoords(me) - GetEntityCoords(best)) > R + 1.0 then
        busy = false
        GIL.notify(en() and 'They moved away.' or 'A pessoa se afastou.', 'error')
        return
    end
    if not lib.callback.await('gil:chloroUse', false) then busy = false return end
    busy = false
    local fin = GetGameTimer() + (C.Seconds or 90) * 1000
    GIL.stress(C.Stress or 2)
    GIL.notify(en() and 'Out cold. They saw nothing.' or 'Apagou. Essa pessoa não viu nada.', 'success')
    CreateThread(function()
        while GetGameTimer() < fin and DoesEntityExist(best) and not IsEntityDead(best) do
            if not NetworkHasControlOfEntity(best) then NetworkRequestControlOfEntity(best) end
            SetPedToRagdoll(best, 3000, 3000, 0, false, false, false)
            Wait(2000)
        end
    end)
end

RegisterNetEvent('gil:labFx', function(kind, v)
    if kind == 'folego' then
        folego(tonumber(v) or 60)
    elseif kind == 'oleo' then
        GIL.oilUses = math.max(GIL.oilUses or 0, tonumber(v) or 5)
        GIL.notify(en() and ('Fingers oiled: the next %d pickpockets are easier.'):format(GIL.oilUses) or ('Dedos untados: os próximos %d furtos de bolso ficam mais fáceis.'):format(GIL.oilUses), 'success')
    elseif kind == 'cloro' then
        CreateThread(cloro)
    elseif kind == 'laudano' then
        TriggerEvent('hud:client:RelieveStress', (tonumber(v) or 40) + 0.0)
        GIL.notify(en() and 'The weight lifts. Nobody would say you did anything today.' or 'O peso some. Ninguém diria que você fez algo hoje.', 'success')
    end
end)
