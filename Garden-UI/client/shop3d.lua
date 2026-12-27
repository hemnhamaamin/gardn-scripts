-- ============================================================================
--  Garden-UI · Prévia 3D das lojas (cliente)
--  Toda loja que vende item usa isto (via @Garden-UI/client/shop3d_bridge.lua).
--  A loja abre direto no 3D quando tem local marcado e itens com modelo;
--  se não, abre a lista normal. Staff: /loja3d perto da loja (depois de abrir uma vez).
-- ============================================================================
local S3 = { cur = nil, last = nil, warned = {} }
local IMG = GardenImagePath or 'nui://rsg-inventory/html/images/'

local function msg(a, d) SendNUIMessage({ action = a, data = d }) end
local function T(pt, en) return Config.Language == 'en' and en or pt end
local function note(text, kind) TriggerEvent('garden-ui:notify', { title = T('Prévia 3D', '3D preview'), description = text, type = kind or 'info' }) end

local function showCur()
    local c = S3.cur
    if not c then return end
    local it = c.list[c.i]
    if not it then return end
    if not GardenPreview.show({ model = it.model, at = c.spot }) then note(T('Modelo do prop não encontrado: ', 'Prop model not found: ') .. tostring(it.model), 'error') end
    msg('pv3dItem', { i = c.i })
end

local function finish(reason)
    local c = S3.cur
    if not c then return end
    S3.cur = nil
    GardenPreview.stop()
    msg('pv3dClose')
    SetNuiFocus(false, false)
    TriggerEvent('garden3d:exit', c.key, reason or 'close')
end

-- o: { key, title, sub, money, items = { { ref, item, label, price, stock, image } }, start = ref }
-- responde com TriggerEvent('garden3d:opened', key, true/false)
local function open3d(o)
    if S3.cur or type(o) ~= 'table' or type(o.items) ~= 'table' then return false end
    local names = {}
    for _, it in ipairs(o.items) do names[#names + 1] = it.item end
    S3.last = { key = o.key, title = o.title, items = names, pos = GetEntityCoords(PlayerPedId()), at = GetGameTimer() }
    local r = lib.callback.await('garden3d:get', false, o.key, names)
    if not r then return false end
    local list = {}
    for _, it in ipairs(o.items) do
        local m = r.models[it.item]
        if m then list[#list + 1] = { ref = it.ref, item = it.item, label = it.label, price = it.price, stock = it.stock, image = it.image, model = m } end
    end
    if not r.spot or #list == 0 then
        if r.staff and not S3.warned[o.key] then
            S3.warned[o.key] = true
            note(T('Esta loja ainda não tem prévia 3D. Use /', 'This shop has no 3D preview yet. Use /') .. (Config.Shop3DCommand or 'loja3d'), 'info')
        end
        return false
    end
    local i = 1
    if o.start then for k, it in ipairs(list) do if it.ref == o.start then i = k end end end
    S3.cur = { key = o.key, list = list, spot = r.spot, i = i }
    SetNuiFocus(true, true)
    msg('pv3d', { title = o.title, sub = o.sub, money = o.money, items = list, i = i, img = o.img or IMG,
        lang = Config.Language, staff = r.staff })
    showCur()
    return true
end
exports('shop3d', function(o)
    if type(o) ~= 'table' then return false end
    CreateThread(function()
        local ok, r = pcall(open3d, o)
        TriggerEvent('garden3d:opened', o.key, ok and r == true)
    end)
    return true
end)
exports('shop3dActive', function() return S3.cur ~= nil end)

RegisterNUICallback('pv3dStep', function(d, cb)
    cb(1)
    local c = S3.cur
    if not c or #c.list < 2 then return end
    c.i = ((c.i - 1 + (tonumber(d and d.dir) or 1)) % #c.list) + 1
    showCur()
end)
RegisterNUICallback('pv3dBuy', function(_, cb)
    cb(1)
    local c = S3.cur
    if not c or c.busy then return end
    local it = c.list[c.i]
    if not it then return end
    c.busy = true
    TriggerEvent('garden3d:buy', c.key, it.ref, it.item)
    SetTimeout(8000, function() if S3.cur == c and c.busy then c.busy = false msg('pv3dBought', { ok = false }) end end)
end)
AddEventHandler('garden3d:bought', function(key, ok, stock)
    local c = S3.cur
    if not c or c.key ~= key then return end
    c.busy = false
    local it = c.list[c.i]
    if ok and it and tonumber(it.stock) then it.stock = math.max(0, tonumber(stock) or (it.stock - 1)) end
    msg('pv3dBought', { ok = ok and true or false, stock = it and it.stock })
end)
RegisterNUICallback('pv3dExit', function(d, cb) cb(1) finish(d and d.reason) end)
RegisterNUICallback('pv3dEditHere', function(_, cb)
    cb(1)
    local c = S3.cur
    if not c then return end
    finish('close')
    SetTimeout(150, function() ExecuteCommand((Config.Shop3DCommand or 'loja3d')) end)
end)

-- ------------------------------------------------------------------ editor (staff)
local ED = nil
local function openEditor(key, title, items)
    local r = lib.callback.await('garden3d:edit', false, key, items or {})
    if not r then note(T('Sem permissão.', 'No permission.'), 'error') return end
    ED = { key = key, title = title, items = items or {} }
    SetNuiFocus(true, true)
    msg('pv3dEdit', { key = key, title = title, spot = r.spot, on = r.on, items = r.items, img = IMG, lang = Config.Language })
end
RegisterCommand(Config.Shop3DCommand or 'loja3d', function()
    if S3.cur then return end
    local L = S3.last
    local near = L and #(GetEntityCoords(PlayerPedId()) - L.pos) < 25.0 and (GetGameTimer() - L.at) < 30 * 60000
    CreateThread(function() if near then openEditor(L.key, L.title, L.items) else openEditor(nil, nil, {}) end end)
end, false)
CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/' .. (Config.Shop3DCommand or 'loja3d'),
        T('Prévia 3D da loja que você abriu por último (staff) / catálogo de modelos', 'Last opened shop 3D preview (staff) / model catalog'), {})
end)
RegisterNUICallback('pv3dEdClose', function(_, cb) cb(1) ED = nil GardenPreview.stop() SetNuiFocus(false, false) end)
RegisterNUICallback('pv3dEdModel', function(d, cb)
    CreateThread(function() cb(lib.callback.await('garden3d:setModel', false, d.item, d.model) and true or false) end)
end)
RegisterNUICallback('pv3dEdOn', function(d, cb)
    CreateThread(function() cb(ED and ED.key and lib.callback.await('garden3d:setOn', false, ED.key, d.on) or false) end)
end)
RegisterNUICallback('pv3dEdClear', function(_, cb)
    cb(1)
    if not ED or not ED.key then return end
    local e = ED
    CreateThread(function()
        lib.callback.await('garden3d:setSpot', false, e.key, false)
        openEditor(e.key, e.title, e.items)
    end)
end)
RegisterNUICallback('pv3dEdSearch', function(d, cb) CreateThread(function() cb(lib.callback.await('garden3d:search', false, d.q) or {}) end) end)
RegisterNUICallback('pv3dEdTest', function(d, cb)
    cb(1)
    if not ED or not ED.key then return end
    local key = ED.key
    CreateThread(function()
        local r = lib.callback.await('garden3d:edit', false, key, {})
        if r and r.spot and d.model and d.model ~= '' then
            if not GardenPreview.show({ model = d.model, at = r.spot }) then note(T('Modelo não encontrado.', 'Model not found.'), 'error') end
        end
    end)
end)
RegisterNUICallback('pv3dEdSpot', function(_, cb)
    cb(1)
    if not ED or not ED.key then return end
    local e = ED
    msg('pv3dEdHide')
    SetNuiFocus(false, false)
    CreateThread(function()
        local r = GardenPlace({ title = T('Local da prévia 3D', '3D preview spot'), models = { Config.Shop3DDummy or 'p_bottlejd01x' }, dist = 15.0 })
        if r and r.x then lib.callback.await('garden3d:setSpot', false, e.key, { x = r.x, y = r.y, z = r.z, h = (r.h or 0.0) % 360.0 }) end
        openEditor(e.key, e.title, e.items)
    end)
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    if S3.cur or ED then SetNuiFocus(false, false) end
    GardenPreview.stop()
end)
