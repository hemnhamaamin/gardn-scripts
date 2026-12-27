-- ============================================================================
--  Garden Feira · cliente
-- ============================================================================
GFE = { Stalls = {}, uiOpen = false, placing = false }

local lang = Config.Language
do local k = GetResourceKvpString('gfe_lang') if k == 'pt' or k == 'en' then lang = k end end
local function T(key, ...) return GFE_T(key, lang, ...) end

local function notify(msg, kind)
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:notify', { title = T('title'), description = msg, type = kind or 'info' })
    else
        SendNUIMessage({ action = 'toast', msg = msg, kind = kind or 'info' })
    end
end
RegisterNetEvent('gfe:toast', function(msg, kind) notify(msg, kind) end)

local hintSig = nil
local function hint(items, head)
    local sig = items and json.encode(items) .. (head or '') or nil
    if sig == hintSig then return end
    hintSig = sig
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:prompts', 'gardenfeira', items and { title = head or T('title'), items = items, alt = true } or nil)
    else
        SendNUIMessage({ action = 'hint', show = items ~= nil, items = items, title = head })
    end
end

-- ---------------------------------------------------------------------------
-- telas
-- ---------------------------------------------------------------------------
function GFE.open(view, data)
    GFE.uiOpen = true
    hint(nil)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', view = view, data = data, lang = lang, img = Config.ImagePath })
end
function GFE.close()
    if GFE.previewStop then GFE.previewStop() end
    GFE.uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end
RegisterNUICallback('close', function(_, cb) GFE.close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then
        lang = d.lang
        SetResourceKvp('gfe_lang', lang)
        TriggerServerEvent('gfe:lang', lang)
    end
    cb('ok')
end)

-- chamadas da tela que vão direto ao servidor
local PASS = { stall = 'gfe:stall', sellData = 'gfe:sellData', buy = 'gfe:buy', buyListing = 'gfe:buyListing', list = 'gfe:list', unlist = 'gfe:unlist',
    collect = 'gfe:collect', adminData = 'gfe:adminData', adminSave = 'gfe:adminSave', adminDelete = 'gfe:adminDelete', adminRestock = 'gfe:adminRestock',
    adminNearby = 'gfe:adminNearby', ownerData = 'gfe:ownerData', ownerPrice = 'gfe:ownerPrice', ownerPut = 'gfe:ownerPut', ownerTake = 'gfe:ownerTake',
    ownerCollect = 'gfe:ownerCollect', ownerInfo = 'gfe:ownerInfo', ownerWithdraw = 'gfe:ownerWithdraw' }
RegisterNUICallback('srv', function(d, cb)
    local ev = d and PASS[d.ev]
    if not ev then cb({}) return end
    cb({ r = lib.callback.await(ev, false, d.data) })
end)

-- ---------------------------------------------------------------------------
-- barracas: blips e NPCs
-- ---------------------------------------------------------------------------
local Peds, Blips = {}, {}

local function loadModel(h)
    if type(h) == 'string' then h = joaat(h) end
    if not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h) and h or nil
end

local function delPed(id) if Peds[id] and DoesEntityExist(Peds[id]) then DeletePed(Peds[id]) end Peds[id] = nil end
local function rebuildBlips()
    for k, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end Blips[k] = nil end
    if not Config.ShowBlips then return end
    for id, s in pairs(GFE.Stalls) do
        if s.blip ~= false and s.x then
            local k = Config.Kinds[s.kind] or {}
            local b = BlipAddForCoords(1664425300, s.x + 0.0, s.y + 0.0, s.z + 0.0)
            local sprite = joaat(k.blip or Config.BlipFallback)
            SetBlipSprite(b, sprite, true)
            SetBlipScale(b, 0.8)
            BlipAddModifier(b, joaat('BLIP_MODIFIER_MP_COLOR_32'))
            Citizen.InvokeNative(0x9CB1A1623062F402, b, s.name or T('title'))
            if GetResourceState('Garden-Chaves') == 'started' then b = exports['Garden-Chaves']:track(b, 'banca:' .. id, { name = s.name or T('title'), sprite = k.blip or Config.BlipFallback, x = s.x, y = s.y, z = s.z }) end
            Blips[id] = b
        end
    end
end

RegisterNetEvent('gfe:stalls', function(list)
    for id in pairs(Peds) do delPed(id) end
    GFE.Stalls = {}
    for _, s in ipairs(list or {}) do GFE.Stalls[s.id] = s end
    rebuildBlips()
end)

local function init()
    local r = lib.callback.await('gfe:init', false, lang)
    if r then TriggerEvent('gfe:stalls', r) end
end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() Wait(1500) init() end)
AddEventHandler('onResourceStart', function(r) if r == GetCurrentResourceName() then CreateThread(function() Wait(2000) init() end) end end)
CreateThread(function() Wait(4000) if not next(GFE.Stalls) then init() end end)

-- NPC só aparece perto
CreateThread(function()
    while true do
        Wait(1500)
        local pc = GetEntityCoords(PlayerPedId())
        for id, s in pairs(GFE.Stalls) do
            local d = #(pc - vector3(s.x, s.y, s.z))
            if s.npc and s.npc ~= '' and d < 70.0 and not (Peds[id] and DoesEntityExist(Peds[id])) then
                local h = loadModel(s.npc)
                if not h then for _, m in ipairs(Config.NpcFallback) do h = loadModel(m) if h then break end end end
                if h then
                    local okG, gz = GetGroundZFor_3dCoord(s.x, s.y, s.z + 1.0, false)
                    local ped = CreatePed(h, s.x, s.y, okG and gz or s.z, s.h or 0.0, false, false, false, false)
                    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
                    SetEntityInvincible(ped, true)
                    FreezeEntityPosition(ped, true)
                    SetBlockingOfNonTemporaryEvents(ped, true)
                    SetEntityCanBeDamaged(ped, false)
                    SetModelAsNoLongerNeeded(h)
                    Peds[id] = ped
                end
            elseif (d > 90.0 or not s.npc or s.npc == '') and Peds[id] then
                delPed(id)
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- interação
-- ---------------------------------------------------------------------------
local function openStall(s)
    local d = lib.callback.await('gfe:stall', false, s.id)
    if d then GFE.open('stall', d) end
end
local function openManage(s)
    local d = lib.callback.await('gfe:ownerData', false, s.id)
    if d then GFE.open('manage', d) end
end
local function openSell(s)
    local d = lib.callback.await('gfe:sellData', false, s.id)
    if d then GFE.open('sell', d) end
end

local altTarget = nil
local RSGc = GardenCore
AddEventHandler('RSGCore:Client:UpdateObject', function() RSGc = GardenCore end) -- Garden: enxerga itens criados por outros scripts (nome do item, não o de spawn)
function myCid() local pd = RSGc.Functions.GetPlayerData() return pd and pd.citizenid end
local function runAction(act, s)
    if act == 'buy' then openStall(s) elseif act == 'sell' then openSell(s) elseif act == 'manage' then openManage(s) end
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= 'gardenfeira' or not altTarget or GFE.uiOpen then return end
    local s = altTarget
    hint(nil)
    CreateThread(function() runAction(act, s) end)
end)

CreateThread(function()
    local K = Config.Keys
    while true do
        local sleep = 700
        local ped = PlayerPedId()
        local items, best = nil, nil
        if not GFE.uiOpen and not GFE.placing and not IsPedInAnyVehicle(ped, false) and not IsEntityDead(ped) then
            local pc = GetEntityCoords(ped)
            local bd = 999.0
            for _, s in pairs(GFE.Stalls) do
                local d = #(pc - vector3(s.x, s.y, s.z))
                if d < 12.0 then sleep = 0 end
                if d < bd then best, bd = s, d end
            end
            if best and bd < Config.InteractDist then
                items = { { key = K.OpenLabel, label = T('h_buy'), act = 'buy' } }
                if best.kind == 'jogadores' then items[#items + 1] = { key = K.AltLabel, label = T('h_sell'), act = 'sell' } end
                if best.kind == 'comercio' then
                    local pd = RSGc.Functions.GetPlayerData()
                    local mine = best.ownerCid and best.ownerCid == myCid()
                    local job = best.job and pd and pd.job and pd.job.name == best.job
                    if mine or job then items[#items + 1] = { key = K.AltLabel, label = T('h_manage'), act = 'manage' } end
                end
            end
        end
        if items then
            altTarget = best
            hint(items, best.name)
            if not LocalPlayer.state.gardenUI then
                for _, it in ipairs(items) do
                    local ctl = it.key == K.OpenLabel and K.Open or K.Alt
                    if IsControlJustPressed(0, ctl) then hint(nil) runAction(it.act, best) Wait(300) break end
                end
            end
        else
            altTarget = nil
            hint(nil)
        end
        Wait(sleep)
    end
end)

-- ---------------------------------------------------------------------------
-- painel /feira e posição com a mira
-- ---------------------------------------------------------------------------
-- Modo de colocar PADRÃO (Garden-UI place): clique coloca, roda/← → gira sem abrir a roda de armas,
-- ↑ ↓ sobe/desce, Ctrl ajuste fino, dá para andar e correr; botão direito / X volta.
-- Standard placement (Garden-UI place). done(result) -> { x, y, z, h } | nil
function GFE.placeMode(npc, done)
    if GFE.placing then return end
    GFE.placing = true
    CreateThread(function()
        local en = lang == 'en'
        local r = GardenPlace({
            title = en and 'Place stall' or 'Posicionar barraca',
            models = (npc and npc ~= '') and { npc } or {}, ped = true, dist = 30.0,
        })
        local result = nil
        if r and r.x then result = { x = r.x, y = r.y, z = r.z, h = r.h % 360.0 } end
        GFE.placing = false
        if done then done(result) end
    end)
end

function GFE.openAdmin()
    local d = lib.callback.await('gfe:adminData', false)
    if d then GFE.open('admin', d) end
end
RegisterNetEvent('gfe:openAdmin', function() GFE.openAdmin() end)

RegisterNUICallback('adminPlace', function(d, cb)
    cb('ok')
    GFE.close()
    Wait(150)
    GFE.placeMode(d and d.npc, function(pos)
        GFE.openAdmin()
        if pos then SendNUIMessage({ action = 'placed', pos = pos }) end
    end)
end)
-- ---------------------------------------------------------------------------
-- prévia 3D: o prop aparece fixo no ponto escolhido da barraca e só gira
-- ---------------------------------------------------------------------------
function GFE.previewStop() GardenPreview.stop() end
-- 28/11: barraca sem ponto marcado (ou ponto perdido) → o item aparece na frente do jogador, na altura do balcão
local function autoSpot()
    local ped = PlayerPedId()
    local pc, h = GetEntityCoords(ped), GetEntityHeading(ped)
    local r = math.rad(h)
    local x, y = pc.x - math.sin(r) * 0.95, pc.y + math.cos(r) * 0.95
    local ok, gz = GetGroundZFor_3dCoord(x, y, pc.z + 1.0, false)
    return { x = x, y = y, z = (ok and gz or (pc.z - 1.0)) + 0.95, h = h }
end
RegisterNUICallback('preview', function(d, cb)
    if d and (type(d.prev) ~= 'table' or d.prev.auto or not tonumber(d.prev.x)) then d.prev = autoSpot() end
    cb('ok')
    if not GardenPreview.show({ model = d and d.model, at = d and d.prev }) then
        if d and d.model then notify(T('noModel'), 'error') end
        SendNUIMessage({ action = 'previewFail' })
    end
end)
RegisterNUICallback('previewRot', function(d, cb) cb('ok') GardenPreview.rotate(d and d.d) end)
RegisterNUICallback('previewOff', function(_, cb) cb('ok') GFE.previewStop() end)
-- staff: escolhe com a mira onde a prévia aparece
RegisterNUICallback('adminPrev', function(_, cb)
    cb('ok')
    GFE.close()
    Wait(150)
    if GFE.placing then return end
    GFE.placing = true
    CreateThread(function()
        local r = GardenPlace({ title = lang == 'en' and '3D preview spot' or 'Local da prévia 3D', models = { Config.PreviewDummy or 'p_bottlejd01x' }, dist = 15.0 })
        GFE.placing = false
        GFE.openAdmin()
        if r and r.x then SendNUIMessage({ action = 'prevPlaced', pos = { x = r.x, y = r.y, z = r.z, h = (r.h or 0.0) % 360.0 } }) end
    end)
end)

-- staff (e dono): testar o modelo 3D na frente do personagem por 6 s, sem perder o que está editando
RegisterNUICallback('adminTest3d', function(d, cb)
    cb('ok')
    local model = d and tostring(d.model or ''):gsub('[^%w_]', '') or ''
    if model == '' then return end
    SetNuiFocus(false, false)
    CreateThread(function()
        local ped = PlayerPedId()
        local c = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.3, 0.0)
        local ok = GardenPreview.show({ model = model, at = { x = c.x, y = c.y, z = c.z, h = GetEntityHeading(ped) } })
        if not ok then notify(T('noModel') .. ' ' .. model, 'error') else Wait(6000) end
        GFE.previewStop()
        if GFE.uiOpen then SetNuiFocus(true, true) end
        SendNUIMessage({ action = 'test3dDone' })
    end)
end)

RegisterNUICallback('adminHere', function(_, cb)
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    cb({ x = c.x, y = c.y, z = c.z - 1.0, h = GetEntityHeading(ped) })
end)
RegisterNUICallback('adminTp', function(d, cb)
    cb('ok')
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if not x then return end
    GFE.close()
    DoScreenFadeOut(300) Wait(350)
    SetEntityCoordsNoOffset(PlayerPedId(), x + 1.0, y, z + 0.3, false, false, false)
    Wait(500) DoScreenFadeIn(400)
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    for id in pairs(Peds) do delPed(id) end
    for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    hint(nil)
    GFE.previewStop()
    if GFE.uiOpen then SetNuiFocus(false, false) end
end)
