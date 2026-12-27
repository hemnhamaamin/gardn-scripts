-- ============================================================================
--  Garden Estábulo · cliente: o cavalo do jogador
--  Assobio (H) chama · perto dele segure ALT: alforje, escovar, alimentar,
--  ficha, mandar embora · cavalgar sobe o laço e gasta a ferradura.
-- ============================================================================
GES = GES or {}
local H = { ped = nil, data = nil, blip = nil, last = nil, meters = 0, sent = 0, deadSent = false }
GES.H = H

local ATTR = { health = 0, stamina = 1, handling = 4, speed = 5, accel = 6 }
local BONDPTS = { 1, 817, 1634, 2450 }
local FLAGS = { [6] = true, [24] = false, [25] = false, [48] = false, [113] = false, [136] = false, [208] = true, [209] = true, [211] = true, [277] = true, [297] = true, [300] = false, [301] = false,
    [312] = false, [319] = true, [400] = true, [412] = false, [419] = false, [438] = false, [439] = false, [440] = false, [561] = true }

local function alive() return H.ped and DoesEntityExist(H.ped) and not IsEntityDead(H.ped) end
function GES.horseAlive() return alive() end
function GES.myHorsePed() return H.ped end
function GES.ridingMine()
    local me = PlayerPedId()
    return alive() and IsPedOnMount(me) and GetMount(me) == H.ped
end

-- atributos (pontos do jogo), reserva dourada e laço
function GES.applyStats(ped, d)
    if not ped or not DoesEntityExist(ped) or not d then return end
    for k, idx in pairs(ATTR) do Citizen.InvokeNative(0x09A59688C26D88DF, ped, idx, (d.points and d.points[k]) or 500) end
    for _, p in ipairs({ { 'health', 0 }, { 'stamina', 1 } }) do
        local r = (d.eff and d.eff[p[1]]) or 5
        if r >= Config.Overpower then Citizen.InvokeNative(0xF6A7C08DF2E28B28, ped, p[2], (r - Config.Overpower + 1) * 250.0) end
    end
    Citizen.InvokeNative(0x09A59688C26D88DF, ped, 7, BONDPTS[d.bond or 1] or 1)
end

local function despawn(flee)
    local ped = H.ped
    if H.blip and DoesBlipExist(H.blip) then RemoveBlip(H.blip) end
    H.ped, H.blip, H.last, H.deadSent = nil, nil, nil, false
    if ped and DoesEntityExist(ped) then
        if flee and not IsEntityDead(ped) then
            TaskFleePed(ped, PlayerPedId(), 4, -1, -1.0, -1, 0)
            SetTimeout(6000, function() if DoesEntityExist(ped) then DeleteEntity(ped) end end)
        else
            DeleteEntity(ped)
        end
    end
    TriggerServerEvent('ges:out', nil)
end
GES.despawnHorse = despawn
table.insert(GES.cleanup, function() if H.ped and DoesEntityExist(H.ped) then DeleteEntity(H.ped) end end)

local function groundAt(x, y, z)
    for _, up in ipairs({ 3.0, 15.0, 60.0 }) do
        local ok, gz = GetGroundZFor_3dCoord(x, y, z + up, false)
        if ok then return gz end
    end
    return z
end

-- aparência fixa: o mesmo cavalo sempre com a mesma crina/pelagem (antes era sorteada a cada vez)
-- 28/11 (BUG-0003): alguns cavalos de gangue (o Árabe Albino) têm visuais quebrados que deixam o cavalo
-- "fantasma" (meio transparente/sem pelagem). Esses usam sempre o visual certo.
local FIXED_LOOK = { [joaat('a_c_horse_gang_dutch')] = 0 }
function GES.applyLook(h, d)
    local fixed = FIXED_LOOK[GetEntityModel(h)]
    if fixed then Citizen.InvokeNative(0x77FF8D35EEC6BBC4, h, fixed, false) return end
    local n = tonumber(Citizen.InvokeNative(0x10C70A515BC03707, h, Citizen.ResultAsInteger())) or 0
    local seed = d and ((tonumber(d.look) or -1) >= 0 and tonumber(d.look) or tonumber(d.id)) or nil
    if n > 0 and seed then Citizen.InvokeNative(0x77FF8D35EEC6BBC4, h, math.floor(seed) % n, false)
    else Citizen.InvokeNative(0x283978A15512B2FE, h, true) end
end

-- peças compradas (sela, manta, crina...). Sem sela: nada que dependa dela.
function GES.applyTack(h, tack)
    tack = type(tack) == 'table' and tack or {}
    local saddle = tonumber(tack.saddles)
    for _, c in ipairs(Config.Tack.Categories) do
        local v = tonumber(tack[c.id])
        if v and v ~= 0 and (not c.needSaddle or saddle) then
            Citizen.InvokeNative(0xD3A7B003ED343FD9, h, math.tointeger(v) or v, true, true, true)
        elseif not c.hair and GES_TACK[c.id] then
            Citizen.InvokeNative(0xD710A5007C2AC539, h, GES_TACK[c.id].cat, 0)     -- tira a peça desta categoria
        end
    end
end

function GES.setupHorse(h, d, noTack)
    GES.applyLook(h, d)
    if not noTack then GES.applyTack(h, d and d.tack) end
    Citizen.InvokeNative(0x5653AB26C82938CF, h, 41611, d.gender == 'female' and 1.0 or 0.0)
    Citizen.InvokeNative(0xCC8CA3E88256E58F, h, false, true, true, true, false)
end

-- dono, arreios, flags e atributos (no spawn e ao reanimar o MESMO cavalo)
local function own(h, d)
    local me, pid = PlayerPedId(), PlayerId()
    GES.setupHorse(h, d)
    for flag, v in pairs(FLAGS) do Citizen.InvokeNative(0x1913FE4CBF41C463, h, flag, v) end
    Citizen.InvokeNative(0xFE26E4609B1C3772, h, 'HorseCompanion', true)
    Citizen.InvokeNative(0xA691C10054275290, me, h, 0)
    Citizen.InvokeNative(0x931B241409216C1F, me, h, false)
    Citizen.InvokeNative(0xED1C764997A86D5A, me, h)
    Citizen.InvokeNative(0xB8B6430EAD2D2437, h, joaat('PLAYER_HORSE'))
    Citizen.InvokeNative(0xDF93973251FB2CA5, pid, true)
    Citizen.InvokeNative(0xE6D4E435B56D5BD0, pid, h)
    Citizen.InvokeNative(0xAEB97D84CDF3C00B, h, false)
    Citizen.InvokeNative(0x024EC9B649111915, h, true)
    -- 04/12: cavalo de dono NÃO é trancado. Qualquer jogador pode subir na garupa, pegar emprestado,
    -- mexer no alforje ou roubar (decisão da staff: roubo de cavalo é liberado no RP).
    Citizen.InvokeNative(0x11E6B9629C46D6EC, h, false)              -- _SET_MOUNT_SECURITY_ENABLED = false
    Citizen.InvokeNative(0x1913FE4CBF41C463, h, 136, false)         -- PCF_CannotBeMounted = false
    Citizen.InvokeNative(0x1913FE4CBF41C463, h, 419, false)         -- PCF_BlockMountHorsePrompt = false
    SetEntityCanBeDamaged(h, true)
    SetPedNameDebug(h, d.name)
    SetPedPromptName(h, d.name)
    GES.applyStats(h, d)
    Citizen.InvokeNative(0xC6258F41D86676E0, h, 0, 100)
    Citizen.InvokeNative(0xC6258F41D86676E0, h, 1, 100)
end

-- 28/11 · lugar seguro para o cavalo aparecer: no chão perto da altura do jogador (nunca em telhado),
-- fora de interiores (lojas, casas, saloon) e sem parede no caminho. Tenta várias direções e distâncias.
local function losClear(a, b)
    local ok, r = pcall(function()
        local h = StartExpensiveSynchronousShapeTestLosProbe(a.x, a.y, a.z, b.x, b.y, b.z, 17, PlayerPedId(), 7)
        local _, hit = GetShapeTestResult(h)
        return hit
    end)
    return not ok or r == 0 or r == false
end
function GES.safeSpot(dist)
    local me = PlayerPedId()
    local pc, head = GetEntityCoords(me), GetEntityHeading(me)
    local eye = vector3(pc.x, pc.y, pc.z + 0.8)
    local dists = { dist, dist * 0.6, 8.0, 5.0, 3.0 }
    local angs = { 180, 150, 210, 120, 240, 90, 270, 60, 300, 0 }
    for _, dd in ipairs(dists) do
        for _, a in ipairs(angs) do
            local r = math.rad(head + a)
            local x, y = pc.x - math.sin(r) * dd, pc.y + math.cos(r) * dd
            local ok, gz = GetGroundZFor_3dCoord(x, y, pc.z + 2.0, false)
            if ok and math.abs(gz - pc.z) < 2.5 and GetInteriorAtCoords(x, y, gz + 1.0) == 0
                and losClear(eye, vector3(x, y, gz + 0.8)) then
                return x, y, gz
            end
        end
    end
    if GetInteriorFromEntity(me) ~= 0 then return nil end   -- dentro de um estabelecimento e sem saída perto: não chama
    local fw = GetEntityForwardVector(me)
    return pc.x + fw.x * 2.0, pc.y + fw.y * 2.0, pc.z
end

local function spawn(d, close)
    despawn()
    local model = joaat(d.model)
    if not GES.loadModel(model) then GES.notify((GES.en() and 'Model not found: ' or 'Modelo não encontrado: ') .. d.model, 'error') return end
    local me = PlayerPedId()
    local x, y, z = GES.safeSpot(close and 3.0 or Config.Horse.SpawnBehind)
    if not x then GES.notify(GES.T('horse_inside'), 'error') return end
    local h = CreatePed(model, x, y, z, GetEntityHeading(me), true, true, false, false)
    local t = GetGameTimer() + 3000
    while not DoesEntityExist(h) and GetGameTimer() < t do Wait(10) end
    if not DoesEntityExist(h) then return end
    SetModelAsNoLongerNeeded(model)
    SetEntityAsMissionEntity(h, true, true)
    own(h, d)
    H.blip = Citizen.InvokeNative(0x23F74C2FDA6E7C61, -1230993421, h)
    Citizen.InvokeNative(0x9CB1A1623062F402, H.blip, d.name)
    Entity(h).state:set('gesH', { id = d.id, name = d.name, cid = GES.cid }, true)
    H.ped, H.data, H.last, H.meters, H.deadSent = h, d, GetEntityCoords(h), 0, false
    TriggerServerEvent('ges:out', d.id)
    H.coming = GetGameTimer() + 30000
    TaskGoToEntity(h, me, 30000, 3.0, 2.0, 0, 0)
end
GES.spawnHorse = spawn

-- assobio
function GES.callHorse()
    if GES.uiOpen or GES.busy or not GES.cid then return end
    local me = PlayerPedId()
    if IsPedOnMount(me) or IsPedInAnyVehicle(me, false) then return end
    if alive() then
        local d = #(GetEntityCoords(me) - GetEntityCoords(H.ped))
        if d > Config.Horse.CallFar then
            local x, y, z = GES.safeSpot(Config.Horse.SpawnBehind)
            if not x then GES.notify(GES.T('horse_inside'), 'error') return end
            SetEntityCoords(H.ped, x, y, z, false, false, false, false)
        end
        ClearPedTasks(H.ped)
        H.coming = GetGameTimer() + 30000
        TaskGoToEntity(H.ped, me, 30000, 3.0, 2.0, 0, 0)
        return
    end
    local d = lib.callback.await('ges:active', false)
    if not d then GES.notify(GES.T('no_active'), 'error') return end
    if d.dead then GES.notify(GES.T('horse_dead', d.name), 'error') return end
    spawn(d)
end
CreateThread(function()
    while true do
        Wait(0)
        if IsControlJustPressed(0, Config.Keys.Whistle) then GES.callHorse() Wait(600) end
    end
end)

-- trocou o cavalo principal / mudou algo (treino, ferradura, nome)
RegisterNetEvent('ges:activeChanged', function()
    local d = lib.callback.await('ges:active', false)
    if not d then if H.ped then despawn() end H.data = nil return end
    if H.ped and H.data and H.data.id ~= d.id then despawn(true) H.data = d return end
    H.data = d
    if alive() then
        GES.applyStats(H.ped, d)
        SetPedPromptName(H.ped, d.name)
        if H.blip and DoesBlipExist(H.blip) then Citizen.InvokeNative(0x9CB1A1623062F402, H.blip, d.name) end
        Entity(H.ped).state:set('gesH', { id = d.id, name = d.name, cid = GES.cid }, true)
    end
end)
GES.onBoot = function(d) H.data = d.active end

-- ferido · cavalgada (laço e ferradura)
CreateThread(function()
    while true do
        Wait(1000)
        if H.ped then
            if not DoesEntityExist(H.ped) then
                H.ped = nil
                if H.blip and DoesBlipExist(H.blip) then RemoveBlip(H.blip) end
            elseif IsEntityDead(H.ped) then
                if not H.deadSent and H.data then
                    H.deadSent = true
                    GES.notify(GES.T('horse_hurt'), 'error')
                    lib.callback.await('ges:died', false, H.data.id)
                    H.data.dead = true
                    local ped = H.ped
                    -- fica caído um tempo (dá para reanimar ali mesmo); depois some e vai para o estábulo
                    SetTimeout((Config.Horse.DeadKeepSec or 300) * 1000, function() if H.ped == ped and DoesEntityExist(ped) and IsEntityDead(ped) then despawn() end end)
                end
            else
                local p = GetEntityCoords(H.ped)
                -- chegou perto: para de andar atrás do jogador (para dar para montar)
                if H.coming and (GetGameTimer() > H.coming or #(p - GetEntityCoords(PlayerPedId())) < 4.0) then
                    H.coming = nil
                    if not IsPedOnMount(PlayerPedId()) then ClearPedTasks(H.ped) end
                end
                if GES.ridingMine() and H.last then H.meters = H.meters + #(p - H.last) end
                H.last = p
                H.sent = H.sent + 1
                if H.sent >= 30 and H.meters > 20 and H.data then
                    local m = H.meters
                    H.sent, H.meters = 0, 0
                    local r = lib.callback.await('ges:ride', false, H.data.id, m)
                    if r and r.horse then
                        H.data = r.horse
                        if r.changed then GES.applyStats(H.ped, r.horse) end
                    end
                end
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- cuidados
-- ---------------------------------------------------------------------------
local function face(ped, ent)
    local c = GetEntityCoords(ent)
    TaskTurnPedToFaceCoord(ped, c.x, c.y, c.z, 700)
    Wait(700)
end
function GES.brush()
    if not alive() or GES.busy then return end
    local r = lib.callback.await('ges:brush', false, H.data.id)
    if not r then return end
    GES.busy = true
    local me = PlayerPedId()
    face(me, H.ped)
    Citizen.InvokeNative(0xCD181A959CFDD7F4, me, H.ped, joaat('INTERACTION_BRUSH'), 0, 0)
    Wait(5200)
    Citizen.InvokeNative(0xE3144B932DFDFF65, H.ped, 0.0, -1, 1, 1)
    Citizen.InvokeNative(0xD8544F6260F5F01E, H.ped, 10)
    Citizen.InvokeNative(0x5DA12E025D47D4E5, H.ped, 16, 0)
    if r.horse then H.data = r.horse end
    GES.busy = false
end
local function feedItem()
    for _, k in ipairs({ 'horsemeal', 'haysnack', 'horse_apple', 'horse_carrot' }) do if Config.Horse.Feed[k] and GES.has(k) then return k end end
    for k in pairs(Config.Horse.Feed) do if GES.has(k) then return k end end
end
function GES.feed(item)
    if not alive() or GES.busy then return end
    item = item or feedItem()
    if not item then GES.notify(GES.T('no_item', GES.en() and 'horse food' or 'comida de cavalo'), 'error') return end
    local r = lib.callback.await('ges:feed', false, H.data.id, item)
    if not r then return end
    GES.busy = true
    local me = PlayerPedId()
    face(me, H.ped)
    Citizen.InvokeNative(0xCD181A959CFDD7F4, me, H.ped, -224471938, 0, 0)
    Wait(4200)
    local hp = tonumber(Citizen.InvokeNative(0x36731AC041289BB1, H.ped, 0)) or 0
    local st = tonumber(Citizen.InvokeNative(0x36731AC041289BB1, H.ped, 1)) or 0
    Citizen.InvokeNative(0xC6258F41D86676E0, H.ped, 0, math.min(100, hp + (r.health or 0)))
    Citizen.InvokeNative(0xC6258F41D86676E0, H.ped, 1, math.min(100, st + (r.stamina or 0)))
    if r.boost then Citizen.InvokeNative(0xF6A7C08DF2E28B28, H.ped, 1, 500.0) end
    if r.horse then H.data = r.horse end
    GES.busy = false
end
-- reanimar: levanta o MESMO cavalo caído (sela, alforje e tudo). Se ele já sumiu, aparece do seu lado.
function GES.reviveHere()
    if not H.data or GES.busy then return end
    local ped = H.ped
    local onGround = ped and DoesEntityExist(ped) and IsEntityDead(ped)
    if not onGround and not H.data.dead then return end
    if onGround and #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(ped)) > 4.0 then GES.notify(GES.T('far'), 'error') return end
    if not lib.callback.await('ges:reviveItem', false, H.data.id) then return end
    GES.busy = true
    local me = PlayerPedId()
    if onGround then local c = GetEntityCoords(ped) TaskTurnPedToFaceCoord(me, c.x, c.y, c.z, 600) Wait(600) end
    TaskStartScenarioInPlace(me, joaat('WORLD_HUMAN_CROUCH_INSPECT'), 3000, true, false, false, false)
    Wait(3000)
    ClearPedTasks(me)
    local d = lib.callback.await('ges:active', false)
    if d and d.id == H.data.id then
        H.data = d
        if onGround and DoesEntityExist(ped) then
            Citizen.InvokeNative(0x71BC8E838B9C6035, ped)          -- ressuscita
            Citizen.InvokeNative(0x8D8ACD8388CD99CE, ped)          -- tira do estado de ferido
            SetEntityHealth(ped, GetEntityMaxHealth(ped))
            ClearPedTasksImmediately(ped)
            own(ped, d)
            H.deadSent, H.last = false, GetEntityCoords(ped)
            Wait(400)
            if IsEntityDead(ped) then despawn() spawn(d, true) end   -- o jogo não deixou: cria de novo do lado (mesmo cavalo, mesma aparência)
        else
            spawn(d, true)
        end
    end
    GES.busy = false
end

-- morreu de velhice (o servidor apagou): cai, e depois some
RegisterNetEvent('ges:oldDeath', function(id)
    if not H.data or H.data.id ~= id then return end
    H.data = nil
    local ped = H.ped
    if ped and DoesEntityExist(ped) and not IsEntityDead(ped) then
        if GES.ridingMine() then TaskDismountAnimal(PlayerPedId(), 0, 0, 0, 0, 0) Wait(1500) end
        H.deadSent = true
        SetEntityHealth(ped, 0)
        SetTimeout(12000, function() if H.ped == ped then despawn() end end)
    elseif ped then despawn() end
end)

-- montou no próprio cavalo sem sela (ex.: outro script): desce
CreateThread(function()
    while true do
        Wait(700)
        if Config.Tack.Enabled and Config.Tack.RequireSaddle and H.data and not (H.data.tack or {}).saddles and GES.ridingMine() then
            TaskDismountAnimal(PlayerPedId(), 0, 0, 0, 0, 0)
            GES.notify(GES.T('no_saddle', H.data.name), 'error')
            Wait(3000)
        end
    end
end)

-- E: montar. Reforço do E do jogo (se ele não montar sozinho, o script monta)
CreateThread(function()
    while true do
        local sleep = 400
        local me = PlayerPedId()
        if not GES.uiOpen and not GES.busy and not IsPedOnMount(me) and not IsPedInAnyVehicle(me, false) and not IsEntityDead(me) then
            local pc = GetEntityCoords(me)
            local tgt
            if alive() and #(pc - GetEntityCoords(H.ped)) < 2.8 then tgt = H.ped end
            local bare = tgt and tgt == H.ped and Config.Tack.Enabled and Config.Tack.RequireSaddle and H.data and not (H.data.tack or {}).saddles
            if bare then
                DisableControlAction(0, Config.Keys.Mount, true)         -- sem sela não monta
                if IsDisabledControlJustPressed(0, Config.Keys.Mount) then GES.notify(GES.T('no_saddle', H.data.name), 'error') Wait(800) end
                tgt = nil
                sleep = 0
            end
            if not tgt and GES.wildMountable then tgt = GES.wildMountable(pc) end
            if tgt then
                sleep = 0
                if IsControlJustPressed(0, Config.Keys.Mount) or IsDisabledControlJustPressed(0, Config.Keys.Mount) then
                    local t0 = GetGameTimer()
                    while GetGameTimer() - t0 < 450 do Wait(50) if IsPedOnMount(PlayerPedId()) then break end end
                    me = PlayerPedId()
                    if not IsPedOnMount(me) and DoesEntityExist(tgt) and not IsEntityDead(tgt) then
                        if tgt == H.ped then H.coming = nil ClearPedTasks(tgt) end
                        TaskMountAnimal(me, tgt, 10000, -1, 1.0, 1, 0, 0)
                        Wait(1500)
                    end
                end
            end
        end
        Wait(sleep)
    end
end)
function GES.horseCard()
    local d = lib.callback.await('ges:active', false)
    if d then GES.open('horse', { horse = d, maxRank = Config.MaxRank, rarity = Config.Rarity }) end
end

RegisterNetEvent('ges:useItem', function(kind, item)
    if kind == 'revive' then GES.reviveHere() return end
    local near = H.ped and DoesEntityExist(H.ped) and #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(H.ped)) < 4.0
    if not near then GES.notify(GES.en() and 'Get close to your horse.' or 'Chegue perto do seu cavalo.', 'error') return end
    if kind == 'feed' then GES.feed(item) elseif kind == 'brush' then GES.brush() elseif kind == 'revive' then GES.reviveHere() end
end)

RegisterNUICallback('horseStash', function(_, cb) cb('ok') GES.close() if H.data then lib.callback.await('ges:stash', false, 'horse', H.data.id) end end)

-- ALT no cavalo
GES.provide(function()
    if not H.ped or not DoesEntityExist(H.ped) or not H.data then return end
    local me = PlayerPedId()
    if IsPedOnMount(me) then return end
    local d = #(GetEntityCoords(me) - GetEntityCoords(H.ped))
    if d > 2.6 then return end
    local en = GES.en()
    if IsEntityDead(H.ped) then
        return d, H.data.name, { { (en and 'Revive' or 'Reanimar') .. (GES.has(Config.Horse.ReviverItem) and '' or (en and ' (needs reviver)' or ' (precisa de reanimador)')), GES.reviveHere } }
    end
    local opts = {
        { en and 'Saddlebag' or 'Alforje', function() lib.callback.await('ges:stash', false, 'horse', H.data.id) end },
        { en and 'Brush' or 'Escovar', GES.brush },
        { en and 'Feed' or 'Alimentar', function() GES.feed() end },
        { en and 'Horse card' or 'Ficha do cavalo', GES.horseCard },
        { en and 'Send away' or 'Mandar embora', function() despawn(true) end },
    }
    return d + 0.2, ('%s · %s %d'):format(H.data.name, en and 'bond' or 'laço', H.data.bond or 1), opts
end)

-- no estábulo: guardar o cavalo que está por perto
GES.storeOption = function()
    if not alive() then return end
    local p = GES.nearest('estabulo', 3.0)
    if not p then return end
    if #(GetEntityCoords(H.ped) - vector3(p.x, p.y, p.z)) > 40.0 then return end
    return { GES.en() and 'Store my horse' or 'Guardar meu cavalo', function()
        if GES.ridingMine() then TaskDismountAnimal(PlayerPedId(), 0, 0, 0, 0, 0) Wait(1500) end
        despawn()
        GES.notify(GES.T('stored'), 'success')
    end }
end
