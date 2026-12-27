Config = {}

-- ============================================================================
--  Garden Explorer · o mapa começa apagado e se revela explorando
--  PT: tudo que aparece aqui também pode ser mudado no jogo pela central da
--      staff (/explorer). O painel guarda no banco e vale na hora.
--  EN: everything here can also be changed in game from the staff central
--      (/explorer). The panel saves to the database and applies right away.
--
--  IMPORTANTE (RSG): no rsg-core deixe  RSGConfig.Player.RevealMap = false
--  ([framework]/rsg-core/config.lua). Se ficar true, o rsg-core revela o mapa
--  inteiro ao entrar e a névoa não aparece.
--  IMPORTANT (RSG): set RSGConfig.Player.RevealMap = false in rsg-core config.
-- ============================================================================

Config.Language        = 'pt'           -- 'pt' ou 'en' (cada jogador troca no PT/EN do painel)
Config.AdminCommand    = 'explorer'     -- central da staff / staff central
Config.JournalCommand  = 'diario'       -- diário do explorador (jogador) / player journal
Config.LangCommand     = 'explorer_idioma'
Config.JournalItem     = nil            -- ex.: 'explorer_journal' = usar o item abre o diário (nil = só comando)

-- Quem administra / who administrates
Config.AdminAce    = 'gardenexplorer.admin'
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { tester = 0 }

-- Dinheiro das recompensas / reward money
Config.Money      = 'cash'
Config.MoneyLabel = '$'

-- ----------------------------------------------------------------------------
--  Névoa / fog
-- ----------------------------------------------------------------------------
Config.Enabled      = true      -- liga a névoa no mapa e no minimapa
Config.Explore      = true      -- false = só as áreas fixas ficam visíveis
Config.ApplyDelay   = 4000      -- ms depois de entrar (deixa o framework terminar primeiro)
Config.ManualTrail  = false     -- true = o script também marca o caminho (se o jogo não revelar sozinho)
Config.FowParam     = 0         -- parâmetro dos natives (0 ou 'world'); só mude se a névoa não funcionar
Config.TrailRadius  = 120.0     -- raio revelado em volta do jogador (m)
Config.CellSize     = 60.0      -- tamanho do quadrado salvo (m)
Config.SaveInterval = 30000     -- salva a cada X ms se houver novidade
Config.MaxCells     = 30000     -- limite de quadrados por personagem

-- Áreas sempre visíveis para todos (mais áreas: central da staff → Áreas)
-- Always revealed for everyone (more areas: staff central → Areas)
Config.RevealedAreas = {
    { name = 'Saint Denis', x = 2632.0, y = -1290.0, z = 50.0, radius = 650.0 },
}
Config.RevealedRegions = {}     -- hashes/nomes de região do jogo sempre visíveis (ex.: 'BAYOU_NWA')

-- ----------------------------------------------------------------------------
--  Descobertas / discoveries
-- ----------------------------------------------------------------------------
-- Pontos de descoberta são criados no jogo (central → Descobertas): nome,
-- raio, dica, recompensa em dinheiro e/ou item. Ao chegar perto pela primeira
-- vez o jogador ganha a descoberta e a recompensa.
Config.DiscoveryCheck  = 1500   -- ms entre checagens de distância
Config.DiscoverySound  = true   -- toca o som de descoberta do jogo
Config.ShowUnknownHint = true   -- no diário, descobertas não achadas mostram a dica (nome fica "???")

-- Regiões do mapa (distritos do jogo). O diário conta por onde a pessoa já passou.
-- Map districts (game zones). The journal counts where the player has been.
Config.Districts = {
    { id = 'BAYOU_NWA',         pt = 'Bayou Nwa',          en = 'Bayou Nwa' },
    { id = 'BLUEGILL_MARSH',    pt = 'Pântano Bluegill',   en = 'Bluegill Marsh' },
    { id = 'SCARLETT_MEADOWS',  pt = 'Prados Scarlett',    en = 'Scarlett Meadows' },
    { id = 'HEARTLANDS',        pt = 'Heartlands',         en = 'The Heartlands' },
    { id = 'ROANOKE_RIDGE',     pt = 'Serra Roanoke',      en = 'Roanoke Ridge' },
    { id = 'GRIZZLIES_EAST',    pt = 'Grizzlies Leste',    en = 'Grizzlies East' },
    { id = 'GRIZZLIES_WEST',    pt = 'Grizzlies Oeste',    en = 'Grizzlies West' },
    { id = 'CUMBERLAND_FOREST', pt = 'Floresta Cumberland', en = 'Cumberland Forest' },
    { id = 'BIG_VALLEY',        pt = 'Grande Vale',        en = 'Big Valley' },
    { id = 'GREAT_PLAINS',      pt = 'Grandes Planícies',  en = 'Great Plains' },
    { id = 'TALL_TREES',        pt = 'Árvores Altas',      en = 'Tall Trees' },
    { id = 'HENNIGANS_STEAD',   pt = "Hennigan's Stead",   en = "Hennigan's Stead" },
    { id = 'CHOLLA_SPRINGS',    pt = 'Cholla Springs',     en = 'Cholla Springs' },
    { id = 'RIO_BRAVO',         pt = 'Rio Bravo',          en = 'Rio Bravo' },
    { id = 'GAPTOOTH_RIDGE',    pt = 'Serra Gaptooth',     en = 'Gaptooth Ridge' },
}

-- Cidades / towns
Config.Towns = {
    { id = 'StDenis',    pt = 'Saint Denis', en = 'Saint Denis' },
    { id = 'Valentine',  pt = 'Valentine',   en = 'Valentine' },
    { id = 'Rhodes',     pt = 'Rhodes',      en = 'Rhodes' },
    { id = 'Annesburg',  pt = 'Annesburg',   en = 'Annesburg' },
    { id = 'VanHorn',    pt = 'Van Horn',    en = 'Van Horn' },
    { id = 'Strawberry', pt = 'Strawberry',  en = 'Strawberry' },
    { id = 'Blackwater', pt = 'Blackwater',  en = 'Blackwater' },
    { id = 'Armadillo',  pt = 'Armadillo',   en = 'Armadillo' },
    { id = 'Tumbleweed', pt = 'Tumbleweed',  en = 'Tumbleweed' },
}

-- Títulos do explorador pela área descoberta (km²) / explorer titles by explored area
Config.Ranks = {
    { km = 0,   pt = 'Recém-chegado',   en = 'Newcomer' },
    { km = 2,   pt = 'Andarilho',       en = 'Wanderer' },
    { km = 8,   pt = 'Batedor',         en = 'Scout' },
    { km = 20,  pt = 'Desbravador',     en = 'Pathfinder' },
    { km = 45,  pt = 'Cartógrafo',      en = 'Cartographer' },
    { km = 80,  pt = 'Lenda da Fronteira', en = 'Frontier Legend' },
}
