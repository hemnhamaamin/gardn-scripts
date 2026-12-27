-- ============================================================================
--  Garden Cozinha · cardápios (placas), caixa de venda e gestão (/equipe)
-- ============================================================================
GCZ.Points = {}
local Props, Blips = {}, {}

-- botões de interação (lista separada da das estações)
local hintSig = nil
local function hint(items, head)
    local sig = items and json.encode(items) .. (head or '') or nil
    if sig == hintSig then return end
    hintSig = sig
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:prompts', 'gardencozinha_pt', items and { title = head, items = items, alt = true } or nil)
    else
        SendNUIMessage({ action = 'hint', show = items ~= nil, items = items, title = head })
    end
end

local function delProp(k) if Props[k] and DoesEntityExist(Props[k]) then DeleteObject(Props[k]) end Props[k] = nil end
local function rebuildBlips()
    for k, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end Blips[k] = nil end
    for k, p in pairs(GCZ.Points) do
        if p.kind == 'register' and p.blip then
            local b = BlipAddForCoords(1664425300, p.x + 0.0, p.y + 0.0, p.z + 0.0)
            SetBlipSprite(b, joaat(Config.Register.Blip), true)
            SetBlipScale(b, 0.8)
            BlipAddModifier(b, joaat('BLIP_MODIFIER_MP_COLOR_32'))
            Citizen.InvokeNative(0x9CB1A1623062F402, b, p.name .. ' · ' .. GCZ_L(Config.Register.BlipName, GCZ.lang()))
            if GetResourceState('Garden-Chaves') == 'started' then b = exports['Garden-Chaves']:track(b, 'caixa:' .. k, { name = p.name, sprite = Config.Register.Blip, x = p.x, y = p.y, z = p.z }) end
            Blips[k] = b
        end
    end
end

RegisterNetEvent('gcz:points', function(list)
    local seen = {}
    for _, p in ipairs(list or {}) do
        local old = GCZ.Points[p.key]
        if old and (old.prop ~= p.prop or old.x ~= p.x or old.y ~= p.y or old.h ~= p.h) then delProp(p.key) end
        GCZ.Points[p.key] = p
        seen[p.key] = true
    end
    for k in pairs(GCZ.Points) do if not seen[k] then GCZ.Points[k] = nil delProp(k) end end
    rebuildBlips()
end)

-- objetos só aparecem perto
CreateThread(function()
    while true do
        Wait(1500)
        local pc = GetEntityCoords(PlayerPedId())
        for k, p in pairs(GCZ.Points) do
            local d = #(pc - vector3(p.x, p.y, p.z))
            if p.prop ~= '' and d < 60.0 and not (Props[k] and DoesEntityExist(Props[k])) then
                local h = GCZ.loadModel(p.prop)
                if h then
                    local o = CreateObject(h, p.x, p.y, p.z, false, false, false, false, false)
                    SetEntityHeading(o, p.h or 0.0)
                    FreezeEntityPosition(o, true)
                    SetModelAsNoLongerNeeded(h)
                    Props[k] = o
                end
            elseif d > 80.0 and Props[k] then
                delProp(k)
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- interação: placa = ver cardápio · caixa = comprar (equipe: abastecer)
-- ---------------------------------------------------------------------------
local staffCache = {}
local function isStaffAt(placeId)
    local c = staffCache[placeId]
    if c and GetGameTimer() - c.at < 5000 then return c.v end
    local r = lib.callback.await('gcz:pointState', false, placeId)
    local v = r and r.staff or false
    staffCache[placeId] = { at = GetGameTimer(), v = v }
    return v
end
RegisterNetEvent('RSGCore:Client:OnJobUpdate', function() staffCache = {} end)

local function nearestStationOf(placeId)
    local pc = GetEntityCoords(PlayerPedId())
    local best, bd = nil, 9999.0
    for _, s in pairs(GCZ.Stations) do
        if s.place == placeId then
            local d = #(pc - vector3(s.x, s.y, s.z))
            if d < bd then best, bd = s, d end
        end
    end
    return best
end

function GCZ.openManage(stationId, tab)
    local d = lib.callback.await('gcz:manage', false, stationId)
    if not d then return end
    GCZ.staffStation = stationId
    d.tab = tab
    GCZ.open('manage', d)
end

local altTarget = nil
local function runPoint(act, p)
    if not p then return end
    if act == 'menu' then
        local d = lib.callback.await('gcz:menuView', false, { place = p.place, slot = p.slot })
        if d then GCZ.open('menu', d) end
    elseif act == 'buy' then
        local d = lib.callback.await('gcz:regView', false, p.place)
        if d then GCZ.regPlace = p.place GCZ.open('register', d) end
    elseif act == 'stock' then
        local st = nearestStationOf(p.place)
        if st then GCZ.openManage(st.id, 'caixa') else GCZ.notify(GCZ.T('no_place'), 'error') end
    end
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= 'gardencozinha_pt' or not altTarget or GCZ.uiOpen then return end
    local p = altTarget
    hint(nil)
    CreateThread(function() runPoint(act, p) end)
end)

CreateThread(function()
    local K = Config.Keys
    while true do
        local sleep = 700
        local items, best = nil, nil
        local ped = PlayerPedId()
        if not GCZ.uiOpen and not GCZ.placing and not GCZ.cooking and not IsPedInAnyVehicle(ped, false) and not IsEntityDead(ped) then
            local pc = GetEntityCoords(ped)
            local bd = 999.0
            for _, p in pairs(GCZ.Points) do
                local d = #(pc - vector3(p.x, p.y, p.z))
                if d < 10.0 then sleep = 0 end
                if d < bd then best, bd = p, d end
            end
            if best and bd < (Config.InteractDist + 0.3) then
                if best.kind == 'board' then
                    items = { { key = K.CookLabel, label = GCZ.T('h_menu'), act = 'menu' } }
                else
                    items = { { key = K.CookLabel, label = GCZ.T('h_register'), act = 'buy' } }
                    if isStaffAt(best.place) then items[#items + 1] = { key = K.AltLabel, label = GCZ.T('h_stock'), act = 'stock' } end
                end
            end
        end
        if items then
            altTarget = best
            hint(items, best.name)
            if not LocalPlayer.state.gardenUI then
                for _, it in ipairs(items) do
                    local ctl = it.key == K.CookLabel and K.Cook or K.Alt
                    if IsControlJustPressed(0, ctl) then hint(nil) runPoint(it.act, best) Wait(300) break end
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
-- NUI
-- ---------------------------------------------------------------------------
local MANAGE = { menuSave = 'gcz:menuSave', pointRemove = 'gcz:pointRemove', regBlip = 'gcz:regBlip', regStock = 'gcz:regStock',
    regTake = 'gcz:regTake', regCollect = 'gcz:regCollect' }
RegisterNUICallback('mg', function(d, cb)
    local ev = d and MANAGE[d.ev]
    if not ev or not GCZ.staffStation then cb({}) return end
    local data = type(d.data) == 'table' and d.data or {}
    data.station = GCZ.staffStation
    cb({ r = lib.callback.await(ev, false, data) })
end)

RegisterNUICallback('regBuy', function(d, cb)
    cb(lib.callback.await('gcz:regBuy', false, { place = GCZ.regPlace, lot = d.lot, qty = d.qty }) or {})
end)

-- posicionar placa/caixa com a mira e voltar para a gestão
RegisterNUICallback('pointPlace', function(d, cb)
    cb('ok')
    local station = GCZ.staffStation
    if not station then return end
    local reg = d.kind == 'register'
    GCZ.close()
    Wait(150)
    GCZ.placeMode('object', { props = reg and Config.Register.Props or Config.Menu.Props, prop = d.prop, allowMap = true,
        titleKey = reg and 'place_register' or 'place_board' }, function(pos)
        if pos then
            local r = lib.callback.await('gcz:pointSet', false, { station = station, kind = d.kind, slot = d.slot, pos = pos })
            if r then r.tab = reg and 'caixa' or 'cardapio' GCZ.staffStation = station GCZ.open('manage', r) return end
        end
        GCZ.openManage(station, reg and 'caixa' or 'cardapio')
    end)
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    for k in pairs(Props) do delProp(k) end
    for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    hint(nil)
end)
