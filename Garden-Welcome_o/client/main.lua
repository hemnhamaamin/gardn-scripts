-- ============================================================================
--  Garden Welcome · cliente
-- ============================================================================
local isOpen, guideOpen, checking = false, false, false

local function lang()
    local k = GetResourceKvpString('gwel_lang')
    return (k == 'pt' or k == 'en') and k or Config.Language
end

local function freeze(on)
    if not Config.FreezePlayer then return end
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, on)
    SetEntityInvincible(ped, on)
end

local function open(force)
    if isOpen or checking then return end
    checking = true
    local st = lib.callback.await('gwel:state', false, force == true)
    checking = false
    if not st or st.done then return end
    if guideOpen then guideOpen = false SendNUIMessage({ action = 'guideClose' }) end
    isOpen = true
    st.lang = lang()
    freeze(true)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', data = st })
    -- sem fechar: se outro script tirar o foco, devolve
    CreateThread(function()
        while isOpen do
            Wait(500)
            if not isOpen then break end                     -- concluiu durante a espera: não prende de novo
            if not IsNuiFocused() then SetNuiFocus(true, true) end
            if Config.FreezePlayer then FreezeEntityPosition(PlayerPedId(), true) end
        end
    end)
end

local function checkLater()
    CreateThread(function()
        local t = GetGameTimer() + 60000
        while not IsScreenFadedIn() and GetGameTimer() < t do Wait(250) end
        Wait(Config.OpenDelay or 2500)
        open(false)
    end)
end

RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', checkLater)
AddEventHandler('onClientResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    if LocalPlayer.state.isLoggedIn then checkLater() end
end)
RegisterNetEvent('gwel:open', function(force) open(force) end)

-- ---------------------------------------------------------------------------
-- NUI
-- ---------------------------------------------------------------------------
RegisterNUICallback('claim', function(d, cb)
    local ok, err = lib.callback.await('gwel:claim', false, d.id)
    cb({ ok = ok, err = err })
end)
RegisterNUICallback('confirm', function(d, cb)
    cb({ ok = lib.callback.await('gwel:confirm', false, d.id) })
end)
RegisterNUICallback('finish', function(_, cb)
    local ok = lib.callback.await('gwel:finish', false)
    cb({ ok = ok })
    if ok then
        isOpen = false
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
        freeze(false)
        -- garante que nada ficou preso (focus / congelado) logo depois
        CreateThread(function()
            for _ = 1, 4 do
                Wait(600)
                if isOpen or guideOpen then return end
                SetNuiFocus(false, false)
                freeze(false)
            end
        end)
    end
end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then SetResourceKvp('gwel_lang', d.lang) end
    cb('ok')
end)

-- ---------------------------------------------------------------------------
-- Folheto Garden (leitura, pode fechar)
-- ---------------------------------------------------------------------------
local function openGuide()
    if isOpen or guideOpen then return end
    local g = lib.callback.await('gwel:guide', false)
    if not g then return end
    g.lang = lang()
    guideOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'guide', data = g })
end
RegisterNetEvent('gwel:openGuide', openGuide)
if Config.GuideCommand ~= '' then RegisterCommand(Config.GuideCommand, openGuide, false) end

RegisterNUICallback('guideClose', function(_, cb)
    guideOpen = false
    if not isOpen then SetNuiFocus(false, false) end
    cb('ok')
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if isOpen or guideOpen then SetNuiFocus(false, false) end
    if isOpen then freeze(false) end
end)
