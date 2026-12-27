---------------------------------------------------------------------------
-- Garden Fauna · cliente · kit de amostra no chão (igual a bolsa)
---------------------------------------------------------------------------
GC.MyKit = nil   -- { obj, coords, blip }

local function kitModel()
    for _, m in ipairs(Config.Kit.Models) do
        local h = GetHashKey(m)
        if IsModelValid(h) then return h end
    end
end

-- o kit está perto o bastante pra coletar?
function GC.KitNear(c)
    local k = GC.MyKit
    return k and #(c - k.coords) <= Config.Kit.Radius
end

RegisterNetEvent('gfauna:placeKit', function()
    if GC.MyKit then GC.Toast('error', GT('kit_already')) return end
    local ped = PlayerPedId()
    local pos = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.8, 0.0)
    local z = GC.Ground(pos.x, pos.y, pos.z + 1.0) or (pos.z - 1.0)
    local h = kitModel()
    if not h then return end
    local ok = GC.LoadModel(h)
    if not ok then return end
    GC.Scenario('WORLD_HUMAN_CROUCH_INSPECT')
    Wait(1200)
    ClearPedTasks(ped)
    local obj = CreateObject(h, pos.x, pos.y, z, true, true, false, false, false)
    SetModelAsNoLongerNeeded(h)
    if not obj or obj == 0 then return end
    SetEntityHeading(obj, GetEntityHeading(ped))
    PlaceObjectOnGroundProperly(obj, true)
    FreezeEntityPosition(obj, true)
    local c = GetEntityCoords(obj)
    local netId = NetworkGetEntityIsNetworked(obj) and NetworkGetNetworkIdFromEntity(obj) or 0
    local placed = lib.callback.await('gfauna:kitPlace', false, { x = c.x, y = c.y, z = c.z }, netId)
    if not placed then DeleteEntity(obj) return end
    local blip = Config.Kit.ShowArea and GC.RadiusBlip(c, Config.Kit.Radius, nil, GT('kit_title')) or nil
    GC.MyKit = { obj = obj, coords = c, blip = blip }
    GC.Toast('good', GT('kit_placed'), Config.ItemDefs.kit_amostra.image)
end)

local function pickup()
    if not GC.MyKit then return end
    GC.Scenario('WORLD_HUMAN_CROUCH_INSPECT')
    Wait(1000)
    ClearPedTasks(PlayerPedId())
    if not lib.callback.await('gfauna:kitPickup', false) then return end
    local k = GC.MyKit
    GC.MyKit = nil
    if k.blip then RemoveBlip(k.blip) end
    if DoesEntityExist(k.obj) then SetEntityAsMissionEntity(k.obj, true, true) DeleteEntity(k.obj) end
    GC.Toast('good', GT('kit_picked'), Config.ItemDefs.kit_amostra.image)
end

-- balão pra guardar o kit
GC.AddProvider(function(pc)
    local k = GC.MyKit
    if not k then return end
    local d = #(pc - k.coords)
    if d > 2.0 then return end
    -- o animal sedado tem prioridade sobre o kit no balão
    return { id = 'kit', coords = k.coords, dist = d + 3.0, height = 0.6, title = GT('kit_title'), img = Config.ItemDefs.kit_amostra.image,
        keys = { { key = 'E', label = GT('interact_kit'), control = Config.Keys.Interact, fn = pickup } } }
end)

-- círculo da área no chão
CreateThread(function()
    while true do
        local k = GC.MyKit
        if k and Config.Kit.ShowArea and #(GetEntityCoords(PlayerPedId()) - k.coords) < Config.Kit.Radius + 30.0 then
            Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, k.coords.x, k.coords.y, k.coords.z - 0.9, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                Config.Kit.Radius * 2.0, Config.Kit.Radius * 2.0, 0.6, 43, 181, 216, 40, false, false, 2, false, nil, nil, false)
            Wait(0)
        else
            Wait(500)
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() or not GC.MyKit then return end
    if DoesEntityExist(GC.MyKit.obj) then DeleteEntity(GC.MyKit.obj) end
    if GC.MyKit.blip then RemoveBlip(GC.MyKit.blip) end
end)
