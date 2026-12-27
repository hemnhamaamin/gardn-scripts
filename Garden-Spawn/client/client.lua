-- ============================================================================
--  Garden Spawn · cliente (base: rsg-spawn da RSG Framework)
--  Personagem novo: tela Garden com as cidades + câmera sobrevoando a cidade
--  Personagem existente: volta para a última posição
-- ============================================================================
local RSGCore = exports['rsg-core']:GetCoreObject()

local TXT = {
    pt = { cid = 'ID de cidadão: ', loading = 'Carregando...' },
    en = { cid = 'Citizen ID: ', loading = 'Loading...' },
}
local function L(k) return (TXT[Config.Language] or TXT.pt)[k] end

local function randomTip()
    local list = Config.RandomTips[Config.Language] or Config.RandomTips.pt or {}
    if #list == 0 then return '' end
    return list[math.random(1, #list)]
end

local function loadingCard(PlayerData)
    if not Config.LoadingCard then return end
    local c = PlayerData.charinfo or {}
    Citizen.InvokeNative(0x1E5B70E53DB661E5, 1122662550, 347053089, 0, (c.firstname or '') .. ' ' .. (c.lastname or ''),
        L('cid') .. (PlayerData.citizenid or ''), L('loading') .. ' ' .. randomTip())
    Wait(Config.LoadingCardTime or 6000)
end

local function finishLoad(revive)
    if Config.AutoDualWield then
        CreateThread(function() Wait(2000) TriggerEvent('rsg-weapons:client:AutoDualWield') end)
    end
    ShutdownLoadingScreen()
    if revive then ExecuteCommand('revive') end
    TriggerServerEvent('RSGCore:Server:OnPlayerLoaded')
    TriggerEvent('RSGCore:Client:OnPlayerLoaded')
end

-- acha o chão de verdade perto do ponto (o z do config é só uma referência)
local function groundAt(x, y, z)
    for _, dz in ipairs({ 2.0, 6.0, 15.0, 40.0 }) do
        local ok, gz = GetGroundZFor_3dCoord(x, y, z + dz, false)
        if ok and gz and math.abs(gz - z) < dz + 3.0 then return gz end
    end
    return z
end

-- ---------------------------------------------------------------------------
-- Personagem que já existe
-- ---------------------------------------------------------------------------
RegisterNetEvent('rsg-spawn:client:setupSpawnUI', function(cData, new)
    if new == false then
        TriggerEvent('rsg-spawn:client:existingplayer')
        pcall(function() exports.weathersync:setSyncEnabled(true) end)
    else
        TriggerEvent('rsg-spawn:client:newplayer')
    end
end)

RegisterNetEvent('rsg-spawn:client:existingplayer', function()
    local PlayerData = RSGCore.Functions.GetPlayerData()
    loadingCard(PlayerData)
    DoScreenFadeOut(1000)
    exports['rsg-appearance']:ApplySkin()
    local ped = PlayerPedId()
    SetEntityHealth(ped, PlayerData.metadata['health'] or GetEntityMaxHealth(ped))
    SetEntityCoords(ped, PlayerData.position.x, PlayerData.position.y, PlayerData.position.z)
    SetEntityHeading(ped, PlayerData.position.w)
    SetEntityCollision(ped, true, true)
    FreezeEntityPosition(ped, false)
    SetEntityVisible(ped, true)
    finishLoad(false)
    DoScreenFadeIn(1000)
end)

-- ---------------------------------------------------------------------------
-- Escolha da cidade (personagem novo)
-- ---------------------------------------------------------------------------
local choosing = false
local cam = nil
local orbit = { token = 0 }
local current = nil

local function locById(id)
    for _, l in ipairs(Config.SpawnLocations) do if l.id == id then return l end end
end

local function camCfg(loc)
    local C, c = Config.Camera, loc.cam or {}
    return c.dist or C.Distance, c.height or C.Height, c.speed or C.Speed
end

-- o personagem (invisível e parado) vai junto para a cidade: assim o mapa carrega em volta da câmera
local function parkPlayerAt(loc)
    local ped = PlayerPedId()
    local c = loc.coords
    SetEntityVisible(ped, false, false)
    SetEntityCollision(ped, false, false)
    FreezeEntityPosition(ped, true)
    SetEntityCoordsNoOffset(ped, c.x, c.y, c.z + 1.0, false, false, false)
    RequestCollisionAtCoord(c.x, c.y, c.z)
    local limit = GetGameTimer() + 4000
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < limit do Wait(50) end
end

local function startOrbit(loc)
    orbit.token = orbit.token + 1
    local my = orbit.token
    local center = loc.center or vector3(loc.coords.x, loc.coords.y, loc.coords.z)
    local dist, height, speed = camCfg(loc)
    local gz = groundAt(center.x, center.y, center.z)
    local angle = math.random(0, 359) + 0.0
    if not cam or not DoesCamExist(cam) then cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true) end
    SetCamFov(cam, Config.Camera.Fov or 50.0)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 0, true, true)
    CreateThread(function()
        local last = GetGameTimer()
        while my == orbit.token and choosing do
            local now = GetGameTimer()
            angle = (angle + speed * (now - last) / 1000.0) % 360.0
            last = now
            local r = math.rad(angle)
            SetCamCoord(cam, center.x + math.cos(r) * dist, center.y + math.sin(r) * dist, gz + height)
            PointCamAtCoord(cam, center.x, center.y, gz + 4.0)
            Wait(0)
        end
    end)
end

local function showCity(id)
    local loc = locById(id)
    if not loc or (current and current.id == id) then return end
    current = loc
    DoScreenFadeOut(350)
    local t = GetGameTimer() + 600
    while not IsScreenFadedOut() and GetGameTimer() < t do Wait(10) end
    parkPlayerAt(loc)
    startOrbit(loc)
    Wait(250)
    DoScreenFadeIn(600)
end

local function nuiLocations()
    local lang = Config.Language
    local out = {}
    for i, l in ipairs(Config.SpawnLocations) do
        out[i] = {
            id = l.id, label = l.label,
            region = type(l.region) == 'table' and l.region or { pt = l.region or '', en = l.region or '' },
            desc = type(l.desc) == 'table' and l.desc or { pt = l.desc or '', en = l.desc or '' },
            tags = l.tags or { pt = {}, en = {} },
            x = l.coords.x, y = l.coords.y,
        }
    end
    return out, lang
end

local function OpenNUI()
    choosing = true
    current = nil
    local ped = PlayerPedId()
    -- aplica a roupa agora (o personagem está escondido): na chegada ele já aparece pronto
    pcall(function() exports['rsg-appearance']:ApplySkin() end)
    SetEntityVisible(ped, false, false)
    FreezeEntityPosition(ped, true)
    local locs, lang = nuiLocations()
    SetNuiFocus(true, true)
    SendNUIMessage({ type = 'OPEN_SPAWN_MENU', locations = locs, lang = lang })
    showCity(Config.SpawnLocations[1].id)
    ShutdownLoadingScreen()
end

-- a câmera desce do sobrevoo até as costas do personagem e ele aparece no lugar
local function arriveAt(loc)
    local ped = PlayerPedId()
    local c = loc.coords
    local gz = groundAt(c.x, c.y, c.z)
    SetEntityCoordsNoOffset(ped, c.x, c.y, gz + 1.0, false, false, false)
    SetEntityHeading(ped, c.w or 0.0)
    local h = math.rad(c.w or 0.0)
    local back = vector3(math.sin(h) * 3.2, -math.cos(h) * 3.2, 0.0)
    local endCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamCoord(endCam, c.x + back.x, c.y + back.y, gz + 2.1)
    PointCamAtCoord(endCam, c.x, c.y, gz + 1.3)
    SetCamFov(endCam, 45.0)
    orbit.token = orbit.token + 1
    SetCamActiveWithInterp(endCam, cam, Config.Camera.ArriveMs or 2600, 1, 1)
    Wait(math.floor((Config.Camera.ArriveMs or 2600) * 0.55))
    SetEntityCollision(ped, true, true)
    SetEntityVisible(ped, true, false)
    FreezeEntityPosition(ped, false)
    Wait(math.floor((Config.Camera.ArriveMs or 2600) * 0.45) + 200)
    RenderScriptCams(false, true, 900, true, true)
    Wait(900)
    if DoesCamExist(endCam) then DestroyCam(endCam, false) end
    if cam and DoesCamExist(cam) then DestroyCam(cam, false) end
    cam = nil
end

local function SpawnChar(coords)
    -- sem a tela de escolha (Config.SelectLocations = false)
    local PlayerData = RSGCore.Functions.GetPlayerData()
    loadingCard(PlayerData)
    DoScreenFadeOut(1000)
    exports['rsg-appearance']:ApplySkin()
    local ped = PlayerPedId()
    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, true, true, true)
    SetEntityHeading(ped, coords.w)
    SetEntityCollision(ped, true, true)
    FreezeEntityPosition(ped, false)
    SetEntityVisible(ped, true)
    finishLoad(true)
    DoScreenFadeIn(1000)
end

RegisterNUICallback('preview', function(data, cb)
    cb('ok')
    if choosing and data and data.id then showCity(data.id) end
end)

RegisterNUICallback('spawnSelected', function(data, cb)
    cb('ok')
    if not choosing then return end
    local loc = locById(data.locationId) or current or Config.SpawnLocations[1]
    if not current or current.id ~= loc.id then showCity(loc.id) Wait(600) end
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'CLOSE_MENU' })
    arriveAt(loc)
    choosing = false
    finishLoad(true)
    TriggerEvent('rsg-spawn:client:arrived', loc.id)
end)

RegisterNetEvent('rsg-spawn:client:newplayer', function()
    if not Config.SelectLocations then
        SpawnChar(Config.SpawnLocation.coords)
    else
        OpenNUI()
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() or not choosing then return end
    SetNuiFocus(false, false)
    RenderScriptCams(false, false, 0, true, true)
    if cam and DoesCamExist(cam) then DestroyCam(cam, false) end
    local ped = PlayerPedId()
    SetEntityVisible(ped, true, false)
    SetEntityCollision(ped, true, true)
    FreezeEntityPosition(ped, false)
end)
