-- ============================================================================
--  Garden Moonshine · cliente (pontos, interação e telas)
-- ============================================================================
GMC = GMC or {}
GMC.Points, GMC.Shacks = {}, {}
GMC.cid, GMC.admin = nil, false
GMC.busy, GMC.uiOpen = false, false

local lang = Config.Language
do local k = GetResourceKvpString('gms_lang') if k == 'pt' or k == 'en' then lang = k end end
function GMC.lang() return lang end
function GMC.T(key, ...) return GMS_T(key, lang, ...) end

function GMC.notify(msg, kind) SendNUIMessage({ action = 'toast', kind = kind or 'info', msg = msg }) end
RegisterNetEvent('gms:toast', function(msg, kind) GMC.notify(msg, kind) end)

-- ---------------------------------------------------------------------------
-- telas
-- ---------------------------------------------------------------------------
function GMC.open(view, data)
    GMC.uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', view = view, data = data, lang = lang })
end
function GMC.close()
    GMC.uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if GMC.stopStationAnim then GMC.stopStationAnim() end
end
RegisterNUICallback('close', function(_, cb) GMC.close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then
        lang = d.lang
        SetResourceKvp('gms_lang', lang)
        TriggerServerEvent('gms:lang', lang)
    end
    cb('ok')
end)

-- ---------------------------------------------------------------------------
-- acesso
-- ---------------------------------------------------------------------------
function GMC.shackOf(pt) return pt and GMC.Shacks[pt.shack] end
function GMC.isMember(sh)
    if not sh then return false end
    if GMC.admin then return true end
    for _, c in ipairs(sh.members or {}) do if c == GMC.cid then return true end end
    return false
end

-- ---------------------------------------------------------------------------
-- blips e props
-- ---------------------------------------------------------------------------
local Blips, Props = {}, {}

local function removeBlips()
    for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    Blips = {}
end

local function makeBlips()
    removeBlips()
    for id, pt in pairs(GMC.Points) do
        if pt.blip then
            local sprite = tonumber(pt.sprite) or (pt.sprite and pt.sprite ~= '' and joaat(pt.sprite)) or Config.Shack.BlipSprite
            local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, pt.x, pt.y, pt.z) -- BLIP_ADD_FOR_COORDS
            SetBlipSprite(b, sprite, true)
            SetBlipScale(b, 0.2)
            local sh = GMC.shackOf(pt)
            local name = (pt.label and pt.label ~= '') and pt.label or (sh and sh.name) or GMS.L(Config.Shack.BlipName, lang)
            Citizen.InvokeNative(0x9CB1A1623062F402, b, name) -- SET_BLIP_NAME
            Blips[id] = b
        end
    end
end

local function deleteProp(id)
    local e = Props[id]
    if e and DoesEntityExist(e) then DeleteObject(e) end
    Props[id] = nil
end
function GMC.propOf(id) local e = Props[id] return (e and DoesEntityExist(e)) and e or nil end

local function spawnProp(pt)
    if not pt.prop or pt.prop == '' then return end
    local hash = joaat(pt.prop)
    if not IsModelInCdimage(hash) then return end
    RequestModel(hash)
    local t = GetGameTimer() + 4000
    while not HasModelLoaded(hash) and GetGameTimer() < t do Wait(20) end
    if not HasModelLoaded(hash) then return end
    local o = CreateObject(hash, pt.x, pt.y, pt.z, false, false, false)
    SetEntityHeading(o, pt.h or 0.0)
    FreezeEntityPosition(o, true)
    SetModelAsNoLongerNeeded(hash)
    Props[pt.id] = o
end

CreateThread(function()
    while true do
        Wait(1500)
        local pos = GetEntityCoords(PlayerPedId())
        for id, pt in pairs(GMC.Points) do
            local d = #(pos - vector3(pt.x, pt.y, pt.z))
            if pt.prop and pt.prop ~= '' then
                if d < 60.0 and not GMC.propOf(id) then spawnProp(pt)
                elseif d > 75.0 and Props[id] then deleteProp(id) end
            end
        end
    end
end)

RegisterNetEvent('gms:points', function(list)
    for id in pairs(Props) do deleteProp(id) end
    GMC.Points = {}
    for _, pt in ipairs(list or {}) do GMC.Points[pt.id] = pt end
    makeBlips()
    if GMC.onData then GMC.onData() end
end)

RegisterNetEvent('gms:shacks', function(list)
    GMC.Shacks = {}
    for _, sh in ipairs(list or {}) do GMC.Shacks[sh.id] = sh end
    makeBlips()
    if GMC.onData then GMC.onData() end
end)

-- ---------------------------------------------------------------------------
-- botão de interação
-- ---------------------------------------------------------------------------
local promptShown = nil
local function showPrompt(text, sub)
    local key = text and (text .. (sub or '')) or nil
    if promptShown == key then return end
    promptShown = key
    SendNUIMessage({ action = 'prompt', text = text, sub = sub, key = Config.InteractLabel })
end
GMC.showPrompt = showPrompt

local function promptFor(pt)
    local sh = GMC.shackOf(pt)
    local t = pt.type
    if t == 'entrance' then
        if not sh then return nil end
        if GMC.isMember(sh) then return GMC.T('p_enter'), sh.name end
        if not sh.owner and (sh.price or 0) > 0 then return GMC.T('p_buy'), ('%s · %d %s'):format(sh.name, sh.price, Config.MoneyLabel) end
        if sh.barOpen then return GMC.T('p_visit'), sh.name end
        return GMC.T('p_locked'), sh.ownerName or sh.name
    elseif t == 'exit' then return GMC.T('p_exit'), sh and sh.name
    elseif t == 'still' or t == 'mash' or t == 'ledger' or t == 'supply' then
        if not GMC.isMember(sh) then return nil end
        return GMC.T('p_' .. t)
    elseif t == 'bar' then
        if not sh or not (sh.upgrades or {}).bar then return nil end
        if not sh.barOpen and not GMC.isMember(sh) then return nil end
        return GMC.T('p_bar')
    elseif t == 'buyer' then
        if GMC.delivery and GMC.delivery.buyer and GMC.delivery.buyer.id == pt.id then return GMC.T('p_buyer') end
    end
end

-- abre o livro já na aba pedida
function GMC.openLedger(sh, tab)
    local d = lib.callback.await('gms:ledger', false, sh.id)
    if not d then return end
    d.tab = tab
    GMC.ledgerShack = sh.id
    GMC.open('ledger', d)
end

local function interact(pt)
    local sh = GMC.shackOf(pt)
    local t = pt.type
    if t == 'entrance' then
        if GMC.isMember(sh) or (sh and sh.barOpen) then return GMC.doorEnter(sh) end
        if sh and not sh.owner and (sh.price or 0) > 0 then return GMC.open('buy', { id = sh.id, name = sh.name, price = sh.price, preset = sh.preset }) end
        return GMC.notify(GMC.T('no_access'), 'error')
    elseif t == 'exit' then return GMC.doorExit(sh)
    elseif t == 'still' then
        GMC.stationAnim('still')
        return GMC.openLedger(sh, 'still')
    elseif t == 'ledger' then
        GMC.stationAnim('ledger')
        return GMC.openLedger(sh, 'stock')
    elseif t == 'mash' then
        local d = lib.callback.await('gms:ledger', false, sh.id)
        if not d then return end
        GMC.mashPoint = pt.id
        GMC.stationAnim('mash')
        GMC.fxOnce('mash', pt)
        return GMC.open('mash', d)
    elseif t == 'supply' then
        local d = lib.callback.await('gms:supplyData', false, pt.id)
        if not d then return end
        GMC.supplyPoint = pt.id
        return GMC.open('supply', d)
    elseif t == 'bar' then
        local d = lib.callback.await('gms:barMenu', false, pt.id)
        if not d then return end
        GMC.barPoint = pt.id
        return GMC.open('bar', d)
    elseif t == 'buyer' then
        return GMC.deliveryFinish()
    end
end

-- Garden Studios: perto aparece só o nome; as opções aparecem enquanto o jogador SEGURA o ALT
-- (menu do Garden-UI). Sem o Garden-UI, ou com Config.AltMenu = false, volta para a tecla do Config.InteractKey.
function GMC.useAlt() return Config.AltMenu ~= false and GetResourceState('Garden-UI') == 'started' end
local altShown, altPoint = nil, nil
local function altShow(pt, txt, sub)
    local key = txt and (txt .. (sub or '')) or nil
    altPoint = txt and pt or nil
    if altShown == key then return end
    altShown = key
    if txt then
        TriggerEvent('garden-ui:prompts', 'garden-moonshine', { alt = true, title = sub or 'Moonshine', items = { { key = '1', label = txt, act = 'use' } } })
    else
        TriggerEvent('garden-ui:prompts', 'garden-moonshine', nil)
    end
end
AddEventHandler('garden-ui:choose', function(id)
    if id ~= 'garden-moonshine' or not altPoint then return end
    local pt = altPoint
    altShow(nil)
    interact(pt)
end)

CreateThread(function()
    while true do
        local wait = 500
        if not GMC.uiOpen and not GMC.busy and not GMC.placing then
            local pos = GetEntityCoords(PlayerPedId())
            local best, bestD, txt, sub
            for _, pt in pairs(GMC.Points) do
                local dist = pt.type == 'buyer' and 6.0 or Config.InteractDist
                local d = #(pos.xy - vector2(pt.x, pt.y))
                if d < dist and math.abs(pos.z - pt.z) < 2.6 and (not bestD or d < bestD) then
                    local a, b = promptFor(pt)
                    if a then best, bestD, txt, sub = pt, d, a, b end
                end
            end
            if best then
                wait = 0
                if GMC.useAlt() then
                    altShow(best, txt, sub)
                else
                    showPrompt(txt, sub)
                    if IsControlJustReleased(0, Config.InteractKey) then
                        showPrompt(nil)
                        interact(best)
                    end
                end
            else
                showPrompt(nil) altShow(nil)
            end
        else
            showPrompt(nil) altShow(nil)
        end
        Wait(wait)
    end
end)

-- ---------------------------------------------------------------------------
-- callbacks das telas
-- ---------------------------------------------------------------------------
local function refreshLedger(tab)
    if not GMC.ledgerShack then return nil end
    local d = lib.callback.await('gms:ledger', false, GMC.ledgerShack)
    if d then d.tab = tab end
    return d
end

RegisterNUICallback('buyShack', function(d, cb)
    local ok = lib.callback.await('gms:buyShack', false, d.id)
    cb({ ok = ok })
    if ok then GMC.close() end
end)

RegisterNUICallback('startBatch', function(d, cb)
    local ok = lib.callback.await('gms:startBatch', false, GMC.ledgerShack, d.recipe, d.score)
    if ok then GMC.fxOnce('stillStart') end
    cb({ ok = ok, data = refreshLedger('still') })
end)
RegisterNUICallback('collect', function(_, cb)
    GMC.stationAnim('collect')
    local ok = lib.callback.await('gms:collect', false, GMC.ledgerShack)
    cb({ ok = ok, data = refreshLedger('still') })
end)
RegisterNUICallback('stockTake', function(d, cb)
    local ok = lib.callback.await('gms:stockTake', false, GMC.ledgerShack, d.key, d.n)
    cb({ ok = ok, data = refreshLedger('stock') })
end)
RegisterNUICallback('stockPut', function(d, cb)
    local ok = lib.callback.await('gms:stockPut', false, GMC.ledgerShack, d.item, d.n)
    cb({ ok = ok, data = refreshLedger('stock') })
end)
RegisterNUICallback('upgrade', function(d, cb)
    local ok = lib.callback.await('gms:upgrade', false, GMC.ledgerShack, d.id)
    cb({ ok = ok, data = refreshLedger('upgrades') })
end)
RegisterNUICallback('theme', function(d, cb)
    local ok = lib.callback.await('gms:theme', false, GMC.ledgerShack, d.id)
    cb({ ok = ok, data = refreshLedger('shack') })
end)
RegisterNUICallback('partnerAdd', function(d, cb)
    local ok = lib.callback.await('gms:partnerAdd', false, GMC.ledgerShack, d.target)
    cb({ ok = ok, data = refreshLedger('shack') })
end)
RegisterNUICallback('partnerRemove', function(d, cb)
    local ok = lib.callback.await('gms:partnerRemove', false, GMC.ledgerShack, d.cid)
    cb({ ok = ok, data = refreshLedger('shack') })
end)
RegisterNUICallback('barMove', function(d, cb)
    local ok = lib.callback.await('gms:barMove', false, GMC.ledgerShack, d.key, d.n, d.toBar)
    cb({ ok = ok, data = refreshLedger('bar') })
end)
RegisterNUICallback('barPrice', function(d, cb)
    local ok = lib.callback.await('gms:barPrice', false, GMC.ledgerShack, d.key, d.shot, d.bottle)
    cb({ ok = ok, data = refreshLedger('bar') })
end)
RegisterNUICallback('barToggle', function(_, cb)
    local ok = lib.callback.await('gms:barToggle', false, GMC.ledgerShack)
    cb({ ok = ok, data = refreshLedger('bar') })
end)
RegisterNUICallback('barCollect', function(_, cb)
    local ok = lib.callback.await('gms:barCollect', false, GMC.ledgerShack)
    cb({ ok = ok, data = refreshLedger('bar') })
end)
RegisterNUICallback('craftMash', function(d, cb)
    local ok = lib.callback.await('gms:craftMash', false, GMC.mashPoint, d.score)
    local data = refreshLedger('mash')
    cb({ ok = ok, data = data })
end)
RegisterNUICallback('supplyBuy', function(d, cb)
    local ok = lib.callback.await('gms:supplyBuy', false, GMC.supplyPoint, d.item, d.n)
    cb({ ok = ok, data = lib.callback.await('gms:supplyData', false, GMC.supplyPoint) })
end)
RegisterNUICallback('barBuy', function(d, cb)
    local ok = lib.callback.await('gms:barBuy', false, GMC.barPoint, d.key, d.mode)
    cb({ ok = ok, data = lib.callback.await('gms:barMenu', false, GMC.barPoint) })
    if ok and d.mode ~= 'bottle' then GMC.close() end
end)
RegisterNUICallback('deliveryStart', function(d, cb)
    local r = lib.callback.await('gms:deliveryStart', false, GMC.ledgerShack, d.size)
    cb({ ok = r ~= nil })
    if r then
        GMC.close()
        GMC.deliveryBegin(r)
    end
end)

-- livro de receitas (item)
RegisterNetEvent('gms:openBook', function()
    local d = lib.callback.await('gms:book', false)
    if d then GMC.open('book', d) end
end)

-- ---------------------------------------------------------------------------
-- início
-- ---------------------------------------------------------------------------
local function boot()
    local d = lib.callback.await('gms:init', false, lang)
    if not d then return end
    GMC.cid, GMC.admin = d.cid, d.admin
    GMC.Shacks, GMC.Points = {}, {}
    for _, sh in ipairs(d.shacks or {}) do GMC.Shacks[sh.id] = sh end
    for _, pt in ipairs(d.points or {}) do GMC.Points[pt.id] = pt end
    makeBlips()
    if GMC.onData then GMC.onData() end
end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() SetTimeout(2500, boot) end)
RegisterNetEvent('RSGCore:Client:OnJobUpdate', function() SetTimeout(500, boot) end)
AddEventHandler('onClientResourceStart', function(r)
    if r == GetCurrentResourceName() and LocalPlayer.state.isLoggedIn then SetTimeout(1500, boot) end
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    removeBlips()
    TriggerEvent('garden-ui:prompts', 'garden-moonshine', nil)
    for id in pairs(Props) do deleteProp(id) end
    if GMC.uiOpen then SetNuiFocus(false, false) end
end)
