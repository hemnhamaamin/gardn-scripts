-- ============================================================================
--  Garden-Coleta · configuração
--  • Caça: o jogador esfola o bicho do jeito normal do jogo (segura o botão do
--    jogo em cima do animal com a faca). No fim, em vez da pele, ganha os INSUMOS
--    que a cidade já usa (carnes e banha da Cozinha, couro do Camarim, penas).
--    A pele/carcaça que o jogo põe na mão é apagada: aqui não se vende carcaça.
--  • Lenhador: a staff marca as árvores no painel; perto, segurando ALT, "Cortar
--    madeira" com machadinha/facão dá lascas, resina, musgo e casca (Perfumaria).
--  Central da staff: /coleta (admin + tester). Tudo editável no painel.
-- ============================================================================
Config = {}

Config.Language     = 'pt'
Config.AdminCommand = 'coleta'
Config.AdminAce     = 'gardencoleta.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

-- ---------------------------------------------------------------------------
-- CAÇA
-- drops: { item, min, max, chance% }  · só dá itens que existem no servidor
-- ---------------------------------------------------------------------------
Config.Hunt = {
    Enabled    = true,
    DeletePelt = true,          -- apaga a pele que o jogo coloca na mão / no ombro depois de esfolar
    MaxPerHour = 60,            -- trava contra abuso (esfolas por hora por jogador)
    -- qualidade do bicho no jogo (estrelas): multiplica a quantidade
    Quality    = { [-1] = 1.0, [0] = 0.6, [1] = 1.0, [2] = 1.5 },
    Groups = {
        cervo = { label = { pt = 'Cervos e alces', en = 'Deer and elk' },
            models = { 'a_c_deer_01', 'a_c_buck_01', 'a_c_elk_01', 'a_c_moose_01', 'a_c_pronghorn_01', 'a_c_bighornram_01', 'a_c_buck_legendary_01' },
            drops = { { 'gcz_carne_veado', 2, 3, 100 }, { 'cam_couro', 1, 1, 60 }, { 'gcz_banha', 1, 1, 25 } } },
        porco = { label = { pt = 'Javalis e porcos', en = 'Boars and pigs' },
            models = { 'a_c_boar_01', 'a_c_javelina_01', 'a_c_pig_01', 'a_c_boarlegendary_01' },
            drops = { { 'gcz_carne_porco', 2, 3, 100 }, { 'gcz_banha', 1, 2, 80 }, { 'gcz_bacon', 1, 1, 35 }, { 'cam_couro', 1, 1, 30 } } },
        bovino = { label = { pt = 'Bisões e bois', en = 'Bison and cattle' },
            models = { 'a_c_buffalo_01', 'a_c_buffalo_tatanka_01', 'a_c_cow', 'a_c_bull_01', 'a_c_ox_01' },
            drops = { { 'gcz_carne_boi', 3, 5, 100 }, { 'cam_couro', 1, 2, 80 }, { 'gcz_banha', 1, 2, 50 } } },
        urso = { label = { pt = 'Ursos', en = 'Bears' },
            models = { 'a_c_bear_01', 'a_c_bearblack_01' },
            drops = { { 'gcz_banha', 2, 3, 100 }, { 'cam_couro', 2, 2, 90 }, { 'gcz_carne_boi', 1, 2, 40 } } },
        jacare = { label = { pt = 'Jacarés', en = 'Alligators' },
            models = { 'a_c_alligator_01', 'a_c_alligator_02', 'a_c_alligator_03' },
            drops = { { 'cam_couro', 1, 2, 100 }, { 'gcz_banha', 1, 1, 40 } } },
        gordurosos = { label = { pt = 'Guaxinins, gambás e castores', en = 'Raccoons, possums and beavers' },
            models = { 'a_c_raccoon_01', 'a_c_possum_01', 'a_c_beaver_01', 'a_c_muskrat_01', 'a_c_badger_01', 'a_c_skunk_01', 'a_c_armadillo_01' },
            drops = { { 'gcz_banha', 1, 1, 70 }, { 'cam_couro', 1, 1, 45 } } },
        pelagem = { label = { pt = 'Raposas, lobos e felinos', en = 'Foxes, wolves and big cats' },
            models = { 'a_c_fox_01', 'a_c_coyote_01', 'a_c_wolf', 'a_c_wolf_medium', 'a_c_wolf_small', 'a_c_cougar_01', 'a_c_panther_01', 'a_c_lionmangy_01' },
            drops = { { 'cam_couro', 1, 2, 90 } } },
        miudos = { label = { pt = 'Coelhos e esquilos', en = 'Rabbits and squirrels' },
            models = { 'a_c_rabbit_01', 'a_c_squirrel_01', 'a_c_chipmunk_01' },
            drops = { { 'cam_couro', 1, 1, 30 } } },
        aves_carne = { label = { pt = 'Aves de carne', en = 'Game birds' },
            models = { 'a_c_duck_01', 'a_c_goosecanada_01', 'a_c_turkey_01', 'a_c_turkey_02', 'a_c_turkeywild_01', 'a_c_chicken_01', 'a_c_rooster_01', 'a_c_pheasant_01', 'a_c_prairiechicken_01', 'a_c_californiacondor_01' },
            drops = { { 'gcz_frango', 1, 2, 100 }, { 'feather', 1, 3, 80 } } },
        aves = { label = { pt = 'Outras aves (penas)', en = 'Other birds (feathers)' },
            models = { 'a_c_egret_01', 'a_c_heron_01', 'a_c_roseatespoonbill_01', 'a_c_pelican_01', 'a_c_cormorant_01', 'a_c_cranewhooping_01', 'a_c_seagull_01',
                'a_c_hawk_01', 'a_c_eagle_01', 'a_c_owl_01', 'a_c_crow_01', 'a_c_raven_01', 'a_c_vulture_01', 'a_c_parrot_01', 'a_c_carolinaparakeet_01',
                'a_c_woodpecker_01', 'a_c_woodpecker_02', 'a_c_bluejay_01', 'a_c_cardinal_01', 'a_c_songbird_01', 'a_c_sparrow_01', 'a_c_robin_01', 'a_c_oriole_01', 'a_c_loon_01', 'a_c_cedarwaxwing_01', 'a_c_redfootedbooby_01' },
            drops = { { 'feather', 1, 3, 100 } } },
        agua = { label = { pt = 'Siris e lagostins', en = 'Crabs and crawfish' },
            models = { 'a_c_crab_01', 'a_c_crawfish_01' },
            drops = { { 'gcz_caranguejo', 1, 1, 100 } } },
        -- 29/11: pragas do Dedetizador (e as do mato): rato dá couro · cobra dá veneno (o ilegal compra) e às vezes couro
        ratos = { label = { pt = 'Ratos', en = 'Rats' },
            models = { 'a_c_rat_01' },
            drops = { { 'cam_couro', 1, 1, 100 } } },
        cobras = { label = { pt = 'Cobras', en = 'Snakes' },
            models = { 'a_c_snake_01', 'a_c_snakeblacktailrattle_01', 'a_c_snakeferdelance_01', 'a_c_snakeredboa_01', 'a_c_snakewater_01', 'a_c_snakeredboa10ft_01',
                'a_c_snake_pelt_01', 'a_c_snakeblacktailrattle_pelt_01', 'a_c_snakeferdelance_pelt_01', 'a_c_snakeredboa_pelt_01', 'a_c_snakewater_pelt_01' },
            drops = { { 'gil_veneno_cobra', 1, 1, 100 }, { 'cam_couro', 1, 1, 35 } } },
        tartaruga = { label = { pt = 'Tartarugas', en = 'Turtles' },
            models = { 'a_c_turtlesnapping_01', 'a_c_turtlesea_01' },
            drops = { { 'gcz_banha', 1, 1, 60 } } },
    },
}

-- ---------------------------------------------------------------------------
-- LENHADOR
-- ---------------------------------------------------------------------------
Config.Wood = {
    Enabled = true,
    Tools   = { 'weapon_melee_hatchet', 'weapon_melee_hatchet_hunter', 'weapon_melee_hatchet_hunter_rusted', 'weapon_melee_hatchet_double_bit',
                'weapon_melee_hatchet_double_bit_rusted', 'weapon_melee_hatchet_hewing', 'weapon_melee_hatchet_viking', 'weapon_melee_machete',
                'weapon_melee_machete_collector', 'weapon_melee_cleaver' },
    Seconds = 9,                                         -- tempo cortando
    -- animação de bater o machado (o machado é um prop na mão durante o corte). Troque no AnimLab se não ficar bom
    Anim    = { dict = 'amb_work@world_human_tree_chop_new@working@pre_swing@male_a@trans', name = 'pre_swing_trans_after_swing',
                prop = 'p_axe02x', bone = 'PH_R_Hand', pos = { 0.0, 0.0, 0.0 }, rot = { 0.0, 0.0, 0.0 },
                scenario = 'EA_WORLD_HUMAN_TREE_CHOP_NEW' },   -- usado só se a animação acima não carregar
    -- ÁRVORES POR MODELO: a staff cataloga os MODELOS de árvore no /coleta › Modelos (com a mira ou pelo nome).
    -- Qualquer árvore desse modelo no mapa passa a dar madeira; cada árvore tem o próprio descanso.
    ModelCooldown = 30,          -- minutos de descanso de cada árvore depois de cortada
    ModelDist     = 2.0,         -- distância para reconhecer a árvore
    MaxPerHour    = 40,          -- cortes por hora por jogador (trava contra abuso)
    Models = {},                 -- opcional: modelos já de fábrica, ex.: { p_tree_cypress_01 = 'cipreste' }
    Charges = 3,                                         -- cortes por árvore antes de esgotar
    RegenMinutes = 40,                                   -- volta 1 corte a cada X minutos
    Dist    = 2.2,
    -- tipos de árvore da região (bayou de Lemoyne) e o que dão
    Trees = {
        cipreste = { label = { pt = 'Cipreste', en = 'Cypress' }, drops = { { 'gperf_raw_cedro', 1, 3, 100 }, { 'gperf_raw_musgo', 1, 1, 35 }, { 'col_cogumelo_alto', 1, 1, 6 }, { 'col_cera_silvestre', 1, 1, 5 } } },
        carvalho = { label = { pt = 'Carvalho', en = 'Oak' },     drops = { { 'gperf_raw_musgo', 1, 2, 100 }, { 'gperf_raw_cedro', 1, 1, 25 }, { 'col_cogumelo_alto', 1, 1, 8 }, { 'col_cera_silvestre', 1, 1, 6 } } },
        pinheiro = { label = { pt = 'Pinheiro', en = 'Pine' },    drops = { { 'gperf_raw_pinho', 1, 3, 100 }, { 'col_cera_silvestre', 1, 1, 6 } } },
        betula   = { label = { pt = 'Bétula', en = 'Birch' },     drops = { { 'gperf_raw_betula', 1, 3, 100 }, { 'col_cogumelo_alto', 1, 1, 6 } } },
    },
    Blip = { sprite = 'blip_mp_collector_tree', scale = 0.15, show = false },
}
