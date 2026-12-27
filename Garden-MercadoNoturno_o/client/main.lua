-- ============================================================================
--  Garden Mercado Noturno · cliente (barracas, vendedor, informantes, ALT, alerta, NUI)
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('gm_lang') if k == 'pt' or k == 'en' then lang = k end end
local function notify(msg, kind) TriggerEvent('garden-ui:notify', { title = lang == 'en' and 'Garden Night Market' or 'Garden Mercado Noturno', description = msg, type = kind or 'info' }) end
RegisterNetEvent('gm:toast', function(msg, kind) notify(msg, kind) end)
RegisterNetEvent('gm:toggleLang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp('gm_lang', lang) TriggerServerEvent('gm:lang', lang)
    notify(lang == 'pt' and 'Idioma: Português' or 'Language: English')
end)
local W = { pt = { talk = 'Falar com o vendedor', rumor = 'Comprar um boato', ask = 'Perguntar sobre o mercado', waypoint = 'Marcado no mapa: %s' },
            en = { talk = 'Talk to the vendor', rumor = 'Buy a rumor', ask = 'Ask about the market', waypoint = 'Marked on the map: %s' } }
local function w(k) return (W[lang] or W.pt)[k] or k end

local Stalls, Built, Informants, InfPeds, uiOpen = {}, {}, {}, {}, false
local function hello() TriggerServerEvent('gm:lang', lang) TriggerServerEvent('gm:hello') end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', hello)
RegisterNetEvent('vorp:SelectedCharacter', hello)
CreateThread(function() Wait(2500) hello() end)

-- relógio do jogo para o servidor (modo 'game')
CreateThread(function()
    while true do
        if Config.Clock == 'game' then TriggerServerEvent('gm:clock', GetClockHours()) end
        Wait(30000)
    end
end)

-- ------------------------------------------------------------------ modelos e entidades
local function loadModel(m)
    local h = type(m) == 'number' and m or joaat(m)
    if not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h) and h or nil
end
local function groundZ(x, y, z) local ok, gz = GetGroundZFor_3dCoord(x, y, z + 1.5, false) return ok and gz or z end
local function prop(model, x, y, z, h)
    local m = loadModel(model)
    if not m then return nil end
    local o = CreateObject(m, x, y, groundZ(x, y, z), false, false, false, false, false)
    SetEntityHeading(o, h) FreezeEntityPosition(o, true) SetModelAsNoLongerNeeded(m)
    return o
end
local function ped(model, x, y, z, h)
    local m = loadModel(model) or loadModel(Config.VendorModels[1])
    if not m then return nil end
    local e = CreatePed(m, x, y, z, h, false, false, false, false)
    Citizen.InvokeNative(0x283978A15512B2FE, e, true) -- roupa aleatória (sem isso fica invisível)
    SetEntityAsMissionEntity(e, true, true)
    SetBlockingOfNonTemporaryEvents(e, true)
    SetEntityInvincible(e, true)
    FreezeEntityPosition(e, true)
    SetModelAsNoLongerNeeded(m)
    return e
end
local function off(x, y, h, fwd, side) local r = math.rad(h) return x - math.sin(r) * fwd + math.cos(r) * side, y + math.cos(r) * fwd + math.sin(r) * side end
local function clear(b) if not b then return end for _, e in ipairs(b.ents or {}) do if DoesEntityExist(e) then DeleteEntity(e) end end end
local function build(s)
    local b = { s = s, ents = {} }
    local h = s.h or 0.0
    local P = Config.StallProps
    -- vendedor no ponto, mesa à frente, lampiões nos lados, caixotes atrás
    local v = ped(s.model, s.x, s.y, s.z, h)
    if v then b.ents[#b.ents + 1] = v b.ped = v end
    local tx, ty = off(s.x, s.y, h, 1.0, 0.0)
    b.ents[#b.ents + 1] = prop(P.table, tx, ty, s.z, h)
    for _, sd in ipairs({ -1.6, 1.6 }) do local lx, ly = off(s.x, s.y, h, 0.9, sd) b.ents[#b.ents + 1] = prop(P.lantern, lx, ly, s.z, h) end
    for i, sd in ipairs({ -1.1, 0.0, 1.2 }) do local cx, cy = off(s.x, s.y, h, -1.2, sd) b.ents[#b.ents + 1] = prop(P.crate, cx, cy, s.z, h + i * 17.0) end
    return b
end
RegisterNetEvent('gm:stalls', function(list)
    local seen = {}
    for _, s in ipairs(list or {}) do
        seen[s.id] = true
        local old = Built[s.id]
        if not old or old.s.x ~= s.x or old.s.y ~= s.y or old.s.model ~= s.model then clear(old) Built[s.id] = build(s) end
    end
    for id, b in pairs(Built) do if not seen[id] then clear(b) Built[id] = nil end end
    Stalls = list or {}
end)
RegisterNetEvent('gm:informants', function(list)
    Informants = list or {}
    for _, e in pairs(InfPeds) do if DoesEntityExist(e) then DeleteEntity(e) end end
    InfPeds = {}
end)
-- informantes aparecem quando o jogador chega perto
CreateThread(function()
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        for _, p in ipairs(Informants) do
            local d = #(pc - vector3(p.x, p.y, p.z))
            if d < 60.0 and not InfPeds[p.id] then InfPeds[p.id] = ped(p.model, p.x, p.y, p.z, p.h or 0.0)
            elseif d > 80.0 and InfPeds[p.id] then if DoesEntityExist(InfPeds[p.id]) then DeleteEntity(InfPeds[p.id]) end InfPeds[p.id] = nil end
        end
        Wait(1500)
    end
end)

-- ------------------------------------------------------------------ alerta à lei
RegisterNetEvent('gm:alert', function(a)
    notify(a.text, 'error')
    local b = BlipAddForCoords(1664425300, a.x + 0.0, a.y + 0.0, a.z + 0.0)
    SetBlipSprite(b, joaat('blip_ambient_law'), true)
    BlipAddModifier(b, joaat('BLIP_MODIFIER_MP_COLOR_8'))
    Citizen.InvokeNative(0x9CB1A1623062F402, b, lang == 'en' and 'Suspicious activity' or 'Movimento suspeito')
    SetTimeout((a.secs or 90) * 1000, function() if DoesBlipExist(b) then RemoveBlip(b) end end)
end)

-- ------------------------------------------------------------------ NUI
local function openUI(kind, data)
    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', kind = kind, data = data, lang = lang, hour = GetClockHours(), minute = GetClockMinutes() })
end
local function closeUI() uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end
RegisterNUICallback('close', function(_, cb) closeUI() cb('ok') end)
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
RegisterNUICallback('waypoint', function(d, cb)
    local x, y = tonumber(d.x), tonumber(d.y)
    if x then
        pcall(function()
            Citizen.InvokeNative(0x6563C0B1E1E6C1CE)                                                    -- limpa a rota anterior
            Citizen.InvokeNative(0x3D3D15AF7BCAAF83, joaat('COLOR_RED'), true, true)                      -- START_GPS_MULTI_ROUTE
            Citizen.InvokeNative(0x64C59DD6834FA942, x + 0.0, y + 0.0, (tonumber(d.z) or 0.0) + 0.0, false) -- ADD_POINT_TO_GPS_MULTI_ROUTE
            Citizen.InvokeNative(0x4426D65E029A4DC0, true)                                              -- SET_GPS_MULTI_ROUTE_RENDER
        end)
        notify(w('waypoint'):format(d.name or ''))
    end
    cb('ok')
end)
RegisterNetEvent('gm:openCentral', function(d) openUI('central', d) end)

local function talk(id)
    local r = lib.callback.await('gm:talk', false, id)
    if not r then return end
    if r.pass then openUI('pass', r) else openUI('market', r.market) end
end
local function informant()
    local r = lib.callback.await('gm:informant', false)
    if r then openUI('rumor', r) end
end

-- ------------------------------------------------------------------ ALT
local ALT_ID = 'garden-mercadonoturno'
local hintSig, acts
local function hint(title, items, key)
    local sig = title and ((key or title) .. '|' .. #(items or {})) or nil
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
    if f then hintSig = nil CreateThread(f) end
end)
CreateThread(function()
    while true do
        local wait = 600
        if uiOpen then hint(nil)
        else
            local pc = GetEntityCoords(PlayerPedId())
            local shown = false
            for _, s in ipairs(Stalls) do
                local tx, ty = off(s.x, s.y, s.h or 0.0, 1.0, 0.0)
                if #(pc - vector3(tx, ty, s.z)) < 2.6 then
                    wait = 250
                    hint(s.name, { { w('talk'), function() talk(s.id) end } }, 'm' .. s.id)
                    shown = true break
                end
            end
            if not shown then
                for _, p in ipairs(Informants) do
                    if #(pc - vector3(p.x, p.y, p.z)) < 2.2 then
                        wait = 250
                        hint(p.label, { { w('rumor'), informant } }, 'i' .. p.id)
                        shown = true break
                    end
                end
            end
            if not shown then hint(nil) end
        end
        Wait(wait)
    end
end)
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, b in pairs(Built) do clear(b) end
    for _, e in pairs(InfPeds) do if DoesEntityExist(e) then DeleteEntity(e) end end
    hint(nil)
end)
