Config = {}

-- ============================================================================
--  Garden Crops · lavouras de verdade para a cidade
--  PT: a staff cria campos (lavouras) no mapa: fileiras de plantio que podem
--      ser públicas, só de um job ou alugadas por dia. O jogador trabalha
--      fileira por fileira: lavra com a enxada, semeia, rega com o balde,
--      aduba, limpa o mato e colhe. A colheita sai com estrelas de qualidade
--      e é vendida no armazém agrícola, com preço que muda todo dia.
--  EN: staff create crop fields on the map: planting rows that can be public,
--      job-only or rented by the day. Players work row by row: hoe, sow,
--      water with the bucket, fertilize, pull weeds and harvest. The harvest
--      has quality stars and sells at the farm store, with daily prices.
-- ============================================================================

Config.Language      = 'pt'
Config.AdminCommand  = 'lavoura'
Config.LangCommand   = 'lavoura_idioma'
Config.AdminAce      = 'gardencrops.admin'
Config.AdminGroups   = { 'admin', 'god', 'superadmin' }
Config.AdminJobs     = { tester = 0 }

Config.Money         = 'cash'
Config.MoneyLabel    = '$'
Config.CreateItems   = true

-- Ritmo da lavoura / field pace
Config.TickSeconds   = 60       -- de quanto em quanto tempo as fileiras crescem / growth tick
Config.WaterDecay    = 4        -- água perdida por minuto (0-100) / water lost per minute
Config.WaterPerUse   = 60       -- quanto um balde dá / how much one bucket gives
Config.FertBoost     = 1.30     -- adubo acelera o crescimento / fertilizer speeds growth
Config.WeedChance    = 3        -- % por minuto de nascer mato numa fileira plantada / % per minute for weeds
Config.RotMinutes    = 60       -- minutos maduro antes de estragar / minutes ripe before it rots
Config.DrawDistance  = 70.0     -- distância para mostrar as plantas / plant draw distance
Config.PriceSwing    = 25       -- variação do preço do dia (%) / daily price swing
Config.RentDays      = { 1, 3, 7 }

-- Minijogos do Garden-UI (false = barra de progresso) / Garden-UI minigames
Config.Minigames = { hoe = 'keys', harvest = 'mash', weed = 'timing' }

-- Culturas / crops
--  grow = minutos reais até amadurecer · yield = itens por planta · price = preço base
Config.Crops = {
    corn    = { pt = 'Milho',            en = 'Corn',        seed = 'lv_seed_corn',    item = 'lv_corn',    grow = 40, yield = 2, price = 0.30, prop = 'crp_cornstalks_aa_sim' },
    potato  = { pt = 'Batata',           en = 'Potato',      seed = 'lv_seed_potato',  item = 'lv_potato',  grow = 30, yield = 3, price = 0.20, prop = 'crp_potato_aa_sim' },
    carrot  = { pt = 'Cenoura',          en = 'Carrot',      seed = 'lv_seed_carrot',  item = 'lv_carrot',  grow = 25, yield = 3, price = 0.18, prop = 'crp_carrots_aa_sim' },
    tomato  = { pt = 'Tomate',           en = 'Tomato',      seed = 'lv_seed_tomato',  item = 'lv_tomato',  grow = 35, yield = 3, price = 0.25, prop = 'crp_tomatoes_aa_sim' },
    tobacco = { pt = 'Tabaco',           en = 'Tobacco',     seed = 'lv_seed_tobacco', item = 'lv_tobacco', grow = 60, yield = 2, price = 0.55, prop = 'crp_tobaccoplant_aa_sim' },
    berry   = { pt = 'Frutas vermelhas', en = 'Red berries', seed = 'lv_seed_berry',   item = 'lv_berry',   grow = 45, yield = 4, price = 0.22, prop = 'crp_berry_aa_sim' },
}
Config.SeedlingProp = 'crp_seedling_aa_sim'

-- Itens / items (w = peso)
Config.Items = {
    lv_hoe        = { pt = 'Enxada',             en = 'Hoe',               w = 1.5, price = 4.00 },
    lv_bucket     = { pt = 'Balde vazio',        en = 'Empty bucket',      w = 0.8, price = 1.50 },
    lv_water      = { pt = 'Balde com água',     en = 'Bucket of water',   w = 3.0, price = 0.0 },
    lv_fertilizer = { pt = 'Adubo',              en = 'Fertilizer',        w = 1.0, price = 1.20 },
    lv_seed_corn    = { pt = 'Sementes de milho',     en = 'Corn seeds',     w = 0.05, price = 0.08 },
    lv_seed_potato  = { pt = 'Batatas-semente',       en = 'Seed potatoes',  w = 0.05, price = 0.06 },
    lv_seed_carrot  = { pt = 'Sementes de cenoura',   en = 'Carrot seeds',   w = 0.05, price = 0.05 },
    lv_seed_tomato  = { pt = 'Sementes de tomate',    en = 'Tomato seeds',    w = 0.05, price = 0.07 },
    lv_seed_tobacco = { pt = 'Sementes de tabaco',    en = 'Tobacco seeds',  w = 0.05, price = 0.15 },
    lv_seed_berry   = { pt = 'Mudas de frutas',       en = 'Berry seedlings', w = 0.05, price = 0.08 },
    lv_corn    = { pt = 'Espiga de milho',  en = 'Ear of corn',  w = 0.3 },
    lv_potato  = { pt = 'Batata',           en = 'Potato',       w = 0.2 },
    lv_carrot  = { pt = 'Cenoura',          en = 'Carrot',       w = 0.1 },
    lv_tomato  = { pt = 'Tomate',           en = 'Tomato',       w = 0.15 },
    lv_tobacco = { pt = 'Folha de tabaco',  en = 'Tobacco leaf', w = 0.05 },
    lv_berry   = { pt = 'Frutas vermelhas', en = 'Red berries',  w = 0.1 },
}
-- O que o armazém vende (na ordem) / what the farm store sells
Config.ShopItems = { 'lv_hoe', 'lv_bucket', 'lv_fertilizer', 'lv_seed_corn', 'lv_seed_potato', 'lv_seed_carrot', 'lv_seed_tomato', 'lv_seed_tobacco', 'lv_seed_berry' }

-- Armazém agrícola (modelos do jogo) / farm store NPC models
Config.StoreModels = { 'a_m_m_valtownfolk_01', 'a_m_m_sdtownfolk_01', 'u_m_m_valtownfolk_01', 'a_f_m_valtownfolk_01' }

-- Animações / animations (cenários nativos)
Config.Scenarios = {
    hoe     = 'WORLD_HUMAN_FARMER_RAKE',
    sow     = 'WORLD_HUMAN_CROUCH_INSPECT',
    water   = 'WORLD_HUMAN_BUCKET_POUR_LOW',
    weed    = 'WORLD_HUMAN_FARMER_WEEDING',
    harvest = 'WORLD_HUMAN_CROUCH_INSPECT',
}
