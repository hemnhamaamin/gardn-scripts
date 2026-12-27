-- ============================================================================
--  Garden-Bueiros · ratos do Submundo (04/12 · v2)
--  Só para quem está lá embaixo (cada um vê os seus, sem sincronizar: zero peso na rede).
--  Lá embaixo não tem navmesh, então o script anda com eles: sorteia um ponto de chão perto,
--  manda o rato ir em linha reta, para um pouco, vai para outro. Se o jogo não mexer o rato,
--  o script arrasta ele até o ponto. Chegou alguém perto, foge correndo.
--  Cada rato vive um tempo sorteado e some (entrou num buraco); outro nasce em outro canto.
--  Dá para matar: tiro, soco/faca e pisão (o script confere, porque bicho local às vezes não toma dano).
-- ============================================================================
local R = Config.Ratos or {}
if R.Enabled == false then return end

local Rats = {}       -- lista de { ped, born, life, tx, ty, tz, speed, until, last, stuckT, slide, dead }
local wantN = 0
local modelHash

local function cfgN(k, d) local v = R[k] if v == nil then return d end return v end
local function inside()
    local ok, v = pcall(function() return exports[GetCurrentResourceName()]:isInSubmundo() end)
    return ok and v == true
end
local function ray(a, b, ignore)
    local h = StartShapeTestLosProbe(a.x, a.y, a.z, b.x, b.y, b.z, 1 + 16, ignore or 0, 7)
    local st, hit, pos
    repeat st, hit, pos = GetShapeTestResult(h) if st == 1 then Wait(0) end until st ~= 1
    if hit == 1 or hit == true then return pos end
    return nil
end
-- ponto de chão andando a partir de 'from' numa direção sorteada (ou na direção dada)
local function floorFrom(from, minD, maxD, ignore, dir)
    for _ = 1, 6 do
        local d3 = dir
        if not d3 then local a = math.rad(math.random(0, 359)) d3 = vector3(math.cos(a), math.sin(a), 0.0) end
        local o = from + vector3(0.0, 0.0, 0.25)
        local hit = ray(o, o + d3 * maxD, ignore)
        local len = hit and (#(hit - o) - 0.6) or maxD
        if len >= minD then
            local p = o + d3 * (math.random() * (len - minD) + minD)
            local f = ray(p + vector3(0.0, 0.0, 0.6), p - vector3(0.0, 0.0, 4.0), ignore)
            if f and math.abs(f.z - from.z) < 1.6 then
                if not ray(f + vector3(0.0, 0.0, 0.05), f + vector3(0.0, 0.0, 0.45), ignore) then return f end
            end
        end
        if dir then   -- direção fixa (fuga): tenta torto para os lados
            local a = math.atan(dir.y, dir.x) + math.rad(math.random(-70, 70))
            dir = vector3(math.cos(a), math.sin(a), 0.0)
        end
    end
    return nil
end
local function loadModel()
    if modelHash then return modelHash end
    for _, m in ipairs(R.Models or { 'a_c_rat_01' }) do
        local h = joaat(m)
        if IsModelInCdimage(h) then
            RequestModel(h)
            local t = GetGameTimer() + 4000
            while not HasModelLoaded(h) and GetGameTimer() < t do Wait(20) end
            if HasModelLoaded(h) then modelHash = h return h end
        end
    end
    return nil
end

local function goTo(r, p, speed)
    r.tx, r.ty, r.tz, r.speed = p.x, p.y, p.z, speed
    r.slide, r.stuckT = false, 0
    r.last = GetEntityCoords(r.ped)
    ClearPedTasks(r.ped)
    TaskGoStraightToCoord(r.ped, p.x, p.y, p.z, speed, 12000, 40000.0, 0.0, 0)
    r.untilT = GetGameTimer() + 12000
end
local function idle(r, ms)
    r.tx = nil r.slide = false
    ClearPedTasks(r.ped)
    r.untilT = GetGameTimer() + ms
end

local function spawnRat(ped)
    local h = loadModel()
    if not h then return end
    local me = GetEntityCoords(ped)
    local p = floorFrom(me, cfgN('Near', 6.0), cfgN('Far', 38.0), ped)
    if not p then return end
    local rat = CreatePed(h, p.x, p.y, p.z, math.random(0, 359) + 0.0, false, false, false, false)
    if not rat or rat == 0 then return end
    Citizen.InvokeNative(0x283978A15512B2FE, rat, true)        -- sem isto o bicho nasce invisível
    SetEntityAsMissionEntity(rat, true, true)
    SetEntityInvincible(rat, false)
    SetEntityCanBeDamaged(rat, true)
    SetBlockingOfNonTemporaryEvents(rat, true)                 -- o script decide o que ele faz
    SetEntityHealth(rat, 10)
    local L = R.Life or { 20, 70 }
    local r = { ped = rat, born = GetGameTimer(), life = math.random(L[1], L[2]) * 1000 }
    Rats[#Rats + 1] = r
    idle(r, math.random(300, 1500))
end
local function killRat(r)
    if r.dead then return end
    r.dead = GetGameTimer()
    ClearPedTasksImmediately(r.ped)
    SetEntityHealth(r.ped, 0)
    if not IsEntityDead(r.ped) then ApplyDamageToPed(r.ped, 500, 0, 0, 0) end
end
local function clearAll()
    for _, r in ipairs(Rats) do if DoesEntityExist(r.ped) then DeletePed(r.ped) end end
    Rats = {}
end

-- cabeça dos ratos: a cada 250 ms decide para onde cada um vai
local function think(r, me, now)
    local rc = GetEntityCoords(r.ped)
    local d = #(rc - me)
    -- alguém perto: foge correndo para longe
    if r.leaving then return end
    if d < cfgN('Flee', 3.5) and (not r.fleeing or now > r.untilT) then
        local away = rc - me
        away = vector3(away.x, away.y, 0.0)
        local len = #away
        if len < 0.01 then away = vector3(1.0, 0.0, 0.0) else away = away / len end
        local p = floorFrom(rc, 2.5, 10.0, r.ped, away)
        if p then r.fleeing = true goTo(r, p, 3.0) return end
    end
    if r.tx then
        local t = vector3(r.tx, r.ty, r.tz)
        local left = #(vector3(rc.x, rc.y, 0.0) - vector3(t.x, t.y, 0.0))
        if left < 0.45 or now > r.untilT then
            r.fleeing = false
            -- chegou: às vezes para e fareja, às vezes segue direto
            if math.random() < 0.45 then idle(r, math.random(800, 4000)) else r.tx = nil r.untilT = 0 end
            return
        end
        -- o jogo não mexeu o rato (sem navmesh): o script arrasta
        if not r.slide then
            if #(rc - r.last) < 0.08 then r.stuckT = r.stuckT + 1 else r.stuckT = 0 end
            r.last = rc
            if r.stuckT >= 3 then r.slide = true ClearPedTasks(r.ped) end
        end
        return
    end
    if now > (r.untilT or 0) then
        local W = R.Walk or { 1.5, 9.0 }
        local p = floorFrom(rc, W[1], W[2], r.ped)
        if p then goTo(r, p, math.random() < 0.25 and 2.0 or 1.0) else idle(r, 1000) end
    end
end

-- arrasto (quando o jogo não anda com o rato): roda a cada frame
CreateThread(function()
    while true do
        local any = false
        local dt = GetFrameTime()
        for _, r in ipairs(Rats) do
            if r.slide and r.tx and not r.dead and DoesEntityExist(r.ped) then
                any = true
                local c = GetEntityCoords(r.ped)
                local v = vector3(r.tx - c.x, r.ty - c.y, 0.0)
                local len = #v
                if len > 0.05 then
                    local sp = (r.speed >= 3.0 and 3.2) or (r.speed >= 2.0 and 1.8) or 0.9
                    local step = math.min(len, sp * dt)
                    local n = v / len
                    local z = c.z + (r.tz - c.z) * math.min(1.0, step / len)
                    SetEntityCoordsNoOffset(r.ped, c.x + n.x * step, c.y + n.y * step, z, false, false, false)
                    SetEntityHeading(r.ped, (math.deg(math.atan(n.y, n.x)) - 90.0) % 360.0)
                end
            end
        end
        Wait(any and 0 or 250)
    end
end)

-- matar: tiro (linha da mira), golpe de perto e pisão
local function camDir()
    local rot = GetGameplayCamRot(2)
    local x, z = math.rad(rot.x), math.rad(rot.z)
    return vector3(-math.sin(z) * math.abs(math.cos(x)), math.cos(z) * math.abs(math.cos(x)), math.sin(x))
end
local MELEE = { 0x07CE1E61, 0xB2F377E8 }   -- atacar / golpe
CreateThread(function()
    while true do
        if #Rats == 0 then Wait(500) else
            local ped = PlayerPedId()
            local me = GetEntityCoords(ped)
            if IsPedShooting(ped) then
                local o, dir = GetGameplayCamCoord(), camDir()
                for _, r in ipairs(Rats) do
                    if not r.dead and DoesEntityExist(r.ped) then
                        local rc = GetEntityCoords(r.ped) + vector3(0.0, 0.0, 0.08)
                        local t = (rc - o).x * dir.x + (rc - o).y * dir.y + (rc - o).z * dir.z
                        if t > 0.0 and t < 70.0 then
                            local closest = o + dir * t
                            if #(closest - rc) < 0.28 + t * 0.006 then
                                -- confere se não tem parede no meio
                                if not ray(o, rc - dir * 0.15, ped) then killRat(r) end
                            end
                        end
                    end
                end
            end
            local hitting = IsPedInMeleeCombat(ped)
            for _, c in ipairs(MELEE) do if IsControlJustPressed(0, c) then hitting = true end end
            local speed = GetEntitySpeed(ped)
            for _, r in ipairs(Rats) do
                if not r.dead and DoesEntityExist(r.ped) then
                    if IsEntityDead(r.ped) then r.dead = GetGameTimer()
                    else
                        local d = #(GetEntityCoords(r.ped) - me)
                        if (hitting and d < 1.3) or (d < 0.55 and speed > 1.2) then killRat(r) end
                    end
                end
            end
            Wait(0)
        end
    end
end)

-- vida dos ratos: nascer, pensar, sumir
CreateThread(function()
    local was, lastSpawn, lastSweep = false, 0, 0
    while true do
        local ped = PlayerPedId()
        local now = inside()
        if now ~= was then
            was = now
            if now then wantN = math.random(cfgN('Min', 3), cfgN('Max', 6)) else clearAll() end
        end
        if now then
            local me = GetEntityCoords(ped)
            local t = GetGameTimer()
            for i = #Rats, 1, -1 do
                local r = Rats[i]
                local gone = not DoesEntityExist(r.ped)
                if not gone then
                    local d = #(GetEntityCoords(r.ped) - me)
                    if r.dead then
                        gone = (t - r.dead > cfgN('Corpse', 30) * 1000) or d > 25.0
                    elseif d > cfgN('Despawn', 55.0) then
                        gone = true
                    elseif t - r.born > r.life then
                        -- acabou o tempo: corre para longe e some (fora da tela, longe, ou no máximo 6 s depois)
                        if not r.leaving then
                            r.leaving = t
                            local rc = GetEntityCoords(r.ped)
                            local p = floorFrom(rc, 4.0, 14.0, r.ped)
                            if p then goTo(r, p, 3.0) end
                        end
                        gone = (t - r.leaving > 6000) or not IsEntityOnScreen(r.ped) or d > 20.0
                    else
                        think(r, me, t)
                    end
                end
                if gone then
                    if DoesEntityExist(r.ped) then DeletePed(r.ped) end
                    table.remove(Rats, i)
                end
            end
            if math.random() < 0.01 then wantN = math.random(cfgN('Min', 3), cfgN('Max', 6)) end
            -- teto firme: conta todos (vivos, saindo e mortos) e quantos estão perto de você
            local alive, near = 0, 0
            for _, r in ipairs(Rats) do
                if not r.dead and not r.leaving then alive = alive + 1 end
                if DoesEntityExist(r.ped) and #(GetEntityCoords(r.ped) - me) < 15.0 then near = near + 1 end
            end
            if alive < wantN and #Rats < cfgN('Max', 6) + 2 and near < cfgN('NearMax', 3)
                and t - lastSpawn > cfgN('Every', 5000) then lastSpawn = t spawnRat(ped) end
            -- faxina: rato que não é da lista (sobrou de antes) some
            if t - lastSweep > 5000 then
                lastSweep = t
                local mine = {}
                for _, r in ipairs(Rats) do mine[r.ped] = true end
                for _, e in ipairs(GetGamePool('CPed')) do
                    if not mine[e] and modelHash and GetEntityModel(e) == modelHash and not NetworkGetEntityIsNetworked(e) then
                        SetEntityAsMissionEntity(e, true, true) DeletePed(e)
                    end
                end
            end
            Wait(250)
        else
            Wait(2000)
        end
    end
end)
AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then clearAll() end end)
