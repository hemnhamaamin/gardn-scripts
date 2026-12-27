-- ============================================================================
--  Garden Ultimate · Efeitos: partículas (ver + pintar), timecycle, post FX,
--  explosões, sons e música
-- ============================================================================
local K = GU.K
local N = GU.N

-- ============================================================================
-- PARTÍCULAS: visualizador
-- ============================================================================
local FX = { handle = nil, loopEnt = false, repeatOn = false, opts = {} }

local function fxStop()
    FX.repeatOn = false
    if FX.handle and DoesParticleFxLoopedExist(FX.handle) then RemoveParticleFx(FX.handle, false) end
    if FX.holder then GU.ptfxKill(FX.holder); FX.holder = nil end
    FX.handle = nil
end

local function fxColor(handle, o)
    if not handle then return end
    if o.useColor then SetParticleFxLoopedColour(handle, (o.r or 255) / 255.0, (o.g or 255) / 255.0, (o.b or 255) / 255.0, false) end
    if o.alpha then SetParticleFxLoopedAlpha(handle, (tonumber(o.alpha) or 1.0) + 0.0) end
end

local function fxTarget(o)
    if o.target == "aim" then
        local aim = GU.raycast(Config.MaxRaycast, 1 + 16)
        if aim.hit then return nil, aim.pos end
    end
    return PlayerPedId(), nil
end

local function fxPlay(o)
    fxStop()
    if not o.dict or o.dict == "" or not o.name or o.name == "" then return { ok = false, err = "no_fx" } end
    if not GU.loadPtfx(o.dict) then return { ok = false, err = "dict_not_loaded" } end
    FX.opts = o
    local ent, pos = fxTarget(o)
    local ox, oy, oz = tonumber(o.ox) or 0.0, tonumber(o.oy) or 0.0, tonumber(o.oz) or 0.0
    local rx, ry, rz = tonumber(o.rx) or 0.0, tonumber(o.ry) or 0.0, tonumber(o.rz) or 0.0
    local scale = (tonumber(o.scale) or 1.0) + 0.0
    UseParticleFxAsset(o.dict)
    if o.looped then
        if pos then
            FX.holder = GU.ptfxSpawn({ dict = o.dict, name = o.name, x = pos.x + ox, y = pos.y + oy, z = pos.z + oz, rx = rx, ry = ry, rz = rz, scale = scale })
            FX.handle = FX.holder and FX.holder.fx or nil
        elseif o.bone and o.bone ~= "" then
            local bone = GetEntityBoneIndexByName(ent, o.bone)
            FX.handle = StartParticleFxLoopedOnEntityBone(o.name, ent, ox, oy, oz, rx, ry, rz, bone, scale, false, false, false)
        else
            FX.handle = StartParticleFxLoopedOnEntity(o.name, ent, ox, oy, oz, rx, ry, rz, scale, false, false, false)
        end
        fxColor(FX.handle, o)
        return { ok = FX.handle ~= nil and FX.handle ~= 0 }
    end
    -- efeito de uma vez só (pode repetir)
    local function once()
        UseParticleFxAsset(o.dict)
        if o.useColor then SetParticleFxNonLoopedColour((o.r or 255) / 255.0, (o.g or 255) / 255.0, (o.b or 255) / 255.0) end
        if o.alpha then SetParticleFxNonLoopedAlpha((tonumber(o.alpha) or 1.0) + 0.0) end
        local e, p = fxTarget(o)
        if p then StartParticleFxNonLoopedAtCoord(o.name, p.x + ox, p.y + oy, p.z + oz, rx, ry, rz, scale, false, false, false)
        else StartParticleFxNonLoopedOnEntity(o.name, e, ox, oy, oz, rx, ry, rz, scale, false, false, false) end
    end
    once()
    if o.repeatMs and tonumber(o.repeatMs) and tonumber(o.repeatMs) > 0 then
        FX.repeatOn = true
        local ms = math.max(100, math.tointeger(tonumber(o.repeatMs)) or 1000)
        CreateThread(function()
            while FX.repeatOn do Wait(ms); if FX.repeatOn then once() end end
        end)
    end
    return { ok = true }
end

GU.cb("ptfx:play", function(d) return fxPlay(d) end)
GU.cb("ptfx:stop", function() fxStop(); return { ok = true } end)
GU.cb("ptfx:update", function(d)
    if FX.handle and DoesParticleFxLoopedExist(FX.handle) then
        if d.scale then SetParticleFxLoopedScale(FX.handle, (tonumber(d.scale) or 1.0) + 0.0) end
        fxColor(FX.handle, d)
    end
    return { ok = true }
end)

-- ============================================================================
-- PARTÍCULAS: pintar no mundo
-- ============================================================================
local PT = { items = {}, handles = {}, sel = nil, edit = false, place = true, dirty = {}, nextRespawn = 0, gizmoNext = 0, gizmoSent = false,
    brush = { dict = nil, name = nil, scale = 1.0, spacing = 1.0, r = 255, g = 255, b = 255, a = 1.0, useColor = false, offset = 0.0, rx = 0.0, ry = 0.0, rz = 0.0 } }

local function paintSync()
    local out = {}
    for i, it in ipairs(PT.items) do out[i] = it end
    if PT.sel and not PT.items[PT.sel] then PT.sel = nil end
    GU.nui("paint", { items = out, count = #PT.items, max = Config.MaxPaintedPtfx, sel = PT.sel, edit = PT.edit, place = PT.place })
end

local function paintSpawn(it)
    return GU.ptfxSpawn(it)
end

local function paintClear()
    PT.sel = nil
    PT.dirty = {}
    for _, h in pairs(PT.handles) do if h then GU.ptfxKill(h) end end
    PT.handles = {}
    PT.items = {}
end

local function paintAdd(pos)
    local b = PT.brush
    if not b.dict or not b.name then GU.notify("Escolha uma partícula em loop primeiro", true); return end
    if #PT.items >= (Config.MaxPaintedPtfx or 400) then return end
    for i = #PT.items, math.max(1, #PT.items - 60), -1 do
        local it = PT.items[i]
        if #(vector3(it.x, it.y, it.z) - pos) < b.spacing then return end
    end
    local it = { dict = b.dict, name = b.name, x = GU.round(pos.x, 3), y = GU.round(pos.y, 3), z = GU.round(pos.z + (b.offset or 0.0), 3), scale = b.scale }
    if (b.rx or 0) ~= 0 then it.rx = b.rx end
    if (b.ry or 0) ~= 0 then it.ry = b.ry end
    if (b.rz or 0) ~= 0 then it.rz = b.rz end
    if b.useColor then it.r = GU.round(b.r / 255, 3); it.g = GU.round(b.g / 255, 3); it.b = GU.round(b.b / 255, 3) end
    if b.a and b.a < 1.0 then it.a = b.a end
    PT.items[#PT.items + 1] = it
    PT.handles[#PT.items] = paintSpawn(it) or false
    paintSync()
end

local function paintErase(pos, radius)
    local changed = false
    for i = #PT.items, 1, -1 do
        local it = PT.items[i]
        if #(vector3(it.x, it.y, it.z) - pos) <= radius then
            if PT.handles[i] then GU.ptfxKill(PT.handles[i]) end
            table.remove(PT.items, i)
            table.remove(PT.handles, i)
            changed = true
        end
    end
    if changed then paintSync() end
end

local paintTool = GU.register("paint", {
    label = "Pintar partículas",
    hints = {
        { k = "Segurar clique", t = "Pintar" },
        { k = "Botão direito", t = "Apagar (pincel)" },
        { k = "Roda", t = "Tamanho (SHIFT = espaço)" },
        { k = "BACKSPACE", t = "Desfazer" },
        { k = "ALT", t = "Voltar ao painel" },
    },
    input = function(aim)
        local b = PT.brush
        if GU.held(K.Primary) and aim.hit then paintAdd(aim.pos) end
        if GU.held(K.Secondary) and aim.hit then paintErase(aim.pos, math.max(0.5, b.spacing)) end
        if GU.key(K.Undo) and #PT.items > 0 then
            if PT.handles[#PT.items] then GU.ptfxKill(PT.handles[#PT.items]) end
            PT.handles[#PT.items] = nil
            table.remove(PT.items)
            paintSync()
        end
        if GU.key(K.Confirm) then GU.focus() end
        local w = GU.wheel()
        if w ~= 0 then
            if GU.held(K.Shift) then b.spacing = math.max(0.1, GU.round(b.spacing + w * 0.1, 2))
            else b.scale = math.max(0.05, GU.round(b.scale + w * (GU.held(K.Ctrl) and 0.02 or 0.1), 2)) end
            GU.nui("brush", { scale = b.scale, spacing = b.spacing })
        end
    end,
    draw = function(aim)
        if GU.input and aim.hit then
            local b = PT.brush
            GU.circle(aim.pos, math.max(0.2, b.spacing), aim.pos.z + 0.05, 255, 255, 255, 220, 24)
            GU.text2d(("%s  ·  tamanho %.2f  ·  espaço %.2f  ·  %d/%d"):format(b.name or "escolha uma partícula", b.scale, b.spacing, #PT.items, Config.MaxPaintedPtfx or 400), 0.5, 0.88, 0.3)
        end
    end,
})

GU.cb("paint:start", function(d)
    local b = PT.brush
    for _, k in ipairs({ "dict", "name" }) do if d[k] then b[k] = d[k] end end
    for _, k in ipairs({ "scale", "spacing", "r", "g", "b", "a", "offset", "rx", "ry", "rz" }) do if d[k] ~= nil then b[k] = tonumber(d[k]) or b[k] end end
    if d.useColor ~= nil then b.useColor = d.useColor and true or false end
    if b.dict then GU.loadPtfx(b.dict) end
    GU.setTool(paintTool, d.release ~= false)
    paintSync()
    return { ok = true }
end)

GU.cb("paint:brush", function(d)
    local b = PT.brush
    for _, k in ipairs({ "dict", "name" }) do if d[k] then b[k] = d[k] end end
    for _, k in ipairs({ "scale", "spacing", "r", "g", "b", "a", "offset", "rx", "ry", "rz" }) do if d[k] ~= nil then b[k] = tonumber(d[k]) or b[k] end end
    if d.useColor ~= nil then b.useColor = d.useColor and true or false end
    return { ok = true }
end)

GU.cb("paint:load", function(d)
    paintClear()
    for _, it in ipairs(d.items or {}) do
        PT.items[#PT.items + 1] = it
        PT.handles[#PT.items] = paintSpawn(it) or false
    end
    paintSync()
    return { ok = true }
end)

GU.cb("paint:clear", function() paintClear(); paintSync(); return { ok = true } end)

-- ============================================================================
-- PARTÍCULAS: colocar uma a uma, mover e girar (cachoeiras, fumaça, fogo...)
-- ============================================================================
local function killHandle(i)
    if PT.handles[i] then GU.ptfxKill(PT.handles[i]) end
    PT.handles[i] = false
end

local function respawn(i)
    local it = PT.items[i]
    if not it then return end
    killHandle(i)
    PT.handles[i] = paintSpawn(it) or false
end

local function wrapDeg(v) return GU.round(((v + 180.0) % 360.0) - 180.0, 2) end

local function itemPos(it) return vector3(it.x + 0.0, it.y + 0.0, it.z + 0.0) end

GU.navPivot = function()
    if PT.edit and PT.sel and PT.items[PT.sel] then return itemPos(PT.items[PT.sel]) end
    return nil
end

-- eixo "para cima" da partícula depois de girar (só para mostrar a direção)
local function rotUp(it)
    local rx, ry, rz = math.rad(it.rx or 0.0), math.rad(it.ry or 0.0), math.rad(it.rz or 0.0)
    -- Rz * Rx * Ry aplicado em (0, 0, 1)
    local x, y, z = math.sin(ry), 0.0, math.cos(ry)
    y, z = y * math.cos(rx) - z * math.sin(rx), y * math.sin(rx) + z * math.cos(rx)
    x, y = x * math.cos(rz) - y * math.sin(rz), x * math.sin(rz) + y * math.cos(rz)
    return vector3(x, y, z)
end

local function pickItem(from, dir)
    local best, bestScore = nil, nil
    for i, it in ipairs(PT.items) do
        local p = itemPos(it)
        local t = (p.x - from.x) * dir.x + (p.y - from.y) * dir.y + (p.z - from.z) * dir.z
        if t > 0.2 and t < 300.0 then
            local perp = #(p - (from + dir * t))
            local lim = math.max(0.35, t * 0.025) * math.max(1.0, (it.scale or 1.0) ^ 0.5)
            if perp <= lim then
                local score = perp / lim + t * 0.001
                if not bestScore or score < bestScore then best, bestScore = i, score end
            end
        end
    end
    return best
end

local function newItemAt(pos, from)
    local b = PT.brush
    local src = PT.sel and PT.items[PT.sel] or nil
    local dict, name = b.dict, b.name
    if not dict or not name then
        if not src then return nil, "no_fx" end
        dict, name = src.dict, src.name
    end
    if #PT.items >= (Config.MaxPaintedPtfx or 400) then return nil, "max" end
    local it = { dict = dict, name = name, x = GU.round(pos.x, 3), y = GU.round(pos.y, 3), z = GU.round(pos.z + (b.offset or 0.0), 3), scale = b.scale or 1.0 }
    -- a nova copia o giro e o tamanho da que está selecionada (fica fácil fazer várias iguais)
    if src then
        it.scale = src.scale; it.rx = src.rx; it.ry = src.ry; it.rz = src.rz
        it.r, it.g, it.b, it.a = src.r, src.g, src.b, src.a
    else
        if (b.rx or 0) ~= 0 then it.rx = b.rx end
        if (b.ry or 0) ~= 0 then it.ry = b.ry end
        if (b.rz or 0) ~= 0 then it.rz = b.rz end
        if b.useColor then it.r = GU.round(b.r / 255, 3); it.g = GU.round(b.g / 255, 3); it.b = GU.round(b.b / 255, 3) end
        if b.a and b.a < 1.0 then it.a = b.a end
    end
    PT.items[#PT.items + 1] = it
    PT.handles[#PT.items] = paintSpawn(it) or false
    return #PT.items
end

GU.cb("pe:edit", function(d)
    PT.edit = d.on and true or false
    if d.place ~= nil then PT.place = d.place and true or false end
    if PT.edit then
        if not GU.freecam then GU.freecamStart() end
        if PT.brush.dict then GU.loadPtfx(PT.brush.dict) end
    else
        GU.nui("gizmo", { on = false, target = "pe" })
        PT.gizmoSent = false
    end
    paintSync()
    return { ok = true, edit = PT.edit }
end)

GU.cb("pe:click", function(d)
    if not PT.edit then return { ok = false, err = "off" } end
    local from, dir = GU.screenRay(tonumber(d.x) or 0.5, tonumber(d.y) or 0.5, d.aspect)
    local hitI = pickItem(from, dir)
    if hitI and not d.forcePlace then
        PT.sel = hitI
        paintSync()
        return { ok = true, sel = PT.sel }
    end
    if PT.place or d.forcePlace then
        local to = from + dir * (Config.MaxRaycast or 150.0)
        local h = StartShapeTestRay(from.x, from.y, from.z, to.x, to.y, to.z, -1, PlayerPedId(), 0)
        local _, hit, endC = GetShapeTestResult(h)
        if hit == 1 or hit == true then
            local i, err = newItemAt(endC, from)
            if not i then
                GU.notify(err == "max" and "Limite de partículas atingido" or "Escolha uma partícula em loop na lista primeiro", true)
                return { ok = false, err = err }
            end
            PT.sel = i
            paintSync()
            return { ok = true, sel = i, placed = true }
        end
        return { ok = false, err = "no_hit" }
    end
    PT.sel = nil
    paintSync()
    return { ok = true }
end)

GU.cb("pe:select", function(d)
    local i = math.tointeger(tonumber(d.i))
    PT.sel = (i and PT.items[i]) and i or nil
    paintSync()
    return { ok = true, sel = PT.sel }
end)

GU.cb("pe:nudge", function(d)
    local it = PT.sel and PT.items[PT.sel]
    if not it then return { ok = false } end
    local k, v = d.key, tonumber(d.delta) or 0.0
    if k == "x" or k == "y" or k == "z" then
        it[k] = GU.round((tonumber(it[k]) or 0.0) + v, 3)
    elseif k == "rx" or k == "ry" or k == "rz" then
        it[k] = wrapDeg((tonumber(it[k]) or 0.0) + v)
    else
        return { ok = false }
    end
    PT.dirty[PT.sel] = true
    return { ok = true, item = it, i = PT.sel }
end)

GU.cb("pe:set", function(d)
    local i = math.tointeger(tonumber(d.i)) or PT.sel
    local it = i and PT.items[i]
    if not it then return { ok = false } end
    for _, k in ipairs({ "x", "y", "z" }) do if d[k] ~= nil and tonumber(d[k]) then it[k] = GU.round(tonumber(d[k]), 3) end end
    for _, k in ipairs({ "rx", "ry", "rz" }) do if d[k] ~= nil and tonumber(d[k]) then it[k] = wrapDeg(tonumber(d[k])) end end
    if d.scale ~= nil and tonumber(d.scale) then it.scale = math.max(0.01, GU.round(tonumber(d.scale), 3)) end
    if d.a ~= nil and tonumber(d.a) then it.a = math.max(0.0, math.min(1.0, tonumber(d.a))) end
    if d.ground then
        local gz = GU.groundZ(it.x, it.y, it.z + 1.0)
        it.z = GU.round(gz, 3)
    end
    respawn(i)
    paintSync()
    return { ok = true, item = it }
end)

GU.cb("pe:delete", function(d)
    local i = math.tointeger(tonumber(d.i)) or PT.sel
    if not i or not PT.items[i] then return { ok = false } end
    killHandle(i)
    table.remove(PT.items, i)
    table.remove(PT.handles, i)
    PT.dirty = {}
    if PT.sel then
        if PT.sel == i then PT.sel = (#PT.items > 0) and math.min(i, #PT.items) or nil
        elseif PT.sel > i then PT.sel = PT.sel - 1 end
    end
    paintSync()
    return { ok = true }
end)

GU.cb("pe:dup", function(d)
    local i = math.tointeger(tonumber(d.i)) or PT.sel
    local src = i and PT.items[i]
    if not src then return { ok = false } end
    if #PT.items >= (Config.MaxPaintedPtfx or 400) then return { ok = false, err = "max" } end
    local it = {}
    for k, v in pairs(src) do it[k] = v end
    local right = GU.camBasis(select(2, GU.camPos()))
    local step = math.max(0.5, (src.scale or 1.0) * 0.8)
    it.x = GU.round(src.x + right.x * step, 3); it.y = GU.round(src.y + right.y * step, 3)
    PT.items[#PT.items + 1] = it
    PT.handles[#PT.items] = paintSpawn(it) or false
    PT.sel = #PT.items
    paintSync()
    return { ok = true, sel = PT.sel }
end)

GU.cb("pe:frame", function(d)
    local i = math.tointeger(tonumber(d.i)) or PT.sel
    local it = i and PT.items[i]
    if not it then return { ok = false } end
    PT.sel = i
    if not GU.freecam then GU.freecamStart() end
    local fc = GU.freecam
    local _, fwd = GU.camBasis(fc.rot)
    GU.setCam(itemPos(it) - fwd * math.max(4.0, (it.scale or 1.0) * 5.0), fc.rot)
    paintSync()
    return { ok = true }
end)

local function scr(p)
    local on, x, y = GetScreenCoordFromWorldCoord(p.x, p.y, p.z)
    if not on then return nil end
    return { GU.round(x, 5), GU.round(y, 5) }
end

local AX = { x = vector3(1.0, 0.0, 0.0), y = vector3(0.0, 1.0, 0.0), z = vector3(0.0, 0.0, 1.0) }

GU.register("particleEditor", {
    always = function()
        -- refaz as partículas que mudaram no arraste (no máximo ~16 vezes por segundo)
        local now = GetGameTimer()
        if next(PT.dirty) and now >= PT.nextRespawn then
            PT.nextRespawn = now + 60
            for i in pairs(PT.dirty) do respawn(i) end
            PT.dirty = {}
            if now >= (PT.syncNext or 0) then PT.syncNext = now + 150; paintSync() end
        elseif PT.syncPending then PT.syncPending = false; paintSync() end
        if not PT.edit then return end
        local camPos = GU.camPos()
        for i, it in ipairs(PT.items) do
            local p = itemPos(it)
            local dist = #(p - camPos)
            if dist < 80.0 then
                local sel = i == PT.sel
                local s = sel and 0.22 or 0.14
                if sel then GU.marker(GU.MK_SPHERE, p, vector3(s, s, s), 255, 214, 70, 230)
                else GU.marker(GU.MK_SPHERE, p, vector3(s, s, s), 43, 181, 216, 200) end
                GU.line(p, p + rotUp(it) * (sel and 0.9 or 0.5), 255, 255, 255, sel and 230 or 140)
                if sel then GU.text3d(p + vector3(0.0, 0.0, 0.35), ("#%d  %s"):format(i, it.name or ""), 0.28) end
            end
        end
        -- gizmo do item selecionado (setas = mover, anéis = girar)
        local it = PT.sel and PT.items[PT.sel]
        if not it or GU.input then
            if PT.gizmoSent then GU.nui("gizmo", { on = false, target = "pe" }); PT.gizmoSent = false end
            return
        end
        if now < PT.gizmoNext then return end
        PT.gizmoNext = now + 16
        local o = itemPos(it)
        local L = math.max(0.25, #(camPos - o) * 0.14)
        local out = { on = true, target = "pe", o = scr(o), L = L }
        for k, dir in pairs(AX) do
            out[k] = scr(o + dir * L)
            local a, b
            if k == "x" then a, b = AX.y, AX.z elseif k == "y" then a, b = AX.z, AX.x else a, b = AX.x, AX.y end
            local ring = {}
            for n = 0, 32 do
                local t = n / 32 * math.pi * 2
                local p = scr(o + (a * math.cos(t) + b * math.sin(t)) * (L * 0.75))
                if p then ring[#ring + 1] = p end
            end
            out["r" .. k] = ring
        end
        GU.nui("gizmo", out)
        PT.gizmoSent = true
    end,
    onClose = function()
        PT.edit = false
        PT.gizmoSent = false
        GU.nui("gizmo", { on = false, target = "pe" })
    end,
})

GU.register("paintCleanup", { onClose = function() fxStop() end })

-- ============================================================================
-- TIMECYCLE / POST FX
-- ============================================================================
GU.cb("tc:set", function(d)
    if not d.name or d.name == "" then ClearTimecycleModifier(); return { ok = true } end
    SetTimecycleModifier(d.name)
    SetTimecycleModifierStrength((tonumber(d.strength) or 1.0) + 0.0)
    return { ok = true }
end)
GU.cb("tc:strength", function(d) SetTimecycleModifierStrength((tonumber(d.strength) or 1.0) + 0.0); return { ok = true } end)
GU.cb("tc:clear", function() ClearTimecycleModifier(); return { ok = true } end)
GU.cb("tc:editor", function(d)
    local ok = pcall(ActivateTimecycleEditor, d.on and true or false)
    return { ok = ok }
end)

GU.cb("pfx:play", function(d)
    if d.duration and tonumber(d.duration) and tonumber(d.duration) > 0 then
        N(0x3A9A281FF71249E9, d.name, math.tointeger(tonumber(d.duration))) -- _ANIMPOSTFX_PLAY_TIMED
    else
        AnimpostfxPlay(d.name)
    end
    return { ok = true }
end)
GU.cb("pfx:stop", function(d)
    if d.name then AnimpostfxStop(d.name) else AnimpostfxStopAll() end
    return { ok = true }
end)

-- ============================================================================
-- EXPLOSÕES
-- ============================================================================
local EX = { tag = 0, vfx = nil, damage = 1.0, audible = true, invisible = false, shake = 1.0 }

local function explode(pos)
    if GU.guest and not (GU.guestRules or {}).Explosions then
        return GU.notify(Config.Language == "en" and "Guests cannot use explosions." or "Convidados não podem usar explosões.", true)
    end
    if EX.vfx and EX.vfx ~= 0 then
        N(0x53BA259F3A67A99E, pos.x, pos.y, pos.z, EX.tag, EX.vfx, EX.damage + 0.0, EX.audible, EX.invisible, EX.shake + 0.0) -- ADD_EXPLOSION_WITH_USER_VFX
    else
        N(0x7D6F58F69DA92530, pos.x, pos.y, pos.z, EX.tag, EX.damage + 0.0, EX.audible, EX.invisible, EX.shake + 0.0) -- ADD_EXPLOSION
    end
end

local exploTool = GU.register("explo", {
    label = "Explosões",
    hints = { { k = "Clique", t = "Explodir na mira" }, { k = "ALT", t = "Voltar ao painel" } },
    input = function(aim)
        if GU.key(K.Primary) and aim.hit then explode(aim.pos) end
        if GU.key(K.Confirm) then GU.focus() end
    end,
    draw = function(aim)
        if GU.input and aim.hit then GU.marker(GU.MK_RING, aim.pos + vector3(0.0, 0.0, 0.05), vector3(1.0, 1.0, 1.0), 255, 90, 106, 220) end
    end,
})

local function exploOpts(d)
    EX.tag = math.tointeger(tonumber(d.tag)) or EX.tag
    EX.vfx = d.vfx and d.vfx ~= "" and (math.tointeger(tonumber(d.vfx)) or GU.hash(d.vfx)) or nil
    EX.damage = tonumber(d.damage) or EX.damage
    EX.audible = d.audible ~= false
    EX.invisible = d.invisible == true
    EX.shake = tonumber(d.shake) or EX.shake
end

GU.cb("explo:start", function(d) exploOpts(d); GU.setTool(exploTool, d.release ~= false); return { ok = true } end)
GU.cb("explo:opts", function(d) exploOpts(d); return { ok = true } end)

-- ============================================================================
-- SONS E MÚSICA
-- ============================================================================
local SND = { last = nil, music = nil }

GU.cb("snd:play", function(d)
    if d.set and d.set ~= "" then N(0xD9130842D7226045, d.set, false) end -- PREPARE_SOUNDSET
    if d.where == "ped" then
        PlaySoundFromEntity(d.name, PlayerPedId(), d.set, false, 0, 0)
    else
        PlaySoundFrontend(d.name, d.set, true, 0)
    end
    SND.last = { d.name, d.set }
    return { ok = true }
end)

GU.cb("snd:stop", function()
    if SND.last then N(0x0F2A2175734926D8, SND.last[1], SND.last[2]) end -- _STOP_SOUND_WITH_NAME
    return { ok = true }
end)

GU.cb("music:play", function(d)
    if SND.music then CancelMusicEvent(SND.music) end
    PrepareMusicEvent(d.name)
    local ok = TriggerMusicEvent(d.name)
    SND.music = d.name
    return { ok = ok == 1 or ok == true }
end)

GU.cb("music:stop", function()
    if SND.music then CancelMusicEvent(SND.music); SND.music = nil end
    return { ok = true }
end)
