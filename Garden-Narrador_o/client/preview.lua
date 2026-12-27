-- ============================================================================
--  Garden-Narrador · cliente: catálogo das caixinhas e PRÉVIA 3D (só o dono)
--  NPC: aparece na sua frente girando devagar · objeto: prévia padrão do Garden-UI
-- ============================================================================
local PV = { ped = nil, cam = nil, run = 0 }

local function camOff()
    if PV.cam then RenderScriptCams(false, true, 350, true, true, 0) DestroyCam(PV.cam, false) PV.cam = nil end
end
local function pedOff()
    PV.run = PV.run + 1
    if PV.ped and DoesEntityExist(PV.ped) then SetEntityAsMissionEntity(PV.ped, true, true) DeleteEntity(PV.ped) end
    PV.ped = nil
end
local function stopAll(keepCam)
    pedOff()
    if GardenPreview then pcall(GardenPreview.stop) end
    if not keepCam then camOff() end
end

-- ponto no chão a "dist" metros na frente do jogador
local function spot(dist)
    local p = PlayerPedId()
    local c = GetEntityCoords(p)
    local f = GetEntityForwardVector(p)
    local x, y = c.x + f.x * dist, c.y + f.y * dist
    local ok, gz = GetGroundZFor_3dCoord(x, y, c.z + 1.0, false)
    return x, y, (ok and gz > 0.0) and gz or (c.z - 1.0), GetEntityHeading(p)
end

local function showPed(model)
    local h = joaat(model)
    if not IsModelInCdimage(h) or not IsModelAPed(h) then return false end
    RequestModel(h, false)
    local lim = GetGameTimer() + 6000
    while not HasModelLoaded(h) and GetGameTimer() < lim do Wait(10) end
    if not HasModelLoaded(h) then return false end
    if GardenPreview then pcall(GardenPreview.stop) end
    pedOff()
    local run = PV.run
    local x, y, z, ph = spot(2.6)
    local e = CreatePed(h, x, y, z, (ph + 180.0) % 360.0, false, false, false, false)
    Citizen.InvokeNative(0x283978A15512B2FE, e, true)    -- _SET_RANDOM_OUTFIT_VARIATION
    SetModelAsNoLongerNeeded(h)
    SetEntityAsMissionEntity(e, true, true)
    SetBlockingOfNonTemporaryEvents(e, true)
    SetEntityInvincible(e, true)
    SetEntityCanBeDamaged(e, false)
    SetEntityCollision(e, false, false)
    FreezeEntityPosition(e, true)
    PV.ped = e
    -- câmera na altura do peito, olhando um pouco ao lado para o painel não cobrir o NPC
    local mn, mx = GetModelDimensions(h)
    local ht = math.max(0.6, mx.z - mn.z)
    local size = math.max(ht, mx.x - mn.x, mx.y - mn.y)
    local cz = z + ht * 0.55
    local pc = GetEntityCoords(PlayerPedId())
    local dx, dy = pc.x - x, pc.y - y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.01 then dx, dy, len = 0.0, 1.0, 1.0 end
    dx, dy = dx / len, dy / len
    local dist = math.max(1.6, size * 1.55)
    local camX, camY = x + dx * dist, y + dy * dist
    local rx, ry = dy, -dx                                  -- direita de quem olha
    if not PV.cam then
        PV.cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
        SetCamFov(PV.cam, 42.0)
        RenderScriptCams(true, true, 450, true, true, 0)
    end
    SetCamCoord(PV.cam, camX, camY, cz + ht * 0.08)
    PointCamAtCoord(PV.cam, x + rx * size * 0.42, y + ry * size * 0.42, cz)
    CreateThread(function()
        local hd, last = (ph + 180.0) % 360.0, GetGameTimer()
        while PV.run == run and PV.ped == e and DoesEntityExist(e) do
            local now = GetGameTimer()
            hd = (hd + 32.0 * (now - last) / 1000.0) % 360.0
            last = now
            SetEntityHeading(e, hd)
            Wait(0)
        end
    end)
    return true
end

local function showProp(model)
    if not GardenPreview then return false end
    pedOff()
    camOff()
    local x, y, z, ph = spot(1.8)
    return GardenPreview.show({ model = model, at = { x = x, y = y, z = z + 0.6, h = ph }, spin = 35 })
end

RegisterNUICallback('x_pv', function(d, cb)
    cb(1)
    local model = tostring(d.model or ''):gsub('[^%w_]', '')
    if model == '' then stopAll() SendNUIMessage({ action = 'pvEnd' }) return end
    CreateThread(function()
        local ok
        if d.kind == 'ped' then ok = showPed(model) else ok = showProp(model) end
        if not ok then stopAll() SendNUIMessage({ action = 'pvEnd' }) lib.notify({ description = (NarrLang == 'en' and 'Model not found: ' or 'Modelo não existe: ') .. model, type = 'error' }) end
    end)
end)
RegisterNUICallback('x_pvStop', function(_, cb) cb(1) stopAll() end)

-- catálogo: chega junto com o painel
local function sendCatalog(force)
    CreateThread(function()
        local c = lib.callback.await('narr:catalog', false, force == true)
        if c then SendNUIMessage({ action = 'catalog', data = c }) end
    end)
end
RegisterNetEvent('narr:open', function() sendCatalog(false) end)
RegisterNUICallback('x_catalog', function(_, cb) cb(1) sendCatalog(false) end)

AddEventHandler('narr:closePanel', function() stopAll() end)
AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then stopAll() end end)
