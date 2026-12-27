-- ============================================================================
--  Garden Ultimate · núcleo do cliente
--  Janela (NUI), modo mundo (mira + teclas), câmera livre, KVP e servidor.
-- ============================================================================
GU = {
    open = false,       -- painel aberto
    input = false,      -- modo mundo: mouse solto, teclas do jogo ativas
    tool = nil,         -- ferramenta de mundo ativa
    aim = nil,          -- resultado da mira neste frame
    freecam = nil,      -- câmera livre
    hudCoords = false,
    tools = {},         -- ferramentas registradas (nome -> tabela)
}

local N = Citizen.InvokeNative
local K = Config.Keys
GU.N = N
GU.K = K

-- --------------------------------------------------------------------------
-- Utilitários
-- --------------------------------------------------------------------------
function GU.round(v, d)
    local m = 10 ^ (d or 2)
    return math.floor((tonumber(v) or 0) * m + 0.5) / m
end

function GU.u32(v)
    v = math.tointeger(v) or 0
    return v & 0xFFFFFFFF
end

function GU.hex(v) return string.format("0x%08X", GU.u32(v)) end

-- número, "123", "0xABC", "nome_0xABC" ou nome
function GU.hash(v)
    if v == nil then return 0 end
    if type(v) == "number" then return math.tointeger(v) or 0 end
    v = tostring(v):gsub("^%s+", ""):gsub("%s+$", "")
    if v == "" then return 0 end
    local tail = v:match("_0[xX](%x+)$")
    if tail then return tonumber(tail, 16) or 0 end
    local h = v:match("^0[xX](%x+)$")
    if h then return tonumber(h, 16) or 0 end
    if v:match("^%-?%d+$") then return math.tointeger(tonumber(v)) or 0 end
    return GetHashKey(v)
end

function GU.vec(t)
    if not t then return nil end
    return vector3(tonumber(t.x) or 0.0, tonumber(t.y) or 0.0, tonumber(t.z) or 0.0)
end

function GU.v2t(v, h)
    local t = { x = GU.round(v.x, 3), y = GU.round(v.y, 3), z = GU.round(v.z, 3) }
    if h then t.h = GU.round(h, 2) end
    return t
end

function GU.loadModel(model)
    model = GU.hash(model)
    if model == 0 or not IsModelInCdimage(model) then return false end
    RequestModel(model, false)
    local limit = GetGameTimer() + (Config.ModelTimeout or 5000)
    while not HasModelLoaded(model) do
        if GetGameTimer() > limit then return false end
        Wait(10)
    end
    return model
end

function GU.loadPtfx(dict)
    local h = GetHashKey(dict)
    if not HasNamedPtfxAssetLoaded(h) then
        RequestNamedPtfxAsset(h)
        local limit = GetGameTimer() + 5000
        while not HasNamedPtfxAssetLoaded(h) do
            if GetGameTimer() > limit then return false end
            Wait(10)
        end
    end
    return true
end

-- --------------------------------------------------------------------------
-- Partícula em loop num ponto do mundo, com giro.
-- O RedM ignora o giro do StartParticleFxLoopedAtCoord em muitos efeitos, então
-- quando a partícula tem giro ela nasce presa num objetinho invisível girado.
-- Devolve { fx = handle, ent = objeto ou nil }
-- --------------------------------------------------------------------------
GU.PTFX_HOLDER = "p_bottlebeer01x"

function GU.ptfxSpawn(it)
    if not it or not it.dict or not it.name or not GU.loadPtfx(it.dict) then return nil end
    local x, y, z = (tonumber(it.x) or 0.0) + 0.0, (tonumber(it.y) or 0.0) + 0.0, (tonumber(it.z) or 0.0) + 0.0
    local rx, ry, rz = (tonumber(it.rx) or 0.0) + 0.0, (tonumber(it.ry) or 0.0) + 0.0, (tonumber(it.rz) or 0.0) + 0.0
    local scale = (tonumber(it.scale) or 1.0) + 0.0
    local h = {}
    if rx ~= 0.0 or ry ~= 0.0 or rz ~= 0.0 then
        local model = GU.loadModel(GU.PTFX_HOLDER)
        if model then
            local ent = CreateObject(model, x, y, z, false, false, false, false, false)
            if ent and ent ~= 0 then
                SetEntityCoordsNoOffset(ent, x, y, z, false, false, false)
                SetEntityRotation(ent, rx, ry, rz, 2, true)
                FreezeEntityPosition(ent, true)
                SetEntityCollision(ent, false, false)
                SetEntityAlpha(ent, 0, false)
                SetEntityInvincible(ent, true)
                h.ent = ent
                UseParticleFxAsset(it.dict)
                h.fx = StartParticleFxLoopedOnEntity(it.name, ent, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, scale, false, false, false)
            end
            SetModelAsNoLongerNeeded(model)
        end
    end
    if not h.fx or h.fx == 0 then
        UseParticleFxAsset(it.dict)
        h.fx = StartParticleFxLoopedAtCoord(it.name, x, y, z, rx, ry, rz, scale, false, false, false, false)
    end
    if h.fx and h.fx ~= 0 then
        if it.r then SetParticleFxLoopedColour(h.fx, (tonumber(it.r) or 1.0) + 0.0, (tonumber(it.g) or 1.0) + 0.0, (tonumber(it.b) or 1.0) + 0.0, false) end
        if it.a then SetParticleFxLoopedAlpha(h.fx, (tonumber(it.a) or 1.0) + 0.0) end
    end
    return h
end

function GU.ptfxKill(h)
    if not h then return end
    if type(h) == "number" then h = { fx = h } end
    if h.fx and h.fx ~= 0 and DoesParticleFxLoopedExist(h.fx) then RemoveParticleFx(h.fx, false) end
    if h.ent and DoesEntityExist(h.ent) then
        SetEntityAsMissionEntity(h.ent, true, true)
        DeleteObject(h.ent)
    end
end

function GU.loadDict(dict)
    if not DoesAnimDictExist(dict) then return false end
    RequestAnimDict(dict)
    local limit = GetGameTimer() + 5000
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() > limit then return false end
        Wait(10)
    end
    return true
end

function GU.groundZ(x, y, z)
    for _, start in ipairs({ z + 2.0, z + 50.0, 1000.0 }) do
        local ok, gz = GetGroundZFor_3dCoord(x, y, start, false)
        if ok then return gz end
    end
    return z
end

-- Deixa um ped (ou animal) cair e assentar no chão antes de congelar
function GU.settle(ped, timeout)
    if not DoesEntityExist(ped) then return end
    FreezeEntityPosition(ped, false)
    PlaceEntityOnGroundProperly(ped, true)
    Wait(150)
    local limit = GetGameTimer() + (timeout or 1500)
    while GetGameTimer() < limit do
        local v = GetEntityVelocity(ped)
        if not IsEntityInAir(ped) and math.abs(v.z) < 0.05 then break end
        Wait(0)
    end
end

-- Luz embutida de um prop (lampião, vela, lâmpada...): cor, força, tipo e prop invisível
function GU.applyPropLight(ent, L)
    if not L or not ent or not DoesEntityExist(ent) then return end
    GU.N(0x2D40BCBFE9305DEA, ent, L.on == false)                 -- _SET_ENTITY_LIGHTS_OFF
    if L.on ~= false then GU.N(0xEBDC12861D079ABA, ent, true) end -- _SET_ENTITY_LIGHTS_ENABLED (acesa de dia também)
    GU.N(0x6EC2A67962296F49, ent, math.tointeger(L.r) or 255, math.tointeger(L.g) or 255, math.tointeger(L.b) or 255) -- _SET_LIGHTS_COLOR_FOR_ENTITY
    if L.intensity then GU.N(0x07C0F87AAC57F2E4, ent, (tonumber(L.intensity) or 1.0) + 0.0) end -- _SET_LIGHTS_INTENSITY_FOR_ENTITY
    if L.type then GU.N(0xAB72C67163DC4DB4, ent, math.tointeger(L.type) or 0) end -- _SET_LIGHTS_TYPE_FOR_ENTITY
    GU.N(0xBDBACB52A03CC760, ent) -- UPDATE_LIGHTS_ON_ENTITY
    if L.hidden then
        SetEntityAlpha(ent, 0, false) -- o prop some, a luz fica
        SetEntityCollision(ent, false, false)
    else
        ResetEntityAlpha(ent)
    end
end

-- Apaga uma entidade e o LOD dela (props do mapa têm LOD separado)
function GU.deleteEntity(ent)
    if not ent or ent == 0 or not DoesEntityExist(ent) then return false end
    local okLod, lod = pcall(N, 0x1F922734E259BD26, ent, true) -- entidade de LOD do prop do mapa
    if not okLod then lod = 0 end
    SetEntityAsMissionEntity(ent, true, true)
    DeleteEntity(ent)
    if lod and lod ~= 0 and DoesEntityExist(lod) then
        SetEntityAsMissionEntity(lod, true, true)
        DeleteEntity(lod)
    end
    return true
end

function GU.nui(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
    -- Garden Studios: acompanha a lista de luzes para manter o mundo atualizado / tracks the light list
    if action == "lights" then GU._lightsList = data.list or {} if GU.lightsChanged then GU.lightsChanged() end end
end

function GU.notify(msg, err)
    GU.nui("toast", { msg = msg, err = err })
end

-- Registra um callback da NUI com proteção contra erro
function GU.cb(name, fn)
    RegisterNUICallback(name, function(data, cb)
        local ok, res = pcall(fn, data or {})
        if not ok then
            print(("^1[Garden Ultimate] erro em %s: %s^0"):format(name, tostring(res)))
            cb({ ok = false, err = tostring(res) })
            return
        end
        if res == nil then res = { ok = true } end
        cb(res)
    end)
end

function GU.register(name, tool)
    tool.name = name
    GU.tools[name] = tool
    return tool
end

-- --------------------------------------------------------------------------
-- Pedidos ao servidor com resposta
-- --------------------------------------------------------------------------
local reqs, reqId = {}, 0
function GU.server(action, payload)
    reqId = reqId + 1
    local id = reqId
    local p = promise.new()
    reqs[id] = p
    -- luzes salvas sozinhas ao fechar: o próximo "Salvar" sobrescreve em vez de duplicar
    -- auto-saved lights: the next "Save" overwrites instead of duplicating
    if action == "save" and type(payload) == "table" and payload.kind == "lights" and not payload.id and GU._lightAuto then
        payload.id = GU._lightAuto
        GU._lightAuto = nil
    end
    TriggerLatentServerEvent("gu:req", 200000, id, action, payload or {})
    SetTimeout(20000, function()
        if reqs[id] then reqs[id] = nil; p:resolve({ ok = false, err = "timeout" }) end
    end)
    return Citizen.Await(p)
end

RegisterNetEvent("gu:reply", function(id, data)
    local p = reqs[id]
    if p then reqs[id] = nil; p:resolve(data) end
end)

-- --------------------------------------------------------------------------
-- Câmera ativa / mira
-- --------------------------------------------------------------------------
local function rotToDir(rot)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local c = math.abs(math.cos(rx))
    return vector3(-math.sin(rz) * c, math.cos(rz) * c, math.sin(rx))
end
GU.rotToDir = rotToDir

function GU.camPos()
    if GU.freecam then return GU.freecam.pos, GU.freecam.rot, GU.freecam.fov end
    return GetGameplayCamCoord(), GetGameplayCamRot(2), GetGameplayCamFov()
end

-- flags: 1 mundo, 2 veículos, 4 peds, 8 ragdoll, 16 objetos, 32 água, 256 vegetação
function GU.raycast(dist, flags, ignore)
    local from, rot = GU.camPos()
    local dir = rotToDir(rot)
    local to = from + dir * (dist or Config.MaxRaycast)
    local handle = StartShapeTestRay(from.x, from.y, from.z, to.x, to.y, to.z, flags or -1, ignore or PlayerPedId(), 0)
    local _, hit, endC, normal, ent = GetShapeTestResult(handle)
    if hit ~= 1 and hit ~= true then
        return { hit = false, pos = to, normal = vector3(0.0, 0.0, 1.0), entity = 0, from = from, dir = dir }
    end
    if ent and ent ~= 0 and not DoesEntityExist(ent) then ent = 0 end
    return { hit = true, pos = endC, normal = normal, entity = ent or 0, from = from, dir = dir }
end

-- --------------------------------------------------------------------------
-- Desenho
-- --------------------------------------------------------------------------
function GU.line(a, b, r, g, bl, al)
    DrawLine(a.x, a.y, a.z, b.x, b.y, b.z, r or 43, g or 181, bl or 216, al or 255)
end

function GU.marker(kind, pos, scale, r, g, b, a, rot)
    rot = rot or vector3(0.0, 0.0, 0.0)
    N(0x2A32FAA57B937173, kind, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, rot.x, rot.y, rot.z,
        scale.x, scale.y, scale.z, r, g, b, a, false, false, 2, false, 0, 0, false)
end
GU.MK_CYL = 0x94FDAE17
GU.MK_RING = 0xEC032ADD
GU.MK_SPHERE = 0x50638AB9
GU.MK_HALO = 0x6903B113
GU.MK_CUBE = 0x6EB7D3BB

function GU.text3d(pos, text, scale, r, g, b)
    local on, sx, sy = GetScreenCoordFromWorldCoord(pos.x, pos.y, pos.z)
    if not on then return end
    local s = scale or 0.3
    SetTextScale(s, s)
    SetTextColor(r or 255, g or 255, b or 255, 230)
    SetTextCentre(true)
    SetTextDropshadow(1, 0, 0, 0, 255)
    DisplayText(CreateVarString(10, "LITERAL_STRING", text), sx, sy)
end

function GU.text2d(text, x, y, scale)
    SetTextScale(scale or 0.3, scale or 0.3)
    SetTextColor(255, 255, 255, 230)
    SetTextCentre(true)
    SetTextDropshadow(1, 0, 0, 0, 255)
    DisplayText(CreateVarString(10, "LITERAL_STRING", text), x, y)
end

-- círculo de linhas no chão (ou em qualquer altura)
function GU.circle(center, radius, z, r, g, b, a, seg)
    seg = seg or 32
    local prev
    for i = 0, seg do
        local ang = (i / seg) * math.pi * 2
        local p = vector3(center.x + math.cos(ang) * radius, center.y + math.sin(ang) * radius, z or center.z)
        if prev then GU.line(prev, p, r, g, b, a) end
        prev = p
    end
end

-- caixa girada: centro, tamanho (x=largura, y=comprimento, z=altura), heading
function GU.boxCorners(c, size, heading)
    local h = math.rad(heading or 0.0)
    local cs, sn = math.cos(h), math.sin(h)
    local hw, hl = size.x / 2, size.y / 2
    local pts = {}
    for _, o in ipairs({ { -hw, -hl }, { hw, -hl }, { hw, hl }, { -hw, hl } }) do
        pts[#pts + 1] = vector2(c.x + o[1] * cs - o[2] * sn, c.y + o[1] * sn + o[2] * cs)
    end
    return pts
end

function GU.drawPrism(pts2, minZ, maxZ, r, g, b, a)
    local n = #pts2
    for i = 1, n do
        local p, q = pts2[i], pts2[(i % n) + 1]
        GU.line(vector3(p.x, p.y, minZ), vector3(q.x, q.y, minZ), r, g, b, a)
        GU.line(vector3(p.x, p.y, maxZ), vector3(q.x, q.y, maxZ), r, g, b, a)
        GU.line(vector3(p.x, p.y, minZ), vector3(p.x, p.y, maxZ), r, g, b, a)
    end
end

function GU.pointInPoly(p, pts)
    local inside, j = false, #pts
    for i = 1, #pts do
        local a, b = pts[i], pts[j]
        if ((a.y > p.y) ~= (b.y > p.y)) and (p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) then
            inside = not inside
        end
        j = i
    end
    return inside
end

-- --------------------------------------------------------------------------
-- KVP (favoritos, histórico e preferências de cada jogador)
-- --------------------------------------------------------------------------
GU.cb("kvpGet", function(d)
    local out = {}
    for _, k in ipairs(d.keys or {}) do
        out[k] = GetResourceKvpString("gu_" .. tostring(k))
    end
    return { ok = true, values = out }
end)

GU.cb("kvpSet", function(d)
    if d.key then SetResourceKvp("gu_" .. tostring(d.key), tostring(d.value or "")) end
    return { ok = true }
end)

GU.cb("req", function(d)
    return GU.server(d.act, d.payload)
end)

-- --------------------------------------------------------------------------
-- Câmera livre
-- --------------------------------------------------------------------------
local function freecamStart()
    if GU.freecam then return end
    local pos, rot, fov = GetGameplayCamCoord(), GetGameplayCamRot(2), GetGameplayCamFov()
    local cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", pos.x, pos.y, pos.z, rot.x, 0.0, rot.z, fov, false, 0)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 300, true, true, 0)
    GU.freecam = { cam = cam, pos = pos, rot = vector3(rot.x, 0.0, rot.z), fov = fov, speed = Config.FreeCam.Speed }
    FreezeEntityPosition(PlayerPedId(), true)
    GU.nui("freecam", { on = true })
end

local function freecamStop()
    local fc = GU.freecam
    if not fc then return end
    GU.freecam = nil
    GU.nav.keys = {}
    GU.nav.center = nil
    RenderScriptCams(false, true, 300, true, true, 0)
    SetCamActive(fc.cam, false)
    DestroyCam(fc.cam, false)
    FreezeEntityPosition(PlayerPedId(), false)
    GU.nui("freecam", { on = false })
end
GU.freecamStart, GU.freecamStop = freecamStart, freecamStop

function GU.setCam(pos, rot, fov)
    if not GU.freecam then freecamStart() end
    local fc = GU.freecam
    fc.pos, fc.rot, fc.fov = pos, rot, fov or fc.fov
    SetCamCoord(fc.cam, pos.x, pos.y, pos.z)
    SetCamRot(fc.cam, rot.x, rot.y, rot.z, 2)
    SetCamFov(fc.cam, fc.fov)
end

-- --------------------------------------------------------------------------
-- Navegação estilo Blender / Spawner com o painel aberto (a NUI manda teclas e mouse)
-- --------------------------------------------------------------------------
GU.nav = { keys = {}, center = nil }
GU.navPivot = nil -- função opcional: devolve o ponto selecionado (para orbitar / enquadrar)

local function camBasis(rot)
    local fwd = rotToDir(rot)
    local yaw = math.rad(rot.z)
    local right = vector3(math.cos(yaw), math.sin(yaw), 0.0)
    local up = vector3(right.y * fwd.z - right.z * fwd.y, right.z * fwd.x - right.x * fwd.z, right.x * fwd.y - right.y * fwd.x)
    return right, fwd, up
end
GU.camBasis = camBasis

local function rotateAxis(v, k, deg)
    local t = math.rad(deg)
    local c, s = math.cos(t), math.sin(t)
    local kv = k.x * v.x + k.y * v.y + k.z * v.z
    local cross = vector3(k.y * v.z - k.z * v.y, k.z * v.x - k.x * v.z, k.x * v.y - k.y * v.x)
    return v * c + cross * s + k * (kv * (1.0 - c))
end

-- raio saindo da câmera por um ponto da tela (x, y de 0 a 1)
function GU.screenRay(nx, ny, aspect)
    local pos, rot, fov = GU.camPos()
    local right, fwd, up = camBasis(rot)
    local t = math.tan(math.rad(fov or 50.0) * 0.5)
    aspect = tonumber(aspect) or 1.7778
    local dir = fwd + right * ((nx * 2.0 - 1.0) * t * aspect) + up * ((1.0 - ny * 2.0) * t)
    return pos, dir / #dir
end

local function centerHit()
    local aim = GU.raycast(Config.MaxRaycast, -1)
    if aim.hit then return aim.pos end
    return nil
end

local function navCenter()
    local piv = GU.navPivot and GU.navPivot()
    if piv then return piv end
    local fc = GU.freecam
    return centerHit() or (fc.pos + rotToDir(fc.rot) * 10.0)
end

local function navSens() return (Config.FreeCam.MouseSensitivity or 0.15) end

local NAV = {}
function NAV.look(dx, dy)
    local fc = GU.freecam
    local s = navSens()
    fc.rot = vector3(math.max(-89.0, math.min(89.0, fc.rot.x - dy * s)), 0.0, fc.rot.z - dx * s)
end
function NAV.orbit(dx, dy)
    local fc = GU.freecam
    local c = GU.nav.center or navCenter()
    GU.nav.center = c
    local off = fc.pos - c
    if #off < 0.05 then return end
    local s = navSens()
    local dyaw = -dx * s
    local pitch = math.max(-89.0, math.min(89.0, fc.rot.x - dy * s))
    local dpitch = pitch - fc.rot.x
    off = rotateAxis(off, vector3(0.0, 0.0, 1.0), dyaw)
    local right = camBasis(vector3(fc.rot.x, 0.0, fc.rot.z + dyaw))
    off = rotateAxis(off, right, dpitch)
    fc.pos = c + off
    fc.rot = vector3(pitch, 0.0, fc.rot.z + dyaw)
end
function NAV.pan(dx, dy)
    local fc = GU.freecam
    local right, fwd, up = camBasis(fc.rot)
    local ref = GU.nav.center or centerHit() or (fc.pos + fwd * 10.0)
    local dist = math.max(1.0, #(ref - fc.pos))
    local f = dist * math.tan(math.rad(fc.fov) * 0.5) * 2.0 / 900.0
    fc.pos = fc.pos - right * (dx * f) + up * (dy * f)
end
function NAV.dolly(steps)
    local fc = GU.freecam
    local _, fwd = camBasis(fc.rot)
    local hit = centerHit()
    local dist = hit and #(hit - fc.pos) or 10.0
    local amount = math.max(0.3, dist * 0.12) * steps
    if steps > 0 and hit then amount = math.min(amount, math.max(0.0, dist - 0.5)) end
    fc.pos = fc.pos + fwd * amount
end
function NAV.frame()
    local fc = GU.freecam
    local piv = GU.navPivot and GU.navPivot()
    if not piv then return false end
    local _, fwd = camBasis(fc.rot)
    fc.pos = piv - fwd * 6.0
    return true
end

local NAV_KEYS = { W = true, A = true, S = true, D = true, Q = true, E = true, Space = true, Shift = true, Ctrl = true }

local function freecamFrame(dt)
    local fc = GU.freecam
    if not fc then return end
    if not GU.input then
        -- painel aberto: teclas vindas da NUI (WASD voa, Q/E desce/sobe)
        local k = GU.nav.keys
        local right, fwd = camBasis(fc.rot)
        local move = vector3(0.0, 0.0, 0.0)
        if k.W then move = move + fwd end
        if k.S then move = move - fwd end
        if k.D then move = move + right end
        if k.A then move = move - right end
        if k.E or k.Space then move = move + vector3(0.0, 0.0, 1.0) end
        if k.Q then move = move - vector3(0.0, 0.0, 1.0) end
        if #move > 0.001 then
            local speed = fc.speed
            if k.Shift then speed = speed * Config.FreeCam.FastMultiplier end
            if k.Ctrl then speed = speed * Config.FreeCam.SlowMultiplier end
            fc.pos = fc.pos + (move / #move) * speed * dt
        end
    end
    if GU.input then
        -- olhar com o mouse
        local lx = GetDisabledControlNormal(0, K.LookX)
        local ly = GetDisabledControlNormal(0, K.LookY)
        local sens = Config.FreeCam.Sensitivity
        local rx = math.max(-89.0, math.min(89.0, fc.rot.x - ly * sens))
        fc.rot = vector3(rx, fc.rot.y, fc.rot.z - lx * sens)
        -- mover
        local speed = fc.speed
        if IsDisabledControlPressed(0, K.Shift) then speed = speed * Config.FreeCam.FastMultiplier end
        if IsDisabledControlPressed(0, K.Ctrl) then speed = speed * Config.FreeCam.SlowMultiplier end
        local fwd = rotToDir(fc.rot)
        local right = vector3(math.cos(math.rad(fc.rot.z)), math.sin(math.rad(fc.rot.z)), 0.0)
        local move = vector3(0.0, 0.0, 0.0)
        if IsDisabledControlPressed(0, K.CamForward) then move = move + fwd end
        if IsDisabledControlPressed(0, K.CamBack) then move = move - fwd end
        if IsDisabledControlPressed(0, K.CamRight) then move = move + right end
        if IsDisabledControlPressed(0, K.CamLeft) then move = move - right end
        if IsDisabledControlPressed(0, K.CamUp) then move = move + vector3(0.0, 0.0, 1.0) end
        if IsDisabledControlPressed(0, K.CamDown) then move = move - vector3(0.0, 0.0, 1.0) end
        fc.pos = fc.pos + move * speed * dt
        -- sem ferramenta ativa, a roda do mouse muda a velocidade
        if not GU.tool then
            local w = GU.wheel()
            if w ~= 0 then
                fc.speed = math.max(0.5, math.min(80.0, fc.speed * (w > 0 and 1.25 or 0.8)))
                GU.nui("camSpeed", { speed = GU.round(fc.speed, 1) })
            end
        end
    end
    SetCamCoord(fc.cam, fc.pos.x, fc.pos.y, fc.pos.z)
    SetCamRot(fc.cam, fc.rot.x, fc.rot.y, fc.rot.z, 2)
    SetCamFov(fc.cam, fc.fov)
    -- o mapa em volta da câmera carrega junto
    SetFocusPosAndVel(fc.pos.x, fc.pos.y, fc.pos.z, 0.0, 0.0, 0.0)
end

GU.cb("cam:nav", function(d)
    if d.reset then GU.nav.keys = {}; GU.nav.center = nil end
    if d.key and NAV_KEYS[d.key] then GU.nav.keys[d.key] = d.down and true or nil end
    if d.on and not GU.freecam then freecamStart() end
    local fc = GU.freecam
    if not fc then return { ok = false, err = "no_freecam" } end
    if d.orbitStart then GU.nav.center = navCenter() end
    if d.orbitEnd then GU.nav.center = nil end
    if d.look then NAV.look(tonumber(d.look[1]) or 0, tonumber(d.look[2]) or 0) end
    if d.orbit then NAV.orbit(tonumber(d.orbit[1]) or 0, tonumber(d.orbit[2]) or 0) end
    if d.pan then NAV.pan(tonumber(d.pan[1]) or 0, tonumber(d.pan[2]) or 0) end
    if d.dolly then NAV.dolly(tonumber(d.dolly) or 0) end
    if d.speed then
        fc.speed = math.max(0.5, math.min(80.0, fc.speed * ((tonumber(d.speed) or 0) > 0 and 1.25 or 0.8)))
        GU.nui("camSpeed", { speed = GU.round(fc.speed, 1) })
    end
    local framed = d.frame and NAV.frame() or nil
    return { ok = true, speed = GU.round(fc.speed, 1), framed = framed }
end)

GU.cb("freecam", function(d)
    if d.on == nil then d.on = not GU.freecam end
    if d.on then freecamStart() else freecamStop(); ClearFocus() end
    if d.speed and GU.freecam then GU.freecam.speed = tonumber(d.speed) or GU.freecam.speed end
    if d.fov and GU.freecam then GU.freecam.fov = tonumber(d.fov) or GU.freecam.fov end
    return { ok = true, on = GU.freecam ~= nil }
end)

-- --------------------------------------------------------------------------
-- Modo mundo
-- --------------------------------------------------------------------------
local DISABLE = {
    K.Primary, K.Secondary, 0xB2F377E8, -- ataque corpo a corpo (F)
    K.WheelUp, K.WheelDown, K.Panel, 0x0F39B3D4, 0x580C4473, -- roda / ALT
    0xB238FE0B, 0xAC4BD4F1, -- TAB (roda de armas)
    0x156F7119, 0x4AF4D473, 0xC7B5340A, -- backspace / delete / enter
    0xCEFD9220, 0xE30CD707, 0xA1ABB953, -- E / R / G
    0x446258B6, 0x3C3DD371, -- page up / down
    0x6319DB71, 0x05CA7C52, 0xA65EBAB4, 0xDEB34313, -- setas
    0xD9D0E1C0, 0x8FFC75D6, 0xDB096B85, -- espaço / shift / ctrl
    0x7F8D09B8, 0x620A6C5E, -- V (câmera livre / trocar câmera)
}
local DISABLE_CAM = { 0x8FD015D8, 0xD27782E3, 0x7065027D, 0xB4E465B4, 0xDE794E3E, 0xA987235F, 0xD2047988 }

function GU.key(k) return IsDisabledControlJustPressed(0, k) end
function GU.held(k) return IsDisabledControlPressed(0, k) end
function GU.released(k) return IsDisabledControlJustReleased(0, k) end

-- valor da roda do mouse neste frame (+1 / -1 / 0)
function GU.wheel()
    if IsDisabledControlJustPressed(0, K.WheelUp) then return 1 end
    if IsDisabledControlJustPressed(0, K.WheelDown) then return -1 end
    return 0
end

-- multiplicador de ajuste: SHIFT grosso, CTRL fino
function GU.step(base)
    if GU.held(K.Shift) then return base * 5 end
    if GU.held(K.Ctrl) then return base * 0.2 end
    return base
end

function GU.hints(list)
    local out = {}
    for _, h in ipairs(list or {}) do out[#out + 1] = h end
    out[#out + 1] = { k = "V", t = GU.freecam and "Voltar ao personagem" or "Câmera livre" }
    GU.nui("hints", { list = out })
end
GU.autoFreecam = false

-- Libera o mouse para agir no mundo
function GU.release()
    if not GU.open then return end
    if GU.autoFreecam and not GU.freecam then GU.freecamStart() end
    GU.input = true
    GU.nav.keys = {}
    SetNuiFocus(false, false)
    GU.nui("input", { on = true })
end

-- Volta para o painel
function GU.focus()
    if not GU.open then return end
    GU.input = false
    SetNuiFocus(true, true)
    GU.nui("input", { on = false })
    if GU.tool and GU.tool.onFocus then GU.tool.onFocus() end
end

-- Liga uma ferramenta de mundo (tabela com draw(aim, dt) e input(aim, dt))
function GU.setTool(tool, release)
    if GU.tool and GU.tool ~= tool and GU.tool.stop then GU.tool.stop() end
    GU.tool = tool
    GU.nui("tool", { name = tool and tool.name or nil, label = tool and tool.label or nil })
    if tool and tool.hints then GU.hints(tool.hints) else GU.hints({}) end
    if tool and release then GU.release() end
end

function GU.stopTool(name)
    if GU.tool and (not name or GU.tool.name == name) then
        local t = GU.tool
        GU.tool = nil
        if t.stop then t.stop() end
        GU.nui("tool", { name = nil })
        GU.hints({})
    end
end

GU.cb("settings", function(d)
    if d.autoFreecam ~= nil then GU.autoFreecam = d.autoFreecam and true or false end
    return { ok = true }
end)

GU.cb("world", function(d)
    if d.on == false then GU.focus() else GU.release() end
    return { ok = true }
end)

GU.cb("stopTool", function(d)
    GU.stopTool(d.name)
    return { ok = true }
end)

-- Laço principal (só roda com a ferramenta aberta)
local function mainLoop()
    CreateThread(function()
        local last = GetGameTimer()
        while GU.open do
            local nowT = GetGameTimer()
            local dt = math.min(0.1, (nowT - last) / 1000.0)
            last = nowT

            if GU.input then
                for i = 1, #DISABLE do DisableControlAction(0, DISABLE[i], true) end
                if GU.freecam then
                    for i = 1, #DISABLE_CAM do DisableControlAction(0, DISABLE_CAM[i], true) end
                    DisableControlAction(0, 0x4D8FB4C1, true) -- andar (eixo)
                    DisableControlAction(0, 0xFDA83190, true)
                end
                if IsDisabledControlJustReleased(0, K.Panel) then GU.focus() end
                if K.FreeCam and IsDisabledControlJustPressed(0, K.FreeCam) then
                    if GU.freecam then freecamStop(); ClearFocus() else freecamStart() end
                    GU.hints(GU.tool and GU.tool.hints or {})
                end
            end

            freecamFrame(dt)

            if GU.tool then
                GU.aim = GU.raycast(Config.MaxRaycast, GU.tool.rayFlags or -1, GU.tool.ignore)
                if GU.input then
                    DrawRect(0.5, 0.5, 0.0025, 0.0045, 255, 255, 255, 220, false, false)
                    if GU.tool.input then GU.tool.input(GU.aim, dt) end
                end
                if GU.tool and GU.tool.draw then GU.tool.draw(GU.aim, dt) end
            end

            for _, t in pairs(GU.tools) do
                if t.always then t.always(dt) end
            end

            Wait(0)
        end
    end)
end

-- --------------------------------------------------------------------------
-- Abrir / fechar
-- --------------------------------------------------------------------------
local function openTool(info)
    if GU.open then
        GU.focus()
        return
    end
    GU.open = true
    LocalPlayer.state:set('gardenHideHud', true, false)
    GU.input = false
    GU.guest = info.guest and true or false
    GU.guestRules = info.guestRules or {}
    SetNuiFocus(true, true)
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    GU.nui("open", {
        resource = GetCurrentResourceName(),
        language = info.language or Config.Language,
        framework = info.framework or Config.DefaultFramework,
        storage = info.storage,
        player = GU.v2t(c, GetEntityHeading(ped)),
    })
    mainLoop()
end

local function closeTool()
    if not GU.open then return end
    GU.stopTool()
    for _, t in pairs(GU.tools) do
        if t.onClose then pcall(t.onClose) end
    end
    freecamStop()
    ClearFocus()
    GU.open = false
    if GU.lightsOnClose then CreateThread(GU.lightsOnClose) end
    LocalPlayer.state:set('gardenHideHud', false, false)
    GU.input = false
    SetNuiFocus(false, false)
    GU.nui("close")
end
GU.close = closeTool

RegisterNetEvent("gu:open", function(info) openTool(info or {}) end)
RegisterNetEvent("gu:denied", function()
    print("[Garden Ultimate] sem permissão para abrir a ferramenta")
    TriggerEvent("chat:addMessage", { args = { "Garden Ultimate", "Você não tem permissão para usar esta ferramenta." } })
end)

RegisterCommand(Config.Command, function()
    if GU.open then
        if GU.input then GU.focus() else closeTool() end
        return
    end
    TriggerServerEvent("gu:open")
end, false)

if Config.OpenKey and Config.OpenKey ~= "" and type(RegisterKeyMapping) == "function" then
    RegisterKeyMapping(Config.Command, "Garden Ultimate", "keyboard", Config.OpenKey)
end

GU.cb("close", function() closeTool(); return { ok = true } end)

-- posição atual do jogador (usada por várias abas)
GU.cb("player", function()
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local cp, cr = GU.camPos()
    return { ok = true, pos = GU.v2t(c, GetEntityHeading(ped)), cam = GU.v2t(cp), camRot = GU.v2t(cr) }
end)

-- teleporte
function GU.teleport(x, y, z, h)
    local ped = PlayerPedId()
    if GU.freecam then freecamStop() end
    RequestCollisionAtCoord(x, y, z)
    SetEntityCoords(ped, x, y, z, false, false, false, false)
    if h then SetEntityHeading(ped, h) end
    local limit = GetGameTimer() + 2000
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < limit do Wait(0) end
end

GU.cb("teleport", function(d)
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if not x or not y then return { ok = false, err = "bad_coords" } end
    if not z or d.ground then z = GU.groundZ(x, y, z or 1000.0) end
    GU.teleport(x, y, z, tonumber(d.h))
    return { ok = true }
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then return end
    if GU.open then
        LocalPlayer.state:set('gardenHideHud', false, false)
        SetNuiFocus(false, false)
        FreezeEntityPosition(PlayerPedId(), false)
    end
    if GU.freecam then
        RenderScriptCams(false, false, 0, true, true, 0)
        DestroyCam(GU.freecam.cam, false)
        ClearFocus()
    end
end)
