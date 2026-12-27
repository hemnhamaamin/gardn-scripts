-- ============================================================================
--  Garden Ultimate · Animações, attach, câmera, mundo, IMAP, interiores,
--  AMV e teste de teclas
-- ============================================================================
local K = GU.K
local N = GU.N

-- ============================================================================
-- ANIMAÇÕES
-- ============================================================================
local AN = { testPeds = {} }

local function targets(where)
    if where == "test" and #AN.testPeds > 0 then
        local out = {}
        for _, p in ipairs(AN.testPeds) do if DoesEntityExist(p) then out[#out + 1] = p end end
        if #out > 0 then return out end
    end
    return { PlayerPedId() }
end

local function playOn(ped, d)
    ClearPedTasksImmediately(ped, false, false)
    if d.type == "emote" then
        local cat = math.tointeger(tonumber(d.category) or 1) or 1
        N(0xB31A277C1AC7B7FF, ped, cat, 2, GetHashKey(d.name or ""), 0, 0, 0, 0, 0) -- _TASK_EMOTE
    elseif d.type == "scenario" then
        local cond = (d.cond and d.cond ~= "") and GetHashKey(d.cond) or 0
        TaskStartScenarioInPlaceHash(ped, GetHashKey(d.name or ""), -1, true, cond, GetEntityHeading(ped), false)
    elseif d.type == "dict" then
        if not GU.loadDict(d.dict) then return false end
        TaskPlayAnim(ped, d.dict, d.name, (tonumber(d.blendIn) or 8.0) + 0.0, (tonumber(d.blendOut) or -8.0) + 0.0,
            math.tointeger(tonumber(d.duration) or -1) or -1, math.tointeger(tonumber(d.flag) or 1) or 1,
            0.0, false, 0, false, "", false)
        if d.speed and tonumber(d.speed) ~= 1.0 then
            Wait(50)
            N(0xEAA885BA3CEA4E4A, ped, d.dict, d.name, (tonumber(d.speed) or 1.0) + 0.0) -- _SET_ENTITY_ANIM_SPEED
        end
    end
    return true
end

GU.cb("anim:play", function(d)
    local ok = true
    for _, ped in ipairs(targets(d.target)) do ok = playOn(ped, d) and ok end
    return { ok = ok }
end)

GU.cb("anim:stop", function(d)
    for _, ped in ipairs(targets(d.target)) do ClearPedTasksImmediately(ped, false, false) end
    return { ok = true }
end)

local function clearTestPeds()
    for _, p in ipairs(AN.testPeds) do if DoesEntityExist(p) then DeletePed(p) end end
    AN.testPeds = {}
end

GU.cb("anim:testPeds", function(d)
    clearTestPeds()
    if not d.on then return { ok = true } end
    local ped = PlayerPedId()
    local list = Config.TestPeds or { { model = "mp_male", outfit = 0 }, { model = "mp_female", outfit = 0 } }
    for i, t in ipairs(list) do
        local model = GU.loadModel(t.model)
        if model then
            local side = (i == 1) and -1.2 or 1.2
            local off = GetOffsetFromEntityInWorldCoords(ped, side, 2.5, 0.0)
            local p = CreatePed(model, off.x, off.y, off.z + 0.5, (GetEntityHeading(ped) + 180.0) % 360.0, false, false, false, false)
            local limit = GetGameTimer() + 3000
            while not N(0xA0BC8FAED8CFEB3C, p) and GetGameTimer() < limit do Wait(0) end -- IS_PED_READY_TO_RENDER
            if t.outfit and t.outfit >= 0 then
                N(0x77FF8D35EEC6BBC4, p, t.outfit, false) -- _EQUIP_META_PED_OUTFIT_PRESET
            else
                N(0x283978A15512B2FE, p, true) -- roupa aleatória
            end
            SetBlockingOfNonTemporaryEvents(p, true)
            SetEntityInvincible(p, true)
            SetModelAsNoLongerNeeded(model)
            GU.settle(p)
            AN.testPeds[#AN.testPeds + 1] = p
        end
    end
    return { ok = true, count = #AN.testPeds }
end)

-- ============================================================================
-- ATTACH (prop preso num osso)
-- ============================================================================
local AT = { obj = 0, ped = 0, cfg = {}, helper = 0, gizmo = false, gizmoNext = 0, cam = nil, camView = "front", camDist = 1.2 }

local function boneIndex()
    local b = GetEntityBoneIndexByName(AT.ped, AT.cfg.bone or "SKEL_R_Hand")
    if b == -1 then b = 0 end
    return b
end

local function attachApply()
    local c = AT.cfg
    if AT.obj == 0 or not DoesEntityExist(AT.obj) or not DoesEntityExist(AT.ped) then return end
    local bone = boneIndex()
    AttachEntityToEntity(AT.obj, AT.ped, bone, (tonumber(c.x) or 0.0) + 0.0, (tonumber(c.y) or 0.0) + 0.0, (tonumber(c.z) or 0.0) + 0.0,
        (tonumber(c.rx) or 0.0) + 0.0, (tonumber(c.ry) or 0.0) + 0.0, (tonumber(c.rz) or 0.0) + 0.0, false, false, false, false, 2, true, false, false)
    -- ajudante invisível preso no mesmo osso sem deslocamento: dá os eixos do osso para o gizmo
    if AT.helper ~= 0 and DoesEntityExist(AT.helper) then
        AttachEntityToEntity(AT.helper, AT.ped, bone, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false, false, false, false, 2, true, false, false)
    end
    return bone
end

local function camStop()
    if AT.cam then
        RenderScriptCams(false, true, 300, true, true, 0)
        DestroyCam(AT.cam, false)
        AT.cam = nil
    end
end

local function attachClear()
    for _, e in ipairs({ AT.obj, AT.helper }) do
        if e ~= 0 and DoesEntityExist(e) then
            DetachEntity(e, true, false)
            SetEntityAsMissionEntity(e, true, true)
            DeleteEntity(e)
        end
    end
    AT.obj, AT.helper = 0, 0
    camStop()
    if AT.gizmo then AT.gizmo = false; GU.nui("gizmo", { on = false }) end
end

GU.cb("attach:start", function(d)
    local keepCam = AT.cam ~= nil
    local keepGizmo = AT.gizmo
    attachClear()
    AT.cfg = d
    local t = targets(d.target)
    AT.ped = t[1]
    local model = GU.loadModel(d.model)
    if not model then return { ok = false, err = "invalid_model" } end
    local c = GetEntityCoords(AT.ped)
    AT.obj = CreateObjectNoOffset(model, c.x, c.y, c.z, false, false, false, false)
    SetEntityCollision(AT.obj, false, false)
    SetModelAsNoLongerNeeded(model)
    local hm = GU.loadModel("p_bottlebeer01x")
    if hm then
        AT.helper = CreateObjectNoOffset(hm, c.x, c.y, c.z, false, false, false, false)
        SetEntityVisible(AT.helper, false)
        SetEntityCollision(AT.helper, false, false)
    end
    local bone = attachApply()
    AT.gizmo = keepGizmo
    if keepCam then AT.camOn = true end
    return { ok = true, boneIndex = bone }
end)

GU.cb("attach:update", function(d)
    for k, v in pairs(d) do AT.cfg[k] = v end
    local bone = attachApply()
    return { ok = true, boneIndex = bone }
end)

-- arrastar pelo gizmo: soma um pouco em um eixo (posição em metros, rotação em graus)
GU.cb("attach:nudge", function(d)
    local c = AT.cfg
    local k = d.key
    if k == "x" or k == "y" or k == "z" or k == "rx" or k == "ry" or k == "rz" then
        local v = (tonumber(c[k]) or 0.0) + (tonumber(d.delta) or 0.0)
        if k:sub(1, 1) == "r" then
            v = ((v + 180.0) % 360.0) - 180.0
            c[k] = GU.round(v, 2)
        else
            c[k] = GU.round(v, 4)
        end
        attachApply()
    end
    return { ok = true, cfg = { x = c.x, y = c.y, z = c.z, rx = c.rx, ry = c.ry, rz = c.rz } }
end)

GU.cb("attach:gizmo", function(d)
    AT.gizmo = d.on and true or false
    if not AT.gizmo then GU.nui("gizmo", { on = false }) end
    return { ok = true }
end)

-- câmera de perto olhando para o osso
local CAM_VIEWS = {
    front = function(d) return vector3(0.0, d, 0.15) end,
    right = function(d) return vector3(d, 0.0, 0.15) end,
    left = function(d) return vector3(-d, 0.0, 0.15) end,
    back = function(d) return vector3(0.0, -d, 0.15) end,
    top = function(d) return vector3(0.15, 0.2, d) end,
}

local function camUpdate()
    if not AT.cam or not DoesEntityExist(AT.ped) or AT.obj == 0 then return end
    local target = GetEntityCoords(AT.obj)
    local off = (CAM_VIEWS[AT.camView] or CAM_VIEWS.front)(AT.camDist)
    local h = math.rad(GetEntityHeading(AT.ped))
    local cs, sn = math.cos(h), math.sin(h)
    -- gira o deslocamento com o heading do ped
    local wx = off.x * cs - off.y * sn
    local wy = off.x * sn + off.y * cs
    local pos = target + vector3(wx, wy, off.z)
    SetCamCoord(AT.cam, pos.x, pos.y, pos.z)
    PointCamAtCoord(AT.cam, target.x, target.y, target.z)
end

GU.cb("attach:cam", function(d)
    if d.view then AT.camView = d.view end
    if d.dist then AT.camDist = math.max(0.3, math.min(6.0, tonumber(d.dist) or AT.camDist)) end
    if d.on == false then camStop(); return { ok = true } end
    if AT.obj == 0 then return { ok = false, err = "no_prop" } end
    if not AT.cam then
        if GU.freecam then GU.freecamStop(); ClearFocus() end
        AT.cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 40.0, false, 0)
        SetCamActive(AT.cam, true)
        RenderScriptCams(true, true, 300, true, true, 0)
    end
    camUpdate()
    return { ok = true }
end)

GU.cb("attach:clear", function() attachClear(); return { ok = true } end)

-- projeção do gizmo na tela (a NUI desenha as setas e os anéis e cuida do arraste)
local function scr(p)
    local on, x, y = GetScreenCoordFromWorldCoord(p.x, p.y, p.z)
    if not on then return nil end
    return { GU.round(x, 5), GU.round(y, 5) }
end

GU.register("attachGizmo", {
    always = function()
        if AT.cam then camUpdate() end
        if not AT.gizmo or AT.obj == 0 or not DoesEntityExist(AT.obj) or AT.helper == 0 then return end
        local now = GetGameTimer()
        if now < AT.gizmoNext then return end
        AT.gizmoNext = now + 16
        local right, fwd, up = GetEntityMatrix(AT.helper)
        local o = GetEntityCoords(AT.obj)
        local camPos = GU.camPos()
        if AT.cam then camPos = GetCamCoord(AT.cam) end
        local L = math.max(0.08, #(camPos - o) * 0.14)
        local axes = { x = right, y = fwd, z = up }
        local out = { on = true, o = scr(o), L = L }
        for k, dir in pairs(axes) do
            out[k] = scr(o + dir * L)
            -- anel de rotação em volta deste eixo (plano dos outros dois)
            local a, b
            if k == "x" then a, b = fwd, up elseif k == "y" then a, b = up, right else a, b = right, fwd end
            local ring = {}
            for i = 0, 32 do
                local t = i / 32 * math.pi * 2
                local p = scr(o + (a * math.cos(t) + b * math.sin(t)) * (L * 0.75))
                if p then ring[#ring + 1] = p end
            end
            out["r" .. k] = ring
        end
        GU.nui("gizmo", out)
    end,
})
-- ============================================================================
-- CÂMERA
-- ============================================================================
local CM = { hudHidden = false, playing = false }

GU.cb("cam:current", function()
    local pos, rot, fov = GU.camPos()
    return { ok = true, pos = GU.v2t(pos), rot = GU.v2t(rot), fov = GU.round(fov, 2) }
end)

GU.cb("cam:goto", function(d)
    GU.setCam(GU.vec(d.pos), GU.vec(d.rot), tonumber(d.fov))
    return { ok = true }
end)

GU.cb("cam:hud", function(d)
    CM.hudHidden = d.hide and true or false
    DisplayHud(not CM.hudHidden)
    DisplayRadar(not CM.hudHidden)
    return { ok = true }
end)

GU.cb("cam:play", function(d)
    local list = d.list or {}
    if #list < 2 then return { ok = false, err = "need_two" } end
    if CM.playing then return { ok = false } end
    CM.playing = true
    CreateThread(function()
        local cams = {}
        for i, c in ipairs(list) do
            cams[i] = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", c.pos.x + 0.0, c.pos.y + 0.0, c.pos.z + 0.0, c.rot.x + 0.0, c.rot.y + 0.0, c.rot.z + 0.0, (tonumber(c.fov) or 50.0) + 0.0, false, 0)
        end
        SetCamActive(cams[1], true)
        RenderScriptCams(true, false, 0, true, true, 0)
        for i = 2, #cams do
            if not CM.playing then break end
            local ms = math.tointeger(tonumber(list[i].ms or d.duration) or 3000) or 3000
            SetCamActiveWithInterp(cams[i], cams[i - 1], ms, 1, 1)
            local limit = GetGameTimer() + ms
            while GetGameTimer() < limit and CM.playing do
                local cc = GetCamCoord(cams[i])
                SetFocusPosAndVel(cc.x, cc.y, cc.z, 0.0, 0.0, 0.0)
                Wait(0)
            end
        end
        Wait(300)
        for _, c in ipairs(cams) do DestroyCam(c, false) end
        CM.playing = false
        if GU.freecam then
            SetCamActive(GU.freecam.cam, true)
            RenderScriptCams(true, false, 0, true, true, 0)
        else
            RenderScriptCams(false, true, 500, true, true, 0)
            ClearFocus()
        end
        GU.nui("camDone", {})
    end)
    return { ok = true }
end)

GU.cb("cam:stop", function() CM.playing = false; return { ok = true } end)

-- ============================================================================
-- MUNDO: hora, clima e densidade
-- ============================================================================
local WD = { density = nil }

GU.cb("world:time", function(d)
    N(0x669E223E64B1903C, math.tointeger(tonumber(d.h) or 12) or 12, math.tointeger(tonumber(d.m) or 0) or 0, 0, 0, d.freeze and true or false)
    return { ok = true }
end)
GU.cb("world:timeClear", function() NetworkClearClockTimeOverride(); return { ok = true } end)
GU.cb("world:weather", function(d)
    SetWeatherType(GetHashKey(d.name), true, true, true, (tonumber(d.transition) or 5.0) + 0.0, false)
    return { ok = true }
end)
GU.cb("world:weatherClear", function() ClearOverrideWeather(); return { ok = true } end)
GU.cb("world:density", function(d)
    WD.density = d.on and (tonumber(d.value) or 0.0) or nil
    return { ok = true }
end)

-- ============================================================================
-- IMAP / AMV (rótulos 3D) e interiores
-- ============================================================================
local LB = { imap = {}, amv = {} }

GU.cb("imap:state", function(d)
    local out = {}
    for _, hx in ipairs(d.list or {}) do
        local h = tonumber(hx, 16) or tonumber(hx) or 0
        out[hx] = IsImapActive(h) == 1 or IsImapActive(h) == true
    end
    return { ok = true, states = out }
end)

GU.cb("imap:toggle", function(d)
    local h = tonumber((tostring(d.hash):gsub("^0[xX]", "")), 16) or 0
    if d.on then RequestImap(h) else RemoveImap(h) end
    Wait(50)
    local st = IsImapActive(h)
    -- Garden Studios: salva para todos e fixa depois de reiniciar (Config.Imaps.AutoSave)
    -- saves for everyone and keeps it after a restart
    if h ~= 0 and (Config.Imaps or {}).AutoSave ~= false then
        local res = GU.server("imap", { hash = GU.hex(h), on = d.on and true or false })
        local en = Config.Language ~= "pt"
        if res and res.ok then
            GU.notify(en and "IMAP saved for every player (stays after restart)." or "IMAP salvo para todos (fica depois de reiniciar).")
        else
            GU.notify(en and "IMAP changed only for you (not saved)." or "IMAP mudou só pra você (não salvou).", true)
        end
    end
    return { ok = true, active = st == 1 or st == true }
end)

GU.cb("imap:labels", function(d)
    LB.imap = d.on and (d.list or {}) or {}
    return { ok = true }
end)

GU.cb("amv:labels", function(d)
    LB.amv = d.on and (d.list or {}) or {}
    return { ok = true }
end)

GU.cb("int:current", function()
    local c = GetEntityCoords(PlayerPedId())
    local id = GetInteriorAtCoords(c.x, c.y, c.z)
    if not id or id == 0 then return { ok = true, id = 0 } end
    local pos, hash = GetInteriorLocationAndNamehash(id)
    return { ok = true, id = id, pos = pos and GU.v2t(pos) or nil, hash = hash and GU.hex(hash) or nil }
end)

GU.cb("int:sets", function(d)
    local id = math.tointeger(tonumber(d.id)) or 0
    local out = {}
    if id ~= 0 then
        for _, name in ipairs(d.names or {}) do
            local valid = N(0xD56FF170710FC826, id, name) -- _IS_INTERIOR_ENTITY_SET_VALID
            if valid == 1 or valid == true then
                out[#out + 1] = { name = name, active = IsInteriorEntitySetActive(id, name) == 1 or IsInteriorEntitySetActive(id, name) == true }
            end
        end
    end
    return { ok = true, list = out }
end)

GU.cb("int:set", function(d)
    local id = math.tointeger(tonumber(d.id)) or 0
    if id == 0 then return { ok = false } end
    if d.on then ActivateInteriorEntitySet(id, d.name, 0) else DeactivateInteriorEntitySet(id, d.name, true) end
    return { ok = true }
end)

-- ============================================================================
-- TESTE DE TECLAS
-- ============================================================================
local KT = { on = false, list = {} }

GU.cb("keys:test", function(d)
    KT.on = d.on and true or false
    KT.list = {}
    for _, hx in ipairs(d.list or {}) do KT.list[#KT.list + 1] = tonumber(tostring(hx):gsub("^0x", ""), 16) end
    if KT.on then GU.release() end
    return { ok = true }
end)

-- ============================================================================
-- Laço "sempre" deste arquivo
-- ============================================================================
GU.register("miscAlways", {
    always = function()
        if WD.density then
            N(0xAB0D553FE20A6E25, WD.density + 0.0) -- _SET_AMBIENT_PED_DENSITY_MULTIPLIER_THIS_FRAME
            SetScenarioPedDensityMultiplierThisFrame(WD.density + 0.0)
        end
        if #LB.imap > 0 then
            local pc = GetEntityCoords(PlayerPedId())
            for i = 1, #LB.imap do
                local it = LB.imap[i]
                local p = vector3(it.x + 0.0, it.y + 0.0, it.z + 0.0)
                if #(pc - p) < 80.0 then
                    local on = IsImapActive(tonumber(it.hex, 16) or 0)
                    local act = on == 1 or on == true
                    GU.text3d(p, "0x" .. it.hex .. (it.name and ("\n" .. it.name) or ""), 0.28, act and 165 or 237, act and 235 or 124, act and 124 or 116)
                end
            end
        end
        if #LB.amv > 0 then
            for i = 1, #LB.amv do
                local it = LB.amv[i]
                local p = vector3(it.x + 0.0, it.y + 0.0, it.z + 0.0)
                GU.marker(GU.MK_SPHERE, p, vector3(0.25, 0.25, 0.25), 243, 180, 75, 180)
                GU.text3d(p + vector3(0.0, 0.0, 0.35), ("amv_zone_%s #%s"):format(it.file, it.idx), 0.26, 243, 180, 75)
            end
        end
        if KT.on and GU.input then
            for i = 1, #KT.list do
                local h = KT.list[i]
                if IsControlJustPressed(0, h) or IsDisabledControlJustPressed(0, h) then
                    GU.nui("keyPressed", { hash = GU.hex(h) })
                end
            end
        end
    end,
    onClose = function()
        clearTestPeds()
        attachClear()
        CM.playing = false
        if CM.hudHidden then DisplayHud(true); DisplayRadar(true); CM.hudHidden = false end
        KT.on = false
        LB.imap, LB.amv = {}, {}
        WD.density = nil
    end,
})
