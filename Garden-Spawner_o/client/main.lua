-- ============================================================================
--  Garden Spawner · abrir / fechar e laço principal
-- ============================================================================
local U, S, E, H, C = GS.U, GS.S, GS.E, GS.H, GS.C

local lastDbSend, lastSelSend, lastBackup = 0, 0, 0

local function autoBackup(reason)
    if GS.count() == 0 or not S.dirty then return end
    if S.guest and not (S.guestRules or {}).Save then return end     -- convidado não salva backup
    lastBackup = GetGameTimer()
    GS.server('backup', { name = S.projectName ~= '' and S.projectName or 'sem nome', reason = reason, data = E.serialize() }, function() end)
end

local function scaleOf(rec)
    local y = rec and rec.ymap
    if not y then return 1.0, 1.0 end
    return tonumber(y.scaleXY) or 1.0, tonumber(y.scaleZ) or 1.0
end

local function drawWorld()
    -- caixas da seleção
    local n = 0
    for _, uid in ipairs(S.sel) do
        local ent = E.handle(uid)
        if ent and S.db[uid] and S.db[uid].kind ~= 'pickup' and DoesEntityExist(ent) then
            if uid == S.active then U.drawBox(ent, 95, 208, 236, 255) else U.drawBox(ent, 43, 181, 216, 200) end
            n = n + 1
            if n >= Config.MaxSelectionBoxes then break end
        end
    end
    -- tamanho final (escala do YMAP): caixa laranja nos objetos com escala diferente de 1
    local sc = 0
    for _, uid in ipairs(S.order) do
        local rec = S.db[uid]
        if rec and rec.ymap and rec.kind == 'object' then
            local sxy, sz = scaleOf(rec)
            if sxy ~= 1.0 or sz ~= 1.0 then
                local ent = E.handle(uid)
                if ent and DoesEntityExist(ent) and #(GetEntityCoords(ent) - S.camPos) < 120.0 then
                    U.drawBox(ent, 242, 150, 50, S.selSet[uid] and 255 or 150, sxy, sz)
                    sc = sc + 1
                    if sc >= 60 then break end
                end
            end
        end
    end
    -- caixa embaixo do mouse
    if S.tool ~= 'place' and S.hoverEnt ~= 0 and DoesEntityExist(S.hoverEnt) then
        local uid = S.byHandle[S.hoverEnt]
        if not (uid and S.selSet[uid]) then
            if uid then U.drawBox(S.hoverEnt, 255, 255, 255, 140)
            elseif S.tool == 'eyedrop' then U.drawBox(S.hoverEnt, 243, 180, 75, 200)
            elseif S.tool == 'grab' then U.drawBox(S.hoverEnt, 63, 191, 127, 230)
            elseif S.tool == 'wcopy' then U.drawBox(S.hoverEnt, 95, 208, 236, 230) end
        end
    end
    if S.eyedrop and S.eyedrop ~= 0 and DoesEntityExist(S.eyedrop) and S.tool == 'eyedrop' then
        U.drawBox(S.eyedrop, 243, 180, 75, 255)
    end
    GS.drawMeasure()
    GS.drawFill()
    -- rótulos
    if S.showLabels then
        local count = 0
        for _, uid in ipairs(S.order) do
            local rec, ent = S.db[uid], E.handle(uid)
            if ent and rec.kind ~= 'pickup' and DoesEntityExist(ent) then
                local p = GetEntityCoords(ent)
                if #(p - S.camPos) < Config.LabelDistance then
                    U.drawText3d(p + vector3(0.0, 0.0, 0.3), ('#%d %s'):format(uid, rec.name or tostring(rec.model)), 0.28)
                    count = count + 1
                    if count > 60 then break end
                end
            end
        end
    end
end

local function loop()
    CreateThread(function()
        while S.open do
            local dt = GetFrameTime()
            DisableAllControlActions(0)
            EnableControlAction(0, 0x4BC9DABB, true) -- voz (push to talk) continua funcionando
            C.update(dt)
            GS.updateCursorHit()
            GS.updatePlace()
            GS.updatePreview(dt)
            drawWorld()
            if GS.drawTeam then GS.drawTeam() end

            local now = GetGameTimer()
            if GS.dirtyDb and now - lastDbSend > 150 then lastDbSend = now; GS.sendDb() end
            if GS.dirtySel and now - lastSelSend > 80 then lastSelSend = now; GS.sendSel() end
            GS.sendFrame()
            if GS.teamTick then GS.teamTick(now) end

            if S.dirty and now - lastBackup > 5 * 60 * 1000 then autoBackup('auto') end
            Wait(0)
        end
    end)
end

function GS.openEditor(info)
    if S.open then return end
    info = info or {}
    S.open = true
    LocalPlayer.state:set('gardenHideHud', true, false)
    S.allowed = true
    S.noLimit = info.noLimit and true or false
    S.guest = info.guest and true or false
    S.guestRules = info.guestRules or {}
    S.perms = info.perms or {}
    S.me = info.me
    C.create()
    FreezeEntityPosition(PlayerPedId(), true)
    SetNuiFocus(true, true)
    GS.send({
        a = 'open', lang = Config.Language, storage = info.storage, speeds = Config.Camera.Speeds,
        speed = S.speedIndex, fov = S.fov, openKey = Config.OpenKey, resource = GetCurrentResourceName(),
        snap = S.snap, place = { align = S.place.align, wall = S.place.wall, randomYaw = S.place.randomYaw },
        labels = S.showLabels,
        perms = S.perms, me = S.me, guest = S.guest,
        live = (Config.Live or {}).Enabled ~= false,
    })
    GS.sendDb()
    GS.sendSel()
    GS.sendHistory()
    lastBackup = GetGameTimer()
    loop()
end

function GS.close()
    if not S.open then return end
    if S.gizmo then GS.gizmoCancel() end
    GS.setPlace(nil)
    GS.previewStop()
    GS.fillClear()
    S.tool = 'select'
    S.open = false
    LocalPlayer.state:set('gardenHideHud', false, false)
    C.destroy()
    FreezeEntityPosition(PlayerPedId(), false)
    SetNuiFocus(false, false)
    GS.send({ a = 'close' })
    if GS.presenceClose then GS.presenceClose() end
    autoBackup('close')
end

local function toggle()
    if S.open then GS.close() return end
    TriggerServerEvent('gspawner:open')
end

RegisterNetEvent('gspawner:open', function(info) GS.openEditor(info) end)
RegisterNetEvent('gspawner:denied', function()
    TriggerEvent('chat:addMessage', { args = { 'Garden Spawner', 'Sem permissão.' } })
    print('^1[Garden Spawner] sem permissão (ACE ' .. Config.Ace .. ')^0')
end)

RegisterCommand(Config.Command, toggle, false)
for _, c in ipairs(Config.AliasCommands or {}) do RegisterCommand(c, toggle, false) end
if Config.OpenKey and Config.OpenKey ~= '' and type(RegisterKeyMapping) == 'function' then
    RegisterKeyMapping(Config.Command, 'Garden Spawner', 'keyboard', Config.OpenKey)
end
TriggerEvent('chat:addSuggestion', '/' .. Config.Command, 'Abrir/fechar o Garden Spawner', {})

-- Tecla Delete (controle do jogo) também abre
if Config.ToggleControl and Config.ToggleControl ~= '' then
    local ctrl = GetHashKey(Config.ToggleControl)
    CreateThread(function()
        while true do
            if not S.open and IsControlJustReleased(0, ctrl) then toggle() end
            Wait(0)
        end
    end)
end

-- Laço lento: objetos do mapa apagados e peds com cenário/animação
CreateThread(function()
    local t = 0
    while true do
        Wait(1500)
        t = t + 1
        if #S.deleted > 0 then E.applyWorldDeletions(250.0) end
        if t % 2 == 0 then
            for uid, rec in pairs(S.db) do
                if rec.kind == 'ped' and rec.ped and (rec.ped.scenario or rec.ped.anim) then
                    local ped = E.handle(uid)
                    if ped and DoesEntityExist(ped) and not IsPedDeadOrDying(ped, true) then
                        local playing
                        if rec.ped.scenario then
                            playing = U.isPedUsingScenarioHash(ped, GetHashKey(rec.ped.scenario))
                        else
                            playing = IsEntityPlayingAnim(ped, rec.ped.anim.dict, rec.ped.anim.name, tonumber(rec.ped.anim.flag) or 1)
                        end
                        if not playing then E.applyPedTasks(uid) end
                    end
                end
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    if S.open then
        LocalPlayer.state:set('gardenHideHud', false, false)
        C.destroy()
        FreezeEntityPosition(PlayerPedId(), false)
        SetNuiFocus(false, false)
    end
    GS.deleteGhosts()
    GS.previewStop()
    GS.fillClear()
    if Config.CleanUpOnStop then
        for uid in pairs(S.db) do
            local ent = E.handle(uid)
            if ent then
                if S.db[uid].kind == 'pickup' then RemovePickup(ent)
                elseif DoesEntityExist(ent) then SetEntityAsMissionEntity(ent, true, true); DeleteEntity(ent) end
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Diagnóstico de modelo: /gspawner_teste nome_do_prop
-- Mostra no F8 se o modelo existe, quanto tempo levou para carregar e se o jogo deixou criar.
-- ---------------------------------------------------------------------------
RegisterCommand((Config.Command or 'gspawner') .. '_teste', function(_, args)
    local name = args[1]
    if not name then print('[Garden Spawner] uso: /' .. (Config.Command or 'gspawner') .. '_teste nome_do_prop') return end
    CreateThread(function()
        local h = U.hash(name)
        local t0 = GetGameTimer()
        print(('[Garden Spawner] teste "%s" hash %d (0x%08X) · IsModelInCdimage=%s · IsModelValid=%s'):format(name, h, h % 0x100000000, tostring(IsModelInCdimage(h)), tostring(IsModelValid(h))))
        local ok = U.loadModel(h)
        print(('[Garden Spawner]   carregou=%s em %d ms %s'):format(tostring(ok), GetGameTimer() - t0, U.lastModelErr and ('(' .. U.lastModelErr .. ')') or ''))
        if not ok then return end
        local p = GetEntityCoords(PlayerPedId()) + vector3(0.0, 0.0, -30.0)
        local net = U.createObject(h, p.x, p.y, p.z, true, false)
        print('[Garden Spawner]   criar em rede: ' .. (net and 'ok' or 'FALHOU'))
        if net then DeleteEntity(net) end
        local loc = U.createObject(h, p.x, p.y, p.z, false, false)
        print('[Garden Spawner]   criar local: ' .. (loc and 'ok' or 'FALHOU'))
        if loc then DeleteEntity(loc) end
        SetModelAsNoLongerNeeded(h)
    end)
end, false)
