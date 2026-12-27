-- ============================================================================
--  Garden-Narrador · cliente: ECOS, RASTROS, PISTAS e PRETO E BRANCO
-- ============================================================================
local L = {
    pt = { autoFeel = 'Algo aconteceu por aqui... segure ALT para sentir o eco.', feel = 'Sentir o eco', echoTitle = 'Algo aconteceu aqui...', needItem = 'Falta algo para sentir isto.', cooldown = 'O eco ainda está fraco. Volte mais tarde.',
        examine = 'Examinar', clueTitle = 'Uma pista', got = 'Você pegou: %s',
        rec = 'GRAVANDO', recHint = 'Backspace para parar', recIn = 'Gravando em %d...', recShort = 'Gravação curta demais.', recSend = 'Enviando a gravação...',
        trTitle = 'Rastro · %d pontos', trAdd = 'colocar ponto', trUndo = 'desfazer', trGrab = 'pegar / soltar ponto', trDel = 'apagar ponto',
        trHeight = 'altura', trSave = 'salvar', trCancel = 'cancelar', trFly = 'voar', trUpDown = 'subir / descer', trSpeed = 'rápido / devagar',
        trNeed2 = 'Coloque pelo menos 2 pontos.', clueWhere = 'Onde fica a pista', busy = 'Termine o que está fazendo primeiro.' },
    en = { autoFeel = 'Something happened around here... hold ALT to feel the echo.', feel = 'Feel the echo', echoTitle = 'Something happened here...', needItem = 'Something is missing to feel this.', cooldown = 'The echo is still weak. Come back later.',
        examine = 'Examine', clueTitle = 'A clue', got = 'You took: %s',
        rec = 'RECORDING', recHint = 'Backspace to stop', recIn = 'Recording in %d...', recShort = 'Recording too short.', recSend = 'Sending the recording...',
        trTitle = 'Trail · %d points', trAdd = 'add point', trUndo = 'undo', trGrab = 'grab / drop point', trDel = 'delete point',
        trHeight = 'height', trSave = 'save', trCancel = 'cancel', trFly = 'fly', trUpDown = 'up / down', trSpeed = 'fast / slow',
        trNeed2 = 'Place at least 2 points.', clueWhere = 'Where the clue goes', busy = 'Finish what you are doing first.' },
}
local function t(k, ...) local s = (L[NarrLang or 'pt'] or L.pt)[k] or k return select('#', ...) > 0 and s:format(...) or s end
local function notify(msg, kind) lib.notify({ description = msg, type = kind or 'inform', duration = 6000 }) end
local PID = 'gardennarrx'

local function eagleActive()
    local ok, r = pcall(function() return Citizen.InvokeNative(0x45AB66D02B601FA7, PlayerId()) end) -- IS_SECONDARY_SPECIAL_ABILITY_ACTIVE (Olhos de Águia)
    return ok and (r == true or r == 1)
end
local RSG
local function hasItem(item)
    if not item or item == '' then return true end
    RSG = RSG or GardenCore
    local ok, r = pcall(function() return RSG.Functions.HasItem(item) end)
    return ok and r and true or false
end
local function loadModel(m)
    local h = type(m) == 'number' and m or joaat(tostring(m or ''))
    if not IsModelValid(h) then return nil end
    RequestModel(h, false)
    local lim = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < lim do Wait(10) end
    return HasModelLoaded(h) and h or nil
end
local function loadDict(d)
    if not d or d == '' then return false end
    RequestAnimDict(d)
    local lim = GetGameTimer() + 3000
    while not HasAnimDictLoaded(d) and GetGameTimer() < lim do Wait(10) end
    return HasAnimDictLoaded(d)
end
local function del(e) if e and DoesEntityExist(e) then SetEntityAsMissionEntity(e, true, true) DeleteEntity(e) end end
local function marker(x, y, z, s, r, g, b, a)
    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, x, y, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, s, s, s * 0.6, r, g, b, a, false, false, 2, false, nil, nil, false)
end

local Echoes, Trails, Clues = {}, {}, {}
local playing, rec, editing, showMine = false, nil, false, false
-- rastros guardados no jogo (KVP): ao entrar só baixa de novo se mudaram / trails cached locally
local TrailVer = tonumber(GetResourceKvpString('narr_trails_v') or '') or 0
local applyTrails
CreateThread(function()
    Wait(3500)
    local raw = GetResourceKvpString('narr_trails')
    if raw and raw ~= '' and applyTrails then
        local ok, list = pcall(json.decode, raw)
        if ok and type(list) == 'table' then applyTrails(list) else TrailVer = 0 end
    else TrailVer = 0 end
    TriggerServerEvent('narr:x:hello', TrailVer)
end)
RegisterNetEvent('narr:x:trailVer', function(v)
    if tonumber(v) == TrailVer then return end
    Wait(math.random(2000, 15000))   -- espalha os pedidos para não chegar tudo de uma vez
    TriggerServerEvent('narr:x:trailsReq', TrailVer)
end)
RegisterNetEvent('narr:x:echoes', function(list) Echoes = list or {} end)

-- ============================================================================ ECOS: tocar
-- Cada ator grava 6 números por amostra: x, y, z, direção, estado, alvo.
-- estado (bits): 1 briga corpo a corpo · 2 caído/ragdoll · 4 morto/amarrado · 8 mirando · 16 atirando · 32 agachado
-- alvo: número do ator com quem está brigando (0 = ninguém). Ecos antigos têm só 4 números (st = 4).
local WEAPON_UNARMED = joaat('WEAPON_UNARMED')
local function giveWeapon(g, w)
    if not w or w == 0 or w == WEAPON_UNARMED then
        pcall(SetCurrentPedWeapon, g, WEAPON_UNARMED, true, 0, false, false)
        return
    end
    pcall(function()
        Citizen.InvokeNative(0x5E3BDDBCB83F3D84, g, w, 0, true, true, 0, false, 0.5, 1.0, 752097756, false, 0.0, false) -- GIVE_WEAPON_TO_PED
        SetCurrentPedWeapon(g, w, true, 0, false, false)
    end)
end
local function bit(s, b) return (math.floor(s or 0) & b) ~= 0 end
local GhostSet = {}   -- fantasmas tocando agora (a gravação não pega fantasma como NPC)
local function crouchSet(g, on) pcall(Citizen.InvokeNative, 0x7DE9692C6F64CFE8, g, on, 0, false) end -- _SET_PED_CROUCH_MOVEMENT

-- um ator: devolve "step(tempo)" que move o fantasma (false quando acabou) e "kill()"
local function makeGhost(a, hz, quiet, idx, peds)
    hz = tonumber(a.hz) or hz
    local st = math.floor(tonumber(a.st) or 4)
    local fr = a.fr or {}
    local n = math.floor(#fr / st)
    if n < 2 then return nil end
    local h = loadModel(a.model) or loadModel('a_m_m_valtownfolk_01')
    if not h then return nil end
    local g = CreatePed(h, fr[1], fr[2], fr[3] - 1.0, fr[4] + 0.0, false, false, false, false)
    Citizen.InvokeNative(0x283978A15512B2FE, g, true)   -- _SET_RANDOM_OUTFIT_VARIATION (sem isso fica invisível)
    if (a.outfit or 0) > 0 then pcall(Citizen.InvokeNative, 0x77FF8D35EEC6BBC4, g, a.outfit, false) end -- _EQUIP_META_PED_OUTFIT_PRESET
    SetModelAsNoLongerNeeded(h)
    SetEntityAsMissionEntity(g, true, true)
    SetBlockingOfNonTemporaryEvents(g, true)
    SetEntityInvincible(g, true)
    SetEntityCanBeDamaged(g, false)
    SetPedCanRagdoll(g, false)                       -- só cai quando a gravação manda (esbarrão não derruba)
    SetEntityNoCollisionEntity(g, PlayerPedId(), false)
    SetEntityNoCollisionEntity(PlayerPedId(), g, false)
    pcall(Citizen.InvokeNative, 0x63F58F7C80513AAD, g, false)   -- SET_PED_CAN_BE_TARGETTED: não dá para mirar/travar no fantasma
    SetEntityCoordsNoOffset(g, fr[1], fr[2], fr[3], false, false, false)
    SetEntityHeading(g, fr[4] + 0.0)
    SetEntityVisible(g, false)                       -- aparece só na hora dele (t0)
    SetEntityAlpha(g, 0, false)
    peds[idx] = g
    GhostSet[g] = true
    local alphaBase = quiet and 120 or (Config.Echo.Alpha or 150)
    local flicker = Config.Echo.Flicker == true and not quiet
    local ev, ei = a.ev or {}, 1
    local mode, lastGo, nextFlick, moving, shown = 'walk', 0, 0, false, false
    local fight, prevS, ragAt, crouch, lastAim = nil, 0, 0, false, 0
    local carriedBy, carryAt, attachedFb, killed = nil, 0, false, false
    local hitUntil, hitTg, goSp, curW = 0, nil, 0, nil
    local goX, goY = 0.0, 0.0
    local dur = (n - 1) / hz
    local function frame(i)
        i = math.max(1, math.min(n, i))
        local k = (i - 1) * st
        return fr[k + 1], fr[k + 2], fr[k + 3], fr[k + 4], st >= 6 and fr[k + 5] or 0, st >= 6 and fr[k + 6] or 0
    end
    local function place(x, y, z, hd) SetEntityCoordsNoOffset(g, x, y, z, false, false, false) if hd then SetEntityHeading(g, hd) end end
    local function carrying() return peds.carry and peds.carry[g] end
    local function stopMove() if moving then moving = false if not carrying() then ClearPedTasks(g) end end end
    local function die() if not killed then killed = true SetEntityInvincible(g, false) SetEntityCanBeDamaged(g, true) SetEntityHealth(g, 0, 0) end end
    local function step(tm)
        if tm > dur + 0.8 then return false end
        -- quem assiste atravessa o fantasma: não esbarra, não bate, não atrapalha a cena
        local me = PlayerPedId()
        SetEntityNoCollisionEntity(g, me, false)
        SetEntityNoCollisionEntity(me, g, false)
        if not shown then shown = true SetEntityVisible(g, true) end
        local ft = math.min(0.1, GetFrameTime())
        -- eventos (animações, cenários, arma)
        while ev[ei] and ev[ei].t <= tm do
            local e = ev[ei]
            if e.a == 'anim' and loadDict(e.dict) then
                local fl = math.floor(e.flag or 1)
                moving = false
                TaskPlayAnim(g, e.dict, e.anim, 8.0, -8.0, -1, fl, 0.0, false, 0, false, 0, false)
                mode = (fl & 16) ~= 0 and 'walk' or 'anim'
            elseif e.a == 'scen' and e.name then
                moving = false
                ClearPedTasksImmediately(g)
                TaskStartScenarioInPlace(g, joaat(e.name), -1, true, false, false, false)
                mode = 'anim'
            elseif e.a == 'emote' and e.name then
                Citizen.InvokeNative(0xB31A277C1AC7B7FF, g, math.floor(e.cat or 0), math.floor(e.mode or 2), joaat(e.name), 0, 0, 0, 0, 0)
                mode = 'anim'
            elseif e.a == 'stop' then
                ClearPedTasks(g) ClearPedSecondaryTask(g)
                mode, moving = 'walk', false
            elseif e.a == 'weap' then curW = e.w if not fight then giveWeapon(g, e.w) end
            elseif e.a == 'hit' and e.tg then hitTg, hitUntil = math.floor(e.tg), GetGameTimer() + 2200
            end
            ei = ei + 1
        end
        local fi = tm * hz + 1
        local i = math.floor(fi)
        local f = fi - i
        local x1, y1, z1, h1, s, tg = frame(i)
        local x2, y2, z2, h2 = frame(i + 1)
        local x, y, z = x1 + (x2 - x1) * f, y1 + (y2 - y1) * f, z1 + (z2 - z1) * f
        local dh = ((h2 - h1 + 540) % 360) - 180
        local hd = h1 + dh * f
        -- velocidade média (meio segundo para trás e para frente) = sem liga/desliga a cada amostra
        local span = math.max(1, math.floor(hz * 0.5))
        local ax0, ay0 = frame(i - span)
        local ax1, ay1 = frame(i + span)
        local speed = math.sqrt((ax1 - ax0) ^ 2 + (ay1 - ay0) ^ 2) / ((2 * span) / hz)
        local gp = GetEntityCoords(g)
        local off = math.sqrt((gp.x - x) ^ 2 + (gp.y - y) ^ 2)
        local now = GetGameTimer()
        s = math.floor(s or 0)
        -- agachado
        local cr = bit(s, 32)
        if cr ~= crouch then crouch = cr crouchSet(g, cr) end
        -- carregado nas costas de outro ator (corpo, ferido, amarrado)
        if bit(s, 64) and tg and tg > 0 then
            local cp = peds[math.floor(tg)]
            if cp and DoesEntityExist(cp) then
                if carriedBy ~= cp then
                    carriedBy, carryAt, attachedFb = cp, now, false
                    die()                                                   -- corpo mole: dá para carregar
                    peds.carry = peds.carry or {}
                    peds.carry[cp] = true
                    pcall(Citizen.InvokeNative, 0x902BD7A1A39A7A99, cp, g)  -- TASK_PICKUP_CARRIABLE_ENTITY (animação do jogo)
                elseif not attachedFb and now - carryAt > 2500 and GetEntityAttachedTo(g) ~= cp then
                    attachedFb = true                                       -- o jogo não pegou: põe no ombro
                    AttachEntityToEntity(g, cp, GetEntityBoneIndexByName(cp, 'SKEL_R_Clavicle'), 0.12, -0.10, 0.28, 0.0, 85.0, 180.0, false, false, false, true, 2, true, false, false)
                end
            end
            prevS = s
            if now >= nextFlick then nextFlick = now + 50 SetEntityAlpha(g, alphaBase, false) end
            return true
        elseif carriedBy then
            -- soltou no chão
            if peds.carry then peds.carry[carriedBy] = nil end
            if IsEntityAttached(g) then DetachEntity(g, true, true) end
            carriedBy, attachedFb = nil, false
            place(x, y, z)
        end
        local down = bit(s, 2) or bit(s, 4)
        if down then
            -- caiu / apanhou / morreu: derruba UMA vez quando começa (morto: segura no chão)
            fight = nil
            local start = not (bit(prevS, 2) or bit(prevS, 4))
            if bit(s, 4) then
                -- morto/amarrado: corpo de verdade no chão (não fica duro)
                moving = false
                die()
            elseif start then
                moving = false
                ragAt = now
                SetPedCanRagdoll(g, true)
                SetPedToRagdoll(g, 1500, 2000, 0, false, false, false)
            end
            if off > 3.0 then place(x, y, z) end
        else
            if bit(prevS, 2) or bit(prevS, 4) then SetPedCanRagdoll(g, false) end
            -- briga: pelo estado gravado (bit 1) ou por um golpe que acertou alguém (evento 'hit')
            local hitTp = now < hitUntil and hitTg and peds[hitTg] or nil
            local tp = hitTp or (bit(s, 1) and tg and tg > 0 and peds[math.floor(tg)] or nil)
            if tp and DoesEntityExist(tp) then
                -- o fantasma briga de verdade com o fantasma do outro (socos, agarrão, esquiva, reação) — sempre de mão vazia
                moving = false
                if fight ~= tp then
                    fight = tp
                    pcall(SetCurrentPedWeapon, g, WEAPON_UNARMED, true, 0, false, false)
                    ClearPedTasks(g)
                    TaskCombatPed(g, tp, 0, 16)
                end
                if off > 4.0 then place(x, y, z) end
            elseif bit(s, 1) then
                moving = false
                if fight then fight = nil ClearPedTasks(g) end
                if now - lastGo > 500 then
                    lastGo = now
                    TaskTurnPedToFaceCoord(g, x - math.sin(math.rad(hd)) * 2.0, y + math.cos(math.rad(hd)) * 2.0, z, 500)
                end
                if off > 2.5 then place(x, y, z) end
            elseif bit(s, 8) or bit(s, 16) then
                -- mirando / atirando (o fantasma só mira, nunca dispara)
                if fight then fight = nil ClearPedTasks(g) end
                moving = false
                if now - lastAim > 600 then
                    lastAim = now
                    local r = math.rad(hd)
                    TaskAimGunAtCoord(g, x - math.sin(r) * 12.0, y + math.cos(r) * 12.0, z + 0.4, 900, false, false)
                end
                if off > 0.08 then
                    local k = math.min(1.0, ft * 10.0)
                    place(gp.x + (x - gp.x) * k, gp.y + (y - gp.y) * k, z, hd)
                end
            else
                if fight then fight = nil ClearPedTasks(g) if curW then giveWeapon(g, curW) end end
                -- liga a caminhada acima de 0,55 m/s e só desliga abaixo de 0,25 (sem tremedeira)
                local want = mode ~= 'anim' and tm <= dur and (speed > 0.55 or (moving and speed > 0.25))
                if want then
                    -- quem move é a caminhada/corrida do próprio jogo (pernas animadas).
                    -- NÃO mexe na posição a cada quadro (isso deixava o boneco duro, deslizando):
                    -- só acelera se ficou para trás, segura se passou da frente e teleporta se perdeu muito.
                    local lx, ly, lz = frame(math.floor((tm + 0.6) * hz + 1))
                    local mx, my = ax1 - ax0, ay1 - ay0
                    local ml = math.sqrt(mx * mx + my * my)
                    local ahead = ml > 0.001 and ((gp.x - x) * mx + (gp.y - y) * my) / ml or 0.0
                    local catch = ahead < -0.35 and math.min(1.35, 1.0 - ahead * 0.25) or ahead > 0.35 and math.max(0.75, 1.0 - ahead * 0.25) or 1.0
                    local sp = math.max(1.0, math.min(3.0, speed / 1.55 * catch))
                    if not moving or now - lastGo > 300 or math.abs(lx - goX) + math.abs(ly - goY) > 0.6 or math.abs(sp - goSp) > 0.25 then
                        moving, lastGo, goX, goY, goSp = true, now, lx, ly, sp
                        TaskGoStraightToCoord(g, lx, ly, lz, sp, 2500, 40000.0, 0.0, 0)
                    end
                    pcall(SetPedMoveRateOverride, g, catch)
                    if off > 4.0 then place(x, y, z, hd) end
                else
                    -- parado: só corrige se saiu do lugar, e vira devagar
                    if mode ~= 'anim' then stopMove() pcall(SetPedMoveRateOverride, g, 1.0) end
                    if off > 3.0 then place(x, y, z, hd)
                    elseif off > 0.12 or mode ~= 'anim' then
                        local k = math.min(1.0, ft * 6.0)
                        local ch = GetEntityHeading(g)
                        local dd = ((hd - ch + 540) % 360) - 180
                        if off > 0.12 then SetEntityCoordsNoOffset(g, gp.x + (x - gp.x) * k, gp.y + (y - gp.y) * k, z, false, false, false) end
                        if math.abs(dd) > 2.0 then SetEntityHeading(g, ch + dd * k) end
                    end
                end
            end
        end
        prevS = s
        -- transparência: entra e sai devagar; tremido só se Config.Echo.Flicker = true
        if now >= nextFlick then
            nextFlick = now + (flicker and math.random(70, 320) or 50)
            local target = tm < 0.6 and math.floor(alphaBase * tm / 0.6) or tm > dur and math.floor(alphaBase * math.max(0, 1 - (tm - dur) / 0.8))
                or (flicker and (alphaBase + math.random(-60, 25)) or alphaBase)
            SetEntityAlpha(g, math.max(0, math.min(255, target)), false)
        end
        return true
    end
    return step, function() GhostSet[g] = nil if peds.carry then peds.carry[g] = nil end del(g) peds[idx] = nil end
end

-- toca todos os atores juntos. Tudo é carregado ANTES do relógio começar (modelos, animações e os bonecos),
-- senão quem carrega depois atrasa e sai de sincronia.
local function runGhosts(actors, hz, quiet, stopFn)
    local list, peds, dicts = {}, {}, {}
    for _, a in ipairs(actors or {}) do
        loadModel(a.model)
        for _, e in ipairs(a.ev or {}) do if e.a == 'anim' and e.dict and not dicts[e.dict] then dicts[e.dict] = true loadDict(e.dict) end end
    end
    for i, a in ipairs(actors or {}) do
        local step, kill = makeGhost(a, hz, quiet, i, peds)
        if step then list[#list + 1] = { step = step, kill = kill, t0 = tonumber(a.t0) or 0, live = true } end
    end
    Wait(0)
    local start = GetGameTimer()
    while true do
        Wait(0)
        local tm = (GetGameTimer() - start) / 1000.0
        local any = false
        for _, gh in ipairs(list) do
            if gh.live then
                any = true
                if tm >= gh.t0 and not gh.step(tm - gh.t0) then gh.live = false gh.kill() end
            end
        end
        if not any or (stopFn and stopFn()) then break end
    end
    for _, gh in ipairs(list) do gh.kill() end
end

-- tela do eco: só preto e branco (sem chiado). Não desliga se o evento P&B do servidor estiver ligado.
local function echoScreen(on)
    local fx = Config.Echo.Screen or 'MP_LobbyBW01'
    if fx == '' then return end
    if on then
        Citizen.InvokeNative(0x4102732DF6B4005F, fx, 0, true)                                        -- ANIMPOSTFX_PLAY
        pcall(Citizen.InvokeNative, 0xCAB4DD2D5B2B7246, fx, (Config.Echo.ScreenStrength or 0.55) + 0.0) -- ANIMPOSTFX_SET_STRENGTH (mais fraco)
        return
    end
    local bw = GlobalState.gardenNarrBW
    if type(bw) == 'table' and bw.on and bw.fx == fx then return end
    Citizen.InvokeNative(0xB4FD7446BAB2F394, fx)                                    -- ANIMPOSTFX_STOP
end

RegisterNetEvent('narr:x:echoPlay', function(d)
    if playing or type(d) ~= 'table' then return end
    playing = true
    TriggerEvent('garden-ui:prompts', PID, nil)
    CreateThread(function()
        echoScreen(true)
        Wait(math.floor((Config.Echo.FogSecs or 1.0) * 1000))
        if (d.text or '') ~= '' or (d.audio or '') ~= '' then
            SetTimeout(math.floor((d.delay or 0) * 1000), function()
                if playing then SendNUIMessage({ action = 'narration', text = d.text, audio = d.audio }) end
            end)
        end
        runGhosts(d.actors, d.hz or Config.Echo.Hz, false)
        SendNUIMessage({ action = 'echoFx', on = false })
        echoScreen(false)
        Wait(1500)
        playing = false
    end)
end)

-- ============================================================================ ECOS: gravar (só o dono)
local function animHook(d)
    if not rec or type(d) ~= 'table' then return end
    local tm = (GetGameTimer() - rec.start) / 1000.0
    if d.dict then
        rec.ev[#rec.ev + 1] = { t = tm, a = 'anim', dict = d.dict, anim = d.anim, flag = d.flag }
        rec.cur = { k = 'a', dict = d.dict, anim = d.anim }
    elseif d.scen then
        rec.ev[#rec.ev + 1] = { t = tm, a = 'scen', name = d.scen }
        rec.cur = { k = 's' }
    elseif d.emote then
        rec.ev[#rec.ev + 1] = { t = tm, a = 'emote', name = d.emote, cat = d.cat, mode = d.mode }
        rec.cur = { k = 'e', until_ = GetGameTimer() + 6000 }
    end
end
AddEventHandler('garden:animPlay', animHook)   -- o Garden-AnimLab avisa toda animação que toca no seu boneco
AddEventHandler('gameEventTriggered', function(name, args)
    if rec and rec.onDamage and name == 'CEventNetworkEntityDamage' and type(args) == 'table' then rec.onDamage(args[1], args[2]) end
end)

local function yes(fn) local ok, r = pcall(fn) return ok and (r == true or r == 1) end
local function pedState(p)
    local s = 0
    if yes(function() return IsPedInMeleeCombat(p) end) then s = s | 1 end
    if yes(function() return IsPedRagdoll(p) end) then s = s | 2 end
    if yes(function() return IsEntityDead(p) end) or yes(function() return Citizen.InvokeNative(0x3AA24CCC0D451379, p) end) then s = s | 4 end -- IS_PED_HOGTIED
    if yes(function() return GetPedConfigFlag(p, 78, true) end) then s = s | 8 end                       -- mirando
    if yes(function() return IsPedShooting(p) end) then s = s | 16 end
    if yes(function() return Citizen.InvokeNative(0xD5FE956C70FF370B, p) end) then s = s | 32 end         -- _GET_PED_CROUCH_MOVEMENT
    return s
end

local function startRec(opts)
    if rec or playing or editing then notify(t('busy'), 'error') return end
    TriggerEvent('narr:closePanel')
    CreateThread(function()
        local others = nil
        if opts.id then others = lib.callback.await('narr:x:echo', false, 'framesFor', opts.id) end
        local room = (Config.Echo.MaxActors or 10) - (others and #others or 0)
        for i = 3, 1, -1 do SendNUIMessage({ action = 'hud', text = t('recIn', i) }) Wait(1000) end
        local hz = Config.Echo.Hz
        local R = Config.Echo.RecRadius or 30.0
        local me = PlayerId()
        -- ator 1 = você; os jogadores perto entram sozinhos (até 6 atores no eco)
        local actors = { { pid = me, self = true, model = GetEntityModel(PlayerPedId()), fr = {}, ev = {}, t0 = 0 } }
        local byPid, byPed = { [me] = true }, {}
        local function addNpc(p, secs)
            if byPed[p] or #actors >= room then return nil end
            byPed[p] = true
            actors[#actors + 1] = { npc = true, h = p, ped = p, model = GetEntityModel(p), fr = {}, ev = {}, t0 = math.floor(secs * 100) / 100 }
            return #actors
        end
        rec = { start = GetGameTimer(), ev = actors[1].ev, cur = nil }
        -- golpe que acertou alguém da gravação (soco, chute, agarrão, faca...): vira evento 'hit' de quem bateu
        rec.onDamage = function(victim, attacker)
            local vi, ai
            for i, a in ipairs(actors) do
                local p = a.self and PlayerPedId() or a.ped or a.h
                if p and p == victim then vi = i end
                if p and p == attacker then ai = i end
            end
            local now = GetGameTimer()
            -- NPC que apanhou de alguém da gravação entra como ator
            if not vi and ai and victim and victim ~= 0 and DoesEntityExist(victim) and IsEntityAPed(victim) and not IsPedAPlayer(victim) and not GhostSet[victim] then
                vi = addNpc(victim, (now - rec.start) / 1000.0)
            end
            if not vi or not ai or vi == ai then return end
            local A = actors[ai]
            if now - (A.lastHit or 0) < 400 then return end
            A.lastHit = now
            A.ev[#A.ev + 1] = { t = math.max(0, (now - rec.start) / 1000.0 - A.t0), a = 'hit', tg = vi }
        end
        local stop = false
        if others and #others > 0 then
            CreateThread(function() runGhosts(others, hz, true, function() return stop end) end)
        end
        local nextS, nextHud, samples = 0, 0, 0
        while true do
            Wait(0)
            local now = GetGameTimer()
            local secs = (now - rec.start) / 1000.0
            local myPed = PlayerPedId()
            if IsControlJustPressed(0, 0x156F7119) or IsDisabledControlJustPressed(0, 0x156F7119) or secs >= Config.Echo.MaxSecs then break end
            if now >= nextS then
                samples = samples + 1
                nextS = rec.start + math.floor(samples * 1000 / hz)
                local myc = GetEntityCoords(myPed)
                -- quem chegou perto vira ator
                if Config.Echo.RecOthers ~= false and #actors < room then
                    for _, pid in ipairs(GetActivePlayers()) do
                        if not byPid[pid] and #actors < room then
                            local p = GetPlayerPed(pid)
                            if p and p ~= 0 and DoesEntityExist(p) and #(GetEntityCoords(p) - myc) <= R then
                                byPid[pid] = true
                                actors[#actors + 1] = { pid = pid, model = GetEntityModel(p), fr = {}, ev = {}, t0 = math.floor(secs * 100) / 100 }
                            end
                        end
                    end
                end
                -- NPCs: quem está carregado, morto, caído ou brigando perto de você entra como ator
                if Config.Echo.RecNpcs ~= false and #actors < room then
                    for _, a in ipairs(actors) do
                        local ap = a.self and myPed or a.ped
                        if ap then
                            local ok, c = pcall(Citizen.InvokeNative, 0xD806CD2A4F2C2996, ap, Citizen.ResultAsInteger()) -- _GET_FIRST_ENTITY_PED_IS_CARRYING
                            if ok and c and c ~= 0 and DoesEntityExist(c) and IsEntityAPed(c) and not IsPedAPlayer(c) then addNpc(c, secs) end
                        end
                    end
                    local nr = Config.Echo.NpcRadius or 10.0
                    local okP, pool = pcall(GetGamePool, 'CPed')
                    if okP and type(pool) == 'table' then
                        for _, p in ipairs(pool) do
                            if #actors >= room then break end
                            if not byPed[p] and not GhostSet[p] and not IsPedAPlayer(p) and #(GetEntityCoords(p) - myc) <= nr then
                                if IsEntityDead(p) or IsPedRagdoll(p) or IsPedInMeleeCombat(p) or GetEntityAttachedTo(p) ~= 0 then addNpc(p, secs) end
                            end
                        end
                    end
                end
                -- posição de todo mundo primeiro (para achar quem briga com quem)
                local pos = {}
                for i, a in ipairs(actors) do
                    local p
                    if a.self then p = myPed elseif a.npc then p = a.h else p = GetPlayerPed(a.pid) end
                    if p and p ~= 0 and DoesEntityExist(p) then
                        local c = GetEntityCoords(p)
                        a.ped, a.last = p, { c.x, c.y, c.z, GetEntityHeading(p) }
                    else
                        a.ped = nil
                    end
                    pos[i] = a.last
                end
                -- quem carrega quem
                local carriedBy = {}
                for j, a in ipairs(actors) do
                    if a.ped then
                        local ok, c = pcall(Citizen.InvokeNative, 0xD806CD2A4F2C2996, a.ped, Citizen.ResultAsInteger())
                        if ok and c and c ~= 0 then
                            for k, b in ipairs(actors) do if b.ped == c and k ~= j then carriedBy[k] = j end end
                        end
                    end
                end
                for k, b in ipairs(actors) do
                    if not carriedBy[k] and b.ped then
                        local at = GetEntityAttachedTo(b.ped)
                        if at and at ~= 0 then for j, a in ipairs(actors) do if a.ped == at and j ~= k then carriedBy[k] = j end end end
                    end
                end
                for i, a in ipairs(actors) do
                    local L = a.last
                    if L then
                        local s, tg = a.ped and pedState(a.ped) or 0, 0
                        if s & 1 ~= 0 then
                            local best = 3.2
                            for j, q in pairs(pos) do
                                if j ~= i and q then
                                    local d = math.sqrt((q[1] - L[1]) ^ 2 + (q[2] - L[2]) ^ 2 + (q[3] - L[3]) ^ 2)
                                    if d < best then best, tg = d, j end
                                end
                            end
                        end
                        if carriedBy[i] then s, tg = s | 64, carriedBy[i] end
                        local fr = a.fr
                        fr[#fr + 1] = L[1] fr[#fr + 1] = L[2] fr[#fr + 1] = L[3] fr[#fr + 1] = L[4] fr[#fr + 1] = s fr[#fr + 1] = tg
                        if a.ped then
                            local ok, _, w = pcall(GetCurrentPedWeapon, a.ped, true, 0, false)
                            if ok and w ~= a.lastW then a.lastW = w a.ev[#a.ev + 1] = { t = math.max(0, secs - a.t0), a = 'weap', w = w } end
                        end
                    end
                end
                -- fim das animações do AnimLab (só você)
                local cur = rec.cur
                if cur then
                    local ended = (cur.k == 'a' and not IsEntityPlayingAnim(myPed, cur.dict, cur.anim, 3))
                        or (cur.k == 's' and not IsPedUsingAnyScenario(myPed)) or (cur.k == 'e' and now > cur.until_)
                    if ended then rec.ev[#rec.ev + 1] = { t = secs, a = 'stop' } rec.cur = nil end
                end
            end
            if now >= nextHud then
                nextHud = now + 250
                local extra = #actors > 1 and (' · %d %s'):format(#actors, NarrLang == 'en' and 'actors' or 'atores') or ''
                SendNUIMessage({ action = 'hud', rec = true, text = ('%s %02d:%02d%s'):format(t('rec'), math.floor(secs / 60), math.floor(secs % 60), extra), hint = t('recHint') })
            end
        end
        stop = true
        rec = nil
        SendNUIMessage({ action = 'hud' })
        if #actors[1].fr < 6 * hz then notify(t('recShort'), 'error') TriggerEvent('narr:open') return end
        -- todos vão na ordem (o "alvo" da briga aponta pela posição); quem ficou pouco tempo ganha 2 amostras no mínimo
        local up = {}
        for _, a in ipairs(actors) do
            local fr = a.fr
            while #fr < 12 do
                local k = #fr >= 6 and #fr - 5 or nil
                if not k then local L = a.last or { 0, 0, 0, 0 } for _, v in ipairs({ L[1], L[2], L[3], L[4], 0, 0 }) do fr[#fr + 1] = v end
                else for m = 0, 5 do fr[#fr + 1] = fr[k + m] end end
            end
            up[#up + 1] = { model = a.model, st = 6, hz = hz, t0 = a.t0, fr = fr, ev = a.ev }
        end
        notify(t('recSend'))
        TriggerLatentServerEvent('narr:x:echoUp', 150000, { id = opts.id, name = opts.name, actors = up })
        Wait(800)
        TriggerEvent('narr:open')
    end)
end

-- ============================================================================ RASTROS: curva e desenho
local function catmull(p0, p1, p2, p3, u)
    local u2, u3 = u * u, u * u * u
    local function c(a, b, cc, d) return 0.5 * ((2 * b) + (-a + cc) * u + (2 * a - 5 * b + 4 * cc - d) * u2 + (-a + 3 * b - 3 * cc + d) * u3) end
    return c(p0[1], p1[1], p2[1], p3[1]), c(p0[2], p1[2], p2[2], p3[2]), c(p0[3], p1[3], p2[3], p3[3])
end
local function dense(pts)
    local out, s = {}, 0.0
    local n = #pts
    if n < 2 then return out end
    local lift = Config.Trail.Lift or 0.05
    local function P(i) return pts[math.max(1, math.min(n, i))] end
    local function push(x, y, z)
        local last = out[#out]
        if last then s = s + math.sqrt((x - last[1]) ^ 2 + (y - last[2]) ^ 2 + (z - last[3]) ^ 2) end
        out[#out + 1] = { x, y, z + lift, s }
    end
    for i = 1, n - 1 do
        local a, b = P(i), P(i + 1)
        local len = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2 + (b[3] - a[3]) ^ 2)
        local steps = math.max(1, math.ceil(len / (Config.Trail.Step or 0.45)))
        for k = 0, steps - 1 do push(catmull(P(i - 1), a, b, P(i + 2), k / steps)) end
    end
    local z = pts[n]
    push(z[1], z[2], z[3])
    return out
end

local function tri(a, b, c, r, g, bl, al)
    DrawPoly(a[1], a[2], a[3], b[1], b[2], b[3], c[1], c[2], c[3], r, g, bl, al)
    DrawPoly(a[1], a[2], a[3], c[1], c[2], c[3], b[1], b[2], b[3], r, g, bl, al)
end
local function seg(a, b, w, r, g, bl, al, vertical)
    local dx, dy = b[1] - a[1], b[2] - a[2]
    local l = math.sqrt(dx * dx + dy * dy)
    local sx, sy = 0.5 * w, 0.0
    if l > 0.001 then sx, sy = -dy / l * 0.5 * w, dx / l * 0.5 * w end
    local a1, a2 = { a[1] + sx, a[2] + sy, a[3] }, { a[1] - sx, a[2] - sy, a[3] }
    local b1, b2 = { b[1] + sx, b[2] + sy, b[3] }, { b[1] - sx, b[2] - sy, b[3] }
    tri(a1, b1, b2, r, g, bl, al) tri(a1, b2, a2, r, g, bl, al)
    if vertical then
        local hw = 0.5 * w
        local a3, a4 = { a[1], a[2], a[3] + hw }, { a[1], a[2], a[3] - hw }
        local b3, b4 = { b[1], b[2], b[3] + hw }, { b[1], b[2], b[3] - hw }
        tri(a3, b3, b4, r, g, bl, al) tri(a3, b4, a4, r, g, bl, al)
    end
end

local TC = Config.Trail
-- setinha (>) deitada no chão, apontando para onde o rastro vai
local function chevron(x, y, z, dx, dy, size, th, r, g, b, al)
    local px, py = -dy, dx
    local half = size * 0.5
    local tip = { x + dx * half * 0.6, y + dy * half * 0.6, z }
    local bx, by = x - dx * half * 0.6, y - dy * half * 0.6
    seg({ bx + px * half, by + py * half, z }, tip, th, r, g, b, al, false)
    seg({ bx - px * half, by - py * half, z }, tip, th, r, g, b, al, false)
end
local function drawTrail(d, pc, now, dim)
    local C, G = TC.Color, TC.Glow
    local far = TC.DrawDist
    if (TC.Style or 'arrows') == 'line' then
        local pulseT = now * (TC.PulseSpeed or 2.2)
        local gap = TC.PulseGap or 3.0
        local breathe = 0.85 + 0.15 * math.sin(now * 2.4)
        for j = 1, #d - 1 do
            local a, b = d[j], d[j + 1]
            local dist = math.sqrt((a[1] - pc.x) ^ 2 + (a[2] - pc.y) ^ 2 + (a[3] - pc.z) ^ 2)
            if dist < far then
                local ph = (a[4] - pulseT) % gap
                local pulse = ph < 0.8 and (1.0 - ph / 0.8) or 0.0
                local fade = dist > far * 0.6 and math.max(0.0, 1.0 - (dist - far * 0.6) / (far * 0.4)) or 1.0
                local al = math.floor((175 * breathe + 70 * pulse) * fade * (dim or 1.0))
                if al > 4 then
                    seg(a, b, TC.Width * (1.0 + 0.35 * pulse), math.floor(C[1] + (G[1] - C[1]) * pulse), math.floor(C[2] + (G[2] - C[2]) * pulse),
                        math.floor(C[3] + (G[3] - C[3]) * pulse), math.min(255, al), dist < 25.0)
                end
            end
        end
    else
        -- setinhas translúcidas que andam devagar no sentido do rastro
        local gap = TC.ArrowGap or 0.85
        local size = TC.ArrowSize or 0.38
        local th = TC.ArrowThick or 0.06
        local base = TC.Alpha or 150
        local flow = TC.FlowSpeed or 0.8
        local total = d[#d][4]
        local s = (now * flow) % gap
        local j = 1
        while s <= total do
            while j < #d - 1 and d[j + 1][4] < s do j = j + 1 end
            local a, b = d[j], d[j + 1]
            local len = b[4] - a[4]
            local f = len > 0.0001 and (s - a[4]) / len or 0.0
            local x, y, z = a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f
            local dist = math.sqrt((x - pc.x) ^ 2 + (y - pc.y) ^ 2 + (z - pc.z) ^ 2)
            if dist < far then
                local dx, dy = b[1] - a[1], b[2] - a[2]
                local l = math.sqrt(dx * dx + dy * dy)
                if l > 0.0001 then
                    dx, dy = dx / l, dy / l
                    -- onda mais clara correndo pelas setas + some devagar nas pontas e longe
                    local wave = 0.5 + 0.5 * math.sin((s - now * (TC.PulseSpeed or 2.2)) * 1.6)
                    local ends = math.min(1.0, s / 1.2, (total - s) / 1.2 + 0.25)
                    local fade = dist > far * 0.6 and math.max(0.0, 1.0 - (dist - far * 0.6) / (far * 0.4)) or 1.0
                    local al = math.floor(base * (0.65 + 0.35 * wave) * math.max(0.0, ends) * fade * (dim or 1.0))
                    if al > 4 then
                        chevron(x, y, z, dx, dy, size, th, math.floor(C[1] + (G[1] - C[1]) * wave * 0.5), math.floor(C[2] + (G[2] - C[2]) * wave * 0.5),
                            math.floor(C[3] + (G[3] - C[3]) * wave * 0.5), al)
                    end
                end
            end
            s = s + gap
        end
    end
    -- começo e fim
    local s0, e0 = d[1], d[#d]
    local pz = 0.16 + 0.04 * math.sin(now * 3.0)
    if s0 then marker(s0[1], s0[2], s0[3] - 0.05, pz, C[1], C[2], C[3], 110) end
    if e0 then marker(e0[1], e0[2], e0[3] - 0.05, pz, G[1], G[2], G[3], 140) end
end

-- aceita o formato leve (p = x,y,z inteiros x10) e o antigo (pts)
local function unpackPts(tr)
    if tr.pts then return tr.pts end
    local out, p = {}, tr.p or {}
    for i = 1, #p - 2, 3 do out[#out + 1] = { p[i] / 10, p[i + 1] / 10, p[i + 2] / 10 } end
    return out
end
RegisterNetEvent('narr:x:trails', function(list, ver)
    if ver then
        TrailVer = tonumber(ver) or 0
        SetResourceKvp('narr_trails', json.encode(list or {}))
        SetResourceKvp('narr_trails_v', tostring(TrailVer))
    end
    applyTrails(list)
end)
applyTrails = function(list)
    Trails = {}
    for _, tr in ipairs(list or {}) do
        local d = dense(unpackPts(tr))
        if #d > 1 then
            local cx, cy, cz = 0, 0, 0
            for _, p in ipairs(d) do cx, cy, cz = cx + p[1], cy + p[2], cz + p[3] end
            cx, cy, cz = cx / #d, cy / #d, cz / #d
            local rad = 0
            for _, p in ipairs(d) do rad = math.max(rad, math.sqrt((p[1] - cx) ^ 2 + (p[2] - cy) ^ 2 + (p[3] - cz) ^ 2)) end
            Trails[#Trails + 1] = { id = tr.id, d = d, c = vector3(cx, cy, cz), rad = rad }
        end
    end
end

-- só aparece nos Olhos de Águia (ou para o dono com "ver sem os olhos")
CreateThread(function()
    while true do
        local wait = 500
        if #Trails > 0 and not editing then
            local see = showMine or eagleActive()
            if see then
                local pc = GetEntityCoords(PlayerPedId())
                local near = {}
                for _, tr in ipairs(Trails) do
                    if #(pc - tr.c) < tr.rad + TC.DrawDist then near[#near + 1] = tr end
                end
                if #near > 0 then
                    wait = 0
                    local now = GetGameTimer() / 1000.0
                    for _, tr in ipairs(near) do drawTrail(tr.d, pc, now) end
                end
            end
        end
        Wait(wait)
    end
end)

-- ============================================================================ RASTROS: editor com câmera livre (só o dono)
local K = { click = 0x07CE1E61, aim = 0xF84FA74F, grab = 0x760A9C6F, x = 0x8CC9CD42, back = 0x156F7119, enter = 0xC7B5340A,
    w = 0x8FD015D8, s = 0xD27782E3, a = 0x7065027D, d = 0xB4E465B4, q = 0xDE794E3E, e = 0xCEFD9220,
    shift = 0x8FFC75D6, ctrl = 0xDB096B85, lookX = 0xA987235F, lookY = 0xD2047988, wUp = 0xCC1075A7, wDown = 0xFD0F0C2C }

local function camRay(o, dir, dist, ignore)
    local e = o + dir * dist
    for _, flags in ipairs({ 1 | 16, 511 }) do
        local h = StartShapeTestLosProbe(o.x, o.y, o.z, e.x, e.y, e.z, flags, ignore or 0, 7)
        local st, hit, pos
        repeat st, hit, pos = GetShapeTestResult(h) if st == 1 then Wait(0) end until st ~= 1
        if hit == 1 or hit == true then return pos end
    end
    return nil
end

local function trailEditor(opts)
    if rec or playing or editing then notify(t('busy'), 'error') return end
    TriggerEvent('narr:closePanel')
    editing = true
    CreateThread(function()
        local pts = {}
        if opts.id then
            local got = lib.callback.await('narr:x:trail', false, 'points', opts.id)
            for _, p in ipairs(got or {}) do pts[#pts + 1] = { p[1], p[2], p[3] } end
        end
        local ped = PlayerPedId()
        local home = GetEntityCoords(ped)
        local c0 = GetGameplayCamCoord()
        local r0 = GetGameplayCamRot(2)
        local pos, pitch, yaw = vector3(c0.x, c0.y, c0.z), r0.x, r0.z
        if #pts > 0 then pos = vector3(pts[1][1], pts[1][2], pts[1][3] + 4.0) pitch = -35.0 end
        local cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', pos.x, pos.y, pos.z, pitch, 0.0, yaw, 60.0, false, 0)
        SetCamActive(cam, true)
        RenderScriptCams(true, true, 400, true, true, 0)
        FreezeEntityPosition(ped, true)
        local grab, lift, prev, last = nil, 0.0, nil, ''
        local rayH, rayHit = nil, nil
        local d = dense(pts)
        local function rebuild() d = dense(pts) end
        local saved = false
        while true do
            Wait(0)
            DisableAllControlActions(0)
            EnableControlAction(0, 0x4BC9DABB, true)   -- 07/12 · falar (push to talk) continua funcionando
            -- teclas lidas logo no começo do quadro
            local kClick, kAim, kGrab, kX = IsDisabledControlJustPressed(0, K.click), IsDisabledControlJustPressed(0, K.aim), IsDisabledControlJustPressed(0, K.grab), IsDisabledControlJustPressed(0, K.x)
            local kEnter, kBack = IsDisabledControlJustPressed(0, K.enter), IsDisabledControlJustPressed(0, K.back)
            local ft = GetFrameTime()
            yaw = yaw - GetDisabledControlNormal(0, K.lookX) * 6.0
            pitch = math.max(-89.0, math.min(89.0, pitch - GetDisabledControlNormal(0, K.lookY) * 6.0))
            local rx, rz = math.rad(pitch), math.rad(yaw)
            local cx = math.abs(math.cos(rx))
            local fwd = vector3(-math.sin(rz) * cx, math.cos(rz) * cx, math.sin(rx))
            local right = vector3(math.cos(rz), math.sin(rz), 0.0)
            local sp = (TC.CamSpeed or 5.0) * ft
            if IsDisabledControlPressed(0, K.shift) then sp = sp * 4.0 end
            if IsDisabledControlPressed(0, K.ctrl) then sp = sp * 0.25 end
            local mv = vector3(0, 0, 0)
            if IsDisabledControlPressed(0, K.w) then mv = mv + fwd end
            if IsDisabledControlPressed(0, K.s) then mv = mv - fwd end
            if IsDisabledControlPressed(0, K.d) then mv = mv + right end
            if IsDisabledControlPressed(0, K.a) then mv = mv - right end
            if IsDisabledControlPressed(0, K.e) then mv = mv + vector3(0, 0, 1) end
            if IsDisabledControlPressed(0, K.q) then mv = mv - vector3(0, 0, 1) end
            local np = pos + mv * sp
            if #(np - home) <= (TC.CamMaxDist or 250.0) then pos = np end
            SetCamCoord(cam, pos.x, pos.y, pos.z)
            SetCamRot(cam, pitch, 0.0, yaw, 2)
            pcall(SetFocusPosAndVel, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0)
            if IsDisabledControlJustPressed(0, K.wUp) then lift = lift + 0.1 end
            if IsDisabledControlJustPressed(0, K.wDown) then lift = lift - 0.1 end
            -- raio da mira sem esperar (Wait aqui fazia o clique se perder)
            if rayH then
                local st, h2, p2 = GetShapeTestResult(rayH)
                if st == 2 then rayHit = (h2 == 1 or h2 == true) and p2 or false rayH = nil elseif st == 0 then rayH = nil end
            end
            if not rayH then
                local e2 = pos + fwd * 120.0
                rayH = StartShapeTestLosProbe(pos.x, pos.y, pos.z, e2.x, e2.y, e2.z, 511, ped, 7)
            end
            local hit = rayHit or (pos + fwd * 6.0)
            local aim = { hit.x, hit.y, hit.z + lift }
            -- ponto mais perto da mira
            local hov, hd = nil, 0.7
            for i, p in ipairs(pts) do
                local dd = math.sqrt((p[1] - hit.x) ^ 2 + (p[2] - hit.y) ^ 2 + (p[3] - hit.z) ^ 2)
                if dd < hd then hov, hd = i, dd end
            end
            if grab then pts[grab] = aim rebuild() end
            -- desenho
            local now = GetGameTimer() / 1000.0
            if #d > 1 then drawTrail(d, pos, now) end
            if #pts > 0 and not grab then
                local lp = pts[#pts]
                seg({ lp[1], lp[2], lp[3] + (TC.Lift or 0.05) }, { aim[1], aim[2], aim[3] + (TC.Lift or 0.05) }, TC.Width * 0.6, 255, 255, 255, 90, true)
            end
            for i, p in ipairs(pts) do
                local col = (i == grab) and { 240, 200, 60 } or (i == hov) and { 255, 255, 255 } or { 200, 30, 30 }
                marker(p[1], p[2], p[3], 0.22, col[1], col[2], col[3], 210)
            end
            marker(aim[1], aim[2], aim[3], 0.16, 255, 255, 255, 140)
            DrawLine(aim[1], aim[2], aim[3], aim[1], aim[2], aim[3] + 0.6, 255, 255, 255, 180)
            -- teclas
            if kClick then
                if grab then grab = nil
                elseif #pts < (TC.MaxPoints or 150) then pts[#pts + 1] = aim rebuild() end
            elseif kAim then
                if grab then grab = nil elseif #pts > 0 then table.remove(pts) rebuild() end
            elseif kGrab then
                if grab then grab = nil elseif hov then grab = hov end
            elseif kX and hov and not grab then
                table.remove(pts, hov) rebuild()
            elseif kEnter then
                if #pts >= 2 then saved = true break else notify(t('trNeed2'), 'error') end
            elseif kBack then
                break
            end
            local info = t('trTitle', #pts) .. (lift ~= 0 and (' · %+.1fm'):format(lift) or '')
            if info ~= last then
                last = info
                TriggerEvent('garden-ui:prompts', PID, { title = info, items = {
                    { key = 'WASD', label = t('trFly') }, { key = 'Q / E', label = t('trUpDown') }, { key = 'Shift / Ctrl', label = t('trSpeed') },
                    { key = 'Clique', label = t('trAdd') }, { key = 'Botão direito', label = t('trUndo') }, { key = 'G', label = t('trGrab') },
                    { key = 'X', label = t('trDel') }, { key = 'Roda', label = t('trHeight') }, { key = 'Enter', label = t('trSave') }, { key = 'Backspace', label = t('trCancel') },
                } })
            end
        end
        TriggerEvent('garden-ui:prompts', PID, nil)
        RenderScriptCams(false, true, 400, true, true, 0)
        DestroyCam(cam, false)
        pcall(ClearFocus)
        FreezeEntityPosition(ped, false)
        editing = false
        if saved then
            local out = {}
            for _, p in ipairs(pts) do out[#out + 1] = { p[1], p[2], p[3] } end
            TriggerLatentServerEvent('narr:x:trailUp', 100000, { id = opts.id, name = opts.name, pts = out })
            Wait(700)
        end
        TriggerEvent('narr:open')
    end)
end

-- ============================================================================ PISTAS
local Props, foundHere = {}, {}
RegisterNetEvent('narr:x:clues', function(list)
    local keep = {}
    for _, c in ipairs(list or {}) do keep[c.id] = c end
    for id, p in pairs(Props) do
        local c = keep[id]
        if not c or c.x ~= p.c.x or c.y ~= p.c.y or c.z ~= p.c.z or c.prop ~= p.c.prop then
            if p.e then pcall(Citizen.InvokeNative, 0xDC5E09D012D759C4, p.e, p.e, 0) del(p.e) end
            Props[id] = nil
        end
    end
    Clues = list or {}
end)

local function spawnClue(c)
    local model = (c.prop and c.prop ~= '') and c.prop or 'p_letterenvelope01x'
    local h = loadModel(model) or loadModel('p_letterenvelope01x')
    if not h then Props[c.id] = { c = c } return end
    local e = CreateObject(h, c.x, c.y, c.z, false, false, false, false, false)
    SetEntityHeading(e, c.h or 0.0)
    FreezeEntityPosition(e, true)
    SetEntityCollision(e, false, false)
    SetModelAsNoLongerNeeded(h)
    if not c.prop or c.prop == '' then SetEntityAlpha(e, 0, false) end
    -- partícula dourada e brilho nativos dos Olhos de Águia
    pcall(Citizen.InvokeNative, 0x543DFE14BE720027, PlayerId(), e, false)                 -- _REGISTER_EAGLE_EYE_FOR_ENTITY
    pcall(Citizen.InvokeNative, 0x6ECFC621A168424C, e, e, 0, (c.h or 0.0) + 0.0)          -- _EAGLE_EYE_SET_PARTICLE_FX_TO_ENTITY
    pcall(Citizen.InvokeNative, 0xBC02B3D151D3859F, e, true)                              -- _EAGLE_EYE_ADD_FOCUS_SKILL
    pcall(Citizen.InvokeNative, 0x907B16B3834C69E2, e, Config.Clue.SeeDist + 0.0)         -- _EAGLE_EYE_SET_CUSTOM_DISTANCE
    Props[c.id] = { c = c, e = e }
end

CreateThread(function()
    while true do
        Wait(1200)
        local pc = GetEntityCoords(PlayerPedId())
        for _, c in ipairs(Clues) do
            local d = #(pc - vector3(c.x, c.y, c.z))
            local p = Props[c.id]
            if d < Config.Clue.SeeDist and not p then spawnClue(c)
            elseif p and d > Config.Clue.SeeDist + 10.0 then
                if p.e then pcall(Citizen.InvokeNative, 0xDC5E09D012D759C4, p.e, p.e, 0) del(p.e) end
                Props[c.id] = nil
            end
        end
    end
end)

-- ============================================================================ ALT: perto de eco / pista
local target, curKey = nil, nil
local autoWait = {}
local function setPrompt(tg)
    local key = tg and (tg.kind .. tg.id) or nil
    if key == curKey then return end
    curKey = key
    if not tg then TriggerEvent('garden-ui:prompts', PID, nil) return end
    if tg.kind == 'echo' then
        TriggerEvent('garden-ui:prompts', PID, { title = t('echoTitle'), items = { { key = 'ALT', label = t('feel'), act = 'echo' } }, alt = true })
    else
        TriggerEvent('garden-ui:prompts', PID, { title = t('clueTitle'), items = { { key = 'ALT', label = t('examine'), act = 'clue' } }, alt = true })
    end
end
CreateThread(function()
    while true do
        local wait = 600
        local ped = PlayerPedId()
        local best, bd = nil, 999.0
        if not playing and not rec and not editing and not IsEntityDead(ped) and not IsPedInAnyVehicle(ped, false) then
            local pc = GetEntityCoords(ped)
            local eagle = nil
            for _, e in ipairs(Echoes) do
                -- distância até QUALQUER ponto por onde a cena passou (não só onde começou)
                local d = #(pc - vector3(e.x, e.y, e.z))
                for _, p in ipairs(e.pts or {}) do
                    local dd = math.sqrt((pc.x - p[1]) ^ 2 + (pc.y - p[2]) ^ 2 + (pc.z - p[3]) ^ 2)
                    if dd < d then d = dd end
                end
                if d < (e.r or 5.0) then
                    if eagle == nil then eagle = eagleActive() end
                    if (not e.eagle or eagle) and hasItem(e.item) then
                        -- o eco NUNCA começa sozinho: dentro do raio aparece "Sentir o eco" no ALT.
                        -- Com aviso ligado (auto), chegar perto só dá a dica "algo aconteceu aqui" (1 vez a cada 5 min).
                        if e.auto and GetGameTimer() > (autoWait[e.id] or 0) then
                            autoWait[e.id] = GetGameTimer() + 300000
                            notify(t('autoFeel'), 'inform')
                        end
                        if d < bd then best, bd = { kind = 'echo', id = e.id }, d end
                    end
                end
            end
            for _, c in ipairs(Clues) do
                local d = #(pc - vector3(c.x, c.y, c.z))
                if d < Config.Clue.Interact and d < bd then
                    if eagle == nil then eagle = eagleActive() end
                    if not c.eagle or eagle or foundHere[c.id] then best, bd = { kind = 'clue', id = c.id }, d end
                end
            end
            if best then wait = 250 end
        end
        target = best
        setPrompt(best)
        Wait(wait)
    end
end)

AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= PID or not target then return end
    local tg = target
    CreateThread(function()
        if tg.kind == 'echo' and act == 'echo' then
            local r = lib.callback.await('narr:x:echoTry', false, tg.id)
            if r == 'item' then notify(t('needItem'), 'error') elseif r == 'cooldown' then notify(t('cooldown'), 'inform') end
        elseif tg.kind == 'clue' and act == 'clue' then
            local ped = PlayerPedId()
            TaskStartScenarioInPlace(ped, joaat(Config.SearchScenario), 0, true, false, false, false)
            Wait(1800)
            ClearPedTasks(ped)
            local r = lib.callback.await('narr:x:clueOpen', false, tg.id)
            if type(r) == 'table' then
                foundHere[tg.id] = true
                SetNuiFocus(true, true)
                SendNUIMessage({ action = 'clue', clue = r, lang = NarrLang })
                if r.got and #r.got > 0 then notify(t('got', table.concat(r.got, ', ')), 'success') end
            end
        end
    end)
end)
RegisterNUICallback('x_clueClose', function(_, cb) cb(1) SetNuiFocus(false, false) end)

-- ============================================================================ PRETO E BRANCO
local bwFx, testing = nil, false
local function fxPlay(n) Citizen.InvokeNative(0x4102732DF6B4005F, n) end      -- ANIMPOSTFX_PLAY
local function fxStop(n) Citizen.InvokeNative(0xB4FD7446BAB2F394, n) end      -- ANIMPOSTFX_STOP
local function fxRunning(n) local ok, r = pcall(Citizen.InvokeNative, 0x4A123E85D7C4CA0B, n) return ok and (r == true or r == 1) end
local function bwSet(fx)
    if bwFx == fx then return end
    if bwFx then fxStop(bwFx) end
    bwFx = fx
    if fx then fxPlay(fx) end
end
local function flash()
    CreateThread(function() DoScreenFadeOut(250) Wait(350) DoScreenFadeIn(900) end)
end
local function bwApply(st, fromBag)
    if testing then return end
    if st and st.on then
        if fromBag and st.flash then flash() end
        bwSet(st.fx)
        if fromBag and st.text and st.text ~= '' then SendNUIMessage({ action = 'lore', text = st.text }) end
    else
        if fromBag and st and st.flash and bwFx then flash() end
        bwSet(nil)
    end
end
AddStateBagChangeHandler('gardenNarrBW', 'global', function(_, _, v) bwApply(v, true) end)
CreateThread(function()
    Wait(4000)
    bwApply(GlobalState.gardenNarrBW, false)
    while true do
        Wait(1000)
        if bwFx and not fxRunning(bwFx) then fxPlay(bwFx) end   -- o jogo às vezes desliga o efeito sozinho
    end
end)

-- ============================================================================ NUI do painel (só o dono chega aqui: o painel só abre para ele)
RegisterNUICallback('x_echoRec', function(d, cb) cb(1) startRec({ id = tonumber(d.id), name = tostring(d.name or '') }) end)
RegisterNUICallback('x_echo', function(d, cb)
    local ok = lib.callback.await('narr:x:echo', false, d.act, tonumber(d.id), d.d)
    cb({ ok = ok })
    if d.act == 'goto' or d.act == 'test' then TriggerEvent('narr:closePanel') else TriggerEvent('narr:refreshPanel') end
end)
RegisterNUICallback('x_trailDraw', function(d, cb) cb(1) trailEditor({ id = tonumber(d.id), name = tostring(d.name or '') }) end)
RegisterNUICallback('x_trail', function(d, cb)
    local ok = lib.callback.await('narr:x:trail', false, d.act, tonumber(d.id), d.d)
    cb({ ok = ok })
    if d.act == 'goto' then TriggerEvent('narr:closePanel') else TriggerEvent('narr:refreshPanel') end
end)
RegisterNUICallback('x_trailShow', function(d, cb) cb(1) showMine = d.on and true or false end)
RegisterNUICallback('x_myPhotos', function(_, cb) cb(lib.callback.await('narr:x:myPhotos', false) or {}) end)
RegisterNUICallback('x_clueNew', function(d, cb)
    cb(1)
    if rec or playing or editing then notify(t('busy'), 'error') return end
    TriggerEvent('narr:closePanel')
    CreateThread(function()
        local model = (d.data and d.data.prop ~= '' and d.data.prop) or nil
        local pos = GardenPlace({ title = t('clueWhere'), models = model and { model } or {}, dist = 12.0 })
        if pos then
            local data = d.data or {}
            if d.id then
                lib.callback.await('narr:x:clue', false, 'move', tonumber(d.id), pos)
            else
                data.pos = pos
                lib.callback.await('narr:x:clue', false, 'create', nil, data)
            end
        end
        TriggerEvent('narr:open')
    end)
end)
RegisterNUICallback('x_clue', function(d, cb)
    local ok = lib.callback.await('narr:x:clue', false, d.act, tonumber(d.id), d.d)
    cb({ ok = ok })
    if d.act == 'goto' then TriggerEvent('narr:closePanel') else TriggerEvent('narr:refreshPanel') end
end)
RegisterNUICallback('x_bw', function(d, cb)
    local ok = lib.callback.await('narr:x:bw', false, d.on and true or false, d.d)
    cb({ ok = ok })
    SetTimeout(300, function() TriggerEvent('narr:refreshPanel') end)
end)
RegisterNUICallback('x_bwTest', function(d, cb)
    cb(1)
    if testing then return end
    testing = true
    local prev = bwFx
    bwSet(nil)
    bwSet(tostring(d.fx or Config.BW.Effects[1].id))
    SetTimeout((Config.BW.TestSecs or 15) * 1000, function()
        bwSet(nil)
        testing = false
        bwApply(GlobalState.gardenNarrBW, false)
        if prev and not bwFx then bwSet(prev) end
    end)
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    for _, p in pairs(Props) do if p.e then del(p.e) end end
    if bwFx then fxStop(bwFx) end
    TriggerEvent('garden-ui:prompts', PID, nil)
    if editing then RenderScriptCams(false, false, 0, true, true, 0) FreezeEntityPosition(PlayerPedId(), false) end
end)

-- ============================================================================ PISTAS: sentir nos Olhos de Águia
-- Com os Olhos de Águia ligados e uma pista por perto:
--   • partícula dourada nativa (eagle_eye / eagle_eye_clue) + brilho dourado no lugar
--   • um "tlim" que vai ficando mais alto e mais rápido conforme a pessoa chega perto
local SN = { fx = {}, ready = false, nextPing = 0 }
local CL = Config.Clue

local function fxAssetReady()
    if SN.ready then return true end
    local ok, loaded = pcall(HasNamedPtfxAssetLoaded, joaat(CL.FxAsset or 'eagle_eye'))
    if ok and loaded then SN.ready = true return true end
    pcall(RequestNamedPtfxAsset, joaat(CL.FxAsset or 'eagle_eye'))
    return false
end
local function fxOn(c)
    if SN.fx[c.id] or not fxAssetReady() then return end
    pcall(UseParticleFxAsset, CL.FxAsset or 'eagle_eye')
    local ok, h = pcall(StartParticleFxLoopedAtCoord, CL.FxName or 'eagle_eye_clue', c.x + 0.0, c.y + 0.0, c.z + 0.08, 0.0, 0.0, 0.0, (CL.FxScale or 1.0) + 0.0, false, false, false, false)
    if ok and h and h ~= 0 then SN.fx[c.id] = h end
end
local function fxOff(id)
    local h = SN.fx[id]
    if h then pcall(StopParticleFxLooped, h, false) SN.fx[id] = nil end
end
local function fxAllOff() for id in pairs(SN.fx) do fxOff(id) end end

CreateThread(function()
    while true do
        local wait = 400
        local range = CL.SenseDist or 35.0
        if #Clues > 0 and eagleActive() then
            local pc = GetEntityCoords(PlayerPedId())
            local near, best, live = {}, nil, {}
            for _, c in ipairs(Clues) do
                local d = #(pc - vector3(c.x, c.y, c.z))
                if d < range then
                    live[c.id] = true
                    near[#near + 1] = c
                    fxOn(c)
                    if not best or d < best then best = d end
                else
                    fxOff(c.id)
                end
            end
            for id in pairs(SN.fx) do if not live[id] then fxOff(id) end end
            if #near > 0 then
                wait = 0
                local now = GetGameTimer()
                local glow = 0.75 + 0.25 * math.sin(now / 260.0)
                if CL.Light ~= false then
                    for _, c in ipairs(near) do
                        Citizen.InvokeNative(0xD2D9E04C0DF927F4, c.x + 0.0, c.y + 0.0, c.z + 0.35, 255, 196, 92, 1.6, 3.5 * glow) -- DRAW_LIGHT_WITH_RANGE
                    end
                end
                -- som: longe = baixo e espaçado · perto = alto e rápido
                if CL.Ping ~= false and best and now >= SN.nextPing then
                    local k = 1.0 - math.min(1.0, best / range)          -- 0 longe · 1 em cima
                    local vol = (0.08 + 0.92 * k * k) * (CL.PingVolume or 0.7)
                    SN.nextPing = now + math.floor(1700 - 1350 * k)
                    SendNUIMessage({ action = 'ping', vol = vol, near = k })
                end
            end
        elseif next(SN.fx) then
            fxAllOff()
        end
        Wait(wait)
    end
end)
AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then fxAllOff() end end)

-- ============================================================================ ECO: não dá para bater no fantasma
-- enquanto um eco toca, perto (3 m) de um fantasma o soco, o ataque e o agarrão ficam travados
CreateThread(function()
    while true do
        local w = 400
        if next(GhostSet) then
            local me = PlayerPedId()
            local pc = GetEntityCoords(me)
            for g in pairs(GhostSet) do
                if DoesEntityExist(g) and #(GetEntityCoords(g) - pc) < 3.0 then
                    w = 0
                    DisableControlAction(0, 0xB2F377E8, true)   -- soco (mão vazia)
                    DisableControlAction(0, 0x07CE1E61, true)   -- atacar
                    DisableControlAction(0, 0x2277FAE9, true)   -- agarrar / estrangular
                    DisableControlAction(0, 0xADEAF48C, true)   -- empurrar / tackle
                    break
                end
            end
        end
        Wait(w)
    end
end)
