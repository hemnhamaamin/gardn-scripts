-- ============================================================================
--  Garden-Validade · validade de TODOS os itens (anti-acúmulo)
--  Funciona sozinho: lê todos os itens do rsg-core (inclusive os que os scripts
--  criam na hora) e ajusta a validade de cada um pela categoria.
--  Validade conta a partir de quando o item nasce, inclusive com o jogador offline
--  (rsg-inventory: ItemsDecayWhileOffline = true). Venceu = some do inventário.
--  Máximo absoluto: 7 dias. Tempos em HORAS.
--
--  REGRA (22/11/2026): só vence o que faz sentido vencer (comida, bebida, remédio,
--  erva, flor, isca viva, ração, parte de animal). Dinheiro, documento, chave, metal,
--  pedra, joia, ferramenta, roupa, papel, móvel e colecionável NÃO vencem.
-- ============================================================================
Config = {}
Config.Language = 'pt'          -- 'pt' | 'en'
Config.MaxHours = 168           -- 7 dias: nenhum item passa disso

-- Validade por categoria (horas). false = não vence (só para os protegidos)
Config.Hours = {
    comida     = 48,    -- comida pronta, carne, peixe, fruta, legume, ovo
    despensa   = 168,   -- o que dura na despensa: sal, açúcar, farinha, arroz, feijão, mel, enlatados (7 dias)
    gelo       = 12,    -- gelo derrete
    bebida     = 48,    -- água, café, leite, suco
    alcool     = 120,   -- cerveja, vinho, drinques e garrafas (5 dias)
    remedio    = 120,   -- tônicos, remédios, bandagens, soros (5 dias)
    erva       = 72,    -- ervas, flores, cogumelos e plantas colhidas, buquês (3 dias)
    semente    = 168,   -- sementes e adubo (7 dias)
    racao      = 168,   -- ração, feno, alpiste (7 dias)
    isca       = 72,    -- isca viva: minhoca, grilo, lagostim (3 dias)
    animal     = 96,    -- peles cruas, esterco, partes de animal (4 dias)
    arma       = 168,   -- TODAS as armas (7 dias) · regra de economia: para não vencer, troque por false
    municao    = 168,   -- munição (7 dias) · regra de economia: para não vencer, troque por false
    material   = false, -- madeira, metal, minério, tecido, corda, vidro: não vence
    ferramenta = false, -- kits, pás, varas, lanternas, câmeras: não vence
    valor      = false, -- relógio, joias, roupas, charuto: não vence
    papel      = false, -- cartas, livros, post-it, cartaz, notas: não vence
    duravel    = false, -- colecionáveis, móveis, velharias, peças: não vence
    outros     = false, -- o que não se encaixar em nada: não vence (melhor sobrar do que sumir)
    protegido  = false, -- documentos, chaves e dinheiro: NÃO vencem (ver Config.Protect)
}

-- Itens que NÃO vencem (quebraria o sistema se sumissem). Nome exato ou padrão Lua.
-- Para fazer vencer também, é só tirar daqui.
Config.Protect = {
    '^passaporte', '^caderneta$', '^id_card$', '^talao_cheques$', '^bloco_notas$',
    '^chave', '_chave', '^key$', '_key$', '^key_', '_key_',   -- ('key$' sozinho pegava 'whiskey')
    '^money', 'moneyclip', 'money_clip$', '^dollar$', '^cent$', '^blood_dollar$', '^blood_cent$', '^goldbar', '^gold_bar',
}

-- Regras por nome (padrão Lua), na ordem: a PRIMEIRA que casar vale. Vêm antes das palavras.
-- É aqui que se acerta um script inteiro pelo prefixo dos itens dele.
Config.Rules = {
    -- colecionáveis e álbuns
    { '^selo_', 'duravel' }, { '^moeda_', 'duravel' }, { '^carta_', 'duravel' }, { '^garden_moedas_', 'duravel' }, { '^garden_selos_', 'duravel' }, { '^garden_cartas_', 'duravel' },
    -- joias, pedras e telas
    { '^joia_', 'duravel' }, { '^gema_', 'duravel' }, { '^bruto_', 'duravel' }, { '^talisma_', 'duravel' }, { '^garden_tela_', 'duravel' },
    -- imóveis, chaves, rádio/telefone, reciclagem e velharias
    { '^imv_', 'duravel' }, { '^gch_', 'duravel' }, { '^grd_', 'duravel' }, { '^rec_', 'duravel' }, { '^vel_', 'duravel' }, { '^vasc_', 'duravel' },
    -- perfumaria: frascos, álcool e o perfume pronto duram; matéria-prima (flores, resinas) é erva
    { '^gperf_raw_', 'erva' }, { '^gperf_', 'duravel' },
    -- naturalista: ovos são comida, o resto é planta colhida
    { '^nat_egg_', 'comida' }, { '^nat_', 'erva' },
    -- floricultura: sementes e adubo duram 7 dias; vaso vazio e ferramentas não vencem; flores são erva
    { '^flo_sem_', 'semente' }, { '^flo_adubo', 'semente' }, { '^flo_vaso_terra$', 'duravel' }, { '^flo_regador$', 'duravel' }, { '^flo_rastelo$', 'duravel' },
    { '^flo_fita$', 'duravel' }, { '^flo_papel$', 'duravel' }, { '^flo_', 'erva' },
    -- pesca: isca viva vence; isca artificial não
    { '^p_baitcricket', 'isca' }, { '^p_baitworm', 'isca' }, { '^p_crawdad', 'isca' }, { '^p_finis', 'duravel' }, { '^p_lgoc_', 'duravel' },
    -- enlatados
    { '_can$', 'despensa' },
    -- camarim (roupas, tecidos, aviamentos)
    { '^cam_', 'duravel' },
    { '^coz_', 'duravel' },   -- 04/12: louça de cozinha (Garden-Cozinha)
}

-- Forçar uma categoria ou horas para um item específico: [nome] = 'categoria' | horas | false
Config.Override = {
    -- cozinha: o que as palavras não pegavam
    gcz_aipo = 'comida', gcz_banha = 'comida', gcz_beterraba = 'comida', gcz_lombo = 'comida', gcz_merengue = 'comida', gcz_ravioli = 'comida', gcz_sonhos = 'comida', gcz_tartelete = 'comida',
    gcz_omelete = 'comida', gcz_risoto = 'comida', gcz_file_vinho = 'comida', gcz_hortela = 'comida', gcz_malte = 'despensa',
    gcz_sal = 'despensa', gcz_acucar = 'despensa', gcz_farinha = 'despensa', gcz_arroz = 'despensa', gcz_feijao = 'despensa', gcz_mel = 'despensa', gcz_cafe_po = 'despensa',
    gcz_tempero = 'despensa', gcz_fermento = 'despensa', gcz_cardamomo = 'despensa', gcz_anis = 'despensa', gcz_hibisco = 'despensa', gcz_chocolate = 'despensa',
    gcz_gelo = 'gelo', gcz_whiskey = 'alcool', gcz_fogareiro = 'duravel', gcz_armario = 'duravel', gcz_cristaleira = 'duravel', gcz_geladeira_g = 'duravel', gcz_geladeira_p = 'duravel',
    -- ração e trato dos bichos
    cur_feno = 'racao', cur_racao = 'racao', gco_racao_pombo = 'racao', gp_alpiste = 'racao', gp_racao = 'racao', horsemeal = 'racao',
    gp_petisco = 'comida', gp_trufa = 'comida', horse_apple = 'comida', horse_carrot = 'comida',
    cur_esterco = 'animal', cur_balde_agua = 'bebida',
    -- coisas que duram (as palavras jogavam em comida, erva, animal ou remédio)
    cur_pena = 'duravel', feather = 'duravel', gp_pena = 'duravel', garden_pena_tinta = 'duravel', gp_osso = 'duravel', gp_agua = 'duravel',
    gil_dente_ouro = 'duravel', gil_dente_prata = 'duravel', garden_espelho = 'duravel', bestiario_flora = 'duravel', pagina_herbario = 'duravel',
    scent_blocker = 'remedio', valerian_root = 'erva', col_cogumelo_alto = 'erva',
    -- ilegal
    gil_trapo = 48,          -- trapo com álcool: evapora
    gil_extrato = 'remedio', gil_tonico_negro = 'remedio',
    garden_kit_medico = 'remedio',
    pocket_watch = 'valor',
    camera_foto  = 'ferramenta',
    album_fotos  = 'papel',
    handcuffs    = 'ferramenta',
    canteen0     = 'ferramenta', canteen25 = 'ferramenta', canteen50 = 'ferramenta', canteen75 = 'ferramenta', canteen100 = 'ferramenta',
    cheque       = 168,          -- cheque tem prazo para descontar
    nota_fiscal  = 'papel',
    cartaz       = 'papel',
    combustivel_portship = 'material',
    fezes_animal = 'animal',
    animal_heart = 'animal',
    small_pelt   = 'animal',
    reptile_skin = 'animal',
    haysnack     = 'racao',
    firstaid     = 'remedio',
    gunsmith     = 'ferramenta',
    horse_stimulant = 'remedio',
    special_horse_reviver_crafted = 'remedio',
    p_finisdfishlure01x = 'ferramenta', p_finisdfishlurelegendary01x = 'ferramenta',
}

-- Palavras para descobrir a categoria (procura no nome, no rótulo e na imagem do item).
-- Cada palavra casa com o COMEÇO de uma palavra do item ('whisk' pega 'whiskey').
-- Palavras de até 3 letras e as que terminam com $ só casam inteiras ('gin' não pega 'ginseng').
Config.Words = {
    alcool   = { 'beer', 'cerveja', 'whisk', 'wine', 'vinho', 'moonshine', 'rum', 'gin', 'brandy', 'conhaque', 'licor', 'absint', 'tequila', 'bourbon', 'cachaça', 'cachaca', 'aguardente', 'champagne', 'champanhe' },
    bebida   = { 'water', 'agua', 'água', 'coffee', 'café', 'cafe', 'tea', 'chá', 'milk', 'leite', 'juice', 'suco', 'soda', 'lemonade', 'limonada', 'drink', 'bebida', 'cocoa', 'chocolate quente' },
    remedio  = { 'tonic', 'tônico', 'tonico', 'medicine', 'remédio', 'remedio', 'serum', 'soro', 'restorative', 'restaurador', 'snake', 'óleo de cobra', 'bandage', 'bandagem', 'atadura', 'elixir', 'elixier', 'pill', 'pílula', 'syringe', 'seringa', 'antidot', 'antídoto', 'curativo', 'pomada', 'xarope', 'cocaine', 'coca', 'laudano', 'láudano', 'valerian', 'valeriana', 'hair_grease', 'brilhantina', 'scent' },
    comida   = { 'bread', 'pão', 'pao', 'stew', 'ensopado', 'meal', 'refeição', 'comida', 'food', 'sopa', 'soup', 'bolo', 'cake', 'torta', 'pie', 'fruit', 'fruta', 'apple', 'maçã', 'maca', 'pear$', 'pera', 'peach', 'pêssego', 'pessego', 'can', 'lata', 'queijo', 'cheese', 'egg', 'ovo', 'biscoit', 'cookie', 'candy', 'doce', 'bala', 'chocolate', 'corn', 'milho', 'bean', 'feijão', 'feijao', 'salmon', 'salmão', 'fish$', 'peixe', 'steak', 'bife', 'bacon', 'ham', 'presunto', 'chicken', 'frango', 'galinha', 'carrot', 'cenoura', 'potato', 'batata', 'tomat', 'sandwich', 'sanduíche', 'meat', 'carne', 'raw$', 'cru', 'assad', 'cozid', 'frit', 'grilled', 'cooked', 'mingau', 'porridge', 'arroz', 'rice', 'farinha', 'flour', 'açúcar', 'acucar', 'sugar', 'sal', 'mel', 'honey', 'manteiga', 'butter', 'berry', 'amora', 'morango', 'strawberr', 'cereja', 'cherry', 'uva', 'grape', 'banana', 'laranja', 'orange', 'limão', 'limao', 'lemon', 'abóbora', 'abobora', 'pumpkin', 'cebola', 'onion', 'alho', 'garlic', 'trigo', 'wheat', 'aveia', 'oat', 'pudim', 'geleia', 'jam', 'salsicha', 'sausage', 'linguiça', 'costela', 'rib', 'peru', 'turkey', 'pato', 'duck', 'coelho', 'rabbit', 'veado', 'venison', 'camarão', 'shrimp', 'caranguejo', 'crab', 'lagosta', 'lobster', 'ostra', 'oyster', 'burnt' },
    erva     = { 'seed', 'semente', 'muda', 'sapling', 'flor', 'flower', 'herb', 'erva', 'plant', 'planta', 'raiz', 'root', 'ginseng', 'mint', 'hortelã', 'hortela', 'sage', 'sálvia', 'salvia', 'lavanda', 'lavender', 'rosa', 'rose', 'orquídea', 'orquidea', 'orchid', 'cogumelo', 'mushroom', 'folha', 'leaf', 'pétala', 'petala', 'yarrow', 'milefólio', 'oregano', 'orégano', 'tabaco', 'tobacco', 'algodão', 'algodao', 'cotton', 'lúpulo', 'hop' },
    animal   = { 'pelt', 'pele', 'couro', 'hide', 'leather', 'feather', 'pena', 'bone$', 'bones$', 'osso', 'horn', 'chifre', 'claw', 'garra', 'fat', 'gordura', 'tooth', 'dente', 'antler', 'galhada', 'skin', 'esterco', 'manure', 'fezes', 'wool', 'lã' },
    municao  = { 'ammo', 'munição', 'municao', 'cartucho', 'bala de', 'flecha', 'arrow', 'throwing' },
    material = { 'wood', 'madeira', 'tábua', 'tabua', 'plank', 'log', 'tora', 'lenha', 'metal', 'ferro', 'iron', 'steel', 'aço', 'aco', 'ore', 'minério', 'minerio', 'coal', 'carvão', 'carvao', 'stone', 'pedra', 'tecido', 'fabric', 'cloth', 'pano', 'linha', 'thread', 'corda', 'rope', 'nail', 'prego', 'glass', 'vidro', 'óleo', 'oleo', 'oil', 'gunpowder', 'pólvora', 'polvora', 'resin', 'resina', 'scrap', 'sucata', 'cobre', 'copper', 'prata', 'silver', 'gold_nugget', 'pepita', 'barro', 'clay', 'argila', 'cera', 'wax', 'tinta', 'ink', 'paint', 'glue', 'parafuso', 'screw', 'arame', 'wire', 'combustivel', 'combustível', 'fuel', 'galao', 'galão', 'frasco', 'bottle', 'vial', 'essência', 'essencia', 'essence', 'alcool puro' },
    ferramenta = { 'kit', 'tool', 'ferramenta', 'pick', 'picareta', 'shovel', 'pá', 'axe', 'machado', 'hammer', 'martelo', 'fishing', 'vara', 'rod', 'lure', 'isca', 'bait', 'lantern', 'lanterna', 'lamp', 'lampião', 'lampiao', 'camera', 'câmera', 'brush', 'escova', 'saw', 'serra', 'bucket', 'balde', 'gazua', 'lockpick', 'luva', 'glove', 'binocul', 'binóculo', 'luneta', 'telescope', 'monóculo', 'monoculo', 'monocle', 'handcuff', 'algema', 'radio', 'rádio', 'tesoura', 'scissor', 'agulha', 'needle', 'pente', 'comb', 'navalha', 'razor', 'fogareiro', 'stove', 'panela', 'pot', 'frigideira', 'pan', 'barraca', 'tent', 'cantil', 'canteen', 'sela', 'saddle', 'ferradura', 'horseshoe', 'apito', 'whistle', 'mapa', 'map', 'bússola', 'bussola', 'compass', 'regador', 'watering', 'enxada', 'hoe', 'foice', 'sickle', 'bigorna', 'anvil' },
    valor    = { 'watch', 'relógio', 'relogio', 'ring', 'anel', 'necklace', 'colar', 'jewel', 'joia', 'jóia', 'bracelet', 'pulseira', 'brinco', 'earring', 'broche', 'brooch', 'hat', 'chapéu', 'chapeu', 'sombrero', 'sombreiro', 'bandana', 'lenço', 'lenco', 'coat', 'casaco', 'boot', 'bota', 'glasses', 'óculos', 'oculos', 'perfume', 'gem', 'gema', 'diamond', 'diamante', 'pearl', 'pérola', 'perola', 'ruby', 'rubi', 'emerald', 'esmeralda', 'medalha', 'medal', 'antique', 'antiguidade', 'estatueta', 'statue', 'vaso', 'vase', 'pelúcia', 'pelucia', 'teddy', 'brinquedo', 'toy', 'cachimbo', 'pipe', 'charuto', 'cigar', 'cigarro', 'cigarette', 'roupa', 'vestido', 'dress', 'camisa', 'shirt' },
    papel    = { 'paper', 'papel', 'letter', 'carta', 'bilhete', 'ticket', 'note', 'nota', 'postit', 'post-it', 'cartaz', 'poster', 'handbill', 'jornal', 'newspaper', 'livro', 'book', 'caderno', 'journal', 'polaroid', 'foto', 'photo', 'envelope', 'telegram', 'telegrama', 'recibo', 'receipt', 'mapa do tesouro', 'document', 'contrato', 'pergaminho', 'scroll', 'cheque' },
}

-- Se nada acima casar: imagem/nome com estas palavras = comida (ex.: consumable_*)
Config.FallbackFood = { 'consumable', 'provision' }

Config.Text = {
    report = { pt = '[Garden-Validade] %d itens · %d ajustados · relatório em relatorio.txt', en = '[Garden-Validade] %d items · %d adjusted · report in relatorio.txt' },
}
