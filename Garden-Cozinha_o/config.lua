Config = {}

-- ============================================================================
--  Garden Cozinha · Garden Studios
--  Fabricação de comidas e bebidas (sem minijogo: barra de progresso + animação).
--    • Estabelecimentos (restaurante, saloon, padaria, café): cardápio completo e fornadas grandes.
--    • Casas: fogareiro de casa e cozinhas de casa cadastradas. Só receitas simples, uma fornada por vez.
--    • REGRA ÚNICA DO Garden-CRAFT (fixa): o blueprint dura 7 dias · dias 1-3 ★★★ · 4-5 ★★ · 6-7 ★
--      e cada fornada rende o número de estrelas em porções (3 / 2 / 1).
--    • Peixes do Garden-Fishing e insumos do Garden-Moonshine servem como ingrediente.
--    • Nível de cozinheiro: cada prato dá experiência e libera receitas novas.
--    • Fornecedor (NPC) vende os ingredientes; equipe de estabelecimento paga menos.
--    • Despensa (baú) em cada estabelecimento.
-- ============================================================================

-- Idioma padrão: 'pt' = Português | 'en' = English (cada pessoa troca no botão PT/EN)
Config.Language = 'pt'

-- ----------------------------------------------------------------------------
-- Permissões
--   Painel /cozinha (cadastrar estabelecimentos, estações e fornecedores): grupos, ace ou jobs.
--   Estações de estabelecimento: dono, equipe, jobs do estabelecimento e os jobs abaixo.
--   Estações de casa e fogareiro: todo mundo.
-- ----------------------------------------------------------------------------
Config.AdminCommand = 'cozinha'
Config.AdminAce     = 'gardencozinha.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }
-- jobs que usam QUALQUER estabelecimento (servidor de teste). Tire o convidado num servidor de verdade.
Config.AllAccessJobs = { tester = 0, convidado = 0 }
Config.StaffCommand  = 'equipe'           -- dono do estabelecimento: contratar / demitir perto da estação
Config.XpCommand     = 'cozinha_xp'       -- admin/tester: /cozinha_xp [id] [xp] (negativo tira). Também no painel /cozinha › Cozinheiros

-- ----------------------------------------------------------------------------
-- Interação
-- ----------------------------------------------------------------------------
Config.Keys = {
    Cook = 0x8AAA0AD4, CookLabel = 'ALT',  -- cozinhar / ver (só sem Garden-UI; com Garden-UI o ALT abre o menu de opções)
    Alt  = 0x760A9C6F, AltLabel  = 'G',    -- despensa / recolher fogareiro
}
Config.InteractDist = 1.8
Config.MoneyType    = 'cash'
Config.MoneyLabel   = '$'
Config.ImagePath    = GardenImagePath or 'nui://rsg-inventory/html/images/'
Config.RegisterItems = true                 -- cria sozinho os itens que ainda não existem no rsg-core

-- ----------------------------------------------------------------------------
-- Casa x Estabelecimento (o foco da venda de comida é o estabelecimento)
-- ----------------------------------------------------------------------------
Config.Tiers = {
    casa = {
        label      = { pt = 'Casa', en = 'Home' },
        maxBatch   = 1,      -- fornadas por vez
        xpMult     = 0.5,    -- metade da experiência
    },
    estabelecimento = {
        label      = { pt = 'Estabelecimento', en = 'Establishment' },
        maxBatch   = 5,
        xpMult     = 1.0,
    },
}

-- Tempo de preparo: regra única do Garden-Craft (bebida 5 s · prato simples 7 s · prato caro 10 s, por fornada)

-- Garden-Craft: cada receita pede blueprint (a Central /craft › Cozinha liga/desliga por receita)
Config.UseBlueprints = true

Config.BurntItem = 'gcz_queimado'

-- ----------------------------------------------------------------------------
-- Nível de cozinheiro
-- ----------------------------------------------------------------------------
Config.Chef = {
    Levels = { 0, 120, 350, 800, 1600, 3000, 5200 },   -- XP para cada nível (1 a 7)
    Titles = {
        { pt = 'Ajudante de Cozinha', en = 'Kitchen Helper' },
        { pt = 'Cozinheiro', en = 'Cook' },
        { pt = 'Cozinheiro de Linha', en = 'Line Cook' },
        { pt = 'Sous-Chef', en = 'Sous-Chef' },
        { pt = 'Chef', en = 'Chef' },
        { pt = 'Chef de Cuisine', en = 'Chef de Cuisine' },
        { pt = 'Mestre-Cuca', en = 'Master Chef' },
    },
}

-- ----------------------------------------------------------------------------
-- Estações (equipamentos). O admin cadastra com a mira, pode usar o móvel que já
-- existe no mapa ou colocar um objeto.
-- ----------------------------------------------------------------------------
Config.StationTypes = {
    fogao   = { label = { pt = 'Fogão', en = 'Stove' },              icon = 'fire',  props = { 'p_stove04x', 'p_stove01x', 'p_stove07x' } },
    forno   = { label = { pt = 'Forno', en = 'Oven' },               icon = 'oven',  props = { 'p_breadoven01x', 'proc_dutchoven01x' } },
    preparo = { label = { pt = 'Bancada de Preparo', en = 'Prep Table' }, icon = 'knife', props = { 'p_cuttingboard01x', 'p_meatcuttingboard01x' } },
    bar     = { label = { pt = 'Balcão do Bar', en = 'Bar Counter' }, icon = 'glass', props = {} },
    -- cozinha de casa: faz fogão + forno + preparo, só receitas de casa
    casa    = { label = { pt = 'Cozinha de Casa', en = 'Home Kitchen' }, icon = 'home', props = { 'p_stove07x', 'p_stove04x' }, covers = { 'fogao', 'forno', 'preparo' }, home = true },
}

-- Fogareiro de casa: o jogador compra, usa o item e coloca dentro de casa.
Config.HomeStove = {
    Item     = 'gcz_fogareiro',
    Props    = { 'p_stove07x', 'p_stove04x', 'p_stove01x', '' },   -- '' = só o ponto (para casas que já têm fogão no mapa) · G troca
    MaxPerPlayer = 1,
    PickupKeepsItem = true,   -- recolher devolve o item
}

-- 04/12: Armário de cozinha (item de casa, igual ao fogareiro, mas SEM objeto: a pessoa só marca o ponto).
--   • Funciona como um baú: 100 kg e 30 espaços.
--   • A comida guardada lá dentro estraga mais devagar (DecayRate 40 = estraga a 40% da velocidade normal).
--   • O fogareiro / cozinha de casa puxa os ingredientes do armário da pessoa que estiver perto
--     (mesma casa, até LinkDist metros). Primeiro usa o que está na bolsa, depois o do armário.
--   • Recolher só com o armário vazio (devolve o item).
Config.Cabinet = {
    Item         = 'gcz_armario',
    Image        = 'gcz_armario.png',
    Label        = { pt = 'Armário de Cozinha', en = 'Kitchen Cupboard' },
    MaxWeight    = 100000,    -- 100 kg
    Slots        = 30,
    DecayRate    = 40,        -- % da velocidade normal de estragar (100 = normal · 40 = dura 2,5x mais)
    LinkDist     = 15.0,      -- metros entre o fogareiro/cozinha e o armário para puxar os ingredientes
    MaxPerPlayer = 2,
}

-- ============================================================================
-- 04/12: Móveis de cozinha da casa (cristaleira e geladeiras)
--   Item de casa: usa o item, mira o lugar e G troca o modelo (o último é só o ponto).
--   • Cristaleira: só aceita LOUÇA (lista abaixo em Config.Tools). Nada mais entra.
--   • Geladeira: o gelo é o motor. Põe gelo (ALT › Colocar gelo) e ela fica ligada.
--     Ligada, NADA lá dentro estraga. Acabou o gelo, volta a estragar de onde parou.
--   O fogareiro / cozinha de casa puxa ingredientes da geladeira e ferramentas da cristaleira
--   da mesma pessoa, na mesma casa, até Config.Cabinet.LinkDist metros.
-- ============================================================================
Config.Furniture = {
    cristaleira = {
        Item = 'gcz_cristaleira', Image = 'gcz_cristaleira.png', Price = 12.00,
        Label = { pt = 'Cristaleira', en = 'China Cabinet' },
        Desc  = { pt = 'Guarda só louça: panelas, pratos, copos, talheres e garrafas vazias. 90 espaços, sem limite de peso.',
                  en = 'Holds only kitchenware: pots, plates, glasses, cutlery and empty bottles. 90 slots, no weight limit.' },
        Props = { 'p_hutch03x', 'p_hutch04x', 'p_hutchwhite01x', '' },
        Slots = 90, MaxWeight = 10000000, MaxPerPlayer = 2, OnlyKitchenware = true,
    },
    geladeira_g = {
        Item = 'gcz_geladeira_g', Image = 'gcz_geladeira_g.png', Price = 18.00, Fridge = true,
        Label = { pt = 'Geladeira Grande', en = 'Large Icebox' },
        Desc  = { pt = 'Ponha gelo e ela fica ligada: nada lá dentro estraga. 25 espaços.',
                  en = 'Add ice and it runs: nothing inside spoils. 25 slots.' },
        Props = { 'p_icechestlrg01x', 'p_icebox02x', 'p_icebox01x', '' },
        Slots = 25, MaxWeight = 60000, MaxPerPlayer = 2,
    },
    geladeira_p = {
        Item = 'gcz_geladeira_p', Image = 'gcz_geladeira_g.png', Price = 11.00, Fridge = true,
        Label = { pt = 'Geladeira Pequena', en = 'Small Icebox' },
        Desc  = { pt = 'Ponha gelo e ela fica ligada: nada lá dentro estraga. 15 espaços.',
                  en = 'Add ice and it runs: nothing inside spoils. 15 slots.' },
        Props = { 'p_icebox01x', 'p_icebox02x', 'p_boxlrgice01x', '' },
        Slots = 15, MaxWeight = 35000, MaxPerPlayer = 2,
    },
}
-- gelo das geladeiras
Config.Fridge = {
    IceItem       = 'gcz_gelo',
    MinutesPerIce = 144,    -- 05/12: 10 gelos = 24 horas reais ligada (cada gelo = 2 h 24 min)
    MaxMinutes    = 10080,  -- 05/12: carga máxima de 7 dias reais (70 gelos)
    AddMax        = 70,     -- quantos gelos dá para pôr de uma vez (enche os 7 dias)
}

-- ============================================================================
-- 04/12: Ferramentas de cozinha (louça com USOS)
--   Enabled = false: as receitas ainda NÃO pedem ferramenta. Ligue quando os itens estiverem à venda.
--   Cada ferramenta tem usos (aparece no item). Zerou, quebra e some.
--   per = 'fornada' gasta 1 uso por fornada · per = 'porcao' gasta 1 uso por porção que sai.
--   A ferramenta sai da bolsa primeiro, depois da cristaleira (casa) ou da despensa (estabelecimento).
-- ============================================================================
Config.Tools = {
    Enabled = false,
    -- itens novos (o script cadastra sozinho). image = ícone provisório até chegar o definitivo
    Items = {
        coz_panela_ferro    = { uses = 10, weight = 1500, label = { pt = 'Panela de Ferro', en = 'Iron Pot' } },
        coz_panela_cobre    = { uses = 15, weight = 1300, label = { pt = 'Panela de Cobre', en = 'Copper Pot' } },
        coz_caldeirao       = { uses = 20, weight = 3000, label = { pt = 'Caldeirão', en = 'Cauldron' } },
        coz_frigideira      = { uses = 10, weight = 1200, label = { pt = 'Frigideira', en = 'Frying Pan' } },
        coz_assadeira       = { uses = 12, weight = 1000, label = { pt = 'Assadeira', en = 'Baking Tray' } },
        coz_forma_pao       = { uses = 12, weight = 800,  label = { pt = 'Forma de Pão', en = 'Bread Tin' } },
        coz_forma_bolo      = { uses = 12, weight = 700,  label = { pt = 'Forma de Bolo', en = 'Cake Tin' } },
        coz_chaleira        = { uses = 15, weight = 900,  label = { pt = 'Chaleira', en = 'Kettle' } },
        coz_cafeteira       = { uses = 15, weight = 900,  label = { pt = 'Cafeteira', en = 'Coffee Pot' } },
        coz_moedor_cafe     = { uses = 20, weight = 700,  label = { pt = 'Moedor de Café', en = 'Coffee Grinder' } },
        coz_prato_esmalte   = { uses = 5,  weight = 300,  label = { pt = 'Prato de Cerâmica', en = 'Ceramic Plate' } },
        coz_prato_porcelana = { uses = 4,  weight = 300,  label = { pt = 'Prato de Porcelana', en = 'Porcelain Plate' } },
        coz_travessa        = { uses = 8,  weight = 700,  label = { pt = 'Bandeja de Latão', en = 'Brass Tray' } },
        coz_tigela          = { uses = 5,  weight = 300,  label = { pt = 'Tigela Mesclada', en = 'Spongeware Bowl' } },
        coz_tigela_porcelana = { uses = 4, weight = 300,  label = { pt = 'Tigelas de Porcelana', en = 'Porcelain Bowls' } },
        coz_bacia           = { uses = 10, weight = 1200, label = { pt = 'Bacias de Massa', en = 'Mixing Bowls' } },
        coz_caneca_lata     = { uses = 6,  weight = 200,  label = { pt = 'Caneca Esmaltada', en = 'Enamel Mug' } },
        coz_caneca_ceramica = { uses = 6,  weight = 250,  label = { pt = 'Caneca de Cerâmica', en = 'Ceramic Mug' } },
        coz_copo_vidro      = { uses = 5,  weight = 200,  label = { pt = 'Copo de Vidro', en = 'Glass Tumbler' } },
        coz_copo_facetado   = { uses = 5,  weight = 200,  label = { pt = 'Copo Facetado', en = 'Faceted Glass' } },
        coz_garrafa_vazia   = { uses = 1,  weight = 300,  label = { pt = 'Garrafa Vazia', en = 'Empty Bottle' } },
        coz_jarra_cobre     = { uses = 10, weight = 900,  label = { pt = 'Jarra de Cobre', en = 'Copper Jug' } },
        coz_azeiteira       = { uses = 10, weight = 600,  label = { pt = 'Azeiteira', en = 'Oil Cruet' } },
        coz_talheres        = { uses = 10, weight = 200,  label = { pt = 'Talheres', en = 'Cutlery' } },
        coz_concha          = { uses = 15, weight = 250,  label = { pt = 'Concha', en = 'Ladle' }, image = 'coz_talheres.png' },
        coz_faca_cozinha    = { uses = 20, weight = 250,  label = { pt = 'Faca de Cozinha', en = 'Kitchen Knife' }, image = 'generic_skin_knife.png' },
        coz_tabua           = { uses = 20, weight = 800,  label = { pt = 'Tábua de Corte', en = 'Cutting Board' } },
        coz_rolo_massa      = { uses = 20, weight = 500,  label = { pt = 'Rolo de Massa', en = 'Rolling Pin' } },
        coz_pilao           = { uses = 20, weight = 1200, label = { pt = 'Pilão', en = 'Mortar & Pestle' } },
        coz_peneira         = { uses = 15, weight = 300,  label = { pt = 'Peneira', en = 'Sieve' } },
    },
    -- louça que já existe no jogo (velharias, álbum, coleta): também entra na cristaleira e serve de ferramenta
    Existing = {
        vel_xicara = 6, vel_bule = 15, vel_bule_ferro = 15, vel_jarra = 10, vel_talheres_prata = 15, vel_calice = 5, vel_balde_cobre = 20,
        cov_caneca_aduelas = 6,
    },
    -- prefixos aceitos inteiros (garrafas vazias do álbum: 1 uso cada)
    Prefixes = { grf_ = 1 },
    -- tipos de ferramenta: QUALQUER um destes serve (a pessoa escolhe o que tiver: panela, caldeirão, frigideira...)
    Kinds = {
        panela    = { label = { pt = 'Panela, Caldeirão ou Frigideira', en = 'Pot, Cauldron or Pan' },
                      items = { 'coz_panela_ferro', 'coz_panela_cobre', 'coz_caldeirao', 'coz_frigideira' } },
        assadeira = { label = { pt = 'Assadeira, Forma ou Panela de Ferro', en = 'Tray, Tin or Iron Pot' },
                      items = { 'coz_assadeira', 'coz_forma_pao', 'coz_forma_bolo', 'coz_panela_ferro', 'coz_caldeirao' } },
        chaleira  = { label = { pt = 'Chaleira, Cafeteira ou Bule', en = 'Kettle, Coffee Pot or Teapot' },
                      items = { 'coz_chaleira', 'coz_cafeteira', 'vel_bule', 'vel_bule_ferro', 'coz_panela_cobre' } },
        prato     = { label = { pt = 'Prato, Tigela ou Bandeja', en = 'Plate, Bowl or Tray' },
                      items = { 'coz_prato_esmalte', 'coz_prato_porcelana', 'coz_travessa', 'coz_tigela', 'coz_tigela_porcelana', 'coz_bacia' } },
        copo      = { label = { pt = 'Caneca, Xícara ou Copo', en = 'Mug, Cup or Glass' },
                      items = { 'coz_caneca_lata', 'coz_caneca_ceramica', 'coz_copo_vidro', 'coz_copo_facetado', 'cov_caneca_aduelas', 'vel_xicara', 'vel_calice' } },
        jarra     = { label = { pt = 'Jarra, Bacia ou Balde', en = 'Jug, Bowl or Bucket' },
                      items = { 'coz_jarra_cobre', 'vel_jarra', 'coz_bacia', 'coz_tigela', 'vel_balde_cobre' } },
        utensilio = { label = { pt = 'Faca, Tábua, Pilão ou Rolo', en = 'Knife, Board, Mortar or Pin' },
                      items = { 'coz_faca_cozinha', 'coz_tabua', 'coz_pilao', 'coz_rolo_massa', 'coz_peneira', 'coz_concha', 'coz_moedor_cafe', 'coz_talheres', 'coz_azeiteira', 'vel_talheres_prata' } },
        garrafa   = { label = { pt = 'Garrafa Vazia ou Copo', en = 'Empty Bottle or Glass' },
                      items = { 'coz_garrafa_vazia', 'coz_copo_vidro', 'coz_copo_facetado', 'vel_calice' }, prefixes = { 'grf_' } },
    },
    -- regra geral (a primeira que bater vale). station / cat vazios = qualquer um
    Rules = {
        { station = 'bar',                      need = { { 'garrafa', 'porcao' } } },
        { station = 'fogao',   cat = 'bebida',  need = { { 'chaleira', 'fornada' }, { 'copo', 'porcao' } } },
        { station = 'fogao',                    need = { { 'panela', 'fornada' }, { 'prato', 'porcao' } } },
        { station = 'forno',                    need = { { 'assadeira', 'fornada' }, { 'prato', 'porcao' } } },
        { station = 'preparo', cat = 'bebida',  need = { { 'jarra', 'fornada' }, { 'copo', 'porcao' } } },
        { station = 'preparo',                  need = { { 'utensilio', 'fornada' }, { 'prato', 'porcao' } } },
    },
    -- exceções por receita (troca a regra geral). Vazio: todas seguem a regra, então nada depende de uma peça só
    Recipe = {},
}

-- Tipos de estabelecimento (só muda o ícone e o nome padrão do blip)
Config.PlaceKinds = {
    restaurante = { label = { pt = 'Restaurante', en = 'Restaurant' }, blip = 'blip_shop_store' },
    saloon      = { label = { pt = 'Saloon', en = 'Saloon' },          blip = 'blip_saloon' },
    padaria     = { label = { pt = 'Padaria', en = 'Bakery' },         blip = 'blip_shop_store' },
    cafe        = { label = { pt = 'Café', en = 'Coffee House' },      blip = 'blip_shop_store' },
}
Config.PantrySlots  = 60
Config.PantryWeight = 400000

-- ----------------------------------------------------------------------------
-- Fornecedor (NPC cadastrado no painel). Equipe de estabelecimento paga menos.
-- ----------------------------------------------------------------------------
-- ----------------------------------------------------------------------------
--  Cardápio (placas) e caixa de venda dos estabelecimentos  ·  v1.1
--  O dono ou a equipe monta tudo no /equipe (perto de uma estação do lugar)
-- ----------------------------------------------------------------------------
Config.ManageDist = 40.0                         -- /equipe funciona até esta distância de uma estação do lugar
Config.Menu = {
    Slots = {                                    -- até 2 pontos de cardápio por estabelecimento
        { id = 'fora',   label = { pt = 'Placa do lado de fora', en = 'Outside sign' } },
        { id = 'balcao', label = { pt = 'Cardápio do balcão', en = 'Counter menu' } },
    },
    -- objetos (G troca na hora de colocar; '' = usar um objeto que já existe no mapa)
    Props = { 'p_chalksign01x', 'p_chalksign02x', 'p_chalksign03x', 'p_chalksign04x', 'p_chalksign05x', 'p_chalksign06x', 'p_chalksign07x',
        'p_menusign01x', 'p_menuboardnbx01x', 'p_chalkboard01x' },
    MaxItems = 40,
    MaxPrice = 100.0,
}
Config.Register = {
    Props     = { 'p_register01x', 'p_register', 'p_moneybox_open01x', 'p_p_strongbox01x', 'p_dis_strongboxsm01x' },
    Blip      = 'blip_shop_store',
    BlipName  = { pt = 'Balcão de comida', en = 'Food counter' },
    MaxLots   = 30,                              -- quantos lotes de comida cabem no caixa
    MaxPrice  = 100.0,
    StaffCollect = false,                        -- false = só o dono retira o dinheiro (se não tiver dono, a equipe retira)
}
-- Receitas exclusivas: no /cozinha você marca quais receitas cada estabelecimento faz.
-- Receita marcada em algum lugar só pode ser feita nos lugares onde está marcada.
-- Estabelecimento sem nenhuma marcada faz todas as que não são exclusivas de outro lugar.
Config.ExclusiveRecipes = true

-- cena da cozinha: câmera olhando para a comida que gira (local marcado no painel → Estações → Prévia 3D;
-- sem local, usa o ponto da estação + TopUp). Modelo de cada comida: Central de Fabricação → Cozinha → receita → Modelo 3D
Config.Scene = { Cam = true, Dist = 0.9, Height = 0.35, Look = 0.12, Fov = 42.0, Lift = 0.02, TopUp = 0.95, Spin = 18.0, Dummy = 'p_bottlejd01x',
    Light = { On = true, Up = 0.9, R = 255, G = 196, B = 130, Range = 2.2, Power = 6.0 } }

Config.Supplier = {
    Npc        = 'u_m_m_valgenstoreowner_01',
    NpcFallback = { 'a_m_m_valtownfolk_01', 'a_m_m_sdtownfolk_01' },
    Blip       = 'blip_shop_store',
    BlipName   = { pt = 'Fornecedor de Cozinha', en = 'Kitchen Supplier' },
    StaffDiscount = 0.20,     -- 20% de desconto para equipe de estabelecimento
    MaxBuy     = 50,          -- máximo por compra
}

-- ----------------------------------------------------------------------------
-- Ingredientes (vendidos no fornecedor). price = preço normal.
-- ----------------------------------------------------------------------------
Config.Ingredients = {
    -- mercearia
    gcz_farinha   = { label = { pt = 'Farinha de Trigo', en = 'Flour' },        image = 'gcz_farinha.png', price = 0.20, cat = 'mercearia' },
    gcz_acucar    = { label = { pt = 'Açúcar', en = 'Sugar' },                  image = 'gcz_acucar.png',      price = 0.15, cat = 'mercearia' },
    gcz_sal       = { label = { pt = 'Sal', en = 'Salt' },                      image = 'gcz_sal.png',  price = 0.05, cat = 'mercearia' },
    gcz_tempero   = { label = { pt = 'Tempero da Casa', en = 'House Seasoning' }, image = 'gcz_tempero.png',    price = 0.15, cat = 'mercearia' },
    gcz_fermento  = { label = { pt = 'Fermento', en = 'Yeast' },                image = 'gcz_fermento.png',   price = 0.10, cat = 'mercearia' },
    gcz_banha     = { label = { pt = 'Banha', en = 'Lard' },                    image = 'gcz_banha.png',        price = 0.15, cat = 'mercearia' },
    gcz_feijao    = { label = { pt = 'Feijão', en = 'Beans' },                  image = 'gcz_feijao.png', price = 0.20, cat = 'mercearia' },
    gcz_cafe_po   = { label = { pt = 'Café em Pó', en = 'Ground Coffee' },      image = 'gcz_cafe_po.png', price = 0.25, cat = 'mercearia' },
    gcz_chocolate = { label = { pt = 'Chocolate', en = 'Chocolate' },           image = 'gcz_chocolate.png',  price = 0.35, cat = 'mercearia' },
    gcz_hortela   = { label = { pt = 'Hortelã-pimenta', en = 'Peppermint' },    image = 'gcz_hortela.png',     price = 0.10, cat = 'mercearia' },
    gcz_mel       = { label = { pt = 'Mel', en = 'Honey' },                     image = 'gcz_mel.png',      price = 0.30, cat = 'mercearia' },
    gcz_agua      = { label = { pt = 'Água Fresca', en = 'Fresh Water' },       image = 'gcz_agua.png',                price = 0.05, cat = 'mercearia' },
    gcz_arroz = { label = { pt = 'Arroz', en = 'Rice' }, image = 'gcz_arroz.png', price = 0.20, cat = 'mercearia' },
    -- laticínios e ovos
    gcz_leite     = { label = { pt = 'Leite', en = 'Milk' },                    image = 'gcz_leite.png',            price = 0.20, cat = 'laticinios' },
    gcz_queijo    = { label = { pt = 'Queijo', en = 'Cheese' },                 image = 'gcz_queijo.png',   price = 0.40, cat = 'laticinios' },
    gcz_ovo       = { label = { pt = 'Ovo', en = 'Egg' },                       image = 'gcz_ovo.png',     price = 0.10, cat = 'laticinios' },
    -- hortifruti
    gcz_cenoura   = { label = { pt = 'Cenoura', en = 'Carrot' },                image = 'gcz_cenoura.png',         price = 0.10, cat = 'hortifruti' },
    gcz_aipo      = { label = { pt = 'Aipo', en = 'Celery' },                   image = 'gcz_aipo.png',         price = 0.10, cat = 'hortifruti' },
    gcz_beterraba = { label = { pt = 'Beterraba', en = 'Beet' },                image = 'gcz_beterraba.png',          price = 0.10, cat = 'hortifruti' },
    gcz_milho     = { label = { pt = 'Milho', en = 'Corn' },                    image = 'gcz_milho.png',           price = 0.10, cat = 'hortifruti' },
    gcz_maca      = { label = { pt = 'Maçã', en = 'Apple' },                    image = 'gcz_maca.png',          price = 0.10, cat = 'hortifruti' },
    gcz_pessego   = { label = { pt = 'Pêssego', en = 'Peach' },                 image = 'gcz_pessego.png',          price = 0.15, cat = 'hortifruti' },
    gcz_pera      = { label = { pt = 'Pera', en = 'Pear' },                     image = 'gcz_pera.png',           price = 0.15, cat = 'hortifruti' },
    gcz_frutas_vermelhas = { label = { pt = 'Frutas Vermelhas', en = 'Red Berries' }, image = 'gcz_frutas_vermelhas.png', price = 0.20, cat = 'hortifruti' },
    gcz_laranja = { label = { pt = 'Laranja', en = 'Orange' }, image = 'gcz_laranja.png', price = 1.00, cat = 'hortifruti' },
    gcz_banana = { label = { pt = 'Banana', en = 'Banana' }, image = 'gcz_banana.png', price = 0.15, cat = 'hortifruti' },
    gcz_uva = { label = { pt = 'Uvas', en = 'Grapes' }, image = 'gcz_uva.png', price = 0.20, cat = 'hortifruti' },
    gcz_batata = { label = { pt = 'Batata', en = 'Potato' }, image = 'gcz_batata.png', price = 0.10, cat = 'hortifruti' },
    -- açougue e peixaria
    gcz_carne_boi   = { label = { pt = 'Carne Bovina', en = 'Beef' },           image = 'gcz_carne_boi.png',    price = 0.60, cat = 'acougue' },
    gcz_carne_porco = { label = { pt = 'Carne Suína', en = 'Pork' },            image = 'gcz_carne_porco.png',   price = 0.50, cat = 'acougue' },
    gcz_frango      = { label = { pt = 'Frango', en = 'Chicken' },              image = 'gcz_frango.png',    price = 0.45, cat = 'acougue' },
    gcz_bacon       = { label = { pt = 'Bacon', en = 'Bacon' },              image = 'gcz_bacon.png', price = 0.35, cat = 'acougue' },
    gcz_peixe       = { label = { pt = 'Filé de Peixe', en = 'Fish Fillet' },   image = 'gcz_peixe.png', price = 0.40, cat = 'acougue' },
    gcz_caranguejo  = { label = { pt = 'Caranguejo', en = 'Crab Meat' },        image = 'gcz_caranguejo.png',    price = 0.70, cat = 'acougue' },
    gcz_lagosta = { label = { pt = 'Lagosta', en = 'Lobster' }, image = 'gcz_lagosta.png', price = 0.90, cat = 'acougue' },
    gcz_carne_veado = { label = { pt = 'Carne de Veado', en = 'Venison' }, image = 'gcz_carne_veado.png', price = 0.55, cat = 'acougue' },
    -- bar
    gcz_malte       = { label = { pt = 'Malte e Lúpulo', en = 'Malt & Hops' },  image = 'gcz_malte.png', price = 0.25, cat = 'bar' },
    gcz_whiskey     = { label = { pt = 'Garrafa de Whiskey', en = 'Whiskey Bottle' }, image = 'gcz_whiskey.png', price = 1.20, cat = 'bar' },
    gcz_rum         = { label = { pt = 'Garrafa de Rum', en = 'Rum Bottle' },   image = 'gcz_rum.png',      price = 1.20, cat = 'bar' },
    gcz_gin         = { label = { pt = 'Garrafa de Gin', en = 'Gin Bottle' },   image = 'gcz_gin.png',     price = 1.20, cat = 'bar' },
    gcz_conhaque    = { label = { pt = 'Garrafa de Conhaque', en = 'Brandy Bottle' }, image = 'gcz_conhaque.png',   price = 1.50, cat = 'bar' },
    gcz_gelo        = { label = { pt = 'Gelo', en = 'Ice' },                    image = 'gcz_gelo.png',      price = 0.10, cat = 'bar' },
    gcz_anis = { label = { pt = 'Anis Estrelado', en = 'Star Anise' }, image = 'gcz_anis.png', price = 1.00, cat = 'bar' },
    gcz_hibisco = { label = { pt = 'Hibisco Seco', en = 'Dried Hibiscus' }, image = 'gcz_hibisco.png', price = 1.00, cat = 'bar' },
    gcz_cardamomo = { label = { pt = 'Cardamomo Preto', en = 'Black Cardamom' }, image = 'gcz_cardamomo.png', price = 1.00, cat = 'bar' },
}
-- Ingredientes que dá para comer ou beber direto (efeito mínimo, só para o item não ficar parado).
-- O prato pronto continua valendo muito mais. Raw-edible ingredients (tiny effect).
Config.RawEat = {
    gcz_banana  = { anim = 'eat', hunger = 5, thirst = 2 },
    gcz_maca    = { anim = 'eat', hunger = 5, thirst = 2 },
    gcz_pera    = { anim = 'eat', hunger = 5, thirst = 2 },
    gcz_pessego = { anim = 'eat', hunger = 5, thirst = 2 },
    gcz_uva     = { anim = 'eat', hunger = 4, thirst = 3 },
    gcz_laranja = { anim = 'eat', hunger = 4, thirst = 4 },
    gcz_frutas_vermelhas = { anim = 'eat', hunger = 4, thirst = 2 },
    gcz_cenoura = { anim = 'eat', hunger = 4 },
    gcz_aipo    = { anim = 'eat', hunger = 3, thirst = 1 },
    gcz_beterraba = { anim = 'eat', hunger = 3 },
    gcz_milho   = { anim = 'eat', hunger = 3 },
    gcz_batata  = { anim = 'eat', hunger = 2 },
    gcz_hortela = { anim = 'eat', hunger = 1, stress = 2 },
    gcz_queijo  = { anim = 'eat', hunger = 6 },
    gcz_mel     = { anim = 'eat', hunger = 3, stamina = 3 },
    gcz_chocolate = { anim = 'eat', hunger = 3, stress = 3 },
    nat_egg_duck    = { anim = 'eat', hunger = 3 },
    nat_egg_goose   = { anim = 'eat', hunger = 3 },
    nat_egg_gator   = { anim = 'eat', hunger = 3 },
    nat_egg_loon    = { anim = 'eat', hunger = 3 },
    nat_egg_vulture = { anim = 'eat', hunger = 2, stress = -2 },
    gcz_agua    = { anim = 'drink', thirst = 15 },
    gcz_leite   = { anim = 'drink', thirst = 10, hunger = 3 },
    gcz_gin     = { anim = 'drink', thirst = 2, stress = 4, drunk = 1 },
    gcz_rum     = { anim = 'drink', thirst = 2, stress = 4, drunk = 1 },
    gcz_whiskey = { anim = 'drink', thirst = 2, stress = 4, drunk = 1 },
    gcz_conhaque = { anim = 'drink', thirst = 2, stress = 4, drunk = 1 },
}

Config.IngredientCats = {
    { id = 'mercearia',  label = { pt = 'Mercearia', en = 'Grocery' } },
    { id = 'laticinios', label = { pt = 'Leite e Ovos', en = 'Dairy & Eggs' } },
    { id = 'hortifruti', label = { pt = 'Hortifruti', en = 'Produce' } },
    { id = 'acougue',    label = { pt = 'Açougue e Peixaria', en = 'Butcher & Fish' } },
    { id = 'bar',        label = { pt = 'Bar', en = 'Bar' } },
    { id = 'utensilios', label = { pt = 'Utensílios', en = 'Tools' } },
}
-- outras coisas que o fornecedor vende
Config.SupplierExtra = {
    { item = 'gcz_fogareiro', price = 6.00, cat = 'utensilios' },
    { item = 'gcz_armario',   price = 8.00, cat = 'utensilios' },
    { item = 'flo_vaso_terra', price = 2.50, cat = 'utensilios' },   -- 04/12: vaso para a horta de casa (Garden-Floricultura)
    { item = 'gcz_cristaleira', price = 12.00, cat = 'utensilios' },   -- 04/12: só louça, 90 espaços
    { item = 'gcz_geladeira_g', price = 18.00, cat = 'utensilios' },   -- 04/12: gelo = motor, 25 espaços
    { item = 'gcz_geladeira_p', price = 11.00, cat = 'utensilios' },   -- 04/12: gelo = motor, 15 espaços
}

-- Grupos "qualquer um destes" (aceita itens de outros scripts Garden)
Config.Groups = {
    peixe   = { label = { pt = 'Peixe', en = 'Fish' }, items = { 'gcz_peixe',
        'a_c_fishbluegil_01_ms', 'a_c_fishbluegil_01_sm', 'a_c_fishbullheadcat_01_ms', 'a_c_fishbullheadcat_01_sm', 'a_c_fishchainpickerel_01_ms',
        'a_c_fishchainpickerel_01_sm', 'a_c_fishchannelcatfish_01_lg', 'a_c_fishchannelcatfish_01_xl', 'a_c_fishlakesturgeon_01_lg',
        'a_c_fishlargemouthbass_01_lg', 'a_c_fishlargemouthbass_01_ms', 'a_c_fishlongnosegar_01_lg', 'a_c_fishmuskie_01_lg', 'a_c_fishnorthernpike_01_lg',
        'a_c_fishperch_01_ms', 'a_c_fishperch_01_sm', 'a_c_fishrainbowtrout_01_lg', 'a_c_fishrainbowtrout_01_ms', 'a_c_fishredfinpickerel_01_ms',
        'a_c_fishredfinpickerel_01_sm', 'a_c_fishrockbass_01_ms', 'a_c_fishrockbass_01_sm', 'a_c_fishsalmonsockeye_01_lg', 'a_c_fishsalmonsockeye_01_ml',
        'a_c_fishsalmonsockeye_01_ms', 'a_c_fishsmallmouthbass_01_lg', 'a_c_fishsmallmouthbass_01_ms' } },
    acucar  = { label = { pt = 'Açúcar', en = 'Sugar' },   items = { 'gcz_acucar', 'gms_acucar' } },
    milho   = { label = { pt = 'Milho', en = 'Corn' },     items = { 'gcz_milho', 'gms_milho' } },
    maca    = { label = { pt = 'Maçã', en = 'Apple' },     items = { 'gcz_maca', 'gms_maca' } },
    pessego = { label = { pt = 'Pêssego', en = 'Peach' },  items = { 'gcz_pessego', 'gms_pessego' } },
    fermento = { label = { pt = 'Fermento', en = 'Yeast' }, items = { 'gcz_fermento', 'gms_levedura' } },
    frutas  = { label = { pt = 'Frutas Vermelhas', en = 'Red Berries' }, items = { 'gcz_frutas_vermelhas', 'nat_blackberry', 'nat_red_raspberry', 'nat_huckleberry', 'nat_black_currant', 'nat_golden_currant', 'nat_wintergreen' } },
    legume  = { label = { pt = 'Legume', en = 'Vegetable' }, items = { 'gcz_cenoura', 'gcz_aipo', 'gcz_beterraba', 'gcz_milho', 'nat_wild_carrot' } },
    carne   = { label = { pt = 'Carne', en = 'Meat' },     items = { 'gcz_carne_boi', 'gcz_carne_porco', 'gcz_frango', 'gcz_bacon' } },
    cogumelo = { label = { pt = 'Cogumelo', en = 'Mushroom' }, items = { 'nat_chanterelles', 'nat_parasol', 'nat_bay_bolete' } },
}

-- ----------------------------------------------------------------------------
-- Receitas
--   station   = fogao | forno | preparo | bar
--   tier      = 'casa' (casa e estabelecimento) | 'estabelecimento' (só estabelecimento)
--   level     = nível de cozinheiro necessário
--   steps     = etapas (cada uma soma tempo e troca a animação): cortar, mexer, fogo, temperar, forno, agitar, servir, montar
--   ing       = { item ou 'grupo:nome', quantidade } por fornada
--   item      = o prato: nome, imagem, peso, validade (decay em minutos, 0 = não estraga) e efeito ao consumir
--      use: anim = eat | stew | canned | drink | hotdrink   ·   hunger/thirst/stress/health/stamina (0–100)   ·   drunk = teor alcoólico
-- ----------------------------------------------------------------------------
Config.Recipes = {
    -- ================================================================== FOGÃO
    { id = 'ensopado', station = 'fogao', tier = 'casa', level = 1, cat = 'comida', xp = 10,
      label = { pt = 'Ensopado de Carne', en = 'Beef Stew' }, desc = { pt = 'Carne e legumes cozidos devagar. Esquenta a alma.', en = 'Slow-cooked beef and vegetables. Warms the soul.' },
      steps = { 'cortar', 'fogo', 'mexer' }, ing = { { 'gcz_carne_boi', 1 }, { 'grupo:legume', 2 }, { 'gcz_sal', 1 } },
      item = { name = 'gcz_ensopado', image = 'gcz_ensopado.png', weight = 300, decay = 240, use = { anim = 'stew', hunger = 45, thirst = 5, stress = 5 } } },
    { id = 'sopa', station = 'fogao', tier = 'casa', level = 1, cat = 'comida', xp = 8,
      label = { pt = 'Sopa de Legumes', en = 'Vegetable Soup' }, desc = { pt = 'Simples, honesta e quentinha.', en = 'Simple, honest and warm.' },
      steps = { 'cortar', 'mexer' }, ing = { { 'grupo:legume', 3 }, { 'gcz_agua', 1 }, { 'gcz_sal', 1 } },
      item = { name = 'gcz_sopa', image = 'gcz_sopa.png', weight = 300, decay = 240, use = { anim = 'stew', hunger = 30, thirst = 15, stress = 5 } } },
    { id = 'ovos_bacon', station = 'fogao', tier = 'casa', level = 1, cat = 'comida', xp = 8,
      label = { pt = 'Ovos com Bacon', en = 'Eggs & Bacon' }, desc = { pt = 'O café da manhã do fazendeiro.', en = "The farmer's breakfast." },
      steps = { 'fogo', 'montar' }, ing = { { 'gcz_ovo', 2 }, { 'gcz_bacon', 1 } },
      item = { name = 'gcz_ovos_bacon', image = 'gcz_ovos_bacon.png', weight = 200, decay = 180, use = { anim = 'eat', hunger = 35, stamina = 10 } } },
    { id = 'cafe', station = 'fogao', tier = 'casa', level = 1, cat = 'bebida', xp = 5,
      label = { pt = 'Café expresso', en = 'Brewed Coffee' }, desc = { pt = 'Forte, preto e passado no pano.', en = 'Strong, black, cloth-filtered.' },
      steps = { 'fogo', 'servir' }, ing = { { 'gcz_cafe_po', 1 }, { 'gcz_agua', 1 } },
      item = { name = 'gcz_cafe', image = 'gcz_cafe.png', weight = 150, decay = 90, use = { anim = 'hotdrink', thirst = 20, stamina = 30, stress = 5 } } },
    { id = 'cha', station = 'fogao', tier = 'casa', level = 1, cat = 'bebida', xp = 5,
      label = { pt = 'Chá Gelado de Pêssego', en = 'Mint Tea' }, desc = { pt = 'Acalma os nervos depois de um dia duro.', en = 'Calms the nerves after a hard day.' },
      steps = { 'fogo', 'servir' }, ing = { { 'gcz_hortela', 1 }, { 'gcz_agua', 1 } },
      item = { name = 'gcz_cha', image = 'gcz_cha.png', weight = 150, decay = 120, use = { anim = 'hotdrink', thirst = 25, stress = 20 } } },
    { id = 'chocolate_quente', station = 'fogao', tier = 'casa', level = 2, cat = 'bebida', xp = 8,
      label = { pt = 'Chocolate Quente', en = 'Hot Chocolate' }, desc = { pt = 'Doce, grosso e reconfortante.', en = 'Sweet, thick and comforting.' },
      steps = { 'fogo', 'mexer', 'servir' }, ing = { { 'gcz_chocolate', 1 }, { 'gcz_leite', 1 }, { 'grupo:acucar', 1 } },
      item = { name = 'gcz_chocolate_quente', image = 'gcz_chocolate_quente.png', weight = 150, decay = 90, use = { anim = 'hotdrink', thirst = 20, hunger = 10, stress = 15 } } },
    { id = 'bife_ervas', station = 'fogao', tier = 'estabelecimento', level = 2, cat = 'comida', xp = 16,
      label = { pt = 'Bife às Ervas', en = 'Herb Steak' }, desc = { pt = 'Bife selado na frigideira de ferro com ervas do campo.', en = 'Iron-skillet seared steak with field herbs.' },
      steps = { 'temperar', 'fogo', 'montar' }, ing = { { 'gcz_carne_boi', 2 }, { 'gcz_banha', 1 }, { 'gcz_tempero', 1 } },
      item = { name = 'gcz_bife_ervas', image = 'gcz_bife_ervas.png', weight = 350, decay = 180, use = { anim = 'eat', hunger = 60, health = 10 } } },
    { id = 'lombo', station = 'fogao', tier = 'estabelecimento', level = 2, cat = 'comida', xp = 16,
      label = { pt = 'Lombo de Porco ao Tomilho', en = 'Thyme Pork Loin' }, desc = { pt = 'Lombo dourado, suculento por dentro.', en = 'Golden loin, juicy inside.' },
      steps = { 'temperar', 'fogo', 'cortar' }, ing = { { 'gcz_carne_porco', 2 }, { 'gcz_banha', 1 }, { 'gcz_sal', 1 } },
      item = { name = 'gcz_lombo', image = 'gcz_lombo.png', weight = 350, decay = 180, use = { anim = 'eat', hunger = 55, health = 8 } } },
    { id = 'cha_hibisco', station = 'fogao', tier = 'casa', level = 1, cat = 'bebida', xp = 5,
      label = { pt = 'Chá de Hibisco', en = 'Hibiscus Tea' }, desc = { pt = '', en = '' },
      steps = { 'fogo', 'servir' }, ing = { { 'gcz_hibisco', 1 }, { 'gcz_agua', 1 }, { 'grupo:acucar', 1 } },
      item = { name = 'gcz_cha_hibisco', image = 'gcz_cha_hibisco.png', weight = 150, decay = 120, use = { anim = 'hotdrink', thirst = 25, stress = 15 } } },
    { id = 'cafe_cardamomo', station = 'fogao', tier = 'estabelecimento', level = 2, cat = 'bebida', xp = 8,
      label = { pt = 'Café com Cardamomo', en = 'Cardamom Coffee' }, desc = { pt = '', en = '' },
      steps = { 'fogo', 'temperar', 'servir' }, ing = { { 'gcz_cafe_po', 1 }, { 'gcz_cardamomo', 1 }, { 'gcz_agua', 1 } },
      item = { name = 'gcz_cafe_cardamomo', image = 'gcz_cafe_cardamomo.png', weight = 150, decay = 90, use = { anim = 'hotdrink', thirst = 20, stress = 10, stamina = 30 } } },
    { id = 'file_vinho', station = 'fogao', tier = 'estabelecimento', level = 5, cat = 'comida', xp = 28,
      label = { pt = 'Filé Mignon ao Molho de Vinho', en = 'Filet Mignon in Wine Sauce' }, desc = { pt = '', en = '' },
      steps = { 'temperar', 'fogo', 'montar' }, ing = { { 'gcz_carne_boi', 2 }, { 'gcz_vinho_tinto', 1 }, { 'gcz_tempero', 1 }, { 'gcz_banha', 1 } },
      item = { name = 'gcz_file_vinho', image = 'gcz_file_vinho.png', weight = 300, decay = 300, use = { anim = 'eat', hunger = 80, stress = 25 } } },
    { id = 'medalhoes_veado', station = 'fogao', tier = 'estabelecimento', level = 4, cat = 'comida', xp = 22,
      label = { pt = 'Medalhões de Veado', en = 'Venison Medallions' }, desc = { pt = '', en = '' },
      steps = { 'temperar', 'fogo', 'montar' }, ing = { { 'gcz_carne_veado', 2 }, { 'grupo:frutas', 1 }, { 'gcz_tempero', 1 } },
      item = { name = 'gcz_medalhoes_veado', image = 'gcz_medalhoes_veado.png', weight = 300, decay = 300, use = { anim = 'eat', hunger = 70, stress = 20 } } },
    { id = 'risoto', station = 'fogao', tier = 'estabelecimento', level = 4, cat = 'comida', xp = 22,
      label = { pt = 'Risoto de Cogumelos', en = 'Mushroom Risotto' }, desc = { pt = '', en = '' },
      steps = { 'fogo', 'mexer', 'temperar' }, ing = { { 'gcz_arroz', 2 }, { 'grupo:cogumelo', 2 }, { 'gcz_queijo', 1 }, { 'gcz_agua', 1 } },
      item = { name = 'gcz_risoto', image = 'gcz_risoto.png', weight = 250, decay = 300, use = { anim = 'eat', hunger = 55, stress = 15 } } },
    { id = 'ravioli', station = 'fogao', tier = 'estabelecimento', level = 5, cat = 'comida', xp = 26,
      label = { pt = 'Ravioli Recheado', en = 'Filled Ravioli' }, desc = { pt = '', en = '' },
      steps = { 'mexer', 'montar', 'fogo' }, ing = { { 'gcz_farinha', 2 }, { 'gcz_ovo', 2 }, { 'gcz_queijo', 1 }, { 'grupo:carne', 1 } },
      item = { name = 'gcz_ravioli', image = 'gcz_ravioli.png', weight = 250, decay = 300, use = { anim = 'eat', hunger = 60, stress = 20 } } },
    { id = 'omelete', station = 'fogao', tier = 'casa', level = 1, cat = 'comida', xp = 6,
      label = { pt = 'Omelete com Ervas', en = 'Herb Omelette' }, desc = { pt = '', en = '' },
      steps = { 'mexer', 'fogo' }, ing = { { 'gcz_ovo', 3 }, { 'gcz_queijo', 1 }, { 'gcz_sal', 1 } },
      item = { name = 'gcz_omelete', image = 'gcz_omelete.png', weight = 150, decay = 300, use = { anim = 'eat', hunger = 35 } } },
    { id = 'pure', station = 'fogao', tier = 'casa', level = 2, cat = 'comida', xp = 10,
      label = { pt = 'Purê de Batata', en = 'Mashed Potatoes' }, desc = { pt = '', en = '' },
      steps = { 'fogo', 'mexer', 'servir' }, ing = { { 'gcz_batata', 3 }, { 'gcz_leite', 1 }, { 'gcz_banha', 1 }, { 'gcz_sal', 1 } },
      item = { name = 'gcz_pure', image = 'gcz_pure.png', weight = 200, decay = 360, use = { anim = 'eat', hunger = 40, stress = 5 } } },
    { id = 'lagosta_grelhada', station = 'fogao', tier = 'estabelecimento', level = 5, cat = 'comida', xp = 28,
      label = { pt = 'Lagosta Grelhada', en = 'Grilled Lobster' }, desc = { pt = '', en = '' },
      steps = { 'temperar', 'fogo', 'montar' }, ing = { { 'gcz_lagosta', 1 }, { 'gcz_banha', 1 }, { 'gcz_sal', 1 }, { 'gcz_tempero', 1 } },
      item = { name = 'gcz_lagosta_grelhada', image = 'gcz_lagosta_grelhada.png', weight = 300, decay = 240, use = { anim = 'eat', hunger = 70, stress = 25 } } },
    { id = 'sonhos', station = 'fogao', tier = 'estabelecimento', level = 3, cat = 'sobremesa', xp = 16,
      label = { pt = 'Sonhos Recheados', en = 'Filled Doughnuts' }, desc = { pt = '', en = '' },
      steps = { 'mexer', 'fogo', 'montar' }, ing = { { 'gcz_farinha', 2 }, { 'gcz_ovo', 1 }, { 'gcz_leite', 1 }, { 'grupo:acucar', 1 }, { 'grupo:fermento', 1 } },
      item = { name = 'gcz_sonhos', image = 'gcz_sonhos.png', weight = 100, decay = 600, use = { anim = 'eat', hunger = 20, stress = 15 } } },

    -- ================================================================== FORNO
    { id = 'pao', station = 'forno', tier = 'casa', level = 1, cat = 'comida', xp = 8,
      label = { pt = 'Pão Francês', en = 'Homemade Bread' }, desc = { pt = 'Casca crocante e miolo macio.', en = 'Crusty outside, soft inside.' },
      steps = { 'mexer', 'forno' }, ing = { { 'gcz_farinha', 2 }, { 'grupo:fermento', 1 }, { 'gcz_agua', 1 } },
      item = { name = 'gcz_pao', image = 'gcz_pao.png', weight = 100, decay = 600, use = { anim = 'eat', hunger = 20 } } },
    { id = 'biscoitos', station = 'forno', tier = 'estabelecimento', level = 2, cat = 'sobremesa', xp = 12,
      label = { pt = 'Biscoitos Amanteigados', en = 'Butter Biscuits' }, desc = { pt = 'Caixinha de biscoitos para o chá da tarde.', en = 'A box of biscuits for afternoon tea.' },
      steps = { 'mexer', 'montar', 'forno' }, ing = { { 'gcz_farinha', 2 }, { 'gcz_banha', 1 }, { 'grupo:acucar', 1 }, { 'gcz_ovo', 1 } },
      item = { name = 'gcz_biscoitos', image = 'gcz_biscoitos.png', weight = 100, decay = 900, use = { anim = 'eat', hunger = 15, stress = 10 } } },
    { id = 'torta_pessego', station = 'forno', tier = 'estabelecimento', level = 3, cat = 'sobremesa', xp = 18,
      label = { pt = 'Torta de Pêssego', en = 'Peach Pie' }, desc = { pt = 'Torta de vovó, esfriando na janela.', en = "Grandma's pie, cooling on the windowsill." },
      steps = { 'cortar', 'mexer', 'montar', 'forno' }, ing = { { 'grupo:pessego', 2 }, { 'gcz_farinha', 2 }, { 'grupo:acucar', 1 }, { 'gcz_banha', 1 } },
      item = { name = 'gcz_torta_pessego', image = 'gcz_torta_pessego.png', weight = 200, decay = 480, use = { anim = 'eat', hunger = 30, stress = 15 } } },
    { id = 'torta_maca', station = 'forno', tier = 'estabelecimento', level = 3, cat = 'sobremesa', xp = 18,
      label = { pt = 'Torta de Maçã', en = 'Apple Pie' }, desc = { pt = 'Canela, maçã e massa folhada.', en = 'Apple, spice and flaky crust.' },
      steps = { 'cortar', 'mexer', 'montar', 'forno' }, ing = { { 'grupo:maca', 2 }, { 'gcz_farinha', 2 }, { 'grupo:acucar', 1 }, { 'gcz_banha', 1 } },
      item = { name = 'gcz_torta_maca', image = 'gcz_torta_maca.png', weight = 200, decay = 480, use = { anim = 'eat', hunger = 30, stress = 15 } } },
    { id = 'bolo_chocolate', station = 'forno', tier = 'estabelecimento', level = 4, cat = 'sobremesa', xp = 24,
      label = { pt = 'Bolo de Chocolate', en = 'Chocolate Cake' }, desc = { pt = 'Bolo de festa, coberto de chocolate.', en = 'Party cake covered in chocolate.' },
      steps = { 'mexer', 'temperar', 'forno', 'montar' }, ing = { { 'gcz_chocolate', 2 }, { 'gcz_farinha', 2 }, { 'gcz_ovo', 2 }, { 'grupo:acucar', 1 }, { 'gcz_leite', 1 } },
      item = { name = 'gcz_bolo_chocolate', image = 'gcz_bolo_chocolate.png', weight = 200, decay = 480, use = { anim = 'eat', hunger = 25, stress = 25 } } },
    { id = 'pudim', station = 'forno', tier = 'casa', level = 2, cat = 'sobremesa', xp = 12,
      label = { pt = 'Pudim', en = 'Custard Pudding' }, desc = { pt = '', en = '' },
      steps = { 'mexer', 'forno' }, ing = { { 'gcz_ovo', 2 }, { 'gcz_leite', 1 }, { 'grupo:acucar', 1 } },
      item = { name = 'gcz_pudim', image = 'gcz_pudim.png', weight = 150, decay = 480, use = { anim = 'eat', hunger = 22, stress = 15 } } },
    { id = 'merengue', station = 'forno', tier = 'casa', level = 2, cat = 'sobremesa', xp = 10,
      label = { pt = 'Merengue', en = 'Meringue' }, desc = { pt = '', en = '' },
      steps = { 'mexer', 'forno' }, ing = { { 'gcz_ovo', 2 }, { 'grupo:acucar', 2 } },
      item = { name = 'gcz_merengue', image = 'gcz_merengue.png', weight = 50, decay = 900, use = { anim = 'eat', hunger = 8, stress = 10 } } },

    -- ================================================================== PREPARO
    { id = 'sanduiche', station = 'preparo', tier = 'casa', level = 1, cat = 'comida', xp = 6,
      label = { pt = 'Sanduíche de Carne', en = 'Meat Sandwich' }, desc = { pt = 'Pão, carne fria e queijo. Pronto em um minuto.', en = 'Bread, cold meat and cheese. Ready in a minute.' },
      steps = { 'cortar', 'montar' }, ing = { { 'gcz_pao', 1 }, { 'grupo:carne', 1 }, { 'gcz_queijo', 1 } },
      item = { name = 'gcz_sanduiche', image = 'gcz_sanduiche.png', weight = 150, decay = 240, use = { anim = 'eat', hunger = 35 } } },
    { id = 'salada_frutas', station = 'preparo', tier = 'casa', level = 1, cat = 'sobremesa', xp = 6,
      label = { pt = 'Salada de Frutas', en = 'Fruit Salad' }, desc = { pt = 'Fresca e colorida.', en = 'Fresh and colorful.' },
      steps = { 'cortar', 'montar' }, ing = { { 'grupo:maca', 1 }, { 'gcz_pera', 1 }, { 'grupo:frutas', 1 } },
      item = { name = 'gcz_salada_frutas', image = 'gcz_salada_frutas.png', weight = 150, decay = 180, use = { anim = 'canned', hunger = 18, thirst = 15, stress = 5 } } },
    { id = 'suco', station = 'preparo', tier = 'casa', level = 1, cat = 'bebida', xp = 5,
      label = { pt = 'Suco de Frutas Vermelhas', en = 'Red Berry Juice' }, desc = { pt = 'Espremido na hora.', en = 'Freshly squeezed.' },
      steps = { 'cortar', 'servir' }, ing = { { 'grupo:frutas', 2 }, { 'gcz_agua', 1 }, { 'grupo:acucar', 1 } },
      item = { name = 'gcz_suco', image = 'gcz_suco.png', weight = 150, decay = 180, use = { anim = 'drink', thirst = 40, stamina = 5 } } },
    { id = 'tabua_queijos', station = 'preparo', tier = 'estabelecimento', level = 3, cat = 'comida', xp = 14,
      label = { pt = 'Tábua de Queijos e Frutas', en = 'Cheese & Fruit Board' }, desc = { pt = 'Para dividir na mesa com os amigos.', en = 'For sharing at the table with friends.' },
      steps = { 'cortar', 'montar', 'temperar' }, ing = { { 'gcz_queijo', 2 }, { 'gcz_pera', 1 }, { 'grupo:frutas', 1 }, { 'gcz_pao', 1 } },
      item = { name = 'gcz_tabua_queijos', image = 'gcz_tabua_queijos.png', weight = 250, decay = 240, use = { anim = 'eat', hunger = 35, stress = 15 } } },
    { id = 'vitamina_banana', station = 'preparo', tier = 'casa', level = 1, cat = 'bebida', xp = 5,
      label = { pt = 'Vitamina de Banana', en = 'Banana Smoothie' }, desc = { pt = '', en = '' },
      steps = { 'cortar', 'mexer', 'servir' }, ing = { { 'gcz_banana', 2 }, { 'gcz_leite', 1 }, { 'grupo:acucar', 1 } },
      item = { name = 'gcz_vitamina_banana', image = 'gcz_vitamina_banana.png', weight = 150, decay = 180, use = { anim = 'drink', hunger = 10, thirst = 30, stamina = 10 } } },
    { id = 'suco_laranja', station = 'preparo', tier = 'casa', level = 1, cat = 'bebida', xp = 5,
      label = { pt = 'Suco de Laranja', en = 'Orange Juice' }, desc = { pt = '', en = '' },
      steps = { 'cortar', 'servir' }, ing = { { 'gcz_laranja', 3 }, { 'gcz_agua', 1 } },
      item = { name = 'gcz_suco_laranja', image = 'gcz_suco_laranja.png', weight = 150, decay = 180, use = { anim = 'drink', thirst = 40, stamina = 5 } } },
    { id = 'salada_beterraba', station = 'preparo', tier = 'casa', level = 1, cat = 'comida', xp = 6,
      label = { pt = 'Salada de Beterraba e Batata', en = 'Beet and Potato Salad' }, desc = { pt = '', en = '' },
      steps = { 'cortar', 'temperar', 'montar' }, ing = { { 'gcz_beterraba', 1 }, { 'gcz_batata', 2 }, { 'gcz_sal', 1 } },
      item = { name = 'gcz_salada_beterraba', image = 'gcz_salada_beterraba.png', weight = 200, decay = 240, use = { anim = 'eat', hunger = 30 } } },

    -- ================================================================== BAR
    { id = 'cerveja', station = 'bar', tier = 'estabelecimento', level = 1, cat = 'bebida', xp = 8,
      label = { pt = 'Cerveja Gelada', en = 'Cold Beer' }, desc = { pt = 'Tirada no barril, com colarinho.', en = 'Drawn from the barrel, with a good head.' },
      steps = { 'servir' }, ing = { { 'gcz_malte', 1 }, { 'gcz_agua', 1 }, { 'gcz_gelo', 1 } },
      item = { name = 'gcz_cerveja', image = 'gcz_cerveja.png', weight = 200, decay = 0, use = { anim = 'drink', thirst = 25, stress = 10, drunk = 1 } } },
    { id = 'whiskey_mel', station = 'bar', tier = 'estabelecimento', level = 2, cat = 'bebida', xp = 12,
      label = { pt = 'Whiskey com Mel', en = 'Honey Whiskey' }, desc = { pt = 'Desce quente e doce.', en = 'Goes down warm and sweet.' },
      steps = { 'servir', 'mexer' }, ing = { { 'gcz_whiskey', 1 }, { 'gcz_mel', 1 }, { 'gcz_gelo', 1 } },
      item = { name = 'gcz_whiskey_mel', image = 'gcz_whiskey_mel.png', weight = 150, decay = 0, use = { anim = 'drink', thirst = 10, stress = 20, drunk = 2 } } },
    { id = 'gin_hortela', station = 'bar', tier = 'estabelecimento', level = 3, cat = 'bebida', xp = 16,
      label = { pt = 'Gin com Hortelã', en = 'Mint Gin' }, desc = { pt = 'O drinque elegante de Saint Denis.', en = 'The elegant drink of Saint Denis.' },
      steps = { 'temperar', 'agitar', 'servir' }, ing = { { 'gcz_gin', 1 }, { 'gcz_hortela', 1 }, { 'gcz_gelo', 1 } },
      item = { name = 'gcz_gin_hortela', image = 'gcz_gin_hortela.png', weight = 150, decay = 0, use = { anim = 'drink', thirst = 15, stress = 25, drunk = 2 } } },
    { id = 'vinho_tinto', station = 'bar', tier = 'estabelecimento', level = 3, cat = 'bebida', xp = 16,
      label = { pt = 'Vinho Tinto', en = 'Red Wine' }, desc = { pt = '', en = '' },
      steps = { 'cortar', 'mexer', 'servir' }, ing = { { 'gcz_uva', 4 }, { 'grupo:acucar', 1 }, { 'grupo:fermento', 1 } },
      item = { name = 'gcz_vinho_tinto', image = 'gcz_vinho_tinto.png', weight = 200, decay = 0, use = { anim = 'drink', thirst = 15, stress = 20, drunk = 2 } } },
    -- receitas da casa com o ingrediente do receptador (Garden-Ilegal). poison = quem consome passa mal e
    -- precisa do médico em 3 minutos (Garden-CentralMedica). Nada no nome nem na descrição entrega.
    { id = 'frisante', station = 'bar', tier = 'estabelecimento', level = 6, cat = 'bebida', xp = 45,
      label = { pt = 'Vinho Frisante Reserva', en = 'Reserve Sparkling Wine' }, desc = { pt = 'Safra especial da casa, servida bem gelada.', en = 'The house special vintage, served well chilled.' },
      steps = { 'cortar', 'mexer', 'agitar', 'servir' }, ing = { { 'gcz_uva', 6 }, { 'grupo:acucar', 2 }, { 'grupo:fermento', 1 }, { 'gcz_gelo', 1 }, { 'gil_extrato', 1 } },
      item = { name = 'gcz_frisante', image = 'gcz_vinho_tinto.png', weight = 200, decay = 0, use = { anim = 'drink', thirst = 15, stress = 20, drunk = 1, poison = true } } },
    { id = 'tartelete', station = 'forno', tier = 'estabelecimento', level = 6, cat = 'sobremesa', xp = 45,
      label = { pt = 'Tartelete de Amêndoas', en = 'Almond Tartlet' }, desc = { pt = 'Massa fina, creme dourado e um perfume de amêndoas.', en = 'Thin crust, golden cream and a scent of almonds.' },
      steps = { 'mexer', 'montar', 'forno' }, ing = { { 'gcz_farinha', 2 }, { 'gcz_ovo', 2 }, { 'gcz_leite', 1 }, { 'grupo:acucar', 2 }, { 'gcz_mel', 1 }, { 'gil_extrato', 1 } },
      item = { name = 'gcz_tartelete', image = 'gcz_torta_pessego.png', weight = 150, decay = 600, use = { anim = 'eat', hunger = 25, stress = 15, poison = true } } },
    { id = 'licor_anis', station = 'bar', tier = 'estabelecimento', level = 3, cat = 'bebida', xp = 16,
      label = { pt = 'Licor de Anis', en = 'Anise Liqueur' }, desc = { pt = '', en = '' },
      steps = { 'temperar', 'agitar', 'servir' }, ing = { { 'gcz_rum', 1 }, { 'gcz_anis', 1 }, { 'grupo:acucar', 1 } },
      item = { name = 'gcz_licor_anis', image = 'gcz_licor_anis.png', weight = 150, decay = 0, use = { anim = 'drink', thirst = 10, stress = 20, drunk = 2 } } },
}

-- Animação do personagem em cada etapa (se não existir no jogo, é ignorada)
Config.StepAnims = {
    cortar   = { dict = 'amb_camp@prop_camp_foodprep@working@carrot_chop@male_b@base', name = 'base' },
    montar   = { dict = 'amb_camp@prop_camp_foodprep@working@potato_chop@male_b@base', name = 'base' },
    mexer    = { dict = 'amb_camp@prop_camp_cauldron_stir@male_a@idle_a', name = 'idle_a' },
    fogo     = { dict = 'amb_camp@prop_camp_cauldron_stir@male_a@idle_b', name = 'idle_b' },
    temperar = { dict = 'amb_camp@prop_camp_cauldron_stir@male_a@idle_c', name = 'idle_c' },
    forno    = { dict = 'amb_camp@prop_camp_cauldron_stir@male_a@idle_d', name = 'idle_d' },
    agitar   = { scenario = 'WORLD_HUMAN_BARTENDER_CLEAN_GLASS' },
    servir   = { scenario = 'WORLD_HUMAN_BARTENDER_CLEAN_GLASS' },
}

-- Embriaguez (bebidas com drunk)
Config.Drunk = {
    PerLevel = 90,        -- segundos de efeito por ponto
    Max      = 8,         -- pontos máximos
    Shake    = 'DRUNK_SHAKE',
}
