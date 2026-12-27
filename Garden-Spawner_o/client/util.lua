-- ============================================================================
--  Garden Spawner · utilidades (matemática, natives, desenho)
-- ============================================================================
GS = GS or {}
local U = {}
GS.U = U

local sin, cos, rad, deg, sqrt, abs = math.sin, math.cos, math.rad, math.deg, math.sqrt, math.abs
local atan2 = function(y, x) return math.atan(y, x) end

-- ---------------------------------------------------------------------------
-- Vetores
-- ---------------------------------------------------------------------------
function U.v(x, y, z) return vector3((x or 0) + 0.0, (y or 0) + 0.0, (z or 0) + 0.0) end
function U.fromT(t) return t and vector3((t.x or 0) + 0.0, (t.y or 0) + 0.0, (t.z or 0) + 0.0) or vector3(0.0, 0.0, 0.0) end
function U.toT(v) return { x = v.x + 0.0, y = v.y + 0.0, z = v.z + 0.0 } end
function U.dot(a, b) return a.x * b.x + a.y * b.y + a.z * b.z end
function U.cross(a, b) return vector3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x) end
function U.len(a) return sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
function U.norm(a)
    local l = U.len(a)
    if l < 1e-9 then return vector3(0.0, 0.0, 0.0) end
    return vector3(a.x / l, a.y / l, a.z / l)
end
function U.clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
function U.round(v, step)
    if not step or step <= 0 then return v end
    return math.floor(v / step + 0.5) * step
end
function U.wrap180(a)
    a = a % 360.0
    if a > 180.0 then a = a - 360.0 end
    return a
end

-- Gira o vetor v em volta do eixo k (unitário) por ang graus (regra da mão direita)
function U.rotateAxis(v, k, ang)
    local a = rad(ang)
    local c, s = cos(a), sin(a)
    local kv = U.dot(k, v)
    local kxv = U.cross(k, v)
    return vector3(
        v.x * c + kxv.x * s + k.x * kv * (1 - c),
        v.y * c + kxv.y * s + k.y * kv * (1 - c),
        v.z * c + kxv.z * s + k.z * kv * (1 - c))
end

-- ---------------------------------------------------------------------------
-- Rotação: ordem 2 do jogo (R = Rz(yaw) * Rx(pitch) * Ry(roll))
--   colunas da matriz = eixos locais no mundo: right (X), forward (Y), up (Z)
-- ---------------------------------------------------------------------------
function U.eulerToBasis(p, r, y)
    local a, b, g = rad(p or 0), rad(r or 0), rad(y or 0)
    local ca, sa, cb, sb, cg, sg = cos(a), sin(a), cos(b), sin(b), cos(g), sin(g)
    local right = vector3(cg * cb - sg * sa * sb, sg * cb + cg * sa * sb, -ca * sb)
    local fwd = vector3(-sg * ca, cg * ca, sa)
    local up = vector3(cg * sb + sg * sa * cb, sg * sb - cg * sa * cb, ca * cb)
    return right, fwd, up
end

function U.basisToEuler(right, fwd, up)
    local fz = U.clamp(fwd.z, -1.0, 1.0)
    local p = math.asin(fz)
    local r, y
    if abs(cos(p)) > 1e-5 then
        r = atan2(-right.z, up.z)
        y = atan2(-fwd.x, fwd.y)
    else
        r = 0.0
        y = atan2(right.y, right.x)
    end
    return deg(p), deg(r), deg(y)
end

-- Aplica uma rotação (eixo, ângulo) a uma orientação em euler e devolve o novo euler
function U.rotateEuler(rot, axis, ang)
    local r, f, u = U.eulerToBasis(rot.x, rot.y, rot.z)
    r = U.rotateAxis(r, axis, ang)
    f = U.rotateAxis(f, axis, ang)
    u = U.rotateAxis(u, axis, ang)
    local p, ro, y = U.basisToEuler(r, f, u)
    return vector3(p, ro, y)
end

-- ---------------------------------------------------------------------------
-- Tela -> mundo (mesma conta que a interface usa para desenhar o gizmo)
-- ---------------------------------------------------------------------------
function U.screenRay(camPos, camRot, fov, aspect, nx, ny, fovIsHorizontal)
    local right, fwd, up = U.eulerToBasis(camRot.x, 0.0, camRot.z)
    local tv = math.tan(rad(fov) * 0.5)
    if fovIsHorizontal then tv = tv / aspect end
    local th = tv * aspect
    local dir = fwd + right * ((nx * 2.0 - 1.0) * th) + up * ((1.0 - ny * 2.0) * tv)
    return camPos, U.norm(dir)
end

function U.raycast(from, to, ignore, flags)
    local handle = StartShapeTestRay(from.x, from.y, from.z, to.x, to.y, to.z, flags or -1, ignore or 0, 7)
    local _, hit, pos, normal, ent = GetShapeTestResult(handle)
    return hit == 1 or hit == true, pos, normal, ent or 0
end

-- ---------------------------------------------------------------------------
-- Modelos
-- ---------------------------------------------------------------------------
function U.hash(name)
    if type(name) == 'number' then return name end
    local n = tonumber(name)
    if n then return n end
    return GetHashKey(name)
end

-- Carrega o modelo. Devolve true ou false + motivo ('not_found' | 'timeout').
-- Modelos grandes (prédios, pedras, árvores) podem levar vários segundos na primeira vez,
-- e alguns props válidos respondem "não" no IsModelInCdimage: por isso tentamos pedir mesmo assim.
U.lastModelErr = nil
function U.loadModel(model, timeout)
    U.lastModelErr = nil
    if not model or model == 0 then U.lastModelErr = 'not_found' return false end
    if HasModelLoaded(model) then return true end
    local inImage = IsModelInCdimage(model) or IsModelValid(model)
    RequestModel(model, false)
    -- fora da lista do jogo: dá só 2 s de chance (prop de streaming que ainda não respondeu)
    local limit = GetGameTimer() + (inImage and (timeout or Config.ModelTimeout or 20000) or 2000)
    local nextAsk = GetGameTimer() + 1000
    while not HasModelLoaded(model) do
        local now = GetGameTimer()
        if now > limit then
            U.lastModelErr = inImage and 'timeout' or 'not_found'
            if Config.Debug then print(('[Garden Spawner] modelo %s: %s'):format(tostring(model), U.lastModelErr)) end
            return false
        end
        if now > nextAsk then RequestModel(model, false) nextAsk = now + 1000 end
        Wait(0)
    end
    return true
end

-- Cria o objeto. Se o CreateObjectNoOffset falhar, tenta o CreateObject normal.
-- Portas (p_door_*) e alguns props só nascem como "dinâmicos" e/ou em rede: tenta as combinações em ordem.
function U.createObject(model, x, y, z, net, dynamic)
    local tries = {
        { net and true or false, dynamic and true or false },
        { net and true or false, not dynamic },
        { true, true },
    }
    -- modelo que não é objeto (ped, veículo, prédio) faz o nativo estourar: não tenta criar como objeto
    -- non-object models (ped, vehicle, building) make the native throw: do not create them as objects
    if IsModelAPed(model) or IsModelAVehicle(model) then U.lastModelErr = 'bad_model' return nil end
    for _, t in ipairs(tries) do
        local ok, ent = pcall(CreateObjectNoOffset, model, x + 0.0, y + 0.0, z + 0.0, t[1], false, t[2])
        if not ok or not ent or ent == 0 then
            ok, ent = pcall(CreateObject, model, x + 0.0, y + 0.0, z + 0.0, t[1], false, t[2])
            if not ok then ent = nil end
        end
        if ent and ent ~= 0 then return ent end
    end
    U.lastModelErr = 'create_fail'
    return nil
end

local dimsCache = {}
function U.dims(model)
    local d = dimsCache[model]
    if d then return d[1], d[2] end
    local a, b = GetModelDimensions(model)
    if not a or not b then return vector3(-0.5, -0.5, 0.0), vector3(0.5, 0.5, 1.0) end
    local mn = vector3(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z))
    local mx = vector3(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z))
    dimsCache[model] = { mn, mx }
    return mn, mx
end

function U.requestControl(ent)
    if not DoesEntityExist(ent) then return end
    if not NetworkGetEntityIsNetworked(ent) then return end
    if NetworkHasControlOfEntity(ent) then return end
    NetworkRequestControlOfEntity(ent)
    local t = 60
    while not NetworkHasControlOfEntity(ent) and t > 0 do
        Wait(0)
        t = t - 1
    end
end

-- ---------------------------------------------------------------------------
-- Natives do RDR3 que não têm nome no Lua
-- ---------------------------------------------------------------------------
local N = Citizen.InvokeNative
function U.setLightsIntensity(e, v) N(0x07C0F87AAC57F2E4, e, v + 0.0) end
function U.setLightsColor(e, r, g, b) N(0x6EC2A67962296F49, e, r, g, b) end
function U.setLightsType(e, t) N(0xAB72C67163DC4DB4, e, t) end
function U.createPed(model, x, y, z, heading, net)
    return N(0xD49F9B0955C367DE, model, x + 0.0, y + 0.0, z + 0.0, heading + 0.0, net, false, false, false, Citizen.ResultAsInteger())
end
function U.randomOutfit(ped) N(0x283978A15512B2FE, ped, true) end
function U.requestPropset(h) return N(0xF3DE57A46D5585E9, h) end
function U.releasePropset(h) return N(0xB1964A83B345B4AB, h) end
function U.hasPropsetLoaded(h) return N(0x48A88FC684C55FDC, h) end
function U.createPropset(h, x, y, z, heading)
    return N(0xE65C5CBA95F0E510, h, x + 0.0, y + 0.0, z + 0.0, 0, heading + 0.0, 0.0, false, false, Citizen.ResultAsInteger())
end
function U.deletePropset(ps) return N(0x58AC173A55D9D7B4, ps, false, false) end
function U.propsetLoaded(ps) return N(0xF42DB680A8B2A4D9, ps) end
function U.propsetEntities(ps, itemset) return N(0x738271B660FE0695, ps, itemset, 0, false, false, Citizen.ResultAsInteger()) end
function U.isPickupTypeValid(h) return N(0x007BD043587F7C82, h) end
function U.placeOnGround(e) return N(0x9587913B9E772D29, e, false) end
function U.isPedUsingScenarioHash(ped, h) return N(0x34D6AC1157C8226C, ped, h) end
function U.setWalkStyle(ped, base, style)
    N(0x923583741DC87BCE, ped, base)
    N(0x89F5E7ADECCCB49C, ped, style)
end
function U.giveWeapon(ped, hash)
    N(0x5E3BDDBCB83F3D84, ped, hash, 500, true, false, 0, false, 0.5, 1.0, 0, false, 0.0, false)
end

-- ---------------------------------------------------------------------------
-- Desenho no mundo
-- ---------------------------------------------------------------------------
local function line(a, b, r, g, bl, al)
    DrawLine(a.x, a.y, a.z, b.x, b.y, b.z, r, g, bl, al)
end
U.line = line

function U.drawBox(ent, r, g, b, a, sxy, sz)
    local mn, mx = U.dims(GetEntityModel(ent))
    if (sxy and sxy ~= 1.0) or (sz and sz ~= 1.0) then
        sxy, sz = sxy or 1.0, sz or 1.0
        mn = vector3(mn.x * sxy, mn.y * sxy, mn.z * sz)
        mx = vector3(mx.x * sxy, mx.y * sxy, mx.z * sz)
    end
    local o = GetOffsetFromEntityInWorldCoords
    local p1 = o(ent, mn.x, mn.y, mn.z)
    local p2 = o(ent, mx.x, mn.y, mn.z)
    local p3 = o(ent, mx.x, mx.y, mn.z)
    local p4 = o(ent, mn.x, mx.y, mn.z)
    local p5 = o(ent, mn.x, mn.y, mx.z)
    local p6 = o(ent, mx.x, mn.y, mx.z)
    local p7 = o(ent, mx.x, mx.y, mx.z)
    local p8 = o(ent, mn.x, mx.y, mx.z)
    line(p1, p2, r, g, b, a) line(p2, p3, r, g, b, a) line(p3, p4, r, g, b, a) line(p4, p1, r, g, b, a)
    line(p5, p6, r, g, b, a) line(p6, p7, r, g, b, a) line(p7, p8, r, g, b, a) line(p8, p5, r, g, b, a)
    line(p1, p5, r, g, b, a) line(p2, p6, r, g, b, a) line(p3, p7, r, g, b, a) line(p4, p8, r, g, b, a)
end

function U.drawText3d(pos, text, scale)
    local on, sx, sy = GetScreenCoordFromWorldCoord(pos.x, pos.y, pos.z)
    if not on then return end
    SetTextScale(scale or 0.3, scale or 0.3)
    SetTextFontForCurrentCommand(1)
    SetTextColor(255, 255, 255, 230)
    SetTextCentre(true)
    DisplayText(CreateVarString(10, 'LITERAL_STRING', text), sx, sy)
end

function U.drawCross(p, size, r, g, b, a)
    line(p - vector3(size, 0, 0), p + vector3(size, 0, 0), r, g, b, a)
    line(p - vector3(0, size, 0), p + vector3(0, size, 0), r, g, b, a)
    line(p - vector3(0, 0, size), p + vector3(0, 0, size), r, g, b, a)
end

function U.dbg(...)
    if Config.Debug then print('^5[Garden Spawner]^7', ...) end
end

function U.deepcopy(t)
    if type(t) ~= 'table' then return t end
    local o = {}
    for k, v in pairs(t) do o[k] = U.deepcopy(v) end
    return o
end
