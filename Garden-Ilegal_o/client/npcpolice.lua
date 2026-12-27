-- ============================================================================
--  Garden-Ilegal · polícia NPC (28/11) · cliente de quem está sendo caçado
--  Quem cometeu o crime cria a patrulha (de rede: todo mundo vê) e cuida do que ela faz.
--  Ela só vai atrás de quem é procurado (não ataca outros jogadores).
--   • 2 policiais saem da delegacia, 1 nasce num telhado perto (vigia de cima) e 2 cães farejam.
--   • Os cães seguem o RASTRO da pessoa (por onde ela passou), não atacam; os policiais vão atrás dos cães.
--   • Derrubou todos os policiais: chega reforço e o tempo recomeça maior. A ideia é fugir, não brigar.
--   • As bolinhas ficam no mapa o tempo todo, até a patrulha sumir.
--   • Enquanto é procurada, a pessoa não entra em porta de teleporte (state gardenProcurado).
-- ============================================================================
local NP = Config.NpcPolice or {}
local chase = nil
local joined = nil            -- entrou na patrulha de outra pessoa (cometeu crime perto de quem já era caçado)
local function en() return GIL.lang() == 'en' end

local function setWanted(on)
    pcall(function() LocalPlayer.state:set('gardenProcurado', on and true or false, false) end)
end
exports('isWanted', function() return chase ~= nil end)

local function loadModel(name)
    local h = joaat(name)
    if not IsModelValid(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 6000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(30) end
    return HasModelLoaded(h) and h or nil
end

-- chão visto de cima (para pôr um NPC longe, em terreno que pode ser mais alto)
local function groundTop(x, y, z)
    local ok, gz = GetGroundZFor_3dCoord(x, y, z + 60.0, false)
    return (ok and gz and gz ~= 0.0) and gz or z
end

local function ground(x, y, z)
    local ok, gz = GetGroundZFor_3dCoord(x, y, z + 3.0, false)
    if ok and gz and gz ~= 0.0 then return gz end
    return groundTop(x, y, z)                       -- terreno mais alto que a pessoa (morro): procura de cima
end

local function hud(left)
    if GetResourceState('Garden-UI') ~= 'started' then return end
    local d = left and { kicker = en() and 'Wanted' or 'Procurado', title = en() and 'Run and hide' or 'Fuja e se esconda', icon = 'person-running',
        text = en() and 'The patrol and its dogs are after you.' or 'A patrulha e os cães estão atrás de você.',
        hint = (en() and 'Time left: ' or 'Tempo restante: ') .. ('%d:%02d'):format(left // 60, left % 60) } or nil
    pcall(function() exports['Garden-UI']:jobHud('procurado', d) end)
end

-- Bolinha por COORDENADA (atualizada a cada volta): fica no mapa mesmo sem a pessoa estar vendo o NPC.
local function mkBlip(ped, label)
    local B = NP.Blip or {}
    local p = GetEntityCoords(ped)
    local blip = Citizen.InvokeNative(0x554D9D53F696D002, joaat(B.Style or 'BLIP_STYLE_ENEMY'), p.x, p.y, p.z)
    if not blip or blip == 0 then return nil end
    if B.Sprite and B.Sprite ~= '' then pcall(SetBlipSprite, blip, joaat(B.Sprite), true) end
    if B.Color and B.Color ~= '' then pcall(function() Citizen.InvokeNative(0x662D364ABF16DE2F, blip, joaat(B.Color)) end) end
    pcall(function() Citizen.InvokeNative(0x9CB1A1623062F402, blip, label) end)
    return blip
end

local function dropUnit(u, keepBody)
    if u.blip and DoesBlipExist(u.blip) then RemoveBlip(u.blip) end
    u.blip = nil
    if DoesEntityExist(u.ped) then
        if keepBody then
            pcall(SetEntityAsNoLongerNeeded, u.ped)          -- corpo fica um pouco e o jogo limpa
        else
            SetEntityAsMissionEntity(u.ped, true, true)
            DeletePed(u.ped)
            if DoesEntityExist(u.ped) then DeleteEntity(u.ped) end
        end
    end
end

local function stop(msgKey)
    local c = chase
    if not c then return end
    chase = nil
    for _, u in ipairs(c.cops) do dropUnit(u, false) end
    hud(nil)
    setWanted(false)
    TriggerServerEvent('gil:npcPoliceEnd')
    if msgKey == 'time' then GIL.notify(en() and 'You lost the law. The patrol gave up.' or 'Você despistou a lei. A patrulha desistiu.', 'success') end
end

local function spawnCop(model, x, y, z, h)
    local ped = CreatePed(model, x, y, z, h or 0.0, true, true, false, false)
    if not ped or ped == 0 then return nil end
    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)                 -- roupa aleatória (sem isso nasce invisível)
    SetEntityAsMissionEntity(ped, true, true)
    pcall(function() SetNetworkIdCanMigrate(NetworkGetNetworkIdFromEntity(ped), false) end)   -- fica com quem criou (só ele manda no NPC)
    SetBlockingOfNonTemporaryEvents(ped, true)                          -- só faz o que mandamos: não ataca outros jogadores
    SetPedFleeAttributes(ped, 0, false)
    SetPedCombatAttributes(ped, 46, true)                               -- luta sempre
    SetPedCombatAttributes(ped, 5, true)
    pcall(SetPedAccuracy, ped, NP.Accuracy or 22)
    pcall(SetPedKeepTask, ped, true)
    pcall(function()                                                    -- revólver na mão (os modelos da lei já vêm armados; isto garante)
        Citizen.InvokeNative(0x5E3BDDBCB83F3D84, ped, joaat(NP.Weapon or 'WEAPON_REVOLVER_CATTLEMAN'), 60, true, false, 0, false, 0.5, 1.0, 752097756, false, 0, false)
    end)
    return { ped = ped, blip = mkBlip(ped, en() and 'Police' or 'Polícia'), state = '', nextTask = 0 }
end

-- Cão farejador: não ataca ninguém.
local function spawnDog(model, x, y, z, h)
    local ped = CreatePed(model, x, y, z, h or 0.0, true, true, false, false)
    if not ped or ped == 0 then return nil end
    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
    SetEntityAsMissionEntity(ped, true, true)
    pcall(function() SetNetworkIdCanMigrate(NetworkGetNetworkIdFromEntity(ped), false) end)   -- fica com quem criou (só ele manda no NPC)
    SetBlockingOfNonTemporaryEvents(ped, true)                          -- não morde, não foge de tiro
    SetPedFleeAttributes(ped, 0, false)
    pcall(SetPedKeepTask, ped, true)
    return { ped = ped, blip = mkBlip(ped, en() and 'Tracking dog' or 'Cão farejador'), state = '', nextTask = 0, dog = true, nextSniff = GetGameTimer() + 8000, pauseUntil = 0 }
end

local function go(u, x, y, z, speed)
    TaskGoToCoordAnyMeans(u.ped, x + 0.0, y + 0.0, z + 0.0, speed or 3.0, 0, false, 786603, 0xbf800000)
end

-- Acha um telhado perto da pessoa: um ponto em que existe piso alto ACIMA do piso da rua.
local function findRoof(p)
    local R = NP.Roof or {}
    local dmin, dmax, hmin = R.MinDist or 22.0, R.MaxDist or 45.0, R.MinHeight or 3.5
    for _ = 1, 48 do
        local a = math.random() * 6.2832
        local d = dmin + math.random() * (dmax - dmin)
        local x, y = p.x + math.cos(a) * d, p.y + math.sin(a) * d
        local okT, top = GetGroundZFor_3dCoord(x, y, p.z + 35.0, false)
        local okS, street = GetGroundZFor_3dCoord(x, y, p.z + 2.0, false)
        if okT and okS and top and street and top - street >= hmin and top - p.z >= hmin and top - p.z <= 28.0 then
            return vector3(x, y, top)
        end
    end
    return nil
end

-- Ponto de onde a patrulha (ou o reforço) sai: a delegacia; se o crime for longe, já chega por perto vindo do lado dela.
local function spawnPoint(d, pc)
    local st = d.station or NP.Station or { x = pc.x, y = pc.y, z = pc.z, h = 0.0 }
    local sp = vector3(st.x, st.y, st.z)
    if #(pc - sp) > (NP.MaxTravel or 450.0) then
        local dir = sp - pc
        dir = dir / math.max(1.0, #dir)
        local dist = NP.FarSpawn or 110.0
        local x, y = pc.x + dir.x * dist, pc.y + dir.y * dist
        sp = vector3(x, y, ground(x, y, pc.z))
    end
    return sp, st.h or 0.0
end

local function spawnWave(c, d, count)
    local pc = GetEntityCoords(PlayerPedId())
    local sp, heading = spawnPoint(d, pc)
    local models = {}
    for _, m in ipairs(NP.Models or { 'S_M_M_AmbientSDPolice_01', 'S_M_M_DispatchPolice_01' }) do
        local h = loadModel(m)
        if h then models[#models + 1] = h end
    end
    if #models == 0 then return 0 end
    local rad = math.rad(heading + 90.0)
    local made = 0
    local R = NP.Roof or {}
    for i = 1, math.max(1, math.min(8, count)) do
        local model = models[(i - 1) % #models + 1]
        local cop
        if i == 1 and R.Enabled ~= false then                            -- um deles vigia de cima de um telhado
            local rp = findRoof(pc)
            if rp then
                cop = spawnCop(model, rp.x, rp.y, rp.z, 0.0)
                if cop then
                    cop.roof, cop.nextMove = true, GetGameTimer() + (R.MoveSecs or 40) * 1000
                    pcall(function() Citizen.InvokeNative(0x4D9CA1009AFBD057, cop.ped, 0) end)   -- fica parado no lugar ao atirar
                end
            end
        end
        if not cop then
            local off = (i - count / 2 - 0.5) * 1.6
            cop = spawnCop(model, sp.x + math.cos(rad) * off, sp.y + math.sin(rad) * off, sp.z, heading)
        end
        if cop then cop.i = i c.cops[#c.cops + 1] = cop made = made + 1 end
        Wait(120)
    end
    for _, h in ipairs(models) do SetModelAsNoLongerNeeded(h) end

    local D = NP.Dogs or {}
    if D.Enabled ~= false then
        local have = 0
        for _, u in ipairs(c.cops) do if u.dog then have = have + 1 end end
        local need = math.min(4, d.dogs or D.Count or 2) - have
        if need > 0 then
            local dm
            for _, m in ipairs(D.Models or { 'A_C_DogBloodhound_01', 'A_C_DogHound_01', 'A_C_DogAmericanFoxhound_01' }) do
                dm = loadModel(m)
                if dm then break end
            end
            if dm then
                local fr = math.rad(heading)
                for i = 1, need do
                    local off = (i - need / 2 - 0.5) * 1.4
                    local dog = spawnDog(dm, sp.x + math.cos(rad) * off - math.sin(fr) * 2.0, sp.y + math.sin(rad) * off + math.cos(fr) * 2.0, sp.z, heading)
                    if dog then c.cops[#c.cops + 1] = dog end
                    Wait(120)
                end
                SetModelAsNoLongerNeeded(dm)
            end
        end
    end
    -- avisa o servidor quais NPCs são desta caçada (se a pessoa cair do servidor, ele apaga)
    local ids = {}
    for _, u in ipairs(c.cops) do
        if DoesEntityExist(u.ped) and NetworkGetEntityIsNetworked(u.ped) then ids[#ids + 1] = NetworkGetNetworkIdFromEntity(u.ped) end
    end
    TriggerServerEvent('gil:npcPoliceUnits', ids)
    return made
end

-- ---------------------------------------------------------------- rastro (por onde a pessoa passou)
local function trailTick(c, p, now)
    local D = NP.Dogs or {}
    local n = #c.trail
    if n == 0 or #(p - c.trail[n].p) > 5.0 then c.trail[n + 1] = { p = p, t = now } end
    local life = (D.ScentSecs or 75) * 1000
    while #c.trail > 1 and (now - c.trail[1].t > life or #c.trail > 220) do
        table.remove(c.trail, 1)
        c.base = c.base + 1
    end
end

local function searchAround(c, u, cc, now, speed)
    -- procura de verdade: cada um vai para um ponto diferente em volta do último lugar, e troca de ponto
    if not u.sp or now > (u.spUntil or 0) or #(cc - u.sp) < 3.0 then
        local a = math.random() * 6.2832
        local r = 5.0 + math.random() * ((NP.WanderRadius or 22.0) - 5.0)
        local x, y = c.last.x + math.cos(a) * r, c.last.y + math.sin(a) * r
        u.sp, u.spUntil = vector3(x, y, ground(x, y, c.last.z)), now + 9000
        u.state = 'search'
        go(u, u.sp.x, u.sp.y, u.sp.z, speed or 1.6)
    end
end

local function dogTick(c, u, cc, dist, p, now)
    local D = NP.Dogs or {}
    local SNIFF = D.SniffDist or 150.0
    if dist <= (D.PointDist or 10.0) then c.last, c.dogUntil = p, now + 4000 end      -- achou: mostra para a patrulha
    if dist <= (D.KeepDist or 4.0) then
        if u.state ~= 'bark' then
            u.state = 'bark'
            ClearPedTasks(u.ped)
            pcall(function() TaskStartScenarioInPlace(u.ped, joaat(D.BarkScenario or 'WORLD_ANIMAL_DOG_BARKING_UP'), -1, true, false, false, false) end)
        end
        return
    end
    if dist <= (D.PointDist or 10.0) then
        if u.state ~= 'close' or now > u.nextTask then u.state, u.nextTask = 'close', now + 1500 go(u, p.x, p.y, p.z, 3.0) end
        return
    end
    -- pega o rastro no ponto mais perto dele (se estiver ao alcance do faro)
    if not u.crumb or u.crumb <= c.base then
        local best, bd
        for i = 1, #c.trail do
            local dd = #(cc - c.trail[i].p)
            if not bd or dd <= bd then best, bd = i, dd end              -- <= : entre empates, o mais novo
        end
        if best and bd <= SNIFF then u.crumb = c.base + best else u.crumb = nil end
    end
    if not u.crumb then
        u.onTrail = false
        searchAround(c, u, cc, now, 2.0)                                 -- perdeu o cheiro: roda farejando no último lugar
        return
    end
    u.onTrail = true
    local idx = u.crumb - c.base
    while idx < #c.trail and #(cc - c.trail[idx].p) < 6.0 do idx = idx + 1 end
    u.crumb = c.base + idx
    if now >= u.nextSniff then                                           -- para e cheira o chão de vez em quando
        u.nextSniff = now + math.random(9000, 15000)
        u.pauseUntil = now + (D.SniffMs or 2500)
        u.state = 'pause'
        ClearPedTasks(u.ped)
        pcall(function() TaskStartScenarioInPlace(u.ped, joaat(D.SniffScenario or 'WORLD_ANIMAL_DOG_SNIFFING_GROUND'), D.SniffMs or 2500, true, false, false, false) end)
        return
    end
    if now < u.pauseUntil then return end
    local tgt = c.trail[math.min(#c.trail, idx + 1)].p
    if u.state ~= 'trail' or u.tgt ~= tgt or now > u.nextTask then
        u.state, u.tgt, u.nextTask = 'trail', tgt, now + 2500
        go(u, tgt.x, tgt.y, tgt.z, D.Speed or 2.4)
    end
end

local function start(d)
    if chase then chase.last, chase.lastAt = vector3(d.crime.x, d.crime.y, d.crime.z), GetGameTimer() return end
    local now0 = GetGameTimer()
    local crime = vector3(d.crime.x, d.crime.y, d.crime.z)
    chase = { cops = {}, ends = now0 + (d.secs or 300) * 1000, last = crime, lastAt = 0, wave = 1, dogUntil = 0,
        targets = {}, killed = 0, trail = { { p = crime, t = now0 } }, base = 0, nextLook = now0 + (NP.ResearchSecs or 25) * 1000 }
    local c = chase
    setWanted(true)
    if spawnWave(c, d, d.count or 3) == 0 then stop() return end
    if chase ~= c then return end
    GIL.notify(en() and 'Someone called the law! A patrol with dogs is after you. Run and hide.' or 'Chamaram a lei! Uma patrulha com cães está atrás de você. Fuja e se esconda.', 'error')

    CreateThread(function()
        local SEE, MEM, TRACK = NP.SeeDist or 45.0, (NP.MemorySecs or 12) * 1000, NP.TrackDist or 260.0
        local R, RF = NP.Roof or {}, NP.Reinforce or {}
        while chase == c do
            local now = GetGameTimer()
            local me = PlayerPedId()
            local p = GetEntityCoords(me)
            if now >= c.ends then stop('time') break end
            if IsEntityDead(me) then Wait(6000) stop() break end
            trailTick(c, p, now)

            -- quem morreu sai da lista (a bolinha some junto)
            for i = #c.cops, 1, -1 do
                local u = c.cops[i]
                local gone = not DoesEntityExist(u.ped)
                if gone or IsEntityDead(u.ped) then
                    if not gone and not u.dog then c.killed = c.killed + 1 end   -- só conta como "derrubou" quem foi morto de verdade
                    dropUnit(u, true) table.remove(c.cops, i)
                end
            end

            -- alvos: quem é o dono da patrulha e quem entrou nela (crime junto)
            local T = { { ped = me, p = p } }
            for _, sid in ipairs(c.targets) do
                local pl = GetPlayerFromServerId(sid)
                local tp = (pl and pl ~= -1) and GetPlayerPed(pl) or 0
                if tp ~= 0 and tp ~= me and DoesEntityExist(tp) and not IsEntityDead(tp) then T[#T + 1] = { ped = tp, p = GetEntityCoords(tp) } end
            end
            local alive, sawNow, lead, leadD, seenP = 0, false, nil, nil, nil
            for _, u in ipairs(c.cops) do
                if u.dog and u.onTrail then                               -- cão que está no rastro: os policiais vão atrás dele
                    local dd = #(GetEntityCoords(u.ped) - p)
                    if not leadD or dd < leadD then lead, leadD = u, dd end
                end
            end
            for _, u in ipairs(c.cops) do
                if not NetworkHasControlOfEntity(u.ped) then NetworkRequestControlOfEntity(u.ped) end
                local cc = GetEntityCoords(u.ped)
                local dOwn = #(cc - p)
                local tg, dist = T[1], dOwn
                for k = 2, #T do
                    local dd = #(cc - T[k].p)
                    if dd < dist then tg, dist = T[k], dd end
                end
                -- ficou longe demais do dono: volta para perto (fora da vista). NPC longe de quem manda nele para de obedecer.
                if not u.roof and dOwn > (NP.Leash or 200.0) and now > (u.nextLeash or 0) then
                    u.nextLeash = now + 8000
                    local dir = cc - p
                    dir = dir / math.max(1.0, #dir)
                    local far = NP.FarSpawn or 110.0
                    local x, y = p.x + dir.x * far, p.y + dir.y * far
                    SetEntityCoordsNoOffset(u.ped, x, y, ground(x, y, p.z) + 1.0, false, false, false)
                    u.state, u.crumb, u.sp = '', nil, nil
                    cc = GetEntityCoords(u.ped)
                end
                if u.blip then SetBlipCoords(u.blip, cc.x, cc.y, cc.z) end
                if u.dog then
                    dogTick(c, u, cc, dist, tg.p, now)
                else
                    alive = alive + 1
                    local see = u.roof and (R.See or 70.0) or SEE
                    local sees = dist <= see and (dist <= 12.0 or HasEntityClearLosToEntity(u.ped, tg.ped, 17))
                    if sees then
                        sawNow, seenP = true, tg.p
                        if u.state ~= 'combat' or u.tgt ~= tg.ped then u.state, u.tgt = 'combat', tg.ped TaskCombatPed(u.ped, tg.ped, 0, 16) end
                    elseif u.roof then
                        -- vigia do telhado: fica lá em cima olhando; se a pessoa foi para longe, troca de telhado
                        if u.state ~= 'watch' or now > u.nextTask then
                            u.state, u.nextTask = 'watch', now + 5000
                            ClearPedTasks(u.ped)
                            pcall(TaskTurnPedToFaceCoord, u.ped, c.last.x, c.last.y, c.last.z, 2000)
                        end
                        if now >= (u.nextMove or 0) then
                            u.nextMove = now + (R.MoveSecs or 40) * 1000
                            if dist > (R.MaxDist or 45.0) + 25.0 then
                                local rp = findRoof(p)
                                if rp then SetEntityCoordsNoOffset(u.ped, rp.x, rp.y, rp.z + 1.0, false, false, false) u.state = '' end
                            end
                        end
                    elseif (now - c.lastAt < MEM and c.lastAt > 0) or now < c.dogUntil then
                        -- acabou de perder de vista, ou o cão está apontando: corre até o último lugar em que a pessoa foi vista
                        if u.state ~= 'chase' or now > u.nextTask then u.state, u.nextTask = 'chase', now + 2500 go(u, c.last.x, c.last.y, c.last.z, 3.0) end
                    elseif lead then
                        -- segue o cão que está no rastro
                        if u.state ~= 'follow' or now > u.nextTask then
                            u.state, u.nextTask = 'follow', now + 2500
                            local lc = GetEntityCoords(lead.ped)
                            go(u, lc.x, lc.y, lc.z, #(cc - lc) > 14.0 and 3.0 or 1.8)
                        end
                    elseif #(cc - c.last) > (NP.WanderRadius or 22.0) + 6.0 then
                        if u.state ~= 'goto' or now > u.nextTask then u.state, u.nextTask, u.sp = 'goto', now + 6000, nil go(u, c.last.x, c.last.y, c.last.z, 3.0) end
                    else
                        searchAround(c, u, cc, now, 1.6)
                    end
                end
            end

            if alive == 0 then
                -- derrubou a patrulha: chega reforço e o tempo recomeça (maior). Brigar não compensa.
                if c.killed == 0 then
                    -- ninguém foi morto (os NPCs sumiram por conta do jogo): volta a patrulha sem mexer no tempo
                    if spawnWave(c, d, d.count or 3) == 0 then stop() break end
                else
                    if RF.Enabled == false or (RF.MaxWaves and RF.MaxWaves > 0 and c.wave > RF.MaxWaves) then stop() break end
                    c.wave, c.killed = c.wave + 1, 0
                    local secs = RF.Seconds or 360
                    c.ends = GetGameTimer() + secs * 1000
                    TriggerServerEvent('gil:npcPoliceMore', secs)
                    GIL.notify(en() and ('You took the patrol down. Backup is coming and the clock restarted: %d minutes.'):format(secs // 60)
                        or ('Você derrubou a patrulha. O reforço já saiu e o tempo recomeçou: %d minutos.'):format(secs // 60), 'error')
                    if spawnWave(c, d, d.scaled and (d.count or 2) or (RF.Count or d.count or 3)) == 0 then stop() break end
                end
                if chase ~= c then break end
            else
                if sawNow then c.last, c.lastAt = seenP or p, now end
                -- sem nenhum cão vivo: de tempos em tempos alguém "aponta" para onde a pessoa foi (se ela ainda estiver na região)
                if now >= c.nextLook then
                    c.nextLook = now + (NP.ResearchSecs or 25) * 1000
                    local dogs = 0
                    for _, u in ipairs(c.cops) do if u.dog then dogs = dogs + 1 end end
                    if dogs == 0 and not sawNow and #(p - c.last) <= TRACK then
                        c.last = p
                        for _, u in ipairs(c.cops) do u.sp = nil end
                    end
                end
                hud(math.max(0, (c.ends - now) // 1000))
            end
            Wait(500)
        end
    end)
end

RegisterNetEvent('gil:npcPolice', function(d) CreateThread(function() start(d) end) end)
RegisterNetEvent('gil:npcPoliceTip', function(c)
    if chase and c then chase.last = vector3(c.x, c.y, c.z) for _, u in ipairs(chase.cops) do u.sp = nil end end
end)
RegisterNetEvent('gil:npcPoliceTargets', function(list)
    if chase then chase.targets = type(list) == 'table' and list or {} end
end)

-- Entrou na patrulha de outra pessoa: não cria NPC nenhum, só fica procurado pelo mesmo tempo.
local function joinStop(msg)
    if not joined then return end
    joined = nil
    if not chase then hud(nil) setWanted(false) end
    if msg == 'time' then GIL.notify(en() and 'The patrol gave up.' or 'A patrulha desistiu.', 'success') end
end
RegisterNetEvent('gil:npcPoliceJoin', function(d)
    if chase then return end
    local left = math.max(5, tonumber(d and d.left) or 300)
    local j = { ends = GetGameTimer() + left * 1000 }
    joined = j
    setWanted(true)
    if d and d.again then GIL.notify(en() and ('Backup is coming and the clock restarted: %d minutes.'):format(left // 60) or ('O reforço já saiu e o tempo recomeçou: %d minutos.'):format(left // 60), 'error')
    else GIL.notify(en() and 'Someone called the law! The patrol is after you too. Run and hide.' or 'Chamaram a lei! A patrulha está atrás de você também. Fuja e se esconda.', 'error') end
    CreateThread(function()
        while joined == j do
            local l = (j.ends - GetGameTimer()) // 1000
            if l <= 0 then joinStop('time') break end
            hud(l)
            Wait(1000)
        end
    end)
end)
RegisterNetEvent('gil:npcPoliceStop', function(msg) stop() joinStop(msg) end)
AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then stop() joinStop() end end)
