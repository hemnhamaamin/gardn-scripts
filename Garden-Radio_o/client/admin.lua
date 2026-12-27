-- ============================================================================
--  Garden Rádio · cliente: painel /radio e posicionamento com a mira
-- ============================================================================
GRD = GRD or {}

RegisterNetEvent('grd:openAdmin', function(d)
    if GRD.uiOpen then return end
    GRD.open('admin', d)
end)

local function rotToDir(rot)
    local z, x = math.rad(rot.z), math.rad(rot.x)
    local n = math.abs(math.cos(x))
    return vector3(-math.sin(z) * n, math.cos(z) * n, math.sin(x))
end
local function aimHit()
    local cam = GetGameplayCamCoord()
    local to = cam + rotToDir(GetGameplayCamRot(2)) * 60.0
    local ray = StartShapeTestRay(cam.x, cam.y, cam.z, to.x, to.y, to.z, 1 | 16, PlayerPedId(), 0)
    local _, hit, pos, normal = GetShapeTestResult(ray)
    if hit ~= 1 then return nil end
    return pos, normal
end

function GRD.placeMode(d)
    if GRD.placing then return end
    local model = (d.mode == 'prop') and GRD.modelFor(d.type, d.prop) or nil
    local ghost = nil
    if model and GRD.loadModel(model) then
        ghost = CreateObject(model, 0.0, 0.0, 0.0, false, false, false, false, false)
        SetEntityAlpha(ghost, 150, false)
        SetEntityCollision(ghost, false, false)
        FreezeEntityPosition(ghost, true)
    end
    -- prop de parede (Config.Props.wall): encaixa na parede pela normal
    local fit = GRD.fitModel(model)
    local backY, halfZ = 0.0, 0.0
    if fit.wall and model then
        local mn, mx = GetModelDimensions(model)
        backY, halfZ = (mx.y or 0.0) + 0.01, ((mx.z or 0.0) - (mn.z or 0.0)) / 2
    end
    GRD.placing = true
    local heading = GetEntityHeading(PlayerPedId())
    local lift = 0.0      -- subir/descer (setas ↑ ↓ ou PgUp/PgDn)
    local en = GRD.en()
    local t = Config.PointTypes[d.type] or {}
    while GRD.placing do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true) -- voz (push to talk) continua funcionando
        for _, c in ipairs({ 0xA987235F, 0xD2047988, 0x4D8FB4C1, 0xFDA83190, 0x8FD015D8, 0xD27782E3, 0x7065027D, 0xB4E465B4 }) do EnableControlAction(0, c, true) end
        local fine = IsDisabledControlPressed(0, 0x8FFC75D6)   -- shift
        if IsDisabledControlPressed(0, 0xCC1075A7) or IsDisabledControlJustPressed(0, 0xCC1075A7) then heading = heading + (fine and 1.0 or 7.5) end
        if IsDisabledControlPressed(0, 0xFD0F0C2C) or IsDisabledControlJustPressed(0, 0xFD0F0C2C) then heading = heading - (fine and 1.0 or 7.5) end
        if IsDisabledControlPressed(0, 0x6319DB71) or IsDisabledControlPressed(0, 0x446258B6) then lift = lift + (fine and 0.005 or 0.03) end
        if IsDisabledControlPressed(0, 0x05CA7C52) or IsDisabledControlPressed(0, 0x3C3DD371) then lift = lift - (fine and 0.005 or 0.03) end
        if IsDisabledControlJustPressed(0, 0xE30CD707) then lift = 0.0 end   -- R zera a altura
        local pos, nrm = aimHit()
        local snap = false
        if pos and fit.wall and nrm and math.abs(nrm.z) < 0.5 then
            -- frente do prop (-Y) para fora da parede, costas encostadas, mira = meio do prop
            local wh = math.deg(math.atan(nrm.x, -nrm.y))
            pos = vector3(pos.x + nrm.x * backY, pos.y + nrm.y * backY, pos.z - halfZ)
            heading, snap = wh, true
        end
        if pos and lift ~= 0.0 then pos = vector3(pos.x, pos.y, pos.z + lift) end
        if pos then
            if ghost then
                SetEntityCoordsNoOffset(ghost, pos.x, pos.y, pos.z, false, false, false)
                SetEntityHeading(ghost, heading % 360.0)
            end
            Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 0.0, 0.0, heading, 0.6, 0.6, 0.12, 241, 240, 235, 180, false, false, 2, false, 0, 0, false)
            if d.type == 'antena' or d.type == 'poste' then
                -- mostra o raio (antena: cobertura · poste: alcance do som)
                local r = tonumber(d.data and d.data.radius) or (d.type == 'antena' and Config.Antenna.Radius or Config.Post.Radius)
                -- 24/11: em vez de um cilindro gigante (90 m no poste), um anel de pontinhos na borda do alcance
                if r > 0.0 and r <= 700.0 then
                    local n = r > 120.0 and 48 or 24
                    for k = 0, n - 1 do
                        local a = (k / n) * 6.28318
                        Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, pos.x + math.cos(a) * r, pos.y + math.sin(a) * r, pos.z - 0.5, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 1.5, 241, 240, 235, 120, false, false, 2, false, 0, 0, false)
                    end
                end
            end
        end
        SendNUIMessage({ action = 'aim', show = true, lock = pos ~= nil, title = GRD_L(t.label, GRD.lang()), target = (d.label and d.label ~= '') and d.label or (en and 'new point' or 'novo ponto'),
            info = (snap and (en and 'on the wall' or 'na parede') or ((fit.wall and model) and (en and 'aim at a wall' or 'mire numa parede') or ('%d°'):format(math.floor(heading % 360))))
                .. (lift ~= 0.0 and (' · %s%.2f m'):format(lift > 0 and '+' or '', lift) or ''),
            keys = { { Config.Keys.PlaceLabel, en and 'place' or 'colocar' }, { en and 'Wheel' or 'Roda', en and 'rotate' or 'girar' },
            { '↑ ↓', en and 'up/down' or 'subir/descer' }, { 'R', en and 'reset height' or 'zerar altura' },
            { 'Shift', en and 'fine' or 'fino' }, { Config.Keys.CancelLabel, en and 'cancel' or 'cancelar' } } })
        if pos and IsDisabledControlJustPressed(0, Config.Keys.Place) then
            local data = {}
            for k, v in pairs(d) do data[k] = v end
            data.pos = { x = pos.x, y = pos.y, z = pos.z, h = heading % 360.0 }
            if lib.callback.await('grd:adminPoint', false, data) then GRD.placing = false end
        end
        if IsDisabledControlJustPressed(0, Config.Keys.Cancel) then GRD.placing = false end
    end
    if ghost then DeleteObject(ghost) end
    SendNUIMessage({ action = 'aim', show = false })
    Wait(200)
    local ad = lib.callback.await('grd:adminData', false)
    if ad then GRD.open('admin', ad) end
end

-- ---------------------------------------------------------------------------
-- vários postes de uma vez: a câmera voa (WASD + mouse), clique marca onde a mira bate,
-- botão direito desfaz o último (sem nenhum, sai), G salva todos. O boneco fica parado.
-- ---------------------------------------------------------------------------
local FK = { fwd = 0x8FD015D8, back = 0xD27782E3, left = 0x7065027D, right = 0xB4E465B4, fast = 0x8FFC75D6, slow = 0xDB096B85,
    lookLR = 0xA987235F, lookUD = 0xD2047988, wheelUp = 0xCC1075A7, wheelDown = 0xFD0F0C2C, click = 0x07CE1E61, aim = 0xF84FA74F, save = 0x760A9C6F }
local function mark(p, r, g, b, w, hgt, a)
    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, p.x, p.y, p.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, w or 0.7, w or 0.7, hgt or 1.6, r, g, b, a or 170, false, false, 2, false, 0, 0, false)
end
function GRD.flyPosts()
    if GRD.placing then return end
    GRD.placing = true
    local ped = PlayerPedId()
    local list = {}
    local pos, rot = GetGameplayCamCoord(), GetGameplayCamRot(2)
    local pitch, yaw, speed = rot.x, rot.z, 12.0
    local home = GetEntityCoords(ped)
    local cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', pos.x, pos.y, pos.z, pitch, 0.0, yaw, 55.0, false, 0)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 300, true, true, 0)
    FreezeEntityPosition(ped, true)
    LocalPlayer.state:set('gardenPlacing', true, false)
    local far, last, save = false, '', false
    local en = GRD.en()
    local R = Config.Post.Radius or 45.0
    local title = GRD_L(Config.PointTypes.poste.label, GRD.lang())
    -- os postes que já existem aparecem em cinza, para não marcar em cima
    local old = {}
    for _, p in pairs(GRD.Points) do if p.type == 'poste' then old[#old + 1] = { v = vector3(p.x, p.y, p.z), h = p.h or 0.0, prop = p.prop } end end
    -- prévia: o poste de verdade (meio transparente) nos já salvos e nos marcados agora
    local pmodel = GRD.modelFor('poste')
    if pmodel and not GRD.loadModel(pmodel) then pmodel = nil end
    if Config.Post.Native then pmodel = nil end   -- poste nativo: sem prévia de objeto, só o marcador
    local ghosts, oldG = {}, {}
    local GHOST_MAX, GHOST_DIST = 6, 80.0   -- no máximo 6 postes de prévia, até 80 m da câmera
    local function ghostAt(v, h)
        if not pmodel then return nil end
        local o = CreateObject(pmodel, v.x, v.y, v.z, false, false, false, false, false)
        SetEntityCoordsNoOffset(o, v.x, v.y, v.z, false, false, false)
        SetEntityHeading(o, (h or 0.0) + 0.0)
        SetEntityCollision(o, false, false)
        FreezeEntityPosition(o, true)
        return o
    end
    while true do
        Wait(0)
        DisableAllControlActions(0)
        DisablePlayerFiring(ped, true)
        local dt = GetFrameTime()
        yaw = (yaw - GetDisabledControlNormal(0, FK.lookLR) * 6.0) % 360.0
        pitch = math.max(-89.0, math.min(89.0, pitch - GetDisabledControlNormal(0, FK.lookUD) * 6.0))
        if IsDisabledControlJustPressed(0, FK.wheelUp) then speed = math.min(80.0, speed * 1.25) end
        if IsDisabledControlJustPressed(0, FK.wheelDown) then speed = math.max(2.0, speed / 1.25) end
        local rp, ry = math.rad(pitch), math.rad(yaw)
        local cp = math.cos(rp)
        local dir = vector3(-math.sin(ry) * cp, math.cos(ry) * cp, math.sin(rp))
        local right = vector3(math.cos(ry), math.sin(ry), 0.0)
        local v = speed * dt
        if IsDisabledControlPressed(0, FK.fast) then v = v * 4.0 end
        if IsDisabledControlPressed(0, FK.slow) then v = v * 0.25 end
        if IsDisabledControlPressed(0, FK.fwd) then pos = pos + dir * v end
        if IsDisabledControlPressed(0, FK.back) then pos = pos - dir * v end
        if IsDisabledControlPressed(0, FK.right) then pos = pos + right * v end
        if IsDisabledControlPressed(0, FK.left) then pos = pos - right * v end
        SetCamCoord(cam, pos.x, pos.y, pos.z)
        SetCamRot(cam, pitch, 0.0, yaw, 2)
        if #(pos - home) > 40.0 then
            Citizen.InvokeNative(0x25F6EF88664540E2, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0)   -- carrega o mundo onde a câmera está
            far = true
        elseif far then ClearFocus() far = false end
        local e = pos + dir * 150.0
        local hnd = StartShapeTestLosProbe(pos.x, pos.y, pos.z, e.x, e.y, e.z, 1 | 16 | 256, ped, 7)
        local st, hit, hp
        repeat st, hit, hp = GetShapeTestResult(hnd) if st == 1 then Wait(0) end until st ~= 1
        local aimAt = (hit == 1 or hit == true) and hp or nil
        if aimAt then
            mark(aimAt, 241, 240, 235)
            if R <= 120.0 then mark(vector3(aimAt.x, aimAt.y, aimAt.z - 0.5), 241, 240, 235, R * 2, 1.0, 30) end   -- alcance do som
        end
        -- prévia leve: só os GHOST_MAX postes mais perto da câmera viram o prop de verdade; o resto é marcador
        local want = {}
        for i = 1, #list do
            local v = vector3(list[i].x, list[i].y, list[i].z)
            mark(v, 43, 181, 216, 0.5, 0.3)
            local d = #(pos - v)
            if d < GHOST_DIST then want[#want + 1] = { key = 'n' .. i, v = v, h = list[i].h, d = d, a = 200 } end
        end
        for i = 1, #old do
            local d = #(pos - old[i].v)
            if d < 300.0 then mark(old[i].v, 150, 150, 150) end
            if d < GHOST_DIST then want[#want + 1] = { key = 'o' .. i, v = old[i].v, h = old[i].h, d = d, a = 120 } end
        end
        table.sort(want, function(x, y) return x.d < y.d end)
        local keep = {}
        for i = 1, math.min(#want, GHOST_MAX) do
            local w = want[i]
            keep[w.key] = true
            if ghosts[w.key] == nil then ghosts[w.key] = ghostAt(w.v, w.h) or false if ghosts[w.key] then SetEntityAlpha(ghosts[w.key], w.a, false) end end
        end
        for k, o in pairs(ghosts) do if not keep[k] then if o and DoesEntityExist(o) then DeleteObject(o) end ghosts[k] = nil end end
        local info = ('%s · %d%s'):format(title, #list, aimAt and '' or (Config.Post.Native and (en and ' · aim at a pole' or ' · mire num poste') or (en and ' · aim at the ground' or ' · mire no chão')))
        if info ~= last then
            last = info
            TriggerEvent('garden-ui:prompts', 'garden-radio-fly', { title = info, items = {
                { key = en and 'Click' or 'Clique', label = en and 'mark a post' or 'marcar poste' }, { key = 'G', label = en and 'save all' or 'salvar todos' },
                { key = en and 'Right click' or 'Botão direito', label = en and 'undo / leave' or 'desfazer / sair' }, { key = 'W A S D', label = en and 'fly' or 'voar' },
                { key = 'Shift / Ctrl', label = en and 'fast / slow' or 'rápido / devagar' }, { key = en and 'Wheel' or 'Roda', label = en and 'speed' or 'velocidade' } } })
        end
        if aimAt and #list < 200 and IsDisabledControlJustPressed(0, FK.click) then
            local mz = aimAt.z
            if Config.Post.Native then   -- mirou no meio do poste: o ponto desce para o pé dele (onde a pessoa fica)
                local ok, gz = GetGroundZFor_3dCoord(aimAt.x, aimAt.y, aimAt.z + 1.0, false)
                if ok and gz and gz < aimAt.z + 0.5 then mz = gz + 0.1 end
            end
            list[#list + 1] = { x = aimAt.x, y = aimAt.y, z = mz, h = (yaw + 180.0) % 360.0 }   -- o poste nasce virado para quem marcou
        end
        if IsDisabledControlJustPressed(0, FK.aim) then
            if #list == 0 then break end
            list[#list] = nil
        end
        if IsDisabledControlJustPressed(0, FK.save) then save = true break end
    end
    TriggerEvent('garden-ui:prompts', 'garden-radio-fly', nil)
    for _, o in pairs(ghosts) do if o then DeleteObject(o) end end
    for _, o in pairs(oldG) do if o then DeleteObject(o) end end
    RenderScriptCams(false, true, 300, true, true, 0)
    SetCamActive(cam, false)
    DestroyCam(cam, false)
    if far then ClearFocus() end
    FreezeEntityPosition(ped, false)
    LocalPlayer.state:set('gardenPlacing', false, false)
    GRD.placing = false
    if save and #list > 0 then lib.callback.await('grd:adminPosts', false, list) end
    return save and #list or 0
end
RegisterNetEvent('grd:batchPosts', function() if GRD.uiOpen then GRD.close() Wait(150) end GRD.flyPosts() end)
RegisterNUICallback('adminBatch', function(_, cb)
    cb('ok')
    GRD.close()
    Wait(150)
    GRD.flyPosts()
    Wait(200)
    local ad = lib.callback.await('grd:adminData', false)
    if ad then GRD.open('admin', ad) end
end)

RegisterNUICallback('adminData', function(_, cb) cb(lib.callback.await('grd:adminData', false) or {}) end)
RegisterNUICallback('adminSave', function(d, cb) cb(lib.callback.await('grd:adminPoint', false, d) or {}) end)
RegisterNUICallback('adminDelete', function(d, cb) cb(lib.callback.await('grd:adminDelete', false, d.id) or {}) end)
RegisterNUICallback('adminHealth', function(d, cb) cb(lib.callback.await('grd:adminHealth', false, d.id, d.v) or {}) end)
RegisterNUICallback('adminRadioDelete', function(d, cb) cb(lib.callback.await('grd:adminRadioDelete', false, d.id) or {}) end)
RegisterNUICallback('adminStation', function(d, cb) cb(lib.callback.await('grd:adminStation', false, d) or {}) end)
RegisterNUICallback('adminPlace', function(d, cb)
    cb('ok')
    GRD.close()
    Wait(150)
    GRD.placeMode(d)
end)
RegisterNUICallback('adminTp', function(d, cb)
    cb('ok')
    GRD.close()
    DoScreenFadeOut(300) Wait(320)
    SetEntityCoords(PlayerPedId(), d.x + 0.0, d.y + 0.0, d.z + 0.0, false, false, false, false)
    Wait(400) DoScreenFadeIn(300)
end)
