-- ============================================================================
--  Garden Spawner · ferramentas do editor
--  seleção, gizmo, colocar (fantasma), conta-gotas, medir, preencher área,
--  alinhar / distribuir / espelhar / array, kits, área de transferência
-- ============================================================================
local U, S, E, H = GS.U, GS.S, GS.E, GS.H
local Z = vector3(0.0, 0.0, 1.0)

-- ===========================================================================
-- Seleção
-- ===========================================================================
function GS.selectable(uid)
    local rec = S.db[uid]
    if not rec then return false end
    -- item invisível (olhinho) não seleciona nem move / hidden item can't be selected or moved
    return rec.visible ~= false and GS.isLayerVisible(rec.layer) and not GS.isLayerLocked(rec.layer)
end

function GS.selClear()
    S.sel, S.selSet, S.active = {}, {}, nil
    GS.markSel()
end

function GS.selAdd(uid, makeActive)
    if not S.db[uid] then return end
    if not S.selSet[uid] then
        S.selSet[uid] = true
        S.sel[#S.sel + 1] = uid
    end
    if makeActive ~= false then S.active = uid end
    GS.markSel()
end

function GS.selRemove(uid)
    if not S.selSet[uid] then return end
    S.selSet[uid] = nil
    for i = #S.sel, 1, -1 do
        if S.sel[i] == uid then table.remove(S.sel, i) end
    end
    if S.active == uid then S.active = S.sel[#S.sel] end
    GS.markSel()
end

function GS.selToggle(uid)
    if S.selSet[uid] then GS.selRemove(uid) else GS.selAdd(uid) end
end

function GS.selSetList(list, add)
    if not add then S.sel, S.selSet, S.active = {}, {}, nil end
    for _, uid in ipairs(list) do
        if GS.selectable(uid) then GS.selAdd(uid) end
    end
    GS.markSel()
end

function GS.selAll()
    local list = {}
    for _, uid in ipairs(S.order) do if GS.selectable(uid) then list[#list + 1] = uid end end
    GS.selSetList(list, false)
end

-- uids selecionados que podem ser movidos pelo gizmo (os presos em outro andam junto com o pai)
function GS.movableSelection()
    local out = {}
    for _, uid in ipairs(S.sel) do
        local rec = S.db[uid]
        if rec and rec.visible ~= false and not rec.attach and rec.kind ~= 'pickup' and E.exists(uid) then out[#out + 1] = uid end
    end
    return out
end

-- Pivô da seleção. mode: median | active | bounds (centro da caixa + raio)
function GS.selectionPivot(mode, uids)
    uids = uids or S.sel
    if #uids == 0 then return nil end
    if mode == 'active' and S.active and S.db[S.active] then
        E.readTransform(S.active)
        return U.fromT(S.db[S.active].pos), 0.0
    end
    local sum, n = vector3(0.0, 0.0, 0.0), 0
    local mn, mx
    for _, uid in ipairs(uids) do
        local rec = S.db[uid]
        if rec then
            E.readTransform(uid)
            local p = U.fromT(rec.pos)
            sum = sum + p
            n = n + 1
            if mode == 'bounds' then
                local dmn, dmx = U.dims(rec.model)
                local r = math.max(#dmn, #dmx)
                local a, b = p - vector3(r, r, r), p + vector3(r, r, r)
                if not mn then mn, mx = a, b else
                    mn = vector3(math.min(mn.x, a.x), math.min(mn.y, a.y), math.min(mn.z, a.z))
                    mx = vector3(math.max(mx.x, b.x), math.max(mx.y, b.y), math.max(mx.z, b.z))
                end
            end
        end
    end
    if n == 0 then return nil end
    if mode == 'bounds' and mn then
        local c = (mn + mx) / 2.0
        return c, #(mx - mn) / 2.0
    end
    return sum / n, 0.0
end

-- ===========================================================================
-- Mouse no mundo
-- ===========================================================================
function GS.cursorRay(nx, ny)
    return U.screenRay(S.camPos, vector3(S.camPitch, 0.0, S.camYaw), S.fov, S.aspect, nx, ny, S.fovHorizontal)
end

function GS.updateCursorHit()
    if not S.cursor.inside then
        S.hit.ok = false
        S.hoverEnt = 0
        return
    end
    local o, d = GS.cursorRay(S.cursor.x, S.cursor.y)
    local ok, pos, normal, ent = U.raycast(o, o + d * Config.PickDistance, PlayerPedId())
    S.hit.ok = ok
    if ok then
        S.hit.pos = pos
        S.hit.normal = (normal and #normal > 0.01) and U.norm(normal) or Z
        S.hit.ent = ent or 0
    else
        S.hit.ent = 0
    end
    S.hoverEnt = (ok and ent and ent ~= 0 and GetEntityType(ent) ~= 0) and ent or 0
end

-- Entidade do projeto mais perto de um ponto da tela (para objetos sem colisão)
local function nearestOnScreen(nx, ny, radius)
    local best, bestD = nil, radius or 0.025
    for _, uid in ipairs(S.order) do
        if GS.selectable(uid) then
            local ent = E.handle(uid)
            if ent and S.db[uid].kind ~= 'pickup' and DoesEntityExist(ent) then
                local p = GetEntityCoords(ent)
                if #(p - S.camPos) < Config.PickDistance then
                    local on, sx, sy = GetScreenCoordFromWorldCoord(p.x, p.y, p.z)
                    if on then
                        local d = math.sqrt((sx - nx) ^ 2 + ((sy - ny) / S.aspect) ^ 2)
                        if d < bestD then best, bestD = uid, d end
                    end
                end
            end
        end
    end
    return best
end

-- Devolve uid do projeto (ou nil) e a entidade do mundo embaixo do mouse
function GS.pickAt(nx, ny)
    local o, d = GS.cursorRay(nx, ny)
    local ok, _, _, ent = U.raycast(o, o + d * Config.PickDistance, PlayerPedId())
    if ok and ent and ent ~= 0 and GetEntityType(ent) ~= 0 then
        local uid = S.byHandle[ent]
        if uid and not GS.selectable(uid) then uid = nil end
        if uid then return uid, ent end
        local near = nearestOnScreen(nx, ny, 0.02)
        if near then return near, E.handle(near) end
        return nil, ent
    end
    local near = nearestOnScreen(nx, ny, 0.03)
    if near then return near, E.handle(near) end
    return nil, 0
end

function GS.boxSelect(x1, y1, x2, y2, add)
    local ax, bx = math.min(x1, x2), math.max(x1, x2)
    local ay, by = math.min(y1, y2), math.max(y1, y2)
    local list = {}
    for _, uid in ipairs(S.order) do
        if GS.selectable(uid) then
            local rec = S.db[uid]
            local p
            local ent = E.handle(uid)
            if ent and rec.kind ~= 'pickup' and DoesEntityExist(ent) then p = GetEntityCoords(ent) else p = U.fromT(rec.pos) end
            local on, sx, sy = GetScreenCoordFromWorldCoord(p.x, p.y, p.z)
            if on and sx >= ax and sx <= bx and sy >= ay and sy <= by then list[#list + 1] = uid end
        end
    end
    GS.selSetList(list, add)
    return #list
end

-- ===========================================================================
-- Gizmo (o cálculo do arraste é feito na interface; aqui só aplicamos)
-- ===========================================================================
function GS.gizmoBegin(data)
    local uids = GS.movableSelection()
    if #uids == 0 then return false end
    local g = { mode = data.mode, pivotMode = data.pivot or 'median', items = H.transformStart(uids), start = {} }
    for _, uid in ipairs(uids) do
        local ent = E.handle(uid)
        if ent and #uids <= 30 then U.requestControl(ent) elseif ent and NetworkGetEntityIsNetworked(ent) and not NetworkHasControlOfEntity(ent) then NetworkRequestControlOfEntity(ent) end
    end
    for _, uid in ipairs(uids) do
        local rec = S.db[uid]
        g.start[uid] = { pos = U.fromT(rec.pos), rot = U.fromT(rec.rot) }
    end
    g.pivot = GS.selectionPivot(g.pivotMode == 'active' and 'active' or 'median', uids)
    g.uids = uids
    S.gizmo = g
    return true
end

local function setTransform(uid, pos, rot)
    local rec, ent = S.db[uid], E.handle(uid)
    if not rec or not ent then return end
    rec.pos = { x = pos.x, y = pos.y, z = pos.z }
    rec.rot = { x = rot.x, y = rot.y, z = rot.z }
    if NetworkGetEntityIsNetworked(ent) and not NetworkHasControlOfEntity(ent) then NetworkRequestControlOfEntity(ent) end
    SetEntityCoordsNoOffset(ent, pos.x, pos.y, pos.z)
    SetEntityRotation(ent, rot.x, rot.y, rot.z, 2)
end

function GS.gizmoUpdate(data)
    local g = S.gizmo
    if not g then return end
    if data.mode == 'move' then
        local d = U.fromT(data.delta)
        for _, uid in ipairs(g.uids) do
            local st = g.start[uid]
            setTransform(uid, st.pos + d, st.rot)
        end
    elseif data.mode == 'rotate' then
        local axis = U.norm(U.fromT(data.axis))
        local ang = tonumber(data.angle) or 0.0
        for _, uid in ipairs(g.uids) do
            local st = g.start[uid]
            local rot = U.rotateEuler(st.rot, axis, ang)
            local pos = st.pos
            if g.pivotMode ~= 'individual' and g.pivot then
                pos = g.pivot + U.rotateAxis(st.pos - g.pivot, axis, ang)
            end
            setTransform(uid, pos, rot)
        end
    end
end

function GS.gizmoEnd()
    local g = S.gizmo
    if not g then return end
    for _, uid in ipairs(g.uids) do E.readTransform(uid) end
    H.transformEnd(g.items)
    S.gizmo = nil
    GS.markSel()
end

function GS.gizmoCancel()
    local g = S.gizmo
    if not g then return end
    for _, uid in ipairs(g.uids) do
        local st = g.start[uid]
        setTransform(uid, st.pos, st.rot)
    end
    S.gizmo = nil
    GS.markSel()
end

-- ===========================================================================
-- Colocar (fantasma que segue o mouse)
-- ===========================================================================
-- fantasma de propset: cria o conjunto inteiro transparente e guarda a posição de cada peça
-- propset ghost: spawns the whole set transparent and keeps each part's offset
local function ghostPropset(name)
    local h = U.hash(name)
    U.requestPropset(h)
    local limit = GetGameTimer() + 5000
    while not U.hasPropsetLoaded(h) do
        if GetGameTimer() > limit then return nil end
        Wait(0)
    end
    local o = S.camPos + vector3(0.0, 0.0, -60.0)
    local ps = U.createPropset(h, o.x, o.y, o.z, 0.0)
    U.releasePropset(h)
    if not ps or ps == 0 then return nil end
    local waited = 0
    while not U.propsetLoaded(ps) and waited < 2000 do Wait(50) waited = waited + 50 end
    local itemset = CreateItemset(true)
    local size = U.propsetEntities(ps, itemset) or 0
    local parts = {}
    local mn, mx = nil, nil
    for i = 0, size - 1 do
        local ent = GetIndexedItemInItemset(i, itemset)
        if ent and ent ~= 0 and DoesEntityExist(ent) then
            local p, r = GetEntityCoords(ent), GetEntityRotation(ent, 2)
            local off = p - o
            SetEntityAlpha(ent, 160, false)
            SetEntityCollision(ent, false, false)
            FreezeEntityPosition(ent, true)
            SetEntityInvincible(ent, true)
            parts[#parts + 1] = { ent = ent, off = off, rot = r }
            local bmn, bmx = U.dims(GetEntityModel(ent))
            local lo, hi = off + bmn, off + bmx
            mn = mn and vector3(math.min(mn.x, lo.x), math.min(mn.y, lo.y), math.min(mn.z, lo.z)) or lo
            mx = mx and vector3(math.max(mx.x, hi.x), math.max(mx.y, hi.y), math.max(mx.z, hi.z)) or hi
        end
    end
    if IsItemsetValid(itemset) then DestroyItemset(itemset) end
    if #parts == 0 then U.deletePropset(ps) return nil end
    return { ps = ps, parts = parts, mn = mn, mx = mx }
end
local function deletePropsetGhost(g)
    if not g then return end
    for _, pt in ipairs(g.parts or {}) do
        if pt.ent and DoesEntityExist(pt.ent) then SetEntityAsMissionEntity(pt.ent, true, true) DeleteEntity(pt.ent) end
    end
    if g.ps and g.ps ~= 0 then pcall(U.deletePropset, g.ps) end
end
-- move as peças do fantasma: pivô + giro / moves the ghost parts: pivot + yaw
local function movePropsetGhost(g, pos, yaw, visible)
    for _, pt in ipairs(g.parts) do
        if DoesEntityExist(pt.ent) then
            if visible then
                local p = pos + U.rotateAxis(pt.off, Z, yaw)
                local r = yaw ~= 0.0 and U.rotateEuler(pt.rot, Z, yaw) or pt.rot
                SetEntityCoordsNoOffset(pt.ent, p.x, p.y, p.z)
                SetEntityRotation(pt.ent, r.x, r.y, r.z, 2)
            end
            SetEntityVisible(pt.ent, visible)
        end
    end
end
function GS.isPropsetGhost(ent)
    for _, g in ipairs(S.place.ghosts or {}) do
        for _, pt in ipairs(g.parts or {}) do if pt.ent == ent then return true end end
    end
    for _, pt in ipairs((S.preview and S.preview.parts) or {}) do if pt.ent == ent then return true end end
    return false
end

local function deleteGhosts()
    for _, g in ipairs(S.place.ghosts) do
        if g.ent and g.ent ~= 0 and DoesEntityExist(g.ent) then
            SetEntityAsMissionEntity(g.ent, true, true)
            DeleteEntity(g.ent)
        end
        if g.parts then deletePropsetGhost(g) end
    end
    S.place.ghosts = {}
end
GS.deleteGhosts = deleteGhosts

local function makeGhost(kind, model)
    if kind == 'propset' or kind == 'pickup' then return 0 end
    if not U.loadModel(model) then return nil end
    local p = S.camPos + vector3(0.0, 0.0, -50.0)
    local ent
    -- veio como objeto mas é ped/veículo: cria do jeito certo / came as object but it is a ped/vehicle
    if kind == 'object' and IsModelAPed(model) then kind = 'ped' elseif kind == 'object' and IsModelAVehicle(model) then kind = 'vehicle' end
    if kind == 'ped' then
        ent = U.createPed(model, p.x, p.y, p.z, 0.0, false)
        if ent and ent ~= 0 then U.randomOutfit(ent) end
    elseif kind == 'vehicle' then
        local okV, v = pcall(CreateVehicle, model, p.x, p.y, p.z, 0.0, false, false)
        ent = okV and v or nil
    else
        ent = U.createObject(model, p.x, p.y, p.z, false, false)
    end
    SetModelAsNoLongerNeeded(model)
    if not ent or ent == 0 then return nil end
    SetEntityAlpha(ent, 160, false)
    SetEntityCollision(ent, false, false)
    FreezeEntityPosition(ent, true)
    SetEntityInvincible(ent, true)
    if kind == 'ped' then SetBlockingOfNonTemporaryEvents(ent, true) end
    return ent
end
GS.makeGhost = makeGhost

-- items: { {kind, model, name, off = {x,y,z}, rot = {x,y,z}, props = {...}} }
function GS.setPlace(items, source, label)
    if S.place.alignBackup then GS.restoreAlignBackup() end
    deleteGhosts()
    S.place.items = nil
    if not items or #items == 0 then
        if S.tool == 'place' then S.tool = 'select' end
        return true
    end
    local list = {}
    for _, it in ipairs(items) do
        local kind = it.kind or 'object'
        local model = U.hash(it.model or it.name)
        do
            local ghost = makeGhost(kind, model)
            local psg = kind == 'propset' and ghostPropset(it.name or it.model) or nil
            if ghost == nil and kind ~= 'propset' and kind ~= 'pickup' then
                if #items == 1 then return false, U.lastModelErr or 'not_found' end
            else
                list[#list + 1] = {
                    kind = kind, model = model, name = it.name,
                    off = U.fromT(it.off), rot = U.fromT(it.rot),
                    props = it.props,
                }
                S.place.ghosts[#S.place.ghosts + 1] = { ent = ghost, ps = psg and psg.ps, parts = psg and psg.parts }
            end
        end
    end
    if #list == 0 then return false, 'bad_model' end
    S.place.items = list
    S.place.source = source or 'catalog'
    S.place.label = label or (list[1].name or tostring(list[1].model))
    if source ~= 'catalog' then S.place.yaw = 0.0 end
    S.tool = 'place'
    GS.selClear()
    return true
end

-- Calcula onde cada item vai ficar
local function placeTransforms()
    local items = S.place.items
    if not items or not S.hit.ok then return nil end
    local out = {}
    local hit, n = S.hit.pos, S.hit.normal
    local yaw = S.place.yaw or 0.0
    local single = #items == 1
    local first = items[1]

    if single and first.kind ~= 'propset' and first.kind ~= 'pickup' then
        local mn, mx = U.dims(first.model)
        local pos, rot
        if S.place.wall and math.abs(n.z) < 0.4 then
            -- parede: costas do objeto encostadas na parede, olhando para fora
            local wallYaw = math.deg(math.atan(-n.x, n.y))
            rot = vector3(0.0, 0.0, wallYaw + yaw)
            local right, fwd, up = U.eulerToBasis(0.0, 0.0, wallYaw + yaw)
            local cy = (mn.y)
            pos = hit - fwd * cy - up * ((mn.z + mx.z) * 0.5)
            -- se girou, ainda encosta pelo lado de trás do modelo
        elseif S.place.align == 'normal' and n.z > 0.05 then
            local up = n
            local f0 = vector3(-math.sin(math.rad(yaw)), math.cos(math.rad(yaw)), 0.0)
            local fwd = U.norm(f0 - up * U.dot(f0, up))
            local right = U.cross(fwd, up)
            local p, r, y = U.basisToEuler(right, fwd, up)
            rot = vector3(p, r, y)
            pos = hit - up * mn.z
        else
            rot = vector3(0.0, 0.0, yaw)
            pos = hit - Z * mn.z
        end
        if S.snap.on and S.snap.move > 0 then
            pos = vector3(U.round(pos.x, S.snap.move), U.round(pos.y, S.snap.move), pos.z)
        end
        out[1] = { pos = pos, rot = rot }
        return out
    end

    local pivot = hit
    if S.snap.on and S.snap.move > 0 then
        pivot = vector3(U.round(pivot.x, S.snap.move), U.round(pivot.y, S.snap.move), pivot.z)
    end
    for i, it in ipairs(items) do
        local off = U.rotateAxis(it.off, Z, yaw)
        local rot = yaw ~= 0.0 and U.rotateEuler(it.rot, Z, yaw) or it.rot
        out[i] = { pos = pivot + off, rot = rot }
    end
    return out
end

function GS.updatePlace()
    if S.tool ~= 'place' or not S.place.items then return end
    local tr = placeTransforms()
    S.place.current = tr
    for i, g in ipairs(S.place.ghosts) do
        local ent = g.ent
        if g.parts then
            local yaw = (tr and tr[i] and tr[i].rot.z) or 0.0
            movePropsetGhost(g, tr and tr[i] and tr[i].pos or vector3(0.0, 0.0, 0.0), yaw, tr ~= nil and tr[i] ~= nil)
        end
        if ent and ent ~= 0 and DoesEntityExist(ent) then
            if tr and tr[i] then
                SetEntityCoordsNoOffset(ent, tr[i].pos.x, tr[i].pos.y, tr[i].pos.z)
                SetEntityRotation(ent, tr[i].rot.x, tr[i].rot.y, tr[i].rot.z, 2)
                SetEntityVisible(ent, true)
            else
                SetEntityVisible(ent, false)
            end
        end
    end
    if tr then
        for i, it in ipairs(S.place.items) do
            local g = S.place.ghosts[i]
            if (it.kind == 'pickup' or (it.kind == 'propset' and not (g and g.parts))) and tr[i] then
                U.drawCross(tr[i].pos, 0.4, 43, 181, 216, 255)
            end
        end
    end
end

function GS.placeClick(keep)
    if S.tool ~= 'place' or not S.place.items then return nil end
    local tr = S.place.current or placeTransforms()
    if not tr then return nil end
    local created = {}
    for i, it in ipairs(S.place.items) do
        local t = tr[i]
        if t then
            if it.kind == 'propset' then
                for _, uid in ipairs(E.spawnPropset(it.name or it.model, t.pos, t.rot.z)) do created[#created + 1] = uid end
            else
                local uid = E.create(it.kind, it.model, it.name, t.pos, t.rot, it.props)
                if uid then created[#created + 1] = uid
                elseif U.lastModelErr then GS.toast('t_model_' .. U.lastModelErr, 'err', { n = it.name or tostring(it.model) }) end
            end
        end
    end
    if #created == 0 then return nil end
    -- Alinhar peças: as originais saem do projeto junto (um Ctrl+Z traz de volta)
    if S.place.alignBackup then
        H.push({ t = 'delete', snaps = S.place.alignBackup })
        S.place.alignBackup = nil
    end
    local snaps = {}
    for _, uid in ipairs(created) do snaps[#snaps + 1] = E.snapshot(uid) end
    H.push({ t = 'create', snaps = snaps })
    if S.place.randomYaw then S.place.yaw = math.random() * 360.0 end
    if not keep and S.place.source ~= 'catalog' then
        GS.setPlace(nil)
        GS.selSetList(created, false)
    end
    return created
end

-- ===========================================================================
-- Prévia 3D do catálogo (gira na frente da câmera)
-- ===========================================================================
function GS.previewStop()
    local pv = S.preview
    if pv and pv.ent and DoesEntityExist(pv.ent) then
        SetEntityAsMissionEntity(pv.ent, true, true)
        DeleteEntity(pv.ent)
    end
    if pv and pv.parts then deletePropsetGhost(pv) end
    S.preview = nil
end

function GS.previewStart(kind, model)
    GS.previewStop()
    if kind == 'pickup' then return false end
    if kind == 'propset' then
        local token = {}
        S.preview = { token = token }
        local g = ghostPropset(model)
        if not S.preview or S.preview.token ~= token then deletePropsetGhost(g) return false end
        if not g then S.preview = nil return false end
        for _, pt in ipairs(g.parts) do SetEntityAlpha(pt.ent, 255, false) end
        local size = math.max(g.mx.x - g.mn.x, g.mx.y - g.mn.y, g.mx.z - g.mn.z)
        S.preview = { ps = g.ps, parts = g.parts, mn = g.mn, mx = g.mx, yaw = 0.0, dist = math.max(Config.PreviewDistance, size * 1.6), token = token }
        return true, { x = g.mx.x - g.mn.x, y = g.mx.y - g.mn.y, z = g.mx.z - g.mn.z }
    end
    model = U.hash(model)
    local token = {}
    S.preview = { token = token }
    local ent = makeGhost(kind, model)
    if not S.preview or S.preview.token ~= token then
        if ent and ent ~= 0 then DeleteEntity(ent) end
        return false
    end
    if not ent or ent == 0 then S.preview = nil return false end
    SetEntityAlpha(ent, 255, false)
    local mn, mx = U.dims(model)
    local size = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z)
    S.preview = { ent = ent, model = model, yaw = 0.0, dist = math.max(Config.PreviewDistance, size * 1.6), mn = mn, mx = mx, token = token }
    return true, { x = mx.x - mn.x, y = mx.y - mn.y, z = mx.z - mn.z }
end

function GS.updatePreview(dt)
    local pv = S.preview
    if pv and pv.parts then
        pv.yaw = (pv.yaw + 45.0 * dt) % 360.0
        local _, fwd = GS.C.basis()
        local c = S.camPos + fwd * pv.dist
        local center = vector3((pv.mn.x + pv.mx.x) * 0.5, (pv.mn.y + pv.mx.y) * 0.5, (pv.mn.z + pv.mx.z) * 0.5)
        movePropsetGhost(pv, c - U.rotateAxis(center, Z, pv.yaw), pv.yaw, true)
        return
    end
    if not pv or not pv.ent then return end
    if not DoesEntityExist(pv.ent) then S.preview = nil return end
    pv.yaw = (pv.yaw + 45.0 * dt) % 360.0
    local _, fwd = GS.C.basis()
    local c = S.camPos + fwd * pv.dist
    local center = vector3((pv.mn.x + pv.mx.x) * 0.5, (pv.mn.y + pv.mx.y) * 0.5, (pv.mn.z + pv.mx.z) * 0.5)
    local off = U.rotateAxis(center, Z, pv.yaw)
    local p = c - off
    SetEntityCoordsNoOffset(pv.ent, p.x, p.y, p.z)
    SetEntityRotation(pv.ent, 0.0, 0.0, pv.yaw, 2)
end

-- ===========================================================================
-- Itens relativos (kits, copiar/colar, importar no cursor)
-- ===========================================================================
local PROP_KEYS = { 'frozen', 'collision', 'visible', 'lights', 'ped', 'ymap' }

function GS.itemsFromUids(uids)
    local recs = {}
    for _, uid in ipairs(uids) do
        local s = E.snapshot(uid)
        if s then recs[#recs + 1] = s end
    end
    if #recs == 0 then return nil end
    -- pivô: centro X/Y e a base mais baixa
    local sx, sy, n, minZ = 0.0, 0.0, 0, nil
    for _, r in ipairs(recs) do
        sx, sy, n = sx + r.pos.x, sy + r.pos.y, n + 1
        local mn = U.dims(r.model)
        local bottom = r.pos.z + (r.kind == 'object' and mn.z or 0.0)
        if not minZ or bottom < minZ then minZ = bottom end
    end
    local pivot = vector3(sx / n, sy / n, minZ)
    local items = {}
    for _, r in ipairs(recs) do
        local props = {}
        for _, k in ipairs(PROP_KEYS) do props[k] = r[k] end
        items[#items + 1] = {
            kind = r.kind, model = r.model, name = r.name,
            off = { x = r.pos.x - pivot.x, y = r.pos.y - pivot.y, z = r.pos.z - pivot.z },
            rot = U.deepcopy(r.rot),
            props = props,
        }
    end
    return items
end

function GS.copySel()
    local items = GS.itemsFromUids(S.sel)
    if not items then return 0 end
    S.clipboard = items
    return #items
end

-- ===========================================================================
-- Apagar / duplicar
-- ===========================================================================
function GS.deleteSel()
    local snaps = {}
    local list = {}
    for _, uid in ipairs(S.sel) do list[#list + 1] = uid end
    for _, uid in ipairs(list) do
        local s = E.remove(uid)
        if s then snaps[#snaps + 1] = s end
    end
    if #snaps > 0 then H.push({ t = 'delete', snaps = snaps }) end
    GS.selClear()
    return #snaps
end

local function cloneRecords(snaps, transform)
    local map, created = {}, {}
    for _, s in ipairs(snaps) do
        local r = U.deepcopy(s)
        local old = r.uid
        r.uid = nil
        if transform then transform(r) end
        if r.attach and r.attach.to ~= -1 then r.attach.to = map[r.attach.to] or r.attach.to end
        local uid = E.restore(r, false)
        if uid then
            map[old] = uid
            created[#created + 1] = uid
        end
    end
    return created
end

function GS.duplicateSel()
    local snaps = {}
    for _, uid in ipairs(S.sel) do
        local s = E.snapshot(uid)
        if s then snaps[#snaps + 1] = s end
    end
    if #snaps == 0 then return {} end
    local created = cloneRecords(snaps)
    local cs = {}
    for _, uid in ipairs(created) do cs[#cs + 1] = E.snapshot(uid) end
    if #cs > 0 then H.push({ t = 'create', snaps = cs }) end
    GS.selSetList(created, false)
    return created
end

-- ===========================================================================
-- Propriedades
-- ===========================================================================
local function groundZ(uid)
    local rec, ent = S.db[uid], E.handle(uid)
    if not rec or not ent then return end
    local p = GetEntityCoords(ent)
    local mn = U.dims(rec.model)
    SetEntityCollision(ent, false, false)
    local ok, hitPos = U.raycast(p + vector3(0.0, 0.0, 1.0), p - vector3(0.0, 0.0, 200.0), ent)
    if rec.collision ~= false and GS.isLayerVisible(rec.layer) then SetEntityCollision(ent, true, true) end
    if not ok then return end
    if rec.kind == 'object' then
        SetEntityCoordsNoOffset(ent, p.x, p.y, hitPos.z - mn.z)
    else
        SetEntityCoordsNoOffset(ent, p.x, p.y, hitPos.z + (rec.kind == 'ped' and 1.0 or -mn.z))
    end
    E.readTransform(uid)
end

-- field / value vêm da interface. uids = seleção se não vier nada
function GS.setProp(field, value, uids)
    uids = uids or S.sel
    if #uids == 0 then return false end
    local tr = (field == 'pos' or field == 'rot' or field == 'move' or field == 'ground' or field == 'resetRot')
    local hist = tr and H.transformStart(uids) or H.propsStart(uids)

    for _, uid in ipairs(uids) do
        local rec, ent = S.db[uid], E.handle(uid)
        if rec then
            if field == 'frozen' or field == 'collision' or field == 'visible' then
                rec[field] = value and true or false
                E.applyProps(uid)
            elseif field == 'name' then
                rec.name = (value and value ~= '') and tostring(value) or nil
            elseif field == 'layer' then
                if GS.layerById(value) then rec.layer = value end
                E.applyProps(uid)
            elseif field == 'pos' and type(value) == 'table' and not rec.attach then
                E.readTransform(uid)
                for _, a in ipairs({ 'x', 'y', 'z' }) do
                    if tonumber(value[a]) then rec.pos[a] = tonumber(value[a]) + 0.0 end
                end
                E.applyTransform(uid)
            elseif field == 'move' and type(value) == 'table' and not rec.attach then
                E.readTransform(uid)
                rec.pos.x = rec.pos.x + (tonumber(value.x) or 0)
                rec.pos.y = rec.pos.y + (tonumber(value.y) or 0)
                rec.pos.z = rec.pos.z + (tonumber(value.z) or 0)
                E.applyTransform(uid)
            elseif field == 'rot' and type(value) == 'table' and not rec.attach then
                E.readTransform(uid)
                for _, a in ipairs({ 'x', 'y', 'z' }) do
                    if tonumber(value[a]) then rec.rot[a] = tonumber(value[a]) + 0.0 end
                end
                E.applyTransform(uid)
            elseif field == 'resetRot' and not rec.attach then
                E.readTransform(uid)
                rec.rot = { x = 0.0, y = 0.0, z = rec.rot.z }
                E.applyTransform(uid)
            elseif field == 'ground' and not rec.attach then
                groundZ(uid)
            elseif field == 'ymap' and type(value) == 'table' then
                rec.ymap = rec.ymap or {}
                for k, v in pairs(value) do
                    if k == 'lod' or k == 'scaleXY' or k == 'scaleZ' or k == 'flags' or k == 'tint' then
                        local n = tonumber(v)
                        rec.ymap[k] = (n and n > 0) and n or nil
                    end
                end
                if not next(rec.ymap) then rec.ymap = nil end
            elseif field == 'lights' and type(value) == 'table' and rec.kind == 'object' then
                rec.lights = rec.lights or {}
                for k, v in pairs(value) do rec.lights[k] = v end
                E.applyProps(uid)
            elseif field == 'lightsOff' then
                rec.lights = nil
            elseif field == 'ped' and type(value) == 'table' and rec.kind == 'ped' and ent then
                rec.ped = rec.ped or { outfit = -1 }
                local p = rec.ped
                if value.outfit ~= nil then
                    p.outfit = tonumber(value.outfit) or -1
                    if p.outfit < 0 then U.randomOutfit(ent) else SetPedOutfitPreset(ent, p.outfit, false) end
                end
                if value.block ~= nil then p.block = value.block and true or false end
                if value.invincible ~= nil then p.invincible = value.invincible and true or false end
                if value.scale ~= nil then p.scale = tonumber(value.scale) or 1.0; SetPedScale(ent, p.scale + 0.0) end
                if value.walk ~= nil then p.walk = value.walk ~= false and value.walk or nil end
                if value.scenario ~= nil then
                    p.scenario = (value.scenario ~= '' and value.scenario) or nil
                    p.anim = nil
                    ClearPedTasksImmediately(ent)
                    E.applyPedTasks(uid)
                end
                if value.anim ~= nil then
                    p.anim = value.anim ~= false and value.anim or nil
                    p.scenario = nil
                    ClearPedTasksImmediately(ent)
                    E.applyPedTasks(uid)
                end
                if value.clearTasks then
                    p.scenario, p.anim = nil, nil
                    ClearPedTasksImmediately(ent)
                end
                if value.weapon then
                    p.weapons = p.weapons or {}
                    p.weapons[#p.weapons + 1] = value.weapon
                    U.giveWeapon(ent, GetHashKey(value.weapon))
                end
                if value.removeWeapons then
                    p.weapons = {}
                    RemoveAllPedWeapons(ent, true, true)
                end
                E.applyProps(uid)
            elseif field == 'attach' and type(value) == 'table' then
                local to = tonumber(value.to)
                if to and (to == -1 or (S.db[to] and to ~= uid)) then
                    rec.attach = {
                        to = to, bone = value.bone,
                        off = value.off or { x = 0, y = 0, z = 0 },
                        rot = value.rot or { x = 0, y = 0, z = 0 },
                        collision = value.collision ~= false, fixedRot = value.fixedRot ~= false, soft = value.soft and true or false,
                    }
                    E.applyAttach(uid)
                end
            elseif field == 'detach' then
                E.detach(uid)
            end
        end
    end

    if tr then H.transformEnd(hist) else H.propsEnd(hist) end
    GS.markDb()
    return true
end

-- ===========================================================================
-- Alinhar / distribuir / espelhar
-- ===========================================================================
local function axisOf(name) return name == 'x' and 'x' or (name == 'y' and 'y' or 'z') end

function GS.alignSel(axis, mode)
    local uids = GS.movableSelection()
    if #uids < 2 then return false end
    axis = axisOf(axis)
    local hist = H.transformStart(uids)
    local mn, mx, sum = nil, nil, 0.0
    for _, uid in ipairs(uids) do
        local v = S.db[uid].pos[axis]
        mn = mn and math.min(mn, v) or v
        mx = mx and math.max(mx, v) or v
        sum = sum + v
    end
    local target = (mode == 'min' and mn) or (mode == 'max' and mx) or (mode == 'active' and S.active and S.db[S.active] and S.db[S.active].pos[axis]) or (sum / #uids)
    for _, uid in ipairs(uids) do
        S.db[uid].pos[axis] = target
        E.applyTransform(uid)
    end
    H.transformEnd(hist)
    return true
end

function GS.distributeSel(axis)
    local uids = GS.movableSelection()
    if #uids < 3 then return false end
    axis = axisOf(axis)
    local hist = H.transformStart(uids)
    table.sort(uids, function(a, b) return S.db[a].pos[axis] < S.db[b].pos[axis] end)
    local first, last = S.db[uids[1]].pos[axis], S.db[uids[#uids]].pos[axis]
    local step = (last - first) / (#uids - 1)
    for i, uid in ipairs(uids) do
        S.db[uid].pos[axis] = first + step * (i - 1)
        E.applyTransform(uid)
    end
    H.transformEnd(hist)
    return true
end

function GS.mirrorSel(axis)
    local uids = GS.movableSelection()
    if #uids == 0 then return false end
    axis = axis == 'y' and 'y' or 'x'
    local hist = H.transformStart(uids)
    local piv = GS.selectionPivot('median', uids)
    for _, uid in ipairs(uids) do
        local rec = S.db[uid]
        rec.pos[axis] = 2.0 * piv[axis] - rec.pos[axis]
        if axis == 'x' then rec.rot.z = -rec.rot.z else rec.rot.z = 180.0 - rec.rot.z end
        rec.rot.y = -rec.rot.y
        rec.rot.z = U.wrap180(rec.rot.z)
        E.applyTransform(uid)
    end
    H.transformEnd(hist)
    return true
end

-- ===========================================================================
-- Alinhar peças (kits Garden): as peças selecionadas vão para a posição e a
-- direção da peça ativa (todas as peças ath_ do Blender têm a mesma origem e
-- se encaixam sozinhas) e viram fantasma no mouse para posicionar o conjunto.
-- Botão direito / trocar de ferramenta cancela e devolve as peças.
-- ===========================================================================
function GS.restoreAlignBackup()
    local bk = S.place.alignBackup
    if not bk then return end
    S.place.alignBackup = nil
    local list = {}
    for _, s in ipairs(bk) do
        local uid = E.restore(s, true)
        if uid then list[#list + 1] = uid end
    end
    if #list > 0 then GS.selSetList(list, false) end
    GS.markDb()
end

function GS.alignKitSel()
    local uids = GS.movableSelection()
    if #uids == 0 then return false, 'no_sel' end
    local refUid = uids[1]
    if S.active and S.db[S.active] then
        for _, uid in ipairs(uids) do if uid == S.active then refUid = uid break end end
    end
    E.readTransform(refUid)
    local ref = S.db[refUid]
    local items, minZ = {}, nil
    for _, uid in ipairs(uids) do
        local s = E.snapshot(uid)
        if s then
            local bz = 0.0
            if s.kind == 'object' then
                local mn = U.dims(s.model)
                bz = mn.z
            end
            if not minZ or bz < minZ then minZ = bz end
            local props = {}
            for _, k in ipairs(PROP_KEYS) do props[k] = s[k] end
            items[#items + 1] = {
                kind = s.kind, model = s.model, name = s.name,
                rot = U.deepcopy(ref.rot), props = props,
            }
        end
    end
    if #items == 0 then return false, 'no_sel' end
    -- todas no mesmo ponto; a base mais baixa do conjunto fica no chão do mouse
    for _, it in ipairs(items) do it.off = { x = 0.0, y = 0.0, z = -(minZ or 0.0) } end
    -- tira as peças da cena enquanto o fantasma está no mouse
    local snaps = {}
    for _, uid in ipairs(uids) do
        local s = E.remove(uid)
        if s then snaps[#snaps + 1] = s end
    end
    GS.selClear()
    local ok, err = GS.setPlace(items, 'align', items[1].name or '')
    if not ok then
        for _, s in ipairs(snaps) do E.restore(s, true) end
        GS.markDb()
        return false, err
    end
    S.place.alignBackup = snaps
    GS.markDb()
    return true
end

-- Joga a seleção no chão (cada um)
function GS.groundSel()
    return GS.setProp('ground', true)
end

-- ===========================================================================
-- Array (cópias em linha ou em círculo)
-- ===========================================================================
function GS.arraySel(p)
    local uids = {}
    for _, uid in ipairs(S.sel) do if S.db[uid] and not S.db[uid].attach then uids[#uids + 1] = uid end end
    if #uids == 0 then return {} end
    local count = math.floor(U.clamp(tonumber(p.count) or 1, 1, 200))
    local snaps = {}
    for _, uid in ipairs(uids) do snaps[#snaps + 1] = E.snapshot(uid) end
    local created = {}

    if p.mode == 'circle' then
        local total = count + 1
        local radius = tonumber(p.radius) or 3.0
        local active = S.db[S.active or uids[1]] or S.db[uids[1]]
        local _, fwd = U.eulerToBasis(0.0, 0.0, active.rot.z)
        local piv = GS.selectionPivot('median', uids)
        local center = piv - fwd * radius
        if p.center == 'cursor' and S.hit.ok then center = S.hit.pos end
        for i = 1, count do
            local ang = 360.0 / total * i
            local list = cloneRecords(snaps, function(r)
                local np = center + U.rotateAxis(U.fromT(r.pos) - center, Z, ang)
                r.pos = { x = np.x, y = np.y, z = np.z }
                if p.rotate ~= false then
                    local nr = U.rotateEuler(U.fromT(r.rot), Z, ang)
                    r.rot = { x = nr.x, y = nr.y, z = nr.z }
                end
            end)
            for _, u in ipairs(list) do created[#created + 1] = u end
            if i % 5 == 0 then Wait(0) end
        end
    else
        local off = vector3(tonumber(p.x) or 0.0, tonumber(p.y) or 0.0, tonumber(p.z) or 0.0)
        if p.local_ then
            local a = S.db[S.active or uids[1]] or S.db[uids[1]]
            local r, f, u = U.eulerToBasis(a.rot.x, a.rot.y, a.rot.z)
            off = r * off.x + f * off.y + u * off.z
        end
        local yawStep = tonumber(p.yaw) or 0.0
        for i = 1, count do
            local list = cloneRecords(snaps, function(r)
                local np = U.fromT(r.pos) + off * i
                r.pos = { x = np.x, y = np.y, z = np.z }
                if yawStep ~= 0.0 then r.rot.z = U.wrap180(r.rot.z + yawStep * i) end
            end)
            for _, u in ipairs(list) do created[#created + 1] = u end
            if i % 5 == 0 then Wait(0) end
        end
    end

    local cs = {}
    for _, uid in ipairs(created) do cs[#cs + 1] = E.snapshot(uid) end
    if #cs > 0 then H.push({ t = 'create', snaps = cs }) end
    GS.selSetList(created, true)
    return created
end

-- ===========================================================================
-- Trocar modelo
-- ===========================================================================
function GS.swapSel(kind, name)
    local items = {}
    local list = {}
    for _, uid in ipairs(S.sel) do list[#list + 1] = uid end
    for _, uid in ipairs(list) do
        local ok, a, b = E.swapModel(uid, kind, name, name)
        if ok then items[#items + 1] = { uid = uid, a = a, b = b } end
    end
    if #items > 0 then H.push({ t = 'props', items = items }) end
    GS.selSetList(list, false)
    return #items
end

-- ===========================================================================
-- Conta-gotas (objeto do mapa ou do projeto)
-- ===========================================================================
function GS.eyedrop(nx, ny)
    local uid, ent = GS.pickAt(nx, ny)
    if not ent or ent == 0 or not DoesEntityExist(ent) then return nil end
    local model = GetEntityModel(ent)
    local mn, mx = U.dims(model)
    local p = GetEntityCoords(ent)
    local r = GetEntityRotation(ent, 2)
    S.eyedrop = ent
    local live = GS.liveOf and GS.liveOf(ent)
    return {
        uid = uid, model = model, type = GetEntityType(ent), kind = E.kindOfEntity(ent),
        pos = { x = p.x, y = p.y, z = p.z }, rot = { x = r.x, y = r.y, z = r.z },
        size = { x = mx.x - mn.x, y = mx.y - mn.y, z = mx.z - mn.z },
        world = uid == nil,
        owner = uid == nil and GS.isForeign and GS.isForeign(ent) or nil,
        live = live and { id = live.id, n = live.n } or nil,
        canWorld = (S.perms or {}).world and true or false,
    }
end

-- Traz uma entidade do mapa para o projeto (some o original e nasce uma cópia editável no mesmo lugar).
-- Objetos do jogo: com a permissão "world" o original some para TODOS (lista do servidor); sem ela, só neste projeto.
-- Devolve uid, lista de passos do histórico (ou nil, motivo)
function GS.adoptEntity(ent, batch)
    if not ent or ent == 0 or not DoesEntityExist(ent) or S.byHandle[ent] then return nil, 'none' end
    local et = GetEntityType(ent)
    if et == 0 then return nil, 'none' end
    if et == 1 and IsPedAPlayer(ent) then return nil, 'player' end
    if GS.isEditorTemp and GS.isEditorTemp(ent) then return nil, 'none' end
    local other = GS.isForeign and GS.isForeign(ent)
    if other then return nil, 'foreign', other end
    local live = GS.liveOf and GS.liveOf(ent)
    if live then return nil, 'live', live end
    local model = GetEntityModel(ent)
    local kind = E.kindOfEntity(ent)
    local p, r = GetEntityCoords(ent), GetEntityRotation(ent, 2)
    if kind == 'ped' then p = p - vector3(0.0, 0.0, 1.0) end
    local hist = {}
    if et == 3 then
        if (S.perms or {}).world and not S.guest then
            local d = { model = model, x = p.x, y = p.y, z = p.z }
            U.requestControl(ent)
            SetEntityAsMissionEntity(ent, true, true)
            DeleteEntity(ent)
            if not batch then GS.worldRemoveGlobal({ d }) end
            hist[#hist + 1] = { t = 'gworld', items = { d } }
        else
            local d = E.deleteWorldEntity(ent)
            if not d then return nil, 'none' end
            hist[#hist + 1] = { t = 'world', d = U.deepcopy(d) }
        end
    else
        -- peds, animais e carroças do jogo
        U.requestControl(ent)
        SetEntityAsMissionEntity(ent, true, true)
        DeleteEntity(ent)
    end
    local uid = E.create(kind, model, nil, p, r)
    if uid then hist[#hist + 1] = { t = 'create', snaps = { E.snapshot(uid) } } end
    return uid, hist
end

local function adoptFail(why, extra)
    if why == 'foreign' then GS.toast('t_foreign', 'err', { n = extra })
    elseif why == 'live' and extra then GS.send({ a = 'liveAsk', id = extra.id, n = extra.n, i = extra.x })
    elseif why == 'player' then GS.toast('t_grab_player', 'err') end
end

function GS.adoptWorld()
    local ent = S.eyedrop
    local uid, hist, extra = GS.adoptEntity(ent)
    if not uid and type(hist) == 'string' then adoptFail(hist, extra) S.eyedrop = nil return nil end
    if hist and #hist > 0 then H.push({ t = 'multi', list = hist }) end
    S.eyedrop = nil
    if uid then GS.selSetList({ uid }, false) end
    return uid
end

-- Ferramenta "Pegar do mapa": clique pega 1, arrastar pega vários
function GS.grabClick(nx, ny, add)
    local uid, ent = GS.pickAt(nx, ny)
    if uid then
        if add then GS.selToggle(uid) else GS.selSetList({ uid }, false) end
        return uid
    end
    if not ent or ent == 0 then return nil end
    local nuid, hist, extra = GS.adoptEntity(ent)
    if not nuid then
        if type(hist) == 'string' then adoptFail(hist, extra) end
        return nil
    end
    if hist and #hist > 0 then H.push({ t = 'multi', list = hist }) end
    if add then GS.selAdd(nuid) else GS.selSetList({ nuid }, false) end
    GS.toast('t_grabbed', 'ok', { n = 1 })
    return nuid
end

function GS.grabBox(x1, y1, x2, y2, add)
    local ax, bx = math.min(x1, x2), math.max(x1, x2)
    local ay, by = math.min(y1, y2), math.max(y1, y2)
    local ok, pool = pcall(GetGamePool, 'CObject')
    if not ok or type(pool) ~= 'table' then GS.toast('t_grab_nopool', 'err') return 0 end
    local list = {}
    for _, ent in ipairs(pool) do
        if DoesEntityExist(ent) and not S.byHandle[ent] and #(GetEntityCoords(ent) - S.camPos) < Config.PickDistance then
            local p = GetEntityCoords(ent)
            local on, sx, sy = GetScreenCoordFromWorldCoord(p.x, p.y, p.z)
            if on and sx >= ax and sx <= bx and sy >= ay and sy <= by and IsEntityVisible(ent) then
                list[#list + 1] = ent
                if #list >= 400 then break end
            end
        end
    end
    local hist, created, globals, skipped = {}, {}, {}, 0
    for i, ent in ipairs(list) do
        local uid, h = GS.adoptEntity(ent, true)
        if uid then
            created[#created + 1] = uid
            for _, step in ipairs(h) do
                if step.t == 'gworld' then for _, d in ipairs(step.items) do globals[#globals + 1] = d end
                else hist[#hist + 1] = step end
            end
        else
            skipped = skipped + 1
        end
        if i % 20 == 0 then Wait(0) end
    end
    if #globals > 0 then
        GS.worldRemoveGlobal(globals)
        table.insert(hist, 1, { t = 'gworld', items = globals })
    end
    if #hist > 0 then H.push({ t = 'multi', list = hist }) end
    GS.selSetList(created, add)
    GS.toast('t_grabbed', #created > 0 and 'ok' or 'info', { n = #created })
    return #created
end

function GS.deleteWorld()
    local ent = S.eyedrop
    if not ent or ent == 0 or not DoesEntityExist(ent) then return false end
    local uid = S.byHandle[ent]
    if uid then
        GS.selSetList({ uid }, false)
        GS.deleteSel()
        return true
    end
    local d = E.deleteWorldEntity(ent)
    if d then H.push({ t = 'world', d = U.deepcopy(d) }) end
    S.eyedrop = nil
    return d ~= nil
end

-- ===========================================================================
-- Medir
-- ===========================================================================
function GS.measureClick(nx, ny)
    local o, d = GS.cursorRay(nx, ny)
    local ok, pos = U.raycast(o, o + d * Config.PickDistance, PlayerPedId())
    if not ok then return nil end
    local m = S.measure
    if not m.a or m.b then
        m.a, m.b = pos, nil
    else
        m.b = pos
    end
    return GS.measureInfo()
end

function GS.measureInfo()
    local m = S.measure
    if not m.a then return { n = 0 } end
    local b = m.b or (S.hit.ok and S.hit.pos) or m.a
    local d = b - m.a
    return { n = m.b and 2 or 1, dist = #d, dx = math.abs(d.x), dy = math.abs(d.y), dz = math.abs(d.z), flat = math.sqrt(d.x * d.x + d.y * d.y) }
end

function GS.drawMeasure()
    local m = S.measure
    if not m.a then return end
    local b = m.b or (S.tool == 'measure' and S.hit.ok and S.hit.pos) or nil
    U.drawCross(m.a, 0.25, 243, 180, 75, 255)
    if b then
        U.drawCross(b, 0.25, 243, 180, 75, 255)
        U.line(m.a, b, 243, 180, 75, 255)
        local mid = (m.a + b) / 2.0
        U.drawText3d(mid + vector3(0.0, 0.0, 0.15), ('%.2f m'):format(#(b - m.a)), 0.35)
    end
end

-- ===========================================================================
-- Preencher área (polígono desenhado no chão)
-- ===========================================================================
local function pointInPoly(x, y, pts)
    local inside = false
    local j = #pts
    for i = 1, #pts do
        local xi, yi, xj, yj = pts[i].x, pts[i].y, pts[j].x, pts[j].y
        if ((yi > y) ~= (yj > y)) and (x < (xj - xi) * (y - yi) / ((yj - yi) ~= 0 and (yj - yi) or 1e-9) + xi) then
            inside = not inside
        end
        j = i
    end
    return inside
end

function GS.fillClear()
    for _, g in ipairs(S.fill.preview) do
        if g.ent and g.ent ~= 0 and DoesEntityExist(g.ent) then DeleteEntity(g.ent) end
    end
    S.fill.preview = {}
end

function GS.fillReset()
    GS.fillClear()
    S.fill.points = {}
end

function GS.fillClick(nx, ny)
    local o, d = GS.cursorRay(nx, ny)
    local ok, pos = U.raycast(o, o + d * Config.PickDistance, PlayerPedId())
    if not ok then return #S.fill.points end
    S.fill.points[#S.fill.points + 1] = pos
    return #S.fill.points
end

function GS.fillUndoPoint()
    table.remove(S.fill.points)
    return #S.fill.points
end

function GS.drawFill()
    local pts = S.fill.points
    if #pts == 0 then return end
    for i = 1, #pts do
        local a = pts[i]
        local b = pts[i % #pts + 1]
        U.drawCross(a, 0.2, 63, 191, 127, 255)
        if #pts > 1 then U.line(a + vector3(0, 0, 0.05), b + vector3(0, 0, 0.05), 63, 191, 127, 255) end
    end
    if S.tool == 'fill' and S.hit.ok then
        U.line(pts[#pts] + vector3(0, 0, 0.05), S.hit.pos + vector3(0, 0, 0.05), 63, 191, 127, 140)
    end
end

-- p = { models = {names}, spacing, jitter, randomYaw, slope, zMin, zMax }
function GS.fillPreview(p)
    GS.fillClear()
    local pts = S.fill.points
    if #pts < 3 then return 0, 'need_points' end
    local models = {}
    for _, m in ipairs(p.models or {}) do
        local h = U.hash(m)
        if IsModelInCdimage(h) and U.loadModel(h) then models[#models + 1] = { hash = h, name = m } end
    end
    if #models == 0 then return 0, 'no_models' end
    local spacing = math.max(0.3, tonumber(p.spacing) or 2.0)
    local jitter = U.clamp(tonumber(p.jitter) or 0.5, 0.0, 1.0)
    local mnx, mny, mxx, mxy, mnz, mxz
    for _, q in ipairs(pts) do
        mnx = mnx and math.min(mnx, q.x) or q.x
        mny = mny and math.min(mny, q.y) or q.y
        mxx = mxx and math.max(mxx, q.x) or q.x
        mxy = mxy and math.max(mxy, q.y) or q.y
        mnz = mnz and math.min(mnz, q.z) or q.z
        mxz = mxz and math.max(mxz, q.z) or q.z
    end
    local list = {}
    local y = mny + spacing * 0.5
    while y <= mxy do
        local x = mnx + spacing * 0.5
        while x <= mxx do
            local jx = x + (math.random() - 0.5) * spacing * jitter
            local jy = y + (math.random() - 0.5) * spacing * jitter
            if pointInPoly(jx, jy, pts) then list[#list + 1] = { x = jx, y = jy } end
            if #list >= Config.MaxFillPreview then break end
            x = x + spacing
        end
        if #list >= Config.MaxFillPreview then break end
        y = y + spacing
    end
    local zMin, zMax = tonumber(p.zMin) or 0.0, tonumber(p.zMax) or 0.0
    for i, q in ipairs(list) do
        local from = vector3(q.x, q.y, mxz + 60.0)
        local to = vector3(q.x, q.y, mnz - 60.0)
        local ok, hp, hn = U.raycast(from, to, PlayerPedId(), 1)
        if ok then
            local m = models[math.random(1, #models)]
            local yaw = p.randomYaw and (math.random() * 360.0) or 0.0
            local rot
            if p.slope and hn and hn.z > 0.2 then
                local up = U.norm(hn)
                local f0 = vector3(-math.sin(math.rad(yaw)), math.cos(math.rad(yaw)), 0.0)
                local fwd = U.norm(f0 - up * U.dot(f0, up))
                local pp, rr, yy = U.basisToEuler(U.cross(fwd, up), fwd, up)
                rot = vector3(pp, rr, yy)
            else
                rot = vector3(0.0, 0.0, yaw)
            end
            local mn = U.dims(m.hash)
            local pos = vector3(hp.x, hp.y, hp.z - mn.z + zMin + math.random() * (zMax - zMin))
            local ghost = makeGhost('object', m.hash)
            if ghost and ghost ~= 0 then
                SetEntityCoordsNoOffset(ghost, pos.x, pos.y, pos.z)
                SetEntityRotation(ghost, rot.x, rot.y, rot.z, 2)
            end
            S.fill.preview[#S.fill.preview + 1] = { ent = ghost, model = m.hash, name = m.name, pos = pos, rot = rot }
        end
        if i % 20 == 0 then Wait(0) end
    end
    return #S.fill.preview
end

function GS.fillConfirm()
    local created = {}
    for i, g in ipairs(S.fill.preview) do
        local uid = E.create('object', g.model, g.name, g.pos, g.rot)
        if uid then created[#created + 1] = uid end
        if i % 20 == 0 then Wait(0) end
    end
    GS.fillReset()
    local cs = {}
    for _, uid in ipairs(created) do cs[#cs + 1] = E.snapshot(uid) end
    if #cs > 0 then H.push({ t = 'create', snaps = cs }) end
    GS.selSetList(created, false)
    return #created
end

-- ===========================================================================
-- Camadas
-- ===========================================================================
function GS.layerOp(op, d)
    d = d or {}
    local before = U.deepcopy(S.layers)
    if op == 'add' then
        local id = 'l' .. tostring(GetGameTimer()) .. tostring(math.random(100, 999))
        S.layers[#S.layers + 1] = { id = id, name = (d.name and d.name ~= '') and d.name or ('Camada ' .. #S.layers + 1), visible = true, locked = false }
        S.activeLayer = id
    elseif op == 'rename' then
        local l = GS.layerById(d.id)
        if l and d.name and d.name ~= '' then l.name = d.name end
    elseif op == 'remove' then
        if d.id == 'default' then return false end
        for i, l in ipairs(S.layers) do
            if l.id == d.id then table.remove(S.layers, i) break end
        end
        for uid, rec in pairs(S.db) do
            if rec.layer == d.id then rec.layer = 'default'; E.applyProps(uid) end
        end
        if S.activeLayer == d.id then S.activeLayer = 'default' end
    elseif op == 'visible' then
        local l = GS.layerById(d.id)
        if l then
            l.visible = not l.visible
            for uid, rec in pairs(S.db) do if rec.layer == d.id then E.applyProps(uid) end end
            if not l.visible then
                for i = #S.sel, 1, -1 do if S.db[S.sel[i]] and S.db[S.sel[i]].layer == d.id then GS.selRemove(S.sel[i]) end end
            end
        end
    elseif op == 'lock' then
        local l = GS.layerById(d.id)
        if l then
            l.locked = not l.locked
            if l.locked then
                for i = #S.sel, 1, -1 do if S.db[S.sel[i]] and S.db[S.sel[i]].layer == d.id then GS.selRemove(S.sel[i]) end end
            end
        end
    elseif op == 'active' then
        if GS.layerById(d.id) then S.activeLayer = d.id end
    elseif op == 'moveSel' then
        if GS.layerById(d.id) then GS.setProp('layer', d.id) end
        return true
    elseif op == 'select' then
        local list = {}
        for _, uid in ipairs(S.order) do if S.db[uid].layer == d.id then list[#list + 1] = uid end end
        GS.selSetList(list, d.add)
        return true
    end
    if op == 'remove' or op == 'add' or op == 'rename' then
        H.push({ t = 'layers', a = before, b = U.deepcopy(S.layers) })
    end
    GS.markDb()
    return true
end
