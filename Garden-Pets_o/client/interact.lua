-- ============================================================================
--  Garden Pets · interação pelo ALT / ALT interaction
--  Perto aparece só o NOME. SEGURANDO ALT aparecem as opções; soltou, somem.
--  Com Garden-UI ligado usa o menu dele; sem ele, o menu próprio dos Pets.
--  Grupos "quietos" (cajado, forma) não mostram nome: só aparecem segurando ALT.
--  Up close only the NAME shows. HOLDING ALT shows the options; release and they vanish.
--  "Quiet" groups (staff, wild shape) show no name: they only appear while holding ALT.
-- ============================================================================
GPE = GPE or {}
local Groups = {}          -- [id] = { title, items = { { label, fn } }, quiet }
local sig = {}
local altOpen = false
local UI_ID = 'gardenpets'
local quietPushed = false

local function gardenUI() return GetResourceState('Garden-UI') == 'started' or GetResourceState('Garden-UI_o') == 'started' or GetResourceState('Garden-UI_c') == 'started' or LocalPlayer.state.gardenUI == true end

local function uiItems(id, g)
    local items = {}
    for i, it in ipairs(g.items) do items[#items + 1] = { key = i == 1 and Config.Interact.Label or tostring(i), label = it[1], act = id .. ':' .. i } end
    return items
end
local function pushOne(id)
    local g = Groups[id]
    if g then TriggerEvent('garden-ui:prompts', UI_ID .. '_' .. id, { title = g.title, alt = true, items = uiItems(id, g) })
    else TriggerEvent('garden-ui:prompts', UI_ID .. '_' .. id, nil) end
end

-- publica / publish
local function push(changed)
    if gardenUI() then
        local g = Groups[changed]
        if not g or not g.quiet or quietPushed then pushOne(changed) end
    else
        local list = {}
        for id, g in pairs(Groups) do if not g.quiet then list[#list + 1] = { id = id, title = g.title } end end
        table.sort(list, function(a, b) return a.id < b.id end)
        SendNUIMessage({ action = 'hint', show = #list > 0, title = list[1] and list[1].title or '', key = Config.Interact.Label })
    end
end

-- GPE.offer(id, title, items, quiet)  items = { { 'Rótulo', function() end }, ... }  · title = nil remove
function GPE.offer(id, title, items, quiet)
    local labels = {}
    for _, it in ipairs(items or {}) do labels[#labels + 1] = it[1] end
    local s = title and (title .. '|' .. tostring(quiet) .. '|' .. table.concat(labels, ',')) or nil
    if s == sig[id] then
        if title then Groups[id].items = items end   -- funções novas, mesmo texto / new functions, same text
        return
    end
    sig[id] = s
    if title and items and #items > 0 then
        Groups[id] = { title = title, items = items, quiet = quiet }
    else
        Groups[id] = nil
    end
    push(id)
end
function GPE.clearOffers() for id in pairs(Groups) do GPE.offer(id, nil) end end

local function run(id, i)
    local g = Groups[id]
    local it = g and g.items[tonumber(i) or 0]
    if it and it[2] then CreateThread(it[2]) end
end

-- escolha vinda do Garden-UI / choice from Garden-UI
AddEventHandler('garden-ui:choose', function(id, act)
    if type(id) ~= 'string' or id:sub(1, #UI_ID + 1) ~= UI_ID .. '_' then return end
    local gid, i = tostring(act or ''):match('^(.-):(%d+)$')
    if gid then run(gid, i) end
end)

-- Garden-UI: os grupos quietos só entram enquanto ALT está apertado
-- Garden-UI: quiet groups are only published while ALT is held
CreateThread(function()
    while true do
        local hasQuiet = false
        for _, g in pairs(Groups) do if g.quiet then hasQuiet = true break end end
        if gardenUI() and (hasQuiet or quietPushed) then
            Wait(0)
            local key = Config.Interact.Key
            local held = (IsControlPressed(0, key) or IsDisabledControlPressed(0, key)) and not IsPauseMenuActive()
            if held and not quietPushed and not GPE.view then
                quietPushed = true
                for id, g in pairs(Groups) do if g.quiet then pushOne(id) end end
            elseif not held and quietPushed then
                Wait(150)
                quietPushed = false
                for id, g in pairs(Groups) do if g.quiet then TriggerEvent('garden-ui:prompts', UI_ID .. '_' .. id, nil) end end
            end
        else
            Wait(300)
        end
    end
end)

-- sem Garden-UI: segurar ALT abre o menu próprio / without Garden-UI: hold ALT for our own menu
local function closeAlt()
    if not altOpen then return end
    altOpen = false
    if not GPE.view then SetNuiFocus(false, false) SetNuiFocusKeepInput(false) end
    SendNUIMessage({ action = 'altmenu', show = false })
end
RegisterNUICallback('altChoose', function(d, cb)
    cb(1)
    closeAlt()
    if d and d.id then run(d.id, d.i) end
end)

CreateThread(function()
    while true do
        if gardenUI() or not next(Groups) or GPE.view or GPE.aiming then
            if altOpen then closeAlt() end
            Wait(300)
        else
            Wait(0)
            local key = Config.Interact.Key
            DisableControlAction(0, key, true)
            if altOpen then
                DisableControlAction(0, 0xA987235F, true) DisableControlAction(0, 0xD2047988, true)   -- câmera parada / camera still
                DisableControlAction(0, 0x07CE1E61, true) DisableControlAction(0, 0xF84FA74F, true)   -- sem atirar / no shooting
                if not IsDisabledControlPressed(0, key) then closeAlt() end
            elseif IsDisabledControlPressed(0, key) and not IsPauseMenuActive() then
                local groups = {}
                for id, g in pairs(Groups) do
                    local items = {}
                    for i, it in ipairs(g.items) do items[#items + 1] = { i = i, label = it[1] } end
                    groups[#groups + 1] = { id = id, title = g.title, items = items }
                end
                table.sort(groups, function(a, b) return a.id < b.id end)
                altOpen = true
                SetNuiFocus(true, true)
                SetNuiFocusKeepInput(true)
                SendNUIMessage({ action = 'altmenu', show = true, groups = groups, key = Config.Interact.Label })
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if gardenUI() then for id in pairs(Groups) do TriggerEvent('garden-ui:prompts', UI_ID .. '_' .. id, nil) end end
end)
