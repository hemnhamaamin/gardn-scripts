-- ============================================================================
--  Garden Foto · cliente (visual, mundo, personagem, luz, foto)
--   client (look, world, character, lights, shutter)
--   Filtros nativos do Modo Foto (animpostfx) + gradação (timecycle), profundidade de campo,
--   bordas de cinema desenhadas no próprio jogo, hora e clima só para você, esconder personagens,
--   poses, expressões, olhar para a câmera, luzes de estúdio e o clique da foto.
-- ============================================================================
local L = { filter = nil, grade = nil, posed = false, scenario = false, lookT = 0, wTick = 0 }
local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
local function hexRGB(h)
    h = tostring(h or '#000000'):gsub('#', '')
    if #h ~= 6 then return 0, 0, 0 end
    return tonumber(h:sub(1, 2), 16) or 0, tonumber(h:sub(3, 4), 16) or 0, tonumber(h:sub(5, 6), 16) or 0
end
local function loadDict(d)
    if not d or d == '' or not DoesAnimDictExist(d) then return false end
    RequestAnimDict(d)
    local t = GetGameTimer() + 3000
    while not HasAnimDictLoaded(d) and GetGameTimer() < t do Wait(10) end
    return HasAnimDictLoaded(d)
end

-- --------------------------------------------------------------------------
-- filtro (animpostfx) e gradação (timecycle) / filter & grade
-- --------------------------------------------------------------------------
local function applyFilter()
    local id, s = GFO.st.filter, clamp(GFO.st.filterStr, 0.0, 1.0)
    if L.filter and L.filter ~= id then AnimpostfxStop(L.filter) L.filter = nil end
    if id and id ~= 'none' and GFO.on then
        if L.filter ~= id then AnimpostfxPlay(id) L.filter = id end
        pcall(Citizen.InvokeNative, 0xCAB4DD2D5B2B7246, id, s + 0.0)
    end
end
local function applyGrade()
    local id, s = GFO.st.grade, clamp(GFO.st.gradeStr, 0.0, 1.0)
    if id == 'none' or not GFO.on then
        if L.grade then ClearTimecycleModifier() L.grade = nil end
        return
    end
    if L.grade ~= id then SetTimecycleModifier(id) L.grade = id end
    SetTimecycleModifierStrength(s + 0.0)
end

-- --------------------------------------------------------------------------
-- mundo: hora e clima só para você / world: local time & weather
-- --------------------------------------------------------------------------
local function syncEvents(on)
    -- pausa/volta a sincronização de clima dos scripts mais usados / pause common weather syncs
    if on then
        TriggerEvent('rsg-weathersync:client:EnableSync')
        TriggerEvent('weathersync:setSyncEnabled', true)
        TriggerEvent('vSync:toggle', true)
    else
        TriggerEvent('rsg-weathersync:client:DisableSync')
        TriggerEvent('weathersync:setSyncEnabled', false)
        TriggerEvent('vSync:toggle', false)
    end
end
local function applyTime()
    local st = GFO.st
    if st.timeOn and GFO.on then
        Citizen.InvokeNative(0x669E223E64B1903C, math.floor(st.hour), math.floor(st.minute), 0, 0, true)
        L.time = true
    elseif L.time then
        Citizen.InvokeNative(0xD972DF67326F966E)
        L.time = false
    end
end
local function applyWeather()
    local st = GFO.st
    if st.weatherOn and GFO.on then
        local h = joaat(st.weather)
        Citizen.InvokeNative(0xD74ACDF7DB8114AF, false)
        Citizen.InvokeNative(0x59174F1AFE095B5A, h, true, false, true, 1.5, false)
        Citizen.InvokeNative(0xD74ACDF7DB8114AF, true)
        L.weather = true
    elseif L.weather then
        Citizen.InvokeNative(0xD74ACDF7DB8114AF, false)
        Citizen.InvokeNative(0x80A398F16FFE3CC3)
        L.weather = false
    end
    local wantSync = not (st.timeOn or st.weatherOn or st.clearAir) or not GFO.on
    if wantSync ~= (L.sync ~= false) then
        syncEvents(wantSync)
        L.sync = wantSync
    end
end

-- --------------------------------------------------------------------------
-- sem neblina: tira névoa, fumaça e poeira só para você / no fog: clears fog, smoke and dust for you only
-- --------------------------------------------------------------------------
local CLEAR_W = 'SUNNY'
local function applyClearAir()
    local st = GFO.st
    if st.clearAir and GFO.on then
        if not st.weatherOn then
            local h = joaat(CLEAR_W)
            if not L.clear then
                Citizen.InvokeNative(0xD74ACDF7DB8114AF, false)
                Citizen.InvokeNative(0x59174F1AFE095B5A, h, true, false, true, 0.5, false)
                Citizen.InvokeNative(0xD74ACDF7DB8114AF, true)
            end
            pcall(Citizen.InvokeNative, 0xFA3E3CA8A1DE6D5D, h, h, 0.0, true)   -- clima parado, sem mistura
        end
        pcall(Citizen.InvokeNative, 0xD00C2D82DC04A99F, 0.0)                 -- sem vento (poeira e folhas param)
        pcall(Citizen.InvokeNative, 0x193DFC0526830FD6, 0.0)                 -- sem chuva
        local gc = GlobalState.gclima                                         -- efeito de tela do Garden Clima
        if gc and gc.fx and gc.fx ~= '' then pcall(Citizen.InvokeNative, 0xB4FD7446BAB2F394, gc.fx) L.clFx = gc.fx end
        if not L.grade then ClearTimecycleModifier() end                     -- filtro de névoa do clima
        L.clear = true
    elseif L.clear then
        L.clear = false
        pcall(Citizen.InvokeNative, 0x193DFC0526830FD6, -1.0)
        if not (st.weatherOn and GFO.on) then
            Citizen.InvokeNative(0xD74ACDF7DB8114AF, false)
            Citizen.InvokeNative(0x80A398F16FFE3CC3)
        end
        local gc = GlobalState.gclima
        if gc and gc.tc and gc.tc ~= '' and not L.grade then
            SetTimecycleModifier(gc.tc) SetTimecycleModifierStrength((tonumber(gc.tcs) or 1.0) + 0.0)
        end
        if L.clFx then pcall(Citizen.InvokeNative, 0x4102732DF6B4005F, L.clFx) L.clFx = nil end
    end
end

-- --------------------------------------------------------------------------
-- personagem / character
-- --------------------------------------------------------------------------
local function stopPose()
    if L.posed or L.scenario then ClearPedTasks(PlayerPedId()) end
    L.posed, L.scenario = false, false
end
function GFO.pose(group, n)
    local ped = PlayerPedId()
    for _, g in ipairs(Config.PoseGroups) do
        if g.id == group then
            n = clamp(math.floor(tonumber(n) or 1), 1, g.n)
            local male = IsPedMale(ped)
            local dict = male and g.m or g.f
            local clip = (male and g.mc or g.fc):format(n)
            if not loadDict(dict) then GFO.notify(GFO.T('pose_fail'), 'error') return false end
            ClearPedTasksImmediately(ped)
            TaskPlayAnim(ped, dict, clip, 4.0, -4.0, -1, 1, 0.0, false, 0, false, '', false)
            L.posed, L.scenario = { dict, clip }, false
            return true
        end
    end
    return false
end
function GFO.scenario(id)
    local ped = PlayerPedId()
    ClearPedTasksImmediately(ped)
    local wasFrozen = GFO.st.freezeMe
    if wasFrozen then FreezeEntityPosition(ped, false) end
    TaskStartScenarioInPlace(ped, joaat(id), -1, true, false, false, false)
    L.posed, L.scenario = false, true
    if wasFrozen then SetTimeout(1500, function() if GFO.on and GFO.st.freezeMe then FreezeEntityPosition(PlayerPedId(), true) end end) end
    return true
end
GFO.stopPose = stopPose

local exprHash = {}
for _, e in ipairs(Config.Expressions) do exprHash[e.id] = e.hash end

-- --------------------------------------------------------------------------
-- profundidade de campo / depth of field
-- --------------------------------------------------------------------------
function GFO.focusDist()
    if not GFO.st.dof then return nil end
    if GFO.st.dofAuto then
        local p = GFO.camPos()
        if p then return #(GFO.pedHead() - p) end
    end
    return GFO.st.focus
end
local function dofOff()
    if L.dof then Citizen.InvokeNative(0xCC23AA1A7CBFE840, false, false, 0.0, 0.0, 0.0, 0.0) L.dof = false end
end

-- --------------------------------------------------------------------------
-- bordas de cinema (desenhadas no jogo para sair no print) / cinematic bars (in-game)
-- --------------------------------------------------------------------------
L.screen = 16 / 9
L.barCur = { v = 0.0, h = 0.0 }
local function ratioOf(id)
    if not id or id == 'off' then return nil end
    local a, b = tostring(id):match('^(%d+):(%d+)$')
    if a then return tonumber(a) / tonumber(b) end
    return tonumber(id)
end
local function drawBars(dt)
    local r = ratioOf(GFO.st.bars)
    local tv, th = 0.0, 0.0
    if r then
        if r > L.screen then tv = (1.0 - L.screen / r) / 2.0 else th = (1.0 - r / L.screen) / 2.0 end
    end
    local k = math.min(1.0, dt * 7.0)
    L.barCur.v = L.barCur.v + (tv - L.barCur.v) * k
    L.barCur.h = L.barCur.h + (th - L.barCur.h) * k
    local cr, cg, cb = hexRGB(GFO.st.barColor)
    local v, h = L.barCur.v, L.barCur.h
    if v > 0.0005 then
        DrawRect(0.5, v / 2.0, 1.0, v + 0.002, cr, cg, cb, 255, false, false)
        DrawRect(0.5, 1.0 - v / 2.0, 1.0, v + 0.002, cr, cg, cb, 255, false, false)
    end
    if h > 0.0005 then
        DrawRect(h / 2.0, 0.5, h + 0.002, 1.0, cr, cg, cb, 255, false, false)
        DrawRect(1.0 - h / 2.0, 0.5, h + 0.002, 1.0, cr, cg, cb, 255, false, false)
    end
end
GFO.ui.screen = function(d)
    local w, h = tonumber(d.w), tonumber(d.h)
    if w and h and h > 0 then L.screen = w / h end
end

-- --------------------------------------------------------------------------
-- luzes de estúdio / studio lights
-- --------------------------------------------------------------------------
local function lightList()
    local out = {}
    for i, l in ipairs(GFO.lights) do out[i] = { on = l.on, color = l.color, int = l.int, range = l.range, cam = l.cam, name = l.name } end
    return out
end
local function newLight(cam)
    local p, pitch, yaw = GFO.camPos()
    if not p then return end
    return { on = true, color = '#ffd9a8', int = 6.0, range = 8.0, cam = cam == true, pos = p + GFO.rotToDir(pitch, yaw) * 0.6, name = '' }
end
local function drawLights()
    local p, pitch, yaw = GFO.camPos()
    for _, l in ipairs(GFO.lights) do
        if l.on then
            local pos = l.pos
            if l.cam and p then pos = p + GFO.rotToDir(pitch, yaw) * 0.35 + vector3(0.0, 0.0, 0.15) end
            if pos then
                local r, g, b = hexRGB(l.color)
                Citizen.InvokeNative(0xD2D9E04C0DF927F4, pos.x, pos.y, pos.z, r, g, b, l.range + 0.0, l.int + 0.0)
            end
        end
    end
end

-- --------------------------------------------------------------------------
-- quando muda alguma coisa / on change
-- --------------------------------------------------------------------------
GFO.on_('set', function(k, v)
    if k == 'filter' or k == 'filterStr' then applyFilter()
    elseif k == 'grade' or k == 'gradeStr' then applyGrade()
    elseif k == 'timeOn' or k == 'hour' or k == 'minute' then applyTime() applyWeather()
    elseif k == 'weatherOn' or k == 'weather' then applyWeather() applyClearAir()
    elseif k == 'clearAir' then applyClearAir() applyWeather()
    elseif (k == 'dof' or k == 'blurBg') and not v and not GFO.st.dof and not GFO.st.blurBg then dofOff()
    elseif k == 'freezeMe' then FreezeEntityPosition(PlayerPedId(), v == true)
    elseif k == 'expr' and v == 'none' then pcall(ClearFacialIdleAnimOverride, PlayerPedId())
    elseif k == 'lookCam' and not v then ClearPedSecondaryTask(PlayerPedId()) pcall(TaskClearLookAt, PlayerPedId())
    end
end)

GFO.on_('open', function()
    local ped = PlayerPedId()
    L.heading = GetEntityHeading(ped)
    if GFO.st.freezeMe then FreezeEntityPosition(ped, true) end
    L.sync = true
    applyFilter() applyGrade() applyTime() applyWeather() applyClearAir()
    L.barCur.v, L.barCur.h = 0.0, 0.0
end)
GFO.on_('close', function()
    local ped = PlayerPedId()
    if L.filter then AnimpostfxStop(L.filter) L.filter = nil end
    if L.grade then ClearTimecycleModifier() L.grade = nil end
    dofOff()
    applyTime() applyWeather() applyClearAir()
    if not L.sync then syncEvents(true) L.sync = true end
    stopPose()
    pcall(ClearFacialIdleAnimOverride, ped)
    pcall(TaskClearLookAt, ped)
    FreezeEntityPosition(ped, false)
    GFO.lights = {}
end)

-- por quadro / every frame
CreateThread(function()
    while true do
        if not GFO.on then
            Wait(300)
        else
            Wait(0)
            local st = GFO.st
            local ped = PlayerPedId()
            drawBars(math.min(GetFrameTime(), 0.1))
            if #GFO.lights > 0 then drawLights() end
            if st.hideMe then Citizen.InvokeNative(0xE5F773C1A1D9D168, true) end
            if st.hideOthers then
                local me = PlayerId()
                for _, pid in ipairs(GetActivePlayers()) do
                    if pid ~= me then Citizen.InvokeNative(0x12B37D54667DB0B8, pid, true) end
                end
            end
            if st.expr ~= 'none' and exprHash[st.expr] and exprHash[st.expr] ~= 0 then
                Citizen.InvokeNative(0x8B3B71C80A29A4BB, ped, exprHash[st.expr], 6)
            end
            if st.blurBg and not st.dof then
                -- fundo desfocado (retrato): você nítido, tudo atrás desfoca / portrait: you sharp, background blurred
                local p = GFO.camPos()
                local f = p and #(GFO.pedHead() - p) or 4.0
                local s = math.max(0.0, math.min(1.0, st.blurStr or 0.7))
                local keep = 0.35 + (1.0 - s) * 2.5
                local fade = 0.8 + (1.0 - s) * 28.0
                Citizen.InvokeNative(0xCC23AA1A7CBFE840, true, true, 0.0, 0.0, f + keep, f + keep + fade)
                L.dof = true
            end
            if st.dof then
                local f = GFO.focusDist() or 5.0
                local d = math.max(0.15, st.depth or 2.0)
                Citizen.InvokeNative(0xCC23AA1A7CBFE840, true, true,
                    math.max(0.0, f - d * 1.6) + 0.0, math.max(0.0, f - d * 0.5) + 0.0, f + d * 0.5, f + d * 2.2)
                L.dof = true
            end
            -- a pose continua tocando / keep the pose playing
            if L.posed and GetGameTimer() > L.lookT then
                if not IsEntityPlayingAnim(ped, L.posed[1], L.posed[2], 3) then
                    TaskPlayAnim(ped, L.posed[1], L.posed[2], 4.0, -4.0, -1, 1, 0.0, false, 0, false, '', false)
                end
            end
            if st.lookCam and GetGameTimer() > L.lookT then
                local p = GFO.camPos()
                if p then TaskLookAtCoord(ped, p.x, p.y, p.z, 1500, 2048, 3, false) end
            end
            if GetGameTimer() > L.lookT then L.lookT = GetGameTimer() + 700 end
            -- mantém hora/clima contra a sincronização / keep time/weather against sync
            if (st.timeOn or st.weatherOn or st.clearAir) and GetGameTimer() > L.wTick then
                L.wTick = GetGameTimer() + 2500
                if st.timeOn then applyTime() end
                if st.weatherOn then applyWeather() end
                if st.clearAir then applyClearAir() end
            end
        end
    end
end)

-- --------------------------------------------------------------------------
-- o clique / the shutter
-- --------------------------------------------------------------------------
-- salvar no PC só quando o servidor roda neste mesmo PC (a pasta existe) / PC saving only when the server runs on this same PC
local function localSave()
    local sl = Config.SaveLocal or {}
    if sl.Enabled and GlobalState.gfoLocal then return sl end
    return {}
end

local function capture(cb)
    local sl = localSave()
    if not (Config.Gallery.Enabled or sl.Enabled) or GetResourceState('screenshot-basic') ~= 'started' then cb(nil) return end
    local done = false
    local ok = pcall(function()
        local enc = (sl.Enabled and GFO.staff) and (sl.Format or 'png') or 'jpg'
        local q = enc == 'png' and 1.0 or ((sl.Enabled and GFO.staff) and (sl.Quality or 1.0) or (Config.Gallery.Quality or 0.92))
        exports['screenshot-basic']:requestScreenshot({ encoding = enc, quality = q }, function(data)
            if done then return end
            done = true
            cb(data)
        end)
    end)
    if not ok then done = true cb(nil) end
    SetTimeout(5000, function() if not done then done = true cb(nil) end end)
end

function GFO.shoot()
    if GFO.shooting or not GFO.on then return end
    GFO.shooting = true
    CreateThread(function()
        local wasEdit, wasClean = GFO.edit, GFO.clean
        if wasEdit then GFO.edit = false SetNuiFocus(false, false) end
        local secs = math.floor(GFO.st.timer or 0)
        if secs > 0 then
            GFO.nui('shot', { phase = 'timer', secs = secs })
            for i = secs, 1, -1 do
                GFO.nui('count', { n = i })
                Wait(1000)
                if not GFO.on then GFO.shooting = false return end
            end
        end
        GFO.nui('shot', { phase = 'clean' })
        Wait(120)
        local data
        local sl = localSave()
        if sl.Enabled and GFO.staff and sl.Mode == 'desktop' then
            -- print da tela pelo PC / desktop grab by the PC
            Wait(250)
            TriggerServerEvent('gfo:deskShot', { place = GFO.placeId })
            Wait(sl.Delay or 1200)
        else
        local waiting = true
        capture(function(d) data = d waiting = false end)
        while waiting do Wait(0) end
        end
        if data and sl.Enabled and GFO.staff then
            TriggerLatentServerEvent('gfo:saveLocal', 4000000, { img = data, place = GFO.placeId })
        end
        GFO.nui('shot', { phase = 'flash', img = data, sound = Config.Shutter.Sound, flash = Config.Shutter.Flash })
        if Config.Shutter.Flash then pcall(AnimpostfxPlay, 'CameraTakePicture') end
        Wait(Config.Shutter.Hold or 700)
        if Config.Shutter.Flash then pcall(AnimpostfxStop, 'CameraTakePicture') end
        if not GFO.on then GFO.shooting = false return end
        GFO.nui('shot', { phase = 'done', clean = wasClean })
        if wasEdit then GFO.setEdit(true) end
        GFO.shooting = false
    end)
end

-- --------------------------------------------------------------------------
-- ações da tela / window actions
-- --------------------------------------------------------------------------
local A = GFO.ui
A.shoot = function() GFO.shoot() end
A.frame = function(d) GFO.frame(tostring(d.id or '')) end
A.lens = function(d) local mm = tonumber(d.mm) if mm then GFO.set('fov', GFO.mmToFov(mm)) end end
A.resetCam = function() GFO.set('roll', 0.0) GFO.set('fov', Config.Camera.Fov) end
A.pose = function(d) return { ok = GFO.pose(d.g, d.n) } end
A.scenario = function(d) return { ok = GFO.scenario(tostring(d.id or '')) } end
A.poseStop = function() stopPose() end
A.heading = function(d)
    local ped = PlayerPedId()
    local h = tonumber(d.v)
    if h then SetEntityHeading(ped, ((L.heading or 0.0) + h) % 360.0) end
end
A.faceCam = function()
    local p = GFO.camPos()
    if not p then return end
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local hdg = math.deg(math.atan(-(p.x - c.x), p.y - c.y))
    SetEntityHeading(ped, hdg % 360.0)
    return { ok = true, rel = ((hdg - (L.heading or 0.0) + 540.0) % 360.0) - 180.0 }
end
A.spotSave = function(d) return { ok = true, spots = GFO.spotSave(d.name) } end
A.spotGo = function(d) return { ok = GFO.spotGo(tonumber(d.i) or 0) } end
A.spotDel = function(d) return { ok = true, spots = GFO.spotDel(tonumber(d.i) or 0) } end
A.lightAdd = function(d)
    if #GFO.lights >= (Config.MaxLights or 4) then return { ok = false, lights = lightList() } end
    local l = newLight(d.cam)
    if l then GFO.lights[#GFO.lights + 1] = l end
    return { ok = true, lights = lightList() }
end
A.lightSet = function(d)
    local l = GFO.lights[tonumber(d.i) or 0]
    if not l then return { ok = false } end
    if d.on ~= nil then l.on = d.on == true end
    if d.color then l.color = tostring(d.color) end
    if d.int then l.int = clamp(tonumber(d.int) or l.int, 0.0, 60.0) end
    if d.range then l.range = clamp(tonumber(d.range) or l.range, 0.5, 40.0) end
    if d.cam ~= nil then l.cam = d.cam == true end
    if d.here then local nl = newLight(false) if nl then l.pos = nl.pos l.cam = false end end
    return { ok = true, lights = lightList() }
end
A.lightDel = function(d)
    table.remove(GFO.lights, tonumber(d.i) or 0)
    return { ok = true, lights = lightList() }
end
A.upload = function(d)
    if not GFO.upload then GFO.notify(GFO.T('send_off'), 'error') return { ok = false } end
    local img = tostring(d.img or '')
    if img:sub(1, 11) ~= 'data:image/' then return { ok = false } end
    TriggerLatentServerEvent('gfo:upload', 250000, { img = img, caption = tostring(d.caption or ''):sub(1, 200) })
    return { ok = true }
end
RegisterNetEvent('gfo:uploaded', function(ok, msg)
    GFO.notify(msg or (ok and GFO.T('sent') or GFO.T('send_fail')), ok and 'success' or 'error')
    GFO.nui('uploaded', { ok = ok })
end)
