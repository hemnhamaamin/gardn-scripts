-- ============================================================================
--  Garden Ilegal · cliente (base: telas, ALT, pontos, interações)
-- ============================================================================
local RSGCore = GardenCore
AddEventHandler('RSGCore:Client:UpdateObject', function() RSGCore = GardenCore end) -- Garden: enxerga itens criados por outros scripts (nome do item, não o de spawn)
GIL = GIL or {}
GIL.Points, GIL.fence, GIL.admin, GIL.law = {}, nil, false, false
GIL.uiOpen, GIL.busy = false, false

local lang = Config.Language
do local k = GetResourceKvpString('gil_lang') if k == 'pt' or k == 'en' then lang = k end end
function GIL.lang() return lang end
function GIL.T(key, ...) return GIL_T(key, lang, ...) end

function GIL.notify(msg, kind)
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:notify', { title = lang == 'en' and 'Underworld' or 'Submundo', description = msg, type = kind or 'info' })
    else
        SendNUIMessage({ action = 'toast', msg = msg, kind = kind or 'info' })
    end
end
RegisterNetEvent('gil:toast', function(msg, kind) GIL.notify(msg, kind) end)

-- itens na bolsa (lado do cliente, só para mostrar opções)
function GIL.items()
    local pd = RSGCore.Functions.GetPlayerData()
    return pd and pd.items or {}
end
function GIL.has(name)
    for _, v in pairs(GIL.items()) do if v and v.name == name and (v.amount or 1) > 0 then return true end end
    return false
end
function GIL.itemWith(name, fn)
    for _, v in pairs(GIL.items()) do if v and v.name == name and fn(v.info or {}) then return v end end
end

-- ---------------------------------------------------------------------------
-- telas
-- ---------------------------------------------------------------------------
function GIL.open(view, data, keepInput)
    GIL.adminOpen = view == 'admin'   -- marcadores dos locais só com o painel aberto
    GIL.uiOpen = true
    GIL.prompt(nil)
    SetNuiFocus(true, not keepInput)
    SendNUIMessage({ action = 'open', view = view, data = data, lang = lang })
end
function GIL.close()
    if Garden3D then Garden3D.done() end
    GIL.adminOpen = false
    GIL.uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if GIL.onClose then local f = GIL.onClose GIL.onClose = nil f() end
end
function GIL.push(data) SendNUIMessage({ action = 'data', data = data }) end
RegisterNUICallback('close', function(_, cb) GIL.close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('gil_lang', lang) TriggerServerEvent('gil:lang', lang) end
    cb('ok')
end)

-- ---------------------------------------------------------------------------
-- ALT: perto aparece só o NOME; segurando ALT aparecem as opções (Garden-UI)
-- ---------------------------------------------------------------------------
local promptSig, promptActs = nil, {}
function GIL.prompt(title, opts)
    if not title then
        promptActs = {}
        if promptSig then promptSig = nil
            if LocalPlayer.state.gardenUI then TriggerEvent('garden-ui:prompts', 'gardenilegal', nil) else SendNUIMessage({ action = 'hint', show = false }) end
        end
        return
    end
    local sig = title
    local items = {}
    promptActs = {}
    for i, o in ipairs(opts or {}) do
        sig = sig .. '|' .. o[1]
        promptActs['o' .. i] = o[2]
        items[#items + 1] = { key = tostring(i), label = o[1], act = 'o' .. i }
    end
    if sig == promptSig then return end
    promptSig = sig
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:prompts', 'gardenilegal', { title = title, alt = true, items = items })
    else
        SendNUIMessage({ action = 'hint', show = true, key = Config.Keys.InteractLabel, text = title .. (items[1] and (' · ' .. items[1].label) or '') })
    end
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= 'gardenilegal' or GIL.uiOpen or GIL.busy then return end
    local f = promptActs[act]
    if f then GIL.prompt(nil) CreateThread(f) end
end)

-- quem quiser mostrar algo no ALT registra aqui: fn() -> dist, title, { {label, fn}, ... }
GIL.Providers = {}
function GIL.provide(fn) GIL.Providers[#GIL.Providers + 1] = fn end

CreateThread(function()
    while true do
        local sleep = 350
        if not GIL.uiOpen and not GIL.busy and not GIL.placing then
            local best, bd, bt, bo = nil, 999.0, nil, nil
            for _, fn in ipairs(GIL.Providers) do
                local ok, d, t, o = pcall(fn)
                if ok and d and d < bd then best, bd, bt, bo = fn, d, t, o end
            end
            if best then
                GIL.prompt(bt, bo)
                sleep = 0
                if not LocalPlayer.state.gardenUI and IsControlJustPressed(0, Config.Keys.Interact) and bo and bo[1] then
                    GIL.prompt(nil)
                    CreateThread(bo[1][2])
                    Wait(400)
                end
            else
                GIL.prompt(nil)
            end
        elseif promptSig and (GIL.uiOpen or GIL.busy or GIL.placing) then
            GIL.prompt(nil)
        end
        Wait(sleep)
    end
end)

-- ---------------------------------------------------------------------------
-- pontos: NPCs e objetos
-- ---------------------------------------------------------------------------
local Peds, Props, Blips = {}, {}, {}
function GIL.loadModel(h)
    if type(h) == 'string' then h = joaat(h) end
    if not IsModelInCdimage(h) then return false end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h)
end
local function clearPoint(id)
    if Peds[id] and DoesEntityExist(Peds[id]) then DeletePed(Peds[id]) end
    if Props[id] and DoesEntityExist(Props[id]) then DeleteObject(Props[id]) end
    if Blips[id] and DoesBlipExist(Blips[id]) then RemoveBlip(Blips[id]) end
    Peds[id], Props[id], Blips[id] = nil, nil, nil
end
function GIL.pointLabel(p)
    local t = Config.PointTypes[p.type]
    return p.label or (t and GIL_L(t.label, lang)) or '?'
end
local function visible(p)
    if p.type == 'receptador' and GIL.fence and GIL.fence ~= p.id then return false end
    return p.type ~= 'local'
end
local function modeOf(p)
    local t = Config.PointTypes[p.type] or {}
    return p.mode or ((t.npc and t.npc ~= '') and 'npc' or ((t.prop and t.prop ~= '') and 'prop' or 'ponto'))
end
local function refreshBlips()
    for id, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end Blips[id] = nil end
    for id, p in pairs(GIL.Points) do
        if p.blip and visible(p) then
            local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, p.x, p.y, p.z)
            SetBlipSprite(b, joaat(p.type == 'receptador' and 'blip_shop_market_stall' or (p.type == 'contato' and 'blip_mp_roles_bounty_hunter' or 'blip_ambient_loan_shark')), true)
            Citizen.InvokeNative(0x9CB1A1623062F402, b, GIL.pointLabel(p))
            if GetResourceState('Garden-Chaves') == 'started' then b = exports['Garden-Chaves']:track(b, 'ponto:' .. id, { name = GIL.pointLabel(p), sprite = nil, x = p.x, y = p.y, z = p.z }) end
            Blips[id] = b
        end
    end
end

RegisterNetEvent('gil:points', function(list, fence)
    local keep = {}
    for _, p in ipairs(list or {}) do keep[p.id] = true end
    for id, old in pairs(GIL.Points) do
        local np
        for _, p in ipairs(list or {}) do if p.id == id then np = p end end
        if not np or np.x ~= old.x or np.y ~= old.y or np.mode ~= old.mode or np.npc ~= old.npc or np.prop ~= old.prop or np.h ~= old.h then clearPoint(id) end
    end
    GIL.Points = {}
    for _, p in ipairs(list or {}) do GIL.Points[p.id] = p end
    GIL.fence = fence
    for id in pairs(Peds) do if GIL.Points[id] and not visible(GIL.Points[id]) then clearPoint(id) end end
    refreshBlips()
end)

CreateThread(function()
    while true do
        Wait(1500)
        local pc = GetEntityCoords(PlayerPedId())
        for id, p in pairs(GIL.Points) do
            local d = #(pc - vector3(p.x, p.y, p.z))
            if d < 70.0 and visible(p) then
                local t = Config.PointTypes[p.type] or {}
                local mode = modeOf(p)
                if mode == 'npc' and not (Peds[id] and DoesEntityExist(Peds[id])) then
                    local model = p.npc or t.npc or Config.NpcFallback[1]
                    local h = joaat(model)
                    if not GIL.loadModel(h) then h = joaat(Config.NpcFallback[1]) GIL.loadModel(h) end
                    if HasModelLoaded(h) then
                        -- 26/11: nasce no chão de verdade (antes era z - 1.0: com o ponto salvo no chão o NPC ficava
                        -- 1 m enterrado, meio agachado) e só congela depois de assentar em pé
                        local gz = GIL.groundAt(p.x, p.y, p.z)
                        local ped = CreatePed(h, p.x, p.y, gz, p.h or 0.0, false, false, false, false)
                        Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
                        SetEntityInvincible(ped, true)
                        SetBlockingOfNonTemporaryEvents(ped, true)
                        SetEntityHeading(ped, p.h or 0.0)
                        PlaceEntityOnGroundProperly(ped, true)
                        SetModelAsNoLongerNeeded(h)
                        Peds[id] = ped
                        SetTimeout(700, function()
                            if not DoesEntityExist(ped) then return end
                            ClearPedTasksImmediately(ped, false, true)
                            FreezeEntityPosition(ped, true)
                        end)
                    end
                elseif mode == 'prop' and not (Props[id] and DoesEntityExist(Props[id])) then
                    local model = p.prop or t.prop
                    if model and GIL.loadModel(model) then
                        local obj = CreateObject(joaat(model), p.x, p.y, p.z, false, false, false, false, false)
                        SetEntityHeading(obj, p.h or 0.0)
                        PlaceObjectOnGroundProperly(obj)
                        FreezeEntityPosition(obj, true)
                        SetModelAsNoLongerNeeded(joaat(model))
                        Props[id] = obj
                    end
                end
            elseif d > 90.0 and (Peds[id] or Props[id]) then
                if Peds[id] and DoesEntityExist(Peds[id]) then DeletePed(Peds[id]) end
                if Props[id] and DoesEntityExist(Props[id]) then DeleteObject(Props[id]) end
                Peds[id], Props[id] = nil, nil
            end
        end
    end
end)

-- interações dos pontos
GIL.provide(function()
    local pc = GetEntityCoords(PlayerPedId())
    local best, bd = nil, Config.InteractDist
    for _, p in pairs(GIL.Points) do
        if p.type ~= 'local' and visible(p) then
            local d = #(pc - vector3(p.x, p.y, p.z))
            if d < bd then best, bd = p, d end
        end
    end
    if not best then return end
    local en = lang == 'en'
    local p = best
    if p.type == 'contato' then
        return bd, GIL.pointLabel(p), { { en and 'Talk' or 'Conversar', function() GIL.openContact(p.id) end } }
    elseif p.type == 'receptador' then
        return bd, GIL.pointLabel(p), { { en and 'Deal' or 'Negociar', function() GIL.openFence(p.id) end } }
    elseif p.type == 'laboratorio' then
        return bd, GIL.pointLabel(p), { { en and 'Prepare' or 'Preparar', function() GIL.openLab(p.id) end } }
    elseif p.type == 'caixaforte' then
        if (p.ready or 0) > GIL.serverTime() then
            return bd, GIL.pointLabel(p), { { en and 'Already emptied — come back later' or 'Já foi esvaziada — volte depois', function() GIL.notify(GIL.T('lockbox_cd'), 'error') end } }
        end
        local st = GIL.srState and GIL.srState(p.id)
        if st == 'bomb' then
            return bd, GIL.pointLabel(p), { { en and 'Get away! The dynamite is lit' or 'Afaste-se! A dinamite está acesa', function() end } }
        elseif st == 'open' then
            return bd, GIL.pointLabel(p), { { en and 'Collect the loot' or 'Recolher os itens', function() GIL.srCollect(p) end } }
        end
        return bd, GIL.pointLabel(p), { { (en and 'Crack the strongroom' or 'Arrombar a caixa-forte') .. ' (' .. (en and 'lockpick' or 'gazua') .. ')', function() GIL.crackStrongroom(p) end } }
    elseif p.type == 'cofre' then
        if (p.ready or 0) > GIL.serverTime() then
            return bd, GIL.pointLabel(p), { { en and 'Empty — come back later' or 'Vazio — volte depois', function() GIL.notify(GIL.T('lockbox_cd'), 'error') end } }
        end
        return bd, GIL.pointLabel(p), { { (en and 'Crack it' or 'Arrombar') .. ' (' .. (en and 'lockpick' or 'gazua') .. ')', function() GIL.crackLockbox(p) end } }
    end
end)

-- chão de verdade embaixo de um ponto (cache): o marcador não afunda nem flutua
local groundCache = {}
function GIL.groundAt(x, y, z)
    local k = ('%.1f:%.1f:%.1f'):format(x, y, z)
    local g = groundCache[k]
    if g == nil then
        local ok, gz = GetGroundZFor_3dCoord(x, y, z + 1.5, false)
        if not ok or math.abs(gz - z) > 4.0 then ok, gz = GetGroundZFor_3dCoord(x, y, z + 0.2, false) end
        g = (ok and math.abs(gz - z) <= 4.0) and gz or (z - 0.98)
        if ok then groundCache[k] = g end   -- só guarda quando o chão já carregou
    end
    return g
end

-- locais de contrato não criam nada no mapa: admin (com o painel aberto) e quem tem contrato lá veem um marcador
CreateThread(function()
    while true do
        local any = false
        local pc = GetEntityCoords(PlayerPedId())
        local c = GIL.contract
        for id, p in pairs(GIL.Points) do
            if p.type == 'local' then
                local mine = c and c.place and c.place.id == id and c.stage == 'go'
                if ((GIL.admin and GIL.adminOpen) or mine) and #(pc - vector3(p.x, p.y, p.z)) < 60.0 then
                    any = true
                    local gz = GIL.groundAt(p.x, p.y, p.z)
                    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, p.x, p.y, gz + 0.02, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.9, 0.9, 0.04, 255, 255, 252, mine and 70 or 55, false, false, 2, false, 0, 0, false)
                end
            end
        end
        Wait(any and 0 or 700)
    end
end)
GIL.provide(function()
    if not GIL.admin then return end
    local pc = GetEntityCoords(PlayerPedId())
    for id, p in pairs(GIL.Points) do
        if p.type == 'local' then
            local d = #(pc - vector3(p.x, p.y, p.z))
            if d < 1.6 then
                local en = lang == 'en'
                return d + 0.8, (en and 'Contract spot #' or 'Local de contrato #') .. id .. (p.label and (' · ' .. p.label) or ''),
                    { { en and '(admin) only you see this' or '(admin) só você vê este ponto', function() end } }
            end
        end
    end
end)

-- hora do servidor (para cooldown dos cofres sem perguntar toda hora)
local nowBase, nowAt = 0, 0
function GIL.serverTime() return nowBase + math.floor((GetGameTimer() - nowAt) / 1000) end
CreateThread(function()
    while true do
        local t = lib.callback.await('gil:now', false)
        if t then nowBase, nowAt = t, GetGameTimer() end
        Wait(60000)
    end
end)

-- ---------------------------------------------------------------------------
-- Informante / receptador / grupo
-- ---------------------------------------------------------------------------
function GIL.openContact(id)
    local d = lib.callback.await('gil:contact', false, id)
    if not d then return end
    GIL.point = id
    GIL.open('contact', d)
end
local function fence3d(d)
    local o = {}
    for _, it in ipairs(d.shop or {}) do
        if not it.locked then o[#o + 1] = { ref = it.item, item = it.item, label = it.label, price = it.price, stock = it.stock, image = it.image } end
    end
    return o
end
function GIL.openFence(id)
    if Garden3D and Garden3D.has() then return end
    local d = lib.callback.await('gil:fence', false, id)
    if not d then return end
    GIL.point = id
    -- prévia 3D (Garden-UI): abre no 3D se o receptador tiver local e itens com modelo
    Garden3D.open({ id = id, title = d.point and d.point.label or 'Receptador', money = d.money, img = d.img, items = fence3d(d),
        buy = function(it) local r = lib.callback.await('gil:fenceBuy', false, id, it.item, 1) return r ~= nil and r ~= false end,
        list = function()
            local nd = lib.callback.await('gil:fence', false, id)
            if nd then d = nd end
            GIL.point = id
            GIL.open('fence', d)
        end,
        hide = function() GIL.uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end,
        refresh = function() local nd = lib.callback.await('gil:fence', false, id) if nd then return { items = fence3d(nd) } end end,
    })
end
RegisterNetEvent('gil:openGroup', function(d) if not GIL.uiOpen then GIL.point = nil GIL.open('group', d) end end)

RegisterNUICallback('accept', function(d, cb) cb({ data = lib.callback.await('gil:accept', false, GIL.point, d.key) }) end)
RegisterNUICallback('abandon', function(_, cb) cb({ data = lib.callback.await('gil:abandon', false, GIL.point) }) end)
RegisterNUICallback('deliver', function(d, cb) cb({ data = lib.callback.await('gil:deliver', false, GIL.point, d.slot) }) end)
RegisterNUICallback('sell', function(d, cb) cb({ data = lib.callback.await('gil:fenceSell', false, GIL.point, d.item, d.n) }) end)
RegisterNUICallback('buy', function(d, cb) cb({ data = lib.callback.await('gil:fenceBuy', false, GIL.point, d.item, d.n) }) end)
RegisterNUICallback('groupCreate', function(d, cb) cb(lib.callback.await('gil:groupCreate', false, GIL.point, d) or {}) end)
RegisterNUICallback('groupData', function(_, cb) cb(lib.callback.await('gil:groupData', false) or {}) end)
RegisterNUICallback('groupInvite', function(d, cb) cb(lib.callback.await('gil:groupInvite', false, d.id) or {}) end)
RegisterNUICallback('nearby', function(_, cb) cb(lib.callback.await('gil:nearby', false) or {}) end)
RegisterNUICallback('groupAnswer', function(d, cb) cb(lib.callback.await('gil:groupAnswer', false, d.yes) or {}) end)
RegisterNUICallback('groupLeave', function(_, cb) cb(lib.callback.await('gil:groupLeave', false) or {}) end)
RegisterNUICallback('groupMember', function(d, cb) cb(lib.callback.await('gil:groupMember', false, d.cid, d.action) or {}) end)
RegisterNUICallback('groupEdit', function(d, cb) cb(lib.callback.await('gil:groupEdit', false, d) or {}) end)
RegisterNUICallback('groupSignal', function(_, cb) cb({ ok = lib.callback.await('gil:groupSignal', false) }) end)

-- sinal de colega no mapa
RegisterNetEvent('gil:signal', function(s)
    local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, s.x, s.y, s.z)
    SetBlipSprite(b, joaat('blip_ambient_companion'), true)
    Citizen.InvokeNative(0x9CB1A1623062F402, b, s.name)
    SetTimeout((s.time or 90) * 1000, function() if DoesBlipExist(b) then RemoveBlip(b) end end)
end)

-- ---------------------------------------------------------------------------
-- início
-- ---------------------------------------------------------------------------
local function boot()
    local d = lib.callback.await('gil:init', false)
    if not d then return end
    GIL.admin, GIL.law = d.admin, d.law
    TriggerEvent('gil:points', d.points, d.fence)
    if GIL.setLadders then GIL.setLadders(d.ladders) end
    if GIL.setScenes then GIL.setScenes(d.scenes) end
    TriggerEvent('gil:zips', d.zips or {})
    TriggerServerEvent('gil:lang', lang)
    TriggerServerEvent('gil:ready')
end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() Wait(2000) boot() end)
CreateThread(function() Wait(2500) if LocalPlayer.state.isLoggedIn then boot() end end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for id in pairs(GIL.Points) do clearPoint(id) end
    if GIL.uiOpen then SetNuiFocus(false, false) end
    GIL.prompt(nil)
end)


-- ---------------------------------------------------------------------------
-- laboratório clandestino: escolhe a receita e espera a barra
-- ---------------------------------------------------------------------------
function GIL.openLab(pointId)
    if GIL.busy then return end
    local list = lib.callback.await('gil:labList', false, pointId)
    if not list then return end
    local en = lang == 'en'
    local opts = {}
    for _, r in ipairs(list) do
        opts[#opts + 1] = {
            title = ('%s%s'):format(r.label, (r.n or 1) > 1 and (' ×' .. r.n) or ''),
            description = r.low and ((en and 'Reputation level ' or 'Reputação nível ') .. r.level) or r.ing,
            icon = r.image and ((GardenImagePath or 'nui://rsg-inventory/html/images/') .. r.image) or nil, disabled = not r.ok,
            onSelect = function()
                local s = lib.callback.await('gil:labStart', false, pointId, r.id)
                if not s then return end
                GIL.busy = true
                local ok = lib.progressBar({ duration = s.time * 1000, label = en and 'Preparing...' or 'Preparando...', canCancel = true,
                    disable = { move = true, combat = true, car = true }, anim = { dict = 'mech_inventory@crafting@fallbacks', clip = 'full_craft_and_stow', flag = 1 } })
                GIL.busy = false
                lib.callback.await('gil:labEnd', false, ok and true or false)
            end,
        }
    end
    lib.registerContext({ id = 'gil_lab', title = en and 'Hidden lab' or 'Laboratório clandestino', options = opts })
    lib.showContext('gil_lab')
end
