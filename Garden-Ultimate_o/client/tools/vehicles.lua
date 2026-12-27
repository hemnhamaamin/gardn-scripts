-- ============================================================================
--  Garden Ultimate · Veículos: carroças, carruagens, barcos, carros...
--  Criar na frente / na mira, entrar, cor (tint), pintura (livery), extras,
--  lanternas e propsets do veículo.
-- ============================================================================
local N = GU.N

local VH = { list = {}, sel = nil }

local function row(v)
    return {
        model = v.model, x = GU.round(v.x, 3), y = GU.round(v.y, 3), z = GU.round(v.z, 3), h = GU.round(v.h, 2),
        tint = v.tint, livery = v.livery, extras = v.extras, lantern = v.lantern, propset = v.propset,
        frozen = v.frozen, locked = v.locked, exists = DoesEntityExist(v.ent),
    }
end

local function sync()
    local out = {}
    for i, v in ipairs(VH.list) do out[i] = row(v) end
    GU.nui("vehicles", { list = out, sel = VH.sel })
end

local function applyMods(v)
    local veh = v.ent
    if not DoesEntityExist(veh) then return end
    if v.tint ~= nil then N(0x8268B098F6FCA4E2, veh, math.tointeger(v.tint) or 0) end -- _SET_VEHICLE_TINT
    if v.livery ~= nil then N(0xF89D82A0582E46ED, veh, math.tointeger(v.livery) or -1) end -- _SET_VEHICLE_LIVERY
    for id, on in pairs(v.extras or {}) do
        N(0xBB6F89150BC9D16B, veh, math.tointeger(tonumber(id)) or 0, not on) -- SET_VEHICLE_EXTRA (true = desliga)
    end
    N(0xE31C0CB1C3186D40, veh) -- tira lanternas antigas
    if v.lantern and v.lantern ~= "" then N(0xC0F0417A90402742, veh, GetHashKey(v.lantern)) end -- _ADD_LIGHT_PROP_SET_TO_VEHICLE
    if v.propset and v.propset ~= "" then N(0x75F90E4051CC084C, veh, GetHashKey(v.propset)) end -- _ADD_ADDITIONAL_PROP_SET_FOR_VEHICLE
    FreezeEntityPosition(veh, v.frozen == true)
    SetVehicleDoorsLocked(veh, v.locked and 2 or 1)
end

local function spawn(v, enter)
    local model = GU.loadModel(v.model)
    if not model then return false end
    v.ent = CreateVehicle(model, v.x + 0.0, v.y + 0.0, v.z + 0.5, v.h + 0.0, false, false, false, false)
    SetModelAsNoLongerNeeded(model)
    if not v.ent or v.ent == 0 then return false end
    SetVehicleOnGroundProperly(v.ent, true)
    Wait(100)
    local c = GetEntityCoords(v.ent)
    v.x, v.y, v.z = c.x, c.y, c.z
    applyMods(v)
    if enter then
        if GU.freecam then GU.freecamStop(); ClearFocus() end
        SetPedIntoVehicle(PlayerPedId(), v.ent, -1)
    end
    return true
end

local function deleteVeh(v)
    if v and DoesEntityExist(v.ent) then
        SetEntityAsMissionEntity(v.ent, true, true)
        DeleteVehicle(v.ent)
    end
end

GU.cb("veh:spawn", function(d)
    local model = GU.hash(d.model)
    if model == 0 or not IsModelInCdimage(model) then return { ok = false, err = "invalid_model" } end
    local pos, h
    if d.where == "aim" then
        local aim = GU.raycast(Config.MaxRaycast, 1 + 16)
        if not aim.hit then return { ok = false, err = "no_aim" } end
        pos = aim.pos
        local _, rot = GU.camPos()
        h = (rot.z + 90.0) % 360.0 -- de lado para a câmera
    else
        local ped = PlayerPedId()
        pos = GetOffsetFromEntityInWorldCoords(ped, 0.0, 6.0, 0.0)
        h = (GetEntityHeading(ped) + 90.0) % 360.0
    end
    local v = { model = d.model, x = pos.x, y = pos.y, z = pos.z, h = h, extras = {}, frozen = false, locked = false }
    if not spawn(v, d.enter) then return { ok = false, err = "spawn_failed" } end
    VH.list[#VH.list + 1] = v
    VH.sel = #VH.list
    sync()
    return { ok = true }
end)

GU.cb("veh:set", function(d)
    local i = math.tointeger(tonumber(d.i))
    local v = i and VH.list[i]
    if not v then return { ok = false } end
    if d.tint ~= nil then v.tint = math.tointeger(tonumber(d.tint)) end
    if d.livery ~= nil then v.livery = math.tointeger(tonumber(d.livery)) end
    if d.extra ~= nil then v.extras[tostring(d.extra)] = d.on and true or false end
    if d.lantern ~= nil then v.lantern = d.lantern end
    if d.propset ~= nil then v.propset = d.propset end
    if d.frozen ~= nil then v.frozen = d.frozen end
    if d.locked ~= nil then v.locked = d.locked end
    if DoesEntityExist(v.ent) then
        local c = GetEntityCoords(v.ent)
        v.x, v.y, v.z, v.h = c.x, c.y, c.z, GetEntityHeading(v.ent)
    end
    applyMods(v)
    VH.sel = i
    sync()
    return { ok = true }
end)

GU.cb("veh:enter", function(d)
    local v = VH.list[math.tointeger(tonumber(d.i)) or 0]
    if not v or not DoesEntityExist(v.ent) then return { ok = false } end
    if GU.freecam then GU.freecamStop(); ClearFocus() end
    SetPedIntoVehicle(PlayerPedId(), v.ent, -1)
    return { ok = true }
end)

GU.cb("veh:del", function(d)
    local i = math.tointeger(tonumber(d.i))
    if i and VH.list[i] then deleteVeh(VH.list[i]); table.remove(VH.list, i); VH.sel = nil end
    sync()
    return { ok = true }
end)

GU.cb("veh:clear", function()
    for _, v in ipairs(VH.list) do deleteVeh(v) end
    VH.list = {}; VH.sel = nil
    sync()
    return { ok = true }
end)

GU.cb("veh:load", function(d)
    for _, v in ipairs(VH.list) do deleteVeh(v) end
    VH.list = {}
    for _, it in ipairs(d.items or {}) do
        local v = { model = it.model, x = tonumber(it.x) or 0.0, y = tonumber(it.y) or 0.0, z = tonumber(it.z) or 0.0, h = tonumber(it.h) or 0.0,
            tint = it.tint, livery = it.livery, extras = it.extras or {}, lantern = it.lantern, propset = it.propset, frozen = it.frozen, locked = it.locked }
        if spawn(v, false) then VH.list[#VH.list + 1] = v end
    end
    sync()
    return { ok = true }
end)

GU.cb("veh:sync", function() sync(); return { ok = true } end)
