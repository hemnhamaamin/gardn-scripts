-- ============================================================================
--  Garden Foto · lugares padrão / standard places
--   Um clique: o personagem vai escondido até o lugar e a câmera fica posicionada,
--   com hora e clima fixos, para fotos sempre iguais (ex.: comparar pacotes de textura).
--   One click: the character goes there hidden and the camera is placed,
--   with fixed time and weather, for matching photos (e.g. comparing texture packs).
-- ============================================================================
local KVP_FIX = 'gfo:lugares_aj'
local LG = { back = nil, cur = nil, busy = false }

local function byId(id)
    for _, p in ipairs(Config.Lugares or {}) do if p.id == id then return p end end
end

local function groundAt(x, y, zHint)
    for _, z in ipairs({ zHint + 60.0, zHint + 200.0, 1000.0 }) do
        local ok, gz = GetGroundZFor_3dCoord(x, y, z, false)
        if ok and gz and gz ~= 0.0 then return gz end
    end
    return zHint
end

local function yawTo(dx, dy) return math.deg(math.atan(-dx, dy)) end

local function placeCam(pos, pitch, yaw, fov)
    local C = GFO.cam
    if not C or not C.cam then return end
    GFO.switchMode('free')
    C.tpos, C.pos = pos, pos
    C.tpitch, C.pitch = pitch, pitch
    C.tyaw, C.yaw = yaw, yaw
    C.tfov, C.fov = fov, fov
    GFO.set('roll', 0.0)
    GFO.set('fov', fov)
    GFO.set('lookMe', false)
end

local function moveMe(pos)
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, false)
    SetEntityCoordsNoOffset(ped, pos.x, pos.y, pos.z, false, false, false)
    if GFO.st.freezeMe then FreezeEntityPosition(ped, true) end
end

local function go(id)
    local p = byId(id)
    if not p or LG.busy or not GFO.on then return false end
    LG.busy = true
    CreateThread(function()
        local ped = PlayerPedId()
        if not LG.back then LG.back = { c = GetEntityCoords(ped), h = GetEntityHeading(ped) } end
        DoScreenFadeOut(300) Wait(320)
        local a = p.anchor
        moveMe(vector3(a.x, a.y, a.z + 1.0))
        local cx, cy = a.x + (p.cam[1] or 0.0), a.y + (p.cam[2] or 0.0)
        RequestCollisionAtCoord(a.x, a.y, a.z)
        RequestCollisionAtCoord(cx, cy, a.z)
        Citizen.InvokeNative(0x25F6EF88664540E2, cx, cy, a.z, 0.0, 0.0, 0.0) -- SET_FOCUS_POS_AND_VEL
        local t = GetGameTimer() + 6000
        while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < t do Wait(50) end
        Wait(400)
        local gz = groundAt(a.x, a.y, a.z)
        moveMe(vector3(a.x, a.y, gz + 0.05))

        local fix = (GFO.kget(KVP_FIX, {}) or {})[id]
        if fix then
            placeCam(vector3(fix.x, fix.y, fix.z), fix.p, fix.w, fix.f)
        else
            local cz = groundAt(cx, cy, gz) + (p.cam[3] or 20.0)
            local yaw = yawTo((p.aim[1] or 0.0) - (p.cam[1] or 0.0), (p.aim[2] or 100.0) - (p.cam[2] or 0.0))
            placeCam(vector3(cx, cy, cz), p.pitch or -8.0, yaw, GFO.mmToFov(p.mm or 24))
        end
        GFO.set('hideMe', true)
        GFO.set('hideOthers', true)
        GFO.set('hour', p.hour or 12) GFO.set('minute', 0) GFO.set('timeOn', true)
        GFO.set('weather', p.weather or 'SUNNY') GFO.set('weatherOn', true)
        GFO.set('clearAir', true)
        LG.cur = id
        GFO.placeId = id
        Wait(600)
        DoScreenFadeIn(400)
        LG.busy = false
        GFO.nui('place', { cur = id, fixed = fix ~= nil })
    end)
    return true
end

local function back()
    if not LG.back then return false end
    local b = LG.back
    LG.back, LG.cur = nil, nil
    GFO.placeId = nil
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, false)
    SetEntityCoordsNoOffset(ped, b.c.x, b.c.y, b.c.z, false, false, false)
    SetEntityHeading(ped, b.h)
    if GFO.on and GFO.st.freezeMe then FreezeEntityPosition(ped, true) end
    ClearFocus()
    return true
end

-- dados para a tela / data for the window
local baseLook = GFO.lookData
GFO.lookData = function()
    local L = baseLook()
    local fx = GFO.kget(KVP_FIX, {}) or {}
    L.places = {}
    for _, p in ipairs(Config.Lugares or {}) do
        L.places[#L.places + 1] = { id = p.id, label = LL(p.label, GFO.lang()), hour = p.hour, weather = p.weather, mm = p.mm, fixed = fx[p.id] ~= nil }
    end
    L.placeCur = LG.cur
    return L
end

local A = GFO.ui
A.placeGo = function(d) return { ok = go(tostring(d.id or '')) } end
A.placeBack = function() return { ok = back() } end
A.placeSave = function()
    local C = GFO.cam
    if not LG.cur or not C or not C.tpos then return { ok = false } end
    local fx = GFO.kget(KVP_FIX, {}) or {}
    fx[LG.cur] = { x = C.tpos.x, y = C.tpos.y, z = C.tpos.z, p = C.tpitch, w = C.tyaw, f = GFO.st.fov }
    GFO.kput(KVP_FIX, fx)
    return { ok = true, data = GFO.lookData() }
end
A.placeReset = function()
    if not LG.cur then return { ok = false } end
    local fx = GFO.kget(KVP_FIX, {}) or {}
    fx[LG.cur] = nil
    GFO.kput(KVP_FIX, fx)
    go(LG.cur)
    return { ok = true, data = GFO.lookData() }
end

-- fechou o Modo Foto: volta para onde estava / closed photo mode: go back
GFO.on_('close', function() if LG.back then SetTimeout(200, back) end end)

-- aviso de foto salva no PC / saved-to-PC notice
RegisterNetEvent('gfo:saved', function(ok, info)
    if ok then GFO.notify((GFO.lang() == 'pt' and 'Foto salva: ' or 'Photo saved: ') .. tostring(info), 'success')
    else GFO.notify((GFO.lang() == 'pt' and 'Não salvou. Confira a pasta: ' or 'Not saved. Check the folder: ') .. tostring(info), 'error') end
end)
