-- ============================================================================
--  Garden-Espetaculos · configuração / config
--  Teatro Râleur (shows ao vivo no palco) e Cinema Fontana (lanterna mágica e
--  desenhos) de Saint Denis, com bilheteria, sessões,
--  ingressos, bomboniere e painel da staff.
--
--  Tudo que está aqui é o PADRÃO. O painel da staff (/espetaculos) salva por cima
--  (preços, locais, tempos, shows ligados/desligados) e vale para todos na hora.
--  Everything here is the DEFAULT; the staff panel (/espetaculos) overrides it live.
-- ============================================================================
Config = {}

Config.Language   = 'pt'           -- 'pt' ou 'en' (cada jogador troca na tela) / each player can switch in the UI
Config.MoneyType  = 'cash'         -- conta do rsg-core / rsg-core account
Config.MoneyLabel = '$'
Config.BankPay    = true           -- deixa pagar pelo banco (Garden-Banco) / allow paying by bank (Garden-Banco)

-- Quem abre o painel da staff / who opens the staff panel
Config.AdminAce    = 'gardenespetaculos.admin'
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { 'tester' }

Config.Commands = {
    panel = 'espetaculos',          -- painel da staff / staff panel
}

-- Interações: perto aparece só o nome; as opções aparecem segurando ALT (Garden-UI)
Config.InteractDist = 2.2

-- ---------------------------------------------------------------- pontos / points
--  Cada serviço no seu lugar, cadastrado pela staff no painel (/espetaculos > Pontos),
--  igual ao Correio: cada ponto abre o seu mini painel.
--   bilheteria = comprar ingresso          cartaz   = ver o cronograma das sessões
--   bomboniere = pipoca, amendoim, Fontana Cola, programa, binóculo
--   porta      = entregar o ingresso e entrar (leva para dentro) · tem blip
--   saida      = sair (volta para a porta)
--  O palco, a tela, a plateia e a câmera NÃO são cadastrados: são os lugares nativos
--  do teatro e do cinema de Saint Denis (fixos em Config.Venues abaixo).
--  Stage, screen, audience and camera are NOT registered: they are the native spots.
--   ponto      = [ilegal] apostas no teatro, só aparece para quem tem a Ficha de Latão
--   poltrona   = [ilegal] esconderijo do cinema, só abre no escuro com o Cartão Perfurado
--  mode: 'npc' (atendente) ou 'ponto' (só o lugar; use um balcão/porta que já existe)
Config.PointTypes = {
    bilheteria = { order = 1, npc = 'A_M_O_BlWUpperClass_01', blip = true, label = { pt = 'Bilheteria', en = 'Box office' }, prompt = { pt = 'Comprar ingresso', en = 'Buy a ticket' } },
    cartaz     = { order = 2, npc = '', blip = false, label = { pt = 'Cartaz', en = 'Billboard' }, prompt = { pt = 'Ver o cronograma', en = 'See the schedule' } },
    bomboniere = { order = 3, npc = 'A_F_M_SDChinatown_01', blip = false, label = { pt = 'Bomboniere', en = 'Concessions' }, prompt = { pt = 'Comprar na bomboniere', en = 'Buy at the stand' } },
    porta      = { order = 4, npc = 'S_M_M_UNITRAINGUARDS_01', blip = true, target = true, label = { pt = 'Entrada', en = 'Entrance' }, prompt = { pt = 'Entregar o ingresso e entrar', en = 'Hand over the ticket and go in' } },
    saida      = { order = 5, npc = '', blip = false, label = { pt = 'Saída', en = 'Exit' }, prompt = { pt = 'Sair', en = 'Leave' } },
    ponto      = { order = 6, npc = 'A_M_M_SDDockWorkers_02', blip = false, hidden = true, illegal = true, venue = 'teatro', label = { pt = 'O Ponto', en = 'The Bookie' }, prompt = { pt = 'Falar baixo com o Ponto', en = 'Whisper to the bookie' } },
    poltrona   = { order = 7, npc = '', blip = false, hidden = true, illegal = true, venue = 'cinema', label = { pt = 'Poltrona marcada', en = 'Marked seat' }, prompt = { pt = 'Mexer embaixo da poltrona', en = 'Reach under the seat' } },
}
Config.PointModes = { 'npc', 'ponto' }

-- Porta: animação do ingresso sendo rasgado e escurecer a tela no teleporte
--   ReEnter = quem já entrou nessa sessão volta sem precisar de outro ingresso
Config.Door = { TearMs = 2400, FadeMs = 700, ReEnter = true }

-- ---------------------------------------------------------------- por trás das cortinas / behind the curtain (ilegal)
--  1) O PONTO (teatro): apostas clandestinas nos números de risco. O resultado é sorteado
--     quando o show começa e o palco mostra exatamente aquele final para todo mundo
--     (Antoinette segura ou não o fogo, a jiboia aceita ou não o beijo, Hortensia aguenta ou não).
--  2) POLTRONA MARCADA (cinema): esconderijo embaixo de uma poltrona que só abre com a sala
--     no escuro (filme rolando) e com o Cartão Perfurado. Troca de mercadoria entre grupos.
--  As senhas são ditas no "pedido especial" da bilheteria: o bilheteiro entende e vende o item.
Config.Illegal = {
    Enabled = true,
    Codeword = { teatro = 'a cortina cai duas vezes', cinema = 'a lanterna apagou' },
    SpecialItem = { teatro = 'esp_ficha', cinema = 'esp_cartao' },
    SpecialPrice = { teatro = 15.0, cinema = 12.0 },
    Bets = {
        Min = 1.0, Max = 60.0,
        WinChance = 0.62,       -- chance do número dar certo
        PayWin = 1.5,           -- quem apostou que dá certo recebe 1,5x
        PayFail = 2.4,          -- quem apostou que dá errado recebe 2,4x
        AlertChance = 0.07,     -- chance de cada aposta chamar a atenção da lei
        RepXp = 4,              -- reputação no submundo (Garden-Ilegal) por aposta
        Questions = {
            FIREBREATH   = { pt = 'Antoinette segura o fogo na boca?', en = 'Will Antoinette hold the fire?' },
            SNAKEDANCE_A = { pt = 'A jiboia aceita o beijo de Maya?', en = 'Will the boa take Maya\'s kiss?' },
            SNAKEDANCE_B = { pt = 'A jiboia aceita o beijo de Maya?', en = 'Will the boa take Maya\'s kiss?' },
            STRONGWOMAN  = { pt = 'Hortensia aguenta o bloco e o martelo?', en = 'Will Hortensia take the block and hammer?' },
        },
    },
    Drop = { Slots = 6, Weight = 12000, AlertChance = 0.04, RepXp = 2 },
    LawEvent = 'garden-ilegal:alert',   -- evento do sistema de polícia (Garden-Ilegal)
}

-- ---------------------------------------------------------------- sessões / sessions
Config.Session = {
    Delay        = 180,     -- segundos entre comprar o 1º ingresso e o show começar (3 min)
    Intermission = 60,      -- intervalo entre uma sessão e a próxima da fila
    MaxQueue     = 3,       -- quantas sessões podem esperar na fila de cada casa
    LateEntry    = true,    -- deixa comprar ingresso de sessão que já começou
    LeaveDist    = 45.0,    -- longe disso da plateia, o show para para você (volta ao entrar)
    Announce     = true,    -- avisa quem está perto quando abre sessão nova
    AnnounceDist = 300.0,
    SoonNotice   = 60,      -- aviso "falta 1 minuto" para quem tem ingresso
    EndGrace     = 30,      -- folga depois da duração prevista antes de fechar a sessão
}

-- ---------------------------------------------------------------- itens / items
-- As imagens vão em rsg-inventory/html/images/<image>
Config.Items = {
    esp_ingresso_teatro = { label = { pt = 'Ingresso do Teatro Râleur', en = 'Râleur Theatre Ticket' }, weight = 5, image = 'esp_ingresso_teatro.png', unique = true, useable = true,
        desc = { pt = 'Papel cor de creme, tinta preta e o selo do Théâtre Râleur. Vale uma noite de cortina aberta. Entregue na porta.', en = 'Cream paper, black ink and the seal of the Théâtre Râleur. Good for one night of open curtains. Hand it in at the door.' } },
    esp_ingresso_cinema = { label = { pt = 'Ingresso do Cinema Fontana', en = 'Fontana Cinema Ticket' }, weight = 5, image = 'esp_ingresso_cinema.png', unique = true, useable = true,
        desc = { pt = 'Vale uma sessão de lanterna mágica no Cinema Fontana. A luz apaga, a tela acende. Entregue na porta.', en = 'Good for one magic lantern show at the Fontana Cinema. The lights go down, the screen comes alive. Hand it in at the door.' } },
    esp_ingresso_rasgado = { label = { pt = 'Ingresso Rasgado', en = 'Torn Ticket' }, weight = 2, image = 'esp_ingresso_rasgado.png', unique = true, useable = true,
        desc = { pt = 'Metade de um ingresso, rasgado pelo porteiro. Ainda tem a data, a hora, a fila e o nome de quem entrou. Pode ser colado no caderno.', en = 'Half a ticket, torn by the doorman. It still shows the date, the hour, the row and the name of who went in. Can be pasted in the notebook.' } },
    esp_canhoto = { label = { pt = 'Canhoto de Ingresso', en = 'Ticket Stub' }, weight = 3, image = 'esp_canhoto.png', unique = true, useable = true,
        desc = { pt = 'Ingresso de uma sessão que já passou, sem o rasgo da porta. Quem comprou não entrou. Pode ser colado no caderno.', en = 'A ticket for a show that is over, never torn at the door. Whoever bought it never went in. Can be pasted in the notebook.' } },
    esp_programa = { label = { pt = 'Programa da Temporada', en = 'Season Programme' }, weight = 10, image = 'esp_programa.png', useable = true,
        desc = { pt = 'As folhas da temporada presas na prancheta: o que está em cena, os horários e os preços.', en = 'The season sheets clipped to a board: what is on, the times and the prices.' } },
    esp_binoculo = { label = { pt = 'Binóculo de Teatro', en = 'Opera Glasses' }, weight = 150, image = 'esp_binoculo.png', useable = true,
        desc = { pt = 'Dourado, com cabo para segurar com elegância. Traz o palco para a ponta do nariz.', en = 'Gilded, with a handle to hold it elegantly. Brings the stage right up to your nose.' } },
    esp_pipoca = { label = { pt = 'Pipoca', en = 'Popcorn' }, weight = 80, image = 'esp_pipoca.png', useable = true,
        desc = { pt = 'Estourada na hora, com manteiga e sal, num pacote listrado. Cheiro de sessão.', en = 'Freshly popped with butter and salt in a striped box. Smells like showtime.' } },
    esp_amendoim = { label = { pt = 'Amendoim Torrado', en = 'Roasted Peanuts' }, weight = 80, image = 'esp_amendoim.png', useable = true,
        desc = { pt = 'Torrado no tacho e salgado na medida. Some antes do segundo ato.', en = 'Pan roasted and salted just right. Gone before the second act.' } },
    esp_chester = { label = { pt = 'Fontana Cola', en = 'Fontana Cola' }, weight = 250, image = 'esp_chester.png', useable = true,
        desc = { pt = 'O refrigerante gaseificado de Saint Denis. Doce, escuro, borbulhando no gelo.', en = 'The sparkling soda of Saint Denis. Sweet, dark, fizzing over the ice.' } },
    esp_chester_limao = { label = { pt = 'Fontana com Limão', en = 'Fontana with Lime' }, weight = 260, image = 'esp_chester_limao.png', useable = true,
        desc = { pt = 'Fontana Cola no copo baixo, com uma rodela de limão e canudo. O pedido da casa.', en = 'Fontana Cola in a short glass with a slice of lime and a straw. The house order.' } },
    esp_ficha = { label = { pt = 'Ficha de Latão', en = 'Brass Token' }, weight = 10, image = 'esp_ficha.png', useable = false,
        desc = { pt = 'Uma ficha gasta, sem valor em dinheiro. No teatro, alguém atrás da cortina sabe para que ela serve.', en = 'A worn token with no cash value. At the theatre, someone behind the curtain knows what it is for.' } },
    esp_cartao = { label = { pt = 'Cartão Perfurado', en = 'Punched Card' }, weight = 5, image = 'esp_cartao.png', useable = false,
        desc = { pt = 'Tira de papel com uma fileira de furos. Não é ingresso. No escuro do cinema, abre o que não se vê.', en = 'A paper strip with a row of holes. It is not a ticket. In the dark of the cinema, it opens what cannot be seen.' } },
}
Config.RegisterItems = true     -- cadastra os itens sozinho no rsg-core / auto-register items in rsg-core

Config.StubItem    = 'esp_canhoto'           -- ingresso de sessão que passou sem uso / unused ticket of a past show
Config.TornItem    = 'esp_ingresso_rasgado'  -- rasgado na porta, vira pista / torn at the door, a clue
Config.ClueYear    = 1888                    -- ano escrito nos papéis / year printed on the papers
Config.Notebook    = 'Garden-Ilegal'            -- caderno de investigação (export PasteNote)
Config.ProgramItem = 'esp_programa'
Config.GlassesItem = 'esp_binoculo'

-- Bomboniere (vendida nas duas bilheterias) / concession stand
--   hunger/thirst = quanto enche (0-100) · anim = 'eat' | 'drink'
Config.Snacks = {
    { item = 'esp_pipoca',   price = 0.50, hunger = 8,  thirst = -2, anim = 'eat' },
    { item = 'esp_amendoim', price = 0.40, hunger = 6,  thirst = -3, anim = 'eat' },
    { item = 'esp_chester',  price = 0.50, hunger = 0,  thirst = 14, anim = 'drink' },
    { item = 'esp_chester_limao', price = 0.60, hunger = 0, thirst = 16, anim = 'drink' },
    { item = 'esp_programa', price = 0.20 },
    { item = 'esp_binoculo', price = 6.00 },
}

-- ---------------------------------------------------------------- casas / venues
--  zone = plateia NATIVA (centro + raio) · cam = câmera do palco · projection = tela nativa do cinema
--  Fixos: são os lugares do próprio jogo (interior do teatro e a tela da lanterna mágica).
--  Bilheteria, porta, saída etc. são cadastradas no painel (/espetaculos > Pontos).
Config.Venues = {
    teatro = {
        kind  = 'theatre',
        label = { pt = 'Théâtre Râleur', en = 'Théâtre Râleur' },
        sub   = { pt = 'Teatro de variedades', en = 'Variety theatre' },
        ticket = 'esp_ingresso_teatro',
        zone  = { c = vector3(2546.2, -1297.4, 49.2), r = 15.0, h = 7.0 },
        cam   = { pos = vector3(2546.4, -1293.6, 50.9), at = vector3(2546.4, -1305.6, 49.0), fov = 42.0 },
        rows  = 'ABCDEFGH', seats = 14,
        blip  = 'blip_ambient_theatre',
    },
    cinema = {
        kind  = 'cinema',
        label = { pt = 'Cinema Fontana', en = 'Fontana Cinema' },
        sub   = { pt = 'Teatro de lanterna mágica', en = 'Magic lantern theatre' },
        ticket = 'esp_ingresso_cinema',
        zone  = { c = vector3(2697.2, -1353.5, 49.0), r = 13.0, h = 6.0 },
        cam   = { pos = vector3(2694.6, -1356.4, 50.4), at = vector3(2702.5, -1348.8, 49.8), fov = 40.0 },
        rows  = 'ABCDEF', seats = 10,
        blip  = 'blip_ambient_theatre',
        -- projeção (tela, render target e projetor) / projection setup
        projection = {
            originPos = vector3(2688.55, -1361.38, 54.24), originRot = vector3(7.1, 0.0, 145.6),
            renderTarget = 'bla_theater', targetModel = 'SCRIPT_RT_VAL_MAGICLANTERN',
            screenPos = vector3(2702.49, -1348.78, 49.61), screenRot = vector3(0.0, 0.0, 130.1),
            render = { 0.5, 0.5, 1.0, 1.0 },
            audiencePos = vector3(2697.2, -1353.5, 49.01), volume = 6.0,
        },
    },
}
Config.VenueOrder = { 'teatro', 'cinema' }

-- ---------------------------------------------------------------- catálogo do teatro / theatre bill
--  acts = números do palco em sequência (ver shared/stage.lua) · dur = duração prevista (s)
Config.Theatre = {
    StageSets = true,   -- liga os cenários do palco de cada número (interior do teatro)
    Shows = {
        { id = 'cancan', tag = { pt = 'Dança', en = 'Dance' }, price = 2.00, dur = 330, acts = { 'CANCAN_A', 'CANCAN_B' },
          title = { pt = 'Can-Can Parisiense', en = 'Parisian Can-Can' },
          who   = { pt = 'Corpo de baile do Râleur', en = 'The Râleur dance troupe' },
          desc  = { pt = 'Saias voando, chutes no alto e a orquestra a mil: o número que abriu a temporada.', en = 'Flying skirts, high kicks and the orchestra at full tilt: the act that opened the season.' } },
        { id = 'fogo', tag = { pt = 'Fogo', en = 'Fire' }, price = 2.00, dur = 300, acts = { 'FIREDANCE_A', 'FIREBREATH' },
          title = { pt = 'Antoinette e as Chamas', en = 'Antoinette and the Flames' },
          who   = { pt = 'Antoinette Sanseverino', en = 'Antoinette Sanseverino' },
          desc  = { pt = 'Tochas girando, fogo na boca e um palco que esquenta a plateia inteira.', en = 'Spinning torches, fire-breathing and a stage that warms the whole house.' } },
        { id = 'lotus', tag = { pt = 'Fogo', en = 'Fire' }, price = 1.50, dur = 200, acts = { 'FIREDANCE_B' },
          title = { pt = 'A Dança dos Lótus', en = 'The Lotus Dance' },
          who   = { pt = 'Antoinette Sanseverino', en = 'Antoinette Sanseverino' },
          desc  = { pt = 'Duas flores de fogo nas mãos e uma dança lenta no escuro.', en = 'Two flowers of fire in her hands and a slow dance in the dark.' } },
        { id = 'serpente', tag = { pt = 'Exótico', en = 'Exotic' }, price = 2.00, dur = 260, acts = { 'SNAKEDANCE_A', 'SNAKEDANCE_B' },
          title = { pt = 'A Misteriosa Maya', en = 'The Mysterious Maya' },
          who   = { pt = 'Maya e sua jiboia', en = 'Maya and her boa' },
          desc  = { pt = 'Uma cobra de três metros, uma dançarina sem medo e o beijo que ninguém espera.', en = 'A ten-foot snake, a fearless dancer and the kiss nobody expects.' } },
        { id = 'espadas', tag = { pt = 'Exótico', en = 'Exotic' }, price = 1.50, dur = 200, acts = { 'SWORDDANCE' },
          title = { pt = 'Maya e a Espada', en = 'Maya and the Sword' },
          who   = { pt = 'Maya', en = 'Maya' },
          desc  = { pt = 'A lâmina equilibrada na testa, no ombro, no quadril, sem nunca cair.', en = 'The blade balanced on her brow, shoulder and hip, never falling.' } },
        { id = 'forca', tag = { pt = 'Força', en = 'Strength' }, price = 2.00, dur = 320, acts = { 'STRONGWOMAN', 'FLEXFIGHT' },
          title = { pt = 'Hortensia, a Mulher de Ferro', en = 'Hortensia, the Iron Woman' },
          who   = { pt = 'Hortensia e um voluntário corajoso', en = 'Hortensia and a brave volunteer' },
          desc  = { pt = 'Lista telefônica rasgada ao meio, bloco quebrado na barriga e um desafio para os valentes da plateia.', en = 'A phone book torn in two, a block smashed on her belly and a challenge for the bold.' } },
        { id = 'bala', tag = { pt = 'Magia', en = 'Magic' }, price = 2.50, dur = 240, acts = { 'BULLETCATCH' },
          title = { pt = 'Lazarus Pega a Bala', en = 'Lazarus Catches the Bullet' },
          who   = { pt = 'Benjamin Lazarus', en = 'Benjamin Lazarus' },
          desc  = { pt = 'Um revólver de verdade, um voluntário da plateia e uma bala presa nos dentes.', en = 'A real revolver, a volunteer from the crowd and a bullet caught in his teeth.' } },
        { id = 'fuga', tag = { pt = 'Magia', en = 'Magic' }, price = 2.50, dur = 360, acts = { 'ESCAPEARTIST', 'ESCAPENOOSE' },
          title = { pt = 'A Fuga Impossível', en = 'The Impossible Escape' },
          who   = { pt = 'Benjamin Lazarus', en = 'Benjamin Lazarus' },
          desc  = { pt = 'Some de uma caixa trancada, reaparece na plateia e enfrenta a forca de camisa de força.', en = 'Vanishes from a locked box, reappears in the crowd and faces the noose in a straitjacket.' } },
        { id = 'banda', tag = { pt = 'Música', en = 'Music' }, price = 1.50, dur = 300, acts = { 'BIGBAND_A', 'BIGBAND_B' },
          title = { pt = 'Quarteto do Râleur', en = 'The Râleur Quartet' },
          who   = { pt = 'Voz, piano, contrabaixo e bateria', en = 'Voice, piano, bass and drums' },
          desc  = { pt = 'Ragtime e baladas da casa para quem só quer sentar e ouvir.', en = 'Ragtime and house ballads for those who just want to sit and listen.' } },
        { id = 'estranhos', tag = { pt = 'Curiosidades', en = 'Curiosities' }, price = 2.00, dur = 240, acts = { 'ODDFELLOWS' },
          title = { pt = 'Os Companheiros Estranhos', en = 'The Odd Fellows' },
          who   = { pt = 'Miss Marjorie e o Magnífico', en = 'Miss Marjorie and the Magnifico' },
          desc  = { pt = 'Chicote, mistério e o mestre de cerimônias mais estranho de Lemoyne.', en = 'A bullwhip, a mystery and the strangest showman in Lemoyne.' } },
        { id = 'noite', tag = { pt = 'Grande noite', en = 'Grand night' }, price = 5.00, dur = 1080, featured = true,
          acts = { 'CANCAN_A', 'FIREBREATH', 'STRONGWOMAN', 'SNAKEDANCE_B', 'BIGBAND_B' },
          title = { pt = 'Noite de Variedades', en = 'Variety Night' },
          who   = { pt = 'Cinco números, uma cortina só', en = 'Five acts, one curtain' },
          desc  = { pt = 'Can-can, fogo, força, a serpente e a orquestra fechando a noite. O ingresso mais disputado da casa.', en = 'Can-can, fire, strength, the serpent and the band to close. The hottest ticket in the house.' } },
    },
}

-- ---------------------------------------------------------------- catálogo do cinema / cinema bill
--  film = filme do jogo (ver shared/stage.lua) · dur = duração prevista (s)
Config.Cinema = {
    Shows = {
        { id = 'urso', tag = { pt = 'Lanterna mágica', en = 'Magic lantern' }, price = 1.00, dur = 240, film = 'BEAR',
          title = { pt = 'O Urso', en = 'The Bear' },
          desc  = { pt = 'Um caçador, uma floresta e o urso que ninguém quis acreditar que existia.', en = 'A hunter, a forest and the bear no one believed in.' } },
        { id = 'josiah', tag = { pt = 'Lanterna mágica', en = 'Magic lantern' }, price = 1.00, dur = 240, film = 'JOSIAH',
          title = { pt = 'A Lenda de Josiah Blackwater', en = 'The Legend of Josiah Blackwater' },
          desc  = { pt = 'O herói da fronteira em quadros pintados à mão, com narração ao vivo.', en = 'The frontier hero in hand-painted slides, with live narration.' } },
        { id = 'voo', tag = { pt = 'Lanterna mágica', en = 'Magic lantern' }, price = 1.00, dur = 240, film = 'SECRET_OF_MANFLIGHT',
          title = { pt = 'O Segredo do Voo Humano', en = 'The Secret of Man Flight' },
          desc  = { pt = 'Asas de lona, colinas altas e homens que juram que vão voar.', en = 'Canvas wings, tall hills and men who swear they will fly.' } },
        { id = 'mundo', tag = { pt = 'Lanterna mágica', en = 'Magic lantern' }, price = 1.00, dur = 240, film = 'SAVIORS_AND_SAVAGES',
          title = { pt = 'Ver o Mundo', en = 'See the World' },
          desc  = { pt = 'Uma volta ao mundo sem sair da cadeira, do jeito que se imaginava em 1888.', en = 'A trip around the world without leaving your seat, as imagined in 1888.' } },
        { id = 'fantasma', tag = { pt = 'Lanterna mágica', en = 'Magic lantern' }, price = 1.20, dur = 240, film = 'GHOST_STORY',
          title = { pt = 'Uma Serenata Fantasmagórica', en = 'A Ghastly Serenade' },
          desc  = { pt = 'Uma história de assombração para ouvir de luz apagada. Não recomendada aos nervosos.', en = 'A ghost story best heard with the lights out. Not for the nervous.' } },
        { id = 'corrente', tag = { pt = 'Desenho', en = 'Cartoon' }, price = 0.80, dur = 180, film = 'DIRECT_CURRENT_DAMNATION',
          title = { pt = 'Danação da Corrente Contínua!', en = 'Direct Current Damnation!' },
          desc  = { pt = 'A guerra das correntes elétricas contada em desenho animado.', en = 'The war of the currents told as a cartoon.' } },
        { id = 'fazendeiro', tag = { pt = 'Desenho', en = 'Cartoon' }, price = 0.80, dur = 180, film = 'FARMERS_DAUGHTER',
          title = { pt = 'A Filha do Fazendeiro', en = 'The Farmer\'s Daughter' },
          desc  = { pt = 'Romance, confusão e um fazendeiro com uma espingarda.', en = 'Romance, mayhem and a farmer with a shotgun.' } },
        { id = 'medicina', tag = { pt = 'Desenho', en = 'Cartoon' }, price = 0.80, dur = 180, film = 'MODERN_MEDICINE',
          title = { pt = 'Medicina Moderna', en = 'Modern Medicine' },
          desc  = { pt = 'Um tônico milagroso e os efeitos que ninguém avisou.', en = 'A miracle tonic and the side effects nobody mentioned.' } },
        { id = 'forte', tag = { pt = 'Desenho', en = 'Cartoon' }, price = 0.80, dur = 180, film = 'WORLDS_STRONGEST_MAN',
          title = { pt = 'O Homem Mais Forte do Mundo', en = 'The World\'s Strongest Man' },
          desc  = { pt = 'Bigode, músculos e um ego maior que os halteres.', en = 'A moustache, muscles and an ego bigger than the dumbbells.' } },
        { id = 'desenhando', tag = { pt = 'Desenho', en = 'Cartoon' }, price = 0.80, dur = 180, film = 'SKETCHING_FOR_SWEETHEART',
          title = { pt = 'Desenhando para a Amada', en = 'Sketching for Sweetheart' },
          desc  = { pt = 'Um desenhista apaixonado e uma moça de papel que sai do quadro.', en = 'A smitten sketch artist and a paper lady who steps off the page.' } },
    },
}

-- ---------------------------------------------------------------- câmera e binóculo / camera and glasses
Config.Camera = {
    FovMin = 14.0, FovMax = 60.0, FovStep = 3.0,
    ExitKey = 0x8CC9CD42, ExitLabel = 'X',       -- X sai da câmera / binóculo
}
