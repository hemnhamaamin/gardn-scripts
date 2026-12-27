-- ============================================================================
--  Garden Spawner · equipe, mapas ao vivo e objetos do jogo removidos para todos
--  * vários staffs editando ao mesmo tempo (presença, donos das entidades, travas)
--  * mapas ao vivo: o servidor guarda o mapa e TODOS os jogadores veem (sem gerar recurso)
--  * objetos do jogo removidos para todos (com restaurar)
-- ============================================================================
local U, S, E, H, C = GS.U, GS.S, GS.E, GS.H, GS.C

local L = { maps = {}, spawned = {}, byHandle = {}, failed = {} }
GS.L = L
GS.world = {}          -- { m, x, y, z } objetos do jogo removidos para todos
GS.team = {}           -- staffs com o editor
S.perms = S.perms or {}
S.mapEdits = {}        -- id do mapa -> { name, layer, deleted }

local LIVE = Config.Live or {}
local function myId() return GetPlayerServerId(PlayerId()) end

-- ---------------------------------------------------------------------------
-- Donos das entidades
-- ---------------------------------------------------------------------------
-- Nome do staff dono da entidade (se não for você e ele ainda estiver no servidor)
function GS.isForeign(ent)
    if not ent or ent == 0 or not DoesEntityExist(ent) then return nil end
    if not NetworkGetEntityIsNetworked(ent) then return nil end
    local ok, st = pcall(function() return Entity(ent).state.gsOwner end)
    if not ok or type(st) ~= 'table' or not st.s or st.s == myId() then return nil end
    if GetPlayerFromServerId(st.s) == -1 then return nil end   -- saiu do servidor: o objeto fica "sem dono"
    return st.n or ('#' .. tostring(st.s))
end

-- Objeto de um mapa ao vivo? Devolve { id, i, x, n }
function GS.liveOf(ent)
    return ent and L.byHandle[ent] or nil
end

-- Fantasma, prévia e afins do próprio editor
function GS.isEditorTemp(ent)
    if S.preview and S.preview.ent == ent then return true end
    if GS.isPropsetGhost and GS.isPropsetGhost(ent) then return true end
    for _, g in ipairs(S.place.ghosts or {}) do if g.ent == ent then return true end end
    for _, g in ipairs(S.fill.preview or {}) do if g.ent == ent then return true end end
    return false
end

-- Nunca apagar como "objeto do jogo": coisas do editor, de outro staff ou de mapa ao vivo
function GS.isProtected(ent)
    if S.byHandle[ent] or L.byHandle[ent] then return true end
    if GS.isEditorTemp(ent) then return true end
    if NetworkGetEntityIsNetworked(ent) then
        local ok, st = pcall(function() return Entity(ent).state.gsOwner end)
        if ok and st ~= nil then return true end
    end
    return false
end

-- ---------------------------------------------------------------------------
-- Objetos do jogo removidos para todos
-- ---------------------------------------------------------------------------
RegisterNetEvent('gspawner:world', function(list)
    GS.world = type(list) == 'table' and list or {}
    if S.open then GS.send({ a = 'worldCount', n = #GS.world }) end
end)

function GS.worldRemoveGlobal(items)
    if not items or #items == 0 then return end
    local send = {}
    for _, d in ipairs(items) do
        GS.world[#GS.world + 1] = { m = d.model, x = d.x, y = d.y, z = d.z }
        send[#send + 1] = { model = d.model, x = d.x, y = d.y, z = d.z }
    end
    GS.server('worldRemove', { items = send }, function(r)
        if r and r.ok == false then GS.toast(r.err == 'no_perm' and 't_no_perm' or 't_world_err', 'err') end
    end)
end

function GS.worldRestoreGlobal(items)
    if not items or #items == 0 then return end
    local send = {}
    for _, d in ipairs(items) do send[#send + 1] = { model = d.model, x = d.x, y = d.y } end
    GS.server('worldRestore', { items = send }, function() end)
end

local function applyDeletions(list, center, me, maxD)
    for _, d in ipairs(list) do
        local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
        if x and y and z then
            local dp = vector3(x, y, z)
            if #(dp - center) < maxD or #(dp - me) < maxD then
                local h = GetClosestObjectOfType(x, y, z, 1.0, U.hash(d.m or d.model), false, false, false)
                if h and h ~= 0 and DoesEntityExist(h) and not GS.isProtected(h) then
                    SetEntityAsMissionEntity(h, true, true)
                    DeleteEntity(h)
                end
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Mapas ao vivo (streamer: cada jogador cria só o que está perto, alguns por vez)
-- ---------------------------------------------------------------------------
local function deleteLocal(h)
    if h and DoesEntityExist(h) then
        SetEntityAsMissionEntity(h, true, true)
        DeleteEntity(h)
    end
end

local function despawnMap(id)
    local sp = L.spawned[id]
    if not sp then return end
    for _, h in pairs(sp) do
        L.byHandle[h] = nil
        deleteLocal(h)
    end
    L.spawned[id] = {}
end
GS.despawnLiveMap = despawnMap

RegisterNetEvent('gspawner:maps', function(list)
    local incoming = {}
    for _, m in ipairs(type(list) == 'table' and list or {}) do
        if m.id then
            m.sig = json.encode(m.e or {})
            incoming[m.id] = m
        end
    end
    for id, old in pairs(L.maps) do
        local nm = incoming[id]
        if not nm or nm.sig ~= old.sig then despawnMap(id) end
    end
    L.maps = incoming
    L.failed = {}
    if S.open then GS.send({ a = 'mapsChanged' }) end
end)

-- grupos (kits) são da equipe toda: alguém salvou/apagou → atualiza a lista de quem está com o editor aberto
RegisterNetEvent('gspawner:kitsChanged', function()
    if S.open then GS.send({ a = 'kitsChanged' }) end
end)

RegisterNetEvent('gspawner:mapsState', function(list)
    for _, st in ipairs(type(list) == 'table' and list or {}) do
        local m = L.maps[st.id]
        if m then
            m.h = st.h and true or false
            if m.h then despawnMap(st.id) end
        end
    end
    if S.open then GS.send({ a = 'mapsChanged' }) end
end)

local function spawnLive(e)
    local model = U.hash(e.m)
    if e.k == 'p' and LIVE.Peds == false then return nil end
    if e.k == 'v' and LIVE.Vehicles == false then return nil end
    if not U.loadModel(model, LIVE.ModelTimeout or 6000) then return nil end
    local x, y, z = (e.p[1] or 0) + 0.0, (e.p[2] or 0) + 0.0, (e.p[3] or 0) + 0.0
    local rx, ry, rz = (e.r[1] or 0) + 0.0, (e.r[2] or 0) + 0.0, (e.r[3] or 0) + 0.0
    local ent
    if e.k == 'p' then
        ent = U.createPed(model, x, y, z, rz, false)
    elseif e.k == 'v' then
        ent = CreateVehicle(model, x, y, z, rz, false, false)
    else
        ent = U.createObject(model, x, y, z, false, true)
    end
    SetModelAsNoLongerNeeded(model)
    if not ent or ent == 0 then return nil end
    SetEntityAsMissionEntity(ent, true, true)
    SetEntityRotation(ent, rx, ry, rz, 2)
    FreezeEntityPosition(ent, not e.uf)
    if e.nc then SetEntityCollision(ent, false, false) end
    if e.iv then SetEntityVisible(ent, false) end
    if e.k == 'o' and type(e.l) == 'table' then
        if e.l.intensity then U.setLightsIntensity(ent, e.l.intensity) end
        if e.l.color then U.setLightsColor(ent, e.l.color.r or 255, e.l.color.g or 255, e.l.color.b or 255) end
        if e.l.type then U.setLightsType(ent, e.l.type) end
        if GS.noLeakApply then GS.noLeakApply(ent, e.l) end
    end
    if e.k == 'p' then
        local pd = e.pd or {}
        if pd.o and pd.o >= 0 then SetPedOutfitPreset(ent, pd.o, false) else U.randomOutfit(ent) end
        SetBlockingOfNonTemporaryEvents(ent, pd.b ~= false)
        SetEntityInvincible(ent, pd.i and true or false)
        if pd.sc and pd.sc ~= 1.0 then SetPedScale(ent, pd.sc + 0.0) end
        for _, w in ipairs(pd.w or {}) do U.giveWeapon(ent, GetHashKey(w)) end
        if pd.s and pd.s ~= '' then TaskStartScenarioInPlace(ent, GetHashKey(pd.s), -1)
        elseif pd.a then E.playAnim(ent, pd.a) end
    end
    return ent
end

CreateThread(function()
    Wait(1500)
    TriggerServerEvent('gspawner:sync')
    while true do
        local wait = 500
        if LIVE.Enabled ~= false and next(L.maps) then
            local me = GetEntityCoords(PlayerPedId())
            local center = S.open and S.camPos or me
            local sd, dd = LIVE.StreamDistance or 250.0, LIVE.DespawnDistance or 300.0
            local budget = LIVE.PerTick or 6
            local now = GetGameTimer()
            for id, m in pairs(L.maps) do
                L.spawned[id] = L.spawned[id] or {}
                local sp = L.spawned[id]
                if m.h or S.mapEdits[id] then
                    if next(sp) then despawnMap(id) end
                else
                    for i, e in ipairs(m.e or {}) do
                        local h = sp[i]
                        local p = vector3((e.p[1] or 0) + 0.0, (e.p[2] or 0) + 0.0, (e.p[3] or 0) + 0.0)
                        local d = math.min(#(p - center), #(p - me))
                        if h then
                            if d > dd or not DoesEntityExist(h) then
                                L.byHandle[h] = nil
                                deleteLocal(h)
                                sp[i] = nil
                            end
                        elseif d < sd and budget > 0 then
                            local key = id .. ':' .. i
                            if (L.failed[key] or 0) < now then
                                budget = budget - 1
                                local ent = spawnLive(e)
                                if ent then
                                    sp[i] = ent
                                    L.byHandle[ent] = { id = id, i = i, x = e.x or i, n = m.n }
                                else
                                    L.failed[key] = now + 30000
                                end
                            end
                        end
                    end
                end
            end
            if budget <= 0 then wait = 0 end
        end
        Wait(wait)
    end
end)

-- Laço lento: apagar objetos do jogo (lista geral + dos mapas) e manter os peds dos mapas no cenário
CreateThread(function()
    while true do
        Wait(1500)
        local me = GetEntityCoords(PlayerPedId())
        local center = S.open and S.camPos or me
        local maxD = Config.WorldRemoveDistance or 250.0
        if #GS.world > 0 then applyDeletions(GS.world, center, me, maxD) end
        for id, m in pairs(L.maps) do
            if m.d and #m.d > 0 then applyDeletions(m.d, center, me, maxD) end
            local sp = L.spawned[id]
            if sp then
                for i, h in pairs(sp) do
                    local e = m.e and m.e[i]
                    if e and e.k == 'p' and e.pd and e.pd.s and e.pd.s ~= '' and DoesEntityExist(h) and not IsPedDeadOrDying(h, true) then
                        if not U.isPedUsingScenarioHash(h, GetHashKey(e.pd.s)) then TaskStartScenarioInPlace(h, GetHashKey(e.pd.s), -1) end
                    end
                end
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for id in pairs(L.spawned) do despawnMap(id) end
end)

-- ---------------------------------------------------------------------------
-- Editar um mapa ao vivo dentro do editor (ele some para todos enquanto você edita)
-- ---------------------------------------------------------------------------
local function layerName(name) return ('Mapa: %s'):format(name or '?') end

local function ensureLayer(id, name)
    local layerId = 'map_' .. tostring(id)
    local l = GS.layerById(layerId)
    if not l then
        S.layers[#S.layers + 1] = { id = layerId, name = layerName(name), visible = true, locked = false }
    else
        l.name = layerName(name)
    end
    return layerId
end

local function uidsOfLayer(layerId)
    local out = {}
    for _, uid in ipairs(S.order) do
        if S.db[uid] and S.db[uid].layer == layerId then out[#out + 1] = uid end
    end
    return out
end

function GS.mapEditBegin(id, focus, cb)
    id = tonumber(id)
    if not id then return cb and cb({ ok = false }) end
    if S.mapEdits[id] then return cb and cb({ ok = true, already = true }) end
    GS.server('mapEditBegin', { id = id }, function(r)
        if not r or not r.ok then
            GS.toast(r and r.err == 'locked' and 't_map_locked' or (r and r.err == 'no_perm' and 't_no_perm' or 't_map_err'), 'err', { n = r and r.by or '' })
            return cb and cb(r or { ok = false })
        end
        local rec = r.record
        CreateThread(function()
            if L.maps[id] then L.maps[id].h = true end
            despawnMap(id)
            local layerId = ensureLayer(id, rec.name)
            S.activeLayer = layerId
            S.mapEdits[id] = { name = rec.name, layer = layerId, deleted = U.deepcopy((rec.data or {}).deleted or {}) }
            local byOld, byIndex, created = {}, {}, {}
            for i, ent in ipairs((rec.data or {}).entities or {}) do
                local r2 = U.deepcopy(ent)
                local old = r2.uid
                r2.uid = nil
                r2.layer = layerId
                local uid = E.restore(r2, false)
                if uid then
                    created[#created + 1] = uid
                    byIndex[i] = uid
                    if old then byOld[old] = uid end
                end
                if i % 25 == 0 then Wait(0) end
            end
            for _, uid in ipairs(created) do
                local rr = S.db[uid]
                if rr and rr.attach then
                    if rr.attach.to ~= -1 then rr.attach.to = byOld[rr.attach.to] end
                    if rr.attach.to then E.applyAttach(uid) else rr.attach = nil end
                end
            end
            GS.markDb()
            local f = focus and byIndex[tonumber(focus)]
            if f then GS.selSetList({ f }, false) end
            GS.toast('t_map_editing', 'ok', { n = rec.name, c = #created })
            GS.send({ a = 'mapsChanged' })
            if cb then cb({ ok = true, n = #created }) end
        end)
    end)
end

local function mergeDeleted(a, b)
    local out, seen = {}, {}
    for _, list in ipairs({ a or {}, b or {} }) do
        for _, d in ipairs(list) do
            local k = ('%s:%.2f:%.2f'):format(tostring(d.model), tonumber(d.x) or 0, tonumber(d.y) or 0)
            if not seen[k] then seen[k] = true out[#out + 1] = d end
        end
    end
    return out
end

-- Remove as entidades do mapa da cena e devolve o mapa para todos
function GS.mapEditEnd(id, cb)
    id = tonumber(id)
    local sess = id and S.mapEdits[id]
    if sess then
        for _, uid in ipairs(uidsOfLayer(sess.layer)) do E.remove(uid) end
        for i = #S.layers, 1, -1 do
            if S.layers[i].id == sess.layer then table.remove(S.layers, i) end
        end
        if S.activeLayer == sess.layer then S.activeLayer = 'default' end
        S.mapEdits[id] = nil
        H.clear()
        GS.markDb()
    end
    GS.server('mapEditEnd', { id = id }, function(r)
        GS.send({ a = 'mapsChanged' })
        if cb then cb(r or { ok = true }) end
    end)
end

function GS.endAllMapEdits()
    for id in pairs(S.mapEdits) do
        S.mapEdits[id] = nil
        GS.server('mapEditEnd', { id = id }, function() end)
    end
end

function GS.mapEditSave(id, finish, cb)
    id = tonumber(id)
    local sess = id and S.mapEdits[id]
    if not sess then return cb and cb({ ok = false, err = 'not_editing' }) end
    local data = E.serialize(uidsOfLayer(sess.layer))
    data.deleted = mergeDeleted(sess.deleted, S.deleted)
    GS.server('mapPublish', { id = id, name = sess.name, data = data, edit = not finish }, function(r)
        if not r or not r.ok then
            GS.toast(r and r.err == 'locked' and 't_map_locked' or 't_map_err', 'err', { n = r and r.by or '' })
            return cb and cb(r or { ok = false })
        end
        sess.deleted = data.deleted
        GS.toast('t_map_saved', 'ok', { n = sess.name, c = #data.entities })
        if finish then GS.mapEditEnd(id, cb) elseif cb then cb(r) end
    end)
end

-- Publica a cena (ou parte dela) como mapa ao vivo novo. As entidades viram a camada do mapa
-- e o mapa fica "em edição" por você até clicar em Terminar.
function GS.mapPublishScene(name, scope, hours, cb)
    local uids
    if scope == 'sel' then uids = U.deepcopy(S.sel)
    elseif scope and scope:sub(1, 6) == 'layer:' then uids = uidsOfLayer(scope:sub(7))
    else
        uids = {}
        for _, uid in ipairs(S.order) do
            local l = S.db[uid] and S.db[uid].layer or ''
            if l:sub(1, 4) ~= 'map_' then uids[#uids + 1] = uid end
        end
    end
    if #uids == 0 then GS.toast('t_map_empty', 'err') return cb and cb({ ok = false }) end
    local data = E.serialize(uids)
    data.deleted = (scope == 'all' or not scope) and U.deepcopy(S.deleted) or {}
    GS.server('mapPublish', { name = name, data = data, hours = hours, edit = true }, function(r)
        if not r or not r.ok then
            GS.toast(r and r.err == 'no_perm' and 't_no_perm' or 't_map_err', 'err')
            return cb and cb(r or { ok = false })
        end
        local layerId = ensureLayer(r.id, r.name)
        for _, uid in ipairs(uids) do if S.db[uid] then S.db[uid].layer = layerId end end
        S.mapEdits[r.id] = { name = r.name, layer = layerId, deleted = data.deleted }
        GS.markDb()
        GS.toast('t_map_published', 'ok', { n = r.name, c = #uids })
        GS.send({ a = 'mapsChanged' })
        if cb then cb({ ok = true, id = r.id }) end
    end)
end

-- Copia um mapa ao vivo para a cena (como projeto normal, o mapa continua igual)
function GS.mapCopyToScene(id, cb)
    GS.server('mapGet', { id = id }, function(r)
        if not r or not r.ok then return cb and cb(r or { ok = false }) end
        CreateThread(function()
            local created = E.loadRecords((r.record.data or {}).entities or {}, {})
            local cs = {}
            for _, uid in ipairs(created) do cs[#cs + 1] = E.snapshot(uid) end
            if #cs > 0 then H.push({ t = 'create', snaps = cs }) end
            GS.selSetList(created, false)
            if cb then cb({ ok = true, n = #created }) end
        end)
    end)
end

-- ---------------------------------------------------------------------------
-- Equipe: presença e marcadores dos outros staffs
-- ---------------------------------------------------------------------------
RegisterNetEvent('gspawner:team', function(list)
    GS.team = type(list) == 'table' and list or {}
    if S.open then GS.send({ a = 'team', list = GS.team, me = myId() }) end
end)

local lastPresence = 0
function GS.teamTick(now)
    if now - lastPresence < 1000 then return end
    lastPresence = now
    TriggerServerEvent('gspawner:presence', { open = true, p = S.projectName, c = { S.camPos.x, S.camPos.y, S.camPos.z } })
end

function GS.presenceClose()
    local p = GetEntityCoords(PlayerPedId())
    TriggerServerEvent('gspawner:presence', { open = false, p = S.projectName, c = { p.x, p.y, p.z } })
end

function GS.drawTeam()
    local T = Config.Team or {}
    if T.ShowOthers ~= false then
        local maxD = T.ShowDistance or 400.0
        local me = myId()
        for _, e in ipairs(GS.team) do
            if e.s ~= me and e.open and type(e.c) == 'table' then
                local p = vector3((e.c[1] or 0) + 0.0, (e.c[2] or 0) + 0.0, (e.c[3] or 0) + 0.0)
                if #(p - S.camPos) < maxD then
                    U.drawCross(p, 0.35, 242, 150, 50, 255)
                    U.drawText3d(p + vector3(0.0, 0.0, 0.45), (e.n or '?') .. ((e.p and e.p ~= '') and (' · ' .. e.p) or ''), 0.3)
                end
            end
        end
    end
    -- embaixo do mouse: objeto de outro staff ou de mapa ao vivo
    local h = S.hoverEnt
    if h and h ~= 0 and not S.byHandle[h] and DoesEntityExist(h) then
        local other = GS.isForeign(h)
        if other then
            U.drawBox(h, 242, 150, 50, 230)
            U.drawText3d(GetEntityCoords(h) + vector3(0.0, 0.0, 0.6), other, 0.3)
        else
            local live = L.byHandle[h]
            if live then
                U.drawBox(h, 170, 120, 240, 230)
                U.drawText3d(GetEntityCoords(h) + vector3(0.0, 0.0, 0.6), layerName(live.n), 0.3)
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Interface: abas Mapas e Equipe + ferramentas extras
-- ---------------------------------------------------------------------------
local function okcb(cb, r) r = r or {} if r.ok == nil then r.ok = true end cb(r) end

local function movable()
    return GS.movableSelection()
end

RegisterNUICallback('team', function(d, cb)
    local op = d.op
    if op == 'state' then
        local edits = {}
        for id, s in pairs(S.mapEdits) do edits[#edits + 1] = { id = id, name = s.name } end
        local spawned = 0
        for _, sp in pairs(L.spawned) do for _ in pairs(sp) do spawned = spawned + 1 end end
        return okcb(cb, { edits = edits, world = #GS.world, spawned = spawned, team = GS.team, me = myId(), perms = S.perms })
    elseif op == 'publish' then
        GS.mapPublishScene(tostring(d.name or ''), d.scope, tonumber(d.hours), function(r) okcb(cb, r) end)
        return
    elseif op == 'edit' then
        GS.mapEditBegin(d.id, d.focus, function(r) okcb(cb, r) end)
        return
    elseif op == 'save' then
        GS.mapEditSave(d.id, d.finish, function(r) okcb(cb, r) end)
        return
    elseif op == 'end' then
        GS.mapEditEnd(d.id, function(r) okcb(cb, r) end)
        return
    elseif op == 'copy' then
        GS.mapCopyToScene(tonumber(d.id), function(r) okcb(cb, r) end)
        return
    elseif op == 'gotoMap' then
        local m = L.maps[tonumber(d.id)]
        local e = m and m.e and m.e[1]
        if e then C.gotoPos(vector3(e.p[1] + 0.0, e.p[2] + 0.0, e.p[3] + 0.0)) return okcb(cb) end
        GS.server('mapGet', { id = tonumber(d.id) }, function(r)
            local ent = r and r.ok and r.record and r.record.data and r.record.data.entities and r.record.data.entities[1]
            if ent and ent.pos then C.gotoPos(U.fromT(ent.pos)) end
            okcb(cb, { ok = ent ~= nil })
        end)
        return
    elseif op == 'gotoPos' then
        local p = d.pos
        if type(p) == 'table' then C.gotoPos(vector3((tonumber(p[1] or p.x) or 0) + 0.0, (tonumber(p[2] or p.y) or 0) + 0.0, (tonumber(p[3] or p.z) or 0) + 0.0)) end
    elseif op == 'worldAll' then
        -- conta-gotas > Remover para todos
        local ent = S.eyedrop
        if not ent or ent == 0 or not DoesEntityExist(ent) or S.byHandle[ent] or GetEntityType(ent) ~= 3 then return okcb(cb, { ok = false }) end
        local other = GS.isForeign(ent)
        if other then GS.toast('t_foreign', 'err', { n = other }) return okcb(cb, { ok = false }) end
        if L.byHandle[ent] then GS.toast('t_is_live', 'err') return okcb(cb, { ok = false }) end
        local p = GetEntityCoords(ent)
        local item = { model = GetEntityModel(ent), x = p.x, y = p.y, z = p.z }
        U.requestControl(ent)
        SetEntityAsMissionEntity(ent, true, true)
        DeleteEntity(ent)
        GS.worldRemoveGlobal({ item })
        H.push({ t = 'gworld', items = { item } })
        S.eyedrop = nil
        GS.toast('t_world_removed', 'ok', { n = 1 })
    elseif op == 'similar' then
        local a = S.active and S.db[S.active]
        if not a then return okcb(cb, { n = 0 }) end
        local list = {}
        for _, uid in ipairs(S.order) do
            if S.db[uid].model == a.model and GS.selectable(uid) then list[#list + 1] = uid end
        end
        GS.selSetList(list, false)
        return okcb(cb, { n = #list })
    elseif op == 'nearby' then
        local a = S.active and S.db[S.active]
        if not a then return okcb(cb, { n = 0 }) end
        E.readTransform(S.active)
        local c = U.fromT(a.pos)
        local r = tonumber(d.radius) or 10.0
        local list = {}
        for _, uid in ipairs(S.order) do
            if GS.selectable(uid) then
                E.readTransform(uid)
                if #(U.fromT(S.db[uid].pos) - c) <= r then list[#list + 1] = uid end
            end
        end
        GS.selSetList(list, false)
        return okcb(cb, { n = #list })
    elseif op == 'captureYaw' then
        local yaw
        if S.active and S.db[S.active] then
            E.readTransform(S.active)
            yaw = S.db[S.active].rot.z
        elseif S.eyedrop and S.eyedrop ~= 0 and DoesEntityExist(S.eyedrop) then
            yaw = GetEntityRotation(S.eyedrop, 2).z
        elseif S.hit.ok and math.abs(S.hit.normal.z) < 0.5 then
            local n = S.hit.normal
            yaw = math.deg(math.atan(-n.x, n.y))
        end
        if not yaw then return okcb(cb, { ok = false }) end
        S.capturedYaw = U.wrap180(yaw)
        return okcb(cb, { yaw = S.capturedYaw })
    elseif op == 'applyYaw' then
        if not S.capturedYaw then return okcb(cb, { ok = false }) end
        local uids = movable()
        if #uids == 0 then return okcb(cb, { ok = false }) end
        local add = tonumber(d.add) or 0.0
        local hist = H.transformStart(uids)
        for _, uid in ipairs(uids) do
            local rec = S.db[uid]
            rec.rot.z = U.wrap180(S.capturedYaw + add)
            E.applyTransform(uid)
        end
        H.transformEnd(hist)
        GS.markSel()
        return okcb(cb, { n = #uids })
    elseif op == 'hideSel' or op == 'showSel' then
        GS.setProp('visible', op == 'showSel')
    end
    okcb(cb)
end)

-- ---------------------------------------------------------------------------
-- Exports para outros recursos (cliente)
--   exports['Garden-Spawner']:open()  · close()  · isOpen()  · getObjects()  · getLiveCount()
-- ---------------------------------------------------------------------------
exports('open', function() if not S.open then TriggerServerEvent('gspawner:open') end end)
exports('close', function() GS.close() end)
exports('isOpen', function() return S.open end)
exports('getObjects', function() return E.serialize().entities end)
exports('getLiveCount', function()
    local n = 0
    for _, sp in pairs(L.spawned) do for _ in pairs(sp) do n = n + 1 end end
    return n
end)
