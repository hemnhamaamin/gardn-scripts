Config = {}

-- ============================================================================
--  Garden Vitrine · configuração
--  Painel com os mapas da Garden Studios: imagem, nome, descrição e
--  botões de teleporte. Admins/testers cadastram tudo pelo próprio painel.
-- ============================================================================

-- Idioma padrão: 'pt' = Português | 'en' = English
-- (cada jogador também pode trocar no botão PT / EN do painel)
Config.Language = 'pt'

-- ----------------------------------------------------------------------------
-- Abrir o painel
--   Jogadores abrem usando o item "Book of Garden" na bolsa.
--   O comando abaixo só funciona para quem pode cadastrar (admin / tester).
-- ----------------------------------------------------------------------------
Config.Item = {
    Name        = 'book_of_garden',
    Label       = 'Book of Garden',
    Description = 'O livro dos mapas da Garden Studios. Abra para ver os mapas e viajar até eles.',
    Image       = 'book_of_garden.png',   -- fica em rsg-inventory/html/images
    Weight      = 300,
    Register    = true,                   -- cria o item sozinho se ele não existir no rsg-core
    Required    = true,                   -- jogadores precisam do item para ver os mapas e teleportar
}
Config.AdminCommand = 'mapas'   -- /mapas abre sem o item (só admin / tester). '' desliga
Config.OpenKey      = ''        -- tecla para admins/testers, ex.: 'F6'. '' = só o comando

-- ----------------------------------------------------------------------------
-- Quem pode CADASTRAR / EDITAR (quem tem o livro pode abrir e se teleportar)
--   * quem tem a ACE abaixo (add_ace group.admin gardenvitrine.manage allow)
--   * quem é admin do RSG (Config.Groups)
--   * quem tem um dos jobs de Config.Jobs (job = grade mínima)
-- ----------------------------------------------------------------------------
Config.Ace    = 'gardenvitrine.manage'
Config.Groups = { 'admin', 'god', 'superadmin' }
Config.Jobs   = { tester = 0 }

-- ----------------------------------------------------------------------------
-- Teleporte dos jogadores
-- ----------------------------------------------------------------------------
Config.Teleport = {
    Cooldown     = 10,      -- segundos entre um teleporte e outro (admins/testers não têm espera)
    BlockDead    = true,    -- não deixa teleportar morto / desmaiado
    BlockCuffed  = true,    -- não deixa teleportar algemado
    WithHorse    = true,    -- se estiver montado, leva o cavalo junto
    AllowReturn  = true,    -- mostra o botão "Voltar para onde eu estava"
    FadeMs       = 400,
}

-- ----------------------------------------------------------------------------
-- Visual / textos
-- ----------------------------------------------------------------------------
Config.StoreLabel = 'Loja Garden'   -- texto do botão de link (quando o mapa tem link da loja)
Config.StoreUrl   = 'https://store.gardenstudios.org'

-- ----------------------------------------------------------------------------
-- Blips dos mapas (aparecem para todo mundo no mapa do jogo)
--   cada mapa pode ter o seu blip, cadastrado pelo painel
-- ----------------------------------------------------------------------------
Config.Blips = {
    Enabled       = true,
    NeedItem      = false,  -- true = só quem tem o Book of Garden vê os blips
    DefaultSprite = 'blip_photo_studio',
    DefaultColor  = 'BLIP_MODIFIER_MP_COLOR_8',
    Scale         = 0.9,
    -- sugestões que aparecem no painel (pode digitar qualquer outro nome de blip)
    Sprites = {
        'blip_photo_studio', 'blip_shop_store', 'blip_saloon', 'blip_hotel_bed', 'blip_proc_home',
        'blip_post_office', 'blip_proc_bank', 'blip_shop_doctor', 'blip_shop_gunsmith',
        'blip_shop_tailor', 'blip_shop_butcher', 'blip_shop_barber', 'blip_shop_horse',
        'blip_shop_train', 'blip_canoe', 'blip_ambient_companion',
    },
    Colors = {
        { 'Ciano Garden', 'BLIP_MODIFIER_MP_COLOR_8' },
        { 'Branco',       'BLIP_MODIFIER_MP_COLOR_32' },
        { 'Vermelho',     'BLIP_MODIFIER_MP_COLOR_2' },
        { 'Amarelo',      'BLIP_MODIFIER_MP_COLOR_3' },
        { 'Verde',        'BLIP_MODIFIER_MP_COLOR_10' },
        { 'Roxo',         'BLIP_MODIFIER_MP_COLOR_6' },
        { 'Laranja',      'BLIP_MODIFIER_MP_COLOR_4' },
        { 'Sem cor',      '' },
    },
}

-- Limites dos campos (proteção do banco)
Config.Limits = { Name = 80, Description = 1500, Image = 600, Tag = 40, Link = 300, TpLabel = 60, TpPerMap = 20 }
