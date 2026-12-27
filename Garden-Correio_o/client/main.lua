-- ============================================================================
--  Garden Correio · cliente (pontos, balcão, telas)
-- ============================================================================
GCC = GCC or {}
GCC.Points, GCC.code, GCC.admin, GCC.carteiro = {}, nil, false, false
GCC.uiOpen, GCC.point = false, nil

local lang = Config.Language
do local k = GetResourceKvpString('gco_lang') if k == 'pt' or k == 'en' then lang = k end end
function GCC.lang() return lang end
function GCC.T(key, ...) return GCO_T(key, lang, ...) end

function GCC.notify(msg, kind)
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:notify', { title = lang == 'en' and 'Post Office' or 'Correio', description = msg, type = kind or 'info' })
    else
        SendNUIMessage({ action = 'toast', msg = msg, kind = kind or 'info' })
    end
end
RegisterNetEvent('gco:toast', function(msg, kind) GCC.notify(msg, kind) end)
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= 'gardencorreio' or GCC.uiOpen then return end
    local f = (GCC.altActs and GCC.altActs[act]) or GCC.altAction
    if not f then return end
    GCC.hint(nil)
    CreateThread(f)
end)
-- sem Garden-UI: a tecla do Config funciona direto
function GCC.pressed() return not LocalPlayer.state.gardenUI and IsControlJustPressed(0, Config.InteractKey) end

-- botão de interação (Garden-UI quando ligado; senão o do próprio script)
-- perto aparece só o NOME; segurando ALT aparece a opção (Garden-UI). fn = o que a opção faz
local hintSig = nil
-- extra = opções a mais no menu do ALT: { { label, fn }, ... }
function GCC.hint(text, key, fn, title, extra)
    GCC.altAction = text and fn or nil
    GCC.altActs = { go = text and fn or nil }
    local items = { { key = key or Config.InteractLabel, label = text, act = 'go' } }
    for i, x in ipairs(text and extra or {}) do
        GCC.altActs['x' .. i] = x[2]
        items[#items + 1] = { key = tostring(i + 1), label = x[1], act = 'x' .. i }
    end
    local sig = text and (text .. (key or '') .. (title or '') .. #items) or nil
    if sig == hintSig then return end
    hintSig = sig
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:prompts', 'gardencorreio', text and { title = title or (lang == 'en' and 'Post Office' or 'Correio'), alt = true, items = items } or nil)
    else
        SendNUIMessage({ action = 'hint', show = text ~= nil, text = text, key = key or Config.InteractLabel })
    end
end

-- ---------------------------------------------------------------------------
-- telas
-- ---------------------------------------------------------------------------
function GCC.open(view, data)
    GCC.uiOpen = true
    GCC.hint(nil)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', view = view, data = data, lang = lang })
end
function GCC.close()
    GCC.uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if GCC.onClose then local f = GCC.onClose GCC.onClose = nil f() end
end
RegisterNUICallback('close', function(_, cb) GCC.close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then
        lang = d.lang
        SetResourceKvp('gco_lang', lang)
        TriggerServerEvent('gco:lang', lang)
    end
    cb('ok')
end)

-- ---------------------------------------------------------------------------
-- pontos: blips, NPCs e objetos
-- ---------------------------------------------------------------------------
local Blips, Peds, Props = {}, {}, {}

local function loadModel(h)
    if not IsModelInCdimage(h) then return false end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h)
end

local function clearPoint(id)
    if Blips[id] and DoesBlipExist(Blips[id]) then RemoveBlip(Blips[id]) end
    if Peds[id] and DoesEntityExist(Peds[id]) then DeletePed(Peds[id]) end
    if Props[id] and DoesEntityExist(Props[id]) then DeleteObject(Props[id]) end
    Blips[id], Peds[id], Props[id] = nil, nil, nil
end

local function pointLabel(p)
    local t = Config.PointTypes[p.type]
    return p.label or (t and GCO_L(t.label, lang)) or 'Correio'
end
GCC.pointLabel = pointLabel

local function makeBlips()
    for id, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end Blips[id] = nil end
    for id, p in pairs(GCC.Points) do
        local t = Config.PointTypes[p.type]
        if p.blip and t then
            local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, p.x, p.y, p.z) -- BLIP_ADD_FOR_COORDS
            SetBlipSprite(b, joaat((t.blip and t.blip ~= '') and t.blip or 'blip_post_office_rec'), true)
            SetBlipScale(b, 0.85)
            Citizen.InvokeNative(0x9CB1A1623062F402, b, pointLabel(p))
            Blips[id] = b
        end
    end
end

function GCC.setPoints(list)
    for id in pairs(Peds) do clearPoint(id) end
    for id in pairs(Props) do clearPoint(id) end
    GCC.Points = {}
    for _, p in pairs(list or {}) do GCC.Points[p.id] = p end
    makeBlips()
    if GCC.onPoints then GCC.onPoints() end
end
RegisterNetEvent('gco:points', function(list) GCC.setPoints(list) end)

-- NPCs e objetos só aparecem perto
CreateThread(function()
    while true do
        Wait(1500)
        local pc = GetEntityCoords(PlayerPedId())
        for id, p in pairs(GCC.Points) do
            local d = #(pc - vector3(p.x, p.y, p.z))
            local t = Config.PointTypes[p.type] or {}
            if d < 70.0 then
                -- modo do ponto: npc, prop (objeto) ou ponto (não cria nada)
                local mode = p.mode or ((t.npc and t.npc ~= '') and 'npc' or ((t.prop and t.prop ~= '') and 'prop' or 'ponto'))
                local npc = mode == 'npc' and (p.npc or t.npc or Config.NpcFallback[1]) or nil
                local propM = mode == 'prop' and (p.prop or t.prop) or nil
                if npc and npc ~= '' and not (Peds[id] and DoesEntityExist(Peds[id])) then
                    local h = joaat(npc)
                    if not IsModelInCdimage(h) then for _, m in ipairs(Config.NpcFallback) do if IsModelInCdimage(joaat(m)) then h = joaat(m) break end end end
                    if loadModel(h) then
                        local okG, gz = GetGroundZFor_3dCoord(p.x, p.y, p.z + 1.0, false)
                        local ped = CreatePed(h, p.x, p.y, okG and gz or p.z - 1.0, p.h or 0.0, false, false, false, false)
                        Citizen.InvokeNative(0x283978A15512B2FE, ped, true) -- roupa aleatória
                        SetEntityInvincible(ped, true)
                        FreezeEntityPosition(ped, true)
                        SetBlockingOfNonTemporaryEvents(ped, true)
                        SetEntityCanBeDamaged(ped, false)
                        SetModelAsNoLongerNeeded(h)
                        Peds[id] = ped
                    end
                end
                if propM and propM ~= '' and not (Props[id] and DoesEntityExist(Props[id])) then
                    local h = joaat(propM)
                    if loadModel(h) then
                        local okG, gz = GetGroundZFor_3dCoord(p.x, p.y, p.z + 1.0, false)
                        local obj = CreateObject(h, p.x, p.y, okG and gz or p.z - 1.0, false, false, false, false, false)
                        SetEntityHeading(obj, p.h or 0.0)
                        FreezeEntityPosition(obj, true)
                        SetModelAsNoLongerNeeded(h)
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

-- ---------------------------------------------------------------------------
-- interação no balcão
-- ---------------------------------------------------------------------------
local busyHint = false
CreateThread(function()
    while true do
        local sleep = 800
        local ped = PlayerPedId()
        local pc = GetEntityCoords(ped)
        local near, nd = nil, 999.0
        for _, p in pairs(GCC.Points) do
            local d = #(pc - vector3(p.x, p.y, p.z))
            if d < 12.0 then sleep = 0 end
            if d < nd then near, nd = p, d end
        end
        if near and nd < Config.InteractDist and not GCC.uiOpen and not GCC.placing and not IsPedInAnyVehicle(ped, false) then
            local t = Config.PointTypes[near.type] or {}
            local txt = t.prompt and GCO_L(t.prompt, lang) or GCC.T('counter')
            if GCC.mission and GCC.mission.final and GCC.mission.final == near.id then txt = GCC.T('bag_final') end
            local pid = near.id
            local act = function()
                if GCC.mission and GCC.mission.final == pid and GCC.missionStop then GCC.missionStop() else GCC.openCounter(pid) end
            end
            local extra = nil
            if near.type == 'board' then
                local en = lang == 'en'
                extra = {
                    { en and 'Pin a notice' or 'Pregar anúncio', function() GCC.openCounter(pid, 'pin') end },
                }
            end
            GCC.hint(txt, Config.InteractLabel, act, pointLabel(near), extra)
            busyHint = true
            if GCC.pressed() then
                GCC.hint(nil)
                act()
                Wait(500)
            end
        elseif busyHint then
            busyHint = false
            if not GCC.missionHint then GCC.hint(nil) end
        end
        Wait(sleep)
    end
end)

local Writes = { letters = true, mailbox = true, telegraph = true, parcels = true }
function GCC.openCounter(pointId, tab)
    local d = lib.callback.await('gco:counter', false, pointId)
    if not d then return end
    GCC.point = pointId
    d.tab = tab
    if tab == 'pin' then d.myNotices = lib.callback.await('gco:noticeMine', false) or {} end
    if d.point.type == 'carteiro' then d.bags = lib.callback.await('gco:bags', false, pointId) end
    GCC.open('counter', d)
    -- quem escreve no balcão pega o caderno; no mural, para e lê
    if Config.CounterWrite and Writes[d.point.type] then
        TaskStartScenarioInPlace(PlayerPedId(), joaat('WORLD_HUMAN_WRITE_NOTEBOOK'), -1, true, false, false, false)
        GCC.onClose = function() ClearPedTasks(PlayerPedId()) end
    end
end

-- /caixapostal: código, agenda, saldo e o que está a caminho
RegisterCommand(Config.BoxCommand, function()
    if GCC.uiOpen then return end
    local d = lib.callback.await('gco:myBox', false)
    if d then GCC.open('mybox', d) end
end, false)

-- ---------------------------------------------------------------------------
-- callbacks do balcão
-- ---------------------------------------------------------------------------
RegisterNUICallback('send', function(d, cb)
    if d.kind ~= 'pombo' then d.point = GCC.point end
    local r = lib.callback.await('gco:send', false, d)
    cb({ ok = r ~= false and r ~= nil, r = r })
    if r and d.kind == 'pombo' and GCC.releasePigeon then
        GCC.close()
        GCC.releasePigeon()
    elseif r and GCC.point then
        SendNUIMessage({ action = 'data', data = lib.callback.await('gco:counter', false, GCC.point) })
    end
end)
RegisterNUICallback('pickup', function(d, cb) cb({ data = lib.callback.await('gco:pickup', false, GCC.point, d.id, d.payCod) }) end)
RegisterNUICallback('withdraw', function(_, cb) cb({ data = lib.callback.await('gco:withdraw', false, GCC.point) }) end)
RegisterNUICallback('buy', function(d, cb) cb({ data = lib.callback.await('gco:buy', false, GCC.point, d.what, d.n) }) end)
RegisterNUICallback('contactSave', function(d, cb) cb({ contacts = lib.callback.await('gco:contactSave', false, d) }) end)
RegisterNUICallback('contactDelete', function(d, cb) cb({ contacts = lib.callback.await('gco:contactDelete', false, d.id) }) end)
RegisterNUICallback('lookup', function(d, cb) cb(lib.callback.await('gco:lookup', false, d.code) or {}) end)
RegisterNUICallback('boardPost', function(d, cb) cb({ data = lib.callback.await('gco:boardPost', false, GCC.point, d) }) end)
RegisterNUICallback('boardSteal', function(d, cb) cb({ data = lib.callback.await('gco:boardSteal', false, GCC.point, d.id) }) end)
RegisterNUICallback('boardDelete', function(d, cb) cb({ data = lib.callback.await('gco:boardDelete', false, GCC.point, d.id) }) end)
RegisterNUICallback('bags', function(_, cb) cb(lib.callback.await('gco:bags', false, GCC.point) or {}) end)
RegisterNUICallback('bagTake', function(d, cb)
    local r = lib.callback.await('gco:bagTake', false, GCC.point, d.dest)
    cb({ ok = r and true or false })
    if r and GCC.startMission then
        GCC.close()
        GCC.startMission(r)
    end
end)

-- ---------------------------------------------------------------------------
-- início
-- ---------------------------------------------------------------------------
local function boot()
    local d = lib.callback.await('gco:init', false)
    if not d then return end
    GCC.code, GCC.admin, GCC.carteiro = d.code, d.admin, d.carteiro
    TriggerServerEvent('gco:lang', lang)
    GCC.setPoints(d.points)
end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() Wait(2000) boot() end)
RegisterNetEvent('RSGCore:Client:OnJobUpdate', function() Wait(500) boot() end)
AddEventHandler('onClientResourceStart', function(r) if r == GetCurrentResourceName() then Wait(1500) boot() end end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    for id in pairs(GCC.Points) do clearPoint(id) end
    for id in pairs(Peds) do clearPoint(id) end
    GCC.hint(nil)
    if GCC.uiOpen then SetNuiFocus(false, false) end
end)
