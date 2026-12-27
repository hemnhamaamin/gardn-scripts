-- ============================================================================
--  Garden Ilegal · cliente: tirolesa (item raro gil_tirolesa)
--  1) Suba num lugar alto e use o item: a estaca 1 fica onde você está.
--  2) Mire onde quer chegar: aparece a ESTACA FANTASMA no alvo, já virada
--     para a outra ponta, com prévia do cabo; apagada quando não dá
--     (precisa ser mais baixo, dentro do alcance e com caminho livre).
--  3) Clique esquerdo: o cabo de aço é esticado entre as polias das estacas.
--  Na ponta alta: ALT → Descer pela tirolesa. Nas pontas: ALT → Recolher.
--  Props: [props]/Ath-tirolesa (ath_tirolesa_estaca + ath_tirolesa_cabo).
-- ============================================================================
GIL = GIL or {}
local CFG = Config.Zipline
local Zips = {}          -- [id] = { a, b, ra, rb, ents = {}, cable = {} }

local function rotToDir(rot)
    local z, x = math.rad(rot.z), math.rad(rot.x)
    local n = math.abs(math.cos(x))
    return vector3(-math.sin(z) * n, math.cos(z) * n, math.sin(x))
end
local function camHit(dist)
    local cam = GetGameplayCamCoord()
    local to = cam + rotToDir(GetGameplayCamRot(2)) * dist
    local ray = StartShapeTestRay(cam.x, cam.y, cam.z, to.x, to.y, to.z, 1 | 16, PlayerPedId(), 0)
    local _, hit, pos = GetShapeTestResult(ray)
    return hit == 1 and pos or nil
end
local function clearPath(a, b)
    local ray = StartShapeTestRay(a.x, a.y, a.z, b.x, b.y, b.z, 1 | 16, PlayerPedId(), 0)
    local _, hit = GetShapeTestResult(ray)
    return hit ~= 1
end

-- modelo da estaca: o nosso (com polia) ou o do jogo, se o recurso de props não estiver ligado
local postModel, useOurs = nil, false
local function pickPost()
    if postModel then return postModel end
    if GIL.loadModel(CFG.Post) then postModel, useOurs = joaat(CFG.Post), true
    elseif GIL.loadModel(CFG.PostFallback or 'p_hitchingpost01x') then postModel = joaat(CFG.PostFallback or 'p_hitchingpost01x') end
    return postModel
end
-- heading para a frente (+Y) do prop olhar de "from" para "to"
local function faceTo(from, to) return GetHeadingFromVector_2d(to.x - from.x, to.y - from.y) end
-- ponto de saída do cabo (topo da polia) a partir da base da estaca
local function anchor(base, heading)
    if not useOurs then return base + vector3(0.0, 0.0, CFG.RopeHeight or 2.3) end
    local o = CFG.Anchor or vector3(0.0, 0.47, 3.42)
    local r = math.rad(heading)
    local c, s = math.cos(r), math.sin(r)
    return base + vector3(o.x * c - o.y * s, o.x * s + o.y * c, o.z)
end
local function placePost(obj, p, heading)
    SetEntityCoordsNoOffset(obj, p.x, p.y, p.z, false, false, false)
    SetEntityHeading(obj, heading)
end
local function post(p, heading)
    local m = pickPost()
    if not m then return nil end
    local o = CreateObject(m, p.x, p.y, p.z, false, false, false, false, false)
    placePost(o, p, heading)
    FreezeEntityPosition(o, true)
    return o
end

-- ponto do cabo em t (0..1), com barriga no meio (Config.Zipline.Sag = metros de barriga a cada 10 m)
local function curve(ra, rb, t)
    local len = #(rb - ra)
    local sag = (CFG.Sag or 0.12) * (len / 10.0)
    return ra + (rb - ra) * t - vector3(0.0, 0.0, sag * 4.0 * t * (1.0 - t))
end

-- cabo de aço: pedaços de 1 m do ath_tirolesa_cabo, um atrás do outro ao longo da curva
local cableModel = nil
local function makeCable(ra, rb)
    if CFG.Cable == '' then return nil end
    if cableModel == nil then cableModel = GIL.loadModel(CFG.Cable) and joaat(CFG.Cable) or false end
    if not cableModel then return nil end
    local len = #(rb - ra)
    local n = math.min(CFG.MaxPieces or 90, math.max(1, math.ceil(len / 0.98)))
    local list = {}
    for i = 0, n - 1 do
        local p0, p1 = curve(ra, rb, i / n), curve(ra, rb, (i + 1) / n)
        local d = p1 - p0
        local hd = math.sqrt(d.x * d.x + d.y * d.y)
        local o = CreateObject(cableModel, p0.x, p0.y, p0.z, false, false, false, false, false)
        SetEntityCoordsNoOffset(o, p0.x, p0.y, p0.z, false, false, false)
        SetEntityRotation(o, math.deg(math.atan(d.z, hd)), 0.0, GetHeadingFromVector_2d(d.x, d.y), 2, true)
        SetEntityCollision(o, false, false)
        FreezeEntityPosition(o, true)
        list[#list + 1] = o
    end
    return list
end
local function dropCable(list) for _, o in ipairs(list or {}) do if DoesEntityExist(o) then DeleteObject(o) end end end

local function spawnZip(z)
    if Zips[z.id] and Zips[z.id].ents then return end
    local a, b = vector3(z.a.x, z.a.y, z.a.z), vector3(z.b.x, z.b.y, z.b.z)
    local ha, hb = faceTo(a, b), faceTo(b, a)
    local e = { post(a, ha), post(b, hb) }
    local ra, rb = anchor(a, ha), anchor(b, hb)
    Zips[z.id] = { id = z.id, a = a, b = b, ra = ra, rb = rb, ents = e, cable = makeCable(ra, rb) }
end
local function clearZip(id)
    local z = Zips[id]
    if not z then return end
    for _, o in ipairs(z.ents or {}) do if o and DoesEntityExist(o) then DeleteObject(o) end end
    dropCable(z.cable)
    Zips[id] = nil
end
RegisterNetEvent('gil:zips', function(list)
    local keep = {}
    for _, z in ipairs(list or {}) do keep[z.id] = true if not Zips[z.id] then spawnZip(z) end end
    for id in pairs(Zips) do if not keep[id] then clearZip(id) end end
end)

-- cabo desenhado (só se o prop do cabo não carregou): várias linhas cinza-aço em volta do eixo = cabo grosso
local function drawCable(ra, rb, alpha)
    local steps = 12
    local ring = { vector3(0.012, 0, 0), vector3(-0.012, 0, 0), vector3(0, 0.012, 0), vector3(0, -0.012, 0), vector3(0, 0, 0.012), vector3(0, 0, -0.012), vector3(0, 0, 0) }
    for i = 0, steps - 1 do
        local p0, p1 = curve(ra, rb, i / steps), curve(ra, rb, (i + 1) / steps)
        for k, o in ipairs(ring) do
            local g = (k == 5) and 150 or 95
            DrawLine(p0.x + o.x, p0.y + o.y, p0.z + o.z, p1.x + o.x, p1.y + o.y, p1.z + o.z, g, g + 4, g + 8, alpha or 255)
        end
    end
end
CreateThread(function()
    while true do
        local any = false
        if next(Zips) then
            local pc = GetEntityCoords(PlayerPedId())
            for _, z in pairs(Zips) do
                if not z.cable and (#(pc - z.a) < 160.0 or #(pc - z.b) < 160.0) then any = true drawCable(z.ra, z.rb) end
            end
        end
        Wait(any and 0 or 800)
    end
end)

-- ---------------------------------------------------------------------------
-- montar (estaca fantasma no destino, já virada, com prévia do cabo)
-- ---------------------------------------------------------------------------
RegisterNetEvent('gil:placeZip', function()
    if GIL.placing or GIL.busy or GIL.uiOpen then return end
    local me = PlayerPedId()
    local a = GetEntityCoords(me) - vector3(0, 0, 0.98)
    local m = pickPost()
    if not m then return end
    GIL.placing = true
    local en = GIL.lang() == 'en'
    local ghostA = CreateObject(m, a.x, a.y, a.z, false, false, false, false, false)
    local ghostB = CreateObject(m, a.x, a.y, a.z, false, false, false, false, false)
    for _, g in ipairs({ ghostA, ghostB }) do SetEntityCollision(g, false, false) FreezeEntityPosition(g, true) SetEntityAlpha(g, 170, false) end
    local b, ok = nil, false
    while GIL.placing do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true) -- voz (push to talk) continua funcionando
        for _, c in ipairs({ 0xA987235F, 0xD2047988 }) do EnableControlAction(0, c, true) end
        local hit = camHit(CFG.MaxLen + 20.0)
        ok, b = false, hit
        local why = en and 'Aim where the cable should end' or 'Mire onde o cabo vai terminar'
        local d, drop = 0, 0
        if hit then
            local ha, hb = faceTo(a, hit), faceTo(hit, a)
            placePost(ghostA, a, ha)
            placePost(ghostB, hit, hb)
            d = #(hit - a)
            drop = a.z - hit.z
            local ra, rb = anchor(a, ha), anchor(hit, hb)
            if d < (CFG.MinLen or 8.0) then why = en and 'Too close' or 'Muito perto'
            elseif d > CFG.MaxLen then why = en and 'Too far' or 'Longe demais'
            elseif drop < (CFG.MinDrop or 1.5) then why = en and 'The end must be LOWER than you' or 'A ponta precisa ser MAIS BAIXA que você'
            elseif not clearPath(ra, rb) then why = en and 'Something is in the way' or 'Tem algo no caminho'
            else ok = true why = en and 'Click to stretch the cable' or 'Clique para esticar o cabo' end
            drawCable(ra, rb, ok and 230 or 90)
        else
            placePost(ghostA, a, GetEntityHeading(me))
        end
        SetEntityAlpha(ghostB, ok and 230 or 60, false)
        SendNUIMessage({ action = 'aim', show = true, lock = ok, title = en and 'Zipline' or 'Tirolesa',
            target = hit and (('%d m · %s %.1f m'):format(math.floor(d), en and 'drop' or 'queda', drop)) or '', info = why,
            keys = { { Config.Keys.PlaceLabel, en and 'stretch' or 'esticar' }, { Config.Keys.CancelLabel, en and 'cancel' or 'cancelar' } } })
        if ok and IsDisabledControlJustPressed(0, Config.Keys.Place) then break end
        if IsDisabledControlJustPressed(0, Config.Keys.Cancel) then ok = false GIL.placing = false end
    end
    DeleteObject(ghostA) DeleteObject(ghostB)
    SendNUIMessage({ action = 'aim', show = false })
    local go = GIL.placing and ok
    GIL.placing = false
    if not go then return end
    TaskStartScenarioInPlace(me, joaat('WORLD_HUMAN_CROUCH_INSPECT'), 2000, true, false, false, false)
    Wait(2000) ClearPedTasks(me)
    lib.callback.await('gil:zipPlace', false, { x = a.x, y = a.y, z = a.z }, { x = b.x, y = b.y, z = b.z })
end)

-- ---------------------------------------------------------------------------
-- descer pendurado (segue a curva do cabo)
-- ---------------------------------------------------------------------------
-- mãos (ponto entre as duas mãos) em relação ao ped, no espaço local dele: x lado, y frente, z cima
-- segura a animação num ponto fixo (pose). Vale para o próprio ped e para os outros que estão descendo
local function holdPose(ped, an)
    if not an.freeze then return end
    if not IsEntityPlayingAnim(ped, an.dict, an.name, 3) then return end
    SetEntityAnimCurrentTime(ped, an.dict, an.name, an.phase or 0.0)
    SetEntityAnimSpeed(ped, an.dict, an.name, 0.0)
end

-- roldana local presa no ped (cada cliente cria a sua: aparece igual para todos, sem depender de objeto em rede)
local function trolleyOn(ped, att)
    local m = joaat(CFG.Trolley)
    if not GIL.loadModel(CFG.Trolley) then return nil end
    local c = GetEntityCoords(ped)
    local o = CreateObject(m, c.x, c.y, c.z + 2.0, false, false, false, false, false)
    if not o or o == 0 then return nil end
    SetEntityCollision(o, false, false)
    local bi = 0
    if att.bone then bi = GetEntityBoneIndexByName(ped, att.bone) if not bi or bi == -1 then bi = 0 end end
    if att.bone then
        -- mesmos parâmetros do AnimLab (isPed = true, ordem de rotação 1): o encaixe fica igual ao que foi feito lá
        AttachEntityToEntity(o, ped, bi, att.x + 0.0, att.y + 0.0, att.z + 0.0, att.rx + 0.0, att.ry + 0.0, att.rz + 0.0, true, true, false, true, 1, true, false, false)
    else
        AttachEntityToEntity(o, ped, bi, att.x + 0.0, att.y + 0.0, att.z + 0.0, att.rx + 0.0, att.ry + 0.0, att.rz + 0.0, false, false, false, false, 2, true, false, false)
    end
    return o
end

local function handOffset(me)
    local function bone(n)
        local i = GetEntityBoneIndexByName(me, n)
        if i and i ~= -1 then return GetWorldPositionOfEntityBone(me, i) end
    end
    local r, l = bone('SKEL_R_Hand'), bone('SKEL_L_Hand')
    if not r or not l then return nil end
    local mid = (r + l) / 2.0
    local w = mid - GetEntityCoords(me)
    local h = math.rad(GetEntityHeading(me))
    local fx, fy = -math.sin(h), math.cos(h)      -- frente
    local rx, ry = math.cos(h), math.sin(h)       -- lado direito
    return { side = w.x * rx + w.y * ry, fwd = w.x * fx + w.y * fy, up = w.z }
end

local function ride(z)
    if GIL.busy then return end
    GIL.busy = true
    local me = PlayerPedId()
    local dir = z.rb - z.ra
    local len = #dir
    local u = dir / len
    local an = CFG.Anim
    -- primeira vez: carrega animação e roldana antes de tudo (sem isso a 1ª descida media a pose errada)
    RequestAnimDict(an.dict)
    local t = GetGameTimer() + 5000
    while not HasAnimDictLoaded(an.dict) and GetGameTimer() < t do Wait(10) end
    if CFG.Trolley and CFG.Trolley ~= '' then GIL.loadModel(CFG.Trolley) end
    local head = GetHeadingFromVector_2d(u.x, u.y)
    local hr = math.rad(head)
    local fx, fy, rx, ry = -math.sin(hr), math.cos(hr), math.cos(hr), math.sin(hr)
    -- 1) vira de frente para o cabo e toca a animação parado para medir onde ficam as mãos
    SetEntityHeading(me, head)
    TaskPlayAnim(me, an.dict, an.name, 8.0, -4.0, -1, an.flag or 1, 0, false, false, false)
    local ho
    local tw = GetGameTimer() + 3000
    repeat Wait(0) until IsEntityPlayingAnim(me, an.dict, an.name, 3) or GetGameTimer() > tw
    holdPose(me, an)
    LocalPlayer.state:set('gilZipPose', true, true)   -- os outros jogadores congelam a mesma pose neste ped
    -- espera a pose assentar de verdade (blend da animação) antes de medir as mãos
    for _ = 1, 25 do Wait(0) holdPose(me, an) end
    ho = handOffset(me)
    if not ho or ho.up < 0.5 or ho.up > 1.6 then ho = { side = 0.0, fwd = 0.0, up = CFG.HangOffset or 0.95 } end
    -- 2) pendura pela roldana: o cabo passa na roda, as mãos seguram o pegador (Config.Zipline.Grip abaixo do cabo)
    --    posição e animação vão em rede; a roldana é criada em cada cliente pelo statebag gilZipPose
    SetEntityCollision(me, false, true)
    FreezeEntityPosition(me, true)        -- parado para a física (não entra em "caindo"); a posição vai pelo SetEntityCoords
    SetPedCanRagdoll(me, false)
    local grip = (CFG.Trolley ~= '' and CFG.Grip) or 0.0
    local trolley = nil
    if CFG.Trolley and CFG.Trolley ~= '' and GIL.loadModel(CFG.Trolley) then
        local hd = math.sqrt(dir.x * dir.x + dir.y * dir.y)
        local pitch = math.deg(math.atan(dir.z, hd))
        local a = math.rad(pitch)
        local att
        local fix = CFG.TrolleyAttach
        if fix and fix.bone and fix.bone ~= '' then
            -- encaixe feito no AnimLab: preso no osso da mão
            att = { bone = fix.bone, x = fix.pos.x, y = fix.pos.y, z = fix.pos.z, rx = fix.rot.x, ry = fix.rot.y, rz = fix.rot.z }
        else
            -- calculado: meio das mãos, roldana inclinada com o cabo
            att = { x = ho.side, y = ho.fwd - grip * math.sin(a), z = ho.up + grip * math.cos(a), rx = pitch, ry = 0.0, rz = 0.0 }
        end
        trolley = trolleyOn(me, att)
        if trolley and att.bone then
            -- presa na mão: mede onde a roda (origem do prop = eixo do cabo) ficou em relação ao ped
            -- e usa esse ponto para pendurar o ped exatamente no cabo
            for _ = 1, 4 do holdPose(me, an) Wait(0) end
            local w = GetEntityCoords(trolley) - GetEntityCoords(me)
            ho = { side = w.x * rx + w.y * ry, fwd = w.x * fx + w.y * fy, up = w.z }
            grip = 0.0
        end
        LocalPlayer.state:set('gilZipPose', att, true)   -- os outros criam a mesma roldana presa neste ped
    else grip = 0.0 end
    -- corr: correção medida em jogo para a roda ficar exatamente em cima do cabo (só com a roldana presa na mão)
    local corr = vector3(0.0, 0.0, 0.0)
    local lastC = nil
    local fitRoda = trolley ~= nil and CFG.TrolleyAttach and CFG.TrolleyAttach.bone and CFG.TrolleyAttach.bone ~= ''
    local function pedAt(s)
        local c = curve(z.ra, z.rb, math.min(1.0, math.max(0.0, s / len)))
        lastC = c
        return vector3(c.x - (rx * ho.side + fx * ho.fwd), c.y - (ry * ho.side + fy * ho.fwd), c.z - ho.up - grip - (CFG.HandDrop or 0.0)) + corr
    end
    local function fixRoda()
        -- compara onde a roda ficou no último quadro com o ponto do cabo e corrige aos poucos
        if not fitRoda or not lastC or not DoesEntityExist(trolley) then return end
        local err = lastC - GetEntityCoords(trolley)
        if #err > 3.0 then return end
        corr = corr + err * 0.5
        if #corr > 1.5 then corr = corr / #corr * 1.5 end
    end
    local s, v = 0.6, 1.5
    local slope = (z.ra.z - z.rb.z) / len
    local stop = len - (CFG.StopBefore or 1.0)
    local last = GetGameTimer()
    local prev = pedAt(s)
    SetEntityCoordsNoOffset(me, prev.x, prev.y, prev.z, false, false, false)
    if fitRoda then
        for _ = 1, 12 do
            Wait(0)
            holdPose(me, an)
            fixRoda()
            prev = pedAt(s)
            SetEntityCoordsNoOffset(me, prev.x, prev.y, prev.z, false, false, false)
        end
        last = GetGameTimer()
    end
    while s < stop do
        Wait(0)
        local now = GetGameTimer()
        local dt = math.min(0.1, (now - last) / 1000) last = now
        v = math.min(CFG.MaxSpeed or 16.0, v + (9.8 * slope * 0.9) * dt)
        s = s + v * dt
        fixRoda()
        local p = pedAt(s)
        SetEntityCoordsNoOffset(me, p.x, p.y, p.z, false, false, false)
        prev = p
        SetEntityHeading(me, head)
        if not IsEntityPlayingAnim(me, an.dict, an.name, 3) then TaskPlayAnim(me, an.dict, an.name, 8.0, -4.0, -1, an.flag or 1, 0, false, false, false) end
        holdPose(me, an)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true) -- voz (push to talk) continua funcionando
        for _, c in ipairs({ 0xA987235F, 0xD2047988 }) do EnableControlAction(0, c, true) end
        if IsDisabledControlJustPressed(0, Config.Keys.Cancel) then break end   -- soltar no meio
    end
    if trolley and DoesEntityExist(trolley) then DetachEntity(trolley, true, true) DeleteObject(trolley) end
    LocalPlayer.state:set('gilZipPose', false, true)
    StopAnimTask(me, an.dict, an.name, 2.0)
    FreezeEntityPosition(me, false)
    SetPedCanRagdoll(me, true)
    SetEntityCollision(me, true, true)
    if s >= stop then
        local endp = z.b - u * 1.4
        SetEntityCoords(me, endp.x, endp.y, endp.z + 0.1, false, false, false, false)
    end
    GIL.busy = false
end

GIL.provide(function()
    if not next(Zips) then return end
    local pc = GetEntityCoords(PlayerPedId())
    local en = GIL.lang() == 'en'
    for id, z in pairs(Zips) do
        local da, db = #(pc - z.a), #(pc - z.b)
        if da < 12.0 and not GIL.zipPre then
            GIL.zipPre = true
            RequestAnimDict(CFG.Anim.dict)
            if CFG.Trolley and CFG.Trolley ~= '' then RequestModel(joaat(CFG.Trolley)) end
        end
        if da < 2.6 then
            return da, en and 'Zipline' or 'Tirolesa', {
                { en and 'Ride down the zipline' or 'Descer pela tirolesa', function() ride(z) end },
                { en and 'Take it down' or 'Recolher a tirolesa', function() lib.callback.await('gil:zipCollect', false, id) end },
            }
        elseif db < 2.6 then
            return db, en and 'Zipline' or 'Tirolesa', { { en and 'Take it down' or 'Recolher a tirolesa', function() lib.callback.await('gil:zipCollect', false, id) end } }
        end
    end
end)

-- pose dos outros: quem está descendo marca o statebag; aqui congela a animação dele no mesmo ponto
local zipRiders = {}
local zipProps = {}
local function dropProp(sid)
    local o = zipProps[sid]
    if o and DoesEntityExist(o) then DetachEntity(o, true, true) DeleteObject(o) end
    zipProps[sid] = nil
end
AddStateBagChangeHandler('gilZipPose', nil, function(bag, _, val)
    local sid = tonumber(bag:match('player:(%d+)'))
    if not sid or sid == GetPlayerServerId(PlayerId()) then return end
    dropProp(sid)
    zipRiders[sid] = val or nil
end)
CreateThread(function()
    local an = CFG.Anim
    while true do
        if next(zipRiders) then
            if not HasAnimDictLoaded(an.dict) then RequestAnimDict(an.dict) end
            local pc = GetEntityCoords(PlayerPedId())
            for sid, att in pairs(zipRiders) do
                local pl = GetPlayerFromServerId(sid)
                local ped = pl ~= -1 and GetPlayerPed(pl) or 0
                if ped ~= 0 and DoesEntityExist(ped) and #(GetEntityCoords(ped) - pc) < 150.0 then
                    if an.freeze then holdPose(ped, an) end
                    if type(att) == 'table' and CFG.Trolley ~= '' and not (zipProps[sid] and DoesEntityExist(zipProps[sid])) then
                        zipProps[sid] = trolleyOn(ped, att)
                    end
                else
                    dropProp(sid)
                end
            end
            Wait(0)
        else
            Wait(500)
        end
    end
end)

AddEventHandler('onResourceStop', function(res) if res == GetCurrentResourceName() then
    for id in pairs(Zips) do clearZip(id) end
    for sid in pairs(zipProps) do dropProp(sid) end
    if LocalPlayer.state.gilZipPose then LocalPlayer.state:set('gilZipPose', false, true) end
end end)
