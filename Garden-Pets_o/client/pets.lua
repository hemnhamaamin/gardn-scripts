-- ============================================================================
--  Garden Pets · cliente (pets fora) / client (pets out)
--   chamar · seguir/ficar · ALT perto do pet · roda rápida · truques · adestramento
--   desmaio · grupo aliado (nunca ataca o dono) · pássaro no ombro
-- ============================================================================
local Pets = {}     -- [id] = { ent, info, mode, blip, slot }
GPE.Pets_ = Pets

function GPE.petEnt(id) local p = Pets[tonumber(id)] return p and DoesEntityExist(p.ent) and p.ent or nil end
function GPE.outList()
    local list = {}
    for _, p in pairs(Pets) do if DoesEntityExist(p.ent) then list[#list + 1] = p end end
    table.sort(list, function(a, b) return a.slot < b.slot end)
    return list
end
function GPE.petOf(id) return Pets[tonumber(id)] end
function GPE.allPets() return Pets end

-- grupo aliado: pet e dono não brigam / ally group: pet and owner never fight
local allyGrp = nil
local function allyGroup()
    if not allyGrp then
        local ok, a, b = pcall(AddRelationshipGroup, 'GPE_PETS')
        allyGrp = (ok and type(b) == 'number' and b ~= 0 and b) or (ok and type(a) == 'number' and a ~= 0 and a) or joaat('GPE_PETS')
    end
    local pg = GetPedRelationshipGroupHash(PlayerPedId())
    SetRelationshipBetweenGroups(0, allyGrp, pg)
    SetRelationshipBetweenGroups(0, pg, allyGrp)
    SetRelationshipBetweenGroups(0, allyGrp, allyGrp)
    return allyGrp
end

local OFFS = { { -1.2, -1.4 }, { 1.2, -1.6 }, { 0.0, -2.6 }, { -1.8, -2.8 }, { 1.8, -2.9 }, { 0.0, -3.8 } }
local function freeSlot() for i = 1, 6 do local used = false for _, p in pairs(Pets) do if p.slot == i then used = true end end if not used then return i end end return 6 end

-- ---------------------------------------------------------------------------
-- ordens básicas / basic orders
-- ---------------------------------------------------------------------------
local function onShoulder(p) return p and p.mode == 'shoulder' end
-- posição no ombro: a que o dono ajustou > a da espécie (pássaros) > a do tipo de bicho > a padrão
-- shoulder spot: the one the owner tuned > species (birds) > animal kind > default
local function shoulderFit(p)
    local info = p.info or {}
    if info.shoulderFit then return info.shoulderFit end
    if info.shoulder then return info.shoulder end   -- da espécie (pássaros, esquilo) / species own
    return (Config.ShoulderKinds or {})[info.kind or ''] or Config.Shoulder
end
GPE.shoulderFitOf = shoulderFit
-- cópia local presa no ombro (o pet de rede fica invisível enquanto está no ombro, para todos)
-- local copy on the shoulder (the networked pet stays invisible for everyone while on the shoulder)
local function shoulderPose(info, s)
    local pose = s and s.sc or ((Config.ShoulderKinds or {})[info.kind or ''] or {}).sc
    return (not info.bird) and pose and info.sc and info.sc[pose] or nil
end
local function cloneOn(c, ped, model, coat, scale, pos, rot, sc)
    if c and (not DoesEntityExist(c.ent) or c.model ~= model) then
        if DoesEntityExist(c.ent) then SetEntityAsMissionEntity(c.ent, true, true) DeleteEntity(c.ent) end
        c = nil
    end
    if not c then
        local m = GPE.loadModel(model)
        if not m then return nil end
        local pc = GetEntityCoords(ped)
        local e = CreatePed(m, pc.x, pc.y, pc.z + 1.0, 0.0, false, false, false, false)
        SetModelAsNoLongerNeeded(m)
        if not e or e == 0 then return nil end
        GPE.applyLook(e, { coat = coat, scale = scale })
        SetEntityInvincible(e, true)
        SetBlockingOfNonTemporaryEvents(e, true)
        SetEntityCollision(e, false, false)
        SetEntityAsMissionEntity(e, true, true)
        c = { ent = e, model = model }
    end
    if IsEntityAttached(c.ent) then DetachEntity(c.ent, true, false) end
    AttachEntityToEntity(c.ent, ped, 0, pos[1] + 0.0, pos[2] + 0.0, pos[3] + 0.0, rot[1] + 0.0, rot[2] + 0.0, rot[3] + 0.0, false, false, false, true, 2, true)
    if sc and c.sc ~= sc then c.sc = sc pcall(TaskStartScenarioInPlace, c.ent, joaat(sc), -1, true, false, false, false) end
    return c
end
local function cloneOff(c) if c and DoesEntityExist(c.ent) then SetEntityAsMissionEntity(c.ent, true, true) DeleteEntity(c.ent) end end
GPE.cloneOn, GPE.cloneOff = cloneOn, cloneOff

local function attachShoulder(p, s)
    local ped = PlayerPedId()
    local pos, rot = s.pos or { 0, 0, 0 }, s.rot or { 0, 0, 0 }
    -- 'root' = preso no corpo (números em relação ao corpo, não giram com a animação) / body-relative
    local bone = (not s.bone or s.bone == 'root') and 0 or GetEntityBoneIndexByName(ped, s.bone)
    if IsEntityAttached(p.ent) then DetachEntity(p.ent, true, false) end
    AttachEntityToEntity(p.ent, ped, bone, pos[1] + 0.0, pos[2] + 0.0, pos[3] + 0.0, rot[1] + 0.0, rot[2] + 0.0, rot[3] + 0.0, false, false, false, true, 2, true)
    p.att = { pos = { pos[1], pos[2], pos[3] }, rot = { rot[1], rot[2], rot[3] }, sc = s.sc }
    SetEntityVisible(p.ent, false)   -- rede: some pra todos; cada um vê a cópia / network: hidden for all; everyone sees the copy
    p.clone = cloneOn(p.clone, ped, p.info.model, p.info.coat, p.info.scale, pos, rot, shoulderPose(p.info, s))
    if GPE.shoulderSync then GPE.shoulderSync() end
end
GPE.attachShoulder = attachShoulder
function GPE.shoulder(p)
    if not p or not DoesEntityExist(p.ent) then return end
    local s = shoulderFit(p)
    ClearPedTasksImmediately(p.ent)
    SetEntityCollision(p.ent, false, false)
    attachShoulder(p, s)
    p.mode = 'shoulder'
    -- bichos de chão ficam deitadinhos no ombro / ground animals lie down on the shoulder
    local pose = s.sc or ((Config.ShoulderKinds or {})[p.info.kind or ''] or {}).sc
    local sc = pose and p.info.sc and p.info.sc[pose]
    if sc and not p.info.bird then pcall(TaskStartScenarioInPlace, p.ent, joaat(sc), -1, true, false, false, false) end
end
function GPE.offShoulder(p)
    if not p then return end
    if p.clone then cloneOff(p.clone) p.clone = nil end
    p.att = nil
    if not DoesEntityExist(p.ent) then return end
    if IsEntityAttached(p.ent) then DetachEntity(p.ent, true, true) end
    SetEntityVisible(p.ent, true)
    SetEntityCollision(p.ent, true, true)
end
function GPE.follow(p)
    if not p or not DoesEntityExist(p.ent) then return end
    if p.info.bird then
        if p.info.can and p.info.can.shoulder then GPE.shoulder(p) else p.mode = 'follow' end
        return
    end
    if onShoulder(p) then GPE.offShoulder(p) end
    local ped = PlayerPedId()
    local o = OFFS[p.slot] or OFFS[1]
    p.mode = 'follow'
    ClearPedTasks(p.ent)
    TaskFollowToOffsetOfEntity(p.ent, ped, o[1], o[2], 0.0, IsPedOnMount(ped) and 4.0 or 2.2, -1, 1.8, true, false, false, false, false, false)
end
function GPE.stay(p)
    if not p or not DoesEntityExist(p.ent) then return end
    if onShoulder(p) then GPE.offShoulder(p) end
    p.mode = 'stay'
    ClearPedTasks(p.ent)
    if not GPE.scenario(p.ent, p.info.sc.sit or p.info.sc.rest or p.info.sc.perch) then TaskStandStill(p.ent, -1) end
end
-- faz um cenário por um tempo e volta a seguir / plays a scenario for a while, then follows
function GPE.doSc(p, action, ms, after)
    if not p or not DoesEntityExist(p.ent) then return false end
    local sc = p.info.sc[action]
    if not sc then return false end
    if onShoulder(p) then GPE.offShoulder(p) end
    p.mode = 'busy'
    GPE.scenario(p.ent, sc, ms or 6000)
    local token = GetGameTimer()
    p.token = token
    SetTimeout((ms or 6000) + 300, function()
        if Pets[p.info.id] and p.token == token and p.mode == 'busy' then
            if after then after() else GPE.follow(p) end
        end
    end)
    return true
end

-- ---------------------------------------------------------------------------
-- chamar / call
-- ---------------------------------------------------------------------------
local function setBlip(p)
    if p.blip and DoesBlipExist(p.blip) then RemoveBlip(p.blip) end
    local b = Citizen.InvokeNative(0x23F74C2FDA6E7C61, joaat(Config.Blips.PetStyle), p.ent)
    if b and b ~= 0 then
        SetBlipSprite(b, joaat(Config.Blips.Pet), true)
        Citizen.InvokeNative(0x9CB1A1623062F402, b, p.info.name or 'Pet')
        p.blip = b
    end
end
local function applyLook(e, info)
    local ok, total = pcall(Citizen.InvokeNative, 0x10C70A515BC03707, e, Citizen.ResultAsInteger())   -- _GET_NUM_META_PED_OUTFITS
    total = (ok and tonumber(total)) or 0
    local coat = math.max(1, tonumber(info.coat) or 1)
    local preset = total > 0 and ((coat - 1) % total) or (coat - 1)
    Citizen.InvokeNative(0x77FF8D35EEC6BBC4, e, preset, false)              -- _EQUIP_META_PED_OUTFIT_PRESET
    Citizen.InvokeNative(0xCC8CA3E88256E58F, e, false, true, true, true, false)
    if info.scale and info.scale ~= 1.0 then pcall(Citizen.InvokeNative, 0x25ACFC650B65C538, e, info.scale + 0.0) end   -- _SET_PED_SCALE
end
GPE.applyLook = applyLook

RegisterNetEvent('gpe:call', function(info)
    if type(info) ~= 'table' or Pets[info.id] then return end
    CreateThread(function()
        local m = GPE.loadModel(info.model)
        if not m then return end
        local ped = PlayerPedId()
        if not info.at then
            if not IsPedOnMount(ped) and not GPE.busy() then GPE.play('whistle') end
            GPE.sfxLocal('whistle')
        end
        local c
        if info.at then c = vector3(info.at.x, info.at.y, info.at.z)   -- pet de rua: fica onde estava / stray: stays where it was
        elseif info.bird then c = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.0, 6.0)
        else
            c = GetOffsetFromEntityInWorldCoords(ped, 0.0, -14.0, 0.0)
            local ok, gz = GetGroundZFor_3dCoord(c.x, c.y, c.z + 30.0, false)
            if ok then c = vector3(c.x, c.y, gz) end
        end
        local e = CreatePed(m, c.x, c.y, c.z, GetEntityHeading(ped), true, true, false, false)
        SetModelAsNoLongerNeeded(m)
        if not e or e == 0 then return end
        applyLook(e, info)
        SetEntityAsMissionEntity(e, true, true)
        SetBlockingOfNonTemporaryEvents(e, true)
        SetPedRelationshipGroupHash(e, allyGroup())
        SetPedConfigFlag(e, 6, true)
        pcall(SetPedFleeAttributes, e, 0, false)
        Citizen.InvokeNative(0x971D38760FBC02EF, e, true)                      -- SET_PED_KEEP_TASK
        local max = GetEntityMaxHealth(e)
        SetEntityHealth(e, math.max(1, math.floor(max * (info.health or 100) / 100)), 0)
        local p = { ent = e, info = info, mode = 'follow', slot = freeSlot() }
        Pets[info.id] = p
        local net = GPE.netOf(e)
        p.net = net
        pcall(Citizen.InvokeNative, 0x299EEB23175895FC, net, false)            -- SET_NETWORK_ID_CAN_MIGRATE
        TriggerServerEvent('gpe:spawned', info.id, net)
        setBlip(p)
        if info.bird and not (info.can and info.can.shoulder) then
            pcall(Citizen.InvokeNative, 0xD6CFC2D59DA72042, e, 2.0, GetEntityCoords(ped).x, GetEntityCoords(ped).y, GetEntityCoords(ped).z + 2.0, 1, 0)
        end
        GPE.follow(p)
        Wait(1500)
        if not GPE.busy() then GPE.stopAnim() end
        GPE.hud()
    end)
end)

local function cleanup(id, delete)
    local p = Pets[tonumber(id)]
    if not p then return end
    Pets[tonumber(id)] = nil
    if p.clone then cloneOff(p.clone) p.clone = nil end
    if p.blip and DoesBlipExist(p.blip) then RemoveBlip(p.blip) end
    GPE.offer('pet' .. id, nil)
    if delete and DoesEntityExist(p.ent) then
        if IsEntityAttached(p.ent) then DetachEntity(p.ent, true, true) end
        if GPE.control(p.ent) then SetEntityAsMissionEntity(p.ent, true, true) DeleteEntity(p.ent) end
    end
    GPE.hud()
end
GPE.cleanupPet = cleanup
RegisterNetEvent('gpe:gone', function(id, silent)
    local p = Pets[tonumber(id)]
    if p and not silent and DoesEntityExist(p.ent) then GPE.fxAt('dust', GetEntityCoords(p.ent), 0.6) end
    cleanup(id, true)
end)
RegisterNetEvent('gpe:petInfo', function(info)
    local p = type(info) == 'table' and Pets[info.id]
    if not p then return end
    local old = p.info
    p.info = info
    if info.scale ~= old.scale and DoesEntityExist(p.ent) then pcall(Citizen.InvokeNative, 0x25ACFC650B65C538, p.ent, info.scale + 0.0) end
    if info.name ~= old.name then setBlip(p) end
end)
RegisterNetEvent('gpe:petHeal', function(id)
    local e = GPE.petEnt(id)
    if e then SetEntityHealth(e, GetEntityMaxHealth(e), 0) end
end)

-- ---------------------------------------------------------------------------
-- cuidar (com animação) / care (with an animation)
-- ---------------------------------------------------------------------------
local CARE_ANIM = { pet = 'pet', feed = 'feed', seed = 'feed', water = 'feed', treat = 'feed', bone = 'feed', brush = 'brush', meds = 'feed' }
local CARE_SC = { feed = 'eat', seed = 'eat', water = 'drink', treat = 'eat', bone = 'roll', brush = 'sit', meds = 'rest', pet = 'sit' }
function GPE.care(id, kind)
    local p = Pets[tonumber(id)]
    if not p or not DoesEntityExist(p.ent) or GPE.busy() then return end
    local ped = PlayerPedId()
    if #(GetEntityCoords(ped) - GetEntityCoords(p.ent)) > 4.0 then GPE.notify(GPE.T('none_near'), 'error') return end
    if onShoulder(p) and kind ~= 'pet' then GPE.offShoulder(p) GPE.stay(p) end
    if not onShoulder(p) then
        TaskTurnPedToFaceEntity(ped, p.ent, 500)
        ClearPedTasks(p.ent)
        TaskTurnPedToFaceEntity(p.ent, ped, 800)
        Wait(500)
    end
    GPE.setBusy(true)
    local ms = GPE.play(onShoulder(p) and 'whistle' or (CARE_ANIM[kind] or 'pet'))
    if kind == 'pet' then GPE.sfxLocal(p.info.kind == 'cat' and 'purr' or 'heart') end
    Wait(math.max(ms, 1800))
    GPE.stopAnim()
    GPE.setBusy(false)
    local r = GPE.rpc('care', { id = p.info.id, kind = kind })
    if r and r.ok and not r.quiet then
        GPE.fxAt(kind == 'pet' and 'heart' or 'sparkle', GetEntityCoords(p.ent), 0.7)
        if r.health and DoesEntityExist(p.ent) then SetEntityHealth(p.ent, math.floor(GetEntityMaxHealth(p.ent) * r.health / 100), 0) end
        if not onShoulder(p) and not GPE.doSc(p, CARE_SC[kind], 5000) then GPE.follow(p) end
    elseif not onShoulder(p) then GPE.follow(p) end
end
-- item usado do inventário vai para o pet mais perto / inventory item goes to the closest pet
RegisterNetEvent('gpe:careNear', function(kind)
    local ped = PlayerPedId()
    local best, bd = nil, 6.0
    for _, p in pairs(Pets) do
        if DoesEntityExist(p.ent) then
            local d = #(GetEntityCoords(ped) - GetEntityCoords(p.ent))
            if d < bd then best, bd = p, d end
        end
    end
    if not best then GPE.notify(GPE.T('none_near'), 'error') return end
    GPE.care(best.info.id, kind)
end)

-- truque / trick
function GPE.trick(id, trick)
    local p = Pets[tonumber(id)]
    if not p then return end
    local r = GPE.rpc('trick', { id = p.info.id, trick = trick })
    if not r or not r.ok then
        if r and r.refused and DoesEntityExist(p.ent) then GPE.doSc(p, 'growl', 2500) end
        return
    end
    if not IsPedOnMount(PlayerPedId()) then GPE.play('command') end
    Wait(400)
    if onShoulder(p) then GPE.offShoulder(p) end
    p.mode = 'busy'
    GPE.scenario(p.ent, r.sc, 7000)
    local token = GetGameTimer()
    p.token = token
    SetTimeout(7300, function() if Pets[p.info.id] and p.token == token then GPE.follow(p) end end)
end

-- ---------------------------------------------------------------------------
-- ALT perto do pet / ALT near the pet
-- ---------------------------------------------------------------------------
local function careItems(p)
    local info, mine = p.info, GPE.mineById(p.info.id) or {}
    local can = info.can or {}
    local items = { { GPE.T('alt_pet'), function() GPE.care(info.id, 'pet') end } }
    if info.bird then items[#items + 1] = { GPE.T('alt_feed'), function() GPE.care(info.id, 'seed') end }
    else items[#items + 1] = { GPE.T('alt_feed'), function() GPE.care(info.id, 'feed') end } end
    items[#items + 1] = { GPE.T('alt_water'), function() GPE.care(info.id, 'water') end }
    if can.fetch and not info.bird then items[#items + 1] = { GPE.T('alt_play'), function() GPE.fetch(info.id) end } end
    if not info.bird then items[#items + 1] = { GPE.T('alt_brush'), function() GPE.care(info.id, 'brush') end } end
    -- todos os pets podem ir no ombro / every pet can ride the shoulder
    local shoulderOk = can.shoulder or Config.ShoulderAll ~= false
    if onShoulder(p) then
        items[#items + 1] = { GPE.T('alt_off_shoulder'), function() GPE.offShoulder(p) if info.bird then GPE.stay(p) else GPE.follow(p) end end }
        items[#items + 1] = { GPE.T('alt_fit'), function() GPE.fitShoulder(p) end }
    else
        if shoulderOk then items[#items + 1] = { GPE.T('alt_shoulder'), function() GPE.shoulder(p) end } end
        if not info.bird then items[#items + 1] = p.mode == 'follow' and { GPE.T('alt_stay'), function() GPE.stay(p) end } or { GPE.T('alt_follow'), function() GPE.follow(p) end } end
    end
    items[#items + 1] = { GPE.T('alt_wheel'), function() GPE.openWheel(info.id) end }
    items[#items + 1] = { GPE.T('alt_sheet'), function() GPE.open('pet', { focus = info.id }) end }
    return items, mine
end

CreateThread(function()
    local walkT, lastPos = GetGameTimer(), nil
    while true do
        local ped = PlayerPedId()
        local me = GetEntityCoords(ped)
        local any = false
        for id, p in pairs(Pets) do
            any = true
            local e = p.ent
            -- 04/12: entrando/saindo de casa (espaço separado) o pet some por um instante: espera e acha de novo pela rede
            if not DoesEntityExist(e) and p.net and GetGameTimer() < (GPE.transit or 0) then
                local ne = NetworkDoesNetworkIdExist(p.net) and NetworkGetEntityFromNetworkId(p.net) or 0
                if ne and ne ~= 0 and DoesEntityExist(ne) then p.ent, e = ne, ne end
            end
            if not DoesEntityExist(e) and GetGameTimer() < (GPE.transit or 0) then
                -- ainda trocando de espaço: não dá o pet como perdido
            elseif not DoesEntityExist(e) then
                cleanup(id, false)
                TriggerServerEvent('gpe:lost', id)   -- sumiu do mundo: volta para casa / vanished: goes home
            elseif IsEntityDead(e) then
                TriggerServerEvent('gpe:fainted', id)
                cleanup(id, false)
                SetTimeout(8000, function() if DoesEntityExist(e) and NetworkHasControlOfEntity(e) then SetEntityAsMissionEntity(e, true, true) DeleteEntity(e) end end)
            else
                if not NetworkHasControlOfEntity(e) then NetworkRequestControlOfEntity(e) end
                local d = #(GetEntityCoords(e) - me)
                -- longe demais: aparece atrás de você / too far: shows up behind you
                if d > 120.0 and p.mode ~= 'stay' and p.mode ~= 'hunt' and p.mode ~= 'treasure' then
                    local c = GetOffsetFromEntityInWorldCoords(ped, 0.0, -4.0, 0.0)
                    if onShoulder(p) then GPE.shoulder(p) else SetEntityCoords(e, c.x, c.y, c.z, false, false, false, false) GPE.follow(p) end
                end
                -- 04/12: dono dentro de um interior (MLO, casa) e o pet do lado de fora travado: aparece atrás dele
                local FI = Config.FollowIndoors or {}
                if FI.Enabled and p.mode == 'follow' and not onShoulder(p) and not p.info.bird and d > (FI.TeleportDist or 6.0)
                    and GetInteriorFromEntity(ped) ~= GetInteriorFromEntity(e) then
                    local c = GetOffsetFromEntityInWorldCoords(ped, 0.0, -1.2, 0.0)
                    SetEntityCoords(e, c.x, c.y, c.z, false, false, false, false)
                    GPE.follow(p)
                end
                -- nunca no dono / never at the owner
                local fight = Citizen.InvokeNative(0x4859F1FC66A6278E, e, ped)   -- IS_PED_IN_COMBAT
                if (fight == true or fight == 1) and not onShoulder(p) then ClearPedTasksImmediately(e) GPE.follow(p) end
                if p.mode == 'hunt' and (not p.target or not DoesEntityExist(p.target) or IsEntityDead(p.target)) then
                    if p.target and IsEntityDead(p.target) then GPE.rpc('skill', { id = p.info.id, kind = 'hunt', done = true }) end
                    p.target = nil
                    GPE.follow(p)
                end
                -- ALT perto / close ALT
                if d <= Config.Interact.Range + (onShoulder(p) and 1.0 or 0.0) and not GPE.view and not GPE.busy() and not GPE.aiming then
                    local mine = GPE.mineById(p.info.id) or {}
                    local title = ('%s · %s %s'):format(p.info.name or '', GPE.lang() == 'en' and 'Lv' or 'Nv', mine.level or p.info.level or 1)
                    GPE.offer('pet' .. id, title, (careItems(p)))
                else
                    GPE.offer('pet' .. id, nil)
                end
            end
        end
        -- passeio / walk
        if any and GetGameTimer() - walkT > 60000 then
            walkT = GetGameTimer()
            if lastPos and #(me - lastPos) > 40.0 then
                local ids = {}
                for id in pairs(Pets) do ids[#ids + 1] = id end
                TriggerServerEvent('gpe:walked', ids)
            end
            lastPos = me
        end
        Wait(any and 400 or 1000)
    end
end)
-- HUD atualiza de tempos em tempos / HUD refresh
CreateThread(function() while true do Wait(15000) if next(Pets) then GPE.hud() end end end)

-- ---------------------------------------------------------------------------
-- roda rápida / quick wheel
-- ---------------------------------------------------------------------------
function GPE.openWheel(focus)
    if GPE.view or GPE.busy() then return end
    if #GPE.Mine == 0 then
        local r = GPE.rpc('state')
        if r and r.ok then GPE.Mine = r.pets end
    end
    if #GPE.Mine == 0 then GPE.notify(GPE.T('no_pet'), 'error') return end
    local list = {}
    for _, m in ipairs(GPE.Mine) do
        local p = Pets[m.id]
        list[#list + 1] = { id = m.id, name = m.name, label = m.label, species = m.species, kind = m.kind, level = m.level, out = p ~= nil and DoesEntityExist(p.ent),
            fainted = m.fainted, health = m.health, needs = m.needs, mood = m.mood, tricks = m.tricks, can = m.can, bird = m.bird, mode = p and p.mode or nil, caged = m.caged }
    end
    GPE.show('wheel', { pets = list, focus = focus or (GPE.outList()[1] and GPE.outList()[1].info.id) or list[1].id, maxOut = Config.Limits.Out })
end
RegisterCommand(Config.Command, function() GPE.openWheel() end, false)
if Config.WheelKey and Config.WheelKey ~= '' and type(RegisterKeyMapping) == 'function' then
    pcall(RegisterKeyMapping, Config.Command, 'Garden Pets', 'keyboard', Config.WheelKey)
end
RegisterNetEvent('gpe:wheel', function() GPE.openWheel() end)

-- ações da roda / wheel actions
GPE.uiAct.wheel = function(d)
    local id, act = tonumber(d.id), tostring(d.act or '')
    GPE.close()
    CreateThread(function()
        Wait(120)
        local p = Pets[id]
        if act == 'call' then GPE.rpc('call', { id = id })
        elseif act == 'store' then if p and not GPE.busy() then GPE.play('whistle') end GPE.rpc('store', { id = id })
        elseif act == 'sheet' then GPE.open('pet', { focus = id })
        elseif act == 'train' then GPE.open('pet', { focus = id, tab = 'train' })
        elseif not p then GPE.notify(GPE.T('none_near'), 'error')
        elseif act == 'follow' then GPE.play('command') GPE.follow(p)
        elseif act == 'stay' then GPE.play('command') GPE.stay(p)
        elseif act == 'sit' then GPE.doSc(p, 'sit', 15000)
        elseif act == 'rest' then GPE.doSc(p, 'rest', 20000)
        elseif act == 'fetch' then GPE.fetch(id)
        elseif act == 'treasure' then GPE.treasure(id)
        elseif act == 'hunt' then GPE.hunt(id)
        elseif act == 'track' then GPE.track(id)
        elseif act == 'steal' then GPE.steal(id)
        elseif act == 'sniff' then GPE.sniff(id)
        elseif act == 'fly' then GPE.fly(id)
        elseif act == 'shoulder' then GPE.shoulder(p)
        elseif act:sub(1, 6) == 'trick:' then GPE.trick(id, act:sub(7))
        elseif act:sub(1, 5) == 'care:' then GPE.care(id, act:sub(6)) end
    end)
    return { ok = true }
end

-- ---------------------------------------------------------------------------
-- adestramento (minijogo na tela) / training (on-screen minigame)
-- ---------------------------------------------------------------------------
local train = nil
GPE.uiAct.trainStart = function(d)
    local p = Pets[tonumber(d.id)]
    if not p then GPE.notify(GPE.T('none_near'), 'error') return { ok = false } end
    local r = GPE.rpc('trainStart', { id = p.info.id, trick = d.trick })
    if not r or not r.ok then return { ok = false } end
    train = { id = p.info.id, sc = r.sc }
    if onShoulder(p) then GPE.offShoulder(p) end
    p.mode = 'busy'
    ClearPedTasks(p.ent)
    TaskTurnPedToFaceEntity(p.ent, PlayerPedId(), 1000)
    return r
end
-- cada acerto: o bicho ensaia o truque / each hit: the animal rehearses
GPE.uiAct.trainStep = function(d)
    if not train then return { ok = false } end
    local p = Pets[train.id]
    if not p or not DoesEntityExist(p.ent) then return { ok = false } end
    if d.ok then
        GPE.play('command')
        GPE.scenario(p.ent, train.sc, 1400)
        GPE.sfxLocal('tick')
    else
        GPE.sfxLocal('bad')
        ClearPedTasks(p.ent)
    end
    return { ok = true }
end
GPE.uiAct.trainEnd = function(d)
    if not train then return { ok = false } end
    local id = train.id
    train = nil
    local r = GPE.rpc('trainEnd', { id = id, score = d.score })
    local p = Pets[id]
    if p then
        if (tonumber(d.score) or 0) >= 0.7 then GPE.fxAt('heart', GetEntityCoords(p.ent), 0.8) end
        GPE.follow(p)
    end
    return r or { ok = false }
end
GPE.uiAct.care = function(d)
    GPE.close()
    CreateThread(function() Wait(150) GPE.care(d.id, d.kind) end)
    return { ok = true }
end

-- quando morre o dono, os pets ficam onde estão / when the owner dies, pets stay put
CreateThread(function()
    local wasDead = false
    while true do
        Wait(1000)
        local dead = IsEntityDead(PlayerPedId())
        if dead and not wasDead then for _, p in pairs(Pets) do if onShoulder(p) then GPE.offShoulder(p) end GPE.stay(p) end end
        if wasDead and not dead then for _, p in pairs(Pets) do GPE.follow(p) end end
        wasDead = dead
    end
end)

GPE.onCleanup(function() for id in pairs(Pets) do cleanup(id, true) end end)


-- ---------------------------------------------------------------------------
-- Ajustar no ombro: mini gizmo na tela (controles deslizantes + câmera)
-- Shoulder fit: on-screen mini gizmo (sliders + camera)
-- ---------------------------------------------------------------------------
local fit = nil
local FIT_VIEWS = { { 0.0, 1.7, 0.75 }, { -1.5, 0.3, 0.75 }, { 1.5, 0.3, 0.75 }, { 0.0, -1.7, 0.8 } }
local function fitDefault(p)
    local info = p.info
    return info.shoulder or (Config.ShoulderKinds or {})[info.kind or ''] or Config.Shoulder
end
local function fitCam()
    if not fit then return end
    local ped = PlayerPedId()
    local o = FIT_VIEWS[fit.view] or FIT_VIEWS[1]
    local c = GetOffsetFromEntityInWorldCoords(ped, o[1], o[2], o[3])
    local t = GetOffsetFromEntityInWorldCoords(ped, fit.f.pos[1] * 0.5, fit.f.pos[2] * 0.5, 0.5)
    if not fit.cam then
        fit.cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
        SetCamFov(fit.cam, 45.0)
        SetCamCoord(fit.cam, c.x, c.y, c.z)
        PointCamAtCoord(fit.cam, t.x, t.y, t.z)
        SetCamActive(fit.cam, true)
        RenderScriptCams(true, true, 500, true, true, 0)
    else
        SetCamCoord(fit.cam, c.x, c.y, c.z)
        PointCamAtCoord(fit.cam, t.x, t.y, t.z)
    end
end
local function fitClose()
    if not fit then return end
    if fit.cam then RenderScriptCams(false, true, 400, true, true, 0) DestroyCam(fit.cam, false) end
    fit = nil
    GPE.view = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'fit', show = false })
    ClearPedTasks(PlayerPedId())
end
function GPE.fitShoulder(p)
    if fit or GPE.view or not p or not DoesEntityExist(p.ent) then return end
    if not onShoulder(p) then GPE.shoulder(p) Wait(200) end
    local b = shoulderFit(p)
    local pos, rot = b.pos or { 0, 0, 0.5 }, b.rot or { 0, 0, 0 }
    fit = { p = p, view = 1, f = { bone = 'root', pos = { pos[1], pos[2], pos[3] }, rot = { rot[1], rot[2], rot[3] }, sc = b.sc },
            orig = { bone = 'root', pos = { pos[1], pos[2], pos[3] }, rot = { rot[1], rot[2], rot[3] }, sc = b.sc } }
    TaskStandStill(PlayerPedId(), -1)
    fitCam()
    GPE.view = 'fit'
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'fit', show = true, lang = GPE.lang(), name = p.info.name or '', pos = fit.f.pos, rot = fit.f.rot })
end
local function num(v, lo, hi) v = tonumber(v) or 0.0 return math.max(lo, math.min(hi, v)) + 0.0 end
GPE.uiAct.fitSet = function(d)
    if not fit or not DoesEntityExist(fit.p.ent) then return { ok = false } end
    local f = fit.f
    if type(d.pos) == 'table' then for i = 1, 3 do f.pos[i] = num(d.pos[i], -1.5, 1.5) end end
    if type(d.rot) == 'table' then for i = 1, 3 do f.rot[i] = num(d.rot[i], -180, 180) end end
    attachShoulder(fit.p, f)
    return { ok = true }
end
GPE.uiAct.fitView = function()
    if not fit then return { ok = false } end
    fit.view = fit.view % #FIT_VIEWS + 1
    fitCam()
    return { ok = true }
end
GPE.uiAct.fitReset = function()
    if not fit then return { ok = false } end
    local d = fitDefault(fit.p)
    fit.f.pos = { d.pos[1], d.pos[2], d.pos[3] }
    fit.f.rot = { d.rot[1], d.rot[2], d.rot[3] }
    attachShoulder(fit.p, fit.f)
    return { ok = true, pos = fit.f.pos, rot = fit.f.rot }
end
GPE.uiAct.fitDone = function(d)
    if not fit then return { ok = false } end
    local p, f, orig = fit.p, fit.f, fit.orig
    if d.save then
        local r = GPE.rpc('shoulderSave', { id = p.info.id, pos = f.pos, rot = f.rot })
        if r and r.ok then
            p.info.shoulderFit = { bone = 'root', pos = f.pos, rot = f.rot, sc = f.sc }
            attachShoulder(p, p.info.shoulderFit)
            GPE.shoulderSync(true)   -- posição salva vai na hora pra todos / saved spot goes to everyone right away
            GPE.sfxLocal('chime')
            print(("[Garden-Pets] %s shoulder = { bone = 'root', pos = { %.2f, %.2f, %.2f }, rot = { %.1f, %.1f, %.1f } }"):format(p.info.species or '', f.pos[1], f.pos[2], f.pos[3], f.rot[1], f.rot[2], f.rot[3]))
        end
    elseif DoesEntityExist(p.ent) and onShoulder(p) then
        attachShoulder(p, orig)
    end
    fitClose()
    return { ok = true }
end
GPE.onCleanup(function() if fit then fitClose() end end)


-- ---------------------------------------------------------------------------
-- Ombro visto pelos outros jogadores / shoulder as seen by other players
--   O dono publica no estado do jogador (gpeShoulder) quem está no ombro e a posição.
--   Cada outro jogador esconde o pet de rede e mostra uma cópia local presa no ombro do dono,
--   na posição certinha (o anexo de ped pela rede chega torto/atrasado).
--   The owner publishes who is on the shoulder (player state gpeShoulder); everyone else hides
--   the networked pet and shows a local copy attached to the owner's shoulder at the exact spot.
-- ---------------------------------------------------------------------------
local lastSig, lastPush, syncPending = nil, 0, false
function GPE.shoulderSync(force)
    local list = {}
    for id, p in pairs(Pets) do
        if p.mode == 'shoulder' and p.att and DoesEntityExist(p.ent) then
            list[#list + 1] = { id = id, net = p.net or 0, model = p.info.model, coat = p.info.coat, scale = p.info.scale,
                pos = p.att.pos, rot = p.att.rot, sc = shoulderPose(p.info, p.att) }
        end
    end
    local sig = json.encode(list)
    local now = GetGameTimer()
    -- igual ao último: só reenvia de 5 em 5 s (garante que ninguém fica com posição velha) / same as last: resend every 5 s
    if sig == lastSig and not force and (#list == 0 or now - lastPush < 5000) then return end
    if now - lastPush < 150 and not force then
        if not syncPending then syncPending = true SetTimeout(160, function() syncPending = false GPE.shoulderSync() end) end
        return
    end
    lastSig, lastPush = sig, now
    -- o servidor confere e grava no estado do jogador (todos recebem, inclusive quem entra depois)
    -- the server validates and stores it in the player state (everyone gets it, late joiners too)
    TriggerServerEvent('gpe:shoulderState', list)
end
-- saiu do ombro por outro caminho (buscar bola, caçar, desmaio...): volta a aparecer
-- left the shoulder some other way (fetch, hunt, faint...): becomes visible again
CreateThread(function()
    while true do
        Wait(300)
        for _, p in pairs(Pets) do
            if p.mode ~= 'shoulder' and (p.clone or p.att) then GPE.offShoulder(p) end
        end
        GPE.shoulderSync()
    end
end)
CreateThread(function() Wait(4000) GPE.shoulderSync(true) end)   -- reiniciou o recurso: publica de novo / resource restart: publish again

local Clones = {}   -- [sid:id] = { ent, sig, ped, net }
local function dropClone(k)
    local c = Clones[k]
    Clones[k] = nil
    cloneOff(c)
end
CreateThread(function()
    while true do
        Wait(500)
        local me = PlayerId()
        local myPos = GetEntityCoords(PlayerPedId())
        local seen = {}
        for _, pid in ipairs(GetActivePlayers()) do
            if pid ~= me then
                local sid = GetPlayerServerId(pid)
                local ped = GetPlayerPed(pid)
                local list = Player(sid).state.gpeShoulder
                if type(list) == 'table' and ped ~= 0 and DoesEntityExist(ped) and #(GetEntityCoords(ped) - myPos) < 120.0 then
                    for _, x in ipairs(list) do
                        local k = sid .. ':' .. tostring(x.id)
                        seen[k] = true
                        local sig = json.encode({ x.model, x.coat, x.scale, x.pos, x.rot, x.sc, ped })
                        local c = Clones[k]
                        if not c or c.sig ~= sig or not DoesEntityExist(c.ent) then
                            local n = cloneOn(c, ped, x.model, x.coat, x.scale, x.pos or { 0, 0, 0.5 }, x.rot or { 0, 0, 0 }, x.sc)
                            if n then n.sig = sig Clones[k] = n end
                            c = n
                        end
                        if c then c.net = x.net end
                    end
                end
            end
        end
        for k in pairs(Clones) do if not seen[k] then dropClone(k) end end
    end
end)
-- esconde (só pra mim) o pet de rede que está no ombro de outro / hides (for me only) the networked pet on someone's shoulder
CreateThread(function()
    while true do
        if next(Clones) then
            Wait(0)
            for _, c in pairs(Clones) do
                if c.net and c.net ~= 0 and NetworkDoesNetworkIdExist(c.net) then
                    local e = NetToPed(c.net)
                    if e and e ~= 0 and DoesEntityExist(e) then SetEntityLocallyInvisible(e) SetEntityNoCollisionEntity(PlayerPedId(), e, false) end
                end
            end
        else
            Wait(500)
        end
    end
end)
GPE.onCleanup(function() for k in pairs(Clones) do dropClone(k) end end)
function GPE.isClone(e)
    for _, c in pairs(Clones) do if c.ent == e then return true end end
    for _, p in pairs(Pets) do if p.clone and p.clone.ent == e then return true end end
    return false
end
GPE.onCleanup(function() for _, p in pairs(Pets) do if p.clone then cloneOff(p.clone) p.clone = nil end end end)


-- 04/12: casas da Garden-Imobiliaria (espaço separado) · o servidor leva o pet junto e aqui ele aparece atrás do dono
AddStateBagChangeHandler('imvHouse', ('player:%s'):format(GetPlayerServerId(PlayerId())), function()
    GPE.transit = GetGameTimer() + 12000
end)
RegisterNetEvent('gpe:regroup', function()
    GPE.transit = GetGameTimer() + 12000
    CreateThread(function()
        for _ = 1, 20 do
            Wait(500)
            local ped = PlayerPedId()
            local done = true
            for _, p in pairs(Pets) do
                local e = p.net and NetworkDoesNetworkIdExist(p.net) and NetworkGetEntityFromNetworkId(p.net) or 0
                if e and e ~= 0 and DoesEntityExist(e) then
                    p.ent = e
                    if not NetworkHasControlOfEntity(e) then NetworkRequestControlOfEntity(e) end
                    if #(GetEntityCoords(e) - GetEntityCoords(ped)) > 4.0 and not p.info.bird then
                        local c = GetOffsetFromEntityInWorldCoords(ped, 0.0, -1.2, 0.0)
                        SetEntityCoords(e, c.x, c.y, c.z, false, false, false, false)
                        if p.mode ~= 'stay' then GPE.follow(p) end
                    end
                else
                    done = false
                end
            end
            if done then break end
        end
    end)
end)
