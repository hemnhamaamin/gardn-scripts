-- ============================================================================
--  Garden Rádio · cliente: rádio de mesa (item) e programação gravada
--  Usar o item → rádio fantasma na mira → clique esquerdo coloca.
--  Perto (UiRange): botãozinho no canto da tela; a tecla (G) abre/fecha a tela vintage.
--  ALT perto: Ligar/Desligar · Recolher (dono).
--  Dois modos por rádio (botão TUNE: R / F):
--    RÁDIO → ao vivo (quando a transmissão vai para as rádios), senão a gravação
--            da semana (sincronizada para todo mundo). Sem sinal = chiado.
--    FITA  → a fita cassete colocada na rádio (item), com passar/voltar/pausar/parar/ejetar.
-- ============================================================================
GRD = GRD or {}
local Objs = {}

function GRD.radioMode(r) return (r and r.mode == 'tape') and 'tape' or 'radio' end
-- 07/12 · raio do som de cada rádio (o dono escolhe; 0 = padrão Config.Radio.Hear)
function GRD.radioRange(r) return (r and (r.rng or 0) > 0) and r.rng or (Config.Radio.Hear or 14.0) end

RegisterNetEvent('grd:radios', function(list)
    local new = {}
    for _, r in ipairs(list or {}) do new[r.id] = r end
    for id, o in pairs(Objs) do
        local r, old = new[id], GRD.Radios[id]
        if not r or not old or r.x ~= old.x or r.y ~= old.y or r.z ~= old.z or r.h ~= old.h then
            if DoesEntityExist(o) then DeleteObject(o) end
            Objs[id] = nil
        end
    end
    GRD.Radios = new
end)

CreateThread(function()
    while true do
        Wait(1200)
        local pc = GetEntityCoords(PlayerPedId())
        for id, r in pairs(GRD.Radios) do
            local d = #(pc - vector3(r.x, r.y, r.z))
            if d < 80.0 and not (Objs[id] and DoesEntityExist(Objs[id])) then
                local m = GRD.modelFor('radio')
                if m and GRD.loadModel(m) then
                    local o = CreateObject(m, r.x, r.y, r.z, false, false, false, false, false)
                    SetEntityCoordsNoOffset(o, r.x + 0.0, r.y + 0.0, r.z + 0.0, false, false, false)
                    SetEntityHeading(o, r.h or 0.0)
                    FreezeEntityPosition(o, true)
                    SetEntityCollision(o, false, false)
                    Objs[id] = o
                end
            elseif d > 100.0 and Objs[id] then
                if DoesEntityExist(Objs[id]) then DeleteObject(Objs[id]) end
                Objs[id] = nil
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- colocar
-- ---------------------------------------------------------------------------
local function rotToDir(rot)
    local z, x = math.rad(rot.z), math.rad(rot.x)
    local n = math.abs(math.cos(x))
    return vector3(-math.sin(z) * n, math.cos(z) * n, math.sin(x))
end
local function aim(dist)
    local cam = GetGameplayCamCoord()
    local to = cam + rotToDir(GetGameplayCamRot(2)) * (dist or 10.0)
    local ray = StartShapeTestRay(cam.x, cam.y, cam.z, to.x, to.y, to.z, 1 | 16, PlayerPedId(), 0)
    local _, hit, pos, normal = GetShapeTestResult(ray)
    if hit ~= 1 then return nil end
    return pos, normal
end

RegisterNetEvent('grd:placeRadio', function()
    if GRD.placing or GRD.busy or GRD.uiOpen then return end
    local m = GRD.modelFor('radio')
    if not m or not GRD.loadModel(m) then GRD.notify('Modelo da rádio não encontrado (Config.Models.radio).', 'error') return end
    if not lib.callback.await('grd:radioTake', false) then return end
    GRD.placing = true
    local ghost = CreateObject(m, GetEntityCoords(PlayerPedId()), false, false, false, false, false)
    SetEntityCollision(ghost, false, false)
    FreezeEntityPosition(ghost, true)
    local en = GRD.en()
    local heading = GetEntityHeading(PlayerPedId()) + (GRD.fitModel(m).face or 180.0)
    local ok, pos = false, nil
    local mn = GetModelDimensions(m)
    local lift = -(mn.z or 0.0)     -- apoia a base do modelo na superfície
    local up = 0.0                  -- subir/descer (setas ↑ ↓)
    while GRD.placing do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true) -- voz (push to talk) continua funcionando
        for _, c in ipairs({ 0xA987235F, 0xD2047988, 0x4D8FB4C1, 0xFDA83190 }) do EnableControlAction(0, c, true) end
        if IsDisabledControlPressed(0, 0xCC1075A7) then heading = heading + 4.0 end
        if IsDisabledControlPressed(0, 0xFD0F0C2C) then heading = heading - 4.0 end
        if IsDisabledControlPressed(0, 0x6319DB71) then up = math.min(up + 0.01, 1.0) end
        if IsDisabledControlPressed(0, 0x05CA7C52) then up = math.max(up - 0.01, -0.5) end
        local p, n = aim(Config.Radio.MaxAim + 4.0)
        local me = GetEntityCoords(PlayerPedId())
        ok = false
        if p and n and n.z > 0.65 and #(p - me) <= Config.Radio.MaxAim then ok, pos = true, vector3(p.x, p.y, p.z + lift + up) end
        if p then
            SetEntityCoordsNoOffset(ghost, p.x, p.y, p.z + lift + up, false, false, false)
            SetEntityHeading(ghost, heading % 360.0)
        end
        SetEntityAlpha(ghost, ok and 210 or 70, false)
        SendNUIMessage({ action = 'aim', show = true, lock = ok, title = en and 'Table radio' or 'Rádio de mesa',
            info = ok and (en and 'Click to place it' or 'Clique para colocar') or (en and 'Aim at a table, counter or the floor' or 'Mire numa mesa, balcão ou no chão'),
            keys = { { Config.Keys.PlaceLabel, en and 'place' or 'colocar' }, { en and 'Wheel' or 'Roda', en and 'turn' or 'girar' }, { '↑ ↓', en and 'up/down' or 'subir/descer' }, { Config.Keys.CancelLabel, en and 'cancel' or 'cancelar' } } })
        if ok and IsDisabledControlJustPressed(0, Config.Keys.Place) then break end
        if IsDisabledControlJustPressed(0, Config.Keys.Cancel) then ok = false GRD.placing = false end
    end
    DeleteObject(ghost)
    SendNUIMessage({ action = 'aim', show = false })
    if not ok or not GRD.placing then
        GRD.placing = false
        lib.callback.await('grd:radioCancel', false)
        return
    end
    GRD.placing = false
    TaskStartScenarioInPlace(PlayerPedId(), joaat('WORLD_HUMAN_CROUCH_INSPECT'), 1200, true, false, false, false)
    Wait(1200)
    ClearPedTasks(PlayerPedId())
    lib.callback.await('grd:radioPlace', false, { x = pos.x, y = pos.y, z = pos.z, h = heading % 360.0 })
end)

-- ---------------------------------------------------------------------------
-- ALT na rádio
-- ---------------------------------------------------------------------------
local function nearestRadio(maxd)
    local pc = GetEntityCoords(PlayerPedId())
    local best, bd = nil, maxd or 1.8
    for _, r in pairs(GRD.Radios) do
        local d = #(pc - vector3(r.x, r.y, r.z))
        if d < bd then best, bd = r, d end
    end
    return best, bd
end
GRD.provide(function()
    local r, d = nearestRadio(1.8)
    if not r then return end
    local en = GRD.en()
    local mine = r.owner == GRD.cid
    if not mine and Config.Radio.OnlyOwner ~= false then return end   -- 07/12 · rádio dos outros: nenhuma opção
    local opts = {
        { r.on and (en and 'Turn off' or 'Desligar') or (en and 'Turn on' or 'Ligar'), function() lib.callback.await('grd:radioSet', false, r.id, { on = not r.on }) end },
    }
    if mine then   -- 27/11: só o dono vê o Recolher
        opts[#opts + 1] = { en and 'Take it back' or 'Recolher', function() lib.callback.await('grd:radioCollect', false, r.id) end }
    end
    local title = (en and 'Table radio' or 'Rádio de mesa') .. ((not mine and r.oname) and (' · ' .. r.oname) or '')
    return d, title, opts
end)

-- ---------------------------------------------------------------------------
-- tela da rádio (vintage) + botãozinho no canto
--   Dentro do raio (Config.Radio.UiRange) aparece o botãozinho; a tecla abre/fecha.
--   Saiu do raio: o botãozinho some e a tela fecha.
-- ---------------------------------------------------------------------------
GRD.radioId = nil
local function radioData(id)
    local r = GRD.Radios[id]
    if not r then return nil end
    local l = GRD.live
    local s = GRD.signal(r.x, r.y)
    return {
        id = r.id, on = r.on, vol = r.vol or 70, mode = GRD.radioMode(r), freq = r.freq or 0, fmin = (Config.Freq or {}).Min or 88.0, fmax = (Config.Freq or {}).Max or 108.0, tape = r.tape or 0, trk = r.trk or 0, t0 = r.t0 or 0,
        paused = r.paused and true or false, poff = r.poff or 0, oname = r.oname, mine = r.owner == GRD.cid,
        can = (r.owner == GRD.cid) or Config.Radio.OnlyOwner == false,
        range = GRD.radioRange(r), rmin = Config.Radio.RangeMin or 6.0, rmax = Config.Radio.RangeMax or 30.0,
        station = GRD.station.name, signal = math.floor(s + 0.5), weak = s > 0 and s < Config.Antenna.Weak,
        live = (l and l.radios and ((l.freq or 0) <= 0 or math.abs((r.freq or 0) - l.freq) < 0.05)) and { kind = l.kind, title = l.title, name = l.name, freq = l.freq } or nil,
        program = GRD.station.music and true or false, now = GRD.serverTime(), key = Config.Radio.UiKeyLabel or 'G',
    }
end
function GRD.openRadio(id)
    local d = radioData(id)
    if not d then return end
    GRD.radioId = id
    GRD.onClose = function() GRD.radioId = nil GRD.rangeShow = nil end
    GRD.open('radio', d)
end
local function reply(cb, ok)
    Wait(150)
    cb({ ok = ok, data = GRD.radioId and radioData(GRD.radioId) or nil })
end
RegisterNUICallback('radioSet', function(d, cb)
    local id = GRD.radioId
    if not id or type(d) ~= 'table' then cb({}) return end
    reply(cb, lib.callback.await('grd:radioSet', false, id, d))
end)
-- 07/12 · mostra no chão até onde o som chega (enquanto o dono ajusta o raio)
RegisterNUICallback('radioRangeShow', function(d, cb)
    cb('ok')
    local v = d and tonumber(d.r)
    GRD.rangeShow = (GRD.radioId and v) and { id = GRD.radioId, r = v } or nil
end)
CreateThread(function()
    while true do
        local s = GRD.rangeShow
        local r = s and GRD.Radios[s.id]
        if r and GRD.radioId == s.id then
            local okG, gz = GetGroundZFor_3dCoord(r.x + 0.0, r.y + 0.0, r.z + 0.5, false)
            local z = (okG and math.abs(gz - r.z) < 3.0) and gz or (r.z - 0.9)
            local dia = s.r * 2.0
            -- disco claro do tamanho do raio e a borda marcada / light disc of the radius and its edge
            Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, r.x + 0.0, r.y + 0.0, z - 0.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, dia, dia, 0.45, 241, 240, 235, 38, false, false, 2, false, nil, nil, false)
            for k = 0, 47 do
                local a = math.rad(k * 7.5)
                Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, r.x + math.cos(a) * s.r, r.y + math.sin(a) * s.r, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.18, 0.18, 1.2, 217, 184, 108, 170, false, false, 2, false, nil, nil, false)
            end
            Wait(0)
        else
            Wait(250)
        end
    end
end)
RegisterNUICallback('radioTapes', function(_, cb) cb(lib.callback.await('grd:myTapes', false) or {}) end)
RegisterNUICallback('radioInsert', function(d, cb)
    if not GRD.radioId then cb({}) return end
    reply(cb, lib.callback.await('grd:radioInsert', false, GRD.radioId, d.i))
end)
RegisterNUICallback('radioEject', function(_, cb)
    if not GRD.radioId then cb({}) return end
    reply(cb, lib.callback.await('grd:radioEject', false, GRD.radioId))
end)

-- botãozinho, tecla e tela sempre em dia (outra pessoa mexeu, alguém entrou no ar)
CreateThread(function()
    local lastChip, lastState = '', ''
    local key = Config.Radio.UiKey or 0x760A9C6F
    while true do
        local range = Config.Radio.UiRange or 8.0
        local r = nearestRadio(range)
        if r and LocalPlayer.state.gardenHideHud and not GRD.uiOpen then r = nil end   -- HUD escondida (camarim, modo foto): sem o botãozinho
        if r then
            local en = GRD.en()
            local mode = GRD.radioMode(r)
            local tp = GRD.station.tapes and GRD.station.tapes[r.tape or 0]
            local sub = (not r.on) and (en and 'Off' or 'Desligada')
                or (mode == 'tape' and (tp and GRD_L(tp.label, GRD.lang()) or (en and 'No tape' or 'Sem fita')))
                or (GRD.live and GRD.live.radios and (en and 'LIVE' or 'AO VIVO')) or (GRD.station.name or '')
            local chip = json.encode({ r.id, sub, GRD.radioId ~= nil })
            if chip ~= lastChip then
                lastChip = chip
                SendNUIMessage({ action = 'radiochip', show = true, key = Config.Radio.UiKeyLabel or 'G', title = en and 'Radio' or 'Rádio', sub = sub, open = GRD.radioId ~= nil })
            end
            if not GRD.uiOpen and not GRD.busy and not GRD.placing and IsControlJustPressed(0, key) then
                GRD.openRadio(r.id)
            end
            if GRD.radioId and GRD.uiOpen then
                local d = radioData(GRD.radioId)
                if d then
                    local sig = json.encode({ d.on, d.vol, d.mode, d.tape, d.trk, d.t0, d.paused, d.poff, d.live, d.signal, d.range })
                    if sig ~= lastState then lastState = sig SendNUIMessage({ action = 'radioState', data = d }) end
                end
            end
            Wait(0)
        else
            if lastChip ~= '' then lastChip = '' SendNUIMessage({ action = 'radiochip', show = false }) end
            if GRD.radioId and GRD.uiOpen then GRD.close() end
            lastState = ''
            Wait(500)
        end
        if GRD.radioId and GRD.uiOpen then
            local rr = GRD.Radios[GRD.radioId]
            if not rr or #(GetEntityCoords(PlayerPedId()) - vector3(rr.x, rr.y, rr.z)) > range then GRD.close() end
        end
    end
end)
RegisterNUICallback('radioKey', function(_, cb) cb('ok') if GRD.radioId then GRD.close() end end)

-- ---------------------------------------------------------------------------
-- som das rádios (a tela toca o MP3 sincronizado; aqui só decide volume e modo)
-- ---------------------------------------------------------------------------
local lastSig = ''
CreateThread(function()
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        local best, br = 0, nil
        for _, r in pairs(GRD.Radios) do
            if r.on then
                local H = GRD.radioRange(r)   -- 07/12 · cada rádio tem o seu raio
                local d = #(pc - vector3(r.x, r.y, r.z))
                if d < H then
                    local f = (1.0 - (d / H) ^ 1.3) * ((r.vol or 70) / 100)
                    if f > best then best, br = f, r end
                end
            end
        end
        local mode, weak = 'off', false
        if br and best > 0.01 then
            local s = GRD.signal(br.x, br.y)
            weak = s > 0 and s < Config.Antenna.Weak
            local l = GRD.live
            local liveHere = l and l.radios and s > 0
            if GRD.radioMode(br) == 'tape' then
                local T = Config.Tapes or {}
                local tp = GRD.station.tapes and GRD.station.tapes[br.tape or 0]
                if liveHere and l.kind == 'oficial' and Config.Radio.OfficialCutsTape then
                    mode = 'live'       -- comunicado oficial corta a fita
                elseif not tp or #tp.tracks == 0 or br.paused then
                    mode = 'off'        -- sem fita / pausada / parada: silêncio
                elseif s <= 0 and T.NeedsSignal then
                    mode = 'static'
                else
                    mode = 'tape'
                    if not T.NeedsSignal then weak = false end
                end
            elseif liveHere then
                mode = 'live'           -- a voz do locutor toca (pma-voice); a música para
            elseif s <= 0 and Config.Music.NeedsSignal then
                mode = 'static'
            elseif GRD.station.music or (GRD.progOn and GRD.progOn('mesa')) then
                mode = 'music'   -- 06/12: programa do Estúdio (site) ou a programação gravada
            else
                mode = 'idle'
            end
        end
        local lvl = math.floor(best * 100 + 0.5)
        local sig = mode .. lvl .. tostring(weak) .. (br and (br.id .. ':' .. (br.tape or 0) .. ':' .. (br.trk or 0) .. ':' .. (br.t0 or 0)) or '')
        if sig ~= lastSig then
            lastSig = sig
            SendNUIMessage({ action = 'radio', mode = mode, level = best, weak = weak, master = Config.Music.Volume, now = GRD.serverTime(),
                tape = br and br.tape or 0, trk = br and br.trk or 0, t0 = br and br.t0 or 0, tmaster = (Config.Tapes or {}).Volume or 0.6 })
        end
        Wait(br and 300 or 1000)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, o in pairs(Objs) do if DoesEntityExist(o) then DeleteObject(o) end end
end)
