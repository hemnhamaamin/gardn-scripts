-- ============================================================================
--  Garden Studios · Loadscreen — prévia dentro do jogo
--  /loadscreen abre a tela de carregamento por cima do jogo, ESC (ou /loadscreen de novo) fecha.
--  Serve só para testar o visual sem sair e entrar no servidor.
-- ============================================================================
local Lang = 'pt'          -- 'pt' ou 'en'
local Command = 'loadscreen'

local T = {
    pt = { help = 'Abrir a prévia da tela de carregamento (ESC fecha)' },
    en = { help = 'Open the loading screen preview (ESC closes)' },
}

local open = false

local function setPreview(state)
    open = state
    SetNuiFocus(state, state)
    SendNUIMessage({ action = 'garden:preview', show = state })
end

RegisterCommand(Command, function()
    setPreview(not open)
end, false)

RegisterNUICallback('close', function(_, cb)
    setPreview(false)
    cb('ok')
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and open then SetNuiFocus(false, false) end
end)

CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/' .. Command, (T[Lang] or T.pt).help)
end)

-- ---------------------------------------------------------------------------
-- Antes de fechar a tela de carregamento: a música e a tela somem devagar.
-- Quem fecha a tela (Garden-Multicharacter) chama TriggerEvent('garden-loadscreen:fadeOut') e espera ~1,2 s.
-- ---------------------------------------------------------------------------
local function fadeOut()
    SendLoadingScreenMessage(json.encode({ action = 'garden:fadeOut', ms = 1200 }))
end
AddEventHandler('garden-loadscreen:fadeOut', fadeOut)
exports('FadeOut', fadeOut)

