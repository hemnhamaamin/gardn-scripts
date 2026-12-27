-- ============================================================================
--  Garden-Sono · cliente: achar cama perto (ALT), deitar, tela escura, efeitos do sono
-- ============================================================================
local PID = 'gardensono'
local Lang = Config.Language
local function T(k, ...) return SonoT(Lang, k, ...) end
local function notify(msg, kind) lib.notify({ description = msg, type = kind or 'inform', duration = 6000 }) end

local BedHash, Extra = {}, { models = {}, points = {} }
for _, m in ipairs(Config.Beds) do BedHash[#BedHash + 1] = joaat(m) end

local near, sleeping = nil, false   -- near = { obj?, pos, h, ground }

RegisterNetEvent('gardensono:beds', function(d) if type(d) == 'table' then Extra = { models = d.models or {}, points = d.points or {} } end end)
RegisterNetEvent('gardensono:sync', function(key, value) if key then LocalPlayer.state:set(key, value, false) end end)
CreateThread(function()
    Wait(2500)
    local d = lib.callback.await('gardensono:beds', false)
    if type(d) == 'table' then Extra = { models = d.models or {}, points = d.points or {} } end
    TriggerServerEvent('gardensono:ready')
end)
AddEventHandler('RSGCore:Client:OnPlayerLoaded', function() TriggerServerEvent('gardensono:ready') end)

local function sono() return tonumber(LocalPlayer.state.sono) or 100 end

-- ------------------------------------------------------------------ cama mais perto
local function findBed(pos)
    local best, bd = nil, Config.BedDist
    local function try(hash)
        local o = GetClosestObjectOfType(pos.x, pos.y, pos.z, Config.BedDist, hash, false, false, false)
        if o and o ~= 0 then
            local d = #(pos - GetEntityCoords(o))
            if d <= bd then best, bd = o, d end
        end
    end
    for _, h in ipairs(BedHash) do try(h) end
    for _, m in ipairs(Extra.models) do try(m.hash) end
    if best then
        local o = Config.BedOffset
        return { obj = best, pos = GetOffsetFromEntityInWorldCoords(best, o[1], o[2], o[3]), h = (GetEntityHeading(best) + o[4]) % 360.0 }
    end
    for _, p in ipairs(Extra.points) do
        if #(pos - vector3(p.x, p.y, p.z)) <= Config.BedDist then
            return { pos = vector3(p.x, p.y, p.z), h = p.h or 0.0, ground = true, label = p.label }
        end
    end
end

local function setPrompt(b)
    if b then
        TriggerEvent('garden-ui:prompts', PID, { title = (b.label and b.label ~= '') and b.label or (b.ground and T('ground') or T('bed')), alt = true,
            items = { { key = 'ALT', label = T('nap'), act = 'nap' }, { key = 'ALT', label = T('night'), act = 'night' } } })
    else
        TriggerEvent('garden-ui:prompts', PID, nil)
    end
end

CreateThread(function()
    local had = false
    while true do
        local wait = 700
        local ped = PlayerPedId()
        if not sleeping and not IsEntityDead(ped) and not IsPedInAnyVehicle(ped, false) and not IsPedOnMount(ped) then
            local b = findBed(GetEntityCoords(ped))
            near = b
            if (b ~= nil) ~= had then had = b ~= nil setPrompt(b) end
            if b then wait = 400 end
        elseif had then
            had = false near = nil setPrompt(nil)
        end
        Wait(wait)
    end
end)

-- ------------------------------------------------------------------ deitar e dormir
local function lie(ped, b)
    local hash = joaat(b.ground and Config.GroundScenario or Config.Scenario)
    ClearPedTasksImmediately(ped)
    TaskStartScenarioAtPosition(ped, hash, b.pos.x, b.pos.y, b.pos.z, b.h, -1, false, true, '', -1.0, false)
    local t = GetGameTimer() + 1200
    while GetGameTimer() < t and not IsPedUsingAnyScenario(ped) do Wait(50) end
    if IsPedUsingAnyScenario(ped) then return true end
    SetEntityCoords(ped, b.pos.x, b.pos.y, b.pos.z, false, false, false, false)
    SetEntityHeading(ped, b.h)
    Wait(0)
    TaskStartScenarioInPlace(ped, hash, -1, true, false, false, false)
    return true
end

-- levanta da cama com a animação de saída do cenário (ClearPedTasks normal, não o "Immediately")
local function wake(ped)
    if not IsPedUsingAnyScenario(ped) then return end
    ClearPedTasks(ped)
    local t = GetGameTimer() + 9000
    while GetGameTimer() < t and IsPedUsingAnyScenario(ped) do Wait(100) end
    if IsPedUsingAnyScenario(ped) then ClearPedTasksImmediately(ped) end   -- travou: solta na marra
end

local function sleep(kind)
    if sleeping or not near then return end
    local ok, msg = lib.callback.await('gardensono:canSleep', false, kind)
    if not ok then if msg then notify(msg, 'error') end return end
    sleeping = true
    setPrompt(nil)
    local ped = PlayerPedId()
    local b = near
    lie(ped, b)
    Wait(2500)
    -- cutscene: céu estrelado P&B com frases de sonho ou pesadelo (html/index.html)
    local secs = (kind == 'night' and Config.Night.secs or Config.Nap.secs)
    -- efeito nativo do jogo: timelapse do céu estrelado (o mesmo de dormir no acampamento)
    local D = Config.Dream or {}
    local fx = (D.fx or {})[kind] or 'skytl_0000_01clear'
    AnimpostfxPlay(fx)
    SendNUIMessage({ action = 'sleepShow', lang = Lang, kind = kind, every = D.every or 5, nightmareChance = D.nightmare or 0.3 })
    -- o timelapse tem duração própria e acaba antes do sono: religa sempre que terminar
    local loopFx = (D.fxLoop or {})[kind] or fx       -- versão _nofade: emenda sem piscar
    local cur = fx
    local untilT = GetGameTimer() + secs * 1000
    while GetGameTimer() < untilT do
        if not AnimpostfxIsRunning(cur) then cur = loopFx AnimpostfxPlay(cur) end
        Wait(200)
    end
    local c = GetEntityCoords(ped)
    local done, m = lib.callback.await('gardensono:slept', false, kind, { x = c.x, y = c.y, z = c.z })
    SendNUIMessage({ action = 'sleepHide' })
    Wait(1000)
    AnimpostfxStop(fx) AnimpostfxStop(loopFx)
    notify(T(kind == 'night' and 'later_night' or 'later_nap'))
    Wait(800)
    if done and m then notify(m, 'success') end
    Wait(800)
    wake(ped)          -- terminou: levanta da cama sozinho
    sleeping = false
end

AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= PID then return end
    if act == 'nap' or act == 'night' then CreateThread(function() sleep(act) end) end
end)

-- ------------------------------------------------------------------ café / tônico / charuto (outros scripts consomem, aqui só avisa o servidor)
local function used(name) if type(name) == 'string' and Config.Buffs[name] then TriggerServerEvent('gardensono:used', name) end end
RegisterNetEvent('gcz:consume', function(name) used(name) end)          -- Garden-Cozinha
RegisterNetEvent('garden-itens:use', function(name) used(name) end)     -- Garden-Itens
AddEventHandler('gardensono:used', function(name) used(name) end)          -- qualquer script: TriggerEvent('gardensono:used', 'cafe')

-- café do próprio Sono: animação de beber
RegisterNetEvent('gardensono:drink', function()
    local ped = PlayerPedId()
    local c = Config.Coffee or {}
    TaskStartScenarioInPlace(ped, joaat(c.scenario or 'WORLD_HUMAN_COFFEE_DRINK'), (c.secs or 6) * 1000, true, false, false, false)
    TriggerServerEvent('gardenhumor:event', 'drink')
end)

-- ------------------------------------------------------------------ efeitos do sono baixo
local function blink(ms)
    DoScreenFadeOut(220)
    Wait(ms or 380)
    DoScreenFadeIn(420)
end
CreateThread(function()
    local lastWarn, lastBlink, lastMicro, lastHurt = 0, 0, 0, 0
    while true do
        Wait(1000)
        local ped = PlayerPedId()
        if LocalPlayer.state.isLoggedIn ~= false and not sleeping and not IsEntityDead(ped) and not LocalPlayer.state.sonoBuff then
            local v, now = sono(), GetGameTimer()
            if v <= Config.Warn and now - lastWarn > Config.WarnEvery * 60000 then
                lastWarn = now
                notify(v <= Config.Micro and T('heavy') or T('warn'), 'warning')
            end
            if v <= Config.Blink and v > Config.Micro and now - lastBlink > math.random(70, 130) * 1000 then
                lastBlink = now blink(350)
            end
            if v <= Config.Micro and now - lastMicro > math.random(45, 90) * 1000 then
                lastMicro = now
                notify(T('heavy'), 'warning')
                blink(math.random(1000, 1800))
            end
            if v <= 0 and now - lastHurt > Config.Zero.every * 1000 then
                lastHurt = now
                notify(T('zero'), 'error')
                SetEntityHealth(ped, math.max(1, GetEntityHealth(ped) - Config.Zero.damage * 6))
            end
        end
    end
end)

-- ------------------------------------------------------------------ painel da staff (marcar camas)
local function aimHit()
    local cam = GetGameplayCamCoord()
    local r = GetGameplayCamRot(2)
    local x, z = math.rad(r.x), math.rad(r.z)
    local dir = vector3(-math.sin(z) * math.abs(math.cos(x)), math.cos(z) * math.abs(math.cos(x)), math.sin(x))
    local to = cam + dir * 12.0
    local ray = StartShapeTestRay(cam.x, cam.y, cam.z, to.x, to.y, to.z, 16, PlayerPedId(), 0)
    local _, hit, _, _, ent = GetShapeTestResult(ray)
    local t = GetGameTimer() + 400
    while hit == nil and GetGameTimer() < t do Wait(0) _, hit, _, _, ent = GetShapeTestResult(ray) end
    if hit == 1 and ent and ent ~= 0 and DoesEntityExist(ent) and GetEntityType(ent) == 3 then return ent end
end

local function openAdmin()
    if not lib.callback.await('gardensono:isStaff', false) then notify(T('noperm'), 'error') return end
    local opts = {
        { title = T('a_look'), description = T('a_look_d'), icon = 'bed', onSelect = function()
            local e = aimHit()
            if not e then notify(T('a_nohit'), 'error') return end
            local m = GetEntityModel(e)
            local ok, msg = lib.callback.await('gardensono:addModel', false, m, ('0x%08X'):format(m % 0x100000000))
            if msg then notify(msg, ok and 'success' or 'error') end
        end },
        { title = T('a_here'), description = T('a_here_d'), icon = 'location-dot', onSelect = function()
            local r = lib.inputDialog(T('a_here'), { { type = 'input', label = T('a_pname'), default = '' } })
            if not r then return end
            local ped = PlayerPedId()
            local c = GetEntityCoords(ped)
            local ok, msg = lib.callback.await('gardensono:addPoint', false, r[1], { x = c.x, y = c.y, z = c.z, h = GetEntityHeading(ped) })
            if msg then notify(msg, ok and 'success' or 'error') end
        end },
    }
    opts[#opts + 1] = { title = T('a_models'), disabled = true }
    if #Extra.models == 0 then opts[#opts + 1] = { title = '  ' .. T('a_none'), disabled = true } end
    for _, m in ipairs(Extra.models) do
        opts[#opts + 1] = { title = '  ' .. tostring(m.name), description = T('a_del'), icon = 'trash', onSelect = function()
            local ok, msg = lib.callback.await('gardensono:del', false, 'model', m.hash)
            if msg then notify(msg, ok and 'success' or 'error') end
        end }
    end
    opts[#opts + 1] = { title = T('a_points'), disabled = true }
    if #Extra.points == 0 then opts[#opts + 1] = { title = '  ' .. T('a_none'), disabled = true } end
    local pos = GetEntityCoords(PlayerPedId())
    for _, p in ipairs(Extra.points) do
        opts[#opts + 1] = { title = ('  %s'):format((p.label ~= '' and p.label) or ('#' .. p.id)),
            description = ('%.0f m · %s'):format(#(pos - vector3(p.x, p.y, p.z)), T('a_del')), icon = 'trash', onSelect = function()
            local ok, msg = lib.callback.await('gardensono:del', false, 'point', p.id)
            if msg then notify(msg, ok and 'success' or 'error') end
        end }
    end
    lib.registerContext({ id = 'gardensono_admin', title = T('a_title'), options = opts })
    lib.showContext('gardensono_admin')
end

-- ------------------------------------------------------------------ comandos
RegisterCommand(Config.Commands.status, function()
    notify(T('status', sono(), LocalPlayer.state.sonoBuff and T('status_buff') or ''))
end, false)
RegisterCommand(Config.Commands.admin, function() openAdmin() end, false)
RegisterCommand(Config.Commands.set, function(_, args)
    local ok, msg = lib.callback.await('gardensono:set', false, tonumber(args[1]) or 100)
    if msg then notify(msg, ok and 'success' or 'error') end
end, false)
-- testar efeitos de tela nativos: /sono_fx skytl_0000_01clear (toca 8 s e para)
RegisterCommand('sono_fx', function(_, args)
    local fx = args[1] or ((Config.Dream or {}).fx or {}).night or 'skytl_0000_01clear'
    AnimpostfxPlay(fx)
    notify('FX: ' .. fx, 'inform')
    SetTimeout(8000, function() AnimpostfxStop(fx) end)
end, false)
RegisterCommand(Config.Commands.lang, function()
    Lang = Lang == 'pt' and 'en' or 'pt'
    TriggerServerEvent('gardensono:lang', Lang)
    notify(T('lang', Lang:upper()), 'success')
end, false)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    TriggerEvent('garden-ui:prompts', PID, nil)
    if sleeping then
        DoScreenFadeIn(0)
        for _, f in pairs((Config.Dream or {}).fx or {}) do AnimpostfxStop(f) end
        for _, f in pairs((Config.Dream or {}).fxLoop or {}) do AnimpostfxStop(f) end
    end
end)
