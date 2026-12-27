---------------------------------------------------------------------------
-- Garden Fauna · cliente · lendários, feromônio, resgate e lojas de pistas
---------------------------------------------------------------------------
local L = Config.Legendary
local ActiveLegend = nil      -- { ent, id, spawned, blip }
local PheromoneUntil = 0
local Rescue = nil            -- { ent, trap, species, untilT, blip }

local function inArea(pc, def) return #(pc.xy - def.area.xy) < def.radius end

local function spawnPoint(pc, minD, maxD)
    for _ = 1, 8 do
        local a = math.random() * math.pi * 2
        local d = minD + math.random() * (maxD - minD)
        local x, y = pc.x + math.cos(a) * d, pc.y + math.sin(a) * d
        local z = GC.Ground(x, y, pc.z)
        if z and not GC.Town(vec3(x, y, z)) then return vector3(x, y, z) end
    end
end

local function spawnAnimal(model, coords, outfit, mission)
    local ok, hash = GC.LoadModel(model)
    if not ok then return end
    local ped = CreatePed(hash, coords.x, coords.y, coords.z, math.random(0, 359) + 0.0, true, true, false, false)
    SetModelAsNoLongerNeeded(hash)
    if not DoesEntityExist(ped) then return end
    if outfit then
        pcall(Citizen.InvokeNative, 0x77FF8D35EEC6BBC4, ped, outfit, false)   -- EQUIP_META_PED_OUTFIT_PRESET
    else
        pcall(Citizen.InvokeNative, 0x283978A15512B2FE, ped, true)            -- SET_RANDOM_OUTFIT_VARIATION
    end
    if mission then SetEntityAsMissionEntity(ped, true, true) end
    return ped
end

---------------------------------------------------------------------------
-- LENDÁRIOS
---------------------------------------------------------------------------
local function clearLegend(msg)
    local a = ActiveLegend
    ActiveLegend = nil
    if not a then return end
    if a.blip then RemoveBlip(a.blip) end
    if DoesEntityExist(a.ent) then
        if Entity(a.ent).state.gnatSedated then
            SetEntityAsNoLongerNeeded(a.ent)
        else
            DeleteEntity(a.ent)
        end
    end
    if msg then GC.Toast('info', GT('legend_gone')) end
end

local function trySpawnLegend(def, pc)
    if not lib.callback.await('gfauna:legendRequest', false, def.id) then return end
    local pos = spawnPoint(pc, 70.0, 110.0)
    if not pos then return end
    local ped = spawnAnimal(def.model, pos, def.outfit, true)
    if not ped then return end
    GC.LocalLegend[ped] = def.id
    local t = GetGameTimer()
    while not NetworkGetEntityIsNetworked(ped) and GetGameTimer() - t < 2000 do Wait(50) end
    pcall(function() Entity(ped).state:set('gnatLegend', def.id, true) end)
    SetEntityMaxHealth(ped, math.floor(GetEntityMaxHealth(ped) * L.HealthMult))
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
    pcall(TaskWanderStandard, ped, 10.0, 10)
    ActiveLegend = { ent = ped, id = def.id, spawned = GetGameTimer() }
    if L.ShowAreaBlip and GC.Hints[def.id] then ActiveLegend.blip = GC.RadiusBlip(pos, 120.0, nil) end
    GC.Toast('info', GT('legend_near'), def.img)
end

CreateThread(function()
    while true do
        Wait(L.CheckInterval * 1000)
        if L.Enabled and GC.Ready and GC.Unlocked('legendary') and not ActiveLegend then
            local pc = GetEntityCoords(PlayerPedId())
            local hour, weather = GetClockHours(), GC.Weather()
            local phero = GetGameTimer() < PheromoneUntil
            for _, def in ipairs(GNAT_LEGENDARY) do
                if inArea(pc, def) and GNAT_CondOk(def.cond, hour, weather) then
                    local chance = L.BaseChance
                    if GC.Hints[def.id] then chance = chance * L.HintMultiplier end
                    if phero then chance = chance * L.PheromoneMultiplier end
                    if math.random() < chance then trySpawnLegend(def, pc) break end
                end
            end
        end
    end
end)

-- some se demorar, se ficar longe ou se morrer
CreateThread(function()
    while true do
        Wait(5000)
        local a = ActiveLegend
        if a then
            if not DoesEntityExist(a.ent) or IsEntityDead(a.ent) then
                ActiveLegend = nil
                if a.blip then RemoveBlip(a.blip) end
            else
                local far = #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(a.ent)) > 300.0
                local old = GetGameTimer() - a.spawned > L.Despawn * 1000
                if (far or old) and not Entity(a.ent).state.gnatSedated then clearLegend(true) end
            end
        end
    end
end)

---------------------------------------------------------------------------
-- FEROMÔNIO: atrai animais raros e aumenta a chance de lendário
---------------------------------------------------------------------------
RegisterNetEvent('gfauna:pheromone', function(duration)
    PheromoneUntil = GetGameTimer() + duration * 1000
    GC.Toast('good', GT('pheromone_on', math.floor(duration / 60)), Config.ItemDefs.feromonio_lendario.image)
    CreateThread(function()
        local spawned = {}
        while GetGameTimer() < PheromoneUntil do
            Wait(Config.Pheromone.SpawnEvery * 1000)
            if GetGameTimer() >= PheromoneUntil then break end
            local pc = GetEntityCoords(PlayerPedId())
            local region, town = GC.Region(pc)
            if region and not town then
                local list = {}
                for _, a in ipairs(GNAT_ANIMALS) do
                    if a.rarity >= 2 and a.cat ~= 'fish' and a.cat ~= 'domestic' then
                        for _, h in ipairs(a.habitats) do
                            for _, rh in ipairs(region.habitats) do if h == rh then list[#list + 1] = a goto added end end
                        end
                        ::added::
                    end
                end
                if #list > 0 then
                    local a = list[math.random(#list)]
                    local pos = spawnPoint(pc, Config.Pheromone.SpawnDistance[1], Config.Pheromone.SpawnDistance[2])
                    if pos then
                        local ped = spawnAnimal(a.models[1], pos, nil, false)
                        if ped then
                            pcall(TaskWanderStandard, ped, 10.0, 10)
                            spawned[#spawned + 1] = ped
                        end
                    end
                end
            end
        end
        GC.Toast('info', GT('pheromone_off'))
        for _, ped in ipairs(spawned) do if DoesEntityExist(ped) then SetEntityAsNoLongerNeeded(ped) end end
    end)
end)

---------------------------------------------------------------------------
-- RESGATE: animal preso numa armadilha
---------------------------------------------------------------------------
local function clearRescue(msg)
    local r = Rescue
    Rescue = nil
    if not r then return end
    if r.blip then RemoveBlip(r.blip) end
    if r.trap and DoesEntityExist(r.trap) then DeleteEntity(r.trap) end
    if DoesEntityExist(r.ent) then
        FreezeEntityPosition(r.ent, false)
        SetBlockingOfNonTemporaryEvents(r.ent, false)
        if msg then DeleteEntity(r.ent) else
            pcall(TaskSmartFleePed, r.ent, PlayerPedId(), 150.0, -1, 0, 3.0, 0)
            SetEntityAsNoLongerNeeded(r.ent)
        end
    end
    if msg then GC.Toast('info', GT('rescue_gone')) end
end

local function startRescue()
    local pc = GetEntityCoords(PlayerPedId())
    local region, town = GC.Region(pc)
    if not region or town or IsPedInAnyVehicle(PlayerPedId(), false) then return end
    local options = {}
    for _, id in ipairs(Config.Rescue.Pool) do
        local a = GNAT_ANIMAL_BY_ID[id]
        if a then
            for _, h in ipairs(a.habitats) do
                for _, rh in ipairs(region.habitats) do if h == rh then options[#options + 1] = a goto ok end end
            end
            ::ok::
        end
    end
    if #options == 0 then return end
    local a = options[math.random(#options)]
    local pos = spawnPoint(pc, 25.0, 45.0)
    if not pos then return end
    local ped = spawnAnimal(a.models[1], pos, nil, true)
    if not ped then return end
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    local trap
    local okT, th = GC.LoadModel(Config.Rescue.TrapModel)
    if okT then
        trap = CreateObject(th, pos.x, pos.y, pos.z, true, true, false)
        PlaceObjectOnGroundProperly(trap)
        SetModelAsNoLongerNeeded(th)
    end
    local blip = GC.RadiusBlip(pos, 25.0, nil)
    Rescue = { ent = ped, trap = trap, species = a.id, untilT = GetGameTimer() + Config.Rescue.Timeout * 1000, blip = blip }
    GC.Toast('info', GT('rescue_start'), a.img)
end

CreateThread(function()
    while true do
        Wait(Config.Rescue.Interval * 60000)
        if Config.Rescue.Enabled and GC.Ready and GC.Unlocked('rescue') and not Rescue and math.random() < Config.Rescue.Chance then
            startRescue()
        end
        if Rescue and (GetGameTimer() > Rescue.untilT or not DoesEntityExist(Rescue.ent)) then clearRescue(true) end
    end
end)

local function freeAnimal()
    local r = Rescue
    if not r then return end
    local ped = PlayerPedId()
    TaskTurnPedToFaceEntity(ped, r.ent, 600)
    Wait(600)
    GC.Scenario('WORLD_HUMAN_CROUCH_INSPECT')
    local ok = GC.Progress(Config.Rescue.HoldTime, GT('progress_rescue'))
    ClearPedTasks(ped)
    if not ok or not Rescue then return end
    if lib.callback.await('gfauna:rescue', false, r.species) then
        GC.Toast('good', GT('rescue_done'), GNAT_ANIMAL_BY_ID[r.species].img)
    end
    clearRescue(false)
end

GC.AddProvider(function(pc)
    local r = Rescue
    if not r or not DoesEntityExist(r.ent) then return end
    local c = GetEntityCoords(r.ent)
    local d = #(pc - c)
    if d > 2.5 then return end
    return { id = 'rsc', coords = c, dist = d, height = 0.5, title = GName(GNAT_ANIMAL_BY_ID[r.species]),
        keys = { { key = 'E', label = GT('interact_rescue'), control = Config.Keys.Interact, fn = freeAnimal } } }
end)

---------------------------------------------------------------------------
-- LOJAS DE PÁGINAS RASGADAS (opcional)
---------------------------------------------------------------------------
GC.AddProvider(function(pc)
    if not Config.Hints.Enabled then return end
    for i, v in ipairs(Config.Hints.Vendors or {}) do
        local d = #(pc - v.coords)
        if d < 1.8 then
            return { id = 'hv' .. i, coords = v.coords, dist = d, height = 0.3,
                title = ('%s · $%s'):format(v.label or '', Config.Hints.Price),
                keys = { { key = 'E', label = GT('interact_hint'), control = Config.Keys.Interact, fn = function()
                    lib.callback.await('gfauna:buyHint', false, 'cash')
                end } } }
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    clearLegend(false)
    clearRescue(false)
end)
