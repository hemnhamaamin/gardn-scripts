---------------------------------------------------------------------------
-- Garden-Fishing · Garden Studios
-- Lojas de pesca: comprar vara e iscas, vender peixes (preço pelo peso).
-- Pescaria própria (não depende do rsg-fishing): equipe a vara, use uma isca e pesque.
---------------------------------------------------------------------------
Config = {}

Config.Language    = 'pt'          -- 'pt' ou 'en' (a pessoa também troca na loja)
Config.ImagePath   = GardenImagePath or 'nui://rsg-inventory/html/images/'
Config.UseDistance = 2.0
Config.Key         = 0x8AAA0AD4    -- ALT (só sem Garden-UI; com Garden-UI SEGURE ALT e escolha) · nunca E: agarra o NPC / never E: grabs the NPC
Config.KeyLabel    = 'ALT'
Config.MoneyType   = 'cash'

-- Lojas. ped = false pra não criar NPC (só o balão no balcão)
Config.Vendors = {   -- limpeza 10/11/2026: lojas antigas guardadas em config.lua.bak_antes_limpeza
}
-- 26/11: as lojas agora se cadastram no jogo pelo painel /pesca_mestre (ficam no banco, tabela gfish_vendors).
-- Tipo de cada ponto: 'loja' = vende vara/iscas E compra peixe · 'peixe' = só compra peixe (peixaria)
Config.AdminCommand = 'pesca_mestre'          -- painel central (admin · staff · tester)
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { 'tester' }
Config.AdminAce     = 'command'
Config.PedModel   = 'a_m_m_valtownfolk_01'
Config.SpawnPeds  = true
Config.Blip       = { enabled = true, sprite = 'blip_shop_store' }

-- O que a loja vende. price = preço por unidade (economia do beta: iscas mais baratas, o peixe vale metade)
Config.Shop = {
    { item = 'weapon_fishingrod',              price = 12.00, cat = 'rod',  name = { pt = 'Vara de Pescar', en = 'Fishing Rod' } },
    { item = 'p_baitbread01x',                 price = 0.10,  cat = 'bait', name = { pt = 'Isca de Pão', en = 'Bread Bait' } },
    { item = 'p_baitcorn01x',                  price = 0.10,  cat = 'bait', name = { pt = 'Isca de Milho', en = 'Corn Bait' } },
    { item = 'p_baitcheese01x',                price = 0.15,  cat = 'bait', name = { pt = 'Isca de Queijo', en = 'Cheese Bait' } },
    { item = 'p_baitworm01x',                  price = 0.20,  cat = 'bait', name = { pt = 'Isca de Minhoca', en = 'Worm Bait' } },
    { item = 'p_baitcricket01x',               price = 0.20,  cat = 'bait', name = { pt = 'Isca de Grilo', en = 'Cricket Bait' } },
    { item = 'p_crawdad01x',                   price = 0.30,  cat = 'bait', name = { pt = 'Isca de Lagostim', en = 'Crawfish Bait' } },
    { item = 'p_finishedragonfly01x',          price = 3.00,  cat = 'lure', name = { pt = 'Isca Libélula (rio)', en = 'Dragonfly Lure (river)' } },
    { item = 'p_finisdfishlure01x',            price = 3.00,  cat = 'lure', name = { pt = 'Isca Peixinho (lago)', en = 'Fish Lure (lake)' } },
    { item = 'p_finishdcrawd01x',              price = 3.00,  cat = 'lure', name = { pt = 'Isca Lagostim (pântano)', en = 'Crawfish Lure (swamp)' } },
    { item = 'p_lgoc_spinner_v4',              price = 5.00,  cat = 'lure', name = { pt = 'Colher Giratória', en = 'Spinner' } },
    { item = 'p_lgoc_spinner_v6',              price = 8.00,  cat = 'lure', name = { pt = 'Colher Giratória Melhorada', en = 'Improved Spinner' } },
    { item = 'p_finishedragonflylegendary01x', price = 12.00, cat = 'lure', name = { pt = 'Isca Libélula Lendária', en = 'Legendary Dragonfly Lure' } },
    { item = 'p_finisdfishlurelegendary01x',   price = 12.00, cat = 'lure', name = { pt = 'Isca Peixinho Lendária', en = 'Legendary Fish Lure' } },
    { item = 'p_finishdcrawdlegendary01x',     price = 12.00, cat = 'lure', name = { pt = 'Isca Lagostim Lendária', en = 'Legendary Crawfish Lure' } },
}

-- ---------------------------------------------------------------------------
-- PEIXES · venda (base + kg × PricePerKg) e peso sorteado na fisgada (kg = { mín, máx })
-- ---------------------------------------------------------------------------
Config.PricePerKg = 0.15   -- economia do beta: metade (o comprador também tem teto por hora no Garden-Banco)
Config.Fish = {
    a_c_fishbluegil_01_sm        = { base = 0.25, kg = { 0.15, 0.45 }, name = { pt = 'Bluegill (P)', en = 'Bluegill (S)' } },
    a_c_fishbluegil_01_ms        = { base = 0.45, kg = { 0.40, 1.40 }, name = { pt = 'Bluegill (M)', en = 'Bluegill (M)' } },
    a_c_fishbullheadcat_01_sm    = { base = 0.30, kg = { 0.20, 0.60 }, name = { pt = 'Bagre-cabeçudo (P)', en = 'Bullhead Catfish (S)' } },
    a_c_fishbullheadcat_01_ms    = { base = 0.50, kg = { 0.50, 1.60 }, name = { pt = 'Bagre-cabeçudo (M)', en = 'Bullhead Catfish (M)' } },
    a_c_fishchainpickerel_01_sm  = { base = 0.30, kg = { 0.20, 0.60 }, name = { pt = 'Lúcio-corrente (P)', en = 'Chain Pickerel (S)' } },
    a_c_fishchainpickerel_01_ms  = { base = 0.55, kg = { 0.50, 1.60 }, name = { pt = 'Lúcio-corrente (M)', en = 'Chain Pickerel (M)' } },
    a_c_fishchannelcatfish_01_lg = { base = 1.50, kg = { 2.50, 5.50 }, name = { pt = 'Bagre-do-canal (G)', en = 'Channel Catfish (L)' } },
    a_c_fishchannelcatfish_01_xl = { base = 2.50, kg = { 5.00, 9.00 }, name = { pt = 'Bagre-do-canal (GG)', en = 'Channel Catfish (XL)' } },
    a_c_fishlakesturgeon_01_lg   = { base = 1.75, kg = { 3.00, 8.00 }, name = { pt = 'Esturjão-do-lago (G)', en = 'Lake Sturgeon (L)' } },
    a_c_fishlargemouthbass_01_ms = { base = 0.60, kg = { 0.80, 2.20 }, name = { pt = 'Black-bass boca-grande (M)', en = 'Largemouth Bass (M)' } },
    a_c_fishlargemouthbass_01_lg = { base = 1.25, kg = { 2.00, 4.50 }, name = { pt = 'Black-bass boca-grande (G)', en = 'Largemouth Bass (L)' } },
    a_c_fishlongnosegar_01_lg    = { base = 1.50, kg = { 3.00, 7.50 }, name = { pt = 'Baiacu', en = 'Pufferfish' } },   -- venenoso: vira Extrato de Meia-Noite na bancada do Ilegal
    a_c_fishmuskie_01_lg         = { base = 1.75, kg = { 3.00, 8.00 }, name = { pt = 'Muskie (G)', en = 'Muskie (L)' } },
    a_c_fishnorthernpike_01_lg   = { base = 1.50, kg = { 3.00, 7.50 }, name = { pt = 'Lúcio-do-norte (G)', en = 'Northern Pike (L)' } },
    a_c_fishperch_01_sm          = { base = 0.25, kg = { 0.15, 0.45 }, name = { pt = 'Perca (P)', en = 'Perch (S)' } },
    a_c_fishperch_01_ms          = { base = 0.45, kg = { 0.40, 1.30 }, name = { pt = 'Perca (M)', en = 'Perch (M)' } },
    a_c_fishrainbowtrout_01_ms   = { base = 0.65, kg = { 0.80, 2.20 }, name = { pt = 'Truta-arco-íris (M)', en = 'Rainbow Trout (M)' } },
    a_c_fishrainbowtrout_01_lg   = { base = 1.30, kg = { 2.00, 4.50 }, name = { pt = 'Truta-arco-íris (G)', en = 'Rainbow Trout (L)' } },
    a_c_fishredfinpickerel_01_sm = { base = 0.30, kg = { 0.20, 0.60 }, name = { pt = 'Lúcio-nadadeira-vermelha (P)', en = 'Redfin Pickerel (S)' } },
    a_c_fishredfinpickerel_01_ms = { base = 0.50, kg = { 0.50, 1.50 }, name = { pt = 'Lúcio-nadadeira-vermelha (M)', en = 'Redfin Pickerel (M)' } },
    a_c_fishrockbass_01_sm       = { base = 0.30, kg = { 0.20, 0.60 }, name = { pt = 'Robalo-de-pedra (P)', en = 'Rock Bass (S)' } },
    a_c_fishrockbass_01_ms       = { base = 0.50, kg = { 0.50, 1.50 }, name = { pt = 'Robalo-de-pedra (M)', en = 'Rock Bass (M)' } },
    a_c_fishsalmonsockeye_01_ms  = { base = 0.70, kg = { 1.00, 2.50 }, name = { pt = 'Salmão-vermelho (M)', en = 'Sockeye Salmon (M)' } },
    a_c_fishsalmonsockeye_01_ml  = { base = 1.00, kg = { 2.00, 3.50 }, name = { pt = 'Salmão-vermelho (MG)', en = 'Sockeye Salmon (ML)' } },
    a_c_fishsalmonsockeye_01_lg  = { base = 1.40, kg = { 3.00, 5.50 }, name = { pt = 'Salmão-vermelho (G)', en = 'Sockeye Salmon (L)' } },
    a_c_fishsmallmouthbass_01_ms = { base = 0.60, kg = { 0.80, 2.20 }, name = { pt = 'Black-bass boca-pequena (M)', en = 'Smallmouth Bass (M)' } },
    a_c_fishsmallmouthbass_01_lg = { base = 1.25, kg = { 2.00, 4.50 }, name = { pt = 'Black-bass boca-pequena (G)', en = 'Smallmouth Bass (L)' } },
}

-- ---------------------------------------------------------------------------
-- ISCAS · item = nome do prop da isca no jogo. attracts = peixes que mordem essa isca
-- ---------------------------------------------------------------------------
local PAN   = { 'a_c_fishbluegil_01_sm', 'a_c_fishbluegil_01_ms', 'a_c_fishperch_01_sm', 'a_c_fishperch_01_ms', 'a_c_fishrockbass_01_sm', 'a_c_fishrockbass_01_ms',
                'a_c_fishbullheadcat_01_sm', 'a_c_fishbullheadcat_01_ms', 'a_c_fishredfinpickerel_01_sm', 'a_c_fishchainpickerel_01_sm' }
local MID   = { 'a_c_fishlargemouthbass_01_ms', 'a_c_fishsmallmouthbass_01_ms', 'a_c_fishrainbowtrout_01_ms', 'a_c_fishsalmonsockeye_01_ms',
                'a_c_fishredfinpickerel_01_ms', 'a_c_fishchainpickerel_01_ms' }
local RIVER = { 'a_c_fishrainbowtrout_01_lg', 'a_c_fishsalmonsockeye_01_ml', 'a_c_fishsalmonsockeye_01_lg', 'a_c_fishsmallmouthbass_01_lg', 'a_c_fishmuskie_01_lg' }
local LAKE  = { 'a_c_fishlargemouthbass_01_lg', 'a_c_fishnorthernpike_01_lg', 'a_c_fishlakesturgeon_01_lg', 'a_c_fishperch_01_ms' }
local SWAMP = { 'a_c_fishchannelcatfish_01_lg', 'a_c_fishlongnosegar_01_lg', 'a_c_fishbullheadcat_01_ms', 'a_c_fishchainpickerel_01_ms' }
local GIANT = { 'a_c_fishchannelcatfish_01_xl', 'a_c_fishlakesturgeon_01_lg', 'a_c_fishmuskie_01_lg', 'a_c_fishnorthernpike_01_lg', 'a_c_fishlongnosegar_01_lg', 'a_c_fishsalmonsockeye_01_lg' }
local function mix(...) local t, seen = {}, {} for _, l in ipairs({ ... }) do for _, v in ipairs(l) do if not seen[v] then seen[v] = true t[#t + 1] = v end end end return t end

Config.Baits = {
    p_baitbread01x                 = { attracts = PAN,                     name = { pt = 'Isca de Pão', en = 'Bread Bait' } },
    p_baitcorn01x                  = { attracts = PAN,                     name = { pt = 'Isca de Milho', en = 'Corn Bait' } },
    p_baitcheese01x                = { attracts = mix(PAN, { 'a_c_fishchannelcatfish_01_lg' }), name = { pt = 'Isca de Queijo', en = 'Cheese Bait' } },
    p_baitworm01x                  = { attracts = mix(PAN, MID),           name = { pt = 'Isca de Minhoca', en = 'Worm Bait' } },
    p_baitcricket01x               = { attracts = mix(PAN, MID),           name = { pt = 'Isca de Grilo', en = 'Cricket Bait' } },
    p_crawdad01x                   = { attracts = mix(MID, SWAMP, { 'a_c_fishmuskie_01_lg' }), name = { pt = 'Isca de Lagostim', en = 'Crawfish Bait' } },
    p_finishedragonfly01x          = { attracts = mix(MID, RIVER),         name = { pt = 'Isca Libélula (rio)', en = 'Dragonfly Lure (river)' } },
    p_finisdfishlure01x            = { attracts = mix(MID, LAKE),          name = { pt = 'Isca Peixinho (lago)', en = 'Fish Lure (lake)' } },
    p_finishdcrawd01x              = { attracts = mix(MID, SWAMP),         name = { pt = 'Isca Lagostim (pântano)', en = 'Crawfish Lure (swamp)' } },
    p_lgoc_spinner_v4              = { attracts = mix(MID, { 'a_c_fishlargemouthbass_01_lg', 'a_c_fishsmallmouthbass_01_lg', 'a_c_fishnorthernpike_01_lg' }), name = { pt = 'Colher Giratória', en = 'Spinner' } },
    p_lgoc_spinner_v6              = { attracts = mix(MID, RIVER, LAKE),   name = { pt = 'Colher Giratória Melhorada', en = 'Improved Spinner' } },
    p_finishedragonflylegendary01x = { attracts = mix(RIVER, GIANT),       name = { pt = 'Isca Libélula Lendária', en = 'Legendary Dragonfly Lure' } },
    p_finisdfishlurelegendary01x   = { attracts = mix(LAKE, GIANT),        name = { pt = 'Isca Peixinho Lendária', en = 'Legendary Fish Lure' } },
    p_finishdcrawdlegendary01x     = { attracts = mix(SWAMP, GIANT),       name = { pt = 'Isca Lagostim Lendária', en = 'Legendary Crawfish Lure' } },
}

-- ---------------------------------------------------------------------------
-- PESCARIA
-- ---------------------------------------------------------------------------
Config.Fishing = {
    BaitKey       = 'U',             -- 26/11: tecla do mini painel de iscas (ver a isca atual e trocar). O jogador pode mudar em Configurações > Teclas > FiveM/RedM
    RodWeapon     = 'WEAPON_FISHINGROD',
    CastDistance  = { 25.0, 30.0 },  -- distância do arremesso
    BiteTime      = { 8, 22 },       -- segundos até um peixe morder (se nenhum peixe do rio pegar antes)
    NaturalRadius = 20.0,            -- peixes do mundo nesse raio da isca vêm atrás dela
    ReelLureSpeed = 0.025,           -- CTRL puxa a isca de volta
    ReelMinigame  = true,            -- 28/11: puxar a linha com minijogo (alternar A e D); false = só a barra
    LineBreak     = true,            -- a linha pode arrebentar: se o tempo do minijogo acabar, o peixe vai embora
    LineSlack     = 8,               -- segundos de folga além do tempo de puxar, antes de a linha arrebentar
    LineDecay     = 0.16,            -- quanto a barra desce por segundo se a pessoa parar de puxar (maior = mais difícil)
    BaitUses      = 5,               -- quantos peixes fisgados cada isca aguenta (o que sobra fica para a próxima pescaria)
    ReelBase      = 8,               -- segundos da barra de puxar a linha (base)
    ReelPerKg     = 2,               -- + segundos por kg do peixe
    ReelMin       = 8,               -- mínimo
    ReelMax       = 30,              -- máximo (peixe grande demora mais)
    -- ESTRELAS por sorte (o servidor sorteia na fisgada): chance de cada uma, em %
    StarChance    = { 60, 30, 10 },  -- ★ · ★★ · ★★★
    StarSeconds   = { 0, 4, 8 },     -- + segundos na barra por estrela (melhor = mais demorado)
    StarKg        = { { 0.0, 0.40 }, { 0.35, 0.75 }, { 0.70, 1.0 } }, -- faixa do peso do peixe por estrela (0 = mín, 1 = máx)
    StarPrice     = { 1.0, 1.25, 1.6 }, -- multiplicador do preço de venda
    KeepBait      = { 50, 30, 0 },   -- (sem uso desde 28/11: agora vale BaitUses)
    --   -- % de chance da isca continuar na vara (★★★ sempre leva a isca)
    WeightScale   = 54.25,           -- conversão kg -> unidade interna do jogo
    CatchCooldown = 3,               -- segundos entre peixes aceitos (anti-abuso)
    BaitWindow    = 300,             -- segundos que uma isca usada vale pra registrar uma pesca
    BobberIcon    = true,            -- ícone da boia na tela
    ShoreGap      = 1.5,             -- o peixe fisgado para a esta distância (m) antes da margem: vem até você pela água, nunca sobe na terra
}
Config.RegisterItems = true          -- cadastra no rsg-core os itens (vara/iscas/peixes) que não existirem
