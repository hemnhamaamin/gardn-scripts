-- ============================================================================
--  Garden Ultimate · Zonas (poly / caixa / círculo) + teste dos efeitos
-- ============================================================================
local K = GU.K

local Z = {
    shape = "poly",
    points = {},          -- poly: lista de vector3
    center = nil,         -- caixa / círculo
    width = 4.0, length = 4.0, heading = 0.0, radius = 5.0,
    height = 6.0,         -- altura acima do ponto mais alto
    below = 1.0,          -- margem abaixo do ponto mais baixo
    mode = 1,             -- o que a roda do mouse ajusta
}

local MODES = {
    box = { "heading", "width", "length" },
    circle = { "radius" },
    poly = { "height" },
}
local MODE_PT = { heading = "girar", width = "largura", length = "comprimento", radius = "raio", height = "altura" }

-- --------------------------------------------------------------------------
-- Geometria
-- --------------------------------------------------------------------------
local function bounds()
    if Z.shape == "poly" then
        if #Z.points == 0 then return nil end
        local mn, mx = math.huge, -math.huge
        for _, p in ipairs(Z.points) do mn = math.min(mn, p.z); mx = math.max(mx, p.z) end
        return mn - Z.below, mx + Z.height
    elseif Z.center then
        return Z.center.z - Z.below, Z.center.z + Z.height
    end
end

local function poly2d()
    if Z.shape == "poly" then
        local out = {}
        for i, p in ipairs(Z.points) do out[i] = vector2(p.x, p.y) end
        return out
    elseif Z.shape == "box" and Z.center then
        return GU.boxCorners(Z.center, vector3(Z.width, Z.length, 0.0), Z.heading)
    end
end

local function centroid()
    if Z.shape ~= "poly" then return Z.center end
    if #Z.points == 0 then return nil end
    local s = vector3(0.0, 0.0, 0.0)
    for _, p in ipairs(Z.points) do s = s + p end
    return s / #Z.points
end

local function reach()
    if Z.shape == "circle" then return Z.radius end
    if Z.shape == "box" then return math.sqrt(Z.width ^ 2 + Z.length ^ 2) / 2 end
    local c, r = centroid(), 0.0
    if not c then return 0.0 end
    for _, p in ipairs(Z.points) do r = math.max(r, #(vector2(p.x, p.y) - vector2(c.x, c.y))) end
    return r
end

function GU.zoneInside(p)
    local minZ, maxZ = bounds()
    if not minZ or p.z < minZ or p.z > maxZ then return false end
    if Z.shape == "circle" then
        return Z.center and #(vector2(p.x, p.y) - vector2(Z.center.x, Z.center.y)) <= Z.radius
    end
    local poly = poly2d()
    if not poly or #poly < 3 then return false end
    return GU.pointInPoly(p, poly)
end

local function toTable()
    local t = {
        shape = Z.shape, width = GU.round(Z.width, 3), length = GU.round(Z.length, 3), heading = GU.round(Z.heading, 2),
        radius = GU.round(Z.radius, 3), height = GU.round(Z.height, 3), below = GU.round(Z.below, 3),
        mode = (MODES[Z.shape] or {})[Z.mode],
        points = {},
    }
    for i, p in ipairs(Z.points) do t.points[i] = GU.v2t(p) end
    if Z.center then t.center = GU.v2t(Z.center) end
    local minZ, maxZ = bounds()
    t.minZ = minZ and GU.round(minZ, 3) or nil
    t.maxZ = maxZ and GU.round(maxZ, 3) or nil
    return t
end

local function sync() GU.nui("zone", { zone = toTable() }) end

local function fromTable(t)
    if not t then return end
    Z.shape = (t.shape == "box" or t.shape == "circle") and t.shape or "poly"
    Z.points = {}
    for _, p in ipairs(t.points or {}) do Z.points[#Z.points + 1] = GU.vec(p) end
    Z.center = t.center and GU.vec(t.center) or nil
    Z.width = tonumber(t.width) or Z.width
    Z.length = tonumber(t.length) or Z.length
    Z.heading = tonumber(t.heading) or Z.heading
    Z.radius = tonumber(t.radius) or Z.radius
    Z.height = tonumber(t.height) or Z.height
    Z.below = tonumber(t.below) or Z.below
    Z.mode = 1
end

-- --------------------------------------------------------------------------
-- Teste dos efeitos (roda os efeitos de verdade enquanto você está dentro)
-- --------------------------------------------------------------------------
local P = { on = false, effects = {}, inside = false, handles = {}, next = 0 }

local function vegFlags(e)
    return math.tointeger(tonumber(e.flags) or 511) or 511, math.tointeger(tonumber(e.modType) or 1) or 1
end

local function effectsEnter()
    local c = centroid()
    for _, e in ipairs(P.effects) do
        local t = e.type
        if t == "timecycle" and e.name ~= "" then
            SetTimecycleModifier(e.name)
            SetTimecycleModifierStrength((tonumber(e.strength) or 1.0) + 0.0)
        elseif t == "postfx" and e.name ~= "" then
            AnimpostfxPlay(e.name)
        elseif t == "sound_game" and e.name ~= "" then
            PlaySoundFrontend(e.name, e.set or "", true, 0)
        elseif t == "sound_url" and e.url ~= "" then
            GU.nui("audio", { play = true, url = e.url, volume = tonumber(e.volume) or 0.5, loop = e.loop and true or false })
        elseif t == "music" and e.name ~= "" then
            PrepareMusicEvent(e.name); TriggerMusicEvent(e.name)
        elseif t == "notify" and (e.enter or "") ~= "" then
            GU.notify(e.enter)
        elseif t == "weather" and e.name ~= "" then
            SetWeatherType(GetHashKey(e.name), true, true, true, 5.0, false)
        elseif t == "teleport" and e.x then
            GU.teleport(tonumber(e.x) + 0.0, tonumber(e.y) + 0.0, tonumber(e.z) + 0.0, tonumber(e.h))
        elseif t == "event" then
            GU.notify(("Evento de entrada: %s"):format(e.enter or "-"))
        end
    end
end

local function effectsExit()
    for _, e in ipairs(P.effects) do
        local t = e.type
        if t == "timecycle" then ClearTimecycleModifier()
        elseif t == "postfx" and e.name ~= "" then AnimpostfxStop(e.name)
        elseif t == "sound_url" then GU.nui("audio", { play = false })
        elseif t == "music" and e.name ~= "" then CancelMusicEvent(e.name)
        elseif t == "notify" and (e.exit or "") ~= "" then GU.notify(e.exit)
        elseif t == "weather" then ClearOverrideWeather()
        elseif t == "event" then GU.notify(("Evento de saída: %s"):format(e.exit or "-"))
        end
    end
end

-- efeitos que existem enquanto você está perto (não dependem de entrar)
local function effectsNear(on)
    local c = centroid()
    for i, e in ipairs(P.effects) do
        local h = P.handles[i]
        if e.type == "veg" then
            if on and not h and c then
                local flags, modType = vegFlags(e)
                if Z.shape == "box" then
                    local minZ, maxZ = bounds()
                    local vol = CreateVolumeBox(Z.center.x, Z.center.y, (minZ + maxZ) / 2, 0.0, 0.0, Z.heading + 0.0, Z.width + 0.0, Z.length + 0.0, maxZ - minZ + 0.0)
                    local veg = GU.N(0xBD3324281E8B9933, vol, modType, flags, 0) -- _ADD_VEG_MODIFIER_ZONE
                    P.handles[i] = { veg = veg, vol = vol }
                else
                    local veg = GU.N(0xFA50F79257745E74, c.x, c.y, c.z, reach() + 0.0, modType, flags, 0) -- ADD_VEG_MODIFIER_SPHERE
                    P.handles[i] = { veg = veg }
                end
            elseif not on and h then
                GU.N(0x9CF1836C03FB67A2, Citizen.PointerValueIntInitialized(h.veg), 0)
                if h.vol then DeleteVolume(h.vol) end
                P.handles[i] = nil
            end
        elseif e.type == "ptfx" then
            if on and not h and c and e.dict and e.dict ~= "" and GU.loadPtfx(e.dict) then
                UseParticleFxAsset(e.dict)
                local fx = StartParticleFxLoopedAtCoord(e.name, c.x, c.y, c.z + (tonumber(e.offset) or 0.0), 0.0, 0.0, 0.0, (tonumber(e.scale) or 1.0) + 0.0, false, false, false, false)
                P.handles[i] = { fx = fx }
            elseif not on and h then
                if h.fx and DoesParticleFxLoopedExist(h.fx) then RemoveParticleFx(h.fx, false) end
                P.handles[i] = nil
            end
        elseif e.type == "blip" then
            if on and not h and c then
                local b = BlipAddForRadius(GetHashKey(e.style or "BLIP_STYLE_AREA"), c.x, c.y, c.z, reach() + 0.0)
                if e.modifier and e.modifier ~= "" then BlipAddModifier(b, GetHashKey(e.modifier)) end
                P.handles[i] = { blip = b }
            elseif not on and h then
                if h.blip then RemoveBlip(h.blip) end
                P.handles[i] = nil
            end
        end
    end
end

local function previewStop()
    if P.inside then effectsExit() end
    effectsNear(false)
    P.inside = false
    P.on = false
end

GU.cb("zone:preview", function(d)
    previewStop()
    if d.on then
        P.effects = d.effects or {}
        P.on = true
        effectsNear(true)
    end
    return { ok = true }
end)

GU.register("zonePreview", {
    always = function()
        if not P.on then return end
        local ped = PlayerPedId()
        local now = GetGameTimer()
        if now >= P.next then
            P.next = now + 250
            local inside = GU.zoneInside(GetEntityCoords(ped))
            if inside ~= P.inside then
                P.inside = inside
                if inside then effectsEnter() else effectsExit() end
                GU.nui("zoneInside", { inside = inside })
            end
        end
        if P.inside then
            for _, e in ipairs(P.effects) do
                if e.type == "block" then
                    DisableControlAction(0, 0x07CE1E61, true) -- atirar
                    DisableControlAction(0, 0xF84FA74F, true) -- mirar
                    DisableControlAction(0, 0xB2F377E8, true) -- soco
                    if e.noHorse then DisableControlAction(0, 0xCEFD9220, true) end
                end
            end
        end
    end,
    onClose = previewStop,
})

-- --------------------------------------------------------------------------
-- Ferramenta de desenho
-- --------------------------------------------------------------------------
local function moveCenter(dx, dy)
    local _, rot = GU.camPos()
    local h = math.rad(rot.z)
    local fwd = vector3(-math.sin(h), math.cos(h), 0.0)
    local right = vector3(math.cos(h), math.sin(h), 0.0)
    Z.center = Z.center + right * dx + fwd * dy
end

local zoneTool = GU.register("zone", {
    label = "Zona",
    input = function(aim)
        local changed = false
        local modes = MODES[Z.shape]
        if GU.key(K.Primary) and aim.hit then
            if Z.shape == "poly" then Z.points[#Z.points + 1] = aim.pos
            else Z.center = aim.pos end
            changed = true
        elseif GU.key(K.Secondary) or GU.key(K.Undo) then
            if Z.shape == "poly" and #Z.points > 0 then table.remove(Z.points) else Z.center = nil end
            changed = true
        elseif GU.key(K.Delete) then
            Z.points = {}; Z.center = nil; changed = true
        elseif GU.key(K.Rotate) then
            Z.mode = (Z.mode % #modes) + 1; changed = true
        elseif GU.key(K.Confirm) then
            GU.focus()
        end

        local w = GU.wheel()
        if w ~= 0 then
            local m = modes[Z.mode]
            if m == "heading" then Z.heading = (Z.heading + w * GU.step(5.0)) % 360.0
            elseif m == "width" then Z.width = math.max(0.2, Z.width + w * GU.step(0.5))
            elseif m == "length" then Z.length = math.max(0.2, Z.length + w * GU.step(0.5))
            elseif m == "radius" then Z.radius = math.max(0.2, Z.radius + w * GU.step(0.5))
            elseif m == "height" then Z.height = math.max(0.2, Z.height + w * GU.step(0.5)) end
            changed = true
        end
        if GU.key(K.PageUp) then Z.height = Z.height + GU.step(0.5); changed = true end
        if GU.key(K.PageDown) then Z.height = math.max(0.2, Z.height - GU.step(0.5)); changed = true end

        if Z.center and Z.shape ~= "poly" then
            local s = GU.step(0.1)
            if GU.key(K.Up) then moveCenter(0.0, s); changed = true end
            if GU.key(K.Down) then moveCenter(0.0, -s); changed = true end
            if GU.key(K.Left) then moveCenter(-s, 0.0); changed = true end
            if GU.key(K.Right) then moveCenter(s, 0.0); changed = true end
        end
        if changed then sync() end
    end,
    draw = function(aim)
        local inside = GU.zoneInside(GetEntityCoords(PlayerPedId()))
        local r, g, b = 43, 181, 216
        if inside then r, g, b = 63, 191, 127 end
        local minZ, maxZ = bounds()
        if Z.shape == "circle" and Z.center then
            GU.circle(Z.center, Z.radius, minZ, r, g, b, 255, 40)
            GU.circle(Z.center, Z.radius, maxZ, r, g, b, 255, 40)
            for i = 0, 7 do
                local a = i / 8 * math.pi * 2
                local x, y = Z.center.x + math.cos(a) * Z.radius, Z.center.y + math.sin(a) * Z.radius
                GU.line(vector3(x, y, minZ), vector3(x, y, maxZ), r, g, b, 200)
            end
            GU.marker(GU.MK_CYL, vector3(Z.center.x, Z.center.y, minZ), vector3(Z.radius * 2, Z.radius * 2, maxZ - minZ), r, g, b, 35)
        else
            local poly = poly2d()
            if poly and minZ then
                if #poly >= 2 then GU.drawPrism(poly, minZ, maxZ, r, g, b, 255) end
                if Z.shape == "poly" then
                    for i, p in ipairs(Z.points) do
                        GU.marker(GU.MK_CYL, p - vector3(0.0, 0.0, 0.05), vector3(0.25, 0.25, 0.3), 255, 255, 255, 200)
                        GU.text3d(p + vector3(0.0, 0.0, 0.5), tostring(i), 0.3)
                    end
                end
            end
        end
        if GU.input then
            if aim.hit then GU.marker(GU.MK_RING, aim.pos + vector3(0.0, 0.0, 0.03), vector3(0.5, 0.5, 0.5), 255, 255, 255, 200) end
            local m = (MODES[Z.shape] or {})[Z.mode]
            GU.text2d(("Roda do mouse: %s   ·   R troca   ·   PAGE UP/DOWN altura"):format(MODE_PT[m] or m), 0.5, 0.88, 0.32)
        end
    end,
})
zoneTool.hints = {
    { k = "Clique", t = "Ponto / centro" },
    { k = "Roda", t = "Ajustar (R troca)" },
    { k = "Setas", t = "Mover o centro" },
    { k = "PAGE UP/DOWN", t = "Altura" },
    { k = "Botão direito", t = "Desfazer" },
    { k = "ALT", t = "Voltar ao painel" },
}

GU.cb("zone:start", function(d)
    if d.zone then fromTable(d.zone) end
    if d.shape and d.shape ~= Z.shape then
        Z.shape = d.shape; Z.mode = 1
        if Z.shape ~= "poly" and not Z.center and #Z.points > 0 then Z.center = centroid() end
    end
    GU.setTool(zoneTool, d.release ~= false)
    sync()
    return { ok = true }
end)

GU.cb("zone:set", function(d)
    fromTable(d.zone)
    sync()
    return { ok = true }
end)

GU.cb("zone:clear", function()
    Z.points = {}; Z.center = nil
    sync()
    return { ok = true }
end)
