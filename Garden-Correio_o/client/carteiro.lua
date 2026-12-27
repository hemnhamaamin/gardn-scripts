-- ============================================================================
--  Garden Correio · trabalho de carteiro (malote, paradas, GPS)
-- ============================================================================
GCC = GCC or {}
GCC.mission = nil

local function route(on, s)
    pcall(function()
        Citizen.InvokeNative(0x6563C0B1E1E6C1CE) -- CLEAR_GPS_MULTI_ROUTE
        if on then
            Citizen.InvokeNative(0x3D3D15AF7BCAAF83, joaat('COLOR_YELLOW'), true, true) -- START_GPS_MULTI_ROUTE
            Citizen.InvokeNative(0x64C59DD6834FA942, s.x, s.y, s.z, false)              -- ADD_POINT_TO_GPS_MULTI_ROUTE
            Citizen.InvokeNative(0x4426D65E029A4DC0, true)                              -- SET_GPS_MULTI_ROUTE_RENDER
        end
    end)
end

local function bagProp(on)
    local M = GCC.mission
    if on then
        local h = joaat(Config.Carteiro.Prop)
        if not IsModelInCdimage(h) then return end
        RequestModel(h)
        local t = GetGameTimer() + 4000
        while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
        local ped = PlayerPedId()
        local c = GetEntityCoords(ped)
        local o = CreateObject(h, c.x, c.y, c.z, true, true, false, false, false)
        SetEntityCollision(o, false, false)
        AttachEntityToEntity(o, ped, GetEntityBoneIndexByName(ped, 'SKEL_Pelvis'), -0.12, 0.18, 0.05, 0.0, 90.0, 0.0, true, true, false, true, 1, true, false, false)
        SetModelAsNoLongerNeeded(h)
        if M then M.prop = o end
    elseif M and M.prop and DoesEntityExist(M.prop) then
        DeleteObject(M.prop)
        M.prop = nil
    end
end

local function hud()
    local M = GCC.mission
    if not M then return SendNUIMessage({ action = 'mission', show = false }) end
    local s = M.stops[M.index]
    local pc = GetEntityCoords(PlayerPedId())
    SendNUIMessage({ action = 'mission', show = true, index = M.index, total = #M.stops, label = s and s.label or '',
        dist = s and math.floor(#(pc - vector3(s.x, s.y, s.z))) or 0, time = math.max(0, math.floor((M.ends - GetGameTimer()) / 1000)), pay = M.pay })
end

local function setStop()
    local M = GCC.mission
    if M.blip and DoesBlipExist(M.blip) then RemoveBlip(M.blip) end
    local s = M.stops[M.index]
    if not s then return end
    M.blip = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, s.x, s.y, s.z)
    SetBlipSprite(M.blip, joaat('blip_post_office_rec'), true)
    Citizen.InvokeNative(0x9CB1A1623062F402, M.blip, s.label or 'Correio')
    route(true, s)
    M.final = s.point
    GCC.notify(GCC.T('bag_next', s.label or '?', M.index, #M.stops), 'info')
end

local function finish()
    local M = GCC.mission
    if not M then return end
    if M.blip and DoesBlipExist(M.blip) then RemoveBlip(M.blip) end
    route(false)
    bagProp(false)
    GCC.mission = nil
    GCC.missionHint = false
    GCC.hint(nil)
    hud()
end

function GCC.startMission(r)
    if GCC.mission then return end
    GCC.mission = { stops = r.stops, index = 1, pay = r.pay, ends = GetGameTimer() + (r.minutes or 30) * 60000 }
    bagProp(true)
    setStop()
end

function GCC.missionStop()
    local M = GCC.mission
    if not M or M.sending then return end
    M.sending = true
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, joaat('WORLD_HUMAN_CROUCH_INSPECT'), 2200, true, false, false, false)
    Wait(2200)
    ClearPedTasks(ped)
    local r = lib.callback.await('gco:bagStop', false, M.index)
    M.sending = false
    if not r then return end
    if r.finished then return finish() end
    M.index = r.next
    setStop()
end

-- vigia: prazo, parada nos endereços (as agências usam o botão do balcão), HUD
CreateThread(function()
    while true do
        local M = GCC.mission
        if not M then Wait(1000) else
            Wait(0)
            local ped = PlayerPedId()
            if GetGameTimer() > M.ends or IsEntityDead(ped) then
                TriggerServerEvent('gco:bagCancel')
                GCC.notify(GCC.T('bag_late'), 'error')
                finish()
            else
                local s = M.stops[M.index]
                if s and not s.point then
                    local d = #(GetEntityCoords(ped) - vector3(s.x, s.y, s.z))
                    if d < 25.0 then
                        Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, s.x, s.y, s.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.2, 1.2, 0.5, 43, 181, 216, 120, false, false, 2, false, nil, nil, false) -- DRAW_MARKER
                    end
                    if d < 2.5 and not GCC.uiOpen and not IsPedInAnyVehicle(ped, false) and not IsPedOnMount(ped) then
                        GCC.hint(GCC.T('bag_stop'), Config.InteractLabel, function() GCC.missionStop() end, s.label)
                        GCC.missionHint = true
                        if GCC.pressed() then
                            GCC.hint(nil)
                            GCC.missionStop()
                        end
                    elseif GCC.missionHint then
                        GCC.missionHint = false
                        GCC.hint(nil)
                    end
                end
                if GetGameTimer() > (M.hudAt or 0) then M.hudAt = GetGameTimer() + 1000 hud() end
            end
        end
    end
end)

RegisterCommand('largarmalote', function()
    if not GCC.mission then return end
    TriggerServerEvent('gco:bagCancel')
    GCC.notify(GCC.T('bag_cancel'), 'info')
    finish()
end, false)

AddEventHandler('onResourceStop', function(r)
    if r == GetCurrentResourceName() and GCC.mission then
        if GCC.mission.prop and DoesEntityExist(GCC.mission.prop) then DeleteObject(GCC.mission.prop) end
        route(false)
    end
end)
