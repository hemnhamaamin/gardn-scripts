-- ============================================================================
--  Garden Ultimate · Posição: coordenadas, pontos, waypoint 3D, entidades, portas
-- ============================================================================
local K = GU.K

-- --------------------------------------------------------------------------
-- HUD de coordenadas + waypoint 3D (sempre que ligado)
-- --------------------------------------------------------------------------
local hud = { on = false, wp3d = false, next = 0, wpZ = nil, wpKey = nil }

GU.cb("coords:hud", function(d)
    hud.on = d.on and true or false
    return { ok = true }
end)

GU.cb("coords:wp3d", function(d)
    hud.wp3d = d.on and true or false
    return { ok = true }
end)

GU.cb("coords:tpwp", function()
    if not IsWaypointActive() then return { ok = false, err = "no_waypoint" } end
    local wp = GU.N(0x29B30D07C3F7873B, Citizen.ResultAsVector()) --[[ _GET_WAYPOINT_COORDS ]]
    local z = GU.groundZ(wp.x, wp.y, 1000.0)
    GU.teleport(wp.x, wp.y, z, nil)
    return { ok = true }
end)

GU.register("coordsHud", {
    always = function()
        local now = GetGameTimer()
        if hud.on and now >= hud.next then
            hud.next = now + 150
            local ped = PlayerPedId()
            local c = GetEntityCoords(ped)
            local data = { pos = GU.v2t(c, GetEntityHeading(ped)), interior = GetInteriorAtCoords(c.x, c.y, c.z) }
            if GU.freecam then data.cam = GU.v2t(GU.freecam.pos); data.camRot = GU.v2t(GU.freecam.rot) end
            if GU.aim and GU.aim.hit then data.aim = GU.v2t(GU.aim.pos) end
            GU.nui("hud", data)
        end
        if hud.wp3d and IsWaypointActive() then
            local wp = GU.N(0x29B30D07C3F7873B, Citizen.ResultAsVector()) --[[ _GET_WAYPOINT_COORDS ]]
            local key = math.floor(wp.x) .. ":" .. math.floor(wp.y)
            if key ~= hud.wpKey then hud.wpKey = key; hud.wpZ = GU.groundZ(wp.x, wp.y, 1000.0) end
            local p = vector3(wp.x, wp.y, hud.wpZ or 0.0)
            local dist = #(GetEntityCoords(PlayerPedId()) - p)
            GU.marker(GU.MK_CYL, p, vector3(1.2, 1.2, 60.0), 43, 181, 216, 70)
            GU.text3d(p + vector3(0.0, 0.0, 3.0), ("%.0f m"):format(dist), 0.45)
        end
    end,
})

-- Waypoint 3D também fora da ferramenta (comando)
RegisterCommand("gu_waypoint", function()
    hud.wp3d = not hud.wp3d
    if hud.wp3d then
        CreateThread(function()
            while hud.wp3d do
                if not GU.open then GU.tools.coordsHud.always() end
                Wait(0)
            end
        end)
    end
end, false)

-- --------------------------------------------------------------------------
-- Captura de pontos (vários pontos com ENTER / clique)
-- --------------------------------------------------------------------------
local pts = { list = {}, mode = "aim" }

local function syncPoints()
    local out = {}
    for i, p in ipairs(pts.list) do out[i] = { x = GU.round(p.x, 3), y = GU.round(p.y, 3), z = GU.round(p.z, 3), h = GU.round(p.h, 2) } end
    GU.nui("points", { list = out })
end

local pointsTool = GU.register("points", {
    label = "Pontos",
    hints = {
        { k = "Clique", t = "Adicionar ponto" },
        { k = "Botão direito", t = "Desfazer" },
        { k = "E", t = "Ponto no personagem" },
        { k = "DELETE", t = "Limpar tudo" },
        { k = "ALT", t = "Voltar ao painel" },
    },
    input = function(aim)
        local ped = PlayerPedId()
        if GU.key(K.Primary) then
            local p, h
            if pts.mode == "ped" or not aim.hit then
                p = GetEntityCoords(ped); h = GetEntityHeading(ped)
            else
                p = aim.pos
                local _, rot = GU.camPos()
                h = (rot.z + 360.0) % 360.0
            end
            pts.list[#pts.list + 1] = { x = p.x, y = p.y, z = p.z, h = h }
            PlaySoundFrontend("SELECT", "RDRO_Character_Creator_Sounds", true, 0)
            syncPoints()
        elseif GU.key(K.Copy) then
            local p = GetEntityCoords(ped)
            pts.list[#pts.list + 1] = { x = p.x, y = p.y, z = p.z, h = GetEntityHeading(ped) }
            syncPoints()
        elseif GU.key(K.Secondary) or GU.key(K.Undo) then
            if #pts.list > 0 then table.remove(pts.list); syncPoints() end
        elseif GU.key(K.Delete) then
            pts.list = {}; syncPoints()
        elseif GU.key(K.Confirm) then
            GU.focus()
        end
    end,
    draw = function(aim)
        local prev
        for i, p in ipairs(pts.list) do
            local v = vector3(p.x, p.y, p.z)
            GU.marker(GU.MK_CYL, v - vector3(0.0, 0.0, 0.05), vector3(0.35, 0.35, 0.4), 43, 181, 216, 160)
            local r = math.rad(p.h)
            GU.line(v + vector3(0.0, 0.0, 0.1), v + vector3(-math.sin(r) * 0.8, math.cos(r) * 0.8, 0.1), 255, 255, 255, 255)
            GU.text3d(v + vector3(0.0, 0.0, 0.6), tostring(i), 0.35)
            if prev then GU.line(prev, v, 43, 181, 216, 200) end
            prev = v
        end
        if GU.input and aim.hit and pts.mode == "aim" then
            GU.marker(GU.MK_RING, aim.pos + vector3(0.0, 0.0, 0.03), vector3(0.4, 0.4, 0.4), 255, 255, 255, 200)
        end
    end,
})

GU.cb("points:start", function(d)
    pts.mode = d.mode == "ped" and "ped" or "aim"
    if d.list then pts.list = {} for _, p in ipairs(d.list) do pts.list[#pts.list + 1] = { x = p.x, y = p.y, z = p.z, h = p.h or 0.0 } end end
    GU.setTool(pointsTool, d.release ~= false)
    syncPoints()
    return { ok = true }
end)

GU.cb("points:set", function(d)
    pts.list = {}
    for _, p in ipairs(d.list or {}) do pts.list[#pts.list + 1] = { x = tonumber(p.x) or 0.0, y = tonumber(p.y) or 0.0, z = tonumber(p.z) or 0.0, h = tonumber(p.h) or 0.0 } end
    if d.mode then pts.mode = d.mode end
    return { ok = true }
end)

-- --------------------------------------------------------------------------
-- Inspetor de entidades
-- --------------------------------------------------------------------------
local insp = { target = 0, locked = false, nextSend = 0, lastSent = -1 }

local TYPE = { [0] = "nada", [1] = "ped", [2] = "veículo", [3] = "objeto" }

local function entityInfo(e)
    if not e or e == 0 or not DoesEntityExist(e) then return nil end
    local c = GetEntityCoords(e)
    local r = GetEntityRotation(e, 2)
    local model = GetEntityModel(e)
    local net = 0
    if NetworkGetEntityIsNetworked(e) then net = NetworkGetNetworkIdFromEntity(e) end
    return {
        handle = e,
        type = TYPE[GetEntityType(e)] or "?",
        model = GU.hex(model),
        modelDec = model,
        netId = net,
        coords = GU.v2t(c),
        rot = GU.v2t(r),
        heading = GU.round(GetEntityHeading(e), 3),
        interior = GetInteriorFromEntity(e),
        mission = IsEntityAMissionEntity(e),
        visible = IsEntityVisible(e),
        alpha = GetEntityAlpha(e),
        dist = GU.round(#(GetEntityCoords(PlayerPedId()) - c), 2),
        locked = insp.locked,
    }
end

local function drawEntityBox(e, r, g, b)
    local mn, mx = GetModelDimensions(GetEntityModel(e))
    local corners = {}
    for _, cx in ipairs({ mn.x, mx.x }) do
        for _, cy in ipairs({ mn.y, mx.y }) do
            for _, cz in ipairs({ mn.z, mx.z }) do
                corners[#corners + 1] = GetOffsetFromEntityInWorldCoords(e, cx, cy, cz)
            end
        end
    end
    -- índices: 1(-,-,-) 2(-,-,+) 3(-,+,-) 4(-,+,+) 5(+,-,-) 6(+,-,+) 7(+,+,-) 8(+,+,+)
    local edges = { { 1, 2 }, { 3, 4 }, { 5, 6 }, { 7, 8 }, { 1, 3 }, { 2, 4 }, { 5, 7 }, { 6, 8 }, { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 } }
    for _, ed in ipairs(edges) do GU.line(corners[ed[1]], corners[ed[2]], r, g, b, 255) end
end

local inspectTool = GU.register("inspect", {
    label = "Entidades",
    hints = {
        { k = "Mirar", t = "Ver a entidade" },
        { k = "Clique", t = "Travar / soltar" },
        { k = "E", t = "Copiar tudo" },
        { k = "DELETE", t = "Apagar entidade" },
        { k = "ALT", t = "Voltar ao painel" },
    },
    input = function(aim)
        if GU.key(K.Primary) then
            if insp.locked then insp.locked = false
            elseif insp.target ~= 0 then insp.locked = true end
            insp.lastSent = -1
        elseif GU.key(K.Copy) and insp.target ~= 0 then
            GU.nui("entityCopy", {})
        elseif GU.key(K.Delete) and insp.target ~= 0 then
            GU.deleteEntity(insp.target)
            insp.target = 0; insp.locked = false
            GU.nui("entity", { info = false })
        end
    end,
    draw = function(aim)
        if not insp.locked then
            local e = aim.entity or 0
            if e ~= 0 and GetEntityType(e) == 0 then e = 0 end
            insp.target = e
        elseif not DoesEntityExist(insp.target) then
            insp.target = 0; insp.locked = false
        end
        local e = insp.target
        if aim.hit then GU.line(aim.from + aim.dir * 0.5 - vector3(0.0, 0.0, 0.3), aim.pos, 255, 90, 106, 160) end
        if e ~= 0 then
            if insp.locked then drawEntityBox(e, 63, 191, 127) else drawEntityBox(e, 43, 181, 216) end
        end
        local now = GetGameTimer()
        if now >= insp.nextSend or e ~= insp.lastSent then
            insp.nextSend = now + 250
            insp.lastSent = e
            GU.nui("entity", { info = entityInfo(e) or false })
        end
    end,
    stop = function() insp.target = 0; insp.locked = false end,
})

GU.cb("inspect:start", function(d)
    insp.locked = false
    GU.setTool(inspectTool, d.release ~= false)
    return { ok = true }
end)

GU.cb("entity:act", function(d)
    local e = math.tointeger(tonumber(d.handle)) or 0
    if e == 0 or not DoesEntityExist(e) then return { ok = false, err = "no_entity" } end
    local a = d.act
    if a == "delete" then
        GU.deleteEntity(e); insp.target = 0; insp.locked = false
    elseif a == "freeze" then FreezeEntityPosition(e, true)
    elseif a == "unfreeze" then FreezeEntityPosition(e, false)
    elseif a == "hide" then SetEntityVisible(e, false)
    elseif a == "show" then SetEntityVisible(e, true); ResetEntityAlpha(e)
    elseif a == "alpha" then SetEntityAlpha(e, math.tointeger(tonumber(d.value) or 150) or 150, false)
    elseif a == "goto" then
        local c = GetEntityCoords(e)
        GU.teleport(c.x, c.y, c.z + 1.0, nil)
    elseif a == "ground" then PlaceEntityOnGroundProperly(e, true)
    elseif a == "set" then
        SetEntityCoordsNoOffset(e, tonumber(d.x) + 0.0, tonumber(d.y) + 0.0, tonumber(d.z) + 0.0, false, false, false)
        SetEntityRotation(e, tonumber(d.rx) + 0.0, tonumber(d.ry) + 0.0, tonumber(d.rz) + 0.0, 2, true)
    end
    return { ok = true, info = entityInfo(e) or false }
end)

-- --------------------------------------------------------------------------
-- Portas
-- --------------------------------------------------------------------------
local doorLabels = false

local function nearDoors(radius)
    local ped = PlayerPedId()
    local pc = GetEntityCoords(ped)
    local out = {}
    local ok, doors = pcall(DoorSystemGetActive)
    if not ok or type(doors) ~= "table" then return out end
    for _, d in ipairs(doors) do
        local hash, ent = d[1], d[2]
        if ent and ent ~= 0 and DoesEntityExist(ent) then
            local c = GetEntityCoords(ent)
            local dist = #(pc - c)
            if dist <= radius then
                out[#out + 1] = {
                    hash = hash, hex = GU.hex(hash), entity = ent, model = GU.hex(GetEntityModel(ent)), modelDec = GetEntityModel(ent),
                    coords = GU.v2t(c), heading = GU.round(GetEntityHeading(ent), 2),
                    state = DoorSystemGetDoorState(hash), dist = GU.round(dist, 2),
                }
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

GU.cb("doors:near", function(d)
    return { ok = true, list = nearDoors(tonumber(d.radius) or 15.0) }
end)

GU.cb("doors:set", function(d)
    local hash = math.tointeger(tonumber(d.hash)) or GU.hash(d.hash)
    if not IsDoorRegisteredWithSystem(hash) then
        GU.N(0xD99229FE93B46286, hash, true, true, false, 0, 0, false) -- _ADD_DOOR_TO_SYSTEM_NEW
    end
    DoorSystemSetDoorState(hash, math.tointeger(tonumber(d.state) or 0) or 0)
    return { ok = true, state = DoorSystemGetDoorState(hash) }
end)

GU.cb("doors:labels", function(d)
    doorLabels = d.on and true or false
    return { ok = true }
end)

local doorCache, doorNext = {}, 0
GU.register("doorLabels", {
    always = function()
        if not doorLabels then return end
        local now = GetGameTimer()
        if now >= doorNext then doorNext = now + 1000; doorCache = nearDoors(12.0) end
        for _, d in ipairs(doorCache) do
            local p = vector3(d.coords.x, d.coords.y, d.coords.z + 1.2)
            local lock = d.state == 1 or d.state == 3
            GU.text3d(p, d.hex .. (lock and "  [trancada]" or "  [aberta]"), 0.28, lock and 255 or 120, lock and 120 or 230, 120)
        end
    end,
})
