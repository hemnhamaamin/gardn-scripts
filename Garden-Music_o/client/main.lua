-- ============================================================================
--  Garden Music · cliente (fonógrafos no mundo, ALT, som por distância, painéis)
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('gm_lang') if k == 'pt' or k == 'en' then lang = k end end
local function T(k, ...) return GM_T(k, lang, ...) end
local function notify(msg, kind) TriggerEvent('garden-ui:notify', { title = T('title'), description = msg, type = kind or 'info' }) end
RegisterNetEvent('gm:toast', function(msg, kind) notify(msg, kind) end)

local Phonos, Objs, uiOpen, opts = {}, {}, false, { windOn = true, maxRange = Config.MaxRange }
local function hello() TriggerServerEvent('gm:lang', lang) TriggerServerEvent('gm:hello') end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', hello)
RegisterNetEvent('vorp:SelectedCharacter', hello)
CreateThread(function() Wait(2500) hello() end)
RegisterNetEvent('gm:toggleLang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp('gm_lang', lang) TriggerServerEvent('gm:lang', lang) notify(T('lang'))
end)

-- estado: guarda o "relógio local" de início de cada música
local function setOne(p)
    local t = GetGameTimer()
    p.localStart = p.pos and (t - p.pos * 1000) or nil
    p.windAt = p.wind and (t + p.wind * 1000) or nil
    Phonos[p.id] = p
end
RegisterNetEvent('gm:state', function(list, o)
    if o then opts = o end
    local seen = {}
    for _, p in ipairs(list or {}) do setOne(p) seen[p.id] = true end
    for id in pairs(Phonos) do if not seen[id] then Phonos[id] = nil end end
end)
RegisterNetEvent('gm:one', function(p) setOne(p) if uiOpen then SendNUIMessage({ action = 'phono', phono = p }) end end)
RegisterNetEvent('gm:gone', function(id)
    Phonos[id] = nil
    if Objs[id] and DoesEntityExist(Objs[id]) then DeleteObject(Objs[id]) end
    Objs[id] = nil
end)

-- ------------------------------------------------------------------ objetos (só perto)
local function loadModel(m)
    local h = type(m) == 'string' and joaat(m) or m
    if not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h) and h or nil
end
CreateThread(function()
    while true do
        Wait(1200)
        local pc = GetEntityCoords(PlayerPedId())
        for id, p in pairs(Phonos) do
            local d = #(pc - vector3(p.x, p.y, p.z))
            if d < 80.0 and not (Objs[id] and DoesEntityExist(Objs[id])) then
                local h = loadModel(Config.Model)
                if h then
                    local o = CreateObject(h, p.x, p.y, p.z, false, false, false, false, false)
                    SetEntityHeading(o, p.h or 0.0)
                    FreezeEntityPosition(o, true)
                    SetEntityCollision(o, true, true)
                    SetModelAsNoLongerNeeded(h)
                    Objs[id] = o
                end
            elseif d > 95.0 and Objs[id] then
                if DoesEntityExist(Objs[id]) then DeleteObject(Objs[id]) end
                Objs[id] = nil
            end
        end
    end
end)

-- ------------------------------------------------------------------ som por distância (NUI <audio>)
local interior = 0
CreateThread(function()
    while true do
        Wait(250)
        local ped = PlayerPedId()
        local pc = GetEntityCoords(ped)
        local myInt = GetInteriorFromEntity(ped)
        local t = GetGameTimer()
        local out = {}
        for id, p in pairs(Phonos) do
            if p.url and p.localStart then
                local range = p.range or Config.Range
                local d = #(pc - vector3(p.x, p.y, p.z))
                if d <= range then
                    local v = (p.volume or Config.Volume) * (1.0 - (d / range)) ^ 1.6
                    if Config.Muffle and Objs[id] and GetInteriorFromEntity(Objs[id]) ~= myInt then v = v * 0.35 end
                    local rate = 1.0
                    if opts.windOn and p.windAt then
                        local left = (p.windAt - t) / 1000.0
                        if left < 8.0 then rate = math.max(0.55, 0.55 + 0.45 * (left / 8.0)) end
                    end
                    out[#out + 1] = { id = id, url = p.url, pos = (t - p.localStart) / 1000.0, vol = v, rate = rate }
                end
            end
        end
        SendNUIMessage({ action = 'audio', list = out })
    end
end)

-- ------------------------------------------------------------------ ALT (perto só o nome; segurando ALT as opções)
local ALT_ID = 'garden-music'
local hintSig, acts
local function hint(title, items, key)
    local sig = title and ((key or title) .. #(items or {}) .. lang) or nil
    if sig == hintSig then return end
    hintSig = sig
    acts = {}
    local list = {}
    for i, it in ipairs(items or {}) do acts['a' .. i] = it[2] list[#list + 1] = { key = tostring(i), label = it[1], act = 'a' .. i } end
    TriggerEvent('garden-ui:prompts', ALT_ID, title and { title = title, alt = true, items = list } or nil)
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= ALT_ID or uiOpen then return end
    local f = acts and acts[act]
    if f then hint(nil) CreateThread(f) end
end)

local function open(kind, data)
    uiOpen = true
    hint(nil)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', kind = kind, data = data, lang = lang })
end
local function close() uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end

local function crank(p)
    local ped = PlayerPedId()
    TaskTurnPedToFaceCoord(ped, p.x, p.y, p.z, 800) Wait(700)
    local dict, anim = 'mech_inventory@crafting@fallbacks', 'full_craft_and_stow'
    RequestAnimDict(dict)
    local t = GetGameTimer() + 2000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < t do Wait(10) end
    if HasAnimDictLoaded(dict) then TaskPlayAnim(ped, dict, anim, 2.0, -2.0, -1, 1, 0, false, false, false) end
    local ok = true
    if Config.WindUp.Minigame then
        ok = exports['Garden-UI']:minigame('mash', { time = 8, label = T('crank_mg') })
    else
        Wait(2500)
    end
    ClearPedTasks(ped)
    if ok then lib.callback.await('gm:crank', false, p.id) end
end

CreateThread(function()
    while true do
        local wait = 600
        if not uiOpen then
            local pc = GetEntityCoords(PlayerPedId())
            local best, bd
            for _, p in pairs(Phonos) do
                local d = #(pc - vector3(p.x, p.y, p.z))
                if d < Config.InteractDist and (not bd or d < bd) then best, bd = p, d end
            end
            if best then
                wait = 200
                local p = best
                local title = (p.label and p.label ~= '' and p.label) or T('phono')
                if p.title then title = title .. ' · ' .. p.title end
                local items = { { T('a_open'), function() local d = lib.callback.await('gm:open', false, p.id) if d then open('phono', d) end end } }
                if opts.windOn then items[#items + 1] = { T('a_crank'), function() crank(p) end } end
                if p.url then items[#items + 1] = { T('a_stop'), function() lib.callback.await('gm:stop', false, p.id) end } end
                if not p.fixed then items[#items + 1] = { T('a_pick'), function() lib.callback.await('gm:pickup', false, p.id) end } end
                hint(title, items, 'p' .. p.id .. (p.url or ''))
            else
                hint(nil)
            end
        end
        Wait(wait)
    end
end)

-- ------------------------------------------------------------------ colocar
local function place(fixed, label)
    if GardenPlacing and GardenPlacing() then return end
    local r = GardenPlace({ title = T('place_title'), models = { Config.Model }, dist = 8.0 })
    if not r then return end
    lib.callback.await('gm:place', false, { x = r.x, y = r.y, z = r.z, h = r.h, label = label }, fixed)
end
RegisterNetEvent('gm:placeUse', function()
    if not lib.callback.await('gm:canPlace', false) then return end
    CreateThread(function() place(false) end)
end)

-- ------------------------------------------------------------------ NUI
RegisterNetEvent('gm:openAdmin', function(d) open('admin', d) end)
RegisterNUICallback('close', function(_, cb) close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('gm_lang', lang) TriggerServerEvent('gm:lang', lang) end
    cb('ok')
end)
RegisterNUICallback('cb', function(d, cb)
    if type(d.name) ~= 'string' or d.name:sub(1, 3) ~= 'gm:' then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)
RegisterNUICallback('tp', function(d, cb)
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if x then SetEntityCoords(PlayerPedId(), x, y, z + 0.5, false, false, false, false) end
    cb('ok')
end)
RegisterNUICallback('placeFixed', function(d, cb)
    cb('ok')
    close()
    CreateThread(function() place(true, d and d.label or '') end)
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, o in pairs(Objs) do if DoesEntityExist(o) then DeleteObject(o) end end
    hint(nil)
end)
