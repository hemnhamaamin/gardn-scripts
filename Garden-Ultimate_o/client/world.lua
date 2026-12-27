-- ============================================================================
--  Garden Ultimate · Mundo salvo
--  Aplica para TODOS os jogadores o que foi salvo como "ativo no mundo":
--  vegetação, props escondidos, partículas pintadas, props e luzes.
--  Só carrega perto do jogador.
-- ============================================================================
local N = Citizen.InvokeNative
World = { records = {}, active = {}, muted = {}, lights = {} }

local W = Config.World or {}
local STREAM = W.StreamDistance or 150.0
local VEGDIST = W.VegDistance or 250.0

local function vec(t) return vector3(tonumber(t.x) or 0.0, tonumber(t.y) or 0.0, tonumber(t.z) or 0.0) end

-- centro de um registro (para medir distância)
local function centerOf(rec)
    local d = rec.data or {}
    if d.center then return vec(d.center) end
    local list = d.items or d.points
    if type(list) == "table" and #list > 0 then
        local s = vector3(0.0, 0.0, 0.0)
        for _, p in ipairs(list) do s = s + vec(p) end
        return s / #list
    end
    return nil
end

-- raio de um registro (tamanho da área)
local function radiusOf(rec, c)
    local d = rec.data or {}
    local r = tonumber(d.radius) or 0.0
    local list = d.items or d.points
    if type(list) == "table" and c then
        for _, p in ipairs(list) do r = math.max(r, #(vec(p) - c)) end
    end
    if d.width then r = math.max(r, math.sqrt((tonumber(d.width) or 0) ^ 2 + (tonumber(d.length) or 0) ^ 2) / 2) end
    return r
end

-- --------------------------------------------------------------------------
-- Criar / remover cada tipo
-- --------------------------------------------------------------------------
local Kinds = {}

-- Vegetação ---------------------------------------------------------------
function World.vegAdd(d)
    local flags = math.tointeger(tonumber(d.flags) or 511) or 511
    local modType = math.tointeger(tonumber(d.modType) or 1) or 1
    local c = vec(d.center)
    if d.shape == "box" then
        local h = tonumber(d.height) or 4.0
        local vol = CreateVolumeBox(c.x, c.y, c.z + h / 2 - 1.0, 0.0, 0.0, (tonumber(d.heading) or 0.0) + 0.0,
            (tonumber(d.width) or 4.0) + 0.0, (tonumber(d.length) or 4.0) + 0.0, h + 0.0)
        local veg = N(0xBD3324281E8B9933, vol, modType, flags, 0) -- _ADD_VEG_MODIFIER_ZONE
        return { veg = veg, vol = vol }
    end
    local veg = N(0xFA50F79257745E74, c.x, c.y, c.z, (tonumber(d.radius) or 5.0) + 0.0, modType, flags, 0) -- ADD_VEG_MODIFIER_SPHERE
    return { veg = veg }
end

function World.vegRemove(h)
    if not h then return end
    if h.veg then N(0x9CF1836C03FB67A2, Citizen.PointerValueIntInitialized(h.veg), 0) end -- REMOVE_VEG_MODIFIER_SPHERE
    if h.vol then DeleteVolume(h.vol) end
end

Kinds.veg = {
    dist = VEGDIST,
    add = function(rec) return World.vegAdd(rec.data) end,
    remove = World.vegRemove,
}

-- Props do mapa escondidos ---------------------------------------------------
Kinds.hide = {
    add = function(rec)
        local list = {}
        for _, it in ipairs(rec.data.items or {}) do
            local p = vec(it)
            local model = math.tointeger(tonumber(it.model)) or GetHashKey(tostring(it.model))
            local r = (tonumber(it.radius) or 1.0) + 0.0
            CreateModelHide(p.x, p.y, p.z, r, model, true)
            local obj = GetClosestObjectOfType(p.x, p.y, p.z, r, model, false, false, false)
            if obj ~= 0 then GU.deleteEntity(obj) end
            list[#list + 1] = { p = p, r = r, model = model }
        end
        return list
    end,
    remove = function(list)
        for _, it in ipairs(list or {}) do
            RemoveModelHide(it.p.x, it.p.y, it.p.z, it.r, it.model, false)
        end
    end,
}

-- Partículas pintadas ---------------------------------------------------------
function World.ptfxAdd(d)
    local out = {}
    for _, it in ipairs(d.items or {}) do
        local item = {}
        for k, v in pairs(it) do item[k] = v end
        item.dict, item.name = it.dict or d.dict, it.name or d.name
        local h = GU.ptfxSpawn(item)
        if h and h.fx and h.fx ~= 0 then out[#out + 1] = h end
    end
    return out
end

function World.ptfxRemove(list)
    for _, h in ipairs(list or {}) do GU.ptfxKill(h) end
end

Kinds.ptfx = { add = function(rec) return World.ptfxAdd(rec.data) end, remove = World.ptfxRemove }

-- Props -------------------------------------------------------------------
function World.propsAdd(d)
    local out = {}
    for _, it in ipairs(d.items or {}) do
        local model = GU.loadModel(it.model)
        if model then
            local obj = CreateObjectNoOffset(model, it.x + 0.0, it.y + 0.0, it.z + 0.0, false, false, false, false)
            SetEntityRotation(obj, (tonumber(it.rx) or 0.0) + 0.0, (tonumber(it.ry) or 0.0) + 0.0, (tonumber(it.rz) or 0.0) + 0.0, 2, true)
            FreezeEntityPosition(obj, it.frozen ~= false)
            if it.collision == false then SetEntityCollision(obj, false, false) end
            if it.light then GU.applyPropLight(obj, it.light) end
            SetModelAsNoLongerNeeded(model)
            out[#out + 1] = obj
        end
    end
    return out
end

function World.propsRemove(list)
    for _, obj in ipairs(list or {}) do
        if DoesEntityExist(obj) then SetEntityAsMissionEntity(obj, true, true); DeleteEntity(obj) end
    end
end

Kinds.props = { add = function(rec) return World.propsAdd(rec.data) end, remove = World.propsRemove }

-- Luzes (desenhadas todo frame enquanto perto) -------------------------------
Kinds.lights = {
    add = function(rec) return true end,
    remove = function() end,
}

-- --------------------------------------------------------------------------
-- Gerência
-- --------------------------------------------------------------------------
local function deactivate(id)
    local a = World.active[id]
    if not a then return end
    local k = Kinds[a.kind]
    if k then pcall(k.remove, a.handle) end
    World.active[id] = nil
end

local function activate(rec)
    local k = Kinds[rec.kind]
    if not k then return end
    local ok, handle = pcall(k.add, rec)
    if ok then World.active[rec.id] = { kind = rec.kind, handle = handle } end
end

local function setRecord(rec)
    if not rec or not rec.id then return end
    deactivate(rec.id)
    if rec.live then
        rec.center = centerOf(rec)
        rec.reach = radiusOf(rec, rec.center)
        World.records[rec.id] = rec
    else
        World.records[rec.id] = nil
    end
end

RegisterNetEvent("gu:world:set", function(list)
    for id in pairs(World.active) do deactivate(id) end
    World.records = {}
    for _, rec in ipairs(list or {}) do setRecord(rec) end
end)

RegisterNetEvent("gu:world:update", function(rec) setRecord(rec) end)

RegisterNetEvent("gu:world:remove", function(id)
    id = tonumber(id)
    deactivate(id)
    World.records[id] = nil
end)

-- Enquanto a ferramenta edita um registro, a cópia salva fica escondida
function World.mute(id, on)
    id = tonumber(id)
    if not id then return end
    World.muted[id] = on and true or nil
    if on then deactivate(id) end
end

GU.cb("world:mute", function(d)
    World.mute(d.id, d.on)
    return { ok = true }
end)

GU.cb("world:list", function()
    local out = {}
    for id, r in pairs(World.records) do out[#out + 1] = { id = id, kind = r.kind, name = r.name, active = World.active[id] ~= nil } end
    return { ok = true, list = out }
end)

-- Laço de distância
CreateThread(function()
    Wait(2000)
    TriggerServerEvent("gu:world:request")
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        if GU.freecam then pc = GU.freecam.pos end
        local lights = {}
        for id, rec in pairs(World.records) do
            local k = Kinds[rec.kind]
            -- luz silenciada só enquanto o painel está aberto (o editor desenha a dele); fechou, a do mundo volta
            -- muted lights only while the panel is open (the editor draws its own); closed, the world copy is back
            local muted = World.muted[id] and (GU.open or rec.kind ~= "lights")
            if k and rec.center and not muted then
                local dist = #(pc - rec.center) - (rec.reach or 0.0)
                local near = dist <= (k.dist or STREAM)
                if near and not World.active[id] then activate(rec)
                elseif not near and World.active[id] then deactivate(id) end
                if near and rec.kind == "lights" then
                    for _, l in ipairs(rec.data.items or {}) do lights[#lights + 1] = l end
                end
            elseif World.active[id] then
                deactivate(id)
            end
        end
        World.lights = lights
        Wait(W.CheckInterval or 1000)
    end
end)

-- luzes precisam ser desenhadas a cada frame
CreateThread(function()
    while true do
        local list = World.lights
        if #list > 0 then
            for i = 1, #list do
                local l = list[i]
                DrawLightWithRange(l.x + 0.0, l.y + 0.0, l.z + 0.0, math.tointeger(l.r) or 255, math.tointeger(l.g) or 200, math.tointeger(l.b) or 150,
                    (tonumber(l.range) or 6.0) + 0.0, (tonumber(l.intensity) or 3.0) + 0.0)
            end
            Wait(0)
        else
            Wait(500)
        end
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then return end
    for id in pairs(World.active) do deactivate(id) end
end)


-- ============================================================================
-- Garden Studios · luzes ficam no mundo para todos
--   Depois de salvar (Ativo no mundo), cada mudança nas luzes atualiza o registro sozinha.
--   Fechou o painel com luzes que nunca foram salvas: salva sozinho como "Luzes" ativo no mundo.
--   Lights stay in the world for everyone: edits to a saved live set update it automatically;
--   closing the panel with never-saved lights auto-saves them as a live record.
-- ============================================================================
local LV = { due = 0, busy = false }
local function editedLights()
    if GU._lightAuto and World.records[GU._lightAuto] then return GU._lightAuto end
    for id in pairs(World.muted) do
        local r = World.records[id]
        if r and r.kind == "lights" then return id end
    end
    return nil
end
local function pushLights(id)
    local list = GU._lightsList or {}
    local r = World.records[id]
    if not r or #list == 0 then return end
    local res = GU.server("save", { id = id, kind = "lights", name = r.name, data = { items = list, center = list[1] }, live = true })
    if res and res.ok and res.record then setRecord(res.record) end
end
function GU.lightsChanged() LV.due = GetGameTimer() + 1200 end
CreateThread(function()
    while true do
        Wait(400)
        if LV.due > 0 and GetGameTimer() >= LV.due and not LV.busy then
            LV.due = 0
            local id = editedLights()
            if id and World.records[id] and World.records[id].live then LV.busy = true pcall(pushLights, id) LV.busy = false end
        end
    end
end)
function GU.lightsOnClose()
    local list = GU._lightsList or {}
    if #list == 0 then return end
    local id = editedLights()
    if id then
        LV.due = 0
        if World.records[id] and World.records[id].live then pushLights(id) end
        return
    end
    local res = GU.server("save", { kind = "lights", name = "Luzes (auto)", data = { items = list, center = list[1] }, live = true })
    if res and res.ok and res.record then
        setRecord(res.record)
        World.muted[res.record.id] = true   -- volta a abrir: o editor desenha as dele / reopened: the editor draws its own
        GU._lightAuto = res.record.id
        GU.notify("Luzes salvas no mundo (todos veem).")
    end
end


-- ============================================================================
-- Garden Studios · IMAPs / IPLs fixos para todos
--   Registros "imap" valem para o mapa inteiro (sem distância) e são forçados
--   de tempos em tempos, para vencer outros scripts que ligam o IPL de volta.
--   "imap" records apply map-wide (no distance) and are re-forced periodically
--   to beat other scripts that turn the IPL back on.
-- ============================================================================
local function imapHash(rec)
    local d = rec and rec.data
    if type(d) ~= "table" or not d.hash then return nil end
    return tonumber((tostring(d.hash):gsub("^0[xX]", "")), 16)
end

function World.applyImaps()
    for _, rec in pairs(World.records) do
        if rec.kind == "imap" then
            local h = imapHash(rec)
            if h then
                local st = IsImapActive(h)
                local on = st == 1 or st == true
                if rec.data.on and not on then RequestImap(h)
                elseif not rec.data.on and on then RemoveImap(h) end
            end
        end
    end
end

AddEventHandler("gu:world:imapsChanged", function() World.applyImaps() end)
RegisterNetEvent("gu:world:set", function() Wait(0) World.applyImaps() end)
RegisterNetEvent("gu:world:update", function(rec) if rec and rec.kind == "imap" then Wait(0) World.applyImaps() end end)

CreateThread(function()
    local every = math.max(500, tonumber((Config.Imaps or {}).Interval) or 2000)
    while true do
        Wait(every)
        World.applyImaps()
    end
end)
