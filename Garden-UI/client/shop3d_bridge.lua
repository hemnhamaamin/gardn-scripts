-- ============================================================================
--  Garden-UI · ponte da prévia 3D para as LOJAS (incluir no client_scripts da loja:
--  '@Garden-UI/client/shop3d_bridge.lua') e na tela da loja: <script src="nui://Garden-UI/html/garden-3d.js"></script>
--
--  Garden3D.open({
--      id = 'balcao1', title = 'Antiquário', sub = 'Itens raros', money = '$',
--      items = { { ref = 12, item = 'apple', label = 'Maçã', price = 1.5, stock = 3, image = 'apple.png' } },
--      buy  = function(it) ... return true/false, novoEstoque end,   -- compra 1 (pode usar callbacks)
--      list = function() ... end,       -- mostra a tela normal da loja (lista)
--      hide = function() ... end,       -- esconde a tela da loja SEM encerrar a visita (voltar pro 3D)
--      close = function() ... end,      -- encerra a visita (saiu do 3D fechando)
--  })  -> true se abriu no 3D
--  Garden3D.done()  -> chame quando a loja fechar pela tela normal
-- ============================================================================
Garden3D = { cur = nil }
local RES = GetCurrentResourceName()

local function strip(items)
    local o = {}
    for _, it in ipairs(items or {}) do
        o[#o + 1] = { ref = it.ref, item = it.item, label = it.label, price = it.price, stock = it.stock, image = it.image }
    end
    return o
end

-- abre no 3D se der; se não, abre a lista normal (a resposta chega por 'garden3d:opened')
function Garden3D.open(o)
    o.key = RES .. ':' .. tostring(o.id or 'loja')
    Garden3D.cur = o
    local sent = false
    if GetResourceState('Garden-UI') == 'started' then
        local okc, r = pcall(function()
            return exports['Garden-UI']:shop3d({ key = o.key, title = o.title, sub = o.sub, money = o.money, items = strip(o.items), start = o.start, img = o.img })
        end)
        sent = okc and r == true
    end
    if not sent then
        if o.list then o.list() end
        Garden3D.pill(false)
    end
end
AddEventHandler('garden3d:opened', function(key, ok)
    local c = Garden3D.cur
    if not c or key ~= c.key or ok then return end
    if c.list then c.list() end
    Garden3D.pill(false)
end)
function Garden3D.pill(on) SendNUIMessage({ action = 'garden3d', on = on and true or false }) end
function Garden3D.done() Garden3D.cur = nil Garden3D.pill(false) end
function Garden3D.has() return Garden3D.cur ~= nil end

AddEventHandler('garden3d:buy', function(key, ref)
    local c = Garden3D.cur
    if not c or key ~= c.key then return end
    CreateThread(function()
        local it
        for _, x in ipairs(c.items or {}) do if x.ref == ref then it = x end end
        local ok, stock = false, nil
        if it and c.buy then
            local s, a, b = pcall(c.buy, it)
            if s then ok, stock = a, b end
        end
        TriggerEvent('garden3d:bought', key, ok and true or false, stock)
    end)
end)
AddEventHandler('garden3d:exit', function(key, reason)
    local c = Garden3D.cur
    if not c or key ~= c.key then return end
    if reason == 'list' then
        if c.list then c.list() end
        Garden3D.pill(true)
    else
        Garden3D.cur = nil
        if c.close then c.close() end
    end
end)
-- botão "Ver em 3D" na tela da loja
RegisterNUICallback('garden3dBack', function(_, cb)
    cb('ok')
    local c = Garden3D.cur
    if not c then return end
    if c.hide then c.hide() end
    Garden3D.pill(false)
    if c.refresh then
        local nc = c.refresh()
        if nc then for k, v in pairs(nc) do c[k] = v end end
    end
    Garden3D.open(c)
end)
