-- ============================================================================
--  Garden Pets · cliente (brincadeiras e habilidades) / client (play & skills)
--   buscar a bola · caça ao tesouro · caçar · farejar rastro · voar · comer e dormir · guarda
--   prévia na loja de pets
-- ============================================================================
local function P(id) return GPE.petOf(id) end
local function alive(p) return p and DoesEntityExist(p.ent) and not IsEntityDead(p.ent) end

-- ---------------------------------------------------------------------------
-- buscar a bola / fetch
-- ---------------------------------------------------------------------------
local fetching = false
function GPE.fetch(id)
    local p = P(id)
    if not alive(p) or fetching or GPE.busy() then return end
    local r = GPE.rpc('play', { id = p.info.id, kind = 'fetch' })
    if not r or not r.ok then return end
    fetching = true
    local ped = PlayerPedId()
    local m = GPE.loadModel('p_bocceballred01x')
    if not m then fetching = false return end
    -- arremesso / throw
    GPE.setBusy(true)
    GPE.play('throw')
    Wait(Config.Anims.throw.release or 700)
    local hand = GetPedBoneCoords(ped, GetEntityBoneIndexByName(ped, 'SKEL_R_Hand'), 0.0, 0.0, 0.0)
    local ball = CreateObject(m, hand.x, hand.y, hand.z + 0.1, false, false, false, false, false)
    SetModelAsNoLongerNeeded(m)
    local dir = GPE.rotToDir(GetGameplayCamRot(2))
    SetEntityVelocity(ball, dir.x * 14.0, dir.y * 14.0, math.max(3.0, dir.z * 14.0 + 4.0))
    Wait(math.max(0, (Config.Anims.throw.ms or 1500) - (Config.Anims.throw.release or 700)))
    GPE.stopAnim()
    GPE.setBusy(false)
    -- o pet corre atrás / the pet runs after it
    p.mode = 'fetch'
    if IsEntityAttached(p.ent) then DetachEntity(p.ent, true, true) end
    Wait(600)
    local t = GetGameTimer() + 20000
    local got = false
    while GetGameTimer() < t and alive(p) and DoesEntityExist(ball) do
        local bc = GetEntityCoords(ball)
        if #(GetEntityCoords(p.ent) - bc) < 1.4 then got = true break end
        TaskGoToCoordAnyMeans(p.ent, bc.x, bc.y, bc.z, 3.0, 0, false, 786603, 0xbf800000)
        Wait(500)
    end
    if got and alive(p) then
        -- leva na boca de volta / carries it back
        AttachEntityToEntity(ball, p.ent, GetEntityBoneIndexByName(p.ent, 'SKEL_Head'), 0.18, 0.0, -0.05, 0.0, 0.0, 0.0, false, false, false, true, 2, true)
        local back = GetGameTimer() + 20000
        while GetGameTimer() < back and alive(p) do
            local me = GetEntityCoords(PlayerPedId())
            if #(GetEntityCoords(p.ent) - me) < 2.2 then break end
            TaskGoToEntity(p.ent, PlayerPedId(), -1, 1.5, 3.0, 0, 0)
            Wait(500)
        end
        if alive(p) then
            GPE.rpc('play', { id = p.info.id, kind = 'fetch', done = true })
            GPE.notify(GPE.T('fetch_back', p.info.name), 'success')
            GPE.fxAt('heart', GetEntityCoords(p.ent), 0.7)
            GPE.doSc(p, 'beg', 3500)
        end
    elseif alive(p) then
        GPE.follow(p)
    end
    if DoesEntityExist(ball) then DetachEntity(ball, true, true) DeleteObject(ball) end
    fetching = false
end
RegisterNetEvent('gpe:fetch', function()
    for _, p in ipairs(GPE.outList()) do
        if p.info.can and p.info.can.fetch then return GPE.fetch(p.info.id) end
    end
    GPE.notify(GPE.T('cant'), 'error')
end)

-- ---------------------------------------------------------------------------
-- caça ao tesouro / treasure hunt
-- ---------------------------------------------------------------------------
local hunting = nil
function GPE.treasure(id)
    local p = P(id)
    if not alive(p) or hunting then return end
    local r = GPE.rpc('treasureStart', { id = p.info.id })
    if not r or not r.ok then return end
    local target = vector3(r.x, r.y, r.z)
    local ok, gz = GetGroundZFor_3dCoord(r.x, r.y, r.z + 50.0, false)
    if ok then target = vector3(r.x, r.y, gz) end
    hunting = { id = p.info.id, target = target, untilT = GetGameTimer() + (r.secs or 360) * 1000 }
    if IsEntityAttached(p.ent) then DetachEntity(p.ent, true, true) end
    p.mode = 'treasure'
    GPE.doSc(p, 'sniff', 3000, function() end)
    p.mode = 'treasure'
    Wait(3000)
    CreateThread(function()
        local lastMove = 0
        while hunting and alive(p) do
            local me = GetEntityCoords(PlayerPedId())
            local pc = GetEntityCoords(p.ent)
            local dTarget = #(vector2(pc.x, pc.y) - vector2(target.x, target.y))
            local dMe = #(me - pc)
            -- quente ou frio / hot or cold
            local myD = #(vector2(me.x, me.y) - vector2(target.x, target.y))
            SendNUIMessage({ action = 'treasure', on = true, p = math.max(0, math.min(1, 1 - myD / 110)), name = p.info.name, lang = GPE.lang() })
            if GetGameTimer() > hunting.untilT then
                GPE.rpc('treasureLost')
                break
            end
            if dTarget < 2.5 then
                -- espera o dono chegar e cava / waits for the owner and digs
                if myD < 9.0 then
                    GPE.doSc(p, 'dig', 6000, function() end)
                    GPE.sfxLocal('dig')
                    Wait(5500)
                    local rr = GPE.rpc('treasureDig', { id = p.info.id })
                    if rr and rr.ok then GPE.fxAt('dust', target, 1.0) GPE.sfxLocal('chime') end
                    break
                elseif GetGameTimer() - lastMove > 4000 then
                    lastMove = GetGameTimer()
                    GPE.scenario(p.ent, p.info.sc.sit or p.info.sc.rest or p.info.sc.sniff, 4000)
                end
            elseif dMe > 18.0 then
                -- não deixa o dono para trás / waits for the owner
                if GetGameTimer() - lastMove > 1500 then lastMove = GetGameTimer() ClearPedTasks(p.ent) TaskTurnPedToFaceEntity(p.ent, PlayerPedId(), 1000) end
            elseif GetGameTimer() - lastMove > 1500 then
                lastMove = GetGameTimer()
                TaskGoToCoordAnyMeans(p.ent, target.x, target.y, target.z, 1.6, 0, false, 786603, 0xbf800000)
            end
            Wait(400)
        end
        hunting = nil
        SendNUIMessage({ action = 'treasure', on = false })
        if alive(p) then GPE.follow(p) end
    end)
end

-- ---------------------------------------------------------------------------
-- caçar, farejar rastro e voar / hunt, track & fly
-- ---------------------------------------------------------------------------
function GPE.hunt(id)
    local p = P(id)
    if not alive(p) then return end
    local t = GPE.aimSelect('target', GPE.T('k_send'), { range = Config.Hunt.Range, ignore = p.ent })
    if not t or not alive(p) then return end
    if IsPedAPlayer(t) and not Config.Hunt.Players then GPE.notify(GPE.T('no_players'), 'error') return end
    local r = GPE.rpc('skill', { id = p.info.id, kind = 'hunt', player = IsPedAPlayer(t) })
    if not r or not r.ok then return end
    GPE.play('point')
    if IsEntityAttached(p.ent) then DetachEntity(p.ent, true, true) SetEntityCollision(p.ent, true, true) end
    ClearPedTasks(p.ent)
    if p.info.bird then
        local c = GetEntityCoords(t)
        pcall(Citizen.InvokeNative, 0xD6CFC2D59DA72042, p.ent, 3.0, c.x, c.y, c.z + 1.0, 1, 0)
    end
    TaskCombatPed(p.ent, t, 0, 16)
    p.mode = 'hunt'
    p.target = t
    GPE.notify(GPE.T('hunt_go', p.info.name), 'info')
end

function GPE.track(id)
    local p = P(id)
    if not alive(p) then return end
    local r = GPE.rpc('skill', { id = p.info.id, kind = 'track' })
    if not r or not r.ok then return end
    if not p.info.bird then GPE.doSc(p, 'sniff', 3500) else GPE.fly(id, true) end
    Wait(2500)
    -- marca os bichos por perto no mapa por 40s / marks nearby animals on the map for 40s
    local ok, pool = pcall(GetGamePool, 'CPed')
    local me = GetEntityCoords(PlayerPedId())
    local n = 0
    for _, e in ipairs(ok and pool or {}) do
        if n >= 12 then break end
        if DoesEntityExist(e) and not IsPedHuman(e) and not IsEntityDead(e) and not Entity(e).state.gpePet and #(GetEntityCoords(e) - me) < 150.0 then
            local b = Citizen.InvokeNative(0x23F74C2FDA6E7C61, joaat('BLIP_STYLE_HERDING_ANIMAL'), e)
            if b and b ~= 0 then
                SetBlipSprite(b, joaat('blip_animal'), true)
                SetTimeout(40000, function() if DoesBlipExist(b) then RemoveBlip(b) end end)
                n = n + 1
            end
        end
    end
    GPE.notify(('%s · %d'):format(p.info.name, n), 'info')
end

-- furtar: o gato vai até a pessoa mais perto e volta com alguma coisa (ou é pego)
function GPE.steal(id)
    local p = P(id)
    if not alive(p) then return end
    local me = PlayerPedId()
    local mc = GetEntityCoords(me)
    local best, bd
    local ok, pool = pcall(GetGamePool, 'CPed')
    for _, e in ipairs(ok and pool or {}) do
        if e ~= me and e ~= p.ent and DoesEntityExist(e) and IsPedHuman(e) and not IsPedAPlayer(e) and not IsEntityDead(e) then
            local d = #(GetEntityCoords(e) - mc)
            if d <= ((Config.Steal or {}).Range or 15.0) and (not bd or d < bd) then best, bd = e, d end
        end
    end
    if not best then GPE.notify(GPE.T('steal_none'), 'error') return end
    if IsEntityAttached(p.ent) then DetachEntity(p.ent, true, true) SetEntityCollision(p.ent, true, true) end
    ClearPedTasks(p.ent)
    p.mode = 'steal'
    TaskGoToEntity(p.ent, best, 12000, 1.2, 2.0, 0, 0)
    local lim = GetGameTimer() + 12000
    while GetGameTimer() < lim and alive(p) and DoesEntityExist(best) and #(GetEntityCoords(p.ent) - GetEntityCoords(best)) > 1.6 do Wait(200) end
    if not alive(p) then return end
    Wait(1200)
    local r = GPE.rpc('stealDone', { id = p.info.id })
    if r and r.caught and DoesEntityExist(best) then
        TaskTurnPedToFaceEntity(best, p.ent, 1500)
        TaskSmartFleePed(p.ent, best, 20.0, 4000, false, false)
        Wait(2500)
    end
    GPE.follow(p)
end

-- farejar: o cão procura em volta quem carrega coisa roubada, veneno ou bolsa escondida, vai até a pessoa e late
function GPE.sniff(id)
    local p = P(id)
    if not alive(p) then return end
    GPE.doSc(p, 'sniff', 3500)
    Wait(3000)
    local r = GPE.rpc('sniff', { id = p.info.id })
    if not r or not r.ok or not r.target or not alive(p) then return end
    local pl = GetPlayerFromServerId(r.target)
    local tped = pl and pl ~= -1 and GetPlayerPed(pl) or 0
    if tped == 0 then return end
    if IsEntityAttached(p.ent) then DetachEntity(p.ent, true, true) SetEntityCollision(p.ent, true, true) end
    ClearPedTasks(p.ent)
    p.mode = 'sniff'
    TaskGoToEntity(p.ent, tped, 15000, 1.5, 2.0, 0, 0)
    local lim = GetGameTimer() + 15000
    while GetGameTimer() < lim and alive(p) and #(GetEntityCoords(p.ent) - GetEntityCoords(tped)) > 2.2 do Wait(250) end
    if alive(p) then GPE.doSc(p, 'bark', 5000) end
    Wait(5000)
    if alive(p) then GPE.follow(p) end
end

-- pássaro voa até a mira e volta / bird flies to the crosshair and back
function GPE.fly(id, quick)
    local p = P(id)
    if not alive(p) or not p.info.bird then return end
    local r = GPE.rpc('skill', { id = p.info.id, kind = 'fly' })
    if not r or not r.ok then return end
    local spot = quick and (GetEntityCoords(PlayerPedId()) + vector3(math.random(-25, 25), math.random(-25, 25), 25.0)) or GPE.aimSelect('spot', GPE.T('alt_fly'), {})
    if not spot or not alive(p) then return end
    if IsEntityAttached(p.ent) then DetachEntity(p.ent, true, true) end
    SetEntityCollision(p.ent, true, true)
    p.mode = 'fly'
    CreateThread(function()
        local t = GetGameTimer() + 9000
        while GetGameTimer() < t and alive(p) do
            pcall(Citizen.InvokeNative, 0xD6CFC2D59DA72042, p.ent, 3.0, spot.x, spot.y, spot.z + 3.0, 1, 0)
            if #(GetEntityCoords(p.ent) - spot) < 5.0 then break end
            Wait(500)
        end
        local back = GetGameTimer() + 12000
        while GetGameTimer() < back and alive(p) do
            local me = GetEntityCoords(PlayerPedId())
            pcall(Citizen.InvokeNative, 0xD6CFC2D59DA72042, p.ent, 3.0, me.x, me.y, me.z + 1.6, 1, 0)
            if #(GetEntityCoords(p.ent) - me) < 2.5 then break end
            Wait(400)
        end
        if alive(p) then GPE.follow(p) end
    end)
end

-- ---------------------------------------------------------------------------
-- comedouro e caminha / bowl & bed
-- ---------------------------------------------------------------------------
function GPE.goEat(id, place)
    local p = P(id)
    if not alive(p) then return end
    local r = GPE.rpc('bowlEat', { id = id, place = place.id })
    if not r or not r.ok then return end
    if IsEntityAttached(p.ent) then DetachEntity(p.ent, true, true) end
    p.mode = 'busy'
    local c = vector3(place.x, place.y, place.z)
    TaskGoToCoordAnyMeans(p.ent, c.x, c.y, c.z, 1.5, 0, false, 786603, 0xbf800000)
    local t = GetGameTimer() + 15000
    while GetGameTimer() < t and alive(p) and #(GetEntityCoords(p.ent) - c) > 1.3 do Wait(300) end
    if not alive(p) then return end
    TaskTurnPedToFaceCoord(p.ent, c.x, c.y, c.z, 600)
    Wait(600)
    GPE.scenario(p.ent, p.info.sc.eat or p.info.sc.sniff, 6000)
    Wait(6000)
    GPE.rpc('bowlEat', { id = id, place = place.id, done = true })
    GPE.follow(p)
end
function GPE.goSleep(id, place)
    local p = P(id)
    if not alive(p) then return end
    local r = GPE.rpc('bedSleep', { id = id, place = place.id })
    if not r or not r.ok then return end
    if IsEntityAttached(p.ent) then DetachEntity(p.ent, true, true) end
    p.mode = 'sleep'
    local c = vector3(place.x, place.y, place.z)
    TaskGoToCoordAnyMeans(p.ent, c.x, c.y, c.z, 1.2, 0, false, 786603, 0xbf800000)
    local t = GetGameTimer() + 15000
    while GetGameTimer() < t and alive(p) and #(GetEntityCoords(p.ent) - c) > 1.0 do Wait(300) end
    if not alive(p) then return end
    GPE.scenario(p.ent, p.info.sc.sleep or p.info.sc.rest, -1)
    local start = GetGameTimer()
    -- dorme até você chamar (Seguir) ou se afastar / sleeps until called or you walk away
    while alive(p) and p.mode == 'sleep' and #(GetEntityCoords(PlayerPedId()) - c) < 40.0 do Wait(1000) end
    GPE.rpc('bedSleep', { id = id, place = place.id, secs = math.floor((GetGameTimer() - start) / 1000) })
    if alive(p) and p.mode == 'sleep' then GPE.follow(p) end
end

-- ---------------------------------------------------------------------------
-- guarda: defende o dono de quem atacar / guard: defends the owner from attackers
-- ---------------------------------------------------------------------------
CreateThread(function()
    while true do
        local list = GPE.outList()
        local guards = {}
        for _, p in ipairs(list) do
            local mine = GPE.mineById(p.info.id) or {}
            if p.info.can and p.info.can.guard and (mine.level or p.info.level or 1) >= (Config.Unlock.guard or 1) and p.mode ~= 'hunt' and p.mode ~= 'sleep' and alive(p) then
                guards[#guards + 1] = p
            end
        end
        if #guards > 0 then
            local me = PlayerPedId()
            local mc = GetEntityCoords(me)
            local ok, pool = pcall(GetGamePool, 'CPed')
            for _, e in ipairs(ok and pool or {}) do
                if e ~= me and DoesEntityExist(e) and not IsEntityDead(e) and not Entity(e).state.gpePet and #(GetEntityCoords(e) - mc) < Config.Guard.Range then
                    local fight = Citizen.InvokeNative(0x4859F1FC66A6278E, e, me)
                    if (fight == true or fight == 1) and (Config.Guard.Players or not IsPedAPlayer(e)) then
                        for _, g in ipairs(guards) do
                            if IsEntityAttached(g.ent) then DetachEntity(g.ent, true, true) end
                            ClearPedTasks(g.ent)
                            TaskCombatPed(g.ent, e, 0, 16)
                            g.mode = 'hunt'
                            g.target = e
                        end
                        break
                    end
                end
            end
            Wait(800)
        else
            Wait(2000)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- prévia na loja ("Ver de perto"): o bicho aparece na Vitrine (ou na sua frente) com câmera própria
-- shop preview ("Look closer"): the animal shows up at the Showcase (or in front of you) with its own camera
-- ---------------------------------------------------------------------------
local preview, pcam = nil, nil
local pv = { yaw = 0.0, dist = 2.4, base = nil, h = 0.0, bird = false }
local function showcaseSpot()
    local me = GetEntityCoords(PlayerPedId())
    local best, bd = nil, Config.Preview.Range
    for _, p in ipairs(GlobalState.gpePoints or {}) do
        if p.type == 'vitrine' then
            local d = #(me - vector3(p.x, p.y, p.z))
            if d < bd then best, bd = p, d end
        end
    end
    return best
end
local function camUpdate()
    if not pcam or not preview or not DoesEntityExist(preview) then return end
    local c = GetEntityCoords(preview)
    local a = math.rad(pv.h + pv.yaw)
    local h = Config.Preview.CamHeight + (pv.bird and 0.2 or 0.0)
    local cx, cy = c.x - math.sin(a) * pv.dist, c.y + math.cos(a) * pv.dist
    SetCamCoord(pcam, cx, cy, c.z + h)
    PointCamAtCoord(pcam, c.x, c.y, c.z + 0.15)
end
local function delPreviewPed()
    if preview and DoesEntityExist(preview) then DeleteEntity(preview) end
    preview = nil
end
function GPE.previewOff()
    delPreviewPed()
    if pcam then
        RenderScriptCams(false, true, 400, true, true, 0)
        DestroyCam(pcam, false)
        pcam = nil
    end
end
GPE.uiAct.preview = function(d)
    local s = GPE.Pets[tostring(d.id or '')]
    if not s then return { ok = false } end
    delPreviewPed()
    CreateThread(function()
        local m = GPE.loadModel(s.model)
        if not m then return end
        local ped = PlayerPedId()
        local spot = showcaseSpot()
        local x, y, z, h
        if spot then
            x, y, z, h = spot.x, spot.y, spot.z, spot.h or 0.0
        else
            local c = GetOffsetFromEntityInWorldCoords(ped, 0.0, 2.2, 0.0)
            local ok, gz = GetGroundZFor_3dCoord(c.x, c.y, c.z + 2.0, false)
            x, y, z, h = c.x, c.y, ok and gz or c.z, GetEntityHeading(ped) + 180.0
        end
        local e = CreatePed(m, x, y, z, h, false, false, false, false)
        SetModelAsNoLongerNeeded(m)
        if not e or e == 0 then return end
        GPE.applyLook(e, { coat = tonumber(d.coat) or 1, scale = 1.0 })
        SetEntityInvincible(e, true)
        SetBlockingOfNonTemporaryEvents(e, true)
        pv.bird = s.kind == 'bird'
        FreezeEntityPosition(e, true)
        if pv.bird then SetEntityCoordsNoOffset(e, x, y, z + 1.0, false, false, false) end
        preview = e
        local sc = GPE.sc(s, 'sit') or GPE.sc(s, 'perch')
        if sc then TaskStartScenarioInPlace(e, joaat(sc), -1, true, false, false, false) end
        -- câmera de vitrine / showcase camera
        if not pcam then
            pv.yaw, pv.dist, pv.h = 0.0, Config.Preview.CamDist, h
            pcam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
            SetCamFov(pcam, 45.0)
            camUpdate()
            SetCamActive(pcam, true)
            RenderScriptCams(true, true, 500, true, true, 0)
        else
            pv.h = h
            camUpdate()
        end
    end)
    return { ok = true }
end
-- girar e aproximar / rotate and zoom
GPE.uiAct.previewCtl = function(d)
    pv.yaw = (pv.yaw + (tonumber(d.rot) or 0.0)) % 360.0
    pv.dist = math.max(1.2, math.min(5.0, pv.dist + (tonumber(d.zoom) or 0.0)))
    camUpdate()
    return { ok = true }
end
GPE.uiAct.previewEnd = function() GPE.previewOff() return { ok = true } end
GPE.onCleanup(function() GPE.previewOff() end)

-- ============================================================================
-- Pets de rua / Strays
--   Bichos largados pelo mapa (GlobalState.gpeStrays). Chegue devagar (correr assusta),
--   segure ALT → "Conquistar" (ou use a Coleira) e ganhe a confiança no minijogo.
--   Stray animals around the map. Walk up slowly (running scares them), hold ALT → "Win over"
--   (or use the Collar) and earn their trust in the minigame.
-- ============================================================================
local ST = Config.Strays or {}
local SH = Config.Shelter or {}
local Strays = {}       -- [id] = { ent, s, nextT, home }
local taming = nil

local function groundZ(x, y, hint)
    for _, h in ipairs({ hint + 3.0, hint + 40.0, 1000.0 }) do
        local ok, gz = GetGroundZFor_3dCoord(x + 0.0, y + 0.0, h + 0.0, false)
        if ok and gz and gz ~= 0.0 then return gz end
    end
    return nil
end
local LOCAL = {}   -- bichos/NPCs criados aqui (rua, abrigo) / peds made here (strays, shelter)
local function localPed(model, x, y, z, h)
    local m = GPE.loadModel(model)
    if not m then return nil end
    local e = CreatePed(m, x + 0.0, y + 0.0, z + 0.0, (h or 0.0) + 0.0, false, false, false, false)
    SetModelAsNoLongerNeeded(m)
    if not e or e == 0 then return nil end
    SetEntityInvincible(e, true)
    SetBlockingOfNonTemporaryEvents(e, true)
    pcall(SetPedFleeAttributes, e, 0, false)
    SetEntityAsMissionEntity(e, true, true)
    LOCAL[e] = true
    return e
end
local function delPed(e) if e and DoesEntityExist(e) then SetEntityAsMissionEntity(e, true, true) DeleteEntity(e) end end
local function fadeOut(e, ms)
    CreateThread(function()
        local steps = 10
        for i = steps, 0, -1 do if not DoesEntityExist(e) then return end SetEntityAlpha(e, math.floor(255 * i / steps), false) Wait((ms or 1500) // steps) end
        delPed(e)
    end)
end
local function scOf(species, action) return GPE.sc(species, action) end

local function spawnStray(s, me)
    local gz = groundZ(s.x, s.y, me.z)
    if not gz then return end
    local e = localPed(s.model, s.x, s.y, gz, math.random(0, 359))
    if not e then return end
    GPE.applyLook(e, { coat = s.coat, scale = s.scale })
    Strays[s.id] = { ent = e, s = s, nextT = 0, home = vector3(s.x, s.y, gz) }
    GPE.scenario(e, scOf(s.species, 'rest') or scOf(s.species, 'sit'), -1)
end
local function removeStray(id)
    local st = Strays[id]
    Strays[id] = nil
    if st then delPed(st.ent) end
end
-- vida de rua: anda um pouco, cheira, senta, dorme / street life: wanders, sniffs, sits, sleeps
local LIFE = { 'sit', 'rest', 'sniff', 'sleep', 'walk', 'walk' }
local function strayLife(st, ped, me)
    local e = st.ent
    if st.taming or st.fleeing or not DoesEntityExist(e) then return end
    local now = GetGameTimer()
    -- correndo perto assusta / running close scares it
    local d = #(GetEntityCoords(e) - me)
    if d < 7.0 and (IsPedSprinting(ped) or IsPedRunning(ped) or IsPedOnMount(ped)) and now > (st.scared or 0) then
        st.scared = now + 4000
        st.nextT = now + 4000
        local away = GetEntityCoords(e) + (GetEntityCoords(e) - me) / math.max(d, 0.1) * 6.0
        ClearPedTasks(e)
        TaskGoToCoordAnyMeans(e, away.x, away.y, away.z, 2.6, 0, false, 786603, 0xbf800000)
        GPE.sfxLocal('bad', d, 20.0)
        return
    end
    if now < st.nextT then return end
    st.nextT = now + math.random(9000, 18000)
    local what = LIFE[math.random(#LIFE)]
    if what == 'walk' then
        local a, r = math.random() * math.pi * 2, math.random() * 5.0
        local tx, ty = st.home.x + math.cos(a) * r, st.home.y + math.sin(a) * r
        ClearPedTasks(e)
        TaskGoToCoordAnyMeans(e, tx, ty, st.home.z, 1.0, 0, false, 786603, 0xbf800000)
    else
        GPE.scenario(e, scOf(st.s.species, what) or scOf(st.s.species, 'sit'), -1)
    end
end

local function nearestStray(c, range)
    local best, bd = nil, range or 2.6
    for id, st in pairs(Strays) do
        if DoesEntityExist(st.ent) and not st.fleeing then
            local d = #(GetEntityCoords(st.ent) - c)
            if d < bd then best, bd = id, d end
        end
    end
    return best
end

-- bichos do mapa que estão no catálogo / map animals that are in the catalog
local byModel = nil
local function speciesOfModel(h)
    if not byModel then
        byModel = {}
        for id, sp in pairs(GPE.Pets or {}) do byModel[joaat(sp.model) & 0xFFFFFFFF] = id end
        for model, id in pairs(ST.Models or {}) do byModel[joaat(model) & 0xFFFFFFFF] = id end
    end
    return byModel[(h or 0) & 0xFFFFFFFF]
end
local function isMyStrayOrPet(e)
    if LOCAL[e] then return true end
    if GPE.isClone and GPE.isClone(e) then return true end
    for _, st in pairs(Strays) do if st.ent == e then return true end end
    if GPE.petOf then for _, p in pairs(GPE.allPets and GPE.allPets() or {}) do if p.ent == e then return true end end end
    return false
end
-- modelos que nunca viram pet pela coleira (Config NoWild) / models the collar never tames
local NoWildH
local function noWild(model)
    if not NoWildH then
        NoWildH = {}
        for k, v in pairs(ST.NoWild or {}) do if v then NoWildH[GetHashKey(k) & 0xFFFFFFFF] = true end end
    end
    return NoWildH[model & 0xFFFFFFFF] == true
end
local function nearestWild(c, range)
    if ST.Wild == false then return nil end
    local best, bd, bsp = nil, range or 2.6, nil
    local ok, pool = pcall(GetGamePool, 'CPed')
    if not ok or type(pool) ~= 'table' then return nil end
    for _, e in ipairs(pool) do
        if e ~= PlayerPedId() and DoesEntityExist(e) and not IsPedHuman(e) and not IsEntityDead(e) then
            local d = #(GetEntityCoords(e) - c)
            if d < bd then
                local sp = speciesOfModel(GetEntityModel(e))
                -- pet de jogador nunca; bicho criado por outro script só se WildScripted / never a player's pet; scripted animals only if WildScripted
                local st = Entity(e).state
                local blocked = (st and (st.gpePet or st.gardenc or st.gcoPigeon)) or isMyStrayOrPet(e) or noWild(GetEntityModel(e))   -- st.gardenc = animal do Garden-Curral (nunca vira pet) or (ST.WildScripted == false and IsEntityAMissionEntity(e))
                if sp and not blocked then best, bd, bsp = e, d, sp end
            end
        end
    end
    return best, bsp
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local me = GetEntityCoords(ped)
        local seen = {}
        if ST.Enabled ~= false then
            for _, s in ipairs(GlobalState.gpeStrays or {}) do
                seen[s.id] = true
                local d = #(vector2(me.x, me.y) - vector2(s.x, s.y))
                if d < 80.0 and not Strays[s.id] then spawnStray(s, me)
                elseif d > 110.0 and Strays[s.id] and not Strays[s.id].taming then removeStray(s.id) end
            end
        end
        for id, st in pairs(Strays) do
            if not seen[id] and not st.taming and not st.fleeing and not st.keep then removeStray(id)
            else strayLife(st, ped, me) end
        end
        -- ALT perto / ALT up close
        local id = (not taming and not GPE.view and not GPE.busy()) and nearestStray(me, 2.6) or nil
        local wild, wsp = nil, nil
        if not id and not taming and not GPE.view and not GPE.busy() and not IsPedOnMount(ped) then wild, wsp = nearestWild(me, 2.2) end
        if id then
            local st = Strays[id]
            local sp = GPE.Pets[st.s.species] or {}
            local title = LL(sp.label, GPE.lang()) .. ' · ' .. GPE.T('stray_tag')
            GPE.offer('stray', title, { { GPE.T('alt_tame'), function() GPE.tame(id) end } })
        elseif wild then
            local sp = GPE.Pets[wsp] or {}
            local e = wild
            GPE.offer('stray', LL(sp.label, GPE.lang()), { { GPE.T('alt_tame'), function() GPE.tameWild(e, wsp) end } })
        else
            GPE.offer('stray', nil)
        end
        Wait((id or wild) and 250 or 700)
    end
end)

-- usou a coleira: pega o mais perto / used the collar: nearest stray
RegisterNetEvent('gpe:collarUse', function()
    local c = GetEntityCoords(PlayerPedId())
    local id = nearestStray(c, 4.0)
    if id then GPE.tame(id) return end
    local e, sp = nearestWild(c, 4.0)
    if e then GPE.tameWild(e, sp) return end
    GPE.notify(GPE.T('stray_none'), 'error')
end)

local function endTaming()
    local ped = PlayerPedId()
    GPE.view = nil
    SetNuiFocus(false, false)
    GPE.stopAnim(ped)
    GPE.setBusy(false)
end
local function beginGame(e, sp, r)
    local ped = PlayerPedId()
    GPE.setBusy(true)
    ClearPedTasks(e)
    TaskTurnPedToFaceEntity(ped, e, 900)
    TaskTurnPedToFaceEntity(e, ped, 1500)
    Wait(900)
    local a = Config.Anims.pet
    GPE.anim(ped, a.dict, a.name, 1, -1)   -- agachado, mão estendida / crouched, hand out
    GPE.scenario(e, scOf(sp, 'sit') or scOf(sp, 'rest'), -1)
    local rar = Config.Rarities[r.rarity or 'comum'] or {}
    GPE.view = 'stray'
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'stray', lang = GPE.lang(), game = r.game, label = r.label, kind = r.kind,
        rarity = LL(rar.label, GPE.lang()), color = rar.color })
end
function GPE.tame(id)
    if taming or GPE.busy() or GPE.view then return end
    local st = Strays[id]
    if not st or not DoesEntityExist(st.ent) then return end
    local r = GPE.rpc('strayStart', { id = id })
    if not r or not r.ok then return end
    taming = { id = id, ent = st.ent, sp = st.s.species }
    st.taming = true
    beginGame(st.ent, st.s.species, r)
end
-- qualquer bicho do mapa que está no catálogo / any map animal that is in the catalog
function GPE.tameWild(e, sp)
    if taming or GPE.busy() or GPE.view or not DoesEntityExist(e) then return end
    if Entity(e).state.gardenc then return end   -- animal do curral
    local c = GetEntityCoords(e)
    local net = NetworkGetEntityIsNetworked(e) and NetworkGetNetworkIdFromEntity(e) or 0
    local r = GPE.rpc('wildStart', { species = sp, net = net, at = { x = c.x, y = c.y, z = c.z } })
    if not r or not r.ok then return end
    GPE.control(e)
    SetBlockingOfNonTemporaryEvents(e, true)
    taming = { ent = e, sp = sp, wild = true }
    beginGame(e, sp, r)
end
-- cada tentativa: o bicho reage / each try: the animal reacts
GPE.uiAct.strayStep = function(d)
    if not taming or not DoesEntityExist(taming.ent) then return { ok = false } end
    local e, sp = taming.ent, taming.sp
    if d.ok then
        GPE.sfxLocal(d.n and d.n >= 2 and 'purr' or 'tick')
        if math.random() < 0.5 then GPE.fxAt('heart', GetEntityCoords(e) + vector3(0, 0, 0.5), 0.5) end
        GPE.scenario(e, scOf(sp, d.n and d.n >= 2 and 'beg' or 'sit') or scOf(sp, 'sit'), -1)
    else
        GPE.sfxLocal('growl')
        ClearPedTasks(e)
        local back = GetOffsetFromEntityInWorldCoords(e, 0.0, -1.0, 0.0)
        TaskGoToCoordAnyMeans(e, back.x, back.y, back.z, 1.2, 0, false, 786603, 0xbf800000)
        SetTimeout(1200, function() if taming and DoesEntityExist(e) then TaskTurnPedToFaceEntity(e, PlayerPedId(), 1200) end end)
    end
    return { ok = true }
end
GPE.uiAct.strayDone = function(d)
    if not taming then return { ok = false } end
    local tm = taming
    taming = nil
    local st = Strays[tm.id]
    local e = tm.ent
    if d.quit then
        GPE.rpc('strayCancel')
        if st then st.taming = false st.nextT = 0 end
        if tm.wild and DoesEntityExist(e) then SetBlockingOfNonTemporaryEvents(e, false) ClearPedTasks(e) end
        endTaming()
        return { ok = true }
    end
    local c = DoesEntityExist(e) and GetEntityCoords(e) or GetEntityCoords(PlayerPedId())
    local r = GPE.rpc('strayEnd', { id = tm.id, win = d.win == true, name = d.name, at = { x = c.x, y = c.y, z = c.z } })
    endTaming()
    if d.win and r and r.ok then
        if tm.id then Strays[tm.id] = nil end
        if tm.wild then
            -- o bicho do mapa some e no lugar nasce o seu pet / the map animal vanishes and your pet appears in its place
            CreateThread(function()
                Wait(500)
                if GPE.control(e) then SetEntityAsMissionEntity(e, true, true) DeleteEntity(e)
                elseif DoesEntityExist(e) then SetEntityVisible(e, false) SetEntityCollision(e, false, false) end
            end)
        end
        GPE.fxAt('heart', c + vector3(0, 0, 0.6), 0.9)
        GPE.sfxLocal('heart')
        -- o pet de verdade nasce no mesmo lugar; o da rua some logo depois / the real pet spawns there; the stray vanishes right after
        if not tm.wild then SetTimeout(700, function() delPed(e) end) end
        CreateThread(function() Wait(800) GPE.setBusy(true) Wait(GPE.play('pet')) GPE.stopAnim() GPE.setBusy(false) end)
        return { ok = true, name = r.name }
    end
    -- fugiu / it ran away
    if st then st.taming = false st.fleeing = true end
    if DoesEntityExist(e) then
        ClearPedTasks(e)
        local away = GetEntityCoords(e) + (GetEntityCoords(e) - GetEntityCoords(PlayerPedId())) * 12.0
        TaskGoToCoordAnyMeans(e, away.x, away.y, away.z, 3.0, 0, false, 786603, 0xbf800000)
        GPE.sfxLocal('bad')
        if tm.wild then
            SetBlockingOfNonTemporaryEvents(e, false)
            pcall(TaskSmartFleePed, e, PlayerPedId(), 40.0, -1, 0, 3.0, 0)
        else
            SetTimeout(5000, function() Strays[tm.id] = nil fadeOut(e, 1500) end)
        end
    end
    return { ok = true, fled = true }
end

-- ============================================================================
-- Abrigo: pets esperando e famílias adotando / Shelter: waiting pets & families adopting
-- ============================================================================
local Kennel = {}   -- [entryId] = { ent, scene }
local function pointById(id) for _, p in ipairs(GlobalState.gpePoints or {}) do if p.id == id then return p end end return nil end
local function slotPos(pt, slot)
    local o = (SH.Slots or {})[slot] or { 0.0, 1.5 }
    local rad = math.rad(pt.h or 0.0)
    local x = pt.x + o[1] * math.cos(rad) - o[2] * math.sin(rad)
    local y = pt.y + o[1] * math.sin(rad) + o[2] * math.cos(rad)
    return x, y, groundZ(x, y, pt.z) or pt.z
end
local function spawnKennel(e, pt)
    local x, y, z = slotPos(pt, e.slot)
    local ent = localPed(e.model, x, y, z, (pt.h or 0.0) + math.random(-40, 40))
    if not ent then return end
    GPE.applyLook(ent, { coat = e.coat })
    FreezeEntityPosition(ent, false)
    GPE.scenario(ent, scOf(e.species, 'sit') or scOf(e.species, 'rest'), -1)
    Kennel[e.id] = { ent = ent, species = e.species }
end
CreateThread(function()
    while true do
        local me = GetEntityCoords(PlayerPedId())
        local seen = {}
        for _, e in ipairs(GlobalState.gpeShelter or {}) do
            seen[e.id] = true
            local pt = pointById(e.point)
            if pt then
                local d = #(me - vector3(pt.x, pt.y, pt.z))
                if d < 70.0 and not Kennel[e.id] then spawnKennel(e, pt)
                elseif d > 90.0 and Kennel[e.id] and not Kennel[e.id].scene then delPed(Kennel[e.id].ent) Kennel[e.id] = nil end
            end
        end
        for id, k in pairs(Kennel) do if not seen[id] and not k.scene then delPed(k.ent) Kennel[id] = nil end end
        Wait(1500)
    end
end)

-- uma família chega, faz carinho e leva o pet embora / a family arrives, pets it and leaves with it
RegisterNetEvent('gpe:adoptScene', function(sc)
    if type(sc) ~= 'table' then return end
    CreateThread(function()
        local k = Kennel[sc.id]
        local pet = k and k.ent
        local pt = { x = sc.x, y = sc.y, z = sc.z, h = sc.h }
        if not pet or not DoesEntityExist(pet) then
            local x, y, z = slotPos(pt, sc.slot)
            pet = localPed(sc.model, x, y, z, sc.h)
            if not pet then return end
            GPE.applyLook(pet, { coat = sc.coat })
        end
        Kennel[sc.id] = { ent = pet, scene = true }
        local species = k and k.species
        local pp = GetEntityCoords(pet)
        local a = math.rad((sc.seed or 0) % 360)
        local sx, sy = pp.x + math.cos(a) * 22.0, pp.y + math.sin(a) * 22.0
        local sz = groundZ(sx, sy, pp.z) or pp.z
        local npc = localPed(sc.adopter, sx, sy, sz, 0.0) or localPed(Config.NpcFallback, sx, sy, sz, 0.0)
        if not npc then Kennel[sc.id] = nil delPed(pet) return end
        Citizen.InvokeNative(0x283978A15512B2FE, npc, true)   -- roupa / outfit
        TaskGoToCoordAnyMeans(npc, pp.x, pp.y, pp.z, 1.0, 0, false, 786603, 0xbf800000)
        local t = GetGameTimer() + 15000
        while GetGameTimer() < t and DoesEntityExist(npc) and #(GetEntityCoords(npc) - pp) > 1.4 do Wait(250) end
        if not DoesEntityExist(npc) then return end
        ClearPedTasks(npc)
        TaskTurnPedToFaceEntity(npc, pet, 900)
        TaskTurnPedToFaceEntity(pet, npc, 900)
        Wait(900)
        local an = Config.Anims.pet
        GPE.anim(npc, an.dict, an.name, 1, -1)
        if species then GPE.scenario(pet, scOf(species, 'beg') or scOf(species, 'sit'), 3500) end
        local dist = #(GetEntityCoords(PlayerPedId()) - pp)
        GPE.sfxLocal('heart', dist, 30.0)
        GPE.fxAt('heart', pp + vector3(0, 0, 0.6), 0.8)
        Wait(3200)
        GPE.fxAt('heart', pp + vector3(0, 0, 0.6), 0.6)
        ClearPedTasks(npc) ClearPedTasks(pet)
        -- vão embora juntos / they leave together
        local fx, fy = pp.x + math.cos(a) * 45.0, pp.y + math.sin(a) * 45.0
        TaskGoToCoordAnyMeans(npc, fx, fy, groundZ(fx, fy, pp.z) or pp.z, 1.0, 0, false, 786603, 0xbf800000)
        TaskFollowToOffsetOfEntity(pet, npc, 0.7, -0.9, 0.0, 1.2, -1, 1.0, true, false, false, false, false, false)
        GPE.sfxLocal('chime', dist, 30.0)
        Wait(13000)
        fadeOut(npc, 1500) fadeOut(pet, 1500)
        Wait(1600)
        Kennel[sc.id] = nil
    end)
end)

GPE.onCleanup(function()
    for id in pairs(Strays) do removeStray(id) end
    for _, k in pairs(Kennel) do delPed(k.ent) end
    if taming then SetNuiFocus(false, false) end
end)
