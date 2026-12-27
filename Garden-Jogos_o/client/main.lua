-- ============================================================================
--  Garden-Jogos · cliente
--  O jogo acontece na mesa de verdade: cartas, fichas, pedras, dados e copos são objetos nativos do jogo,
--  o boneco usa as animações dos minijogos do RDR2 (com as cartas na mão), o crupiê do vinte-e-um é um NPC
--  com as animações do crupiê do jogo, sons e HUD de minijogo nativos. A tela só mostra o que não dá para
--  ver na mesa e fica presa nela: o painel do meio em cima do centro, a plaquinha em cima de cada lugar.
-- ============================================================================
local PID = 'gardenjogos'
local Lang = Config.Language
local function T(k, ...) return JogT(Lang, k, ...) end
local function L(o) return JogL(o, Lang) end
local function notify(msg, kind) lib.notify({ description = msg, type = kind or 'inform', duration = 5000 }) end

local Tables = {}          -- [id] = mesa pública do servidor
local Spawned = {}         -- [id] = { table = ent, chairs = {}, deco = {}, dealer = ped }
local Seated = nil         -- { tid, seat, game, t, geo }
local Watching = nil       -- tid
local target, uiOpen, adminOpen = nil, false, false
local View = nil           -- última visão da mesa onde estou (sentado ou assistindo)
local PubView = {}         -- [tid] = visão pública das mesas perto (para os objetos)
local P = Config.Props

local function ui(t) t.lang = t.lang or Lang SendNUIMessage(t) end
local function cfgOf(t) return Config.Games[t.game] end

-- ------------------------------------------------------------------ geometria
local function vdir(h) local r = math.rad(h) return vector3(-math.sin(r), math.cos(r), 0.0) end
local function vright(h) local r = math.rad(h) return vector3(math.cos(r), math.sin(r), 0.0) end
local function dealerDir(t)
    if t.dealerpos then
        local d = vector3(t.dealerpos.x - t.x, t.dealerpos.y - t.y, 0.0)
        local L = #d
        if L > 0.01 then return d / L, (math.deg(math.atan(-d.x, d.y)) + 360.0) % 360.0 end
    end
    return vdir(t.h or 0.0), t.h or 0.0
end
local function topZ(t) return t.z + (t.top or Config.TableTop[t.model] or Config.TableTop.default) end

-- lugar i: em volta da mesa (pôquer/dominó/dados) ou num arco de um lado (vinte-e-um: o crupiê fica do outro lado)
-- ajuste do assento (staff, no jogo): frente/trás, altura e giro, salvo por mesa
local function seatOff(t, g)
    local o = t.seatoff
    if type(o) ~= 'table' or tonumber(o.v) ~= 2 then return g end   -- ajuste antigo (do jeito velho de sentar) é ignorado
    g.pos = g.pos + g.dir * (tonumber(o.f) or 0.0) + vector3(0.0, 0.0, tonumber(o.z) or 0.0)
    g.h = (g.h + (tonumber(o.r) or 0.0)) % 360.0
    return g
end
local seatGeoRaw
local function seatGeo(t, i) return seatOff(t, seatGeoRaw(t, i)) end
-- acha a cadeira de verdade do jogo perto de um ponto (cache por lugar; procura de novo a cada 2 s se sumir)
local ChairCache = {}
local function chairLike(e)
    local mn, mx = GetModelDimensions(GetEntityModel(e))
    local w, l, h = mx.x - mn.x, mx.y - mn.y, mx.z - mn.z
    return h > 0.55 and h < 1.6 and w > 0.3 and w < 1.1 and l < 1.1, mn, mx
end
local function chairAt(key, p)
    local c = ChairCache[key]
    if c and c.e and DoesEntityExist(c.e) then
        local ep = GetEntityCoords(c.e)
        if #(vector3(ep.x - p.x, ep.y - p.y, 0.0)) < (Config.ChairSearch or 0.6) then return c.e end
    end
    if c and not c.e and GetGameTimer() < (c.retry or 0) then return nil end
    local best, bd = nil, Config.ChairSearch or 0.6
    local ok, pool = pcall(GetGamePool, 'CObject')
    if ok and type(pool) == 'table' then
        for _, e in ipairs(pool) do
            if DoesEntityExist(e) then
                local ep = GetEntityCoords(e)
                local d = #(vector3(ep.x - p.x, ep.y - p.y, 0.0))
                if d < bd and math.abs(ep.z - p.z) < 1.2 and chairLike(e) then best, bd = e, d end
            end
        end
    end
    ChairCache[key] = { e = best, retry = GetGameTimer() + 2000 }
    return best
end
-- assento de uma cadeira de verdade: centro do assento e para onde ela está virada (o eixo da cadeira mais perto da mesa)
local function chairSeat(e, center)
    local _, mn, mx = chairLike(e)
    local o = GetEntityCoords(e)
    local mid = GetOffsetFromEntityInWorldCoords(e, (mn.x + mx.x) * 0.5, (mn.y + mx.y) * 0.5, 0.0)
    local toC = vector3(center.x - mid.x, center.y - mid.y, 0.0)
    local L = #toC
    toC = L > 0.01 and toC / L or vector3(0.0, 1.0, 0.0)
    local best, bdot = toC, -2.0
    for _, a in ipairs({ { 0.0, 1.0 }, { 0.0, -1.0 }, { 1.0, 0.0 }, { -1.0, 0.0 } }) do
        local w = GetOffsetFromEntityInWorldCoords(e, a[1], a[2], 0.0) - o
        w = vector3(w.x, w.y, 0.0)
        local wl = #w
        if wl > 0.01 then
            w = w / wl
            local dot = w.x * toC.x + w.y * toC.y
            if dot > bdot then best, bdot = w, dot end
        end
    end
    -- a cadeira está muito de lado (giratória virada): o boneco olha para a mesa
    if bdot < math.cos(math.rad(Config.ChairMaxTurn or 55)) then best = toC end
    return vector3(mid.x, mid.y, o.z), best
end

seatGeoRaw = function(t, i)
    local G = cfgOf(t)
    local center = vector3(t.x, t.y, t.z)
    -- cadeiras cadastradas pela staff ou achadas sozinhas em volta da mesa (as cadeiras de verdade do lugar)
    local sp = type(t.seatpos) == 'table' and t.seatpos[i]
    if not sp and Spawned[t.id] and Spawned[t.id].auto then sp = Spawned[t.id].auto[i] end
    if sp then
        local chair = vector3(sp.x, sp.y, sp.z)
        local floorZ = sp.z
        local mid, dir
        local e = chairAt(t.id .. ':' .. i, chair)
        if e then mid, dir = chairSeat(e, center) end
        if not mid then
            local d = vector3(center.x - chair.x, center.y - chair.y, 0.0)
            local r = #d
            mid, dir = chair, r > 0.01 and d / r or vdir(t.h or 0.0)
        end
        local h = (math.deg(math.atan(-dir.x, dir.y)) + 360.0) % 360.0
        local pos = vector3(mid.x, mid.y, floorZ) + dir * (Config.SeatForward or 0.0) + vector3(0.0, 0.0, (Config.SeatHeight or 0.52) + (Config.SeatZ or 0.0))
        local toC = vector3(center.x - pos.x, center.y - pos.y, 0.0)
        return { pos = pos, chair = chair, chairEnt = e, h = h, dir = dir, right = vright(h), r = #toC, real = true }
    end
    local n = t.seats
    local ang
    if t.game == 'blackjack' then
        local arc = G.arc or 140
        ang = (n == 1) and 0 or (-arc / 2 + (i - 1) * arc / (n - 1))
    else
        ang = (i - 1) * 360 / n
    end
    local h = (t.h or 0.0) + ang
    local dir = vdir(h)                                   -- do lugar para o centro da mesa
    local center = vector3(t.x, t.y, t.z)
    local pos = center - dir * (G.radius or 1.0)
    return { pos = pos, chair = pos - dir * (G.chairBack or 0.45) * 0.15, h = h, dir = dir, right = vright(h), r = G.radius or 1.0 }
end

-- ------------------------------------------------------------------ objetos
local function loadModel(m)
    local h = type(m) == 'number' and m or joaat(m)
    if not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 4000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(20) end
    return HasModelLoaded(h) and h or nil
end
local function loadDict(d)
    if not d or not DoesAnimDictExist(d) then return false end
    RequestAnimDict(d)
    local t = GetGameTimer() + 3000
    while not HasAnimDictLoaded(d) and GetGameTimer() < t do Wait(10) end
    return HasAnimDictLoaded(d)
end
-- toca a animação de sentar com o QUADRIL no ponto do assento (g.pos) e virado para g.h.
-- As animações dos minijogos são feitas para a mesa do jogo e já trazem um deslocamento próprio;
-- aqui esse deslocamento é descontado, então serve para qualquer cadeira.
local OffCache = {}
local function animOrigin(dict, clip, pos, h)
    local k = dict .. '/' .. clip
    local c = OffCache[k]
    if not c then
        local r = Citizen.InvokeNative(0x4B805E6046EE9E47, dict, clip, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2, Citizen.ResultAsVector()) -- GET_ANIM_INITIAL_OFFSET_ROTATION
        c = { rz = (r and r.z) or 0.0 }
        OffCache[k] = c
    end
    local h0 = (h - c.rz) % 360.0
    local off = Citizen.InvokeNative(0xBE22B26DD764C040, dict, clip, 0.0, 0.0, 0.0, 0.0, 0.0, h0, 0.0, 2, Citizen.ResultAsVector()) -- GET_ANIM_INITIAL_OFFSET_POSITION
    if not off or (off.x ~= off.x) or #off > 3.0 then off = vector3(0.0, 0.0, 0.0) end
    return pos - off, h0
end
local function animAt(ped, dict, clip, g, bin, bout, dur, flag)
    local o, h0 = g.pos, g.h
    if Config.AnimCompensate ~= false then o, h0 = animOrigin(dict, clip, g.pos, g.h) end
    TaskPlayAnimAdvanced(ped, dict, clip, o.x, o.y, o.z, 0.0, 0.0, h0, bin, bout, dur, flag, 0.0, 2, 0)
    return o, h0
end
local function obj(m, x, y, z, h, rx, ry)
    local hash = loadModel(m)
    if not hash then return nil end
    local e = CreateObjectNoOffset(hash, x, y, z, false, false, false, false)
    SetEntityHeading(e, h or 0.0)
    if rx or ry then SetEntityRotation(e, rx or 0.0, ry or 0.0, h or 0.0, 2, true) end
    FreezeEntityPosition(e, true)
    SetModelAsNoLongerNeeded(hash)
    return e
end
local function del(e) if e and DoesEntityExist(e) then DeleteObject(e) end end
local function delPed(e) if e and DoesEntityExist(e) then DeletePed(e) end end

-- ------------------------------------------------------------------ sons nativos dos minijogos
local SFX = {
    turn  = { 'player_turn_countdown_start', 'RDRO_Poker_Sounds' },
    tick  = { 'round_start_countdown_tick', 'RDRO_Poker_Sounds' },
    bet   = { 'menu_select_bet', 'RDRO_Poker_Sounds' },
    fold  = { 'menu_select_fold', 'RDRO_Poker_Sounds' },
    click = { 'menu_select_default', 'RDRO_Poker_Sounds' },
    win   = { 'showdown_win', 'RDRO_Poker_Sounds' },
    lose  = { 'showdown_lose', 'RDRO_Poker_Sounds' },
    chips = { 'BET_AMOUNT', 'HUD_POKER' },
    money = { 'MONEY', 'HUD_DOMINOS_SOUNDSET' },
    yes   = { 'YES', 'HUD_DOMINOS_SOUNDSET' },
    no    = { 'NO', 'HUD_DOMINOS_SOUNDSET' },
}
local function sfx(k)
    if not Config.Native.Sounds then return end
    local s = SFX[k]
    if not s then return end
    Citizen.InvokeNative(0x0F2A2175734926D8, s[1], s[2])             -- carrega o som
    Citizen.InvokeNative(0x67C540AA08E4A6F5, s[1], s[2], true, 0)    -- toca (frontend)
end
CreateThread(function()   -- bancos de som dos minijogos
    if not Config.Native.Sounds then return end
    for _, b in ipairs({ 'RDRO_Poker', 'HUD_POKER', 'HUD_DOMINOS' }) do Citizen.InvokeNative(0x2F844A8B08D76685, b, false) end
end)

-- ------------------------------------------------------------------ HUD nativo de minijogo
local HudOn = false
local function hud(on)
    local ctx = Config.Native.HudContext
    if not ctx or on == HudOn then return end
    HudOn = on
    if on then
        if EnableHudContext then EnableHudContext(joaat(ctx)) else Citizen.InvokeNative(0x4CC5F2FC1332577F, joaat(ctx)) end
    else
        if DisableHudContext then DisableHudContext(joaat(ctx)) else Citizen.InvokeNative(0x8BC7C1F929D07BF3, joaat(ctx)) end
    end
end

-- ------------------------------------------------------------------ mesa, cadeiras, baralho, crupiê
local function dealerSpawn(t, s)
    if not Config.Dealer.Enabled or t.game ~= 'blackjack' then return end
    local hash
    for _, m in ipairs(Config.Dealer.models) do hash = loadModel(m) if hash then break end end
    if not hash then return end
    local dd, dh = dealerDir(t)
    local c, face = vector3(t.x, t.y, t.z) + dd * (Config.Dealer.dist or 0.78), dh + 180.0
    if t.dealerpos then                                                -- crupiê sentado na cadeira dele, virado para a mesa
        local o = type(t.seatoff) == 'table' and t.seatoff or {}
        if tonumber(o.v) ~= 2 then o = {} end
        local dp = vector3(t.dealerpos.x, t.dealerpos.y, t.dealerpos.z)
        local e = chairAt(t.id .. ':dealer', dp)
        local mid = dp
        if e then local m, fdir = chairSeat(e, vector3(t.x, t.y, t.z)) mid = m face = (math.deg(math.atan(-fdir.x, fdir.y)) + 360.0) % 360.0 dd = -fdir end
        c = vector3(mid.x, mid.y, dp.z) - dd * ((Config.SeatForward or 0.0) + (tonumber(o.f) or 0.0))
            + vector3(0.0, 0.0, (Config.SeatHeight or 0.52) + (Config.SeatZ or 0.0) + (tonumber(o.z) or 0.0))
        s.dealerSeated = true
    end
    local ped = CreatePed(hash, c.x, c.y, c.z, face, false, false, false, false)
    SetModelAsNoLongerNeeded(hash)
    if not ped or ped == 0 then return end
    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)            -- roupa aleatória do modelo
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    FreezeEntityPosition(ped, true)
    SetEntityCanBeDamaged(ped, false)
    s.dealer, s.dealerPos, s.dealerH = ped, c, face
end
local function despawn(id)
    local s = Spawned[id]
    if not s then return end
    del(s.table)
    for _, e in pairs(s.chairs) do del(e) end
    for _, e in pairs(s.deco) do del(e) end
    delPed(s.dealer)
    for _, e in pairs(s.botPeds or {}) do delPed(e) end
    Spawned[id] = nil
end
local Live = {}            -- [tid] = { [chave] = { e, m, p, r } }  objetos do jogo em cima da mesa
local Hand = {}            -- [tid] = { [lugar] = { e1, e2, clip } }  cartas na mão (pôquer)
local function clearLive(tid)
    for _, o in pairs(Live[tid] or {}) do del(o.e) end
    Live[tid] = nil
    for _, h in pairs(Hand[tid] or {}) do del(h[1]) del(h[2]) end
    Hand[tid] = nil
end
local function spawn(t)
    local G = cfgOf(t)
    local s = { chairs = {}, deco = {} }
    Spawned[t.id] = s
    if t.model and t.model ~= '' then s.table = obj(t.model, t.x, t.y, t.z, t.h) end
    -- sem cadeiras marcadas: usa as cadeiras de verdade em volta da mesa (achadas sozinhas)
    if not (type(t.seatpos) == 'table' and #t.seatpos > 0) and Config.AutoChairs ~= false and GardenJogosFindChairs then
        local ctr = vector3(t.x, t.y, t.z)
        local list = GardenJogosFindChairs(ctr, s.table)
        local dh = t.game == 'blackjack' and select(2, dealerDir(t)) or nil
        local keep = {}
        for _, c in ipairs(list) do
            local ang = (math.deg(math.atan(-(c.x - ctr.x), c.y - ctr.y)) + 360.0) % 360.0
            -- vinte-e-um: a cadeira do lado do crupiê não é de jogador
            if not dh or math.abs(((ang - dh) + 540.0) % 360.0 - 180.0) > 45.0 then
                c.ang = ((ang - (t.h or 0.0)) + 360.0) % 360.0
                keep[#keep + 1] = c
            end
        end
        table.sort(keep, function(a, b) return a.ang < b.ang end)
        if #keep > 0 then
            s.auto = {}
            for i = 1, math.min(#keep, t.seats) do s.auto[i] = { x = keep[i].x, y = keep[i].y, z = keep[i].z } end
        end
    end
    if Config.SpawnChairs and t.chairs ~= false and G.chair and not s.auto and not (type(t.seatpos) == 'table' and #t.seatpos > 0) then
        for i = 1, t.seats do
            local g = seatGeo(t, i)
            s.chairs[i] = obj(G.chair, g.chair.x, g.chair.y, t.z, g.h + 180.0)
        end
    end
    if P.Enabled then
        local z = topZ(t)
        local c = vector3(t.x, t.y, z) + vdir(t.h) * 0.30 + vright(t.h) * 0.30
        if t.game == 'poker' or t.game == 'blackjack' then
            if t.game == 'blackjack' then local dd, dh = dealerDir(t) c = vector3(t.x, t.y, z) + dd * 0.38 + vright(dh) * 0.30 end
            s.deco.deck = obj(P.deck, c.x, c.y, c.z, t.h)
        elseif t.game == 'domino' then
            s.deco.box = obj('p_dominocase01x', c.x, c.y, c.z, t.h)
        end
    end
    dealerSpawn(t, s)
end

-- ------------------------------------------------------------------ cartas, fichas, pedras e dados na mesa
local CardModelCache = {}
local function cardModel(card)
    if type(card) ~= 'string' or #card < 2 then card = 'As' end
    if CardModelCache[card] ~= nil then return CardModelCache[card] end
    local r, s = card:sub(1, 1), card:sub(2, 2)
    local rn = ({ T = '10', J = 'j', Q = 'q', K = 'k', A = 'a' })[r] or r
    local style = P.cardStyle or ''
    local tries = { ('p_crd_%s_%s01x%s'):format(rn, s, style), ('p_crd_%s_%s01x'):format(rn, s), ('p_crd_%s_%s01x%s'):format(rn:upper(), s, style) }
    for _, m in ipairs(tries) do if IsModelInCdimage(joaat(m)) then CardModelCache[card] = m return m end end
    CardModelCache[card] = false
    return false
end
local function isCard(c) return type(c) == 'string' and c ~= 'back' and #c == 2 end
local function chipModel(v)
    local idx = #P.chips
    for i, lim in ipairs(P.chipSteps or {}) do if (v or 0) <= lim then idx = i break end end
    return P.chips[math.min(idx, #P.chips)]
end
local function arr(x)
    if type(x) ~= 'table' then return {} end
    if x[1] ~= nil or next(x) == nil then return x end
    local out, keys = {}, {}
    for k in pairs(x) do keys[#keys + 1] = tonumber(k) or k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    for _, k in ipairs(keys) do out[#out + 1] = x[k] or x[tostring(k)] end
    return out
end

-- quem está em cada lugar (para achar o boneco e pôr as cartas na mão)
local function seatPed(v, i)
    local p = v and v.players and v.players[i]
    if not p then return nil end
    if p.me then return PlayerPedId() end
    if p.bot then local sp = Spawned[v.tid] return sp and sp.botPeds and sp.botPeds[i] or nil end
    if p.sid then
        local pl = GetPlayerFromServerId(p.sid)
        if pl and pl ~= -1 then local ped = GetPlayerPed(pl) if ped and ped ~= 0 then return ped end end
    end
    return nil
end

-- lista do que precisa estar em cima da mesa agora
local function wanted(t, v)
    local out = {}
    local function add(key, m, p, r, from) if m then out[#out + 1] = { key = key, m = m, p = p, r = r, from = from } end end
    local c = vector3(t.x, t.y, topZ(t) + 0.002)
    local h0 = t.h or 0.0
    local R0, D0 = vright(h0), vdir(h0)
    local deck = c + D0 * 0.30 + R0 * 0.30
    local SD = arr(v.seatsData)
    local up = function(h) return { P.cardUp[1], P.cardUp[2], h } end
    local down = function(h) return { P.cardDown[1], P.cardDown[2], h } end

    if t.game == 'poker' then
        for k, card in ipairs(arr(v.board)) do
            add('board' .. k .. card, cardModel(card), c + R0 * ((k - 3) * 0.085), up(h0), deck)
        end
        if (v.pot or 0) > 0 then add('pot', chipModel(v.pot), c + D0 * 0.20 - R0 * 0.22, { 0.0, 0.0, h0 }) end
        for i = 1, t.seats do
            local sd = SD[i]
            if sd then
                local g = seatGeo(t, i)
                local spot = c - g.dir * P.seatSpot
                local cards = sd.cards
                local held = Hand[t.id] and Hand[t.id][i]
                if type(cards) == 'table' and #cards > 0 and not sd.folded then
                    for k, card in ipairs(cards) do add('h' .. i .. '_' .. k .. card, cardModel(card), spot + g.right * ((k - 1.5) * 0.07), up(g.h), deck) end
                elseif cards and cards ~= 0 and not sd.folded and not held then
                    for k = 1, 2 do add('h' .. i .. '_' .. k, cardModel('As'), spot + g.right * ((k - 1.5) * 0.045), down(g.h), deck) end
                end
                if (sd.bet or 0) > 0 then add('b' .. i, chipModel(sd.bet), c - g.dir * P.betSpot + g.right * 0.10, { 0.0, 0.0, g.h }) end
                if (sd.stack or 0) > 0 then add('s' .. i, chipModel(sd.stack), c - g.dir * (P.seatSpot + 0.14) + g.right * 0.18, { 0.0, 0.0, g.h }) end
            end
        end

    elseif t.game == 'blackjack' then
        local DD, DH = dealerDir(t)
        local DR = vright(DH)
        local dpos = c + DD * 0.36
        local d = arr(v.dealer)
        for k, card in ipairs(d) do
            local p = dpos + DR * ((k - (#d + 1) / 2) * 0.075)
            if isCard(card) then add('d' .. k .. card, cardModel(card), p, up(DH + 180.0), deck)
            else add('d' .. k .. 'back', cardModel('As'), p, down(DH + 180.0), deck) end
        end
        for i = 1, t.seats do
            local sd = SD[i]
            if sd then
                local g = seatGeo(t, i)
                local spot = c - g.dir * (P.seatSpot - 0.05)
                local cards = arr(sd.cards)
                for k, card in ipairs(cards) do
                    add('c' .. i .. '_' .. k .. tostring(card), cardModel(card), spot + g.right * ((k - (#cards + 1) / 2) * 0.05) + g.dir * (k * 0.012), up(g.h), deck)
                end
                if (sd.bet or 0) > 0 then add('b' .. i, chipModel(sd.bet), c - g.dir * (P.betSpot + 0.08), { 0.0, 0.0, g.h }) end
            end
        end

    elseif t.game == 'domino' then
        -- a fila anda de um lado para o outro e dobra nas pontas (cobra), deitada no meio da mesa
        local line = arr(v.line)
        local LEN, WID, ROW, GAP = 0.052, 0.028, 0.82, 0.075
        local x, row, dir = 0.0, 0, 1
        local pos = {}
        for k, tl in ipairs(line) do
            local w = tl.d and WID or LEN
            if (dir > 0 and x + w > ROW) or (dir < 0 and x - w < 0) then row = row + 1 dir = -dir end
            local left = dir > 0 and x or x - w
            pos[k] = { cx = left + w / 2, row = row, d = tl.d, a = tl.a, b = tl.b, rev = dir < 0 }
            x = x + w * dir
        end
        local rows = row + 1
        local minx, maxx = 99, -99
        for _, p in ipairs(pos) do minx = math.min(minx, p.cx) maxx = math.max(maxx, p.cx) end
        local mid = (minx + maxx) / 2
        for k, p in ipairs(pos) do
            local a, b = math.min(p.a, p.b), math.max(p.a, p.b)
            local world = c + R0 * (p.cx - mid) - D0 * ((p.row - (rows - 1) / 2) * GAP)
            local yaw = h0 + (p.d and 0.0 or 90.0) + ((p.a > p.b) ~= p.rev and 180.0 or 0.0)
            add('l' .. k .. '_' .. a .. b, ('%s_%d_%d'):format(P.dominoStyle, a, b), world, { P.tileFlat, 0.0, yaw }, deck)
        end
        local pile = math.min(v.pile or 0, 14)
        for k = 1, pile do
            local col, rw = (k - 1) % 7, math.floor((k - 1) / 7)
            add('p' .. k, ('%s_0_0'):format(P.dominoStyle), c + R0 * (0.36 + rw * 0.035) + D0 * ((col - 3) * 0.032), { P.tileFlat + 180.0, 0.0, h0 + 90.0 })
        end
        local mine = v.me and arr(v.me.tiles) or nil
        for i = 1, t.seats do
            local sd = SD[i]
            if sd and sd.inGame and (sd.tiles or 0) > 0 then
                local g = seatGeo(t, i)
                local spot = c - g.dir * P.seatSpot
                local n = sd.tiles
                local isMe = v.players and v.players[i] and v.players[i].me
                for k = 1, n do
                    local m = ('%s_0_0'):format(P.dominoStyle)
                    if isMe and mine and mine[k] then
                        local tl = mine[k]
                        local a, b = math.min(tl[1], tl[2]), math.max(tl[1], tl[2])
                        m = ('%s_%d_%d'):format(P.dominoStyle, a, b)
                    end
                    add('t' .. i .. '_' .. k .. (isMe and m or ''), m, spot + g.right * ((k - (n + 1) / 2) * 0.032), { P.tileStand, 0.0, g.h + 180.0 }, c + R0 * 0.36)
                end
            end
        end

    elseif t.game == 'dice' then
        local rv = v.phase == 'reveal' and v.reveal or nil
        local hands = rv and arr(rv.hands) or {}
        for i = 1, t.seats do
            local sd = SD[i]
            if sd and sd.inGame and (sd.count or 0) > 0 then
                local g = seatGeo(t, i)
                local spot = c - g.dir * P.seatSpot
                local hd = arr(hands[i])
                if rv and #hd > 0 then
                    add('cup' .. i .. 'o', P.cup, spot + g.right * 0.16, { 0.0, 0.0, g.h })
                    for k, d in ipairs(hd) do
                        local fr = P.diceFace[d] or { 0.0, 0.0 }
                        add('dd' .. i .. '_' .. k .. '_' .. d, P.dice, spot + g.right * ((k - (#hd + 1) / 2) * 0.024), { fr[1], fr[2], g.h })
                    end
                else
                    add('cup' .. i, P.cup, spot, { P.cupCover, 0.0, g.h })
                end
            end
        end
        if v.bid and v.bid.f then
            local fr = P.diceFace[v.bid.f] or { 0.0, 0.0 }
            add('bid' .. v.bid.f, P.dice, c, { fr[1], fr[2], h0 })
        end
    end
    return out
end

-- coloca/mexe/tira os objetos para bater com a lista (só o que mudou: o resto fica parado, sem piscar)
local Moving = {}
local function syncLive(t, v)
    if not P.Enabled or not Spawned[t.id] then return end
    local list = wanted(t, v)
    local cur = Live[t.id] or {}
    Live[t.id] = cur
    local seen = {}
    for _, w in ipairs(list) do
        seen[w.key] = true
        local o = cur[w.key]
        if o and o.m == w.m and DoesEntityExist(o.e) then
            if #(o.p - w.p) > 0.004 then
                Moving[o.e] = { from = GetEntityCoords(o.e), to = w.p, t0 = GetGameTimer(), d = P.slideMs }
                o.p = w.p
            end
            if o.r[1] ~= w.r[1] or o.r[2] ~= w.r[2] or o.r[3] ~= w.r[3] then SetEntityRotation(o.e, w.r[1], w.r[2], w.r[3], 2, true) o.r = w.r end
        else
            if o then del(o.e) end
            local start = w.from or w.p
            local e = obj(w.m, start.x, start.y, start.z, w.r[3], w.r[1], w.r[2])
            if e then
                SetEntityCollision(e, false, false)
                if w.from and #(w.from - w.p) > 0.01 then Moving[e] = { from = w.from, to = w.p, t0 = GetGameTimer(), d = P.slideMs } end
                cur[w.key] = { e = e, m = w.m, p = w.p, r = w.r }
            else
                cur[w.key] = nil
            end
        end
    end
    for k, o in pairs(cur) do if not seen[k] then Moving[o.e] = nil del(o.e) cur[k] = nil end end
end
CreateThread(function()   -- deslizar do baralho até o lugar, com um arquinho
    while true do
        if next(Moving) then
            local now = GetGameTimer()
            for e, m in pairs(Moving) do
                local k = math.min(1.0, (now - m.t0) / m.d)
                local ease = 1 - (1 - k) ^ 3
                local p = m.from + (m.to - m.from) * ease
                if DoesEntityExist(e) then SetEntityCoordsNoOffset(e, p.x, p.y, p.z + math.sin(k * math.pi) * 0.05, false, false, false) end
                if k >= 1.0 then Moving[e] = nil end
            end
            Wait(0)
        else
            Wait(120)
        end
    end
end)

-- ------------------------------------------------------------------ cartas na mão (pôquer) com as animações do próprio jogo
-- Cada animação do pôquer do RDR2 vem com o par das cartas: hold_cards_idle_a + hold_cards_idle_a_card1/_card2.
-- As cartas nascem no mesmo ponto do boneco e tocam a mesma animação no mesmo tempo, então ficam na mão.
local PK = Config.Anims.poker
local HandClips = { 'hold_cards_idle_a', 'hold_cards_idle_subtle_a', 'check_a', 'bet_stack_a', 'bet_stack_b', 'bet_all', 'fold', 'reveal', 'peek_idle', 'hold_cards_enter' }
local function handFor(t, v, i, g)
    local sd = arr(v.seatsData)[i]
    local hold = sd and sd.cards and sd.cards ~= 0 and type(sd.cards) ~= 'table' and not sd.folded
    if v.players and v.players[i] and v.players[i].me then
        hold = sd and not sd.folded and v.me and #arr(v.me.hand) == 2
    end
    return hold
end
-- jogadores NPC: boneco local sentado no lugar, com as animações do jogo
local BotLook = {}
local function botIdle(t, i, ped, v)
    local A = Config.Anims[t.game]
    if not A or not DoesEntityExist(ped) then return end
    local g = seatGeo(t, i)
    local clip = A.idle
    if t.game == 'poker' and v then
        local sd = arr(v.seatsData)[i]
        if not (sd and sd.cards and sd.cards ~= 0 and not sd.folded) then clip = 'no_cards_idle_a' end
    end
    CreateThread(function()
        if not loadDict(A.dict) then return end
        animAt(ped, A.dict, clip, g, 2.0, -2.0, -1, 1)
    end)
end
local function syncBots(t, v)
    local sp = Spawned[t.id]
    if not sp then return end
    sp.botPeds = sp.botPeds or {}
    for i = 1, t.seats do
        local p = v.players and v.players[i]
        local want = p and p.bot
        local cur = sp.botPeds[i]
        if want and (not cur or not DoesEntityExist(cur) or BotLook[t.id .. ':' .. i] ~= p.look) then
            if cur then delPed(cur) end
            local list = Config.Bots.Models
            local hash
            local k = ((p.look or 1) % #list) + 1
            for n = 0, #list - 1 do hash = loadModel(list[((k + n - 1) % #list) + 1]) if hash then break end end
            if hash then
                local g = seatGeo(t, i)
                local ped = CreatePed(hash, g.pos.x, g.pos.y, g.pos.z, g.h, false, false, false, false)
                SetModelAsNoLongerNeeded(hash)
                if ped and ped ~= 0 then
                    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
                    SetEntityInvincible(ped, true)
                    SetBlockingOfNonTemporaryEvents(ped, true)
                    SetEntityCanBeDamaged(ped, false)
                    local g2 = seatGeo(t, i)
                    ClearPedTasksImmediately(ped)
                    SetEntityCoordsNoOffset(ped, g2.pos.x, g2.pos.y, g2.pos.z, false, false, false)
                    SetEntityHeading(ped, g2.h)
                    FreezeEntityPosition(ped, true)
                    sp.botPeds[i] = ped
                    BotLook[t.id .. ':' .. i] = p.look
                    botIdle(t, i, ped, v)
                end
            end
        elseif not want and cur then
            delPed(cur) sp.botPeds[i] = nil
        elseif want and cur and t.game == 'poker' then
            botIdle(t, i, cur, v)
        end
    end
end

local function syncHands(t, v)
    if not Config.Native.HandCards or t.game ~= 'poker' then return end
    Hand[t.id] = Hand[t.id] or {}
    local H = Hand[t.id]
    for i = 1, t.seats do
        local g = seatGeo(t, i)
        local want = handFor(t, v, i, g) and seatPed(v, i)
        if want and not H[i] then
            local mine = v.players[i].me and v.me and arr(v.me.hand) or nil
            local m1 = cardModel(mine and mine[1] or 'As')
            local m2 = cardModel(mine and mine[2] or 'Kd')
            local o, oh = g.pos, g.h
            if Config.AnimCompensate ~= false then o, oh = animOrigin(PK.dict, PK.idle, g.pos, g.h) end
            local e1 = m1 and obj(m1, o.x, o.y, o.z, oh)
            local e2 = m2 and obj(m2, o.x, o.y, o.z, oh)
            if e1 and e2 then
                SetEntityCollision(e1, false, false) SetEntityCollision(e2, false, false)
                FreezeEntityPosition(e1, false) FreezeEntityPosition(e2, false)
                H[i] = { e1, e2, nil, 0 }
            else del(e1) del(e2) end
        elseif not want and H[i] then
            del(H[i][1]) del(H[i][2]) H[i] = nil
        end
    end
end
CreateThread(function()   -- mantém as cartas no mesmo pedaço da animação do boneco (inclusive dos outros jogadores)
    while true do
        local busy = false
        for tid, H in pairs(Hand) do
            local t = Tables[tid]
            local v = (View and View.tid == tid) and View or PubView[tid]
            if t and v and next(H) then
                busy = true
                if loadDict(PK.dict) then
                    for i, h in pairs(H) do
                        local ped = seatPed(v, i)
                        if ped then
                            local clip
                            for _, c in ipairs(HandClips) do if IsEntityPlayingAnim(ped, PK.dict, c, 3) then clip = c break end end
                            clip = clip or PK.idle
                            local time = GetEntityAnimCurrentTime(ped, PK.dict, clip) or 0.0
                            for k = 1, 2 do
                                local e, part = h[k], clip .. '_card' .. k
                                if DoesEntityExist(e) then
                                    if h[3] ~= clip or not IsEntityPlayingAnim(e, PK.dict, part, 3) then
                                        PlayEntityAnim(e, part, PK.dict, 1000.0, clip == PK.idle, true, false, time, 0)
                                    else
                                        local pt = GetEntityAnimCurrentTime(e, PK.dict, part) or 0.0
                                        if math.abs(pt - time) > 0.04 then SetEntityAnimCurrentTime(e, PK.dict, part, time) end
                                    end
                                end
                            end
                            if h[3] ~= clip then h[3] = clip h[4] = GetGameTimer() end
                            -- não funcionou (a carta não toca a animação): volta para as cartas deitadas na mesa
                            if GetGameTimer() - h[4] > 1500 and not IsEntityPlayingAnim(h[1], PK.dict, clip .. '_card1', 3) then
                                del(h[1]) del(h[2]) H[i] = nil
                                Config.Native.HandCards = false
                                syncLive(t, v)
                            end
                        end
                    end
                end
            end
        end
        Wait(busy and 200 or 800)
    end
end)

-- uma visão nova chegou: atualiza os objetos da mesa (uma de cada vez por mesa)
local Pending, Working = {}, {}
local function queueLive(tid, v) Pending[tid] = v end
CreateThread(function()
    while true do
        for tid, v in pairs(Pending) do
            Pending[tid] = nil
            local t = Tables[tid]
            if t and Spawned[tid] and not Working[tid] then
                Working[tid] = true
                syncBots(t, v)
                syncHands(t, v)
                syncLive(t, v)
                Working[tid] = nil
            end
        end
        Wait(40)
    end
end)

-- ------------------------------------------------------------------ sincronização das mesas
local refreshSeats
RegisterNetEvent('gardenj:tables', function(list)
    local offChanged = {}
    local seen = {}
    for _, t in ipairs(list or {}) do
        seen[t.id] = true
        local old = Tables[t.id]
        if old and (old.x ~= t.x or old.y ~= t.y or old.model ~= t.model or old.seats ~= t.seats or old.h ~= t.h or old.chairs ~= t.chairs or old.top ~= t.top or json.encode(old.seatpos or {}) ~= json.encode(t.seatpos or {}) or json.encode(old.dealerpos or {}) ~= json.encode(t.dealerpos or {})) then despawn(t.id) clearLive(t.id) end
        if old and json.encode(old.seatoff or {}) ~= json.encode(t.seatoff or {}) then offChanged[t.id] = true end
        Tables[t.id] = t
    end
    for id in pairs(Tables) do if not seen[id] then despawn(id) clearLive(id) Tables[id] = nil end end
    for id in pairs(offChanged) do if Spawned[id] then refreshSeats(id) end end
    if adminOpen then ui({ action = 'adminTables' }) end
end)
CreateThread(function() Wait(2500) TriggerServerEvent('gardenj:hello') end)
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() TriggerServerEvent('gardenj:hello') end)

CreateThread(function()   -- mesa e objetos só para quem está perto
    while true do
        local pos = GetEntityCoords(PlayerPedId())
        for id, t in pairs(Tables) do
            local d = #(pos - vector3(t.x, t.y, t.z))
            if d < Config.StreamDist and not Spawned[id] then
                spawn(t)
                local v = (View and View.tid == id) and View or PubView[id]
                if v then queueLive(id, v) end
            elseif d > Config.StreamDist + 10.0 and Spawned[id] then despawn(id) clearLive(id) PubView[id] = nil end
        end
        Wait(1500)
    end
end)
RegisterNetEvent('gardenj:pub', function(v)     -- passando perto: só o que é público, para ver o jogo na mesa
    if not v or not v.tid then return end
    if View and View.tid == v.tid then return end
    PubView[v.tid] = v
    queueLive(v.tid, v)
end)

-- ------------------------------------------------------------------ ALT perto da mesa
local function setPrompt(t)
    if not t then TriggerEvent('garden-ui:prompts', PID, nil) return end
    local G = cfgOf(t)
    local items = {}
    if t.enabled then
        items[#items + 1] = { key = 'ALT', label = T('sit'), act = 'sit' }
        items[#items + 1] = { key = 'ALT', label = Watching == t.id and (Lang == 'en' and 'Stop watching' or 'Parar de assistir') or T('watch'), act = 'watch' }
    end
    items[#items + 1] = { key = 'ALT', label = T('rules'), act = 'rules' }
    if t.temp then items[#items + 1] = { key = 'ALT', label = T('pickup'), act = 'pickup' } end
    local title = L(G.label) .. ((t.label and t.label ~= '') and (' · ' .. t.label) or '')
    TriggerEvent('garden-ui:prompts', PID, { title = title, items = items, alt = true })
end
local function scan()
    local pos = GetEntityCoords(PlayerPedId())
    local best, bd = nil, Config.Distance
    for _, t in pairs(Tables) do
        local d = #(pos - vector3(t.x, t.y, t.z))
        if d <= bd then best, bd = t, d end
    end
    return best
end
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if not Seated and not uiOpen and next(Tables) and not IsPedInAnyVehicle(ped, false) and not IsPedOnMount(ped) and not IsEntityDead(ped) then
            local t = scan()
            if (t and t.id) ~= (target and target.id) then target = t setPrompt(t) end
        elseif target then target = nil setPrompt(nil) end
        if Watching then
            local t = Tables[Watching]
            if not t or #(GetEntityCoords(ped) - vector3(t.x, t.y, t.z)) > 9.0 then
                Watching = nil TriggerServerEvent('gardenj:unwatch') ui({ action = 'close' }) View = nil
            end
        end
        Wait(Config.Scan)
    end
end)

-- ------------------------------------------------------------------ animações nativas do boneco
local Acting = false
local function idle()
    if not Seated then return end
    local A = Config.Anims[Seated.game]
    local ped = PlayerPedId()
    if A and loadDict(A.dict) then
        local g = Seated.geo
        local clip = A.idle
        if Seated.game == 'poker' and View and not (View.me and #arr(View.me.hand) == 2) then clip = A.idleNoCards or 'no_cards_idle_a' end
        animAt(ped, A.dict, clip, g, 2.0, -2.0, -1, 1)
    end
end
local function playAct(key)
    if not Seated then return end
    local A = Config.Anims[Seated.game]
    if not A then return end
    local dict, name = A.dict, A[key]
    if type(name) == 'table' then
        if name.dict then dict, name = name.dict, name.name else name = name[math.random(1, #name)] end
    end
    if not name or not loadDict(dict) then return end
    local ped = PlayerPedId()
    local g = Seated.geo
    Acting = true
    animAt(ped, dict, name, g, 3.0, -3.0, -1, 0)
    CreateThread(function()
        Wait(250)
        local t = GetGameTimer() + 6000
        while Seated and IsEntityPlayingAnim(ped, dict, name, 3) and GetGameTimer() < t do Wait(100) end
        Acting = false
        if Seated then idle() end
    end)
end
RegisterNetEvent('gardenj:anim', function(key) playAct(key) end)
-- alguém da mesa jogou: se for NPC, o boneco dele faz a animação (as cartas na mão seguem sozinhas, laço acima)
RegisterNetEvent('gardenj:animSeat', function(tid, seat, key)
    local sp, t = Spawned[tid], Tables[tid]
    local ped = sp and sp.botPeds and sp.botPeds[seat]
    if not ped or not t or not DoesEntityExist(ped) then return end
    local A = Config.Anims[t.game]
    if not A then return end
    local dict, name = A.dict, A[key]
    if type(name) == 'table' then if name.dict then dict, name = name.dict, name.name else name = name[math.random(1, #name)] end end
    if not name then return end
    CreateThread(function()
        if not loadDict(dict) then return end
        local g = seatGeo(t, seat)
        animAt(ped, dict, name, g, 3.0, -3.0, -1, 0)
        Wait(300)
        local lim = GetGameTimer() + 6000
        while DoesEntityExist(ped) and IsEntityPlayingAnim(ped, dict, name, 3) and GetGameTimer() < lim do Wait(100) end
        local v = (View and View.tid == tid) and View or PubView[tid]
        botIdle(t, seat, ped, v)
    end)
end)

-- crupiê do vinte-e-um: animações do crupiê do jogo
local DL = {
    idle    = { 'mini_games@blackjack_mg@dealer@self@main', 'idle_a', true },
    shuffle = { 'mini_games@blackjack_mg@dealer@actions@shuffle', 'standard_shuffle' },
    deal    = { 'mini_games@blackjack_mg@dealer@actions@deal', 'deal_1' },
    hit     = { 'mini_games@blackjack_mg@dealer@self@hit', '03' },
    reveal  = { 'mini_games@blackjack_mg@dealer@self@hit', 'reveal' },
    pay     = { 'mini_games@blackjack_mg@dealer@actions@pay_bets', 'win_1' },
    collect = { 'mini_games@blackjack_mg@dealer@actions@retrieve_cards', 'retrieve_1' },
}
local DLS = {
    idle    = { 'mini_games@blackjack_mg@player@base', 'idle_a', true },
    shuffle = { 'mini_games@blackjack_mg@player@base', 'idle_b' },
    deal    = { 'mini_games@blackjack_mg@player@base', 'hit_rh_a' },
    hit     = { 'mini_games@blackjack_mg@player@base', 'hit_lh_a' },
    reveal  = { 'mini_games@blackjack_mg@player@base', 'peek' },
    pay     = { 'mini_games@blackjack_mg@player@base', 'take_a' },
    collect = { 'mini_games@blackjack_mg@player@base', 'take_b' },
}
local function dealerAnim(tid, key)
    local s = Spawned[tid]
    if not s or not s.dealer or not DoesEntityExist(s.dealer) then return end
    local set = s.dealerSeated and DLS or DL
    local a = set[key] or set.idle
    CreateThread(function()
        if not loadDict(a[1]) then return end
        local c, h = s.dealerPos, s.dealerH or ((Tables[tid] and Tables[tid].h or 0.0) + 180.0)
        if s.dealerSeated then animAt(s.dealer, a[1], a[2], { pos = c, h = h }, 2.0, -2.0, -1, a[3] and 1 or 0)
        else TaskPlayAnimAdvanced(s.dealer, a[1], a[2], c.x, c.y, c.z, 0.0, 0.0, h, 2.0, -2.0, -1, a[3] and 1 or 0, 0.0, 2, 0) end
        if not a[3] then
            Wait(300)
            local lim = GetGameTimer() + 5000
            while DoesEntityExist(s.dealer) and IsEntityPlayingAnim(s.dealer, a[1], a[2], 3) and GetGameTimer() < lim do Wait(100) end
            if DoesEntityExist(s.dealer) then dealerAnim(tid, 'idle') end
        end
    end)
end
CreateThread(function()   -- crupiê parado sem animação (acabou de nascer): idle
    while true do
        for tid, s in pairs(Spawned) do
            local id = s.dealerSeated and DLS.idle or DL.idle
            if s.dealer and DoesEntityExist(s.dealer) and not IsEntityPlayingAnim(s.dealer, id[1], id[2], 3) and not s.dealerBusy then
                dealerAnim(tid, 'idle')
            end
        end
        Wait(3000)
    end
end)

-- ------------------------------------------------------------------ câmera (gira segurando o botão direito do mouse)
local Cam, CamMode = nil, nil
local Orbit = { yaw = 0.0, pitch = 0.0, zoom = 1.0 }
local Looking = false
local function camOff()
    if Cam then RenderScriptCams(false, true, 600, true, true, 0) DestroyCam(Cam, false) Cam = nil end
end
local function camPlace(blend)
    if not Seated or not Cam then return end
    local t, g = Seated.t, Seated.geo
    local M = Config.Camera.Modes[CamMode] or Config.Camera.Modes.mesa
    local center = vector3(t.x, t.y, topZ(t) + (M.lift or 0.0))
    if M.toward then center = center - g.dir * M.toward end
    local yaw = g.h + Orbit.yaw
    local pitch = math.max(8.0, math.min(85.0, M.pitch + Orbit.pitch))
    local dist = M.dist * Orbit.zoom
    local fwd = vdir(yaw)
    local cp = math.cos(math.rad(pitch))
    local from = center - fwd * (dist * cp) + vector3(0.0, 0.0, dist * math.sin(math.rad(pitch)))
    if M.side then from = from + vright(yaw) * M.side end
    SetCamCoord(Cam, from.x, from.y, from.z)
    PointCamAtCoord(Cam, center.x, center.y, center.z)
    if blend then RenderScriptCams(true, true, 700, true, true, 0) end
end
local function camSet(mode)
    CamMode = mode
    Orbit.yaw, Orbit.pitch, Orbit.zoom = 0.0, 0.0, 1.0
    if not Seated or mode == 'livre' then camOff() return end
    local fresh = not Cam
    if not Cam then Cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true) end
    SetCamFov(Cam, Config.Camera.Fov or 50.0)
    SetCamActive(Cam, true)
    camPlace(true)
    if not fresh then RenderScriptCams(true, true, 500, true, true, 0) end
end
local function lookLoop()
    if Looking then return end
    Looking = true
    SetNuiFocus(false, false)
    CreateThread(function()
        while Looking do
            DisableControlAction(0, 0x07CE1E61, true)
            DisableControlAction(0, 0xF84FA74F, true)
            if Cam and CamMode ~= 'livre' then
                local dx = GetDisabledControlNormal(0, 0xA987235F)
                local dy = GetDisabledControlNormal(0, 0xD2047988)
                Orbit.yaw = (Orbit.yaw - dx * 6.0) % 360.0
                Orbit.pitch = math.max(-40.0, math.min(40.0, Orbit.pitch + dy * 4.0))
                camPlace(false)
            end
            if not IsDisabledControlPressed(0, 0xF84FA74F) then
                Looking = false
                if uiOpen then SetNuiFocus(true, true) end
                ui({ action = 'lookEnd' })
            end
            Wait(0)
        end
    end)
end

-- ------------------------------------------------------------------ tela presa na mesa
-- o painel do meio acompanha o centro da mesa na tela; as plaquinhas acompanham cada lugar
CreateThread(function()
    local last = ''
    while true do
        local tid = (Seated and Seated.tid) or Watching
        local t = tid and Tables[tid]
        if uiOpen and t then
            local camPos = GetFinalRenderedCamCoord()
            local function proj(p)
                local ok, x, y = GetScreenCoordFromWorldCoord(p.x, p.y, p.z)
                local s = math.max(0.5, math.min(1.3, (Config.UI.ScaleRef or 1.9) / math.max(0.3, #(camPos - p))))
                if not ok then return { -1, -1, 0, 0 } end
                return { math.floor(x * 10000) / 10000, math.floor(y * 10000) / 10000, math.floor(s * 100) / 100, 1 }
            end
            local c = proj(vector3(t.x, t.y, topZ(t) + (Config.UI.CenterLift or 0.1)))
            local tags = {}
            local G = cfgOf(t)
            local top = topZ(t)
            for i = 1, t.seats do
                local g = seatGeo(t, i)
                local p = vector3(t.x, t.y, top) - g.dir * ((g.r or G.radius or 1.0) * (Config.UI.TagEdge or 0.78))
                tags[i] = proj(p + vector3(0.0, 0.0, Config.UI.TagLift or 0.16))
            end
            local dealer
            if t.game == 'blackjack' then dealer = proj(vector3(t.x, t.y, top + 0.16) + dealerDir(t) * ((t.dealerpos and #(vector3(t.dealerpos.x - t.x, t.dealerpos.y - t.y, 0.0)) or 0.75) * (Config.UI.TagEdge or 0.78))) end
            local msg = json.encode({ c, tags, dealer })
            if msg ~= last then last = msg ui({ action = 'anchor', c = c, tags = tags, dealer = dealer }) end
            Wait(0)
        else
            Wait(300)
        end
    end
end)

-- ------------------------------------------------------------------ sentar / levantar
local function sitDown(t, seat)
    local ped = PlayerPedId()
    local g = seatGeo(t, seat)
    Seated = { tid = t.id, seat = seat, game = t.game, t = t, geo = g }
    setPrompt(nil) target = nil
    ClearPedTasksImmediately(ped)
    SetEntityCoordsNoOffset(ped, g.pos.x, g.pos.y, g.pos.z, false, false, false)
    SetEntityHeading(ped, g.h)
    FreezeEntityPosition(ped, true)
    LocalPlayer.state:set('gardenNoHotbar', true, false)
    hud(true)
    idle()
    camSet(Config.Camera.Default)
end
local function standUp()
    local ped = PlayerPedId()
    if Seated then
        local g = Seated.geo
        FreezeEntityPosition(ped, false)
        ClearPedTasks(ped)
        local out = g.pos - g.dir * 0.75
        SetEntityCoordsNoOffset(ped, out.x, out.y, out.z, false, false, false)
        SetEntityHeading(ped, g.h)
    end
    Seated = nil
    Looking = false
    LocalPlayer.state:set('gardenNoHotbar', false, false)
    hud(false)
    camOff()
end

local IsAdmin = false
local function openTable(seat)
    uiOpen = true
    SetNuiFocus(true, true)
    ui({ action = 'table', seat = seat, cam = CamMode, view = View, native = Config.Native.Sounds, admin = IsAdmin })
    CreateThread(function()
        IsAdmin = lib.callback.await('gardenj:isAdmin', false) == true
        ui({ action = 'admin_flag', admin = IsAdmin, off = Seated and Tables[Seated.tid] and Tables[Seated.tid].seatoff or {} })
    end)
end
local function closeUi()
    uiOpen = false
    SetNuiFocus(false, false)
    ui({ action = 'close' })
end

-- servidor mandou o estado da mesa
local lastTurnVer
RegisterNetEvent('gardenj:view', function(v)
    View = v
    PubView[v.tid] = nil
    ui({ action = 'view', view = v })
    if Tables[v.tid] then queueLive(v.tid, v) end
    if Seated and v.toAct == Seated.seat and lastTurnVer ~= v.ver then lastTurnVer = v.ver sfx('turn') end
end)
RegisterNetEvent('gardenj:fx', function(fx)
    ui({ action = 'fx', fx = fx })
    if not fx then return end
    local tid = (Seated and Seated.tid) or Watching
    local k = fx.k
    if k == 'chips' then sfx('chips')
    elseif k == 'win' then
        local mine = false
        for _, w in ipairs(arr(fx.winners)) do if Seated and w.seat == Seated.seat then mine = true end end
        sfx(mine and 'win' or (Seated and 'lose' or 'click'))
        if tid then dealerAnim(tid, 'pay') end
    elseif k == 'tile' or k == 'draw' then sfx('yes')
    elseif k == 'liar' then sfx('no')
    elseif k == 'shuffle' then if tid then dealerAnim(tid, 'shuffle') end
    elseif k == 'deal' or k == 'card' then if tid then dealerAnim(tid, 'deal') end
    elseif k == 'reveal' then if tid then dealerAnim(tid, 'reveal') end end
end)
RegisterNetEvent('gardenj:left', function() standUp() closeUi() View = nil end)

-- ------------------------------------------------------------------ escolhas do ALT
local function doSit(t)
    local info = lib.callback.await('gardenj:peek', false, t.id)
    if not info then return end
    uiOpen = true
    SetNuiFocus(true, true)
    ui({ action = 'join', info = info, game = t.game, tid = t.id, gcfg = cfgOf(t) and { turn = cfgOf(t).turn, blind = cfgOf(t).blind, label = L(cfgOf(t).label), sub = L(cfgOf(t).sub) } })
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= PID or not target then return end
    local t = target
    if act == 'sit' then CreateThread(function() doSit(t) end)
    elseif act == 'watch' then
        CreateThread(function()
            if Watching == t.id then Watching = nil TriggerServerEvent('gardenj:unwatch') closeUi() setPrompt(t) View = nil return end
            if lib.callback.await('gardenj:watch', false, t.id) then
                Watching = t.id
                uiOpen = true                                       -- assistindo: tela sem foco, o jogador anda e olha normal
                ui({ action = 'watch', tid = t.id })
                setPrompt(t)
            end
        end)
    elseif act == 'rules' then
        uiOpen = true SetNuiFocus(true, true)
        ui({ action = 'rules', game = t.game })
    elseif act == 'pickup' then
        CreateThread(function() lib.callback.await('gardenj:pickup', false, t.id) end)
    end
end)

-- ------------------------------------------------------------------ callbacks da tela
RegisterNUICallback('join', function(d, cb)
    local t = Tables[d.tid]
    if not t then cb({ ok = false }) return end
    local r = lib.callback.await('gardenj:join', false, d.tid, { buy = d.buy, stake = d.stake, seat = d.seat, bots = d.bots == true, botCount = tonumber(d.botCount) })
    if r and r.ok then
        sitDown(t, r.seat)
        cb({ ok = true })
        openTable(r.seat)
    else
        if r and r.msg then notify(r.msg, 'error') end
        cb({ ok = false, msg = r and r.msg })
    end
end)
RegisterNUICallback('act', function(d, cb)
    local r = lib.callback.await('gardenj:act', false, d.act, d.data or {})
    if r and not r.ok then
        if r.msg then notify(r.msg, 'error') end
        sfx('no')
    elseif d.act == 'fold' then sfx('fold')
    elseif d.act == 'raise' or d.act == 'call' or d.act == 'allin' or d.act == 'bet' then sfx('bet') end
    cb(r or { ok = false })
end)
RegisterNUICallback('leave', function(_, cb)
    lib.callback.await('gardenj:leave', false)
    standUp()
    closeUi()
    View = nil
    cb({ ok = true })
end)
RegisterNUICallback('close', function(_, cb)
    if Seated then cb({ ok = false }) return end      -- sentado: só sai pelo botão Levantar
    if adminOpen then adminOpen = false end
    if Watching then SetNuiFocus(false, false) cb({ ok = true }) return end
    closeUi()
    cb({ ok = true })
end)
-- reposiciona quem está sentado (você e os Moradores) depois de mudar o ajuste do assento
refreshSeats = function(tid)
    local t = Tables[tid]
    if not t then return end
    if Seated and Seated.tid == tid then
        local g = seatGeo(t, Seated.seat)
        Seated.geo, Seated.t = g, t
        local ped = PlayerPedId()
        FreezeEntityPosition(ped, false)
        SetEntityCoordsNoOffset(ped, g.pos.x, g.pos.y, g.pos.z, false, false, false)
        SetEntityHeading(ped, g.h)
        FreezeEntityPosition(ped, true)
        idle()
    end
    local sp = Spawned[tid]
    local v = (View and View.tid == tid) and View or PubView[tid]
    for i, ped in pairs(sp and sp.botPeds or {}) do
        if DoesEntityExist(ped) then
            local g = seatGeo(t, i)
            FreezeEntityPosition(ped, false)
            SetEntityCoordsNoOffset(ped, g.pos.x, g.pos.y, g.pos.z, false, false, false)
            SetEntityHeading(ped, g.h)
            FreezeEntityPosition(ped, true)
            botIdle(t, i, ped, v)
        end
    end
end
RegisterNUICallback('seatAdj', function(d, cb)
    if Seated and Tables[Seated.tid] then
        Tables[Seated.tid].seatoff = { f = tonumber(d.f) or 0.0, z = tonumber(d.z) or 0.0, r = tonumber(d.r) or 0.0, v = 2 }
        refreshSeats(Seated.tid)
    end
    cb({})
end)
RegisterNUICallback('seatSave', function(d, cb)
    if not Seated then cb({ ok = false }) return end
    local ok = lib.callback.await('gardenj:a_seatoff', false, Seated.tid, { f = tonumber(d.f) or 0.0, z = tonumber(d.z) or 0.0, r = tonumber(d.r) or 0.0 }, d.all == true)
    cb({ ok = ok })
end)
RegisterNUICallback('cam', function(d, cb) camSet(d.mode or 'mesa') cb({ mode = CamMode }) end)
RegisterNUICallback('look', function(_, cb) lookLoop() cb({}) end)
RegisterNUICallback('zoom', function(d, cb)
    Orbit.zoom = math.max(Config.Camera.ZoomMin or 0.7, math.min(Config.Camera.ZoomMax or 1.6, Orbit.zoom + (tonumber(d.d) or 0) * 0.08))
    camPlace(false)
    cb({})
end)
RegisterNUICallback('sfx', function(d, cb) sfx(d.k) cb({}) end)
RegisterNUICallback('lang', function(d, cb)
    Lang = (d.lang == 'en') and 'en' or 'pt'
    TriggerServerEvent('gardenj:lang', Lang)
    cb({ lang = Lang })
end)
RegisterNUICallback('focus', function(d, cb) SetNuiFocus(d.on and true or false, d.on and true or false) cb({}) end)

-- morreu: levanta · a pose caiu (empurrão etc.): volta para a pose
CreateThread(function()
    while true do
        Wait(800)
        if Seated then
            local ped = PlayerPedId()
            if IsEntityDead(ped) then
                lib.callback.await('gardenj:leave', false) standUp() closeUi()
            elseif not Acting then
                local A = Config.Anims[Seated.game]
                local any = false
                if A then for _, c in ipairs({ A.idle, A.idleNoCards, 'no_cards_idle_a' }) do if c and IsEntityPlayingAnim(ped, A.dict, c, 3) then any = true end end end
                if A and not any then idle() end
            end
        end
    end
end)
AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    if Seated then standUp() end
    for id in pairs(Spawned) do despawn(id) clearLive(id) end
    if uiOpen then SetNuiFocus(false, false) end
    hud(false)
end)

-- ------------------------------------------------------------------ mesa portátil (item)
RegisterNetEvent('gardenj:portable', function(game)
    if Seated then notify(T('busy'), 'error') return end
    local ped = PlayerPedId()
    local fwd = GetEntityForwardVector(ped)
    local p = GetEntityCoords(ped) + fwd * 1.5
    local ok, gz = GetGroundZFor_3dCoord(p.x, p.y, p.z + 1.0, false)
    if not ok then notify(T('ground'), 'error') return end
    local r = lib.callback.await('gardenj:portable', false, game, p.x, p.y, gz, GetEntityHeading(ped) + 180.0)
    if r and r.ok then notify(T('placed'), 'success') elseif r and r.msg then notify(r.msg, 'error') end
end)

-- ------------------------------------------------------------------ staff
RegisterCommand(Config.Commands.admin, function()
    if not lib.callback.await('gardenj:isAdmin', false) then notify(T('noperm'), 'error') return end
    local d = lib.callback.await('gardenj:admin', false)
    if not d then return end
    adminOpen, uiOpen = true, true
    SetNuiFocus(true, true)
    local games = {}
    for _, k in ipairs(Config.GameOrder) do
        local G = Config.Games[k]
        games[#games + 1] = { id = k, label = L(G.label), seats = G.seats, min = G.buyMin or G.betMin, max = G.buyMax or G.betMax, model = G.model,
            top = Config.TableTop[G.model] or Config.TableTop.default }
    end
    ui({ action = 'admin', data = d, games = games })
end, false)
RegisterNUICallback('adminData', function(_, cb) cb(lib.callback.await('gardenj:admin', false) or {}) end)
RegisterNUICallback('adminSave', function(d, cb) cb({ ok = lib.callback.await('gardenj:a_save', false, d) }) end)
RegisterNUICallback('adminDel', function(d, cb) cb({ ok = lib.callback.await('gardenj:a_del', false, d.id) }) end)
RegisterNUICallback('adminToggle', function(d, cb) cb({ ok = lib.callback.await('gardenj:a_toggle', false, d.id) }) end)
RegisterNUICallback('adminGo', function(d, cb)
    local t = Tables[d.id]
    if t then
        DoScreenFadeOut(300) Wait(350)
        SetEntityCoordsNoOffset(PlayerPedId(), t.x, t.y - 1.6, t.z + 0.5, false, false, false)
        Wait(400) DoScreenFadeIn(400)
    end
    cb({})
end)
RegisterNUICallback('adminHere', function(d, cb)   -- centro da mesa onde a pessoa está, virado para onde ela olha
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local ok, gz = GetGroundZFor_3dCoord(c.x, c.y, c.z + 0.5, false)
    cb({ x = c.x, y = c.y, z = ok and gz or (c.z - 1.0), h = GetEntityHeading(ped) })
end)
local function freeMark(title)
    SetNuiFocus(false, false)
    ui({ action = 'hide' })
    local got
    GardenFreeMark({
        en = Lang == 'en', color = { 217, 184, 108 },
        title = function() return title end,
        points = function()
            local out = {}
            for _, t in pairs(Tables) do out[#out + 1] = { x = t.x, y = t.y, z = t.z, on = true } end
            return out
        end,
        mark = function(p, h) got = { x = p.x, y = p.y, z = p.z, h = h } return 'stop' end,
        remove = function() end,
    })
    ui({ action = 'show' })
    SetNuiFocus(true, true)
    return got
end
RegisterNUICallback('adminMark', function(d, cb)   -- câmera livre: clica no chão, no centro da mesa
    cb(freeMark(Lang == 'en' and 'Click the floor at the table center' or 'Clique no chão, no centro da mesa') or {})
end)
-- cadastro com a garrafinha: centro (pega também o chão e a altura do tampo) e as cadeiras de verdade
local function placeRun(o)
    SetNuiFocus(false, false)
    ui({ action = 'hide' })
    local r = GardenJogosPlace(o)
    ui({ action = 'show' })
    SetNuiFocus(true, true)
    return r
end
RegisterNUICallback('adminPlaceCenter', function(d, cb)
    local G = Config.Games[d.game or 'poker'] or Config.Games.poker
    cb(placeRun({ mode = 'center', en = Lang == 'en', radius = G.radius, center = d.x and { x = d.x, y = d.y, z = d.z, h = d.h } or nil }) or {})
end)
RegisterNUICallback('adminPlaceChairs', function(d, cb)
    if not d.x then cb({}) return end
    local G = Config.Games[d.game or 'poker'] or Config.Games.poker
    cb(placeRun({ mode = 'chairs', en = Lang == 'en', center = { x = d.x, y = d.y, z = d.z, h = d.h or 0.0 }, chairs = d.seatpos or {}, max = G.seats, dealer = d.game == 'blackjack' }) or {})
end)
-- enquanto o painel está aberto: mostra no mundo o centro e as cadeiras da mesa que está sendo editada
local Preview = nil
RegisterNUICallback('adminPreview', function(d, cb) Preview = (d and d.x) and d or nil cb({}) end)
CreateThread(function()
    while true do
        if adminOpen and Preview then
            local c = vector3(Preview.x, Preview.y, Preview.z)
            Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, c.x, c.y, c.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.15, 0.15, (Preview.top or 0.8) + 0.1, 217, 184, 108, 180, false, false, 2, false, nil, nil, false)
            for _, s in ipairs(Preview.seatpos or {}) do
                Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, s.x, s.y, s.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.45, 0.45, 0.25, 159, 211, 168, 150, false, false, 2, false, nil, nil, false)
            end
            Wait(0)
        else
            Wait(400)
        end
    end
end)
RegisterNUICallback('adminTop', function(d, cb)    -- câmera livre: clica em cima do tampo da mesa (altura onde as cartas ficam)
    local p = freeMark(Lang == 'en' and 'Click on the table top' or 'Clique em cima do tampo da mesa')
    if p and d.z then cb({ top = math.floor((p.z - d.z) * 1000 + 0.5) / 1000 }) else cb({}) end
end)

RegisterCommand(Config.Commands.lang, function()
    Lang = Lang == 'pt' and 'en' or 'pt'
    TriggerServerEvent('gardenj:lang', Lang)
    notify(T('lang', Lang:upper()), 'success')
end, false)
RegisterCommand(Config.Commands.leave, function()
    if Seated then lib.callback.await('gardenj:leave', false) standUp() closeUi() View = nil end
end, false)
