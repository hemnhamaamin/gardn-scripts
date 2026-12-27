-- ============================================================================
--  Garden Estábulo · cliente: tela do estábulo, vitrine no curral e carroças
-- ============================================================================
GES = GES or {}
local PV = { ent = nil, cam = nil, kind = nil, head = 0.0, model = nil }
local W = {}   -- [wagonId] = { veh, blip, name }

-- ---------------------------------------------------------------------------
-- vitrine: o cavalo/carroça aparece no curral com a câmera nele
-- ---------------------------------------------------------------------------
local function previewEnd()
    if PV.ent and DoesEntityExist(PV.ent) then DeleteEntity(PV.ent) end
    if PV.cam then RenderScriptCams(false, true, 500, true, true, 0) DestroyCam(PV.cam, false) end
    PV.ent, PV.cam, PV.kind, PV.model, PV.orb = nil, nil, nil, nil, nil
end
GES.previewEnd = previewEnd
table.insert(GES.cleanup, previewEnd)

local function spotFor(kind)
    local p = GES.stablePoint
    if p then
        if kind == 'wagon' and p.wagon then return p.wagon end
        if p.preview then return p.preview end
    end
    -- sem vitrine cadastrada: na frente do jogador
    local me = PlayerPedId()
    local c, fw = GetEntityCoords(me), GetEntityForwardVector(me)
    local d = kind == 'wagon' and 8.0 or 5.0
    local x, y = c.x + fw.x * d, c.y + fw.y * d
    local ok, gz = GetGroundZFor_3dCoord(x, y, c.z + 3.0, false)
    return { x = x, y = y, z = ok and gz or c.z - 1.0, h = GetEntityHeading(me) + 90.0 }
end

function GES.preview(model, kind, gender, d)
    if PV.model == model and PV.ent and DoesEntityExist(PV.ent) and not d then return end
    if PV.ent and DoesEntityExist(PV.ent) then DeleteEntity(PV.ent) PV.ent = nil end
    local h = joaat(model)
    if not GES.loadModel(h) then GES.notify((GES.en() and 'Model not found: ' or 'Modelo não encontrado: ') .. model, 'error') return end
    local s = spotFor(kind)
    PV.kind, PV.model, PV.head = kind, model, (s.h or 0.0) + 0.0
    if kind == 'wagon' then
        PV.ent = CreateVehicle(h, s.x, s.y, s.z, PV.head, false, false, false, false)
    else
        PV.ent = CreatePed(h, s.x, s.y, s.z, PV.head, false, false, false, false)
        GES.setupHorse(PV.ent, d or { gender = gender or 'male' }, not d)
        SetBlockingOfNonTemporaryEvents(PV.ent, true)
    end
    SetEntityInvincible(PV.ent, true)
    FreezeEntityPosition(PV.ent, true)
    SetModelAsNoLongerNeeded(h)
    -- câmera em órbita: enquadra pelo tamanho do modelo · botão direito gira · roda dá zoom
    local mn, mx = GetModelDimensions(h)
    local size = #(mx - mn)
    PV.ctr = vector3((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, (mn.z + mx.z) / 2)
    PV.minD, PV.maxD = math.max(1.8, size * 0.55), math.max(6.0, size * 2.4)
    if not PV.orb or PV.orb.kind ~= kind then
        PV.orb = { kind = kind, yaw = -PV.head, pitch = 8.0,   -- começa de frente (a pessoa gira depois)
                   dist = math.max(PV.minD, math.min(PV.maxD, size * 1.15)) }
    else
        PV.orb.dist = math.max(PV.minD, math.min(PV.maxD, PV.orb.dist))
    end
    GES.previewCam(true)
end

function GES.previewCam(first)
    if not PV.ent or not DoesEntityExist(PV.ent) or not PV.orb then return end
    local o = PV.orb
    local c = GetOffsetFromEntityInWorldCoords(PV.ent, PV.ctr.x, PV.ctr.y, PV.ctr.z)
    local yr, pr = math.rad(o.yaw), math.rad(o.pitch)
    local cx = c.x + math.cos(pr) * math.sin(yr) * o.dist
    local cy = c.y + math.cos(pr) * math.cos(yr) * o.dist
    local cz = c.z + math.sin(pr) * o.dist
    -- não deixa a câmera entrar no chão
    local ok, gz = GetGroundZFor_3dCoord(cx, cy, cz + 2.0, false)
    if ok and cz < gz + 0.35 then cz = gz + 0.35 end
    if not PV.cam then
        PV.cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
        SetCamFov(PV.cam, 40.0)
        SetCamCoord(PV.cam, cx, cy, cz)
        PointCamAtCoord(PV.cam, c.x, c.y, c.z)
        RenderScriptCams(true, true, 700, true, true, 0)
    else
        SetCamCoord(PV.cam, cx, cy, cz)
        PointCamAtCoord(PV.cam, c.x, c.y, c.z)
    end
end

GES.PV = PV
RegisterNUICallback('preview', function(d, cb) cb('ok') if d.model then GES.preview(d.model, d.kind, d.gender) end end)
RegisterNUICallback('previewRot', function(d, cb)
    cb('ok')
    if PV.ent and DoesEntityExist(PV.ent) then PV.head = PV.head + (tonumber(d.d) or 0) SetEntityHeading(PV.ent, PV.head) GES.previewCam() end
end)
RegisterNUICallback('previewEnd', function(_, cb) cb('ok') previewEnd() end)
RegisterNUICallback('previewCam', function(d, cb)
    cb('ok')
    local o = PV.orb
    if not o then return end
    if d.dx then o.yaw = o.yaw - (tonumber(d.dx) or 0) * 0.35 end
    if d.dy then o.pitch = math.max(-8.0, math.min(65.0, o.pitch + (tonumber(d.dy) or 0) * 0.25)) end
    if d.zoom then o.dist = math.max(PV.minD or 2.0, math.min(PV.maxD or 12.0, o.dist * (1 + (tonumber(d.zoom) or 0) * 0.12))) end
    GES.previewCam()
end)

-- ---------------------------------------------------------------------------
-- estábulo
-- ---------------------------------------------------------------------------
function GES.openStable(p)
    local data = lib.callback.await('ges:stable', false, p.id)
    if not data then return end
    GES.stablePoint = p
    GES.open('stable', data)
    GES.onClose = previewEnd
end
local function pid() return GES.stablePoint and GES.stablePoint.id end
RegisterNUICallback('buy', function(d, cb) cb(lib.callback.await('ges:buy', false, { cat = d.cat, name = d.name, gender = d.gender, pay = d.pay, point = pid() }) or false) end)
RegisterNUICallback('setActive', function(d, cb)
    local ok = lib.callback.await('ges:setActive', false, d.id)
    cb(ok and lib.callback.await('ges:stable', false, pid()) or false)
end)
RegisterNUICallback('rename', function(d, cb)
    local ok = lib.callback.await('ges:rename', false, d.id, d.name)
    cb(ok and lib.callback.await('ges:stable', false, pid()) or false)
end)
RegisterNUICallback('sell', function(d, cb)
    if GES.H.data and GES.H.data.id == d.id then GES.despawnHorse() end
    cb(lib.callback.await('ges:sell', false, d.id, pid()) or false)
end)
RegisterNUICallback('revive', function(d, cb) cb(lib.callback.await('ges:revive', false, d.id, pid()) or false) end)
RegisterNUICallback('stableRefresh', function(_, cb) cb(lib.callback.await('ges:stable', false, pid()) or false) end)
RegisterNUICallback('takeHorse', function(d, cb)
    cb('ok')
    GES.close()
    local a = lib.callback.await('ges:active', false)
    if not a then return end
    if a.dead then GES.notify(GES.T('horse_dead', a.name), 'error') return end
    GES.spawnHorse(a, true)
end)
RegisterNetEvent('ges:stock', function(id, n) SendNUIMessage({ action = 'stock', id = id, stock = n }) end)

-- ---------------------------------------------------------------------------
-- carroças
-- ---------------------------------------------------------------------------
local function wagonDelete(id)
    local w = W[id]
    if not w then return end
    if w.blip and DoesBlipExist(w.blip) then RemoveBlip(w.blip) end
    if w.veh and DoesEntityExist(w.veh) then DeleteEntity(w.veh) end
    W[id] = nil
end
table.insert(GES.cleanup, function() for id in pairs(W) do wagonDelete(id) end end)
RegisterNetEvent('ges:wagonGone', function(id) wagonDelete(id) end)

RegisterNUICallback('wagonOut', function(d, cb)
    local r = lib.callback.await('ges:wagonOut', false, d.id, pid())
    cb(r and true or false)
    if not r then return end
    GES.close()
    for id in pairs(W) do if id ~= r.id then wagonDelete(id) end end
    if W[r.id] and DoesEntityExist(W[r.id].veh) then return end
    GES.spawnWagon(r, r.spot)
end)

-- cria a carroça (vaga do estábulo ou perto do jogador)
function GES.spawnWagon(r, s)
    local h = joaat(r.model)
    if not GES.loadModel(h) then return end
    local veh = CreateVehicle(h, s.x, s.y, s.z, (s.h or 0.0) + 0.0, true, false, false, false)
    local t = GetGameTimer() + 3000
    while not DoesEntityExist(veh) and GetGameTimer() < t do Wait(10) end
    if not DoesEntityExist(veh) then return end
    SetModelAsNoLongerNeeded(h)
    SetEntityAsMissionEntity(veh, true, true)
    SetVehicleOnGroundProperly(veh)
    Entity(veh).state:set('gesW', { id = r.id, cid = GES.cid }, true)
    local b = Citizen.InvokeNative(0x23F74C2FDA6E7C61, -1230993421, veh)
    Citizen.InvokeNative(0x9CB1A1623062F402, b, r.name)
    W[r.id] = { veh = veh, blip = b, name = r.name }
    if r.custom and GES.applyWagonCustom then GES.applyWagonCustom(veh, r.custom) end
end
function GES.wagonEntity(id) local w = W[tonumber(id) or -1] return w and DoesEntityExist(w.veh) and w.veh or nil end
RegisterNUICallback('sellWagon', function(d, cb)
    wagonDelete(d.id)
    cb(lib.callback.await('ges:sellWagon', false, d.id, pid()) or false)
end)

-- J: chama a carroça (a que está fora vem para perto · nenhuma fora = a última usada)
local function behindPlayer(dist)
    local me = PlayerPedId()
    local c, fw = GetEntityCoords(me), GetEntityForwardVector(me)
    local x, y = c.x - fw.x * dist, c.y - fw.y * dist
    local ok, nx, ny, nz = false, x, y, c.z
    local found, node = GetClosestVehicleNode(x, y, c.z, 1, 3.0, 0.0)
    if found and node and #(vector2(node.x, node.y) - vector2(c.x, c.y)) < 60.0 then nx, ny, nz, ok = node.x, node.y, node.z, true end
    if not ok then local g, gz = GetGroundZFor_3dCoord(x, y, c.z + 3.0, false) if g then nz = gz end end
    return { x = nx, y = ny, z = nz, h = GetEntityHeading(me) }
end
function GES.callWagon()
    if GES.uiOpen or GES.busy or not GES.cid then return end
    local me = PlayerPedId()
    if IsPedInAnyVehicle(me, false) then return end
    for id, w in pairs(W) do
        if DoesEntityExist(w.veh) then
            if #(GetEntityCoords(me) - GetEntityCoords(w.veh)) > 25.0 then
                local s = behindPlayer(12.0)
                SetEntityCoords(w.veh, s.x, s.y, s.z, false, false, false, false)
                SetEntityHeading(w.veh, s.h)
                SetVehicleOnGroundProperly(w.veh)
            end
            GES.notify(GES.en() and 'Your wagon is here.' or 'Sua carroça chegou.', 'success')
            return
        end
    end
    local r = lib.callback.await('ges:wagonCall', false)
    if not r then return end
    GES.spawnWagon(r, behindPlayer(12.0))
end
CreateThread(function()
    while true do
        Wait(0)
        if IsControlJustPressed(0, Config.Keys.CallWagon) then GES.callWagon() Wait(800) end
    end
end)

-- carroça destruída/sumiu: libera
CreateThread(function()
    while true do
        Wait(3000)
        for id, w in pairs(W) do
            if not DoesEntityExist(w.veh) then
                if w.blip and DoesBlipExist(w.blip) then RemoveBlip(w.blip) end
                W[id] = nil
                lib.callback.await('ges:wagonIn', false, id)
            end
        end
    end
end)

-- ALT na minha carroça: baú · guardar (perto de um estábulo)
GES.provide(function()
    local me = PlayerPedId()
    if IsPedInAnyVehicle(me, false) or IsPedOnMount(me) then return end
    local pc = GetEntityCoords(me)
    for id, w in pairs(W) do
        if DoesEntityExist(w.veh) then
            local d = #(pc - GetEntityCoords(w.veh))
            if d < 4.0 then
                local en = GES.en()
                local opts = { { en and 'Wagon chest' or 'Baú da carroça', function() lib.callback.await('ges:stash', false, 'wagon', id) end } }
                local st = GES.nearest('estabulo', 45.0)
                if st then
                    opts[#opts + 1] = { en and 'Store wagon' or 'Guardar carroça', function()
                        wagonDelete(id)
                        lib.callback.await('ges:wagonIn', false, id)
                    end }
                end
                return d + 0.3, w.name, opts
            end
        end
    end
end)

-- para o Garden-Map: cavalo e carroças do jogador no mapa
exports('HorsePed', function() local p = GES.H and GES.H.ped return (p and DoesEntityExist(p)) and p or nil end)
exports('WagonEntities', function()
    local out = {}
    for _, w in pairs(W) do if w.veh and DoesEntityExist(w.veh) then out[#out + 1] = w.veh end end
    return out
end)
