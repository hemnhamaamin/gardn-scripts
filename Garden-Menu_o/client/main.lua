-- ============================================================================
--  Garden Menu · cliente
--  ESC / P abrem o nosso menu no lugar do menu de pausa do jogo.
--  SHIFT + ESC deixa passar o menu original. Telas do jogo abertas (mapa,
--  configurações...) continuam fechando no ESC normalmente.
-- ============================================================================
local open, cam, camAng, since = false, nil, 0.0, GetGameTimer()
local appBusy, lastClose = false, 0

local lang = Config.Language
do local k = GetResourceKvpString('gmenu_lang') if k == 'pt' or k == 'en' then lang = k end end

-- telas do próprio jogo: com alguma aberta, o ESC é dela (para fechar)
local APPS = { 'map', 'settings_menu', 'pause_menu', 'help_menu', 'progress_menu', 'player_menu', 'stats_menu', 'satchel', 'shop_browsing',
    'shop_menu', 'fast_travel_menu', 'crafting', 'naturalist', 'collectors', 'abilities', 'social_club_feed', 'store', 'saveload_menu' }
local APPH = {}
for i, a in ipairs(APPS) do APPH[i] = joaat(a) end
CreateThread(function()
    while true do
        local busy = IsPauseMenuActive()
        if not busy then
            for _, h in ipairs(APPH) do
                if IsUiappRunningByHash(h) == 1 then busy = true break end
            end
        end
        appBusy = busy
        Wait(200)
    end
end)

-- ---------------------------------------------------------------------------
-- câmera de cinema
-- ---------------------------------------------------------------------------
local function camStart()
    if not Config.Camera.Enabled then return end
    local ped = PlayerPedId()
    camAng = GetEntityHeading(ped) + 140.0
    cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamFov(cam, Config.Camera.Fov)
    RenderScriptCams(true, true, 900, true, true, 0)
    CreateThread(function()
        local last = GetGameTimer()
        while cam do
            local now = GetGameTimer()
            camAng = camAng + Config.Camera.Speed * (now - last) / 1000.0
            last = now
            local p = GetEntityCoords(PlayerPedId())
            local r = math.rad(camAng)
            local d = Config.Camera.Distance
            SetCamCoord(cam, p.x + math.cos(r) * d, p.y + math.sin(r) * d, p.z + Config.Camera.Height)
            PointCamAtCoord(cam, p.x, p.y, p.z + 0.25)
            Wait(0)
        end
    end)
end
local function camStop()
    if not cam then return end
    local c = cam
    cam = nil
    RenderScriptCams(false, true, 700, true, true, 0)
    DestroyCam(c, false)
end

-- ---------------------------------------------------------------------------
-- abrir / fechar
-- ---------------------------------------------------------------------------
local function L(v) if type(v) ~= 'table' then return v end return v[lang] or v.pt or v.en or '' end

local function closeMenu(keepCam)
    if not open then return end
    open = false
    lastClose = GetGameTimer()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if not keepCam then camStop() end
    if Config.HideRadar then DisplayRadar(true) end
    for _, e in ipairs(Config.HudEvents.close or {}) do TriggerEvent(e) end
end

local function openMenu()
    if open or IsNuiFocused() then return end
    open = true
    local d = lib.callback.await('gmenu:data', false) or {}
    if not open then return end
    d.hour, d.minute = GetClockHours(), GetClockMinutes()
    d.session = math.floor((GetGameTimer() - since) / 1000)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', lang = lang, data = d, cfg = {
        name = Config.ServerName, tagline = Config.Tagline, menu = Config.Menu, keys = Config.Keybinds, rules = Config.Rules, links = Config.Links } })
    camStart()
    if Config.HideRadar then DisplayRadar(false) end
    for _, e in ipairs(Config.HudEvents.open or {}) do TriggerEvent(e) end
end
exports('open', openMenu)
exports('close', closeMenu)
exports('isOpen', function() return open end)

-- ESC / P → nosso menu (SHIFT segurado deixa o original)
CreateThread(function()
    while true do
        Wait(0)
        if not open and not appBusy and not IsNuiFocused() and not IsControlPressed(0, Config.Keys.Original) then
            DisableControlAction(0, Config.Keys.Esc, true)
            DisableControlAction(0, Config.Keys.Pause, true)
            if GetGameTimer() - lastClose > 450 and IsDisabledControlJustReleased(0, Config.Keys.Esc) then
                openMenu()
            end
        end
    end
end)

RegisterCommand('menu', function() openMenu() end, false)

-- ---------------------------------------------------------------------------
-- tela → jogo
-- ---------------------------------------------------------------------------
RegisterNUICallback('close', function(_, cb) cb('ok') closeMenu() end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('gmenu_lang', lang) end
    cb('ok')
end)
RegisterNUICallback('action', function(d, cb)
    cb('ok')
    local id = d.id
    if id == 'quit' then
        closeMenu()
        DoScreenFadeOut(800)
        Wait(900)
        TriggerServerEvent('gmenu:quit', lang)
        return
    end
    local native = d.native
    if id == 'original' then native = 'pause_menu' end
    if native then
        closeMenu()
        Wait(150)
        LaunchUiappByHash(joaat(native))
    end
end)
RegisterNUICallback('copy', function(d, cb) cb('ok') end)
RegisterNUICallback('newsSave', function(d, cb) cb(lib.callback.await('gmenu:newsSave', false, d) or false) end)
RegisterNUICallback('newsDel', function(d, cb) cb(lib.callback.await('gmenu:newsDel', false, d.id) or false) end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    if open then SetNuiFocus(false, false) end
    camStop()
    if Config.HideRadar then DisplayRadar(true) end
end)
