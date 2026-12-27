-- ============================================================================
--  Garden-Narrador · o painel de quem conduz a temporada (SÓ O DONO)
--  /narrador abre o painel:
--    • Cenas: põe um NPC aqui (morto ou refém), com nome e pistas no corpo.
--      Refém tem prazo: ninguém soltou até o fim = morre sozinho (vira corpo).
--      Corpo: quem chegar primeiro, SEGURANDO ALT → Revistar, leva as pistas.
--    • Rádio: invade a rádio da cidade de qualquer lugar (voz disfarçada, chiado).
--    • Ecos: grava você fazendo a cena; ela fica presa no lugar e volta como fantasma
--      (TV velha, névoa, narração) para quem chegar com o item certo.
--    • Rastros: câmera livre, clica pontos e sai uma linha vermelha animada
--      (curva, tipo spline). Só aparece para quem está com os Olhos de Águia.
--    • Pistas: um registro preso no lugar (texto, fotos, itens). Nos Olhos de Águia
--      solta as partículas douradas nativas; perto, SEGURANDO ALT → Examinar.
--    • Preto e branco: evento de lore, a tela de todo mundo fica P&B.
--    • Registro: quem revistou, quem salvou, quem viu eco, quem achou pista (rank).
--  Nada disso aparece no Painel do Tester (é segredo da trama).
-- ============================================================================
Config = {}
Config.Language = 'pt'                -- 'pt' | 'en' (o painel tem botão PT/EN)
Config.Command  = 'narrador'

-- Quem pode usar (Discord e/ou licença Rockstar). Também: set garden_donos "..." no server.cfg
Config.Owners = { 'discord:SEU_ID_DO_DISCORD', 'license:COLOQUE_A_SUA_LICENSE' }

Config.DrawDist     = 90.0            -- a partir de quanto o NPC aparece
Config.Interact     = 2.2             -- distância para revistar / soltar
Config.SearchSecs   = 6               -- tempo revistando o corpo
Config.FreeSecs     = 8               -- tempo soltando o refém
Config.DefaultLimit = 120             -- prazo padrão do refém (minutos)

-- Refém: ajoelhado. Troque no AnimLab se quiser outra pose.
Config.HostageAnim  = { dict = 'amb_misc@world_human_pray_rosary@base', name = 'base' }
Config.SearchScenario = 'WORLD_HUMAN_CROUCH_INSPECT'

-- Modelos sugeridos no painel (dá para digitar qualquer outro)
Config.Models = {
    'a_m_m_valtownfolk_01', 'a_f_m_valtownfolk_01', 'a_m_m_sddockworkers_02', 'a_m_m_sdlaborers_02', 'a_m_m_sdtownfolk_01',
    'a_f_m_middlesdtownfolk_01', 'a_m_o_sdupperclass_01', 'a_f_o_sdupperclass_01', 'a_m_m_sdupperclass_01', 'a_f_m_sdupperclass_01',
    'a_f_m_sdchinatown_01', 'a_m_m_sdobesemen_01', 'a_f_m_sdfancywhore_01', 'a_f_m_sdserversformal_01', 's_m_m_sdticketseller_01',
    's_m_m_bankclerk_01', 's_m_m_trainstationworker_01', 'a_m_m_rancher_01',
}

-- ---------------------------------------------------------------------------
-- ECOS (cena gravada que volta como fantasma)
-- ---------------------------------------------------------------------------
Config.Echo = {
    Hz        = 10,                -- amostras por segundo na gravação (mais = mais liso)
    MaxSecs   = 180,               -- tempo máximo de uma gravação
    Radius    = 5.0,               -- raio padrão: vale para o caminho todo da cena (dá para mudar em cada eco)
    Auto      = true,              -- true = chegou no raio, só AVISA "algo aconteceu aqui" · o eco SEMPRE começa pelo ALT → Sentir o eco
    MaxActors = 10,                -- atores por eco (você + jogadores + NPCs)
    RecNpcs   = true,              -- NPCs entram na gravação (carregados, mortos, caídos, brigando ou que apanharam)
    NpcRadius = 10.0,              -- até quantos metros de você o NPC entra
    Item      = 'gil_monoculo',    -- item padrão que a pessoa precisa ter ('' = ninguém precisa de item)
    Eagle     = false,             -- padrão: precisa estar com os Olhos de Águia ligados
    Cooldown  = 10,                -- minutos até a mesma pessoa ver o mesmo eco de novo
    Alpha     = 150,               -- transparência do fantasma (0 a 255)
    FogSecs   = 1.0,               -- tempo da tela ficando preto e branco antes dos fantasmas aparecerem
    Screen    = 'MP_LobbyBW01',    -- tela durante o eco: só preto e branco ('' = tela normal)
    ScreenStrength = 0.55,         -- força do preto e branco (0.0 a 1.0)
    Flicker   = false,             -- true = fantasma tremendo (tipo TV velha)
    RecOthers = true,              -- jogadores perto entram na gravação sozinhos
    RecRadius = 30.0,              -- até quantos metros de você o jogador entra na gravação
    -- áudios de narração: ponha os arquivos em html/audio e escreva o nome aqui (ex.: 'eco_telhado.ogg')
    Audios    = {},
}

-- ---------------------------------------------------------------------------
-- RASTROS (linha vermelha animada, só nos Olhos de Águia)
-- ---------------------------------------------------------------------------
Config.Trail = {
    Style     = 'arrows',          -- 'arrows' = setinhas translúcidas · 'line' = linha cheia
    Color     = { 110, 16, 30 },   -- vermelho vinho
    Glow      = { 168, 36, 52 },   -- vinho mais claro da onda que corre pelas setas
    Alpha     = 150,               -- transparência das setas (0 a 255)
    ArrowGap  = 0.45,              -- distância entre as setas (m)
    ArrowSize = 0.36,              -- largura de cada seta (m)
    ArrowThick = 0.11,             -- grossura do traço da seta (m)
    FlowSpeed = 0.8,               -- velocidade com que as setas andam (m/s)
    Width     = 0.10,              -- grossura (metros)
    Lift      = 0.05,              -- quanto fica acima do chão
    Step      = 0.45,              -- suavidade da curva (menor = mais liso, mais pesado)
    DrawDist  = 60.0,              -- até onde se vê
    PulseSpeed = 2.2,              -- velocidade do pulso (m/s)
    PulseGap  = 3.0,               -- distância entre pulsos
    MaxPoints = 150,               -- pontos por rastro
    CamSpeed  = 5.0,               -- câmera livre (Shift = rápido, Ctrl = devagar)
    CamMaxDist = 250.0,            -- câmera não se afasta mais que isso do seu boneco
}

-- ---------------------------------------------------------------------------
-- PISTAS (partícula dourada nativa dos Olhos de Águia + registro no lugar)
-- ---------------------------------------------------------------------------
Config.Clue = {
    Interact  = 1.8,               -- distância para Examinar
    SeeDist   = 40.0,              -- a partir de quanto o objeto da pista aparece
    MaxPhotos = 6,
    MaxItems  = 6,
    -- Olhos de Águia: partícula dourada nativa + brilho + "tlim" que aumenta quando chega perto
    SenseDist = 35.0,              -- de quantos metros a pessoa começa a sentir a pista
    FxAsset   = 'eagle_eye',       -- partícula nativa da pista
    FxName    = 'eagle_eye_clue',
    FxScale   = 1.0,
    Light     = true,              -- brilho dourado no lugar
    Ping      = true,              -- som que vai ficando mais alto e mais rápido
    PingVolume = 0.7,
    -- objetos que dá para escolher no painel ('' = sem objeto, só a partícula)
    Props = {
        { model = 'p_letterenvelope01x', label = { pt = 'Envelope', en = 'Envelope' } },
        { model = 'p_paper01x',          label = { pt = 'Papel', en = 'Paper' } },
        { model = 'p_book02x',           label = { pt = 'Livro', en = 'Book' } },
        { model = 'p_bottle008x',        label = { pt = 'Garrafa', en = 'Bottle' } },
        { model = 'p_hat_bowler01x',     label = { pt = 'Chapéu', en = 'Hat' } },
        { model = 'p_cs_knife01x',       label = { pt = 'Faca', en = 'Knife' } },
        { model = '',                    label = { pt = 'Nenhum (só a partícula)', en = 'None (particle only)' } },
    },
}

-- ---------------------------------------------------------------------------
-- PRETO E BRANCO (evento de lore para todo mundo)
-- ---------------------------------------------------------------------------
Config.BW = {
    -- efeitos do jogo que deixam a tela P&B (teste com "Testar em mim" e escolha o melhor)
    Effects = {
        { id = 'MP_LobbyBW01',       label = { pt = 'Preto e branco', en = 'Black and white' } },
        { id = 'MP_LobbyBW01_Intro', label = { pt = 'P&B com entrada', en = 'B&W with intro' } },
        { id = 'PauseMenuIn',        label = { pt = 'Desbotado (menu)', en = 'Faded (menu)' } },
        { id = 'DeathFailMP01',      label = { pt = 'Cinza da morte', en = 'Death grey' } },
    },
    TestSecs = 15,
}
