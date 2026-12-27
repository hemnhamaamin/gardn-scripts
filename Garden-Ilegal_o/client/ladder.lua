-- ============================================================================
--  Garden Ilegal · cliente: escada dobrável
--  Usar o item → aparece a escada fantasma na mira → clique esquerdo encosta.
--  Subir é do jeito nativo do jogo: encosta na escada e o boneco sobe degrau por degrau.
--  ALT só serve para recolher (embaixo) ou puxar (em cima). Qualquer um pode usar ou levar a escada.
--  Climbing is the native way: walk into the ladder and the ped climbs it. ALT only collects/pulls it.
-- ============================================================================
GIL = GIL or {}
local Ladders = {}
local CFG = Config.Ladder
local model = nil

function GIL.setLadders(list) Ladders = list or {} end
RegisterNetEvent('gil:ladders', function(list) GIL.setLadders(list) end)

-- primeiro modelo da lista que existe no jogo
local function ladderModel()
    if model then return model end
    local list = CFG.Models or { CFG.Model }
    for _, m in ipairs(list) do
        local h = joaat(m)
        if IsModelInCdimage(h) then model = h return h end
    end
    -- nenhum passou no teste: tenta o primeiro mesmo assim (props de veículo às vezes não aparecem no cdimage)
    if list[1] then model = joaat(list[1]) return model end
    return nil
end

local function fwdOf(h)
    local r = math.rad(h)
    return vector3(-math.sin(r), math.cos(r), 0.0)
end
local function rotToDir(rot)
    local z, x = math.rad(rot.z), math.rad(rot.x)
    local n = math.abs(math.cos(x))
    return vector3(-math.sin(z) * n, math.cos(z) * n, math.sin(x))
end
-- raio da câmera: devolve ponto e normal da parede
local function aim()
    local cam = GetGameplayCamCoord()
    local dir = rotToDir(GetGameplayCamRot(2))
    local to = cam + dir * 14.0
    local ray = StartShapeTestRay(cam.x, cam.y, cam.z, to.x, to.y, to.z, 1 | 16, PlayerPedId(), 0)
    local _, hit, pos, normal = GetShapeTestResult(ray)
    if hit ~= 1 then return nil end
    return pos, normal
end
local function heightOf(m)
    if (CFG.Height or 0) > 0 then return CFG.Height end
    local mn, mx = GetModelDimensions(m)
    return math.max(2.5, (mx.z - mn.z))
end
-- 29/11: altura de um lance para o próximo começar no último degrau (encaixe)
local trim = CFG.StackTrim or 0.0
local function stepOf(m)
    local s = (CFG.Stack or 0) > 0 and CFG.Stack or (function() local mn, mx = GetModelDimensions(m) return mx.z - mn.z end)()
    return s + trim
end
-- 29/11 (2): onde fica o chão embaixo da escada (raio para baixo: funciona dentro de prédio também)
local function groundAt(x, y, zFrom, ped)
    local ray = StartShapeTestRay(x, y, zFrom + 1.2, x, y, zFrom - 4.0, 1 | 16, ped, 0)
    local _, hit, pos = GetShapeTestResult(ray)
    if hit == 1 then return pos.z end
    local found, gz = GetGroundZFor_3dCoord(x, y, zFrom + 1.0, false)
    return found and gz or (zFrom - 1.0)
end
-- quanto o modelo desce abaixo da origem (sem isso o pé da escada afunda no chão)
local function footOf(m) local mn = GetModelDimensions(m) return -(mn.z or 0.0) end
-- coloca os lances um em cima do outro, presos ao de baixo (mesmo giro, sem desalinhar)
local function placePieces(list, base, head, step)
    for i, o in ipairs(list) do
        SetEntityCoordsNoOffset(o, base.x, base.y, base.z + step * (i - 1), false, false, false)
        SetEntityHeading(o, head)
    end
end
RegisterCommand('escada_encaixe', function(_, a)
    local v = tonumber(a[1])
    if v then trim = v end
    GIL.notify(('Encaixe da escada: %.2f m (Config.Ladder.StackTrim)'):format(trim), 'inform')
    print(('[Garden-Ilegal] Config.Ladder.StackTrim = %.3f'):format(trim))
end, false)

-- ---------------------------------------------------------------------------
-- colocar
-- ---------------------------------------------------------------------------
RegisterNetEvent('gil:placeLadder', function(item)
    if GIL.placing or GIL.busy or GIL.uiOpen then return end
    item = (CFG.Sizes or {})[item or ''] and item or CFG.Item
    local pieces = (CFG.Sizes or {})[item] or 1
    local m = ladderModel()
    if not m or not GIL.loadModel(m) then GIL.notify('Modelo da escada não encontrado (Config.Ladder.Models).', 'error') return end
    if not lib.callback.await('gil:ladderTake', false, item) then return end
    GIL.placing = true
    local step = stepOf(m)
    -- 29/11: um fantasma por lance (pequena 1, média 2, grande 3)
    local ghosts = {}
    for i = 1, pieces do
        local g = CreateObject(m, GetEntityCoords(PlayerPedId()), false, false, false, false, false)
        SetEntityCollision(g, false, false)
        FreezeEntityPosition(g, true)
        ghosts[i] = g
    end
    local ghost = ghosts[1]
    local foot = footOf(m) + 0.02
    local h, base, ok = 0.0, nil, false
    local en = GIL.lang() == 'en'
    local turn = 0.0
    while GIL.placing do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true) -- voz (push to talk) continua funcionando
        -- câmera, andar, correr e agachar livres enquanto mira / camera, walk, run and crouch stay free while aiming
        for _, c in ipairs({ 0xA987235F, 0xD2047988, 0x4D8FB4C1, 0xFDA83190, 0x8FFC75D6, 0xDB096B85 }) do EnableControlAction(0, c, true) end
        if IsDisabledControlJustPressed(0, 0xCC1075A7) then turn = turn + 15.0 end
        if IsDisabledControlJustPressed(0, 0xFD0F0C2C) then turn = turn - 15.0 end
        -- 29/11 (2): SETA CIMA/BAIXO ajusta o encaixe dos lances (média e grande) na hora
        if pieces > 1 then
            if IsDisabledControlJustPressed(0, 0x6319DB71) then trim = trim + 0.02 step = stepOf(m) end
            if IsDisabledControlJustPressed(0, 0x05CA7C52) then trim = trim - 0.02 step = stepOf(m) end
        end
        local pos, normal = aim()
        local me = GetEntityCoords(PlayerPedId())
        ok = false
        if pos and #(pos - me) <= CFG.MaxAim and math.abs(normal.z) < 0.5 then
            local n = vector3(normal.x, normal.y, 0.0)
            local nl = #n
            if nl > 0.01 then
                n = n / nl
                h = (GetHeadingFromVector_2d(-n.x, -n.y)) % 360.0
                local bx, by = pos.x + n.x * CFG.Gap, pos.y + n.y * CFG.Gap
                base = vector3(bx, by, groundAt(bx, by, me.z, PlayerPedId()) + foot)
                ok = true
            end
        end
        if base then placePieces(ghosts, base, (h + (CFG.Rotate or 0.0) + turn) % 360.0, step) end
        for _, g in ipairs(ghosts) do SetEntityAlpha(g, ok and 200 or 70, false) end
        SendNUIMessage({ action = 'aim', show = true, lock = ok, title = (pieces == 3 and (en and 'Large folding ladder' or 'Escada dobrável grande')) or (pieces == 2 and (en and 'Medium folding ladder' or 'Escada dobrável média')) or (en and 'Small folding ladder' or 'Escada dobrável pequena'), info = (ok and (en and 'Click to lean it' or 'Clique para encostar') or (en and 'Aim at a wall' or 'Mire numa parede')) .. (pieces > 1 and (' · ' .. (en and 'joint ' or 'encaixe ') .. ('%.2f m'):format(trim)) or ''),
            keys = pieces > 1 and { { Config.Keys.PlaceLabel, en and 'lean it' or 'encostar' }, { en and 'Wheel' or 'Roda', en and 'turn' or 'girar' }, { en and 'Arrows' or 'Setas', en and 'joint' or 'encaixe' }, { Config.Keys.CancelLabel, en and 'cancel' or 'cancelar' } }
                or { { Config.Keys.PlaceLabel, en and 'lean it' or 'encostar' }, { en and 'Wheel' or 'Roda', en and 'turn' or 'girar' }, { Config.Keys.CancelLabel, en and 'cancel' or 'cancelar' } } })
        if ok and IsDisabledControlJustPressed(0, Config.Keys.Place) then break end
        if IsDisabledControlJustPressed(0, Config.Keys.Cancel) then ok = false GIL.placing = false end
    end
    for _, g in ipairs(ghosts) do DeleteObject(g) end
    SendNUIMessage({ action = 'aim', show = false })
    if not ok or not GIL.placing then
        GIL.placing = false
        lib.callback.await('gil:ladderCancel', false)
        return
    end
    GIL.placing = false
    TaskStartScenarioInPlace(PlayerPedId(), joaat('WORLD_HUMAN_CROUCH_INSPECT'), 1400, true, false, false, false)
    Wait(1400)
    ClearPedTasks(PlayerPedId())
    local head = (h + (CFG.Rotate or 0.0) + turn) % 360.0
    if pieces > 1 then print(('[Garden-Ilegal] escada montada com encaixe %.2f m (Config.Ladder.StackTrim)'):format(trim)) end
    local objs, nets = {}, {}
    for i = 1, pieces do
        local obj = CreateObject(m, base.x, base.y, base.z + step * (i - 1), true, true, false, false, false)
        SetEntityCoordsNoOffset(obj, base.x, base.y, base.z + step * (i - 1), false, false, false)
        SetEntityHeading(obj, head)
        SetEntityVisible(obj, true)
        SetEntityAlpha(obj, 255, false)
        SetEntityCollision(obj, true, true)      -- colisão ligada: o jogo reconhece a escada e sobe nativo
        FreezeEntityPosition(obj, true)
        local t = GetGameTimer() + 3000
        while not NetworkGetEntityIsNetworked(obj) and GetGameTimer() < t do NetworkRegisterEntityAsNetworked(obj) Wait(50) end
        local net = NetworkGetNetworkIdFromEntity(obj)
        SetNetworkIdExistsOnAllMachines(net, true)
        objs[i], nets[i] = obj, net
    end
    local extra = {}
    for i = 2, #nets do extra[#extra + 1] = nets[i] end
    local top = step * (pieces - 1) + heightOf(m)
    if not lib.callback.await('gil:ladderPlaced', false, nets[1], { x = base.x, y = base.y, z = base.z, h = h, top = top, extra = extra }) then
        for _, o in ipairs(objs) do DeleteObject(o) end
        return
    end
    GIL.notify(GIL.T('ladder_placed'), 'success')
end)

GIL.provide(function()
    if #Ladders == 0 then return end
    local pc = GetEntityCoords(PlayerPedId())
    local en = GIL.lang() == 'en'
    -- 29/11 (3): l.z é a origem do modelo (subida pelo pé). O chão é l.z - pé: senão o ALT de baixo ficava no meio da escada
    local m = ladderModel()
    local foot = m and (footOf(m) + 0.02) or 0.0
    -- distância "de pessoa": no chão (2D) e na altura do corpo
    local function reach(p, r) local dz = math.abs(pc.z - p.z) return dz < 1.6 and #(vector2(pc.x, pc.y) - vector2(p.x, p.y)) < r end
    for _, l in ipairs(Ladders) do
        local f = fwdOf(l.h)
        local g = l.z - foot
        local base = vector3(l.x - f.x * 0.6, l.y - f.y * 0.6, g + 1.0)                -- pé da escada, do lado de fora
        local top = vector3(l.x + f.x * 0.9, l.y + f.y * 0.9, g + l.top + 1.0)         -- em cima, já no telhado/sacada
        local db, dt = #(pc - base), #(pc - top)
        local title = en and 'Ladder' or 'Escada'
        if reach(base, 2.2) then
            return db, title, {
                { en and 'Take the ladder' or 'Recolher a escada', function() lib.callback.await('gil:ladderCollect', false, l.net) end },
            }
        elseif reach(top, 2.6) then
            return dt, title, {
                { en and 'Pull the ladder up' or 'Puxar a escada', function() lib.callback.await('gil:ladderCollect', false, l.net) end },
            }
        end
    end
end)
