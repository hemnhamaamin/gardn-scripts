-- ============================================================================
--  Garden Trader · cliente (postos com açougueiro, ALT, carcaça no ombro,
--  carroça de entrega, rota, bandidos, NUI)
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('tr_lang') if k == 'pt' or k == 'en' then lang = k end end
local function notify(msg, kind) TriggerEvent('garden-ui:notify', { title = lang == 'en' and 'Garden Trader' or 'Garden Caçador', description = msg, type = kind or 'info' }) end
RegisterNetEvent('tr:toast', function(msg, kind) notify(msg, kind) end)
RegisterNetEvent('tr:toggleLang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp('tr_lang', lang) TriggerServerEvent('tr:lang', lang)
    notify(lang == 'pt' and 'Idioma: Português' or 'Language: English')
end)
local W = {
    pt = { biz = 'Abrir o negócio', carcass = 'Entregar a carcaça', cancel = 'Cancelar a viagem', drop = 'Entregar as mercadorias', blipP = 'Posto de comércio', blipD = 'Entrega: %s',
        wagon = 'Carroça de entrega', handing = 'Entregando a carcaça', lost = 'A carroça foi destruída.', far = 'Volte para a carroça: ela precisa chegar ao ponto.', ambush = 'Bandidos na estrada! Proteja a carroça.',
        left = 'Faltam %d min para a entrega.' },
    en = { biz = 'Open the business', carcass = 'Hand in the carcass', cancel = 'Cancel the run', drop = 'Deliver the goods', blipP = 'Trading post', blipD = 'Drop-off: %s',
        wagon = 'Delivery wagon', handing = 'Handing in the carcass', lost = 'The wagon was destroyed.', far = 'Get back to the wagon: it has to reach the drop-off.', ambush = 'Bandits on the road! Protect the wagon.',
        left = '%d min left for the delivery.' },
}
local function w(k) return (W[lang] or W.pt)[k] or k end

local Posts, Points, PostPeds, Blips, uiOpen, busy = {}, {}, {}, {}, false, false
local Run = nil   -- { veh, blip, x, y, z, label, ends, start, ambush, bandits = {}, total }
local function hello() TriggerServerEvent('tr:lang', lang) TriggerServerEvent('tr:hello') end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', hello)
RegisterNetEvent('vorp:SelectedCharacter', hello)
CreateThread(function() Wait(2500) hello() end)

local function loadModel(m)
    local h = type(m) == 'number' and m or joaat(m)
    if not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 6000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h) and h or nil
end
local function anyModel(first, list)
    local m = first and loadModel(first)
    if m then return m end
    for _, x in ipairs(list or {}) do m = loadModel(x) if m then return m end end
    return nil
end

-- ------------------------------------------------------------------ postos, blips e açougueiros
local function clearBlips() for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end Blips = {} end
local function makeBlips()
    clearBlips()
    for _, p in ipairs(Posts) do
        if p.blip then local b = BlipAddForCoords(1664425300, p.x + 0.0, p.y + 0.0, p.z + 0.0) SetBlipSprite(b, joaat('blip_shop_butcher'), true) Citizen.InvokeNative(0x9CB1A1623062F402, b, p.label) Blips['p' .. p.id] = b end
    end
end
RegisterNetEvent('tr:all', function(ps, pts)
    for _, e in pairs(PostPeds) do if DoesEntityExist(e) then DeleteEntity(e) end end
    Posts, Points, PostPeds = ps or {}, pts or {}, {}
    makeBlips()
end)
CreateThread(function()
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        for _, p in ipairs(Posts) do
            local d = #(pc - vector3(p.x, p.y, p.z))
            if d < 60.0 and not PostPeds[p.id] then
                local m = anyModel(p.model, Config.PostModels)
                if m then
                    local e = CreatePed(m, p.x, p.y, p.z, p.h or 0.0, false, false, false, false)
                    Citizen.InvokeNative(0x283978A15512B2FE, e, true)
                    SetEntityAsMissionEntity(e, true, true) SetBlockingOfNonTemporaryEvents(e, true) SetEntityInvincible(e, true) FreezeEntityPosition(e, true)
                    SetModelAsNoLongerNeeded(m)
                    PostPeds[p.id] = e
                end
            elseif d > 80.0 and PostPeds[p.id] then if DoesEntityExist(PostPeds[p.id]) then DeleteEntity(PostPeds[p.id]) end PostPeds[p.id] = nil end
        end
        Wait(1500)
    end
end)

-- ------------------------------------------------------------------ NUI
local function openUI(kind, data)
    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', kind = kind, data = data, lang = lang })
end
local function closeUI() uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end
RegisterNUICallback('close', function(_, cb) closeUI() cb('ok') end)
RegisterNUICallback('lang', function(d, cb) if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('tr_lang', lang) TriggerServerEvent('tr:lang', lang) end cb('ok') end)
local BLOCK = { ['tr:startRun'] = true, ['tr:finish'] = true, ['tr:carcass'] = true, ['tr:cancelRun'] = true }
RegisterNUICallback('cb', function(d, cb)
    if type(d.name) ~= 'string' or d.name:sub(1, 3) ~= 'tr:' or BLOCK[d.name] then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)
RegisterNUICallback('tp', function(d, cb) local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z) if x then SetEntityCoords(PlayerPedId(), x, y, z + 0.5, false, false, false, false) end cb('ok') end)
RegisterNetEvent('tr:open', function(kind, d) openUI(kind, d) end)
local function openBiz() local d = lib.callback.await('tr:biz', false) if d then openUI('biz', d) end end

-- ------------------------------------------------------------------ carcaça no ombro
local function carried()
    local ped = PlayerPedId()
    local e = Citizen.InvokeNative(0xD806CD2A4F2C2996, ped)   -- GET_FIRST_ENTITY_PED_IS_CARRYING
    if not e or e == 0 or not DoesEntityExist(e) or not IsEntityAPed(e) then return nil end
    if Citizen.InvokeNative(0xB980061DA992779D, e) then return nil end   -- IS_PED_HUMAN
    return e
end
local function handCarcass()
    if busy then return end
    local e = carried()
    if not e then return end
    busy = true
    local q = Citizen.InvokeNative(0x7BCC6087D130312A, e)   -- _GET_PED_QUALITY (0 ruim, 1 boa, 2 perfeita)
    if type(q) ~= 'number' or q < 0 then q = 1 end
    local ok = lib.callback.await('tr:carcass', false, GetEntityModel(e), q)
    if ok and DoesEntityExist(e) then
        if lib and lib.progressBar then lib.progressBar({ duration = 2500, label = w('handing'), canCancel = false, disable = { move = true, combat = true, car = true } }) else Wait(2500) end
        SetEntityAsMissionEntity(e, true, true)
        DeleteEntity(e)
    end
    busy = false
end

-- ------------------------------------------------------------------ viagem
local function gps(x, y, z)
    pcall(function()
        ClearGpsMultiRoute()
        StartGpsMultiRoute(joaat('COLOR_YELLOW'), true, true)
        AddPointToGpsMultiRoute(x, y, z)
        SetGpsMultiRouteRender(true)
    end)
end
local function gpsOff() pcall(function() ClearGpsMultiRoute() end) end
local function cleanRun(keepWagon)
    if not Run then return end
    if Run.blip and DoesBlipExist(Run.blip) then RemoveBlip(Run.blip) end
    if Run.vblip and DoesBlipExist(Run.vblip) then RemoveBlip(Run.vblip) end
    for _, b in ipairs(Run.bandits or {}) do if DoesEntityExist(b) then SetEntityAsNoLongerNeeded(b) end end
    if not keepWagon and Run.veh and DoesEntityExist(Run.veh) then SetEntityAsMissionEntity(Run.veh, true, true) DeleteVehicle(Run.veh) end
    if keepWagon and Run.veh and DoesEntityExist(Run.veh) then SetEntityAsNoLongerNeeded(Run.veh) end
    gpsOff()
    Run = nil
end
local function wagonHealth()
    if not Run or not Run.veh or not DoesEntityExist(Run.veh) then return 0 end
    local mx = GetEntityMaxHealth(Run.veh)
    if not mx or mx <= 0 then return 1.0 end
    return math.max(0.0, math.min(1.0, GetEntityHealth(Run.veh) / mx))
end
local function startRun(kind, wagon)
    if Run or busy then return end
    busy = true
    local r = lib.callback.await('tr:startRun', false, kind, wagon)
    if not r then busy = false return end
    local m = loadModel(r.model)
    local veh
    if m then
        local gz = r.wz
        local ok, z = GetGroundZFor_3dCoord(r.wx, r.wy, r.wz + 2.0, false)
        if ok then gz = z end
        veh = CreateVehicle(m, r.wx, r.wy, gz, r.wh or 0.0, true, false, false, false)
        SetModelAsNoLongerNeeded(m)
        SetEntityAsMissionEntity(veh, true, true)
        SetVehicleOnGroundProperly(veh)
    end
    Run = { veh = veh, x = r.x, y = r.y, z = r.z, label = r.label, ends = GetGameTimer() + (r.minutes or 25) * 60000, ambush = r.ambush, cfg = r.ambushCfg or {}, radius = r.radius or 14.0, bandits = {} }
    if veh then
        Run.vblip = Citizen.InvokeNative(0x23F74C2FDA6E7C61, 1664425300, veh)   -- BLIP_ADD_FOR_ENTITY
        if Run.vblip then SetBlipSprite(Run.vblip, joaat('blip_ambient_chore'), true) Citizen.InvokeNative(0x9CB1A1623062F402, Run.vblip, w('wagon')) end
    end
    Run.blip = BlipAddForCoords(1664425300, r.x, r.y, r.z)
    SetBlipSprite(Run.blip, joaat('blip_ambient_chore'), true)
    Citizen.InvokeNative(0x9CB1A1623062F402, Run.blip, w('blipD'):format(r.label))
    gps(r.x, r.y, r.z)
    Run.total = veh and #(GetEntityCoords(veh) - vector3(r.x, r.y, r.z)) or 1000.0
    busy = false
end
RegisterNUICallback('run', function(d, cb) cb('ok') closeUI() CreateThread(function() startRun(d.kind, d.wagon) end) end)
RegisterNetEvent('tr:runOver', function() cleanRun(false) end)

local function spawnBandits()
    local cfg = Run.cfg
    local base = GetEntityCoords(Run.veh)
    local fwd = GetEntityForwardVector(Run.veh)
    local n = math.random((cfg.count or { 2, 3 })[1] or 2, (cfg.count or { 2, 3 })[2] or 3)
    local player = PlayerPedId()
    for i = 1, n do
        local m = anyModel(nil, cfg.models)
        if not m then break end
        local side = (i % 2 == 0) and 1 or -1
        local x, y = base.x + fwd.x * 55.0 + fwd.y * side * (8.0 + i * 3), base.y + fwd.y * 55.0 - fwd.x * side * (8.0 + i * 3)
        local ok, gz = GetGroundZFor_3dCoord(x, y, base.z + 25.0, false)
        local ped = CreatePed(m, x, y, ok and gz or base.z, 0.0, true, false, false, false)
        Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
        local wpn = (cfg.weapons or {})[math.random(#(cfg.weapons or { 'WEAPON_REVOLVER_CATTLEMAN' }))] or 'WEAPON_REVOLVER_CATTLEMAN'
        Citizen.InvokeNative(0x5E3BDDBCB83F3D84, ped, joaat(wpn), 100, true, false, 0, false, 0.5, 1.0, 752097756, false, 0.0, false)   -- GIVE_WEAPON_TO_PED
        SetPedRelationshipGroupHash(ped, joaat('REL_CRIMINALS'))
        TaskCombatPed(ped, player, 0, 16)
        SetModelAsNoLongerNeeded(m)
        Run.bandits[#Run.bandits + 1] = ped
    end
    notify(w('ambush'), 'error')
end

CreateThread(function()
    local warned = 0
    while true do
        Wait(1000)
        if Run then
            if Run.veh and (not DoesEntityExist(Run.veh) or IsEntityDead(Run.veh) or wagonHealth() <= 0.02) then
                notify(w('lost'), 'error')
                TriggerServerEvent('tr:fail')
                cleanRun(true)
            elseif GetGameTimer() > Run.ends then
                cleanRun(false)
            elseif Run.veh then
                local vc = GetEntityCoords(Run.veh)
                local left = #(vc - vector3(Run.x, Run.y, Run.z))
                if Run.ambush and not Run.ambushed and left < Run.total * 0.55 and left > 150.0 then Run.ambushed = true spawnBandits() end
                local mins = math.floor((Run.ends - GetGameTimer()) / 60000)
                if mins <= 5 and warned ~= mins then warned = mins notify(w('left'):format(mins), 'info') end
            end
        end
    end
end)

-- ------------------------------------------------------------------ ALT
local ALT_ID = 'garden-cacador'
local hintSig, acts
local function hint(title, items, key)
    local s = title and ((key or title) .. '|' .. #(items or {})) or nil
    if s == hintSig then return end
    hintSig = s
    acts = {}
    local list = {}
    for i, it in ipairs(items or {}) do acts['a' .. i] = it[2] list[#list + 1] = { key = tostring(i), label = it[1], act = 'a' .. i } end
    TriggerEvent('garden-ui:prompts', ALT_ID, title and { title = title, alt = true, items = list } or nil)
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= ALT_ID or uiOpen or busy then return end
    local f = acts and acts[act]
    if f then hintSig = nil CreateThread(f) end
end)
local function finishRun()
    if not Run then return end
    local vc = Run.veh and DoesEntityExist(Run.veh) and GetEntityCoords(Run.veh)
    if Run.veh and (not vc or #(vc - vector3(Run.x, Run.y, Run.z)) > Run.radius + 10.0) then notify(w('far'), 'error') return end
    local ok = lib.callback.await('tr:finish', false, wagonHealth())
    if ok then cleanRun(false) end
end
CreateThread(function()
    while true do
        local wait = 600
        if uiOpen or busy then hint(nil)
        else
            local ped = PlayerPedId()
            local pc = GetEntityCoords(ped)
            local shown = false
            if Run and #(pc - vector3(Run.x, Run.y, Run.z)) < Run.radius + 8.0 then
                wait = 250
                hint(Run.label, { { w('drop'), finishRun } }, 'drop')
                shown = true
            end
            if not shown then
                for _, p in ipairs(Posts) do
                    if #(pc - vector3(p.x, p.y, p.z)) < 2.8 then
                        wait = 250
                        local items = {}
                        local car = carried()
                        if car then items[#items + 1] = { w('carcass'), handCarcass } end
                        items[#items + 1] = { w('biz'), openBiz }
                        if Run then items[#items + 1] = { w('cancel'), function() if lib.callback.await('tr:cancelRun', false) then cleanRun(false) end end } end
                        hint(p.label, items, ('p%d:%s:%s'):format(p.id, tostring(car ~= nil), tostring(Run ~= nil)))
                        shown = true break
                    end
                end
            end
            if not shown then hint(nil) end
        end
        Wait(wait)
    end
end)
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, e in pairs(PostPeds) do if DoesEntityExist(e) then DeleteEntity(e) end end
    clearBlips()
    cleanRun(false)
    hint(nil)
    if uiOpen then SetNuiFocus(false, false) end
end)
