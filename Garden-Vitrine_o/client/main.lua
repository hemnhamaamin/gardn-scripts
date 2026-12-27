-- ============================================================================
--  Garden Vitrine · cliente
--  Abre o painel, conversa com o NUI e faz o teleporte (fade + colisão + chão)
-- ============================================================================
local isOpen = false
local lastPos = nil         -- de onde o jogador saiu (botão "Voltar")
local busy = false

-- aviso no padrão das UIs Garden (toast do próprio NUI, aparece mesmo com o painel fechado)
local function notify(msg, kind)
    SendNUIMessage({ action = 'toast', kind = kind or 'inform', msg = msg, title = 'Garden Vitrine' })
end

local function myPos()
    local p = PlayerPedId()
    local c = GetEntityCoords(p)
    return { x = c.x, y = c.y, z = c.z, h = GetEntityHeading(p) }
end

-- ---------------------------------------------------------------------------
-- Teleporte
-- ---------------------------------------------------------------------------
local function teleport(x, y, z, h)
    local p = PlayerPedId()
    local ent = p
    if Config.Teleport.WithHorse and IsPedOnMount(p) then ent = GetMount(p) end
    local fade = Config.Teleport.FadeMs or 400

    DoScreenFadeOut(fade)
    local t = GetGameTimer() + fade + 200
    while not IsScreenFadedOut() and GetGameTimer() < t do Wait(10) end

    FreezeEntityPosition(ent, true)
    SetEntityCoordsNoOffset(ent, x, y, z + 0.5, false, false, false)
    RequestCollisionAtCoord(x, y, z)
    -- interiores (mapas fechados) precisam estar carregados antes de soltar o jogador
    local interior = GetInteriorAtCoords(x, y, z)
    if interior and interior ~= 0 then
        PinInteriorInMemory(interior)
        local lim = GetGameTimer() + 5000
        while not IsInteriorReady(interior) and GetGameTimer() < lim do Wait(50) end
    end
    local limit = GetGameTimer() + 7000
    while not HasCollisionLoadedAroundEntity(ent) and GetGameTimer() < limit do
        RequestCollisionAtCoord(x, y, z)
        Wait(50)
    end
    -- assenta no chão se o ponto estiver um pouco acima / abaixo
    local found, gz = GetGroundZFor_3dCoord(x, y, z + 1.5, false)
    local fz = z
    if found and math.abs(gz - z) < 3.0 then fz = gz end
    SetEntityCoordsNoOffset(ent, x, y, fz + 0.02, false, false, false)
    SetEntityHeading(ent, h or 0.0)
    Wait(250)
    FreezeEntityPosition(ent, false)
    DoScreenFadeIn(fade)
end

-- ---------------------------------------------------------------------------
-- Abrir / fechar
-- ---------------------------------------------------------------------------
local close

local function refresh()
    local data = lib.callback.await('gvit:list', false) or { maps = {}, canEdit = false }
    if data.denied then
        notify(data.msg or GV_T('need_item'), 'error')
        close()
        return data
    end
    SendNUIMessage({ action = 'data', maps = data.maps, canEdit = data.canEdit, canReturn = Config.Teleport.AllowReturn and lastPos ~= nil })
    return data
end

local function open()
    if isOpen then return end
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open', lang = Config.Language,
        store = { label = Config.StoreLabel, url = Config.StoreUrl },
        limits = Config.Limits,
        blips = { sprites = Config.Blips.Sprites, colors = Config.Blips.Colors, sprite = Config.Blips.DefaultSprite, color = Config.Blips.DefaultColor },
    })
    refresh()
end

function close()
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

-- jogadores: usando o item Book of Garden (o servidor manda abrir)
RegisterNetEvent('gvit:open', function()
    if isOpen then close() else open() end
end)

-- admins / testers: comando e tecla (o servidor confere o cargo)
local function adminToggle()
    if isOpen then return close() end
    if lib.callback.await('gvit:canOpen', false, true) then open()
    else notify(GV_T('need_item'), 'error') end
end
if Config.AdminCommand and Config.AdminCommand ~= '' then
    RegisterCommand(Config.AdminCommand, adminToggle, false)
    TriggerEvent('chat:addSuggestion', '/' .. Config.AdminCommand, GV_T('cmd_help'))
end
if Config.OpenKey and Config.OpenKey ~= '' then
    RegisterCommand('+gvitrine', adminToggle, false)
    RegisterCommand('-gvitrine', function() end, false)
    RegisterKeyMapping('+gvitrine', GV_T('key_help'), 'keyboard', Config.OpenKey)
end
exports('Open', open)
exports('Close', close)

-- ---------------------------------------------------------------------------
-- Blips dos mapas
-- ---------------------------------------------------------------------------
local Blips = {}

local function clearBlips()
    for _, b in ipairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    Blips = {}
end

local function loadBlips()
    clearBlips()
    if not (Config.Blips and Config.Blips.Enabled) then return end
    local list = lib.callback.await('gvit:blips', false) or {}
    for _, d in ipairs(list) do
        local blip = BlipAddForCoords(1664425300, d.x + 0.0, d.y + 0.0, (d.z or 0.0) + 0.0)
        SetBlipSprite(blip, joaat(d.sprite ~= '' and d.sprite or Config.Blips.DefaultSprite), true)
        SetBlipScale(blip, Config.Blips.Scale or 0.9)
        if d.color and d.color ~= '' then Citizen.InvokeNative(0x662D364ABF16DE2F, blip, joaat(d.color)) end
        Citizen.InvokeNative(0x9CB1A1623062F402, blip, d.name)
        Blips[#Blips + 1] = blip
    end
end

local blipTimer = 0
local function scheduleBlips(delay)
    blipTimer = blipTimer + 1
    local mine = blipTimer
    SetTimeout(delay or 500, function() if mine == blipTimer then loadBlips() end end)
end

RegisterNetEvent('gvit:blipsDirty', function() scheduleBlips(math.random(200, 1500)) end)
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() scheduleBlips(2000) end)
RegisterNetEvent('RSGCore:Client:OnPlayerUnload', clearBlips)
-- se o blip depende do item, atualiza quando a bolsa muda
if Config.Blips.NeedItem then
    RegisterNetEvent('RSGCore:Player:SetPlayerData', function() scheduleBlips(1500) end)
end
AddEventHandler('onClientResourceStart', function(res)
    if res == GetCurrentResourceName() and LocalPlayer.state.isLoggedIn then scheduleBlips(1500) end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if isOpen then SetNuiFocus(false, false) end
    clearBlips()
end)

-- ---------------------------------------------------------------------------
-- NUI
-- ---------------------------------------------------------------------------
RegisterNUICallback('close', function(_, cb) close() cb('ok') end)
RegisterNUICallback('refresh', function(_, cb) refresh() cb('ok') end)

RegisterNUICallback('teleport', function(d, cb)
    cb('ok')
    if busy then return end
    busy = true
    local ok, res = lib.callback.await('gvit:teleport', false, d.mapId, d.tpId)
    if not ok then
        notify(res or GV_T('not_found'), 'error')
        busy = false
        return
    end
    lastPos = myPos()
    close()
    notify(GV_T('going', res.name .. (res.label ~= '' and (' · ' .. res.label) or '')), 'inform')
    teleport(res.x + 0.0, res.y + 0.0, res.z + 0.0, (res.h or 0.0) + 0.0)
    notify(GV_T('arrived', res.name), 'success')
    busy = false
end)

RegisterNUICallback('goBack', function(_, cb)
    cb('ok')
    if busy or not lastPos or not Config.Teleport.AllowReturn then return end
    busy = true
    local pos = lastPos
    lastPos = nil
    close()
    teleport(pos.x, pos.y, pos.z, pos.h)
    notify(GV_T('returned'), 'success')
    busy = false
end)

-- cadastro (o servidor confere a permissão de novo em cada chamada)
RegisterNUICallback('saveMap', function(d, cb)
    local ok, msg, id = lib.callback.await('gvit:saveMap', false, d)
    cb({ ok = ok, msg = msg, id = id })
    if ok then refresh() end
end)

RegisterNUICallback('deleteMap', function(d, cb)
    local ok, msg = lib.callback.await('gvit:deleteMap', false, d.id)
    cb({ ok = ok, msg = msg })
    if ok then refresh() end
end)

RegisterNUICallback('saveTp', function(d, cb)
    if d.here then d.clientPos = myPos() end
    local ok, msg, id = lib.callback.await('gvit:saveTp', false, d)
    cb({ ok = ok, msg = msg, id = id })
    if ok then refresh() end
end)

RegisterNUICallback('deleteTp', function(d, cb)
    local ok, msg = lib.callback.await('gvit:deleteTp', false, d.mapId, d.tpId)
    cb({ ok = ok, msg = msg })
    if ok then refresh() end
end)

RegisterNUICallback('myPos', function(_, cb) cb(myPos()) end)
