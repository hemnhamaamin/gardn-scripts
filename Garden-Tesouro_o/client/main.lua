-- ============================================================================
--  Garden Tesouro · cliente (mapa, bússola na tela, cavar, baú, loja de mapas, central)
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('gt_lang') if k == 'pt' or k == 'en' then lang = k end end
local function notify(msg, kind) TriggerEvent('garden-ui:notify', { title = lang == 'en' and 'Garden Treasure' or 'Garden Tesouro', description = msg, type = kind or 'info' }) end
RegisterNetEvent('gt:toast', function(msg, kind) notify(msg, kind) end)
RegisterNetEvent('gt:toggleLang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp('gt_lang', lang) TriggerServerEvent('gt:lang', lang)
    notify(lang == 'pt' and 'Idioma: Português' or 'Language: English')
end)
local W = { pt = { dig = 'Cavar aqui', map = 'Ver o mapa', spot = 'Terra mexida', shop = 'Comprar mapas e pás', digging = 'Cavando...' },
            en = { dig = 'Dig here', map = 'Read the map', spot = 'Loose soil', shop = 'Buy maps and shovels', digging = 'Digging...' } }
local function w(k) return (W[lang] or W.pt)[k] or k end

local Places, hunting, uiOpen, busy, comp = {}, false, false, false, nil
local function hello() TriggerServerEvent('gt:lang', lang) TriggerServerEvent('gt:hello') end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', hello)
RegisterNetEvent('vorp:SelectedCharacter', hello)
CreateThread(function() Wait(2500) hello() end)
RegisterNetEvent('gt:sync', function(p) Places = p or {} end)
RegisterNetEvent('gt:hunt', function(on) hunting = on and true or false if not hunting then comp = nil SendNUIMessage({ action = 'hud', on = false }) end end)

-- ------------------------------------------------------------------ NUI
local function openUI(kind, data, extra)
    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', kind = kind, data = data, lang = lang, extra = extra })
end
local function closeUI() uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end
RegisterNUICallback('close', function(_, cb) closeUI() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('gt_lang', lang) TriggerServerEvent('gt:lang', lang) end
    cb('ok')
end)
RegisterNUICallback('cb', function(d, cb)
    if type(d.name) ~= 'string' or d.name:sub(1, 3) ~= 'gt:' then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)
local function camHeading() local r = GetGameplayCamRot(2) return (360.0 - r.z) % 360.0 end
RegisterNUICallback('heading', function(_, cb) cb({ h = camHeading() }) end)
RegisterNUICallback('tp', function(d, cb)
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if x then SetEntityCoords(PlayerPedId(), x, y, z + 0.5, false, false, false, false) end
    cb('ok')
end)
RegisterNUICallback('loot', function(_, cb) cb(lib.callback.await('gt:loot', false)) end)
RegisterNetEvent('gt:openMap', function(d) if d then openUI('map', d) end end)
RegisterNetEvent('gt:openCentral', function(d) openUI('central', d) end)

-- ------------------------------------------------------------------ bússola (servidor calcula; HUD gira com a câmera)
CreateThread(function()
    while true do
        if hunting and not busy then
            local r = lib.callback.await('gt:compass', false)
            comp = r or nil
            Wait(3000)
        else Wait(1500) end
    end
end)
CreateThread(function()
    while true do
        if hunting and comp and not uiOpen then
            SendNUIMessage({ action = 'hud', on = true, bearing = comp.bearing, band = comp.band, heading = camHeading(), lang = lang })
            Wait(120)
        else
            if not hunting then SendNUIMessage({ action = 'hud', on = false }) end
            Wait(500)
        end
    end
end)

-- ------------------------------------------------------------------ cavar e o baú
local chest
local function loadModel(m)
    local h = joaat(m)
    if not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h) and h or nil
end
local function dig()
    if busy then return end
    if not lib.callback.await('gt:dig', false) then return end
    busy = true
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, joaat('WORLD_HUMAN_GRAVEDIG'), -1, true, false, false, false)
    local ok = exports['Garden-UI']:minigame('mash', { time = Config.DigSeconds, label = w('digging') })
    Wait(ok and 1500 or 600)
    ClearPedTasks(ped)
    if not ok then busy = false return end
    local r = lib.callback.await('gt:digDone', false)
    busy = false
    if not r or not r.found then return end
    local m = loadModel(r.model)
    if m then
        if chest and DoesEntityExist(chest) then DeleteObject(chest) end
        local found, gz = GetGroundZFor_3dCoord(r.x, r.y, r.z + 2.0, false)
        local z = found and gz or r.z
        chest = CreateObject(m, r.x, r.y, z - 0.6, false, false, false, false, false)
        SetEntityHeading(chest, GetEntityHeading(ped) + 180.0)
        FreezeEntityPosition(chest, true)
        for i = 1, 30 do SetEntityCoords(chest, r.x, r.y, z - 0.6 + i * 0.02, false, false, false, false) Wait(25) end
        SetModelAsNoLongerNeeded(m)
        local c = chest
        SetTimeout(Config.ChestSeconds * 1000, function() if c and DoesEntityExist(c) then DeleteObject(c) end end)
    end
    TaskTurnPedToFaceCoord(ped, r.x, r.y, r.z, 600) Wait(600)
    openUI('chest', r)
end

-- ------------------------------------------------------------------ ALT
local ALT_ID = 'garden-tesouro'
local hintSig, acts
local function hint(title, items, key)
    local sig = title and ((key or title) .. '|' .. #(items or {})) or nil
    if sig == hintSig then return end
    hintSig = sig
    acts = {}
    local list = {}
    for i, it in ipairs(items or {}) do acts['a' .. i] = it[2] list[#list + 1] = { key = tostring(i), label = it[1], act = 'a' .. i } end
    TriggerEvent('garden-ui:prompts', ALT_ID, title and { title = title, alt = true, items = list } or nil)
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= ALT_ID or uiOpen or busy then return end
    local f = acts and acts[act]
    if f then hintSig = nil CreateThread(f) end
end)
CreateThread(function()
    while true do
        local wait = 600
        if uiOpen or busy then hint(nil)
        else
            local pc = GetEntityCoords(PlayerPedId())
            local shown = false
            for _, p in ipairs(Places) do
                if #(pc - vector3(p.x, p.y, p.z)) < 2.2 then
                    wait = 250
                    hint(p.label, { { w('shop'), function() local d = lib.callback.await('gt:shop', false) if d then openUI('shop', d) end end } }, 'p' .. p.id)
                    shown = true break
                end
            end
            if not shown and hunting and comp and comp.band == 'hot' and not IsPedInAnyVehicle(PlayerPedId(), false) and not IsPedOnMount(PlayerPedId()) then
                wait = 300
                hint(w('spot'), { { w('dig'), dig }, { w('map'), function() TriggerServerEvent('gt:reopen') end } }, 'dig')
                shown = true
            end
            if not shown then hint(nil) end
        end
        Wait(wait)
    end
end)
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if chest and DoesEntityExist(chest) then DeleteObject(chest) end
    hint(nil)
end)
