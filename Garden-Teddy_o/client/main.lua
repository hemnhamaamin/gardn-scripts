-- ============================================================================
--  Garden Teddy · cliente / client  (v1.2.0)
--  · Item (dois cliques) tira/guarda a pelúcia · painel: segurar tecla, apertar tecla ou /teddy (Config.OpenMode)
--  · Cada cliente desenha as pelúcias de quem está perto (objeto local, hélice gira)
--  · A pelúcia fica PRESA num osso das costas com números fixos: acompanha só o corpo,
--    não escorrega nem muda de lugar. Os mesmos números vão para todos os jogadores.
--  · Item (double click) takes out/stores the plushie · HOLD ALT = small side panel
--  · The plushie is LOCKED to a back bone with fixed numbers: it only follows the body,
--    never slides. Everyone receives the exact same numbers.
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('gteddy_lang') if k == 'pt' or k == 'en' then lang = k end end
local perm = { collection = false, admin = false }
local mine = nil            -- { id, s, a, o, iv, c }
local Live = {}             -- [serverId] = { id, ent, prop, t0, sig }
local panel = { open = false, pinned = false }
local holdAnim = nil
local srvOffset = 0         -- relógio do servidor (s) − relógio local / server clock − local clock

local function T(k, ...) return LT(lang, k, ...) end
local function notify(k, kind, ...) ClientBridge.Notify(T(k, ...), kind, lang) end
local function tlabel(t) return t and LL(t.label, lang) or '' end
local function srvNow() return GetGameTimer() / 1000.0 + srvOffset end

-- ---------------------------------------------------------------------------
-- como abrir o painel / how to open the panel (Config.OpenMode + Config.OpenKey)
-- ---------------------------------------------------------------------------
local KEYS = {
    LALT = 0x8AAA0AD4, ALT = 0x8AAA0AD4, LCTRL = 0xDB096B85, CTRL = 0xDB096B85, LSHIFT = 0x8FFC75D6, SHIFT = 0x8FFC75D6,
    SPACE = 0xD9D0E1C0, SPACEBAR = 0xD9D0E1C0, ENTER = 0xC7B5340A, BACKSPACE = 0x156F7119, TAB = 0xB238FE0B,
    DEL = 0x4AF4D473, PGUP = 0x446258B6, PGDN = 0x3C3DD371, F1 = 0xA8E3F467, F4 = 0x1F6D95E5, F6 = 0x3C0A40F2,
    B = 0x4CC0E2FE, C = 0x9959A6F0, G = 0x760A9C6F, H = 0x24978A28, I = 0xC1989F95, J = 0xF3830D8E, L = 0x80F28E95,
    M = 0xE31C6A41, N = 0x4BC9DABB, O = 0xF1301666, P = 0xD82E0BD2, U = 0xD8F73058, V = 0x7F8D09B8, X = 0x8CC9CD42,
    Z = 0x26E9DC00, ['1'] = 0xE6F612E4, ['2'] = 0x1CE6D9EB, ['3'] = 0x4F49CC4C, ['4'] = 0x8F9F9E58,
    ['5'] = 0xAB62E997, ['6'] = 0xA1FDE2A6, ['7'] = 0xB03A913B, ['8'] = 0x42385422,
}
local KEYNAME = { LALT = 'ALT', LCTRL = 'CTRL', LSHIFT = 'SHIFT', SPACEBAR = 'SPACE' }
local OPEN_MODE = (Config.OpenMode == 'toggle' or Config.OpenMode == 'command') and Config.OpenMode or 'hold'
local OPEN_KEY, OPEN_KEY_LABEL
do
    local k = Config.OpenKey
    if k == nil then k = Config.PanelKey or 'LALT' end   -- config antigo / old config
    if type(k) == 'number' then
        OPEN_KEY, OPEN_KEY_LABEL = k, 'ALT'
        for name, h in pairs(KEYS) do if h == k and #name <= 9 then OPEN_KEY_LABEL = KEYNAME[name] or name break end end
    else
        local up = tostring(k):upper()
        OPEN_KEY = KEYS[up]
        if not OPEN_KEY then
            print(('^3[Garden-Teddy] Config.OpenKey = %s não existe na lista, usando ALT / not in the list, using ALT^0'):format(tostring(k)))
            OPEN_KEY, up = KEYS.LALT, 'LALT'
        end
        OPEN_KEY_LABEL = KEYNAME[up] or up
    end
end
local function openHint()
    if OPEN_MODE == 'toggle' then return T('hint_toggle', OPEN_KEY_LABEL) end
    if OPEN_MODE == 'command' then return T('hint_command', Config.Commands.panel) end
    return T('hint_hold', OPEN_KEY_LABEL)
end

RegisterNetEvent('gteddy:notify', function(k, kind, ...) notify(k, kind, ...) end)
RegisterNetEvent('gteddy:perm', function(p)
    if type(p) ~= 'table' then return end
    perm = p
    if p.time then srvOffset = p.time - GetGameTimer() / 1000.0 end
end)
CreateThread(function() Wait(2500) TriggerServerEvent('gteddy:ready') end)

-- ---------------------------------------------------------------------------
-- matemática de rotação / rotation math
-- ---------------------------------------------------------------------------
local ORDERS = { 'ZXY', 'ZYX', 'YXZ', 'XYZ', 'XZY', 'YZX' }
local function vsub(a, b) return { a[1] - b[1], a[2] - b[2], a[3] - b[3] } end
local function vdot(a, b) return a[1] * b[1] + a[2] * b[2] + a[3] * b[3] end
local function Rx(a) local c, s = math.cos(a), math.sin(a) return { { 1, 0, 0 }, { 0, c, -s }, { 0, s, c } } end
local function Ry(a) local c, s = math.cos(a), math.sin(a) return { { c, 0, s }, { 0, 1, 0 }, { -s, 0, c } } end
local function Rz(a) local c, s = math.cos(a), math.sin(a) return { { c, -s, 0 }, { s, c, 0 }, { 0, 0, 1 } } end
local RF = { X = Rx, Y = Ry, Z = Rz }
local function mul(A, B)
    local C = { { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 } }
    for i = 1, 3 do for j = 1, 3 do C[i][j] = A[i][1] * B[1][j] + A[i][2] * B[2][j] + A[i][3] * B[3][j] end end
    return C
end
local function trn(A) return { { A[1][1], A[2][1], A[3][1] }, { A[1][2], A[2][2], A[3][2] }, { A[1][3], A[2][3], A[3][3] } } end
local function fromCols(c) return { { c[1][1], c[2][1], c[3][1] }, { c[1][2], c[2][2], c[3][2] }, { c[1][3], c[2][3], c[3][3] } } end
local function euler(order, e)
    local ang = { X = math.rad(e[1]), Y = math.rad(e[2]), Z = math.rad(e[3]) }
    local a, b, c = order:sub(1, 1), order:sub(2, 2), order:sub(3, 3)
    return mul(mul(RF[a](ang[a]), RF[b](ang[b])), RF[c](ang[c]))
end
local function merr(A, B) local s = 0 for i = 1, 3 do for j = 1, 3 do local d = A[i][j] - B[i][j] s = s + d * d end end return s end
local IX = { X = 1, Y = 2, Z = 3 }
local CYCLIC = { XYZ = true, YZX = true, ZXY = true }
local function solveEuler(order, R)   -- fórmula fechada / closed form
    local i, j, k = IX[order:sub(1, 1)], IX[order:sub(2, 2)], IX[order:sub(3, 3)]
    local sg = CYCLIC[order] and 1 or -1
    local sb = math.max(-1.0, math.min(1.0, sg * R[i][k]))
    local b = math.asin(sb)
    local a, c
    if math.cos(b) > 1e-6 then
        a = math.atan(-sg * R[j][k], R[k][k])
        c = math.atan(-sg * R[i][j], R[i][i])
    else
        c = 0.0
        a = math.atan(sg * R[k][j], R[j][j])
    end
    local e = { 0.0, 0.0, 0.0 }
    e[i], e[j], e[k] = math.deg(a), math.deg(b), math.deg(c)
    return e
end
local function r4(v) return math.floor(v * 10000 + 0.5) / 10000 end

-- eixos (colunas) e origem de uma entidade no mundo / entity axes (columns) and origin in world
local function frameOf(e)
    local p = GetEntityCoords(e)
    local o = { p.x, p.y, p.z }
    local x = GetOffsetFromEntityInWorldCoords(e, 1.0, 0.0, 0.0)
    local y = GetOffsetFromEntityInWorldCoords(e, 0.0, 1.0, 0.0)
    local z = GetOffsetFromEntityInWorldCoords(e, 0.0, 0.0, 1.0)
    return { vsub({ x.x, x.y, x.z }, o), vsub({ y.x, y.y, y.z }, o), vsub({ z.x, z.y, z.z }, o) }, o
end

local function boneIndex(ped, name)
    if not name or name == 'root' then return 0 end
    local b = GetEntityBoneIndexByName(ped, name)
    return (b and b >= 0) and b or -1
end
local function attach(e, to, bone, x, y, z, rx, ry, rz)
    AttachEntityToEntity(e, to, bone, x + 0.0, y + 0.0, z + 0.0, rx + 0.0, ry + 0.0, rz + 0.0, false, false, false, false, 2, true)
end

-- ---------------------------------------------------------------------------
-- CALIBRAÇÃO (só o dono, uma vez por modelo de personagem e lugar, fica salva no PC)
--  Mede o osso das costas em relação ao corpo, parado, com um ajudante invisível.
--  Descobre também a ordem dos ângulos do motor (gira o ajudante num ângulo de teste).
-- CALIBRATION (owner only, once per ped model and spot, saved on the PC)
-- ---------------------------------------------------------------------------
local function calKey(slot) return ('gteddy_cal_%s_%s'):format(slot, GetEntityModel(PlayerPedId())) end
local function loadCal(slot)
    local raw = GetResourceKvpString(calKey(slot))
    local ok, c = pcall(json.decode, raw or '')
    if ok and type(c) == 'table' and type(c.B) == 'table' and #c.B == 9 and type(c.bb) == 'table' and c.b and c.ord then return c end
    return nil
end

local function followBoneName(ped)
    for _, n in ipairs(Config.Follow or {}) do
        if boneIndex(ped, n) > 0 then return n end
    end
    return nil
end

local function waitStill(ped, ms)
    local limit = GetGameTimer() + ms
    local since = nil
    while GetGameTimer() < limit do
        if GetEntitySpeed(ped) < 0.05 and not IsPedRagdoll(ped) then
            since = since or GetGameTimer()
            if GetGameTimer() - since > 600 then return true end
        else
            since = nil
        end
        Wait(50)
    end
    return false
end

local function calibrate(slot, model)
    local ped = PlayerPedId()
    local name = followBoneName(ped)
    if not name then return nil end
    local bone = boneIndex(ped, name)
    local h = joaat(model)
    RequestModel(h)
    local lim = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < lim do Wait(0) end
    if not HasModelLoaded(h) then return nil end
    waitStill(ped, 3000)
    local c = GetEntityCoords(ped)
    local e = CreateObject(h, c.x, c.y, c.z, false, false, false, false, false)
    if not e or e == 0 then return nil end
    SetEntityVisible(e, false)
    SetEntityCollision(e, false, false)
    SetEntityAsMissionEntity(e, true, true)
    -- 1) osso em relação ao corpo / bone relative to body
    attach(e, ped, bone, 0, 0, 0, 0, 0, 0)
    Wait(0) Wait(0)
    local H, hp = frameOf(e)
    local P, pp = frameOf(ped)
    -- 2) ordem dos ângulos / euler order
    local test = { 30.0, -20.0, 40.0 }
    attach(e, ped, bone, 0, 0, 0, test[1], test[2], test[3])
    Wait(0) Wait(0)
    local Ht = frameOf(e)
    SetEntityAsMissionEntity(e, true, true) DeleteEntity(e)
    local cols = {}
    for j = 1, 3 do cols[j] = { vdot(H[1], Ht[j]), vdot(H[2], Ht[j]), vdot(H[3], Ht[j]) } end
    local M = fromCols(cols)
    local ord, best = 'ZXY', 1e9
    for _, o in ipairs(ORDERS) do
        local er = merr(euler(o, test), M)
        if er < best then ord, best = o, er end
    end
    local bc, d = {}, vsub(hp, pp)
    for j = 1, 3 do bc[j] = { vdot(P[1], H[j]), vdot(P[2], H[j]), vdot(P[3], H[j]) } end
    local B = fromCols(bc)
    local cal = {
        b = name, ord = ord, err = best,
        B = { r4(B[1][1]), r4(B[1][2]), r4(B[1][3]), r4(B[2][1]), r4(B[2][2]), r4(B[2][3]), r4(B[3][1]), r4(B[3][2]), r4(B[3][3]) },
        bb = { r4(vdot(P[1], d)), r4(vdot(P[2], d)), r4(vdot(P[3], d)) },
    }
    SetResourceKvp(calKey(slot), json.encode(cal))
    return cal
end

-- números do corpo → números do osso (igual em todos os clientes) / body numbers → bone numbers (same on every client)
local function toBone(c, x, y, z, rx, ry, rz)
    local B = { { c.B[1], c.B[2], c.B[3] }, { c.B[4], c.B[5], c.B[6] }, { c.B[7], c.B[8], c.B[9] } }
    local d = { x - c.bb[1], y - c.bb[2], z - c.bb[3] }
    local lx = B[1][1] * d[1] + B[2][1] * d[2] + B[3][1] * d[3]
    local ly = B[1][2] * d[1] + B[2][2] * d[2] + B[3][2] * d[3]
    local lz = B[1][3] * d[1] + B[2][3] * d[2] + B[3][3] * d[3]
    local e = solveEuler(c.ord, mul(trn(B), euler(c.ord, { rx, ry, rz })))
    return lx, ly, lz, e[1], e[2], e[3]
end

-- ---------------------------------------------------------------------------
-- posição salva (números do corpo) por pelúcia e lugar / saved body numbers per plushie and spot
-- ---------------------------------------------------------------------------
local function offKey(id, slot) return ('gteddy_o_%s_%s'):format(id, slot) end
local function defOff(slot)
    local s = Config.Slots[slot] or Config.Slots[Config.Default.slot]
    return { s.pos[1] + 0.0, s.pos[2] + 0.0, s.pos[3] + 0.0, s.rot[1] + 0.0, s.rot[2] + 0.0, s.rot[3] + 0.0 }
end
local function getOff(id, slot)
    local raw = GetResourceKvpString(offKey(id, slot))
    if raw then
        local ok, t = pcall(json.decode, raw)
        if ok and type(t) == 'table' and #t == 6 then return t end
    end
    return defOff(slot)
end
local function lastOf(t)
    local raw = GetResourceKvpString('gteddy_last_' .. t.id)
    local ok, v = pcall(json.decode, raw or '')
    local d = t.flyer and Config.DefaultFlyer or Config.Default
    if ok and type(v) == 'table' and Config.Slots[v.s] and Config.Anims[v.a] then
        if Config.Anims[v.a].flyer and not t.flyer then v.a = d.anim end
        return v.s, v.a, tonumber(v.iv) or 0
    end
    return d.slot, d.anim, 0
end
local function saveLast() if mine then SetResourceKvp('gteddy_last_' .. mine.id, json.encode({ s = mine.s, a = mine.a, iv = mine.iv })) end end

-- lugar segue o tronco? / does the spot follow the torso?
local function follows(slot)
    local s = Config.Slots[slot]
    return s and (not s.bone or s.bone == 'root') and s.follow ~= false
end
local function calFor(slot, model)
    if not follows(slot) then return nil end
    return loadCal(slot) or calibrate(slot, model)
end

-- ---------------------------------------------------------------------------
-- modelos / models
-- ---------------------------------------------------------------------------
local function installed(name) return IsModelInCdimage(joaat(name)) end
local function spawnObj(name, c)   -- sem travar / non-blocking
    local h = joaat(name)
    if not IsModelInCdimage(h) then return nil, 'missing' end
    if not HasModelLoaded(h) then RequestModel(h) return nil, 'loading' end
    local e = CreateObject(h, c.x, c.y, c.z + 0.5, false, false, false, false, false)
    if not e or e == 0 then return nil, 'fail' end
    SetEntityCollision(e, false, false)
    SetEntityAsMissionEntity(e, true, true)
    return e
end
local function delObj(e) if e and DoesEntityExist(e) then SetEntityAsMissionEntity(e, true, true) DeleteEntity(e) end end
local function drop(sid)
    local L = Live[sid]
    if not L then return end
    delObj(L.prop) delObj(L.ent)
    Live[sid] = nil
end

-- ---------------------------------------------------------------------------
-- animação do braço ao segurar (opcional) / arm animation while holding (optional)
-- ---------------------------------------------------------------------------
local function stopHold()
    if holdAnim then StopAnimTask(PlayerPedId(), holdAnim.dict, holdAnim.name, 1.0) holdAnim = nil end
end
local function applyHold()
    stopHold()
    local s = mine and Config.Slots[mine.s]
    local a = s and s.anim
    if not a or not a.dict or mine.a == 'voar' or mine.a == 'orbitar' then return end
    RequestAnimDict(a.dict)
    local limit = GetGameTimer() + 3000
    while not HasAnimDictLoaded(a.dict) and GetGameTimer() < limit do Wait(0) end
    if not HasAnimDictLoaded(a.dict) then return end
    TaskPlayAnim(PlayerPedId(), a.dict, a.name, 4.0, -4.0, -1, a.flag or 31, 0.0, false, false, false)
    holdAnim = a
end

-- ---------------------------------------------------------------------------
-- enviar para o servidor / push to server
-- ---------------------------------------------------------------------------
local pushAt = nil
local function send() if mine then TriggerServerEvent('gteddy:update', mine.s, mine.a, mine.o, mine.iv, mine.c) end end
local function push(now)
    if not mine then return end
    saveLast()
    if now then pushAt = nil send() return end
    local first = pushAt == nil
    pushAt = GetGameTimer() + 300
    if first then
        CreateThread(function()
            while pushAt and GetGameTimer() < pushAt do Wait(50) end
            if pushAt and mine then pushAt = nil send() end
        end)
    end
end

-- ---------------------------------------------------------------------------
-- painel / panel
-- ---------------------------------------------------------------------------
local function payload()
    local t = mine and GT.ById[mine.id]
    local list = {}
    if perm.collection then
        for _, x in ipairs(GT.Teddies) do
            if GT.Enabled(x) then list[#list + 1] = { id = x.id, label = tlabel(x), cat = LL(x.cat, lang), flyer = x.flyer == true } end
        end
    end
    local slots = {}
    for _, k in ipairs(Config.SlotOrder) do if Config.Slots[k] then slots[#slots + 1] = { id = k, label = LL(Config.Slots[k].label, lang) } end end
    local anims = {}
    for _, k in ipairs(Config.AnimOrder) do
        local a = Config.Anims[k]
        if a and (not a.flyer or (t and t.flyer)) then anims[#anims + 1] = { id = k, label = LL(a, lang) } end
    end
    return {
        lang = lang, side = Config.PanelSide, pinned = panel.pinned,
        cur = t and { id = t.id, label = tlabel(t), cat = LL(t.cat, lang), flyer = t.flyer == true, s = mine.s, a = mine.a, o = mine.o, iv = mine.iv or 0 } or nil,
        slots = slots, anims = anims, list = list, intervals = Config.Intervals,
    }
end
local function refresh() if panel.open then SendNUIMessage({ action = 'data', data = payload() }) end end
-- keep = jogo continua recebendo teclas (segurar/apertar tecla) / game keeps receiving keys
local function openPanel(pinned, keep)
    panel.open, panel.pinned, panel.keep = true, pinned, keep == true or not pinned
    SendNUIMessage({ action = 'open', data = payload() })
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(panel.keep)
end
local function closePanel()
    if not panel.open then return end
    panel.open, panel.pinned, panel.keep = false, false, false
    SendNUIMessage({ action = 'close' })
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
end

-- ---------------------------------------------------------------------------
-- tirar / guardar · take out / store
-- ---------------------------------------------------------------------------
local busy = false
local function show(id)
    if busy then return end
    local t = GT.ById[tonumber(id) or 0]
    if not t then return end
    if not GT.Enabled(t) then return notify('pack_off', 'error') end
    if not installed(t.model) or (t.prop and not installed(t.prop.model)) then return notify('not_installed', 'error', t.model) end
    busy = true
    CreateThread(function()
        local s, a, iv = lastOf(t)
        local c = calFor(s, t.model)
        mine = { id = t.id, s = s, a = a, o = getOff(t.id, s), iv = iv, c = c }
        TriggerServerEvent('gteddy:show', t.id, s, a, mine.o, iv, c)
        applyHold()
        notify('out', 'success', tlabel(t), openHint())
        refresh()
        busy = false
    end)
end

local function store(silent)
    if not mine then return end
    local t = GT.ById[mine.id]
    mine = nil
    stopHold()
    TriggerServerEvent('gteddy:hide')
    if not silent and t then notify('stored', 'info', tlabel(t)) end
    if panel.open and not panel.pinned then closePanel() else refresh() end
end

RegisterNetEvent('gteddy:use', function(id)
    if mine and mine.id == id then store() else show(id) end
end)
RegisterNetEvent('gteddy:rejected', function() mine = nil stopHold() refresh() end)
RegisterNetEvent('gteddy:lost', function(id)
    if mine and mine.id == id then mine = nil stopHold() refresh() end
    local t = GT.ById[id]
    if t then notify('lost_item', 'warning', tlabel(t)) end
end)

RegisterCommand(Config.Commands.panel, function()
    if panel.open then return closePanel() end
    if not mine and not perm.collection then return notify('nothing_out', 'info') end
    openPanel(true)
end, false)
RegisterCommand(Config.Commands.store, function()
    if mine then store() else notify('nothing_out', 'info') end
end, false)
-- refaz a medição do osso (se trocou de roupa/personagem e ficou estranho) / redo bone measurement
RegisterCommand('teddycalibrar', function()
    if not mine then return notify('nothing_out', 'info') end
    if not follows(mine.s) then return end
    DeleteResourceKvp(calKey(mine.s))
    local t = GT.ById[mine.id]
    CreateThread(function()
        mine.c = calibrate(mine.s, t.model)
        push(true)
        notify('calibrated', 'success')
    end)
end, false)

-- ---------------------------------------------------------------------------
-- NUI
-- ---------------------------------------------------------------------------
RegisterNUICallback('slot', function(d, cb)
    cb('ok')
    if not mine or not Config.Slots[d.id] or busy then return end
    busy = true
    CreateThread(function()
        local t = GT.ById[mine.id]
        local c = calFor(d.id, t.model)
        if mine then
            mine.s, mine.c = d.id, c
            mine.o = getOff(mine.id, d.id)
            if mine.a == 'voar' or mine.a == 'orbitar' then mine.a = 'parado' end
            push(true) applyHold() refresh()
        end
        busy = false
    end)
end)
RegisterNUICallback('anim', function(d, cb)
    local a = Config.Anims[d.id]
    local t = mine and GT.ById[mine.id]
    if t and a and (not a.flyer or t.flyer) then
        mine.a = d.id
        push(true)
        if d.id == 'voar' or d.id == 'orbitar' then stopHold() else applyHold() end
        refresh()
    end
    cb('ok')
end)
RegisterNUICallback('interval', function(d, cb)
    local v = tonumber(d.v) or 0
    local okv = v == 0
    for _, x in ipairs(Config.Intervals or {}) do if x == v then okv = true end end
    if mine and okv then mine.iv = v push(true) refresh() end
    cb('ok')
end)
RegisterNUICallback('nudge', function(d, cb)
    local i, dir = tonumber(d.i), tonumber(d.dir) or 0
    if mine and i and i >= 1 and i <= 6 then
        local st = Config.Step
        local step = i <= 3 and (d.fine and st.moveFine or st.move) or (d.fine and st.rotFine or st.rot)
        mine.o[i] = r4(mine.o[i] + dir * step)
        SetResourceKvp(offKey(mine.id, mine.s), json.encode(mine.o))
        push(false) refresh()
    end
    cb('ok')
end)
RegisterNUICallback('reset', function(_, cb)
    if mine then
        DeleteResourceKvp(offKey(mine.id, mine.s))
        mine.o = defOff(mine.s)
        push(true) refresh()
        notify('reset', 'info')
    end
    cb('ok')
end)
RegisterNUICallback('copy', function(_, cb)
    if mine then
        local o, s = mine.o, Config.Slots[mine.s]
        print(('%s = { bone = \'%s\', pos = { %.3f, %.3f, %.3f }, rot = { %.1f, %.1f, %.1f } },'):format(mine.s, s.bone or 'root', o[1], o[2], o[3], o[4], o[5], o[6]))
        notify('copied', 'info')
    end
    cb('ok')
end)
RegisterNUICallback('store', function(_, cb) store() cb('ok') end)
RegisterNUICallback('pick', function(d, cb)
    local id = tonumber(d.id)
    if perm.collection and id then
        if mine and mine.id == id then store() else show(id) end
    end
    cb('ok')
end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then
        lang = d.lang
        SetResourceKvp('gteddy_lang', lang)
        notify('lang_set', 'info')
        refresh()
    end
    cb('ok')
end)
RegisterNUICallback('close', function(_, cb) closePanel() cb('ok') end)

-- trava câmera/ataque enquanto o painel está aberto com o jogo recebendo teclas
-- locks camera/attack while the panel is open and the game still receives keys
local function lockLook()
    DisableControlAction(0, 0xA987235F, true)   -- olhar / look LR
    DisableControlAction(0, 0xD2047988, true)   -- olhar / look UD
    DisableControlAction(0, 0x07CE1E61, true)   -- atacar / attack
    DisableControlAction(0, 0xF84FA74F, true)   -- mirar / aim
end
local function keyPressed() return IsControlPressed(0, OPEN_KEY) or IsDisabledControlPressed(0, OPEN_KEY) end
local function keyJustPressed() return IsControlJustPressed(0, OPEN_KEY) or IsDisabledControlJustPressed(0, OPEN_KEY) end

if OPEN_MODE == 'hold' then
    -- SEGURAR a tecla = painel aberto; soltou, fecha / HOLD the key = panel open; release closes
    CreateThread(function()
        while true do
            local w = 250
            if mine and not panel.pinned then
                w = 0
                local held = keyPressed()
                if held and not panel.open and not IsPauseMenuActive() then openPanel(false)
                elseif not held and panel.open then closePanel() end
                if panel.open then lockLook() end
            end
            Wait(w)
        end
    end)
elseif OPEN_MODE == 'toggle' then
    -- APERTAR a tecla = abre; apertar de novo (ou ESC / ✕) = fecha / PRESS = open; press again (or ESC / ✕) = close
    CreateThread(function()
        while true do
            local w = 250
            if mine or perm.collection or panel.open then
                w = 0
                if keyJustPressed() then
                    if panel.open then closePanel()
                    elseif not IsPauseMenuActive() and (mine or perm.collection) then openPanel(true, true) end
                end
                if panel.open and panel.keep then
                    lockLook()
                    if IsPauseMenuActive() then closePanel() end
                end
            end
            Wait(w)
        end
    end)
end
-- 'command': só /teddy / only /teddy

-- ---------------------------------------------------------------------------
-- desenho / drawing
-- ---------------------------------------------------------------------------
-- prende no corpo; só re-prende quando algo muda (parado = 1 vez) / attach; only re-attach on change
local function place(L, ped, st, x, y, z, rx, ry, rz, moving)
    local s = Config.Slots[st.s] or {}
    local c = st.c
    local bone, lx, ly, lz, ex, ey, ez
    if type(c) == 'table' and c.b and follows(st.s) then
        bone = boneIndex(ped, c.b)
        if bone > 0 then
            lx, ly, lz, ex, ey, ez = toBone(c, x, y, z, rx, ry, rz)
        end
    end
    if not lx then
        bone = (s.bone and s.bone ~= 'root') and boneIndex(ped, s.bone) or 0
        if bone < 0 then bone = 0 end
        lx, ly, lz, ex, ey, ez = x, y, z, rx, ry, rz
    end
    if moving then
        attach(L.ent, ped, bone, lx, ly, lz, ex, ey, ez)
        L.sig = nil
        return
    end
    local sig = table.concat({ ped, bone, r4(lx), r4(ly), r4(lz), r4(ex), r4(ey), r4(ez) }, ':')
    if sig ~= L.sig or not IsEntityAttachedToEntity(L.ent, ped) then
        L.sig = sig
        attach(L.ent, ped, bone, lx, ly, lz, ex, ey, ez)
    end
end

-- qual ação está tocando agora e há quanto tempo (s) / which action is playing and for how long
local function currentAnim(st, L, now)
    local iv = tonumber(st.iv) or 0
    local a = Config.Anims[st.a]
    if not a or st.a == 'parado' then return 'parado', 0 end
    if iv <= 0 then return st.a, (now - L.t0) / 1000.0 end           -- manual: contínua / continuous
    local dur = a.dur or 4.0
    local base = tonumber(st.n) or 0
    local ph = (srvNow() - base) % iv
    if ph < dur then return st.a, ph end
    return 'parado', 0
end

local function animate(L, ped, st, isMe, now, t)
    local o = st.o or defOff(st.s)
    local x, y, z, rx, ry, rz = o[1], o[2], o[3], o[4], o[5], o[6]
    local an, sec = currentAnim(st, L, now)
    local a = Config.Anims[an] or Config.Anims.parado
    if an == 'voar' or an == 'orbitar' then
        L.sig = nil
        if IsEntityAttached(L.ent) then DetachEntity(L.ent, false, false) end
        local ang = math.rad(sec * (a.speed or 60.0))
        local pc = GetEntityCoords(ped)
        local R = a.radius or 1.0
        local h = (a.height or 0.8) + math.sin(sec * 1.7) * (a.bob or 0.0)
        local vx, vy = -math.sin(ang), math.cos(ang)
        local yaw = math.deg(math.atan(vx, -vy))           -- frente do modelo = −Y / model front = −Y
        local roll = -(a.bank or 0.0)
        local pitch = math.sin(sec * 1.7) * ((a.bank or 0.0) * 0.25)
        SetEntityCoordsNoOffset(L.ent, pc.x + math.cos(ang) * R, pc.y + math.sin(ang) * R, pc.z + h, false, false, false)
        SetEntityRotation(L.ent, pitch, roll, yaw, 2, true)
    else
        local moving = true
        if an == 'flutuar' then
            z = z + math.sin(sec * (a.speed or 2.0)) * (a.amp or 0.03)
        elseif an == 'balancar' then
            ry = ry + math.sin(sec * (a.speed or 2.5)) * (a.deg or 12.0)
        elseif an == 'girar' then
            rz = rz + (sec * (a.speed or 90.0)) % 360.0
        elseif an == 'pular' then
            z = z + math.abs(math.sin(sec * (a.speed or 4.0))) * (a.height or 0.06)
        elseif an == 'jogar' then
            local tt = a.time or 1.1
            local u = ((tonumber(st.iv) or 0) > 0) and (sec / tt) or nil
            if not u then
                L.toss = L.toss or now
                u = (now - L.toss) / (tt * 1000.0)
            end
            if u < 1.0 then
                z = z + 4.0 * (a.height or 0.8) * u * (1.0 - u)
                rx = rx + u * 360.0
            else
                L.toss = nil
                moving = false
                if isMe and mine and mine.a == 'jogar' and (mine.iv or 0) <= 0 then mine.a = 'parado' push(true) refresh() end
            end
        else
            moving = false   -- parado: prende uma vez só / still: attach once
        end
        if an ~= 'jogar' then L.toss = nil end
        place(L, ped, st, x, y, z, rx, ry, rz, moving)
    end
    if t.prop and L.prop and DoesEntityExist(L.prop) then
        local ang = ((now / 1000.0) * (Config.PropellerSpeed or 1440.0)) % 360.0
        local p = t.prop.pos
        if t.prop.axis == 'z' then attach(L.prop, L.ent, 0, p[1], p[2], p[3], 0.0, 0.0, ang)
        elseif t.prop.axis == 'x' then attach(L.prop, L.ent, 0, p[1], p[2], p[3], ang, 0.0, 0.0)
        else attach(L.prop, L.ent, 0, p[1], p[2], p[3], 0.0, ang, 0.0) end
    end
end

GT.Debug = {}
CreateThread(function()
    while true do
        local now = GetGameTimer()
        local any = false
        local me = PlayerId()
        local myC = GetEntityCoords(PlayerPedId())
        local seen = {}
        local dbg = {}
        for _, pid in ipairs(GetActivePlayers()) do
            local sid = GetPlayerServerId(pid)
            local ped = GetPlayerPed(pid)
            local st
            if pid == me then
                st = mine or LocalPlayer.state.gteddy
                local ss = LocalPlayer.state.gteddy
                if mine and type(ss) == 'table' then mine.n = ss.n end   -- mesmo relógio das ações para todos / same action clock for everyone
            else
                st = Player(sid).state.gteddy
            end
            if type(st) == 'table' and ped ~= 0 and DoesEntityExist(ped) then
                local dist = #(GetEntityCoords(ped) - myC)
                local t = GT.ById[tonumber(st.id) or 0]
                local info = { sid = sid, id = st.id, s = st.s, a = st.a, iv = st.iv, dist = math.floor(dist),
                    bone = type(st.c) == 'table' and st.c.b or (Config.Slots[st.s] or {}).bone or 'root', ord = type(st.c) == 'table' and st.c.ord or '-' }
                dbg[#dbg + 1] = info
                if t and GT.Enabled(t) and dist < (Config.StreamDistance or 60.0) then
                    local L = Live[sid]
                    if L and L.id ~= t.id then drop(sid) L = nil end
                    if not L then L = { id = t.id, t0 = now, retry = 0 } Live[sid] = L end
                    if (not L.ent or not DoesEntityExist(L.ent)) and now >= L.retry then
                        local e, why = spawnObj(t.model, GetEntityCoords(ped))
                        L.ent, L.why, L.sig = e, why, nil
                        L.retry = now + (why == 'loading' and 100 or 3000)
                    end
                    if t.prop and L.ent and (not L.prop or not DoesEntityExist(L.prop)) and now >= (L.pretry or 0) then
                        local e, why = spawnObj(t.prop.model, GetEntityCoords(ped))
                        L.prop = e
                        L.pretry = now + (why == 'loading' and 100 or 3000)
                    end
                    info.obj = L.ent and DoesEntityExist(L.ent) or false
                    info.why = L.why
                    if info.obj then
                        animate(L, ped, st, pid == me, now, t)
                        any = true
                    end
                    seen[sid] = true
                end
            end
        end
        for sid in pairs(Live) do if not seen[sid] then drop(sid) end end
        GT.Debug = dbg
        Wait(any and 0 or 250)
    end
end)

-- /teddydebug: mostra no F8 / prints to F8
RegisterCommand('teddydebug', function()
    print(('[Garden-Teddy] jogadores visíveis / visible players: %d · com pelúcia / with plushie: %d'):format(#GetActivePlayers(), #GT.Debug))
    for _, d in ipairs(GT.Debug) do
        local t = GT.ById[tonumber(d.id) or 0]
        print(('  server id %s · #%s %s · %s/%s · repetir/every %ss · %sm · objeto/object: %s %s · osso/bone: %s · ordem/order: %s'):format(
            d.sid, tostring(d.id), t and t.model or '?', tostring(d.s), tostring(d.a), tostring(d.iv or 0), d.dist,
            tostring(d.obj), d.why and ('(' .. d.why .. ')') or '', tostring(d.bone), tostring(d.ord)))
    end
end, false)

-- dono confere o próprio estado / owner syncs with server state
CreateThread(function()
    while true do
        Wait(3000)
        if mine and not busy and LocalPlayer.state.gteddy == nil then
            Wait(2000)
            if mine and not busy and LocalPlayer.state.gteddy == nil then TriggerServerEvent('gteddy:show', mine.id, mine.s, mine.a, mine.o, mine.iv, mine.c) end
        end
    end
end)

-- sugestões no chat / chat suggestions
CreateThread(function()
    Wait(1000)
    local pt = lang == 'pt'
    local tip
    if OPEN_MODE == 'hold' then tip = pt and ('Painel das pelúcias (com a pelúcia fora, segurar %s também abre)'):format(OPEN_KEY_LABEL) or ('Plushies panel (with a plushie out, holding %s also opens it)'):format(OPEN_KEY_LABEL)
    elseif OPEN_MODE == 'toggle' then tip = pt and ('Painel das pelúcias (apertar %s também abre/fecha)'):format(OPEN_KEY_LABEL) or ('Plushies panel (pressing %s also opens/closes it)'):format(OPEN_KEY_LABEL)
    else tip = pt and 'Painel das pelúcias' or 'Plushies panel' end
    TriggerEvent('chat:addSuggestion', '/' .. Config.Commands.panel, tip)
    TriggerEvent('chat:addSuggestion', '/teddydebug', pt and 'Teste do sync: lista no F8 as pelúcias por perto' or 'Sync test: lists nearby plushies in F8')
    TriggerEvent('chat:addSuggestion', '/teddycalibrar', pt and 'Mede de novo o osso das costas (fique parado)' or 'Re-measures the back bone (stand still)')
    TriggerEvent('chat:addSuggestion', '/' .. Config.Commands.store, pt and 'Guarda a pelúcia' or 'Stores the plushie')
    TriggerEvent('chat:addSuggestion', '/' .. Config.Commands.give, pt and 'Equipe: dá uma pelúcia' or 'Staff: gives a plushie', {
        { name = 'id', help = pt and 'ID do jogador' or 'Player ID' },
        { name = 'n', help = pt and 'Número da pelúcia' or 'Plushie number' },
        { name = 'qtd', help = pt and 'Quantidade' or 'Amount' },
    })
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for sid in pairs(Live) do drop(sid) end
    stopHold()
    if panel.open then SetNuiFocus(false, false) SetNuiFocusKeepInput(false) end
    TriggerEvent('chat:removeSuggestion', '/teddydebug')
    TriggerEvent('chat:removeSuggestion', '/teddycalibrar')
    for _, c in pairs(Config.Commands) do TriggerEvent('chat:removeSuggestion', '/' .. c) end
end)
