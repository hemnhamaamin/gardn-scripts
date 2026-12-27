-- ============================================================================
--  Garden Correio · cadastro dos pontos com a mira (/correio)
-- ============================================================================
GCC = GCC or {}
local Aim = { pos = nil }
local K = { wheelUp = 0xCC1075A7, wheelDown = 0xFD0F0C2C, shift = 0x8FFC75D6, confirm = 0xCEFD9220, cancel = 0x8CC9CD42, attack = 0x07CE1E61, aim = 0xF84FA74F }

local lastHud = ''
local function hud(d)
    local k = json.encode(d)
    if k == lastHud then return end
    lastHud = k
    d.action, d.show = 'aim', true
    SendNUIMessage(d)
end

local function marker(x, y, z)
    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, x, y, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.8, 0.8, 1.6, 43, 181, 216, 140, false, false, 2, false, nil, nil, false) -- DRAW_MARKER
end

function GCC.placeMode(d)
    local t = Config.PointTypes[d.type]
    if not t or GCC.placing then return end
    local mode = d.mode or ((t.npc and t.npc ~= '') and 'npc' or ((t.prop and t.prop ~= '') and 'prop' or 'ponto'))
    local model = mode == 'prop' and ((d.prop and d.prop ~= '') and d.prop or t.prop) or nil
    local ghost, hash
    local ped = PlayerPedId()
    if model then
        hash = joaat(model)
        if IsModelInCdimage(hash) then
            RequestModel(hash)
            local tt = GetGameTimer() + 4000
            while not HasModelLoaded(hash) and GetGameTimer() < tt do Wait(10) end
            if HasModelLoaded(hash) then
                local c = GetEntityCoords(ped)
                ghost = CreateObject(hash, c.x, c.y, c.z - 20.0, false, false, false, false, false)
                SetEntityCollision(ghost, false, false)
                SetEntityAlpha(ghost, 170, false)
                FreezeEntityPosition(ghost, true)
            end
        end
    end
    local heading = GetEntityHeading(ped)
    GCC.placing = true
    lastHud = ''
    CreateThread(function()
        while GCC.placing do
            local ok, hit, _, endc = pcall(lib.raycast.fromCamera, 1 | 16, 4, 25.0)
            Aim.pos = (ok and hit) and endc or nil
            Wait(0)
        end
        Aim.pos = nil
    end)
    CreateThread(function()
        local en = GCC.lang() == 'en'
        while GCC.placing do
            Wait(0)
            -- trava tudo (a roda do mouse não abre a roda de armas), deixa só olhar e andar
            DisableAllControlActions(0)
            for _, c in ipairs({ 0xA987235F, 0xD2047988, 0x4D8FB4C1, 0xFDA83190 }) do EnableControlAction(0, c, true) end
            local fine = IsDisabledControlPressed(0, K.shift)
            if IsDisabledControlJustPressed(0, K.wheelUp) then heading = heading + (fine and 1.0 or 10.0) end
            if IsDisabledControlJustPressed(0, K.wheelDown) then heading = heading - (fine and 1.0 or 10.0) end
            local pos = Aim.pos
            if pos then
                if ghost then
                    SetEntityCoordsNoOffset(ghost, pos.x, pos.y, pos.z, false, false, false)
                    SetEntityHeading(ghost, heading)
                else
                    marker(pos.x, pos.y, pos.z)
                end
            end
            hud({ title = GCO_L(t.label, GCC.lang()), target = d.label or (en and 'new point' or 'novo ponto'), lock = pos ~= nil,
                info = ('%d°'):format(math.floor(heading % 360)),
                keys = { { 'E', en and 'place' or 'colocar' }, { en and 'Wheel' or 'Roda', en and 'rotate (NPC faces this way)' or 'girar (o NPC olha para cá)' }, { 'Shift', en and 'fine' or 'fino' }, { 'X', en and 'back' or 'voltar' } } })
            if pos and IsDisabledControlJustPressed(0, K.confirm) then
                local data = {}
                for k, v in pairs(d) do data[k] = v end
                data.pos = { x = pos.x, y = pos.y, z = pos.z, h = heading % 360.0 }
                if lib.callback.await('gco:adminPoint', false, data) then GCC.placing = false end
            end
            if IsDisabledControlJustPressed(0, K.cancel) then GCC.placing = false end
        end
        SendNUIMessage({ action = 'aim', show = false })
        if ghost and DoesEntityExist(ghost) then DeleteObject(ghost) end
        if hash then SetModelAsNoLongerNeeded(hash) end
        GCC.openAdmin()
    end)
end

function GCC.openAdmin()
    local d = lib.callback.await('gco:adminData', false)
    if not d then return end
    GCC.open('admin', d)
end
RegisterNetEvent('gco:openAdmin', function() GCC.openAdmin() end)

RegisterNUICallback('adminSave', function(d, cb) cb({ ok = lib.callback.await('gco:adminPoint', false, d) }) end)
RegisterNUICallback('adminDelete', function(d, cb) cb({ ok = lib.callback.await('gco:adminDelete', false, d.id) }) end)
RegisterNUICallback('adminLetter', function(d, cb) cb(lib.callback.await('gco:adminLetter', false, d and d.num) or { none = true }) end)
RegisterNUICallback('adminRefresh', function(_, cb) cb(lib.callback.await('gco:adminData', false) or {}) end)
RegisterNUICallback('adminPlace', function(d, cb)
    cb('ok')
    GCC.close()
    Wait(150)
    GCC.placeMode(d)
end)
RegisterNUICallback('adminTp', function(d, cb)
    cb('ok')
    GCC.close()
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if not x then return end
    DoScreenFadeOut(300) Wait(350)
    SetEntityCoordsNoOffset(PlayerPedId(), x + 1.5, y, z + 0.5, false, false, false)
    Wait(500) DoScreenFadeIn(400)
end)
