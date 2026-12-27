Config = {}

-- ============================================================================
--  Garden Spawn · configuração (base: rsg-spawn da RSG Framework)
--  Personagem novo escolhe a cidade onde a história começa: a câmera
--  sobrevoa a cidade escolhida e desce até o jogador quando ele confirma.
-- ============================================================================

-- Idioma padrão: 'pt' = Português | 'en' = English (também troca no botão PT / EN da tela)
Config.Language = 'pt'

Config.AutoDualWield = true

-- true = personagem novo escolhe a cidade | false = nasce direto em Config.SpawnLocation
Config.SelectLocations = true
Config.SpawnLocation = { coords = vector4(2632.30, -1224.70, 53.38, 90.0) } -- Saint Denis

-- Cartão de carregamento do jogo (nome + ID) ao entrar com personagem que já existe
Config.LoadingCard     = true
Config.LoadingCardTime = 6000   -- ms (o original era 10000)

-- Câmera do sobrevoo (cada cidade pode ter cam = { dist, height, speed } próprio)
Config.Camera = {
    Distance = 95.0,    -- distância do centro da cidade
    Height   = 55.0,    -- altura acima do chão
    Speed    = 2.2,     -- graus por segundo do giro em volta da cidade
    Fov      = 50.0,
    ArriveMs = 2600,    -- tempo da câmera descendo até o personagem ao confirmar
}

-- ----------------------------------------------------------------------------
-- Pontos de nascer / Spawn points
--   coords = onde o personagem nasce (x, y, z, heading) · o chão é procurado sozinho
--   center = ponto que a câmera sobrevoa (se faltar, usa coords)
--   tags   = chips que aparecem no cartão (pt / en)
-- ----------------------------------------------------------------------------
Config.SpawnLocations = {
    {
        id = 'saintdenis', label = "Saint Denis",
        region = { pt = "Saint Denis · Lemoyne", en = "Saint Denis · Lemoyne" },
        desc = {
            pt = 'A cidade grande: bonde, teatro, banco, porto e as ruas mais movimentadas do mapa.',
            en = 'The big city: trolley, theatre, bank, harbor and the busiest streets on the map.',
        },
        tags = { pt = { 'Cidade', 'Bonde', 'Porto' }, en = { 'City', 'Trolley', 'Harbor' } },
        coords = vector4(2632.3, -1224.7, 53.38, 90.0),
        center = vector3(2632.3, -1224.7, 54.38),
        cam = { dist = 130.0, height = 75.0 },
    },
    {
        id = 'valentine', label = "Valentine",
        region = { pt = "Valentine · New Hanover", en = "Valentine · New Hanover" },
        desc = {
            pt = 'Cidade de rancheiros: saloon, xerife, estábulo e lama até a canela.',
            en = 'A ranching town: saloon, sheriff, stables and mud up to your ankles.',
        },
        tags = { pt = { 'Rancho', 'Saloon', 'Estábulo' }, en = { 'Ranch', 'Saloon', 'Stables' } },
        coords = vector4(-281.47, 793.51, 118.56, 180.0),
        center = vector3(-281.47, 793.51, 119.56),
        cam = { dist = 110.0, height = 60.0 },
    },
    {
        id = 'rhodes', label = "Rhodes",
        region = { pt = "Rhodes · Lemoyne", en = "Rhodes · Lemoyne" },
        desc = {
            pt = 'Uma cidade calma do sul, cercada de plantações e de famílias antigas.',
            en = 'A quiet southern town, surrounded by plantations and old families.',
        },
        tags = { pt = { 'Sul', 'Fazendas', 'Calmo' }, en = { 'South', 'Farms', 'Quiet' } },
        coords = vector4(1297.12, -1300.31, 77.03, 0.0),
        center = vector3(1297.12, -1300.31, 78.03),
        cam = { dist = 110.0, height = 60.0 },
    },
    {
        id = 'blackwater', label = "Blackwater",
        region = { pt = "Blackwater · West Elizabeth", en = "Blackwater · West Elizabeth" },
        desc = {
            pt = 'Cidade moderna à beira do lago, com banco, correio e a estação de trem.',
            en = 'A modern lakeside town, with a bank, a post office and the train station.',
        },
        tags = { pt = { 'Moderna', 'Lago', 'Trem' }, en = { 'Modern', 'Lake', 'Train' } },
        coords = vector4(-817.21, -1324.6, 43.68, 90.0),
        center = vector3(-817.21, -1324.6, 44.68),
        cam = { dist = 120.0, height = 65.0 },
    },
    {
        id = 'strawberry', label = "Strawberry",
        region = { pt = "Strawberry · West Elizabeth", en = "Strawberry · West Elizabeth" },
        desc = {
            pt = 'Vila de montanha entre pinheiros, tranquila e cheia de turistas.',
            en = 'A mountain village among the pines, quiet and full of tourists.',
        },
        tags = { pt = { 'Montanha', 'Pinheiros', 'Turismo' }, en = { 'Mountain', 'Pines', 'Tourism' } },
        coords = vector4(-1789.39, -393.59, 160.26, 0.0),
        center = vector3(-1789.39, -393.59, 161.26),
        cam = { dist = 110.0, height = 60.0 },
    },
    {
        id = 'annesburg', label = "Annesburg",
        region = { pt = "Annesburg · New Hanover", en = "Annesburg · New Hanover" },
        desc = {
            pt = 'Cidade de mineradores no norte, com a mina de carvão e o porto.',
            en = 'A mining town up north, with the coal mine and the harbor.',
        },
        tags = { pt = { 'Mina', 'Norte', 'Porto' }, en = { 'Mine', 'North', 'Harbor' } },
        coords = vector4(2924.71, 1298.03, 44.57, 90.0),
        center = vector3(2924.71, 1298.03, 45.57),
        cam = { dist = 110.0, height = 60.0 },
    },
    {
        id = 'armadillo', label = "Armadillo",
        region = { pt = "Armadillo · New Austin", en = "Armadillo · New Austin" },
        desc = {
            pt = 'Poeira, deserto e um saloon que nunca fecha.',
            en = 'Dust, desert and a saloon that never closes.',
        },
        tags = { pt = { 'Deserto', 'Saloon', 'Fronteira' }, en = { 'Desert', 'Saloon', 'Frontier' } },
        coords = vector4(-3652.69, -2609.1, -13.72, 0.0),
        center = vector3(-3652.69, -2609.1, -12.72),
        cam = { dist = 110.0, height = 60.0 },
    },
}

Config.RandomTips = {
    pt = { 'DICA: segure [ALT] para interagir', 'DICA: aperte [H] para chamar seu cavalo', 'DICA: aperte [I] para abrir a bolsa', 'DICA: use /armas para guardar as armas' },
    en = { 'TIP: hold [ALT] to interact', 'TIP: press [H] to call your horse', 'TIP: press [I] to open your bag', 'TIP: use /weapons to holster your weapons' },
}
