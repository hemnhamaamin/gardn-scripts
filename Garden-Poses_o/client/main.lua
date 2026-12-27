-- ============================================================================
--  Garden Poses · cliente (painel, roda rápida, animações, favoritos)
-- ============================================================================
GPC = GPC or {}
GPC.favs, GPC.seats, GPC.admin = {}, {}, false
GPC.current = nil        -- { id, type, prop }
GPC.uiOpen = false

local lang = Config.Language
do local k = GetResourceKvpString('gpo_lang') if k == 'pt' or k == 'en' then lang = k end end
function GPC.lang() return lang end
function GPC.T(key, ...) return GPO_T(key, lang, ...) end

-- ---------------------------------------------------------------------------
-- avisos (Garden-UI quando ligado; senão o aviso do próprio painel)
-- ---------------------------------------------------------------------------
function GPC.notify(msg, kind)
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:notify', { title = 'Garden Poses', description = msg, type = kind or 'info' })
    else
        SendNUIMessage({ action = 'toast', msg = msg, kind = kind or 'info' })
    end
end

-- botão no padrão Garden (Garden-UI) com prompt nativo de reserva
local promptShown = nil
function GPC.hint(text, key, cancel)
    local sig = text and (text .. (key or '')) or nil
    if sig == promptShown then return end
    promptShown = sig
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:prompts', 'gardenposes', text and { title = 'Garden Poses', items = { { key = key or Config.StopKeyLabel, label = text, cancel = cancel and true or nil } } } or nil)
    else
        SendNUIMessage({ action = 'hint', show = text ~= nil, text = text, key = key or Config.StopKeyLabel, cancel = cancel and true or false })
    end
end

-- ---------------------------------------------------------------------------
-- dados para a interface
-- ---------------------------------------------------------------------------
local function uiData()
    local anims, poses = {}, {}
    for _, a in ipairs(GPO_ANIMS) do anims[#anims + 1] = { id = a.id, cat = a.cat, label = a.label, type = a.type, sex = a.sex, k = a.s or a.e or a.dict } end   -- k: ajuda a escolher o ícone
    for _, p in ipairs(GPO_POSES) do poses[#poses + 1] = { id = p.id, kind = p.kind, label = p.label, sex = p.sex, k = p.s } end
    local seats = {}
    for _, s in pairs(GPC.seats) do seats[#seats + 1] = s end
    table.sort(seats, function(a, b) return a.id < b.id end)
    return { cats = GPO_CATS, kinds = GPO_KINDS, anims = anims, poses = poses, favs = GPC.favs, admin = GPC.admin,
        seats = seats, slots = Config.WheelSlots, current = GPC.current and GPC.current.id or nil,
        sex = (Config.FilterBySex ~= false) and (IsPedMale(PlayerPedId()) and 'm' or 'f') or nil,
        seatModels = Config.SeatModels or { '' },
        keys = { panel = Config.PanelKey, wheel = Config.WheelKey, stop = Config.StopKeyLabel } }
end

-- ---------------------------------------------------------------------------
-- bloqueio da roda de armas nativa (TAB) e do troca-arma enquanto a nossa
-- roda/painel está aberta e logo depois de fechar (a tecla ainda está solta)
-- blocks the native weapon wheel / weapon switching while our UI is open
-- ---------------------------------------------------------------------------
local WHEEL_BLOCK = {
    0xAC4BD4F1, -- INPUT_OPEN_WHEEL_MENU (roda de armas)
    0xCC1075A7, 0xFD0F0C2C, -- troca de arma (roda do mouse / próxima / anterior)
    0x07CE1E61, 0xF84FA74F, 0xB2F377E8, 0x0283C582, -- atacar, mirar, corpo a corpo
    0xCEFD9220, -- E (agarrar NPC)
    0x1F6D95E5, -- F4 (atalho nativo)
}
local blockUntil = 0
function GPC.blockWheel(ms) blockUntil = math.max(blockUntil, GetGameTimer() + (ms or 600)) end
CreateThread(function()
    while true do
        if GPC.uiOpen or GetGameTimer() < blockUntil then
            Wait(0)
            for i = 1, #WHEEL_BLOCK do DisableControlAction(0, WHEEL_BLOCK[i], true) end
            DisablePlayerFiring(PlayerId(), true)
        else
            Wait(150)
        end
    end
end)

function GPC.open(tab)
    if GPC.placing then return end
    GPC.uiOpen = true
    GPC.blockWheel(600)
    SetNuiFocusKeepInput(false)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', data = uiData(), lang = lang, tab = tab })
end

function GPC.openWheel()
    if GPC.placing or GPC.uiOpen then return end
    if IsPauseMenuActive() or IsEntityDead(PlayerPedId()) then return end
    GPC.uiOpen = true
    GPC.blockWheel(600)
    SetNuiFocusKeepInput(false)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'wheel', data = uiData(), lang = lang })
end

function GPC.close()
    GPC.uiOpen = false
    GPC.blockWheel(700)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

RegisterNUICallback('close', function(_, cb) GPC.close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('gpo_lang', lang) end
    cb('ok')
end)

-- ---------------------------------------------------------------------------
-- tocar / parar
-- ---------------------------------------------------------------------------
local function canAnimate(ped)
    return not IsEntityDead(ped) and not IsPedRagdoll(ped) and not IsPedFalling(ped) and not IsPedSwimming(ped)
        and not IsPedOnMount(ped) and not IsPedInAnyVehicle(ped, false)
end

local function loadDict(dict)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    local t = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < t do Wait(10) end
    return HasAnimDictLoaded(dict)
end

local function loadModel(h)
    if not IsModelInCdimage(h) then return false end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h)
end

local function dropProp()
    local c = GPC.current
    if c and c.prop and DoesEntityExist(c.prop) then
        DetachEntity(c.prop, true, true)
        DeleteObject(c.prop)
    end
    if c then c.prop = nil end
end

function GPC.attachProp(a, off)
    local c = GPC.current
    if not c or not c.prop or not DoesEntityExist(c.prop) then return end
    local ped = PlayerPedId()
    local o = off or a.off or { 0, 0, 0, 0, 0, 0 }
    local bone = GetEntityBoneIndexByName(ped, a.bone or 'SKEL_R_Hand')
    AttachEntityToEntity(c.prop, ped, bone, o[1], o[2], o[3], o[4], o[5], o[6], true, true, false, true, 1, true, false, false)
end

function GPC.stop(silent)
    local ped = PlayerPedId()
    local was = GPC.current
    dropProp()
    GPC.current = nil
    if GPC.sitting then GPC.standUp() return end
    if was then
        if was.type == 'scenario' then ClearPedTasks(ped) else ClearPedTasks(ped) ClearPedSecondaryTask(ped) end
    end
    GPC.hint(nil)
    if not silent then SendNUIMessage({ action = 'current', id = nil }) end
end

-- id = animação (GPO_ANIMS) ou pose de sentar (GPO_POSES, toca ali mesmo)
function GPC.play(id)
    local ped = PlayerPedId()
    if not canAnimate(ped) then return GPC.notify(GPC.T('cant_now'), 'error') end
    local a = GPO_ANIM_BY_ID[id]
    local pose = not a and GPO_POSE_BY_ID[id]
    if not a and not pose then return GPC.notify(GPC.T('no_anim', tostring(id)), 'error') end
    local sex = (a or pose).sex
    if sex and Config.FilterBySex ~= false and sex ~= (IsPedMale(ped) and 'm' or 'f') then return GPC.notify(GPC.T('pose_fail'), 'error') end
    if GPC.sitting then GPC.standUp() Wait(900) end
    dropProp()
    ClearPedTasks(ped)
    ClearPedSecondaryTask(ped)

    if pose then
        -- pose de sentar tocada no lugar (pela roda ou /e)
        if pose.c then
            Citizen.InvokeNative(0x524B54361229154F, ped, joaat(pose.s), -1, true, joaat(pose.c), -1.0, false)   -- com a animação condicional (ex.: piano da dama)
        else
            TaskStartScenarioInPlace(ped, joaat(pose.s), -1, true, false, false, false)
        end
        GPC.current = { id = id, type = 'scenario' }
    elseif a.type == 'scenario' then
        TaskStartScenarioInPlace(ped, joaat(a.s), -1, true, false, false, false)
        GPC.current = { id = id, type = 'scenario' }
    elseif a.type == 'emote' then
        Citizen.InvokeNative(0xB31A277C1AC7B7FF, ped, 0, 2, joaat(a.e), 0, 0, 0, 0, 0) -- TASK_PLAY_EMOTE_WITH_HASH (corpo todo)
        GPC.current = { id = id, type = 'emote', ends = GetGameTimer() + 6000 }
    elseif a.type == 'anim' or a.type == 'prop' then
        if not loadDict(a.dict) then return GPC.notify(GPC.T('no_anim', a.dict), 'error') end
        TaskPlayAnim(ped, a.dict, a.anim, 2.0, -2.0, -1, a.flag or 31, 0, false, false, false, 0, true)
        GPC.current = { id = id, type = a.type, started = GetGameTimer() }
        if a.type == 'prop' and a.prop then
            local h = joaat(a.prop)
            if loadModel(h) then
                local p = GetEntityCoords(ped)
                local obj = CreateObject(h, p.x, p.y, p.z + 0.2, true, true, false, false, false)
                SetEntityCollision(obj, false, false)
                SetModelAsNoLongerNeeded(h)
                GPC.current.prop = obj
                GPC.attachProp(a)
            end
        end
    end
    if GPC.current and GPC.current.type ~= 'emote' then GPC.hint(GPC.T('stop'), Config.StopKeyLabel, true) end
    SendNUIMessage({ action = 'current', id = id })
end

RegisterNUICallback('play', function(d, cb)
    cb('ok')
    if Config.ClosePanelOnPlay or d.fromWheel then GPC.close() end
    GPC.play(d.id)
end)
RegisterNUICallback('stop', function(_, cb) cb('ok') GPC.stop() end)

-- fim natural de emote / anim cancelada pelo jogo
CreateThread(function()
    while true do
        local c = GPC.current
        if not c and not GPC.sitting then Wait(500) else
            Wait(0)
            DisableControlAction(0, Config.StopKey, true)
            if IsDisabledControlJustPressed(0, Config.StopKey) and not GPC.uiOpen and not GPC.placing then GPC.stop() end
            local ped = PlayerPedId()
            if c and c.type == 'emote' and GetGameTimer() > c.ends then GPC.current = nil SendNUIMessage({ action = 'current', id = nil }) end
            if c and (c.type == 'anim' or c.type == 'prop') and GetGameTimer() > (c.checkAt or 0) then
                -- foi interrompida (pulou, caiu, pegou arma...): limpa o objeto
                c.checkAt = GetGameTimer() + 600
                local a = GPO_ANIM_BY_ID[c.id]
                if a and c.started and GetGameTimer() - c.started > 1200 and not IsEntityPlayingAnim(ped, a.dict, a.anim, 3) then GPC.stop() end
            end
            if IsEntityDead(ped) then GPC.stop(true) end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- favoritos e roda
-- ---------------------------------------------------------------------------
RegisterNUICallback('setFavs', function(d, cb)
    local r = lib.callback.await('gpo:setFavs', false, d.favs or {})
    if r then GPC.favs = r end
    cb({ favs = GPC.favs })
end)

-- ---------------------------------------------------------------------------
-- teclas e comandos
-- ---------------------------------------------------------------------------
RegisterCommand(Config.PanelCommand, function() if GPC.uiOpen then GPC.close() else GPC.open() end end, false)
RegisterCommand(Config.WheelCommand, function() GPC.openWheel() end, false)
RegisterCommand(Config.SitCommand, function() GPC.open('sit') end, false)
if Config.PanelKey ~= '' then RegisterKeyMapping(Config.PanelCommand, 'Garden Poses · Painel / Panel', 'keyboard', Config.PanelKey) end
if Config.WheelKey ~= '' then RegisterKeyMapping(Config.WheelCommand, 'Garden Poses · Roda / Wheel', 'keyboard', Config.WheelKey) end

RegisterCommand(Config.EmoteCommand, function(_, args)
    local id = args[1] and args[1]:lower()
    if not id then
        local ids = {}
        for _, a in ipairs(GPO_ANIMS) do ids[#ids + 1] = a.id end
        TriggerEvent('chat:addMessage', { args = { 'Garden Poses', GPC.T('list', table.concat(ids, ', ')) } })
        return
    end
    if id == 'c' or id == 'cancel' or id == 'parar' then return GPC.stop() end
    GPC.play(id)
end, false)

-- exports para outros scripts
exports('Play', function(id) GPC.play(id) end)
exports('Stop', function() GPC.stop() end)
exports('IsBusy', function() return GPC.current ~= nil or GPC.sitting == true end)

-- ---------------------------------------------------------------------------
-- início
-- ---------------------------------------------------------------------------
local function boot()
    local d = lib.callback.await('gpo:init', false)
    if not d then return end
    GPC.favs, GPC.admin = d.favs or {}, d.admin == true
    GPC.seats = {}
    for _, s in pairs(d.seats or {}) do GPC.seats[s.id] = s end
    if GPC.onSeats then GPC.onSeats() end
end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() Wait(1500) boot() end)
RegisterNetEvent('RSGCore:Client:OnJobUpdate', function() GPC.admin = lib.callback.await('gpo:isAdmin', false) == true end)
AddEventHandler('onClientResourceStart', function(r) if r == GetCurrentResourceName() then Wait(1500) boot() end end)

RegisterNetEvent('gpo:seats', function(seats)
    GPC.seats = {}
    for _, s in pairs(seats or {}) do GPC.seats[s.id] = s end
    if GPC.onSeats then GPC.onSeats() end
    if GPC.uiOpen then SendNUIMessage({ action = 'seats', seats = uiData().seats }) end
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    dropProp()
    if GPC.current or GPC.sitting then ClearPedTasksImmediately(PlayerPedId()) end
    GPC.hint(nil)
    if GPC.uiOpen then SetNuiFocus(false, false) end
end)
