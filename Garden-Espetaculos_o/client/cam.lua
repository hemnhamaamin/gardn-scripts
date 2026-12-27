-- ============================================================================
--  Garden-Espetaculos · câmera do palco e binóculo / stage camera and opera glasses
--  Câmera do palco: ALT na plateia durante o show. Roda do mouse aproxima, mouse
--  mexe um pouco a visão. X sai.  Binóculo: usar o item; roda aproxima, X guarda.
-- ============================================================================
local CAM = { cam = nil, venue = nil, glasses = false, fov = 40.0 }
local WHEEL_UP, WHEEL_DOWN = 0xCC1075A7, 0xFD0F0C2C
local LOOK_X, LOOK_Y = 0xA987235F, 0xD2047988
local BLOCK = { WHEEL_UP, WHEEL_DOWN, 0x07CE1E61, 0xF84FA74F, 0xAC4BD4F1, 0xB238FE0B, 0x0F39B3D4, 0xB2F377E8, 0xC7B5340A }

local function destroy()
    if CAM.cam then
        RenderScriptCams(false, true, 600, true, true, 0)
        DestroyCam(CAM.cam, false)
    end
    CAM.cam = nil
end
local function cancelBtn(on, label)
    if GetResourceState('Garden-UI') ~= 'started' then return end
    pcall(function() exports['Garden-UI']:cancel('garden_esp', on and { key = Config.Camera.ExitLabel or 'X', label = label } or nil) end)
end

-- ---------------------------------------------------------------- câmera do palco / stage camera
function ESPC.stopStageCam(venue)
    if not CAM.venue or (venue and CAM.venue ~= venue) then return end
    CAM.venue = nil
    ESPC.camVenue = nil
    destroy()
    cancelBtn(false)
    ESPC.send('overlay', false)
end
function ESPC.toggleStageCam(venue)
    if CAM.venue then ESPC.stopStageCam() return end
    if CAM.glasses then return end
    local cfg = Config.Venues[venue]
    if not cfg or not cfg.cam then return end
    local c = cfg.cam
    CAM.fov = c.fov or 42.0
    CAM.cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', c.pos.x, c.pos.y, c.pos.z, 0.0, 0.0, 0.0, CAM.fov, false, 0)
    PointCamAtCoord(CAM.cam, c.at.x, c.at.y, c.at.z)
    SetCamActive(CAM.cam, true)
    RenderScriptCams(true, true, 800, true, true, 0)
    CAM.venue, ESPC.camVenue = venue, venue
    cancelBtn(true, ESPC.T('cam_exit'))
    ESPC.send('overlay', { kind = 'stage', venue = venue })
    CreateThread(function()
        local base = GetCamRot(CAM.cam, 2)
        local yaw, pitch = 0.0, 0.0
        Wait(50)
        StopCamPointing(CAM.cam)
        SetCamRot(CAM.cam, base.x, base.y, base.z, 2)
        while CAM.venue == venue and CAM.cam do
            for _, k in ipairs(BLOCK) do DisableControlAction(0, k, true) end
            if IsDisabledControlJustPressed(0, WHEEL_UP) then CAM.fov = math.max(Config.Camera.FovMin, CAM.fov - Config.Camera.FovStep) end
            if IsDisabledControlJustPressed(0, WHEEL_DOWN) then CAM.fov = math.min(Config.Camera.FovMax, CAM.fov + Config.Camera.FovStep) end
            yaw = math.max(-18.0, math.min(18.0, yaw - GetDisabledControlNormal(0, LOOK_X) * 4.0))
            pitch = math.max(-10.0, math.min(10.0, pitch - GetDisabledControlNormal(0, LOOK_Y) * 3.0))
            SetCamRot(CAM.cam, base.x + pitch, base.y, base.z + yaw, 2)
            SetCamFov(CAM.cam, CAM.fov + 0.0)
            if IsControlJustPressed(0, Config.Camera.ExitKey) or IsDisabledControlJustPressed(0, Config.Camera.ExitKey) then ESPC.stopStageCam() break end
            Wait(0)
        end
    end)
end

-- ---------------------------------------------------------------- binóculo / opera glasses
local function stopGlasses()
    if not CAM.glasses then return end
    CAM.glasses = false
    destroy()
    cancelBtn(false)
    ESPC.send('overlay', false)
    ClearPedTasks(PlayerPedId())
end
RegisterNetEvent('esp:glasses', function()
    if CAM.glasses then stopGlasses() return end
    if CAM.venue then ESPC.stopStageCam() end
    local ped = PlayerPedId()
    if IsPedOnMount(ped) or IsPedInAnyVehicle(ped, false) then return end
    CAM.glasses, CAM.fov = true, 24.0
    local p, r = GetGameplayCamCoord(), GetGameplayCamRot(2)
    CAM.cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', p.x, p.y, p.z, r.x, r.y, r.z, CAM.fov, false, 0)
    SetCamActive(CAM.cam, true)
    RenderScriptCams(true, true, 500, true, true, 0)
    cancelBtn(true, ESPC.T('glasses_exit'))
    ESPC.send('overlay', { kind = 'glasses' })
    CreateThread(function()
        while CAM.glasses and CAM.cam do
            local me = PlayerPedId()
            if IsEntityDead(me) or IsPedRagdoll(me) or IsPedOnMount(me) then stopGlasses() break end
            for _, k in ipairs(BLOCK) do DisableControlAction(0, k, true) end
            if IsDisabledControlJustPressed(0, WHEEL_UP) then CAM.fov = math.max(Config.Camera.FovMin - 6.0, CAM.fov - Config.Camera.FovStep) end
            if IsDisabledControlJustPressed(0, WHEEL_DOWN) then CAM.fov = math.min(40.0, CAM.fov + Config.Camera.FovStep) end
            local head = GetPedBoneCoords(me, 21030, 0.0, 0.0, 0.0)
            local rot = GetGameplayCamRot(2)
            SetCamCoord(CAM.cam, head.x, head.y, head.z + 0.08)
            SetCamRot(CAM.cam, rot.x, rot.y, rot.z, 2)
            SetCamFov(CAM.cam, CAM.fov + 0.0)
            SetEntityHeading(me, rot.z)
            if IsControlJustPressed(0, Config.Camera.ExitKey) or IsDisabledControlJustPressed(0, Config.Camera.ExitKey) then stopGlasses() break end
            Wait(0)
        end
    end)
end)

-- o botãozinho de cancelar do Garden-UI / Garden-UI cancel button
AddEventHandler('garden-ui:cancelled', function(id) if id == 'garden_esp' then ESPC.stopStageCam() stopGlasses() end end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if CAM.cam then destroy() end
    cancelBtn(false)
end)
