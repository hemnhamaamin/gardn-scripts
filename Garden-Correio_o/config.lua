Config = {}

-- ============================================================================
--  Garden Correio · Garden Studios
--  Correio da época: cartas em papel envelhecido com selo adesivo, telegramas,
--  encomendas (com "a cobrar"), pombo-correio, mural da cidade e trabalho de
--  carteiro. Toda carta vira item na bolsa: dá para guardar, entregar em mãos,
--  rasgar... e um ladrão pode roubar e ler.
-- ============================================================================

-- Idioma padrão: 'pt' = Português | 'en' = English (cada pessoa troca no botão PT/EN)
Config.Language = 'pt'

-- ----------------------------------------------------------------------------
-- Permissões
--   Correio, pombos e mural: TODO MUNDO (inclusive o job convidado).
--   Admin (/correio, cadastrar pontos com a mira): grupos, ace ou jobs abaixo.
-- ----------------------------------------------------------------------------
Config.AdminCommand = 'correio'
Config.AdminAce     = 'gardencorreio.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

-- Trabalho de carteiro: quem pode pegar malotes ([job] = grau mínimo).
-- O convidado está liberado para testar. Tire a linha para deixar só o job carteiro.
Config.Carteiro = {
    Jobs        = { carteiro = 0, convidado = 0, tester = 0 },
    PayPerItem  = 1.50,     -- pagamento por carta/encomenda entregue no malote
    PayNpc      = 0.80,     -- pagamento por encomenda da própria agência (quando não há cartas de jogadores)
    NpcJobs     = true,     -- sem cartas de jogadores, a agência oferece encomendas dela para entregar
    NpcParcels  = { 3, 6 }, -- quantas encomendas da agência por malote
    MaxPerBag   = 12,       -- máximo de itens num malote
    TimeLimit   = 30,       -- minutos para entregar; passou disso o correio entrega sozinho
    Prop        = 'p_cs_satchel01x',   -- malote no ombro
    -- endereços extras para as encomendas da agência (além dos pontos cadastrados)
    Addresses   = {
        { coords = vector3(-281.11, 793.66, 118.48), label = { pt = 'Rua principal de Valentine', en = 'Valentine main street' } },
    },
}

-- ----------------------------------------------------------------------------
-- Interação
-- ----------------------------------------------------------------------------
Config.InteractKey   = 0x8AAA0AD4   -- ALT (com Garden-UI: SEGURE ALT e escolha a opção)
Config.InteractLabel = 'ALT'
Config.InteractDist  = 2.0
Config.MoneyType     = 'cash'
Config.MoneyLabel    = 'Gardens'
Config.ImagePath     = 'nui://rsg-inventory/html/images/'
Config.RegisterItems = true         -- cria sozinho os itens que ainda não existem no rsg-core

-- Caixa Postal: cada personagem ganha um código (ex.: VL-4821). Ninguém aparece em lista pública.
Config.CodeLetters = 'ABCDEFGHJKLMNPRSTUVWXZ'
Config.MaxContacts = 60

-- ----------------------------------------------------------------------------
-- Preços (em Config.MoneyLabel)
-- ----------------------------------------------------------------------------
Config.Prices = {
    Letter        = 0.25,    -- carta (inclui o selo)
    Registered    = 0.20,    -- extra: carta registrada (aviso quando for lida)
    Anonymous     = 0.50,    -- extra: carta anônima
    TelegramWord  = 0.05,    -- telegrama: por palavra
    TelegramMin   = 0.30,    -- telegrama: preço mínimo
    ParcelBase    = 0.50,    -- encomenda: taxa fixa
    ParcelPerKg   = 0.15,    -- encomenda: por kg
    MoneyFee      = 0.02,    -- encomenda com dinheiro: 2% do valor
    Pigeon        = 6.00,    -- pombo-correio domado (item)
    PigeonFeed    = 0.20,    -- ração do pombo (cada envio gasta 1)
    BoardPerDay   = 0.50,    -- mural: por dia de anúncio
    NoticePaper   = 0.10,    -- mural: papel de anúncio em branco (comprado no mural, ALT)
}

-- Papéis (textura em html/img/paper_*.jpg) e selos adesivos (cor do selo). O papel perfumado usa um perfume do inventário.
Config.Papers = {
    { id = 'simples',   price = 0.00, label = { pt = 'Papel simples', en = 'Plain paper' } },
    { id = 'fino',      price = 0.15, label = { pt = 'Papel fino', en = 'Fine paper' } },
    { id = 'pergaminho', price = 0.30, label = { pt = 'Pergaminho', en = 'Parchment' } },
    { id = 'perfumado', price = 0.40, label = { pt = 'Papel perfumado', en = 'Scented paper' }, perfume = true },
}
Config.Seals = {
    { id = 'vermelho', color = '#9d1f24', label = { pt = 'Vermelho', en = 'Red' } },
    { id = 'vinho',    color = '#5c1530', label = { pt = 'Vinho', en = 'Wine' } },
    { id = 'verde',    color = '#2f5d3a', label = { pt = 'Verde', en = 'Green' } },
    { id = 'azul',     color = '#1f3f6d', label = { pt = 'Azul', en = 'Blue' } },
    { id = 'preto',    color = '#1c1b1d', label = { pt = 'Preto', en = 'Black' } },
    { id = 'dourado',  color = '#b8892d', label = { pt = 'Dourado', en = 'Gold' } },
}
Config.SealPrice = 0.10

-- Itens de perfume que deixam a carta perfumada (Garden Perfumaria ou qualquer outro).
-- Se a pessoa tiver um destes, escolhe qual perfume vai na carta (não gasta o perfume).
Config.PerfumeItems = { 'gperf_perfume' }   -- o nome do perfume (info.name) vai escrito no topo da carta

-- ----------------------------------------------------------------------------
-- Tempo de entrega
--   Mesma agência: Local. Entre agências: Base + PerKm por km de distância.
-- ----------------------------------------------------------------------------
Config.Delivery = {
    Local   = 1.5,   -- minutos
    Base    = 2.0,   -- minutos
    PerKm   = 1.2,   -- minutos por km
    Max     = 12.0,  -- teto em minutos
    Check   = 15,    -- segundos entre conferências do servidor
}

Config.Limits = {
    Subject      = 60,
    Body         = 1500,
    TelegramWords = 30,
    ParcelStacks = 5,
    ParcelMaxKg  = 25.0,
    BoardTitle   = 50,
    BoardBody    = 400,
    BoardMaxDays = 7,
    BoardPerChar = 2,
}

-- ----------------------------------------------------------------------------
-- Pombo-correio
-- ----------------------------------------------------------------------------
-- Loja do Correio (ponto "pigeon"): tudo que se compra lá. Adicione qualquer item aqui.
-- Os itens de Config.Steal.Items (canivete etc.) NUNCA são vendidos aqui, mesmo se estiverem na lista.
-- Carta e telegrama não entram: eles nascem quando a pessoa manda (com o número de registro).
Config.Shop = {
    { item = 'gco_pombo',       price = 6.00, max = 1 },    -- pombo domado (escrever e mandar cartas)
    { item = 'gco_racao_pombo', price = 0.20, max = 20 },   -- cada voo gasta 1
    { item = 'gco_anuncio',     price = 0.10, max = 10 },   -- papel de anúncio (escreve e prega no mural)
}

Config.Pigeon = {
    Item        = 'gco_pombo',
    FeedItem    = 'gco_racao_pombo',
    Model       = 'a_c_pigeon',
    Minutes     = { 1.0, 2.5 },   -- tempo de voo até o destinatário
    Cooldown    = 4,              -- minutos até o pombo voltar e poder voar de novo
    StormDelay  = 0.5,            -- chance de atrasar com chuva/tempestade
    WaitOutside = 30,             -- segundos para quem recebe ir ao ar livre
    Retries     = 3,              -- tentativas antes de deixar a carta na agência
    RetryAfter  = 2,              -- minutos entre tentativas
    LandDistance = 2.5,           -- a que distância do jogador ele pousa
    -- marcação no mapa enquanto o pombo voa até você e fica esperando pousado
    Blip = { Enabled = true, Sprite = 'blip_scm_letter', Style = 'BLIP_STYLE_OBJECTIVE', Pulse = true },
}

-- ----------------------------------------------------------------------------
-- Pontos (cada serviço no seu lugar, cadastrados com a mira em /correio)
--   letters   = balcão de cartas: escrever carta e retirar cartas
--   telegraph = telégrafo: mandar e retirar telegramas
--   parcels   = encomendas (NPC): mandar e retirar encomendas, sacar o "a cobrar"
--   mailbox   = caixa de correio: mandar e retirar cartas
--   pigeon    = pombos domados: comprar pombo e ração
--   board     = mural da cidade: ler e pregar anúncios
--   carteiro  = posto do carteiro: pegar malotes
-- No 1º start, cada tipo que ainda não existir ganha 1 ponto de teste na
-- estação de Valentine (com blip), para os players testarem. Depois é só mover.
-- ----------------------------------------------------------------------------
Config.PointTypes = {
    -- RETIRADA (só retirar; escrever é pelo pombo domado)
    letters   = { npc = 'u_m_m_valtownfolk_01', blip = 'blip_post_office',        label = { pt = 'Correio · Retirada', en = 'Post · Pick up' },        prompt = { pt = 'Retirar cartas', en = 'Pick up letters' } },
    telegraph = { npc = 'u_m_m_valtownfolk_01', blip = 'blip_ambient_telegraph',  label = { pt = 'Telégrafo', en = 'Telegraph' },                     prompt = { pt = 'Retirar telegramas', en = 'Pick up telegrams' } },
    parcels   = { npc = 'a_m_m_valtownfolk_01', blip = 'blip_post_office_rec',    label = { pt = 'Encomendas', en = 'Parcels' },                       prompt = { pt = 'Retirar encomendas', en = 'Pick up parcels' } },
    mailbox   = { npc = '', prop = 'p_mailbox01x', blip = '',                     label = { pt = 'Caixa de Correio', en = 'Mailbox' },                prompt = { pt = 'Retirar cartas', en = 'Pick up letters' } },
    -- COMPRA (pombo, ração, papel de anúncio)
    pigeon    = { npc = 'a_m_m_valtownfolk_01', blip = 'blip_shop_market_stall',  label = { pt = 'Loja do Correio', en = 'Post Shop' },                prompt = { pt = 'Comprar', en = 'Buy' } },
    -- MURAL (ler e pregar o papel de anúncio)
    board     = { npc = '', prop = 'mp005_p_mp_bountyboard01x', blip = 'blip_proc_bounty_poster', label = { pt = 'Mural da Cidade', en = 'Town Board' }, prompt = { pt = 'Ler o mural', en = 'Read the board' } },
    -- EMPREGO (carteiro)
    carteiro  = { npc = 's_m_m_valcowpoke_01', blip = 'blip_ambient_coach',       label = { pt = 'Emprego · Carteiro', en = 'Job · Mail Carrier' },    prompt = { pt = 'Pegar malote', en = 'Take a mailbag' } },
}
-- Cada ponto pode ser: 'npc' (atendente), 'prop' (objeto: caixa de correio, quadro...) ou 'ponto' (só o lugar,
-- sem criar nada; use um balcão/objeto que já existe no mapa). Escolha no /correio.
Config.PointModes = { 'npc', 'prop', 'ponto' }
-- false = cartas só pelo pombo domado (item); os balcões só RETIRAM. true = volta a escrever/mandar no balcão (modo antigo)
Config.CounterWrite = false
Config.NpcFallback = { 'u_m_m_valtownfolk_01', 'a_m_m_valtownfolk_01', 's_m_m_valcowpoke_01' }

-- Pontos de teste (só são criados se ainda não existir nenhum ponto daquele tipo)
Config.Demo = {
    Enabled = true,
    Region  = 'Valentine',
    Points  = {
        letters   = vector4(-171.80, 627.30, 114.03, 236.0),
        telegraph = vector4(-173.60, 625.20, 114.03, 236.0),
        parcels   = vector4(-175.40, 623.10, 114.03, 236.0),
        carteiro  = vector4(-177.20, 621.00, 114.03, 236.0),
        mailbox   = vector4(-168.40, 633.20, 114.03, 236.0),
        pigeon    = vector4(-166.20, 634.90, 114.03, 236.0),
        board     = vector4(-164.60, 637.20, 114.03, 236.0),
    },
}

Config.BoxCommand = 'caixapostal'   -- /caixapostal abre a sua Caixa Postal (código, agenda, saldo, o que está a caminho)

-- ----------------------------------------------------------------------------
-- Itens (criados sozinhos no rsg-core se não existirem)
-- ----------------------------------------------------------------------------
Config.Items = {
    { name = 'gco_carta',       label = { pt = 'Carta', en = 'Letter' },                       image = 'generic_envelope.png',   weight = 20,  unique = true, useable = true,
      desc = { pt = 'Uma carta. Use para ler.', en = 'A letter. Use it to read.' } },
    { name = 'gco_telegrama',   label = { pt = 'Telegrama', en = 'Telegram' },                 image = 'gco_telegrama.png', weight = 10,  unique = true, useable = true,
      desc = { pt = 'Um telegrama. Use para ler.', en = 'A telegram. Use it to read.' } },
    { name = 'gco_pombo',       label = { pt = 'Pombo-correio', en = 'Carrier Pigeon' },       image = 'animal_pigeon.png',      weight = 400, unique = false, useable = true,
      desc = { pt = 'Pombo domado na gaiola. Use ao ar livre para mandar uma carta a um contato.', en = 'Tamed pigeon in a cage. Use it outdoors to send a letter to a contact.' } },
    { name = 'gco_anuncio',     label = { pt = 'Papel de anúncio', en = 'Notice paper' },     image = 'gco_anuncio.png', weight = 10,  unique = true, useable = true,
      desc = { pt = 'Use para escrever o anúncio. Depois prenda no mural (ALT no mural).', en = 'Use it to write the notice. Then pin it on the board (ALT at the board).' } },
    { name = 'gco_racao_pombo', label = { pt = 'Ração de pombo', en = 'Pigeon Feed' },         image = 'gco_racao_pombo.png',    weight = 50,  unique = false, useable = false,
      desc = { pt = 'Cada voo do pombo gasta uma.', en = 'Each pigeon flight uses one.' } },
}
Config.LetterItem   = 'gco_carta'
Config.TelegramItem = 'gco_telegrama'
Config.NoticeItem   = 'gco_anuncio'
-- Roubar anúncio do mural: quem tem um destes itens vê "Arrancar" nos anúncios dos outros.
-- O anúncio sai do mural e vai para a bolsa de quem arrancou (vira prova). O dono é avisado se estiver online.
Config.Steal = {
    Enabled = true,
    Items   = { 'gil_canivete', 'weapon_melee_knife' },   -- qualquer um destes serve (canivete vem do Garden-Ilegal)
    Notify  = true,                                       -- avisa o dono do anúncio
}   -- papel de anúncio: compra no mural, escreve na bolsa, prega no mural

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
