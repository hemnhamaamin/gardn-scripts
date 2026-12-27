-- ============================================================================
--  Garden Cozinha · cliente (estações, cozinha, fornecedor, comer e beber)
-- ============================================================================
GCZ = GCZ or {}
GCZ.Stations, GCZ.Suppliers, GCZ.Places = {}, {}, {}
GCZ.uiOpen, GCZ.placing, GCZ.cooking = false, false, false

local lang = Config.Language
do local k = GetResourceKvpString('gcz_lang') if k == 'pt' or k == 'en' then lang = k end end
function GCZ.lang() return lang end
function GCZ.T(key, ...) return GCZ_T(key, lang, ...) end
local function title() return lang == 'en' and 'Kitchen' or 'Cozinha' end

function GCZ.notify(msg, kind)
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:notify', { title = title(), description = msg, type = kind or 'info' })
    else
        SendNUIMessage({ action = 'toast', msg = msg, kind = kind or 'info' })
    end
end
RegisterNetEvent('gcz:toast', function(msg, kind) GCZ.notify(msg, kind) end)

-- botões de interação (lista na lateral do Garden-UI)
local hintSig = nil
function GCZ.hint(items, head)
    local sig = items and json.encode(items) .. (head or '') or nil
    if sig == hintSig then return end
    hintSig = sig
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:prompts', 'gardencozinha', items and { title = head or title(), items = items, alt = true } or nil)
    else
        SendNUIMessage({ action = 'hint', show = items ~= nil, items = items, title = head })
    end
end

-- ---------------------------------------------------------------------------
-- telas
-- ---------------------------------------------------------------------------
function GCZ.open(view, data)
    GCZ.uiOpen = true
    GCZ.hint(nil)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', view = view, data = data, lang = lang, img = Config.ImagePath })
end
-- ---------------------------------------------------------------------------
-- cena da cozinha: câmera no prato, comida girando com luz quente, HUD escondida
-- ---------------------------------------------------------------------------
local K3 = { cam = nil, obj = nil, spin = 0.0, spot = nil, model = nil }
local function k3Drop() if K3.obj and DoesEntityExist(K3.obj) then DeleteObject(K3.obj) end K3.obj = nil end
function GCZ.sceneStart(st)
    local S = Config.Scene or {}
    if S.Cam == false or not st then return false end
    local p = st.prev
    if not (p and tonumber(p.x)) then p = { x = st.x, y = st.y, z = st.z + (S.TopUp or 0.95), h = st.h or 0.0 } end
    K3.spot = p
    local me = GetEntityCoords(PlayerPedId())
    local dx, dy = me.x - p.x, me.y - p.y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.05 then local hh = math.rad(p.h or 0.0) dx, dy, len = -math.sin(hh), math.cos(hh), 1.0 end
    dx, dy = dx / len, dy / len
    local dist = S.Dist or 0.9
    if K3.cam then DestroyCam(K3.cam, false) end
    K3.cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', p.x + dx * dist, p.y + dy * dist, p.z + (S.Height or 0.35), 0.0, 0.0, 0.0, S.Fov or 42.0, false, 0)
    PointCamAtCoord(K3.cam, p.x, p.y, p.z + (S.Look or 0.12))
    SetCamActive(K3.cam, true)
    RenderScriptCams(true, true, 700, true, true)
    LocalPlayer.state:set('gardenHideHud', true, false)
    return true
end
function GCZ.sceneModel(model)
    if not K3.spot then return end
    if model == K3.model and K3.obj and DoesEntityExist(K3.obj) then return end
    k3Drop()
    K3.model = model
    if type(model) ~= 'string' or model == '' then return end
    local h = joaat(model)
    if not IsModelValid(h) then return end
    RequestModel(h)
    local t = GetGameTimer() + 3000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    if not HasModelLoaded(h) or K3.model ~= model or not K3.spot then return end
    local p = K3.spot
    local mn, mx = GetModelDimensions(h)
    K3.at = { x = p.x, y = p.y, z = p.z + ((Config.Scene or {}).Lift or 0.02), ox = (mn.x + mx.x) / 2.0, oy = (mn.y + mx.y) / 2.0 }
    K3.obj = CreateObjectNoOffset(h, p.x, p.y, K3.at.z, false, false, false)
    SetEntityCollision(K3.obj, false, false)
    FreezeEntityPosition(K3.obj, true)
    SetModelAsNoLongerNeeded(h)
end
function GCZ.sceneStop()
    k3Drop()
    K3.model, K3.spot = nil, nil
    if K3.cam then RenderScriptCams(false, true, 500, true, true) DestroyCam(K3.cam, false) K3.cam = nil
        LocalPlayer.state:set('gardenHideHud', false, false) end
end
CreateThread(function()
    while true do
        if K3.obj and DoesEntityExist(K3.obj) then
            local S = Config.Scene or {}
            K3.spin = (K3.spin + (S.Spin or 18.0) * GetFrameTime()) % 360.0
            SetEntityHeading(K3.obj, K3.spin)
            local a = K3.at   -- gira em volta do meio do modelo (origem de muitos props fica num canto)
            if a then
                local r = math.rad(K3.spin)
                local c, s = math.cos(r), math.sin(r)
                SetEntityCoordsNoOffset(K3.obj, a.x - (a.ox * c - a.oy * s), a.y - (a.ox * s + a.oy * c), a.z, false, false, false)
            end
            local Lt = S.Light
            if Lt and Lt.On then
                local c = GetEntityCoords(K3.obj)
                DrawLightWithRange(c.x, c.y, c.z + Lt.Up, Lt.R, Lt.G, Lt.B, Lt.Range, Lt.Power)
            end
            Wait(0)
        else
            Wait(300)
        end
    end
end)
AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then GCZ.sceneStop() end end)
RegisterNUICallback('k3d', function(d, cb) cb('ok') GCZ.sceneModel(d and d.model) end)

function GCZ.close()
    GCZ.sceneStop()
    if Garden3D then Garden3D.done() end
    GCZ.uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if GCZ.onClose then local f = GCZ.onClose GCZ.onClose = nil f() end
end
RegisterNUICallback('close', function(_, cb) GCZ.close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then
        lang = d.lang
        SetResourceKvp('gcz_lang', lang)
        TriggerServerEvent('gcz:lang', lang)
    end
    cb('ok')
end)

-- ---------------------------------------------------------------------------
-- utilidades
-- ---------------------------------------------------------------------------
local function loadModel(h)
    if type(h) == 'string' then h = joaat(h) end
    if not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h) and h or nil
end
GCZ.loadModel = loadModel

local function anim(ped, dict, name, flag, dur)
    if not dict or not DoesAnimDictExist(dict) then return false end
    RequestAnimDict(dict)
    local limit = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < limit do Wait(10) end
    if not HasAnimDictLoaded(dict) then return false end
    TaskPlayAnim(ped, dict, name, 8.0, -8.0, dur or -1, flag or 1, 0, false, false, false)
    return true
end

-- ---------------------------------------------------------------------------
-- estações, fornecedores e estabelecimentos (sincronizados)
-- ---------------------------------------------------------------------------
local StProps, SupPeds, Blips = {}, {}, {}

local function clearBlips()
    for k, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end Blips[k] = nil end
end
local function blip(key, sprite, x, y, z, name)
    local b = BlipAddForCoords(1664425300, x + 0.0, y + 0.0, z + 0.0)
    SetBlipSprite(b, joaat(sprite), true)
    SetBlipScale(b, 0.85)
    BlipAddModifier(b, joaat('BLIP_MODIFIER_MP_COLOR_32'))
    Citizen.InvokeNative(0x9CB1A1623062F402, b, name)
    if GetResourceState('Garden-Chaves') == 'started' then b = exports['Garden-Chaves']:track(b, key, { name = name, sprite = sprite, x = x, y = y, z = z }) end
    Blips[key] = b
end
function GCZ.rebuildBlips()
    clearBlips()
    for id, p in pairs(GCZ.Places) do
        if p.blip ~= false and p.x then
            local k = Config.PlaceKinds[p.kind] or {}
            blip('p' .. id, k.blip or 'blip_shop_store', p.x, p.y, p.z, p.name)
        end
    end
    for id, s in pairs(GCZ.Suppliers) do
        if s.blip ~= false then blip('s' .. id, Config.Supplier.Blip, s.x, s.y, s.z, (s.name and s.name ~= '') and s.name or GCZ_L(Config.Supplier.BlipName, lang)) end
    end
end

local function delProp(id) if StProps[id] and DoesEntityExist(StProps[id]) then DeleteObject(StProps[id]) end StProps[id] = nil end
local function delPed(id) if SupPeds[id] and DoesEntityExist(SupPeds[id]) then DeletePed(SupPeds[id]) end SupPeds[id] = nil end

-- Garden-Imobiliaria: casas que usam o mesmo interior ficam em espaços separados; o fogareiro
-- de uma casa só aparece para quem está dentro dela (statebag imvHouse do jogador)
local RawStations = {}
local function inMyHouse(s) return s.house == nil or s.house == LocalPlayer.state.imvHouse end
RegisterNetEvent('gcz:stations', function(list)
    RawStations = list or {}
    local seen = {}
    for _, s in ipairs(RawStations) do if inMyHouse(s) then
        local old = GCZ.Stations[s.id]
        if old and (old.prop ~= s.prop or old.x ~= s.x or old.y ~= s.y or old.h ~= s.h) then delProp(s.id) end
        GCZ.Stations[s.id] = s
        seen[s.id] = true
    end end
    for id in pairs(GCZ.Stations) do if not seen[id] then GCZ.Stations[id] = nil delProp(id) end end
end)
AddStateBagChangeHandler('imvHouse', ('player:%s'):format(GetPlayerServerId(PlayerId())), function()
    SetTimeout(200, function() TriggerEvent('gcz:stations', RawStations) end)
end)
RegisterNetEvent('gcz:suppliers', function(list)
    for id in pairs(SupPeds) do delPed(id) end
    GCZ.Suppliers = {}
    for _, s in ipairs(list or {}) do GCZ.Suppliers[s.id] = s end
    GCZ.rebuildBlips()
end)
RegisterNetEvent('gcz:places', function(list)
    GCZ.Places = {}
    for _, p in ipairs(list or {}) do GCZ.Places[p.id] = p end
    GCZ.rebuildBlips()
end)

local function init()
    local r = lib.callback.await('gcz:init', false, lang)
    if not r then return end
    GCZ.cid = r.cid
    TriggerEvent('gcz:places', r.places)
    TriggerEvent('gcz:suppliers', r.suppliers)
    TriggerEvent('gcz:stations', r.stations)
    TriggerEvent('gcz:points', r.points)
end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() Wait(1500) init() end)
AddEventHandler('onResourceStart', function(r) if r == GetCurrentResourceName() then CreateThread(function() Wait(2000) init() end) end end)
CreateThread(function() Wait(4000) if not next(GCZ.Stations) and not next(GCZ.Suppliers) then init() end end)

-- objetos das estações e NPCs só aparecem perto
CreateThread(function()
    while true do
        Wait(1500)
        local pc = GetEntityCoords(PlayerPedId())
        for id, s in pairs(GCZ.Stations) do
            local d = #(pc - vector3(s.x, s.y, s.z))
            if s.prop and s.prop ~= '' and d < 60.0 and not (StProps[id] and DoesEntityExist(StProps[id])) then
                local h = loadModel(s.prop)
                if h then
                    local o = CreateObject(h, s.x, s.y, s.z, false, false, false, false, false)
                    SetEntityHeading(o, s.h or 0.0)
                    PlaceObjectOnGroundProperly(o)
                    FreezeEntityPosition(o, true)
                    SetModelAsNoLongerNeeded(h)
                    StProps[id] = o
                end
            elseif d > 80.0 and StProps[id] then
                delProp(id)
            end
        end
        for id, s in pairs(GCZ.Suppliers) do
            local d = #(pc - vector3(s.x, s.y, s.z))
            if d < 70.0 and not (SupPeds[id] and DoesEntityExist(SupPeds[id])) then
                local h = loadModel((s.npc and s.npc ~= '') and s.npc or Config.Supplier.Npc)
                if not h then for _, m in ipairs(Config.Supplier.NpcFallback) do h = loadModel(m) if h then break end end end
                if h then
                    local okG, gz = GetGroundZFor_3dCoord(s.x, s.y, s.z + 1.0, false)
                    local ped = CreatePed(h, s.x, s.y, okG and gz or s.z, s.h or 0.0, false, false, false, false)
                    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
                    SetEntityInvincible(ped, true)
                    FreezeEntityPosition(ped, true)
                    SetBlockingOfNonTemporaryEvents(ped, true)
                    SetEntityCanBeDamaged(ped, false)
                    SetModelAsNoLongerNeeded(h)
                    SupPeds[id] = ped
                end
            elseif d > 90.0 and SupPeds[id] then
                delPed(id)
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- interação
-- ---------------------------------------------------------------------------
local stateCache = {}
local function stationState(st)
    local c = stateCache[st.id]
    if c and GetGameTimer() - c.at < 4000 then return c.v end
    local v = lib.callback.await('gcz:canUse', false, st.id)
    stateCache[st.id] = { at = GetGameTimer(), v = v }
    return v
end

local function stationTitle(st)
    if st.type == 'armario' then return GCZ_L(Config.Cabinet and Config.Cabinet.Label, lang) end
    local fd = st.kind and (Config.Furniture or {})[st.kind]
    if fd then return GCZ_L(fd.Label, lang) end
    local t = Config.StationTypes[st.type]
    local l = (st.label and st.label ~= '') and st.label or GCZ_L(t and t.label, lang)
    if st.placeName then l = l .. ' · ' .. st.placeName end
    return l
end

function GCZ.openKitchen(st)
    local d = lib.callback.await('gcz:kitchen', false, st.id)
    if not d then return end
    GCZ.station = st
    d.scene3d = GCZ.sceneStart(st) or nil
    GCZ.open('kitchen', d)
end

-- perto: só o nome aparece; ALT abre as opções (Garden-UI). Sem Garden-UI: teclas do Config.Keys
local altTarget = nil
local function runAction(act, kind, best)
    if not best then return end
    if kind == 'sup' then
        if Garden3D and Garden3D.has() then return end
        local d = lib.callback.await('gcz:shop', false, best.id)
        if d then
            GCZ.supplier = best.id
            local function items3d(x) local o = {} for _, it in ipairs(x.items or {}) do o[#o + 1] = { ref = it.item, item = it.item, label = it.label, price = it.price, image = it.image } end return o end
            -- prévia 3D (Garden-UI): abre no 3D se o fornecedor tiver local e itens com modelo
            Garden3D.open({ id = 'sup' .. best.id, title = d.name or 'Fornecedor', money = d.money, img = d.img, items = items3d(d),
                buy = function(it)
                    local before = d.cash
                    local r = lib.callback.await('gcz:buy', false, { supplier = best.id, cart = { [it.item] = 1 } })
                    if r then d.cash = r.cash end
                    return r ~= nil and before ~= nil and r.cash ~= nil and r.cash < before
                end,
                list = function()
                    local nd = lib.callback.await('gcz:shop', false, best.id)
                    if nd then d = nd end
                    GCZ.supplier = best.id
                    GCZ.open('shop', d)
                end,
                hide = function() GCZ.uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end,
                refresh = function() local nd = lib.callback.await('gcz:shop', false, best.id) if nd then d = nd return { items = items3d(nd) } end end,
            })
        end
    elseif act == 'cook' then
        GCZ.openKitchen(best)
    elseif act == 'pantry' then
        TriggerServerEvent('gcz:pantry', best.id)
    elseif act == 'pickup' then
        lib.callback.await('gcz:pickupStove', false, best.id)
        stateCache = {}
    elseif type(act) == 'string' and act:sub(1, 2) == 'f:' then   -- 04/12: cristaleira / geladeira
        lib.callback.await('gcz:furnAct', false, best.id, act:sub(3))
        stateCache = {}
    elseif act == 'cabOpen' then
        TriggerServerEvent('gcz:cabinet', best.id)
    elseif act == 'cabPickup' then
        lib.callback.await('gcz:pickupCabinet', false, best.id)
        stateCache = {}
    end
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= 'gardencozinha' or not altTarget or GCZ.uiOpen or GCZ.cooking then return end
    local t = altTarget
    GCZ.hint(nil)
    CreateThread(function() runAction(act, t.kind, t.obj) end)
end)

CreateThread(function()
    local K = Config.Keys
    while true do
        local sleep = 700
        local items, head, kind, best = nil, nil, nil, nil
        local ped = PlayerPedId()
        if not GCZ.uiOpen and not GCZ.placing and not GCZ.cooking and not IsPedInAnyVehicle(ped, false) and not IsEntityDead(ped) then
            local pc = GetEntityCoords(ped)
            local bd = 999.0
            for _, s in pairs(GCZ.Stations) do
                local d = #(pc - vector3(s.x, s.y, s.z))
                if d < 10.0 then sleep = 0 end
                if d < bd then best, bd, kind = s, d, 'st' end
            end
            for _, s in pairs(GCZ.Suppliers) do
                local d = #(pc - vector3(s.x, s.y, s.z))
                if d < 10.0 then sleep = 0 end
                if d < bd then best, bd, kind = s, d, 'sup' end
            end
            if best and bd < Config.InteractDist + (kind == 'sup' and 0.4 or 0.0) then
                if kind == 'sup' then
                    items = { { key = K.CookLabel, label = GCZ.T('h_shop'), act = 'shop' } }
                    head = (best.name and best.name ~= '') and best.name or GCZ_L(Config.Supplier.BlipName, GCZ.lang())
                else
                    local stt = stationState(best) or {}
                    items = {}
                    if stt.furn then
                        for _, o in ipairs(stt.opts or {}) do items[#items + 1] = { key = K.CookLabel, label = o.label, act = 'f:' .. o.act } end
                    elseif stt.cab then
                        if stt.can then items[#items + 1] = { key = K.CookLabel, label = GCZ.T('h_cab_open'), act = 'cabOpen' } end
                        if stt.owner or stt.admin then items[#items + 1] = { key = K.AltLabel, label = GCZ.T('h_cab_pickup'), act = 'cabPickup' } end
                    elseif stt.use then items[#items + 1] = { key = K.CookLabel, label = GCZ.T('h_cook'), act = 'cook' } end
                    if stt.pantry then items[#items + 1] = { key = K.AltLabel, label = GCZ.T('h_pantry'), act = 'pantry' } end
                    if stt.owner and not stt.furn and not stt.cab then items[#items + 1] = { key = K.AltLabel, label = GCZ.T('h_pickup'), act = 'pickup' } end
                    if #items == 0 then items = nil end
                    head = stt.title or stationTitle(best)
                end
            end
        end
        if items then
            altTarget = { kind = kind, obj = best }
            GCZ.hint(items, head)
            if not LocalPlayer.state.gardenUI then
                for _, it in ipairs(items) do
                    local ctl = it.key == K.CookLabel and K.Cook or K.Alt
                    if IsControlJustPressed(0, ctl) then GCZ.hint(nil) runAction(it.act, kind, best) Wait(300) break end
                end
            end
        else
            altTarget = nil
            GCZ.hint(nil)
        end
        Wait(sleep)
    end
end)
RegisterNetEvent('RSGCore:Client:OnJobUpdate', function() stateCache = {} end)

-- ---------------------------------------------------------------------------
-- cozinhar (os minijogos rodam na NUI)
-- ---------------------------------------------------------------------------
local cookSession = nil
local function cookAnim(step)
    local ped = PlayerPedId()
    local a = Config.StepAnims and Config.StepAnims[step]
    if not a then return end
    if a.scenario then
        ClearPedTasks(ped)
        TaskStartScenarioInPlace(ped, joaat(a.scenario), -1, true, false, false, false)
    else
        anim(ped, a.dict, a.name, 1)
    end
end

RegisterNUICallback('cookStart', function(d, cb)
    if not GCZ.station then cb({}) return end
    local r = lib.callback.await('gcz:start', false, { station = GCZ.station.id, recipe = d.recipe, batch = d.batch })
    if not r then cb({ ok = false }) return end
    cookSession = r.token
    GCZ.cooking = true
    local st = GCZ.station
    local ped = PlayerPedId()
    SetEntityHeading(ped, GetHeadingFromVector_2d(st.x - GetEntityCoords(ped).x, st.y - GetEntityCoords(ped).y))
    GCZ.onClose = function()
        if cookSession then lib.callback.await('gcz:cancel', false) cookSession = nil end
        GCZ.cooking = false
        ClearPedTasks(PlayerPedId())
    end
    cb({ ok = true, steps = r.steps, secs = r.secs, batch = r.batch })
end)

RegisterNUICallback('cookStep', function(d, cb)
    cookAnim(d.step)
    cb('ok')
end)

RegisterNUICallback('cookFinish', function(d, cb)
    local tk = cookSession
    cookSession = nil
    ClearPedTasks(PlayerPedId())
    GCZ.cooking = false
    if not tk then cb({}) return end
    local r = lib.callback.await('gcz:finish', false, tk)
    if r and r.stars and r.stars >= 3 then PlaySoundFrontend('REWARD_NEW_GUN', 'HUD_REWARD_SOUNDSET', true, 0) end
    cb(r or {})
end)

RegisterNUICallback('kitchenRefresh', function(_, cb)
    cb(GCZ.station and lib.callback.await('gcz:kitchen', false, GCZ.station.id) or {})
end)

-- ---------------------------------------------------------------------------
-- fornecedor
-- ---------------------------------------------------------------------------
RegisterNUICallback('buy', function(d, cb)
    cb(lib.callback.await('gcz:buy', false, { supplier = GCZ.supplier, cart = d.cart }) or {})
end)

-- ---------------------------------------------------------------------------
-- equipe (/equipe perto de uma estação do estabelecimento)
-- ---------------------------------------------------------------------------
local function nearestPlaceStation()
    local pc = GetEntityCoords(PlayerPedId())
    local best, bd = nil, Config.ManageDist or 40.0
    for _, s in pairs(GCZ.Stations) do
        if s.place then
            local d = #(pc - vector3(s.x, s.y, s.z))
            if d < bd then best, bd = s, d end
        end
    end
    return best
end
RegisterNetEvent('gcz:openStaff', function()
    local st = nearestPlaceStation()
    if not st then GCZ.notify(GCZ.T('far'), 'error') return end
    local d = lib.callback.await('gcz:manage', false, st.id)
    if not d then return end
    GCZ.staffStation = st.id
    GCZ.open('manage', d)
end)
RegisterNUICallback('staffAdd', function(d, cb) cb(lib.callback.await('gcz:staffAdd', false, { station = GCZ.staffStation, target = d.target }) or {}) end)
RegisterNUICallback('staffRemove', function(d, cb) cb(lib.callback.await('gcz:staffRemove', false, { station = GCZ.staffStation, cid = d.cid }) or {}) end)

-- ---------------------------------------------------------------------------
-- fogareiro de casa
-- ---------------------------------------------------------------------------
-- 04/12: armário de cozinha · só marca o ponto (sem objeto)
RegisterNetEvent('gcz:placeCabinet', function()
    if GCZ.placing or GCZ.uiOpen then return end
    GCZ.placeMode('stove', { props = {}, titleKey = 'place_cabinet' }, function(pos)
        if pos then lib.callback.await('gcz:placeCabinet', false, pos) end
    end)
end)
-- 04/12: cristaleira e geladeiras · G troca o modelo (o último é só o ponto)
RegisterNetEvent('gcz:placeFurn', function(kind)
    local fd = (Config.Furniture or {})[kind]
    if not fd or GCZ.placing or GCZ.uiOpen then return end
    GCZ.placeMode('stove', { props = fd.Props or { '' }, titleKey = fd.Fridge and 'place_fridge' or 'place_china' }, function(pos)
        if pos then lib.callback.await('gcz:placeFurn', false, kind, pos) stateCache = {} end
    end)
end)
RegisterNetEvent('gcz:placeStove', function()
    if GCZ.placing or GCZ.uiOpen then return end
    GCZ.placeMode('stove', { props = Config.HomeStove.Props }, function(pos)
        lib.callback.await('gcz:placeStove', false, pos)
    end)
end)

-- ---------------------------------------------------------------------------
-- comer e beber
-- ---------------------------------------------------------------------------
local busy = false
local function makeProp(ped, model)
    local m = loadModel(model)
    if not m then return nil end
    local c = GetEntityCoords(ped)
    local obj = CreateObject(m, c.x, c.y, c.z + 0.2, true, true, false, false, true)
    SetModelAsNoLongerNeeded(m)
    return obj
end
local function holdProp(ped, model, bone, x, y, z, rx, ry, rz)
    local obj = makeProp(ped, model)
    if obj then AttachEntityToEntity(obj, ped, GetEntityBoneIndexByName(ped, bone), x, y, z, rx, ry, rz, true, true, false, true, 1, true) end
    return obj
end
local function waitInteraction(ped, maxMs)
    Wait(500)
    local limit = GetGameTimer() + (maxMs or 12000)
    while GetGameTimer() < limit do
        local st = Citizen.InvokeNative(0x6AA3DCA2C6F5EB6D, ped)
        if not st or st == 0 or st == -1318807663 or IsEntityDead(ped) then break end
        Wait(200)
    end
end

local EAT = {}
EAT.eat = function(ped)
    local o = holdProp(ped, 'p_bread_14_ab_s_a', 'SKEL_L_Finger01', 0.04, -0.03, -0.01, 0.0, 19.0, 46.0)
    anim(ped, 'mech_inventory@eating@multi_bite@sphere_d8-2_sandwich', 'quick_left_hand', 31)
    return 5000, { o }
end
EAT.canned = function(ped)
    local o = holdProp(ped, 's_canrigapricots01x', 'SKEL_L_Finger00', 0.10, -0.03, 0.02, 20.0, -70.0, -20.0)
    if not IsPedOnMount(ped) and not IsPedInAnyVehicle(ped, false) then
        anim(ped, 'mech_inventory@eating@canned_food@cylinder@d8-2_h10-5', 'left_hand', 31)
    else
        TaskItemInteraction(ped, 0, joaat('EAT_CANNED_FOOD_CYLINDER@D8-2_H10-5_QUICK_LEFT'), true, 0, 0)
    end
    return 2800, { o }
end
EAT.drink = function(ped)
    local o = holdProp(ped, 'p_bottlebeer01a', 'PH_R_HAND', 0.0, 0.0, 0.04, 0.0, 0.0, 0.0)
    if not IsPedOnMount(ped) and not IsPedInAnyVehicle(ped, false) then
        local dict = 'mech_inventory@drinking@bottle_cylinder_d1-3_h30-5_neck_a13_b2-5'
        anim(ped, dict, 'uncork', 31, 500)
        Wait(500)
        anim(ped, dict, 'chug_a', 31)
        return 4500, { o }
    end
    TaskItemInteraction_2(ped, 1737033966, o, joaat('p_bottleJD01x_ph_r_hand'), joaat('DRINK_Bottle_Cylinder_d1-55_H18_Neck_A8_B1-8_QUICK_RIGHT_HAND'), true, 0, 0)
    return 4000, { o }
end
EAT.stew = function(ped)
    local bowl = makeProp(ped, 'p_bowl04x_stew')
    local spoon = makeProp(ped, 'p_spoon01x')
    if not bowl or not spoon then return 0, { bowl, spoon } end
    Citizen.InvokeNative(0x669655FFB29EF1A9, bowl, 0, 'Stew_Fill', 1.0)
    Citizen.InvokeNative(0xCAAF2BCCFEF37F77, bowl, 20)
    Citizen.InvokeNative(0xCAAF2BCCFEF37F77, spoon, 82)
    TaskItemInteraction_2(ped, 599184882, bowl, joaat('p_bowl04x_stew_ph_l_hand'), -583731576, 1, 0, 0.0)
    TaskItemInteraction_2(ped, 599184882, spoon, joaat('p_spoon01x_ph_r_hand'), -583731576, 1, 0, 0.0)
    Citizen.InvokeNative(0xB35370D5353995CB, ped, -583731576, 1.0)
    waitInteraction(ped, 15000)
    return 0, { bowl, spoon }
end
EAT.hotdrink = function(ped)
    local mug = makeProp(ped, 'P_MUGCOFFEE01X')
    if not mug then return 0, {} end
    Citizen.InvokeNative(0x669655FFB29EF1A9, mug, 0, 'CTRL_cupFill', 1.0)
    TaskItemInteraction_2(ped, joaat('CONSUMABLE_COFFEE'), mug, joaat('P_MUGCOFFEE01X_PH_R_HAND'), joaat('DRINK_COFFEE_HOLD'), 1, 0, -1)
    return 5000, { mug }
end

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
local drunkUntil, drunkLevel = 0, 0
local function applyEffects(u, mult)
    local ped = PlayerPedId()
    local function m(v) return math.floor((v or 0) * mult + 0.5) end
    if (u.hunger or 0) ~= 0 then TriggerEvent('hud:client:UpdateHunger', clamp((LocalPlayer.state.hunger or 0) + m(u.hunger), 0, 100)) end
    if (u.thirst or 0) ~= 0 then TriggerEvent('hud:client:UpdateThirst', clamp((LocalPlayer.state.thirst or 0) + m(u.thirst), 0, 100)) end
    local stress = m(u.stress)
    if stress > 0 then TriggerEvent('hud:client:RelieveStress', stress) elseif stress < 0 then TriggerEvent('hud:client:GainStress', -stress) end
    if (u.health or 0) ~= 0 then
        local max = GetEntityMaxHealth(ped)
        SetEntityHealth(ped, clamp(GetEntityHealth(ped) + math.floor(max * m(u.health) / 100), 1, max), 0)
        SetAttributeCoreValue(ped, 0, clamp(GetAttributeCoreValue(ped, 0) + m(u.health), 0, 100))
    end
    if (u.stamina or 0) ~= 0 then SetAttributeCoreValue(ped, 1, clamp(GetAttributeCoreValue(ped, 1) + m(u.stamina), 0, 100)) end
    if (u.drunk or 0) > 0 then
        drunkLevel = math.min(Config.Drunk.Max, drunkLevel + u.drunk)
        drunkUntil = GetGameTimer() + drunkLevel * Config.Drunk.PerLevel * 1000
        GCZ.notify(GCZ.T('drunk'), 'info')
    end
end

-- embriaguez: câmera balança e anda torto
CreateThread(function()
    local on = false
    while true do
        Wait(1000)
        local ped = PlayerPedId()
        if GetGameTimer() < drunkUntil then
            local amp = math.min(1.0, 0.25 + drunkLevel * 0.1)
            if not on then ShakeGameplayCam(Config.Drunk.Shake, amp) on = true else SetGameplayCamShakeAmplitude(amp) end
            pcall(Citizen.InvokeNative, 0x406CCF555B04FAD3, ped, true, drunkLevel >= 4 and 1.0 or 0.5)   -- _SET_PED_DRUNKNESS
        elseif on then
            on = false
            drunkLevel = 0
            StopGameplayCamShaking(true)
            pcall(Citizen.InvokeNative, 0x406CCF555B04FAD3, ped, false, 0.0)
        end
    end
end)

RegisterNetEvent('gcz:consume', function(name, use, fresh)
    if GetInvokingResource() or busy or type(use) ~= 'table' then return end
    local ped = PlayerPedId()
    if IsEntityDead(ped) then return end
    busy = true
    LocalPlayer.state:set('inv_busy', true, true)
    SetCurrentPedWeapon(ped, joaat('WEAPON_UNARMED'), true)
    local fn = EAT[use.anim or 'eat'] or EAT.eat
    local ok, wait, objs = pcall(fn, ped)
    if not ok then wait, objs = 0, {} end
    if wait and wait > 0 then Wait(wait) end
    ClearPedTasks(ped)
    for _, o in pairs(objs or {}) do if o and DoesEntityExist(o) then DetachEntity(o, true, true) DeleteObject(o) end end
    -- validade: comida velha alimenta menos; estragada faz mal
    fresh = tonumber(fresh) or 100
    if fresh < 15 then
        applyEffects({ hunger = 5, stress = -15, health = -5 }, 1.0)
        GCZ.notify(GCZ.T('spoiled'), 'error')
    else
        applyEffects(use, fresh >= 60 and 1.0 or 0.6 + fresh / 150)
    end
    LocalPlayer.state:set('inv_busy', false, true)
    busy = false
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    for id in pairs(StProps) do delProp(id) end
    for id in pairs(SupPeds) do delPed(id) end
    clearBlips()
    if GCZ.uiOpen then SetNuiFocus(false, false) end
    if LocalPlayer.state.gardenUI then TriggerEvent('garden-ui:prompts', 'gardencozinha', nil) end
end)

-- ---------------------------------------------------------------------------
-- Garden: barra padrão de trabalho (Garden-UI) — só a barra e o texto, acima do HUD.
-- O boneco fica parado na animação, a câmera fica livre; X cancela.
-- ---------------------------------------------------------------------------
RegisterNUICallback('gardenWork', function(d, cb)
    d = type(d) == 'table' and d or {}
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    local ok = exports.ox_lib:progressBar({
        duration = math.max(500, math.floor(tonumber(d.ms) or 1000)),
        label = tostring(d.label or ''),
        canCancel = true,
        disable = { move = true, sprint = true, car = true, combat = true },
    })
    if d.refocus then SetNuiFocus(true, true) end
    cb(ok == true)
end)
