-- ============================================================================
--  Garden Gazette · cliente (bancas, jornaleiros, ALT, leitura, EXTRA!, NUI)
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('gz_lang') if k == 'pt' or k == 'en' then lang = k end end
local function notify(msg, kind) TriggerEvent('garden-ui:notify', { title = 'Garden Gazette', description = msg, type = kind or 'info' }) end
RegisterNetEvent('gz:toast', function(msg, kind) notify(msg, kind) end)
RegisterNetEvent('gz:toggleLang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp('gz_lang', lang) TriggerServerEvent('gz:lang', lang)
    notify(lang == 'pt' and 'Idioma: Português' or 'Language: English')
end)
local W = { pt = { open = 'Ver a banca', buy = 'Comprar o jornal', ad = 'Publicar classificado', blip = 'Banca de jornal' },
            en = { open = 'Browse the stand', buy = 'Buy the paper', ad = 'Post a classified', blip = 'Newsstand' } }
local function w(k) return (W[lang] or W.pt)[k] or k end

local Stands, Peds, Blips, uiOpen, paperName = {}, {}, {}, false, 'Garden Gazette'
local function hello() TriggerServerEvent('gz:lang', lang) TriggerServerEvent('gz:hello') end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', hello)
RegisterNetEvent('vorp:SelectedCharacter', hello)
CreateThread(function() Wait(2500) hello() end)

local function loadModel(m)
    local h = type(m) == 'number' and m or joaat(m)
    if not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h) and h or nil
end
local function spawnPed(model, x, y, z, h)
    local m = loadModel(model) or loadModel(Config.StandModels[1])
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
local function clearBlips() for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end Blips = {} end
local function makeBlips()
    clearBlips()
    for _, s in ipairs(Stands) do
        if s.blip then
            local b = BlipAddForCoords(1664425300, s.x + 0.0, s.y + 0.0, s.z + 0.0)
            SetBlipSprite(b, joaat('blip_shop_store'), true)
            Citizen.InvokeNative(0x9CB1A1623062F402, b, w('blip'))
            Blips[s.id] = b
        end
    end
end
RegisterNetEvent('gz:stands', function(list, name)
    for _, e in pairs(Peds) do if DoesEntityExist(e) then DeleteEntity(e) end end
    Peds, Stands = {}, list or {}
    paperName = name or paperName
    makeBlips()
end)
CreateThread(function()
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        for _, s in ipairs(Stands) do
            local d = #(pc - vector3(s.x, s.y, s.z))
            if d < 60.0 and not Peds[s.id] then Peds[s.id] = spawnPed(s.model, s.x, s.y, s.z, s.h or 0.0)
            elseif d > 80.0 and Peds[s.id] then if DoesEntityExist(Peds[s.id]) then DeleteEntity(Peds[s.id]) end Peds[s.id] = nil end
        end
        Wait(1500)
    end
end)

-- ------------------------------------------------------------------ NUI
local function openUI(kind, data, extra)
    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', kind = kind, data = data, extra = extra, lang = lang })
end
local function closeUI() uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end
RegisterNUICallback('close', function(_, cb) closeUI() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('gz_lang', lang) TriggerServerEvent('gz:lang', lang) makeBlips() end
    cb('ok')
end)
RegisterNUICallback('cb', function(d, cb)
    if type(d.name) ~= 'string' or d.name:sub(1, 3) ~= 'gz:' then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)
RegisterNUICallback('tp', function(d, cb)
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if x then SetEntityCoords(PlayerPedId(), x, y, z + 0.5, false, false, false, false) end
    cb('ok')
end)
RegisterNetEvent('gz:open', function(kind, d) openUI(kind, d) end)

-- ler o jornal: animação nativa de leitura enquanto a NUI está aberta
local reading = false
RegisterNetEvent('gz:read', function(paper)
    openUI('paper', paper)
    if reading then return end
    reading = true
    CreateThread(function()
        local ped = PlayerPedId()
        if not IsPedInAnyVehicle(ped, false) and not IsPedOnMount(ped) then
            TaskStartScenarioInPlace(ped, joaat('WORLD_HUMAN_READ_NEWSPAPER'), -1, true, false, false, false)
        end
        while uiOpen do Wait(250) end
        if not IsPedInAnyVehicle(ped, false) and not IsPedOnMount(ped) then ClearPedTasks(ped) end
        reading = false
    end)
end)

-- EXTRA! aviso na tela para todos quando a redação marca a edição como urgente
RegisterNetEvent('gz:breaking', function(b)
    SendNUIMessage({ action = 'breaking', data = b, lang = lang })
    notify(b.text, 'info')
end)

-- ------------------------------------------------------------------ ALT
local ALT_ID = 'garden-gazeta'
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
local function stand(view)
    local r = lib.callback.await('gz:stand', false)
    if r then openUI('stand', r, view) end
end
CreateThread(function()
    while true do
        local wait = 600
        if uiOpen then hint(nil)
        else
            local pc = GetEntityCoords(PlayerPedId())
            local shown = false
            for _, s in ipairs(Stands) do
                if #(pc - vector3(s.x, s.y, s.z)) < 2.4 then
                    wait = 250
                    hint(s.label, { { w('buy'), function() stand('buy') end }, { w('ad'), function() stand('ad') end }, { w('open'), function() stand('back') end } }, 's' .. s.id)
                    shown = true break
                end
            end
            if not shown then hint(nil) end
        end
        Wait(wait)
    end
end)
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, e in pairs(Peds) do if DoesEntityExist(e) then DeleteEntity(e) end end
    clearBlips()
    hint(nil)
    if uiOpen then SetNuiFocus(false, false) end
end)
