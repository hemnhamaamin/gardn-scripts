-- ============================================================================
--  Garden Foto · cliente (núcleo) / client (core)
--   Abre e fecha o Modo Foto, guarda o estado, esconde as interfaces, fala com a tela.
--   Opens/closes photo mode, holds state, hides HUDs, talks to the window.
-- ============================================================================
GFO = { on = false, edit = false, clean = false, staff = false, upload = false, shooting = false }
local KVP_LANG, KVP_PRESETS, KVP_LAST, KVP_SPOTS = 'gfo:lang', 'gfo:presets', 'gfo:last', 'gfo:spots'

-- idioma / language
local lang = GetResourceKvpString(KVP_LANG) or Config.Language or 'pt'
function GFO.lang() return lang end
function GFO.T(key, ...) return LT(lang, key, ...) end
function GFO.notify(msg, kind) ClientBridge.Notify(msg, kind) end

function GFO.nui(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

-- estado (o que a câmera e o mundo usam) / state used by camera & world
local C = Config.Camera
GFO.defaults = {
    mode = 'free', speed = C.Speed, smooth = C.Smooth, sens = C.Sensitivity, fov = C.Fov, roll = 0.0,
    lookMe = false, shake = 0.0, mblur = 0.0,
    filter = 'none', filterStr = 1.0, grade = 'none', gradeStr = 1.0,
    dof = false, dofAuto = true, focus = 5.0, depth = 2.5,
    bars = 'off', barColor = '#000000',
    timeOn = false, hour = 18, minute = 30, weatherOn = false, weather = 'SUNNY',
    hideMe = false, hideOthers = false, freezeMe = true, expr = 'none', lookCam = false,
    timer = 0,
    clearAir = false,
    blurBg = false, blurStr = 0.7,
}
GFO.st = {}
for k, v in pairs(GFO.defaults) do GFO.st[k] = v end
GFO.lights = {}

-- avisa os módulos / module hooks
local hooks = { open = {}, close = {}, set = {} }
function GFO.on_(ev, fn) hooks[ev][#hooks[ev] + 1] = fn end
local function fire(ev, ...) for _, fn in ipairs(hooks[ev]) do local ok, e = pcall(fn, ...) if not ok then print('[Garden-Foto] ' .. tostring(e)) end end end

function GFO.set(k, v, silent)
    if GFO.defaults[k] == nil then return end
    local d = GFO.defaults[k]
    if type(d) == 'number' then v = tonumber(v) or d
    elseif type(d) == 'boolean' then v = v == true
    else v = tostring(v or d) end
    GFO.st[k] = v
    fire('set', k, v)
    if not silent then GFO.nui('st', { k = k, v = v }) end
end

-- kvp json
local function kget(key, def)
    local s = GetResourceKvpString(key)
    if not s or s == '' then return def end
    local ok, v = pcall(json.decode, s)
    return ok and v or def
end
local function kput(key, v) SetResourceKvp(key, json.encode(v)) end
GFO.kget, GFO.kput = kget, kput

-- permissão pelo servidor / permission from the server
local pending
RegisterNetEvent('gfo:res', function(r)
    if pending then local cb = pending pending = nil cb(r) end
end)
local function ask(cb)
    pending = cb
    TriggerServerEvent('gfo:req')
    SetTimeout(4000, function() if pending == cb then pending = nil cb({ ok = false, timeout = true }) end end)
end

local function blocked()
    local ped = PlayerPedId()
    local b = Config.Blocked or {}
    if b.dead and (IsEntityDead(ped) or IsPedDeadOrDying(ped, true)) then return true end
    if b.vehicle and IsPedInAnyVehicle(ped, false) then return true end
    if b.mount and IsPedOnMount(ped) then return true end
    if b.swimming and IsPedSwimming(ped) then return true end
    if b.combat then local ok, r = pcall(IsPedInCombat, ped, 0) if ok and r then return true end end
    return false
end

-- esconde as outras interfaces / hide other HUDs
local function hideOthers(on)
    LocalPlayer.state:set('photoMode', on, false)
    -- Garden-Hud, Spawner e Ped Editor usam este estado para sumir / Garden HUDs hide with this state
    LocalPlayer.state:set('gardenHideHud', on, false)
    TriggerEvent('garden:photoMode', on)
    for _, ev in ipairs(Config.HideEvents or {}) do
        local name = on and ev[1] or ev[2]
        if name and name ~= '' then pcall(TriggerEvent, name) end
    end
end

function GFO.lookData()
    local L = {}
    local function pick(list) local out = {} for _, f in ipairs(list) do out[#out + 1] = { id = f.id, group = f.group, label = LL(f.label, lang) } end return out end
    L.filters = pick(Config.Filters)
    L.grades = pick(Config.Grades)
    L.weathers = Config.Weathers
    L.expr = pick(Config.Expressions)
    L.scen = pick(Config.Scenarios)
    L.poses = {}
    for _, g in ipairs(Config.PoseGroups) do L.poses[#L.poses + 1] = { id = g.id, label = LL(g.label, lang), n = g.n } end
    L.lenses = Config.Lenses
    L.cam = { fovMin = C.FovMin, fovMax = C.FovMax }
    L.maxLights = Config.MaxLights
    L.year = Config.StampYear
    L.gallery = Config.Gallery.Enabled and GetResourceState('screenshot-basic') == 'started'
    L.upload = GFO.upload
    L.keysHelp = true
    return L
end

-- abrir / open
function GFO.open(withPanel)
    if GFO.on then
        if withPanel then GFO.setEdit(true) end
        return
    end
    if blocked() then GFO.notify(GFO.T('blocked'), 'error') return end
    ask(function(r)
        if not r or not r.ok then GFO.notify(GFO.T('no_perm'), 'error') return end
        if GFO.on then return end
        GFO.on, GFO.staff, GFO.upload = true, r.staff == true, r.upload == true
        GFO.clean, GFO.edit = false, false
        hideOthers(true)
        fire('open')
        GFO.nui('open', {
            lang = lang, st = GFO.st, data = GFO.lookData(),
            presets = kget(KVP_PRESETS, {}), last = kget(KVP_LAST, nil), spots = kget(KVP_SPOTS, {}),
            panel = withPanel == true, staff = GFO.staff,
        })
        if withPanel then GFO.setEdit(true) end
    end)
end

function GFO.close()
    if not GFO.on then return end
    GFO.on = false
    GFO.edit, GFO.clean = false, false
    SetNuiFocus(false, false)
    fire('close')
    hideOthers(false)
    GFO.nui('close')
end

-- painel com mouse (edição) / panel with mouse (editing)
function GFO.setEdit(on)
    if not GFO.on then return end
    GFO.edit = on == true
    if GFO.edit then GFO.clean = false end
    if GFO.ui.navOff then GFO.ui.navOff() end
    SetNuiFocus(GFO.edit, GFO.edit)
    GFO.nui('edit', { on = GFO.edit, clean = GFO.clean })
end
function GFO.setClean(on)
    if not GFO.on then return end
    GFO.clean = on == true
    if GFO.clean and GFO.edit then GFO.edit = false SetNuiFocus(false, false) end
    GFO.nui('edit', { on = GFO.edit, clean = GFO.clean })
end

-- comandos / commands
RegisterCommand(Config.Command, function()
    if GFO.on then GFO.close() else GFO.open(true) end
end, false)
RegisterCommand(Config.FreecamCommand, function()
    if GFO.on then GFO.close() else GFO.open(false) end
end, false)
RegisterCommand(Config.LangCommand, function(_, args)
    local l = (args[1] or ''):lower()
    if l ~= 'pt' and l ~= 'en' then l = lang == 'pt' and 'en' or 'pt' end
    lang = l
    SetResourceKvp(KVP_LANG, l)
    GFO.notify(GFO.T('lang_set'), 'success')
    if GFO.on then GFO.nui('lang', { lang = lang, data = GFO.lookData() }) end
end, false)
if Config.Key and Config.Key ~= '' then
    RegisterKeyMapping(Config.Command, 'Garden Foto', 'keyboard', Config.Key)
end
-- outros scripts (ex.: /freecam do TesterPanel) / other scripts
AddEventHandler('garden-foto:toggle', function(kind)
    if GFO.on then GFO.close() else GFO.open(kind ~= 'freecam') end
end)
exports('IsActive', function() return GFO.on end)
exports('Open', function(panel) GFO.open(panel ~= false) end)
exports('Close', function() GFO.close() end)

-- NUI
local NUI = {}
GFO.ui = NUI
local function cb(name, fn)
    RegisterNUICallback(name, function(d, reply)
        local ok, r = pcall(fn, d or {})
        if not ok then print('[Garden-Foto] nui ' .. name .. ': ' .. tostring(r)) end
        reply(ok and r or { ok = false })
    end)
end
cb('set', function(d)
    if type(d.many) == 'table' then
        for k, v in pairs(d.many) do GFO.set(k, v, true) end
    else
        GFO.set(d.k, d.v, true)
    end
    return { ok = true }
end)
cb('edit', function(d) GFO.setEdit(d.on == true) return { ok = true } end)
cb('clean', function(d) GFO.setClean(d.on == true) return { ok = true } end)
cb('close', function() GFO.close() return { ok = true } end)
cb('presets', function(d) if type(d.list) == 'table' then kput(KVP_PRESETS, d.list) end return { ok = true } end)
cb('last', function(d) if type(d.look) == 'table' then kput(KVP_LAST, d.look) end return { ok = true } end)
cb('lang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp(KVP_LANG, lang)
    return { ok = true, lang = lang, data = GFO.lookData() }
end)
cb('act', function(d)
    local fn = NUI[tostring(d.op or '')]
    if not fn then return { ok = false } end
    return fn(d) or { ok = true }
end)

-- tela grande demais / stop when the resource stops
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if GFO.on then GFO.close() end
end)

-- morreu / entrou no cavalo: fecha / died: close
CreateThread(function()
    while true do
        Wait(500)
        if GFO.on then
            local ped = PlayerPedId()
            if IsEntityDead(ped) then GFO.close() end
        end
    end
end)

CreateThread(function()
    Wait(2000)
    TriggerEvent('chat:addSuggestion', '/' .. Config.Command, GFO.T('sug_foto'), {})
    TriggerEvent('chat:addSuggestion', '/' .. Config.FreecamCommand, GFO.T('sug_free'), {})
    TriggerEvent('chat:addSuggestion', '/' .. Config.LangCommand, GFO.T('sug_lang'), { { name = 'pt|en', help = '' } })
end)
