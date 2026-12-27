-- ============================================================================
--  Garden Rádio · cliente: estúdio (entrar/sair do ar) e ouvintes
--  Quem está perto de um poste ou de uma rádio ligada (com sinal) escuta a voz
--  do locutor. O volume cai conforme se afasta do alto-falante.
-- ============================================================================
GRD = GRD or {}
GRD.live = nil
local me = GetPlayerServerId(PlayerId())
local listening, listenKey, lastVol = false, nil, -1
local chimed = {}

local function liveKey(l) return l and (l.src .. ':' .. l.start) or nil end

local function stopListening()
    if listening then
        TriggerServerEvent('grd:listen', false)
        listening = false
    end
    if listenKey then
        local src = tonumber(listenKey:match('^(%d+)'))
        if src then MumbleSetVolumeOverrideByServerId(src, -1.0) end
    end
    listenKey, lastVol = nil, -1
    SendNUIMessage({ action = 'livehud', show = false })
end

RegisterNetEvent('grd:live', function(l)
    me = GetPlayerServerId(PlayerId())
    if listenKey and listenKey ~= liveKey(l) then
        -- a transmissão acabou ou trocou: o servidor já tirou a gente da lista antiga
        listening = false
        stopListening()
    end
    GRD.live = l
    SendNUIMessage({ action = 'onair', live = (l and l.src == me) and l or nil })
end)
-- mesa de som (fundo + músicas por link): o estado vem do servidor, cada um toca no próprio NUI
GRD.deck = nil
RegisterNetEvent('grd:deck', function(d)
    GRD.deck = d
    SendNUIMessage({ action = 'deck', deck = d, now = GRD.serverTime(), mine = (GRD.live and GRD.live.src == GetPlayerServerId(PlayerId())) or false,
        master = (Config.Deck or {}).Volume or 0.75 })
end)
CreateThread(function() Wait(5000) TriggerServerEvent('grd:deckHello') end)
local deckLvl = -1
local function setDeckLevel(v)
    v = math.floor((v or 0) * 100 + 0.5) / 100
    if v ~= deckLvl then deckLvl = v SendNUIMessage({ action = 'decklvl', level = v }) end
end
RegisterNUICallback('deckEnded', function(d, cb) cb('ok') TriggerServerEvent('grd:deckEnded', d and d.id) end)
RegisterNUICallback('deck', function(d, cb)
    local data = type(d) == 'table' and type(d.data) == 'table' and d.data or {}
    data.studio = GRD.studio
    cb(lib.callback.await('grd:deck', false, d and d.op, data) or false)
end)
-- central do estúdio (28/11): cadastro da transmissão + mesa de som numa tela só
local function studioData(id)
    local d = lib.callback.await('grd:studio', false, id)
    if not d then return nil end
    local r = lib.callback.await('grd:deck', false, 'lib', { studio = id }) or {}
    d.deck, d.lib, d.dmine = r.deck, r.lib or {}, r.mine and true or false
    return d
end
function GRD.openDeck()
    local id = GRD.studio or (GRD.live and GRD.live.studio)
    if id then GRD.openStudio(id) end
end

RegisterNetEvent('grd:liveCount', function(n) SendNUIMessage({ action = 'onaircount', n = n }) end)

-- quanto se ouve aqui (0 = nada)
function GRD.liveLevel(pc)
    local l = GRD.live
    if not l then return 0, 100 end
    local best, sig = 0, 100
    if l.posts then
        for _, p in pairs(GRD.Points) do
            if p.type == 'poste' then
                local r = p.radius or Config.Post.Radius
                local d = #(pc - vector3(p.x, p.y, p.z))
                if d < r then
                    local s = GRD.signal(p.x, p.y)
                    if s > 0 then
                        local f = 1.0 - (d / r) ^ 2
                        if f > best then best, sig = f, s end
                    end
                end
            end
        end
    end
    if l.radios then
        local R0 = Config.Broadcast.RadioRange
        local cut = l.kind == 'oficial' and Config.Radio.OfficialCutsTape
        for _, r in pairs(GRD.Radios) do
            -- rádio no modo FITA não toca a transmissão (só comunicado oficial, se cortar a fita)
            -- transmissão numa frequência: só as rádios sintonizadas nela
            local tuned = (l.freq or 0) <= 0 or math.abs((r.freq or 0) - l.freq) < 0.05
            if r.on and tuned and (not GRD.radioMode or GRD.radioMode(r) ~= 'tape' or cut) then
                local d = #(pc - vector3(r.x, r.y, r.z))
                local R = (GRD.radioRange and (r.rng or 0) > 0) and r.rng or R0   -- 07/12 · raio escolhido pelo dono
                if d < R then
                    local s = GRD.signal(r.x, r.y)
                    if s > 0 then
                        local f = (1.0 - (d / R) ^ 1.5) * math.max(0.1, (r.vol or 70) / 100)
                        if f > best then best, sig = f, s end
                    end
                end
            end
        end
    end
    return best, sig
end

CreateThread(function()
    while true do
        local l = GRD.live
        -- música da mesa: o locutor ouve o retorno; o ouvinte ouve na mesma força da voz
        if l and l.src == me then setDeckLevel((Config.Deck or {}).Monitor or 0.45)
        elseif not l then setDeckLevel(0) end
        if l and l.src ~= me then
            local pc = GetEntityCoords(PlayerPedId())
            local f, sig = GRD.liveLevel(pc)
            local key = liveKey(l)
            if f > 0 then
                local B = Config.Broadcast
                local v = B.MinVolume + (B.Volume - B.MinVolume) * math.min(1.0, f)
                if not listening or listenKey ~= key then
                    listening, listenKey = true, key
                    TriggerServerEvent('grd:listen', true)
                    if l.kind == 'oficial' and B.Chime and not chimed[key] then
                        chimed[key] = true
                        SendNUIMessage({ action = 'chime' })
                    end
                end
                if math.abs(v - lastVol) > 0.03 then
                    lastVol = v
                    MumbleSetVolumeOverrideByServerId(l.src, v)
                end
                setDeckLevel(f)
                -- 28/11: o locutor escolhe se aparece o aviso na tela; o som chega igual
                SendNUIMessage({ action = 'livehud', show = l.hud ~= false, kind = l.kind, title = l.title, desc = l.desc, studio = l.studio, station = GRD.station.name,
                    weak = sig < Config.Antenna.Weak, level = f })
            else
                setDeckLevel(0)
                if listening then stopListening() end
            end
            Wait(400)
        else
            if listening or listenKey then stopListening() end
            Wait(1000)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- estúdio
-- ---------------------------------------------------------------------------
GRD.provide(function()
    local p, d = GRD.nearest('estudio', 2.2)
    if not p then return end
    local en = GRD.en()
    local l = GRD.live
    local title = GRD.pointLabel(p) .. (p.kind == 'oficial' and (en and ' · Official' or ' · Oficial') or '')
    if l and l.src == me then
        return d, title, { { en and 'Studio desk' or 'Central do estúdio', function() GRD.openStudio(p.id) end },
            { en and 'Go off the air' or 'Sair do ar', function() lib.callback.await('grd:airStop', false) end } }
    end
    return d, title, { { en and 'Studio desk' or 'Central do estúdio', function() GRD.openStudio(p.id) end } }
end)

function GRD.openStudio(id)
    GRD.studio = id
    local d = studioData(id)
    if not d then return end
    GRD.open('studio', d)
end
local function airOpts(d)
    return { freq = tonumber(d.freq) or 0, disguise = d.disguise and true or false, dest = d.dest, desc = d.desc or '', hud = d.hud ~= false }
end
RegisterNUICallback('studioData', function(_, cb) cb(GRD.studio and studioData(GRD.studio) or false) end)
RegisterNUICallback('airStart', function(d, cb)
    local ok = lib.callback.await('grd:airStart', false, GRD.studio, d.title or '', airOpts(d))
    if not ok then cb({ ok = false }) return end
    Wait(250)   -- deixa o grd:live chegar antes de redesenhar
    cb({ ok = true, d = studioData(GRD.studio) })
end)
RegisterNUICallback('airEdit', function(d, cb)
    local o = airOpts(d) o.title = d.title or ''
    local ok = lib.callback.await('grd:airEdit', false, o)
    if not ok then cb({ ok = false }) return end
    Wait(250)
    cb({ ok = true, d = studioData(GRD.studio) })
end)
RegisterNUICallback('openDeck', function(_, cb) cb('ok') GRD.openDeck() end)
RegisterNUICallback('airStop', function(_, cb)
    lib.callback.await('grd:airStop', false)
    Wait(250)
    cb({ ok = true, d = GRD.studio and studioData(GRD.studio) or nil })
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and listenKey then
        local src = tonumber(listenKey:match('^(%d+)'))
        if src then MumbleSetVolumeOverrideByServerId(src, -1.0) end
    end
end)
