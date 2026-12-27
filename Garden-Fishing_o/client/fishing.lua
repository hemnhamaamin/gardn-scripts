---------------------------------------------------------------------------
-- Garden-Fishing · cliente · pescaria
-- Estados do minigame nativo: 1 pronto · 2 arremessando · 6 isca na água · 7 peixe fisgado · 12 peixe na mão
-- Campos usados: 0 estado · 1 distância do arremesso · 2 linha · 5 flag · 6 transição · 7 peixe · 8 peso
--                11 boia · 12 anzol · 13/21 força do peixe · 14 tensão da linha · 18 peso da vara · 22 lado · 23 vara
---------------------------------------------------------------------------
local RES = GetCurrentResourceName()
local FC = Config.Fishing
local function u32(h) h = tonumber(h) or 0 if h < 0 then h = h + 4294967296 end return h end
local ROD = u32(GetHashKey(FC.RodWeapon))

local K = {
    reset   = 0x8FFC75D6,                       -- SHIFT
    lure    = GetHashKey('INPUT_DUCK'),          -- CTRL
    reel    = GetHashKey('INPUT_GAME_MENU_OPTION'), -- ESPAÇO durante a pescaria
    attack  = GetHashKey('INPUT_ATTACK'),
    aim     = GetHashKey('INPUT_AIM'),
    holster = GetHashKey('INPUT_TOGGLE_HOLSTER'),
    steer   = 0x390948DC,
}

-- modelos de peixe -> item
local FISH_BY_HASH = {}
for item in pairs(Config.Fish) do
    FISH_BY_HASH[u32(GetHashKey(item))] = item
    FISH_BY_HASH[u32(GetHashKey(item:upper()))] = item
end

local S = { active = false }
local D = {}   -- campos do minigame (0..27)
local ON = false

local function read()
    local ok, r = pcall(function() return exports[RES]:gfRead() end)
    if not ok or not r then ON = false return end
    ON = r[1] == true
    local a = r[2] or {}
    for i = 0, 27 do D[i] = a[i + 1] or 0 end
end
local function write()
    local a = {}
    for i = 0, 27 do a[i + 1] = D[i] or 0 end
    pcall(function() exports[RES]:gfWrite(a) end)
end
local function set(i, v) if D[i] ~= v then D[i] = v write() end end

local function holdingRod()
    local w = GetPedCurrentHeldWeapon(PlayerPedId())
    return w and u32(w) == ROD
end

local function nui(d) SendNUIMessage(d) end
local function toast(code, kind, args) nui({ action = 'toast', code = code, kind = kind, args = args }) end
GF_Toast = toast

-- HUD: o texto é traduzido na NUI pelos ids
local lastHud
local function hud(state, extra)
    if state == lastHud and not (extra and extra.live) then return end
    lastHud = state
    nui({ action = 'fishhud', show = state ~= 'off', state = state, bait = S.bait, data = extra })
end

local function attracts(bait)
    local set = {}
    for _, f in ipairs((Config.Baits[bait] or {}).attracts or {}) do set[f] = true end
    return set
end

local function pickFish(bait)
    local list = (Config.Baits[bait] or {}).attracts or {}
    if #list == 0 then return nil end
    -- peixes menores aparecem mais
    local pool, total = {}, 0
    for _, item in ipairs(list) do
        local f = Config.Fish[item]
        local w = f and (1.0 / math.max(0.4, f.kg[2])) or 1.0
        pool[#pool + 1] = { item = item, w = w }
        total = total + w
    end
    local r, acc = math.random() * total, 0.0
    for _, p in ipairs(pool) do acc = acc + p.w if r <= acc then return p.item end end
    return pool[#pool].item
end

local function rollKg(item)
    local f = Config.Fish[item]
    if not f then return 0.5 end
    local a, b = f.kg[1], f.kg[2]
    local t = math.random() ^ 1.6 -- peixe grande é mais raro
    return math.floor((a + (b - a) * t) * 100 + 0.5) / 100
end

-- água num ponto (x, y): devolve a altura da superfície ou nil se for terra
local function waterAt(x, y, zRef)
    local ok, r = pcall(function() return exports[RES]:gfWater(x, y, (zRef or 0.0) + 6.0) end)
    if ok and r and r[1] then return r[2] end
    return nil
end

-- peixe fisgado: vem pela água na direção de quem puxa, e para antes da margem (nunca sobe na terra)
local function reelSetup(ped, fish)
    local pc, fc = GetEntityCoords(ped), GetEntityCoords(fish)
    local dx, dy = fc.x - pc.x, fc.y - pc.y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.5 then dx, dy, len = 0.0, 1.0, 1.0 end
    local R = { pc = pc, dx = dx / len, dy = dy / len, line0 = len, wz = waterAt(fc.x, fc.y, fc.z) or fc.z }
    -- primeiro ponto com água a partir do jogador, na direção do peixe = onde fica a margem
    R.minD = math.min(len, 3.0)
    for d = 0.5, len, 0.5 do
        local wz = waterAt(pc.x + R.dx * d, pc.y + R.dy * d, R.wz)
        if wz then R.minD = math.min(len, d + (FC.ShoreGap or 1.5)) R.wz = wz break end
    end
    R.last = vector3(fc.x, fc.y, fc.z)
    return R
end

local function reelMove(ped, fish, R, p, now)
    -- distância que sobra de linha (fácil no começo, mais lento perto do fim)
    local e = 1 - (1 - p) * (1 - p)
    local dist = R.line0 + (R.minD - R.line0) * e
    -- briga: o peixe puxa pros lados e às vezes dá uma escapada pra trás
    local sway = math.sin(now / 650.0) * math.min(2.2, dist * 0.18)
    if S.burstUntil and now < S.burstUntil then dist = math.min(R.line0, dist + 1.2) end
    local tx = R.pc.x + R.dx * dist - R.dy * sway
    local ty = R.pc.y + R.dy * dist + R.dx * sway
    local wz = waterAt(tx, ty, R.wz)
    if not wz then tx, ty, wz = R.last.x, R.last.y, R.wz end   -- o ponto caiu na terra: segura onde estava
    local tz = wz - 0.45
    R.last = vector3(tx, ty, tz)
    local fc = GetEntityCoords(fish)
    -- saiu da água (margem, pedra): volta pro último ponto bom
    if not waterAt(fc.x, fc.y, fc.z) then
        SetEntityCoordsNoOffset(fish, tx, ty, tz, false, false, false)
    else
        TaskGoStraightToCoord(fish, tx, ty, tz, 1.4, -1, GetHeadingFromVector_2d(R.dx, R.dy), 0.0, 0)
    end
    return dist
end

local function deleteFish(ent)
    if ent and ent ~= 0 and DoesEntityExist(ent) then
        SetEntityAsMissionEntity(ent, true, true)
        DeleteEntity(ent)
    end
end

local function strugglePtfx(ent)
    local asset = GetHashKey('scr_mg_fishing')
    if not HasNamedPtfxAssetLoaded(asset) then
        RequestNamedPtfxAsset(asset)
        local t = GetGameTimer()
        while not HasNamedPtfxAssetLoaded(asset) and GetGameTimer() - t < 1000 do Wait(0) end
    end
    if not HasNamedPtfxAssetLoaded(asset) then return end
    UseParticleFxAsset('scr_mg_fishing')
    local c = GetEntityCoords(ent)
    StartParticleFxNonLoopedAtCoord('scr_mg_fish_struggle', c.x, c.y, c.z, 0.0, 0.0, math.random(0, 360) + 0.0, 1.5, false, false, false)
end

local function spawnFish(item, at)
    local h = GetHashKey(item)
    RequestModel(h)
    local t = GetGameTimer()
    while not HasModelLoaded(h) and GetGameTimer() - t < 3000 do Wait(0) end
    if not HasModelLoaded(h) then return nil end
    local ped = CreatePed(h, at.x + math.random() - 0.5, at.y + math.random() - 0.5, at.z - 0.6, math.random(0, 359) + 0.0, false, false, false, false)
    SetModelAsNoLongerNeeded(h)
    if not ped or ped == 0 then return nil end
    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
    SetEntityAsMissionEntity(ped, true, true)
    return ped
end

local function hookFish(fish, item)
    local ped = PlayerPedId()
    Citizen.InvokeNative(0xF0FBF193F1F5C0EA, fish)
    SetPedConfigFlag(fish, 17, true)
    Citizen.InvokeNative(0x1F298C7BD30D1240, ped)
    ClearPedTasksImmediately(fish, false, true)
    TaskSetBlockingOfNonTemporaryEvents(fish, true)
    PedFishingrodHookEntity(ped, fish)
    S.fish, S.item, S.kg, S.stars = fish, item, rollKg(item), 1
    S.reelAt, S.nextPull, S.reelDur = nil, 0, nil
    -- o servidor sorteia estrelas, peso e tempo da barra
    local h = lib.callback.await('gfish:hook', false, item)
    if h then S.stars, S.kg, S.reelDur, S.baitLeft = h.stars, h.kg, math.floor(h.secs * 1000), h.left end
    S.hookedAt = GetGameTimer()
    D[7] = fish
    D[8] = S.kg / FC.WeightScale
    D[18] = 2
    D[6] = 4
    write()
end

local function finish(clearBait)
    if clearBait ~= false then SetFishingBait(PlayerPedId(), '', 0, 1) end
    if S.spawned and S.spawned ~= S.fish then deleteFish(S.spawned) end
    S.active = false
    if S.mgOpen then S.mgOpen = false pcall(function() exports['Garden-UI']:minigameCancel() end) end   -- fecha o minijogo da linha, se estiver aberto
    hud('off')
    nui({ action = 'bobber', show = false })
end

local function loop()
    local noRodSince
    while S.active do
        local ped = PlayerPedId()
        local wait = 500
        if holdingRod() and not IsPedDeadOrDying(ped, true) then noRodSince = nil
        elseif not noRodSince then noRodSince = GetGameTimer()
        elseif GetGameTimer() - noRodSince > 2000 then finish() break end

        read()
        local st = D[0] or 0
        local now = GetGameTimer()

        if st == 1 and not S.baited then
            S.baited = true
            TaskSwapFishingBait(ped, S.bait, 0)
            SetFishingBait(ped, S.bait, 0, 1)
        end

        if ON then
            wait = 0
            if st ~= 2 then S.castSet = false end
            -- recomeçou o arremesso, ou a fisgada não pegou: limpa o peixe
            if S.fish and ((st == 1 or st == 2) or (st == 6 and now - (S.hookedAt or now) > 5000)) then
                deleteFish(S.fish)
                S.fish, S.nextBite = nil, 0
            end

            if st == 1 or st == 0 then
                hud('ready')
            elseif st == 2 then
                if not S.castSet then
                    S.castSet = true
                    set(1, FC.CastDistance[1] + math.random() * (FC.CastDistance[2] - FC.CastDistance[1]))
                end
                hud('ready')
            elseif st == 6 then
                hud('wait')
                if S.nextBite == 0 then S.nextBite = now + math.random(FC.BiteTime[1], FC.BiteTime[2]) * 1000 end
                if IsControlJustPressed(0, K.reset) then set(6, 128) S.nextBite = 0 end
                local hook = D[12]
                local hc = (hook ~= 0 and DoesEntityExist(hook)) and GetEntityCoords(hook) or nil
                if hc and IsControlPressed(0, K.lure) then
                    local pc = GetEntityCoords(ped)
                    local n = hc + (pc - hc) * FC.ReelLureSpeed
                    SetEntityCoords(hook, n.x, n.y, n.z, false, false, false, false)
                end
                set(14, (D[2] or 99) < 4.0 and 1.0 or 0.4)
                if hc and D[5] == 1 then
                    -- peixes do mundo atrás da isca
                    if now >= (S.nextScan or 0) then
                        S.nextScan = now + 1000
                        local want = attracts(S.bait)
                        for _, p in ipairs(GetGamePool('CPed')) do
                            local item = FISH_BY_HASH[u32(GetEntityModel(p))]
                            if item and want[item] and not IsPedDeadOrDying(p, true) then
                                local d = #(GetEntityCoords(p) - hc)
                                if d <= 1.6 and math.random() < 0.35 then hookFish(p, item) break
                                elseif d <= FC.NaturalRadius then TaskGoToEntity(p, D[11] ~= 0 and D[11] or hook, 100, 1.0, 2.0, 0, 0) end
                            end
                        end
                    end
                    -- ninguém veio: um peixe da isca morde
                    if D[0] == 6 and now >= S.nextBite and not S.fish then
                        local item = pickFish(S.bait)
                        local f = item and spawnFish(item, hc)
                        if f then S.spawned = f hookFish(f, item) else S.nextBite = now + 4000 end
                    end
                end
            elseif st == 7 and S.fish then
                -- sem minigame: a linha vai sendo puxada sozinha e a barra acompanha
                -- quando a barra termina o peixe sobe pendurado na linha (estado 12)
                local fish = S.fish
                if not S.reelAt then
                    S.reelAt = now
                    S.reelDur = S.reelDur or math.floor(math.max(FC.ReelMin, math.min(FC.ReelMax, FC.ReelBase + (S.kg or 0) * FC.ReelPerKg + (FC.StarSeconds[S.stars or 1] or 0))) * 1000)
                    S.reel = DoesEntityExist(fish) and reelSetup(ped, fish) or nil
                    S.line0 = S.reel and S.reel.line0 or math.max(6.0, D[2] or 20.0)
                    S.lineNow, S.burstUntil = nil, nil
                    -- 28/11: minijogo para puxar a linha (Garden-UI): alternar A e D até a linha vir toda.
                    --   O peixe só sobe quando a barra de tempo E o minijogo terminarem. Sem punição: errou, continua puxando.
                    S.mgDone = (FC.ReelMinigame == false) or GetResourceState('Garden-UI') ~= 'started'
                    if not S.mgDone then
                        local mine, dur = fish, S.reelDur
                        CreateThread(function()
                            while S.active and S.fish == mine and not S.mgDone do
                                S.mgOpen = true
                                local brk = FC.LineBreak ~= false
                                local okCall, res = pcall(function()
                                    return exports['Garden-UI']:minigame('mash', { minMs = math.floor(dur * 0.85), time = math.floor(dur / 1000) + (FC.LineSlack or 8), step = 0.04,
                                        strict = brk, decay = FC.LineDecay or 0.16,
                                        hint = brk and ((Config.Language == 'en') and 'Keep pulling: if time runs out the line snaps' or 'Não pare de puxar: se o tempo acabar a linha arrebenta') or nil,
                                        label = (Config.Language == 'en') and 'Reeling in' or 'Puxando a linha', icon = 'fish' })
                                end)
                                local wasOpen = S.mgOpen
                                S.mgOpen = false
                                if not okCall or res then S.mgDone = true
                                elseif brk and wasOpen and S.active and S.fish == mine then S.lineBroke = true break   -- não deu tempo: a linha arrebentou
                                else Wait(500) end
                            end
                        end)
                    end
                end
                if S.lineBroke then
                    -- 28/11: linha arrebentou no minijogo → o peixe vai embora; a isca só continua se ainda tiver uso
                    S.lineBroke = nil
                    set(6, 64)
                    TriggerServerEvent('gfish:lineBroke')
                    toast('line_broke', 'bad')
                    local lost = S.fish
                    S.fish = nil
                    Wait(2500)
                    deleteFish(lost)
                    if (S.baitLeft or 0) > 0 then
                        toast('bait_kept', 'info', { S.baitLeft })
                        -- volta a esperar o próximo peixe com a mesma isca (reelAt/reelDur provisórios só para fechar este quadro; a próxima fisgada zera)
                        S.nextBite, S.spawned, S.baited, S.mgDone = 0, nil, false, nil
                        S.reelAt, S.reelDur = GetGameTimer(), 600000
                        lastHud = nil
                    else
                        toast('bait_gone', 'info')
                        finish()
                        break
                    end
                end
                local p = math.min(1.0, (now - S.reelAt) / S.reelDur)
                D[18] = 4
                D[13], D[21] = 0.15, 0.15
                D[22] = 0.5
                D[23] = 0.0
                D[14] = 1.0
                if now >= (S.nextPull or 0) and DoesEntityExist(fish) and S.reel then
                    S.nextPull = now + 300
                    if not S.burstUntil or now > S.burstUntil + 2500 then
                        if math.random() < 0.06 then S.burstUntil = now + 900 strugglePtfx(fish) end
                    end
                    S.lineNow = reelMove(ped, fish, S.reel, p, now)
                    if math.random() < 0.1 then strugglePtfx(fish) end
                end
                -- a linha acompanha a distância de verdade até o peixe
                D[2] = math.max(3.5, S.lineNow or (S.line0 + (3.5 - S.line0) * p))
                if p >= 1.0 and S.mgDone ~= false then D[6] = 12 end
                write()
                hud('fight', { live = true, progress = p, left = math.max(0, math.ceil((S.reelDur - (now - S.reelAt)) / 1000)), kg = S.kg, item = S.item, stars = S.stars })
            elseif st == 12 and S.fish then
                hud('caught', { live = true, kg = S.kg, item = S.item, stars = S.stars })
                if IsControlJustPressed(0, K.attack) then
                    set(6, 32)
                    local fish, item = S.fish, S.item
                    S.fish = nil
                    local ok, got, keep = lib.callback.await('gfish:catch', false, item)
                    if not ok then toast(got or 'catch_fail', 'bad') end
                    Wait(3000)
                    deleteFish(fish)
                    if keep then
                        -- sorte: o peixe não comeu a isca toda, continua pescando com ela
                        toast('bait_kept', 'good', { S.baitLeft or 0 })
                        S.nextBite, S.reelAt, S.reelDur, S.spawned, S.baited = 0, nil, nil, nil, false
                        lastHud = nil
                    else
                        toast('bait_gone', 'info')
                        finish()
                        break
                    end
                elseif IsControlJustPressed(0, K.aim) then
                    set(6, 64)
                    TriggerServerEvent('gfish:drop')
                    toast('released', 'info')
                    local fish = S.fish
                    S.fish = nil
                    Wait(3000)
                    deleteFish(fish)
                    finish()
                    break
                end
            end

            if st == 12 and S.fish and D[5] == 96 and D[6] == 0 then
                deleteFish(S.fish)
                S.fish = nil
                finish()
                break
            end
            if IsControlJustPressed(0, K.holster) then
                set(6, 8)
                deleteFish(S.fish)
                S.fish = nil
                finish()
                break
            end

            -- boia na tela
            if FC.BobberIcon then
                local b = D[11]
                if b and b ~= 0 and DoesEntityExist(b) and (st == 6 or st == 7) then
                    local c = GetEntityCoords(b)
                    local vis, sx, sy = GetScreenCoordFromWorldCoord(c.x, c.y, c.z + 0.15)
                    nui({ action = 'bobber', show = vis, x = sx, y = sy, hooked = st == 7 })
                else
                    nui({ action = 'bobber', show = false })
                end
            end
        else
            hud('ready')
        end
        Wait(wait)
    end
end

-- usou uma isca (inventário, roda do TAB ou o mini painel)
-- já pescando: troca a isca (devolve a antiga), desde que não tenha peixe fisgado
local function useBait(bait)
    if not Config.Baits[bait] then return end
    if not holdingRod() then toast('need_rod', 'bad') return end
    if S.active then
        if S.bait == bait then toast('bait_same', 'info') return end
        read()
        local st = D[0] or 0
        if S.fish or st == 7 or st == 12 then toast('bait_busy', 'bad') return end
        if not lib.callback.await('gfish:swapBait', false, S.bait, bait) then return end
        local ped = PlayerPedId()
        if st == 6 then set(6, 128) Wait(400) end   -- isca na água: recolhe a linha antes de trocar
        S.bait, S.baited, S.nextBite = bait, true, 0
        TaskSwapFishingBait(ped, bait, 0)
        SetFishingBait(ped, bait, 0, 1)
        lastHud = nil
        toast('bait_on', 'good', { bait })
        return
    end
    local ok = lib.callback.await('gfish:consumeBait', false, bait)
    if not ok then return end
    S = { active = true, bait = bait, baited = false, nextBite = 0, tension = 0.0 }
    lastHud = nil
    Citizen.InvokeNative(0x1096603B519C905F, 'MMFSH')
    toast('bait_on', 'good', { bait })
    CreateThread(loop)
end
RegisterNetEvent('gfish:useBait', function(bait) CreateThread(function() useBait(bait) end) end)

-- ---------------------------------------------------------------------------
-- MINI PAINEL DE ISCAS (tecla Config.Fishing.BaitKey, padrão U): mostra a isca atual e troca
-- ---------------------------------------------------------------------------
local RSG = GardenCore
local pickOpen = false
local function ownedBaits()
    local pd = RSG.Functions.GetPlayerData() or {}
    local cnt = {}
    for _, it in pairs(pd.items or {}) do
        if it and Config.Baits[it.name] then cnt[it.name] = (cnt[it.name] or 0) + (it.amount or 1) end
    end
    local out = {}
    for name, n in pairs(cnt) do
        local def = RSG.Shared.Items[name] or {}
        out[#out + 1] = { item = name, n = n, image = def.image or (name .. '.png') }
    end
    table.sort(out, function(a, b) return a.item < b.item end)
    return out
end
local function closePick()
    if not pickOpen then return end
    pickOpen = false
    SetNuiFocus(false, false)
    nui({ action = 'baitpick', show = false })
end
local function openPick()
    -- sem a vara na mão a tecla não faz nada (nem avisa) / without the rod in hand the key does nothing
    if IsNuiFocused() or not holdingRod() then return end
    pickOpen = true
    SetNuiFocus(true, true)
    nui({ action = 'baitpick', show = true, list = ownedBaits(), cur = S.active and S.bait or nil })
end
RegisterCommand('+gfish_isca', function() if pickOpen then closePick() else openPick() end end, false)
RegisterCommand('-gfish_isca', function() end, false)
RegisterKeyMapping('+gfish_isca', Config.Language == 'en' and 'Fishing: pick bait' or 'Pesca: escolher isca', 'keyboard', FC.BaitKey or 'U')
RegisterNUICallback('baitPick', function(d, cb) cb('ok') closePick() if d and d.item then CreateThread(function() useBait(d.item) end) end end)
RegisterNUICallback('baitClose', function(_, cb) cb('ok') closePick() end)

-- vara na mão sem isca: mostra a dica
CreateThread(function()
    while true do
        Wait(1000)
        if not S.active then
            if holdingRod() then hud('nobait') else hud('off') end
        end
    end
end)

RegisterNetEvent('gfish:toast', function(code, kind, args) toast(code, kind, args) end)

AddEventHandler('onResourceStop', function(res)
    if res ~= RES then return end
    if pickOpen then SetNuiFocus(false, false) end
    if S.active then finish() end
end)
