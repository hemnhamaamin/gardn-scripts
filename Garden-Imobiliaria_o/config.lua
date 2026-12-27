-- ============================================================================
--  Garden-Imobiliaria · configuração
--  Casas vendidas pelo EXTERIOR. O interior é um interior nativo do mapa (ex.: Braithwaite)
--  e cada casa entra num ESPAÇO SEPARADO do servidor (routing bucket): o mesmo interior
--  vira quantas casas você quiser, cada uma com seus moradores, baú e cozinha.
--  Cadastro em jogo: /imobiliaria (admin + tester): casas, interiores, preços, códigos e corretores.
-- ============================================================================
Config = {}

Config.Language = 'pt'                       -- 'pt' ou 'en' (cada jogador troca na tela)
Config.AdminCommand = 'imobiliaria'
Config.AdminAce     = 'gardenimobiliaria.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

Config.MoneyLabel = '$'
Config.MoneyType  = 'cash'                   -- dinheiro na mão; o banco é pelo Garden-Banco (se ligado)
Config.InteractDist = 2.0                    -- distância da porta (ALT)
Config.BucketBase = 40000                    -- espaço separado de cada casa = BucketBase + id da casa
Config.ImagePath = GardenImagePath or 'nui://rsg-inventory/html/images/'

-- ---------------------------------------------------------------------------
-- Site (OPCIONAL): se você tiver um site com catálogo, o jogo lê as fotos e a descrição e manda status e preço
-- Ponha no server.cfg (deixe sem se não usar site):  set garden_imoveis_api "https://SEU-ENDERECO/api/public/imoveis"
--                       set garden_imoveis_sync "https://SEU-ENDERECO/api/imoveis/sync"
--                       set garden_imoveis_key "<chave do sync>"
-- ---------------------------------------------------------------------------
Config.Site = {
    BuyUrl    = '',  -- link da sua loja (ex.: Tebex) para o botão "Comprar no site" · '' = sem botão
    SyncEvery = 10,                                 -- minutos entre envios de status/preço para o site
    CacheMinutes = 5,                               -- quanto tempo o servidor guarda as páginas do site
}

-- ---------------------------------------------------------------------------
-- Itens (criados sozinhos no rsg-core se não existirem)
-- ---------------------------------------------------------------------------
Config.Items = {
    imv_catalogo    = { label = { pt = 'Catálogo de Imóveis', en = 'Property Catalog' }, image = 'document_catalogue.png', weight = 200, useable = true,
                        desc = { pt = 'A revista da imobiliária. Use para ver as casas e ligar os pontos no mapa.', en = 'The real estate magazine. Use it to see the houses and show them on the map.' } },
    imv_chave       = { label = { pt = 'Chave de Casa', en = 'House Key' }, image = 'imv_chave.png', weight = 20, unique = true,
                        desc = { pt = 'Abre a porta de uma casa. Trocar a fechadura invalida as cópias antigas.', en = 'Opens a house door. Changing the lock voids old copies.' } },
    imv_chave_mestra = { label = { pt = 'Chave Mestra da Imobiliária', en = 'Realty Master Key' }, image = 'imv_chave_mestra.png', weight = 30, unique = true,
                        desc = { pt = 'Só para corretores em serviço. Abre as casas à venda para mostrar aos clientes.', en = 'Brokers on duty only. Opens houses for sale to show clients.' } },
    imv_escritura   = { label = { pt = 'Escritura', en = 'Property Deed' }, image = 'document_horse_deed.png', weight = 10, unique = true, useable = true,
                        desc = { pt = 'Documento registrado no cartório. Use para ler.', en = 'Registered deed. Use it to read.' } },
    imv_upg_bau     = { label = { pt = 'Ampliação de Baú', en = 'Chest Upgrade' }, image = 'imv_upg_bau.png', weight = 500, useable = true,
                        desc = { pt = 'Use dentro da sua casa: o baú ganha mais peso e espaços.', en = 'Use inside your house: the chest gets more weight and slots.' } },
    imv_guardaroupa = { label = { pt = 'Guarda-roupa de Looks', en = 'Looks Wardrobe' }, image = 'imv_guardaroupa.png', weight = 2000, useable = true,
                        desc = { pt = 'Use dentro da sua casa: instala o guarda-roupa de looks (vestir os looks salvos no Camarim).', en = 'Use inside your house: installs the looks wardrobe (wear the looks saved at the Dressing Room).' } },
    imv_guardaroupa_geral = { label = { pt = 'Guarda-roupa Geral', en = 'Full Wardrobe' }, image = 'imv_guardaroupa_geral.png', weight = 3000, useable = true,
                        desc = { pt = 'Use dentro da sua casa: instala o guarda-roupa geral (troca qualquer peça de graça, trajes e looks).', en = 'Use inside your house: installs the full wardrobe (change any piece for free, outfits and looks).' } },
    imv_cozinha     = { label = { pt = 'Cozinha Planejada', en = 'Fitted Kitchen' }, image = 'imv_cozinha.png', weight = 3000, useable = true,
                        desc = { pt = 'Use dentro da sua casa para instalar a cozinha funcional (fogareiro do Garden-Cozinha).', en = 'Use inside your house to install the working kitchen (Garden-Cozinha stove).' } },
    -- móveis de casa (ver Config.Moveis)
    imv_bau_p       = { label = { pt = 'Baú P (100 kg)', en = 'Chest S (100 kg)' }, image = 'imv_bau_p.png', weight = 4000, useable = true,
                        desc = { pt = 'Baú de 100 kg e 50 espaços. Use para colocar onde quiser e escolher chave ou código.', en = '100 kg chest with 50 slots. Use it to place anywhere and pick a key or a code.' } },
    imv_bau_m       = { label = { pt = 'Baú M (200 kg)', en = 'Chest M (200 kg)' }, image = 'imv_bau_m.png', weight = 6000, useable = true,
                        desc = { pt = 'Baú de 200 kg e 100 espaços. Use para colocar onde quiser e escolher chave ou código.', en = '200 kg chest with 100 slots. Use it to place anywhere and pick a key or a code.' } },
    imv_bau_g       = { label = { pt = 'Baú G (300 kg)', en = 'Chest L (300 kg)' }, image = 'imv_bau_g.png', weight = 8000, useable = true,
                        desc = { pt = 'Baú de 300 kg e 150 espaços. Use para colocar onde quiser e escolher chave ou código.', en = '300 kg chest with 150 slots. Use it to place anywhere and pick a key or a code.' } },
    imv_escrivaninha = { label = { pt = 'Escrivaninha', en = 'Writing Desk' }, image = 'imv_escrivaninha.png', weight = 6000, useable = true,
                        desc = { pt = 'Use para colocar em casa. Escreva e mande cartas daqui, sem ir ao Correio.', en = 'Use it to place at home. Write and send letters from here, no trip to the Post Office.' } },
    -- penteadeira (abre a barbearia do Garden-Camarim de graça, dentro de casa)
    imv_penteadeira = { label = { pt = 'Penteadeira', en = 'Vanity' }, image = 'imv_penteadeira.png', weight = 5000, useable = true,
                        desc = { pt = 'Use para colocar em casa. Troque de cabelo e barba e pinte os fios no espelho, sem ir à barbearia.', en = 'Use it to place at home. Change hair and beard and dye it at the mirror, no trip to the barbershop.' } },
}

-- ---------------------------------------------------------------------------
-- Casas
-- ---------------------------------------------------------------------------
Config.Classes = {   -- do Catálogo de Propriedades do cofre
    A = { pt = 'Casarão', en = 'Mansion' },          B = { pt = 'Sobrado', en = 'Townhouse' },
    C = { pt = 'Apartamento', en = 'Apartment' },    D = { pt = 'Quarto de cortiço', en = 'Tenement room' },
    E = { pt = 'Endereço de fachada', en = 'Facade address' }, F = { pt = 'Loja', en = 'Shop' },
    G = { pt = 'Galpão', en = 'Warehouse' },         H = { pt = 'Quarto de hotel', en = 'Hotel room' },
}
Config.Stash = {
    Default = { A = { 400000, 60 }, B = { 200000, 40 }, C = { 100000, 30 }, D = { 40000, 15 }, E = { 120000, 30 }, F = { 300000, 50 }, G = { 1500000, 80 }, H = { 30000, 10 } },
    Upgrade = { weight = 100000, slots = 10 },   -- cada Ampliação de Baú soma isto
    MaxUpgrades = 5,
}
Config.Keys = {
    CopyPrice  = 2.0,      -- cópia de chave no menu da casa
    LockPrice  = 10.0,     -- trocar a fechadura (as cópias antigas param de abrir)
    MaxResidents = 6,      -- lista de moradores (entram sem chave)
}
Config.Knock = { Seconds = 90 }              -- quanto tempo quem bateu espera alguém abrir
Config.Blips = {                             -- só aparecem com o Catálogo aberto/ligado (um pontinho simples)
    Sale = { sprite = 'blip_ambient_quartermaster', color = 'BLIP_MODIFIER_MP_COLOR_32', scale = 0.55, icolor = 'green', label = { pt = 'Casa à venda', en = 'House for sale' } },
    Sold = { sprite = 'blip_ambient_quartermaster', color = '', scale = 0.45, icolor = 'red', label = { pt = 'Casa vendida', en = 'Sold house' } },
}

-- Guarda-roupa: como abrir o menu de roupas do seu servidor (rsg-appearance)
-- Guarda-roupa da casa abre o Garden-Camarim: 'looks' (vestir looks salvos) ou 'full' (geral: troca tudo de graça)
Config.Wardrobe = {
    Resource    = 'Garden-Camarim',
    GiftOnBuy   = true,     -- toda casa comprada ganha o guarda-roupa de LOOKS de brinde
    GrantSeconds = 120,
}

-- ---------------------------------------------------------------------------
-- VIP: código de resgate (a staff gera depois do pagamento) com prazo da escritura
-- ---------------------------------------------------------------------------
Config.Vip = {
    DefaultDays  = 30,     -- dias que um código dá
    WarnDays     = 7,      -- começa a avisar do despejo X dias antes de vencer
    WarnEvery    = 24,     -- horas entre avisos (carta no Correio + aviso ao entrar)
    GraceHours   = 0,      -- folga depois de vencer antes de despejar
    KeepStashDays = 15,    -- o baú do despejado fica guardado X dias no cartório (admin devolve)
    CodePrefix   = 'Garden-',
}

-- Venda normal (não VIP): sem prazo. Aluguel semanal opcional por casa.
Config.Rent = {
    WarnDays   = 2,        -- avisa X dias antes da semana vencer
    GraceDays  = 3,        -- dias de atraso tolerados antes do despejo
}

-- ---------------------------------------------------------------------------
-- Corretor de imóveis
-- ---------------------------------------------------------------------------
Config.Broker = {
    Jobs       = { corretor = 0, escrivao = 0 },   -- quem pode trabalhar ([job] = grau mínimo)
    DutyPoint  = vector3(2554.23, -1170.86, 53.68), -- ponto de bater o ponto (troque pelo da imobiliária; /imobiliaria mostra sua posição)
    DutyDist   = 3.0,
    Salary     = 0.5,      -- por pagamento (o corretor ganha mesmo na comissão)
    SalaryEvery = 15,      -- minutos em serviço entre pagamentos
    AfkMinutes = 10,       -- parado mais que isso não recebe
    Commission = 0.08,     -- 8% de cada venda que o corretor fecha
    VisitMinutes = 15,     -- visita guiada: tempo que os clientes ficam dentro
    VisitRadius = 6.0,     -- clientes até esta distância entram junto
    PayFromTreasury = false, -- true = salário e comissão saem do Tesouro (Garden-Banco)
}

-- Compra direta pelo Catálogo (sem corretor), com dinheiro do jogo ou banco. VIP nunca (só código).
Config.DirectBuy = true

-- Taxa da imobiliária na revenda entre jogadores
Config.ResaleFee = 0.05


-- ---------------------------------------------------------------------------
-- 04/12 · Móveis de casa: baús P/M/G e escrivaninha
--   Usar o item abre a mira: G troca o modelo (vários nativos do jogo) e o ÚLTIMO é "só o ponto"
--   (para quem já tem o móvel no mapa). Dentro de uma casa da imobiliária o móvel é só daquela casa.
--   Baú: ao fixar, o dono escolhe CHAVE (do Garden-Chaves: série, cópias no chaveiro, molde) ou CÓDIGO de 6 dígitos.
--        Sem chave/código dá para arrombar com a gazua (gil_gazua). Recolher só vazio.
--   Escrivaninha: escreve e manda cartas pelo Garden-Correio (sai pela agência mais perto).
--   Penteadeira (05/12): abre a barbearia do Garden-Camarim (cabelo, barba e cor) de graça. Usa quem estiver na mesma casa.
-- ---------------------------------------------------------------------------
Config.Moveis = {
    MaxPerPlayer = 12,
    Dist = 1.8,                 -- distância para o ALT
    Types = {
        bau_p = { item = 'imv_bau_p', kind = 'bau', weight = 100000, slots = 50,  label = { pt = 'Baú P', en = 'Chest S' },
                  models = { 'p_trunk01x', 'p_trunk02x', 'p_traveltrunk01x', 'p_strongbox01x', '' } },
        bau_m = { item = 'imv_bau_m', kind = 'bau', weight = 200000, slots = 100, label = { pt = 'Baú M', en = 'Chest M' },
                  models = { 'p_trunk04x', 'p_trunk05x', 'p_trunk06x', 'p_traveltrunk02x', '' } },
        bau_g = { item = 'imv_bau_g', kind = 'bau', weight = 300000, slots = 150, label = { pt = 'Baú G', en = 'Chest L' },
                  models = { 'p_weddingchest01x', 'p_trunkset01x', 'p_trunkset02x', 'p_trunkvar01x_noloot', '' } },
        escrivaninha = { item = 'imv_escrivaninha', kind = 'mesa', label = { pt = 'Escrivaninha', en = 'Writing Desk' },
                  models = { 'p_writingdesk01x', 'p_inlaidsecretary01x', 'p_latchdesk01x', 'p_desk09x', 'p_desk10x', '' } },
        -- penteadeira · quem está dentro da casa usa (barbearia de graça)
        penteadeira = { item = 'imv_penteadeira', kind = 'penteadeira', label = { pt = 'Penteadeira', en = 'Vanity' },
                  models = { 'p_vanity01x', 'p_vanity02x', 'p_dressinglbmvanity01x', 'p_dressinglbsvanity01x', 'p_vanitydresserdesk01x', '' } },
    },
    Code = { Digits = 6, Tries = 3, LockMinutes = 5 },          -- 3 erros = trava o teclado por 5 min
    Pick = { BreakChance = 35, AlertChance = 50, Keys = 6, Seconds = 9,
             AlertJobs = { 'delegacia', 'sheriff', 'marshal', 'police', 'law' } },
}
