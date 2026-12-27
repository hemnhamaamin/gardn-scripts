-- ============================================================================
--  Garden-Espetaculos · cliente / client
--  Pontos cadastrados (ALT), mini painéis, porta com ingresso, plateia,
--  faixa da sessão, comida, telas e painel da staff.
-- ============================================================================
ESPC = { uiOpen = false, playing = {}, tickets = {} }
local lang = GetResourceKvpString('garden_esp_lang') or Config.Language
local function T(key, ...) return ESP_T(key, lang, ...) end
function ESPC.T(key, ...) return T(key, ...) end

function ESPC.notify(msg, kind)
    TriggerEvent('garden-ui:notify', { description = msg, type = (kind == 'inform' and 'info') or kind or 'info' })
end
RegisterNetEvent('esp:toast', function(msg, kind) ESPC.notify(msg, kind) end)

local function V() return GlobalState.espVenues or {} end
local function Points() return GlobalState.espPoints or {} end
function ESPC.venue(venue) return V()[venue] end

-- relógio do servidor aproximado / approximate server clock
local clockBase, clockAt = 0, 0
AddStateBagChangeHandler('espOpts', 'global', function(_, _, v) if v and v.now then clockBase, clockAt = v.now, GetGameTimer() end end)
CreateThread(function() local o = GlobalState.espOpts if o and o.now then clockBase, clockAt = o.now, GetGameTimer() end end)
function ESPC.clock() return clockBase + math.floor((GetGameTimer() - clockAt) / 1000) end

-- ---------------------------------------------------------------- plateia / audience zone
local function vec(t) return vector3(t.x + 0.0, t.y + 0.0, t.z + 0.0) end
function ESPC.inZone(venue, pc)
    local st = ESPC.venue(venue)
    local z = st and st.zone
    if not z then return false end
    pc = pc or GetEntityCoords(PlayerPedId())
    return #(vector2(pc.x, pc.y) - vector2(z.x, z.y)) <= (z.r or 12.0) and math.abs(pc.z - z.z) <= (z.h or 6.0)
end
function ESPC.distZone(venue, pc)
    local st = ESPC.venue(venue)
    if not st or not st.zone then return 9999.0 end
    return #((pc or GetEntityCoords(PlayerPedId())) - vec(st.zone))
end

-- ---------------------------------------------------------------- tela / NUI
local function send(action, data) SendNUIMessage({ action = action, data = data, lang = lang }) end
ESPC.send = send
local function focus(on)
    ESPC.uiOpen = on
    SetNuiFocus(on, on)
    SetNuiFocusKeepInput(false)
end
ESPC.focus = focus
RegisterNUICallback('close', function(_, cb) cb(1) focus(false) end)
RegisterNUICallback('lang', function(d, cb)
    cb(1)
    lang = (d and d.lang == 'en') and 'en' or 'pt'
    SetResourceKvp('garden_esp_lang', lang)
    TriggerServerEvent('esp:lang', lang)
end)
CreateThread(function() Wait(2000) TriggerServerEvent('esp:lang', lang) end)

-- textos do catálogo para a tela (PT e EN) / catalogue texts for the UI
local catSent = false
local function catalog()
    if catSent then return end
    local cat = { venues = {}, shows = {}, items = {}, money = Config.MoneyLabel or '$', points = {}, questions = (Config.Illegal and Config.Illegal.Bets and Config.Illegal.Bets.Questions) or {} }
    for _, venue in ipairs(Config.VenueOrder) do
        local v = Config.Venues[venue]
        cat.venues[venue] = { kind = v.kind, label = v.label, sub = v.sub }
        local list = v.kind == 'theatre' and Config.Theatre.Shows or Config.Cinema.Shows
        local out = {}
        for _, s in ipairs(list) do
            out[#out + 1] = { id = s.id, title = s.title, who = s.who, desc = s.desc, tag = s.tag, featured = s.featured, dur = s.dur, acts = s.acts and #s.acts or nil }
        end
        cat.shows[venue] = out
    end
    for name, it in pairs(Config.Items) do cat.items[name] = { label = it.label, desc = it.desc, image = it.image } end
    for k, p in pairs(Config.PointTypes) do cat.points[k] = { label = p.label, order = p.order, npc = p.npc ~= '', target = p.target, radius = p.radius, illegal = p.illegal, venue = p.venue } end
    SendNUIMessage({ action = 'catalog', data = cat, lang = lang })
    catSent = true
end
ESPC.catalog = catalog

-- ---------------------------------------------------------------- mini painéis / mini panels
local curPoint
function ESPC.openMini(pid)
    local d = lib.callback.await('esp:mini', false, pid)
    if not d then return end
    curPoint = pid
    catalog()
    send('mini', d)
    focus(true)
end
RegisterNUICallback('refreshMini', function(_, cb) cb(curPoint and lib.callback.await('esp:mini', false, curPoint) or {}) end)
RegisterNUICallback('buy', function(d, cb)
    local r = lib.callback.await('esp:buy', false, curPoint, d.show, d.method)
    cb(r or { ok = false })
    if r and r.ok then ESPC.refreshTickets() end
end)
RegisterNUICallback('special', function(d, cb) cb(lib.callback.await('esp:special', false, curPoint, d.word, d.method) or { ok = false }) end)
RegisterNUICallback('snack', function(d, cb) cb(lib.callback.await('esp:snack', false, curPoint, d.item, d.qty, d.method) or { ok = false }) end)
RegisterNUICallback('bet', function(d, cb) cb(lib.callback.await('esp:bet', false, curPoint, d.session, d.pick, d.amount) or { ok = false }) end)
RegisterNUICallback('paste', function(d, cb) cb(lib.callback.await('esp:paste', false, d.slot) and true or false) end)
RegisterNUICallback('betClaim', function(_, cb) cb(lib.callback.await('esp:betClaim', false, curPoint) or { ok = false }) end)

-- programa (item): cronograma das duas casas / programme leaflet: both schedules
RegisterNetEvent('esp:openProgramme', function()
    local d = lib.callback.await('esp:programme', false)
    if not d then return end
    curPoint = nil
    catalog()
    d.kind = 'cartaz'
    send('mini', d)
    focus(true)
end)

-- ingresso e canhoto (item) / ticket and stub
RegisterNetEvent('esp:ticketView', function(d)
    catalog()
    send('ticket', d)
    focus(true)
end)

-- ---------------------------------------------------------------- meus ingressos / my tickets
function ESPC.refreshTickets()
    local list = lib.callback.await('esp:myTickets', false) or {}
    local t = {}
    for _, it in ipairs(list) do if it.session then t[it.session] = it end end
    ESPC.tickets = t
end
RegisterNetEvent('esp:myTicketsChanged', function() ESPC.refreshTickets() end)
CreateThread(function() Wait(4000) ESPC.refreshTickets() end)
AddEventHandler('RSGCore:Client:OnPlayerLoaded', function() SetTimeout(3000, ESPC.refreshTickets) end)
function ESPC.hasTicket(sessionId) return sessionId and ESPC.tickets[sessionId] ~= nil end

-- ---------------------------------------------------------------- modelos, blips e atendentes / models, blips, clerks
local Blips, Clerks = {}, {}
local function loadModel(m)
    local h = type(m) == 'string' and joaat(m) or m
    if not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 8000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(20) end
    return HasModelLoaded(h) and h or nil
end
ESPC.loadModel = loadModel
local function clearBlips() for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end Blips = {} end
local function makeBlips()
    clearBlips()
    for _, p in ipairs(Points()) do
        local TP = Config.PointTypes[p.kind]
        if p.blip and TP and not TP.hidden then
            local cfg = Config.Venues[p.venue]
            local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, p.x + 0.0, p.y + 0.0, p.z + 0.0)
            SetBlipSprite(b, joaat(cfg and cfg.blip or 'blip_ambient_theatre'), true)
            local name = p.kind == 'porta' and ESP_L(cfg.label, lang) or ('%s · %s'):format(ESP_L(TP.label, lang), ESP_L(cfg.label, lang))
            Citizen.InvokeNative(0x9CB1A1623062F402, b, name)
            Blips[p.id] = b
        end
    end
end
local function resetClerks() for id, ped in pairs(Clerks) do if DoesEntityExist(ped) then DeleteEntity(ped) end Clerks[id] = nil end end
local pointsSig
AddStateBagChangeHandler('espPoints', 'global', function(_, _, v)
    local sig = json.encode(v or {})
    if sig ~= pointsSig then pointsSig = sig SetTimeout(200, function() makeBlips() resetClerks() end) end
end)
CreateThread(function() Wait(3000) makeBlips() end)
CreateThread(function()
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        local alive = {}
        for _, p in ipairs(Points()) do
            local TP = Config.PointTypes[p.kind]
            if p.mode == 'npc' and TP and TP.npc ~= '' then
                alive[p.id] = true
                local d = #(pc - vector3(p.x, p.y, p.z))
                if d < 60.0 and not (Clerks[p.id] and DoesEntityExist(Clerks[p.id])) then
                    local h = loadModel(TP.npc)
                    if h then
                        local ped = CreatePed(h, p.x + 0.0, p.y + 0.0, p.z - 1.0, (p.h or 0.0) + 0.0, false, false, false, false)
                        SetEntityCoordsNoOffset(ped, p.x + 0.0, p.y + 0.0, p.z + 0.0, false, false, false)
                        Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
                        SetEntityInvincible(ped, true)
                        SetBlockingOfNonTemporaryEvents(ped, true)
                        FreezeEntityPosition(ped, true)
                        SetEntityCanBeDamaged(ped, false)
                        SetModelAsNoLongerNeeded(h)
                        Clerks[p.id] = ped
                    end
                elseif d > 80.0 and Clerks[p.id] then
                    if DoesEntityExist(Clerks[p.id]) then DeleteEntity(Clerks[p.id]) end
                    Clerks[p.id] = nil
                end
            end
        end
        for id, ped in pairs(Clerks) do if not alive[id] then if DoesEntityExist(ped) then DeleteEntity(ped) end Clerks[id] = nil end end
        Wait(1500)
    end
end)

-- ---------------------------------------------------------------- porta e saída / door and exit
local busy = false
local function teleport(t, fadeMs)
    DoScreenFadeOut(fadeMs)
    local w = GetGameTimer() + fadeMs + 200
    while not IsScreenFadedOut() and GetGameTimer() < w do Wait(10) end
    local ped = PlayerPedId()
    RequestCollisionAtCoord(t.x + 0.0, t.y + 0.0, t.z + 0.0)
    SetEntityCoords(ped, t.x + 0.0, t.y + 0.0, t.z + 0.0, false, false, false, false)
    SetEntityHeading(ped, (t.h or 0.0) + 0.0)
    local c = GetGameTimer() + 3000
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < c do Wait(20) end
    Wait(250)
    DoScreenFadeIn(fadeMs)
end
function ESPC.enter(pid)
    if busy then return end
    busy = true
    local r = lib.callback.await('esp:enter', false, pid)
    if r and r.ok and r.target then
        if r.ticket then
            catalog()
            send('tear', r.ticket)          -- o ingresso aparece e é rasgado / the ticket is torn on screen
            Wait(Config.Door.TearMs or 2400)
        end
        teleport(r.target, Config.Door.FadeMs or 700)
        if r.ticket then send('tear', false) end
        ESPC.refreshTickets()
    end
    busy = false
end
function ESPC.exit(pid)
    if busy then return end
    busy = true
    local t = lib.callback.await('esp:exit', false, pid)
    if t then teleport(t, Config.Door.FadeMs or 700) end
    busy = false
end

-- ---------------------------------------------------------------- ALT nos pontos / ALT at points
local ALT_PT, ALT_AUD = 'garden_esp_point', 'garden_esp_aud'
local ptSig, audSig
local itemCache = {}
local function hasSpecial(item)
    local c = itemCache[item]
    if c and c.t > GetGameTimer() then return c.v end
    local v = lib.callback.await('esp:hasItem', false, item) and true or false
    itemCache[item] = { v = v, t = GetGameTimer() + 8000 }
    return v
end
local function visible(p)
    local TP = Config.PointTypes[p.kind]
    if not TP or p.kind == 'plateia' then return false end
    if TP.illegal then
        if not (GlobalState.espOpts and GlobalState.espOpts.illegal) then return false end
        local item = Config.Illegal.SpecialItem[p.venue]
        if not item or not hasSpecial(item) then return false end
        if p.kind == 'poltrona' then
            local st = ESPC.venue(p.venue)
            if not (st and st.cur and st.cur.state == 'live') then return false end
        end
    end
    return true
end
local function pointHint(p)
    local sig = p and (p.id .. lang) or nil
    if sig == ptSig then return end
    ptSig = sig
    if not p then TriggerEvent('garden-ui:prompts', ALT_PT, nil) return end
    local TP = Config.PointTypes[p.kind]
    local cfg = Config.Venues[p.venue]
    local title = TP.illegal and ESP_L(TP.label, lang) or ('%s · %s'):format(ESP_L(TP.label, lang), ESP_L(cfg.label, lang))
    TriggerEvent('garden-ui:prompts', ALT_PT, { title = title, alt = true, items = { { key = '1', label = ESP_L(TP.prompt, lang), act = 'p:' .. p.id } } })
end
function ESPC.audHint(venue, camOn)
    local sig = venue and (venue .. tostring(camOn) .. lang) or nil
    if sig == audSig then return end
    audSig = sig
    if not venue then TriggerEvent('garden-ui:prompts', ALT_AUD, nil) return end
    local cfg = Config.Venues[venue]
    local camLabel = camOn and T('cam_exit') or (cfg.kind == 'cinema' and T('screen_cam') or T('stage_cam'))
    TriggerEvent('garden-ui:prompts', ALT_AUD, { title = ('%s · %s'):format(T('audience'), ESP_L(cfg.label, lang)), alt = true, items = {
        { key = '1', label = camLabel, act = 'cam:' .. venue },
    } })
end
local function pointById(id) for _, p in ipairs(Points()) do if p.id == id then return p end end end
AddEventHandler('garden-ui:choose', function(id, act)
    if (id ~= ALT_PT and id ~= ALT_AUD) or ESPC.uiOpen or type(act) ~= 'string' then return end
    local pid = tonumber(act:match('^p:(%d+)$'))
    if pid then
        local p = pointById(pid)
        if not p then return end
        CreateThread(function()
            if p.kind == 'porta' then ESPC.enter(pid)
            elseif p.kind == 'saida' then ESPC.exit(pid)
            elseif p.kind == 'poltrona' then lib.callback.await('esp:drop', false, pid)
            else ESPC.openMini(pid) end
        end)
        return
    end
    local venue = act:match('^cam:(%w+)$')
    if venue then ESPC.toggleStageCam(venue) end
end)
CreateThread(function()
    while true do
        local sleep = 800
        local ped = PlayerPedId()
        local pc = GetEntityCoords(ped)
        local best, bd
        if not ESPC.uiOpen and not busy and not IsEntityDead(ped) then
            for _, p in ipairs(Points()) do
                if p.kind ~= 'plateia' then
                    local d = #(pc - vector3(p.x, p.y, p.z))
                    if d < 12.0 then sleep = 250 end
                    if d <= Config.InteractDist and (not bd or d < bd) and visible(p) then best, bd = p, d end
                end
            end
        end
        pointHint(best)
        Wait(sleep)
    end
end)

-- ---------------------------------------------------------------- plateia: assistir / audience: watching
local checked, warned = {}, {}
local function stopLocal(venue)
    if not ESPC.playing[venue] then return end
    ESPC.playing[venue] = nil
    if Config.Venues[venue].kind == 'theatre' then ESPC.stopTheatre() else ESPC.stopFilm() end
    ESPC.stopStageCam(venue)
end
ESPC.stopLocal = stopLocal
local function startLocal(venue, cur)
    if ESPC.playing[venue] then return end
    ESPC.playing[venue] = { id = cur.id, show = cur.show }
    local function done(finished)
        if ESPC.playing[venue] and ESPC.playing[venue].id == cur.id then ESPC.playing[venue] = nil end
        ESPC.stopStageCam(venue)
        if finished then TriggerServerEvent('esp:clientEnded', venue, cur.id) end
    end
    if Config.Venues[venue].kind == 'theatre' then ESPC.playTheatre(cur.show, done, cur.outcome) else ESPC.playFilm(venue, cur.show, done) end
end
CreateThread(function()
    while true do
        local sleep = 1000
        local pc = GetEntityCoords(PlayerPedId())
        local aud
        for venue, st in pairs(V()) do
            local cur = st.cur
            local inside = ESPC.inZone(venue, pc)
            if inside then sleep = 500 end
            if cur and cur.state == 'live' and inside and not ESPC.playing[venue] and (checked[cur.id] or 0) < GetGameTimer() then
                checked[cur.id] = GetGameTimer() + 6000
                local r = lib.callback.await('esp:canWatch', false, venue)
                if r and r.ok then startLocal(venue, cur)
                elseif r and r.need and not warned[cur.id] then warned[cur.id] = true ESPC.notify(T('need_ticket'), 'inform') end
            end
            if ESPC.playing[venue] and ESPC.distZone(venue, pc) > Config.Session.LeaveDist then stopLocal(venue) end
            if ESPC.playing[venue] and inside then aud = venue end
        end
        ESPC.audHint(aud, aud and ESPC.camVenue == aud)
        Wait(sleep)
    end
end)
RegisterNetEvent('esp:live', function(venue, cur) if ESPC.inZone(venue) then checked[cur.id] = 0 end end)
RegisterNetEvent('esp:ended', function(_, id) checked[id], warned[id] = nil, nil SetTimeout(1500, ESPC.refreshTickets) end)

-- ---------------------------------------------------------------- faixa da sessão / session chip
local chipSig
CreateThread(function()
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        local chip
        for venue, st in pairs(V()) do
            local cur = st.cur
            if not chip and cur and (cur.state == 'wait' or cur.state == 'live') then
                local mine = ESPC.hasTicket(cur.id)
                if mine or ESPC.distZone(venue, pc) < 35.0 or ESPC.playing[venue] then
                    local title = cur.show
                    for _, s in ipairs(Config.Venues[venue].kind == 'theatre' and Config.Theatre.Shows or Config.Cinema.Shows) do if s.id == cur.show then title = ESP_L(s.title, lang) end end
                    chip = { venue = venue, show = cur.show, state = cur.state, left = cur.state == 'wait' and math.max(0, (cur.at or 0) - ESPC.clock()) or nil,
                        mine = mine, watching = ESPC.playing[venue] ~= nil, title = title, place = ESP_L(Config.Venues[venue].label, lang), kind = Config.Venues[venue].kind }
                end
            end
        end
        local sig = chip and json.encode(chip) or 'none'
        if sig ~= chipSig then chipSig = sig send('chip', chip or false) end
        Wait(1000)
    end
end)

-- ---------------------------------------------------------------- comer e beber / eat and drink
local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
RegisterNetEvent('esp:consume', function(_, anim, hunger, thirst)
    local ped = PlayerPedId()
    local dict, clip, prop = 'mech_inventory@eating@multi_bite@sphere_d8-2_sandwich', 'quick_left_hand', 'p_bread05x'
    if anim == 'drink' then dict, clip, prop = 'mech_inventory@drinking@coffee', 'action', 'p_bottlebeer01x' end
    if DoesAnimDictExist(dict) then
        RequestAnimDict(dict)
        local t = GetGameTimer() + 2000
        while not HasAnimDictLoaded(dict) and GetGameTimer() < t do Wait(10) end
        local obj
        local h = loadModel(prop)
        if h then
            obj = CreateObject(h, GetEntityCoords(ped), true, true, false, false, true)
            AttachEntityToEntity(obj, ped, GetEntityBoneIndexByName(ped, 'SKEL_L_Hand'), 0.08, 0.0, -0.05, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
            SetModelAsNoLongerNeeded(h)
        end
        TaskPlayAnim(ped, dict, clip, 8.0, -8.0, 2600, 31, 0.0, false, false, false)
        Wait(2600)
        if obj and DoesEntityExist(obj) then DeleteEntity(obj) end
    end
    if (hunger or 0) ~= 0 then TriggerEvent('hud:client:UpdateHunger', clamp((LocalPlayer.state.hunger or 0) + hunger, 0, 100)) end
    if (thirst or 0) ~= 0 then TriggerEvent('hud:client:UpdateThirst', clamp((LocalPlayer.state.thirst or 0) + thirst, 0, 100)) end
end)

-- ---------------------------------------------------------------- painel da staff / staff panel
RegisterNetEvent('esp:openAdmin', function()
    local d = lib.callback.await('esp:admin', false)
    if not d then return end
    catalog()
    send('admin', { d = d })
    focus(true)
end)
-- ---------------------------------------------------------------- marcar com prévia / place with preview
--  Câmera livre + o modelo de verdade transparente (client/freeplace.lua). Roda gira, R/F altura, clique confirma.
local function placeWithPreview(act, data, mode)
    local kind, start = data.kind, nil
    if act ~= 'pointAdd' then
        for _, p in ipairs(Points()) do
            if tostring(p.id) == tostring(data.id) then kind, start, mode = p.kind, p, p.mode break end
        end
        if act == 'pointTarget' and start then start = start.tx and { x = start.tx, y = start.ty, z = start.tz, h = start.th } or start end
    end
    local TP = Config.PointTypes[kind] or {}
    local model, isPed
    if act == 'pointTarget' then model, isPed = GetEntityModel(PlayerPedId()), true
    elseif mode == 'npc' then
        if TP.prop then model = TP.prop elseif TP.npc and TP.npc ~= '' then model, isPed = TP.npc, true end
    end
    local label = type(TP.label) == 'table' and (TP.label[lang] or TP.label.pt) or tostring(kind or '')
    send('gardenPlace', true)
    SetNuiFocus(false, false)
    local r = GardenFreePlace({ en = lang == 'en', title = label, model = model, ped = isPed, start = start })
    send('gardenPlace', false)
    SetNuiFocus(true, true)
    return r
end
RegisterNUICallback('adminAct', function(d, cb)
    d = d or {}
    d.data = d.data or {}
    if d.act == 'pointAdd' or d.act == 'pointMove' or d.act == 'pointTarget' then
        local pos = placeWithPreview(d.act, d.data, (d.data.mode == 'npc' and Config.PointTypes[d.data.kind] and (Config.PointTypes[d.data.kind].npc or '') ~= '') and 'npc' or 'ponto')
        if not pos then cb({}) return end
        d.data.pos = pos
    end
    cb(lib.callback.await('esp:adminAct', false, d.act, d.data) or {})
end)
RegisterNUICallback('adminGoto', function(d, cb)
    cb(1)
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if x and y and z then focus(false) SetEntityCoords(PlayerPedId(), x, y, z, false, false, false, false) end
end)

-- ---------------------------------------------------------------- limpeza / cleanup
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if ESPC.uiOpen then SetNuiFocus(false, false) end
    for venue in pairs(ESPC.playing) do stopLocal(venue) end
    resetClerks()
    clearBlips()
    DoScreenFadeIn(0)
    TriggerEvent('garden-ui:prompts', ALT_PT, nil)
    TriggerEvent('garden-ui:prompts', ALT_AUD, nil)
end)
