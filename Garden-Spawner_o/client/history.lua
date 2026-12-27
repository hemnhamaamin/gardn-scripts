-- ============================================================================
--  Garden Spawner · desfazer / refazer
-- ============================================================================
local U, S, E = GS.U, GS.S, GS.E
local H = { undo = {}, redo = {}, max = 150 }
GS.H = H

function H.push(entry)
    if not entry then return end
    H.undo[#H.undo + 1] = entry
    if #H.undo > H.max then table.remove(H.undo, 1) end
    H.redo = {}
    GS.sendHistory()
end

function H.clear()
    H.undo, H.redo = {}, {}
    GS.sendHistory()
end

local function applyTransform(uid, t)
    local rec = S.db[uid]
    if not rec then return end
    rec.pos = U.deepcopy(t.pos)
    rec.rot = U.deepcopy(t.rot)
    local was = rec.attach
    rec.attach = t.attach and U.deepcopy(t.attach) or nil
    if was and not rec.attach then
        local ent = E.handle(uid)
        if ent then DetachEntity(ent, true, true) end
    end
    E.applyTransform(uid)
end

local function applySnapshot(uid, snap)
    local rec = S.db[uid]
    if not rec then
        E.restore(snap, true)
        return
    end
    if rec.model ~= snap.model or rec.kind ~= snap.kind then
        E.remove(uid)
        E.restore(snap, true)
        return
    end
    local keep = S.handles[uid]
    for k in pairs(rec) do rec[k] = nil end
    for k, v in pairs(U.deepcopy(snap)) do rec[k] = v end
    S.handles[uid] = keep
    if rec.attach then E.applyAttach(uid) else
        local ent = E.handle(uid)
        if ent and IsEntityAttached(ent) then DetachEntity(ent, true, true) end
        E.applyTransform(uid)
    end
    E.applyProps(uid)
end

local run
run = function(entry, dir)
    local t = entry.t
    if t == 'multi' then
        if dir == 'undo' then
            for i = #entry.list, 1, -1 do run(entry.list[i], dir) end
        else
            for i = 1, #entry.list do run(entry.list[i], dir) end
        end
    elseif t == 'transform' then
        for _, it in ipairs(entry.items) do
            applyTransform(it.uid, dir == 'undo' and it.a or it.b)
        end
    elseif t == 'create' or t == 'delete' then
        local spawnNow = (t == 'create' and dir == 'redo') or (t == 'delete' and dir == 'undo')
        if spawnNow then
            for _, s in ipairs(entry.snaps) do E.restore(s, true) end
            for _, s in ipairs(entry.snaps) do if s.attach then E.applyAttach(s.uid) end end
        else
            for _, s in ipairs(entry.snaps) do E.remove(s.uid) end
        end
    elseif t == 'props' then
        for _, it in ipairs(entry.items) do
            applySnapshot(it.uid, dir == 'undo' and it.a or it.b)
        end
    elseif t == 'world' then
        if dir == 'undo' then
            for i = #S.deleted, 1, -1 do
                local d = S.deleted[i]
                if d.model == entry.d.model and math.abs(d.x - entry.d.x) < 0.01 and math.abs(d.y - entry.d.y) < 0.01 then
                    table.remove(S.deleted, i)
                    break
                end
            end
            GS.toast('t_world_undo')
        else
            S.deleted[#S.deleted + 1] = U.deepcopy(entry.d)
            E.applyWorldDeletions(nil)
        end
    elseif t == 'gworld' then
        -- objetos do jogo removidos para todos (Pegar do mapa)
        if dir == 'undo' then
            GS.worldRestoreGlobal(entry.items)
            GS.toast('t_world_undo')
        else
            GS.worldRemoveGlobal(entry.items)
        end
    elseif t == 'layers' then
        S.layers = U.deepcopy(dir == 'undo' and entry.a or entry.b)
        for uid in pairs(S.db) do E.applyProps(uid) end
    end
end

function H.undoOne()
    local e = table.remove(H.undo)
    if not e then return false end
    run(e, 'undo')
    H.redo[#H.redo + 1] = e
    GS.markDb()
    GS.sendHistory()
    return true
end

function H.redoOne()
    local e = table.remove(H.redo)
    if not e then return false end
    run(e, 'redo')
    H.undo[#H.undo + 1] = e
    GS.markDb()
    GS.sendHistory()
    return true
end

-- Helpers para montar entradas
function H.transformStart(uids)
    local items = {}
    for _, uid in ipairs(uids) do
        local rec = S.db[uid]
        if rec then
            E.readTransform(uid)
            items[#items + 1] = { uid = uid, a = { pos = U.deepcopy(rec.pos), rot = U.deepcopy(rec.rot), attach = U.deepcopy(rec.attach) or false } }
        end
    end
    return items
end

function H.transformEnd(items)
    local changed = false
    for _, it in ipairs(items) do
        local rec = S.db[it.uid]
        if rec then
            E.readTransform(it.uid)
            it.b = { pos = U.deepcopy(rec.pos), rot = U.deepcopy(rec.rot), attach = U.deepcopy(rec.attach) or false }
            local a, b = it.a, it.b
            if math.abs(a.pos.x - b.pos.x) > 1e-4 or math.abs(a.pos.y - b.pos.y) > 1e-4 or math.abs(a.pos.z - b.pos.z) > 1e-4
                or math.abs(a.rot.x - b.rot.x) > 1e-3 or math.abs(a.rot.y - b.rot.y) > 1e-3 or math.abs(a.rot.z - b.rot.z) > 1e-3
                or json.encode(a.attach) ~= json.encode(b.attach) then
                changed = true
            end
        end
    end
    if changed then H.push({ t = 'transform', items = items }) end
    return changed
end

function H.propsStart(uids)
    local items = {}
    for _, uid in ipairs(uids) do
        local s = E.snapshot(uid)
        if s then items[#items + 1] = { uid = uid, a = s } end
    end
    return items
end

function H.propsEnd(items)
    local list = {}
    for _, it in ipairs(items) do
        local s = E.snapshot(it.uid)
        if s then
            it.b = s
            if json.encode(it.a) ~= json.encode(it.b) then list[#list + 1] = it end
        end
    end
    if #list > 0 then H.push({ t = 'props', items = list }) end
end
