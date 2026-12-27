local RSGCore = exports['rsg-core']:GetCoreObject()

local cached_player_skins = {}
local randommodels = { "mp_male", "mp_female" } -- Garden: slot vazio mostra o boneco padrão (a criação é pelo boneco; ped é VIP)

local charPed = nil
local loadScreenCheckState = false

local DataSkin = nil
local cam = nil
local fixedCam = nil
local spawnThread = nil
local selectingChar = true

-- Garden: tela preta desde o começo (a pessoa não pode ver/cair em Valentine antes do teatro)
DoScreenFadeOut(0)
CreateThread(function()
    while true do
        Wait(0)
        if not IsScreenFadedOut() and selectingChar and not IsScreenFadingIn() then DoScreenFadeOut(0) end
        if NetworkIsSessionStarted() then
            Wait(500)
            TriggerEvent('rsg-multicharacter:client:chooseChar')
            return
        end
    end
end)

---------------------------------------------------------------------------
-- Garden Studios · cena e efeito fantasma
---------------------------------------------------------------------------
local ghostToken = 0
local sceneGround = nil      -- altura real do chão na coordenada (calculada quando o interior carrega)
local sceneInterior = 0
local sceneRoom = 0          -- sala do interior onde o fantasma fica (pega com o jogador em cima do ponto)

local function sceneVectors()
    local p = Config.Scene.Ped
    local h = math.rad(p.w)
    local fwd = vector3(-math.sin(h), math.cos(h), 0.0)
    local right = vector3(math.cos(h), math.sin(h), 0.0)
    -- o ped é posicionado pela cintura: chão + PedRoot (se o chão não foi achado, usa o z do config)
    local z = sceneGround and (sceneGround + (Config.Scene.PedRoot or 1.0)) or p.z
    return vector3(p.x, p.y, z), fwd, right
end

local function useScenario()
    return Config.Scene.Scenario and Config.Scene.Scenario ~= ''
end

local function sceneCamera()
    local pos, fwd, right = sceneVectors()
    local S = Config.Scene
    local float = (Config.Ghost.Enabled and not useScenario()) and Config.Ghost.Float or 0.0
    local camPos = pos + fwd * S.CamDistance + right * S.CamSide + vector3(0.0, 0.0, S.CamHeight + float)
    local target = pos + right * S.CamSide + vector3(0.0, 0.0, S.CamHeight - 0.15 + float)
    return camPos, target
end

-- Garden: coloca o ped na sala do interior (teatro); sem isso ele fica invisível lá dentro
local function putInRoom(ent)
    if sceneInterior == 0 or not DoesEntityExist(ent) then return end
    local room = sceneRoom
    if not room or room == 0 then room = Citizen.InvokeNative(0x47C2A06D4F5F424B, PlayerPedId(), Citizen.ResultAsInteger()) end -- GET_ROOM_KEY_FROM_ENTITY
    if room and room ~= 0 then Citizen.InvokeNative(0x52923C4710DD9907, ent, sceneInterior, room) end -- FORCE_ROOM_FOR_ENTITY
end

local function stopGhost()
    ghostToken = ghostToken + 1
end

local function startGhost(ped)
    stopGhost()
    local my = ghostToken
    local G = Config.Ghost
    local pos = sceneVectors()
    CreateThread(function()
        local start = GetGameTimer()
        local lastRoom = 0
        local scen = useScenario()
        SetEntityVisible(ped, true, false)
        if scen then
            -- em pé no chão de verdade, com animação (sem braços duros)
            SetEntityCollision(ped, true, true)
            FreezeEntityPosition(ped, false)
            SetEntityCoordsNoOffset(ped, pos.x, pos.y, pos.z, false, false, false)
            SetEntityHeading(ped, Config.Scene.Ped.w)
            Wait(100)
            PlaceEntityOnGroundProperly(ped, true)
            putInRoom(ped)
            ClearPedTasksImmediately(ped)
            TaskStartScenarioInPlace(ped, joaat(Config.Scene.Scenario), -1, true, false, false, false)
            Wait(300)
            FreezeEntityPosition(ped, true)
        else
            FreezeEntityPosition(ped, true)
            SetEntityCollision(ped, false, false)
        end
        while my == ghostToken and DoesEntityExist(ped) do
            local now = GetGameTimer()
            local t = (now - start) / 1000.0
            if G.Enabled then
                local fade = math.min(1.0, (now - start) / G.FadeInMs)
                local pulse = (math.sin(t * G.PulseSpeed) + 1.0) / 2.0
                local alpha = math.floor((G.AlphaMin + (G.AlphaMax - G.AlphaMin) * pulse) * fade)
                -- Garden: dentro de interior (teatro) o jogo não desenha ped transparente -> fica sólido
                if sceneInterior ~= 0 and G.SolidInInterior ~= false then ResetEntityAlpha(ped) else SetEntityAlpha(ped, alpha, false) end
                if not scen then
                    local z = pos.z + G.Float + math.sin(t * 1.3) * G.FloatSwing
                    SetEntityCoordsNoOffset(ped, pos.x, pos.y, z, false, false, false)
                end
                if now - (lastRoom or 0) > 400 then lastRoom = now putInRoom(ped) end
                local L = G.Light
                if L then DrawLightWithRange(pos.x, pos.y, pos.z + 0.6, L.r, L.g, L.b, L.range, L.intensity * (0.6 + 0.4 * pulse) * fade) end
            elseif G.Light then
                DrawLightWithRange(pos.x, pos.y, pos.z + 0.6, 255, 255, 255, 5.5, 20.0)
            end
            Wait(0)
        end
    end)
end

local function loadModel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
    end
end

local function cleanPed(ped)
    stopGhost()
    if ped and DoesEntityExist(ped) then
        local model = GetEntityModel(ped)
        SetEntityAsMissionEntity(ped, true, true)
        DeleteEntity(ped)
        SetModelAsNoLongerNeeded(model)
        charPed = nil
    end
end

local function baseModel(sex)
    local partsBody = (sex == 'mp_male') and {
        {0x158cb7f2, true}, --head
        {361562633, true},  --hair
        {62321923, true},   --hand
        {3550965899, true}, --legs
        {612262189, true},  --Eye
        {319152566, true},
        {0x2CD2CB71, true}, -- shirt
        {0x151EAB71, true}, -- bots
        {0x1A6D27DD, true}  -- pants
    } or {
        {0x1E6FDDFB, true}, -- head
        {272798698, true},  -- hair
        {869083847, true},  -- Eye
        {736263364, true},  -- hand
        {0x193FCEC4, true}, -- shirt
        {0x285F3566, true}, -- pants
        {0x134D7E03, true}  -- bots
    }
    for _, part in ipairs(partsBody) do
        if charPed and DoesEntityExist(charPed) then
            ApplyShopItemToPed(charPed, part[1], part[2], true, true)
        end
    end
end

local function initializePedModel(appearanceData, coords, heading)
    if spawnThread then TerminateThread(spawnThread) end
    spawnThread = CreateThread(function()
        local modelName
        local modelHash
        local skinTable, clothesTable
        if appearanceData and appearanceData.skin then
            DataSkin = appearanceData.skin
            modelName = appearanceData.skin.model or ((tonumber(appearanceData.skin.sex) == 1) and "mp_male" or "mp_female")
            skinTable = appearanceData.skin
            clothesTable = appearanceData.clothes or {}
        else
            modelName = randommodels[math.random(#randommodels)]
        end
        modelHash = joaat(modelName)

        loadModel(modelHash)
        local gpos = sceneVectors()
        charPed = CreatePed(modelHash, coords.x, coords.y, gpos.z, heading, false, false)
        SetEntityCoordsNoOffset(charPed, coords.x, coords.y, gpos.z, false, false, false)
        if not (sceneInterior ~= 0 and Config.Ghost.SolidInInterior ~= false) then SetEntityAlpha(charPed, 0, false) end
        -- Garden: ped criado dentro de interior (teatro) precisa ser colocado na sala, senão fica invisível
        putInRoom(charPed)

        FreezeEntityPosition(charPed, false)
        SetEntityInvincible(charPed, true)
        SetBlockingOfNonTemporaryEvents(charPed, true)

        local readyLimit = GetGameTimer() + 3000
        while not IsPedReadyToRender(charPed) and GetGameTimer() < readyLimit do Wait(1) end

        if skinTable and skinTable.model then
            -- Garden: personagem salvo como ped -> só aplica a roupa (outfit) escolhida
            Citizen.InvokeNative(0x77FF8D35EEC6BBC4, charPed, math.tointeger(tonumber(skinTable.outfit) or 0) or 0, false)
            Citizen.InvokeNative(0xCC8CA3E88256E58F, charPed, false, true, true, true, false)
        elseif skinTable then
            exports['rsg-appearance']:ApplySkinMultiChar(skinTable, charPed, clothesTable)
        elseif modelName == 'mp_male' or modelName == 'mp_female' then
            baseModel(modelName)
        else
            Citizen.InvokeNative(0x77FF8D35EEC6BBC4, charPed, 0, false)
            Citizen.InvokeNative(0xCC8CA3E88256E58F, charPed, false, true, true, true, false)
        end
        Wait(50)
        if charPed and DoesEntityExist(charPed) then startGhost(charPed) end
    end)
end

local function skyCam(bool)
    if Config.Scene.Hour then
        exports.weathersync:setMyTime(Config.Scene.Hour, 0, 0, 0, true) -- SYNC OFF
    end
    if bool then
        DoScreenFadeIn(1000)
        if Config.Scene.Blur then -- Garden: desfoque opcional (desligado para ver o teatro)
            SetTimecycleModifier('hud_def_blur')
            SetTimecycleModifierStrength(1.0)
        end
        local camPos, target = sceneCamera()
        -- câmera de entrada: começa no alto e desce até o fantasma
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA")
        SetCamCoord(cam, camPos.x, camPos.y, camPos.z + Config.Scene.IntroHeight)
        PointCamAtCoord(cam, target.x, target.y, target.z)
        SetCamFov(cam, Config.Scene.CamFov + 10.0)
        SetCamActive(cam, true)
        fixedCam = CreateCam("DEFAULT_SCRIPTED_CAMERA")
        SetCamCoord(fixedCam, camPos.x, camPos.y, camPos.z)
        PointCamAtCoord(fixedCam, target.x, target.y, target.z)
        SetCamFov(fixedCam, Config.Scene.CamFov)
        SetCamActive(fixedCam, true)
        SetCamActiveWithInterp(fixedCam, cam, Config.Scene.IntroTime, true, true)
        RenderScriptCams(true, false, 1, true, true)
        Wait(Config.Scene.IntroTime)
        if cam and DoesCamExist(cam) then DestroyCam(cam) end
    else
        SetTimecycleModifier('default')
        if cam and DoesCamExist(cam) then
            SetCamActive(cam, false)
            DestroyCam(cam, true)
        end
        cam = nil
        RenderScriptCams(false, false, 1, true, true)
        FreezeEntityPosition(PlayerPedId(), false)
    end
end

-- Handlers

AddEventHandler('onResourceStop', function(resource)
    if (GetCurrentResourceName() ~= resource) then return end
    selectingChar = false
    SetTimecycleModifier('default')
    DestroyAllCams(true)
    RenderScriptCams(false, false, 0, true, false)
    cam = nil
    fixedCam = nil
    FreezeEntityPosition(PlayerPedId(), false)
    cleanPed(charPed)
    DataSkin = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "ui", toggle = false })
end)

local function openCharMenu(bool)
    RSGCore.Functions.TriggerCallback("rsg-multicharacter:server:GetNumberOfCharacters", function(result)
        SetNuiFocus(bool, bool)
        SendNUIMessage({
            action = "ui",
            toggle = bool,
            nChar = type(result) == 'table' and result.total or result,
            unlocked = type(result) == 'table' and result.unlocked or nil,
            used = type(result) == 'table' and result.used or nil,
            vipText = Config.VipSlotText and Config.VipSlotText[Config.Language or 'pt'] or nil,
            lang = Config.Language or 'pt',
        })
        skyCam(bool)
        Wait(100)
        if not loadScreenCheckState then
            TriggerEvent('garden-loadscreen:fadeOut')   -- música e tela da loadscreen somem devagar
            Wait(1200)
            ShutdownLoadingScreenNui()
            loadScreenCheckState = true
        end
    end)
end

RegisterNetEvent('rsg-multicharacter:client:closeNUI', function()
    selectingChar = false
    cleanPed(charPed)
    SetNuiFocus(false, false)
end)

RegisterNetEvent('rsg-multicharacter:client:chooseChar', function()
    selectingChar = true
    local ped = PlayerPedId()
    SetEntityVisible(ped, false, false)
    SetNuiFocus(false, false)
    DoScreenFadeOut(10)
    Wait(1000)
    -- o jogador (invisível) fica no MESMO lugar do fantasma (mesma sala do teatro), para o interior carregar certo
    local p = Config.Scene.Ped
    FreezeEntityPosition(ped, true)
    SetEntityCollision(ped, false, false)
    SetEntityCoords(ped, p.x, p.y, p.z)
    RequestCollisionAtCoord(p.x, p.y, p.z)
    -- Garden: carrega o interior (teatro) antes de mostrar a cena; sem isso aparece o céu
    local interior = GetInteriorAtCoords(p.x, p.y, p.z)
    sceneInterior = interior or 0
    if interior and interior ~= 0 then
        PinInteriorInMemory(interior)
        local limit = GetGameTimer() + 10000
        while not IsInteriorReady(interior) and GetGameTimer() < limit do Wait(100) end
    end
    local limit2 = GetGameTimer() + 8000
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < limit2 do Wait(100) end
    -- Garden: acha o chão de verdade (a coordenada pode ter sido pega na altura da cintura)
    local okG, gz = GetGroundZFor_3dCoord(p.x, p.y, p.z + 1.0, false)
    if okG and gz and math.abs(gz - p.z) < 2.0 then sceneGround = gz end
    -- guarda a sala do ponto do fantasma antes de tirar o jogador dali
    sceneRoom = (sceneInterior ~= 0) and (Citizen.InvokeNative(0x47C2A06D4F5F424B, ped, Citizen.ResultAsInteger()) or 0) or 0
    TriggerEvent('garden-loadscreen:fadeOut')   -- música e tela da loadscreen somem devagar
    Wait(1500)
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
    Wait(10)
    openCharMenu(true)
    -- Garden: o seu ped fica invisível, parado e ATRÁS da câmera (mesma sala), sem cair e sem aparecer na frente
    local _, fwd = sceneVectors()
    local hide = vector3(p.x, p.y, p.z) + fwd * (Config.Scene.CamDistance + 1.5)
    local hz = sceneGround and (sceneGround + (Config.Scene.PedRoot or 1.0)) or p.z
    while selectingChar do
        ped = PlayerPedId()
        SetEntityVisible(ped, false, false)
        SetEntityCollision(ped, false, false)
        FreezeEntityPosition(ped, true)
        if #(GetEntityCoords(ped) - vector3(hide.x, hide.y, hz)) > 0.5 then
            SetEntityCoordsNoOffset(ped, hide.x, hide.y, hz, false, false, false)
        end
        Wait(100)
    end
    SetEntityCollision(PlayerPedId(), true, true)
end)

-- NUI
RegisterNUICallback('cDataPed', function(data, cb) -- Visually seeing the char
    local cData = data.cData
    cleanPed(charPed)

    if cData ~= nil then
        if cached_player_skins[cData.citizenid] then
            initializePedModel(cached_player_skins[cData.citizenid], vector3(Config.Scene.Ped.x, Config.Scene.Ped.y, Config.Scene.Ped.z), Config.Scene.Ped.w)
            cb('ok')
        else
            RSGCore.Functions.TriggerCallback('rsg-multicharacter:server:getAppearance', function(appearance)
                cached_player_skins[cData.citizenid] = appearance
                initializePedModel(appearance, vector3(Config.Scene.Ped.x, Config.Scene.Ped.y, Config.Scene.Ped.z), Config.Scene.Ped.w)
                cb('ok')
            end, cData.citizenid)
        end
    else
        DataSkin = nil
        initializePedModel(nil, vector3(Config.Scene.Ped.x, Config.Scene.Ped.y, Config.Scene.Ped.z), Config.Scene.Ped.w)
        cb('ok')
    end
end)

RegisterNUICallback('closeUI', function(data, cb)
    selectingChar = false
    DoScreenFadeOut(10)
    openCharMenu(false)
    TriggerServerEvent('rsg-multicharacter:server:loadUserData', data)
    cleanPed(charPed)
    cb('ok')
end)

RegisterNUICallback('disconnectButton', function(data, cb)
    cleanPed(charPed)
    TriggerServerEvent('rsg-multicharacter:server:disconnect')
    cb('ok')
end)

RegisterNUICallback('selectCharacter', function(data, cb)
    selectingChar = false
    local cData = data.cData
    if DataSkin ~= nil then
        DoScreenFadeOut(10)
        TriggerServerEvent('rsg-multicharacter:server:loadUserData', cData)
        openCharMenu(false)
        cleanPed(charPed)
        Wait(5000)
        TriggerServerEvent('rsg-appearance:server:LoadSkin')
        Wait(500)
        TriggerServerEvent('rsg-appearance:server:LoadClothes', 1)
    else
        DoScreenFadeOut(10)
        TriggerServerEvent('rsg-multicharacter:server:loadUserData', cData, true)
        openCharMenu(false)
        cleanPed(charPed)
    end
    cb('ok')
end)

RegisterNUICallback('setupCharacters', function(data, cb) -- Present char info
    RSGCore.Functions.TriggerCallback("rsg-multicharacter:server:setupCharacters", function(result)
        cached_player_skins = {}
        SendNUIMessage({
            action = "setupCharacters",
            characters = result
        })
    end)
    cb('ok')
end)

RegisterNUICallback('removeBlur', function(data, cb)
    SetTimecycleModifier('default')
    cb('ok')
end)

RegisterNUICallback('createNewCharacter', function(data, cb) -- Creating a char
    local cData = data
    selectingChar = false
    DoScreenFadeOut(150)
    local sex = cData.gender == 1 and `mp_male` or `mp_female`
    Wait(200)
    openCharMenu(false)
    DestroyAllCams(true)
    cleanPed(charPed)
    DoScreenFadeIn(1000)
    FreezeEntityPosition(PlayerPedId(), false)
    TriggerEvent('rsg-appearance:client:OpenCreator', data)
    Wait(500)
    cb('ok')
end)

RegisterNUICallback('removeCharacter', function(data, cb) -- Removing a char
    TriggerServerEvent('rsg-multicharacter:server:deleteCharacter', data.citizenid)
    Wait(200)
    RSGCore.Functions.TriggerCallback("rsg-multicharacter:server:setupCharacters", function(result)
        SendNUIMessage({ action = "setupCharacters", characters = result })
    end)
    TriggerEvent('rsg-multicharacter:client:chooseChar')
    cb('ok')
end)

-- unstick player from start location
CreateThread(function()
    if LocalPlayer.state['isLoggedIn'] then
        exports['rsg-core']:createPrompt('unstick', vector3(-549.77, -3778.38, 238.60), RSGCore.Shared.Keybinds['J'], 'Set Me Free!', {
            type = 'client',
            event = 'rsg-multicharacter:client:unstick',
        })
    end
end)

RegisterNetEvent('rsg-multicharacter:client:unstick', function()
    SetEntityCoordsNoOffset(cache.ped, vector3(-169.47, 629.38, 114.03), true, true, true)
    FreezeEntityPosition(cache.ped, false)
end)


-- Garden: diagnóstico do fantasma (F8): /fantasma
RegisterCommand('fantasma', function()
    if not charPed or not DoesEntityExist(charPed) then print('[multichar] fantasma NÃO existe (charPed nil)') return end
    local c = GetEntityCoords(charPed)
    print(('[multichar] fantasma ok · coords %.2f %.2f %.2f · visível %s · alpha %s · interior %s · sala %s'):format(c.x, c.y, c.z,
        tostring(IsEntityVisible(charPed)), tostring(GetEntityAlpha(charPed)), tostring(sceneInterior),
        tostring(Citizen.InvokeNative(0x47C2A06D4F5F424B, charPed, Citizen.ResultAsInteger()))))
end, false)
