-- ============================================================================
--  Garden Estábulo · cliente: painel /estabulo, posicionar com a mira,
--  gravar a pista do treinador e ver modelos do catálogo
-- ============================================================================
GES = GES or {}

RegisterNetEvent('ges:openAdmin', function(d)
    if GES.uiOpen then return end
    GES.stablePoint = nil
    GES.open('admin', d)
    GES.onClose = GES.previewEnd
end)

local function rotToDir(rot)
    local z, x = math.rad(rot.z), math.rad(rot.x)
    local n = math.abs(math.cos(x))
    return vector3(-math.sin(z) * n, math.cos(z) * n, math.sin(x))
end
local function aimHit()
    local cam = GetGameplayCamCoord()
    local to = cam + rotToDir(GetGameplayCamRot(2)) * 80.0
    local ray = StartShapeTestRay(cam.x, cam.y, cam.z, to.x, to.y, to.z, 1 | 16, PlayerPedId(), 0)
    local _, hit, pos = GetShapeTestResult(ray)
    return hit == 1 and pos or nil
end

-- posicionar: ponto novo, mover ponto, vitrine (preview) ou vaga da carroça (wagon)
-- Usa o modo de colocar PADRÃO (Garden-UI place): clique coloca, roda/← → gira sem abrir a roda de armas,
-- ↑ ↓ sobe/desce, Ctrl ajuste fino, dá para andar e correr; botão direito / X cancela.
-- Uses the standard placement (Garden-UI place).
function GES.placeMode(d)
    if GES.placing then return end
    local t = Config.PointTypes[d.type] or {}
    local model, isPed = nil, false
    if d.sub == 'preview' then model = 'a_c_horse_arabian_white' isPed = true
    elseif d.sub == 'wagon' then model = nil                 -- carroça é veículo: o place marca só o ponto / wagon is a vehicle: marker only
    elseif t.npc then model = d.npc ~= '' and d.npc or t.npc isPed = true end
    GES.placing = true
    local en = GES.en()
    local radius = tonumber(d.data and d.data.radius) or 60.0
    if d.type == 'zona' and not d.sub then
        -- mostra o raio da zona onde a mira está / shows the zone radius where you aim
        CreateThread(function()
            while GES.placing do
                Wait(0)
                local pos = aimHit()
                if pos then
                    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, pos.x, pos.y, pos.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, radius * 2, radius * 2, 2.0, 241, 240, 235, 35, false, false, 2, false, 0, 0, false)
                end
            end
        end)
    end
    local title = d.sub == 'preview' and (en and 'Showcase spot' or 'Vitrine do curral') or (d.sub == 'wagon' and (en and 'Wagon spot' or 'Vaga da carroça') or GES_L(t.label, GES.lang()))
    title = title .. ' · ' .. ((d.label and d.label ~= '') and d.label or (en and 'new point' or 'novo ponto'))
    local heading = nil
    while GES.placing do
        local r = GardenPlace({ title = title, models = model and { model } or {}, ped = isPed, dist = 80.0, heading = heading })
        if not r or not r.x then break end
        heading = r.h
        local data = {}
        for k, v in pairs(d) do data[k] = v end
        data.pos = { x = r.x, y = r.y, z = r.z, h = r.h % 360.0 }
        if lib.callback.await('ges:adminPoint', false, data) then break end
    end
    GES.placing = false
    Wait(200)
    local ad = lib.callback.await('ges:adminData', false)
    if ad then GES.open('admin', ad) GES.onClose = GES.previewEnd end
end

-- gravar a pista: anda/cavalga e marca os pontos com ALT
function GES.recordCourse(id, existing)
    if GES.placing then return end
    GES.placing = true
    local pts = {}
    for _, p in ipairs(existing or {}) do pts[#pts + 1] = vector3(p.x, p.y, p.z) end
    GES.notify(GES.T('course_rec'), 'info')
    local en = GES.en()
    local save = false
    while GES.placing do
        Wait(0)
        for i, p in ipairs(pts) do
            Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, p.x, p.y, p.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 6.0, 6.0, 2.0, 176, 178, 184, i == #pts and 170 or 90, false, false, 2, false, 0, 0, false)
            if pts[i + 1] then
                local n = pts[i + 1]
                DrawLine(p.x, p.y, p.z + 0.5, n.x, n.y, n.z + 0.5, 176, 178, 184, 255)
            end
        end
        DisableControlAction(0, Config.Keys.Interact, true)
        if IsDisabledControlJustPressed(0, Config.Keys.Interact) and #pts < (Config.Train.MaxPoints or 200) then
            local c = GetEntityCoords(PlayerPedId())
            local ok, gz = GetGroundZFor_3dCoord(c.x, c.y, c.z + 2.0, false)
            pts[#pts + 1] = vector3(c.x, c.y, ok and gz + 1.0 or c.z)
            SendNUIMessage({ action = 'sfx', k = 'cp' })
        end
        if IsControlJustPressed(0, 0x156F7119) and #pts > 0 then table.remove(pts) end          -- Backspace
        if IsControlJustPressed(0, 0xC7B5340A) then save = true GES.placing = false end          -- Enter
        if IsControlJustPressed(0, Config.Keys.Cancel) then GES.placing = false end
        SendNUIMessage({ action = 'aim', show = true, lock = true, title = en and 'Training course' or 'Pista de treino', target = ('%d / %d %s'):format(#pts, Config.Train.MaxPoints or 200, en and 'points' or 'pontos'),
            info = ('%s %d'):format(en and 'minimum' or 'mínimo', Config.Train.MinPoints),
            keys = { { 'ALT', en and 'drop point' or 'marcar ponto' }, { 'Backspace', en and 'undo' or 'desfazer' }, { 'Enter', en and 'save' or 'salvar' }, { Config.Keys.CancelLabel, en and 'cancel' or 'cancelar' } } })
    end
    SendNUIMessage({ action = 'aim', show = false })
    if save then
        local list = {}
        for _, p in ipairs(pts) do list[#list + 1] = { x = p.x, y = p.y, z = p.z } end
        lib.callback.await('ges:adminCourse', false, id, list)
    end
    Wait(200)
    local ad = lib.callback.await('ges:adminData', false)
    if ad then GES.open('admin', ad) GES.onClose = GES.previewEnd end
end

RegisterNUICallback('adminData', function(_, cb) cb(lib.callback.await('ges:adminData', false) or {}) end)
RegisterNUICallback('adminSave', function(d, cb) cb(lib.callback.await('ges:adminPoint', false, d) or false) end)
RegisterNUICallback('adminDelete', function(d, cb) cb(lib.callback.await('ges:adminDelete', false, d.id) or false) end)
RegisterNUICallback('adminCat', function(d, cb) cb(lib.callback.await('ges:adminCat', false, d) or false) end)
RegisterNUICallback('adminCatDel', function(d, cb) cb(lib.callback.await('ges:adminCatDel', false, d.id) or false) end)
RegisterNUICallback('adminSeed', function(_, cb) cb(lib.callback.await('ges:adminSeed', false) or false) end)
RegisterNUICallback('adminHorses', function(d, cb) cb(lib.callback.await('ges:adminHorses', false, d.q) or false) end)
RegisterNUICallback('adminHorseAct', function(d, cb) cb(lib.callback.await('ges:adminHorseAct', false, d) or false) end)
RegisterNUICallback('adminPlace', function(d, cb)
    cb('ok')
    GES.onClose = nil
    GES.close()
    GES.previewEnd()
    Wait(150)
    GES.placeMode(d)
end)
RegisterNUICallback('adminCourse', function(d, cb)
    cb('ok')
    GES.onClose = nil
    GES.close()
    Wait(150)
    local p
    local ad = lib.callback.await('ges:adminData', false)
    for _, x in ipairs(ad and ad.points or {}) do if x.id == d.id then p = x end end
    GES.recordCourse(d.id, d.keep and p and p.data and p.data.course or nil)
end)
RegisterNUICallback('adminTp', function(d, cb)
    cb('ok')
    GES.close()
    DoScreenFadeOut(300) Wait(320)
    SetEntityCoords(PlayerPedId(), d.x + 0.0, d.y + 0.0, d.z + 0.0, false, false, false, false)
    Wait(400) DoScreenFadeIn(300)
end)
