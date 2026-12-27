Config = {}

-- Idioma dos botões padrão (Confirmar, Cancelar, Voltar...): 'pt' = Português | 'en' = English
Config.Language = 'pt'

-- ============================================================================
--  Garden UI · configuração
--  Troca o visual padrão do framework (ox_lib e rNotify) pelo modelo Garden:
--    notificações · texto de interação ([E] Abrir) · barra e círculo de progresso
--    menu de contexto · formulário (inputDialog) · alerta (alertDialog)
--  Se este recurso estiver desligado, tudo volta sozinho para o visual original.
-- ============================================================================

-- Onde as notificações aparecem.
--   'auto' = respeita a posição que o script pediu
--   ou fixa uma: 'top-right' | 'top' | 'top-left' | 'bottom-right' | 'bottom' | 'bottom-left' | 'center-right' | 'center-left'
Config.NotifyPosition = 'bottom-right'
Config.NotifyDuration = 3500        -- duração padrão (ms) quando o script não diz
Config.NotifyMax      = 4           -- máximo de notificações na tela ao mesmo tempo

-- Texto de interação (lib.showTextUI): posição padrão quando o script não diz
Config.TextUIPosition = 'hud-left'      -- 'hud-left' = lista na lateral, abaixo da hora/voz/temperatura

-- Comando de teste (só admin / tester): /gardenui
Config.TestCommand = 'gardenui'
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { 'tester' }

-- ----------------------------------------------------------------------------
--  Menu de interação no ALT (scripts Garden)
--  Perto de algo só aparece o NOME. SEGURANDO o ALT aparece a lista de opções
--  (clique, setas + Enter ou números). Soltou o ALT, a lista some. O E fica livre e não agarra NPC.
-- ----------------------------------------------------------------------------
Config.AltMenu = {
    Key   = 0x8AAA0AD4,          -- LALT
    Label = 'ALT',
}

-- ----------------------------------------------------------------------------
--  Falar com painel aberto / Talk with a panel open  (v3 · 07/12)
--  Padrão do RedM: quando um painel pega o mouse (inventário, lojas, menus), o jogo
--  continua ouvindo o teclado (keepInput), o boneco fica travado e SÓ a tecla de
--  falar do próprio jogo continua valendo. Sem tecla aprendida, sem leitura direta.
--  A tecla de falar é a das configurações do RedM (padrão N).
--  Se der algum problema, troque Enabled para false.
-- ----------------------------------------------------------------------------
Config.VoiceKeep = {
    Enabled    = true,
    Talk       = 0x4BC9DABB,     -- INPUT_PUSH_TO_TALK (controle do jogo)
}

-- ----------------------------------------------------------------------------
--  Prévia 3D das lojas (todas as lojas que vendem item)
--  /loja3d perto de uma loja que você abriu: marcar o local com a mira, ligar/desligar
--  e pôr o modelo do prop de cada item (o modelo vale pra todas as lojas).
--  Longe de lojas, /loja3d abre só o catálogo de modelos.
-- ----------------------------------------------------------------------------
Config.Shop3DCommand = 'loja3d'
Config.Shop3DDummy   = 'p_bottlejd01x'


-- ----------------------------------------------------------------------------
--  Minijogos minimalistas / Minimalist minigames  (28/11)
--  Um bloquinho no lugar da barra de progresso. Três tipos:
--    keys   = sequência de letras dentro do tempo (errou, recomeça)
--    timing = apertar ESPAÇO quando o marcador passar na faixa clara
--    mash   = alternar A e D para encher a barra
--  Outros scripts chamam: exports['Garden-UI']:minigame('keys', { count = 4, time = 15, minMs = 3000, label = '...' })
--  Enabled = false desliga todos de uma vez (tudo volta a ser só barra de progresso).
--  /minijogo keys | timing | mash  testa na hora.
-- ----------------------------------------------------------------------------
Config.Minigame = {
    Enabled     = true,
    Corner      = false,         -- true = no canto direito da tela · false = no lugar da barra de progresso
    Keys        = { 'W', 'A', 'S', 'D', 'Q', 'E', 'R', 'F', 'C', 'V' },   -- letras das sequências (nenhuma é atalho de painel, chat ou voz)
    TestCommand = 'minijogo',
}

-- ----------------------------------------------------------------------------
--  Frameworks / Frameworks
--  Todos os scripts Garden usam a ponte deste recurso (bridge/core.lua):
--  RSG e VORP são detectados sozinhos. Sem framework (standalone), o dinheiro,
--  os itens e os dados ficam guardados aqui (KVP).
--  All Garden scripts use this resource's bridge: RSG and VORP are auto-detected.
--  Without a framework (standalone), money, items and data are stored here (KVP).
-- ----------------------------------------------------------------------------
Config.StandaloneStartMoney = 50        -- dinheiro inicial no standalone / starting money (standalone)
Config.StandaloneUseCommand = 'usar'    -- /usar <item> no standalone / use an item (standalone)
Config.StandaloneBagCommand = 'bolsa'   -- /bolsa mostra os itens no standalone / show items (standalone)
