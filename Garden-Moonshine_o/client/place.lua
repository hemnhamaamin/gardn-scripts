-- ============================================================================
--  Garden Moonshine · cadastrar pontos com a mira (fantasma / marcador)
--  painel /moonshine > Colocar com a mira
-- ============================================================================
GMC = GMC or {}
local Aim = { pos = nil }

local K = { wheelUp = 0xCC1075A7, wheelDown = 0xFD0F0C2C, up = 0x6319DB71, down = 0x05CA7C52, shift = 0x8FFC75D6,
            confirm = 0xCEFD9220, cancel = 0x8CC9CD42, attack = 0x07CE1E61 }

local function aimThread()
    CreateThread(function()
        while GMC.placing do
            local ok, hit, _, endc = pcall(lib.raycast.fromCamera, 1 | 16, 4, Config.PlaceRange or 25.0)
            Aim.pos = (ok and hit) and endc or nil
            Wait(0)
        end
        Aim.pos = nil
    end)
end

local lastHud = ''
local function hud(d)
    local k = json.encode(d)
    if k == lastHud then return end
    lastHud = k
    d.action, d.show = 'aim', true
    SendNUIMessage(d)
end

local function marker(x, y, z)
    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, x, y, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.7, 0.7, 0.9, 43, 181, 216, 140, false, false, 2, false, nil, nil, false) -- DRAW_MARKER
end

-- d = { id?, shack, type, prop, label, blip, sprite }
function GMC.placeMode(d)
    local model = (d.prop and d.prop ~= '') and d.prop or nil
    local ghost, hash
    local ped = PlayerPedId()
    local c0 = GetEntityCoords(ped)
    if model then
        hash = joaat(model)
        if IsModelInCdimage(hash) then
            RequestModel(hash)
            local t = GetGameTimer() + 5000
            while not HasModelLoaded(hash) and GetGameTimer() < t do Wait(20) end
            if HasModelLoaded(hash) then
                ghost = CreateObject(hash, c0.x, c0.y, c0.z - 20.0, false, false, false)
                SetEntityCollision(ghost, false, false)
                SetEntityAlpha(ghost, 170, false)
                FreezeEntityPosition(ghost, true)
            end
        end
    end
    local heading, zoff = GetEntityHeading(ped), 0.0
    GMC.placing = true
    lastHud = ''
    aimThread()
    CreateThread(function()
        local done = false
        while GMC.placing do
            Wait(0)
            for _, k in pairs(K) do DisableControlAction(0, k, true) end
            local fine = IsDisabledControlPressed(0, K.shift)
            if IsDisabledControlJustPressed(0, K.wheelUp) then heading = heading + (fine and 1.0 or 7.5) end
            if IsDisabledControlJustPressed(0, K.wheelDown) then heading = heading - (fine and 1.0 or 7.5) end
            if IsDisabledControlPressed(0, K.up) then zoff = zoff + (fine and 0.002 or 0.01) end
            if IsDisabledControlPressed(0, K.down) then zoff = zoff - (fine and 0.002 or 0.01) end
            local pos = Aim.pos
            if pos then
                if ghost then
                    SetEntityCoordsNoOffset(ghost, pos.x, pos.y, pos.z + zoff, false, false, false)
                    SetEntityHeading(ghost, heading)
                else
                    marker(pos.x, pos.y, pos.z + zoff)
                end
            end
            local en = GMC.lang() == 'en'
            hud({ title = d.title or d.type, target = model or (en and 'point (no object)' or 'ponto (sem objeto)'), lock = pos ~= nil,
                info = ('%d°  ·  %+.2fm'):format(math.floor(heading % 360), zoff),
                keys = { { 'E', en and 'place' or 'colocar' }, { en and 'Wheel' or 'Roda', en and 'rotate' or 'girar' },
                    { '↑↓', en and 'height' or 'altura' }, { 'Shift', en and 'fine' or 'fino' }, { 'X', en and 'back' or 'voltar' } } })
            if pos and IsDisabledControlJustPressed(0, K.confirm) then
                local data = {}
                for k, v in pairs(d) do data[k] = v end
                -- o ponto fica na altura do personagem (chão + 1 m) para a distância da interação
                data.pos = { x = pos.x, y = pos.y, z = pos.z + zoff + (ghost and 0.0 or 1.0), h = heading % 360.0 }
                local ok = lib.callback.await('gms:adminPoint', false, data)
                if ok then done = true GMC.placing = false end
            end
            if IsDisabledControlJustPressed(0, K.cancel) then GMC.placing = false end
        end
        SendNUIMessage({ action = 'aim', show = false })
        if ghost and DoesEntityExist(ghost) then DeleteObject(ghost) end
        if hash then SetModelAsNoLongerNeeded(hash) end
        GMC.openAdmin(d.shack)
    end)
end

-- ---------------------------------------------------------------------------
-- painel de admin
-- ---------------------------------------------------------------------------
function GMC.openAdmin(focusShack)
    local d = lib.callback.await('gms:adminData', false)
    if not d then return end
    d.focus = focusShack
    GMC.open('admin', d)
end
RegisterNetEvent('gms:openAdmin', function() GMC.openAdmin() end)

RegisterNUICallback('adminRefresh', function(d, cb)
    local r = lib.callback.await('gms:adminData', false)
    if r then r.focus = d and d.focus end
    cb(r or {})
end)
RegisterNUICallback('adminShack', function(d, cb) cb({ ok = lib.callback.await('gms:adminShack', false, d) }) end)
RegisterNUICallback('adminImport', function(_, cb) cb({ n = lib.callback.await('gms:adminImport', false) }) end)
RegisterNUICallback('adminDeleteShack', function(d, cb) cb({ ok = lib.callback.await('gms:adminDeleteShack', false, d.id) }) end)
RegisterNUICallback('adminDeletePoint', function(d, cb) cb({ ok = lib.callback.await('gms:adminDeletePoint', false, d.id) }) end)
RegisterNUICallback('adminPointMeta', function(d, cb) cb({ ok = lib.callback.await('gms:adminPointMeta', false, d) }) end)
RegisterNUICallback('adminFinish', function(d, cb) cb({ ok = lib.callback.await('gms:adminFinish', false, d.id) }) end)
RegisterNUICallback('adminXp', function(d, cb) cb({ ok = lib.callback.await('gms:adminXp', false, d.target, d.amount) }) end)
RegisterNUICallback('adminPlace', function(d, cb)
    cb('ok')
    GMC.close()
    Wait(150)
    GMC.placeMode(d)
end)
RegisterNUICallback('adminTp', function(d, cb)
    cb('ok')
    GMC.close()
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if not x then return end
    DoScreenFadeOut(400)
    Wait(450)
    RequestCollisionAtCoord(x, y, z)
    SetEntityCoordsNoOffset(PlayerPedId(), x, y, z, false, false, false)
    Wait(600)
    DoScreenFadeIn(500)
end)
