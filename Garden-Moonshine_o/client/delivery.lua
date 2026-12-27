-- ============================================================================
--  Garden Moonshine · entregas de carroça
-- ============================================================================
GMC = GMC or {}
GMC.delivery = nil

local function firstModel(list)
    for _, m in ipairs(list) do
        local h = joaat(m)
        if IsModelInCdimage(h) then return h end
    end
end
local function loadModel(h)
    RequestModel(h)
    local t = GetGameTimer() + 6000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(20) end
    return HasModelLoaded(h)
end

local function hud(show)
    local D = GMC.delivery
    if not show or not D then return SendNUIMessage({ action = 'delivery', show = false }) end
    local pos = GetEntityCoords(PlayerPedId())
    local b = D.buyer
    SendNUIMessage({ action = 'delivery', show = true, left = D.left, total = D.total,
        time = math.max(0, math.floor((D.ends - GetGameTimer()) / 1000)),
        dist = math.floor(#(pos - vector3(b.x, b.y, b.z))), value = D.value * (D.left / D.total),
        inWagon = D.wagon and IsPedInVehicle(PlayerPedId(), D.wagon, false) or false })
end

local function route(on, b)
    pcall(function()
        Citizen.InvokeNative(0x6563C0B1E1E6C1CE)  -- CLEAR_GPS_MULTI_ROUTE
        if on then
            Citizen.InvokeNative(0x3D3D15AF7BCAAF83, joaat('COLOR_YELLOW'), true, true)   -- START_GPS_MULTI_ROUTE
            Citizen.InvokeNative(0x64C59DD6834FA942, b.x, b.y, b.z, false)                -- ADD_POINT_TO_GPS_MULTI_ROUTE
            Citizen.InvokeNative(0x4426D65E029A4DC0, true)                                -- SET_GPS_MULTI_ROUTE_RENDER
        end
    end)
end

local function cleanup(keepWagon)
    local D = GMC.delivery
    if not D then return end
    route(false)
    if D.buyerBlip and DoesBlipExist(D.buyerBlip) then RemoveBlip(D.buyerBlip) end
    if D.wagonBlip and DoesBlipExist(D.wagonBlip) then RemoveBlip(D.wagonBlip) end
    for _, p in ipairs(D.peds or {}) do if DoesEntityExist(p) then SetEntityAsNoLongerNeeded(p) end end
    if D.wagon and DoesEntityExist(D.wagon) and not keepWagon then
        local w = D.wagon
        SetTimeout(8000, function() if DoesEntityExist(w) then DeleteVehicle(w) end end)
    end
    GMC.delivery = nil
    hud(false)
end

local function fail(reasonKey)
    if not GMC.delivery then return end
    TriggerServerEvent('gms:deliveryFail')
    if reasonKey then GMC.notify(GMC.T(reasonKey), 'error') end
    cleanup()
end

local function ambush(D)
    local A = Config.Delivery.Ambush
    local model = joaat(A.Model)
    if not loadModel(model) then return end
    local ped = PlayerPedId()
    local base = GetOffsetFromEntityInWorldCoords(D.wagon, 0.0, 45.0, 0.0)
    local n = math.random(A.Peds[1], A.Peds[2])
    D.peds = {}
    for i = 1, n do
        local x, y = base.x + math.random(-12, 12), base.y + math.random(-12, 12)
        local ok, gz = GetGroundZFor_3dCoord(x, y, base.z + 20.0, false)
        local p = CreatePed(model, x, y, ok and gz or base.z, 0.0, true, true, false, false)
        Citizen.InvokeNative(0x283978A15512B2FE, p, true)
        GiveWeaponToPed_2(p, joaat(A.Weapon), 60, true, true, 1, false, 0.5, 1.0, 752097756, false, 0.0, false)
        SetPedRelationshipGroupHash(p, joaat('HATES_PLAYER'))
        TaskCombatPed(p, ped, 0, 16)
        D.peds[#D.peds + 1] = p
    end
    SetModelAsNoLongerNeeded(model)
    GMC.notify(GMC.T('del_ambush'), 'error')
end

-- começa a entrega (dados do servidor)
function GMC.deliveryBegin(r)
    local model = firstModel(Config.Delivery.WagonModels)
    if not model or not loadModel(model) then return fail('del_fail') end
    local w = r.wagon
    local veh = CreateVehicle(model, w.x, w.y, w.z, w.h or 0.0, true, false, false, false)
    SetVehicleOnGroundProperly(veh)
    SetModelAsNoLongerNeeded(model)
    SetEntityAsMissionEntity(veh, true, true)
    local wb = Citizen.InvokeNative(0x23F74C2FDA6E7C61, -1749618580, veh) -- BLIP_ADD_FOR_ENTITY
    Citizen.InvokeNative(0x9CB1A1623062F402, wb, GMS.L({ pt = 'Carroça de moonshine', en = 'Moonshine wagon' }, GMC.lang()))
    local b = r.buyer
    local bb = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, b.x, b.y, b.z)
    SetBlipSprite(bb, joaat('blip_shop_store'), true)
    Citizen.InvokeNative(0x9CB1A1623062F402, bb, GMS.L({ pt = 'Comprador', en = 'Buyer' }, GMC.lang()))
    GMC.delivery = { wagon = veh, wagonBlip = wb, buyer = b, buyerBlip = bb, total = r.bottles, left = r.bottles,
        value = r.value, ends = GetGameTimer() + r.minutes * 60000, ambush = r.ambush, ambushed = false,
        startDist = #(vector3(w.x, w.y, w.z) - vector3(b.x, b.y, b.z)), lastHit = 0, routed = false }
end

-- chegou no comprador
function GMC.deliveryFinish()
    local D = GMC.delivery
    if not D then return end
    if not DoesEntityExist(D.wagon) or #(GetEntityCoords(D.wagon) - vector3(D.buyer.x, D.buyer.y, D.buyer.z)) > 25.0 then
        return GMC.notify(GMC.T('del_far'), 'error')
    end
    local ok = lib.callback.await('gms:deliveryFinish', false, D.left)
    if ok then cleanup() end
end

-- vigia da entrega
CreateThread(function()
    while true do
        local D = GMC.delivery
        if not D then Wait(1000) else
            Wait(0)
            local ped = PlayerPedId()
            local w = D.wagon
            if not DoesEntityExist(w) or IsEntityDead(w) then fail('del_fail')
            elseif GetGameTimer() > D.ends then fail('del_time')
            elseif IsEntityDead(ped) then fail('del_fail')
            else
                local inWagon = IsPedInVehicle(ped, w, false)
                if inWagon and not D.routed then route(true, D.buyer) D.routed = true end
                -- batidas quebram garrafas
                local S = Config.Delivery.Spill
                if HasEntityCollidedWithAnything(w) and GetEntitySpeed(w) > S.Speed and GetGameTimer() - D.lastHit > S.Cooldown then
                    D.lastHit = GetGameTimer()
                    D.left = math.max(0, D.left - math.random(S.Min, S.Max))
                    GMC.notify(GMC.T('del_spill', D.left), 'error')
                    if D.left <= 0 then fail('del_fail') end
                end
                -- emboscada no meio do caminho
                if D and D.ambush and not D.ambushed and inWagon then
                    local dist = #(GetEntityCoords(w) - vector3(D.buyer.x, D.buyer.y, D.buyer.z))
                    if dist < D.startDist * 0.6 then D.ambushed = true ambush(D) end
                end
                if D and GetGameTimer() % 500 < 20 then hud(true) end
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(r)
    if r == GetCurrentResourceName() and GMC.delivery then
        if GMC.delivery.wagon and DoesEntityExist(GMC.delivery.wagon) then DeleteVehicle(GMC.delivery.wagon) end
        route(false)
    end
end)
