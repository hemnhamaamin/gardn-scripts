local pigeonGo = false
-- ============================================================================
--  Garden Correio · pombo-correio (soltar e receber)
-- ============================================================================
GCC = GCC or {}

local function loadModel(h)
    if not IsModelInCdimage(h) then return false end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h)
end

local function outdoors(ped)
    return GetInteriorFromEntity(ped) == 0 and not IsPedInAnyVehicle(ped, false)
end

local function spawnPigeon(x, y, z, h)
    local m = joaat(Config.Pigeon.Model)
    if not loadModel(m) then return nil end
    local p = CreatePed(m, x, y, z, h or 0.0, true, false, false, false)
    Citizen.InvokeNative(0x283978A15512B2FE, p, true)
    SetEntityInvincible(p, true)
    SetBlockingOfNonTemporaryEvents(p, true)
    SetModelAsNoLongerNeeded(m)
    return p
end

local function flyAway(p, from)
    if not p or not DoesEntityExist(p) then return end
    FreezeEntityPosition(p, false)
    ClearPedTasksImmediately(p)
    Citizen.InvokeNative(0xE86A537B5A3C297C, p, from or PlayerPedId()) -- TASK_FLY_AWAY
    SetTimeout(9000, function() if DoesEntityExist(p) then DeletePed(p) end end)
end

-- ---------------------------------------------------------------------------
-- usar o item: escrever a carta do pombo
-- ---------------------------------------------------------------------------
function GCC.openPigeon(replyTo, replySubject)
    if GCC.uiOpen then return end
    local ped = PlayerPedId()
    if not outdoors(ped) then return GCC.notify(GCC.T('outdoors_only'), 'error') end
    local d = lib.callback.await('gco:pigeonCheck', false)
    if not d then return end
    if #(d.contacts or {}) == 0 then return GCC.notify(GCC.T('need_contact'), 'error') end
    d.replyTo, d.replySubject = replyTo, replySubject
    d.img = Config.ImagePath
    GCC.open('pigeon', d)
    TaskStartScenarioInPlace(ped, joaat('WORLD_HUMAN_WRITE_NOTEBOOK'), -1, true, false, false, false)
    GCC.onClose = function() ClearPedTasks(PlayerPedId()) end
end
RegisterNetEvent('gco:usePigeon', function() GCC.openPigeon() end)

-- depois de enviar: o pombo sai da mão e voa
function GCC.releasePigeon()
    local ped = PlayerPedId()
    ClearPedTasks(ped)
    Wait(300)
    Citizen.InvokeNative(0xB31A277C1AC7B7FF, ped, 0, 0, joaat('KIT_EMOTE_GREET_GENTLEWAVE_1'), 1, 1, 0, 0, 0) -- aceno de despedida
    local o = GetOffsetFromEntityInWorldCoords(ped, 0.3, 0.6, 0.7)
    local p = spawnPigeon(o.x, o.y, o.z, GetEntityHeading(ped))
    if not p then return end
    Wait(250)
    flyAway(p, ped)
end

-- ---------------------------------------------------------------------------
-- chegada: o pombo pousa perto de quem recebe
-- ---------------------------------------------------------------------------
local landing = nil

-- marcação do pombo no mapa (acompanha o voo e fica onde ele pousou)
local function pigeonBlip(p)
    local B = Config.Pigeon.Blip
    if not B or B.Enabled == false or not p or not DoesEntityExist(p) then return nil end
    local blip = Citizen.InvokeNative(0x23F74C2FDA6E7C61, joaat(B.Style or 'BLIP_STYLE_OBJECTIVE'), p) -- BLIP_ADD_FOR_ENTITY
    if not blip or blip == 0 then return nil end
    SetBlipSprite(blip, joaat(B.Sprite or 'blip_scm_letter'), true)
    Citizen.InvokeNative(0x9CB1A1623062F402, blip, CreateVarString(10, 'LITERAL_STRING', GCC.T('pigeon_blip'))) -- _SET_BLIP_NAME
    if B.Pulse ~= false then BlipAddModifier(blip, joaat('BLIP_MODIFIER_PULSE_FOREVER')) end
    return blip
end

local function removePigeonBlip()
    if landing and landing.blip then
        if DoesBlipExist(landing.blip) then RemoveBlip(landing.blip) end
        landing.blip = nil
    end
end

RegisterNetEvent('gco:pigeonIncoming', function(lid)
    if landing then return TriggerServerEvent('gco:pigeonMiss', lid) end
    landing = { lid = lid }
    local wait = Config.Pigeon.WaitOutside
    GCC.notify(GCC.T('pigeon_coming', wait), 'info')
    CreateThread(function()
        local ped = PlayerPedId()
        local limit = GetGameTimer() + wait * 1000
        -- espera a pessoa sair para um lugar aberto (dá 4 s de folga para ela chegar)
        local okOut = false
        while GetGameTimer() < limit do
            if outdoors(ped) and not GCC.uiOpen then okOut = true break end
            Wait(500)
        end
        if not okOut or IsEntityDead(ped) then
            landing = nil
            return TriggerServerEvent('gco:pigeonMiss', lid)
        end
        -- nasce longe e no alto, voa até um ponto ao lado da pessoa
        local pc = GetEntityCoords(ped)
        local ang = math.rad(math.random(0, 359))
        local sx, sy = pc.x + math.cos(ang) * 45.0, pc.y + math.sin(ang) * 45.0
        local p = spawnPigeon(sx, sy, pc.z + 18.0, 0.0)
        if not p then landing = nil return TriggerServerEvent('gco:pigeonMiss', lid) end
        landing.ped = p
        landing.blip = pigeonBlip(p)
        if landing.blip then GCC.notify(GCC.T('pigeon_map'), 'info') end
        local tgt = GetOffsetFromEntityInWorldCoords(ped, 0.8, Config.Pigeon.LandDistance, 0.0)
        local okG, gz = GetGroundZFor_3dCoord(tgt.x, tgt.y, tgt.z + 2.0, false)
        local land = vector3(tgt.x, tgt.y, okG and gz or (pc.z - 1.0))
        Citizen.InvokeNative(0xD6CFC2D59DA72042, p, 1.0, land.x, land.y, land.z, false, false) -- TASK_FLY_TO_COORD
        local t = GetGameTimer() + 14000
        while DoesEntityExist(p) and #(GetEntityCoords(p) - land) > 1.5 and GetGameTimer() < t do Wait(200) end
        if not DoesEntityExist(p) then removePigeonBlip(); landing = nil return TriggerServerEvent('gco:pigeonMiss', lid) end
        -- se o voo não chegou, ele "pousa" (encosta no lugar)
        ClearPedTasksImmediately(p)
        SetEntityCoordsNoOffset(p, land.x, land.y, land.z, false, false, false)
        SetEntityHeading(p, GetHeadingFromVector_2d(pc.x - land.x, pc.y - land.y))
        FreezeEntityPosition(p, true)
        TaskStartScenarioInPlace(p, joaat('WORLD_ANIMAL_PIGEON_ON_PERCH'), -1, true, false, false, false)
        GCC.notify(GCC.T('pigeon_landed'), 'success')
        -- espera a pessoa pegar a carta (E perto dele)
        local deadline = GetGameTimer() + 90000
        while GetGameTimer() < deadline and DoesEntityExist(p) do
            Wait(0)
            local me = PlayerPedId()
            local d = #(GetEntityCoords(me) - GetEntityCoords(p))
            if d < 2.2 and not GCC.uiOpen then
                local take = false
                GCC.hint(GCC.T('take_letter'), Config.InteractLabel, function() pigeonGo = true end)
                GCC.missionHint = true
                if GCC.pressed() or pigeonGo then take = true pigeonGo = false end
                if take then
                    GCC.hint(nil)
                    GCC.missionHint = false
                    TaskTurnPedToFaceEntity(me, p, 800)
                    Wait(700)
                    TaskStartScenarioInPlace(me, joaat('WORLD_HUMAN_CROUCH_INSPECT'), 2500, true, false, false, false)
                    Wait(2300)
                    ClearPedTasks(me)
                    local ok = lib.callback.await('gco:pigeonTake', false, lid)
                    removePigeonBlip()
                    flyAway(p, me)
                    landing = nil
                    if not ok then return end
                    return
                end
            elseif GCC.missionHint and not GCC.mission then
                GCC.missionHint = false
                GCC.hint(nil)
            end
        end
        -- demorou demais: ele vai embora e tenta de novo depois
        GCC.hint(nil)
        GCC.missionHint = false
        removePigeonBlip()
        if DoesEntityExist(p) then flyAway(p) end
        GCC.notify(GCC.T('pigeon_flew'), 'info')
        landing = nil
        TriggerServerEvent('gco:pigeonMiss', lid)
    end)
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() or not landing then return end
    removePigeonBlip()
    if landing.ped and DoesEntityExist(landing.ped) then DeletePed(landing.ped) end
end)
