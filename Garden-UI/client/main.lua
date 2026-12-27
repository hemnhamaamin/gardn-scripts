-- ============================================================================
--  Garden UI · cliente
--  O ox_lib e o rNotify mandam tudo para cá quando este recurso está ligado
--  (eventos locais 'garden-ui:*'). Também dá para usar direto:
--    exports['Garden-UI']:notify({ title, description, type, duration })
--    exports['Garden-UI']:showText('[E] Abrir')   /  exports['Garden-UI']:hideText()
--    exports['Garden-UI']:prompts('id', { title = 'Bolsa', items = { { key = 'G', label = 'Soltar', hold = true } } })
--    exports['Garden-UI']:hidePrompts('id')
-- ============================================================================
local RES = GetCurrentResourceName()
local focused = false

local function send(action, data) SendNUIMessage({ action = action, data = data }) end

local function setup()
    LocalPlayer.state:set('gardenUI', true, false)
    send('config', {
        lang = Config.Language, notifyPos = Config.NotifyPosition, notifyMs = Config.NotifyDuration,
        notifyMax = Config.NotifyMax, textPos = Config.TextUIPosition,
    })
end

CreateThread(function() Wait(250) setup() end)
AddEventHandler('onClientResourceStart', function(r) if r == RES then CreateThread(function() Wait(250) setup() end) end end)
AddEventHandler('onResourceStop', function(r)
    if r ~= RES then return end
    LocalPlayer.state:set('gardenUI', false, false)
    if focused or altOpen then SetNuiFocus(false, false) end
end)

-- ---------------------------------------------------------------------------
-- ponte do ox_lib: mensagens no mesmo formato do ox_lib
-- ---------------------------------------------------------------------------
AddEventHandler('garden-ui:ox', function(msg)
    if type(msg) ~= 'table' or not msg.action then return end
    SendNUIMessage({ action = 'ox', ox = msg.action, data = msg.data })
end)

AddEventHandler('garden-ui:focus', function(on, allowInput, cursor)
    focused = on and true or false
    if on then
        SetNuiFocus(true, cursor ~= false)
        SetNuiFocusKeepInput(allowInput and true or false)
    else
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
    end
end)

-- respostas do painel -> ox_lib
for _, name in ipairs({ 'openContext', 'clickContext', 'closeContext', 'inputData', 'closeAlert', 'progressComplete' }) do
    RegisterNUICallback(name, function(data, cb)
        cb(1)
        TriggerEvent('garden-ui:oxcb', name, data)
    end)
end

-- ---------------------------------------------------------------------------
-- API própria
-- ---------------------------------------------------------------------------
local function notify(d)
    if type(d) == 'string' then d = { description = d } end
    send('notify', d or {})
end
exports('notify', notify)
AddEventHandler('garden-ui:notify', notify)
RegisterNetEvent('garden-ui:client:notify', notify)

exports('showText', function(text, opts)
    opts = type(opts) == 'table' and opts or {}
    opts.text = text
    SendNUIMessage({ action = 'ox', ox = 'textUi', data = opts })
end)
exports('hideText', function() SendNUIMessage({ action = 'ox', ox = 'textUiHide' }) end)

-- grupo de botões de interação (substitui os prompts nativos)
exports('prompts', function(id, data) send('prompts', { id = id, data = data }) end)
exports('hidePrompts', function(id) send('prompts', { id = id, hide = true }) end)
exports('promptProgress', function(id, key, value) send('promptProgress', { id = id, key = key, value = value }) end)

-- mesmos botões por evento local (usado pelos prompts do rsg-core, inventário e appearance)
-- grupo com alt = true: mostra só o nome; ALT abre as opções e a escolha volta
-- pelo evento local 'garden-ui:choose' (id, act)
local AltGroups, altOpen, altLatch = {}, false, false   -- altLatch: este aperto do ALT já abriu (só reabre depois de soltar)
local altList, altSel = {}, 1     -- opções na mesma ordem da tela: { id, act }
local RefreshAlt                  -- definida depois do openAlt
-- o menu do ALT NÃO pega o foco da tela: o jogo continua lendo as teclas.
-- Assim não aparece o cursor do jogo (o "G" no meio da tela) e o ALT nunca fica travado:
-- soltou o ALT (lido do jogo, quadro a quadro) = fecha.
-- Escolher: roda do mouse + clique esquerdo, ou as teclas 1 a 8 (ainda segurando ALT).
local NUMKEYS = { 0xE6F612E4, 0x1CE6D9EB, 0x4F49CC4C, 0x8F9F9E58, 0xAB62E997, 0xA1FDE2A6, 0xB03A913B, 0x42385422 }
local WHEEL_UP, WHEEL_DOWN = 0xCC1075A7, 0xFD0F0C2C          -- arma anterior / próxima (roda do mouse)
local CLICK = 0x07CE1E61                                      -- atacar (clique esquerdo)
-- de mão vazia o clique esquerdo vira "soco" (INPUT_MELEE_ATTACK) e o "atacar" não dispara:
-- por isso o clique só funcionava pelas teclas 1-8. Agora qualquer um destes escolhe.
local CLICKS = { 0x07CE1E61, 0xB2F377E8, 0xC7B5340A }        -- atacar · soco (clique de mão vazia) · Enter
local BLOCK = { CLICK, 0xF84FA74F, WHEEL_UP, WHEEL_DOWN, 0xAC4BD4F1, 0xB238FE0B, 0x0F39B3D4 }   -- clique, mirar, roda, roda de armas
local function altCount() local n = 0 for _ in pairs(AltGroups) do n = n + 1 end return n end
local function closeAlt()
    if not altOpen then return end
    altOpen = false
    altList = {}
    send('altmenu', { show = false })
end
local function pickAlt(i)
    local o = altList[i]
    closeAlt()
    if o then TriggerEvent('garden-ui:choose', o.id, o.act) end
end
AddEventHandler('garden-ui:prompts', function(id, data)
    local isNew = AltGroups[id] == nil
    if data and data.alt then AltGroups[id] = data else AltGroups[id] = nil end
    if altOpen then
        if altCount() == 0 then closeAlt() elseif isNew and data and data.alt then RefreshAlt() end   -- grupo novo chegou com o menu aberto
    end
    if data then send('prompts', { id = id, data = data, altLabel = (Config.AltMenu or {}).Label or 'ALT' }) else send('prompts', { id = id, hide = true }) end
end)
local function openAlt()
    local ids = {}
    for id in pairs(AltGroups) do ids[#ids + 1] = id end
    table.sort(ids)
    local groups = {}
    altList, altSel = {}, 1
    for _, id in ipairs(ids) do
        local g = AltGroups[id]
        local items = {}
        for _, it in ipairs(g.items or {}) do
            if not it.disabled then
                items[#items + 1] = { key = it.key, label = it.label, act = it.act }
                altList[#altList + 1] = { id = id, act = it.act == nil and it.key or it.act }
            end
        end
        groups[#groups + 1] = { id = id, title = g.title, items = items, side = g.side }
    end
    if #altList == 0 then return end
    altOpen = true
    send('altmenu', { show = true, groups = groups, sel = 1 })
end
RefreshAlt = function() if altOpen then openAlt() end end   -- (local acima)
CreateThread(function()
    local key = (Config.AltMenu or {}).Key or 0x8AAA0AD4
    while true do
        if altOpen then
            DisableControlAction(0, key, true)
            for _, c in ipairs(BLOCK) do DisableControlAction(0, c, true) end
            for _, c in ipairs(NUMKEYS) do DisableControlAction(0, c, true) end
            for _, c in ipairs(CLICKS) do DisableControlAction(0, c, true) end
            if not IsDisabledControlPressed(0, key) or IsPauseMenuActive() or IsNuiFocused() then
                closeAlt()
            else
                local moved = false
                if IsDisabledControlJustPressed(0, WHEEL_DOWN) then altSel = altSel % #altList + 1 moved = true end
                if IsDisabledControlJustPressed(0, WHEEL_UP) then altSel = (altSel - 2) % #altList + 1 moved = true end
                if moved then send('altmark', { sel = altSel }) end
                local clicked = false
                for _, c in ipairs(CLICKS) do if IsDisabledControlJustPressed(0, c) then clicked = true end end
                if clicked then pickAlt(altSel)
                else
                    for i, c in ipairs(NUMKEYS) do
                        if i <= #altList and IsDisabledControlJustPressed(0, c) then pickAlt(i) break end
                    end
                end
            end
            Wait(0)
        else
            if next(AltGroups) then DisableControlAction(0, key, true) end
            local held = IsDisabledControlPressed(0, key) or IsControlPressed(0, key)
            if not held then altLatch = false
            elseif not altLatch and next(AltGroups) and not IsNuiFocused() and not IsPauseMenuActive() then
                altLatch = true
                openAlt()
            end
            Wait((next(AltGroups) or held) and 0 or 50)
        end
    end
end)
-- a tela ainda pode mandar a escolha (ex.: alguém com o foco aberto clicou)
RegisterNUICallback('altChoose', function(d, cb)
    cb(1)
    closeAlt()
    if d and d.id then TriggerEvent('garden-ui:choose', d.id, d.act) end
end)
RegisterNUICallback('altClose', function(_, cb) cb(1) closeAlt() end)
exports('closeAlt', closeAlt)
AddEventHandler('garden-ui:promptProgress', function(id, key, value) send('promptProgress', { id = id, key = key, value = value }) end)

-- botãozinho de cancelar discreto (canto superior esquerdo, abaixo da HUD)
--   exports['Garden-UI']:cancel('meuscript', { key = 'X', label = 'Cancelar' })  /  exports['Garden-UI']:cancel('meuscript', nil)
--   TriggerEvent('garden-ui:cancel', 'meuscript', { key = 'X', label = 'Parar' })
--   Nos prompts, item com cancel = true (ou rótulo Cancelar/Parar/Voltar/Levantar) vai sozinho para cá.
exports('cancel', function(id, data) send('cancel', { id = id, data = data }) end)
AddEventHandler('garden-ui:cancel', function(id, data) send('cancel', { id = id, data = data }) end)

-- ---------------------------------------------------------------------------
-- /gardenui: mostra cada peça do visual (admin / tester)
-- ---------------------------------------------------------------------------
RegisterNetEvent('garden-ui:client:test', function()
    local pt = Config.Language ~= 'en'
    notify({ title = pt and 'Garden UI' or 'Garden UI', description = pt and 'Notificação de informação.' or 'Info notification.', type = 'info' })
    Wait(400)
    notify({ title = pt and 'Sucesso' or 'Success', description = pt and 'Tudo certo por aqui.' or 'All good here.', type = 'success' })
    Wait(400)
    notify({ title = pt and 'Atenção' or 'Warning', description = pt and 'Cuidado com isso.' or 'Careful with that.', type = 'warning' })
    Wait(400)
    notify({ title = pt and 'Erro' or 'Error', description = pt and 'Algo deu errado.' or 'Something went wrong.', type = 'error' })
    if lib and lib.showTextUI then
        lib.showTextUI(pt and '[E] - Abrir a porta' or '[E] - Open the door')
        Wait(3000)
        lib.hideTextUI()
        lib.progressBar({ duration = 2500, label = pt and 'Coletando...' or 'Collecting...' })
        lib.progressCircle({ duration = 2000, label = pt and 'Abrindo' or 'Opening' })
        local r = lib.alertDialog({ header = 'Garden UI', content = pt and 'Este é o alerta no padrão Garden Studios.\n\nQuer continuar?' or 'This is the Garden Studios style alert.\n\nContinue?', centered = true, cancel = true })
        if r == 'confirm' then
            local inp = lib.inputDialog(pt and 'Formulário' or 'Form', {
                { type = 'input', label = pt and 'Nome' or 'Name', placeholder = 'Arthur', required = true, icon = 'user' },
                { type = 'number', label = pt and 'Quantidade' or 'Amount', default = 1, min = 1, max = 10 },
                { type = 'select', label = pt and 'Cidade' or 'Town', options = { { value = 'val', label = 'Valentine' }, { value = 'sd', label = 'Saint Denis' } } },
                { type = 'checkbox', label = pt and 'Lembrar' or 'Remember' },
                { type = 'slider', label = pt and 'Volume' or 'Volume', default = 50, min = 0, max = 100 },
            })
            if inp then notify({ type = 'success', description = json.encode(inp) }) end
        end
        lib.registerContext({
            id = 'garden_ui_test', title = 'Garden UI',
            options = {
                { title = pt and 'Opção simples' or 'Simple option', description = pt and 'Com descrição embaixo' or 'With a description', icon = 'star', onSelect = function() notify({ type = 'success', description = 'OK' }) end },
                { title = pt and 'Submenu' or 'Submenu', icon = 'folder', menu = 'garden_ui_test2', arrow = true },
                { title = pt and 'Com progresso' or 'With progress', icon = 'heart', progress = 65, readOnly = true },
                { title = pt and 'Desativada' or 'Disabled', icon = 'lock', disabled = true },
            },
        })
        lib.registerContext({
            id = 'garden_ui_test2', title = pt and 'Submenu' or 'Submenu', menu = 'garden_ui_test',
            options = { { title = pt and 'Voltar funciona' or 'Back works', icon = 'check' } },
        })
        lib.showContext('garden_ui_test')
    end
end)


-- ---------------------------------------------------------------------------
-- estresse alto (HUD) deixa as barras de progresso mais lentas: craft, colheita, corte...
-- ---------------------------------------------------------------------------
CreateThread(function()
    local last = 1
    while true do
        Wait(2000)
        local st = LocalPlayer.state.stress or 0
        local v = st >= 100 and 1.5 or (st >= 70 and 1.25 or 1)
        if v ~= last then last = v SendNUIMessage({ action = 'stressSlow', v = v }) end
    end
end)

-- ---------------------------------------------------------------------------
-- VORP / standalone: avisos que os scripts mandam no formato do RSG
-- VORP / standalone: notifications sent by scripts in the RSG format
-- ---------------------------------------------------------------------------
if GardenFW ~= 'rsg' then
    RegisterNetEvent('RSGCore:Notify', function(texto, tipo, dur)
        if type(texto) == 'table' then texto = texto.text or texto.description or '' end
        notify({ description = texto, type = tipo or 'inform', duration = dur })
    end)
    RegisterNetEvent('rsg-inventory:client:ItemBox', function(item, tipo, qtd)
        if type(item) ~= 'table' then return end
        local en = Config.Language == 'en'
        local sinal = (tipo == 'remove') and '-' or '+'
        notify({ description = ('%s%d %s'):format(sinal, tonumber(qtd) or 1, item.label or item.name or ''), type = (tipo == 'remove') and 'inform' or 'success', duration = 2500 })
    end)
end

-- VORP: comida e bebida dos scripts (formato rsg-hud) viram fome/sede do vorp_metabolism
-- VORP: food and drink from scripts (rsg-hud format) feed vorp_metabolism
if GardenFW == 'vorp' then
    AddEventHandler('hud:client:UpdateHunger', function(v) TriggerEvent('vorpmetabolism:changeValue', 'Hunger', math.floor((tonumber(v) or 0) * 10)) end)
    AddEventHandler('hud:client:UpdateThirst', function(v) TriggerEvent('vorpmetabolism:changeValue', 'Thirst', math.floor((tonumber(v) or 0) * 10)) end)
end
