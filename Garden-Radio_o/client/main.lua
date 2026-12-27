-- 29/11: o RedM não tem SetNewWaypoint (dava erro "attempt to call a nil value"): marca a linha do GPS até o ponto
local SetNewWaypoint = SetNewWaypoint or function(x, y, z)
    pcall(function()
        Citizen.InvokeNative(0x6563C0B1E1E6C1CE)                                          -- limpa a rota anterior
        Citizen.InvokeNative(0x3D3D15AF7BCAAF83, joaat('COLOR_WHITE'), true, true)          -- START_GPS_MULTI_ROUTE
        Citizen.InvokeNative(0x64C59DD6834FA942, x + 0.0, y + 0.0, (z or 0.0) + 0.0, false) -- ADD_POINT_TO_GPS_MULTI_ROUTE
        Citizen.InvokeNative(0x4426D65E029A4DC0, true)                                    -- SET_GPS_MULTI_ROUTE_RENDER
    end)
end
-- ============================================================================
--  Garden Rádio · cliente (base: telas, ALT, pontos, sinal, luzes das antenas)
-- ============================================================================
local RSGCore = GardenCore
AddEventHandler('RSGCore:Client:UpdateObject', function() RSGCore = GardenCore end) -- Garden: enxerga itens criados por outros scripts (nome do item, não o de spawn)
GRD = GRD or {}
GRD.Points, GRD.Radios, GRD.admin, GRD.cid = {}, {}, false, nil
GRD.uiOpen, GRD.busy, GRD.shift = false, false, false
GRD.station = { name = Config.StationName, music = false, ver = 1, tracks = {}, epoch = 0 }

local lang = Config.Language
do local k = GetResourceKvpString('grd_lang') if k == 'pt' or k == 'en' then lang = k end end
function GRD.lang() return lang end
function GRD.T(key, ...) return GRD_T(key, lang, ...) end
function GRD.en() return lang == 'en' end

function GRD.notify(msg, kind)
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:notify', { title = GRD.station.name or 'Rádio', description = msg, type = kind or 'info' })
    else
        SendNUIMessage({ action = 'toast', msg = msg, kind = kind or 'info' })
    end
end
RegisterNetEvent('grd:toast', function(msg, kind) GRD.notify(msg, kind) end)

function GRD.has(name)
    local pd = RSGCore.Functions.GetPlayerData()
    for _, v in pairs(pd and pd.items or {}) do if v and v.name == name and (v.amount or 1) > 0 then return true end end
    return false
end

-- hora do servidor
local nowBase, nowAt = 0, 0
function GRD.serverTime() return nowBase + (GetGameTimer() - nowAt) / 1000.0 end
local function setNow(t) if t then nowBase, nowAt = t, GetGameTimer() end end
CreateThread(function()
    while true do
        Wait(120000)
        setNow(lib.callback.await('grd:now', false))
    end
end)

-- ---------------------------------------------------------------------------
-- telas
-- ---------------------------------------------------------------------------
function GRD.open(view, data, keepInput)
    GRD.uiOpen = true
    GRD.prompt(nil)
    SetNuiFocus(true, not keepInput)
    SendNUIMessage({ action = 'open', view = view, data = data, lang = lang })
end
function GRD.close()
    GRD.uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if GRD.onClose then local f = GRD.onClose GRD.onClose = nil f() end
end
RegisterNUICallback('close', function(_, cb) GRD.close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('grd_lang', lang) TriggerServerEvent('grd:lang', lang) end
    cb('ok')
end)

-- ---------------------------------------------------------------------------
-- ALT: perto aparece só o NOME; segurando ALT aparecem as opções (Garden-UI)
-- ---------------------------------------------------------------------------
local promptSig, promptActs = nil, {}
function GRD.prompt(title, opts)
    if not title then
        promptActs = {}
        if promptSig then promptSig = nil
            if LocalPlayer.state.gardenUI then TriggerEvent('garden-ui:prompts', 'gardenradio', nil) else SendNUIMessage({ action = 'hint', show = false }) end
        end
        return
    end
    local sig = title
    local items = {}
    promptActs = {}
    for i, o in ipairs(opts or {}) do
        sig = sig .. '|' .. o[1]
        promptActs['o' .. i] = o[2]
        items[#items + 1] = { key = tostring(i), label = o[1], act = 'o' .. i }
    end
    if sig == promptSig then return end
    promptSig = sig
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:prompts', 'gardenradio', { title = title, alt = true, items = items })
    else
        SendNUIMessage({ action = 'hint', show = true, key = Config.Keys.InteractLabel, text = title .. (items[1] and (' · ' .. items[1].label) or '') })
    end
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= 'gardenradio' or GRD.uiOpen or GRD.busy then return end
    local f = promptActs[act]
    if f then GRD.prompt(nil) CreateThread(f) end
end)

-- quem quiser mostrar algo no ALT registra aqui: fn() -> dist, title, { {label, fn}, ... }
GRD.Providers = {}
function GRD.provide(fn) GRD.Providers[#GRD.Providers + 1] = fn end
CreateThread(function()
    while true do
        local sleep = 350
        if not GRD.uiOpen and not GRD.busy and not GRD.placing then
            local best, bd, bt, bo = nil, 999.0, nil, nil
            for _, fn in ipairs(GRD.Providers) do
                local ok, d, t, o = pcall(fn)
                if ok and d and d < bd then best, bd, bt, bo = fn, d, t, o end
            end
            if best then
                GRD.prompt(bt, bo)
                sleep = 0
                if not LocalPlayer.state.gardenUI and IsControlJustPressed(0, Config.Keys.Interact) and bo and bo[1] then
                    GRD.prompt(nil)
                    CreateThread(bo[1][2])
                    Wait(400)
                end
            else
                GRD.prompt(nil)
            end
        elseif promptSig and (GRD.uiOpen or GRD.busy or GRD.placing) then
            GRD.prompt(nil)
        end
        Wait(sleep)
    end
end)

-- ---------------------------------------------------------------------------
-- modelos (o seu primeiro; se não existir, o próximo da lista)
-- ---------------------------------------------------------------------------
function GRD.loadModel(h)
    if type(h) == 'string' then h = joaat(h) end
    if not IsModelInCdimage(h) then return false end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h)
end
local modelCache = {}
function GRD.modelFor(kind, custom)
    if custom and custom ~= '' and IsModelInCdimage(joaat(custom)) then return joaat(custom) end
    if modelCache[kind] ~= nil then return modelCache[kind] or nil end
    for _, m in ipairs(Config.Models[kind] or {}) do
        if IsModelInCdimage(joaat(m)) then modelCache[kind] = joaat(m) return modelCache[kind] end
    end
    modelCache[kind] = false
    return nil
end

-- ajuste do prop (Config.Props) pelo modelo que está sendo usado
local fitByHash = {}
for name, f in pairs(Config.Props or {}) do fitByHash[joaat(name)] = f end
local noFit = {}
function GRD.fitModel(hash) return (hash and fitByHash[hash]) or noFit end
function GRD.fit(kind, custom) return GRD.fitModel(GRD.modelFor(kind, custom)) end

-- ---------------------------------------------------------------------------
-- sinal (mesma regra do servidor): antena viva cobrindo o lugar
-- ---------------------------------------------------------------------------
function GRD.signal(x, y)
    local best, any = -1, false
    for _, p in pairs(GRD.Points) do
        if p.type == 'antena' then
            any = true
            if #(vector2(x, y) - vector2(p.x, p.y)) <= (p.radius or Config.Antenna.Radius) and (p.health or 0) > best then best = p.health or 0 end
        end
    end
    if not any then return 100 end
    return math.max(0, best)
end

-- ---------------------------------------------------------------------------
-- pontos: objetos e blips
-- ---------------------------------------------------------------------------
local Props, Peds, Blips = {}, {}, {}
function GRD.pointLabel(p) local t = Config.PointTypes[p.type] return (p.label and p.label ~= '') and p.label or (t and GRD_L(t.label, lang) or '?') end
local function clearPoint(id)
    if Props[id] and DoesEntityExist(Props[id]) then DeleteObject(Props[id]) end
    if Peds[id] and DoesEntityExist(Peds[id]) then DeletePed(Peds[id]) end
    if Blips[id] and DoesBlipExist(Blips[id]) then RemoveBlip(Blips[id]) end
    Props[id], Peds[id], Blips[id] = nil, nil, nil
end
function GRD.pointEntity(id) return Props[id] end
local function refreshBlips()
    for id, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end Blips[id] = nil end
    local dots = Config.Job.MapDots or {}
    for id, p in pairs(GRD.Points) do
        local t = Config.PointTypes[p.type]
        local net = p.type == 'antena' or p.type == 'poste'
        local h = p.health or 100
        -- técnico em serviço: pontinho no mapa em TODA antena e poste (cor = vida)
        local showTech = (GRD.shift or GRD.netMap) and net and (dots.Enabled ~= false or h <= 100 - Config.Job.MinRepair)
        if (p.blip and t and t.blip) or showTech then
            local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, p.x, p.y, p.z)
            if showTech and dots.Enabled ~= false then
                SetBlipSprite(b, joaat(dots.Sprite or 'blip_ambient_ped_small'), true)
                Citizen.InvokeNative(0xD38744167B2FA257, b, (p.type == 'antena' and dots.ScaleAntenna or dots.ScalePost) or 0.6)   -- tamanho
            else
                SetBlipSprite(b, joaat((t and t.blip) or 'blip_ambient_telegraph'), true)
            end
            local name = GRD.pointLabel(p)
            if net then name = name .. (' · %d%%'):format(h) end
            Citizen.InvokeNative(0x9CB1A1623062F402, b, name)
            if showTech then
                local col = h <= 0 and (dots.ColorOff or 'BLIP_MODIFIER_MP_COLOR_2')
                    or (h <= 100 - Config.Job.MinRepair and (dots.ColorRepair or 'BLIP_MODIFIER_MP_COLOR_8') or (dots.ColorOk or 'BLIP_MODIFIER_MP_COLOR_32'))
                Citizen.InvokeNative(0x662D364ABF16DE2F, b, joaat(col))
            end
            if not showTech and GetResourceState('Garden-Chaves') == 'started' then b = exports['Garden-Chaves']:track(b, 'ponto:' .. id, { name = name, x = p.x, y = p.y, z = p.z }) end
            Blips[id] = b
        end
    end
    -- o mapa de Saint Denis é uma tela própria: manda a rede pra lá também (em serviço ou com o mapa da rede ligado)
    if GetResourceState('Garden-Map') == 'started' then
        local list = {}
        if GRD.shift or GRD.netMap then
            for _, p in pairs(GRD.Points) do
                if p.type == 'antena' or p.type == 'poste' then
                    local h = p.health or 100
                    list[#list + 1] = { x = p.x, y = p.y, big = p.type == 'antena', icon = p.type == 'antena' and 'antena' or 'altofalante', s = (h <= 0 and 2) or (h <= 100 - Config.Job.MinRepair and 1) or 0,
                        name = ('%s · %d%%'):format(GRD.pointLabel(p), h) }
                end
            end
        end
        pcall(function() exports['Garden-Map']:Dots('radio', list) end)
    end
end
GRD.refreshBlips = refreshBlips
-- item "mapa da rede": usar liga (e abre o mapa) / usar de novo desliga
RegisterNetEvent('grd:netMap', function()
    GRD.netMap = not GRD.netMap
    refreshBlips()
    GRD.notify(GRD.T(GRD.netMap and 'map_on' or 'map_off'), GRD.netMap and 'success' or 'info')
    if GRD.netMap and GetResourceState('Garden-Map') == 'started' then pcall(function() exports['Garden-Map']:Open() end) end
end)

RegisterNetEvent('grd:points', function(list)
    local new = {}
    for _, p in ipairs(list or {}) do new[p.id] = p end
    for id, old in pairs(GRD.Points) do
        local np = new[id]
        if not np or np.x ~= old.x or np.y ~= old.y or np.z ~= old.z or np.h ~= old.h or np.mode ~= old.mode or np.prop ~= old.prop or np.npc ~= old.npc or np.type ~= old.type then clearPoint(id) end
    end
    GRD.Points = new
    refreshBlips()
    if GRD.onPoints then GRD.onPoints() end
end)

CreateThread(function()
    while true do
        Wait(1500)
        local pc = GetEntityCoords(PlayerPedId())
        for id, p in pairs(GRD.Points) do
            local d = #(pc - vector3(p.x, p.y, p.z))
            local far = (Config.StreamDist or {})[p.type] or (Config.StreamDist or {}).default or 60.0   -- só carrega com jogador perto
            if d < far and p.mode == 'npc' and not (Peds[id] and DoesEntityExist(Peds[id])) then
                local t = Config.PointTypes[p.type] or {}
                local h = joaat(p.npc or t.npc or Config.NpcFallback[1])
                if not GRD.loadModel(h) then h = joaat(Config.NpcFallback[1]) GRD.loadModel(h) end
                if HasModelLoaded(h) then
                    local ped = CreatePed(h, p.x, p.y, p.z, p.h or 0.0, false, false, false, false)
                    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)   -- roupa aleatória do modelo
                    SetEntityInvincible(ped, true)
                    SetBlockingOfNonTemporaryEvents(ped, true)
                    FreezeEntityPosition(ped, true)
                    SetModelAsNoLongerNeeded(h)
                    Peds[id] = ped
                end
            elseif d < far and p.mode == 'prop' and not (Props[id] and DoesEntityExist(Props[id])) then
                local m = GRD.modelFor(p.type, p.prop)
                if m and GRD.loadModel(m) then
                    local obj = CreateObject(m, p.x, p.y, p.z, false, false, false, false, false)
                    SetEntityCoordsNoOffset(obj, p.x + 0.0, p.y + 0.0, p.z + 0.0, false, false, false)   -- igual à prévia (CreateObject sobe o prop)
                    SetEntityHeading(obj, p.h or 0.0)
                    FreezeEntityPosition(obj, true)
                    SetModelAsNoLongerNeeded(m)
                    Props[id] = obj
                end
            elseif d > far + 20.0 and (Props[id] or Peds[id]) then
                if Props[id] and DoesEntityExist(Props[id]) then DeleteObject(Props[id]) end
                if Peds[id] and DoesEntityExist(Peds[id]) then DeletePed(Peds[id]) end
                Props[id], Peds[id] = nil, nil
            end
        end
    end
end)

-- luz de status no topo das antenas: verde ok · amarela fraca · vermelha piscando = fora do ar
CreateThread(function()
    while true do
        local any = false
        if Config.Antenna.ShowLight then
            local pc = GetEntityCoords(PlayerPedId())
            local blink = (GetGameTimer() // 500) % 2 == 0
            for _, p in pairs(GRD.Points) do
                if p.type == 'antena' and #(pc - vector3(p.x, p.y, p.z)) < ((Config.StreamDist or {}).antena or 200.0) then
                    any = true
                    local h = p.health or 100
                    local o = (p.mode == 'prop' and GRD.fit('antena', p.prop).light) or Config.Antenna.Light
                    local lp = vector3(p.x + o.x, p.y + o.y, p.z + o.z)
                    if h <= 0 then
                        if blink then DrawLightWithRange(lp.x, lp.y, lp.z, 255, 30, 30, 6.0, 6.0) end
                    elseif h < Config.Antenna.Weak then
                        DrawLightWithRange(lp.x, lp.y, lp.z, 255, 170, 30, 5.0, 4.0)
                    else
                        DrawLightWithRange(lp.x, lp.y, lp.z, 60, 230, 120, 5.0, 3.0)
                    end
                end
            end
        end
        Wait(any and 0 or 1000)
    end
end)

-- admin vê os pontos "só ponto" (sem objeto) com um marcador
CreateThread(function()
    while true do
        local any = false
        if GRD.admin and (GRD.uiOpen or GRD.placing) then   -- só com o painel aberto ou posicionando (jogando normal não aparece)
            local pc = GetEntityCoords(PlayerPedId())
            for _, p in pairs(GRD.Points) do
                if p.mode == 'ponto' and #(pc - vector3(p.x, p.y, p.z)) < 40.0 then
                    any = true
                    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, p.x, p.y, p.z - 0.05, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.6, 0.6, 0.12, 241, 240, 235, 150, false, false, 2, false, 0, 0, false)
                end
            end
        end
        Wait(any and 0 or 800)
    end
end)

-- ponto mais perto de um tipo
function GRD.nearest(kind, maxd)
    local pc = GetEntityCoords(PlayerPedId())
    local best, bd = nil, maxd or 2.0
    for _, p in pairs(GRD.Points) do
        if p.type == kind then
            local d = #(pc - vector3(p.x, p.y, p.z))
            if d < bd then best, bd = p, d end
        end
    end
    return best, bd
end

-- emprego de técnico (a loja da rádio foi tirada em 23/11/2026)
GRD.provide(function()
    local p, d = GRD.nearest('emprego', 2.2)
    if not p then return end
    return d, GRD.pointLabel(p), { { GRD_L(Config.PointTypes.emprego.prompt, lang), function()
        local data = lib.callback.await('grd:job', false)
        if data then GRD.open('job', data) end
    end } }
end)
RegisterNUICallback('shift', function(d, cb) cb(lib.callback.await('grd:shift', false, d.on) or {}) end)
RegisterNUICallback('jobKit', function(_, cb) cb(lib.callback.await('grd:jobKit', false) or {}) end)
RegisterNUICallback('jobMap', function(_, cb) cb(lib.callback.await('grd:jobMap', false) or {}) end)
RegisterNUICallback('buy', function(d, cb) cb(lib.callback.await('grd:buy', false, d.item, d.n) or {}) end)
RegisterNUICallback('gps', function(d, cb)
    cb('ok')
    if tonumber(d.x) then
        SetNewWaypoint(d.x + 0.0, d.y + 0.0)
        GRD.notify(GRD.en() and 'Marked on the map.' or 'Marcado no mapa.', 'success')
    end
end)
RegisterNetEvent('grd:shiftState', function(on) GRD.shift = on refreshBlips() end)

-- lista telefônica (item)
RegisterNetEvent('grd:openBook', function()
    if GRD.uiOpen then return end
    local d = lib.callback.await('grd:book', false)
    if d then GRD.open('book', d) end
end)

-- programação gravada
RegisterNetEvent('grd:station', function(s)
    GRD.station = s or GRD.station
    SendNUIMessage({ action = 'station', station = GRD.station, now = GRD.serverTime() })
end)

-- ---------------------------------------------------------------------------
-- início
-- ---------------------------------------------------------------------------
local function boot()
    local d = lib.callback.await('grd:init', false)
    if not d then return end
    setNow(d.now)
    GRD.admin, GRD.cid, GRD.shift = d.admin, d.cid, d.shift
    TriggerEvent('grd:points', d.points)
    TriggerEvent('grd:radios', d.radios)
    TriggerEvent('grd:station', d.station)
    TriggerEvent('grd:live', d.live)
    TriggerServerEvent('grd:lang', lang)
    SendNUIMessage({ action = 'boot', lang = lang, img = Config.ImagePath })
end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() Wait(2000) boot() end)
CreateThread(function() Wait(2500) if LocalPlayer.state.isLoggedIn then boot() end end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for id in pairs(GRD.Points) do clearPoint(id) end
    if GRD.uiOpen then SetNuiFocus(false, false) end
    GRD.prompt(nil)
end)
