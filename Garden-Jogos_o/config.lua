-- ============================================================================
--  Garden-Jogos · Garden Studios
--  Jogos de mesa de Saint Denis (1888), com aposta em dinheiro da cidade:
--    • Pôquer (Texas Hold'em) ........ 2 a 6 jogadores, fichas, blinds, pote e side pot
--    • Vinte-e-um (blackjack) ........ 1 a 5 jogadores contra a Casa
--    • Dominó ........................ 2 a 4 jogadores, pote dividido pelo vencedor
--    • Dados do Mentiroso ............ 2 a 6 jogadores, copos e lances
--  Perto da mesa aparece só o nome do jogo. SEGURANDO ALT: Sentar, Assistir, Regras.
--  Tudo é decidido no servidor (embaralhar, distribuir, validar, pagar). O cliente só vê a própria mão.
--  Aposta SÓ com o dinheiro da cidade ($). Nunca Bufunfas (regra da Cfx.re).
--  Staff: /jogos (mesas, limites, registro) · Itens portáteis: baralho, dominó, copo de dados.
-- ============================================================================
Config = {}
Config.Language = 'pt'                      -- 'pt' | 'en' (cada pessoa troca no botão PT/EN da mesa ou /jogos_idioma)

Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { 'tester' }           -- job tester sempre liberado

Config.Commands = { admin = 'jogos', lang = 'jogos_idioma', leave = 'jogos_sair' }

Config.Money       = 'cash'                 -- só dinheiro do jogo
Config.Distance    = 2.4                    -- metros da mesa para aparecer o nome e o ALT
Config.StreamDist  = 45.0                   -- objetos da mesa só aparecem para quem está perto
Config.Scan        = 350
Config.LogCategory = 'economia'             -- categoria no Garden-Logs

-- Taxa da casa (sai da economia). Pôquer: só cobra se a mão viu o flop. Dominó/Dados: sobre o pote.
Config.HouseFee = { Percent = 5, Max = 2.0 }

-- Humor (Garden-Humor): jogar distrai, ganhar alegra
Config.Humor = { Enabled = true, PerHand = 1, Win = 4, Lose = 0, MaxPerHour = 12 }

-- Teto de ganho líquido por dia por personagem contra a CASA (vinte-e-um). Passou, a Casa recusa novas apostas até o dia seguinte.
Config.HouseDailyCap = 40.0

-- Mesas portáteis (usar o item abre uma mesa no lugar). Somem 3 min depois de ficarem vazias.
Config.Portable = {
    Enabled = true,
    EmptyTimeout = 180,
    Items = {
        jog_baralho = 'poker',
        jog_domino  = 'domino',
        jog_dados   = 'dice',
    },
}
Config.RegisterItems = true                 -- cria jog_baralho, jog_domino e jog_dados no rsg-core se não existirem
Config.Items = {
    { name = 'jog_baralho', image = 'jog_baralho.png', weight = 80,  useable = true,
      label = { pt = 'Baralho de Pôquer', en = 'Poker Deck' }, desc = { pt = 'Cartas novas do Grand Korrigan. Use para abrir uma mesa de pôquer onde estiver.', en = 'Fresh cards from the Grand Korrigan. Use to open a poker table where you stand.' } },
    { name = 'jog_domino',  image = 'jog_domino.png',  weight = 400, useable = true,
      label = { pt = 'Caixa de Dominó', en = 'Domino Box' }, desc = { pt = 'Vinte e oito pedras de osso numa caixa de madeira. Use para abrir uma mesa de dominó.', en = 'Twenty-eight bone tiles in a wooden box. Use to open a domino table.' } },
    { name = 'jog_dados',   image = 'jog_dados.png',   weight = 150, useable = true,
      label = { pt = 'Copo de Dados', en = 'Dice Cup' }, desc = { pt = 'Copo de couro com cinco dados. Use para abrir uma roda de Dados do Mentiroso.', en = 'Leather cup with five dice. Use to start a Liar\'s Dice round.' } },
}

-- ----------------------------------------------------------------------------
-- Jogos
--   min/max = aposta (ou compra de fichas no pôquer) · seats = lugares · turn = segundos por jogada
-- ----------------------------------------------------------------------------
Config.Games = {
    poker = {
        label = { pt = 'Pôquer', en = 'Poker' }, sub = { pt = "Texas Hold'em", en = "Texas Hold'em" },
        seats = 6, minPlayers = 2, turn = 30, buyMin = 2.0, buyMax = 20.0, blind = 0.10,   -- small blind; big = 2x
        model = 'p_tablepoker01x', chair = 'p_chairpokerfancy01x', radius = 1.05, chairBack = 0.48,
        scenario = 'MINIGAME_POKER_PLAYER',
    },
    blackjack = {
        label = { pt = 'Vinte-e-um', en = 'Blackjack' }, sub = { pt = 'Contra a Casa', en = 'Against the House' },
        seats = 5, minPlayers = 1, turn = 25, betMin = 0.50, betMax = 8.0, decks = 4, betTime = 15,
        model = 'p_blackjacktable01x', chair = 'p_chairpokerfancy01x', radius = 1.0, chairBack = 0.48, arc = 140,
        scenario = 'MINIGAME_BLACKJACK_PLAYER',
    },
    domino = {
        label = { pt = 'Dominó', en = 'Dominoes' }, sub = { pt = 'Duplo-seis', en = 'Double-six' },
        seats = 4, minPlayers = 2, turn = 30, betMin = 0.50, betMax = 10.0,
        model = 's_tabledominoes01x', chair = 'p_chairpokerfancy01x', radius = 0.85, chairBack = 0.46,
        scenario = 'MINIGAME_DOMINOES_PLAYER',
    },
    dice = {
        label = { pt = 'Dados do Mentiroso', en = "Liar's Dice" }, sub = { pt = 'Copos e lances', en = 'Cups and bids' },
        seats = 6, minPlayers = 2, turn = 30, betMin = 0.50, betMax = 10.0, dice = 5, onesWild = true,
        model = 'p_tablepoker01x', chair = 'p_chairpokerfancy01x', radius = 1.05, chairBack = 0.48,
        scenario = 'MINIGAME_POKER_PLAYER',
    },
}
Config.GameOrder = { 'poker', 'blackjack', 'domino', 'dice' }

-- Modelos de mesa que a staff pode escolher no /jogos ('' = usar a mesa que já existe no lugar, sem criar nada)
Config.TableModels = { '', 'p_tablepoker01x', 'p_tablepoker02x', 'p_pokertable01x', 'p_gen_tablepoker01x', 'p_blackjacktable01x', 'p_tableblackjack01x', 's_tabledominoes01x' }

-- Altura da mesa (onde ficam cartas e fichas em cima) por modelo
Config.TableTop = { default = 0.80, s_tabledominoes01x = 0.78 }

-- Cadeiras: todas as mesas ficam no cassino, que já tem cadeiras. O script NÃO cria cadeiras.
--   O boneco reconhece a cadeira de verdade (a marcada pela staff, ou achada sozinha em volta da mesa),
--   senta no meio do assento dela e fica virado para onde a cadeira aponta (se ela estiver muito de lado, vira para a mesa).
Config.SpawnChairs  = false   -- true = volta a criar cadeiras quando a mesa não tem nenhuma por perto
Config.AutoChairs   = true    -- mesa sem cadeiras marcadas: usa as cadeiras de verdade que estiverem em volta
Config.ChairSearch  = 0.6     -- metros: distância para reconhecer a cadeira de verdade no ponto marcado
Config.ChairMaxTurn = 55      -- graus: cadeira mais virada que isso, o boneco olha para a mesa
Config.SeatHeight   = 0.52    -- altura do quadril sentado, a partir do chão da cadeira
Config.SeatForward  = 0.0     -- empurra o boneco para a frente (+) ou para trás (-) no assento
Config.SeatZ        = 0.0     -- sobe (+) ou desce (-) o boneco sentado (o ajuste fino por mesa fica no botão de ajuste)
Config.AnimCompensate = true  -- desconta o deslocamento das animações dos minijogos (feitas para a mesa do jogo) para caber em qualquer cadeira

-- ----------------------------------------------------------------------------
-- Animações nativas (conferidas no catálogo do Garden-AnimLab)
-- ----------------------------------------------------------------------------
Config.Anims = {
    poker = {
        dict = 'mini_games@poker_mg@base', idle = 'hold_cards_idle_a', idleNoCards = 'check_a',
        check = 'check_a', call = 'bet_stack_a', raise = 'bet_stack_b', allin = 'bet_all', fold = 'fold',
        win = 'express_win_a', lose = 'express_loss_subtle_a', take = { dict = 'mini_games@poker_mg@take_pot@base@a', name = 'take' },
    },
    blackjack = {
        dict = 'mini_games@blackjack_mg@player@base', idle = 'idle_a',
        bet = 'bet_a01', double = 'bet_a01_dbl', hit = 'hit_rh_a', stand = 'stand_rh_a', peek = 'peek',
        win = 'express_win_a', lose = 'express_loss_subtle_a', take = 'take_a',
    },
    domino = {
        dict = 'mini_games@dominoes@game@player_00', idle = 'player_00_idle',
        play = { 'player_00_put_down_tile_00_lh_to_idle', 'player_00_put_down_tile_02_rh_to_idle', 'player_00_put_down_tile_05_lh_to_idle', 'player_00_put_down_tile_07_rh_to_idle', 'player_00_put_down_tile_12_rh_to_idle' },
        pass = 'player_00_pass', draw = 'player_00_lh_flip_tile', win = 'player_00_win_a', lose = 'player_00_lose_a',
    },
    dice = {
        dict = 'mini_games@poker_mg@base', idle = 'check_a', idleNoCards = 'check_a',
        bid = 'bet_stack_a', liar = 'bet_all', win = 'express_win_a', lose = 'express_loss_subtle_a',
    },
}

-- Objetos de mesa (nativos): cartas, fichas, peças, dados. Só para quem está perto.
-- Tudo acontece na mesa de verdade. Os números de giro/altura são o ponto de partida: ajustar no primeiro teste.
Config.Props = {
    Enabled = true,
    deck   = 'p_cards01x',
    chips  = { 'p_chips_gar_kor01x', 'p_chips_gar_kor02x', 'p_chips_gar_kor03x', 'p_chips_gar_kor04x', 'p_chips_gar_kor05x', 'p_chips_gar_kor06x' },
    chipSteps = { 0.5, 1.5, 4.0, 8.0, 15.0 },  -- até quanto ($) usa cada pilha (a 6ª é para cima disso)
    cardStyle = '_gk',                      -- baralho do Grand Korrigan (p_crd_<valor>_<naipe>01x_gk)
    dominoStyle = 'p_domino01',             -- p_domino01_<a>_<b>
    dice   = 'p_dice01x', cup = 'p_gen_dicecup01x',
    cardUp   = { 0.0, 0.0 },                -- giro (pitch, roll) da carta virada para cima na mesa (o modelo já vem deitado)
    cardDown = { 180.0, 0.0 },              -- carta virada para baixo
    tileFlat = 0.0,                         -- pedra deitada na fila (o modelo já vem deitado, de face para cima)
    tileStand = 90.0,                       -- pedra em pé na frente do jogador (vira 90 para levantar)
    cupCover = 180.0,                       -- copo de boca para baixo cobrindo os dados
    diceFace = {                            -- giro (pitch, roll) para cada face ficar para cima
        [1] = { 0.0, 0.0 }, [2] = { 90.0, 0.0 }, [3] = { 0.0, 90.0 }, [4] = { 0.0, -90.0 }, [5] = { -90.0, 0.0 }, [6] = { 180.0, 0.0 },
    },
    seatSpot = 0.52,                        -- distância do centro até o lugar das cartas/pedras de cada jogador
    betSpot  = 0.36,                        -- distância do centro até as fichas apostadas
    slideMs  = 380,                         -- tempo da carta/peça deslizando do baralho até o lugar
}

-- Partes nativas do jogo
Config.Native = {
    HudContext = 'HUD_CTX_IN_MINIGAME',     -- esconde o HUD normal do jogo enquanto está sentado (o mesmo dos minijogos do jogo)
    Sounds = true,                          -- sons nativos dos minijogos (RDRO_Poker_Sounds, HUD_POKER, HUD_DOMINOS_SOUNDSET)
    HandCards = true,                       -- pôquer: as 2 cartas ficam na mão do boneco, com as animações próprias do jogo (_card1/_card2)
}

-- Jogar com NPCs: quem senta pode escolher "Com NPCs" e os lugares vazios ganham moradores que jogam sozinhos.
-- Pôquer, dominó e dados (o vinte-e-um já é contra a Casa). O que você ganha do NPC sai da Casa e conta no
-- teto diário contra a Casa (HouseDailyCap). O que você perde para ele fica com a Casa.
Config.Bots = {
    Enabled = true,
    Count = { poker = 3, domino = 2, dice = 3 },   -- quantos NPCs entram por padrão (a pessoa pode escolher de 1 até a mesa encher)
    Think = { 2, 4 },                               -- segundos que o NPC "pensa" antes de jogar
    Names = { 'Elias Pratt', 'Josiah Crane', 'Martha Doyle', 'Silas Whitlock', 'Abigail Hart', 'Ezekiel Moore', 'Clara Benton',
        'Hiram Lowe', 'Ruth Abernathy', 'Amos Ketchum', 'Lydia Grant', 'Cyrus Vane', 'Prudence Hale', 'Obadiah Finch', 'Nell Carver' },
    Models = { 'a_m_m_valtownfolk_01', 'a_m_m_valtownfolk_02', 'a_m_m_rhdtownfolk_01', 'a_f_m_valtownfolk_01', 'a_m_m_sdtownfolk_01',
        'a_m_m_blwupperclass_01', 'a_f_m_blwupperclass_01', 'a_m_m_rhdupperclass_01', 'a_f_m_rhdupperclass_01' },
}

-- Crupiê NPC da Casa no vinte-e-um (animações nativas do crupiê do jogo)
Config.Dealer = {
    Enabled = true,
    models = { 's_m_m_valdealer_01', 's_m_m_rhddealer_01', 'a_m_m_valtownfolk_01' },   -- usa o primeiro que existir
    dist = 0.78,                            -- distância do centro da mesa
}

-- Tela presa na mesa: o painel do meio fica em cima do centro da mesa, as plaquinhas em cima de cada lugar
Config.UI = {
    CenterLift = 0.30,                      -- quanto acima do tampo fica o painel do meio (ele fica em pé em cima desse ponto)
    TagEdge = 0.78,                         -- plaquinha de cada jogador: na beirada da mesa, na frente dele (fração do raio do lugar)
    TagLift = 0.16,                         -- altura da plaquinha acima do tampo
    ScaleRef = 1.9,                         -- distância (m) em que a tela fica no tamanho normal
}

-- Câmeras ao sentar: 'mesa' (atrás de você, inclinada), 'cima' (de cima da mesa), 'ombro' (perto, no ombro), 'livre' (câmera normal do jogo)
-- Segure o botão direito do mouse para girar a câmera; a rodinha aproxima e afasta.
Config.Camera = {
    Default = 'mesa', Fov = 50.0,
    Modes = {
        mesa  = { dist = 1.35, pitch = 45.0, lift = 0.05 },                          -- logo à frente do seu rosto, olhando a mesa toda
        cima  = { dist = 1.90, pitch = 74.0, lift = 0.00 },                          -- de cima
        ombro = { dist = 1.30, pitch = 28.0, lift = 0.10, toward = 0.20, side = 0.38 }, -- por cima do seu ombro direito
    },
    ZoomMin = 0.7, ZoomMax = 1.6,
}
