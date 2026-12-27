-- ============================================================================
--  Madame Gardenia · cliente
-- ============================================================================
local locIndex = nil
local ped, wagon, blip, prompt = nil, nil, nil, nil
local shopOpen = false
local lang = Config.Language

local function T(key, ...)
    local t = (Config.Text[lang] or Config.Text.pt)[key] or key
    if select('#', ...) > 0 then return t:format(...) end
    return t
end

do
    local k = GetResourceKvpString('gardenia_lang')
    if k == 'pt' or k == 'en' then lang = k end
end

local function gardenUI() return LocalPlayer.state.gardenUI == true end

-- ---------------------------------------------------------------------------
-- Utilidades
-- ---------------------------------------------------------------------------
local function loc() return locIndex and Config.Locations[locIndex] or nil end

local function firstValidModel(list)
    for _, name in ipairs(list) do
        local h = joaat(name)
        if IsModelInCdimage(h) then return h end
    end
end

local function loadModel(h)
    RequestModel(h)
    local t = GetGameTimer() + 8000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h)
end

local function groundZ(x, y, z)
    for _, start in ipairs({ z + 50.0, z + 10.0, z }) do
        local ok, gz = GetGroundZFor_3dCoord(x, y, start, false)
        if ok and gz and gz ~= 0.0 then return gz end
    end
    return z
end

-- avisos: Garden-UI quando ligado; senão os avisos da própria lojinha
local function toast(kind, key, ...)
    local msg = (Config.Text[lang] or Config.Text.pt)[key] and T(key, ...) or tostring(key)
    if gardenUI() then
        TriggerEvent('garden-ui:notify', { title = Config.Name, description = msg, type = kind == 'good' and 'success' or kind })
    else
        SendNUIMessage({ action = 'toast', kind = kind, text = msg })
    end
end
RegisterNetEvent('garden_gardenia:client:toast', toast)

-- ---------------------------------------------------------------------------
-- Blip
-- ---------------------------------------------------------------------------
local function updateBlip()
    if blip then RemoveBlip(blip) blip = nil end
    local l = loc()
    if not Config.UseBlip or not l then return end
    blip = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, l.coords.x, l.coords.y, l.coords.z) -- BLIP_ADD_FOR_COORDS
    SetBlipSprite(blip, Config.BlipSprite, true)
    SetBlipScale(blip, Config.BlipScale)
    Citizen.InvokeNative(0x9CB1A1623062F402, blip, Config.Name)
end

-- ---------------------------------------------------------------------------
-- Ped e carroça (locais, só para quem está perto)
-- ---------------------------------------------------------------------------
local function despawn()
    if ped and DoesEntityExist(ped) then DeleteEntity(ped) end
    if wagon and DoesEntityExist(wagon) then DeleteEntity(wagon) end
    ped, wagon = nil, nil
end

local function spawn()
    local l = loc()
    if not l then return end
    local c = l.coords
    RequestCollisionAtCoord(c.x, c.y, c.z)
    Wait(500)
    local z = groundZ(c.x, c.y, c.z)

    local wModel = firstValidModel(Config.WagonModels)
    if wModel and loadModel(wModel) then
        local off, rad = Config.WagonOffset, math.rad(c.w)
        local wx = c.x + off.x * math.cos(rad) - off.y * math.sin(rad)
        local wy = c.y + off.x * math.sin(rad) + off.y * math.cos(rad)
        wagon = CreateVehicle(wModel, wx, wy, groundZ(wx, wy, z), c.w + 90.0, false, false, false, false)
        SetVehicleOnGroundProperly(wagon)
        FreezeEntityPosition(wagon, true)
        SetEntityInvincible(wagon, true)
        SetVehicleDoorsLocked(wagon, 2)
        SetModelAsNoLongerNeeded(wModel)
    end

    local pModel = firstValidModel(Config.PedModels)
    if pModel and loadModel(pModel) then
        ped = CreatePed(pModel, c.x, c.y, z, c.w, false, false, false, false)
        Citizen.InvokeNative(0x283978A15512B2FE, ped, true) -- SET_RANDOM_OUTFIT_VARIATION
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetPedCanRagdoll(ped, false)
        Wait(200)
        FreezeEntityPosition(ped, true)
        if Config.Scenario then TaskStartScenarioInPlace(ped, joaat(Config.Scenario), -1, true, false, false, false) end
        SetModelAsNoLongerNeeded(pModel)
    end
end

RegisterNetEvent('garden_gardenia:client:location', function(idx)
    locIndex = idx
    despawn()
    updateBlip()
end)

CreateThread(function()
    while true do
        Wait(1500)
        local l = loc()
        if l then
            local dist = #(GetEntityCoords(PlayerPedId()) - vec3(l.coords.x, l.coords.y, l.coords.z))
            if dist < Config.SpawnDistance and not ped then spawn()
            elseif dist > Config.SpawnDistance + 20.0 and ped then despawn() end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Botão de interação (Garden-UI quando ligado; senão prompt nativo)
-- ---------------------------------------------------------------------------
local gShown = false
local function gardenPrompt(show)
    if show == gShown then return end
    gShown = show
    -- perto aparece só o nome; segurando ALT aparece a opção (menu do Garden-UI)
    TriggerEvent('garden-ui:prompts', 'gardenia', show and { alt = true, title = Config.Name,
        items = { { key = '1', label = T('open'), act = 'open' } } } or nil)
end

local altPicked = false
AddEventHandler('garden-ui:choose', function(id, act)
    if id == 'gardenia' and act == 'open' then altPicked = true end
end)

local function setupPrompt()
    prompt = PromptRegisterBegin()
    PromptSetControlAction(prompt, Config.InteractKey)
    PromptSetText(prompt, CreateVarString(10, 'LITERAL_STRING', T('open')))
    PromptSetEnabled(prompt, true)
    PromptSetVisible(prompt, false)
    PromptSetStandardMode(prompt, true)
    PromptRegisterEnd(prompt)
end

local function hidePrompt()
    PromptSetVisible(prompt, false)
    gardenPrompt(false)
end

CreateThread(function()
    setupPrompt()
    while true do
        local sleep = 800
        if ped and DoesEntityExist(ped) and not shopOpen then
            local dist = #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(ped))
            if dist < Config.InteractDistance then
                sleep = 0
                local pressed
                if gardenUI() then
                    PromptSetVisible(prompt, false)
                    gardenPrompt(true)
                    pressed = altPicked
                    altPicked = false
                else
                    gardenPrompt(false)
                    PromptSetVisible(prompt, true)
                    pressed = PromptHasStandardModeCompleted(prompt)
                end
                if pressed then
                    hidePrompt()
                    TriggerServerEvent('garden_gardenia:server:open')
                    Wait(500)
                end
            else
                if dist < 15.0 then sleep = 100 end
                hidePrompt()
            end
        else
            hidePrompt()
        end
        Wait(sleep)
    end
end)

-- ---------------------------------------------------------------------------
-- Lojinha (NUI)
-- ---------------------------------------------------------------------------
RegisterNetEvent('garden_gardenia:client:openShop', function(data)
    if not data then return end
    shopOpen = true
    SetNuiFocus(true, true)
    data.action, data.lang, data.name = 'open', lang, Config.Name
    SendNUIMessage(data)
    if ped then TaskTurnPedToFaceEntity(ped, PlayerPedId(), 2000) end
end)

RegisterNetEvent('garden_gardenia:client:refresh', function(data)
    if not data then return end
    data.action = 'refresh'
    SendNUIMessage(data)
end)

RegisterNUICallback('close', function(_, cb)
    shopOpen = false
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('sell', function(body, cb)
    TriggerServerEvent('garden_gardenia:server:sell', body.sales or {})
    cb('ok')
end)

RegisterNUICallback('buy', function(body, cb)
    TriggerServerEvent('garden_gardenia:server:buy', body.item, body.amount)
    cb('ok')
end)

RegisterNUICallback('lang', function(body, cb)
    if Config.Text[body.lang] then
        lang = body.lang
        SetResourceKvp('gardenia_lang', lang)
        PromptSetText(prompt, CreateVarString(10, 'LITERAL_STRING', T('open')))
        if gShown then gShown = false gardenPrompt(true) end
    end
    cb('ok')
end)

-- ---------------------------------------------------------------------------
-- Comandos de admin (o servidor confere a permissão)
-- ---------------------------------------------------------------------------
RegisterNetEvent('garden_gardenia:client:teleport', function()
    local l = loc()
    if not l then return end
    local c, p = l.coords, PlayerPedId()
    RequestCollisionAtCoord(c.x, c.y, c.z)
    SetEntityCoords(p, c.x + 2.0, c.y + 2.0, c.z + 1.0, false, false, false, false)
    Wait(800)
    SetEntityCoords(p, c.x + 2.0, c.y + 2.0, groundZ(c.x, c.y, c.z), false, false, false, false)
end)

RegisterNetEvent('garden_gardenia:client:coords', function()
    local p = PlayerPedId()
    local c = GetEntityCoords(p)
    print(("{ name = 'NOME', coords = vec4(%.2f, %.2f, %.2f, %.2f) },"):format(c.x, c.y, c.z, GetEntityHeading(p)))
    toast('info', 'coords')
end)

-- ---------------------------------------------------------------------------
-- Início / fim
-- ---------------------------------------------------------------------------
local function start() TriggerServerEvent('garden_gardenia:server:request') end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', start)
AddEventHandler('onClientResourceStart', function(res)
    if res == GetCurrentResourceName() then Wait(2000) start() end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    despawn()
    if blip then RemoveBlip(blip) end
    if prompt then PromptDelete(prompt) end
    gardenPrompt(false)
    if shopOpen then SetNuiFocus(false, false) end
end)
