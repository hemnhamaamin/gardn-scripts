Config = {}

-- ============================================================================
--  Garden Rádio · Garden Studios
--  A rede de comunicação da cidade:
--    • ANTENAS (3 ou mais, nos telhados): seguram a rede. Perdem vida com o
--      tempo e precisam ser consertadas. Antena no zero = região SEM SINAL
--      (telefones, rádios e transmissões param ali).
--    • ESTÚDIO: quem fala dentro do estúdio sai AO VIVO nos postes e rádios.
--      Comunicado oficial (prefeito) toca o sino antes e aparece na tela.
--    • POSTES COM ALTO-FALANTE: espalhados nas ruas, cada um com seu raio.
--    • RÁDIO DE MESA (item): o jogador coloca no comércio dele. Toca as
--      transmissões ao vivo e, quando ninguém está no ar, a programação
--      gravada (o MP3 da semana).
--    • TELEFONES FIXOS: de um ponto para outro, com lista telefônica.
--    • EMPREGO de técnico: consertar antenas e postes e ganhar dinheiro.
-- ============================================================================

-- Idioma padrão: 'pt' = Português | 'en' = English (cada pessoa troca no botão PT/EN)
Config.Language = 'pt'

-- Nome da estação (aparece na tela de quem escuta). Também dá pra trocar no /radio → Estação.
Config.StationName = "Radio Saint Denis"

-- ----------------------------------------------------------------------------
-- Permissões
-- ----------------------------------------------------------------------------
Config.BatchCommand = 'radio_postes'                  -- staff: marcar vários postes de alto-falante voando (clique marca, G salva)
Config.AdminCommand = 'radio'                         -- painel: pontos, rádios, estação, registro
Config.AdminAce     = 'gardenradio.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

-- Quem pode ENTRAR NO AR em um estúdio do tipo "rádio" ([job] = grau mínimo).
-- Cada estúdio pode ter a própria lista no painel; vazio = usa esta.
Config.RadioJobs    = { radialista = 0, radio = 0, tester = 0 }
-- Quem pode fazer COMUNICADO OFICIAL (estúdio do tipo "oficial").
Config.OfficialJobs = { prefeitura = 0, prefeito = 0, governo = 0, tester = 0 }

-- ----------------------------------------------------------------------------
-- Interação (ALT segurado mostra as opções — Garden-UI)
-- ----------------------------------------------------------------------------
Config.Keys = {
    Interact = 0x8AAA0AD4, InteractLabel = 'ALT',
    Place    = 0x07CE1E61, PlaceLabel    = 'LMB',   -- clique esquerdo
    Cancel   = 0xF84FA74F, CancelLabel   = 'RMB',   -- clique direito
}
Config.MoneyType     = 'cash'
Config.MoneyLabel    = '$'
Config.ImagePath     = GardenImagePath or 'nui://rsg-inventory/html/images/'
Config.RegisterItems = true          -- cria sozinho os itens que ainda não existem no rsg-core

-- ----------------------------------------------------------------------------
-- Modelos (os seus props primeiro; se não existir, usa o próximo da lista)
-- ----------------------------------------------------------------------------
Config.Models = {
    antena    = { 'p_telephonepolenbx04x' },   -- modelo próprio? coloque o nome dele na frente / your own model goes first
    poste     = { 'p_lamptelegraphpole01x' },   -- 26/11: garden_poste_radio tirado (crashava). Postes agora são os nativos do mapa (Config.Post.Native)
    telefone  = { 'p_phoneantique01x' },
    radio     = { 'p_gramophone01x', 'p_phoneset01x' },
    estudio   = { 'p_crackpotmicrophone01x' },
    loja      = { 'p_table03x' },
    emprego   = { 'p_table03x' },
}

-- ----------------------------------------------------------------------------
-- Ajuste de cada prop (Garden Studios · garden_radio_props.ytyp)
--   Só vale para o modelo com esse nome; os props do jogo usam o padrão.
--   light = luz de status (antena), a partir da base do prop
--   reach = distância para aparecer o ALT (consertar / usar)
--   wall  = gruda na parede: no /radio, mire na parede e ele encaixa sozinho
--   face  = giro da rádio de mesa ao colocar (0 = virada para quem coloca)
-- ----------------------------------------------------------------------------
Config.Props = {
    garden_antena      = { light = vector3(0.0, 0.0, 23.9), reach = 6.5 },   -- torre de 24 m, base de 8 m
    garden_poste_radio = { reach = 2.5 },                                     -- poste de 7,7 m com sirene
    garden_telefone    = { wall = true, reach = 1.5 },                        -- telefone de parede (0,92 m)
    garden_radio       = { face = 0.0 },                                      -- rádio de mesa (25 cm)
}

-- ----------------------------------------------------------------------------
-- Tipos de ponto (/radio → Pontos)
-- ----------------------------------------------------------------------------
--  Igual ao Garden-Correio: cada ponto tem UMA função (cadastro no /radio, uso no mundo com ALT).
--  Cada ponto pode ser 'npc' (atendente), 'prop' (objeto) ou 'ponto' (só o lugar: o objeto já está no mapa).
Config.PointTypes = {
    antena   = { label = { pt = 'Antena', en = 'Antenna' }, icon = 'antenna', blip = 'blip_ambient_telegraph', mode = 'prop' },
    poste    = { label = { pt = 'Poste com alto-falante', en = 'Loudspeaker post' }, icon = 'speaker', mode = 'prop' },
    telefone = { label = { pt = 'Telefone', en = 'Telephone' }, icon = 'phone', mode = 'prop' },
    estudio  = { label = { pt = 'Estúdio de transmissão', en = 'Broadcast studio' }, icon = 'mic', blip = 'blip_ambient_telegraph', mode = 'prop' },
    -- LOJA DA RÁDIO: tirada em 23/11/2026. Só o emprego funciona; rádio, telefone e fitas são exclusivos do VIP.
    -- EMPREGO: técnico da rádio (bater o ponto, kits, estado da rede)
    emprego  = { label = { pt = 'Emprego · Técnico da rádio', en = 'Job · Radio technician' }, icon = 'wrench', blip = 'blip_ambient_telegraph', mode = 'npc', npc = 's_m_m_valcowpoke_01',
                 prompt = { pt = 'Falar com o chefe da rádio', en = 'Talk to the radio boss' } },
}
Config.NpcFallback = { 'u_m_m_valtownfolk_01', 'a_m_m_valtownfolk_01' }

-- ----------------------------------------------------------------------------
-- Antenas
--   Vida 100 → 0 em DecayHours (o tempo conta mesmo com o servidor desligado).
--   Cada antena cobre um RAIO. Um telefone/rádio/poste/estúdio só funciona se
--   estiver dentro do raio de pelo menos UMA antena com vida > 0.
--   Sem nenhuma antena cadastrada, a rede funciona em todo lugar.
-- ----------------------------------------------------------------------------
-- Distância em que cada prop/NPC da rádio aparece (longe disso não carrega, para não pesar)
Config.StreamDist = {
    antena   = 200.0,   -- torre alta: aparece de mais longe
    poste    = 90.0,
    telefone = 40.0,
    estudio  = 50.0,
    loja     = 50.0,
    emprego  = 50.0,
    default  = 60.0,
}

Config.Antenna = {
    DecayHours  = 48,        -- horas para ir de 100 a 0
    Radius      = 650.0,     -- raio padrão de cobertura (dá pra mudar em cada antena)
    Weak        = 25,        -- abaixo disso: sinal fraco (chiado nas rádios)
    Warn        = 40,        -- abaixo disso: avisa os técnicos em serviço
    Light       = vector3(0.0, 0.0, 9.0),  -- luz de status dos props do jogo (o garden_antena usa Config.Props)
    ShowLight   = true,
}

-- Postes: também perdem vida (emprego), mas NUNCA param de funcionar.
Config.Post = {
    Native      = true,      -- 26/11: o alto-falante fica nos postes de energia/telégrafo do próprio mapa (sem criar objeto).
                             --   Staff: encoste no poste e segure ALT → Cadastrar alto-falante. (O /radio_postes voando também serve.)
    PoleModels  = { 'p_lamptelegraphpole01x', 'p_telegraphpole01x', 'p_telegraphpole02x', 'p_telegraphpole03x', 'p_telegraphpole04x',
                    'p_telegraphpole05x', 'p_telegraphpole06x', 'p_telephonepolenbx01x', 'p_telephonepolenbx02x', 'p_telephonepolenbx03x',
                    'p_telephonepolenbx04x', 'p_powerpole01x', 'p_powerpole02x', 'p_powerpole03x', 'p_telephonepole01x', 'p_telephonepole02x' },
    -- 27/11: /radio_postes_auto (staff) liga a varredura: anda/voa pela cidade e todo poste nativo da lista acima
    -- que aparecer por perto vira alto-falante sozinho (só os modelos da lista, nada de árvore).
    AutoScan    = { Radius = 140.0, Every = 4000, MinGap = 50.0, Max = 400 },   -- 27/11: 4 s entre lotes (era 1,5 s)
    PoleMinHeight = 4.5,     -- sem estar na lista: qualquer objeto com pelo menos essa altura (m)...
    PoleMaxWidth  = 1.8,     -- ...e no máximo essa largura conta como poste
    DecayHours  = 96,
    Radius      = 45.0,      -- raio padrão do som (dá pra mudar em cada poste)
    MinSpacing  = 50.0,      -- 27/11: distância mínima entre dois alto-falantes (o som de um já cobre a volta). /radio_postes_limpar usa isso
}

-- ----------------------------------------------------------------------------
-- Transmissão ao vivo (voz pelo pma-voice)
-- ----------------------------------------------------------------------------
-- Mesa de som do estúdio (28/11): fundo musical e músicas por LINK direto (mp3, ogg, m4a, wav)
--   Só quem está no ar mexe. Nada é hospedado no servidor: cada ouvinte toca o link.
--   YouTube/Spotify não tocam (não são arquivo de áudio).
Config.Deck = {
    Enabled      = true,
    Volume       = 0.75,   -- volume máximo da música em quem escuta (o raio do poste/rádio diminui junto da voz)
    Monitor      = 0.45,   -- quanto o locutor ouve no estúdio (retorno)
    BedDefault   = 30,     -- volume inicial do fundo musical (0 a 100)
    TrackDefault = 80,     -- volume inicial das músicas (0 a 100)
    MaxQueue     = 40,
    MaxLib       = 80,     -- links salvos na biblioteca do estúdio
}

Config.Broadcast = {
    StudioRadius = 4.0,      -- saiu disso: sai do ar sozinho
    MaxMinutes   = 30,       -- tempo máximo no ar
    Volume       = 0.85,     -- volume máximo da voz em quem escuta (0.0 a 1.0)
    MinVolume    = 0.20,     -- na borda do raio
    RadioRange   = 14.0,     -- raio em volta de uma rádio de mesa ligada
    OfficialOverrides = true,-- comunicado oficial tira o programa da rádio do ar
    Chime        = true,     -- sino antes do comunicado oficial
    Submix       = false,    -- true = aplica o filtro de rádio do pma-voice na voz (afeta também quem está perto do estúdio)
}

-- ----------------------------------------------------------------------------
-- Programação gravada (toca SÓ nas rádios de mesa quando ninguém está no ar)
--   Coloque os MP3 em html/audio/ e liste aqui. Trocou o arquivo da semana?
--   /radio → Estação → "Atualizei o arquivo" (todo mundo baixa a versão nova).
--   Todas as rádios tocam sincronizadas (mesmo ponto da gravação).
-- ----------------------------------------------------------------------------
-- ----------------------------------------------------------------------------
-- 06/12 · ESTÚDIO DA RÁDIO (site radio.gardenstudios.site) / RADIO STUDIO (website)
--   Lá você monta, ouve e põe o programa no ar escolhendo onde toca
--   (rádios de mesa, postes ou os dois). O servidor confere a cada Poll segundos.
--   Locutor ao vivo no estúdio do jogo tem prioridade: o programa fica mudo enquanto ele fala.
--   Fora do ar no site: volta a programação gravada abaixo (radio_semana.mp3).
-- ----------------------------------------------------------------------------
Config.Estudio = {
    Enabled = true,
    Url     = '',   -- opcional: site do estúdio ao vivo / optional live studio website
    Poll    = 15,        -- segundos entre cada conferida / seconds between checks
    Volume  = 0.60,      -- volume máximo do programa nos postes / max volume on the posts
}

Config.Music = {
    Enabled     = true,
    NeedsSignal = true,      -- sem antena na região: só chiado
    Volume      = 0.55,      -- volume máximo (0.0 a 1.0)
    Tracks = {
        { file = 'radio_semana.mp3', label = { pt = 'Notícias da semana', en = 'News of the week' } },
    },
}

-- ----------------------------------------------------------------------------
-- FITAS CASSETE (rádio de mesa)
--   Cada rádio tem 2 modos (botão TUNE da tela: R = Rádio | F = Fita):
--     • RÁDIO → transmissão ao vivo; sem ninguém no ar, a programação gravada acima.
--     • FITA  → toca a fita colocada na rádio (passar, voltar, pausar, parar, ejetar).
--   A fita é um ITEM: o jogador coloca a fita dele na rádio e ela fica lá até alguém ejetar.
--   Músicas de cada fita: html/audio/fitas/<pasta>/01.mp3, 02.mp3... e os nomes na lista 'tracks' abaixo (mesma ordem).
--   Colocou ou trocou música? Reinicie o script ou /radio → Estação → "Atualizei o arquivo".
--   ATENÇÃO: as músicas são baixadas por todos os jogadores. Prefira arquivos leves.
-- ----------------------------------------------------------------------------
Config.Tapes = {
    Enabled     = true,
    NeedsSignal = false,      -- false = a fita toca mesmo sem antena na região
    Volume      = 0.60,       -- volume máximo da fita (0.0 a 1.0)
    -- legend = true: fita lendária (rótulo preto na gaveta; não vende na loja, só sai pela história)
    -- As fitas não vêm com músicas: coloque os seus MP3 em html/audio/fitas/<pasta>/01.mp3, 02.mp3...
    -- (use só músicas que você tem direito de usar) e escreva os nomes em tracks.
    -- Tapes ship without music: put your own MP3s in html/audio/fitas/<folder>/01.mp3, 02.mp3...
    List = {
        { item = 'grd_fita1',    folder = 'fita1',    label = { pt = 'Fita 1', en = 'Tape 1' }, tracks = {} },
        { item = 'grd_fita2',    folder = 'fita2',    label = { pt = 'Fita 2', en = 'Tape 2' }, tracks = {} },
        { item = 'grd_fita3',    folder = 'fita3',    label = { pt = 'Fita 3', en = 'Tape 3' }, tracks = {} },
        { item = 'grd_fita4',    folder = 'fita4',    label = { pt = 'Fita 4', en = 'Tape 4' }, tracks = {} },
        { item = 'grd_fita5',    folder = 'fita5',    label = { pt = 'Fita 5', en = 'Tape 5' }, tracks = {} },
        { item = 'grd_fita1888', folder = 'fita1888', label = { pt = 'Fita lendária', en = 'Legendary tape' }, tracks = {}, legend = true },
    },
}

-- ----------------------------------------------------------------------------
-- Rádio de mesa (item)
-- ----------------------------------------------------------------------------
Config.Radio = {
    Item        = 'grd_radio',
    MaxPerPlayer = 2,        -- quantas rádios cada pessoa pode ter colocadas
    MaxAim      = 5.0,       -- distância para posicionar
    Hear        = 14.0,      -- até onde se ouve a música (raio padrão de uma rádio nova)
    -- 07/12 · só o dono mexe: ligar/desligar, volume, modo, frequência, fitas, músicas e raio (staff também pode)
    OnlyOwner   = true,
    -- 07/12 · raio do som que o dono escolhe na tela da rádio (o suficiente para cobrir um salão inteiro)
    RangeMin    = 6.0,
    RangeMax    = 30.0,
    OfficialCutsTape = true, -- comunicado OFICIAL (prefeito) corta a fita e toca em todas as rádios
    UiRange      = 8.0,      -- dentro desse raio aparece o botãozinho da rádio no canto da tela
    UiKey        = 0x760A9C6F, UiKeyLabel = 'G',  -- tecla que abre/fecha a tela da rádio (perto)
    EjectAnyone  = false,    -- false = só o dono da rádio pode ejetar
}

-- ----------------------------------------------------------------------------
-- Telefones fixos (chamada de voz pelo pma-voice)
-- ----------------------------------------------------------------------------
Config.Phone = {
    CoinItem    = 'grd_ficha', -- ficha que a pessoa DEPOSITA no telefone para ligar (false = cobra Price em dinheiro)
    Coins       = 1,         -- fichas por ligação (só é gasta quando atendem; ninguém atendeu = a ficha volta)
    Price       = 0.10,      -- só usado se CoinItem = false
    DialPause   = 2.5,       -- segundos parado depois do último número para completar a ligação
    RingSeconds = 30,        -- tempo tocando até desistir
    CordDist    = 2.5,       -- afastou do telefone: desliga (fio)
    RingHear    = 18.0,      -- até onde se ouve o telefone tocar
    MaxMinutes  = 15,        -- duração máxima de uma ligação
    CallBase    = 7000,      -- canal base do pma-voice para as ligações
    -- TELEFONE DE PAREDE (item): a pessoa compra, usa (clique duplo) e instala na parede de casa ou do comércio.
    -- Ganha um número novo na hora. A linha vale Days dias; depois a linha é desligada e o telefone sai da parede.
    -- Para ter linha de novo, compra outro telefone.
    Item        = 'grd_telefone',
    -- Ajuste padrão ao instalar (na hora dá para mudar com as teclas): Yaw = giro em graus, Depth = metros para fora da parede.
    -- A tela mostra "giro X° · fundo Y" enquanto você ajusta: achou o certo, anote aqui e todo telefone já sai assim.
    Place       = { Yaw = 0.0, Depth = 0.0 },
    Days        = 15,        -- dias de linha de cada telefone
    MaxOwned    = 3,         -- telefones instalados por personagem ao mesmo tempo
    Digits      = 4,         -- dígitos do número gerado
    PlaceDist   = 6.0,       -- distância máxima para instalar
    WarnHours   = 24,        -- avisa o dono quando faltar isso para a linha cair
    Categories  = {          -- categorias da lista telefônica
        { id = 'publico',  label = { pt = 'Serviços públicos', en = 'Public services' } },
        { id = 'comercio', label = { pt = 'Comércio', en = 'Shops' } },
        { id = 'saloon',   label = { pt = 'Salões e hotéis', en = 'Saloons & hotels' } },
        { id = 'casa',     label = { pt = 'Residências', en = 'Homes' } },
        { id = 'outro',    label = { pt = 'Outros', en = 'Others' } },
    },
}

-- ----------------------------------------------------------------------------
-- Emprego: técnico da rádio (ponto "emprego")
--   Qualquer um pode consertar com um kit (voluntário, sem pagamento).
--   Quem bate o ponto com o chefe da rádio recebe por cada conserto.
-- ----------------------------------------------------------------------------
Config.Job = {
    Open        = false,     -- 27/11: emprego só pela Central de Empregos (Garden-Empregos) · true = qualquer pessoa pode trabalhar
    Jobs        = { tecnico = 0, tester = 0 },   -- antes: radialista e convidado também
    PayAntenna  = 1.50,      -- 29/11: era 4.00 · antena consertada do zero (paga proporcional ao que consertou)
    PayPost     = 0.30,      -- 29/11: era 0.80 · poste consertado do zero (são centenas de postes: paga pouco cada)
    PayMin      = { antena = 0.60, poste = 0.12 },   -- 29/11: era 2.00/0.30 · piso por conserto
    HourCap     = 6.00,      -- 27/11: teto por técnico por hora (consertos). 29/11: com os valores menores dá ~20 consertos.
    AfterCap    = 0.30,      -- 29/11: passou do teto, ainda recebe 30% (era zero) · 0 = volta a não pagar
                             --   Ainda passa pelo teto 'servico' do Garden-Banco ($10/h para todos os serviços da cidade).
    MinRepair   = 15,        -- só dá para consertar se perdeu pelo menos isso de vida
    FreeKits    = 10,        -- em serviço: pega até X kits de graça por turno
    Kit         = 'grd_kit',
    -- MAPA DA REDE: o técnico compra com o chefe da rádio e ganha os kits junto. Usar o mapa liga/desliga
    -- todos os postes e antenas no mapa (aro = bom · cheio = precisa de conserto · X = fora do ar).
    Map         = { Item = 'grd_mapa', Price = 5.00, Kits = 5 },
    -- Em serviço: pontinhos no mapa em todas as antenas e postes (cor = vida)
    MapDots = {
        Enabled      = true,                        -- false = só mostra o que precisa de conserto
        Sprite       = 'blip_ambient_ped_small',    -- pontinho
        ScaleAntenna = 0.9,
        ScalePost    = 0.6,
        ColorOk      = 'BLIP_MODIFIER_MP_COLOR_32', -- em bom estado
        ColorRepair  = 'BLIP_MODIFIER_MP_COLOR_8',  -- precisa de conserto
        ColorOff     = 'BLIP_MODIFIER_MP_COLOR_2',  -- no zero (antena fora do ar)
    },
}

-- Loja da Rádio: DESLIGADA (23/11/2026). Rádio de mesa, telefone e fitas saem só pelo VIP (Bufunfas).
-- Kit de reparo vem do emprego (mapa da rede + kits do turno); lista e ficha de telefone ficam no Market.
Config.Shop = {}

-- ----------------------------------------------------------------------------
-- Itens (criados sozinhos no rsg-core). Troque a imagem pela sua (rsg-inventory/html/images).
-- ----------------------------------------------------------------------------
Config.Items = {
    { name = 'grd_mapa', image = 'document_map_generic.png', weight = 100, useable = true,
      label = { pt = 'Mapa da rede da rádio', en = 'Radio network map' },
      desc  = { pt = 'Mostra no mapa todas as antenas e todos os postes de alto-falante, e quais precisam de conserto. Use para ligar e desligar.', en = 'Shows every antenna and loudspeaker post on the map, and which ones need repair. Use it to turn it on and off.' } },
    { name = 'grd_radio', image = 'grd_radio.png', weight = 2500, useable = true,
      label = { pt = 'Rádio de mesa', en = 'Table radio' },
      desc  = { pt = 'Use para colocar no seu comércio. Toca as transmissões e a programação da semana.', en = 'Use it to place it in your shop. Plays broadcasts and the weekly program.' } },
    { name = 'grd_telefone', image = 'grd_telefone.png', weight = 3000, useable = true,
      label = { pt = 'Telefone de parede', en = 'Wall telephone' },
      desc  = { pt = 'Use para instalar na parede da sua casa ou comércio. Vem com número próprio e 15 dias de linha.', en = 'Use it to install it on the wall of your home or shop. Comes with its own number and 15 days of line.' } },
    { name = 'grd_kit', image = 'grd_kit.png', weight = 600,
      label = { pt = 'Kit de reparo de rádio', en = 'Radio repair kit' },
      desc  = { pt = 'Fios, válvulas e parafusos. Gasta 1 por conserto de antena ou poste.', en = 'Wires, valves and bolts. One per antenna or post repair.' } },
    { name = 'grd_lista', image = 'grd_lista.png', weight = 150, useable = true,
      label = { pt = 'Lista telefônica', en = 'Phone book' },
      desc  = { pt = 'Todos os telefones da cidade.', en = 'Every telephone in town.' } },
    { name = 'grd_ficha', image = 'grd_ficha.png', weight = 5,
      label = { pt = 'Ficha de telefone', en = 'Telephone token' },
      desc  = { pt = 'Deposite no telefone para fazer uma ligação.', en = 'Drop it in the telephone to make a call.' } },
    { name = 'grd_fita1', image = 'grd_fita1.png', weight = 120,
      label = { pt = "Fita cassete · Saint Denis Parlour", en = "Cassette tape · Saint Denis Parlour" },
      desc  = { pt = 'Coloque numa rádio de mesa para tocar as músicas da fita.', en = 'Put it in a table radio to play the tape.' } },
    { name = 'grd_fita2', image = 'grd_fita2.png', weight = 120,
      label = { pt = "Fita cassete · Mill Street Rag", en = "Cassette tape · Mill Street Rag" },
      desc  = { pt = 'Coloque numa rádio de mesa para tocar as músicas da fita.', en = 'Put it in a table radio to play the tape.' } },
    { name = 'grd_fita3', image = 'grd_fita3.png', weight = 120,
      label = { pt = "Fita cassete · Velvet Lantern", en = "Cassette tape · Velvet Lantern" },
      desc  = { pt = 'Coloque numa rádio de mesa para tocar as músicas da fita.', en = 'Put it in a table radio to play the tape.' } },
    { name = 'grd_fita4', image = 'grd_fita4.png', weight = 120,
      label = { pt = "Fita cassete · Starlit Serenades", en = "Cassette tape · Starlit Serenades" },
      desc  = { pt = 'Coloque numa rádio de mesa para tocar as músicas da fita.', en = 'Put it in a table radio to play the tape.' } },
    { name = 'grd_fita5', image = 'grd_fita5.png', weight = 120,
      label = { pt = "Fita cassete · The Old Opera Hall", en = "Cassette tape · The Old Opera Hall" },
      desc  = { pt = 'Coloque numa rádio de mesa para tocar as músicas da fita.', en = 'Put it in a table radio to play the tape.' } },
    { name = 'grd_fita1888', image = 'grd_fita1888.png', weight = 120,
      label = { pt = 'Fita cassete · 1888', en = 'Cassette tape · 1888' },
      desc  = { pt = 'Coloque numa rádio de mesa para tocar as músicas da fita.', en = 'Put it in a table radio to play the tape.' } }
}

-- ----------------------------------------------------------------------------
-- Conserto (sem minijogo: barra de progresso com tempo)
-- ----------------------------------------------------------------------------
Config.Repair = {
    Minigame     = true,                         -- 28/11: conserto com minijogo (uma letra por parafuso); false = só a barra
    Seconds      = { antena = 30, poste = 30 },  -- tempo do conserto (segundos). Nesse tempo os minijogos vêm um atrás do outro
    -- Bônus: cada minijogo concluído dentro do tempo soma PerRound no pagamento, até Max (1.0 = dobra).
    Bonus        = { PerRound = 0.10, Max = 1.0, MaxRounds = 12, RoundMinSecs = 1.5 },
    Bolts        = { antena = 5, poste = 3 },   -- parafusos (aperte a tecla certa)
    BoltTime     = 2.2,                          -- segundos por parafuso (vai diminuindo)
    TuneHold     = 1.6,                          -- segundos segurando a onda certa
    TuneTime     = 25,                           -- tempo limite da sintonia
    Scenario     = 'WORLD_HUMAN_CROUCH_INSPECT', -- animação enquanto conserta
}

-- ----------------------------------------------------------------------------
-- FREQUÊNCIA: a rádio pode ser sintonizada numa frequência (botão FREQ, ao lado de Rádio/Fita).
-- O estúdio pode transmitir numa frequência: aí SÓ as rádios nessa frequência escutam (os postes não tocam).
-- Sem frequência (0) = transmissão aberta, como sempre foi.
-- Voz disfarçada: quem escuta não vê o nome do locutor nem o estúdio, e a voz passa pelo filtro de rádio
-- do sistema de voz (se o seu sistema de voz tiver o filtro 'radio' ligado em Config.Broadcast).
-- ----------------------------------------------------------------------------
Config.Freq = { Min = 88.0, Max = 108.0, Step = 0.1 }
