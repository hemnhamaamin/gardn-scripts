-- ============================================================================
--  Garden-Bueiros · cliente: perto do bueiro → ALT → pé de cabra + código → Submundo
-- ============================================================================
local SetNewWaypoint = SetNewWaypoint or function(x, y, z)
    pcall(function()
        Citizen.InvokeNative(0x6563C0B1E1E6C1CE)
        Citizen.InvokeNative(0x3D3D15AF7BCAAF83, joaat('COLOR_WHITE'), true, true)
        Citizen.InvokeNative(0x64C59DD6834FA942, x + 0.0, y + 0.0, (z or 0.0) + 0.0, false)
        Citizen.InvokeNative(0x4426D65E029A4DC0, true)
    end)
end
local PID = 'gardenbueiro'
local Lang = Config.Language
local function T(k, ...) return BueT(Lang, k, ...) end
local function L(o) return BueL(o, Lang) end
local L_ = L
local function notify(msg, kind) lib.notify({ description = msg, type = kind or 'inform', duration = 5000 }) end

local Points = {}
local target, busy, uiOpen = nil, false, false

local function setPrompt(t)
    if t then
        local up = t.tipo == 'cima'
        TriggerEvent('garden-ui:prompts', PID, { title = L(up and Config.Labels.up or Config.Labels.down),
            items = { { key = 'ALT', label = L(up and Config.Labels.open or Config.Labels.climb), act = 'go' } }, alt = true })
    else
        TriggerEvent('garden-ui:prompts', PID, nil)
    end
end

local function scan()
    local pos = GetEntityCoords(PlayerPedId())
    local best, bestD = nil, Config.Distance
    for _, p in pairs(Points) do
        local d = p.tipo == 'sonho' and 999.0 or #(pos - vector3(p.x, p.y, p.z))   -- pontos do sonho não têm ALT
        if d <= bestD then best, bestD = p, d end
    end
    return best
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if not busy and not uiOpen and next(Points) and not IsPedInAnyVehicle(ped, false) and not IsPedOnMount(ped) and not IsEntityDead(ped) then
            local t = scan()
            if (t and t.id) ~= (target and target.id) then target = t setPrompt(t) end
        elseif target then
            target = nil
            setPrompt(nil)
        end
        Wait(Config.Scan)
    end
end)

local function wanted()
    for _, res in ipairs({ 'Garden-Ilegal', 'Garden-Ilegal_c' }) do
        if GetResourceState(res) == 'started' then
            local ok, w = pcall(function() return exports[res]:isWanted() end)
            return ok and w
        end
    end
    return false
end

-- ------------------------------------------------------------------ descida / subida
-- Tela de descida (NUI) cobre tudo enquanto o mapa carrega. A pessoa fica PRESA na escada (parada,
-- sem dano). Quando os túneis estão prontos, a tela abre e ela SEGURA ALT → "Soltar da escada".
local Hanging = false
local function ui(t) t.lang = t.lang or Lang SendNUIMessage(t) end

local function snapGround(d)
    local ped = PlayerPedId()
    local okG, gz = GetGroundZFor_3dCoord(d.x + 0.0, d.y + 0.0, d.z + 1.5, false)
    local z = (okG and gz and math.abs(gz - d.z) < 2.5) and gz or d.z
    SetEntityCoordsNoOffset(ped, d.x + 0.0, d.y + 0.0, z + 1.0, false, false, false)
    SetEntityHeading(ped, (d.h or 0.0) + 0.0)
end

local function noHotbar(on) LocalPlayer.state:set('gardenNoHotbar', on and true or false, false) end

local function hold(ped, on)
    FreezeEntityPosition(ped, on)
    SetEntityInvincible(ped, on)
    if on then ClearPedTasksImmediately(ped) end
end

-- dir: 'down' (cidade → Submundo) · 'up' (Submundo → cidade) · 'staff' (botão Ir do painel)
local function travel(d, dir)
    local ped = PlayerPedId()
    noHotbar(true)                                      -- 1 a 5 não disparam itens durante a travessia
    ui({ action = 'descent', dir = dir, name = d.nome or '' })
    Wait(450)                                           -- a tela de descida entra por cima de tudo
    hold(ped, true)
    SetEntityCoordsNoOffset(ped, d.x + 0.0, d.y + 0.0, d.z + 1.0, false, false, false)
    SetEntityHeading(ped, (d.h or 0.0) + 0.0)
    local L = Config.Load or {}
    local minMs = (dir == 'down') and (L.MinDown or 7000) or (L.MinUp or 3500)
    local maxMs = L.Max or 25000
    local t0 = GetGameTimer()
    local step = 0
    while true do
        RequestCollisionAtCoord(d.x + 0.0, d.y + 0.0, d.z + 0.0)
        local col = HasCollisionLoadedAroundEntity(ped)
        local el = GetGameTimer() - t0
        local pct = math.min(el / minMs, 1.0) * 0.85 + (col and 0.15 or 0.0)
        local s = (pct < 0.3) and 1 or (pct < 0.7) and 2 or 3
        if s ~= step then step = s ui({ action = 'step', step = s }) end
        ui({ action = 'progress', pct = pct })
        if (el >= minMs and col) or el >= maxMs then break end
        Wait(120)
    end
    snapGround(d)
    Wait(150)
    FreezeEntityPosition(ped, true)
    ui({ action = 'ready', dir = dir })
    -- presa até soltar com ALT (ou soltar sozinha depois de AutoRelease)
    Hanging = true
    TriggerEvent('garden-ui:prompts', PID .. '_solta', { title = L_(Config.Labels.ladder),
        items = { { key = 'ALT', label = L_(Config.Labels.release), act = 'release' } }, alt = true })
    notify(T('hanging'), 'inform')
    local limit = GetGameTimer() + (L.AutoRelease or 120) * 1000
    while Hanging and GetGameTimer() < limit do
        local p = PlayerPedId()
        DisableControlAction(0, 0x8FD015D8, true) DisableControlAction(0, 0xD27782E3, true)   -- andar frente/trás
        DisableControlAction(0, 0x7065027D, true) DisableControlAction(0, 0xB4E465B4, true)   -- andar lados
        DisableControlAction(0, 0xD9D0E1C0, true)                                             -- pular
        if IsEntityDead(p) then break end
        Wait(0)
    end
    Hanging = false
    TriggerEvent('garden-ui:prompts', PID .. '_solta', nil)
    hold(PlayerPedId(), false)
    noHotbar(false)
    ui({ action = 'reveal', dir = dir, name = d.nome or '' })
end

local function loadDict(dict)
    if not DoesAnimDictExist(dict) then return false end
    RequestAnimDict(dict)
    local t = GetGameTimer() + 2500
    while not HasAnimDictLoaded(dict) and GetGameTimer() < t do Wait(20) end
    return HasAnimDictLoaded(dict)
end

-- código de 7 dígitos em 10 segundos (minijogo da Garden-UI, sequência de números)
local function codeGame()
    local digits = {}
    local last
    for i = 1, Config.Code.Digits do
        local d
        repeat d = tostring(math.random(0, 9)) until d ~= last
        digits[i] = d last = d
    end
    local ok, res = pcall(function()
        return exports['Garden-UI']:minigame('keys', { strict = true, keys = digits, count = #digits, time = Config.Code.Seconds,
            label = T('prying'), hint = T('hint') })
    end)
    return ok and res and true or false
end

local function go(t)
    if busy or not t then return end
    if wanted() then notify(T('wanted'), 'error') return end
    busy = true
    noHotbar(true)
    setPrompt(nil)
    local ped = PlayerPedId()
    if t.tipo == 'cima' then
        local ok, msg = lib.callback.await('gardenb:start', false, t.id)
        if not ok then busy = false noHotbar(false) notify(msg or T('fail'), 'error') return end
        TaskTurnPedToFaceCoord(ped, t.x, t.y, t.z, 600)
        Wait(600)
        if loadDict(Config.Anim.dict) then TaskPlayAnim(ped, Config.Anim.dict, Config.Anim.name, 3.0, -3.0, -1, 1, 0.0, false, false, false, '', false)
        else TaskStartScenarioInPlace(ped, joaat(Config.Scenario), -1, true, false, false, false) end
        local won = codeGame()
        noHotbar(true)                                  -- o minijogo solta o bloqueio ao terminar; segura de novo
        ClearPedTasks(ped)
        local dest = lib.callback.await('gardenb:enter', false, t.id, won)
        if won and dest then travel(dest, 'down')
        elseif not won then notify(T('fail'), 'error') end
    else
        local dest, msg = lib.callback.await('gardenb:exit', false, t.id)
        if dest then travel(dest, 'up') else notify(msg or T('noexit'), 'error') end
    end
    noHotbar(false)
    busy = false
    target = nil
end

AddEventHandler('garden-ui:choose', function(id, act)
    if id == PID .. '_solta' and act == 'release' then Hanging = false return end
    if id ~= PID or act ~= 'go' then return end
    CreateThread(function() go(target) end)
end)

RegisterNetEvent('gardenb:points', function(p) Points = p or {} end)
CreateThread(function() Wait(3000) TriggerServerEvent('gardenb:hello') end)
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() TriggerServerEvent('gardenb:hello') end)

-- ------------------------------------------------------------------ painel da staff
local function openAdmin()
    local d = lib.callback.await('gardenb:admin', false)
    if not d then notify(T('noperm'), 'error') return end
    uiOpen = true
    setPrompt(nil)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'admin', data = d, lang = Lang, dream = (Config.Dream and Config.Dream.Enabled) and true or false })
end
RegisterCommand(Config.Commands.admin, openAdmin, false)
RegisterCommand(Config.Commands.lang, function()
    Lang = Lang == 'pt' and 'en' or 'pt'
    TriggerServerEvent('gardenb:lang', Lang)
    SendNUIMessage({ action = 'lang', lang = Lang })
    notify(T('lang', Lang:upper()), 'success')
end, false)

RegisterNUICallback('close', function(_, cb) cb(1) uiOpen = false SetNuiFocus(false, false) end)
RegisterNUICallback('mark', function(d, cb)
    -- marca onde a câmera/pessoa está (funciona voando no noclip): chão logo abaixo
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local found, gz = GetGroundZFor_3dCoord(c.x, c.y, c.z + 0.5, false)
    local z = (found and math.abs(gz - c.z) < 3.0) and gz + 0.1 or c.z
    cb(lib.callback.await('gardenb:mark', false, d.tipo, d.nome, c.x, c.y, z, GetEntityHeading(ped)) or false)
end)
-- 04/12 · marcar em sequência com a MIRA (modo de colocar padrão do Garden-UI, igual às árvores):
--   escolhe a aba no painel → voa/anda → clique marca onde mira · G apaga o ponto mais perto da mira · botão direito / X sai
-- 04/12 · marcar com a MIRA em câmera livre (client/freemark.lua): escolhe a aba no painel → voa com a câmera →
--   1 clique marca no ponto da mira · G apaga o mais perto · roda gira a direção · botão direito sai e volta ao painel
local markMode = nil
local MCOL = { cima = { 241, 240, 235 }, baixo = { 217, 184, 108 }, sonho = { 185, 163, 217 } }
RegisterNUICallback('markMode', function(d, cb)
    cb(1)
    if markMode or (d.tipo ~= 'cima' and d.tipo ~= 'baixo' and d.tipo ~= 'sonho') then return end
    uiOpen = false
    SetNuiFocus(false, false)
    markMode = d.tipo
    local names = { cima = { pt = 'Bueiro da cidade', en = 'City manhole' }, baixo = { pt = 'Saída do Submundo', en = 'Underworld exit' }, sonho = { pt = 'Lugar do sonho', en = 'Dream spot' } }
    local label = L(names[markMode])
    CreateThread(function()
        GardenFreeMark({
            en = Lang == 'en', color = MCOL[markMode],
            title = function(n) return label .. (n > 0 and (' · ' .. n) or '') end,
            points = function()
                local out = {}
                for _, p in pairs(Points) do out[#out + 1] = { x = p.x, y = p.y, z = p.z, on = p.tipo == markMode, color = MCOL[p.tipo] } end
                return out
            end,
            mark = function(p, h) return lib.callback.await('gardenb:mark', false, markMode, d.nome or '', p.x, p.y, p.z + 0.05, h) and true or false end,
            remove = function(p)
                local best, bd = nil, 3.0
                for id, pt in pairs(Points) do local dd = #(p - vector3(pt.x, pt.y, pt.z)) if dd < bd then best, bd = pt.id or id, dd end end
                if best and lib.callback.await('gardenb:unmark', false, best) then notify(T('unmarked'), 'success') end
            end,
        })
        markMode = nil
        Wait(300)
        openAdmin()
    end)
end)
RegisterNUICallback('unmark', function(d, cb) cb(lib.callback.await('gardenb:unmark', false, d.id) or false) end)
RegisterNUICallback('go', function(d, cb)
    cb(1)
    local p = Points[tonumber(d.id)] or Points[tostring(d.id)]
    if p then SetNewWaypoint(p.x, p.y, p.z) end
end)
RegisterNUICallback('tp', function(d, cb)
    cb(1)
    local p = Points[tonumber(d.id)] or Points[tostring(d.id)]
    if p then uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'hide' }) CreateThread(function()
        busy = true
        if p.tipo == 'sonho' then   -- ponto do sonho: só vai até lá (sem a tela da escada)
            DoScreenFadeOut(400) Wait(450)
            SetEntityCoordsNoOffset(PlayerPedId(), p.x + 0.0, p.y + 0.0, p.z + 1.0, false, false, false)
            RequestCollisionAtCoord(p.x, p.y, p.z) Wait(800) snapGround(p) DoScreenFadeIn(500)
        else
            travel(p, p.tipo == 'baixo' and 'down' or 'up')
        end
        busy = false
    end) end
end)
RegisterNUICallback('lang', function(d, cb)
    cb(1)
    Lang = d.lang == 'en' and 'en' or 'pt'
    TriggerServerEvent('gardenb:lang', Lang)
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    TriggerEvent('garden-ui:prompts', PID, nil)
    TriggerEvent('garden-ui:prompts', PID .. '_solta', nil)
    if Hanging then hold(PlayerPedId(), false) end
    if uiOpen then SetNuiFocus(false, false) end
end)

-- ============================================================================
--  CLIMA E SONS DO SUBMUNDO (04/12): dentro da caixa → clima, filtro, hora e sons próprios
--  Convive com o Garden-Clima: liga o sinal LocalPlayer.state.gardenDark (o mesmo do Garden-Blackout)
--  só enquanto a pessoa está lá dentro; ao sair devolve o sinal como estava.
-- ============================================================================
local CN = {
    SetWeatherType      = 0x59174F1AFE095B5A,
    SetCurrWeatherState = 0xFA3E3CA8A1DE6D5D,
    ClearOverride       = 0x80A398F16FFE3CC3,
    ClearPersist        = 0xD85DFE5C131E4AE9,
    SetRain             = 0x193DFC0526830FD6,
    WindSpeed           = 0xD00C2D82DC04A99F,
    SnowCoverage        = 0xF02A9C330BBFC5C7,
    ClockOverride       = 0x669E223E64B1903C,
    ClearClock          = 0xD972DF67326F966E,
}
local function cinv(h, ...) pcall(Citizen.InvokeNative, h, ...) end
local CS = GlobalState.gardenSubmundo or {}
local CSsrv, PV = CS, false   -- PV = prévia ao vivo do painel (só para quem está mexendo)
AddStateBagChangeHandler('gardenSubmundo', 'global', function(_, _, v) CSsrv = v or {} if not PV then CS = CSsrv end end)
local subInside, climaOpen, outer, myTc = false, false, nil, nil

local function zone()
    local z = CS.zone
    if z then return z.x, z.y, z.z, z.sx, z.sy, z.sz end
    local c, s = Config.Zone.center, Config.Zone.size
    return c.x, c.y, c.z, s.x, s.y, s.z
end
local function isInside(c)
    local x, y, z, sx, sy, sz = zone()
    local z0 = z - 3.0
    return math.abs(c.x - x) <= sx / 2 and math.abs(c.y - y) <= sy / 2 and c.z >= z0 and c.z <= z0 + sz
end
exports('isInSubmundo', function() return subInside end)

-- sinal para o Garden-Clima: clouds = não mexe no céu · tc = não mexe no filtro · night = não mexe na hora
local function setFlags(on)
    local cur = LocalPlayer.state.gardenDark
    if on then
        if not (cur and cur.sub) then outer = cur end
        LocalPlayer.state:set('gardenDark', { sub = true, clouds = true, tc = true,
            night = (((CS.hour or -1) >= 0) or (outer and outer.night)) and true or nil }, false)
    else
        if cur and cur.sub then LocalPlayer.state:set('gardenDark', outer, false) end
        outer = nil
    end
end
local function weatherHash() return GetHashKey(CS.weather or Config.Clima.weather) end
local function tcApply()
    local want = (CS.tc or '') ~= '' and not (outer and outer.tc) and CS.tc or nil
    if want ~= myTc then
        if myTc then ClearTimecycleModifier() end
        if want then SetTimecycleModifier(want) end
        myTc = want
    end
    if myTc then SetTimecycleModifierStrength((tonumber(CS.tcs) or 0.6) + 0.0) end
end
local function subEnter()
    subInside = true
    setFlags(true)
    local h = weatherHash()
    cinv(CN.ClearOverride) cinv(CN.ClearPersist)
    cinv(CN.SetWeatherType, h, true, false, true, 2.0, false)
    cinv(CN.SetCurrWeatherState, h, h, 0.0, true)
    if not (outer and outer.tc) then ClearTimecycleModifier() myTc = nil end   -- tira o filtro da cidade que estava ligado
    tcApply()
    SendNUIMessage({ action = 'amb', on = true, s = { ambVol = CS.ambVol, fxVol = CS.fxVol }, sounds = Config.Sounds })
end
local function subLeave()
    subInside = false
    if CS.noRain ~= false then cinv(CN.SetRain, -1.0) end
    if myTc then ClearTimecycleModifier() myTc = nil end
    setFlags(false)          -- o Garden-Clima volta sozinho (com transição) no próximo segundo
    SendNUIMessage({ action = 'amb', on = false, sounds = Config.Sounds })
end

CreateThread(function()
    while true do
        local now = isInside(GetEntityCoords(PlayerPedId()))
        if now and not subInside then subEnter() elseif not now and subInside then subLeave() end
        Wait(subInside and 250 or 1000)
    end
end)
-- lá dentro: segura o clima (o Garden-Clima aplica de segundo em segundo; aqui é a cada frame)
CreateThread(function()
    local last, lastW = 0, nil
    while true do
        if subInside then
            if CS.noRain ~= false then cinv(CN.SetRain, 0.0) end
            if CS.noWind ~= false then cinv(CN.WindSpeed, 0.0) end
            if GetGameTimer() - last > 1000 then
                last = GetGameTimer()
                local cur = LocalPlayer.state.gardenDark
                if not (cur and cur.sub) then setFlags(true) end   -- Garden-Blackout trocou o sinal: junta de novo
                local h = weatherHash()
                if lastW ~= h then cinv(CN.SetWeatherType, h, true, false, true, 2.0, false) lastW = h end
                cinv(CN.SetCurrWeatherState, h, h, 0.0, true)
                if CS.noSnow ~= false then cinv(CN.SnowCoverage, 0) end
                if (CS.hour or -1) >= 0 then cinv(CN.ClockOverride, math.floor(CS.hour), 0, 0, 0, true) end
                tcApply()
                SendNUIMessage({ action = 'vol', s = { ambVol = CS.ambVol, fxVol = CS.fxVol } })
            end
            Wait(0)
        else
            lastW = nil
            Wait(500)
        end
    end
end)

-- painel do clima (staff)
RegisterCommand(Config.Commands.clima, function()
    local d = lib.callback.await('gardenb:clima', false)
    if not d then notify(T('noperm'), 'error') return end
    climaOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'clima', data = d, lang = Lang, inside = subInside })
end, false)
RegisterNUICallback('climaClose', function(_, cb)
    cb(1) climaOpen = false SetNuiFocus(false, false)
    PV = false CS = CSsrv   -- fechou sem salvar: volta ao que está salvo
end)
-- prévia ao vivo: cada mudança no painel vale na hora só para você (Salvar manda para todos)
RegisterNUICallback('climaPreview', function(d, cb)
    cb(1)
    if type(d) ~= 'table' then return end
    PV = true CS = d
    if subInside then
        local h = weatherHash()
        cinv(CN.SetWeatherType, h, true, false, true, 2.0, false)
        cinv(CN.SetCurrWeatherState, h, h, 0.0, true)
        if (CS.hour or -1) >= 0 then cinv(CN.ClockOverride, math.floor(CS.hour), 0, 0, 0, true) else cinv(CN.ClearClock) end
        tcApply()
    end
end)
RegisterNUICallback('climaSave', function(d, cb) cb(lib.callback.await('gardenb:climaSave', false, d) or false) end)
RegisterNUICallback('climaReset', function(_, cb) cb(lib.callback.await('gardenb:climaReset', false) or false) end)
RegisterNUICallback('climaHere', function(_, cb)
    -- centro da caixa = onde a pessoa está (chão logo abaixo). Dá para marcar voando no noclip.
    local c = GetEntityCoords(PlayerPedId())
    local ok, gz = GetGroundZFor_3dCoord(c.x, c.y, c.z + 0.5, false)
    cb({ x = c.x, y = c.y, z = (ok and math.abs(gz - c.z) < 5.0) and gz or (c.z - 1.0) })
    notify(T('centered'), 'success')
end)
AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    if subInside then subLeave() end
    if climaOpen then SetNuiFocus(false, false) end
end)

-- ============================================================================
--  BEBA-ME (04/12): sono profundo → lugar do sonho → sonho lúcido com cronômetro → volta
-- ============================================================================
local FX_PLAY, FX_STOP = 0x4102732DF6B4005F, 0xB4FD7446BAB2F394
local function fx(name, on) if name and name ~= '' then pcall(Citizen.InvokeNative, on and FX_PLAY or FX_STOP, name) end end
local dreaming = false
local KVP = 'gardenb_sonho_volta'

local function loadAt(x, y, z, ms)
    local ped = PlayerPedId()
    RequestCollisionAtCoord(x, y, z)
    local t = GetGameTimer() + (ms or 8000)
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < t do RequestCollisionAtCoord(x, y, z) Wait(50) end
end
local function putAt(d)
    local ped = PlayerPedId()
    SetEntityCoordsNoOffset(ped, d.x + 0.0, d.y + 0.0, d.z + 1.0, false, false, false)
    loadAt(d.x, d.y, d.z)
    snapGround(d)
end
local function drink(ped)
    local m = joaat(Config.Dream.Prop)
    local obj
    if IsModelInCdimage(m) then
        RequestModel(m)
        local t = GetGameTimer() + 3000
        while not HasModelLoaded(m) and GetGameTimer() < t do Wait(10) end
        local c = GetEntityCoords(ped)
        obj = CreateObject(m, c.x, c.y, c.z + 0.2, true, true, false, false, true)
        SetModelAsNoLongerNeeded(m)
    end
    local held = Citizen.InvokeNative(0x8425C5F057012DAB, ped)
    local side = (not held or held == 0 or held == joaat('WEAPON_UNARMED')) and 'RIGHT_HAND' or 'LEFT_HAND'
    if obj then
        TaskItemInteraction_2(ped, joaat('CONSUMABLE_SUB_BEBA_ME'), obj, joaat('PrimaryItem'), joaat('DRINK_Bottle_Cylinder_d1-55_H18_Neck_A8_B1-8_QUICK_' .. side), 1, 0, -1.0)
        local s0 = GetGameTimer() + 1500
        while not Citizen.InvokeNative(0xEC7E480FF8BD0BED, ped) and GetGameTimer() < s0 do Wait(50) end
        local lim = GetGameTimer() + 9000
        while Citizen.InvokeNative(0xEC7E480FF8BD0BED, ped) and GetGameTimer() < lim do Wait(100) end
        if DoesEntityExist(obj) then DeleteObject(obj) end
    end
end

local function groundSleep(ped, enter)
    -- enter = true: animação de deitar · false: já aparece deitado
    TaskStartScenarioInPlace(ped, joaat(Config.Dream.GroundScenario or 'WORLD_HUMAN_SLEEP_GROUND_PILLOW'), -1, enter, false, false, false)
end
local function getUp(ped)
    -- levanta do chão com a animação de saída do cenário
    if not IsPedUsingAnyScenario(ped) then return end
    ClearPedTasks(ped)
    local t = GetGameTimer() + 9000
    while GetGameTimer() < t and IsPedUsingAnyScenario(ped) do Wait(100) end
    if IsPedUsingAnyScenario(ped) then ClearPedTasksImmediately(ped) end
end
local function stars(ms)
    local D = Config.Dream
    local a, b = D.Stars or 'skytl_0000_01clear', D.StarsLoop or 'SkyTL_0000_01Clear_nofade'
    AnimpostfxPlay(a)
    local cur, t = a, GetGameTimer() + (ms or 7000)
    while GetGameTimer() < t do
        if not AnimpostfxIsRunning(cur) then cur = b AnimpostfxPlay(cur) end
        Wait(200)
    end
    return function() AnimpostfxStop(a) AnimpostfxStop(b) end
end

local function wakeBack(back)
    local ped = PlayerPedId()
    DoScreenFadeOut(1800)
    Wait(1900)
    fx(Config.Dream.FxDream, false)
    ui({ action = 'dream', step = 'off' })
    FreezeEntityPosition(ped, true)
    putAt(back)
    Wait(300)
    FreezeEntityPosition(ped, false)
    ClearPedTasksImmediately(ped)
    groundSleep(ped, false)                         -- aparece deitado onde bebeu
    Wait(500)
    DoScreenFadeIn(2000)
    Wait(2600)
    getUp(ped)                                      -- acorda e levanta do chão
    SetEntityInvincible(ped, false)
    pcall(DeleteResourceKvp, KVP)
    noHotbar(false)
    TriggerServerEvent('gardenb:dreamEnd')
end

RegisterNetEvent('gardenb:dream', function(dest, secs)
    if dreaming then return end
    dreaming, busy = true, true
    noHotbar(true)
    setPrompt(nil)
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local back = { x = c.x, y = c.y, z = c.z - 1.0, h = GetEntityHeading(ped) }
    SetResourceKvp(KVP, json.encode(back))          -- se o jogo fechar no meio, volta ao entrar
    if IsPedOnMount(ped) or IsPedInAnyVehicle(ped, false) then TaskLeaveAnyVehicle(ped, 0, 0) Wait(1500) end
    drink(ped)
    -- 1) deita no chão
    SetEntityInvincible(ped, true)
    ClearPedTasks(ped)
    groundSleep(ped, true)
    Wait(Config.Dream.LieMs or 4500)
    -- 2) as estrelas (o mesmo céu de dormir na cama)
    local stopStars = stars(Config.Dream.StarsMs or 7000)
    DoScreenFadeOut(1200)
    Wait(1300)
    stopStars()
    -- 3) aparece no lugar do sonho
    ped = PlayerPedId()
    FreezeEntityPosition(ped, true)
    ClearPedTasksImmediately(ped)
    putAt(dest)
    Wait(400)
    FreezeEntityPosition(ped, false)
    fx(Config.Dream.FxDream, true)
    DoScreenFadeIn(2000)
    secs = tonumber(secs) or Config.Dream.Seconds
    ui({ action = 'dream', step = 'start', secs = secs })
    -- 4) o cronômetro do sonho lúcido
    local endAt = GetGameTimer() + secs * 1000
    while GetGameTimer() < endAt do
        if IsEntityDead(PlayerPedId()) then break end
        Wait(250)
    end
    ui({ action = 'dream', step = 'end' })
    Wait(1200)
    -- 5) acorda onde bebeu, levantando do chão
    wakeBack(back)
    dreaming, busy = false, false
    target = nil
end)

-- jogo fechou no meio do sonho: ao entrar de novo, volta para onde bebeu
local function dreamRecover()
    local raw = GetResourceKvpString(KVP)
    if not raw or dreaming then return end
    local ok, back = pcall(json.decode, raw)
    if ok and type(back) == 'table' and back.x then
        Wait(6000)
        wakeBack(back)
    else
        pcall(DeleteResourceKvp, KVP)
    end
end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() CreateThread(dreamRecover) end)
AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() or not dreaming then return end
    fx(Config.Dream.FxDream, false)
    AnimpostfxStop(Config.Dream.Stars or 'skytl_0000_01clear') AnimpostfxStop(Config.Dream.StarsLoop or 'SkyTL_0000_01Clear_nofade')
    SetEntityInvincible(PlayerPedId(), false)
    noHotbar(false)
end)
