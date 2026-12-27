Config = {}

-- ============================================================================
--  Madame Gardenia · Garden Studios
--  Vendedora itinerante (estilo Madam Nazar do Red Dead Online): a carroça muda
--  de lugar pelo mapa, ela COMPRA ervas, flores e frutos dos jogadores e VENDE
--  insumos raros do Naturalista e da Perfumaria.
-- ============================================================================

-- Idioma padrão: 'pt' = Português | 'en' = English (a pessoa também troca na lojinha)
Config.Language = 'pt'

Config.Name = 'Madame Gardenia'

-- Modelos testados em ordem; usa o primeiro que existir no jogo.
-- cs_mp_travellingsaleswoman = Madam Nazar
Config.PedModels   = { 'cs_mp_travellingsaleswoman', 'a_f_m_valtownfolk_01', 'a_f_m_sdchinatown_01' }
Config.WagonModels = { 'wagontraveller01x', 'wagondoc01x', 'wagon05x' }
Config.WagonOffset = vec3(-2.5, 1.5, 0.0)    -- posição da carroça em relação a ela
Config.Scenario    = nil                      -- ex.: 'WORLD_HUMAN_STAND_WAITING' (nil = parada)
Config.SpawnDistance = 120.0                  -- distância em que ela e a carroça aparecem

-- ----------------------------------------------------------------------------
-- Rotação pelo mapa
--   'daily'    = muda uma vez por dia no horário abaixo (igual ao Online)
--   'interval' = muda a cada X horas
-- ----------------------------------------------------------------------------
Config.RotateMode     = 'daily'
Config.RotateHour     = 3      -- hora do servidor (0-23) para trocar de lugar no modo 'daily'
Config.RotateInterval = 6      -- horas, no modo 'interval'
Config.AnnounceMove   = true   -- avisa todo mundo quando ela muda de lugar

-- Pontos possíveis. O Z é ajustado ao chão sozinho. Use /gardenia_coords para pegar a posição.
Config.Locations = {
    { name = 'Valentine',       coords = vec4(-246.0,  690.0,  113.0, 90.0)  },
    { name = 'Saint Denis',     coords = vec4(2510.0, -1300.0,  49.0, 0.0)   },
    { name = 'Rhodes',          coords = vec4(1320.0, -1250.0,  80.0, 180.0) },
    { name = 'Strawberry',      coords = vec4(-1700.0, -400.0, 160.0, 90.0)  },
    { name = 'Blackwater',      coords = vec4(-870.0, -1300.0,  43.0, 0.0)   },
    { name = 'Annesburg',       coords = vec4(2880.0,  1330.0,  52.0, 270.0) },
    { name = 'Emerald Ranch',   coords = vec4(1470.0,   330.0,  88.0, 0.0)   },
    { name = 'Van Horn',        coords = vec4(2900.0,   600.0,  56.0, 90.0)  },
    { name = 'Wallace Station', coords = vec4(-1290.0,  410.0,  95.0, 0.0)   },
    { name = 'Lagras',          coords = vec4(2090.0,  -600.0,  42.0, 180.0) },
    { name = 'Armadillo',       coords = vec4(-3620.0, -2620.0, -13.0, 90.0) },
    { name = 'Tumbleweed',      coords = vec4(-5450.0, -2920.0,  -1.0, 0.0)  },
}

-- Blip
Config.UseBlip    = true
Config.BlipSprite = joaat('blip_shop_market_stall')
Config.BlipScale  = 0.9

-- Interação
Config.InteractDistance = 3.0
Config.InteractKey      = 0x760A9C6F    -- G (só sem o Garden-UI · com o Garden-UI é segurar ALT / only without Garden-UI · with it, hold ALT)
Config.InteractKeyLabel = 'G'

-- Dinheiro
Config.MoneyType  = 'cash'       -- tipo de dinheiro do RSG
Config.MoneyLabel = '$'          -- nome da moeda mostrado na lojinha / money label shown in the shop
Config.MaxPerTrade = 100         -- máximo de unidades por item em cada venda/compra

Config.ImagePath = 'nui://rsg-inventory/html/images/'

-- ----------------------------------------------------------------------------
-- O que ela COMPRA de você (você vende)
--   item  = nome do item no rsg-core   price = quanto ela paga por unidade
--   cat   = herb (ervas e raízes) | flower (flores) | orchid (orquídeas) | berry (frutos e cogumelos)
--   Os itens nat_* são as plantas do Garden-Naturalist. Nome e imagem vêm do próprio item.
-- ----------------------------------------------------------------------------
Config.BuyList = {
    -- ervas e raízes
    { item = 'nat_creeping_thyme',   price = 0.60, cat = 'herb' },
    { item = 'nat_crows_garlic',     price = 0.50, cat = 'herb' },
    { item = 'nat_desert_sage',      price = 0.70, cat = 'herb' },
    { item = 'nat_english_mace',     price = 0.60, cat = 'herb' },
    { item = 'nat_hummingbird_sage', price = 0.70, cat = 'herb' },
    { item = 'nat_indian_tobacco',   price = 0.80, cat = 'herb' },
    { item = 'nat_milkweed',         price = 0.50, cat = 'herb' },
    { item = 'nat_oleander_sage',    price = 0.70, cat = 'herb' },
    { item = 'nat_oregano',          price = 0.50, cat = 'herb' },
    { item = 'nat_red_sage',         price = 0.70, cat = 'herb' },
    { item = 'nat_wild_feverfew',    price = 0.60, cat = 'herb' },
    { item = 'nat_wild_mint',        price = 0.60, cat = 'herb' },
    { item = 'nat_yarrow',           price = 0.50, cat = 'herb' },
    { item = 'nat_harrietum',        price = 4.50, cat = 'herb' },
    { item = 'nat_alaskan_ginseng',  price = 1.80, cat = 'herb' },
    { item = 'nat_american_ginseng', price = 1.80, cat = 'herb' },
    { item = 'nat_burdock_root',     price = 0.70, cat = 'herb' },
    -- flores
    { item = 'nat_bitterweed',       price = 0.80, cat = 'flower' },
    { item = 'nat_bloodflower',      price = 1.60, cat = 'flower' },
    { item = 'nat_cardinal_flower',  price = 1.60, cat = 'flower' },
    { item = 'nat_choc_daisy',       price = 1.50, cat = 'flower' },
    { item = 'nat_prairie_poppy',    price = 0.90, cat = 'flower' },
    { item = 'nat_texas_bonnet',     price = 1.50, cat = 'flower' },
    { item = 'nat_violet_snowdrop',  price = 1.60, cat = 'flower' },
    { item = 'nat_wisteria',         price = 1.70, cat = 'flower' },
    -- orquídeas (raras)
    { item = 'nat_orchid_acuna',     price = 9.00,  cat = 'orchid' },
    { item = 'nat_orchid_cigar',     price = 8.00,  cat = 'orchid' },
    { item = 'nat_orchid_clamshell', price = 8.00,  cat = 'orchid' },
    { item = 'nat_orchid_dragons',   price = 8.50,  cat = 'orchid' },
    { item = 'nat_orchid_ghost',     price = 12.00, cat = 'orchid' },
    { item = 'nat_orchid_lady_night',price = 9.00,  cat = 'orchid' },
    { item = 'nat_orchid_slipper',   price = 8.50,  cat = 'orchid' },
    { item = 'nat_orchid_moccasin',  price = 8.00,  cat = 'orchid' },
    { item = 'nat_orchid_night',     price = 9.50,  cat = 'orchid' },
    { item = 'nat_orchid_queens',    price = 10.00, cat = 'orchid' },
    { item = 'nat_orchid_rat_tail',  price = 8.00,  cat = 'orchid' },
    { item = 'nat_orchid_sparrows',  price = 8.50,  cat = 'orchid' },
    { item = 'nat_orchid_spider',    price = 9.00,  cat = 'orchid' },
    { item = 'nat_orchid_vanilla',   price = 10.00, cat = 'orchid' },
    -- frutos e cogumelos
    { item = 'nat_blackberry',       price = 0.50, cat = 'berry' },
    { item = 'nat_black_currant',    price = 0.50, cat = 'berry' },
    { item = 'nat_creek_plum',       price = 1.20, cat = 'berry' },
    { item = 'nat_huckleberry',      price = 0.50, cat = 'berry' },
    { item = 'nat_golden_currant',   price = 0.60, cat = 'berry' },
    { item = 'nat_red_raspberry',    price = 0.50, cat = 'berry' },
    { item = 'nat_wintergreen',      price = 0.60, cat = 'berry' },
    { item = 'nat_chanterelles',     price = 0.90, cat = 'berry' },
    { item = 'nat_rams_head',        price = 1.80, cat = 'berry' },
}

-- ----------------------------------------------------------------------------
-- O que ela VENDE para você (você compra)
--   cat = naturalist (Naturalista) | perfume (Perfumaria)
-- ----------------------------------------------------------------------------
Config.SellList = {
    -- naturalista
    { item = 'frasco_vazio',        price = 1.00,  cat = 'naturalist' },
    { item = 'kit_amostra',         price = 12.00, cat = 'naturalist' },
    { item = 'tonico_reanimador',   price = 8.00,  cat = 'naturalist' },
    { item = 'pagina_rasgada',      price = 15.00, cat = 'naturalist' },
    { item = 'mapa_lendarios',      price = 30.00, cat = 'naturalist' },
    { item = 'feromonio_lendario',  price = 25.00, cat = 'naturalist' },
    -- perfumaria (insumos raros)
    { item = 'gperf_raw_baunilha',  price = 4.00,  cat = 'perfume' },
    { item = 'gperf_raw_almiscar',  price = 6.00,  cat = 'perfume' },
    { item = 'gperf_raw_sandalo',   price = 8.00,  cat = 'perfume' },
    { item = 'gperf_raw_ambar',     price = 10.00, cat = 'perfume' },
    { item = 'gperf_raw_orquidea',  price = 7.00,  cat = 'perfume' },
    { item = 'gperf_alcool',        price = 1.50,  cat = 'perfume' },
    { item = 'gperf_papel',         price = 0.50,  cat = 'perfume' },
}

-- ----------------------------------------------------------------------------
-- Comandos de admin (admin, god, superadmin e job tester)
--   /gardenia_mover [nº]  muda ela de lugar agora (sem número = sorteia)
--   /gardenia_ir          teleporta você até ela
--   /gardenia_coords      mostra sua posição no F8 no formato do config
-- ----------------------------------------------------------------------------
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { 'tester' }

Config.Text = {
    pt = {
        open      = 'Falar com a Madame',
        moved     = 'Madame Gardenia montou a carroça em %s.',
        sold      = 'Você vendeu %dx %s por %s %s.',
        soldall   = 'Você vendeu %d tipos de item por %s %s.',
        bought    = 'Você comprou %dx %s por %s %s.',
        notenough = 'Você não tem essa quantidade.',
        nomoney   = 'Dinheiro insuficiente.',
        nospace   = 'Sem espaço ou peso no inventário.',
        toofar    = 'Você está longe da Madame Gardenia.',
        noperm    = 'Você não tem permissão.',
        movednow  = 'Madame Gardenia mudou para %s.',
        coords    = 'Posição impressa no F8.',
        notbuying = 'Ela não compra esse item.',
        notselling= 'Ela não vende esse item.',
    },
    en = {
        open      = 'Talk to Madame',
        moved     = 'Madame Gardenia set up her wagon in %s.',
        sold      = 'You sold %dx %s for %s %s.',
        soldall   = 'You sold %d kinds of items for %s %s.',
        bought    = 'You bought %dx %s for %s %s.',
        notenough = 'You do not have that amount.',
        nomoney   = 'Not enough money.',
        nospace   = 'Not enough inventory space or weight.',
        toofar    = 'You are too far from Madame Gardenia.',
        noperm    = 'You do not have permission.',
        movednow  = 'Madame Gardenia moved to %s.',
        coords    = 'Position printed in F8.',
        notbuying = 'She does not buy that item.',
        notselling= 'She does not sell that item.',
    },
}

function L(key, ...)
    local t = (Config.Text[Config.Language] or Config.Text.pt)[key] or key
    if select('#', ...) > 0 then return t:format(...) end
    return t
end

-- =====================================================================
--  VISUAL / BRANDING
--  PT: troque nomes, títulos e cores da interface sem mexer no código.
--  EN: rename titles and recolor the interface without touching code.
-- =====================================================================
Config.Brand = {
    -- PT: nome da marca nos títulos (padrão 'Garden'). Use '' para tirar o nome.
    -- EN: brand name shown in titles (default 'Garden'). Use '' to remove it.
    Name = 'Garden',

    -- PT: troque qualquer título ou texto da interface: ['Texto original'] = 'Texto novo'
    -- EN: replace any title or text in the UI:          ['Original text'] = 'New text'
    Titles = {
        -- ['Garden Correio'] = 'Correios da Cidade',
    },

    -- PT: cores da interface (#RRGGBB). Mude só as que quiser.
    -- EN: interface colors (#RRGGBB). Change only the ones you want.
    Colors = {
        Accent       = '#2bb5d8', -- PT: cor principal (botões, destaques)  EN: main color (buttons, highlights)
        Success      = '#3fbf7f', -- PT: sucesso / confirmar                 EN: success / confirm
        SuccessLight = '#7fe0a8', -- PT: sucesso claro                       EN: light success
        Danger       = '#ff5a6a', -- PT: erro / apagar                       EN: error / delete
        DangerLight  = '#ff9aa4', -- PT: erro claro                          EN: light error
        Warning      = '#f2b34a', -- PT: aviso                               EN: warning
        Background   = '#18191b', -- PT: fundo                               EN: background
        Panel        = '#1b1c1f', -- PT: painéis                             EN: panels
        Border       = '#2a2c30', -- PT: bordas                              EN: borders
        Muted        = '#c9cdd2', -- PT: texto secundário                    EN: secondary text
        Replace = {
            -- PT: troque qualquer outra cor exata   EN: swap any other exact color
            -- ['#666a72'] = '#7a5c3e',
        },
    },

    -- PT: seu logo (link de imagem). '' mantém o nosso, false esconde.
    -- EN: your own logo (image URL). '' keeps ours, false hides it.
    Logo = '',
}
