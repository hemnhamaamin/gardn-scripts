-- ============================================================================
--  Garden Pets · cliente (mundo) / client (world)
--   mira (clique), modo posicionar (GardenPlace), pontos (loja e veterinário), comedouro, caminha e gaiola
-- ============================================================================

-- ---------------------------------------------------------------------------
-- mira (raycast da câmera) / crosshair raycast
-- ---------------------------------------------------------------------------
local function rotToDir(r)
    local z, x = math.rad(r.z), math.rad(r.x)
    local n = math.abs(math.cos(x))
    return vector3(-math.sin(z) * n, math.cos(z) * n, math.sin(x))
end
GPE.rotToDir = rotToDir
function GPE.aimRay(dist, ignore)
    local cam = GetGameplayCamCoord()
    local dest = cam + rotToDir(GetGameplayCamRot(2)) * (dist or 25.0)
    local h = StartShapeTestRay(cam.x, cam.y, cam.z, dest.x, dest.y, dest.z, -1, ignore or PlayerPedId(), 0)
    local _, hit, endc, _, ent = GetShapeTestResult(h)
    if hit == 1 or hit == true then return endc, ent end
    return nil, nil
end
function GPE.aimPos(dist)
    local cam = GetGameplayCamCoord()
    local dest = cam + rotToDir(GetGameplayCamRot(2)) * (dist or 25.0)
    local h = StartShapeTestRay(cam.x, cam.y, cam.z, dest.x, dest.y, dest.z, 1 | 16, PlayerPedId(), 0)
    local _, hit, endc = GetShapeTestResult(h)
    if hit == 1 or hit == true then return endc end
    return nil
end

-- livres enquanto mira/posiciona: câmera, andar, correr, pular, agachar / free while aiming: camera, walk, run, jump, crouch
GPE.FREE = { 0xA987235F, 0xD2047988, 0x4D8FB4C1, 0xFDA83190, 0x8FFC75D6, 0xD9D0E1C0, 0xDB096B85 }

-- modo posicionar / placement mode  · padrão Garden-UI (GardenPlace, de @Garden-UI/client/place.lua)
--   clique coloca · roda gira · ↑ ↓ altura · Ctrl fino · botão direito / X volta (nada de E)
--   o = { title, sub, model, npc, onPlace = function(pos) return true end, after, maxDist }
local placing = false
function GPE.placeMode(o)
    if placing then return end
    if type(GardenPlace) ~= 'function' then
        GPE.notify(GPE.lang() == 'en' and 'Garden-UI place tool not loaded (@Garden-UI/client/place.lua).' or 'Ferramenta de colocar do Garden-UI não carregou (@Garden-UI/client/place.lua).', 'error')
        if o.after then CreateThread(o.after) end
        return
    end
    placing = true
    GPE.aiming = true
    CreateThread(function()
        local title = o.title or GPE.T('place_title')
        if o.sub and o.sub ~= '' then title = title .. ' · ' .. o.sub end
        local model = o.npc or o.model
        while placing do
            local ok, r = pcall(GardenPlace, { title = title, models = o.models or (model and { model } or {}), ped = o.npc ~= nil, dist = math.max(o.maxDist or 25.0, 8.0) })
            if not ok or not r or not r.x then break end
            local pos = { x = r.x, y = r.y, z = r.z, h = (r.h or 0.0) % 360.0, model = r.model }
            if o.maxDist and #(vector3(pos.x, pos.y, pos.z) - GetEntityCoords(PlayerPedId())) > o.maxDist then
                GPE.notify(GPE.lang() == 'en' and 'Too far. Come closer.' or 'Longe demais. Chegue mais perto.', 'error')
            elseif o.onPlace(pos) then
                break
            end
            Wait(100)
        end
        placing = false
        GPE.aiming = false
        if o.after then o.after() end
    end)
end

-- mira em alvo / target picker
--   mode: 'spot' (lugar) · 'animal' · 'target' (pessoa ou bicho)
function GPE.aimSelect(mode, title, opts)
    if GPE.aiming then return nil end
    opts = opts or {}
    GPE.aiming = true
    local result, done = nil, false
    local range = opts.range or 40.0
    local L = GPE.T
    while not done do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true) -- voz (push to talk) continua funcionando
        for _, c in ipairs(GPE.FREE) do EnableControlAction(0, c, true) end
        local me = PlayerPedId()
        local pos, ent = GPE.aimRay(mode == 'spot' and 60.0 or range + 20.0, opts.ignore or me)
        local lock, sub = false, L('aim_none')
        local okEnt = ent and GetEntityType(ent) == 1 and ent ~= me and not IsEntityDead(ent) and #(GetEntityCoords(ent) - GetEntityCoords(me)) <= range
            and not (Entity(ent).state.gpePet and Entity(ent).state.gpePet.owner == GetPlayerServerId(PlayerId()))
        if mode == 'animal' then
            if okEnt and not IsPedHuman(ent) then lock = true sub = L('t_animal') end
        elseif mode == 'target' then
            if okEnt then lock = true sub = IsPedAPlayer(ent) and L('t_player') or (IsPedHuman(ent) and L('t_person') or L('t_animal')) end
        elseif pos then
            lock = true sub = L('aim_here')
            Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.6, 0.6, 1.2, 43, 181, 216, 140, false, false, 2, false, nil, nil, false)
        end
        if lock and mode ~= 'spot' then
            local c = GetEntityCoords(ent)
            Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, c.x, c.y, c.z - 0.9, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.4, 1.4, 0.15, 255, 90, 106, 120, false, false, 2, false, nil, nil, false)
        end
        SendNUIMessage({ action = 'aim', show = true, lock = lock, title = title, target = sub, info = opts.info or '',
            keys = { { GPE.lang() == 'en' and 'Click' or 'Clique', L(opts.key or 'k_send') }, { 'X', L('k_back') } } })
        DisablePlayerFiring(me, true)
        if IsDisabledControlJustPressed(0, Config.Keys.confirm) and lock then result = mode == 'spot' and pos or ent done = true end
        if IsDisabledControlJustPressed(0, Config.Keys.cancel) or IsDisabledControlJustPressed(0, Config.Keys.back or 0xF84FA74F) then done = true end
    end
    SendNUIMessage({ action = 'aim', show = false })
    GPE.aiming = false
    return result
end

-- mestre: novo ponto / mover ponto
function GPE.adminPlace(d)
    local t = Config.PointTypes[d.type or '']
    if not t then return end
    local mode = d.mode or t.mode
    GPE.placeMode({
        title = LL(t.label, GPE.lang()), sub = d.id and ('#' .. d.id) or (GPE.lang() == 'en' and 'new spot' or 'novo ponto'),
        model = mode == 'prop' and t.prop or nil, npc = (mode == 'npc' and t.npc) or t.ghost or nil, extras = t.extras,
        onPlace = function(pos)
            local r = GPE.rpc('admin', { op = 'pointSave', point = { id = d.id, type = d.type, mode = mode, label = d.label, pos = pos } })
            return r and r.ok
        end,
        after = function() Wait(200) GPE.open('admin') end,
    })
end

-- item: comedouro, caminha, gaiola / placeable items
RegisterNetEvent('gpe:placeAim', function(kind, item)
    local def = Config.Places[kind]
    if not def or GPE.view then return end
    GPE.placeMode({
        title = GPE.T('place_title'), sub = LL(def.label, GPE.lang()) .. (def.point and (GPE.lang() == 'en' and ' · G: point only' or ' · G: só o ponto') or ''),
        model = def.prop, models = def.point and { def.prop, '' } or nil, maxDist = 8.0,
        onPlace = function(pos)
            local r = GPE.rpc('placeSave', { kind = kind, pos = pos })
            if r and r.ok then CreateThread(function() GPE.setBusy(true) Wait(GPE.play('place')) GPE.stopAnim() GPE.setBusy(false) end) end
            return r and r.ok
        end,
    })
end)

-- ---------------------------------------------------------------------------
-- objetos e NPCs (locais, só perto) / props & NPCs (local, only nearby)
-- ---------------------------------------------------------------------------
local spawned = {}
local blips = {}
local function spawnPoint(key, def, x, y, z, h)
    local ents = {}
    if def.mode == 'npc' then
        local m = (def.npc and GPE.loadModel(def.npc)) or (def.npcFallback and GPE.loadModel(def.npcFallback)) or GPE.loadModel(Config.NpcFallback)
        if m then
            local p = CreatePed(m, x, y, z, h, false, false, false, false)
            Citizen.InvokeNative(0x283978A15512B2FE, p, true)
            SetEntityInvincible(p, true)
            SetBlockingOfNonTemporaryEvents(p, true)
            FreezeEntityPosition(p, true)
            SetModelAsNoLongerNeeded(m)
            if def.scenario then TaskStartScenarioInPlace(p, joaat(def.scenario), -1, true, false, false, false) end
            ents[#ents + 1] = p
        end
    elseif def.mode == 'prop' and def.prop then
        local m = GPE.loadModel(def.prop)
        if m then
            local o = CreateObject(m, x, y, z, false, false, false, false, true)
            if o and o ~= 0 then SetEntityCoordsNoOffset(o, x, y, z, false, false, false) end   -- altura exata (sem subir) / exact height (no lift)
            SetEntityHeading(o, h)
            FreezeEntityPosition(o, true)
            SetModelAsNoLongerNeeded(m)
            ents[#ents + 1] = o
        end
    end
    -- objetos de enfeite em volta / decoration around
    for _, ex in ipairs(def.extras or {}) do
        local em = GPE.loadModel(ex[1])
        if em then
            local rad = math.rad(h)
            local ox, oy = ex[2] * math.cos(rad) - ex[3] * math.sin(rad), ex[2] * math.sin(rad) + ex[3] * math.cos(rad)
            local e = CreateObject(em, x + ox, y + oy, z + (ex[4] or 0.0), false, false, false, false, true)
            if e and e ~= 0 then SetEntityCoordsNoOffset(e, x + ox, y + oy, z + (ex[4] or 0.0), false, false, false) end   -- altura exata (sem subir) / exact height (no lift)
            SetEntityHeading(e, h + (ex[5] or 0.0))
            PlaceObjectOnGroundProperly(e)
            FreezeEntityPosition(e, true)
            SetModelAsNoLongerNeeded(em)
            ents[#ents + 1] = e
        end
    end
    spawned[key] = { ents = ents }
end
local function spawnPlace(key, pl)
    local def = Config.Places[pl.kind]
    if not def then return end
    local ents = {}
    local m = pl.pm ~= '' and GPE.loadModel(def.prop) or nil   -- 04/12: '' = só o ponto
    local obj
    if m then
        obj = CreateObject(m, pl.x, pl.y, pl.z, false, false, false, false, true)
        if obj and obj ~= 0 then SetEntityCoordsNoOffset(obj, pl.x, pl.y, pl.z, false, false, false) end   -- altura exata (sem subir) / exact height (no lift)
        SetEntityHeading(obj, pl.h or 0.0)
        FreezeEntityPosition(obj, true)
        SetModelAsNoLongerNeeded(m)
        ents[#ents + 1] = obj
    end
    -- pássaro morando na gaiola / bird living in the cage
    if pl.kind == 'cage' and pl.bird and obj then
        local bm = GPE.loadModel(pl.bird.model)
        if bm then
            local off = def.bird or { 0.0, 0.0, 0.3 }
            local c = GetOffsetFromEntityInWorldCoords(obj, off[1], off[2], off[3])
            local b = CreatePed(bm, c.x, c.y, c.z, pl.h or 0.0, false, false, false, false)
            Citizen.InvokeNative(0x77FF8D35EEC6BBC4, b, math.max(0, (pl.bird.coat or 1) - 1), false)
            SetEntityInvincible(b, true)
            SetBlockingOfNonTemporaryEvents(b, true)
            SetEntityCollision(b, false, false)
            FreezeEntityPosition(b, true)
            pcall(Citizen.InvokeNative, 0x25ACFC650B65C538, b, 0.7)
            if pl.bird.sc then TaskStartScenarioInPlace(b, joaat(pl.bird.sc), -1, true, false, false, false) end
            SetModelAsNoLongerNeeded(bm)
            ents[#ents + 1] = b
        end
    end
    spawned[key] = { ents = ents, place = pl }
end
local function despawn(key)
    local s = spawned[key]
    if not s then return end
    for _, e in ipairs(s.ents) do if DoesEntityExist(e) then DeleteEntity(e) end end
    spawned[key] = nil
end

local function refreshBlips()
    for _, b in ipairs(blips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    blips = {}
    for _, p in ipairs(GlobalState.gpePoints or {}) do
        local t = Config.PointTypes[p.type]
        if t and t.blip and t.blip ~= '' then
            local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, p.x, p.y, p.z)
            local name = (p.label and p.label ~= '') and p.label or LL(t.label, GPE.lang())
            SetBlipSprite(b, joaat(t.blip), true)
            Citizen.InvokeNative(0x9CB1A1623062F402, b, name)
            -- o admin edita esse blip no /chaves → Scripts (Garden-Chaves) / editable in /chaves → Scripts
            if GetResourceState('Garden-Chaves') == 'started' then
                local ok, r = pcall(function() return exports['Garden-Chaves']:track(b, 'ponto:' .. p.id, { name = name, sprite = t.blip, x = p.x, y = p.y, z = p.z }) end)
                if ok then b = r end
            end
            blips[#blips + 1] = b
        end
    end
end
AddStateBagChangeHandler('gpePoints', 'global', function() SetTimeout(200, refreshBlips) end)
AddEventHandler('onClientResourceStart', function(r) if r == 'Garden-Chaves' then SetTimeout(3000, refreshBlips) end end)
CreateThread(function() Wait(3000) refreshBlips() end)

CreateThread(function()
    while true do
        local me = GetEntityCoords(PlayerPedId())
        local want = {}
        for _, p in ipairs(GlobalState.gpePoints or {}) do
            local t = Config.PointTypes[p.type]
            if t and #(me - vector3(p.x, p.y, p.z)) < Config.SpawnRange then
                local def = { mode = p.mode or t.mode, prop = t.prop, npc = t.npc, npcFallback = t.npcFallback, extras = t.extras, scenario = t.scenario }
                local key = ('pt:%s:%s:%.2f:%.2f:%.2f:%.1f'):format(p.id, def.mode, p.x, p.y, p.z, p.h or 0)
                want[key] = true
                if not spawned[key] then spawnPoint(key, def, p.x, p.y, p.z, p.h or 0.0) end
            end
        end
        for _, pl in ipairs(GlobalState.gpePlaces or {}) do
            if pl.hs == LocalPlayer.state.imvHouse and #(me - vector3(pl.x, pl.y, pl.z)) < Config.SpawnRange then
                local key = ('pl:%s:%.2f:%.2f:%s'):format(pl.id, pl.x, pl.y, pl.bird and (pl.bird.id .. pl.bird.model) or '-')
                want[key] = true
                if not spawned[key] then spawnPlace(key, pl) else spawned[key].place = pl end
            end
        end
        for key in pairs(spawned) do if not want[key] then despawn(key) end end
        Wait(1500)
    end
end)
GPE.onCleanup(function() for key in pairs(spawned) do despawn(key) end for _, b in ipairs(blips) do if DoesBlipExist(b) then RemoveBlip(b) end end end)

-- ---------------------------------------------------------------------------
-- ALT perto dos pontos e objetos / ALT near points & objects
-- ---------------------------------------------------------------------------
local myId = nil
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local c = GetEntityCoords(ped)
        local L = GPE.lang()
        -- pontos / points
        local best, bd = nil, 99.0
        for _, p in ipairs(GlobalState.gpePoints or {}) do
            local t = Config.PointTypes[p.type]
            local d = #(c - vector3(p.x, p.y, p.z))
            if t and not t.showcase and d <= (t.range or 2.6) and d < bd then best, bd = p, d end
        end
        if best and not GPE.view and not GPE.busy() then
            local t = Config.PointTypes[best.type]
            local title = (best.label and best.label ~= '') and best.label or LL(t.label, L)
            GPE.offer('point', title, { { LL(t.prompt, L), function() GPE.open(best.type == 'vet' and 'vet' or best.type == 'abrigo' and 'shelter' or 'shop') end } })
        else
            GPE.offer('point', nil)
        end
        -- objetos colocados / placed objects
        local pl, pd = nil, 99.0
        for _, x in ipairs(GlobalState.gpePlaces or {}) do
            local d = #(c - vector3(x.x, x.y, x.z))
            if x.hs == LocalPlayer.state.imvHouse and d <= 2.2 and d < pd then pl, pd = x, d end
        end
        if pl and not GPE.view and not GPE.busy() then
            local def = Config.Places[pl.kind]
            local owner = GPE.myOwner and GPE.myOwner() or nil
            local items = {}
            local title = LL(def.label, L)
            local as = def.as or pl.kind                      -- 04/12: móveis novos funcionam como comedouro / caminha
            if as == 'bowl' then
                title = title .. ' · ' .. (pl.food or 0)
                items[#items + 1] = { GPE.T('alt_bowl_fill'), function() GPE.rpc('bowlFill', { id = pl.id }) end }
                for _, p in ipairs(GPE.outList and GPE.outList() or {}) do
                    if not p.info.bird then items[#items + 1] = { GPE.T('alt_bowl_eat') .. ' · ' .. p.info.name, function() GPE.goEat(p.info.id, pl) end } end
                end
            elseif as == 'bed' then
                for _, p in ipairs(GPE.outList and GPE.outList() or {}) do
                    if not p.info.bird then items[#items + 1] = { GPE.T('alt_bed') .. ' · ' .. p.info.name, function() GPE.goSleep(p.info.id, pl) end } end
                end
            elseif pl.kind == 'cage' then
                if pl.bird then
                    title = title .. ' · ' .. (pl.bird.name or '')
                    items[#items + 1] = { GPE.T('alt_cage_out'), function() GPE.rpc('cageOut', { place = pl.id }) end }
                else
                    for _, p in ipairs(GPE.outList and GPE.outList() or {}) do
                        if p.info.can and p.info.can.cage then items[#items + 1] = { GPE.T('alt_cage_in') .. ' · ' .. p.info.name, function() GPE.rpc('cageIn', { place = pl.id, id = p.info.id }) end } end
                    end
                end
            end
            items[#items + 1] = { GPE.T('alt_pick'), function() GPE.rpc('placePick', { id = pl.id }) end }
            GPE.offer('place', title, items)
        else
            GPE.offer('place', nil)
        end
        Wait(500)
    end
end)
