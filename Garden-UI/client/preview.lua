-- ============================================================================
--  Garden-UI · prévia 3D padrão para TODAS as lojas
--  O prop aparece flutuando um pouco acima do ponto escolhido (balcão, mesa...)
--  e gira sozinho devagar, com um leve sobe e desce. Câmera um pouco de cima.
--  exports['Garden-UI']:preview3d({ model = 'p_x', at = {x,y,z,h}, lift = 0.15, spin = 35 }) -> true/false
--  exports['Garden-UI']:previewRotate(graus)   exports['Garden-UI']:previewStop()
--  exports['Garden-UI']:previewActive()
-- ============================================================================
local PV = { obj = nil, cam = nil, head = 0.0, model = nil, run = 0 }

local function loadModel(m)
    local h = type(m) == 'string' and joaat(m) or m
    if not h or not IsModelInCdimage(h) then return nil end
    RequestModel(h, false)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h) and h or nil
end

-- noite = hora do jogo (Garden-Clima se estiver ligado; senão o relógio do jogo)
local function isNight()
    local h
    if GetResourceState('Garden-Clima') == 'started' then
        local ok, t = pcall(function() return exports['Garden-Clima']:getTime() end)
        if ok and type(t) == 'table' then h = tonumber(t.hour) end
    end
    h = h or GetClockHours()
    return h >= 19 or h < 6
end

local function stop()
    PV.run = PV.run + 1
    if PV.obj and DoesEntityExist(PV.obj) then SetEntityAsMissionEntity(PV.obj, true, true) DeleteObject(PV.obj) end
    PV.obj, PV.model = nil, nil
    if PV.cam then RenderScriptCams(false, true, 400, true, true) DestroyCam(PV.cam, false) PV.cam = nil end
    LocalPlayer.state:set('gardenPreview', false, false)
end

local function show(o)
    o = type(o) == 'table' and o or {}
    local p = o.at
    if type(p) ~= 'table' or not tonumber(p.x) or type(o.model) ~= 'string' or o.model == '' then stop() return false end
    local h = loadModel(o.model)
    if not h then stop() return false end
    if PV.obj and DoesEntityExist(PV.obj) then DeleteObject(PV.obj) end
    PV.run = PV.run + 1
    local run = PV.run

    local mn, mx = GetModelDimensions(h)
    local size = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z, 0.15)
    -- flutua: a base do prop fica um pouco acima do ponto marcado
    local lift = tonumber(o.lift) or (0.12 + size * 0.15)
    local x, y = p.x + 0.0, p.y + 0.0
    local baseZ = p.z + lift - mn.z
    -- muitos props têm a origem num canto: gira em volta do MEIO do modelo, não da origem
    local ox, oy = (mn.x + mx.x) / 2.0, (mn.y + mx.y) / 2.0
    local function at(hd)
        local r = math.rad(hd)
        local c, s = math.cos(r), math.sin(r)
        return x - (ox * c - oy * s), y - (ox * s + oy * c)
    end
    PV.head = (tonumber(p.h) or 0.0) + 0.0
    local sx, sy = at(PV.head)
    local ob = CreateObject(h, sx, sy, baseZ, false, false, false, false, false)
    SetEntityCollision(ob, false, false)
    FreezeEntityPosition(ob, true)
    SetEntityHeading(ob, PV.head)
    SetModelAsNoLongerNeeded(h)
    PV.obj, PV.model = ob, o.model

    -- câmera: do lado de onde o jogador está, um pouco de cima (~32°)
    local cz = baseZ + (mn.z + mx.z) / 2.0
    local pc = GetEntityCoords(PlayerPedId())
    local dx, dy = pc.x - x, pc.y - y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.01 then dx, dy, len = 0.0, 1.0, 1.0 end
    local dist = math.max(0.6, size * (tonumber(o.zoom) or 2.3))
    local pitch = math.rad(tonumber(o.pitch) or 32.0)
    local hd, vd = dist * math.cos(pitch), dist * math.sin(pitch)
    local cx, cy = x + dx / len * hd, y + dy / len * hd
    if not PV.cam then
        PV.cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
        SetCamFov(PV.cam, 40.0)
        SetCamCoord(PV.cam, cx, cy, cz + vd)
        PointCamAtCoord(PV.cam, x, y, cz)
        RenderScriptCams(true, true, 500, true, true)
    else
        SetCamCoord(PV.cam, cx, cy, cz + vd)
        PointCamAtCoord(PV.cam, x, y, cz)
    end
    LocalPlayer.state:set('gardenPreview', true, false)

    -- gira sozinho + leve sobe e desce
    local spin = tonumber(o.spin) or 35.0
    local bob = tonumber(o.bob) or math.min(0.03, size * 0.06)
    -- à noite: luz quente de baixo pra cima (só enquanto a prévia está aberta; a hora é checada a cada 5 s)
    local useLight = o.light ~= false
    local night, nextCheck = useLight and isNight(), GetGameTimer() + 5000
    local lx, ly = x + dx / len * size * 0.35, y + dy / len * size * 0.35
    local lz = p.z + 0.02
    local lr = math.max(0.8, size * 2.2)
    CreateThread(function()
        local t0, last = GetGameTimer(), GetGameTimer()
        while PV.run == run and PV.obj == ob and DoesEntityExist(ob) do
            local now = GetGameTimer()
            if useLight and now > nextCheck then night, nextCheck = isNight(), now + 5000 end
            if night then Citizen.InvokeNative(0xD2D9E04C0DF927F4, lx, ly, lz, 255, 214, 160, lr, 6.0) end -- DRAW_LIGHT_WITH_RANGE
            PV.head = (PV.head + spin * (now - last) / 1000.0) % 360.0
            last = now
            SetEntityHeading(ob, PV.head)
            local px, py = at(PV.head)
            SetEntityCoordsNoOffset(ob, px, py, baseZ + math.sin((now - t0) / 650.0) * bob, false, false, false)
            Wait(0)
        end
    end)
    return true
end

local function rotate(deg)
    if PV.obj and DoesEntityExist(PV.obj) then PV.head = (PV.head + (tonumber(deg) or 0.0)) % 360.0 end
end

GardenPreview = { show = show, rotate = rotate, stop = stop }
if GetCurrentResourceName() == 'Garden-UI' then
    exports('preview3d', show)
    exports('previewRotate', rotate)
    exports('previewStop', stop)
    exports('previewActive', function() return PV.obj ~= nil end)
    AddEventHandler('onResourceStop', function(r) if r == 'Garden-UI' then stop() end end)
end
