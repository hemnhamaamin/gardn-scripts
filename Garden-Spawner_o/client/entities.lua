-- ============================================================================
--  Garden Spawner · entidades do projeto (criar, apagar, salvar, carregar)
-- ============================================================================
local U, S = GS.U, GS.S
local E = {}
GS.E = E

local KIND_BY_TYPE = { [1] = 'ped', [2] = 'vehicle', [3] = 'object' }

function E.newUid()
    local id = S.nextUid
    S.nextUid = S.nextUid + 1
    return id
end

function E.kindOfEntity(ent)
    return KIND_BY_TYPE[GetEntityType(ent)] or 'object'
end

function E.handle(uid)
    local h = S.handles[uid]
    if h and h ~= 0 then return h end
    return nil
end

function E.exists(uid)
    local h = E.handle(uid)
    if not h then return false end
    local rec = S.db[uid]
    if rec and rec.kind == 'pickup' then return true end
    return DoesEntityExist(h)
end

local function canSpawnMore()
    local max = Config.MaxEntities
    if S.guest then max = (S.guestRules or {}).MaxEntities or 40 end
    if S.noLimit or not max or max <= 0 then return true end
    return GS.count() < max
end

local function register(uid, ent)
    S.handles[uid] = ent
    if ent and ent ~= 0 then S.byHandle[ent] = uid end
end

local function unregister(uid)
    local h = S.handles[uid]
    if h then S.byHandle[h] = nil end
    S.handles[uid] = nil
end

-- ---------------------------------------------------------------------------
-- Aplicar propriedades de um registro na entidade
-- ---------------------------------------------------------------------------
function E.applyTransform(uid)
    local rec, ent = S.db[uid], E.handle(uid)
    if not rec or not ent then return end
    if rec.kind == 'pickup' then return end
    if rec.attach then return E.applyAttach(uid) end
    U.requestControl(ent)
    SetEntityCoordsNoOffset(ent, rec.pos.x + 0.0, rec.pos.y + 0.0, rec.pos.z + 0.0)
    SetEntityRotation(ent, rec.rot.x + 0.0, rec.rot.y + 0.0, rec.rot.z + 0.0, 2)
end

function E.readTransform(uid)
    local rec, ent = S.db[uid], E.handle(uid)
    if not rec or not ent or rec.kind == 'pickup' then return end
    if not DoesEntityExist(ent) then return end
    local p = GetEntityCoords(ent)
    local r = GetEntityRotation(ent, 2)
    rec.pos = { x = p.x, y = p.y, z = p.z }
    rec.rot = { x = r.x, y = r.y, z = r.z }
end

function E.applyAttach(uid)
    local rec, ent = S.db[uid], E.handle(uid)
    if not rec or not ent or not rec.attach then return end
    local a = rec.attach
    local target
    if a.to == -1 then target = PlayerPedId() else target = E.handle(a.to) end
    if not target or not DoesEntityExist(target) then return end
    local bone = 0
    if a.bone and a.bone ~= '' then
        bone = GetEntityBoneIndexByName(target, a.bone)
        if bone < 0 then bone = 0 end
    end
    local o, r = a.off or {}, a.rot or {}
    U.requestControl(ent)
    AttachEntityToEntity(ent, target, bone, (o.x or 0) + 0.0, (o.y or 0) + 0.0, (o.z or 0) + 0.0,
        (r.x or 0) + 0.0, (r.y or 0) + 0.0, (r.z or 0) + 0.0, false, a.soft and true or false,
        a.collision ~= false, false, 0, a.fixedRot ~= false, false, false)
end

function E.detach(uid)
    local rec, ent = S.db[uid], E.handle(uid)
    if not rec or not ent then return end
    rec.attach = nil
    DetachEntity(ent, true, true)
    E.readTransform(uid)
end

local function playAnim(ped, anim)
    if not anim or not anim.dict or not anim.name then return false end
    if not DoesAnimDictExist(anim.dict) then return false end
    RequestAnimDict(anim.dict)
    local limit = GetGameTimer() + 3000
    while not HasAnimDictLoaded(anim.dict) do
        if GetGameTimer() > limit then return false end
        Wait(0)
    end
    TaskPlayAnim(ped, anim.dict, anim.name, 1.0, 1.0, -1, tonumber(anim.flag) or 1, 0.0, false, false, false, '', false)
    RemoveAnimDict(anim.dict)
    return true
end
E.playAnim = playAnim

function E.applyPedTasks(uid)
    local rec, ped = S.db[uid], E.handle(uid)
    if not rec or not ped or rec.kind ~= 'ped' or not rec.ped then return end
    local p = rec.ped
    if p.scenario and p.scenario ~= '' then
        TaskStartScenarioInPlace(ped, GetHashKey(p.scenario), -1)
    elseif p.anim then
        playAnim(ped, p.anim)
    end
end

function E.applyProps(uid)
    local rec, ent = S.db[uid], E.handle(uid)
    if not rec or not ent or rec.kind == 'pickup' then return end
    if not DoesEntityExist(ent) then return end
    U.requestControl(ent)

    local layerVisible = GS.isLayerVisible(rec.layer)
    FreezeEntityPosition(ent, rec.frozen ~= false)
    local col = rec.collision ~= false and layerVisible
    SetEntityCollision(ent, col, col)
    SetEntityVisible(ent, rec.visible ~= false and layerVisible)

    if rec.kind == 'object' and rec.lights then
        local l = rec.lights
        if l.intensity then U.setLightsIntensity(ent, l.intensity) end
        if l.color then U.setLightsColor(ent, l.color.r or 255, l.color.g or 255, l.color.b or 255) end
        if l.type then U.setLightsType(ent, l.type) end
    end
    if rec.kind == 'object' and GS.noLeakApply then GS.noLeakApply(ent, rec.lights) end

    if rec.kind == 'ped' then
        local p = rec.ped or {}
        if p.outfit and p.outfit >= 0 then SetPedOutfitPreset(ent, p.outfit, false) end
        SetBlockingOfNonTemporaryEvents(ent, p.block and true or false)
        SetEntityInvincible(ent, p.invincible and true or false)
        if p.scale and p.scale ~= 1.0 then SetPedScale(ent, p.scale + 0.0) end
        if p.walk and p.walk.base then U.setWalkStyle(ent, p.walk.base, p.walk.style or 'default') end
    end

    if rec.attach then E.applyAttach(uid) end
end

-- ---------------------------------------------------------------------------
-- Criar a entidade de um registro
-- ---------------------------------------------------------------------------
local function spawnObject(rec, net)
    if not U.loadModel(rec.model) then return nil end
    local p, r = rec.pos, rec.rot
    local ent = U.createObject(rec.model, p.x, p.y, p.z, net, true)
    if not ent and net then
        -- alguns modelos do mapa não podem ser criados em rede: cria só local e avisa
        ent = U.createObject(rec.model, p.x, p.y, p.z, false, true)
        if ent then GS.toast('t_local_only', 'info', { n = rec.name or tostring(rec.model) }) end
    end
    SetModelAsNoLongerNeeded(rec.model)
    if not ent then return nil end
    SetEntityRotation(ent, r.x + 0.0, r.y + 0.0, r.z + 0.0, 2)
    return ent
end

local function spawnPed(rec, net)
    if not U.loadModel(rec.model) then return nil end
    local p, r = rec.pos, rec.rot
    local ped = U.createPed(rec.model, p.x, p.y, p.z, r.z, net)
    SetModelAsNoLongerNeeded(rec.model)
    if not ped or ped == 0 then return nil end
    SetEntityRotation(ped, r.x + 0.0, r.y + 0.0, r.z + 0.0, 2)
    rec.ped = rec.ped or { outfit = -1 }
    if not rec.ped.outfit or rec.ped.outfit < 0 then
        U.randomOutfit(ped)
    else
        SetPedOutfitPreset(ped, rec.ped.outfit, false)
    end
    for _, w in ipairs(rec.ped.weapons or {}) do U.giveWeapon(ped, GetHashKey(w)) end
    return ped
end

local function spawnVehicle(rec, net)
    if not U.loadModel(rec.model) then return nil end
    local p, r = rec.pos, rec.rot
    local veh = CreateVehicle(rec.model, p.x + 0.0, p.y + 0.0, p.z + 0.0, r.z + 0.0, net, false)
    SetModelAsNoLongerNeeded(rec.model)
    if not veh or veh == 0 then return nil end
    SetEntityRotation(veh, r.x + 0.0, r.y + 0.0, r.z + 0.0, 2)
    return veh
end

local function spawnPickup(rec)
    if not U.isPickupTypeValid(rec.model) then return nil end
    local p = rec.pos
    local pk = CreatePickup(rec.model, p.x + 0.0, p.y + 0.0, p.z + 0.0, 0, 0, false, 0, 0, 0.0, 0)
    if not pk or pk == 0 then return nil end
    return pk
end

-- Cria a entidade de um registro já existente em S.db (mantém o uid)
function E.spawn(uid)
    local rec = S.db[uid]
    if not rec then return nil end
    local net = Config.Networked and true or false
    if S.guest and not (S.guestRules or {}).Networked then net = false end
    local ent
    if rec.kind == 'ped' then ent = spawnPed(rec, net)
    elseif rec.kind == 'vehicle' then ent = spawnVehicle(rec, net)
    elseif rec.kind == 'pickup' then ent = spawnPickup(rec)
    else ent = spawnObject(rec, net) end
    if not ent then return nil end
    register(uid, ent)
    -- marca de quem é (os outros staffs não apagam/pegam sem querer o que você colocou)
    if rec.kind ~= 'pickup' and NetworkGetEntityIsNetworked(ent) then
        pcall(function()
            -- o dono não muda para outro jogador perto (senão o gizmo de quem criou para de mexer)
            local nid = NetworkGetNetworkIdFromEntity(ent)
            SetNetworkIdExistsOnAllMachines(nid, true)
            SetNetworkIdCanMigrate(nid, false)
            Entity(ent).state:set('gsOwner', { s = GetPlayerServerId(PlayerId()), n = GetPlayerName(PlayerId()) }, true)
        end)
    end
    E.applyProps(uid)
    if rec.kind == 'ped' then E.applyPedTasks(uid) end
    return ent
end

-- Novo registro + entidade. Devolve o uid (ou nil)
function E.create(kind, model, name, pos, rot, extra)
    if not canSpawnMore() then
        GS.toast('t_limit', 'err')
        return nil
    end
    local uid = E.newUid()
    local rec = {
        uid = uid,
        kind = kind or 'object',
        model = U.hash(model),
        name = name,
        pos = { x = pos.x + 0.0, y = pos.y + 0.0, z = pos.z + 0.0 },
        rot = { x = (rot and rot.x or 0.0) + 0.0, y = (rot and rot.y or 0.0) + 0.0, z = (rot and rot.z or 0.0) + 0.0 },
        frozen = true,
        collision = true,
        visible = true,
        layer = S.activeLayer,
    }
    if kind == 'ped' then rec.frozen = false; rec.ped = { outfit = -1 } end
    if kind == 'vehicle' then rec.frozen = false end
    if extra then for k, v in pairs(extra) do rec[k] = U.deepcopy(v) end end
    if not rec.layer or not GS.layerById(rec.layer) then rec.layer = S.activeLayer end
    S.db[uid] = rec
    if not E.spawn(uid) then
        S.db[uid] = nil
        return nil
    end
    S.order[#S.order + 1] = uid
    E.readTransform(uid)
    GS.markDb()
    return uid
end

-- Recria um registro salvo (undo / carregar). snap.uid é mantido se estiver livre
function E.restore(snap, keepUid)
    local rec = U.deepcopy(snap)
    rec.handle = nil
    if not keepUid or not rec.uid or S.db[rec.uid] then rec.uid = E.newUid() end
    if rec.uid >= S.nextUid then S.nextUid = rec.uid + 1 end
    if not rec.layer or not GS.layerById(rec.layer) then rec.layer = S.activeLayer end
    rec.model = U.hash(rec.model)
    S.db[rec.uid] = rec
    if not E.spawn(rec.uid) then
        S.db[rec.uid] = nil
        return nil
    end
    S.order[#S.order + 1] = rec.uid
    GS.markDb()
    return rec.uid
end

function E.snapshot(uid)
    if not S.db[uid] then return nil end
    E.readTransform(uid)
    local s = U.deepcopy(S.db[uid])
    return s
end

-- Apaga a entidade e o registro. Devolve o snapshot (para desfazer)
function E.remove(uid)
    local rec = S.db[uid]
    if not rec then return nil end
    local snap = E.snapshot(uid)
    local ent = E.handle(uid)
    if ent then
        if rec.kind == 'pickup' then
            RemovePickup(ent)
        elseif DoesEntityExist(ent) then
            U.requestControl(ent)
            SetEntityAsMissionEntity(ent, true, true)
            DeleteEntity(ent)
        end
    end
    -- quem estava preso nele fica solto
    for ouid, o in pairs(S.db) do
        if o.attach and o.attach.to == uid then E.detach(ouid) end
    end
    unregister(uid)
    S.db[uid] = nil
    for i = #S.order, 1, -1 do
        if S.order[i] == uid then table.remove(S.order, i) break end
    end
    GS.selRemove(uid)
    GS.markDb()
    return snap
end

-- Troca o modelo mantendo posição, rotação e propriedades
function E.swapModel(uid, kind, model, name)
    local rec = S.db[uid]
    if not rec then return false end
    local before = E.snapshot(uid)
    local newRec = U.deepcopy(before)
    newRec.model = U.hash(model)
    newRec.name = name
    newRec.kind = kind or rec.kind
    if not U.loadModel(newRec.model) and newRec.kind ~= 'pickup' then return false end
    E.remove(uid)
    local nuid = E.restore(newRec, true)
    if not nuid then
        E.restore(before, true)
        return false
    end
    return true, before, E.snapshot(nuid)
end

-- ---------------------------------------------------------------------------
-- Propsets: viram objetos comuns do projeto
-- ---------------------------------------------------------------------------
function E.spawnPropset(name, pos, heading)
    local h = U.hash(name)
    U.requestPropset(h)
    local limit = GetGameTimer() + 5000
    while not U.hasPropsetLoaded(h) do
        if GetGameTimer() > limit then return {} end
        Wait(0)
    end
    local ps = U.createPropset(h, pos.x, pos.y, pos.z, heading or 0.0)
    U.releasePropset(h)
    if not ps or ps == 0 then return {} end
    local waited = 0
    while not U.propsetLoaded(ps) and waited < 1500 do
        Wait(100)
        waited = waited + 100
    end
    local itemset = CreateItemset(true)
    local size = U.propsetEntities(ps, itemset) or 0
    local uids = {}
    for i = 0, size - 1 do
        local ent = GetIndexedItemInItemset(i, itemset)
        if ent and ent ~= 0 and DoesEntityExist(ent) then
            local p, r = GetEntityCoords(ent), GetEntityRotation(ent, 2)
            local uid = E.create('object', GetEntityModel(ent), nil, p, r)
            if uid then uids[#uids + 1] = uid end
        end
    end
    if IsItemsetValid(itemset) then DestroyItemset(itemset) end
    U.deletePropset(ps)
    return uids
end

-- ---------------------------------------------------------------------------
-- Objetos do mapa apagados (ficam apagados enquanto o projeto estiver aberto)
-- ---------------------------------------------------------------------------
function E.deleteWorldEntity(ent)
    if not ent or ent == 0 or not DoesEntityExist(ent) then return nil end
    if S.byHandle[ent] then return nil end
    if IsEntityAPed(ent) and IsPedAPlayer(ent) then return nil end
    -- objeto de outro staff ou de um mapa ao vivo: não apaga como se fosse do jogo
    local other = GS.isForeign and GS.isForeign(ent)
    if other then GS.toast('t_foreign', 'err', { n = other }) return nil end
    if GS.liveOf and GS.liveOf(ent) then GS.toast('t_is_live', 'err') return nil end
    local p = GetEntityCoords(ent)
    local d = { model = GetEntityModel(ent), x = p.x, y = p.y, z = p.z }
    S.deleted[#S.deleted + 1] = d
    U.requestControl(ent)
    SetEntityAsMissionEntity(ent, true, true)
    DeleteEntity(ent)
    GS.markDb()
    return d
end

function E.applyWorldDeletions(maxDist)
    if #S.deleted == 0 then return end
    local me = GetEntityCoords(PlayerPedId())
    local camP = S.open and S.camPos or me
    for _, d in ipairs(S.deleted) do
        local dp = vector3(d.x + 0.0, d.y + 0.0, d.z + 0.0)
        if not maxDist or #(dp - camP) < maxDist or #(dp - me) < maxDist then
            local h = GetClosestObjectOfType(dp.x, dp.y, dp.z, 1.0, d.model, false, false, false)
            if h and h ~= 0 and not S.byHandle[h] and not (GS.isProtected and GS.isProtected(h)) then
                SetEntityAsMissionEntity(h, true, true)
                DeleteEntity(h)
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Projeto inteiro
-- ---------------------------------------------------------------------------
local function isMapLayer(id) return type(id) == 'string' and id:sub(1, 4) == 'map_' end

function E.serialize(uids)
    local list = {}
    local src = uids or S.order
    for _, uid in ipairs(src) do
        -- o projeto não leva as camadas de mapa ao vivo em edição (elas são salvas no próprio mapa)
        if uids or not (S.db[uid] and isMapLayer(S.db[uid].layer)) then
            local s = E.snapshot(uid)
            if s then list[#list + 1] = s end
        end
    end
    local layers = {}
    for _, l in ipairs(S.layers) do
        if uids or not isMapLayer(l.id) then layers[#layers + 1] = U.deepcopy(l) end
    end
    return {
        format = 'garden-spawner',
        version = 5,
        name = S.projectName,
        layers = layers,
        activeLayer = isMapLayer(S.activeLayer) and 'default' or S.activeLayer,
        entities = list,
        deleted = uids and {} or U.deepcopy(S.deleted),
    }
end

function E.clearAll()
    local all = {}
    for _, uid in ipairs(S.order) do all[#all + 1] = uid end
    for _, uid in ipairs(all) do E.remove(uid) end
    S.deleted = {}
    GS.selClear()
    GS.markDb()
end

-- Carrega uma lista de registros. Devolve a lista de novos uids
-- offset/yaw: desloca/gira tudo em volta de pivot (para "carregar no cursor")
function E.loadRecords(list, opts)
    opts = opts or {}
    local map, created = {}, {}
    local pivot = opts.pivot and U.fromT(opts.pivot) or nil
    local target = opts.target and U.fromT(opts.target) or nil
    local yaw = opts.yaw or 0.0
    local zAxis = vector3(0.0, 0.0, 1.0)

    for i, rec in ipairs(list) do
        local r = U.deepcopy(rec)
        if pivot and target then
            local off = U.fromT(r.pos) - pivot
            if yaw ~= 0.0 then off = U.rotateAxis(off, zAxis, yaw) end
            local np = target + off
            r.pos = { x = np.x, y = np.y, z = np.z }
            if yaw ~= 0.0 then
                local nr = U.rotateEuler(U.fromT(r.rot), zAxis, yaw)
                r.rot = { x = nr.x, y = nr.y, z = nr.z }
            end
        end
        if opts.layer then r.layer = opts.layer end
        local oldUid = r.uid
        r.uid = nil
        local uid = E.restore(r, false)
        if uid then
            map[oldUid or ('i' .. i)] = uid
            created[#created + 1] = uid
        end
        if i % 25 == 0 then Wait(0) end
    end

    -- liga de novo os attachs com os uids novos
    for _, uid in ipairs(created) do
        local rec = S.db[uid]
        if rec and rec.attach then
            if rec.attach.to ~= -1 then
                rec.attach.to = map[rec.attach.to]
            end
            if rec.attach.to then E.applyAttach(uid) else rec.attach = nil end
        end
    end
    GS.markDb()
    return created
end

function E.loadProject(data, opts)
    opts = opts or {}
    if type(data) ~= 'table' then return {} end
    if opts.replace then
        E.clearAll()
        S.layers = { { id = 'default', name = 'Padrão', visible = true, locked = false } }
        S.activeLayer = 'default'
    end
    -- camadas do arquivo
    for _, l in ipairs(data.layers or {}) do
        if l.id and not GS.layerById(l.id) then
            S.layers[#S.layers + 1] = { id = l.id, name = l.name or l.id, visible = l.visible ~= false, locked = l.locked and true or false }
        end
    end
    if opts.replace and data.activeLayer and GS.layerById(data.activeLayer) then S.activeLayer = data.activeLayer end
    if opts.replace and data.name then S.projectName = data.name end

    for _, d in ipairs(data.deleted or {}) do
        if d.model and d.x then S.deleted[#S.deleted + 1] = { model = U.hash(d.model), x = d.x + 0.0, y = d.y + 0.0, z = d.z + 0.0 } end
    end
    E.applyWorldDeletions(nil)
    local created = E.loadRecords(data.entities or {}, opts)
    if opts.replace then S.dirty = false end
    return created
end
