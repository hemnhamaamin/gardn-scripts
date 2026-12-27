-- Some com os toasts nativos do jogo (ex.: "Prêmio · Sobrevivente") na entrada:
-- limpa os canais de notificação nativa enquanto a seleção de personagem está aberta
-- e por alguns segundos depois do spawn.
local clearUntil = 0

local function keepClear(ms) clearUntil = math.max(clearUntil, GetGameTimer() + ms) end

CreateThread(function()
    keepClear(120000) -- entrada no servidor: 2 min cobrindo tela de carregar + seleção
    while true do
        if GetGameTimer() < clearUntil then
            Citizen.InvokeNative(0x6035E8FBCA32AC5E) -- _UI_FEED_CLEAR_ALL_CHANNELS
            Wait(0)
        else
            Wait(1000)
        end
    end
end)

AddEventHandler('RSGCore:Client:OnPlayerLoaded', function() keepClear(15000) end)
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded')
AddEventHandler('rsg-multicharacter:client:chooseChar', function() keepClear(120000) end)
