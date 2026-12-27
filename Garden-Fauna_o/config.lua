---------------------------------------------------------------------------
--  GARDEN FAUNA · by Garden Studios
--  Bestiário da fauna: animais, aves, peixes, cavalos e lendários · binóculo · câmera · amostras com a Varmint
--  (as plantas ficam no Garden Flora, vendido à parte ou no pacote)
---------------------------------------------------------------------------
Config = {}

-- IDIOMA / LANGUAGE: 'pt' = Português | 'en' = English (cada jogador também troca no livro)
Config.Language = 'pt'
Config.Debug = false

-- Onde ficam as imagens dos itens/animais (pasta de imagens do seu inventário)
Config.ImagePath = 'nui://rsg-inventory/html/images/'

-- Comando para abrir o livro (deixe '' para abrir só usando o item Bestiário Fauna)
Config.Command = 'fauna'
Config.CommandNeedsBook = true          -- o comando só funciona se a pessoa tiver o livro

-- Admin: ace permission OU grupo do RSG (god/admin)
Config.AdminAce = 'gardenfauna.admin'
Config.AdminGroups = { 'god', 'admin' }
-- Jobs que administram o Bestiário (aba Admin, recompensas, ferramentas).
-- [job] = grau mínimo. O resto do script é livre pra qualquer jogador.
Config.ManagerJobs = { naturalist = 0, tester = 0 }

---------------------------------------------------------------------------
-- ITENS
-- RegisterItems = true -> o script cria sozinho os itens que ainda não existem no rsg-core.
-- Se preferir, copie o bloco do README para o rsg-core/shared/items.lua.
---------------------------------------------------------------------------
Config.RegisterItems = true
Config.Items = {
    book       = 'bestiario_fauna',
    kit        = 'kit_amostra',
    vial       = 'frasco_vazio',
    sample     = 'amostra_animal',
    feather    = 'pena_ave',
    tonic      = 'tonico_reanimador',
    pheromone  = 'feromonio_lendario',
    hint       = 'pagina_rasgada',
    legendMap  = 'mapa_lendarios',
    -- itens do jogo que já existem no RSG
    binoculars = { 'weapon_kit_binoculars', 'weapon_kit_binoculars_improved' },
    camera     = { 'weapon_kit_camera', 'weapon_kit_camera_advanced' },
    varmint    = { 'weapon_rifle_varmint' },
    tranqAmmo  = 'AMMO_22_TRANQUILIZER',
}

-- label / descrição de cada item novo (no idioma de Config.Language)
Config.ItemDefs = {
    bestiario_fauna    = { weight = 400,  image = 'document_player_journal.png', unique = true,  useable = true,
                           label = { pt = 'Bestiário Fauna', en = 'Fauna Bestiary' },
                           desc  = { pt = 'Seu diário de campo da fauna: animais, aves, peixes, cavalos e lendas da fronteira.', en = 'Your fauna field journal: animals, birds, fish, horses and legends of the frontier.' } },
    kit_amostra        = { weight = 500,  image = 'kit_role_naturalist_sample_kit.png', unique = false, useable = true,
                           label = { pt = 'Kit de Amostra', en = 'Sample Kit' },
                           desc  = { pt = 'Use para colocar no chão. Na área em volta do kit você coleta amostras dos animais sedados.', en = 'Use it to place it on the ground. Around the kit you can take samples from sedated animals.' } },
    frasco_vazio       = { weight = 50,   image = 'consumable_tonic_used.png', unique = false, useable = false,
                           label = { pt = 'Frasco Vazio', en = 'Empty Vial' },
                           desc  = { pt = 'Frasco para amostras (só é gasto se Config.Kit.NeedVial = true).', en = 'Sample vial (only used if Config.Kit.NeedVial = true).' } },
    pena_ave           = { weight = 10,   image = 'provision_bird_feather_flight.png', unique = true, useable = false,
                           label = { pt = 'Pena de Ave', en = 'Bird Feather' },
                           desc  = { pt = 'Pena tirada de uma ave. Prense no Bestiário para registrar a espécie.', en = 'Feather taken from a bird. Press it in the Bestiary to record the species.' } },
    amostra_animal     = { weight = 80,   image = 'weapon_kit_generic_animal_sample.png', unique = true, useable = false,
                           label = { pt = 'Amostra Animal', en = 'Animal Sample' },
                           desc  = { pt = 'Amostra catalogada. Arquive no Bestiário para ganhar pontos.', en = 'Catalogued sample. File it in the Bestiary for points.' } },
    tonico_reanimador  = { weight = 100,  image = 'consumable_tonic_animal_reviver.png', unique = false, useable = true,
                           label = { pt = 'Tônico Reanimador', en = 'Animal Reviver' },
                           desc  = { pt = 'Acorda um animal sedado ou reanima um animal que acabou de cair.', en = 'Wakes a sedated animal or revives one that just fell.' } },
    feromonio_lendario = { weight = 100,  image = 'consumable_role_naturalist_legendary_animal_pheromone.png', unique = false, useable = true,
                           label = { pt = 'Feromônio Lendário', en = 'Legendary Pheromone' },
                           desc  = { pt = 'Atrai animais raros e lendários para perto por alguns minutos.', en = 'Attracts rare and legendary animals for a few minutes.' } },
    pagina_rasgada     = { weight = 10,   image = 'pagina_rasgada.png', unique = true, useable = true,
                           label = { pt = 'Página Rasgada', en = 'Torn Page' },
                           desc  = { pt = 'Um pedaço de diário com uma pista sobre algo raro.', en = 'A scrap of journal with a clue about something rare.' } },
    mapa_lendarios     = { weight = 50,   image = 'document_map_role_naturalist_legendary_animal.png', unique = false, useable = true,
                           label = { pt = 'Mapa de Lendários', en = 'Legendary Animals Map' },
                           desc  = { pt = 'Marca no mapa as áreas onde lendas já foram vistas.', en = 'Marks on the map where legends have been sighted.' } },
}

---------------------------------------------------------------------------
-- XP E PONTOS
-- Cada marca dá XP/pontos só na PRIMEIRA vez daquela espécie.
-- mult: raridade 1/2/3 e lendário (4); qualidade 1/2/3 estrelas
---------------------------------------------------------------------------
Config.XP = {
    study  = 40,    -- binóculo (observar)
    record = 50,    -- câmera (registrar)
    sample = 80,    -- amostra com a Varmint
    feather = 70,   -- prensar a pena de uma ave
    catch  = 50,    -- pescar um peixe
    trophy = 90,    -- pescar um troféu
    ride   = 40,    -- montar uma raça de cavalo
    rescue = 120,   -- libertar animal preso
    revive = 30,    -- reanimar animal com tônico
    repeatNote = 4, -- observar de novo uma espécie que já tem (só anotação)
    rarity  = { 1.0, 1.6, 2.6, 5.0 },
    quality = { 0.7, 1.0, 1.4 },
}
Config.Points = {
    study = 8, record = 10, sample = 15, rescue = 30, revive = 6,
    feather = 12, catch = 10, trophy = 20, ride = 8,
    archive = { 10, 20, 40, 120 },   -- arquivar amostra no livro, por raridade (1/2/3/lendário)
    rarity  = { 1.0, 1.5, 2.5, 5.0 },
}

---------------------------------------------------------------------------
-- NÍVEIS 1–20 (xp = total acumulado para chegar no nível)
-- unlock: o que libera | rewards: itens/pontos ao subir
---------------------------------------------------------------------------
Config.Unlocks = {
    camera    = 2,   -- registrar com câmera
    sample    = 3,   -- amostras com a Varmint
    rescue    = 4,   -- eventos de resgate
    legendary = 5,   -- lendários começam a aparecer
    pheromone = 7,   -- usar feromônio
    legendMap = 10,  -- usar mapa de lendários
}
Config.Levels = {}
local TITLES = {
    { pt = 'Curioso da Fauna', en = 'Wildlife Enthusiast' }, { pt = 'Observador', en = 'Observer' }, { pt = 'Aprendiz de Campo', en = 'Field Apprentice' },
    { pt = 'Leitor de Rastros', en = 'Track Reader' }, { pt = 'Rastreador', en = 'Tracker' }, { pt = 'Observador de Aves', en = 'Birdwatcher' },
    { pt = 'Zoólogo de Campo', en = 'Field Zoologist' }, { pt = 'Amigo dos Bichos', en = 'Friend of Beasts' }, { pt = 'Cartógrafo da Fauna', en = 'Fauna Cartographer' },
    { pt = 'Naturalista', en = 'Naturalist' }, { pt = 'Guardião da Trilha', en = 'Trail Warden' }, { pt = 'Ilustrador Científico', en = 'Scientific Illustrator' },
    { pt = 'Pesquisador', en = 'Researcher' }, { pt = 'Caçador de Lendas', en = 'Legend Seeker' }, { pt = 'Catedrático', en = 'Scholar' },
    { pt = 'Mestre Zoólogo', en = 'Master Zoologist' }, { pt = 'Sábio da Fronteira', en = 'Frontier Sage' }, { pt = 'Lenda Viva', en = 'Living Legend' },
    { pt = 'Grão-Naturalista', en = 'Grand Naturalist' }, { pt = 'Mestre do Bestiário', en = 'Master of the Bestiary' },
}
local LEVEL_REWARDS = {
    [2]  = { { item = 'frasco_vazio', amount = 5 } },
    [3]  = { { item = 'kit_amostra', amount = 1 }, { item = 'frasco_vazio', amount = 5 } },
    [5]  = { { item = 'feromonio_lendario', amount = 1 }, { item = 'pagina_rasgada', amount = 1 } },
    [7]  = { { item = 'tonico_reanimador', amount = 2 } },
    [10] = { { item = 'mapa_lendarios', amount = 1 }, { points = 300 } },
    [15] = { { item = 'feromonio_lendario', amount = 3 }, { points = 600 } },
    [20] = { { points = 1500 } },
}
for i = 1, 20 do
    Config.Levels[i] = {
        xp = i == 1 and 0 or math.floor(120 * (i - 1) ^ 1.8 / 10 + 0.5) * 10,
        title = TITLES[i],
        rewards = LEVEL_REWARDS[i],
    }
end

---------------------------------------------------------------------------
-- BINÓCULO / CÂMERA
---------------------------------------------------------------------------
Config.Study = {
    MaxDistance   = 140.0,
    MinDistance   = 3.0,
    StudyTime     = 5.0,     -- segundos olhando o animal pelo binóculo
    LoseTime      = 0.8,     -- quanto tempo pode perder o animal de vista sem zerar
    AngleFactor   = 0.22,    -- tolerância da mira (maior = mais fácil)
    CameraMaxDistance = 60.0,
    CameraCooldown = 1.5,    -- segundos entre fotos/registros
    BestDistance  = { 12.0, 60.0 },  -- distância ideal pra qualidade máxima (binóculo)
    RepeatCooldown = 90,     -- segundos para anotar de novo a mesma espécie
}

---------------------------------------------------------------------------
-- VARMINT + AMOSTRAS
---------------------------------------------------------------------------
Config.Sedate = {
    Hits       = { small = 1, medium = 2, large = 3, legendary = 5 },
    SleepTime  = { small = 45, medium = 60, large = 75, legendary = 90 }, -- segundos dormindo
    ScanRadius = 150.0,
    SampleTime = 6000,       -- ms coletando
    SampleRange = 2.6,
    KeepAlive  = true,       -- devolve a vida do animal (o dardo não mata)
}

-- KIT DE AMOSTRA: usa o item -> o kit vai pro chão (igual a bolsa). Na área em volta dele dá pra coletar amostras.
Config.Kit = {
    Models   = { 'mp007_p_mp_naturalist_tonicbox01x', 'p_doc_syringeset01x', 'p_bag_leather_doctor' }, -- o primeiro que existir
    Radius   = 25.0,     -- metros em volta do kit onde a coleta funciona
    NeedVial = false,    -- true = cada amostra também gasta um Frasco Vazio
    ShowArea = true,     -- círculo no chão + área no mapa
}

---------------------------------------------------------------------------
-- LENDÁRIOS
---------------------------------------------------------------------------
Config.Legendary = {
    Enabled        = true,
    CheckInterval  = 60,        -- segundos entre cada sorteio
    BaseChance     = 0.05,      -- 5% por sorteio estando na área com a condição certa
    HintMultiplier = 2.5,       -- tem a página rasgada desse lendário
    PheromoneMultiplier = 4.0,
    Despawn        = 600,       -- segundos até sumir se ninguém achar
    Cooldown       = 45,        -- minutos até o mesmo lendário aparecer de novo (servidor todo)
    HealthMult     = 4.0,
    ShowAreaBlip   = true,      -- círculo no mapa quando ele aparece (só pra quem tem a pista)
}

---------------------------------------------------------------------------
-- PÁGINAS RASGADAS (PISTAS)
---------------------------------------------------------------------------
Config.Hints = {
    Enabled    = true,
    Price      = 15,            -- Gardens (dinheiro) para comprar no livro
    PointsPrice = 0,            -- ou pontos (0 = desligado)
    MapMinutes = 15,            -- minutos que a área da pista fica marcada no mapa ao ler
    SampleDropChance = 0.05,
    -- Lojas onde também dá pra comprar (balão na frente do balcão). Deixe vazio pra só comprar no livro.
    Vendors = {
        -- { coords = vec3(-322.25, 803.97, 117.88), label = 'Valentine' },
    },
}

---------------------------------------------------------------------------
-- RESGATE DE ANIMAIS PRESOS
---------------------------------------------------------------------------
Config.Rescue = {
    Enabled    = true,
    Interval   = 8,              -- minutos entre sorteios
    Chance     = 0.35,
    HoldTime   = 5000,
    TrapModel  = 'p_beartrap01x',
    Timeout    = 300,            -- segundos até o evento sumir
    Pool = { 'rabbit', 'fox', 'raccoon', 'coyote', 'deer', 'opossum', 'skunk', 'badger', 'boar', 'javelina', 'armadillo', 'beaver' },
}

---------------------------------------------------------------------------
-- FEROMÔNIO / TÔNICO / MAPA
---------------------------------------------------------------------------
Config.Pheromone = { Duration = 600, SpawnEvery = 90, SpawnDistance = { 55.0, 85.0 } }
Config.Tonic     = { ReviveWindow = 120 }   -- segundos depois da morte que ainda dá pra reanimar
Config.LegendMap = { Minutes = 30 }

---------------------------------------------------------------------------
-- DISCORD / RANKING
---------------------------------------------------------------------------
Config.Webhook = ''              -- aviso de "primeira descoberta do servidor"
Config.LeaderboardSize = 10

---------------------------------------------------------------------------
-- TECLAS (hash dos controles do RedM)
---------------------------------------------------------------------------
-- true = perto aparece só o nome e as opções aparecem segurando ALT (precisa do Garden-UI)
-- true = near you only see the name; hold ALT for the options (needs Garden-UI)
Config.AltMenu = true

Config.Keys = {
    Interact  = 0xCEFD9220,  -- E (só sem o Garden-UI / only without Garden-UI)
    Secondary = 0x760A9C6F,  -- G
    Aim       = 0xF84FA74F,  -- botão direito
    Attack    = 0x07CE1E61,  -- botão esquerdo
    Cancel    = 0x8CC9CD42,  -- X
    Left      = 0xA65EBAB4,  -- seta esquerda
    Right     = 0xDEB34313,  -- seta direita
    Enter     = 0xC7B5340A,  -- enter
    Back      = 0x156F7119,  -- backspace / esc
}

---------------------------------------------------------------------------
-- ANIMAÇÕES (escolhidas pelos testers) · { dict, clip, flag } ou { scenario = 'NOME' }
---------------------------------------------------------------------------
Config.Anims = {
    -- amostra de sangue (animal sedado): durante a coleta e no final
    sample  = { loop = { dict = 'mech_animal_interaction@dog@patting@1h', clip = 'base' },
                finish = { dict = 'script_proc@loansharking@undertaker@collect_loot', clip = 'pickup_player', ms = 1500 } },
    -- pena (ave caída): durante e no final
    feather = { loop = { dict = 'mech_pickup@loot@medicine_crate@ground', clip = 'enter_f' },
                finish = { dict = 'mech_pickup@loot@medicine_crate@ground', clip = 'exit_find_two_items', ms = 1500 } },
}

-- =====================================================================
--  VISUAL / BRANDING
--  PT: troque nomes, títulos e cores da interface sem mexer no código.
--  EN: rename titles and recolor the interface without touching code.
-- =====================================================================
Config.Brand = {
    -- PT: nome da marca nos títulos (padrão 'Garden'). Use '' para tirar o nome.
    -- EN: brand name shown in titles (default 'Garden'). Use '' to remove it.
    Name = 'Garden',

    -- PT: troque qualquer título ou texto da interface: ['Texto original'] = 'Texto novo'
    -- EN: replace any title or text in the UI:          ['Original text'] = 'New text'
    Titles = {
        -- ['Garden Correio'] = 'Correios da Cidade',
    },

    -- PT: cores da interface (#RRGGBB). Mude só as que quiser.
    -- EN: interface colors (#RRGGBB). Change only the ones you want.
    Colors = {
        Accent       = '#2bb5d8', -- PT: cor principal (botões, destaques)  EN: main color (buttons, highlights)
        Success      = '#3fbf7f', -- PT: sucesso / confirmar                 EN: success / confirm
        SuccessLight = '#7fe0a8', -- PT: sucesso claro                       EN: light success
        Danger       = '#ff5a6a', -- PT: erro / apagar                       EN: error / delete
        DangerLight  = '#ff9aa4', -- PT: erro claro                          EN: light error
        Warning      = '#f2b34a', -- PT: aviso                               EN: warning
        Background   = '#18191b', -- PT: fundo                               EN: background
        Panel        = '#1b1c1f', -- PT: painéis                             EN: panels
        Border       = '#2a2c30', -- PT: bordas                              EN: borders
        Muted        = '#c9cdd2', -- PT: texto secundário                    EN: secondary text
        Replace = {
            -- PT: troque qualquer outra cor exata   EN: swap any other exact color
            -- ['#666a72'] = '#7a5c3e',
        },
    },

    -- PT: seu logo (link de imagem). '' mantém o nosso, false esconde.
    -- EN: your own logo (image URL). '' keeps ours, false hides it.
    Logo = '',
}
