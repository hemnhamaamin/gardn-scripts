-- ============================================================================
--  Garden Ultimate · Vegetação (círculo ou quadrado) com prévia e salvamento
-- ============================================================================
local K = GU.K

local V = {
    shape = "circle", center = nil,
    radius = 5.0, width = 6.0, length = 6.0, height = 4.0, heading = 0.0,
    flags = 511, modType = 1,
    apply = true,   -- aplica a vegetação de verdade enquanto edita
    handle = nil, dirty = false, nextApply = 0,
    mode = 1,
}
local MODES = { circle = { "radius" }, box = { "heading", "width", "length" } }
local MODE_PT = { radius = "raio", heading = "girar", width = "largura", length = "comprimento" }

local function data()
    return {
        shape = V.shape, center = V.center and GU.v2t(V.center) or nil,
        radius = GU.round(V.radius, 3), width = GU.round(V.width, 3), length = GU.round(V.length, 3),
        height = GU.round(V.height, 3), heading = GU.round(V.heading, 2),
        flags = V.flags, modType = V.modType, mode = MODES[V.shape][V.mode],
    }
end

local function sync() GU.nui("veg", { veg = data() }) end

local function clearApplied()
    if V.handle then World.vegRemove(V.handle); V.handle = nil end
end

local function reapply()
    clearApplied()
    if V.apply and V.center then V.handle = World.vegAdd(data()) end
end

local function changed()
    V.dirty = true
    V.nextApply = GetGameTimer() + 250
    sync()
end

local function moveCenter(dx, dy)
    local _, rot = GU.camPos()
    local h = math.rad(rot.z)
    V.center = V.center + vector3(math.cos(h), math.sin(h), 0.0) * dx + vector3(-math.sin(h), math.cos(h), 0.0) * dy
end

local vegTool = GU.register("veg", {
    label = "Vegetação",
    rayFlags = 1 + 16, -- só mundo e objetos (ignora a própria grama)
    hints = {
        { k = "Clique", t = "Posicionar" },
        { k = "Roda", t = "Tamanho (R troca)" },
        { k = "Setas", t = "Mover" },
        { k = "PAGE UP/DOWN", t = "Altura (quadrado)" },
        { k = "ALT", t = "Voltar ao painel" },
    },
    input = function(aim)
        local modes = MODES[V.shape]
        if GU.key(K.Primary) and aim.hit then V.center = aim.pos; changed()
        elseif GU.key(K.Secondary) or GU.key(K.Delete) then V.center = nil; clearApplied(); sync()
        elseif GU.key(K.Rotate) then V.mode = (V.mode % #modes) + 1; sync()
        elseif GU.key(K.Confirm) then GU.focus() end

        local w = GU.wheel()
        if w ~= 0 then
            local m = modes[V.mode]
            if m == "radius" then V.radius = math.max(0.5, V.radius + w * GU.step(0.5))
            elseif m == "heading" then V.heading = (V.heading + w * GU.step(5.0)) % 360.0
            elseif m == "width" then V.width = math.max(0.5, V.width + w * GU.step(0.5))
            elseif m == "length" then V.length = math.max(0.5, V.length + w * GU.step(0.5)) end
            changed()
        end
        if GU.key(K.PageUp) then V.height = V.height + GU.step(0.5); changed() end
        if GU.key(K.PageDown) then V.height = math.max(0.5, V.height - GU.step(0.5)); changed() end
        if V.center then
            local s = GU.step(0.1)
            if GU.key(K.Up) then moveCenter(0.0, s); changed() end
            if GU.key(K.Down) then moveCenter(0.0, -s); changed() end
            if GU.key(K.Left) then moveCenter(-s, 0.0); changed() end
            if GU.key(K.Right) then moveCenter(s, 0.0); changed() end
        end
    end,
    draw = function(aim)
        if V.dirty and GetGameTimer() >= V.nextApply then V.dirty = false; reapply() end
        local c = V.center
        if GU.input and aim.hit then
            GU.marker(GU.MK_RING, aim.pos + vector3(0.0, 0.0, 0.03), vector3(0.5, 0.5, 0.5), 255, 255, 255, 180)
        end
        if not c then return end
        if V.shape == "circle" then
            GU.marker(GU.MK_SPHERE, c, vector3(V.radius * 2, V.radius * 2, V.radius * 2), 63, 191, 127, 45)
            GU.circle(c, V.radius, c.z + 0.05, 63, 191, 127, 255, 48)
            GU.circle(c, V.radius * 0.5, c.z + 0.05, 63, 191, 127, 120, 32)
        else
            local pts = GU.boxCorners(c, vector3(V.width, V.length, 0.0), V.heading)
            local minZ = c.z - 1.0
            local maxZ = minZ + V.height
            GU.drawPrism(pts, minZ, maxZ, 63, 191, 127, 255)
            GU.marker(GU.MK_CUBE, vector3(c.x, c.y, minZ + V.height / 2), vector3(V.width, V.length, V.height), 63, 191, 127, 40, vector3(0.0, 0.0, V.heading))
        end
        GU.marker(GU.MK_CYL, c, vector3(0.15, 0.15, 1.2), 255, 255, 255, 200)
        if GU.input then
            GU.text2d(("Roda do mouse: %s   ·   R troca"):format(MODE_PT[MODES[V.shape][V.mode]] or ""), 0.5, 0.88, 0.32)
        end
    end,
    stop = function() clearApplied() end,
    onClose = function() clearApplied() end,
})

GU.cb("veg:start", function(d)
    if d.data then
        local t = d.data
        V.shape = t.shape == "box" and "box" or "circle"
        V.center = t.center and GU.vec(t.center) or nil
        V.radius = tonumber(t.radius) or V.radius
        V.width = tonumber(t.width) or V.width
        V.length = tonumber(t.length) or V.length
        V.height = tonumber(t.height) or V.height
        V.heading = tonumber(t.heading) or V.heading
        V.flags = math.tointeger(tonumber(t.flags)) or V.flags
        V.modType = math.tointeger(tonumber(t.modType)) or V.modType
        V.mode = 1
    end
    GU.setTool(vegTool, d.release ~= false)
    reapply()
    sync()
    return { ok = true }
end)

GU.cb("veg:set", function(d)
    local t = d.data or {}
    if t.shape and t.shape ~= V.shape then V.shape = t.shape == "box" and "box" or "circle"; V.mode = 1 end
    if t.center then V.center = GU.vec(t.center) end
    V.radius = tonumber(t.radius) or V.radius
    V.width = tonumber(t.width) or V.width
    V.length = tonumber(t.length) or V.length
    V.height = tonumber(t.height) or V.height
    V.heading = tonumber(t.heading) or V.heading
    V.flags = math.tointeger(tonumber(t.flags)) or V.flags
    V.modType = math.tointeger(tonumber(t.modType)) or V.modType
    if d.apply ~= nil then V.apply = d.apply and true or false end
    reapply()
    sync()
    return { ok = true }
end)

GU.cb("veg:here", function()
    local p = GetEntityCoords(PlayerPedId())
    V.center = vector3(p.x, p.y, p.z - 0.9)
    reapply(); sync()
    return { ok = true }
end)
