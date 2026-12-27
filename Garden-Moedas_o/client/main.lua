-- ============================================================================
--  Garden Moedas · cliente
-- ============================================================================
local open = false
local myLang = Config.Language

local function notify(msg, kind)
    TriggerEvent('garden-ui:notify', { title = T('title', myLang), description = msg, type = kind or 'info', duration = 4500 })
end
RegisterNetEvent('gardenmo:notify', function(msg, kind) notify(msg, kind) end)

-- dados fixos que a tela precisa (moedas, páginas, raridades)
local function staticData()
    local stamps = {}
    for _, s in ipairs(Config.Stamps) do stamps[#stamps + 1] = { id = s.id, page = s.page, rarity = s.rarity, name = s.name } end
    local rar = {}
    for _, r in ipairs(Config.Rarity) do rar[#rar + 1] = { id = r.id, label = r.label, chance = r.chance } end
    return { stamps = stamps, pages = Config.Pages, rarity = rar }
end

local function show(action, data)
    data = data or {}
    data.lang = data.lang or myLang
    data.static = staticData()
    open = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = action, data = data })
end

RegisterNetEvent('gardenmo:album', function(data) show('album', data) end)
RegisterNetEvent('gardenmo:case', function(data) show('case', data) end)
RegisterNetEvent('gardenmo:reveal', function(data)
    -- som curto ao abrir o lote
    PlaySoundFrontend('INFO', 'HUD_SHOP_SOUNDSET', true, 0)
    show('reveal', data)
end)

RegisterNUICallback('close', function(_, cb)
    open = false
    SetNuiFocus(false, false)
    cb('ok')
end)
RegisterNUICallback('paste', function(d, cb)
    if d and type(d.id) == 'string' then TriggerServerEvent('gardenmo:paste', d.id) end
    cb('ok')
end)
RegisterNUICallback('caseOp', function(d, cb)
    if d and (d.op == 'put' or d.op == 'take' or d.op == 'putall') then TriggerServerEvent('gardenmo:caseOp', d.op, d.id) end
    cb('ok')
end)
RegisterNUICallback('album', function(_, cb) TriggerServerEvent('gardenmo:refresh') cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d and (d.lang == 'pt' or d.lang == 'en') then myLang = d.lang TriggerServerEvent('gardenmo:lang', d.lang) end
    cb('ok')
end)
RegisterNUICallback('sound', function(d, cb)
    local s = d and d.s
    if s == 'tick' then PlaySoundFrontend('gender_right', 'RDRO_Character_Creator_Sounds', true, 0)
    elseif s == 'reveal' then PlaySoundFrontend('Ready_Up_Flash', 'RDRO_In_Game_Menu_Sounds', true, 0)
    elseif s == 'rare' then PlaySoundFrontend('REWARD_NEW_GUN', 'HUD_REWARD_SOUNDSET', true, 0)
    elseif s == 'paste' then PlaySoundFrontend('SELECT', 'HUD_SHOP_SOUNDSET', true, 0)
    elseif s == 'page' then PlaySoundFrontend('INFO_HIDE', 'Ledger_Sounds', true, 0) end
    cb('ok')
end)

RegisterCommand('moedas_idioma', function(_, args)
    local l = args[1] == 'en' and 'en' or 'pt'
    myLang = l
    TriggerServerEvent('gardenmo:lang', l)
    notify(T('lang_set', l))
end, false)

-- ---------------------------------------------------------------- recado secreto
RegisterNetEvent('gardenmo:secret', function(data) show('secret', data) end)
RegisterNUICallback('secretSend', function(d, cb)
    if d and type(d.id) == 'string' then TriggerServerEvent('gardenmo:secretSend', d.id, tostring(d.text or '')) end
    open = false
    SetNuiFocus(false, false)
    cb('ok')
end)
RegisterNUICallback('secretAlbum', function(d, cb) TriggerServerEvent('gardenmo:refresh') cb('ok') end)
-- quem recebe: a moeda aparece só na tela dela, sem travar o mouse
RegisterNetEvent('gardenmo:secretGot', function(data)
    data = data or {}
    data.lang = data.lang or myLang
    data.static = staticData()
    PlaySoundFrontend('SELECT', 'HUD_SHOP_SOUNDSET', true, 0)
    SendNUIMessage({ action = 'secretGot', data = data })
end)
-- mãozinha de quem passa (gesto curto)
RegisterNetEvent('gardenmo:secretAnim', function()
    local ped = PlayerPedId()
    local dict, name = 'mech_inventory@item@pocketwatch@unarmed@base', 'inspect_base'
    RequestAnimDict(dict)
    local t = GetGameTimer() + 1500
    while not HasAnimDictLoaded(dict) and GetGameTimer() < t do Wait(20) end
    if HasAnimDictLoaded(dict) then
        TaskPlayAnim(ped, dict, name, 4.0, -4.0, 1400, 49, 0, false, false, false)
        RemoveAnimDict(dict)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and open then SetNuiFocus(false, false) end
end)
