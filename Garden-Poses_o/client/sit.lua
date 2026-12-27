-- ============================================================================
--  Garden Poses · sentar com preview fantasma, assentos fixos e banco de teste
-- ============================================================================
GPC = GPC or {}
GPC.placing, GPC.sitting = false, nil

-- teclas (controles do RedM)
-- confirmar = clique (nunca E: perto de NPC o E agarra/estrangula) · cancelar = X ou botão direito
local K = { wheelUp = 0xCC1075A7, wheelDown = 0xFD0F0C2C, up = 0x6319DB71, down = 0x05CA7C52, left = 0xA65EBAB4, right = 0xDEB34313,
            shift = 0x8FFC75D6, confirm = 0x07CE1E61, cancel = 0x8CC9CD42, aim = 0xF84FA74F,
            wheel = 0xAC4BD4F1, grab = 0xCEFD9220, melee = 0xB2F377E8, melee2 = 0x0283C582 }

-- modelo -> grupo de assento
local SeatGroup = {}
for group, list in pairs(GPO_SEAT_MODELS) do
    for _, m in ipairs(list) do SeatGroup[joaat(m)] = group end
end
local NameOf = {}
for _, list in pairs(GPO_SEAT_MODELS) do for _, m in ipairs(list) do NameOf[joaat(m)] = m end end

local function posesOfKind(kind)
    local out = {}
    for _, p in ipairs(GPO_POSES) do if p.kind == kind then out[#out + 1] = p.id end end
    return out
end

-- ponto de sentar de um objeto conhecido (aim = onde a mira bateu, para bancos compridos)
local function seatPoint(obj, aim, groupOverride)
    local group = groupOverride or SeatGroup[GetEntityModel(obj)]
    local def = group and GPO_SEAT_KINDS[group]
    if not def then return nil end
    local o = def.off
    local lx = o[1]
    if def.wide and aim then
        local l = GetOffsetFromEntityGivenWorldCoords(obj, aim.x, aim.y, aim.z)
        local mn, mx = GetModelDimensions(GetEntityModel(obj))
        local lo, hi = mn.x + 0.35, mx.x - 0.35
        if hi < lo then lo, hi = 0.0, 0.0 end
        lx = math.max(lo, math.min(hi, l.x))
    end
    local w = GetOffsetFromEntityInWorldCoords(obj, lx, o[2], o[3])
    return w, (GetEntityHeading(obj) + o[4]) % 360.0, def.kind
end

-- ---------------------------------------------------------------------------
-- tocar o cenário de sentar num lugar exato, com reserva
--   1) no ponto exato (TaskStartScenarioAtPosition)
--   2) no ponto exato como cenário de assento (flag de sentar ligada)
--   3) parado no lugar (TaskStartScenarioInPlace) — é o jeito que toca qualquer pose
-- play a sit scenario at an exact spot, with fallbacks (the 3rd one always plays)
-- ---------------------------------------------------------------------------
local SEATED = { chair = true, bench = true, ledge = true }

local function groundUnder(pos)
    local ok, gz = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z + 0.6, false)
    if ok and gz and gz ~= 0.0 and gz <= pos.z + 0.6 and gz > pos.z - 3.0 then return gz end
    return pos.z
end

local function playsScenario(ped, hash, ms)
    local t = GetGameTimer() + (ms or 900)
    while GetGameTimer() < t do
        if IsPedUsingAnyScenario(ped) then return true end
        Wait(50)
    end
    return IsPedUsingAnyScenario(ped)
end

-- token: o processo para se outro começar / stops if a newer one starts
local function scenarioAt(ped, poseId, pos, h, isAlive)
    local p = GPO_POSE_BY_ID[poseId]
    if not p then return false end
    local hash = joaat(p.s)
    -- 1) ponto exato
    ClearPedTasksImmediately(ped)
    TaskStartScenarioAtPosition(ped, hash, pos.x, pos.y, pos.z, h, -1, false, true, p.c or "", -1.0, false)
    if playsScenario(ped, hash, 900) then return true end
    if not isAlive() then return false end
    -- 2) ponto exato como assento
    ClearPedTasksImmediately(ped)
    TaskStartScenarioAtPosition(ped, hash, pos.x, pos.y, pos.z, h, -1, true, true, p.c or "", -1.0, false)
    if playsScenario(ped, hash, 900) then return true end
    if not isAlive() then return false end
    -- 3) no lugar: coloca o personagem em pé no chão do ponto, virado certo, e toca a pose ali
    ClearPedTasksImmediately(ped)
    local gz = groundUnder(pos)
    SetEntityCoords(ped, pos.x, pos.y, gz, false, false, false, false)
    SetEntityHeading(ped, h)
    Wait(0)
    if p.c then
        Citizen.InvokeNative(0x524B54361229154F, ped, hash, -1, true, joaat(p.c), -1.0, false)   -- TASK_START_SCENARIO_IN_PLACE_HASH com a animação condicional
    else
        TaskStartScenarioInPlace(ped, hash, -1, true, false, false, false)
    end
    return playsScenario(ped, hash, 1500)
end

-- ---------------------------------------------------------------------------
-- fantasma
-- ---------------------------------------------------------------------------
local Ghost = { ped = nil, pose = nil, pos = nil, h = 0.0, retask = 0, token = 0 }

local function ghostDelete()
    Ghost.token = Ghost.token + 1
    if Ghost.ped and DoesEntityExist(Ghost.ped) then DeletePed(Ghost.ped) end
    Ghost.ped, Ghost.pose, Ghost.pos = nil, nil, nil
end

local function ghostCreate()
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local g = ClonePed(ped, false, false, true)
    if not g or g == 0 then return nil end
    -- nasce parado onde você está (não cai): fica congelado até a primeira pose
    SetEntityCoords(g, c.x, c.y, c.z, false, false, false, false)
    FreezeEntityPosition(g, true)
    SetEntityNoCollisionEntity(g, ped, false)
    SetEntityNoCollisionEntity(ped, g, false)
    SetEntityInvincible(g, true)
    SetEntityCanBeDamaged(g, false)
    SetBlockingOfNonTemporaryEvents(g, true)
    SetPedCanRagdoll(g, false)
    SetEntityVisible(g, false, false)
    SetEntityAlpha(g, Config.Ghost.Alpha or 150, false)
    Citizen.InvokeNative(0x63F58F7C80513AAD, g, false) -- SET_PED_CAN_BE_TARGETTED (sem mira)
    Ghost.ped = g
    return g
end

local function ghostUpdate(poseId, pos, h)
    local g = Ghost.ped
    if not g or not DoesEntityExist(g) or not pos then return end
    local now = GetGameTimer()
    local moved = not Ghost.pos or #(Ghost.pos - pos) > 0.01 or math.abs((Ghost.h or 0) - h) > 0.5
    if poseId ~= Ghost.pose then
        Ghost.pose = poseId
        moved = true
    end
    if moved then
        Ghost.pos, Ghost.h = pos, h
        -- enquanto mexe: anda junto com a mira, congelado (nunca afunda no chão)
        FreezeEntityPosition(g, true)
        if not Ghost.busy then
            local gz = groundUnder(pos)
            SetEntityCoords(g, pos.x, pos.y, gz, false, false, false, false)
            SetEntityHeading(g, h)
        end
        Ghost.retask = now + 220
        Ghost.dirty = true
    end
    -- parou de mexer: refaz a pose no lugar exato (assim o fantasma mostra o resultado real)
    if Ghost.dirty and now >= Ghost.retask and not Ghost.busy then
        Ghost.dirty = false
        Ghost.busy = true
        Ghost.token = Ghost.token + 1
        local tok, pp, ph, pid = Ghost.token, Ghost.pos, Ghost.h, Ghost.pose
        CreateThread(function()
            local alive = function() return Ghost.token == tok and Ghost.ped == g and DoesEntityExist(g) end
            if alive() then
                FreezeEntityPosition(g, false)
                scenarioAt(g, pid, pp, ph, alive)
                if alive() then FreezeEntityPosition(g, true) SetEntityAlpha(g, Config.Ghost.Alpha or 150, false) end
            end
            Ghost.busy = false
        end)
    end
end

-- ---------------------------------------------------------------------------
-- sentar / levantar
-- ---------------------------------------------------------------------------
function GPC.standUp()
    local ped = PlayerPedId()
    if GPC.sitting then
        GPC.sitting = nil
        ClearPedTasks(ped)
        TriggerServerEvent('gpo:unlock')
    end
    GPC.sitting, GPC.current = nil, nil
    GPC.hint(nil)
    SendNUIMessage({ action = 'current', id = nil })
end

-- anda até o lugar (desvia pelo navmesh); não chegou no tempo, chega com um fade rápido.
-- Depois senta no ponto exato de qualquer jeito.
-- walks to the spot (navmesh); if it doesn't arrive in time, a quick fade puts it there. Then it sits, no matter what.
function GPC.sitAt(poseId, pos, h)
    local p = GPO_POSE_BY_ID[poseId]
    if not p then return end
    local ped = PlayerPedId()
    if #(GetEntityCoords(ped) - pos) > (Config.Ghost.MaxDistance or 12.0) then return GPC.notify(GPC.T('too_far'), 'error') end
    if not lib.callback.await('gpo:lock', false, { x = pos.x, y = pos.y, z = pos.z }) then return GPC.notify(GPC.T('seat_taken'), 'error') end
    if GPC.current and GPC.current.prop then GPC.stop(true) end
    ClearPedTasks(ped)
    local s = { pose = poseId, pos = pos, h = h, started = GetGameTimer() }
    GPC.sitting = s
    GPC.current = { id = poseId, type = 'scenario' }
    GPC.hint(GPC.T('standup'), Config.StopKeyLabel, true)
    SendNUIMessage({ action = 'current', id = poseId })
    CreateThread(function()
        local alive = function() return GPC.sitting == s end
        -- ponto de chegada: no chão, logo na frente do assento / arrival point on the ground, right at the seat
        local gz = groundUnder(pos)
        local fwd = vector3(-math.sin(math.rad(h)), math.cos(math.rad(h)), 0.0)
        local arrive = SEATED[p.kind] and vector3(pos.x, pos.y, gz) + fwd * 0.45 or vector3(pos.x, pos.y, gz)
        if #(GetEntityCoords(ped) - arrive) > 0.8 then
            TaskFollowNavMeshToCoord(ped, arrive.x, arrive.y, arrive.z, 1.0, -1, 0.35, 0, h)
            local limit = GetGameTimer() + (Config.Ghost.WalkTimeout or 9000)
            local last, stuckSince = GetEntityCoords(ped), GetGameTimer()
            while alive() and GetGameTimer() < limit do
                Wait(200)
                local c = GetEntityCoords(ped)
                if #(c - arrive) < 0.7 then break end
                -- parado no mesmo lugar por 1,5 s = travado / not moving for 1.5 s = stuck
                if #(c - last) > 0.15 then last, stuckSince = c, GetGameTimer()
                elseif GetGameTimer() - stuckSince > 1500 then break end
            end
            if not alive() then return end
            if #(GetEntityCoords(ped) - arrive) > 0.9 then
                DoScreenFadeOut(250)
                Wait(300)
                ClearPedTasksImmediately(ped)
                SetEntityCoords(ped, arrive.x, arrive.y, arrive.z, false, false, false, false)
                SetEntityHeading(ped, h)
                Wait(150)
                DoScreenFadeIn(300)
            end
        end
        if not alive() then return end
        local ok = scenarioAt(ped, poseId, pos, h, alive)
        if not alive() then return end
        if ok then
            s.seated = true
        else
            GPC.notify(GPC.T('pose_fail'), 'error')
            GPC.standUp()
        end
    end)
end

-- levantou sozinho (o jogo tirou do cenário): libera o lugar
CreateThread(function()
    while true do
        Wait(1000)
        local s = GPC.sitting
        if s and s.seated and not IsPedUsingAnyScenario(PlayerPedId()) then
            s.off = (s.off or 0) + 1
        elseif s then s.off = 0 end
        if s and s.seated and (s.off or 0) >= 2 then
            TriggerServerEvent('gpo:unlock')
            GPC.sitting, GPC.current = nil, nil
            GPC.hint(nil)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- modo de escolher o lugar (fantasma)
-- ---------------------------------------------------------------------------
local lastHud = ''
local function hud(d)
    local k = json.encode(d)
    if k == lastHud then return end
    lastHud = k
    d.action, d.show = 'aim', true
    SendNUIMessage(d)
end

function GPC.startPlace(poseId)
    if GPC.placing or not GPO_POSE_BY_ID[poseId] then return end
    if GPC.sitting then GPC.standUp() Wait(700) end
    if not ghostCreate() then return end
    GPC.placing = true
    lastHud = ''
    local pose = poseId
    local kindList = posesOfKind(GPO_POSE_BY_ID[pose].kind)
    local idx = 1
    for i, id in ipairs(kindList) do if id == pose then idx = i end end
    local ped = PlayerPedId()
    local rot, zoff = 0.0, 0.0
    local freeH = (GetEntityHeading(ped) + 180.0) % 360.0
    local target, snapName = nil, nil

    CreateThread(function()
        while GPC.placing do
            local ok, hit, ent, endc = pcall(lib.raycast.fromCamera, 1 | 16, 4, Config.Ghost.Range or 8.0)
            target, snapName = nil, nil
            if ok and hit and endc then
                local pos, h
                if ent and ent ~= 0 and GetEntityType(ent) == 3 and SeatGroup[GetEntityModel(ent)] then
                    local sp, sh = seatPoint(ent, endc)
                    if sp then
                        pos, h = sp, sh
                        snapName = NameOf[GetEntityModel(ent)]
                    end
                end
                if not pos then pos, h = endc, freeH end
                target = { pos = vector3(pos.x, pos.y, pos.z + zoff), h = (h + rot) % 360.0 }
            end
            Wait(0)
        end
    end)

    CreateThread(function()
        local en = GPC.lang() == 'en'
        while GPC.placing do
            Wait(0)
            for _, k in pairs(K) do DisableControlAction(0, k, true) end
            DisablePlayerFiring(PlayerId(), true)
            local fine = IsDisabledControlPressed(0, K.shift)
            if IsDisabledControlJustPressed(0, K.wheelUp) then rot = rot + (fine and 1.0 or 10.0) end
            if IsDisabledControlJustPressed(0, K.wheelDown) then rot = rot - (fine and 1.0 or 10.0) end
            if IsDisabledControlPressed(0, K.up) then zoff = zoff + (fine and 0.002 or 0.01) end
            if IsDisabledControlPressed(0, K.down) then zoff = zoff - (fine and 0.002 or 0.01) end
            if IsDisabledControlJustPressed(0, K.right) then idx = idx % #kindList + 1 pose = kindList[idx] end
            if IsDisabledControlJustPressed(0, K.left) then idx = (idx - 2) % #kindList + 1 pose = kindList[idx] end

            local t = target
            local far = t and #(GetEntityCoords(ped) - t.pos) > (Config.Ghost.MaxDistance or 12.0)
            if t then ghostUpdate(pose, t.pos, t.h) end
            if Ghost.ped then SetEntityVisible(Ghost.ped, t ~= nil, false) end

            local keys = { { en and 'Click' or 'Clique', GPC.T('k_confirm') }, { en and 'Wheel' or 'Roda', GPC.T('k_rotate') }, { '↑↓', GPC.T('k_height') },
                { '←→', GPC.T('k_pose') }, { 'Shift', GPC.T('k_fine') }, { 'X', GPC.T('k_cancel') } }
            hud({ title = GPO_L(GPO_POSE_BY_ID[pose].label, GPC.lang()), target = snapName and GPC.T('snapped', snapName) or GPC.T('free'),
                lock = t ~= nil and not far, far = far or false, info = ('%d°  ·  %+.2fm  ·  %d/%d'):format(math.floor(t and t.h or 0), zoff, idx, #kindList), keys = keys })

            if t and not far and IsDisabledControlJustPressed(0, K.confirm) then
                GPC.placing = false
                ghostDelete()
                SendNUIMessage({ action = 'aim', show = false })
                GPC.sitAt(pose, t.pos, t.h)
                return
            end
            if IsDisabledControlJustPressed(0, K.cancel) or IsDisabledControlJustPressed(0, K.aim) then GPC.placing = false end
        end
        ghostDelete()
        SendNUIMessage({ action = 'aim', show = false })
    end)
end

RegisterNUICallback('place', function(d, cb)
    cb('ok')
    GPC.close()
    Wait(120)
    GPC.startPlace(d.id)
end)

-- ---------------------------------------------------------------------------
-- assentos fixos (cadastrados pelo admin) e banco de teste
-- ---------------------------------------------------------------------------
local Props, Blips = {}, {}
local SEAT_PROMPT = 'gardenposes_seat'

local function fixedPoint(s)
    if s.model and Props[s.id] and DoesEntityExist(Props[s.id]) then
        local group = SeatGroup[joaat(s.model)] or 'bench'
        local p, h = seatPoint(Props[s.id], nil, group)
        if p then return p, h end
    end
    return vector3(s.x, s.y, s.z), s.h
end

AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= SEAT_PROMPT or act ~= 'sit' then return end
    local near = GPC.nearFixed
    if not near or GPC.sitting or GPC.placing then return end
    local p, h = fixedPoint(near)
    GPC.nearFixed = nil
    TriggerEvent('garden-ui:prompts', SEAT_PROMPT, nil)
    GPC.sitAt(near.pose, p, h)
end)

local function clearBlips()
    for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    Blips = {}
end

function GPC.onSeats()
    clearBlips()
    for id, s in pairs(GPC.seats) do
        if s.blip then
            local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, s.x, s.y, s.z) -- BLIP_ADD_FOR_COORDS
            SetBlipSprite(b, (Config.Demo and Config.Demo.BlipSprite) or joaat('blip_ambient_chore'), true)
            SetBlipScale(b, 0.8)
            Citizen.InvokeNative(0x9CB1A1623062F402, b, (s.label and s.label ~= '') and s.label or 'Garden Poses')
            if GetResourceState('Garden-Chaves') == 'started' then b = exports['Garden-Chaves']:track(b, 'assento:' .. id, { name = (s.label and s.label ~= '') and s.label or 'Garden Poses', sprite = 'blip_ambient_chore', x = s.x, y = s.y, z = s.z }) end
            Blips[id] = b
        end
    end
    -- props de assentos apagados
    for id, obj in pairs(Props) do
        local s = GPC.seats[id]
        if not s or not s.model then
            if DoesEntityExist(obj) then DeleteObject(obj) end
            Props[id] = nil
        end
    end
end

CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local pc = GetEntityCoords(ped)
        local near, nearD = nil, 999.0
        for id, s in pairs(GPC.seats) do
            local d = #(pc - vector3(s.x, s.y, s.z))
            -- objeto do assento (local, só aparece perto)
            if s.model then
                if d < 80.0 and not (Props[id] and DoesEntityExist(Props[id])) then
                    local h = joaat(s.model)
                    if IsModelInCdimage(h) then
                        RequestModel(h)
                        local t = GetGameTimer() + 3000
                        while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
                        if HasModelLoaded(h) then
                            local okG, gz = GetGroundZFor_3dCoord(s.x, s.y, s.z + 1.5, false)
                            local obj = CreateObject(h, s.x, s.y, okG and gz or s.z, false, false, false, false, false)
                            SetEntityHeading(obj, s.h)
                            FreezeEntityPosition(obj, true)
                            SetModelAsNoLongerNeeded(h)
                            Props[id] = obj
                        end
                    end
                elseif d > 100.0 and Props[id] then
                    if DoesEntityExist(Props[id]) then DeleteObject(Props[id]) end
                    Props[id] = nil
                end
            end
            if d < 6.0 then
                sleep = 0
                local p = fixedPoint(s)
                local dd = #(pc - p)
                if dd < nearD then near, nearD = s, dd end
            end
        end
        -- perto: aparece só o nome; SEGURANDO ALT aparece "Sentar" (Garden-UI). Nunca E.
        if near and nearD < (Config.FixedSeatDistance or 1.6) and not GPC.sitting and not GPC.placing and not GPC.uiOpen and not GPC.current then
            if GPC.nearFixed ~= near then
                GPC.nearFixed = near
                local P = GPO_POSE_BY_ID[near.pose]
                TriggerEvent('garden-ui:prompts', SEAT_PROMPT, { alt = true, title = (near.label and near.label ~= '') and near.label or GPC.T('seat_title'),
                    items = { { act = 'sit', label = GPC.T('sit') .. (P and (' · ' .. GPO_L(P.label, GPC.lang())) or '') } } })
            end
        elseif GPC.nearFixed then
            GPC.nearFixed = nil
            TriggerEvent('garden-ui:prompts', SEAT_PROMPT, nil)
        end
        Wait(sleep)
    end
end)

-- admin: novo assento fixo com o modo de colocar padrão (GardenPlace do Garden-UI)
RegisterNUICallback('seatNew', function(d, cb)
    cb('ok')
    if not GPC.admin or not GPO_POSE_BY_ID[d.pose or ''] then return end
    GPC.close()
    CreateThread(function()
        Wait(150)
        GPC.placing = true
        local P = GPO_POSE_BY_ID[d.pose]
        -- GardenPlace vem de '@Garden-UI/client/place.lua' (incluído no fxmanifest): roda neste recurso, sem export bloqueante
        local ok, r = pcall(GardenPlace, { title = GPC.T('seat_new') .. ' · ' .. GPO_L(P.label, GPC.lang()), models = Config.SeatModels or { '' }, dist = 12.0 })
        GPC.placing = false
        if not ok or not r or not r.x then return end
        local saved = lib.callback.await('gpo:seatSave', false, { x = r.x, y = r.y, z = r.z, h = r.h, pose = d.pose, model = r.model or '',
            label = tostring(d.label or ''), blip = d.blip == true })
        if saved then GPC.notify(GPC.T('seat_saved'), 'success') end
    end)
end)

-- admin
RegisterNUICallback('seatDelete', function(d, cb)
    local ok = lib.callback.await('gpo:seatDelete', false, d.id)
    if ok then GPC.notify(GPC.T('seat_deleted'), 'success') end
    cb({ ok = ok })
end)
RegisterNUICallback('seatTp', function(d, cb)
    cb('ok')
    local s = GPC.seats[tonumber(d.id)]
    if not s or not GPC.admin then return end
    GPC.close()
    DoScreenFadeOut(300) Wait(350)
    SetEntityCoordsNoOffset(PlayerPedId(), s.x + 1.2, s.y, s.z + 0.3, false, false, false)
    Wait(500) DoScreenFadeIn(400)
end)

-- ajuste do objeto na mão (admin): mexe ao vivo e imprime a linha pronta no F8
RegisterNUICallback('propAdjust', function(d, cb)
    cb('ok')
    local c = GPC.current
    local a = c and GPO_ANIM_BY_ID[c.id]
    if not GPC.admin or not a or a.type ~= 'prop' or type(d.off) ~= 'table' then return end
    local o = {}
    for i = 1, 6 do o[i] = tonumber(d.off[i]) or 0.0 end
    a.off = o
    GPC.attachProp(a, o)
    if d.print then
        print(('[Garden-Poses] %s  off = { %.3f, %.3f, %.3f, %.1f, %.1f, %.1f },'):format(a.id, o[1], o[2], o[3], o[4], o[5], o[6]))
        GPC.notify(GPC.T('prop_saved'), 'success')
    end
end)
RegisterNUICallback('propInfo', function(_, cb)
    local c = GPC.current
    local a = c and GPO_ANIM_BY_ID[c.id]
    if a and a.type == 'prop' then cb({ id = a.id, label = a.label, off = a.off }) else cb({}) end
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    ghostDelete()
    clearBlips()
    TriggerEvent('garden-ui:prompts', SEAT_PROMPT, nil)
    for _, o in pairs(Props) do if DoesEntityExist(o) then DeleteObject(o) end end
end)
