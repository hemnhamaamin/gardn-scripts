-- ============================================================================
--  Garden-Imobiliaria · cliente (telas, catálogo, blips, teleporte, admin)
-- ============================================================================
IMVC = { houses = {}, interiors = {}, settings = {}, access = {}, uiOpen = false, admin = false, broker = false }
local lang = Config.Language
do local k = GetResourceKvpString('imv_lang') if k == 'pt' or k == 'en' then lang = k end end
function IMVC.lang() return lang end
function IMVC.T(k, ...) return IMV_T(k, lang, ...) end

function IMVC.notify(msg, kind)
    if GetResourceState('Garden-UI') == 'started' then
        TriggerEvent('garden-ui:notify', { title = IMV_T('title', lang), description = msg, type = kind or 'info' })
    else
        SendNUIMessage({ action = 'toast', msg = msg, kind = kind or 'info' })
    end
end
RegisterNetEvent('imv:toast', function(msg, kind) IMVC.notify(msg, kind) end)

-- ------------------------------------------------------------------ telas
-- catalog (revista) · house (menu da casa) · broker (corretor) · contract · deed · admin (painel central)
function IMVC.open(panel, data)
    IMVC.uiOpen = true
    if IMVC.hint then IMVC.hint(nil) end
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', panel = panel, data = data, lang = lang, money = Config.MoneyLabel, classes = Config.Classes })
end
function IMVC.close()
    IMVC.uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end
RegisterNUICallback('close', function(_, cb) IMVC.close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('imv_lang', lang) TriggerServerEvent('imv:lang', lang) end
    cb('ok')
end)
RegisterNUICallback('cb', function(d, cb)   -- ponte genérica: a tela chama um callback do servidor (só os desta imobiliária)
    if type(d.name) ~= 'string' or d.name:sub(1, 4) ~= 'imv:' then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)

-- ------------------------------------------------------------------ casas e blips do catálogo (pontinho simples)
local Blips = {}
-- os blips só valem enquanto a pessoa deixa ligado no catálogo; ao entrar na cidade começam sempre desligados
local showSale, showSold = false, false
SetResourceKvpInt('imv_bsale', 0)
SetResourceKvpInt('imv_bsold', 0)
local function clearBlips()
    for id, b in pairs(Blips) do
        if b and DoesBlipExist(b) then RemoveBlip(b) end
        if GetResourceState('Garden-Chaves') == 'started' then pcall(function() exports['Garden-Chaves']:untrack('casa:' .. id) end) end
    end
    Blips = {}
end
local function makeBlip(h, cfg)
    local def = { name = IMV_L(cfg.label, lang) .. ' · ' .. (h.name or ''), sprite = cfg.sprite, color = cfg.color, scale = cfg.scale, x = h.door.x, y = h.door.y, z = h.door.z,
        icolor = cfg.icolor }   -- 05/12: verde = à venda · vermelho = vendida (mapa de Saint Denis)
    if GetResourceState('Garden-Chaves') == 'started' then
        local ok, b = pcall(function() return exports['Garden-Chaves']:makeBlip('casa:' .. h.id, def) end)
        if ok then return b end
    end
    local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, def.x, def.y, def.z)
    SetBlipSprite(b, joaat(def.sprite), true)
    SetBlipScale(b, def.scale or 0.5)
    if def.color and def.color ~= '' then Citizen.InvokeNative(0x662D364ABF16DE2F, b, joaat(def.color)) end
    Citizen.InvokeNative(0x9CB1A1623062F402, b, def.name)
    return b
end
function IMVC.refreshBlips()
    clearBlips()
    for _, h in pairs(IMVC.houses) do
        if h.door and h.blip then
            local sold = h.sold or h.status == 'vendida'
            if (sold and showSold) or (not sold and showSale and h.status ~= 'reservada') then
                Blips[h.id] = makeBlip(h, sold and Config.Blips.Sold or Config.Blips.Sale)
            end
        end
    end
    TriggerEvent('garden-chaves:blipChanged')   -- o minimapa (Garden-Map) atualiza os pontos na hora
end
RegisterNUICallback('blips', function(d, cb)
    showSale, showSold = d.sale and true or false, d.sold and true or false
    IMVC.refreshBlips()
    cb({ sale = showSale, sold = showSold })
end)
-- pontos ligados só enquanto a pessoa tem o Catálogo na bolsa
CreateThread(function()
    while true do
        Wait(20000)
        if (showSale or showSold) and not lib.callback.await('imv:hasCatalog', false) then
            showSale, showSold = false, false
            IMVC.refreshBlips()
            IMVC.notify(IMVC.T('catalog_gone'), 'info')
        end
    end
end)
-- linha do GPS até a porta + marcador no mapa (somem quando você chega ou depois de 15 min)
local gpsOn, gpsBlip, gpsTok = false, nil, 0
local function gpsClear()
    gpsOn = false
    gpsTok = gpsTok + 1
    pcall(function() Citizen.InvokeNative(0x9E0AB9AAEE87CE28) end) -- CLEAR_GPS_MULTI_ROUTE
    if gpsBlip and DoesBlipExist(gpsBlip) then RemoveBlip(gpsBlip) end
    gpsBlip = nil
end
function IMVC.gpsTo(p, name)
    gpsClear()
    local x, y, z = p.x + 0.0, p.y + 0.0, p.z + 0.0
    -- marcador no mapa
    gpsBlip = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, x, y, z) -- BLIP_ADD_FOR_COORDS
    SetBlipSprite(gpsBlip, joaat('blip_ambient_quartermaster'), true)
    SetBlipScale(gpsBlip, 0.7)
    Citizen.InvokeNative(0x662D364ABF16DE2F, gpsBlip, joaat('BLIP_MODIFIER_MP_COLOR_32'))
    Citizen.InvokeNative(0x9CB1A1623062F402, gpsBlip, name or 'Casa')
    -- linha: da sua posição até a porta
    local me = GetEntityCoords(PlayerPedId())
    Citizen.InvokeNative(0x3D3D15AF7BCAAF83, joaat('COLOR_YELLOW'), true, true) -- START_GPS_MULTI_ROUTE (a pé e montado)
    Citizen.InvokeNative(0x64C59DD6834FA942, me.x, me.y, me.z, false)          -- ADD_POINT_TO_GPS_MULTI_ROUTE
    Citizen.InvokeNative(0x64C59DD6834FA942, x, y, z, false)
    Citizen.InvokeNative(0x4426D65E029A4DC0, true)                              -- SET_GPS_MULTI_ROUTE_RENDER
    gpsOn = true
    local tok, limit = gpsTok, GetGameTimer() + 15 * 60000
    CreateThread(function()
        while gpsOn and tok == gpsTok do
            if #(GetEntityCoords(PlayerPedId()) - vector3(x, y, z)) < 15.0 or GetGameTimer() > limit then gpsClear() break end
            Wait(1000)
        end
    end)
end
RegisterNUICallback('gps', function(d, cb)
    local h = IMVC.houses[tonumber(d.id) or -1]
    if h and h.door then IMVC.gpsTo(h.door, h.name) end
    cb('ok')
end)
RegisterNUICallback('openUrl', function(d, cb) cb('ok') end)  -- a NUI abre o navegador sozinha (invokeNative)

RegisterNetEvent('imv:houses', function(list, ints)
    IMVC.houses = {}
    for _, h in ipairs(list or {}) do IMVC.houses[h.id] = h end
    IMVC.interiors = ints or {}
    IMVC.refreshBlips()
    IMVC.reloadAccess()
end)
RegisterNetEvent('imv:settings', function(s) IMVC.settings = s or {} end)
RegisterNetEvent('imv:lockState', function(id, locked) local h = IMVC.houses[id] if h then h.locked = locked end end)
function IMVC.reloadAccess()
    CreateThread(function() IMVC.access = lib.callback.await('imv:myAccess', false) or {} end)
end

-- ------------------------------------------------------------------ catálogo, escritura, contrato
RegisterNetEvent('imv:catalog', function()
    if IMVC.uiOpen then return end
    local d = lib.callback.await('imv:catalog', false)
    if not d then return end
    d.blips = { sale = showSale, sold = showSold }
    IMVC.open('catalog', d)
end)
RegisterNetEvent('imv:deed', function(d) IMVC.open('deed', d) end)
RegisterNetEvent('imv:contract', function(d) IMVC.open('contract', d) end)
RegisterNUICallback('sign', function(d, cb)
    local r = lib.callback.await('imv:sign', false, d.accept and true or false, d.method)
    cb(r and true or false)
    IMVC.close()
    if r then IMVC.reloadAccess() end
end)
RegisterNUICallback('redeem', function(d, cb)
    local r = lib.callback.await('imv:redeem', false, d.code)
    cb(r or false)
    if r then IMVC.reloadAccess() end
end)

-- ------------------------------------------------------------------ teleporte (entrar / sair do espaço separado)
local function tpTo(p)
    IMVC.tpGrace = GetGameTimer() + 8000
    local ped = PlayerPedId()
    DoScreenFadeOut(350)
    Wait(400)
    RequestCollisionAtCoord(p.x, p.y, p.z)
    SetEntityCoords(ped, p.x, p.y, p.z - 0.9, false, false, false, false)
    if p.h then SetEntityHeading(ped, p.h + 0.0) end
    local t = GetGameTimer() + 3000
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < t do Wait(20) end
    Wait(250)
    DoScreenFadeIn(500)
end
RegisterNetEvent('imv:tp', function(p, houseId, name)
    if type(p) ~= 'table' then return end
    tpTo(p)
    if houseId then IMVC.notify(IMVC.T('inside_of', name or ''), 'info') end
end)
RegisterNetEvent('imv:inside', function(_, name) IMVC.notify(IMVC.T('inside_of', name or ''), 'info') end)
RegisterNetEvent('imv:knockSound', function(p)
    if type(p) ~= 'table' then return end
    local me = GetEntityCoords(PlayerPedId())
    if #(me - vector3(p.x, p.y, p.z)) < 25.0 then PlaySoundFrontend('INFO', 'HUD_SHOP_SOUNDSET', true, 0) end
end)
RegisterNetEvent('imv:knocks', function(list) IMVC.knockList = list or {} end)

-- ------------------------------------------------------------------ menu da casa / corretor / admin
function IMVC.houseMenu(id)
    local d = lib.callback.await('imv:houseMenu', false, id)
    if d then IMVC.open('house', d) end
end
RegisterCommand('casa', function() IMVC.houseMenu(LocalPlayer.state.imvHouse) end, false)
function IMVC.brokerMenu()
    local d = lib.callback.await('imv:brokerInfo', false)
    if d then IMVC.open('broker', d) end
end
RegisterCommand('corretor', function() IMVC.brokerMenu() end, false)
RegisterNUICallback('nearby', function(d, cb) cb(lib.callback.await('imv:nearby', false, tonumber(d.radius) or 5.0) or {}) end)
RegisterNUICallback('wardrobe', function(d, cb)
    cb('ok')
    local k = lib.callback.await('imv:wardrobe', false, d.id, d.kind)
    if k then IMVC.close() IMVC.openWardrobe(k) end
end)
function IMVC.openWardrobe(kind)
    local res = (Config.Wardrobe or {}).Resource or 'Garden-Camarim'
    if GetResourceState(res) == 'started' then pcall(function() exports[res]:OpenWardrobe(kind or 'looks') end) end
end

RegisterNetEvent('imv:openAdmin', function()
    local d = lib.callback.await('imv:admin', false)
    if d then IMVC.open('admin', d) end
end)
-- marcar porta / pontos com a mira (Garden-UI): a tela some e volta com a posição
RegisterNUICallback('aim', function(d, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'hide' })
    CreateThread(function()
        local r = GardenPlace({ title = d.title or 'Marcar ponto', models = {}, ped = false, dist = 30.0 })
        SetNuiFocus(true, true)
        SendNUIMessage({ action = 'show' })
        cb(r and { x = r.x, y = r.y, z = r.z + 1.0, h = r.h } or false)
    end)
end)
RegisterNUICallback('here', function(_, cb)
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    cb({ x = c.x, y = c.y, z = c.z, h = GetEntityHeading(ped) })
end)
RegisterNUICallback('tp', function(d, cb)
    cb('ok')
    if d and tonumber(d.x) then IMVC.close() tpTo({ x = d.x, y = d.y, z = d.z + 1.0, h = d.h }) end
end)
RegisterNUICallback('adminTest', function(d, cb)
    cb('ok')
    IMVC.close()
    lib.callback.await('imv:adminTestInterior', false, d.id)
end)
RegisterCommand('imvvoltar', function()   -- admin saiu do teste de interior
    lib.callback.await('imv:adminBack', false)
end, false)

-- ------------------------------------------------------------------ início
local function boot()
    local d = lib.callback.await('imv:init', false)
    if not d then return end
    IMVC.admin, IMVC.broker, IMVC.settings = d.admin, d.broker, d.settings or {}
    TriggerEvent('imv:houses', d.houses, d.interiors)
    TriggerServerEvent('imv:lang', lang)
end
local loadedSent = false
local function sendLoaded() if not loadedSent then loadedSent = true TriggerServerEvent('imv:loaded') end end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function()
    Wait(1500)
    boot()
    sendLoaded()
end)
-- garantia: se o evento do personagem não vier, avisa quando o jogador já estiver logado
CreateThread(function()
    local limit = GetGameTimer() + 600000
    while not loadedSent and GetGameTimer() < limit do
        if LocalPlayer.state.isLoggedIn then Wait(2500) sendLoaded() break end
        Wait(1000)
    end
end)
RegisterNetEvent('RSGCore:Client:OnJobUpdate', function() CreateThread(boot) end)
AddEventHandler('onResourceStart', function(r) if r == GetCurrentResourceName() then Wait(1500) boot() end end)
AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    clearBlips()
    if gpsOn then gpsClear() end
    if IMVC.uiOpen then SetNuiFocus(false, false) end
end)
