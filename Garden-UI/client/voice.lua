-- ============================================================================
--  Garden-UI · falar com painel aberto / talk with a panel open  (v3 · 07/12)
--
--  Volta ao jeito tradicional do RedM + pma-voice. A versão anterior lia a
--  tecla direto do teclado, "aprendia" a tecla de cada um e forçava o falar
--  todo quadro; isso dava voz presa, tecla errada e conflito com os painéis.
--
--  Agora:
--   · Sem painel: nada é mexido. O pma-voice e o RedM cuidam de tudo.
--   · Painel que pega o mouse e NÃO deixa o jogo ouvir o teclado
--     (ex.: inventário): o jogo passa a ouvir (keepInput), todos os controles
--     do boneco ficam travados e só o "falar" (INPUT_PUSH_TO_TALK) fica liberado.
--     Assim a tecla de falar das configurações do RedM funciona com o painel aberto.
--   · Painel que já cuida do teclado sozinho (keepInput próprio): não mexemos.
--
--  Back to the traditional RedM + pma-voice behaviour: while a panel has the
--  mouse, the game keeps hearing the keyboard, everything is disabled except
--  the game's push-to-talk control.
-- ============================================================================
local C = Config.VoiceKeep or {}
if C.Enabled == false then return end

local TALK  = C.Talk or 0x4BC9DABB                 -- INPUT_PUSH_TO_TALK
local PAUSE = { 0xD82E0BD2, 0x4A903C11 }           -- ESC / P: não abre o menu de pausa por trás do painel

local function keeping()
    local ok, v = pcall(IsNuiFocusKeepingInput)
    return ok and v or false
end

local forced = false                                -- fomos nós que ligamos o keepInput
local function release()
    if not forced then return end
    forced = false
    SetNuiFocusKeepInput(false)
end

CreateThread(function()
    while true do
        if IsNuiFocused() and not IsPauseMenuActive() then
            if not forced and not keeping() then
                forced = true
                SetNuiFocusKeepInput(true)
            end
            if forced then
                DisableAllControlActions(0)
                for _, c in ipairs(PAUSE) do DisableControlAction(0, c, true) end
                EnableControlAction(0, TALK, true)  -- só falar continua valendo
            end
            Wait(0)
        else
            release()
            Wait(100)
        end
    end
end)

AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then release() end end)
