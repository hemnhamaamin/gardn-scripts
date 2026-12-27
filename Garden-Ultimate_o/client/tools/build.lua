-- ============================================================================
--  Garden Ultimate · Construir: props, propsets, esconder props do mapa,
--  NPCs, luzes, blips, prompts e markers
-- ============================================================================
local K = GU.K
local N = GU.N

local function camDirs()
    local _, rot = GU.camPos()
    local h = math.rad(rot.z)
    return vector3(math.cos(h), math.sin(h), 0.0), vector3(-math.sin(h), math.cos(h), 0.0)
end

-- ============================================================================
-- PROPS
-- ============================================================================
local PR = {
    model = nil, modelName = nil, ghost = 0,
    rot = vector3(0.0, 0.0, 0.0), zOff = 0.0, snap = true, axis = 3,
    list = {}, sel = nil, mode = "place",
    propsets = {},
}
local AXIS = { "X", "Y", "Z" }

local function propRow(p)
    return {
        model = p.model, x = GU.round(p.x, 4), y = GU.round(p.y, 4), z = GU.round(p.z, 4),
        rx = GU.round(p.rx, 3), ry = GU.round(p.ry, 3), rz = GU.round(p.rz, 3),
        frozen = p.frozen, collision = p.collision, light = p.light,
    }
end

local function syncProps()
    local out = {}
    for i, p in ipairs(PR.list) do out[i] = propRow(p) end
    GU.nui("props", { list = out, sel = PR.sel, mode = PR.mode, model = PR.modelName, axis = AXIS[PR.axis], snap = PR.snap })
end

local function applyTransform(p)
    if not DoesEntityExist(p.ent) then return end
    SetEntityCoordsNoOffset(p.ent, p.x + 0.0, p.y + 0.0, p.z + 0.0, false, false, false)
    SetEntityRotation(p.ent, p.rx + 0.0, p.ry + 0.0, p.rz + 0.0, 2, true)
    FreezeEntityPosition(p.ent, p.frozen ~= false)
    SetEntityCollision(p.ent, p.collision ~= false, p.collision ~= false)
    GU.applyPropLight(p.ent, p.light)
end

local function spawnProp(p)
    local model = GU.loadModel(p.model)
    if not model then return false end
    p.ent = CreateObjectNoOffset(model, p.x + 0.0, p.y + 0.0, p.z + 0.0, false, false, false, false)
    SetModelAsNoLongerNeeded(model)
    applyTransform(p)
    return true
end

local function deleteGhost()
    if PR.ghost ~= 0 and DoesEntityExist(PR.ghost) then
        SetEntityAsMissionEntity(PR.ghost, true, true)
        DeleteEntity(PR.ghost)
    end
    PR.ghost = 0
end

local function makeGhost()
    deleteGhost()
    if not PR.model then return end
    local model = GU.loadModel(PR.model)
    if not model then GU.notify("Modelo não encontrado: " .. tostring(PR.modelName), true); return end
    local p = GetEntityCoords(PlayerPedId())
    PR.ghost = CreateObjectNoOffset(model, p.x, p.y, p.z - 50.0, false, false, false, false)
    SetEntityAlpha(PR.ghost, 170, false)
    SetEntityCollision(PR.ghost, false, false)
    FreezeEntityPosition(PR.ghost, true)
    SetModelAsNoLongerNeeded(model)
end

local function rotateAxis(amount)
    local r = PR.rot
    if PR.axis == 1 then PR.rot = vector3((r.x + amount) % 360.0, r.y, r.z)
    elseif PR.axis == 2 then PR.rot = vector3(r.x, (r.y + amount) % 360.0, r.z)
    else PR.rot = vector3(r.x, r.y, (r.z + amount) % 360.0) end
end

local function placeFromGhost()
    if PR.ghost == 0 or not DoesEntityExist(PR.ghost) then return end
    local c = GetEntityCoords(PR.ghost)
    local p = { model = PR.modelName, x = c.x, y = c.y, z = c.z, rx = PR.rot.x, ry = PR.rot.y, rz = PR.rot.z, frozen = true, collision = true }
    if spawnProp(p) then
        PR.list[#PR.list + 1] = p
        PR.sel = #PR.list
        PlaySoundFrontend("SELECT", "HUD_SHOP_SOUNDSET", true, 0)
        syncProps()
    end
end

local function selectedProp() return PR.sel and PR.list[PR.sel] or nil end

local function findPlaced(ent)
    for i, p in ipairs(PR.list) do if p.ent == ent then return i end end
end

local propsTool = GU.register("props", {
    label = "Props",
    input = function(aim)
        if GU.key(K.Rotate) then PR.axis = (PR.axis % 3) + 1; syncProps() end
        if GU.key(K.Snap) then PR.snap = not PR.snap; syncProps() end
        if GU.key(K.Confirm) then GU.focus(); return end

        if PR.mode == "place" and PR.ghost ~= 0 then
            if GU.key(K.Primary) then placeFromGhost()
            elseif GU.key(K.Secondary) then deleteGhost(); PR.mode = "select"; syncProps() end
            local w = GU.wheel()
            if w ~= 0 then rotateAxis(w * GU.step(5.0)) end
            if GU.key(K.PageUp) then PR.zOff = PR.zOff + GU.step(0.05) end
            if GU.key(K.PageDown) then PR.zOff = PR.zOff - GU.step(0.05) end
            if GU.key(K.Delete) then PR.rot = vector3(0.0, 0.0, 0.0); PR.zOff = 0.0 end
            return
        end

        -- modo seleção
        if GU.key(K.Primary) then
            local i = aim.entity ~= 0 and findPlaced(aim.entity)
            PR.sel = i or nil
            syncProps()
        elseif GU.key(K.Secondary) then
            PR.sel = nil; syncProps()
        end
        local p = selectedProp()
        if not p then return end
        local changed = false
        local right, fwd = camDirs()
        local s = GU.step(0.05)
        if GU.key(K.Up) then local v = fwd * s; p.x, p.y = p.x + v.x, p.y + v.y; changed = true end
        if GU.key(K.Down) then local v = fwd * -s; p.x, p.y = p.x + v.x, p.y + v.y; changed = true end
        if GU.key(K.Right) then local v = right * s; p.x, p.y = p.x + v.x, p.y + v.y; changed = true end
        if GU.key(K.Left) then local v = right * -s; p.x, p.y = p.x + v.x, p.y + v.y; changed = true end
        if GU.key(K.PageUp) then p.z = p.z + s; changed = true end
        if GU.key(K.PageDown) then p.z = p.z - s; changed = true end
        local w = GU.wheel()
        if w ~= 0 then
            local a = w * GU.step(5.0)
            if PR.axis == 1 then p.rx = (p.rx + a) % 360.0 elseif PR.axis == 2 then p.ry = (p.ry + a) % 360.0 else p.rz = (p.rz + a) % 360.0 end
            changed = true
        end
        if GU.key(K.Delete) then
            if DoesEntityExist(p.ent) then DeleteEntity(p.ent) end
            table.remove(PR.list, PR.sel); PR.sel = nil; syncProps(); return
        end
        if GU.key(K.Copy) then
            -- duplica: vira fantasma com o mesmo modelo e rotação
            PR.model = GU.hash(p.model); PR.modelName = p.model
            PR.rot = vector3(p.rx, p.ry, p.rz)
            PR.mode = "place"; makeGhost(); syncProps(); return
        end
        if changed then applyTransform(p); syncProps() end
    end,
    draw = function(aim)
        if PR.mode == "place" and PR.ghost ~= 0 and DoesEntityExist(PR.ghost) then
            if aim.hit then
                local pos = aim.pos
                if PR.snap then
                    local mn = GetModelDimensions(GetEntityModel(PR.ghost))
                    pos = vector3(pos.x, pos.y, pos.z - mn.z)
                end
                pos = pos + vector3(0.0, 0.0, PR.zOff)
                SetEntityCoordsNoOffset(PR.ghost, pos.x, pos.y, pos.z, false, false, false)
                SetEntityRotation(PR.ghost, PR.rot.x, PR.rot.y, PR.rot.z, 2, true)
            end
        end
        for i, p in ipairs(PR.list) do
            if DoesEntityExist(p.ent) and i == PR.sel then
                local c = GetEntityCoords(p.ent)
                GU.marker(GU.MK_HALO, c + vector3(0.0, 0.0, 0.02), vector3(1.0, 1.0, 1.0), 43, 181, 216, 200)
                GU.text3d(c + vector3(0.0, 0.0, 1.0), ("%s  ·  eixo %s"):format(p.model, AXIS[PR.axis]), 0.3)
            end
        end
        if GU.input then
            local txt = PR.mode == "place" and ("Roda: girar eixo %s  ·  R troca eixo  ·  G colar no chão %s  ·  PAGE UP/DOWN altura"):format(AXIS[PR.axis], PR.snap and "(ligado)" or "(desligado)")
                or ("Clique: selecionar  ·  setas/PAGE: mover  ·  roda: girar %s  ·  E duplicar  ·  DELETE apagar"):format(AXIS[PR.axis])
            GU.text2d(txt, 0.5, 0.88, 0.3)
        end
    end,
    stop = function() deleteGhost(); PR.mode = "select" end,
})
propsTool.hints = {
    { k = "Clique", t = "Colocar / selecionar" },
    { k = "Roda", t = "Girar (R troca o eixo)" },
    { k = "Setas + PAGE", t = "Mover o selecionado" },
    { k = "E", t = "Duplicar" },
    { k = "Botão direito", t = "Parar de colocar" },
    { k = "ALT", t = "Voltar ao painel" },
}

GU.cb("props:model", function(d)
    local model = GU.hash(d.model)
    if model == 0 or not IsModelInCdimage(model) then return { ok = false, err = "invalid_model" } end
    PR.model = model; PR.modelName = d.model
    PR.rot = vector3(0.0, 0.0, 0.0); PR.zOff = 0.0
    PR.mode = "place"
    GU.setTool(propsTool, d.release ~= false)
    makeGhost()
    syncProps()
    return { ok = true }
end)

GU.cb("props:select", function(d)
    deleteGhost()
    PR.mode = "select"
    if d.i then PR.sel = math.tointeger(tonumber(d.i)) end
    GU.setTool(propsTool, d.release == true)
    syncProps()
    return { ok = true }
end)

GU.cb("props:set", function(d)
    local i = math.tointeger(tonumber(d.i))
    local p = i and PR.list[i]
    if not p then return { ok = false } end
    for _, k in ipairs({ "x", "y", "z", "rx", "ry", "rz" }) do if d[k] ~= nil then p[k] = tonumber(d[k]) or p[k] end end
    if d.frozen ~= nil then p.frozen = d.frozen end
    if d.collision ~= nil then p.collision = d.collision end
    applyTransform(p)
    PR.sel = i
    syncProps()
    return { ok = true }
end)

-- luz do prop (cor, força, tipo e prop invisível)
GU.cb("props:light", function(d)
    local i = math.tointeger(tonumber(d.i))
    local p = i and PR.list[i]
    if not p then return { ok = false } end
    if d.clear then p.light = nil
    else
        p.light = {
            r = math.tointeger(tonumber(d.r)) or 255, g = math.tointeger(tonumber(d.g)) or 255, b = math.tointeger(tonumber(d.b)) or 255,
            intensity = tonumber(d.intensity) or 1.0, type = math.tointeger(tonumber(d.type)) or nil,
            hidden = d.hidden and true or false, on = d.on ~= false,
        }
    end
    if DoesEntityExist(p.ent) then
        if not p.light then ResetEntityAlpha(p.ent); SetEntityVisible(p.ent, true) end
        GU.applyPropLight(p.ent, p.light)
    end
    PR.sel = i
    syncProps()
    return { ok = true }
end)

GU.cb("props:sync", function() syncProps(); return { ok = true } end)

GU.cb("props:del", function(d)
    local i = math.tointeger(tonumber(d.i))
    local p = i and PR.list[i]
    if p then
        if DoesEntityExist(p.ent) then DeleteEntity(p.ent) end
        table.remove(PR.list, i)
        PR.sel = nil
    end
    syncProps()
    return { ok = true }
end)

GU.cb("props:ground", function(d)
    local p = PR.list[math.tointeger(tonumber(d.i)) or 0]
    if p and DoesEntityExist(p.ent) then
        PlaceObjectOnGroundProperly(p.ent, true)
        local c, r = GetEntityCoords(p.ent), GetEntityRotation(p.ent, 2)
        p.x, p.y, p.z, p.rx, p.ry, p.rz = c.x, c.y, c.z, r.x, r.y, r.z
        syncProps()
    end
    return { ok = true }
end)

GU.cb("props:clear", function()
    for _, p in ipairs(PR.list) do if DoesEntityExist(p.ent) then DeleteEntity(p.ent) end end
    PR.list = {}; PR.sel = nil
    syncProps()
    return { ok = true }
end)

GU.cb("props:load", function(d)
    for _, p in ipairs(PR.list) do if DoesEntityExist(p.ent) then DeleteEntity(p.ent) end end
    PR.list = {}; PR.sel = nil
    for _, it in ipairs(d.items or {}) do
        local p = { model = it.model, x = tonumber(it.x) or 0.0, y = tonumber(it.y) or 0.0, z = tonumber(it.z) or 0.0,
            rx = tonumber(it.rx) or 0.0, ry = tonumber(it.ry) or 0.0, rz = tonumber(it.rz) or 0.0,
            frozen = it.frozen ~= false, collision = it.collision ~= false, light = it.light }
        if spawnProp(p) then PR.list[#PR.list + 1] = p end
    end
    syncProps()
    return { ok = true, count = #PR.list }
end)

-- Propsets ----------------------------------------------------------------
GU.cb("props:propset", function(d)
    local hash = GetHashKey(tostring(d.name or ""))
    N(0xF3DE57A46D5585E9, hash) -- _REQUEST_PROP_SET
    local limit = GetGameTimer() + 5000
    while not N(0x48A88FC684C55FDC, hash) do -- _HAS_PROP_SET_LOADED
        if GetGameTimer() > limit then return { ok = false, err = "timeout" } end
        Wait(10)
    end
    local aim = GU.raycast(Config.MaxRaycast, 1 + 16)
    local p = aim.hit and aim.pos or GetEntityCoords(PlayerPedId())
    local _, rot = GU.camPos()
    local ps = N(0xE65C5CBA95F0E510, hash, p.x, p.y, p.z, 0, (rot.z + 180.0) % 360.0, 1200.0, false, true) -- _CREATE_PROP_SET
    PR.propsets[#PR.propsets + 1] = { ps = ps, name = d.name, x = p.x, y = p.y, z = p.z, h = (rot.z + 180.0) % 360.0 }
    local out = {}
    for i, it in ipairs(PR.propsets) do out[i] = { name = it.name, x = GU.round(it.x, 3), y = GU.round(it.y, 3), z = GU.round(it.z, 3), h = GU.round(it.h, 2) } end
    return { ok = true, list = out }
end)

GU.cb("props:propsetClear", function()
    for _, it in ipairs(PR.propsets) do N(0x58AC173A55D9D7B4, it.ps, false, false) end -- _DELETE_PROP_SET
    PR.propsets = {}
    return { ok = true, list = {} }
end)

-- ============================================================================
-- ESCONDER PROPS DO MAPA
-- ============================================================================
local HD = { items = {} }

local function syncHide()
    local out = {}
    for i, it in ipairs(HD.items) do out[i] = { model = it.model, name = it.name, x = GU.round(it.x, 3), y = GU.round(it.y, 3), z = GU.round(it.z, 3), radius = it.radius } end
    GU.nui("hide", { items = out })
end

local function hideEntity(ent)
    if ent == 0 or not DoesEntityExist(ent) or GetEntityType(ent) ~= 3 then return false end
    local c = GetEntityCoords(ent)
    local model = GetEntityModel(ent)
    for _, it in ipairs(HD.items) do
        if it.model == model and #(vector3(it.x, it.y, it.z) - c) < 0.3 then return false end
    end
    CreateModelHide(c.x, c.y, c.z, 1.0, model, true)
    GU.deleteEntity(ent)
    HD.items[#HD.items + 1] = { model = model, x = c.x, y = c.y, z = c.z, radius = 1.0 }
    return true
end

local function allObjects()
    local ok, pool = pcall(GetGamePool, "CObject")
    if ok and type(pool) == "table" then return pool end
    return {}
end

local hideTool = GU.register("hide", {
    label = "Esconder props",
    rayFlags = 16 + 1,
    hints = {
        { k = "Clique", t = "Esconder o prop mirado" },
        { k = "Botão direito", t = "Desfazer o último" },
        { k = "ALT", t = "Voltar ao painel" },
    },
    input = function(aim)
        if GU.key(K.Primary) then
            if hideEntity(aim.entity or 0) then syncHide() end
        elseif GU.key(K.Secondary) or GU.key(K.Undo) then
            local it = table.remove(HD.items)
            if it then RemoveModelHide(it.x, it.y, it.z, it.radius, it.model, false); syncHide() end
        elseif GU.key(K.Confirm) then GU.focus() end
    end,
    draw = function(aim)
        local e = aim.entity or 0
        if e ~= 0 and GetEntityType(e) == 3 and not IsEntityAMissionEntity(e) then
            local c = GetEntityCoords(e)
            GU.marker(GU.MK_HALO, c, vector3(1.2, 1.2, 1.2), 255, 90, 106, 200)
            GU.text3d(c + vector3(0.0, 0.0, 1.0), GU.hex(GetEntityModel(e)), 0.28)
        end
        for _, it in ipairs(HD.items) do
            GU.marker(GU.MK_CYL, vector3(it.x, it.y, it.z), vector3(0.4, 0.4, 0.15), 255, 90, 106, 120)
        end
    end,
})

GU.cb("hide:start", function(d)
    if d.items then
        for _, it in ipairs(HD.items) do RemoveModelHide(it.x, it.y, it.z, it.radius, it.model, false) end
        HD.items = {}
        for _, it in ipairs(d.items) do
            local model = math.tointeger(tonumber(it.model)) or GetHashKey(tostring(it.model))
            local r = (tonumber(it.radius) or 1.0) + 0.0
            CreateModelHide(it.x + 0.0, it.y + 0.0, it.z + 0.0, r, model, true)
            HD.items[#HD.items + 1] = { model = model, x = it.x + 0.0, y = it.y + 0.0, z = it.z + 0.0, radius = r }
        end
    end
    GU.setTool(hideTool, d.release ~= false)
    syncHide()
    return { ok = true }
end)

GU.cb("hide:area", function(d)
    local radius = tonumber(d.radius) or 5.0
    local aim = GU.raycast(Config.MaxRaycast, 1 + 16)
    local c = aim.hit and aim.pos or GetEntityCoords(PlayerPedId())
    local n = 0
    for _, obj in ipairs(allObjects()) do
        if DoesEntityExist(obj) and not IsEntityAMissionEntity(obj) and #(GetEntityCoords(obj) - c) <= radius then
            if hideEntity(obj) then n = n + 1 end
        end
    end
    syncHide()
    return { ok = true, count = n }
end)

GU.cb("hide:remove", function(d)
    local i = math.tointeger(tonumber(d.i))
    local it = i and HD.items[i]
    if it then
        RemoveModelHide(it.x, it.y, it.z, it.radius, it.model, false)
        table.remove(HD.items, i)
    end
    syncHide()
    return { ok = true }
end)

GU.cb("hide:clear", function()
    for _, it in ipairs(HD.items) do RemoveModelHide(it.x, it.y, it.z, it.radius, it.model, false) end
    HD.items = {}
    syncHide()
    return { ok = true }
end)

-- ============================================================================
-- NPCs
-- ============================================================================
local NP = { model = nil, list = {}, sel = nil }

local function npcRow(n)
    return { model = n.model, outfit = n.outfit, x = GU.round(n.x, 3), y = GU.round(n.y, 3), z = GU.round(n.z, 3), h = GU.round(n.h, 2),
        scenario = n.scenario, dict = n.dict, anim = n.anim, flag = n.flag, frozen = n.frozen, invincible = n.invincible }
end

local function syncNpcs()
    local out = {}
    for i, n in ipairs(NP.list) do out[i] = npcRow(n) end
    GU.nui("npcs", { list = out, sel = NP.sel, model = NP.model })
end

local function npcTask(n)
    local ped = n.ent
    if not DoesEntityExist(ped) then return end
    ClearPedTasksImmediately(ped, false, false)
    if n.scenario and n.scenario ~= "" then
        TaskStartScenarioInPlaceHash(ped, GetHashKey(n.scenario), -1, true, 0, n.h + 0.0, false)
    elseif n.dict and n.dict ~= "" and n.anim and n.anim ~= "" and GU.loadDict(n.dict) then
        TaskPlayAnim(ped, n.dict, n.anim, 8.0, -8.0, -1, math.tointeger(tonumber(n.flag) or 1) or 1, 0.0, false, 0, false, "", false)
    end
end

local function npcApply(n, reposition)
    local ped = n.ent
    if not DoesEntityExist(ped) then return end
    if reposition then
        SetEntityCoordsNoOffset(ped, n.x + 0.0, n.y + 0.0, n.z + 0.0, false, false, false)
    end
    SetEntityHeading(ped, n.h + 0.0)
    if n.outfit and n.outfit >= 0 then
        N(0x77FF8D35EEC6BBC4, ped, n.outfit, false) -- _EQUIP_META_PED_OUTFIT_PRESET
    end
    FreezeEntityPosition(ped, n.frozen ~= false)
    SetEntityInvincible(ped, n.invincible ~= false)
    SetBlockingOfNonTemporaryEvents(ped, true)
    npcTask(n)
end

-- cria o NPC um pouco acima do ponto, deixa assentar no chão e só depois congela
local function spawnNpc(n, fromGround)
    local model = GU.loadModel(n.model)
    if not model then return false end
    local z = n.z + (fromGround and 0.5 or 0.0)
    n.ent = CreatePed(model, n.x + 0.0, n.y + 0.0, z + 0.0, n.h + 0.0, false, false, false, false)
    local limit = GetGameTimer() + 3000
    while not N(0xA0BC8FAED8CFEB3C, n.ent) and GetGameTimer() < limit do Wait(0) end -- IS_PED_READY_TO_RENDER
    if n.outfit and n.outfit >= 0 then N(0x77FF8D35EEC6BBC4, n.ent, n.outfit, false)
    else N(0x283978A15512B2FE, n.ent, true) end -- _SET_RANDOM_OUTFIT_VARIATION
    SetModelAsNoLongerNeeded(model)
    SetEntityHeading(n.ent, n.h + 0.0)
    GU.settle(n.ent)
    local c = GetEntityCoords(n.ent)
    n.x, n.y, n.z = c.x, c.y, c.z
    npcApply(n, false)
    return true
end

local npcTool = GU.register("npc", {
    label = "NPCs",
    hints = {
        { k = "Clique", t = "Colocar NPC" },
        { k = "Roda", t = "Girar o último" },
        { k = "Botão direito", t = "Remover o último" },
        { k = "ALT", t = "Voltar ao painel" },
    },
    input = function(aim)
        if GU.key(K.Primary) and aim.hit and NP.model then
            local cp = GU.camPos()
            local d = cp - aim.pos
            local h = (math.deg(math.atan(d.y, d.x)) - 90.0) % 360.0
            local n = { model = NP.model, outfit = NP.outfit or -1, x = aim.pos.x, y = aim.pos.y, z = aim.pos.z, h = h, frozen = true, invincible = true, flag = 1 }
            CreateThread(function()
                if spawnNpc(n, true) then NP.list[#NP.list + 1] = n; NP.sel = #NP.list; syncNpcs() end
            end)
        elseif GU.key(K.Secondary) or GU.key(K.Undo) then
            local n = table.remove(NP.list)
            if n and DoesEntityExist(n.ent) then DeletePed(n.ent) end
            NP.sel = #NP.list > 0 and #NP.list or nil
            syncNpcs()
        elseif GU.key(K.Confirm) then GU.focus() end
        local w = GU.wheel()
        local n = NP.sel and NP.list[NP.sel]
        if w ~= 0 and n then
            n.h = (n.h + w * GU.step(5.0)) % 360.0
            SetEntityHeading(n.ent, n.h)
            syncNpcs()
        end
    end,
    draw = function(aim)
        if GU.input and aim.hit then GU.marker(GU.MK_RING, aim.pos + vector3(0.0, 0.0, 0.03), vector3(0.8, 0.8, 0.8), 255, 255, 255, 200) end
        local n = NP.sel and NP.list[NP.sel]
        if n and DoesEntityExist(n.ent) then
            local c = GetEntityCoords(n.ent)
            GU.text3d(c + vector3(0.0, 0.0, 1.1), n.model, 0.3)
        end
    end,
})

GU.cb("npc:model", function(d)
    local model = GU.hash(d.model)
    if model == 0 or not IsModelInCdimage(model) then return { ok = false, err = "invalid_model" } end
    NP.model = d.model
    NP.outfit = math.tointeger(tonumber(d.outfit)) or -1
    GU.setTool(npcTool, d.release ~= false)
    syncNpcs()
    return { ok = true }
end)

GU.cb("npc:set", function(d)
    local i = math.tointeger(tonumber(d.i))
    local n = i and NP.list[i]
    if not n then return { ok = false } end
    local moved = false
    for _, k in ipairs({ "x", "y", "z" }) do
        if d[k] ~= nil and math.abs((tonumber(d[k]) or n[k]) - n[k]) > 0.001 then n[k] = tonumber(d[k]); moved = true end
    end
    if d.h ~= nil then n.h = tonumber(d.h) or n.h end
    for _, k in ipairs({ "scenario", "dict", "anim" }) do if d[k] ~= nil then n[k] = tostring(d[k]) end end
    if d.flag ~= nil then n.flag = math.tointeger(tonumber(d.flag)) or 1 end
    if d.outfit ~= nil then n.outfit = math.tointeger(tonumber(d.outfit)) or -1 end
    if d.frozen ~= nil then n.frozen = d.frozen end
    if d.invincible ~= nil then n.invincible = d.invincible end
    if d.model and d.model ~= n.model then
        if DoesEntityExist(n.ent) then DeletePed(n.ent) end
        n.model = d.model
        spawnNpc(n, false)
    else
        npcApply(n, moved)
        if moved and n.frozen == false then GU.settle(n.ent) end
    end
    NP.sel = i
    syncNpcs()
    return { ok = true }
end)

GU.cb("npc:del", function(d)
    local i = math.tointeger(tonumber(d.i))
    local n = i and NP.list[i]
    if n then
        if DoesEntityExist(n.ent) then DeletePed(n.ent) end
        table.remove(NP.list, i)
        NP.sel = nil
    end
    syncNpcs()
    return { ok = true }
end)

GU.cb("npc:clear", function()
    for _, n in ipairs(NP.list) do if DoesEntityExist(n.ent) then DeletePed(n.ent) end end
    NP.list = {}; NP.sel = nil
    syncNpcs()
    return { ok = true }
end)

GU.cb("npc:load", function(d)
    for _, n in ipairs(NP.list) do if DoesEntityExist(n.ent) then DeletePed(n.ent) end end
    NP.list = {}
    for _, it in ipairs(d.items or {}) do
        local n = { model = it.model, outfit = math.tointeger(tonumber(it.outfit)) or -1, x = tonumber(it.x) or 0.0, y = tonumber(it.y) or 0.0,
            z = tonumber(it.z) or 0.0, h = tonumber(it.h) or 0.0, scenario = it.scenario, dict = it.dict, anim = it.anim,
            flag = math.tointeger(tonumber(it.flag)) or 1, frozen = it.frozen ~= false, invincible = it.invincible ~= false }
        if spawnNpc(n, false) then NP.list[#NP.list + 1] = n end
    end
    syncNpcs()
    return { ok = true }
end)

-- ============================================================================
-- LUZES
-- ============================================================================
local LT = { list = {}, sel = nil, color = { 255, 200, 150 }, range = 6.0, intensity = 3.0 }

local function syncLights()
    local out = {}
    for i, l in ipairs(LT.list) do out[i] = { x = GU.round(l.x, 3), y = GU.round(l.y, 3), z = GU.round(l.z, 3), r = l.r, g = l.g, b = l.b, range = GU.round(l.range, 2), intensity = GU.round(l.intensity, 2) } end
    GU.nui("lights", { list = out, sel = LT.sel })
end

local lightTool = GU.register("light", {
    label = "Luzes",
    hints = {
        { k = "Clique", t = "Colocar luz" },
        { k = "Roda", t = "Alcance (SHIFT = forte)" },
        { k = "PAGE UP/DOWN", t = "Intensidade" },
        { k = "Setas", t = "Mover a luz" },
        { k = "ALT", t = "Voltar ao painel" },
    },
    input = function(aim)
        if GU.key(K.Primary) and aim.hit then
            local p = aim.pos + aim.normal * 0.4
            LT.list[#LT.list + 1] = { x = p.x, y = p.y, z = p.z, r = LT.color[1], g = LT.color[2], b = LT.color[3], range = LT.range, intensity = LT.intensity }
            LT.sel = #LT.list
            syncLights()
        elseif GU.key(K.Secondary) or GU.key(K.Undo) then
            table.remove(LT.list); LT.sel = #LT.list > 0 and #LT.list or nil; syncLights()
        elseif GU.key(K.Confirm) then GU.focus() end
        local l = LT.sel and LT.list[LT.sel]
        if not l then return end
        local changed = false
        local w = GU.wheel()
        if w ~= 0 then l.range = math.max(0.5, l.range + w * GU.step(0.5)); changed = true end
        if GU.key(K.PageUp) then l.intensity = l.intensity + GU.step(0.5); changed = true end
        if GU.key(K.PageDown) then l.intensity = math.max(0.1, l.intensity - GU.step(0.5)); changed = true end
        local right, fwd = camDirs()
        local s = GU.step(0.1)
        if GU.key(K.Up) then local v = fwd * s; l.x, l.y = l.x + v.x, l.y + v.y; changed = true end
        if GU.key(K.Down) then local v = fwd * -s; l.x, l.y = l.x + v.x, l.y + v.y; changed = true end
        if GU.key(K.Right) then local v = right * s; l.x, l.y = l.x + v.x, l.y + v.y; changed = true end
        if GU.key(K.Left) then local v = right * -s; l.x, l.y = l.x + v.x, l.y + v.y; changed = true end
        if GU.held(K.Snap) then
            if GU.key(K.Up) then l.z = l.z + s end
            if GU.key(K.Down) then l.z = l.z - s end
        end
        if changed then syncLights() end
    end,
    draw = function(aim)
        for i, l in ipairs(LT.list) do
            DrawLightWithRange(l.x, l.y, l.z, l.r, l.g, l.b, l.range + 0.0, l.intensity + 0.0)
            if GU.input or i == LT.sel then
                GU.marker(GU.MK_SPHERE, vector3(l.x, l.y, l.z), vector3(0.15, 0.15, 0.15), l.r, l.g, l.b, 230)
            end
        end
        if GU.input and aim.hit then GU.marker(GU.MK_RING, aim.pos + vector3(0.0, 0.0, 0.03), vector3(0.4, 0.4, 0.4), 255, 255, 255, 200) end
    end,
})

-- as luzes continuam acesas com o painel aberto, mesmo sem a ferramenta ativa
GU.register("lightsAlways", {
    always = function()
        if GU.tool == lightTool then return end
        for _, l in ipairs(LT.list) do DrawLightWithRange(l.x, l.y, l.z, l.r, l.g, l.b, l.range + 0.0, l.intensity + 0.0) end
    end,
})

GU.cb("light:start", function(d)
    if d.color then LT.color = { math.tointeger(d.color[1]) or 255, math.tointeger(d.color[2]) or 200, math.tointeger(d.color[3]) or 150 } end
    if d.range then LT.range = tonumber(d.range) or LT.range end
    if d.intensity then LT.intensity = tonumber(d.intensity) or LT.intensity end
    GU.setTool(lightTool, d.release ~= false)
    syncLights()
    return { ok = true }
end)

GU.cb("light:set", function(d)
    local i = math.tointeger(tonumber(d.i))
    local l = i and LT.list[i]
    if not l then return { ok = false } end
    for _, k in ipairs({ "x", "y", "z", "range", "intensity" }) do if d[k] ~= nil then l[k] = tonumber(d[k]) or l[k] end end
    for _, k in ipairs({ "r", "g", "b" }) do if d[k] ~= nil then l[k] = math.tointeger(tonumber(d[k])) or l[k] end end
    LT.sel = i
    syncLights()
    return { ok = true }
end)

GU.cb("light:del", function(d)
    local i = math.tointeger(tonumber(d.i))
    if i and LT.list[i] then table.remove(LT.list, i); LT.sel = nil end
    syncLights()
    return { ok = true }
end)

GU.cb("light:load", function(d)
    LT.list = {}
    for _, l in ipairs(d.items or {}) do
        LT.list[#LT.list + 1] = { x = tonumber(l.x) or 0.0, y = tonumber(l.y) or 0.0, z = tonumber(l.z) or 0.0, r = math.tointeger(tonumber(l.r)) or 255,
            g = math.tointeger(tonumber(l.g)) or 200, b = math.tointeger(tonumber(l.b)) or 150, range = tonumber(l.range) or 6.0, intensity = tonumber(l.intensity) or 3.0 }
    end
    LT.sel = nil
    syncLights()
    return { ok = true }
end)

GU.cb("light:clear", function() LT.list = {}; LT.sel = nil; syncLights(); return { ok = true } end)

-- ============================================================================
-- BLIPS (teste no mapa)
-- ============================================================================
local BL = {}

local function blipName(blip, name)
    if name and name ~= "" then N(0x9CB1A1623062F402, blip, CreateVarString(10, "LITERAL_STRING", name)) end -- _SET_BLIP_NAME
end

local function blipMake(d, x, y, z)
    local style = GetHashKey((d.style and d.style ~= "") and d.style or "BLIP_STYLE_WAYPOINT")
    local blip
    if tonumber(d.radius) and tonumber(d.radius) > 0 then
        blip = BlipAddForRadius(style, x + 0.0, y + 0.0, z + 0.0, tonumber(d.radius) + 0.0)
    else
        blip = BlipAddForCoords(style, x + 0.0, y + 0.0, z + 0.0)
    end
    if d.sprite and d.sprite ~= "" then SetBlipSprite(blip, GetHashKey(d.sprite), true) end
    for _, m in ipairs(d.modifiers or {}) do BlipAddModifier(blip, GetHashKey(m)) end
    if d.scale then SetBlipScale(blip, (tonumber(d.scale) or 1.0) + 0.0) end
    blipName(blip, d.name)
    return blip
end

-- prévia: um blip temporário onde o jogador está, refeito a cada mudança
local PREV = nil
GU.cb("blips:preview", function(d)
    if PREV then RemoveBlip(PREV); PREV = nil end
    if d.off then return { ok = true } end
    local p = GetEntityCoords(PlayerPedId())
    PREV = blipMake(d, p.x, p.y, p.z)
    return { ok = true }
end)

-- texturas dos ícones para a NUI mostrar as imagens (https://nui-img/blips/<nome>)
GU.cb("blips:txd", function()
    local out = {}
    for _, t in ipairs({ "BLIPS", "blips", "blips_mp", "menu_textures" }) do
        if not HasStreamedTextureDictLoaded(t) then RequestStreamedTextureDict(t, false) end
        local limit = GetGameTimer() + 2500
        while not HasStreamedTextureDictLoaded(t) and GetGameTimer() < limit do Wait(20) end
        if HasStreamedTextureDictLoaded(t) then out[#out + 1] = t end
    end
    return { ok = true, loaded = out }
end)

GU.register("blipPreviewCleanup", { onClose = function() if PREV then RemoveBlip(PREV); PREV = nil end end })

GU.cb("blips:add", function(d)
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if d.waypoint then
        if not IsWaypointActive() then return { ok = false, err = "no_waypoint" } end
        local wp = GU.N(0x29B30D07C3F7873B, Citizen.ResultAsVector()) --[[ _GET_WAYPOINT_COORDS ]]
        x, y, z = wp.x, wp.y, GU.groundZ(wp.x, wp.y, 1000.0)
    elseif not x then
        local p = GetEntityCoords(PlayerPedId()); x, y, z = p.x, p.y, p.z
    end
    local blip = blipMake(d, x, y, z)
    BL[#BL + 1] = blip
    return { ok = true, count = #BL, x = x, y = y, z = z }
end)

GU.cb("blips:remove", function(d)
    local i = math.tointeger(tonumber(d.i))
    if not i or not BL[i] then return { ok = false } end
    if DoesBlipExist(BL[i]) then RemoveBlip(BL[i]) end
    table.remove(BL, i)
    return { ok = true, count = #BL }
end)

-- mirar: clique no mundo coloca o blip na mira
local BA = { cfg = nil }
local blipAimTool = GU.register("blipAim", {
    label = "Colocar blip mirando",
    hints = { { k = "Clique", t = "Colocar o blip na mira" }, { k = "ALT", t = "Voltar ao painel" } },
    input = function(aim)
        if GU.key(GU.K.Primary) and aim.hit and BA.cfg then
            local p = aim.pos
            BL[#BL + 1] = blipMake(BA.cfg, p.x, p.y, p.z)
            GU.nui("blipPlaced", { x = GU.round(p.x, 3), y = GU.round(p.y, 3), z = GU.round(p.z, 3) })
        end
        if GU.key(GU.K.Confirm) then GU.focus() end
    end,
    draw = function(aim)
        if GU.input and aim.hit then GU.marker(GU.MK_CYL, aim.pos, vector3(0.6, 0.6, 1.5), 43, 181, 216, 160) end
    end,
})

GU.cb("blips:aim", function(d)
    BA.cfg = d
    GU.setTool(blipAimTool, true)
    return { ok = true }
end)
GU.cb("blips:aimcfg", function(d) BA.cfg = d; return { ok = true } end)

GU.cb("blips:clear", function()
    for _, b in ipairs(BL) do RemoveBlip(b) end
    BL = {}
    return { ok = true, count = 0 }
end)

-- ============================================================================
-- PROMPTS (teste ao vivo)
-- ============================================================================
local PM = { prompt = nil, group = 0, text = "", active = false }

local function promptStop()
    PM.active = false
    if PM.prompt then N(0x00EDE88D4D13CF59, PM.prompt); PM.prompt = nil end -- _UI_PROMPT_DELETE
end

GU.cb("prompts:preview", function(d)
    promptStop()
    if d.on == false then return { ok = true } end
    local key = math.tointeger(tonumber(d.key)) or GU.hash(d.key)
    PM.group = GetRandomIntInRange(0, 0xffffff)
    PM.text = d.group ~= "" and d.group or "Garden Ultimate"
    local p = N(0x04F97DE45A519419) -- _UI_PROMPT_REGISTER_BEGIN
    N(0xB5352B7494A08258, p, key) -- SET_CONTROL_ACTION
    N(0x5DD02A8318420DD7, p, CreateVarString(10, "LITERAL_STRING", d.text ~= "" and d.text or "Interagir")) -- SET_TEXT
    N(0x8A0FB4D03A630D21, p, true) -- SET_ENABLED
    N(0x71215ACCFDE075EE, p, true) -- SET_VISIBLE
    local mode = d.mode or "standard"
    if mode == "hold" then N(0x94073D5CA3F16B7B, p, math.tointeger(tonumber(d.hold) or 1000) or 1000) -- SET_HOLD_MODE
    elseif mode == "mash" then N(0xDF6423BF071C7F71, p, math.tointeger(tonumber(d.mashes) or 10) or 10) -- SET_MASH_MODE
    else N(0xCC6656799977741B, p, true) end -- SET_STANDARD_MODE
    N(0x2F11D3A254169EA4, p, PM.group, 0) -- SET_GROUP
    N(0xF7AA2696A22AD8B9, p) -- REGISTER_END
    PM.prompt = p
    PM.mode = mode
    PM.active = true
    CreateThread(function()
        while PM.active and PM.prompt == p do
            N(0xC65A45D4453C2627, PM.group, CreateVarString(10, "LITERAL_STRING", PM.text), 1, 0, 0, 0) -- SET_ACTIVE_GROUP_THIS_FRAME
            local done = false
            if PM.mode == "hold" then done = N(0xE0F65F0640EF0617, p)
            elseif PM.mode == "mash" then done = N(0x845CE958416DC473, p)
            else done = N(0xC92AC953F0A982AE, p, 0) end
            if done == 1 or done == true then
                GU.notify("Prompt concluído!")
                if PM.mode ~= "standard" then
                    -- reinicia para poder testar de novo
                    N(0x8A0FB4D03A630D21, p, false); Wait(300); N(0x8A0FB4D03A630D21, p, true)
                end
            end
            Wait(0)
        end
    end)
    return { ok = true }
end)

-- ============================================================================
-- MARKERS (prévia)
-- ============================================================================
local MK = { on = false }
GU.cb("marker:preview", function(d)
    MK.on = d.on and true or false
    MK.hash = math.tointeger(tonumber(d.hash)) or GU.hash(d.hash)
    MK.scale = vector3(tonumber(d.sx) or 1.0, tonumber(d.sy) or 1.0, tonumber(d.sz) or 1.0)
    MK.color = { math.tointeger(tonumber(d.r)) or 43, math.tointeger(tonumber(d.g)) or 181, math.tointeger(tonumber(d.b)) or 216, math.tointeger(tonumber(d.a)) or 180 }
    if MK.on then
        local ped = PlayerPedId()
        MK.pos = GetOffsetFromEntityInWorldCoords(ped, 0.0, 2.5, -0.95)
    end
    return { ok = true, pos = MK.pos and GU.v2t(MK.pos) or nil }
end)

GU.register("markerPreview", {
    always = function()
        if MK.on and MK.pos then
            GU.marker(MK.hash, MK.pos, MK.scale, MK.color[1], MK.color[2], MK.color[3], MK.color[4])
        end
    end,
    onClose = function() MK.on = false; promptStop() end,
})
