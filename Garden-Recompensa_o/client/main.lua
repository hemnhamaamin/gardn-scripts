-- ============================================================================
--  Garden Bounty · cliente (quadros, área de busca, procurado e bando,
--  amarrado ou prova, entrega, NUI, ALT)
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('rec_lang') if k == 'pt' or k == 'en' then lang = k end end
local function notify(msg, kind) TriggerEvent('garden-ui:notify', { title = lang == 'en' and 'Garden Bounty' or 'Garden Recompensa', description = msg, type = kind or 'info' }) end
RegisterNetEvent('rec:toast', function(msg, kind) notify(msg, kind) end)
local W = {
    pt = { board = 'Ver os cartazes', alive = 'Entregar o procurado vivo', dead = 'Entregar a prova', giveup = 'Desistir do contrato', proof = 'Recolher a prova', area = 'Esconderijo: %s', target = 'Procurado: %s',
        blipB = 'Quadro de recompensas', near = 'Você está perto do esconderijo. Cuidado com o bando!', tie = 'Amarre o procurado (laço ou corda) e leve vivo ao quadro.', collecting = 'Recolhendo a prova', left = 'Faltam %d min.' },
    en = { board = 'Check the posters', alive = 'Deliver the target alive', dead = 'Hand in the proof', giveup = 'Give up the contract', proof = 'Collect the proof', area = 'Hideout: %s', target = 'Wanted: %s',
        blipB = 'Bounty board', near = "You're near the hideout. Watch out for the gang!", tie = 'Hogtie the target (lasso or rope) and bring them alive to the board.', collecting = 'Collecting the proof', left = '%d min left.' },
}
local function w(k) return (W[lang] or W.pt)[k] or k end
RegisterNetEvent('rec:toggleLang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp('rec_lang', lang) TriggerServerEvent('rec:lang', lang)
    notify(lang == 'pt' and 'Idioma: Português' or 'Language: English')
end)

local Boards, BoardEnts, Blips, uiOpen, busy = {}, {}, {}, false, false
local C = nil   -- contrato ativo / active contract { ...server, endsAt, area, blip, target, gang = {}, spawned }
local function hello() TriggerServerEvent('rec:lang', lang) TriggerServerEvent('rec:hello') end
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
local function firstModel(list, start)
    local n = #list
    for i = 0, n - 1 do local h = loadModel(list[((start or 1) - 1 + i) % n + 1]) if h then return h end end
    return nil
end

-- ------------------------------------------------------------------ quadros
local function clearBlips() for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end Blips = {} end
RegisterNetEvent('rec:boards', function(list)
    for _, e in pairs(BoardEnts) do if DoesEntityExist(e) then DeleteObject(e) end end
    Boards, BoardEnts = list or {}, {}
    clearBlips()
    for _, b in ipairs(Boards) do
        if b.blip then local bl = BlipAddForCoords(1664425300, b.x + 0.0, b.y + 0.0, b.z + 0.0) SetBlipSprite(bl, joaat('blip_ambient_chore'), true) Citizen.InvokeNative(0x9CB1A1623062F402, bl, b.label or w('blipB')) Blips[b.id] = bl end
    end
end)
CreateThread(function()
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        for _, b in ipairs(Boards) do
            local d = #(pc - vector3(b.x, b.y, b.z))
            if d < 80.0 and not BoardEnts[b.id] then
                local m = firstModel(Config.BoardModels)
                if m then
                    local e = CreateObject(m, b.x, b.y, b.z, false, false, false, false, false)
                    SetEntityHeading(e, b.h or 0.0) FreezeEntityPosition(e, true) SetModelAsNoLongerNeeded(m)
                    BoardEnts[b.id] = e
                else BoardEnts[b.id] = -1 end
            elseif d > 100.0 and BoardEnts[b.id] then if BoardEnts[b.id] ~= -1 and DoesEntityExist(BoardEnts[b.id]) then DeleteObject(BoardEnts[b.id]) end BoardEnts[b.id] = nil end
        end
        Wait(1500)
    end
end)

-- ------------------------------------------------------------------ contrato
local function gps(x, y, z) pcall(function() ClearGpsMultiRoute() StartGpsMultiRoute(joaat('COLOR_RED'), true, true) AddPointToGpsMultiRoute(x, y, z) SetGpsMultiRouteRender(true) end) end
local function gpsOff() pcall(function() ClearGpsMultiRoute() end) end
local function cleanContract(keepPeds)
    if not C then return end
    if C.area and DoesBlipExist(C.area) then RemoveBlip(C.area) end
    if C.tblip and DoesBlipExist(C.tblip) then RemoveBlip(C.tblip) end
    for _, g in ipairs(C.gang or {}) do if DoesEntityExist(g) then SetEntityAsNoLongerNeeded(g) end end
    if C.target and DoesEntityExist(C.target) then if keepPeds then SetEntityAsNoLongerNeeded(C.target) else SetEntityAsMissionEntity(C.target, true, true) DeleteEntity(C.target) end end
    gpsOff()
    C = nil
end
RegisterNetEvent('rec:contract', function(a, now)
    if not a then cleanContract(true) return end
    if C and C.poster == a.poster then
        C.state = a.state
        return
    end
    cleanContract(true)
    C = a
    C.endsAt = GetGameTimer() + math.max(0, a.ends - now) * 1000
    C.gangN = tonumber(a.gang) or 0
    C.gang = {}
    C.area = Citizen.InvokeNative(0x45F13B7E0A15C880, -1282792512, a.cx + 0.0, a.cy + 0.0, a.z + 0.0, (Config.SearchRadius or 90) + 0.0)   -- BLIP_ADD_FOR_RADIUS
    gps(a.cx, a.cy, a.z)
end)
local function arm(ped, lv)
    local wpn = Config.GangWeapons[math.random(#Config.GangWeapons)]
    Citizen.InvokeNative(0x5E3BDDBCB83F3D84, ped, joaat(wpn), 120, true, false, 0, false, 0.5, 1.0, 752097756, false, 0.0, false)   -- GIVE_WEAPON_TO_PED
    SetEntityMaxHealth(ped, lv.health) SetEntityHealth(ped, lv.health)
end
local function spawnHunt()
    local lv = Config.Levels[C.level] or Config.Levels[1]
    local tm = firstModel(Config.TargetModels, math.random(#Config.TargetModels))
    if not tm then return end
    local function ground(x, y, z) local ok, gz = GetGroundZFor_3dCoord(x, y, z + 50.0, false) return (ok and gz ~= 0.0) and gz or z end
    local t = CreatePed(tm, C.x, C.y, ground(C.x, C.y, C.z), math.random(0, 359) + 0.0, true, true, false, false)
    Citizen.InvokeNative(0x283978A15512B2FE, t, true)
    SetEntityAsMissionEntity(t, true, true)
    arm(t, lv)
    C.target = t
    C.tblip = Citizen.InvokeNative(0x23F74C2FDA6E7C61, -1749618580, t)   -- BLIP_ADD_FOR_ENTITY
    if C.tblip then Citizen.InvokeNative(0x9CB1A1623062F402, C.tblip, C.name) end
    for i = 1, C.gangN or 0 do
        local gm = firstModel(Config.GangModels, math.random(#Config.GangModels))
        if gm then
            local ang = (i / math.max(1, C.gangN)) * math.pi * 2
            local x, y = C.x + math.cos(ang) * 6.0, C.y + math.sin(ang) * 6.0
            local g = CreatePed(gm, x, y, ground(x, y, C.z), 0.0, true, true, false, false)
            Citizen.InvokeNative(0x283978A15512B2FE, g, true)
            SetEntityAsMissionEntity(g, true, true)
            arm(g, lv)
            C.gang[#C.gang + 1] = g
        end
    end
    C.spawned = true
end
CreateThread(function()
    while true do
        local wait = 1000
        if C then
            local ped = PlayerPedId()
            local pc = GetEntityCoords(ped)
            local d = #(vector2(pc.x, pc.y) - vector2(C.x, C.y))
            if not C.spawned and d < (Config.SpawnDist or 140) then
                spawnHunt()
                notify(w('near'), 'warning')
                notify(w('tie'))
                gpsOff()
            end
            if C.spawned and not C.engaged and d < 70.0 then
                C.engaged = true
                for _, g in ipairs(C.gang) do if DoesEntityExist(g) then TaskCombatPed(g, ped, 0, 16) end end
                if C.target and DoesEntityExist(C.target) and not IsEntityDead(C.target) then
                    if math.random() < 0.5 then TaskSmartFleePed(C.target, ped, 400.0, -1, false, false) else TaskCombatPed(C.target, ped, 0, 16) end
                end
            end
        end
        Wait(wait)
    end
end)

local function hogtied(e) return e and DoesEntityExist(e) and Citizen.InvokeNative(0x3AA24CCC0D451379, e) end   -- IS_PED_HOGTIED
local function collectProof()
    if busy then return end
    busy = true
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, joaat('WORLD_HUMAN_CROUCH_INSPECT'), -1, true, false, false, false)
    if lib and lib.progressBar then lib.progressBar({ duration = 3500, label = w('collecting'), canCancel = false, disable = { move = true, combat = true, car = true } }) else Wait(3500) end
    ClearPedTasks(ped)
    if lib.callback.await('rec:proof', false) and C and C.tblip and DoesBlipExist(C.tblip) then RemoveBlip(C.tblip) C.tblip = nil end
    busy = false
end
local function deliver(b, kind)
    if busy then return end
    busy = true
    lib.callback.await('rec:deliver', false, b.id, kind)
    busy = false
end

-- ------------------------------------------------------------------ NUI
local function openUI(kind, data)
    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', kind = kind, data = data, lang = lang })
end
local function closeUI() uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end
RegisterNUICallback('close', function(_, cb) closeUI() cb('ok') end)
RegisterNUICallback('lang', function(d, cb) if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('rec_lang', lang) TriggerServerEvent('rec:lang', lang) end cb('ok') end)
local BLOCK = { ['rec:deliver'] = true, ['rec:proof'] = true }
RegisterNUICallback('cb', function(d, cb)
    if type(d.name) ~= 'string' or d.name:sub(1, 4) ~= 'rec:' or BLOCK[d.name] then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)
RegisterNUICallback('tp', function(d, cb) local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z) if x then SetEntityCoords(PlayerPedId(), x, y, z + 0.5, false, false, false, false) end cb('ok') end)
RegisterNetEvent('rec:open', function(kind, d) openUI(kind, d) end)
local function openBoard(b) local d = lib.callback.await('rec:board', false, b.id) if d then openUI('board', d) end end

-- ------------------------------------------------------------------ ALT
local ALT_ID = 'garden-recompensa'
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
            for _, b in ipairs(Boards) do
                if #(pc - vector3(b.x, b.y, b.z)) < 3.5 then
                    wait = 250
                    local items = { { w('board'), function() openBoard(b) end } }
                    if C and C.state == 'hunt' and C.target and DoesEntityExist(C.target) and not IsEntityDead(C.target) and hogtied(C.target)
                        and #(GetEntityCoords(C.target) - vector3(b.x, b.y, b.z)) < (Config.DeliverRadius or 8) then
                        items[#items + 1] = { w('alive'), function() local t = C.target deliver(b, 'alive') if t and DoesEntityExist(t) and not C then SetEntityAsMissionEntity(t, true, true) DeleteEntity(t) end end }
                    end
                    if C and C.state == 'proof' then items[#items + 1] = { w('dead'), function() deliver(b, 'dead') end } end
                    if C then items[#items + 1] = { w('giveup'), function() lib.callback.await('rec:giveup', false) end } end
                    hint(b.label, items, ('b%d:%s:%s'):format(b.id, C and C.state or '-', tostring(C and C.target and hogtied(C.target))))
                    shown = true break
                end
            end
            if not shown and C and C.state == 'hunt' and C.target and DoesEntityExist(C.target) and IsEntityDead(C.target) and #(pc - GetEntityCoords(C.target)) < 2.5 then
                wait = 250
                hint(w('target'):format(C.name), { { w('proof'), collectProof } }, 'proof')
                shown = true
            end
            if not shown then hint(nil) end
        end
        Wait(wait)
    end
end)
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, e in pairs(BoardEnts) do if e ~= -1 and DoesEntityExist(e) then DeleteObject(e) end end
    clearBlips() cleanContract(false) hint(nil)
    if uiOpen then SetNuiFocus(false, false) end
end)
