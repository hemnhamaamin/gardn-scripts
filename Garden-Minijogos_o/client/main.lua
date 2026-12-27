-- ============================================================================
--  Garden Mini-jogos · cliente (export Play, estações com ALT, central)
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('mg_lang') if k == 'pt' or k == 'en' then lang = k end end
local function notify(msg, kind) TriggerEvent('garden-ui:notify', { title = 'Garden Mini-jogos', description = msg, type = kind or 'info' }) end
RegisterNetEvent('mg:toast', function(msg, kind) notify(msg, kind) end)
RegisterNetEvent('mg:toggleLang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp('mg_lang', lang) TriggerServerEvent('mg:lang', lang)
    notify(lang == 'pt' and 'Idioma: Português' or 'Language: English')
end)

local Presets, Stations, uiOpen, playing = {}, {}, false, nil
local function hello() TriggerServerEvent('mg:lang', lang) TriggerServerEvent('mg:hello') end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', hello)
RegisterNetEvent('vorp:SelectedCharacter', hello)
CreateThread(function() Wait(2500) hello() end)
RegisterNetEvent('mg:sync', function(pr, st)
    Presets = {}
    for _, p in ipairs(pr or {}) do Presets[p.name] = p end
    Stations = st or {}
end)

-- ------------------------------------------------------------------ jogar
local resultId, started = 0, 0
local function finish(id, ok)
    if playing and id == resultId then local p = playing playing = nil p:resolve(ok and true or false) end
end
local function Play(gameOrPreset, opts)
    if playing or type(gameOrPreset) ~= 'string' then return false end
    opts = type(opts) == 'table' and opts or {}
    local game = gameOrPreset
    local p = Presets[gameOrPreset]
    if p then
        game = p.game
        opts.difficulty = opts.difficulty or p.difficulty
        opts.time = opts.time or p.time
        opts.label = opts.label or ((lang == 'en' and p.label_en ~= '' and p.label_en) or p.label_pt)
    end
    resultId = resultId + 1
    local myId = resultId
    local prom = promise.new()
    playing = prom
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({ action = 'play', game = game, opts = opts, lang = lang, id = myId })
    -- seguranças: a tela não respondeu em 4 s, o tempo passou ou o jogador morreu = solta o foco
    CreateThread(function()
        local t0, limit = GetGameTimer(), ((tonumber(opts.time) or 30) + 8) * 1000
        while playing == prom do
            local e = GetGameTimer() - t0
            if (e > 4000 and started ~= myId) or e > limit or IsEntityDead(PlayerPedId()) then
                SendNUIMessage({ action = 'stop' })
                finish(myId, false)
                break
            end
            Wait(250)
        end
    end)
    local ok = Citizen.Await(prom)
    if uiOpen then SetNuiFocus(true, true) elseif not playing then SetNuiFocus(false, false) end
    return ok
end
exports('Play', Play)
exports('IsPlaying', function() return playing ~= nil end)
RegisterNUICallback('result', function(d, cb)
    cb('ok')
    finish(tonumber(d.id), d.ok)
end)
RegisterNUICallback('started', function(d, cb) started = tonumber(d.id) or 0 cb('ok') end)
RegisterNetEvent('mg:playFor', function(id, gameOrPreset, opts)
    CreateThread(function() local ok = Play(gameOrPreset, opts) TriggerServerEvent('mg:playForResult', id, ok) end)
end)

RegisterNetEvent('mg:try', function(game, diff)
    if uiOpen or playing then return end
    local label = nil
    for _, g in ipairs(Config.Games) do if g.id == game then label = lang == 'en' and g.en or g.pt end end
    CreateThread(function()
        local opts = { difficulty = diff, label = label }
        if label then opts.difficulty, opts.time = diff or 2, 30 end
        local ok = Play(game, opts)
        notify(ok and (lang == 'en' and 'Success!' or 'Conseguiu!') or (lang == 'en' and 'Failed.' or 'Falhou.'), ok and 'success' or 'error')
    end)
end)

-- ------------------------------------------------------------------ estações (ALT)
local ALT_ID = 'garden-minijogos'
local hintSig, acts
local function hint(title, items, key)
    local sig = title and ((key or title) .. #(items or {})) or nil
    if sig == hintSig then return end
    hintSig = sig
    acts = {}
    local list = {}
    for i, it in ipairs(items or {}) do acts['a' .. i] = it[2] list[#list + 1] = { key = tostring(i), label = it[1], act = 'a' .. i } end
    TriggerEvent('garden-ui:prompts', ALT_ID, title and { title = title, alt = true, items = list } or nil)
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= ALT_ID or uiOpen or playing then return end
    local f = acts and acts[act]
    if f then hint(nil) CreateThread(f) end
end)
local function useStation(s)
    local r = lib.callback.await('mg:stationStart', false, s.id)
    if not r then return end
    local ped = PlayerPedId()
    TaskTurnPedToFaceCoord(ped, s.x, s.y, s.z, 700) Wait(600)
    local dict, anim = 'mech_inventory@crafting@fallbacks', 'full_craft_and_stow'
    RequestAnimDict(dict)
    local t = GetGameTimer() + 2000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < t do Wait(10) end
    if HasAnimDictLoaded(dict) then TaskPlayAnim(ped, dict, anim, 2.0, -2.0, -1, 1, 0, false, false, false) end
    local ok = Play(r.game, r.opts)
    ClearPedTasks(ped)
    lib.callback.await('mg:stationEnd', false, r.tok, ok)
end
CreateThread(function()
    while true do
        local wait = 700
        if not uiOpen and not playing and #Stations > 0 then
            local pc = GetEntityCoords(PlayerPedId())
            local best, bd
            for _, s in ipairs(Stations) do
                local d = #(pc - vector3(s.x, s.y, s.z))
                if d < Config.InteractDist and (not bd or d < bd) then best, bd = s, d end
            end
            if best then
                wait = 200
                local s = best
                hint(s.title, { { lang == 'en' and 'Try it' or 'Tentar', function() useStation(s) end } }, 's' .. s.id)
            else hint(nil) end
        elseif playing then hint(nil) end
        Wait(wait)
    end
end)

-- ------------------------------------------------------------------ central
RegisterNetEvent('mg:openAdmin', function(d)
    uiOpen = true
    hint(nil)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', kind = 'admin', data = d, lang = lang })
end)
RegisterNUICallback('close', function(_, cb) uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('mg_lang', lang) TriggerServerEvent('mg:lang', lang) end
    cb('ok')
end)
RegisterNUICallback('cb', function(d, cb)
    if type(d.name) ~= 'string' or d.name:sub(1, 3) ~= 'mg:' then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)
RegisterNUICallback('pos', function(_, cb) local c = GetEntityCoords(PlayerPedId()) cb({ x = c.x, y = c.y, z = c.z - 0.9 }) end)
RegisterNUICallback('tp', function(d, cb)
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if x then SetEntityCoords(PlayerPedId(), x, y, z + 0.5, false, false, false, false) end
    cb('ok')
end)
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    hint(nil)
    if uiOpen or playing then SetNuiFocus(false, false) end
end)
