-- 29/11: o RedM não tem SetNewWaypoint (dava erro "attempt to call a nil value"): marca a linha do GPS até o ponto
local SetNewWaypoint = SetNewWaypoint or function(x, y, z)
    pcall(function()
        Citizen.InvokeNative(0x6563C0B1E1E6C1CE)                                          -- limpa a rota anterior
        Citizen.InvokeNative(0x3D3D15AF7BCAAF83, joaat('COLOR_WHITE'), true, true)          -- START_GPS_MULTI_ROUTE
        Citizen.InvokeNative(0x64C59DD6834FA942, x + 0.0, y + 0.0, (z or 0.0) + 0.0, false) -- ADD_POINT_TO_GPS_MULTI_ROUTE
        Citizen.InvokeNative(0x4426D65E029A4DC0, true)                                    -- SET_GPS_MULTI_ROUTE_RENDER
    end)
end
-- ============================================================================
--  Garden Ilegal · cliente: contrato em andamento (blips, alvo, luneta,
--  entrega do pacote) e o cartãozinho no canto da tela.
-- ============================================================================
GIL = GIL or {}
GIL.contract = nil
local areaB, pinB, spawnedPed = nil, nil, nil

local function clearBlip()
    if areaB and DoesBlipExist(areaB) then RemoveBlip(areaB) end
    if pinB and DoesBlipExist(pinB) then RemoveBlip(pinB) end
    areaB, pinB = nil, nil
end
local function dist(c)
    if not c or not c.place then return nil end
    return math.floor(#(GetEntityCoords(PlayerPedId()) - vector3(c.place.x, c.place.y, c.place.z)))
end
local function hud()
    local c = GIL.contract
    if not c then SendNUIMessage({ action = 'job', show = false }) return end
    c.dist = c.stage == 'go' and dist(c) or nil
    SendNUIMessage({ action = 'job', show = true, data = c, lang = GIL.lang() })
end
local Sprite = { furto = 'blip_ambient_hitching_post', cofre = 'blip_robbery_home', espionagem = 'blip_ambient_eyewitness', contrabando = 'blip_ambient_delivery' }
-- marca no mapa: área + alfinete com nome + rota no GPS
local function mark(c)
    clearBlip()
    if not c or c.stage ~= 'go' or not c.place then return end
    local en = GIL.lang() == 'en'
    local r = (c.kind == 'contrabando') and 12.0 or ((c.kind == 'cofre') and 40.0 or 70.0)
    areaB = Citizen.InvokeNative(0x45F13B7E0A15C880, -1282792512, c.place.x + 0.0, c.place.y + 0.0, c.place.z + 0.0, r)
    if GetResourceState('Garden-Map') == 'started' then pcall(function() exports['Garden-Map']:AreaTrack(areaB, c.place.x, c.place.y, r, (en and 'Contract: ' or 'Contrato: ') .. (c.title or '')) end) end   -- círculo no mapa de Saint Denis
    pinB = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, c.place.x + 0.0, c.place.y + 0.0, c.place.z + 0.0)
    SetBlipSprite(pinB, joaat(Sprite[c.kind] or 'blip_ambient_hitching_post'), true)
    Citizen.InvokeNative(0x9CB1A1623062F402, pinB, (en and 'Contract: ' or 'Contrato: ') .. (c.title or ''))
    SetNewWaypoint(c.place.x + 0.0, c.place.y + 0.0)
end
GIL.markContract = function() mark(GIL.contract) end
RegisterNUICallback('markContract', function(_, cb) mark(GIL.contract) cb('ok') end)

RegisterNetEvent('gil:contract', function(c)
    local old = GIL.contract
    GIL.contract = c
    if not c then
        clearBlip()
        if spawnedPed and DoesEntityExist(spawnedPed) then SetEntityAsNoLongerNeeded(spawnedPed) end
        spawnedPed = nil
        hud()
        return
    end
    c.localUntil = GetGameTimer() + (c.left or 0) * 1000
    if not old or old.id ~= c.id or old.stage ~= c.stage then
        mark(c)
        local en = GIL.lang() == 'en'
        if c.stage == 'go' then
            GIL.notify((en and 'Marked on the map (GPS on): ' or 'Marcado no mapa (GPS ligado): ') .. (c.place and c.place.region or ''), 'success')
            if c.target then GIL.notify(GIL.T('target_here', c.target.desc), 'info') end
        elseif c.stage == 'deliver' then
            GIL.notify(en and 'Done! Take it to the Informant.' or 'Feito! Leve ao Informante.', 'success')
            -- rota de volta para o Informante mais perto
            local pc, best, bd = GetEntityCoords(PlayerPedId()), nil, 99999.0
            for _, p in pairs(GIL.Points) do
                if p.type == 'contato' then local d = #(pc - vector3(p.x, p.y, p.z)) if d < bd then best, bd = p, d end end
            end
            if best then SetNewWaypoint(best.x, best.y) end
        end
    end
    hud()
end)
CreateThread(function()
    while true do
        Wait(1000)
        if GIL.contract then
            GIL.contract.left = math.max(0, math.floor(((GIL.contract.localUntil or 0) - GetGameTimer()) / 1000))
            hud()
        end
    end
end)

-- ---------------------------------------------------------------------------
-- alvo (furto / espionagem): quem chegar perto primeiro cria a pessoa (em rede)
-- ---------------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(1500)
        local c = GIL.contract
        if c and c.stage == 'go' and (c.kind == 'furto' or c.kind == 'espionagem') and c.target then
            local exists = c.net and NetworkDoesNetworkIdExist(c.net) and DoesEntityExist(NetToPed(c.net))
            local pc = GetEntityCoords(PlayerPedId())
            if not exists and #(pc - vector3(c.place.x, c.place.y, c.place.z)) < 140.0 then
                local h = joaat(c.target.model)
                if not GIL.loadModel(h) then h = joaat(Config.NpcFallback[1]) GIL.loadModel(h) end
                local ped = CreatePed(h, c.place.x, c.place.y, c.place.z, math.random(0, 359) + 0.0, true, true, false, false)
                Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
                SetEntityAsMissionEntity(ped, true, true)
                SetModelAsNoLongerNeeded(h)
                local t = GetGameTimer() + 2500
                while not NetworkGetEntityIsNetworked(ped) and GetGameTimer() < t do NetworkRegisterEntityAsNetworked(ped) Wait(50) end
                local net = NetworkGetNetworkIdFromEntity(ped)
                if lib.callback.await('gil:targetSpawned', false, c.id, net) then
                    spawnedPed = ped
                    if c.kind == 'furto' then
                        TaskWanderInArea(ped, c.place.x, c.place.y, c.place.z, 25.0, 0, 0)
                    else
                        SetBlockingOfNonTemporaryEvents(ped, true)
                        TaskStartScenarioInPlace(ped, joaat(c.target.scenario or 'WORLD_HUMAN_SMOKE'), -1, true, false, false, false)
                    end
                else
                    DeletePed(ped)
                end
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- luneta: câmera com zoom.
--  · Contrato de espionagem: enche olhando o alvo de longe.
--  · Qualquer pessoa (NPC ou jogador) no centro por um tempinho: aparece o
--    que DÁ PRA VER (sexo, idade aparente, cabelo, corpo, arma à mostra,
--    a cavalo). Sem nome. Clique esquerdo anota no caderno.
-- ---------------------------------------------------------------------------
local RichHash = {}
for _, m in ipairs(Config.RichModels or {}) do RichHash[joaat(m)] = true end
local function pedInCenter(me, maxd)
    local best, bs = nil, 0.05
    local pc = GetEntityCoords(me)
    for _, ped in ipairs(GetGamePool('CPed')) do
        if ped ~= me and IsPedHuman(ped) and not IsEntityDead(ped) then
            local p = GetEntityCoords(ped)
            local d = #(pc - p)
            if d < maxd and d > 2.0 then
                local on, sx, sy = GetScreenCoordFromWorldCoord(p.x, p.y, p.z + 0.4)
                if on then
                    local sd = math.sqrt((sx - 0.5) ^ 2 + (sy - 0.5) ^ 2)
                    if sd < bs and HasEntityClearLosToEntity(me, ped, 17) then best, bs = ped, sd end
                end
            end
        end
    end
    return best
end
local function npcLines(ped, en)
    local male = IsPedMale(ped)
    local ok, w = GetCurrentPedWeapon(ped, true, 0, true)
    local armed = ok and w and w ~= 0 and w ~= joaat('WEAPON_UNARMED')
    local l = { male and (en and 'Man' or 'Homem') or (en and 'Woman' or 'Mulher') }
    l[#l + 1] = RichHash[GetEntityModel(ped)] and (en and 'Fine clothes: looks wealthy' or 'Roupa fina: parece ter dinheiro') or (en and 'Simple clothes' or 'Roupa simples')
    l[#l + 1] = armed and (en and 'Weapon in hand' or 'Arma na mão') or (en and 'No visible weapon' or 'Sem arma à vista')
    if IsPedOnMount(ped) then l[#l + 1] = en and 'On horseback' or 'A cavalo' end
    if GetEntitySpeed(ped) > 2.5 then l[#l + 1] = en and 'In a hurry' or 'Com pressa' end
    return l
end

local spying = false
RegisterNetEvent('gil:spyglass', function()
    if spying or GIL.busy or GIL.uiOpen then return end
    if GIL.shaky() then return end
    -- olhar pela luneta cansa: estresse aos poucos enquanto observa
    CreateThread(function()
        Wait(500)
        while spying do Wait(2000) if spying then GIL.stress((Config.Stress or {}).Spy) end end
    end)
    spying = true
    GIL.busy = true
    local me = PlayerPedId()
    GIL.playAnim({ dict = 'mech_inventory@binoculars', name = 'look' }, 31)
    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    local fov = Config.Spy.Fov[1]
    local rot = GetGameplayCamRot(2)
    local prog, near = 0.0, 0.0
    local en = GIL.lang() == 'en'
    RenderScriptCams(true, false, 0, true, true, 0)
    local last = GetGameTimer()
    local look, lookT, info, infoPed = nil, 0.0, nil, nil
    local reqBusy = false
    while spying do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true) -- voz (push to talk) continua funcionando
        local dt = (GetGameTimer() - last) / 1000 last = GetGameTimer()
        local head = GetPedBoneCoords(me, 21030, 0.0, 0.0, 0.0)
        local mx = GetDisabledControlNormal(0, 0xA987235F)
        local my = GetDisabledControlNormal(0, 0xD2047988)
        local sens = fov / 6.0
        rot = vector3(math.max(-60.0, math.min(60.0, rot.x - my * sens)), 0.0, rot.z - mx * sens)
        if IsDisabledControlJustPressed(0, 0xCC1075A7) then fov = math.max(Config.Spy.Fov[2], fov - 4.0) end
        if IsDisabledControlJustPressed(0, 0xFD0F0C2C) then fov = math.min(Config.Spy.Fov[1], fov + 4.0) end
        SetCamCoord(cam, head.x, head.y, head.z + 0.1)
        SetCamRot(cam, rot.x, rot.y, rot.z, 2)
        SetCamFov(cam, fov)
        SetEntityHeading(me, rot.z)
        local keys = en and 'Mouse: look · Wheel: zoom · LMB: note it · RMB: put away' or 'Mouse: olhar · Roda: zoom · Clique esq.: anotar · Clique dir.: guardar'
        -- contrato de espionagem
        local c = GIL.contract
        local target = c and c.kind == 'espionagem' and c.stage == 'go' and c.net and NetworkDoesNetworkIdExist(c.net) and NetToPed(c.net) or nil
        local msg = { action = 'spy', show = true, prog = 0, near = 0, info = keys }
        if target and DoesEntityExist(target) then
            local tp = GetEntityCoords(target)
            local dist = #(GetEntityCoords(me) - tp)
            local onScreen, sx, sy = GetScreenCoordFromWorldCoord(tp.x, tp.y, tp.z + 0.6)
            local centered = onScreen and math.abs(sx - 0.5) < 0.12 and math.abs(sy - 0.5) < 0.16
            local clear = HasEntityClearLosToEntity(me, target, 17)
            if dist < Config.Spy.MinDist then
                near = near + dt
                if near >= Config.Spy.Suspect then
                    lib.callback.await('gil:spyFail', false, c.id)
                    if DoesEntityExist(target) then TaskSmartFleePed(target, me, 80.0, -1, 0, 3.0, 0) end
                    break
                end
            else
                near = math.max(0.0, near - dt)
                if centered and clear and dist <= Config.Spy.MaxDist then prog = prog + dt end
            end
            msg.prog, msg.near, msg.dist, msg.lock, msg.job = prog / Config.Spy.Time, near / Config.Spy.Suspect, math.floor(dist), centered and clear, true
            if prog >= Config.Spy.Time then
                lib.callback.await('gil:spyDone', false, c.id)
                prog = 0
            end
        end
        -- observar quem está no centro
        local ped = pedInCenter(me, Config.Spy.ObserveDist or 120.0)
        if ped ~= look then look, lookT = ped, 0.0 end
        if ped then
            lookT = lookT + dt
            msg.dist = msg.dist or math.floor(#(GetEntityCoords(me) - GetEntityCoords(ped)))
            msg.lock = true
            msg.read = math.min(1.0, lookT / (Config.Spy.ObserveTime or 1.5))
            if lookT >= (Config.Spy.ObserveTime or 1.5) and infoPed ~= ped and not reqBusy then
                infoPed = ped
                if IsPedAPlayer(ped) then
                    reqBusy = true
                    local pid = NetworkGetPlayerIndexFromPed(ped)
                    local sid = pid and GetPlayerServerId(pid)
                    CreateThread(function()
                        local ok, w = GetCurrentPedWeapon(ped, true, 0, true)
                        local r = sid and lib.callback.await('gil:observe', false, sid, { inHand = ok and w ~= 0 and w ~= joaat('WEAPON_UNARMED'), mounted = IsPedOnMount(ped) }) or nil
                        info = r and r.lines or nil
                        reqBusy = false
                    end)
                else
                    info = npcLines(ped, en)
                end
            end
        else
            info, infoPed = nil, nil
        end
        msg.obs = info
        SendNUIMessage(msg)
        if info and IsDisabledControlJustPressed(0, Config.Keys.Place) then
            local where = GIL.regionAt and GIL.regionAt(GetEntityCoords(me)) or ''
            local lines = info
            CreateThread(function() lib.callback.await('gil:obsSave', false, { lines = lines, where = where, who = (lines[1] or '') }) end)
        end
        if IsDisabledControlJustPressed(0, Config.Keys.Cancel) or IsDisabledControlJustPressed(0, 0x156F7119) then break end
    end
    spying = false
    SendNUIMessage({ action = 'spy', show = false })
    RenderScriptCams(false, false, 0, true, true, 0)
    DestroyCam(cam, false)
    ClearPedTasks(me)
    GIL.busy = false
end)

-- ---------------------------------------------------------------------------
-- contrabando: quem tiver o pacote de um ponto entrega lá (ALT)
-- ---------------------------------------------------------------------------
GIL.provide(function()
    local pc = GetEntityCoords(PlayerPedId())
    for id, p in pairs(GIL.Points) do
        if p.type == 'local' then
            local d = #(pc - vector3(p.x, p.y, p.z))
            if d < 3.0 then
                local pk = GIL.itemWith('gil_pacote', function(i) return tonumber(i.point) == id end)
                if pk then
                    local en = GIL.lang() == 'en'
                    return d, GIL.pointLabel(p), { { en and 'Drop the package' or 'Entregar o pacote', function()
                        TaskStartScenarioInPlace(PlayerPedId(), joaat('WORLD_HUMAN_CROUCH_INSPECT'), 1600, true, false, false, false)
                        Wait(1600) ClearPedTasks(PlayerPedId())
                        lib.callback.await('gil:dropPackage', false, id)
                    end } }
                end
            end
        end
    end
end)
