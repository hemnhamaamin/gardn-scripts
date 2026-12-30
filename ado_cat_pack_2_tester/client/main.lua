-- ado_cat_pack_2_tester - client test helper (/adocat)
-- Separate from the production pack; do not add to the normal start path.
--   /adocat list                 show valid keys + outfit mapping
--   /adocat show <key>           spawn one test cat, or re-dress the last one
--   /adocat lineup short|fluffy  arrange the six coats in reference order
--   /adocat pair <coat>          show short + fluffy of one coat side by side
--   /adocat props                place the three test props once
--   /adocat clear                remove only this tester's entities
-- Requires the 'adocat.test' ACE (checked on the server before anything spawns).

local CAT_MODEL = 0x573201B8 -- joaat('a_c_cat_01')
-- Documented 3-argument EquipMetaPedOutfitPreset(ped, index, p2=false) plus
-- the ready-to-render wait and variation refresh pair (PENDING LIVE on b1491
-- for cats; documented for horses/players).
local OUTFIT_PRESET_NATIVE = 0x77FF8D35EEC6BBC4
local READY_TO_RENDER_NATIVE = 0xA0BC8FAED8CFEB3C -- IsPedReadyToRender(ped)
local GET_NUM_PRESETS_NATIVE = 0x10C70A515BC03707 -- GetNumOutfitPresets(ped) (diagnostic)
local REFRESH_VARIATION_A = 0xAAB86462966168CE
local REFRESH_VARIATION_B = 0xCC8CA3E88256E58F -- UpdatePedVariation

-- ADO key -> planned outfit index in the ADO2 array (vanilla 0-2 preserved).
-- Indices become real only with the compiled stream/a_c_cat_01.ymt; the
-- 'show' command reports exactly what it requested and whether the native
-- call returned without error. Visual confirmation is PENDING LIVE.
local COATS = {
    { key = 'salt',     name = 'Salt and Pepper', short = 3,  fluffy = 4  },
    { key = 'bengal',   name = 'Bengal',          short = 5,  fluffy = 6  },
    { key = 'cinnamon', name = 'Cinnamon',        short = 7,  fluffy = 8  },
    { key = 'ghost',    name = 'Ghost Black',     short = 9,  fluffy = 10 },
    { key = 'calico',   name = 'Dilute Calico',   short = 11, fluffy = 12 },
    { key = 'tuxedo',   name = 'Tuxedo',          short = 13, fluffy = 14 },
}

local INDEX_BY_KEY = {}
for _, coat in ipairs(COATS) do
    INDEX_BY_KEY[coat.key .. '_short'] = coat.short
    INDEX_BY_KEY[coat.key .. '_fluffy'] = coat.fluffy
end

local testPeds = {}    -- ped handles owned by this tester
local testProps = {}   -- object handles owned by this tester
local lastPed = nil
local aceCache = nil   -- nil = unknown, true/false = server answer
local aceWaiters = {}

local function notify(text)
    TriggerEvent('chat:addMessage', { args = { '[adocat]', text } })
    print('[adocat] ' .. text)
end

local function checkAce()
    if aceCache ~= nil then return aceCache end
    local id = math.random(100000, 999999)
    aceWaiters[id] = true
    TriggerServerEvent('ado_cat_pack_2_tester:checkAce', id)
    local deadline = GetGameTimer() + 3000
    while aceCache == nil and GetGameTimer() < deadline do
        Citizen.Wait(50)
    end
    if aceCache == nil then aceCache = false end
    return aceCache
end

RegisterNetEvent('ado_cat_pack_2_tester:checkAceResult', function(_, allowed)
    aceCache = allowed and true or false
end)

local function requestModel(model, timeoutMs)
    RequestModel(model)
    local deadline = GetGameTimer() + (timeoutMs or 8000)
    while not HasModelLoaded(model) do
        if GetGameTimer() > deadline then return false end
        Citizen.Wait(50)
    end
    return true
end

local function groundZ(x, y, z)
    local ok, gz = pcall(function() return GetGroundZFor_3dCoord(x, y, z) end)
    if ok and gz then return gz end
    return z
end

local function spawnCat(x, y, z, heading)
    if not requestModel(CAT_MODEL) then
        notify('cat model a_c_cat_01 failed to load within timeout')
        return nil
    end
    local ped = CreatePed(28, CAT_MODEL, x, y, z, heading or 0.0, true, true) -- 28 = animal
    if not ped or ped == 0 then
        notify('CreatePed failed for a_c_cat_01')
        return nil
    end
    SetEntityAsMissionEntity(ped, true, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    testPeds[#testPeds + 1] = ped
    return ped
end

local function applyOutfit(ped, key)
    local index = INDEX_BY_KEY[key]
    if not index then
        notify(('unknown key "%s" - try /adocat list'):format(tostring(key)))
        return false
    end
    -- Diagnostic: with no compiled .ymt registered, the ped reports the
    -- vanilla 3 presets and indexes >= 3 silently no-op. Report it instead.
    local okCount, numPresets = pcall(function()
        return Citizen.InvokeNative(GET_NUM_PRESETS_NATIVE, ped)
    end)
    if okCount and type(numPresets) == 'number' and numPresets >= 1 and numPresets <= index then
        notify(('ped reports only %d outfit presets; index %d needs the compiled stream/a_c_cat_01.ymt registered'):format(numPresets, index))
        return false
    end
    local ok, result = pcall(function()
        return Citizen.InvokeNative(OUTFIT_PRESET_NATIVE, ped, index, false)
    end)
    if not ok then
        notify(('preset %s (index %d) failed: %s'):format(key, index, tostring(result)))
        return false
    end
    -- bounded ready-to-render wait, then variation refresh
    local deadline = GetGameTimer() + 5000
    while GetGameTimer() < deadline do
        local readyOk, ready = pcall(function()
            return Citizen.InvokeNative(READY_TO_RENDER_NATIVE, ped)
        end)
        if readyOk and ready then break end
        Citizen.Wait(50)
    end
    pcall(function()
        Citizen.InvokeNative(REFRESH_VARIATION_A, ped, true)
        Citizen.InvokeNative(REFRESH_VARIATION_B, ped, false, true, true, true, false)
    end)
    Citizen.Wait(400) -- let the preset settle before any screenshot
    notify(('requested %s = outfit index %d on ped %s (visual check pending live)'):format(key, index, tostring(ped)))
    TriggerServerEvent('ado_cat_pack_2_tester:log', ('applied %s index %d'):format(key, index))
    return true
end

local function playerFront(multiplier)
    local playerPed = PlayerPedId()
    local heading = GetEntityHeading(playerPed)
    local fx, fy = 0.0, 1.0
    -- forward vector from heading (RedM heading: 0 = north/+Y)
    local rad = math.rad(heading)
    fx, fy = -math.sin(rad), math.cos(rad)
    local px, py, pz = table.unpack(GetEntityCoords(playerPed, true))
    local dist = 2.2 * (multiplier or 1.0)
    local x, y = px + fx * dist, py + fy * dist
    return x, y, groundZ(x, y, pz), (heading + 180.0) % 360.0
end

local function clearAll()
    for _, ped in ipairs(testPeds) do
        if DoesEntityExist(ped) then DeletePed(ped) end
    end
    for _, obj in ipairs(testProps) do
        if DoesEntityExist(obj) then DeleteObject(obj) end
    end
    testPeds, testProps, lastPed = {}, {}, nil
    notify('tester entities removed')
end

local function cmdShow(key)
    if not key then notify('usage: /adocat show <key> (see /adocat list)') return end
    if not INDEX_BY_KEY[key] then notify(('unknown key "%s" - try /adocat list'):format(key)) return end
    if lastPed and DoesEntityExist(lastPed) then
        applyOutfit(lastPed, key)
        return
    end
    local x, y, z, heading = playerFront(1.0)
    local ped = spawnCat(x, y, z, heading)
    if ped then
        lastPed = ped
        applyOutfit(ped, key)
    end
end

local function cmdLineup(fur)
    if fur ~= 'short' and fur ~= 'fluffy' then notify('usage: /adocat lineup short|fluffy') return end
    local x, y, z, heading = playerFront(1.0)
    local rad = math.rad(heading)
    local rx, ry = math.cos(rad), math.sin(rad) -- right vector (approx.)
    for i, coat in ipairs(COATS) do
        local off = (i - 3.5) * 0.85
        local cx, cy = x + rx * off, y + ry * off
        local ped = spawnCat(cx, cy, groundZ(cx, cy, z), heading)
        if ped then applyOutfit(ped, coat.key .. '_' .. fur) end
    end
    notify(('lineup %s placed (left to right = reference order)'):format(fur))
end

local function cmdPair(coatKey)
    local coat = nil
    for _, c in ipairs(COATS) do if c.key == coatKey then coat = c end end
    if not coat then notify('usage: /adocat pair salt|bengal|cinnamon|ghost|calico|tuxedo') return end
    local x, y, z, heading = playerFront(1.0)
    local rad = math.rad(heading)
    local rx, ry = math.cos(rad), math.sin(rad)
    local function sideCat(off, fur)
        local cx, cy = x + rx * off, y + ry * off
        local ped = spawnCat(cx, cy, groundZ(cx, cy, z), heading)
        if ped then applyOutfit(ped, coat.key .. '_' .. fur) end
    end
    sideCat(-0.55, 'short')
    sideCat(0.55, 'fluffy')
end

local function cmdProps()
    local x, y, z, heading = playerFront(1.6)
    local rad = math.rad(heading)
    local rx, ry = math.cos(rad), math.sin(rad)
    local names = { 'ado_cat2_bowl', 'ado_cat2_post', 'ado_cat2_bed' }
    for i, name in ipairs(names) do
        local model = joaat(name)
        if requestModel(model, 5000) then
            local off = (i - 2) * 0.9
            local cx, cy = x + rx * off, y + ry * off
            local obj = CreateObject(model, cx, cy, groundZ(cx, cy, z), true, true, false)
            if obj and obj ~= 0 then
                SetEntityAsMissionEntity(obj, true, true)
                testProps[#testProps + 1] = obj
                notify(('prop %s placed (check scale/collision live)'):format(name))
            else
                notify(('prop %s: CreateObject failed - is the compiled .ydr/.ytyp installed?'):format(name))
            end
        else
            notify(('prop %s: model not loaded - compiled prop assets are pending (see README)'):format(name))
        end
    end
end

local function cmdList()
    notify('ADO2 presets (key = planned outfit index; vanilla 0-2 preserved):')
    for _, coat in ipairs(COATS) do
        notify(('  %s_short = %d | %s_fluffy = %d  (%s)'):format(
            coat.key, coat.short, coat.key, coat.fluffy, coat.name))
    end
    notify('Indices apply only with a verified compiled stream/a_c_cat_01.ymt. Live check pending.')
end

RegisterCommand('adocat', function(_, args)
    local sub = args[1] and string.lower(args[1]) or 'list'
    if sub == 'clear' then
        -- clearing own test entities is always safe, no ACE needed
        clearAll()
        return
    end
    if not checkAce() then
        notify("permission denied: tester requires the 'adocat.test' ACE (see server.cfg notes)")
        return
    end
    if sub == 'list' then cmdList()
    elseif sub == 'show' then cmdShow(args[2] and string.lower(args[2]) or nil)
    elseif sub == 'lineup' then cmdLineup(args[2] and string.lower(args[2]) or nil)
    elseif sub == 'pair' then cmdPair(args[2] and string.lower(args[2]) or nil)
    elseif sub == 'props' then cmdProps()
    else notify('usage: /adocat list|show <key>|lineup short|fluffy|pair <coat>|props|clear') end
end, false)

TriggerEvent('chat:addSuggestion', '/adocat', 'ADO Cat Pack 2 tester (requires adocat.test ACE)', {
    { name = 'list',   help = 'show keys and outfit mapping' },
    { name = 'show',   help = 'spawn/re-dress one test cat: show bengal_short' },
    { name = 'lineup', help = 'lineup short|fluffy' },
    { name = 'pair',   help = 'pair salt|bengal|cinnamon|ghost|calico|tuxedo' },
    { name = 'props',  help = 'place the three test props' },
    { name = 'clear',  help = 'remove tester entities' },
})

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        for _, ped in ipairs(testPeds) do if DoesEntityExist(ped) then DeletePed(ped) end end
        for _, obj in ipairs(testProps) do if DoesEntityExist(obj) then DeleteObject(obj) end end
    end
end)

print('[ado_cat_pack_2_tester] loaded. Use /adocat list (requires adocat.test ACE).')
