-- ============================================================================
--  Garden Ilegal · cliente: painel /ilegal e posicionamento com a mira
-- ============================================================================
GIL = GIL or {}

RegisterNetEvent('gil:openAdmin', function(d)
    if GIL.uiOpen then return end
    GIL.open('admin', d)
end)

-- posicionar: modo de colocar PADRÃO (Garden-UI place): clique coloca, roda/← → gira sem abrir a roda de armas,
-- ↑ ↓ sobe/desce, Ctrl ajuste fino, dá para andar e correr; botão direito / X cancela.
-- Standard placement (Garden-UI place).
function GIL.placeMode(d)
    if GIL.placing then return end
    local t = Config.PointTypes[d.type] or {}
    local mode = d.mode or ((t.npc and t.npc ~= '') and 'npc' or ((t.prop and t.prop ~= '') and 'prop' or 'ponto'))
    local model = mode == 'prop' and ((d.prop and d.prop ~= '') and d.prop or t.prop) or (mode == 'npc' and t.npc or nil)
    GIL.placing = true
    local en = GIL.lang() == 'en'
    local title = GIL_L(t.label, GIL.lang()) .. ' · ' .. ((d.label and d.label ~= '') and d.label or (en and 'new point' or 'novo ponto'))
    local heading = nil
    while GIL.placing do
        local r = GardenPlace({ title = title, models = (model and model ~= '') and { model } or {}, ped = mode == 'npc', dist = 30.0, heading = heading })
        if not r or not r.x then break end
        heading = r.h
        local data = {}
        for k, v in pairs(d) do data[k] = v end
        data.pos = { x = r.x, y = r.y, z = r.z, h = r.h % 360.0 }
        if lib.callback.await('gil:adminPoint', false, data) then break end
    end
    GIL.placing = false
    Wait(200)
    local ad = lib.callback.await('gil:adminData', false)
    if ad then GIL.open('admin', ad) end
end

RegisterNUICallback('adminRefresh', function(_, cb) cb(lib.callback.await('gil:adminData', false) or {}) end)
RegisterNUICallback('adminSave', function(d, cb) lib.callback.await('gil:adminPoint', false, d) cb(lib.callback.await('gil:adminData', false) or {}) end)
RegisterNUICallback('adminDelete', function(d, cb) cb(lib.callback.await('gil:adminDelete', false, d.id) or {}) end)
RegisterNUICallback('adminItem', function(d, cb) cb(lib.callback.await('gil:adminItem', false, d) or {}) end)
RegisterNUICallback('adminItemDelete', function(d, cb) cb(lib.callback.await('gil:adminItemDelete', false, d.name) or {}) end)
RegisterNUICallback('adminGroupDelete', function(d, cb) cb(lib.callback.await('gil:adminGroupDelete', false, d.id) or {}) end)
RegisterNUICallback('adminGive', function(d, cb) cb({ ok = lib.callback.await('gil:adminGive', false, d.item, d.n) }) end)
RegisterNUICallback('adminPlace', function(d, cb)
    cb('ok')
    GIL.close()
    Wait(150)
    GIL.placeMode(d)
end)
-- 28/11 · prévia 3D da loja do receptador: marcar com a mira onde os itens aparecem
RegisterNUICallback('place3d', function(d, cb)
    cb('ok')
    GIL.close()
    CreateThread(function()
        Wait(150)
        local en = GIL.lang() == 'en'
        local r = GardenPlace({ title = en and 'Where the items show up (3D)' or 'Onde os itens aparecem (3D)', models = { 'p_bottlejd01x' }, dist = 15.0 })
        if r and r.x then lib.callback.await('gil:adminPrev', false, d.id, { x = r.x, y = r.y, z = r.z, h = (r.h or 0.0) % 360.0 }) end
        Wait(200)
        local ad = lib.callback.await('gil:adminData', false)
        if ad then GIL.open('admin', ad) end
    end)
end)
RegisterNUICallback('prev3dOff', function(d, cb) cb(lib.callback.await('gil:adminPrev', false, d.id, false) or {}) end)
RegisterNUICallback('prev3dOn', function(d, cb) cb(lib.callback.await('gil:adminPrevOn', false, d.id, d.on) or {}) end)
-- testar o modelo 3D de um item: aparece por alguns segundos no local do receptador (ou na sua frente)
RegisterNUICallback('test3d', function(d, cb)
    cb('ok')
    if GetResourceState('Garden-UI') ~= 'started' or type(d.model) ~= 'string' or d.model == '' then return end
    GIL.close()
    CreateThread(function()
        local at = d.at
        if type(at) ~= 'table' or not tonumber(at.x) then
            local ped = PlayerPedId()
            local c = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.2, 0.0)
            at = { x = c.x, y = c.y, z = c.z, h = GetEntityHeading(ped) }
        end
        local okc, ok = pcall(function() return exports['Garden-UI']:preview3d({ model = d.model, at = at }) end)
        ok = okc and ok
        if not ok then GIL.notify((GIL.lang() == 'en' and 'Model not found: ' or 'Modelo não encontrado: ') .. d.model, 'error') end
        Wait(ok and 6000 or 0)
        pcall(function() exports['Garden-UI']:previewStop() end)
        local ad = lib.callback.await('gil:adminData', false)
        if ad then GIL.open('admin', ad) SendNUIMessage({ action = 'tab', tab = 'items' }) end
    end)
end)
RegisterNUICallback('adminTp', function(d, cb)
    cb('ok')
    GIL.close()
    DoScreenFadeOut(300) Wait(320)
    SetEntityCoords(PlayerPedId(), d.x + 0.0, d.y + 0.0, d.z + 0.0, false, false, false, false)
    Wait(400) DoScreenFadeIn(300)
end)
