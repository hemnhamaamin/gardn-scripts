-- ============================================================================
--  Garden Selos · cliente
-- ============================================================================
local open = false
local myLang = Config.Language

local function notify(msg, kind)
    TriggerEvent('garden-ui:notify', { title = T('title', myLang), description = msg, type = kind or 'info', duration = 4500 })
end
RegisterNetEvent('gardens:notify', function(msg, kind) notify(msg, kind) end)

-- dados fixos que a tela precisa (selos, páginas, raridades)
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

RegisterNetEvent('gardens:album', function(data) show('album', data) end)
RegisterNetEvent('gardens:case', function(data) show('case', data) end)
RegisterNetEvent('gardens:reveal', function(data)
    -- som curto de papel ao rasgar o pacote
    PlaySoundFrontend('INFO', 'HUD_SHOP_SOUNDSET', true, 0)
    show('reveal', data)
end)

RegisterNUICallback('close', function(_, cb)
    open = false
    SetNuiFocus(false, false)
    cb('ok')
end)
RegisterNUICallback('paste', function(d, cb)
    if d and type(d.id) == 'string' then TriggerServerEvent('gardens:paste', d.id) end
    cb('ok')
end)
RegisterNUICallback('caseOp', function(d, cb)
    if d and (d.op == 'put' or d.op == 'take' or d.op == 'putall') then TriggerServerEvent('gardens:caseOp', d.op, d.id) end
    cb('ok')
end)
RegisterNUICallback('album', function(_, cb) TriggerServerEvent('gardens:refresh') cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d and (d.lang == 'pt' or d.lang == 'en') then myLang = d.lang TriggerServerEvent('gardens:lang', d.lang) end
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

RegisterCommand('selos_idioma', function(_, args)
    local l = args[1] == 'en' and 'en' or 'pt'
    myLang = l
    TriggerServerEvent('gardens:lang', l)
    notify(T('lang_set', l))
end, false)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and open then SetNuiFocus(false, false) end
end)
