---------------------------------------------------------------------------
-- Garden-Fishing · cliente
---------------------------------------------------------------------------
local Peds, Blips = {}, {}
-- lojas vêm do servidor (config + cadastradas no /pesca_mestre)
local VENDORS = {}
local function setVendors(list)
    for _, p in pairs(Peds) do if DoesEntityExist(p) then DeleteEntity(p) end end
    for _, b in pairs(Blips) do if b then RemoveBlip(b) end end
    Peds, Blips = {}, {}
    VENDORS = {}
    for _, v in ipairs(list or {}) do
        VENDORS[#VENDORS + 1] = { id = v.id, label = v.label, coords = vector3(v.x + 0.0, v.y + 0.0, v.z + 0.0), heading = v.h, ped = v.ped, blip = v.blip, mode = v.mode }
    end
    if MakeBlips then MakeBlips() end
end
RegisterNetEvent('gfish:vendors', function(list) setVendors(list) end)
local open = false
local promptShown = false

local function loadModel(model)
    local h = GetHashKey(model)
    if not IsModelValid(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer()
    while not HasModelLoaded(h) and GetGameTimer() - t < 5000 do Wait(20) end
    return HasModelLoaded(h) and h or nil
end

local function groundZ(c)
    for _, off in ipairs({ 1.0, 3.0, 8.0 }) do
        local ok, z = GetGroundZFor_3dCoord(c.x, c.y, c.z + off, false)
        if ok and z and z ~= 0.0 then return z end
    end
    return c.z - 1.0
end

local function spawnPed(i, v)
    local h = loadModel(Config.PedModel)
    if not h then return end
    local ped = CreatePed(h, v.coords.x, v.coords.y, groundZ(v.coords), v.heading or 0.0, false, false, false, false)
    SetModelAsNoLongerNeeded(h)
    Citizen.InvokeNative(0x283978A15512B2FE, ped, true) -- outfit aleatório
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityCanBeDamaged(ped, false)
    Peds[i] = ped
end

local function makeBlips()
    if not Config.Blip.enabled then return end
    for i, v in ipairs(VENDORS) do
      if v.blip ~= false then
        local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, v.coords.x, v.coords.y, v.coords.z)
        SetBlipSprite(b, GetHashKey(Config.Blip.sprite), true)
        Citizen.InvokeNative(0x9CB1A1623062F402, b, CreateVarString(10, 'LITERAL_STRING', GF_T('blip')))
        if GetResourceState('Garden-Chaves') == 'started' then b = exports['Garden-Chaves']:track(b, 'vendedor:' .. i, { name = GF_T('blip'), sprite = Config.Blip.sprite, x = v.coords.x, y = v.coords.y, z = v.coords.z }) end
        Blips[i] = b
      end
    end
end
MakeBlips = makeBlips

-- Perto mostra só o nome; SEGURANDO ALT aparecem as opções (nunca E: agarra/estrangula o NPC)
-- Nearby shows only the name; HOLD ALT for the options (never E: it grabs/chokes the NPC)
local altShown, altPick = nil, false
local function gardenUI() return LocalPlayer.state.gardenUI end
local function showPrompt(v, show)
    if show and gardenUI() then
        if promptShown then SendNUIMessage({ action = 'prompt', show = false }) promptShown = false end
        local sig = (v.label or '') .. Config.Language
        if altShown ~= sig then
            altShown = sig
            TriggerEvent('garden-ui:prompts', 'gardenfishing', { title = GF_T('prompt') .. ' · ' .. (v.label or ''), alt = true,
                items = { { act = 'open', label = Config.Language == 'en' and 'Open shop' or 'Abrir loja' } } })
        end
        return
    end
    if altShown then TriggerEvent('garden-ui:prompts', 'gardenfishing', nil) altShown = nil end
    if show then
        local on, sx, sy = GetScreenCoordFromWorldCoord(v.coords.x, v.coords.y, v.coords.z + 0.4)
        SendNUIMessage({ action = 'prompt', show = on, x = sx, y = sy, key = Config.KeyLabel or 'ALT', text = GF_T('prompt'), sub = v.label })
        promptShown = true
    elseif promptShown then
        SendNUIMessage({ action = 'prompt', show = false })
        promptShown = false
    end
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id == 'gardenfishing' and act == 'open' then altPick = true end
end)

local function showShop(d)
    open = true
    showPrompt(nil, false)
    SetNuiFocus(true, true)
    d.action = 'open'
    d.lang = Config.Language
    d.imagePath = Config.ImagePath
    SendNUIMessage(d)
end
local function items3d(d)
    local o, en = {}, Config.Language == 'en'
    for _, s in ipairs(d.shop or {}) do
        local nm = type(s.name) == 'table' and (en and s.name.en or s.name.pt) or s.name or s.item
        o[#o + 1] = { ref = s.item, item = s.item, label = nm, price = s.price, image = s.image }
    end
    return o
end
local function openShop()
    if open or (Garden3D and Garden3D.has()) then return end
    local d = lib.callback.await('gfish:open', false)
    if not d then return end
    showPrompt(nil, false)
    -- prévia 3D (Garden-UI): abre no 3D se o vendedor tiver local e itens com modelo
    Garden3D.open({ id = (tostring(d.vendor or 'vendedor'):gsub('[^%w]', '')), title = d.vendor or 'Pesca', money = Config.MoneyLabel or '$', img = Config.ImagePath, items = items3d(d),
        buy = function(it) local r = lib.callback.await('gfish:buy', false, it.item, 1) return r and r.ok end,
        list = function() local nd = lib.callback.await('gfish:open', false) if nd then d = nd end showShop(d) end,
        hide = function() open = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end,
        refresh = function() local nd = lib.callback.await('gfish:open', false) if nd then d = nd return { items = items3d(nd) } end end,
    })
end

local function closeShop()
    if Garden3D then Garden3D.done() end
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

-- nomes (peixes / iscas) pra NUI traduzir o HUD da pescaria e os avisos
local function sendNames()
    local fish, baits = {}, {}
    for k, f in pairs(Config.Fish) do fish[k] = f.name end
    for k, b in pairs(Config.Baits) do baits[k] = b.name end
    -- imagens: as mesmas do inventário
    local imgs = {}
    local ok, core = pcall(function() return GardenCore end)
    local sh = ok and core and core.Shared and core.Shared.Items or {}
    for k in pairs(Config.Fish) do imgs[k] = (sh[k] or {}).image or (k .. '.png') end
    for k in pairs(Config.Baits) do imgs[k] = (sh[k] or {}).image or (k .. '.png') end
    SendNUIMessage({ action = 'names', fish = fish, baits = baits, imgs = imgs, lang = Config.Language, imagePath = Config.ImagePath, baitKey = (Config.Fishing.BaitKey or 'U'):upper() })
end

CreateThread(function()
    Wait(1500)
    sendNames()
    setVendors(lib.callback.await('gfish:vendors', false))
    while true do
        local wait = 800
        local pc = GetEntityCoords(PlayerPedId())
        local near
        for i, v in ipairs(VENDORS) do
            local d = #(pc - v.coords)
            if Config.SpawnPeds and v.ped ~= false then
                if d < 60.0 and not (Peds[i] and DoesEntityExist(Peds[i])) then spawnPed(i, v)
                elseif d > 80.0 and Peds[i] then DeleteEntity(Peds[i]) Peds[i] = nil end
            end
            if d < Config.UseDistance then near = v end
            if d < 15.0 then wait = 0 end
        end
        if near and not open then
            showPrompt(near, true)
            local pick = altPick
            altPick = false
            if pick or (not gardenUI() and IsControlJustPressed(0, Config.Key)) then openShop() end
        else
            altPick = false
            showPrompt(nil, false)
        end
        Wait(wait)
    end
end)

RegisterNUICallback('close', function(_, cb) closeShop() cb('ok') end)

-- ---------------------------------------------------------------------------
-- PAINEL CENTRAL /pesca_mestre
-- ---------------------------------------------------------------------------
local adminOpen = false
local function adminClose()
    adminOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'adminClose' })
end
if Config.AdminCommand and Config.AdminCommand ~= '' then
    RegisterCommand(Config.AdminCommand, function()
        local d = lib.callback.await('gfish:admin', false)
        if not d then lib.notify({ description = Config.Language == 'en' and 'No permission.' or 'Sem permissão.', type = 'error' }) return end
        adminOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({ action = 'admin', data = d, lang = Config.Language, imagePath = Config.ImagePath })
    end, false)
end
RegisterNUICallback('adminClose', function(_, cb) adminClose() cb('ok') end)
RegisterNUICallback('adminAdd', function(d, cb) cb(lib.callback.await('gfish:adminAdd', false, d) or false) end)
RegisterNUICallback('adminEdit', function(d, cb) cb(lib.callback.await('gfish:adminEdit', false, d.id, d) or false) end)
RegisterNUICallback('adminDel', function(d, cb) cb(lib.callback.await('gfish:adminDel', false, d.id) or false) end)
RegisterNUICallback('adminTp', function(d, cb)
    cb('ok')
    local c = lib.callback.await('gfish:adminTp', false, d.id)
    if c then adminClose() SetEntityCoords(PlayerPedId(), c.x, c.y, c.z, false, false, false, false) end
end)
RegisterNUICallback('buy', function(d, cb) cb(lib.callback.await('gfish:buy', false, d.item, d.amount) or { ok = false }) end)
RegisterNUICallback('sell', function(d, cb) cb(lib.callback.await('gfish:sell', false, d.slot) or { ok = false }) end)
RegisterNUICallback('setLang', function(d, cb) if d.lang == 'pt' or d.lang == 'en' then Config.Language = d.lang end cb('ok') end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, p in pairs(Peds) do if DoesEntityExist(p) then DeleteEntity(p) end end
    for _, b in pairs(Blips) do RemoveBlip(b) end
    if adminOpen then SetNuiFocus(false, false) end
    TriggerEvent('garden-ui:prompts', 'gardenfishing', nil)
    if open then SetNuiFocus(false, false) end
end)
