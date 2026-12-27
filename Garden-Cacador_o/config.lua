Config = {}

-- ============================================================================
--  Garden Trader · o negócio do caçador comerciante
--  PT: a staff cria postos de comércio no mapa (um açougueiro NPC e o lugar
--      da carroça). O jogador compra a licença e vira comerciante: entrega
--      carcaças (no ombro) e insumos de caça, que viram MATERIAIS. Com os
--      SUPRIMENTOS que ele compra, o posto produz MERCADORIAS sozinho, minuto
--      a minuto. Quando quiser, sai com a carroça para vender: entrega perto
--      (local) ou longe (paga mais), com risco de bandidos no caminho. Cada
--      venda dá experiência; subindo de nível, libera carroças maiores.
--  EN: staff create trading posts on the map (an NPC butcher and a wagon
--      spot). Players buy a license and become traders: they hand in
--      carcasses (on the shoulder) and hunting goods, which become MATERIALS.
--      With the SUPPLIES they buy, the post produces GOODS on its own, minute
--      by minute. Whenever they want, they take the wagon out to sell: a
--      local run or a distant run (pays more), with bandits on the road.
--      Every sale gives XP; ranking up unlocks bigger wagons.
-- ============================================================================

Config.Language      = 'pt'
Config.AdminCommand  = 'cacador'
Config.LangCommand   = 'cacador_idioma'
Config.AdminAce      = 'gardentrader.admin'
Config.AdminGroups   = { 'admin', 'god', 'superadmin' }
Config.AdminJobs     = { tester = 0 }

Config.Money         = 'cash'
Config.MoneyLabel    = '$'

-- Licença / license
Config.LicensePrice  = 15.0      -- 0 = de graça / free
Config.LicenseJobs   = {}        -- ex.: { 'cacador' } = só esses jobs podem tirar a licença (vazio = todos)

-- Estoques (0 a 100) / stocks
Config.MaxMaterials  = 100
Config.MaxSupplies   = 100
Config.MaxGoods      = 100
Config.SupplyPrice   = 0.40      -- preço de cada unidade de suprimento / price per supply unit
Config.TickSeconds   = 60        -- produção a cada X segundos / production tick
Config.ProdPerTick   = 2         -- mercadorias por tick (gasta 1 material + 1 suprimento cada) / goods per tick

-- Venda / sale
Config.GoodsValue    = 0.62      -- quanto vale cada mercadoria na entrega local / value per good (local run)
Config.DistantBonus  = 1.25      -- entrega longe paga +25% / distant run bonus
Config.LocalMax      = 1800.0    -- até essa distância do posto = entrega local / local run max distance
Config.DistantMin    = 2500.0    -- a partir daqui = entrega longe / distant run min distance
Config.RunMinutes    = 25        -- tempo máximo da viagem / max trip time
Config.MinGoods      = 10        -- mínimo de mercadorias para sair / minimum goods to start a run
Config.ArriveRadius  = 14.0      -- raio do ponto de entrega / drop-off radius

-- Carroças (liberadas por nível) / wagons (unlocked by rank)
Config.Wagons = {
    { id = 'small',  pt = 'Carroça pequena', en = 'Small wagon',  model = 'cart06',         cap = 25,  rank = 1 },
    { id = 'medium', pt = 'Carroça média',   en = 'Medium wagon', model = 'wagon02x',       cap = 50,  rank = 4 },
    { id = 'large',  pt = 'Carroção',        en = 'Large wagon',  model = 'chuckwagon000x', cap = 100, rank = 7 },
}

-- Níveis (experiência total para cada nível) / ranks (total XP per rank)
Config.Ranks = { 0, 60, 150, 280, 450, 680, 960, 1300, 1700, 2200 }
Config.XpPerMaterial = 1
Config.XpPerGood     = 1         -- por mercadoria vendida (longe ×1.5) / per good sold (distant ×1.5)

-- Carcaças no ombro / carried carcasses
--  mat = materiais que a carcaça dá · qualidade: ruim ×0.5, boa ×1, perfeita ×1.5
Config.CarcassSize = { small = 2, medium = 5, large = 10 }
Config.Quality     = { [0] = 0.5, [1] = 1.0, [2] = 1.5 }
Config.CarcassCooldown = 6        -- segundos entre entregas / seconds between carcasses
Config.AnimalSize = {
    -- grandes / large
    a_c_buffalo_01 = 'large', a_c_bear_01 = 'large', a_c_bearblack_01 = 'large', a_c_elk_01 = 'large', a_c_moose_01 = 'large', a_c_alligator_01 = 'large',
    a_c_alligator_02 = 'large', a_c_alligator_03 = 'large', a_c_cougar_01 = 'large', a_c_panther_01 = 'large', a_c_bull_01 = 'large', a_c_cow = 'large', a_c_ox_01 = 'large',
    -- pequenos / small
    a_c_rabbit_01 = 'small', a_c_squirrel_01 = 'small', a_c_raccoon_01 = 'small', a_c_skunk_01 = 'small', a_c_possum_01 = 'small', a_c_muskrat_01 = 'small',
    a_c_chicken_01 = 'small', a_c_rooster_01 = 'small', a_c_duck_01 = 'small', a_c_goosecanada_01 = 'small', a_c_pheasant_01 = 'small', a_c_prairiechicken_01 = 'small',
    a_c_turkey_01 = 'small', a_c_turkeywild_01 = 'small', a_c_rat_01 = 'small', a_c_armadillo_01 = 'small', a_c_badger_01 = 'small', a_c_fox_01 = 'small',
    a_c_beaver_01 = 'small', a_c_snake_01 = 'small', a_c_crow_01 = 'small', a_c_owl_01 = 'small', a_c_eagle_01 = 'small', a_c_hawk_01 = 'small',
    -- o resto (cervo, lobo, javali, coiote, cabra...) = medium / everything else = medium
}

-- Insumos de caça que viram materiais (item = materiais por unidade)
-- Hunting goods that become materials (item = materials per unit)
--  (nomes do Garden Harvest/Garden Kitchen/Garden Dressing Room; troque pelos do seu servidor)
Config.MaterialItems = {
    cam_couro        = 3,
    gcz_banha        = 1,
    gcz_carne_veado  = 1,
    gcz_carne_porco  = 1,
    gcz_carne_boi    = 1,
}

-- Bandidos na estrada / road bandits
Config.Ambush = {
    chance  = 30,                -- % de chance por viagem / chance per run
    count   = { 2, 3 },
    models  = { 'g_m_m_unibanditos_01', 'g_m_m_uniduster_01', 'a_m_m_huntertravelers_cool_01' },
    weapons = { 'WEAPON_REVOLVER_CATTLEMAN', 'WEAPON_REPEATER_CARBINE', 'WEAPON_REVOLVER_SCHOFIELD' },
}

-- Açougueiro do posto (modelos do jogo) / post butcher NPC models
Config.PostModels = { 'u_m_m_valbutcher_01', 'a_m_m_rancher_01', 'a_m_m_valtownfolk_01', 'a_m_m_sdtownfolk_01' }

-- Pontos de entrega iniciais (só entram se a tabela estiver vazia; depois edite na central)
-- Starting drop-off points (only used when the table is empty; edit them in the central)
Config.DefaultPoints = {
    { label = 'Valentine',   x = -282.1,  y = 803.6,   z = 119.4 },
    { label = 'Rhodes',      x = 1300.7,  y = -1290.2, z = 76.4 },
    { label = 'Emerald Ranch', x = 1424.3, y = 305.9,  z = 88.5 },
    { label = 'Saint Denis', x = 2624.4,  y = -1226.6, z = 53.3 },
    { label = 'Van Horn',    x = 2969.8,  y = 556.4,   z = 44.4 },
    { label = 'Annesburg',   x = 2928.4,  y = 1303.6,  z = 44.6 },
    { label = 'Strawberry',  x = -1791.2, y = -390.7,  z = 159.9 },
    { label = 'Blackwater',  x = -800.6,  y = -1299.4, z = 43.5 },
    { label = 'Armadillo',   x = -3663.4, y = -2615.8, z = -13.9 },
}

-- Animações / animations
Config.Scenarios = { hand = 'WORLD_HUMAN_CROUCH_INSPECT' }
