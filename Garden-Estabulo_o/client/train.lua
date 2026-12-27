-- ============================================================================
--  Garden Estábulo · cliente: treinador (pista), ferraduras (minijogo) e
--  ferrador (emprego: ferra o cavalo de outra pessoa)
-- ============================================================================
GES = GES or {}
local RUN = nil       -- treino em andamento
local SHOE = nil      -- ferragem em andamento: { token | offer, mode }

local function tpid() return GES.trainerPoint and GES.trainerPoint.id end
local function horseNear(maxd)
    local H = GES.H
    if not GES.horseAlive() then return false end
    return #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(H.ped)) <= (maxd or 15.0)
end

RegisterNUICallback('trainerRefresh', function(_, cb) cb(lib.callback.await('ges:trainer', false, tpid()) or false) end)
RegisterNUICallback('trainerBuy', function(d, cb) cb(lib.callback.await('ges:trainerBuy', false, tpid(), d.item, d.n) or false) end)

-- ---------------------------------------------------------------------------
-- pista de treino
-- ---------------------------------------------------------------------------
local function runEnd(ok, msg)
    if not RUN then return end
    local r = RUN
    RUN = nil
    if r.blip and DoesBlipExist(r.blip) then RemoveBlip(r.blip) end
    SendNUIMessage({ action = 'trainhud', show = false })
    if msg then GES.notify(GES.T(msg), 'error') end
    local res = lib.callback.await('ges:trainEnd', false, r.token, ok)
    if ok and res then SendNUIMessage({ action = 'levelup', horse = res }) end
end
table.insert(GES.cleanup, function() if RUN and RUN.blip and DoesBlipExist(RUN.blip) then RemoveBlip(RUN.blip) end end)

local function cpBlip(c)
    local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, c.x, c.y, c.z)
    SetBlipSprite(b, joaat('blip_ambient_chore'), true)
    Citizen.InvokeNative(0x9CB1A1623062F402, b, GES.en() and 'Training course' or 'Pista de treino')
    return b
end

-- ------------------------------------------------------------------ pista (27/11): círculos grandes no chão
-- próximos pontos em cinza claro, numerados e ligados; o ponto da vez fica BRANCO e pulsa
local function cpGz(c)
    if c._gz then return c._gz end
    local ok, gz = GetGroundZFor_3dCoord(c.x, c.y, c.z + 1.0, false)
    if ok and gz and gz ~= 0.0 and math.abs(gz - (c.z - 1.0)) < 4.0 then c._gz = gz return gz end
    return c.z - 1.0
end
local function cmk(x, y, z, w, h, r, g, b, a)
    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, x, y, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, w, w, h, r, g, b, a, false, false, 2, false, 0, 0, false)
end
local function cnum(x, y, z, s, scale, a)
    local on, sx, sy = GetScreenCoordFromWorldCoord(x, y, z)
    if not on then return end
    SetTextScale(scale, scale)
    SetTextColor(255, 255, 252, a)
    SetTextCentre(true)
    pcall(SetTextDropshadow, 1, 0, 0, 0, 255)
    DisplayText(CreateVarString(10, 'LITERAL_STRING', s), sx, sy)
end
local function drawCourse(R, pc)
    local last = math.min(#R.course, R.i + 8)
    local prev
    for i = R.i, last do
        local c = R.course[i]
        local z = cpGz(c) + 0.04
        local d = #(pc - vector3(c.x, c.y, c.z))
        if i == R.i then
            local p = 1.0 + 0.06 * math.sin(GetGameTimer() / 240)
            cmk(c.x, c.y, z, 8.6 * p, 0.10, 255, 255, 252, 160)     -- círculo branco
            cmk(c.x, c.y, z + 0.01, 7.4, 0.10, 20, 20, 22, 110)     -- miolo escuro (vira anel)
            cmk(c.x, c.y, z + 0.02, 1.4, 0.10, 255, 255, 252, 220)  -- centro
            cmk(c.x, c.y, z, 0.30, 9.0, 255, 255, 252, d < 10.0 and 40 or 110) -- coluna de luz
            cnum(c.x, c.y, z + 9.6, tostring(i), 0.5, 255)
        elseif d < 400.0 then
            cmk(c.x, c.y, z, 7.0, 0.08, 205, 205, 202, 85)          -- círculo cinza claro
            cmk(c.x, c.y, z + 0.01, 6.0, 0.08, 20, 20, 22, 60)
            if d < 180.0 then cnum(c.x, c.y, z + 2.0, tostring(i), 0.36, 160) end
        end
        if prev then DrawLine(prev.x, prev.y, prev.z + 0.2, c.x, c.y, z + 0.2, 215, 215, 212, i == R.i + 1 and 170 or 90) end
        prev = { x = c.x, y = c.y, z = z }
    end
end

local function areaOf(course)
    local cx, cy, cz, n = 0.0, 0.0, 0.0, #course
    for _, c in ipairs(course) do cx, cy, cz = cx + c.x, cy + c.y, cz + c.z end
    cx, cy, cz = cx / n, cy / n, cz / n
    local r = 0.0
    for _, c in ipairs(course) do r = math.max(r, #(vector2(c.x, c.y) - vector2(cx, cy))) end
    return vector3(cx, cy, cz), r + (Config.Train.AreaPad or 35.0)
end

RegisterNUICallback('trainStart', function(_, cb)
    if not horseNear(25.0) then cb(false) GES.notify(GES.T('tr_none'), 'error') return end
    local r = lib.callback.await('ges:trainStart', false, tpid())
    cb(r and true or false)
    if not r then return end
    GES.close()
    local center, radius = areaOf(r.course)
    RUN = { token = r.token, course = r.course, i = 1, limit = r.limit * 1000, off = 0, st = 1, val = 0.0,
            t0 = GetGameTimer(), center = center, radius = radius, maxT = math.max((Config.Train.MaxSessionMin or 15) * 60000, r.limit * 1000 + 600000) }   -- pista longa: o tempo da pista + 10 min para as outras etapas
    CreateThread(function()
        local stages, lang = Config.Train.Stages, GES.lang()
        local lastHud, lastPos = 0, nil
        local function stageStart(R)
            R.val, R.ct0, lastPos = 0.0, GetGameTimer(), nil
            if R.blip and DoesBlipExist(R.blip) then RemoveBlip(R.blip) end
            R.blip = nil
            if stages[R.st].kind == 'course' then R.i = 1 R.blip = cpBlip(R.course[1]) end
            SendNUIMessage({ action = 'sfx', k = 'cp' })
        end
        stageStart(RUN)
        while RUN do
            Wait(0)
            local R = RUN
            local sg = stages[R.st]
            local horse = GES.H.ped
            local me = PlayerPedId()
            local pc = GetEntityCoords(me)
            local dt = GetFrameTime()
            -- desceu do cavalo
            if not GES.ridingMine() then
                R.off = R.off + dt
                if R.off > 4.0 then runEnd(false, 'tr_dismount') break end
            else
                R.off = 0
            end
            if GetGameTimer() - R.t0 > R.maxT then runEnd(false, 'tr_session') break end
            local inside = #(vector2(pc.x, pc.y) - vector2(R.center.x, R.center.y)) <= R.radius
            local speed = (horse and DoesEntityExist(horse)) and GetEntitySpeed(horse) or 0.0
            local moved = 0.0
            if lastPos then moved = #(pc - lastPos) end
            lastPos = pc
            if moved > 15.0 then moved = 0.0 end   -- teleporte / respawn não conta
            local riding = GES.ridingMine()
            local left = nil
            if sg.kind == 'course' then
                local c = R.course[R.i]
                drawCourse(R, pc)
                left = R.limit - (GetGameTimer() - R.ct0)
                if #(vector2(pc.x, pc.y) - vector2(c.x, c.y)) < 4.2 and math.abs(pc.z - c.z) < 6.0 and riding then
                    SendNUIMessage({ action = 'sfx', k = 'cp' })
                    R.i = R.i + 1
                    if R.blip and DoesBlipExist(R.blip) then RemoveBlip(R.blip) end
                    R.blip = nil
                    if R.i <= #R.course then R.blip = cpBlip(R.course[R.i]) end
                end
                R.val = R.i - 1
                if left <= 0 then runEnd(false, 'tr_fail') break end
            elseif riding and inside then
                if sg.kind == 'distance' then R.val = R.val + moved
                elseif sg.kind == 'speed' then if speed >= sg.min then R.val = R.val + dt end
                elseif sg.kind == 'band' then if speed >= sg.min and speed <= sg.max then R.val = R.val + dt end
                elseif sg.kind == 'walk' then if speed <= sg.max then R.val = R.val + moved end end
            end
            local max = (sg.kind == 'course' and #R.course) or sg.meters or sg.seconds or 1
            if R.val >= max then
                R.st = R.st + 1
                if R.st > #stages then runEnd(true) break end
                stageStart(R)
            elseif GetGameTimer() - lastHud > 150 then
                lastHud = GetGameTimer()
                local unit = (sg.kind == 'course' and '') or ((sg.meters and 'm') or 's')
                SendNUIMessage({ action = 'trainhud', show = true, st = R.st, n = #stages, title = GES_L(sg.label, lang), desc = GES_L(sg.desc, lang),
                    val = math.floor(R.val), max = max, unit = unit, left = left and left / 1000 or nil, out = not inside and sg.kind ~= 'course', outTxt = GES.T('tr_out'),
                    horse = GES.H.st and GES.H.st.name or '' })
            end
        end
    end)
end)

-- ---------------------------------------------------------------------------
-- ferraduras: minijogo na tela (bater os cravos no tempo certo)
-- ---------------------------------------------------------------------------
local function shoeAnim(on, target)
    local me = PlayerPedId()
    if on then
        if target and DoesEntityExist(target) then
            local c = GetEntityCoords(target)
            TaskTurnPedToFaceCoord(me, c.x, c.y, c.z, 700)
            Wait(700)
        end
        TaskStartScenarioInPlace(me, joaat('WORLD_HUMAN_CROUCH_INSPECT'), -1, true, false, false, false)
    else
        ClearPedTasks(me)
    end
end

-- ferrar: animação + barra de progresso (sem minijogo)
local function runShoe(target, label, cancel)
    shoeAnim(true, target)
    -- 28/11: marteladas no minijogo minimalista do Garden-UI (ESPAÇO na hora certa); sem ele, a barra de sempre
    local ok
    if Config.ShoeMinigame ~= false and GetResourceState('Garden-UI') == 'started' then
        local okCall, res = pcall(function()
            return exports['Garden-UI']:minigame('timing', { hits = 4, misses = 3, minMs = (Config.ShoeSeconds or 10) * 1000, time = (Config.ShoeSeconds or 10) + 12, label = (label or ''):gsub('%.+$', '') })
        end)
        if okCall then ok = res and true or false end
    end
    if ok == nil then ok = lib.progressBar({ duration = (Config.ShoeSeconds or 10) * 1000, label = label, canCancel = cancel and true or false,
        useWhileDead = false, disable = { move = true, car = true, combat = true, mouse = false } }) end
    shoeAnim(false)
    return ok
end

RegisterNUICallback('shoeBuy', function(d, cb)
    if not horseNear(15.0) then cb(false) GES.notify(GES.T('tr_none'), 'error') return end
    local r = lib.callback.await('ges:shoeStart', false, tpid(), d.shoe, d.pay)
    cb(r and true or false)
    if not r then return end
    local s = GES_Shoe(r.shoe)
    GES.close()
    CreateThread(function()
        runShoe(GES.H.ped, s and GES_L(s.label, GES.lang()) or '', false)   -- já pago: não cancela
        lib.callback.await('ges:shoeEnd', false, r.token, 1.0)
    end)
end)

RegisterNUICallback('shoeDone', function(d, cb)
    cb('ok')
    local S = SHOE
    SHOE = nil
    GES.close()
    shoeAnim(false)
    if not S then return end
    local q = tonumber(d.quality) or 0.5
    if S.mode == 'npc' then
        lib.callback.await('ges:shoeEnd', false, S.token, q)
    else
        lib.callback.await('ges:jobShoeEnd', false, S.offer, d.cancel and false or q)
    end
end)

-- ---------------------------------------------------------------------------
-- FERRADOR: ALT no cavalo de outra pessoa → oferecer ferragem
-- ---------------------------------------------------------------------------
local function otherHorseNear()
    local me = PlayerPedId()
    if IsPedOnMount(me) then return end
    local pc = GetEntityCoords(me)
    local best, bd = nil, 2.8
    for _, ped in ipairs(GetGamePool('CPed')) do
        if ped ~= me and DoesEntityExist(ped) and not IsEntityDead(ped) and IsPedHuman(ped) == false then
            local st = Entity(ped).state.gesH
            if st and st.cid ~= GES.cid then
                local d = #(pc - GetEntityCoords(ped))
                if d < bd then best, bd = { ped = ped, st = st }, d end
            end
        end
    end
    return best, bd
end

GES.provide(function()
    if not GES.trainerJob then return end
    local h, d = otherHorseNear()
    if not h then return end
    local en = GES.en()
    return d + 0.4, h.st.name or (en and 'Horse' or 'Cavalo'), { { en and 'Offer horseshoeing' or 'Oferecer ferragem', function()
        local shoes = {}
        for _, s in ipairs(Config.Shoes) do
            if s.item then shoes[#shoes + 1] = { id = s.id, label = s.label, price = s.price, km = s.km, bonus = s.bonus, item = s.item, have = GES.has(s.item) } end
        end
        GES.offerTarget = h
        GES.open('offerMake', { horse = h.st.name, horseId = h.st.id, shoes = shoes, jobPay = Config.ShoeJobPay })
    end } }
end)

RegisterNUICallback('jobOffer', function(d, cb)
    local h = GES.offerTarget
    cb('ok')
    GES.close()
    if not h then return end
    lib.callback.await('ges:jobOffer', false, { horse = h.st.id, shoe = d.shoe, price = d.price })
end)

-- dono recebe a proposta
RegisterNetEvent('ges:offer', function(o)
    if GES.uiOpen then
        -- tela ocupada: aceita pela notificação depois
        GES.notify(GES.T('sh_offer', o.from, o.shoe, o.money), 'info')
    end
    GES.open('offer', o)
end)
RegisterNUICallback('offerReply', function(d, cb)
    cb('ok')
    GES.close()
    lib.callback.await('ges:offerReply', false, d.id, d.yes == true)
end)

-- ferrador: dono aceitou e pagou → minijogo
RegisterNetEvent('ges:offerGo', function(o)
    local h = GES.offerTarget
    local s = GES_Shoe(o.shoe)
    if GES.uiOpen then GES.close() end
    CreateThread(function()
        local ok = runShoe(h and h.ped, s and GES_L(s.label, GES.lang()) or '', true)
        lib.callback.await('ges:jobShoeEnd', false, o.id, ok and 1.0 or false)
    end)
end)
