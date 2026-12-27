Config = {}

-- Idioma padrão: 'pt' = Português | 'en' = English (cada pessoa também troca no botão PT/EN dos painéis)
Config.Language = 'pt'

-- ============================================================================
--  Garden Moonshine · Garden Studios
--  Destilaria clandestina no estilo do Moonshiner do Red Dead Online:
--  cabanas com porão secreto (interiores nativos do jogo), mosto, alambique com
--  lotes que ficam prontos com o tempo, estoque, entregas de carroça, bar
--  clandestino com banda, melhorias que mudam o porão e níveis de destilador.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Permissões
-- ----------------------------------------------------------------------------
Config.AdminCommand = 'moonshine'                         -- /moonshine abre o painel de cadastro
Config.AdminAce     = 'gardenmoonshine.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0, moonshiner = 2 }       -- [job] = grau mínimo (tester libera tudo)
Config.ProduceJobs  = nil                                  -- nil = qualquer dono/sócio produz | ex.: { 'moonshiner' }

-- ----------------------------------------------------------------------------
-- Interação
-- ----------------------------------------------------------------------------
Config.AltMenu       = true          -- true = segure ALT para ver as opções (Garden-UI) / hold ALT for the options
Config.InteractKey   = 0xCEFD9220   -- E (só sem o Garden-UI / only without Garden-UI)
Config.InteractLabel = 'E'
Config.InteractDist  = 1.8
Config.PlaceRange    = 25.0         -- alcance da mira ao cadastrar pontos
Config.MoneyType     = 'cash'
Config.MoneyLabel    = 'Gardens'
Config.ImagePath     = 'nui://rsg-inventory/html/images/'
Config.RegisterItems = true         -- cria sozinho os itens que ainda não existem no rsg-core

-- ----------------------------------------------------------------------------
-- Cabanas
--   Price      = preço para comprar uma cabana sem dono (0 = só o admin define o dono)
--   MaxPerChar = quantas cabanas um personagem pode ter
--   MaxPartners= sócios que o dono pode adicionar (entram e produzem)
-- ----------------------------------------------------------------------------
Config.Shack = {
    Price       = 750,
    MaxPerChar  = 1,
    MaxPartners = 3,
    BlipSprite  = 1879260108,       -- ícone de destilaria
    BlipName    = { pt = 'Cabana de Moonshine', en = 'Moonshine Shack' },
    InsideRadius = 45.0,            -- raio do porão (para saber que a pessoa está lá dentro)
}

-- Entrada e saída com animação (igual ao Online)
--   o personagem anda até a porta, abaixa para abrir o alçapão, a câmera mostra
--   a cena, a tela escurece e ele aparece descendo a escada do porão.
Config.Door = {
    WalkMs   = 1200,                -- tempo andando até a porta
    Anim     = { dict = 'amb_work@world_human_crouch_inspect@male_c@idle_a', clip = 'idle_a', ms = 1600, flag = 1 },
    Cam      = { Enabled = true, Dist = 2.6, Height = 1.1, Side = 1.4, Fov = 45.0 },
    FadeOut  = 700,
    FadeIn   = 900,
    StepIn   = 1.6,                 -- metros que ele anda depois de chegar (descendo a escada)
}

-- Interiores nativos (porões das cabanas do Online). O admin importa com 1 clique em /moonshine.
--   sets = conjuntos de entidades sempre ligados · still = alambique por nível de melhoria
Config.Presets = {
    bayou = {
        label = 'Bayou Nwa', imaps = { 'mp006_a3supp_moonshine01', 'mp006_a3supp_moonshine01_plug' }, interior = 77313,
        entrance = vec4(1785.308, -821.444, 42.862, 120.467), exit = vec4(1786.137, -814.233, 192.596, 224.800),
        sets = { 'mp006_mshine_shelfwall1', 'mp006_mshine_shelfwall2', 'mp006_mshine_still_hatch', 'mp006_mshine_location5', 'mp006_mshine_hidden_door_open' },
    },
    grizzlies = {
        label = 'Grizzlies', imaps = { 'mp006_a2supp_moonshine02', 'mp006_a2supp_moonshine02_plug' }, interior = 77569,
        entrance = vec4(-1085.606, 714.211, 104.319, 295.552), exit = vec4(-1089.031, 707.869, 84.230, 24.023),
        sets = { 'mp006_mshine_shelfwall1', 'mp006_mshine_shelfwall2', 'mp006_mshine_still_hatch', 'mp006_mshine_location5', 'mp006_mshine_hidden_door_open' },
    },
    newaustin = {
        label = 'New Austin', imaps = { 'mp006_a4supp_moonshine03', 'mp006_a4supp_moonshine03_plug' }, interior = 78337,
        entrance = vec4(-2769.631, -3048.780, 11.384, 247.618), exit = vec4(-2776.510, -3050.269, -8.703, 334.542),
        sets = { 'mp006_mshine_shelfwall1', 'mp006_mshine_shelfwall2', 'mp006_mshine_still_hatch', 'mp006_mshine_dressing_3', 'mp006_mshine_location4', 'mp006_mshine_hidden_door_open' },
    },
    heartlands = {
        label = 'Heartlands', imaps = { 'mp006_a1supp_moonshine04', 'mp006_a1supp_moonshine04_plug' }, interior = 78593,
        entrance = vec4(1627.604, 822.843, 145.027, 161.019), exit = vec4(1625.663, 829.746, 124.938, 249.668),
        sets = { 'mp006_mshine_shelfwall1', 'mp006_mshine_shelfwall2', 'mp006_mshine_still_hatch', 'mp006_mshine_hidden_door_open' },
    },
    talltrees = {
        label = 'Tall Trees', imaps = { 'mp006_a4supp_moonshine05', 'mp006_a4supp_moonshine05_plug' }, interior = 77825,
        entrance = vec4(-1861.602, -1722.024, 109.345, 338.300), exit = vec4(-1860.694, -1729.612, 89.252, 66.054),
        sets = { 'mp006_mshine_shelfwall1', 'mp006_mshine_shelfwall2', 'mp006_mshine_still_hatch', 'mp006_mshine_hidden_door_open' },
    },
}

-- Conjuntos que mudam com as melhorias e a decoração
Config.InteriorSets = {
    still  = { 'mp006_mshine_still_01', 'mp006_mshine_still_02', 'mp006_mshine_still_03' },   -- nível 1, 2, 3
    bar    = 'mp006_mshine_bar_benchandframe',
    band   = 'mp006_mshine_band2',
    themes = {
        { id = 'refined',   set = 'mp006_mshine_theme_refined',   label = { pt = 'Refinado', en = 'Refined' } },
        { id = 'floral',    set = 'mp006_mshine_theme_floral',    label = { pt = 'Floral', en = 'Floral' } },
        { id = 'hunter',    set = 'mp006_mshine_theme_hunter',    label = { pt = 'Caçador', en = 'Hunter' } },
        { id = 'goth',      set = 'mp006_mshine_theme_goth',      label = { pt = 'Gótico', en = 'Gothic' } },
        { id = 'christmas', set = 'mp006_mshine_theme_christmas', label = { pt = 'Natalino', en = 'Christmas' } },
    },
    ThemePrice = 250,
}

-- ----------------------------------------------------------------------------
-- Itens (registrados sozinhos se não existirem). image = rsg-inventory/html/images
-- ----------------------------------------------------------------------------
Config.Items = {
    -- insumos do mosto
    { name = 'gms_milho',        label = { pt = 'Milho Seco', en = 'Dried Corn' },             image = 'consumable_corn.png',          weight = 100 },
    { name = 'gms_acucar',       label = { pt = 'Açúcar Mascavo', en = 'Brown Sugar' },        image = 'consumable_sugarcube.png',     weight = 100 },
    { name = 'gms_levedura',     label = { pt = 'Levedura', en = 'Yeast' },                    image = 'generic_bundle_crafting_moonshine.png', weight = 50 },
    { name = 'gms_mosto',        label = { pt = 'Mosto Fermentado', en = 'Fermented Mash' },   image = 'weapon_moonshinejug.png',      weight = 800 },
    { name = 'gms_garrafa',      label = { pt = 'Garrafa Vazia', en = 'Empty Bottle' },        image = 'generic_bottle.png',           weight = 150 },
    -- sabores que não vêm do Naturalista
    { name = 'gms_pessego',      label = { pt = 'Pêssego em Lata', en = 'Canned Peaches' },    image = 'consumable_peaches_can.png',   weight = 300 },
    { name = 'gms_abacaxi',      label = { pt = 'Abacaxi em Lata', en = 'Canned Pineapple' },  image = 'consumable_pineapples_can.png', weight = 300 },
    { name = 'gms_maca',         label = { pt = 'Maçã', en = 'Apple' },                        image = 'consumable_apple.png',         weight = 100 },
    { name = 'gms_canela',       label = { pt = 'Canela em Pau', en = 'Cinnamon Stick' },      image = 'gms_canela.png', weight = 30 },
    -- livro de receitas (usar abre o livro)
    { name = 'gms_livro',        label = { pt = 'Livro do Destilador', en = "Distiller's Book" }, image = 'document_moonshine_recipes.png', weight = 200, useable = true, unique = true },
}
Config.WaterItem = 'water'   -- item de água do RSG usado no mosto ('' = não precisa)

-- ----------------------------------------------------------------------------
-- Mosto (barril de fermentação). Minigame de mexer: acertar o ritmo rende mosto extra.
-- ----------------------------------------------------------------------------
Config.Mash = {
    Ingredients = { { 'gms_milho', 4 }, { 'gms_acucar', 2 }, { 'gms_levedura', 1 }, { 'water', 1 } },
    Yield       = 1,              -- mosto por preparo
    PerfectBonus = 1,             -- +1 mosto com nota ≥ 0.85
    Seconds     = 14,             -- duração do minigame
}

-- ----------------------------------------------------------------------------
-- Alambique (lote). Nível do alambique = melhoria comprada.
--   Minutes = tempo real do lote · Yield = garrafas · Quality = Comum / Forte / Potente
--   Bottles: cada garrafa produzida precisa de uma Garrafa Vazia (tira no início)
-- ----------------------------------------------------------------------------
Config.Still = {
    MashPerBatch = 1,
    NeedBottles  = true,
    Minutes      = { 24, 20, 16 },
    Yield        = { 10, 12, 15 },
    QualityLabel = { { pt = 'Comum', en = 'Standard' }, { pt = 'Forte', en = 'Strong' }, { pt = 'Potente', en = 'Potent' } },
    QualityValue = { 1.0, 1.3, 1.6 },
    FireSeconds  = 16,            -- minigame do fogo ao acender
    FireBonus    = { 0.55, 0.75, 0.9 },   -- nota mínima para +1, +2, +3 garrafas
    MasterLevel  = 15,            -- Mestre Destilador: lotes 20% mais rápidos a partir deste nível
}

-- ----------------------------------------------------------------------------
-- Receitas (sabores). level = nível de destilador para liberar
--   ingredients = além do mosto · value = multiplicador do preço da garrafa
--   item: gms_shine_<id>_<qualidade 1-3> (criado sozinho)
-- ----------------------------------------------------------------------------
Config.Recipes = {
    { id = 'puro',      level = 1,  value = 1.00, color = '#d9d2b8', label = { pt = 'Moonshine Puro', en = 'Plain Moonshine' }, ingredients = {} },
    { id = 'amora',     level = 2,  value = 1.25, color = '#5b2a4a', label = { pt = 'Amora-preta', en = 'Blackberry' },        ingredients = { { 'nat_blackberry', 4 } } },
    { id = 'framboesa', level = 3,  value = 1.25, color = '#b8324a', label = { pt = 'Framboesa', en = 'Raspberry' },           ingredients = { { 'nat_red_raspberry', 4 } } },
    { id = 'maca',      level = 4,  value = 1.30, color = '#c9a03e', label = { pt = 'Maçã com Canela', en = 'Apple Cinnamon' }, ingredients = { { 'gms_maca', 3 }, { 'gms_canela', 1 } } },
    { id = 'riacho',    level = 5,  value = 1.40, color = '#7a3e6e', label = { pt = 'Riacho Selvagem', en = 'Wild Creek' },    ingredients = { { 'nat_creek_plum', 3 }, { 'nat_wintergreen', 2 } } },
    { id = 'menta',     level = 6,  value = 1.35, color = '#4f9c72', label = { pt = 'Hortelã-selvagem', en = 'Wild Mint' },    ingredients = { { 'nat_wild_mint', 4 }, { 'gms_acucar', 1 } } },
    { id = 'pessego',   level = 8,  value = 1.45, color = '#e09a5a', label = { pt = 'Pêssego', en = 'Peach' },                 ingredients = { { 'gms_pessego', 2 } } },
    { id = 'torta',     level = 10, value = 1.60, color = '#8c3d52', label = { pt = 'Torta de Frutas Silvestres', en = 'Berry Cobbler' }, ingredients = { { 'nat_blackberry', 2 }, { 'nat_red_raspberry', 2 }, { 'nat_huckleberry', 2 }, { 'gms_acucar', 1 } } },
    { id = 'ilha',      level = 12, value = 1.70, color = '#d8b44a', label = { pt = 'Ilha Temperada', en = 'Spiced Island' },  ingredients = { { 'gms_abacaxi', 2 }, { 'gms_canela', 1 } } },
    { id = 'ginseng',   level = 15, value = 1.90, color = '#c98a3a', label = { pt = 'Ginseng Dourado', en = 'Golden Ginseng' }, ingredients = { { 'nat_american_ginseng', 2 }, { 'nat_golden_currant', 2 }, { 'gms_acucar', 1 } } },
}

-- ----------------------------------------------------------------------------
-- Estoque e venda
-- ----------------------------------------------------------------------------
Config.BottleValue = 4.0          -- valor base de uma garrafa (× receita × qualidade)
Config.StockMax    = { 30, 50, 80 }   -- capacidade do estoque por nível de prateleira (melhoria)
Config.BottleImage = 'consumable_moonshine.png'

-- ----------------------------------------------------------------------------
-- Melhorias (compradas no Livro do Destilador)
-- ----------------------------------------------------------------------------
Config.Upgrades = {
    { id = 'still2',   kind = 'still',   value = 2, price = 825, level = 5,  label = { pt = 'Condensador', en = 'Condenser' },         desc = { pt = 'Moonshine Forte, lotes de 20 min e 12 garrafas.', en = 'Strong moonshine, 20 min batches and 12 bottles.' } },
    { id = 'still3',   kind = 'still',   value = 3, price = 875, level = 10, label = { pt = 'Cobre Polido', en = 'Polished Copper' },  desc = { pt = 'Moonshine Potente, lotes de 16 min e 15 garrafas.', en = 'Potent moonshine, 16 min batches and 15 bottles.' }, needs = 'still2' },
    { id = 'storage2', kind = 'storage', value = 2, price = 400, level = 3,  label = { pt = 'Prateleiras', en = 'Shelving' },          desc = { pt = 'Estoque para 50 garrafas.', en = 'Stock for 50 bottles.' } },
    { id = 'storage3', kind = 'storage', value = 3, price = 700, level = 8,  label = { pt = 'Porão Ampliado', en = 'Bigger Cellar' },  desc = { pt = 'Estoque para 80 garrafas.', en = 'Stock for 80 bottles.' }, needs = 'storage2' },
    { id = 'bar',      kind = 'bar',     value = 1, price = 950, level = 4,  label = { pt = 'Bar Clandestino', en = 'Speakeasy Bar' },  desc = { pt = 'Abre o bar do porão: venda doses e garrafas para quem visita.', en = 'Opens the cellar bar: sell shots and bottles to visitors.' } },
    { id = 'band',     kind = 'band',    value = 1, price = 850, level = 7,  label = { pt = 'Banda', en = 'Band' },                    desc = { pt = 'Banda no palco: o bar vende sozinho para os fregueses.', en = 'Band on stage: the bar sells to patrons on its own.' }, needs = 'bar' },
}

-- ----------------------------------------------------------------------------
-- Bar clandestino
-- ----------------------------------------------------------------------------
Config.Bar = {
    DefaultShot   = 1.50,         -- preço padrão da dose
    DefaultBottle = 6.00,         -- preço padrão da garrafa
    ShotsPerBottle = 5,           -- doses que saem de uma garrafa
    PassiveEvery  = 10,           -- minutos: com a banda, fregueses compram 1 garrafa (em doses) do estoque do bar
    PassiveCut    = 0.8,          -- os fregueses pagam 80% do preço das doses
    Music         = '',           -- link de música (xsound) tocando no bar quando a banda está ligada. '' desliga
    MusicVolume   = 0.25,
}

-- ----------------------------------------------------------------------------
-- Entregas de carroça (vender o estoque)
--   min = garrafas necessárias · dist = distância máxima do comprador
--   bonus = multiplicador · minutes = tempo limite
-- ----------------------------------------------------------------------------
Config.Delivery = {
    Sizes = {
        { id = 'small',  bottles = 10, dist = 1800.0,  bonus = 1.00, minutes = 10, label = { pt = 'Pequena', en = 'Small' } },
        { id = 'medium', bottles = 25, dist = 3500.0,  bonus = 1.12, minutes = 15, label = { pt = 'Média', en = 'Medium' } },
        { id = 'large',  bottles = 50, dist = 99999.0, bonus = 1.25, minutes = 22, label = { pt = 'Grande', en = 'Large' } },
    },
    WagonModels = { 'wagon04x', 'wagon02x', 'cart06' },   -- usa o primeiro que existir
    Spill       = { Speed = 6.0, Cooldown = 1500, Min = 1, Max = 3 },   -- batida acima da velocidade derruba garrafas
    Ambush      = { Chance = 0.25, Peds = { 2, 4 }, Model = 's_m_m_valdeputy_01', Weapon = 'WEAPON_REPEATER_CARBINE' },
    CooldownMin = 5,             -- minutos entre entregas da mesma cabana
}

-- ----------------------------------------------------------------------------
-- Loja de insumos (caixa de suprimentos no porão)
-- ----------------------------------------------------------------------------
Config.Supply = {
    { item = 'gms_milho',    price = 0.40 },
    { item = 'gms_acucar',   price = 0.50 },
    { item = 'gms_levedura', price = 0.80 },
    { item = 'water',        price = 0.30 },
    { item = 'gms_garrafa',  price = 0.25 },
    { item = 'gms_mosto',    price = 6.00 },   -- mosto pronto (sai mais caro que fazer)
    { item = 'gms_maca',     price = 0.50 },
    { item = 'gms_canela',   price = 1.20 },
    { item = 'gms_pessego',  price = 1.80 },
    { item = 'gms_abacaxi',  price = 2.00 },
    { item = 'gms_livro',    price = 5.00 },
}

-- ----------------------------------------------------------------------------
-- Beber moonshine (usar o item)
-- ----------------------------------------------------------------------------
Config.Drink = {
    Anim       = { scenario = 'WORLD_HUMAN_DRINKING', ms = 4500 },
    Health     = { 10, 15, 20 },      -- núcleo de vida por qualidade
    Stamina    = { 15, 20, 25 },      -- núcleo de estamina
    DrunkEach  = 0.22,                -- embriaguez por dose (0-1)
    DrunkDecay = 0.02,                -- quanto passa por 10 segundos
    PassOut    = 1.0,                 -- embriaguez que derruba
    ScreenFx   = 'PlayerDrunk01',
    BottleShots = 3,                  -- doses de uma garrafa do inventário
}

-- ----------------------------------------------------------------------------
-- Níveis de destilador (XP)
-- ----------------------------------------------------------------------------
Config.Levels = { Max = 20, Base = 100, Growth = 1.2 }
Config.XP = { mash = 3, batch = 8, collect = 12, deliveryBottle = 2, barBottle = 1 }

-- ----------------------------------------------------------------------------
-- Animações (troque à vontade) · { dict, clip, flag } ou { scenario = 'NOME' }
-- ----------------------------------------------------------------------------
Config.Anims = {
    mash    = { dict = 'amb_work@world_human_crouch_inspect@male_c@idle_a', clip = 'idle_a', flag = 1 },
    still   = { scenario = 'WORLD_HUMAN_CROUCH_INSPECT' },
    collect = { dict = 'amb_work@world_human_crouch_inspect@male_c@idle_a', clip = 'idle_a', flag = 1, ms = 1800 },
    ledger  = { scenario = 'WORLD_HUMAN_WRITE_NOTEBOOK' },
    bar     = { scenario = 'WORLD_HUMAN_DRINKING' },
}

-- Partículas do alambique trabalhando (só aparecem enquanto há lote rodando)
Config.Fx = {
    still = {
        { dict = 'core', name = 'ent_amb_fire_moon_still',  scale = 0.6, off = { 0.0, 0.0, 0.25 } },
        { dict = 'core', name = 'ent_amb_smoke_moon_still', scale = 0.6, off = { 0.0, 0.0, 1.6 } },
        { dict = 'core', name = 'ent_amb_steam_pot',        scale = 0.5, off = { 0.3, 0.0, 1.0 } },
    },
    mash = { dict = 'core', name = 'ent_amb_steam_pot', scale = 0.4, off = { 0.0, 0.0, 0.8 } },
}

-- Props de cada tipo de ponto (o admin pode trocar ao cadastrar). '' = só o ponto, sem objeto
--   Dentro dos porões nativos o alambique já existe, então o padrão é sem prop.
Config.PointProps = {
    still  = '',
    mash   = 'p_barrel04b',
    ledger = '',
    supply = 'p_crate03x',
    bar    = '',
    wagon  = '',
    buyer  = '',
    entrance = '',
    exit   = '',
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
