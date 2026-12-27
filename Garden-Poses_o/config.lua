Config = {}

-- ============================================================================
--  Garden Poses · Garden Studios
--  Menu rápido de animações (leque, guarda-chuva, café, música, gestos, danças...)
--  e aba de SENTAR com preview: um fantasma do seu personagem mostra a pose no
--  lugar e, ao confirmar, o personagem anda até lá e senta sozinho.
-- ============================================================================

-- Idioma padrão: 'pt' = Português | 'en' = English (cada pessoa troca no botão PT/EN do painel)
Config.Language = 'pt'

-- ----------------------------------------------------------------------------
-- Teclas e comandos (RegisterKeyMapping: cada jogador pode trocar a tecla nas
-- configurações do jogo > Teclas > FiveM/RedM). '' = sem tecla, só o comando.
-- ----------------------------------------------------------------------------
Config.PanelKey     = 'F3'          -- abre o painel (Animações / Sentar / Favoritos)
Config.WheelKey     = 'F4'          -- abre a roda rápida dos favoritos
Config.PanelCommand = 'poses'       -- /poses
Config.WheelCommand = 'posesroda'   -- /posesroda
Config.EmoteCommand = 'e'           -- /e leque · /e c (para) · /e (lista no chat)
Config.SitCommand   = 'sentar'      -- /sentar abre direto a aba Sentar
Config.StopKey      = 0x8CC9CD42    -- X para parar a animação / levantar
Config.StopKeyLabel = 'X'
Config.ClosePanelOnPlay = true      -- fecha o painel ao tocar uma animação
Config.WheelSlots   = 8             -- quantos favoritos aparecem na roda
Config.FilterBySex  = true          -- esconde poses que o jogo só toca no outro sexo (ex.: leque só feminino)

-- ----------------------------------------------------------------------------
-- Permissões
--   Animações e sentar: liberados para TODO MUNDO (inclusive o job convidado).
--   Admin (assentos fixos, ajuste de props): grupos, ace ou jobs abaixo.
-- ----------------------------------------------------------------------------
Config.AdminAce    = 'gardenposes.admin'
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { tester = 0 }  -- [job] = grau mínimo

-- ----------------------------------------------------------------------------
-- Preview fantasma (aba Sentar)
-- ----------------------------------------------------------------------------
Config.Ghost = {
    Alpha       = 150,     -- transparência do fantasma (0-255)
    Range       = 8.0,     -- alcance da mira
    SnapRange   = 2.5,     -- distância para encaixar num assento conhecido
    WalkTimeout = 9000,    -- ms andando até o lugar; passou disso ele "chega" com um fade rápido
    MaxDistance = 12.0,    -- distância máxima entre você e o lugar escolhido
}

-- Assentos fixos (cadastrados pelo admin com o fantasma)
Config.FixedSeatDistance = 1.6      -- distância para aparecer o nome do assento
-- Sentar no assento fixo: SEGURE ALT (Garden-UI) e escolha "Sentar". Nunca E (perto de NPC o E agarra).
-- Admin cria assentos na aba Admin do painel (modo de colocar padrão do Garden-UI).
Config.SeatModels = { '', 'p_bench06x', 'p_benchnbx01x', 'p_bench_log01x', 'p_chair05x', 'p_chairporch01x', 'p_rockingchair01x', 'p_stool01x', 'p_couch01x' } -- '' = só o ponto (usa o assento que já existe no mapa)

-- ----------------------------------------------------------------------------
-- Banco de teste (para os players testarem): criado sozinho no 1º start se a
-- tabela de assentos estiver vazia. Depois dá para mover/apagar no painel admin.
-- ----------------------------------------------------------------------------
Config.Demo = {
    Enabled = false,   -- limpeza 10/11/2026
    Model   = 'p_bench06x',
    Coords  = vector4(-174.20, 633.10, 114.03, 236.72),   -- estação de Valentine (perto do spawn)
    Pose    = 'b_porch',
    Label   = { pt = 'Garden Poses · Banco de teste', en = 'Garden Poses · Test bench' },
    Blip    = true,
    BlipSprite = joaat('blip_ambient_chore'),
}

-- Notificações: usa o Garden-UI quando estiver ligado; senão, o aviso próprio do script.
