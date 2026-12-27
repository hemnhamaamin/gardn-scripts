-- ============================================================================
--  Garden Ilegal · cliente: mãos leves (furto), cofres, minijogos, pistas,
--  alertas da lei, mapa, lenço no rosto, leitura de itens e caderno.
-- ============================================================================
GIL = GIL or {}
GIL.light, GIL.masked = false, false
local Robbed = {}        -- [ped] = GetGameTimer()
local RichHash = {}
for _, m in ipairs(Config.RichModels or {}) do RichHash[joaat(m)] = true end

local function playAnim(a, flag)
    if not a or not a.dict then return end
    RequestAnimDict(a.dict)
    local t = GetGameTimer() + 2000
    while not HasAnimDictLoaded(a.dict) and GetGameTimer() < t do Wait(10) end
    if HasAnimDictLoaded(a.dict) then TaskPlayAnim(PlayerPedId(), a.dict, a.name, 4.0, -4.0, -1, flag or 1, 0, false, false, false) end
end
GIL.playAnim = playAnim

-- região aproximada: nome do ponto cadastrado mais perto (para os alertas e pistas)
function GIL.regionAt(c)
    local best, bd = nil, 450.0
    for _, p in pairs(GIL.Points) do
        if p.region then
            local d = #(c - vector3(p.x, p.y, p.z))
            if d < bd then best, bd = p.region, d end
        end
    end
    return best or (GIL.lang() == 'en' and 'the city' or 'a cidade')
end

-- ---------------------------------------------------------------------------
-- mãos leves (usar as luvas liga/desliga)
-- ---------------------------------------------------------------------------
RegisterNetEvent('gil:toggleLight', function()
    if not GIL.light and GIL.shaky() then return end
    GIL.light = not GIL.light
    GIL.notify(GIL.T(GIL.light and 'light_on' or 'light_off'), GIL.light and 'success' or 'info')
end)

local function validTarget(ped, me)
    if ped == me or not DoesEntityExist(ped) or IsPedAPlayer(ped) and not Config.Pickpocket.Players then return false end
    if IsEntityDead(ped) or not IsPedHuman(ped) or IsPedInAnyVehicle(ped, false) or IsPedOnMount(ped) then return false end
    if Robbed[ped] and GetGameTimer() - Robbed[ped] < Config.Pickpocket.NpcCd * 1000 then return false end
    return true
end

GIL.provide(function()
    if not GIL.light then return end
    if not GIL.has(Config.Pickpocket.Item) then GIL.light = false return end
    local me = PlayerPedId()
    local pc = GetEntityCoords(me)
    local best, bd = nil, Config.Pickpocket.Dist
    for _, ped in ipairs(GetGamePool('CPed')) do
        if ped ~= me then
            local d = #(pc - GetEntityCoords(ped))
            if d < bd and validTarget(ped, me) then best, bd = ped, d end
        end
    end
    if not best then return end
    local en = GIL.lang() == 'en'
    local isTarget = GIL.contract and GIL.contract.net and NetworkDoesNetworkIdExist(GIL.contract.net) and NetToPed(GIL.contract.net) == best
    local title = isTarget and (en and 'Contract target' or 'Alvo do contrato') or (en and 'Stranger' or 'Desconhecido')
    local ped = best
    return bd + 0.5, title, { { en and 'Pick the pocket' or 'Furtar o bolso', function() GIL.pickpocket(ped) end } }
end)

local MG = nil   -- minijogo atual: { kind, token, ped, point }
local endGame, simpleGame, abortGame   -- definidas mais abaixo (minijogos)

function GIL.pickpocket(ped)
    if GIL.busy or not DoesEntityExist(ped) then return end
    if GIL.shaky() then return end
    local me = PlayerPedId()
    local pc, nc = GetEntityCoords(me), GetEntityCoords(ped)
    local fwd = GetEntityForwardVector(ped)
    local v = pc - nc
    local len = #v
    local behind = len > 0 and ((fwd.x * v.x + fwd.y * v.y) / len) < -0.3
    local net = NetworkGetEntityIsNetworked(ped) and NetworkGetNetworkIdFromEntity(ped) or nil
    local s = lib.callback.await('gil:pickStart', false, { x = nc.x, y = nc.y, z = nc.z, behind = behind, moving = GetEntitySpeed(ped) > 0.6,
        rich = RichHash[GetEntityModel(ped)] or false, net = net, region = GIL.regionAt(nc) })
    if not s then return end
    GIL.stress((Config.Stress or {}).PickTry)
    GIL.busy = true
    MG = { kind = 'pick', token = s.token, ped = ped }
    playAnim(Config.Pickpocket.Anim, 31)
    if not simpleGame('pick', GIL.lang() == 'en' and 'Picking the pocket' or 'Furtando o bolso', 'hand') then GIL.open('pick', s, true) end
    -- se a pessoa se afastar, acabou
    CreateThread(function()
        while MG and MG.kind == 'pick' do
            Wait(150)
            if not DoesEntityExist(ped) or #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(ped)) > Config.Pickpocket.Escape then
                abortGame()
                break
            end
        end
    end)
end

-- testemunhas: NPCs perto, vivos, que enxergam você
function GIL.witnesses(exclude)
    local me = PlayerPedId()
    local pc = GetEntityCoords(me)
    local n, nearest, nd = 0, nil, 999.0
    for _, ped in ipairs(GetGamePool('CPed')) do
        if ped ~= me and ped ~= exclude and not IsPedAPlayer(ped) and IsPedHuman(ped) and not IsEntityDead(ped) and not IsPedRagdoll(ped) then   -- caído/apagado (clorofórmio) não vê nada
            local d = #(pc - GetEntityCoords(ped))
            if d < (Config.Witness.Dist or 25.0) and HasEntityClearLosToEntity(ped, me, 17) then
                n = n + 1
                if d < nd then nearest, nd = ped, d end
            end
        end
    end
    return n, nearest
end
-- o que dá pra notar na hora: a cavalo? arma na mão?
function GIL.clientSnap()
    local ped = PlayerPedId()
    local ok, w = GetCurrentPedWeapon(ped, true, 0, true)
    local inHand = ok and w and w ~= 0 and w ~= joaat('WEAPON_UNARMED') or false
    local mounted = IsPedOnMount(ped)
    if not mounted then
        local mount = Citizen.InvokeNative(0x4C8B59171957BCF7, ped, Citizen.ResultAsInteger())
        if mount and mount ~= 0 and DoesEntityExist(mount) and #(GetEntityCoords(mount) - GetEntityCoords(ped)) < 25.0 then mounted = true end
    end
    return { inHand = inHand, mounted = mounted }
end
local function witnessFlee(ped)
    if Config.Witness.Flee and ped and DoesEntityExist(ped) then
        ClearPedTasks(ped)
        TaskSmartFleePed(ped, PlayerPedId(), 80.0, -1, 0, 3.0, 0)
    end
end

local function react(ped)
    if not DoesEntityExist(ped) then return end
    ClearPedTasks(ped)
    if math.random(100) <= Config.Pickpocket.FightChance then
        TaskCombatPed(ped, PlayerPedId(), 0, 16)
    else
        TaskSmartFleePed(ped, PlayerPedId(), 60.0, -1, 0, 3.0, 0)
    end
end

-- ---------------------------------------------------------------------------
-- cofres
-- ---------------------------------------------------------------------------
function GIL.crackLockbox(p)
    if GIL.busy then return end
    if not GIL.has(Config.Lockbox.Item) then GIL.notify(GIL.T('need_item', GIL_L(Config.Items[1].label, GIL.lang())), 'error') return end
    if GIL.shaky() then return end
    local s = lib.callback.await('gil:lockStart', false, p.id, GIL.regionAt(vector3(p.x, p.y, p.z)))
    if not s then return end
    GIL.stress((Config.Stress or {}).LockStart)
    GIL.busy = true
    MG = { kind = 'lock', token = s.token, point = p.id }
    local me = PlayerPedId()
    TaskTurnPedToFaceCoord(me, p.x, p.y, p.z, 600)
    Wait(600)
    playAnim(Config.Lockbox.Anim, 1)
    local big = p.type == 'caixaforte'
    if not simpleGame('lock', GIL.lang() == 'en' and (big and 'Cracking the strongroom' or 'Cracking the strongbox') or (big and 'Arrombando a caixa-forte' or 'Arrombando o cofre'), 'lock') then GIL.open('lock', s, true) end
end

-- ---------------------------------------------------------------------------
-- CAIXA-FORTE ESQUECIDA (04/12) · três travas: barrinha → roda da gazua → dinamite → explosão → recolher
-- ---------------------------------------------------------------------------
local SR = {}   -- [pointId] = { st = 'bomb'|'open', token, at }
function GIL.srState(id)
    local r = SR[id]
    if not r then return nil end
    if r.st == 'open' and GetGameTimer() - r.at > ((Config.Strongroom.Bomb or {}).CollectTime or 300) * 1000 then SR[id] = nil return nil end
    return r.st
end
local function en() return GIL.lang() == 'en' end
local function sfx(name, set) pcall(function() Citizen.InvokeNative(0x67C540AA08E4A6F5, name, set, true, 0) end) end
local function srFail(m)
    MG = m
    endGame(false)
end
function GIL.crackStrongroom(p)
    if GIL.busy or SR[p.id] then return end
    if not GIL.has(Config.Lockbox.Item) then GIL.notify(GIL.T('need_item', GIL_L(Config.Items[1].label, GIL.lang())), 'error') return end
    if GIL.shaky() then return end
    local s = lib.callback.await('gil:lockStart', false, p.id, GIL.regionAt(vector3(p.x, p.y, p.z)))
    if not s then return end
    GIL.stress((Config.Stress or {}).LockStart)
    GIL.busy = true
    local m = { kind = 'lock', token = s.token, point = p.id, sr = true, stage = 1, p = p, s = s }
    MG = m
    local me = PlayerPedId()
    TaskTurnPedToFaceCoord(me, p.x, p.y, p.z, 600)
    Wait(600)
    playAnim(Config.Lockbox.Anim, 1)
    CreateThread(function()
        -- TRAVA 1: barrinha
        local S1 = Config.Strongroom.Stage1 or {}
        local won = false
        if GetResourceState('Garden-UI') == 'started' then
            local okCall, res = pcall(function()
                return exports['Garden-UI']:minigame('timing', { strict = true, hits = S1.hits or 4, misses = S1.misses or 1, time = S1.time or 16,
                    zone = S1.zone or 0.18, speed = S1.speed or 0.85, icon = 'lock',
                    label = en() and 'Lock 1 of 3 · First latch' or 'Trava 1 de 3 · Primeiro ferrolho' })
            end)
            won = okCall and res and true or false
        end
        if not won then
            local r = lib.callback.await('gil:lockMiss', false, m.token, true) or {}
            GIL.stress(r.broke and (Config.Stress or {}).LockBroke or (Config.Stress or {}).LockMiss)
            return srFail(m)
        end
        if not lib.callback.await('gil:srStage', false, m.token, 1) then return srFail(m) end
        sfx('menu_select_bet', 'RDRO_Poker_Sounds')
        GIL.notify(en() and 'First latch open. Now the lock: turn the pick.' or 'Primeiro ferrolho aberto. Agora a fechadura: gire a gazua.', 'success')
        -- TRAVA 2: roda da gazua (painel)
        m.stage = 2
        Wait(500)
        GIL.open('lock', s, true)
    end)
end
-- TRAVA 3: plantar a dinamite
function GIL.srStage3(m)
    MG = m
    m.stage = 3
    if not lib.callback.await('gil:srStage', false, m.token, 2) then return srFail(m) end
    GIL.notify(en() and 'Lock open. Last one: plant the dynamite.' or 'Fechadura aberta. Falta a última: plantar a dinamite.', 'success')
    Wait(900)
    local S3 = Config.Strongroom.Stage3 or {}
    playAnim({ dict = 'mech_pickup@loot@vaults@med@safecrack@base', name = 'base' }, 1)
    local won = false
    if GetResourceState('Garden-UI') == 'started' then
        local okCall, res = pcall(function()
            return exports['Garden-UI']:minigame('keys', { strict = true, count = S3.keys or 7, time = S3.time or 9, icon = 'lock',
                label = en() and 'Lock 3 of 3 · Plant the dynamite' or 'Trava 3 de 3 · Plantando a dinamite' })
        end)
        won = okCall and res and true or false
    end
    if not won then
        GIL.notify(en() and 'The fuse went out. Start over.' or 'O pavio apagou. Comece de novo.', 'error')
        return srFail(m)
    end
    if not lib.callback.await('gil:srStage', false, m.token, 3) then return srFail(m) end
    MG = nil
    ClearPedTasks(PlayerPedId())
    GIL.busy = false
    local p = m.p
    SR[p.id] = { st = 'bomb', token = m.token, at = GetGameTimer() }
    local B = Config.Strongroom.Bomb or {}
    -- a dinamite na porta
    local ped = PlayerPedId()
    local fw = GetEntityForwardVector(ped)
    local pc = GetEntityCoords(ped)
    local bx, by, bz = pc.x + fw.x * 0.7, pc.y + fw.y * 0.7, pc.z - 0.95
    local prop
    for _, name in ipairs(B.Models or {}) do
        local h = joaat(name)
        if IsModelInCdimage(h) then
            RequestModel(h)
            local t = GetGameTimer() + 2000
            while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
            if HasModelLoaded(h) then
                prop = CreateObject(h, bx, by, bz, true, true, false)
                PlaceObjectOnGroundProperly(prop)
                FreezeEntityPosition(prop, true)
                SetModelAsNoLongerNeeded(h)
                break
            end
        end
    end
    sfx('player_turn_countdown_start', 'RDRO_Poker_Sounds')
    -- cronômetro na tela
    local secs = B.Seconds or 10
    local safe = B.Safe or 15.0
    local endAt = GetGameTimer() + secs * 1000
    local lastTick = -1
    -- 04/12 · cronômetro no painel (NUI), no padrão das telas da cidade
    SendNUIMessage({ action = 'bomb', op = 'start', ms = secs * 1000, safe = safe, lang = GIL.lang() })
    while GetGameTimer() < endAt do
        local left = math.ceil((endAt - GetGameTimer()) / 1000)
        if left ~= lastTick then lastTick = left sfx('round_start_countdown_tick', 'RDRO_Poker_Sounds') end
        local d = #(GetEntityCoords(PlayerPedId()) - vector3(bx, by, bz))
        SendNUIMessage({ action = 'bomb', op = 'dist', d = d })
        Wait(120)
    end
    SendNUIMessage({ action = 'bomb', op = 'end' })
    -- BUM
    local ex = prop and DoesEntityExist(prop) and GetEntityCoords(prop) or vector3(bx, by, bz)
    if prop and DoesEntityExist(prop) then DeleteObject(prop) end
    pcall(function() Citizen.InvokeNative(0x7D6F58F69DA92530, ex.x, ex.y, ex.z + 0.3, B.Type or 26, B.Scale or 1.6, true, false, 1.5) end)
    for i = 1, (B.Extra or 2) do
        Wait(math.random(180, 420))
        local a = math.random() * math.pi * 2
        pcall(function() Citizen.InvokeNative(0x7D6F58F69DA92530, ex.x + math.cos(a) * 1.6, ex.y + math.sin(a) * 1.6, ex.z + 0.6, 27, 0.8, true, false, 0.8) end)
    end
    SR[p.id] = { st = 'open', token = m.token, at = GetGameTimer() }
    GIL.notify(en() and 'The door is down. Go collect what is inside.' or 'A porta foi pelos ares. Vá recolher o que tem dentro.', 'success')
end
function GIL.srCollect(p)
    local r = SR[p.id]
    if not r or r.st ~= 'open' or GIL.busy then return end
    GIL.busy = true
    SR[p.id] = nil
    TaskTurnPedToFaceCoord(PlayerPedId(), p.x, p.y, p.z, 500)
    Wait(500)
    playAnim({ dict = 'mech_pickup@loot@vaults@med@safecrack@base', name = 'base' }, 1)
    Wait(1800)
    local w, wp = GIL.witnesses()
    local ok = lib.callback.await('gil:lockEnd', false, r.token, true, w, GIL.clientSnap())
    if not ok then witnessFlee(wp) end
    ClearPedTasks(PlayerPedId())
    GIL.busy = false
end

-- ---------------------------------------------------------------------------
-- minijogos (NUI)
-- ---------------------------------------------------------------------------
RegisterNUICallback('mgMiss', function(_, cb)
    if not MG or MG.kind ~= 'lock' then cb({}) return end
    local r = lib.callback.await('gil:lockMiss', false, MG.token) or { broke = true }
    GIL.stress(r.broke and (Config.Stress or {}).LockBroke or (Config.Stress or {}).LockMiss)
    cb(r)
end)
endGame = function(ok)
    local m = MG
    -- caixa-forte: a roda da gazua (trava 2) deu certo → vai para a dinamite (trava 3)
    if m and m.sr and m.stage == 2 and ok then
        SetTimeout(700, function() if GIL.uiOpen then GIL.close() end end)
        CreateThread(function() GIL.srStage3(m) end)
        return
    end
    MG = nil
    if not m then return end
    ok = ok and true or false
    SetTimeout(ok and 700 or 1000, function()
        if GIL.uiOpen then GIL.close() end
        ClearPedTasks(PlayerPedId())
        GIL.busy = false
    end)
    if m.kind == 'pick' then
        local w, wp = GIL.witnesses(m.ped)
        local r = lib.callback.await('gil:pickEnd', false, m.token, ok, w, GIL.clientSnap())
        Robbed[m.ped] = GetGameTimer()
        if not r then react(m.ped) witnessFlee(wp) GIL.stress((Config.Stress or {}).PickCaught) end
    elseif m.kind == 'lock' then
        local w, wp = GIL.witnesses()
        local r = lib.callback.await('gil:lockEnd', false, m.token, ok, w, GIL.clientSnap())
        if not r then witnessFlee(wp) end
    end
end
RegisterNUICallback('mgEnd', function(d, cb) cb('ok') endGame(d and d.ok) end)
-- 04/12: som do jogo no acerto/erro da roda e da barrinha do painel
RegisterNUICallback('mgSfx', function(d, cb)
    cb('ok')
    pcall(function() Citizen.InvokeNative(0x67C540AA08E4A6F5, d and d.ok and 'menu_select_bet' or 'menu_select_fold', 'RDRO_Poker_Sounds', true, 0) end)
end)

-- 28/11: minijogo simples do Garden-UI (barrinha, 3 acertos, 3 vidas). Aqui é crime: errou demais ou acabou o tempo, falha.
--   Devolve false se não der para usar (aí abre o minijogo antigo do painel).
simpleGame = function(kind, label, icon)
    local S = Config.SimpleGame or {}
    if S.Enabled == false or GetResourceState('Garden-UI') ~= 'started' then return false end
    -- Óleo de Dedos (laboratório): os próximos furtos de bolso saem com a barra mais lenta e a faixa maior
    local O = (Config.LabItems or {}).Oleo or {}
    local oiled = kind == 'pick' and (GIL.oilUses or 0) > 0
    if oiled then
        GIL.oilUses = GIL.oilUses - 1
        if GIL.oilUses == 0 then GIL.notify(GIL.lang() == 'en' and 'The oil is gone after this one.' or 'O óleo acaba depois deste.', 'info') end
    end
    local zone = (S.Zone or 0.26) * (oiled and (O.Zone or 1.25) or 1)
    local speed = (S.Speed or 0.65) * (oiled and (O.Speed or 0.6) or 1)
    CreateThread(function()
        local okCall, res = pcall(function()
            return exports['Garden-UI']:minigame('timing', { strict = true, hits = S.Hits or 3, misses = (S.Lives or 3) - 1, time = S.Seconds or 18,
                zone = zone, speed = speed, label = label, icon = icon })
        end)
        local won = okCall and res and true or false
        if MG and MG.kind == 'lock' and not won then   -- falhou no cofre: a gazua pode quebrar (mesma regra de antes, uma vez)
            local r = lib.callback.await('gil:lockMiss', false, MG.token) or {}
            GIL.stress(r.broke and (Config.Stress or {}).LockBroke or (Config.Stress or {}).LockMiss)
        end
        endGame(won)
    end)
    return true
end
abortGame = function()
    SendNUIMessage({ action = 'mgAbort' })
    if GetResourceState('Garden-UI') == 'started' then pcall(function() exports['Garden-UI']:minigameCancel() end) end
end

-- prêmio na tela
RegisterNetEvent('gil:loot', function(d) SendNUIMessage({ action = 'loot', data = d, lang = GIL.lang() }) end)

-- ---------------------------------------------------------------------------
-- cenas de crime e pistas (só quem tem a lupa vê; com o trapo dá pra apagar)
-- ---------------------------------------------------------------------------
local Scenes = {}
function GIL.setScenes(list) Scenes = list or {} end
RegisterNetEvent('gil:scenes', function(list) GIL.setScenes(list) end)

local function canSee() return GIL.has('gil_lupa') or GIL.has('gil_trapo') or GIL.has('gil_sabao_soda') end
local seeing = false
CreateThread(function()
    while true do
        Wait(1000)
        seeing = #Scenes > 0 and canSee()
    end
end)
CreateThread(function()
    while true do
        if seeing then
            local pc = GetEntityCoords(PlayerPedId())
            local any = false
            for _, s in ipairs(Scenes) do
                if #(pc - vector3(s.x, s.y, s.z)) < Config.Scenes.SeeDist + Config.Scenes.Radius then
                    for _, c in ipairs(s.clues) do
                        if #(pc - vector3(c.x, c.y, c.z)) < Config.Scenes.SeeDist then
                            any = true
                            local gz = GIL.groundAt(c.x, c.y, c.z)
                            Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, c.x, c.y, gz + 0.02, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.26, 0.26, 0.03, 255, 255, 252, 75, false, false, 2, false, 0, 0, false)
                        end
                    end
                end
            end
            Wait(any and 0 or 500)
        else
            Wait(800)
        end
    end
end)
GIL.provide(function()
    if not seeing then return end
    local pc = GetEntityCoords(PlayerPedId())
    local best, bd, bs = nil, 1.6, nil
    for _, s in ipairs(Scenes) do
        for _, c in ipairs(s.clues) do
            local d = #(pc - vector3(c.x, c.y, c.z))
            if d < bd then best, bd, bs = c, d, s end
        end
    end
    if not best then return end
    local en = GIL.lang() == 'en'
    local opts = {}
    local sid, idx = bs.id, best.i
    if GIL.has('gil_lupa') then opts[#opts + 1] = { en and 'Collect clue' or 'Recolher a pista', function()
        TaskStartScenarioInPlace(PlayerPedId(), joaat('WORLD_HUMAN_CROUCH_INSPECT'), 2200, true, false, false, false)
        Wait(2200) ClearPedTasks(PlayerPedId())
        lib.callback.await('gil:clueTake', false, sid, idx)
    end } end
    if GIL.has('gil_trapo') then opts[#opts + 1] = { en and 'Wipe the clue' or 'Apagar a pista', function()
        TaskStartScenarioInPlace(PlayerPedId(), joaat('WORLD_HUMAN_CROUCH_INSPECT'), 1800, true, false, false, false)
        Wait(1800) ClearPedTasks(PlayerPedId())
        lib.callback.await('gil:clueWipe', false, sid, idx)
    end } end
    if GIL.has('gil_sabao_soda') then opts[#opts + 1] = { en and 'Scrub the whole scene' or 'Lavar a cena inteira', function()
        TaskStartScenarioInPlace(PlayerPedId(), joaat('WORLD_HUMAN_CROUCH_INSPECT'), 4000, true, false, false, false)
        Wait(4000) ClearPedTasks(PlayerPedId())
        lib.callback.await('gil:sceneWipe', false, sid, idx)
    end } end
    return bd, en and 'Something on the ground' or 'Algo no chão', opts
end)

-- ---------------------------------------------------------------------------
-- alertas (lei), mapa rabiscado e sinal em área
-- ---------------------------------------------------------------------------
local function areaBlip(x, y, z, r, secs, name)
    local b = Citizen.InvokeNative(0x45F13B7E0A15C880, -1282792512, x + 0.0, y + 0.0, z + 0.0, r + 0.0)
    if name then Citizen.InvokeNative(0x9CB1A1623062F402, b, name) end
    if GetResourceState('Garden-Map') == 'started' then pcall(function() exports['Garden-Map']:AreaTrack(b, x, y, r, name) end) end   -- círculo no mapa de Saint Denis
    SetTimeout((secs or 120) * 1000, function() if DoesBlipExist(b) then RemoveBlip(b) end end)
    return b
end
GIL.areaBlip = areaBlip
RegisterNetEvent('gil:alert', function(a)
    areaBlip(a.x, a.y, a.z, a.radius or 80.0, 150, GIL.lang() == 'en' and 'Witness report' or 'Denúncia')
    GIL.notify(a.text, 'error')
end)
-- Mapa do Submundo: marcas no mapa da cidade (Garden-Map) por alguns minutos
local underToken = 0
RegisterNetEvent('gil:underMap', function(d)
    if type(d) ~= 'table' then return end
    underToken = underToken + 1
    local tok = underToken
    local hasMap = GetResourceState('Garden-Map') == 'started'
    if hasMap then pcall(function() exports['Garden-Map']:Dots('ilegal_submundo', d.dots or {}) end) end
    if d.mark then areaBlip(d.mark.x, d.mark.y, d.mark.z, d.mark.radius or 45.0, d.mark.time or 1200, GIL.lang() == 'en' and 'Hidden strongbox' or 'Cofre escondido') end
    if hasMap and d.open then pcall(function() exports['Garden-Map']:Open() end) end
    SetTimeout((d.secs or 1200) * 1000, function()
        if tok ~= underToken then return end
        if GetResourceState('Garden-Map') == 'started' then pcall(function() exports['Garden-Map']:Dots('ilegal_submundo', {}) end) end
        GIL.notify(GIL.T('under_off'), 'info')
    end)
end)

RegisterNetEvent('gil:mapMark', function(m)
    areaBlip(m.x, m.y, m.z, m.radius or 45.0, m.time or 1800, GIL.lang() == 'en' and 'Hideout' or 'Esconderijo')
end)

-- ---------------------------------------------------------------------------
-- MONÓCULO: único jeito de usar os Olhos de Águia. Enquanto os Olhos estão ativos o estresse sobe,
-- cada vez mais rápido quanto mais tempo seguido de uso.
-- ---------------------------------------------------------------------------
local monoOn = false
local function eagle(on) Citizen.InvokeNative(0xA63FCAD3A6FEC6D2, PlayerId(), on and true or false) end   -- ENABLE_EAGLEEYE
local function eagleActive()
    local ok, r = pcall(function() return Citizen.InvokeNative(0x45AB66D02B601FA7, PlayerId()) end)        -- IS_SECONDARY_SPECIAL_ABILITY_ACTIVE (Olhos de Águia)
    return ok and (r == true or r == 1)
end
local function monoStop(msg)
    if not monoOn then return end
    monoOn = false
    LocalPlayer.state:set('gardenMonoculo', false, false)
    eagle(false)
    if msg then GIL.notify(GIL.T(msg), msg == 'mono_off' and 'info' or 'error') end
end
RegisterNetEvent('gil:monocle', function()
    if monoOn then monoStop('mono_off') return end
    if GIL.shaky() then return end
    local M = Config.Monocle or {}
    monoOn = true
    LocalPlayer.state:set('gardenMonoculo', true, false)
    eagle(true)
    GIL.notify(GIL.T('mono_on'), 'success')
    CreateThread(function()
        local RSG = GardenCore
        local streak, idle, tick, check = 0.0, 0.0, M.Tick or 2, 0
        while monoOn do
            Wait(tick * 1000)
            if not monoOn then break end
            local ped = PlayerPedId()
            if IsEntityDead(ped) then monoStop('mono_off') break end
            check = check + tick
            if check >= 6 then   -- perdeu / vendeu / foi roubado: os Olhos desligam
                check = 0
                local has = true
                pcall(function() has = RSG.Functions.HasItem(M.Item or 'gil_monoculo') end)
                if has == false then monoStop('mono_lost') break end
            end
            eagle(true)   -- o jogo às vezes desliga sozinho; com o monóculo posto fica liberado
            if eagleActive() then
                idle = 0.0
                streak = streak + tick
                local gain = math.min(M.Max or 4.0, (M.Base or 0.5) + (M.Growth or 0.04) * streak)
                TriggerEvent('hud:client:GainStress', gain)
                if (M.OffAt or 0) > 0 and (LocalPlayer.state.stress or 0) >= M.OffAt then monoStop('mono_tired') break end
            else
                idle = idle + tick
                if idle >= (M.Rest or 20) then streak = 0.0 end
            end
        end
    end)
end)
AddEventHandler('onResourceStop', function(res) if res == GetCurrentResourceName() and monoOn then eagle(false) LocalPlayer.state:set('gardenMonoculo', false, false) end end)

-- lenço no rosto
RegisterNetEvent('gil:mask', function()
    GIL.masked = not GIL.masked
    TriggerServerEvent('gil:mask', GIL.masked)
    GIL.notify(GIL.T(GIL.masked and 'mask_on' or 'mask_off'), 'info')
end)

-- ---------------------------------------------------------------------------
-- ler itens (pista, relatório, carta, pacote...) e caderno
-- ---------------------------------------------------------------------------
RegisterNetEvent('gil:read', function(name, info, slot)
    if GIL.uiOpen then return end
    if name == 'gil_pacote' and info.x then areaBlip(info.x, info.y, info.z, 12.0, 300, info.dest) end
    GIL.open('read', { name = name, info = info, slot = slot })
end)
RegisterNetEvent('gil:openCase', function()
    if GIL.uiOpen then return end
    local d = lib.callback.await('gil:caseData', false)
    if not d then return end
    TaskStartScenarioInPlace(PlayerPedId(), joaat('WORLD_HUMAN_WRITE_NOTEBOOK'), -1, true, false, false, false)
    GIL.onClose = function() ClearPedTasks(PlayerPedId()) end
    GIL.open('case', d)
end)
RegisterNUICallback('clueBurn', function(d, cb)
    lib.callback.await('gil:clueBurn', false, d)
    cb(lib.callback.await('gil:caseData', false) or {})
end)
RegisterNUICallback('clueGlue', function(_, cb)
    lib.callback.await('gil:clueGlue', false)
    cb(lib.callback.await('gil:caseData', false) or {})
end)
RegisterNUICallback('clueDetach', function(d, cb)
    lib.callback.await('gil:clueDetach', false, d.idx)
    cb(lib.callback.await('gil:caseData', false) or {})
end)


-- ---------------------------------------------------------------------------
-- maleta de roupas: raspar a etiqueta / escrever nome falso
-- ---------------------------------------------------------------------------
RegisterNetEvent('gil:caseTag', function(kind)
    if GIL.busy then return end
    local name
    if kind == 'forge' then
        local r = lib.inputDialog(GIL.T('case_forge_title'), { { type = 'input', label = GIL.T('case_forge_label'), required = true, min = 2, max = 40 } })
        name = r and r[1]
        if not name or name == '' then return end
    end
    GIL.busy = true
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, joaat(kind == 'forge' and 'WORLD_HUMAN_WRITE_NOTEBOOK' or 'WORLD_HUMAN_CROUCH_INSPECT'), -1, true, false, false, false)
    local done = lib.progressBar({ duration = kind == 'forge' and 6000 or 4500, label = GIL.T(kind == 'forge' and 'case_forging' or 'case_scratching'),
        canCancel = true, disable = { move = true, car = true, combat = true } })
    ClearPedTasks(ped)
    if done then lib.callback.await('gil:caseTag', false, kind, name) end
    GIL.busy = false
end)


-- ---------------------------------------------------------------------------
-- Fumaça de Fuga (Config.Smoke). A partícula é escolhida pela staff.
-- ---------------------------------------------------------------------------
RegisterNetEvent('gil:smoke', function(p)
    local C = Config.Smoke or {}
    if not p or #(GetEntityCoords(PlayerPedId()) - vector3(p.x, p.y, p.z)) > (C.Range or 150.0) then return end
    CreateThread(function()
        local asset = C.Asset or 'core'
        if asset ~= 'core' then
            RequestNamedPtfxAsset(GetHashKey(asset))
            local lim = GetGameTimer() + 3000
            while not HasNamedPtfxAssetLoaded(GetHashKey(asset)) and GetGameTimer() < lim do Wait(10) end
        end
        -- 3 fumaças lado a lado (perpendicular a quem jogou) / clouds side by side
        local n, gap = math.max(1, C.Count or 3), C.Spacing or 2.5
        local h = math.rad((p.h or 0.0) + 90.0)
        local dx, dy = -math.sin(h), math.cos(h)
        local fxs = {}
        for i = 1, n do
            local off = (i - (n + 1) / 2) * gap
            UseParticleFxAsset(asset)
            fxs[#fxs + 1] = StartParticleFxLoopedAtCoord(C.Name or 'ent_amb_generic_roof_smoke_fog', p.x + dx * off, p.y + dy * off, p.z, 0.0, 0.0, 0.0, C.Scale or 10.0, false, false, false, false)
        end
        Wait((C.Seconds or 30) * 1000)
        for _, fx in ipairs(fxs) do if fx and fx ~= 0 then StopParticleFxLooped(fx, false) end end
    end)
end)

-- arremesso da Fumaça de Fuga / Escape Smoke throw
RegisterNetEvent('gil:throwSmoke', function()
    local C = (Config.Smoke or {}).Throw or {}
    local ped = PlayerPedId()
    CreateThread(function()
        -- animação de arremesso (se o dicionário não carregar, joga sem animação)
        local dict = C.Dict
        if dict then
            RequestAnimDict(dict)
            local lim = GetGameTimer() + 1500
            while not HasAnimDictLoaded(dict) and GetGameTimer() < lim do Wait(10) end
            if HasAnimDictLoaded(dict) then TaskPlayAnim(ped, dict, C.Anim or 'throw_m_fb_stand', 8.0, -8.0, 1200, 48, 0.0, false, false, false) Wait(450) end
        end
        -- direção: para onde a câmera olha / direction: where the camera looks
        local rot = GetGameplayCamRot(2)
        local rx, rz = math.rad(rot.x), math.rad(rot.z)
        local dir = vector3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
        local hand = GetPedBoneCoords(ped, 11300, 0.0, 0.0, 0.0)
        if not hand or hand.x == 0.0 then hand = GetOffsetFromEntityInWorldCoords(ped, 0.3, 0.4, 0.5) end
        local model = GetHashKey(C.Prop or 'p_bottlebeer01a')
        RequestModel(model)
        local lim = GetGameTimer() + 1500
        while not HasModelLoaded(model) and GetGameTimer() < lim do Wait(10) end
        local landed
        if HasModelLoaded(model) then
            local obj = CreateObject(model, hand.x + dir.x * 0.5, hand.y + dir.y * 0.5, hand.z + 0.1, false, false, false)
            SetModelAsNoLongerNeeded(model)
            SetEntityNoCollisionEntity(obj, ped, false)
            SetEntityVelocity(obj, dir.x * (C.Force or 16.0), dir.y * (C.Force or 16.0), dir.z * (C.Force or 16.0) + (C.Lift or 5.0))
            local start = GetGameTimer()
            while GetGameTimer() - start < 4000 do
                Wait(0)
                if GetGameTimer() - start > 150 and (HasEntityCollidedWithAnything(obj) or #GetEntityVelocity(obj) < 0.6) then break end
            end
            landed = GetEntityCoords(obj)
            DeleteObject(obj)
        end
        if not landed then landed = GetOffsetFromEntityInWorldCoords(ped, 0.0, 6.0, 0.0) end
        local ok, gz = GetGroundZFor_3dCoord(landed.x, landed.y, landed.z + 1.0, false)
        TriggerServerEvent('gil:smokeLanded', { x = landed.x, y = landed.y, z = (ok and gz or landed.z) + 0.2, h = GetEntityHeading(ped) })
    end)
end)
