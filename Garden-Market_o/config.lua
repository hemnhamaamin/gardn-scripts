Config = {}

-- ============================================================================
--  Garden Feira · mercado com barracas
--  · Barracas oficiais: o servidor vende, com estoque que a staff controla
--  · Barracas de jogadores: qualquer pessoa coloca os próprios itens à venda
--  Tudo é criado no jogo com /feira (fica no banco). Aqui só os padrões.
-- ============================================================================

Config.Language = 'pt'                       -- 'pt' ou 'en' (cada jogador troca no botão PT/EN)

-- Quem administra (/feira): grupos, ace e jobs (grau mínimo)
Config.AdminCommand = 'market'
Config.AdminAliases = { 'feira' }                      -- nomes antigos que continuam abrindo o painel
Config.AdminAce     = 'gardenfeira.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

-- Teclas
Config.Keys = {
    Open = 0x8AAA0AD4, OpenLabel = 'ALT',    -- abrir a barraca (só sem Garden-UI; com Garden-UI o ALT abre o menu de opções)
    Alt  = 0x760A9C6F, AltLabel  = 'G',      -- vender (barraca de jogadores)
}
Config.InteractDist = 3.6   -- alcance do NPC (dá pra falar com ele por cima do balcão da barraca)

-- Dinheiro
Config.Money      = 'cash'
Config.MoneyLabel = '$'
Config.ImagePath  = GardenImagePath or 'nui://rsg-inventory/html/images/'

-- ----------------------------------------------------------------------------
--  Barracas oficiais
-- ----------------------------------------------------------------------------
Config.MaxBuy = 50                            -- máximo por item em uma compra

-- Barraca oficial com DONO (jogador): ele abastece com itens do inventário, define os preços e recebe o caixa.
--   Sem dono, o dinheiro das vendas vai para o Tesouro da Prefeitura (Garden-Banco).
Config.Owner = {
    Tax      = 0.05,   -- parte de cada venda que vai para o Tesouro (0.05 = 5%)
    MaxPrice = 500.0,  -- preço máximo que o dono pode pôr
    MaxLines = 24,     -- quantos produtos diferentes a barraca dele pode ter
}
Config.StaffDiscountJobs = {}                 -- ex.: { saloon = 0.10 } = 10% de desconto pra esse job
-- Reabastecer sozinho: itens com "mín/máx diário" preenchidos ganham estoque novo
-- todo dia nesse horário (hora do servidor). nil = só manual.
Config.RestockHour = 19        -- 27/11: todo dia às 19h as barracas do mercado (NPC) voltam a ficar cheias
Config.RestockFill = true      -- true = item sem mín/máx enche até o estoque cheio (o que a staff salvou ou o do kit)
Config.RestockGameTime = false -- false = hora real do servidor (a cada 24h) · true = hora do jogo (Garden-Clima)

-- ----------------------------------------------------------------------------
--  PREÇOS FIXOS (23/11/2026) · ninguém escolhe preço de item que está na tabela
--    A tabela é o preço dos kits lá embaixo (Config.Presets). Mudou o preço no kit, mudou na cidade inteira.
--    NPC (barraca oficial sem dono) vende pelo preço da tabela.
--    Morador (barraca com dono, comércio ou anúncio) vende por tabela × PlayerMult: um pouco mais barato.
-- ----------------------------------------------------------------------------
Config.Fixed = {
    Enabled    = true,
    PlayerMult = 0.90,      -- morador vende a 90% do preço do NPC
    Unlisted   = 'free',    -- item FORA da tabela: 'free' = o morador põe o preço, até o teto lá embaixo · 'block' = não pode vender
    -- Preço fixo dos itens que NÃO estão em kit (24/11/2026). Vale mais que o kit.
    --   Colecionáveis e armas brancas: mesmo preço do Antiquário (ninguém compra barato aqui para revender lá).
    --   Referência da economia do beta: trabalho comum $4–8/h, custo de vida ~$0,50/h.
    Prices     = {
        -- colecionáveis (= Garden-Antiquario)
        garden_cartas_pacote = 2.50, garden_cartas_bolsinha = 5.00, garden_cartas_album = 10.00, garden_cartas_cigarros = 4.00,
        garden_moedas_pacote = 3.00, garden_moedas_saquinho = 5.00, garden_moedas_album = 10.00,
        garden_selos_pacote = 2.00, garden_selos_estojo = 6.00, garden_selos_album = 8.00,
        -- armas brancas e caça (= Garden-Antiquario; arco e flechas: preço de loja de caça)
        weapon_melee_knife = 6.00, weapon_melee_knife_rustic = 7.00, weapon_melee_machete = 10.00, weapon_melee_hatchet = 7.00,
        weapon_melee_cleaver = 5.00, weapon_melee_hammer = 4.00, weapon_melee_lantern = 5.00,
        weapon_bow = 12.00, weapon_bow_improved = 18.00, ammo_arrow = 0.15, ammo_arrow_small = 0.10, ammo_arrow_trail = 0.30,
        -- arte e imóveis
        garden_tela_entalhada = 2.50, garden_tela_dourada = 3.50, imv_catalogo = 0.50,
        -- antiguidades (= Garden-Antiquario)
        garden_bussola = 12.00, garden_espelho = 4.00, garden_oculos = 6.00, pocket_watch = 15.00,
    },
    -- Item sem preço fixo cadastrado no painel: começa com o teto × Suggest (o admin ainda pode ajustar)
    Suggest    = 0.5,
    -- TETO para item fora da tabela (joia, perfume, velharia, colecionável...): o morador escolhe o preço, mas só até o teto.
    -- Vale para anúncio e para barraca com dono. Ordem: MaxPrices (item exato) → MaxByPrefix (começo do nome) → MaxDefault.
    MaxDefault  = 20.00,
    MaxByPrefix = {
        vel_ = 8.00, nat_ = 2.00, flo_ = 4.00, a_c_fish = 5.00, cur_ = 6.00, gp_ = 8.00, cam_ = 6.00,
        gperf_raw_ = 3.00, gperf_frasco_ = 6.00, gperf_perfume = 15.00,
        carta_ = 10.00, selo_ = 10.00, moeda_ = 10.00,
        bruto_ = 10.00, gema_ = 20.00, joia_ = 30.00, talisma_ = 40.00,
    },
    MaxPrices   = {         -- brinquedos lendários e velharias de valor
        vel_pato_borracha = 20.00, vel_urso_pelucia = 20.00, vel_ursa_mel = 20.00, vel_urso_marujo = 20.00, vel_urso_xereta = 20.00,
        vel_caixa_musica = 12.00, vel_vaso_chines = 10.00, vel_globo = 10.00, vel_boneca = 9.00,
    },
}

-- ----------------------------------------------------------------------------
--  Barracas de jogadores
-- ----------------------------------------------------------------------------
Config.Player = {
    MaxListings  = 8,          -- anúncios por jogador em cada barraca
    MaxAmount    = 100,        -- quantidade máxima por anúncio
    MinPrice     = 0.01,
    MaxPrice     = 20.0,       -- teto para itens que a barraca oficial não vende
    -- Teto de preço: item que a barraca oficial vende = preço oficial × este número
    PriceCapMult = 2.0,
    -- Teto fixo por item (vale mais que as regras acima). Ex.: { gcz_whiskey = 3.0, chave = 5.0 }
    MaxPrices    = {},
    ListingFee   = 0.02,       -- taxa fixa para anunciar ($). 0 = grátis
    SaleTax      = 0.05,       -- % que a feira fica de cada venda (0.05 = 5%)
    ExpireDays   = 7,          -- anúncio vence e volta para o vendedor retirar. 0 = nunca
    -- O que NÃO pode ir para a barraca dos jogadores:
    -- dinheiro (as notas e moedas do servidor)
    Blacklist    = { 'dollar', 'cent', 'blood_dollar', 'blood_cent', 'money_clip', 'blood_money_clip',
        'cash', 'money', 'bloodmoney', 'goldbar',
        -- itens EXCLUSIVOS DO VIP (Catálogo de Encomendas, só por Bufunfas): nunca vão para barraca nenhuma
        'gp_coleira',                                                   -- coleira de pet
        'grd_radio', 'grd_telefone',                                    -- rádio de mesa e telefone
        'grd_fita1', 'grd_fita2', 'grd_fita3', 'grd_fita4', 'grd_fita5', 'grd_fita1888',   -- fitas
        'imv_cozinha', 'imv_upg_bau', 'imv_guardaroupa', 'imv_guardaroupa_geral',          -- móveis VIP da casa
    },
    -- armas e munição (por tipo do item e pelo começo do nome)
    BlockTypes    = { 'weapon', 'weapon_thrown' },
    BlockPrefixes = { 'weapon_', 'ammo_', 'rec_' },   -- rec_ = matéria-prima da reciclagem (não vende, só fabrica)
    BlockWeapons = true,
}

-- ----------------------------------------------------------------------------
--  Visual das barracas
-- ----------------------------------------------------------------------------
-- oficial  = mercado geral: a staff cadastra os itens, o dinheiro vai para o Tesouro
-- comercio = comércio de um jogador (ou de um emprego): o dono coloca os produtos do inventário, define preço e categoria e recebe o caixa
-- jogadores = modelo antigo de anúncios (só para quem já tinha; não aparece para criar)
Config.Kinds = {
    oficial   = { label = { pt = 'Mercado geral', en = 'General market' },        blip = 'blip_shop_market_stall' },
    comercio  = { label = { pt = 'Comércio de jogador', en = 'Player shop' },     blip = 'blip_shop_market_stall' },
    jogadores = { label = { pt = 'Anúncios (antigo)', en = 'Listings (old)' },   blip = 'blip_shop_market_stall', legacy = true },
}

-- Categorias dos produtos (filtro com ícones na loja)
-- Prévia 3D: prop usado só para marcar com a mira o lugar onde a prévia aparece
Config.PreviewDummy = 'p_bottlejd01x'

Config.ItemCats = {
    { id = 'comida',      label = { pt = 'Comida', en = 'Food' },        icon = 'food' },
    { id = 'bebida',      label = { pt = 'Bebida', en = 'Drink' },       icon = 'glass' },
    { id = 'saude',       label = { pt = 'Saúde', en = 'Health' },       icon = 'health' },
    { id = 'ferramentas', label = { pt = 'Ferramentas', en = 'Tools' },  icon = 'tool' },
    { id = 'materiais',   label = { pt = 'Materiais', en = 'Materials' }, icon = 'box' },
    { id = 'outros',      label = { pt = 'Outros', en = 'Other' },       icon = 'tag' },
}
-- Ícones que o dono pode escolher para a logo da loja
Config.Logos = { 'store', 'bag', 'food', 'glass', 'leaf', 'fish', 'milk', 'tool', 'health', 'box', 'tent', 'coins' }
Config.BlipFallback = 'blip_shop_store'
Config.ShowBlips    = true            -- cada barraca pode desligar o próprio blip no painel
Config.NpcDefault   = 'u_m_m_sdtrapper_01'
Config.NpcFallback  = { 'a_m_m_sdupperclass_01', 'a_m_m_valtownfolk_01', 'a_f_m_valtownfolk_01' }

-- Categorias (só para organizar e para os pacotes prontos)
Config.Categories = {
    { id = 'mercearia',  label = { pt = 'Mercearia', en = 'Grocery' },              icon = 'bag' },
    { id = 'laticinios', label = { pt = 'Leite e Ovos', en = 'Dairy & Eggs' },      icon = 'milk' },
    { id = 'hortifruti', label = { pt = 'Hortifruti', en = 'Produce' },             icon = 'leaf' },
    { id = 'acougue',    label = { pt = 'Açougue e Peixaria', en = 'Butcher & Fish' }, icon = 'fish' },
    { id = 'bar',        label = { pt = 'Bar', en = 'Bar' },                        icon = 'glass' },
    { id = 'doceria',    label = { pt = 'Doceria', en = 'Sweet shop' },             icon = 'food' },
    { id = 'tabacaria',  label = { pt = 'Tabacaria', en = 'Tobacconist' },          icon = 'bag' },
    { id = 'vegetais',    label = { pt = 'Vegetais', en = 'Vegetables' }, icon = 'leaf' },
    { id = 'frutas',      label = { pt = 'Frutas', en = 'Fruit' }, icon = 'leaf' },
    { id = 'peixaria',    label = { pt = 'Peixaria', en = 'Fishmonger' }, icon = 'fish' },
    { id = 'padaria',     label = { pt = 'Padaria', en = 'Bakery' }, icon = 'food' },
    { id = 'cafeteria',   label = { pt = 'Cafeteria', en = 'Coffee house' }, icon = 'glass' },
    { id = 'restaurante', label = { pt = 'Restaurante', en = 'Restaurant' }, icon = 'food' },
    { id = 'enlatados',   label = { pt = 'Enlatados', en = 'Canned goods' }, icon = 'bag' },
    { id = 'boticario',   label = { pt = 'Boticário', en = 'Apothecary' }, icon = 'tag' },
    { id = 'fotografia',  label = { pt = 'Fotografia e Arte', en = 'Photo & Art' }, icon = 'tag' },
    { id = 'papelaria',   label = { pt = 'Papelaria', en = 'Stationery' }, icon = 'tag' },
    { id = 'armarinho',   label = { pt = 'Armarinho', en = 'Haberdashery' }, icon = 'tag' },
    { id = 'saloon', label = { pt = 'Saloon', en = 'Saloon' }, icon = 'glass' },
    { id = 'refeicoes', label = { pt = 'Refeições', en = 'Meals' }, icon = 'food' },
    { id = 'pratos_finos', label = { pt = 'Pratos Finos', en = 'Fine dining' }, icon = 'food' },
    { id = 'bebidas', label = { pt = 'Bebidas sem álcool', en = 'Soft drinks' }, icon = 'glass' },
    { id = 'pesca', label = { pt = 'Pesca', en = 'Fishing' }, icon = 'fish' },
    { id = 'rancho', label = { pt = 'Rancho e Curral', en = 'Ranch supplies' }, icon = 'tool' },
    { id = 'selaria', label = { pt = 'Selaria e Estábulo', en = 'Tack & Stable' }, icon = 'tool' },
    { id = 'petshop', label = { pt = 'Pet Shop', en = 'Pet shop' }, icon = 'bag' },
    { id = 'correio', label = { pt = 'Correio', en = 'Post office' }, icon = 'tag' },
    { id = 'telefonia', label = { pt = 'Telefonia', en = 'Telephone supplies' }, icon = 'tag' },
    { id = 'garimpo', label = { pt = 'Garimpo e Joalheria', en = 'Prospecting' }, icon = 'tool' },
    { id = 'perfumaria', label = { pt = 'Perfumaria', en = 'Perfumery' }, icon = 'tag' },
    { id = 'sementes', label = { pt = 'Sementes', en = 'Seeds' }, icon = 'leaf' },
    { id = 'ervas', label = { pt = 'Ervas', en = 'Herbs' }, icon = 'leaf' },
    { id = 'especiarias', label = { pt = 'Especiarias', en = 'Spices' }, icon = 'bag' },
    { id = 'bugigangas', label = { pt = 'Bugigangas', en = 'Trinkets' }, icon = 'tag' },
    { id = 'utensilios', label = { pt = 'Utensílios', en = 'Tools' },               icon = 'tool' },
    { id = 'outros',     label = { pt = 'Outros', en = 'Other' },                   icon = 'store' },
}

-- Pacotes prontos: no painel, "Carregar pacote" enche a barraca com estes itens
-- (preço e estoque inicial; dá pra mudar tudo depois). Itens da Garden-Cozinha.
Config.Presets = {
    mercearia = {
        { item = 'gcz_farinha', price = 0.20, stock = 40 }, { item = 'gcz_acucar', price = 0.15, stock = 40 },
        { item = 'gcz_sal', price = 0.05, stock = 60 }, { item = 'gcz_tempero', price = 0.15, stock = 30 },
        { item = 'gcz_fermento', price = 0.10, stock = 30 }, { item = 'gcz_banha', price = 0.15, stock = 30 },
        { item = 'gcz_feijao', price = 0.20, stock = 30 }, { item = 'gcz_cafe_po', price = 0.25, stock = 30 },
        { item = 'gcz_chocolate', price = 0.35, stock = 15 }, { item = 'gcz_hortela', price = 0.10, stock = 20 },
        { item = 'gcz_mel', price = 0.30, stock = 15 }, { item = 'gcz_agua', price = 0.05, stock = 80 },
        { item = 'gcz_anis', price = 0.30, stock = 10 }, { item = 'gcz_hibisco', price = 0.30, stock = 10 },
        { item = 'gcz_cardamomo', price = 0.35, stock = 10 }, { item = 'gcz_arroz', price = 0.20, stock = 30 },
    },
    laticinios = {
        { item = 'gcz_leite', price = 0.20, stock = 10, dmin = 6, dmax = 14 },
        { item = 'gcz_queijo', price = 0.40, stock = 8, dmin = 3, dmax = 10 },
        { item = 'gcz_ovo', price = 0.10, stock = 24, dmin = 12, dmax = 30 },
    },
    hortifruti = {
        { item = 'gcz_cenoura', price = 0.10, stock = 20, dmin = 10, dmax = 25 }, { item = 'gcz_aipo', price = 0.10, stock = 15, dmin = 8, dmax = 20 },
        { item = 'gcz_beterraba', price = 0.10, stock = 15, dmin = 8, dmax = 20 }, { item = 'gcz_milho', price = 0.10, stock = 20, dmin = 10, dmax = 25 },
        { item = 'gcz_maca', price = 0.10, stock = 20, dmin = 10, dmax = 25 }, { item = 'gcz_pessego', price = 0.15, stock = 12, dmin = 5, dmax = 15 },
        { item = 'gcz_pera', price = 0.15, stock = 12, dmin = 5, dmax = 15 }, { item = 'gcz_frutas_vermelhas', price = 0.20, stock = 10, dmin = 4, dmax = 12 },
        { item = 'gcz_batata', price = 0.10, stock = 20, dmin = 10, dmax = 25 }, { item = 'gcz_laranja', price = 0.15, stock = 12, dmin = 5, dmax = 15 },
        { item = 'gcz_banana', price = 0.15, stock = 12, dmin = 5, dmax = 15 }, { item = 'gcz_uva', price = 0.20, stock = 10, dmin = 4, dmax = 12 },
    },
    acougue = {
        { item = 'gcz_carne_boi', price = 0.60, stock = 10, dmin = 4, dmax = 12 }, { item = 'gcz_carne_porco', price = 0.50, stock = 10, dmin = 4, dmax = 12 },
        { item = 'gcz_frango', price = 0.45, stock = 12, dmin = 5, dmax = 14 }, { item = 'gcz_bacon', price = 0.35, stock = 10, dmin = 4, dmax = 12 },
        { item = 'gcz_peixe', price = 0.40, stock = 6, dmin = 2, dmax = 10 }, { item = 'gcz_caranguejo', price = 0.70, stock = 4, dmin = 0, dmax = 6 },
        { item = 'gcz_lagosta', price = 0.90, stock = 3, dmin = 0, dmax = 5 }, { item = 'gcz_carne_veado', price = 0.55, stock = 6, dmin = 2, dmax = 8 },
    },
    bar = {   -- Taberna: tudo que é álcool (decisão da staff 23/11). As seis de baixo também são receita da Cozinha.
        { item = 'gcz_malte', price = 0.25, stock = 20 }, { item = 'gcz_whiskey', price = 1.20, stock = 8 },
        { item = 'gcz_rum', price = 1.20, stock = 8 }, { item = 'gcz_gin', price = 1.20, stock = 8 },
        { item = 'gcz_conhaque', price = 1.50, stock = 6 }, { item = 'gcz_gelo', price = 0.10, stock = 40 },
        { item = 'gcz_cerveja', price = 0.40, stock = 20 }, { item = 'gcz_vinho_tinto', price = 1.40, stock = 8 },
        { item = 'gcz_frisante', price = 2.50, stock = 4 }, { item = 'gcz_licor_anis', price = 1.60, stock = 6 },
        { item = 'gcz_whiskey_mel', price = 1.60, stock = 6 }, { item = 'gcz_gin_hortela', price = 1.50, stock = 6 },
    },
    doceria = {
        { item = 'gcz_chocolate', price = 0.35, stock = 15 }, { item = 'gcz_chocolate_quente', price = 0.50, stock = 10 },
        { item = 'gcz_biscoitos', price = 0.40, stock = 12 }, { item = 'gcz_sonhos', price = 0.50, stock = 10 },
        { item = 'gcz_merengue', price = 0.45, stock = 10 }, { item = 'gcz_pudim', price = 0.60, stock = 8 },
        { item = 'gcz_tartelete', price = 0.70, stock = 8 }, { item = 'gcz_bolo_chocolate', price = 0.80, stock = 6 },
        { item = 'gcz_torta_maca', price = 0.80, stock = 6 }, { item = 'gcz_torta_pessego', price = 0.80, stock = 6 },
        { item = 'gcz_acucar', price = 0.15, stock = 30 }, { item = 'gcz_mel', price = 0.30, stock = 15 },
    },
    tabacaria = {
        { item = 'flo_tabaco', price = 0.20, stock = 20 }, { item = 'cigarette_box', price = 0.60, stock = 15 },
        { item = 'cigar', price = 0.80, stock = 12 }, { item = 'garden_cartas_cigarros', price = 4.00, stock = 10 },   -- 24/11: = Antiquário (era 1,00)
        { item = 'vel_isqueiro', price = 0.80, stock = 6 }, { item = 'vel_piteira', price = 2.50, stock = 3 },
    },
    -- kits novos (23/11/2026): a cidade ainda não tem donos para esses pontos, então o Market vende tudo. Quando alguém assumir, é só tirar o item da barraca.
    vegetais = {
        { item = 'gcz_cenoura', price = 0.10, stock = 20, dmin = 10, dmax = 25 }, { item = 'gcz_aipo', price = 0.10, stock = 15, dmin = 8, dmax = 20 },
        { item = 'gcz_beterraba', price = 0.10, stock = 15, dmin = 8, dmax = 20 }, { item = 'gcz_milho', price = 0.10, stock = 20, dmin = 10, dmax = 25 },
        { item = 'gcz_batata', price = 0.10, stock = 20, dmin = 10, dmax = 25 }, { item = 'gcz_feijao', price = 0.20, stock = 30 },
        { item = 'gcz_hortela', price = 0.10, stock = 20 },
    },
    frutas = {
        { item = 'gcz_maca', price = 0.10, stock = 20, dmin = 10, dmax = 25 }, { item = 'gcz_pessego', price = 0.15, stock = 12, dmin = 5, dmax = 15 },
        { item = 'gcz_pera', price = 0.15, stock = 12, dmin = 5, dmax = 15 }, { item = 'gcz_laranja', price = 0.15, stock = 12, dmin = 5, dmax = 15 },
        { item = 'gcz_banana', price = 0.15, stock = 12, dmin = 5, dmax = 15 }, { item = 'gcz_uva', price = 0.20, stock = 10, dmin = 4, dmax = 12 },
        { item = 'gcz_frutas_vermelhas', price = 0.20, stock = 10, dmin = 4, dmax = 12 },
    },
    peixaria = {
        { item = 'gcz_peixe', price = 0.40, stock = 6, dmin = 2, dmax = 10 }, { item = 'gcz_caranguejo', price = 0.70, stock = 4, dmin = 0, dmax = 6 },
        { item = 'gcz_lagosta', price = 0.90, stock = 3, dmin = 0, dmax = 5 },
    },
    padaria = {
        { item = 'gcz_pao', price = 0.30, stock = 20 }, { item = 'gcz_biscoitos', price = 0.40, stock = 12 },
        { item = 'gcz_sonhos', price = 0.50, stock = 10 }, { item = 'gcz_farinha', price = 0.20, stock = 40 },
        { item = 'gcz_fermento', price = 0.10, stock = 30 }, { item = 'gcz_acucar', price = 0.15, stock = 40 },
        { item = 'gcz_ovo', price = 0.10, stock = 24 }, { item = 'gcz_leite', price = 0.20, stock = 10 },
    },
    cafeteria = {
        { item = 'gcz_cafe', price = 0.30, stock = 20 }, { item = 'gcz_cafe_cardamomo', price = 0.45, stock = 10 },
        { item = 'gcz_cafe_po', price = 0.25, stock = 30 }, { item = 'cafe', price = 0.25, stock = 20 },
        { item = 'gcz_cha', price = 0.30, stock = 12 }, { item = 'gcz_cha_hibisco', price = 0.35, stock = 12 },
        { item = 'gcz_chocolate_quente', price = 0.50, stock = 10 }, { item = 'gcz_suco', price = 0.35, stock = 12 },
        { item = 'gcz_suco_laranja', price = 0.35, stock = 12 }, { item = 'gcz_vitamina_banana', price = 0.40, stock = 10 },
        { item = 'gcz_agua', price = 0.05, stock = 80 },
    },
    restaurante = {
        { item = 'gcz_sopa', price = 0.60, stock = 10 }, { item = 'gcz_ensopado', price = 0.90, stock = 10 },
        { item = 'gcz_ovos_bacon', price = 0.70, stock = 10 }, { item = 'gcz_omelete', price = 0.70, stock = 10 },
        { item = 'gcz_pure', price = 0.50, stock = 10 }, { item = 'gcz_sanduiche', price = 0.80, stock = 10 },
        { item = 'gcz_salada_beterraba', price = 0.60, stock = 8 }, { item = 'gcz_salada_frutas', price = 0.60, stock = 8 },
        { item = 'gcz_bife_ervas', price = 1.40, stock = 6 }, { item = 'gcz_lombo', price = 1.50, stock = 6 },
        { item = 'gcz_risoto', price = 1.60, stock = 6 }, { item = 'gcz_ravioli', price = 1.60, stock = 6 },
        { item = 'gcz_tabua_queijos', price = 1.80, stock = 5 }, { item = 'gcz_medalhoes_veado', price = 2.00, stock = 4 },
        { item = 'gcz_file_vinho', price = 2.40, stock = 4 }, { item = 'gcz_lagosta_grelhada', price = 3.00, stock = 3 },
    },
    enlatados = {
        { item = 'baked_beans_can', price = 0.30, stock = 15 }, { item = 'kidneybeans_can', price = 0.30, stock = 15 },
        { item = 'peas_can', price = 0.30, stock = 15 }, { item = 'sweet_corn_can', price = 0.30, stock = 15 },
        { item = 'cornedbeef_can', price = 0.45, stock = 12 }, { item = 'salmon_can', price = 0.45, stock = 12 },
        { item = 'apricots_can', price = 0.35, stock = 12 }, { item = 'peaches_can', price = 0.35, stock = 12 },
        { item = 'pineapples_can', price = 0.35, stock = 12 }, { item = 'strawberries_can', price = 0.35, stock = 12 },
    },
    boticario = {
        { item = 'garden_bandagem', price = 0.50, stock = 20 }, { item = 'garden_remedio', price = 0.80, stock = 15 },
        { item = 'garden_antidoto', price = 1.50, stock = 10 }, { item = 'garden_seringa', price = 3.00, stock = 6 },
        { item = 'garden_kit_medico', price = 4.00, stock = 5 },
    },
    fotografia = {
        { item = 'camera_foto', price = 6.00, stock = 5 }, { item = 'polaroid_branca', price = 0.30, stock = 30 },
        { item = 'album_fotos', price = 2.00, stock = 8 }, { item = 'garden_cavalete', price = 3.00, stock = 5 },
        { item = 'garden_tela_simples', price = 0.80, stock = 10 }, { item = 'garden_tela_retrato', price = 1.20, stock = 8 },
        { item = 'garden_tela_paisagem', price = 1.20, stock = 8 }, { item = 'garden_tela_classica', price = 2.00, stock = 6 },
    },
    papelaria = {
        { item = 'caderno', price = 0.60, stock = 15 }, { item = 'bloco_postit', price = 0.30, stock = 20 },
        { item = 'cartaz', price = 0.40, stock = 20 }, { item = 'garden_pena_tinta', price = 0.50, stock = 15 },
        { item = 'garden_papel_receita', price = 0.20, stock = 30 }, { item = 'garden_vela', price = 0.15, stock = 40 },
    },
    armarinho = {
        { item = 'cam_linha', price = 0.20, stock = 30 }, { item = 'cam_botoes', price = 0.25, stock = 30 },
        { item = 'cam_tecido', price = 0.60, stock = 20 }, { item = 'cam_couro', price = 1.20, stock = 12 },
        { item = 'cam_seda', price = 2.50, stock = 6 },
    },
    -- kits de 23/11/2026 (2ª leva): saloon, comida dividida e as lojas dos outros scripts, tudo com o mesmo preço da loja de origem.
    saloon = {   -- saloon completo: bebida, comida de balcão e fumo
        { item = 'gcz_cerveja', price = 0.40, stock = 30 }, { item = 'gcz_whiskey', price = 1.20, stock = 12 },
        { item = 'gcz_rum', price = 1.20, stock = 8 }, { item = 'gcz_gin', price = 1.20, stock = 8 },
        { item = 'gcz_vinho_tinto', price = 1.40, stock = 8 }, { item = 'gcz_conhaque', price = 1.50, stock = 6 },
        { item = 'gcz_frisante', price = 2.50, stock = 4 }, { item = 'gcz_licor_anis', price = 1.60, stock = 6 },
        { item = 'gcz_whiskey_mel', price = 1.60, stock = 6 }, { item = 'gcz_gin_hortela', price = 1.50, stock = 6 },
        { item = 'gcz_ensopado', price = 0.90, stock = 10 }, { item = 'gcz_sopa', price = 0.60, stock = 10 },
        { item = 'gcz_sanduiche', price = 0.80, stock = 10 }, { item = 'gcz_ovos_bacon', price = 0.70, stock = 10 },
        { item = 'gcz_pao', price = 0.30, stock = 20 }, { item = 'gcz_tabua_queijos', price = 1.80, stock = 5 },
        { item = 'gcz_cafe', price = 0.30, stock = 20 }, { item = 'gcz_agua', price = 0.05, stock = 80 },
        { item = 'cigar', price = 0.80, stock = 12 }, { item = 'cigarette_box', price = 0.60, stock = 15 },
    },
    refeicoes = {   -- comida do dia a dia
        { item = 'gcz_sopa', price = 0.60, stock = 10 }, { item = 'gcz_ensopado', price = 0.90, stock = 10 },
        { item = 'gcz_ovos_bacon', price = 0.70, stock = 10 }, { item = 'gcz_omelete', price = 0.70, stock = 10 },
        { item = 'gcz_pure', price = 0.50, stock = 10 }, { item = 'gcz_sanduiche', price = 0.80, stock = 10 },
        { item = 'gcz_salada_beterraba', price = 0.60, stock = 8 }, { item = 'gcz_salada_frutas', price = 0.60, stock = 8 },
        { item = 'gcz_pao', price = 0.30, stock = 20 }, { item = 'gcz_cafe', price = 0.30, stock = 20 },
        { item = 'gcz_agua', price = 0.05, stock = 80 },
    },
    pratos_finos = {   -- os pratos caros
        { item = 'gcz_bife_ervas', price = 1.40, stock = 6 }, { item = 'gcz_lombo', price = 1.50, stock = 6 },
        { item = 'gcz_risoto', price = 1.60, stock = 6 }, { item = 'gcz_ravioli', price = 1.60, stock = 6 },
        { item = 'gcz_tabua_queijos', price = 1.80, stock = 5 }, { item = 'gcz_medalhoes_veado', price = 2.00, stock = 4 },
        { item = 'gcz_file_vinho', price = 2.40, stock = 4 }, { item = 'gcz_lagosta_grelhada', price = 3.00, stock = 3 },
        { item = 'gcz_vinho_tinto', price = 1.40, stock = 8 }, { item = 'gcz_frisante', price = 2.50, stock = 4 },
    },
    bebidas = {
        { item = 'gcz_agua', price = 0.05, stock = 80 }, { item = 'gcz_cafe', price = 0.30, stock = 20 },
        { item = 'gcz_cha', price = 0.30, stock = 12 }, { item = 'gcz_cha_hibisco', price = 0.35, stock = 12 },
        { item = 'gcz_suco', price = 0.35, stock = 12 }, { item = 'gcz_suco_laranja', price = 0.35, stock = 12 },
        { item = 'gcz_vitamina_banana', price = 0.40, stock = 10 }, { item = 'gcz_chocolate_quente', price = 0.50, stock = 10 },
        { item = 'gcz_leite', price = 0.20, stock = 10 },
    },
    pesca = {   -- mesmos preços da loja do Garden-Fishing
        { item = 'weapon_fishingrod', price = 12.00, stock = 5 }, { item = 'p_baitbread01x', price = 0.10, stock = 40 },
        { item = 'p_baitcorn01x', price = 0.10, stock = 40 }, { item = 'p_baitcheese01x', price = 0.15, stock = 30 },
        { item = 'p_baitworm01x', price = 0.20, stock = 30 }, { item = 'p_baitcricket01x', price = 0.20, stock = 30 },
        { item = 'p_crawdad01x', price = 0.30, stock = 20 }, { item = 'p_finishedragonfly01x', price = 3.00, stock = 8 },
        { item = 'p_finisdfishlure01x', price = 3.00, stock = 8 }, { item = 'p_finishdcrawd01x', price = 3.00, stock = 8 },
        { item = 'p_lgoc_spinner_v4', price = 5.00, stock = 5 }, { item = 'p_lgoc_spinner_v6', price = 8.00, stock = 4 },
        { item = 'p_finishedragonflylegendary01x', price = 12.00, stock = 2 }, { item = 'p_finisdfishlurelegendary01x', price = 12.00, stock = 2 },
        { item = 'p_finishdcrawdlegendary01x', price = 12.00, stock = 2 },
    },
    rancho = {   -- mesmos preços do Garden-Curral
        { item = 'cur_racao', price = 1.00, stock = 30 }, { item = 'cur_feno', price = 1.00, stock = 30 },
        { item = 'cur_balde', price = 4.00, stock = 8 }, { item = 'cur_escova', price = 3.00, stock = 8 },
        { item = 'cur_vassoura', price = 3.00, stock = 8 }, { item = 'cur_pa', price = 5.00, stock = 6 },
        { item = 'cur_cesto', price = 2.00, stock = 10 }, { item = 'cur_fumigador', price = 6.00, stock = 5 },
        { item = 'cur_colmeia', price = 25.00, stock = 3 },
    },
    selaria = {   -- mesmos preços do treinador do Garden-Estabulo
        { item = 'weapon_lasso', price = 3.00, stock = 8 }, { item = 'weapon_lasso_reinforced', price = 9.00, stock = 4 },
        { item = 'ges_ferradura', price = 6.00, stock = 10 }, { item = 'ges_ferradura_aco', price = 14.00, stock = 6 },
        { item = 'horse_brush', price = 2.00, stock = 10 }, { item = 'horse_carrot', price = 0.25, stock = 40 },
        { item = 'haysnack', price = 0.50, stock = 30 }, { item = 'horsemeal', price = 1.20, stock = 20 },
        { item = 'horse_reviver', price = 6.00, stock = 6 },
    },
    petshop = {   -- mesmos preços do Garden-Pets · a COLEIRA é exclusiva do VIP (Catálogo de Encomendas), nunca vende aqui
        { item = 'gp_apito', price = 1.50, stock = 10 },
        { item = 'gp_racao', price = 0.40, stock = 40 }, { item = 'gp_agua', price = 0.20, stock = 40 },
        { item = 'gp_alpiste', price = 0.30, stock = 30 }, { item = 'gp_petisco', price = 0.30, stock = 40 },
        { item = 'gp_bola', price = 1.50, stock = 10 }, { item = 'gp_osso', price = 0.80, stock = 15 },
        { item = 'gp_escova', price = 2.00, stock = 8 }, { item = 'gp_remedio', price = 3.00, stock = 10 },
        { item = 'gp_tonico', price = 8.00, stock = 5 }, { item = 'gp_comedouro', price = 3.00, stock = 6 },
        { item = 'gp_cama', price = 5.00, stock = 5 }, { item = 'gp_gaiola', price = 8.00, stock = 4 },
    },
    correio = {
        { item = 'gco_pombo', price = 6.00, stock = 5 }, { item = 'gco_pergaminho', price = 0.30, stock = 60 },
        { item = 'gco_anuncio', price = 0.10, stock = 40 },
    },
    telefonia = {   -- rádio, telefone e fitas ficam de fora até a staff decidir se são VIP
        { item = 'grd_kit', price = 1.50, stock = 15 }, { item = 'grd_lista', price = 0.25, stock = 30 },
        { item = 'grd_ficha', price = 0.10, stock = 80 },
    },
    garimpo = {   -- joia pronta fica de fora: quem faz é o joalheiro, com preço dele até o teto
        { item = 'garden_bateia', price = 3.00, stock = 8 }, { item = 'garden_kit_joalheiro', price = 12.00, stock = 4 },
        { item = 'po_pedra', price = 0.30, stock = 40 },
    },
    perfumaria = {
        { item = 'gperf_alcool', price = 0.60, stock = 40 }, { item = 'gperf_caderno', price = 2.50, stock = 6 },
        { item = 'gperf_papel', price = 0.10, stock = 60 },
    },
    sementes = {   -- horta e flores do campo (as nobres e as orquídeas continuam só com a florista)
        { item = 'flo_sem_milho', price = 0.50, stock = 20 }, { item = 'flo_sem_cenoura', price = 0.50, stock = 20 },
        { item = 'flo_sem_batata', price = 0.50, stock = 20 }, { item = 'flo_sem_beterraba', price = 0.50, stock = 20 },
        { item = 'flo_sem_feijao', price = 0.50, stock = 20 }, { item = 'flo_sem_aipo', price = 0.50, stock = 20 },
        { item = 'flo_sem_hortela', price = 0.60, stock = 20 }, { item = 'flo_sem_tabaco', price = 0.80, stock = 20 },
        { item = 'flo_sem_frutas', price = 1.20, stock = 20 }, { item = 'flo_sem_salvia', price = 0.60, stock = 20 },
        { item = 'flo_sem_tomilho', price = 0.60, stock = 20 }, { item = 'flo_sem_oregano', price = 0.60, stock = 20 },
        { item = 'flo_sem_hortela_selv', price = 0.60, stock = 20 }, { item = 'flo_sem_papoula', price = 2.00, stock = 20 },
        { item = 'flo_sem_sangue', price = 2.00, stock = 20 }, { item = 'flo_sem_cardeal', price = 2.20, stock = 20 },
        { item = 'flo_sem_margarida', price = 1.80, stock = 20 }, { item = 'flo_sem_dente', price = 1.00, stock = 20 },
        { item = 'flo_sem_tremoco', price = 2.40, stock = 20 },
    },
    utensilios = {
        { item = 'gcz_fogareiro', price = 6.00, stock = 5 },
    },
    -- 27/11: ervas da Flora (as mesmas que dá pra colher no mapa). Estoque baixo e um pouco
    -- mais caro que colher, pra colher continuar valendo a pena. staff revisa a lista.
    ervas = {
        { item = 'nat_yarrow', price = 0.30, stock = 10 }, { item = 'nat_wild_feverfew', price = 0.30, stock = 10 },
        { item = 'nat_wild_mint', price = 0.30, stock = 10 }, { item = 'nat_english_mace', price = 0.35, stock = 10 },
        { item = 'nat_red_sage', price = 0.35, stock = 10 }, { item = 'nat_creeping_thyme', price = 0.30, stock = 10 },
        { item = 'nat_oregano', price = 0.30, stock = 10 }, { item = 'nat_desert_sage', price = 0.30, stock = 8 },
        { item = 'nat_hummingbird_sage', price = 0.30, stock = 8 }, { item = 'nat_milkweed', price = 0.25, stock = 8 },
        { item = 'nat_saltbush', price = 0.25, stock = 8 }, { item = 'nat_burdock_root', price = 0.40, stock = 6 },
        { item = 'nat_wild_carrot', price = 0.30, stock = 8 }, { item = 'nat_common_bulrush', price = 0.25, stock = 8 },
        { item = 'gperf_raw_ervas', price = 0.35, stock = 10 }, { item = 'gperf_raw_hortela', price = 0.35, stock = 10 },
        { item = 'gperf_raw_lavanda', price = 0.45, stock = 8 },
    },
    -- 27/11: especiarias e temperos (Cozinha e Perfumaria)
    especiarias = {
        { item = 'gcz_tempero', price = 0.15, stock = 30 }, { item = 'gcz_sal', price = 0.05, stock = 60 },
        { item = 'gcz_anis', price = 0.30, stock = 12 }, { item = 'gcz_cardamomo', price = 0.35, stock = 12 },
        { item = 'gcz_hibisco', price = 0.30, stock = 12 }, { item = 'gcz_hortela', price = 0.10, stock = 20 },
        { item = 'gperf_raw_baunilha', price = 0.90, stock = 6 },
    },
    -- 27/11: bugigangas pra a staff escolher o que fica. Preço = ~1,6x o que o Antiquário paga
    -- (ninguém compra aqui pra revender lá com lucro).
    bugigangas = {
        { item = 'vel_piao', price = 0.50, stock = 8 }, { item = 'vel_ioio', price = 0.50, stock = 8 },
        { item = 'vel_estilingue', price = 0.50, stock = 8 }, { item = 'vel_soldadinho', price = 0.80, stock = 6 },
        { item = 'vel_cavalinho', price = 0.65, stock = 6 }, { item = 'vel_baralho', price = 0.65, stock = 10 },
        { item = 'vel_isqueiro', price = 0.80, stock = 8 }, { item = 'vel_pena_ganso', price = 0.50, stock = 10 },
        { item = 'vel_tinteiro', price = 0.65, stock = 8 }, { item = 'vel_xicara', price = 0.80, stock = 8 },
        { item = 'vel_bule', price = 0.65, stock = 6 }, { item = 'vel_vaso_planta', price = 0.50, stock = 8 },
        { item = 'vel_despertador', price = 1.00, stock = 5 }, { item = 'vel_chave_antiga', price = 1.30, stock = 5 },
        { item = 'gil_pente', price = 0.40, stock = 10 }, { item = 'gil_lenco', price = 0.35, stock = 10 },
        { item = 'gil_cigarreira', price = 0.50, stock = 6 }, { item = 'gil_caneta', price = 1.40, stock = 5 },
        { item = 'vel_escova_prata', price = 2.25, stock = 3 }, { item = 'vel_broche', price = 3.50, stock = 3 },
        { item = 'vel_castical', price = 3.50, stock = 3 }, { item = 'vel_pato_borracha', price = 1.50, stock = 5 },
        { item = 'vel_urso_pelucia', price = 2.50, stock = 4 },
    },
}
