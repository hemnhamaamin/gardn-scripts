-- ============================================================================
--  Garden Delegacia · cliente (ALT no jogador, algemas, escolta, cela, balcão, central)
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('gd_lang') if k == 'pt' or k == 'en' then lang = k end end
local function notify(msg, kind) TriggerEvent('garden-ui:notify', { title = lang == 'en' and 'Garden Sheriff' or 'Garden Delegacia', description = msg, type = kind or 'info' }) end
RegisterNetEvent('gd:toast', function(msg, kind) notify(msg, kind) end)
RegisterNetEvent('gd:toggleLang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp('gd_lang', lang) TriggerServerEvent('gd:lang', lang)
    notify(lang == 'pt' and 'Idioma: Português' or 'Language: English')
end)
local W = {
    pt = { cuff = 'Algemar', uncuff = 'Tirar algemas', escort = 'Escoltar', unescort = 'Parar de escoltar', search = 'Revistar', jail = 'Prender', fine = 'Multar', record = 'Ver ficha',
        fines = 'Pagar multas', board = 'Cartazes de procurados', cuffed = 'algemado', wanted = 'procurado', working = 'Trabalhando...' },
    en = { cuff = 'Cuff', uncuff = 'Remove cuffs', escort = 'Escort', unescort = 'Stop escorting', search = 'Search', jail = 'Jail', fine = 'Fine', record = 'View record',
        fines = 'Pay fines', board = 'Wanted posters', cuffed = 'cuffed', wanted = 'wanted', working = 'Working...' },
}
local function w(k) return (W[lang] or W.pt)[k] or k end

local Places, isPolice, isChief = {}, false, false
local uiOpen, cuffed, escortBy, jailed, busy = false, false, nil, nil, false
local function hello() TriggerServerEvent('gd:lang', lang) TriggerServerEvent('gd:hello') end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', hello)
RegisterNetEvent('vorp:SelectedCharacter', hello)
CreateThread(function() Wait(2500) hello() end)
RegisterNetEvent('gd:sync', function(p) Places = p or {} end)
RegisterNetEvent('gd:role', function(p, c) isPolice, isChief = p and true or false, c and true or false end)
RegisterNetEvent('RSGCore:Client:OnJobUpdate', function() SetTimeout(500, hello) end)

-- ------------------------------------------------------------------ NUI
local function openUI(kind, data, extra)
    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', kind = kind, data = data, lang = lang, extra = extra })
end
RegisterNUICallback('close', function(_, cb) uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('gd_lang', lang) TriggerServerEvent('gd:lang', lang) end
    cb('ok')
end)
RegisterNUICallback('cb', function(d, cb)
    if type(d.name) ~= 'string' or d.name:sub(1, 3) ~= 'gd:' then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)
RegisterNUICallback('pos', function(_, cb) local p = PlayerPedId() local c = GetEntityCoords(p) cb({ x = c.x, y = c.y, z = c.z - 0.9, h = GetEntityHeading(p) }) end)
RegisterNUICallback('tp', function(d, cb)
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if x and isPolice then SetEntityCoords(PlayerPedId(), x, y, z + 0.5, false, false, false, false) end
    cb('ok')
end)
RegisterNUICallback('native', function(d, cb) TriggerServerEvent('gd:openNative', tonumber(d.target)) cb('ok') end)
RegisterNetEvent('gd:openCentral', function(d) openUI('central', d) end)

-- ------------------------------------------------------------------ algemas
local CUFF_KEYS = { 0x07CE1E61, 0xF84FA74F, 0xB2F377E8, 0xD9D0E1C0, 0x8FFC75D6, 0xCEFD9220, 0xAC4BD4F1, 0x4CC0E2FE, 0x018C47CF, 0xDB096B85, 0xE30CD707 }
local function setCuffVisual(on)
    local ped = PlayerPedId()
    pcall(function() SetEnableHandcuffs(ped, on, false) end)
    pcall(function() DisablePlayerFiring(PlayerId(), on) end)
    if on then
        SetCurrentPedWeapon(ped, joaat('WEAPON_UNARMED'), true, 0, false, false)
        ClearPedTasks(ped)
    end
end
RegisterNetEvent('gd:cuff', function(on)
    cuffed = on and true or false
    setCuffVisual(cuffed)
    if cuffed then
        CreateThread(function()
            while cuffed do
                for _, k in ipairs(CUFF_KEYS) do DisableControlAction(0, k, true) end
                local ped = PlayerPedId()
                if IsPedOnMount(ped) or IsPedInAnyVehicle(ped, false) then TaskLeaveAnyVehicle(ped, 0, 0) end
                Wait(0)
            end
        end)
    end
end)
RegisterNetEvent('gd:escort', function(by)
    escortBy = by
    local ped = PlayerPedId()
    if not by then DetachEntity(ped, true, false) return end
    CreateThread(function()
        while escortBy == by do
            local op = GetPlayerPed(GetPlayerFromServerId(by))
            if op ~= 0 and DoesEntityExist(op) then
                if not IsEntityAttachedToEntity(ped, op) then
                    AttachEntityToEntity(ped, op, 0, 0.32, 0.48, 0.0, 0.0, 0.0, 0.0, false, false, false, false, 2, true, false, false)
                end
            end
            Wait(300)
        end
        DetachEntity(ped, true, false)
    end)
end)

-- ------------------------------------------------------------------ cela
RegisterNetEvent('gd:jail', function(j)
    local first = jailed == nil
    jailed = j
    local ped = PlayerPedId()
    DoScreenFadeOut(400) Wait(450)
    SetEntityCoords(ped, j.cell.x, j.cell.y, j.cell.z, false, false, false, false)
    SetEntityHeading(ped, j.cell.h or 0.0)
    Wait(300) DoScreenFadeIn(500)
    SendNUIMessage({ action = 'jailhud', on = true, seconds = j.seconds, total = j.total, reason = j.reason, lang = lang })
    if not first then return end
    CreateThread(function()
        while jailed do
            local c = GetEntityCoords(PlayerPedId())
            local cc = jailed.cell
            if #(c - vector3(cc.x, cc.y, cc.z)) > Config.JailRadius then TriggerServerEvent('gd:escaped') Wait(3000) end
            DisableControlAction(0, 0x07CE1E61, true) DisableControlAction(0, 0xF84FA74F, true)
            Wait(0)
        end
    end)
end)
RegisterNetEvent('gd:jailTime', function(s) if jailed then jailed.seconds = s SendNUIMessage({ action = 'jailhud', on = true, seconds = s, total = jailed.total, reason = jailed.reason, lang = lang }) end end)
RegisterNetEvent('gd:release', function(pos)
    jailed = nil
    SendNUIMessage({ action = 'jailhud', on = false })
    if pos then
        DoScreenFadeOut(400) Wait(450)
        SetEntityCoords(PlayerPedId(), pos.x, pos.y, pos.z, false, false, false, false)
        SetEntityHeading(PlayerPedId(), pos.h or 0.0)
        Wait(300) DoScreenFadeIn(500)
    end
end)
local function doChore(p)
    if busy then return end
    if not lib.callback.await('gd:chore', false, p.id) then return end
    busy = true
    local ch
    for _, c in ipairs(Config.Chores) do if c.id == p.chore then ch = c end end
    local ped = PlayerPedId()
    SetEntityCoords(ped, p.x, p.y, p.z, false, false, false, false)
    SetEntityHeading(ped, p.h or 0.0)
    TaskStartScenarioInPlace(ped, joaat((ch and ch.scenario) or 'WORLD_HUMAN_BROOM_WORKING'), -1, true, false, false, false)
    SendNUIMessage({ action = 'progress', label = (ch and (lang == 'en' and ch.en or ch.pt)) or w('working'), ms = 8000 })
    Wait(8000)
    ClearPedTasks(ped)
    lib.callback.await('gd:choreDone', false)
    busy = false
end

-- ------------------------------------------------------------------ ALT
local ALT_ID = 'garden-delegacia'
local hintSig, acts
local function hint(title, items, key)
    local sig = title and ((key or title) .. '|' .. #(items or {}) .. '|' .. (items and items[1] and items[1][1] or '')) or nil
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
local info, infoFor, infoAt = nil, nil, 0
local function closestPlayer()
    local me = PlayerPedId()
    local mc = GetEntityCoords(me)
    local best, bd
    for _, pid in ipairs(GetActivePlayers()) do
        if pid ~= PlayerId() then
            local ped = GetPlayerPed(pid)
            local d = #(mc - GetEntityCoords(ped))
            if d < Config.InteractDist and (not bd or d < bd) then best, bd = GetPlayerServerId(pid), d end
        end
    end
    return best
end
local function form(kind, target)
    local d = lib.callback.await('gd:formData', false, target)
    if d then openUI(kind, d, { target = target }) end
end
local function actions(target)
    local i = info or {}
    local list = { { i.cuffed and w('uncuff') or w('cuff'), function() lib.callback.await('gd:cuff', false, target) infoAt = 0 end } }
    if i.cuffed then
        list[#list + 1] = { i.escorted and w('unescort') or w('escort'), function() lib.callback.await('gd:escort', false, target) infoAt = 0 end }
        list[#list + 1] = { w('search'), function() local d = lib.callback.await('gd:search', false, target) if d then openUI('search', d, { target = target }) end end }
    end
    if i.cuffed or not Config.JailNeedsCuffs then list[#list + 1] = { w('jail'), function() form('jail', target) end } end
    list[#list + 1] = { w('fine'), function() form('fine', target) end }
    list[#list + 1] = { w('record'), function() local d = lib.callback.await('gd:central', false) if d then openUI('central', d, { name = i.name }) end end }
    return list
end
CreateThread(function()
    while true do
        local wait = 600
        if uiOpen or busy or cuffed then hint(nil)
        else
            local shown = false
            if isPolice then
                local t = closestPlayer()
                if t then
                    wait = 250
                    if t ~= infoFor or GetGameTimer() - infoAt > 2500 then info = lib.callback.await('gd:targetInfo', false, t) infoFor, infoAt = t, GetGameTimer() end
                    if info then
                        local tag = info.cuffed and (' · ' .. w('cuffed')) or ''
                        if info.wanted then tag = tag .. ' · ' .. w('wanted') end
                        hint(info.name .. tag, actions(t), 'p' .. t .. tostring(info.cuffed) .. tostring(info.escorted))
                        shown = true
                    end
                end
            end
            if not shown and #Places > 0 then
                local pc = GetEntityCoords(PlayerPedId())
                for _, p in ipairs(Places) do
                    local d = #(pc - vector3(p.x, p.y, p.z))
                    if d < 2.0 then
                        if p.kind == 'desk' then
                            wait = 250
                            hint(p.label, {
                                { w('fines'), function() local d2 = lib.callback.await('gd:myFines', false) if d2 then openUI('fines', d2) end end },
                                { w('board'), function() local d2 = lib.callback.await('gd:board', false) if d2 then openUI('board', d2) end end },
                            }, 'd' .. p.id)
                            shown = true break
                        elseif p.kind == 'chore' and jailed then
                            wait = 250
                            local ch for _, c in ipairs(Config.Chores) do if c.id == p.chore then ch = c end end
                            hint(p.label, { { (ch and (lang == 'en' and ch.en or ch.pt)) or w('working'), function() doChore(p) end } }, 'c' .. p.id)
                            shown = true break
                        end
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
    hint(nil)
    if cuffed then setCuffVisual(false) end
    DetachEntity(PlayerPedId(), true, false)
end)
exports('IsCuffed', function() return cuffed end)
exports('IsJailed', function() return jailed ~= nil end)
