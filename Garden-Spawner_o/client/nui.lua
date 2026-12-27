-- ============================================================================
--  Garden Spawner · ponte com a interface (NUI) e com o servidor
-- ============================================================================
local U, S, E, H, C = GS.U, GS.S, GS.E, GS.H, GS.C

local function send(msg) SendNUIMessage(msg) end
GS.send = send

function GS.toast(key, kind, vars)
    send({ a = 'toast', key = key, kind = kind or 'info', vars = vars })
end

function GS.sendHistory()
    send({ a = 'hist', u = #H.undo, r = #H.redo })
end

function GS.sendDb()
    GS.dirtyDb = false
    local list = {}
    for _, uid in ipairs(S.order) do
        local r = S.db[uid]
        if r then list[#list + 1] = { u = uid, n = r.name, m = r.model, k = r.kind, l = r.layer, a = r.attach and r.attach.to or nil, h = r.visible == false or nil } end
    end
    send({
        a = 'db', list = list, layers = S.layers, active = S.activeLayer, deleted = #S.deleted,
        name = S.projectName, dirty = S.dirty,
    })
end

function GS.sendSel()
    GS.dirtySel = false
    local rec
    if S.active and S.db[S.active] then
        rec = E.snapshot(S.active)
        local mn, mx = U.dims(rec.model)
        rec.size = { x = mx.x - mn.x, y = mx.y - mn.y, z = mx.z - mn.z }
        rec.exists = E.exists(S.active)
        local ent = E.handle(S.active)
        rec.netId = (ent and rec.kind ~= 'pickup' and NetworkGetEntityIsNetworked(ent)) and NetworkGetNetworkIdFromEntity(ent) or nil
    end
    send({ a = 'sel', sel = S.sel, active = S.active, rec = rec })
end

-- Dados enviados todo frame (câmera, pivô do gizmo, mouse)
function GS.sendFrame()
    local f = {
        a = 'f',
        c = { S.camPos.x, S.camPos.y, S.camPos.z, S.camPitch, S.camYaw, S.fov },
        sp = S.speedIndex,
        t = S.tool,
    }
    if S.hit.ok then f.h = { S.hit.pos.x, S.hit.pos.y, S.hit.pos.z } end
    if S.hoverEnt ~= 0 then
        local uid = S.byHandle[S.hoverEnt]
        f.hv = { uid or 0, GetEntityModel(S.hoverEnt) }
    end
    local movable = GS.movableSelection()
    if #movable > 0 then
        local piv
        if S.gizmo and S.gizmo.pivot and S.gizmo.mode == 'rotate' then
            piv = S.gizmo.pivot
        else
            piv = GS.selectionPivot((S.pivotMode == 'active') and 'active' or 'median', movable)
        end
        if piv then
            local a = S.db[S.active] or S.db[movable[#movable]]
            local r, fw, up = U.eulerToBasis(a.rot.x, a.rot.y, a.rot.z)
            f.p = { piv.x, piv.y, piv.z, r.x, r.y, r.z, fw.x, fw.y, fw.z, up.x, up.y, up.z }
            local on, sx, sy = GetScreenCoordFromWorldCoord(piv.x, piv.y, piv.z)
            if on then f.ps = { sx, sy } end
        end
    elseif S.hit.ok then
        -- ponto de calibração da projeção (sem seleção)
        local on, sx, sy = GetScreenCoordFromWorldCoord(S.hit.pos.x, S.hit.pos.y, S.hit.pos.z)
        if on then f.cal = { S.hit.pos.x, S.hit.pos.y, S.hit.pos.z, sx, sy } end
    end
    if S.tool == 'measure' or S.measure.a then f.m = GS.measureInfo() end
    if S.tool == 'place' and S.place.items then f.pl = { S.place.label, S.place.yaw, #S.place.items } end
    send(f)
end

-- ---------------------------------------------------------------------------
-- Servidor (pedido com resposta)
-- ---------------------------------------------------------------------------
local reqs, reqId = {}, 0
function GS.server(action, payload, cb)
    reqId = reqId + 1
    reqs[reqId] = cb
    TriggerLatentServerEvent('gspawner:req', 60000, reqId, action, payload or {})
    local id = reqId
    SetTimeout(30000, function()
        if reqs[id] then
            local f = reqs[id]
            reqs[id] = nil
            f({ ok = false, err = 'timeout' })
        end
    end)
end

RegisterNetEvent('gspawner:reply', function(id, data)
    local cb = reqs[id]
    reqs[id] = nil
    if cb then cb(data) end
end)

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------
local function itemsFromRecords(recs)
    if not recs or #recs == 0 then return nil end
    local sx, sy, n, minZ = 0.0, 0.0, 0, nil
    for _, r in ipairs(recs) do
        if r.pos then
            sx, sy, n = sx + r.pos.x, sy + r.pos.y, n + 1
            if not minZ or r.pos.z < minZ then minZ = r.pos.z end
        end
    end
    if n == 0 then return nil end
    local pivot = vector3(sx / n, sy / n, minZ)
    -- a base: desce até o pé do objeto mais baixo
    local lowest
    for _, r in ipairs(recs) do
        if r.pos and r.pos.z == minZ then lowest = r break end
    end
    if lowest and (lowest.kind or 'object') == 'object' then
        local mn = U.dims(U.hash(lowest.model))
        pivot = vector3(pivot.x, pivot.y, minZ + mn.z)
    end
    local items = {}
    for _, r in ipairs(recs) do
        if r.pos then
            local props = {}
            for k, v in pairs(r) do
                if k ~= 'uid' and k ~= 'pos' and k ~= 'rot' and k ~= 'attach' and k ~= 'kind' and k ~= 'model' and k ~= 'name' then props[k] = v end
            end
            items[#items + 1] = {
                kind = r.kind or 'object', model = r.model, name = r.name,
                off = { x = r.pos.x - pivot.x, y = r.pos.y - pivot.y, z = r.pos.z - pivot.z },
                rot = r.rot or { x = 0, y = 0, z = 0 }, props = props,
            }
        end
    end
    return items
end

-- Copiar do mapa: objetos do jogo (ou de qualquer lugar) viram um grupo no mouse, sem mexer no original
local function worldRecord(ent)
    if not ent or ent == 0 or not DoesEntityExist(ent) or GetEntityType(ent) ~= 3 then return nil end
    if GS.isEditorTemp and GS.isEditorTemp(ent) then return nil end
    local uid = S.byHandle[ent]
    if uid and S.db[uid] then return E.snapshot(uid) end
    local p, r = GetEntityCoords(ent), GetEntityRotation(ent, 2)
    return { kind = 'object', model = GetEntityModel(ent), pos = { x = p.x, y = p.y, z = p.z }, rot = { x = r.x, y = r.y, z = r.z } }
end

local function copyWorld(recs)
    local items = itemsFromRecords(recs)
    if not items then GS.toast('t_wcopy_none', 'err') return { ok = false, n = 0 } end
    if #items > 300 then GS.toast('t_wcopy_many', 'err') return { ok = false, n = #items } end
    S.clipboard = items
    local ok = GS.setPlace(items, 'paste', '')
    return { ok = ok, n = #items, items = items, tool = S.tool }
end

function GS.wcopyClick(nx, ny)
    local _, ent = GS.pickAt(nx, ny)
    local rec = worldRecord(ent)
    if not rec then return { ok = false, n = 0 } end
    return copyWorld({ rec })
end

function GS.wcopyBox(x1, y1, x2, y2)
    local ax, bx = math.min(x1, x2), math.max(x1, x2)
    local ay, by = math.min(y1, y2), math.max(y1, y2)
    local ok, pool = pcall(GetGamePool, 'CObject')
    if not ok or type(pool) ~= 'table' then GS.toast('t_grab_nopool', 'err') return { ok = false, n = 0 } end
    local recs = {}
    for _, ent in ipairs(pool) do
        if DoesEntityExist(ent) and IsEntityVisible(ent) and #(GetEntityCoords(ent) - S.camPos) < Config.PickDistance then
            local p = GetEntityCoords(ent)
            local on, sx, sy = GetScreenCoordFromWorldCoord(p.x, p.y, p.z)
            if on and sx >= ax and sx <= bx and sy >= ay and sy <= by then
                local rec = worldRecord(ent)
                if rec then recs[#recs + 1] = rec end
                if #recs > 300 then break end
            end
        end
    end
    return copyWorld(recs)
end

local function okcb(cb, extra)
    local r = extra or {}
    if r.ok == nil then r.ok = true end
    cb(r)
end

-- ---------------------------------------------------------------------------
-- Callbacks
-- ---------------------------------------------------------------------------
RegisterNUICallback('ready', function(_, cb)
    cb({ ok = true, lang = Config.Language, speeds = Config.Camera.Speeds, resource = GetCurrentResourceName() })
end)

RegisterNUICallback('close', function(_, cb)
    cb({ ok = true })
    GS.close()
end)

RegisterNUICallback('cam', function(d, cb)
    if d.key then S.keys[d.key] = d.down and true or false end
    if d.releaseKeys then S.keys = {} end
    if d.look then C.look(tonumber(d.look[1]) or 0, tonumber(d.look[2]) or 0) end
    if d.orbitStart then C.orbitStart() end
    if d.orbit then C.orbit(tonumber(d.orbit[1]) or 0, tonumber(d.orbit[2]) or 0) end
    if d.pan then C.pan(tonumber(d.pan[1]) or 0, tonumber(d.pan[2]) or 0) end
    if d.dolly then C.dolly(tonumber(d.dolly) or 0) end
    if d.speed then C.speedStep(tonumber(d.speed) or 0) end
    if d.speedIndex then S.speedIndex = U.clamp(math.floor(tonumber(d.speedIndex) or S.speedIndex), 1, #Config.Camera.Speeds) end
    if d.fov then S.fov = U.clamp(tonumber(d.fov) or S.fov, 20.0, 100.0); C.apply() end
    if d.sensitivity then S.sensitivity = U.clamp(tonumber(d.sensitivity) or Config.Camera.Sensitivity, 0.02, 1.0) end
    if d.frame then C.frameSelection() end
    if d.toPlayer then C.lookAt(GetEntityCoords(PlayerPedId()), 5.0) end
    cb({ ok = true, speed = S.speedIndex })
end)

RegisterNUICallback('cursor', function(d, cb)
    S.cursor.x = tonumber(d.x) or 0.5
    S.cursor.y = tonumber(d.y) or 0.5
    S.cursor.inside = d.inside ~= false
    if d.aspect then S.aspect = tonumber(d.aspect) or S.aspect end
    cb({ ok = true })
end)

RegisterNUICallback('calib', function(d, cb)
    S.fovHorizontal = d.horizontal and true or false
    U.dbg('fov horizontal:', S.fovHorizontal)
    cb({ ok = true })
end)

RegisterNUICallback('click', function(d, cb)
    local x, y = tonumber(d.x) or 0.5, tonumber(d.y) or 0.5
    S.cursor.x, S.cursor.y, S.cursor.inside = x, y, true
    if S.tool == 'place' then
        GS.updateCursorHit()
        local created = GS.placeClick(d.shift)
        return okcb(cb, { placed = created and #created or 0, tool = S.tool })
    elseif S.tool == 'eyedrop' then
        return okcb(cb, { eyedrop = GS.eyedrop(x, y) })
    elseif S.tool == 'measure' then
        return okcb(cb, { measure = GS.measureClick(x, y) })
    elseif S.tool == 'fill' then
        return okcb(cb, { fill = GS.fillClick(x, y) })
    elseif S.tool == 'grab' then
        return okcb(cb, { grab = GS.grabClick(x, y, d.shift) })
    elseif S.tool == 'wcopy' then
        local r = GS.wcopyClick(x, y)
        if r.n > 0 then GS.send({ a = 'wcopy', n = r.n, items = r.items }) end
        return okcb(cb, { wcopy = r.n, tool = S.tool })
    end
    local uid, went = GS.pickAt(x, y)
    -- clicou num objeto de mapa ao vivo: pergunta se quer editar o mapa
    if not uid and went and went ~= 0 and GS.liveOf then
        local live = GS.liveOf(went)
        if live then GS.send({ a = 'liveAsk', id = live.id, n = live.n, i = live.x }) end
    end
    if uid then
        if d.shift then GS.selToggle(uid) elseif d.ctrl then GS.selRemove(uid) else GS.selSetList({ uid }, false) end
    elseif not d.shift and not d.ctrl then
        GS.selClear()
    end
    okcb(cb, { uid = uid })
end)

RegisterNUICallback('box', function(d, cb)
    if S.tool == 'wcopy' then
        local r = GS.wcopyBox(tonumber(d.x1) or 0, tonumber(d.y1) or 0, tonumber(d.x2) or 0, tonumber(d.y2) or 0)
        if r.n > 0 and r.items then GS.send({ a = 'wcopy', n = r.n, items = r.items }) end
        return okcb(cb, { n = r.n, tool = S.tool })
    end
    if S.tool == 'grab' then
        return okcb(cb, { n = GS.grabBox(tonumber(d.x1) or 0, tonumber(d.y1) or 0, tonumber(d.x2) or 0, tonumber(d.y2) or 0, d.add) })
    end
    local n = GS.boxSelect(tonumber(d.x1) or 0, tonumber(d.y1) or 0, tonumber(d.x2) or 0, tonumber(d.y2) or 0, d.add)
    okcb(cb, { n = n })
end)

-- olhinho da lista: mostrar/esconder um item (escondido sai da seleção) / list eye: show/hide one item
RegisterNUICallback('entVis', function(d, cb)
    local uid = tonumber(d.uid) or d.uid
    local rec = uid and S.db[uid]
    if rec then
        local v = d.v == true
        GS.setProp('visible', v, { uid })
        if not v and S.selSet[uid] then GS.selRemove(uid) end
        GS.dirtyDb = true
        if GS.sendDb then GS.sendDb() end
        if GS.sendSel then GS.sendSel() end
    end
    cb({ ok = rec ~= nil })
end)

RegisterNUICallback('sel', function(d, cb)
    if d.op == 'set' then GS.selSetList(d.uids or {}, false)
    elseif d.op == 'add' then GS.selSetList(d.uids or {}, true)
    elseif d.op == 'toggle' then for _, u in ipairs(d.uids or {}) do GS.selToggle(u) end
    elseif d.op == 'all' then GS.selAll()
    elseif d.op == 'none' then GS.selClear()
    elseif d.op == 'invert' then
        local list = {}
        for _, uid in ipairs(S.order) do if not S.selSet[uid] and GS.selectable(uid) then list[#list + 1] = uid end end
        GS.selSetList(list, false)
    elseif d.op == 'active' and S.selSet[d.uid] then S.active = d.uid; GS.markSel()
    end
    okcb(cb, { n = #S.sel })
end)

RegisterNUICallback('gizmo', function(d, cb)
    if d.op == 'begin' then
        S.pivotMode = d.pivot
        return okcb(cb, { ok = GS.gizmoBegin(d) })
    elseif d.op == 'update' then GS.gizmoUpdate(d)
    elseif d.op == 'end' then GS.gizmoEnd()
    elseif d.op == 'cancel' then GS.gizmoCancel()
    elseif d.op == 'pivot' then S.pivotMode = d.pivot
    end
    okcb(cb)
end)

RegisterNUICallback('place', function(d, cb)
    if d.op == 'set' then
        GS.previewStop()
        local items = d.items
        if not items and d.name then
            items = { { kind = d.kind or 'object', model = d.name, name = d.name, off = { x = 0, y = 0, z = 0 }, rot = { x = 0, y = 0, z = 0 } } }
        end
        local ok, err = GS.setPlace(items, d.source or 'catalog', d.label)
        return okcb(cb, { ok = ok, err = err })
    elseif d.op == 'alignKit' then
        GS.previewStop()
        local ok, err = GS.alignKitSel()
        return okcb(cb, { ok = ok, err = err })
    elseif d.op == 'clear' then
        GS.setPlace(nil)
    elseif d.op == 'rotate' then
        S.place.yaw = U.wrap180((S.place.yaw or 0.0) + (tonumber(d.deg) or 0.0))
        if d.snap and d.snap > 0 then S.place.yaw = U.round(S.place.yaw, d.snap) end
    elseif d.op == 'opts' then
        if d.align then S.place.align = d.align end
        if d.wall ~= nil then S.place.wall = d.wall and true or false end
        if d.randomYaw ~= nil then S.place.randomYaw = d.randomYaw and true or false end
        if d.yaw then S.place.yaw = tonumber(d.yaw) or 0.0 end
    elseif d.op == 'clipboard' then
        if not S.clipboard then return okcb(cb, { ok = false, err = 'empty' }) end
        local ok = GS.setPlace(S.clipboard, 'paste', '')
        return okcb(cb, { ok = ok })
    elseif d.op == 'records' then
        -- importar no cursor: os registros viram um fantasma único
        local items = itemsFromRecords(d.records)
        if not items then return okcb(cb, { ok = false, err = 'empty' }) end
        if #items > 300 then return okcb(cb, { ok = false, err = 'too_many' }) end
        local ok = GS.setPlace(items, 'import', d.label or '')
        return okcb(cb, { ok = ok })
    end
    okcb(cb, { tool = S.tool, yaw = S.place.yaw })
end)

RegisterNUICallback('preview', function(d, cb)
    if d.op == 'start' and S.tool ~= 'place' then
        CreateThread(function() GS.previewStart(d.kind or 'object', d.model) end)
    else
        GS.previewStop()
    end
    okcb(cb)
end)

RegisterNUICallback('tool', function(d, cb)
    local t = d.tool
    if t ~= 'place' and S.tool == 'place' then GS.setPlace(nil) end
    if t ~= 'fill' and S.tool == 'fill' and not d.keepFill then GS.fillReset() end
    if t ~= 'measure' and S.tool == 'measure' then S.measure = { a = nil, b = nil } end
    if t == 'select' or t == 'eyedrop' or t == 'measure' or t == 'fill' or t == 'grab' or t == 'wcopy' then S.tool = t end
    if t == 'place' and S.place.items then S.tool = 'place' end
    okcb(cb, { tool = S.tool })
end)

RegisterNUICallback('act', function(d, cb)
    local op = d.op
    if op == 'delete' then return okcb(cb, { n = GS.deleteSel() })
    elseif op == 'duplicate' then return okcb(cb, { n = #GS.duplicateSel() })
    elseif op == 'undo' then return okcb(cb, { ok = H.undoOne() })
    elseif op == 'redo' then return okcb(cb, { ok = H.redoOne() })
    elseif op == 'copy' then return okcb(cb, { n = GS.copySel() })
    elseif op == 'ground' then GS.groundSel()
    elseif op == 'frame' then return okcb(cb, { ok = C.frameSelection() })
    elseif op == 'goto' then
        local uid = tonumber(d.uid)
        if uid and S.db[uid] then
            E.readTransform(uid)
            C.gotoPos(U.fromT(S.db[uid].pos))
            GS.selSetList({ uid }, false)
        end
    elseif op == 'align' then return okcb(cb, { ok = GS.alignSel(d.axis, d.mode) })
    elseif op == 'distribute' then return okcb(cb, { ok = GS.distributeSel(d.axis) })
    elseif op == 'mirror' then return okcb(cb, { ok = GS.mirrorSel(d.axis) })
    elseif op == 'array' then return okcb(cb, { n = #GS.arraySel(d.params or {}) })
    elseif op == 'swap' then return okcb(cb, { n = GS.swapSel(d.kind, d.name) })
    elseif op == 'labels' then S.showLabels = d.on and true or false
    elseif op == 'snap' then
        if d.on ~= nil then S.snap.on = d.on and true or false end
        if d.move then S.snap.move = tonumber(d.move) or S.snap.move end
        if d.rot then S.snap.rot = tonumber(d.rot) or S.snap.rot end
    elseif op == 'kitItems' then
        local items = GS.itemsFromUids(S.sel)
        return okcb(cb, { ok = items ~= nil, items = items })
    elseif op == 'teleport' then
        local ped = PlayerPedId()
        local p = S.hit.ok and S.hit.pos or S.camPos
        SetEntityCoords(ped, p.x, p.y, p.z, false, false, false, false)
        GS.close()
    end
    okcb(cb)
end)

RegisterNUICallback('prop', function(d, cb)
    local ok = GS.setProp(d.field, d.value, d.uids)
    -- escondeu: sai da seleção (não move mais) / hidden: leaves the selection
    if ok and d.field == 'visible' and not d.value then
        local list = {}
        for _, u in ipairs(d.uids or S.sel) do list[#list + 1] = u end
        for _, u in ipairs(list) do GS.selRemove(u) end
    end
    if ok and d.field == 'visible' then GS.dirtyDb = true end
    okcb(cb, { ok = ok })
end)

RegisterNUICallback('eyedrop', function(d, cb)
    if d.op == 'adopt' then return okcb(cb, { uid = GS.adoptWorld() })
    elseif d.op == 'delete' then return okcb(cb, { ok = GS.deleteWorld() })
    elseif d.op == 'pick' then return okcb(cb, { eyedrop = GS.eyedrop(tonumber(d.x) or 0.5, tonumber(d.y) or 0.5) })
    end
    okcb(cb)
end)

RegisterNUICallback('measure', function(d, cb)
    if d.op == 'clear' then S.measure = { a = nil, b = nil } end
    okcb(cb, { measure = GS.measureInfo() })
end)

RegisterNUICallback('fill', function(d, cb)
    if d.op == 'undo' then return okcb(cb, { n = GS.fillUndoPoint() })
    elseif d.op == 'reset' then GS.fillReset()
    elseif d.op == 'preview' then
        local p = promise.new()
        CreateThread(function()
            local n, err = GS.fillPreview(d.params or {})
            p:resolve({ n = n, err = err })
        end)
        return okcb(cb, Citizen.Await(p))
    elseif d.op == 'confirm' then return okcb(cb, { n = GS.fillConfirm() })
    elseif d.op == 'cancel' then GS.fillClear()
    end
    okcb(cb, { n = #S.fill.points })
end)

RegisterNUICallback('decorList', function(d, cb)
    okcb(cb, { list = GS.decorList and GS.decorList((d and d.lang) or Config.Language) or {} })
end)

RegisterNUICallback('decor', function(d, cb)
    if type(GS.decorate) ~= 'function' then
        -- decor.lua não carregou (o servidor precisa de "refresh" antes do restart quando entra arquivo novo)
        print('^3[Garden Spawner] decor.lua não carregou. No console do servidor: refresh e depois restart Garden-Spawner^0')
        return okcb(cb, { n = 0, err = 'not_loaded' })
    end
    local p = promise.new()
    CreateThread(function()
        local ok, n, err, total, max = pcall(GS.decorate, d or {})
        if not ok then print('^1[Garden Spawner] decorar: ' .. tostring(n) .. '^0') n, err = 0, 'error' end
        p:resolve({ n = n, err = err, total = total, max = max })
    end)
    okcb(cb, Citizen.Await(p))
end)

RegisterNUICallback('layer', function(d, cb)
    okcb(cb, { ok = GS.layerOp(d.op, d) })
end)

RegisterNUICallback('project', function(d, cb)
    local op = d.op
    if op == 'serialize' then
        local uids
        if d.scope == 'sel' then uids = S.sel
        elseif d.scope and d.scope:sub(1, 6) == 'layer:' then
            local id = d.scope:sub(7)
            uids = {}
            for _, uid in ipairs(S.order) do if S.db[uid].layer == id then uids[#uids + 1] = uid end end
        end
        return okcb(cb, { data = E.serialize(uids) })
    elseif op == 'load' then
        local data = d.data or {}
        if d.mode == 'cursor' then
            local items = itemsFromRecords(data.entities or {})
            if not items then return okcb(cb, { ok = false, err = 'empty' }) end
            if #items <= 300 then
                local ok = GS.setPlace(items, 'import', data.name or '')
                return okcb(cb, { ok = ok, ghost = true, n = #items })
            end
            -- muitos objetos: carrega direto, centrado no mouse
            if not S.hit.ok then return okcb(cb, { ok = false, err = 'no_cursor' }) end
            local piv = vector3(0, 0, 0)
            for _, r in ipairs(data.entities) do piv = piv + U.fromT(r.pos) end
            piv = piv / #data.entities
            local created = E.loadRecords(data.entities, { pivot = U.toT(piv), target = U.toT(S.hit.pos) })
            local cs = {}
            for _, uid in ipairs(created) do cs[#cs + 1] = E.snapshot(uid) end
            if #cs > 0 then H.push({ t = 'create', snaps = cs }) end
            return okcb(cb, { ok = true, n = #created })
        end
        if d.mode == 'replace' then
            H.clear()
            GS.endAllMapEdits()
            -- projeto aberto do servidor: guarda o id e a versão (para não sobrescrever o trabalho de outro staff)
            local pg = S.pendingGet
            if pg and data.name == pg.name then
                S.projectId, S.projectBase = pg.id, pg.updated
            else
                S.projectId, S.projectBase = nil, nil
            end
            S.pendingGet = nil
            GS.server('lock', { id = S.projectId }, function() end)
        end
        local created = E.loadProject(data, { replace = d.mode == 'replace' })
        if d.mode ~= 'replace' then
            local cs = {}
            for _, uid in ipairs(created) do cs[#cs + 1] = E.snapshot(uid) end
            if #cs > 0 then H.push({ t = 'create', snaps = cs }) end
        end
        GS.selSetList(created, false)
        if #created > 0 and d.frame ~= false then C.frameSelection() end
        return okcb(cb, { ok = true, n = #created })
    elseif op == 'new' then
        GS.endAllMapEdits()
        S.projectId, S.projectBase = nil, nil
        GS.server('lock', {}, function() end)
        E.clearAll()
        S.layers = { { id = 'default', name = 'Padrão', visible = true, locked = false } }
        S.activeLayer = 'default'
        S.projectName = d.name or ''
        S.dirty = false
        H.clear()
    elseif op == 'rename' then
        S.projectName = tostring(d.name or '')
        GS.markDb()
    elseif op == 'saved' then
        S.dirty = false
        if d.name then S.projectName = d.name end
        GS.markDb()
    elseif op == 'kvp' then
        -- bancos antigos do spooner guardados no KVP deste recurso
        local dbs = {}
        local h = StartFindKvp('DB_')
        while true do
            local k = FindKvp(h)
            if not k then break end
            local raw = GetResourceKvpString(k)
            if raw then dbs[#dbs + 1] = { name = k:sub(4), raw = raw } end
        end
        EndFindKvp(h)
        return okcb(cb, { dbs = dbs, favourites = GetResourceKvpString('favourites') })
    end
    okcb(cb)
end)

RegisterNUICallback('server', function(d, cb)
    local action, payload = d.action, d.payload or {}
    if (action == 'saveProject' or action == 'backup') and type(payload.data) ~= 'table' then
        payload.data = E.serialize()
        payload.name = payload.name or S.projectName
    end
    if action == 'saveProject' then
        local nm = payload.name or S.projectName
        if S.projectId and nm == S.projectName then payload.id, payload.base = S.projectId, S.projectBase end
        if S.forceName == nm and GetGameTimer() < (S.forceUntil or 0) then payload.force = true end
    end
    GS.server(action, payload, function(r)
        r = r or { ok = false }
        if action == 'get' and r.ok and r.record and r.record.kind == 'project' then
            S.pendingGet = { id = r.record.id, updated = r.record.updated, name = r.record.name }
        elseif action == 'saveProject' then
            if r.ok then
                S.projectId, S.projectBase, S.forceName = r.id, r.updated, nil
            elseif r.err == 'conflict' or r.err == 'locked' then
                S.forceName, S.forceUntil = payload.name, GetGameTimer() + 15000
                GS.toast(r.err == 'locked' and 't_save_locked' or 't_save_conflict', 'err', { n = r.by or '?' })
                r.handled = true
            end
        end
        if r.err == 'no_perm' then GS.toast('t_no_perm', 'err') r.handled = true end
        if r.err == 'rate' then GS.toast('t_rate', 'err') r.handled = true end
        cb(r)
    end)
end)

RegisterNUICallback('focusLost', function(_, cb)
    S.keys = {}
    cb({ ok = true })
end)
