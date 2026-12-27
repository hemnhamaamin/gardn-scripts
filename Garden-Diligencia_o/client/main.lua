-- ============================================================================
--  Garden Stagecoach · cliente (estações com agente, diligência com
--  passageiros, rota, assalto, chegada, NUI, ALT)
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('dil_lang') if k == 'pt' or k == 'en' then lang = k end end
local function notify(msg, kind) TriggerEvent('garden-ui:notify', { title = lang == 'en' and 'Garden Stagecoach' or 'Garden Diligência', description = msg, type = kind or 'info' }) end
RegisterNetEvent('dil:toast', function(msg, kind) notify(msg, kind) end)
local W = {
    pt = { agent = 'Falar com o agente', drop = 'Desembarcar os passageiros', cancel = 'Cancelar a viagem', blipS = 'Estação de diligência', blipD = 'Destino: %s', coach = 'Diligência',
        lost = 'A diligência foi destruída.', far = 'Traga a diligência até a estação.', rob = 'Assaltantes na estrada! Proteja os passageiros.', left = 'Faltam %d min.' },
    en = { agent = 'Talk to the agent', drop = 'Drop off the passengers', cancel = 'Cancel the run', blipS = 'Stagecoach station', blipD = 'Destination: %s', coach = 'Stagecoach',
        lost = 'The coach was destroyed.', far = 'Bring the coach to the station.', rob = 'Robbers on the road! Protect the passengers.', left = '%d min left.' },
}
local function w(k) return (W[lang] or W.pt)[k] or k end
RegisterNetEvent('dil:toggleLang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp('dil_lang', lang) TriggerServerEvent('dil:lang', lang)
    notify(lang == 'pt' and 'Idioma: Português' or 'Language: English')
end)

local Stations, Agents, Blips, uiOpen, busy = {}, {}, {}, false, false
local Run = nil
local function hello() TriggerServerEvent('dil:lang', lang) TriggerServerEvent('dil:hello') end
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

-- ------------------------------------------------------------------ estações
local function clearBlips() for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end Blips = {} end
RegisterNetEvent('dil:stations', function(list)
    for _, e in pairs(Agents) do if DoesEntityExist(e) then DeleteEntity(e) end end
    Stations, Agents = list or {}, {}
    clearBlips()
    for _, s in ipairs(Stations) do
        if s.blip then local b = BlipAddForCoords(1664425300, s.x + 0.0, s.y + 0.0, s.z + 0.0) SetBlipSprite(b, joaat('blip_ambient_chore'), true) Citizen.InvokeNative(0x9CB1A1623062F402, b, s.label or w('blipS')) Blips[s.id] = b end
    end
end)
CreateThread(function()
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        for _, s in ipairs(Stations) do
            local d = #(pc - vector3(s.x, s.y, s.z))
            if d < 60.0 and not Agents[s.id] then
                local m = anyModel(s.model, Config.AgentModels)
                if m then
                    local e = CreatePed(m, s.x, s.y, s.z, s.h or 0.0, false, false, false, false)
                    Citizen.InvokeNative(0x283978A15512B2FE, e, true)
                    SetEntityAsMissionEntity(e, true, true) SetBlockingOfNonTemporaryEvents(e, true) SetEntityInvincible(e, true) FreezeEntityPosition(e, true)
                    SetModelAsNoLongerNeeded(m)
                    Agents[s.id] = e
                end
            elseif d > 80.0 and Agents[s.id] then if DoesEntityExist(Agents[s.id]) then DeleteEntity(Agents[s.id]) end Agents[s.id] = nil end
        end
        Wait(1500)
    end
end)

-- ------------------------------------------------------------------ viagem
local function gps(x, y, z) pcall(function() ClearGpsMultiRoute() StartGpsMultiRoute(joaat('COLOR_YELLOW'), true, true) AddPointToGpsMultiRoute(x, y, z) SetGpsMultiRouteRender(true) end) end
local function gpsOff() pcall(function() ClearGpsMultiRoute() end) end
local function coachHealth()
    if not Run or not Run.veh or not DoesEntityExist(Run.veh) then return 0 end
    local mx = GetEntityMaxHealth(Run.veh)
    if not mx or mx <= 0 then return 1.0 end
    return math.max(0.0, math.min(1.0, GetEntityHealth(Run.veh) / mx))
end
local function cleanRun(dropPassengers)
    if not Run then return end
    if Run.blip and DoesBlipExist(Run.blip) then RemoveBlip(Run.blip) end
    if Run.vblip and DoesBlipExist(Run.vblip) then RemoveBlip(Run.vblip) end
    for _, p in ipairs(Run.peds or {}) do
        if DoesEntityExist(p) then
            if dropPassengers then TaskLeaveAnyVehicle(p, 0, 0) local pp = p SetTimeout(4000, function() if DoesEntityExist(pp) then TaskWanderStandard(pp, 10.0, 10) SetEntityAsNoLongerNeeded(pp) end end)
            else SetEntityAsMissionEntity(p, true, true) DeleteEntity(p) end
        end
    end
    for _, b in ipairs(Run.robbers or {}) do if DoesEntityExist(b) then SetEntityAsNoLongerNeeded(b) end end
    if Run.veh and DoesEntityExist(Run.veh) then local v = Run.veh SetTimeout(dropPassengers and 15000 or 0, function() if DoesEntityExist(v) then SetEntityAsMissionEntity(v, true, true) DeleteVehicle(v) end end) end
    gpsOff()
    Run = nil
end
RegisterNetEvent('dil:over', function() cleanRun(false) end)
local function startRun(stationId, destId, coachId)
    if busy or Run then return end
    busy = true
    local r = lib.callback.await('dil:start', false, stationId, destId, coachId)
    if not r then busy = false return end
    local m = loadModel(r.model)
    local veh
    if m then
        local ok, gz = GetGroundZFor_3dCoord(r.cx, r.cy, r.cz + 2.0, false)
        veh = CreateVehicle(m, r.cx, r.cy, ok and gz or r.cz, r.ch or 0.0, true, false, false, false)
        SetModelAsNoLongerNeeded(m)
        SetEntityAsMissionEntity(veh, true, true)
        SetVehicleOnGroundProperly(veh)
    end
    Run = { veh = veh, x = r.x, y = r.y, z = r.z, label = r.label, radius = r.radius or 14.0, ends = GetGameTimer() + r.minutes * 60000, robbery = r.robbery, cfg = r.robberyCfg or {}, peds = {}, robbers = {} }
    if veh then
        for i = 1, r.passengers do
            local pm = anyModel(nil, { Config.PassengerModels[math.random(#Config.PassengerModels)] }) or anyModel(nil, Config.PassengerModels)
            if pm then
                local p = CreatePed(pm, r.cx + 1.5, r.cy + 1.5, (r.cz or 0.0) + 0.5, 0.0, true, false, false, false)
                Citizen.InvokeNative(0x283978A15512B2FE, p, true)
                SetEntityAsMissionEntity(p, true, true) SetBlockingOfNonTemporaryEvents(p, true)
                TaskWarpPedIntoVehicle(p, veh, i)   -- banco 0 = cocheiro / seat 0 = driver
                SetModelAsNoLongerNeeded(pm)
                Run.peds[#Run.peds + 1] = p
            end
        end
        Run.vblip = Citizen.InvokeNative(0x23F74C2FDA6E7C61, 1664425300, veh)   -- BLIP_ADD_FOR_ENTITY
        if Run.vblip then SetBlipSprite(Run.vblip, joaat('blip_ambient_chore'), true) Citizen.InvokeNative(0x9CB1A1623062F402, Run.vblip, w('coach')) end
    end
    Run.blip = BlipAddForCoords(1664425300, r.x, r.y, r.z)
    SetBlipSprite(Run.blip, joaat('blip_ambient_chore'), true)
    Citizen.InvokeNative(0x9CB1A1623062F402, Run.blip, w('blipD'):format(r.label))
    gps(r.x, r.y, r.z)
    Run.total = veh and #(GetEntityCoords(veh) - vector3(r.x, r.y, r.z)) or 1000.0
    busy = false
end
local function robbers()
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
        local wl = cfg.weapons or { 'WEAPON_REVOLVER_CATTLEMAN' }
        Citizen.InvokeNative(0x5E3BDDBCB83F3D84, ped, joaat(wl[math.random(#wl)]), 100, true, false, 0, false, 0.5, 1.0, 752097756, false, 0.0, false)   -- GIVE_WEAPON_TO_PED
        SetPedRelationshipGroupHash(ped, joaat('REL_CRIMINALS'))
        TaskCombatPed(ped, player, 0, 16)
        SetModelAsNoLongerNeeded(m)
        Run.robbers[#Run.robbers + 1] = ped
    end
    notify(w('rob'), 'error')
end
CreateThread(function()
    local warned = 0
    while true do
        Wait(1000)
        if Run then
            if Run.veh and (not DoesEntityExist(Run.veh) or IsEntityDead(Run.veh) or coachHealth() <= 0.02) then
                notify(w('lost'), 'error')
                lib.callback.await('dil:fail', false)
                cleanRun(true)
            elseif GetGameTimer() > Run.ends + 30000 then
                cleanRun(false)
            elseif Run.veh then
                local left = #(GetEntityCoords(Run.veh) - vector3(Run.x, Run.y, Run.z))
                if Run.robbery and not Run.robbed and left < Run.total * 0.6 and left > 150.0 then Run.robbed = true robbers() end
                local mins = math.floor((Run.ends - GetGameTimer()) / 60000)
                if mins <= 3 and mins >= 0 and warned ~= mins then warned = mins notify(w('left'):format(mins)) end
            end
        end
    end
end)
local function finishRun()
    if not Run then return end
    local vc = Run.veh and DoesEntityExist(Run.veh) and GetEntityCoords(Run.veh)
    if not vc or #(vc - vector3(Run.x, Run.y, Run.z)) > Run.radius + 10.0 then notify(w('far'), 'error') return end
    busy = true
    local ok = lib.callback.await('dil:finish', false, coachHealth())
    busy = false
    if ok then cleanRun(true) end
end

-- ------------------------------------------------------------------ NUI
local function openUI(kind, data)
    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', kind = kind, data = data, lang = lang })
end
local function closeUI() uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end
RegisterNUICallback('close', function(_, cb) closeUI() cb('ok') end)
RegisterNUICallback('lang', function(d, cb) if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('dil_lang', lang) TriggerServerEvent('dil:lang', lang) end cb('ok') end)
local BLOCK = { ['dil:start'] = true, ['dil:finish'] = true, ['dil:fail'] = true }
RegisterNUICallback('cb', function(d, cb)
    if type(d.name) ~= 'string' or d.name:sub(1, 4) ~= 'dil:' or BLOCK[d.name] then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)
RegisterNUICallback('start', function(d, cb) cb('ok') closeUI() CreateThread(function() startRun(d.station, d.dest, d.coach) end) end)
RegisterNUICallback('tp', function(d, cb) local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z) if x then SetEntityCoords(PlayerPedId(), x, y, z + 0.5, false, false, false, false) end cb('ok') end)
RegisterNetEvent('dil:open', function(kind, d) openUI(kind, d) end)
local function openAgent(s) local d = lib.callback.await('dil:agent', false, s.id) if d then openUI('agent', d) end end

-- ------------------------------------------------------------------ ALT
local ALT_ID = 'garden-diligencia'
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
CreateThread(function()
    while true do
        local wait = 600
        if uiOpen or busy then hint(nil)
        else
            local pc = GetEntityCoords(PlayerPedId())
            local shown = false
            if Run and #(pc - vector3(Run.x, Run.y, Run.z)) < Run.radius + 8.0 then
                wait = 250
                hint(Run.label, { { w('drop'), finishRun } }, 'drop')
                shown = true
            end
            if not shown then
                for _, s in ipairs(Stations) do
                    if #(pc - vector3(s.x, s.y, s.z)) < 2.8 then
                        wait = 250
                        local items = { { w('agent'), function() openAgent(s) end } }
                        if Run then items[#items + 1] = { w('cancel'), function() if lib.callback.await('dil:fail', false) then cleanRun(true) end end } end
                        hint(s.label, items, ('s%d:%s'):format(s.id, tostring(Run ~= nil)))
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
    for _, e in pairs(Agents) do if DoesEntityExist(e) then DeleteEntity(e) end end
    clearBlips() cleanRun(false) hint(nil)
    if uiOpen then SetNuiFocus(false, false) end
end)
