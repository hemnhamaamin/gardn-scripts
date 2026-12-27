-- ============================================================================
--  Garden Curral · configuração / config
--  Os animais ficam FIXOS nos currais (onde você quiser). Os pontos (animais,
--  bebedouros, limpeza, esterco, água e armazém) são marcados NO JOGO com
--  /curral_add e ficam salvos no servidor. Não precisa mexer em coordenadas aqui.
-- ============================================================================
Config = {}

Config.Language = 'pt'                       -- 'pt' | 'en'  (cada jogador troca com /curral_idioma)
Config.Debug = false

-- Quem cuida dos animais / who tends the animals
Config.Jobs        = { 'curral' }            -- emprego Cuidador do Curral
Config.AdminJobs   = { 'tester' }            -- tester sempre entra
Config.AdminGroups = { 'admin', 'god', 'superadmin', 'mod' }

Config.Interact   = { Key = 0x8AAA0AD4, Label = 'ALT', Range = 2.2 }   -- nunca E
Config.SpawnRange = 90.0                     -- animais e objetos aparecem até esta distância
Config.CleanBlip  = 'blip_ambient_chore'      -- ícone dos pontos de varrer no mapa

-- ---------------------------------------------------------------------------
-- Itens / items  (criados sozinhos no rsg-core se não existirem)
-- ---------------------------------------------------------------------------
Config.Items = {
    cur_racao      = { label = { pt = 'Saco de ração', en = 'Feed sack' },        weight = 300, price = 1,  use = true,  lore = { pt = 'Use perto de uma galinha ou de um porco do curral.', en = 'Use near a pen chicken or pig.' } },
    cur_feno       = { label = { pt = 'Fardo de feno', en = 'Hay bale' },         weight = 500, price = 1,  use = true,  lore = { pt = 'Use perto de uma vaca do curral.', en = 'Use near a pen cow.' } },
    cur_balde      = { label = { pt = 'Balde', en = 'Bucket' },                   weight = 400, price = 4, use = true,  lore = { pt = 'Encha na água para o bebedouro. Vazio, serve para ordenhar.', en = 'Fill it with water for the trough. Empty, it is for milking.' } },
    cur_balde_agua = { label = { pt = 'Balde com água', en = 'Bucket of water' },  weight = 1200, price = 0, use = true, lore = { pt = 'Despeje no bebedouro do curral.', en = 'Pour it into a pen trough.' } },
    cur_escova     = { label = { pt = 'Escova de animais', en = 'Animal brush' },  weight = 200, price = 3, use = true,  lore = { pt = 'Para escovar vacas e porcos.', en = 'For brushing cows and pigs.' } },
    cur_vassoura   = { label = { pt = 'Vassoura', en = 'Broom' },                 weight = 600, price = 3, use = true,  lore = { pt = 'Para varrer o curral.', en = 'For sweeping the pen.' } },
    cur_pa         = { label = { pt = 'Pá', en = 'Shovel' },                       weight = 900, price = 5, use = true,  lore = { pt = 'Recolhe o esterco do chão.', en = 'Picks manure up from the ground.' } },
    cur_cesto      = { label = { pt = 'Cesto de ovos', en = 'Egg basket' },        weight = 250, price = 2, use = true,  lore = { pt = 'Para recolher os ovos das galinhas.', en = 'For collecting the hens\' eggs.' } },
    cur_fumigador  = { label = { pt = 'Fumigador', en = 'Smoker' },                weight = 500, price = 6, use = true,  lore = { pt = 'Acalma as abelhas antes de tirar o mel.', en = 'Calms the bees before taking the honey.' } },
    cur_colmeia    = { label = { pt = 'Colmeia', en = 'Beehive' },                 weight = 3000, price = 25, use = true, lore = { pt = 'Coloque perto de flores. As abelhas fazem o mel sozinhas.', en = 'Place it near flowers. The bees make honey on their own.' } },
    cur_esterco    = { label = { pt = 'Esterco', en = 'Manure' },                  weight = 500, price = 0,  lore = { pt = 'A Floricultura usa para fazer adubo.', en = 'The Florist uses it to make fertilizer.' } },
    cur_pena       = { label = { pt = 'Pena de galinha', en = 'Chicken feather' }, weight = 10,  price = 0 },
    -- produtos que já existem na cidade (Cozinha/Perfumaria) não são recriados
    gcz_ovo        = { label = { pt = 'Ovo', en = 'Egg' },                         weight = 60,  price = 0, external = false },
    gcz_leite      = { label = { pt = 'Leite', en = 'Milk' },                      weight = 500, price = 0, external = false },
    gcz_mel        = { label = { pt = 'Mel', en = 'Honey' },                       weight = 300, price = 0, external = false },
    gperf_raw_cera = { label = { pt = 'Favo de cera', en = 'Wax comb' },           weight = 150, price = 0, external = false },
}
-- o que o armazém do curral vende (ordem) / pen store stock
Config.Shop = { 'cur_racao', 'cur_feno', 'cur_balde', 'cur_escova', 'cur_vassoura', 'cur_pa', 'cur_cesto', 'cur_fumigador', 'cur_colmeia' }
Config.ShopNeedsJob = true                   -- só quem tem o emprego compra (a colmeia sempre pode)

-- ---------------------------------------------------------------------------
-- Animais / animals
-- ---------------------------------------------------------------------------
Config.Species = {
    galinha = { label = { pt = 'Galinha', en = 'Hen' }, models = { 'a_c_chicken_01' }, food = 'cur_racao',
        feedScenario = 'WORLD_HUMAN_FEED_CHICKEN', brush = false,
        product = { task = 'eggs', tool = 'cur_cesto', item = 'gcz_ovo', n = { 1, 3 }, extra = { item = 'cur_pena', chance = 35 } } },
    vaca = { label = { pt = 'Vaca', en = 'Cow' }, models = { 'a_c_cow' }, food = 'cur_feno',
        feedScenario = 'WORLD_HUMAN_FEED_PIGS', brush = true,
        product = { task = 'milk', tool = 'cur_balde', item = 'gcz_leite', n = { 1, 2 } } },
    porco = { label = { pt = 'Porco', en = 'Pig' }, models = { 'a_c_pig_01' }, food = 'cur_racao',
        feedScenario = 'WORLD_HUMAN_FEED_PIGS', brush = true },
}
Config.Wander = 6.0                          -- quanto o animal anda em volta do PRÓPRIO ponto (m); passou disso + Leash, ele volta
Config.Leash  = 3.0                          -- folga antes de puxar de volta (m)
-- Os animais existem só enquanto tem alguém na região do curral. Ninguém lá: somem; alguém entra: voltam.
Config.Zone = {
    Margin = 200.0,        -- metros além do ponto mais longe: a região é grande para ninguém ver aparecer/sumir
    EmptySeconds = 60,     -- quanto tempo sem ninguém na região até sumirem
    Respawn = 30,          -- minutos para um animal morto voltar (evita farmar carne)
    Batch = 6,             -- no máximo X animais criados por vez (a cada 3 s), para não travar a rede
    RetrySeconds = 60,     -- se não conseguiu criar um animal, espera isso antes de tentar de novo
    SpawnDist = 140.0,     -- 27/11: só cria o bicho quando quem vai criar está até essa distância dele (longe o jogo não cria)
}

-- O animal só produz com tudo em dia / an animal only produces when everything is up to date
Config.Needs = {
    FedHours   = 4,        -- comeu nas últimas X horas
    CleanHours = 6,        -- curral varrido nas últimas X horas
    NeedWater  = true,     -- algum bebedouro do cercado com água
    BrushBonusHours = 3,   -- escovado nas últimas X horas: +1 no que rende
    Cooldown   = 3,        -- minutos: cada pessoa coleta de cada animal a cada X min
}

-- Bebedouros / troughs
Config.Trough = { Reach = 35.0, PerBucket = 50, DecayPerHour = 8, Model = 'p_watertrough01x',   -- Model = cocho que o script põe no bebedouro quando o mapa não tem um ali ('' = não põe)
    SnapModels = { 'p_watertrough01x', 'p_watertrough02x', 'p_watertrough03x', 'p_feedtrough01x' } }
Config.Water  = { AnyWater = true }          -- true: também enche o balde em pé dentro de rio/lago
-- Props que a staff pode escolher ao marcar um BEBEDOURO ou um ponto de ÁGUA (o prop aparece para todo mundo).
-- Sem prop escolhido: bebedouro usa o cocho do mapa (ou o Trough.Model) e a água fica só o ponto.
-- 24/11: todo tipo de ponto pode ter um prop (varrer, esterco, armazém e kit também)
-- 26/11: props FIXOS por tipo de ponto (lista da staff). Todo ponto desse tipo usa este prop,
-- mesmo os que já estavam cadastrados. '' = sem prop fixo (volta a valer o que a staff escolheu no painel).
Config.FixedProps = {
    clean  = 'p_gndblnd_hay03x',        -- VARRER
    dung   = 's_horsepoop01x',          -- ESTERCO
    shop   = 'mp001_p_cratetwin01x',    -- ARMAZÉM
    trough = 'p_watertrough01x_new',    -- BEBEDOURO (se o mapa já tem um cocho ali, usa o do mapa)
    water  = 'p_waterpump01x',          -- ÁGUA
    kit    = 'p_group_barrelcor01',     -- KIT
}
Config.Props = {
    trough = { 'p_watertrough01x_new' },
    water  = { 'p_waterpump01x' },
    clean  = { 'p_gndblnd_hay03x' },
    dung   = { 's_horsepoop01x' },
    shop   = { 'mp001_p_cratetwin01x' },
    kit    = { 'p_group_barrelcor01' },
}

-- ---------------------------------------------------------------------------
-- Kit grátis do cuidador (24/11) / free keeper kit
--   Pega no ponto "Kit grátis" (ou no armazém) 1 vez a cada Every minutos.
--   Ferramentas só vêm se a pessoa não tiver; ração e feno vêm sempre.
--   Outro script (ex.: Garden-Market) pode dar o kit: exports['Garden-Curral']:GiveKit(src)
-- ---------------------------------------------------------------------------
Config.Kit = {
    Enabled  = true,
    Every    = 60,          -- minutos entre um kit e outro (por personagem)
    NeedsJob = true,        -- só quem tem o emprego (tester/admin sempre)
    AtShop   = true,        -- o armazém também entrega o kit
    Tools    = { 'cur_balde', 'cur_escova', 'cur_vassoura', 'cur_pa', 'cur_cesto' },
    Give     = { { 'cur_racao', 6 }, { 'cur_feno', 4 } },
}

-- Cadastro em massa / bulk placing (painel): vários animais ou pontos de uma vez em volta do ponto marcado
Config.Bulk = { Max = 12, Spread = 2.2 }

-- Cocho: dar ração/feno no cocho alimenta todos os animais com fome do cercado (1 item por animal)
Config.FeedPen = true

-- Esterco / manure
Config.Dung = {
    Models  = { 'p_horsepoop02x', 'p_horsepoop03x', 'new_p_horsepoop02x_static', 'mp007_p_mp_horsepoop03x', 's_horsepoop01x', 's_horsepoop02x', 's_horsepoop03x',
                'p_poop01x', 'p_poop02x', 'p_poopile01x', 'p_sheeppoop01x', 'p_sheeppoop02x', 'p_sheeppoop03x' },
    SpawnModels = { 'p_horsepoop02x', 'p_horsepoop03x', 'p_poop01x', 'p_poopile01x' },   -- os que o curral faz aparecer
    Every   = 10,          -- minutos: aparece esterco novo nos pontos de esterco
    MaxPerPen = 6,
    Native  = true,        -- também recolhe esterco nativo do mapa (mesmo modelo da lista)
    NativeCooldown = 45,   -- minutos até o mesmo esterco nativo render de novo
    Give    = { 'cur_esterco', 1 },
}

-- Colmeias / beehives
Config.Hive = {
    Model = 'ath_colmeia', -- casinha das abelhas com canteiros (recurso [props]/Ath-colmeia)
    Bees = 'ded_abelhas',  -- 29/11: colmeia nova chega VAZIA: só produz depois de depositar Abelhas Engarrafadas
                           --   (o Dedetizador engarrafa os enxames que espanta) · nil = colmeia já vem com abelhas
    MaxPerPlayer = 3,
    FlowerRadius = 12.0,   -- flores plantadas (Floricultura) até esta distância contam
    MaxFlowers = 8,        -- acima disso não acelera mais
    HoneyPerFlowerHour = 0.25, -- mel por flor por hora
    MaxHoney = 10,
    WaxEvery = 3,          -- 1 favo de cera a cada X mel colhido
    OwnerOnly = true,      -- só o dono colhe
    OwnFlowers = 2,        -- os canteiros da própria colmeia já contam como flores
    ScanRadius = 15.0,     -- o jogo procura flores do mapa (modelos abaixo) até esta distância
    ScanEvery = 300,       -- s entre buscas automáticas enquanto alguém está perto
    -- modelos de flores do mapa e de decoração que contam (acrescente os que achar no CodeX)
    FlowerModels = {
        'p_pot_flowerarng01x', 'p_pot_flowerarng02x', 'p_pot_flowerarng03x', 'p_pot_flowerarng05x', 'p_pot_flowerarng06x',
        'p_pot_flowerarng07x', 'p_pot_flowerarng08x', 'p_pot_flowerarng09x', 'p_pot_flowerarng09bx', 'p_pot_flowerarng10x',
        'p_pot_flowerarng11x', 'p_pot_flowerarng16x', 'p_pot_flowerarng17x', 'p_pot_flowerarng18x', 'p_pot_flowerarng19x',
        'p_pot_flowerarng20x', 'p_pot_flowerarng23x', 'mp006_p_mp_potflowerarng01x', 'mp007_p_nat_flwr_petunia01x',
        'mp008_p_mp_flw_petunia01x', 'nbx_flowerarng1x', 'p_lily_lucife01x', 'p_group_flowertable01', 'p_crossflower02x',
        'p_gen_healingbush01x', 'p_gen_healingbush02x', 'p_gen_healingbush03x', 'p_gen_healingbush04x',
    },
    FlowerZones = {        -- lugares com flores nativas (contam como flores)
        -- { x = 0.0, y = 0.0, z = 0.0, r = 15.0, flowers = 6 },
    },
    -- abelhas em volta da casinha: tenta em ordem até um efeito existir (teste com /colmeia_fx)
    Fx = {
        { 'core', 'ent_amb_insect_bee_swarm', 1.0 },
        { 'core', 'ent_amb_insect_bees', 1.0 },
        { 'core', 'ent_amb_insect_fly_swarm', 1.0 },
        { 'core', 'ent_amb_insect_flies', 1.0 },
        { 'core', 'ent_amb_insect_butterflys_swarm', 0.6 },
    },
    FxHeight = 0.6,        -- altura das abelhas a partir da base do prop (centro da casinha)
}

-- Animações (nunca E) / animations
Config.Anims = {
    feed   = { ms = 6000 },                                                     -- usa o feedScenario da espécie
    brush  = { dict = 'amb_work@world_human_horse_tend_brush_link@paired@male_a@idle_a', name = 'idle_a', ms = 7000, loop = true, prop = 'p_brushhorse02x', bone = 'SKEL_R_Hand', pos = { 0.08, 0.02, -0.02 }, rot = { 0.0, 90.0, 0.0 } },
    -- feita no AnimLab (Mabel Murdock): ordenha sentada no banquinho
    milk   = { dict = 'mech_milking', name = 'milking_loop_player', loop = true, flag = 1, rate = 0.5, blendIn = 8.0, blendOut = -8.0,
               prop = 'p_stool07x', bone = 'SKEL_Spine0', pos = { -0.54, 0.32, 0.02 }, rot = { 25.0, 90.0, 5.0 } },
    eggs   = { scenario = 'WORLD_HUMAN_CROUCH_INSPECT' },
    sweep  = { scenario = 'WORLD_HUMAN_BROOM_WORKING', ms = 7000 },
    -- 27/11: a cena de história (mar5 ig3) saía desalinhada fora da cutscene. O cenário nativo de cavar traz a pá
    -- certa (p_shovel) já encaixada na mão pelo próprio jogo. Antigo em _PARA_APAGAR\Garden-Curral_2711.
    shovel = { scenario = 'WORLD_HUMAN_GRAVEDIG', ms = 6000 },
    fill   = { scenario = 'WORLD_HUMAN_BUCKET_FILL', ms = 6000 },
    pour   = { scenario = 'WORLD_HUMAN_BUCKET_POUR_LOW', ms = 6000 },
    feedpen = { scenario = 'WORLD_HUMAN_FEED_PIGS', ms = 6000 },   -- encher o cocho com ração/feno
    smoke  = { scenario = 'WORLD_HUMAN_CROUCH_INSPECT', ms = 7000 },
    place  = { scenario = 'WORLD_HUMAN_CROUCH_INSPECT', ms = 2500 },
}

-- Minigame só na ordenha (tirar leite da vaca) / only milking has a minigame
Config.Minigames = {
    milk = { pulls = 10, window = 0.9 },     -- ← → no ritmo
}
-- Dar comida e pegar ovos: barra de progresso seguindo o animal. Perto dele a barra enche;
-- longe, ela volta. Tem que acompanhar o bicho até completar.
-- 28/11: cuidar com minijogo (comida = A/D, ovos = letras, colmeia = ESPAÇO na hora certa). O animal fica parado.
--   Seconds = tempo mínimo de cada cuidado. Enabled = false volta ao jeito de seguir o animal com a barra.
Config.CareMinigame = { Enabled = true, Seconds = 8 }
Config.Follow = { Seconds = 25, Dist = 3.0 }   -- 24/11: 60 → 25 s (cuidar de vários bichos era cansativo)

Config.Commands = { lang = 'curral_idioma', add = 'curral_add', del = 'curral_del', show = 'curral_pontos' }
