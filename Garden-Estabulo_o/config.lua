Config = {}

-- ============================================================================
--  Garden Estábulo · Garden Studios
--    • ESTÁBULO (NPC): compra de cavalos e carroças (dinheiro, Bufunfas
--      ou só VIP), vitrine no curral, meus cavalos, minhas carroças, tratar.
--    • CATÁLOGO montado por você no /estabulo: modelo, nome, raça, raridade,
--      preço em $ e/ou em Bufunfas, só VIP, estoque e os 5 atributos
--      (velocidade, aceleração, fôlego, vida e manejo).
--    • TREINADOR (NPC): treino na pista (sobe o nível do cavalo) e ferraduras.
--      Quem tem o emprego de ferrador/treinador ferra o cavalo dos outros.
--    • DOMADOR (emprego): laçar cavalos selvagens nas zonas, domar montado
--      (minijogo) e entregar no curral. Raridade maior = paga mais.
--    • Assobio (H) chama o cavalo. Perto dele, segure ALT: alforje, escovar,
--      alimentar, mandar embora...
-- ============================================================================

-- Idioma padrão: 'pt' = Português | 'en' = English (cada pessoa troca no botão PT/EN)
Config.Language = 'pt'

-- ----------------------------------------------------------------------------
-- Permissões
-- ----------------------------------------------------------------------------
Config.AdminCommand = 'estabulo'                      -- painel: pontos, catálogo, cavalos dos jogadores, registro
Config.AdminAce     = 'gardenestabulo.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

-- ----------------------------------------------------------------------------
-- Teclas e dinheiro
-- ----------------------------------------------------------------------------
Config.Keys = {
    Interact = 0x8AAA0AD4, InteractLabel = 'ALT',
    Whistle  = 0x24978A28, WhistleLabel  = 'H',     -- assobio nativo: chama o cavalo
    CallWagon = 0xF3830D8E, CallWagonLabel = 'J',   -- chama a carroça (a última que você usou)
    Mount    = 0xCEFD9220, MountLabel    = 'E',     -- montar no seu cavalo (reforço do E nativo)
    Place    = 0x07CE1E61, PlaceLabel    = 'LMB',
    Cancel   = 0xF84FA74F, CancelLabel   = 'RMB',
}
-- 06/12 · Garupa 100% do jogo (sem "garupa presa"): o cavalo de dono aceita garupa de qualquer jogador.
--   Com alguém montado, só o dono pode ir na sela (E de outro jogador = garupa, nunca derruba o cavaleiro).
--   Cavalo vazio: AnyoneDrives = true deixa qualquer um montar na sela (roubo de cavalo liberado no RP).
Config.Garupa = { AnyoneDrives = true }
Config.MoneyType  = 'cash'
Config.MoneyLabel = '$'
Config.ImagePath  = GardenImagePath or 'nui://rsg-inventory/html/images/'
-- imagem que aparece no estábulo para todos os cavalos e todas as carroças (pasta do rsg-inventory)
Config.Icons = { horse = 'animal_horse.png', wagon = 'generic_coach.png' }
Config.RegisterItems = true                           -- cria os itens que ainda não existem no rsg-core

-- Moeda VIP: Bufunfas (Garden-Bufunfas). Sem o recurso, as compras em Bufunfas ficam escondidas.
Config.Gold = {
    Resource = 'Garden-Bufunfas',
    Enabled  = true,
}

-- O rsg-horses (estábulo padrão do RSG) também usa o H, o reanimador, a escova e as comidas.
-- Com os dois ligados, o H chama o cavalo DELE e o reanimador levanta o cavalo DELE (sem sela).
-- Desligue o rsg-horses (tire o "ensure rsg-horses"). O Garden Estábulo avisa no console se ele estiver ligado.
Config.Conflicts = { 'rsg-horses', 'rsg-stable', 'rsg-wildhorse' }

-- ----------------------------------------------------------------------------
-- Limites
-- ----------------------------------------------------------------------------
Config.MaxHorses  = 3          -- cavalos por personagem
Config.MaxWagons  = 2          -- carroças por personagem
Config.SellBack   = 0.40       -- vender de volta no estábulo: 40% do preço em $ (cavalos VIP não vendem por $)
Config.NameMax    = 24
Config.RenameFee  = 2.00       -- taxa para trocar o nome de um cavalo no estábulo (0 = grátis)

-- ----------------------------------------------------------------------------
-- Atributos: nível 1 a 12 → pontos do jogo (o jogo usa estes pontos para a velocidade real)
--   O cadastro vai de 1 a 10. Treino, ferraduras e laço podem passar de 10 até 12.
-- ----------------------------------------------------------------------------
Config.MaxRank    = 12
Config.StatPoints = { 100, 200, 300, 400, 500, 900, 1000, 1500, 1750, 2000, 2300, 2600 }
Config.Overpower  = 10         -- a partir deste nível, vida e fôlego ganham reserva extra (barra dourada)

-- ----------------------------------------------------------------------------
-- Cavalo do jogador
-- ----------------------------------------------------------------------------
Config.Horse = {
    CallFar        = 120.0,     -- assobiou e o cavalo está mais longe que isso: ele aparece perto de você
    SpawnBehind    = 18.0,      -- aparece a esta distância (fora da vista) e vem trotando
    StashSlots     = { 10, 14, 18, 24 },          -- alforje por nível de laço (1 a 4)
    StashWeight    = { 12000, 18000, 24000, 32000 },
    ReviveFee      = 6.00,      -- tratar no estábulo um cavalo ferido
    AutoReviveMin  = 30,        -- ou esperar este tempo (minutos reais) e ele se recupera sozinho
    ReviverItem    = 'horse_reviver',   -- reanima no lugar (o MESMO cavalo, com sela e tudo)
    DeadKeepSec    = 300,       -- o cavalo ferido fica caído no chão por este tempo (para dar tempo de reanimar)
    -- arreios: o cavalo vem SEM nada. Selas, mantas, crinas, rabos... são comprados no estábulo (Config.Tack).
    BrushItem      = 'horse_brush',     -- escova (vazio = escova sem item)
    -- comidas: vida, fôlego e laço (xp) que cada item dá
    Feed = {
        horse_carrot    = { health = 10, stamina = 15, xp = 6 },
        horse_apple     = { health = 12, stamina = 10, xp = 6 },
        haysnack        = { health = 20, stamina = 25, xp = 8 },
        horsemeal       = { health = 40, stamina = 50, xp = 12 },
        horse_stimulant = { health = 0,  stamina = 100, xp = 2, boost = true },   -- fôlego dourado por um tempo
    },
}

-- ----------------------------------------------------------------------------
-- Vida: todo cavalo vive X dias (reais) a partir do resgate (compra, doma ou nascimento)
--   A idade aparece no estábulo e na ficha. No fim da vida ele morre de velhice.
--   Fases (em % da vida): o bônus soma (ou tira) nos atributos.
-- ----------------------------------------------------------------------------
Config.Life = {
    Enabled  = true,
    Days     = 30,              -- dias de vida
    VipToo   = true,            -- cavalos VIP (Bufunfas) também envelhecem
    WarnDays = { 3, 1 },        -- avisa o dono quando faltam estes dias
    Stages = {
        { id = 'jovem',  upTo = 20,  label = { pt = 'Jovem',  en = 'Young' },  bonus = { accel = 1 } },
        { id = 'adulto', upTo = 60,  label = { pt = 'Adulto', en = 'Adult' },  bonus = {} },
        { id = 'maduro', upTo = 85,  label = { pt = 'Maduro', en = 'Mature' }, bonus = { handling = 1 } },
        { id = 'idoso',  upTo = 100, label = { pt = 'Idoso',  en = 'Elder' },  bonus = { speed = -1, accel = -1, stamina = -1 } },
    },
}

-- ----------------------------------------------------------------------------
-- Cruzamento (no curral do domador → aba Cruzamento)
--   Quem pode: emprego de domador setado (Jobs) + nível de domador (MinTamerLevel).
--   Um macho e uma fêmea do mesmo dono, adultos, com laço e na idade fértil.
--   Minijogo do ritmo (conduzir o casal): quanto melhor, maior a chance de dar certo e de o potro nascer melhor.
--   A égua fica prenha (GestationMin) e o potro nasce sozinho no estábulo. Ele cresce (GrowHours) antes de poder ser montado.
--   O potro herda a média dos pais nos atributos, com chance de mutação (+1/+2), pode subir de raridade e tem pelagem
--   do pai, da mãe ou (raro) uma pelagem especial. Parentes próximos = potro mais fraco.
-- ----------------------------------------------------------------------------
Config.Breed = {
    Enabled        = true,
    Jobs           = { domador = 0, tester = 0 },
    MinTamerLevel  = 3,
    Price          = 15.00,                                -- taxa do curral por tentativa
    Items          = { { item = 'horsemeal', amount = 1 } }, -- gasta por tentativa (vazio = nada)
    MinBond        = 2,          -- laço mínimo de cada um
    FertileFrom    = 10,         -- % da vida em que fica fértil
    FertileUntil   = 85,         -- % da vida em que deixa de ser fértil
    MaxFoals       = 3,          -- potros na vida de cada cavalo
    MaleRestH      = 6,          -- descanso do macho entre cruzamentos (horas reais)
    MareRestH      = 12,         -- descanso da égua depois do parto (horas reais)
    FailRestMin    = 30,         -- deu errado: descanso dos dois (minutos)
    GestationMin   = 180,        -- tempo de prenhez (minutos reais)
    GrowHours      = 24,         -- potro vira adulto (pode ser principal/montado) depois disso
    ExtraSlots     = 1,          -- o potro pode nascer mesmo com o estábulo cheio (+1 vaga)
    BaseChance     = 45,         -- % de dar certo
    SkillChance    = 40,         -- + até isso pelo minijogo
    LevelChance    = 3,          -- + isso por nível de domador
    MaxChance      = 95,
    Mutation       = 22,         -- % de cada atributo ganhar +1 (o minijogo soma até +10)
    BigMutation    = 5,          -- % de ganhar +2
    BadMutation    = 12,         -- % de perder 1
    RarityUp       = 8,          -- % de o potro subir uma raridade
    Inbreed        = -1,         -- parentes próximos (irmãos, pai/mãe): soma isso em todos os atributos
    RareCoatChance = 4,          -- % de nascer com uma pelagem especial (lista abaixo)
    RareCoats = {
        'a_c_horse_arabian_white', 'a_c_horse_turkoman_gold', 'a_c_horse_arabian_redchestnut',
        'a_c_horse_missourifoxtrotter_silverdapplepinto', 'a_c_horse_nokota_whiteroan', 'a_c_horse_mustang_goldendun',
    },
    Xp             = 6,          -- xp de domador por potro concebido
    -- o potro nasce com sexo e nome sorteados (o dono troca o nome no estábulo, pagando Config.RenameFee)
    Names = {
        male   = { 'Trovão', 'Relâmpago', 'Bravo', 'Corisco', 'Faísca', 'Pampa', 'Xerife', 'Tornado', 'Sultão', 'Valente', 'Barão', 'Pólvora',
                   'Cometa', 'Furacão', 'Duque', 'Apache', 'Mustang', 'Tição', 'Ventania', 'Zorro', 'Bandido', 'Cacique', 'Pistoleiro', 'Rajada' },
        female = { 'Estrela', 'Luna', 'Aurora', 'Brisa', 'Canela', 'Dama', 'Esmeralda', 'Fortuna', 'Graça', 'Jade', 'Lua Cheia', 'Mel',
                   'Neblina', 'Pérola', 'Rainha', 'Safira', 'Serena', 'Tempestade', 'Valentina', 'Violeta', 'Ventura', 'Duquesa', 'Bonita', 'Sereia' },
    },
}

-- ----------------------------------------------------------------------------
-- Customização do cavalo (estábulo → Meus cavalos → Customizar)
--   O cavalo vem sem sela. Cada peça é comprada para AQUELE cavalo; depois de comprada
--   ele pode trocar entre as peças que já tem sem pagar de novo.
--   Preço da peça = preço da categoria × nível (Simples, Boa, Luxo). As peças de cada
--   categoria são divididas em 3 terços: o primeiro terço é Simples, o último é Luxo.
--   needSaddle = só aparece com sela · hair = crina/rabo/barbicha ("Original" = a do cavalo)
-- ----------------------------------------------------------------------------
Config.Tack = {
    Enabled          = true,
    RequireSaddle    = true,    -- sem sela não dá para montar (o dono vê o aviso)
    BagNeedsSaddlebag = true,   -- o alforje (baú do cavalo) só abre com alforje comprado
    Starter          = {},      -- peças que todo cavalo novo já ganha: { saddles = 0xAD4A6355 } (vazio = vem em pelo)
    Tiers = {
        { id = 1, mult = 1.0, label = { pt = 'Simples', en = 'Plain' },  color = '#9aa3ad' },
        { id = 2, mult = 2.0, label = { pt = 'Boa',     en = 'Fine' },   color = '#2bb5d8' },
        { id = 3, mult = 3.5, label = { pt = 'Luxo',    en = 'Luxury' }, color = '#e9b949' },
    },
    Categories = {
        { id = 'saddles',    label = { pt = 'Selas',          en = 'Saddles' },    icon = 'saddle',  price = 12.00 },
        { id = 'blankets',   label = { pt = 'Mantas',         en = 'Blankets' },   icon = 'blanket', price = 3.00 },
        { id = 'stirrups',   label = { pt = 'Estribos',       en = 'Stirrups' },   icon = 'stirrup', price = 2.00, needSaddle = true },
        { id = 'horns',      label = { pt = 'Chifre da sela', en = 'Saddle horn' }, icon = 'horn',   price = 1.50, needSaddle = true },
        { id = 'saddlebags', label = { pt = 'Alforjes',       en = 'Saddlebags' }, icon = 'bag',     price = 5.00, needSaddle = true },
        { id = 'bedrolls',   label = { pt = 'Rolos de dormir', en = 'Bedrolls' },  icon = 'bedroll', price = 2.00, needSaddle = true },
        { id = 'manes',      label = { pt = 'Crinas',         en = 'Manes' },      icon = 'mane',    price = 3.00, hair = true },
        { id = 'tails',      label = { pt = 'Rabos',          en = 'Tails' },      icon = 'tail',    price = 3.00, hair = true },
        { id = 'mustaches',  label = { pt = 'Barbichas',      en = 'Mustaches' },  icon = 'mane',    price = 2.00, hair = true },
        { id = 'masks',      label = { pt = 'Máscaras',       en = 'Masks' },      icon = 'mask',    price = 4.00 },
    },
}

-- Laço (bond): sobe cavalgando, alimentando e escovando
Config.Bond = {
    Levels   = { 0, 300, 900, 2000 },  -- xp para nível 1, 2, 3 e 4
    XpPerKm  = 25,                     -- cavalgando
    BrushXp  = 8,                      -- escovando (1 vez a cada BrushCooldown)
    BrushCooldown = 600,               -- segundos
    Bonus = { [4] = { stamina = 1, health = 1 } },   -- nível 4: +1 fôlego e +1 vida
}

-- ----------------------------------------------------------------------------
-- Treinador (pista)
--   Cada treino concluído na pista sobe 1 nível (máx. MaxLevel).
--   O que cada nível dá (soma com o anterior):
-- ----------------------------------------------------------------------------
Config.Train = {
    MaxLevel     = 5,
    Price        = 8.00,       -- por sessão (paga ao começar)
    CooldownMin  = 45,         -- descanso entre treinos do mesmo cavalo (minutos reais)
    SecPerPoint  = 9,          -- tempo por ponto da pista (o total aparece na tela)
    MinPoints    = 4,          -- pista precisa ter pelo menos isso
    MaxPoints    = 200,        -- máximo de pontos que dá para marcar numa pista
    Bonus = {
        [1] = { speed = 1 },
        [2] = { accel = 1 },
        [3] = { speed = 1, handling = 1 },
        [4] = { stamina = 1, accel = 1 },
        [5] = { speed = 1, health = 1 },
    },
    Jobs = { treinador = 0, ferrador = 0, tester = 0 },   -- emprego: ferra cavalo dos outros (com o item)
    -- Sessão em etapas (sem minijogo). A área é a volta da pista (centro dos pontos + AreaPad metros).
    --   distance = andar X metros na área · course = passar pelos pontos no tempo · speed = galope acima de min (m/s) por X s
    --   band = manter a velocidade entre min e max por X s · walk = andar a passo (abaixo de max) por X metros
    AreaPad  = 35.0,
    MaxSessionMin = 15,        -- tempo máximo da sessão inteira (minutos)
    Stages = {
        { kind = 'distance', meters = 300, label = { pt = 'Aquecimento', en = 'Warm up' },
          desc = { pt = 'Ande 300 metros com o cavalo dentro da área de treino para soltar os músculos.', en = 'Ride 300 meters inside the training grounds to warm the muscles.' } },
        { kind = 'course', label = { pt = 'Percurso', en = 'Course' },
          desc = { pt = 'Passe por todos os pontos da pista antes do tempo acabar.', en = 'Pass every point of the course before time runs out.' } },
        { kind = 'speed', min = 9.0, seconds = 20, label = { pt = 'Galope', en = 'Gallop' },
          desc = { pt = 'Galope solto: segure o cavalo em alta velocidade por 20 segundos.', en = 'Hold the horse at full gallop for 20 seconds.' } },
        { kind = 'band', min = 3.5, max = 7.0, seconds = 25, label = { pt = 'Trote controlado', en = 'Steady trot' },
          desc = { pt = 'Nem rápido, nem devagar: mantenha o trote por 25 segundos.', en = 'Not too fast, not too slow: keep a steady trot for 25 seconds.' } },
        { kind = 'walk', max = 2.8, meters = 80, label = { pt = 'Desaquecimento', en = 'Cool down' },
          desc = { pt = 'Ande a passo por 80 metros para o cavalo recuperar o fôlego.', en = 'Walk 80 meters so the horse catches its breath.' } },
    },
}

-- Ferraduras: duram X km. Gastas = some o bônus.
--   price = no NPC do treinador · gold = preço em Bufunfas (0 = não vende por Bufunfas) · vip = só por Bufunfas
--   item  = o que o FERRADOR (emprego) gasta para ferrar o cavalo de outra pessoa
Config.Shoes = {
    { id = 'ferro', label = { pt = 'Ferradura de ferro', en = 'Iron horseshoes' },  price = 12.00, gold = 0,  vip = false, km = 60,
      bonus = { speed = 1 },                          item = 'ges_ferradura' },
    { id = 'aco',   label = { pt = 'Ferradura de aço',   en = 'Steel horseshoes' }, price = 28.00, gold = 0,  vip = false, km = 140,
      bonus = { speed = 1, handling = 1 },            item = 'ges_ferradura_aco' },
    { id = 'ouro',  label = { pt = 'Ferradura de ouro',  en = 'Gold horseshoes' },  price = 0,     gold = 40, vip = true,  km = 320,
      bonus = { speed = 2, handling = 1, stamina = 1 }, item = false },
}
Config.ShoeMinigame = true     -- 28/11: ferrar com minijogo (ESPAÇO na hora certa, 4 marteladas); false = só a barra
Config.ShoeSeconds = 10        -- tempo da barra de progresso para colocar as ferraduras (sem minijogo)
Config.ShoeJobPay = 0.80        -- o ferrador recebe 80% do preço que ele cobrou (o resto é taxa da cidade)

-- ----------------------------------------------------------------------------
-- Domador (emprego): cavalos selvagens nas zonas cadastradas no /estabulo
-- ----------------------------------------------------------------------------
Config.Tame = {
    Open       = false,         -- 27/11: emprego só pela Central de Empregos (Garden-Empregos) · true = qualquer um pode trabalhar
    Jobs       = { domador = 0, tester = 0 },
    MapItem    = 'ges_mapa_cavalos',  -- mapa dos cavalos selvagens: usar liga/desliga as zonas no mapa (só em serviço). false = zonas sempre no mapa
    MapPrice   = 5.00,          -- vendido no curral do domador
    GiveLasso  = 'weapon_lasso',-- ao bater o ponto, entrega um laço se a pessoa não tiver (false = não entrega)
    PerZone    = 3,             -- cavalos selvagens por zona (padrão; cada zona pode ter o seu no /estabulo)
    Respawn    = 120,           -- segundos para repor um cavalo da zona
    KeepFee    = 25.00,         -- ficar com o cavalo domado (registro no estábulo)
    KeepLevel  = 5,             -- nível de domador para FICAR com um domado (5 = máximo). Abaixo disso só entrega.
    Difficulty = 1.15,          -- dificuldade geral do minijogo (1.0 = antiga · mais alto = mais difícil)
    -- níveis do domador (xp para chegar em cada nível) · xp por cavalo domado depende da raridade
    Levels     = { 0, 15, 40, 90, 180 },
    Xp         = { comum = 2, incomum = 3, raro = 5, epico = 8, lendario = 12 },
    -- tipos de área (escolha no /estabulo → Pontos → Zona). Cada área tem dificuldade, nível mínimo e a lista padrão
    -- de cavalos (usada quando a zona não tem lista própria).
    Tiers = {
        { id = 'comum', label = { pt = 'Área comum', en = 'Common area' }, color = '#9aa3ad', hard = 1.0, minLevel = 1,
          wild = {
            { model = 'a_c_horse_mustang_wildbay',     rarity = 'comum',   weight = 30 },
            { model = 'a_c_horse_mustang_grullodun',   rarity = 'comum',   weight = 25 },
            { model = 'a_c_horse_kentuckysaddle_grey', rarity = 'comum',   weight = 25 },
            { model = 'a_c_horse_criollo_dun',         rarity = 'comum', weight = 12 },
            { model = 'a_c_horse_appaloosa_blanket',   rarity = 'incomum', weight = 8 },
          } },
        { id = 'rara', label = { pt = 'Área rara', en = 'Rare area' }, color = '#2bb5d8', hard = 1.25, minLevel = 2,
          wild = {
            { model = 'a_c_horse_criollo_dun',          rarity = 'comum', weight = 30 },
            { model = 'a_c_horse_appaloosa_blanket',    rarity = 'incomum', weight = 25 },
            { model = 'a_c_horse_nokota_whiteroan',     rarity = 'raro',    weight = 20 },
            { model = 'a_c_horse_mustang_goldendun',    rarity = 'raro',    weight = 18 },
            { model = 'a_c_horse_turkoman_gold',        rarity = 'epico',   weight = 7 },
          } },
        { id = 'super', label = { pt = 'Área super rara', en = 'Super rare area' }, color = '#e9b949', hard = 1.5, minLevel = 4,
          wild = {
            { model = 'a_c_horse_nokota_whiteroan',     rarity = 'raro',     weight = 35 },
            { model = 'a_c_horse_turkoman_gold',        rarity = 'epico',    weight = 30 },
            { model = 'a_c_horse_arabian_redchestnut',  rarity = 'lendario',    weight = 20 },
            { model = 'a_c_horse_arabian_white',        rarity = 'lendario', weight = 15 },
          } },
    },
    AddStock   = true,          -- entregar no curral repõe o estoque do catálogo desse modelo (se ele tiver estoque)
    -- lista de reserva (zona sem lista própria e área sem lista)
    Wild = {
        { model = 'a_c_horse_mustang_wildbay',          rarity = 'comum',    weight = 30 },
        { model = 'a_c_horse_mustang_grullodun',        rarity = 'comum',    weight = 25 },
        { model = 'a_c_horse_kentuckysaddle_grey',      rarity = 'comum',    weight = 25 },
        { model = 'a_c_horse_criollo_dun',              rarity = 'comum',  weight = 14 },
        { model = 'a_c_horse_appaloosa_blanket',        rarity = 'incomum',  weight = 12 },
        { model = 'a_c_horse_nokota_whiteroan',         rarity = 'raro',     weight = 7 },
        { model = 'a_c_horse_mustang_goldendun',        rarity = 'raro',     weight = 6 },
        { model = 'a_c_horse_turkoman_gold',            rarity = 'epico',    weight = 3 },
        { model = 'a_c_horse_arabian_white',            rarity = 'lendario', weight = 1 },
    },
}

-- ----------------------------------------------------------------------------
-- Raridades (cor do cartão, pagamento do domador, dificuldade da doma, atributos ao ficar com o domado)
-- ----------------------------------------------------------------------------
Config.Rarity = {
    { id = 'comum',    label = { pt = 'Comum',    en = 'Common' },    color = '#9aa3ad', tamePay = 3.00,  tameHard = 1.0, keepStats = { 3, 5 } },
    { id = 'incomum',  label = { pt = 'Incomum',  en = 'Uncommon' },  color = '#5fd07f', tamePay = 5.00, tameHard = 1.2, keepStats = { 4, 6 } },
    { id = 'raro',     label = { pt = 'Raro',     en = 'Rare' },      color = '#2bb5d8', tamePay = 9.00, tameHard = 1.45, keepStats = { 5, 7 } },
    { id = 'epico',    label = { pt = 'Épico',    en = 'Epic' },      color = '#b06cff', tamePay = 16.00, tameHard = 1.7, keepStats = { 6, 8 } },
    { id = 'lendario', label = { pt = 'Lendário', en = 'Legendary' }, color = '#e9b949', tamePay = 30.00, tameHard = 2.0, keepStats = { 7, 9 } },
    { id = 'vip',      label = { pt = 'VIP',      en = 'VIP' },       color = '#f1f0eb', tamePay = 30.00, tameHard = 2.0, keepStats = { 7, 9 } },   -- só na loja, por Bufunfas
    { id = 'sazonal',  label = { pt = 'Sazonal',  en = 'Seasonal' },  color = '#c792ea', tamePay = 20.00, tameHard = 1.8, keepStats = { 6, 8 } },
}

-- ----------------------------------------------------------------------------
-- Loja do estábulo por categoria
--   max = quantos cavalos ativos a categoria aceita no catálogo · pay = como paga
--   pay: 'cash' (só dinheiro) · 'gold' (só Bufunfas/donate) · 'both' (os dois)
-- ----------------------------------------------------------------------------
Config.ShopTiers = {
    comum    = { max = 15, pay = 'cash' },
    raro     = { max = 10, pay = 'cash' },
    lendario = { max = 10, pay = 'both' },   -- dinheiro (caro) ou Bufunfas
    vip      = { max = 15, pay = 'gold' },   -- só Bufunfas
    sazonal  = { max = 5,  pay = 'both' },
}

-- ----------------------------------------------------------------------------
-- Sazonais: aparecem e somem da loja sozinhos, como uma loja misteriosa.
--   Todo dia real o script sorteia, para cada sazonal: se aparece hoje, em que período
--   do dia (hora do jogo) e se precisa de um clima. Ninguém precisa mexer.
-- ----------------------------------------------------------------------------
Config.Seasonal = {
    DayChance     = 0.55,       -- chance de cada sazonal aparecer no dia
    WeatherChance = 0.40,       -- chance de ele exigir um clima
    Periods = {
        { id = 'madrugada', from = 0,  to = 6,  label = { pt = 'Só de madrugada', en = 'Only before dawn' } },
        { id = 'manha',     from = 6,  to = 12, label = { pt = 'Só de manhã',     en = 'Only in the morning' } },
        { id = 'tarde',     from = 12, to = 18, label = { pt = 'Só à tarde',      en = 'Only in the afternoon' } },
        { id = 'noite',     from = 18, to = 24, label = { pt = 'Só à noite',      en = 'Only at night' } },
        { id = 'dia',       from = 0,  to = 24, label = { pt = 'O dia todo',      en = 'All day' } },
    },
    Weathers = {
        { id = 'chuva',   match = { 'rain', 'drizzle', 'thunder', 'shower', 'storm', 'hurricane' }, label = { pt = 'com chuva',   en = 'when it rains' } },
        { id = 'neblina', match = { 'fog', 'misty', 'overcast', 'groundblizzard' },                  label = { pt = 'com neblina', en = 'in the fog' } },
        { id = 'sol',     match = { 'sunny', 'clear', 'highpressure', 'clouds', 'overcastdark' },     label = { pt = 'com sol',     en = 'in the sun' } },
    },
}

-- ----------------------------------------------------------------------------
-- Pontos (/estabulo → Pontos)
-- ----------------------------------------------------------------------------
Config.PointTypes = {
    estabulo  = { label = { pt = 'Estábulo', en = 'Stable' }, icon = 'horse', blip = 'blip_shop_horse', npc = 'u_m_m_bwmstablehand_01',
                  prompt = { pt = 'Falar com o cavalariço', en = 'Talk to the stablehand' } },
    treinador = { label = { pt = 'Treinador de cavalos', en = 'Horse trainer' }, icon = 'trophy', blip = 'blip_shop_horse_fencing', npc = 'u_m_m_valtownfolk_01',
                  prompt = { pt = 'Falar com o treinador', en = 'Talk to the trainer' } },
    domador   = { label = { pt = 'Domador · Curral', en = 'Horse tamer · Corral' }, icon = 'lasso', blip = 'blip_shop_horse', npc = 's_m_m_valcowpoke_01',
                  prompt = { pt = 'Falar com o domador', en = 'Talk to the tamer' } },
    zona      = { label = { pt = 'Zona de cavalos selvagens', en = 'Wild horse zone' }, icon = 'pin', blip = false },
}
Config.NpcFallback = { 'u_m_m_bwmstablehand_01', 'a_m_m_valtownfolk_01' }

-- ----------------------------------------------------------------------------
-- Itens (criados sozinhos no rsg-core). Os de cuidado (escova, cenoura, reanimador...) já existem no rsg-core.
-- ----------------------------------------------------------------------------
Config.Items = {
    { name = 'ges_ferradura', image = 'ges_ferradura.png', weight = 800,
      label = { pt = 'Ferraduras de Ferro', en = 'Iron horseshoes' },
      desc  = { pt = 'Jogo de 4 ferraduras com cravos. O ferrador usa para ferrar o cavalo de alguém.', en = 'Set of 4 shoes with nails. The farrier uses it to shoe someone\'s horse.' } },
    { name = 'ges_ferradura_aco', image = 'ges_ferradura_aco.png', weight = 900,
      label = { pt = 'Ferraduras de aço', en = 'Steel horseshoes' },
      desc  = { pt = 'Jogo de 4 ferraduras de aço. Duram mais e dão mais firmeza.', en = 'Set of 4 steel shoes. Last longer and grip better.' } },
    { name = 'ges_mapa_cavalos', image = 'ges_mapa_cavalos.png', weight = 100, useable = true,
      label = { pt = 'Mapa dos cavalos', en = 'Horse map' },
      desc  = { pt = 'Mostra as zonas de cavalos selvagens no mapa. Use para ligar e desligar (domador em serviço).', en = 'Shows the wild horse zones on the map. Use it to turn them on and off (tamer on duty).' } },
}
-- O treinador vende os jogos de ferradura para quem tem o emprego
Config.TrainerShop = {
    { item = 'weapon_lasso',            price = 3.00 },    -- corda para domar
    { item = 'weapon_lasso_reinforced', price = 9.00 },    -- corda reforçada
    { item = 'ges_ferradura',     price = 6.00 },
    { item = 'ges_ferradura_aco', price = 14.00 },
    { item = 'horse_brush',       price = 2.00 },
    { item = 'horse_carrot',      price = 0.25 },
    { item = 'haysnack',          price = 0.50 },
    { item = 'horsemeal',         price = 1.20 },
    { item = 'horse_reviver',     price = 6.00 },
    { item = 'special_horse_reviver_crafted', price = 25.00 },
}

-- ----------------------------------------------------------------------------
-- Catálogo inicial (botão "Importar catálogo padrão" no /estabulo).
-- Depois você muda tudo pelo painel: preço, ouro, VIP, raridade e atributos.
--   stats = { velocidade, aceleração, fôlego, vida, manejo } de 1 a 10
-- ----------------------------------------------------------------------------
Config.Starter = {
    horses = {
        -- Catálogo da cidade (22/11/2026). Categorias: comum, raro, sazonal, lendario, vip (só Bufunfas, o topo).
        -- O que cada um ganha com treino e ferradura está em shared/buffs.lua.
        { model = 'a_c_horse_appaloosa_blacksnowflake', label = 'Appaloosa Floco Negro', rarity = 'comum', price = 48, gold = 0, vip = false, stats = { 4, 4, 5, 5, 5 } },
        { model = 'a_c_horse_appaloosa_brownleopard', label = 'Appaloosa Leopardo Marrom', rarity = 'comum', price = 50, gold = 0, vip = false, stats = { 4, 4, 6, 4, 5 } },
        { model = 'a_c_horse_appaloosa_fewspotted_pc', label = 'Appaloosa Poucas Pintas', rarity = 'comum', price = 52, gold = 0, vip = false, stats = { 4, 5, 5, 5, 4 } },
        { model = 'a_c_horse_criollo_blueroanovero', label = 'Crioulo Ruão Azul Overo', rarity = 'comum', price = 55, gold = 0, vip = false, stats = { 4, 4, 5, 6, 4 } },
        { model = 'a_c_horse_criollo_dun', label = 'Crioulo Baio', rarity = 'comum', price = 45, gold = 0, vip = false, stats = { 3, 4, 6, 5, 5 } },
        { model = 'a_c_horse_kentuckysaddle_black', label = 'Kentucky Negro', rarity = 'comum', price = 58, gold = 0, vip = false, stats = { 5, 5, 4, 4, 5 } },
        { model = 'a_c_horse_kladruber_silver', label = 'Kladruber Prata', rarity = 'comum', price = 60, gold = 0, vip = false, stats = { 4, 3, 5, 7, 4 } },
        { model = 'a_c_horse_missourifoxtrotter_sablechampagne', label = 'Missouri Champanhe', rarity = 'comum', price = 65, gold = 0, vip = false, stats = { 5, 5, 5, 4, 4 } },
        { model = 'a_c_horse_americanpaint_greyovero', label = 'Paint Overo Cinza', rarity = 'raro', price = 320, gold = 0, vip = false, stats = { 6, 6, 6, 6, 7 } },
        { model = 'a_c_horse_americanstandardbred_black', label = 'Standardbred Negro', rarity = 'raro', price = 360, gold = 0, vip = false, stats = { 7, 7, 6, 5, 6 } },
        { model = 'a_c_horse_appaloosa_leopard', label = 'Appaloosa Leopardo', rarity = 'raro', price = 340, gold = 0, vip = false, stats = { 6, 6, 7, 6, 6 } },
        { model = 'a_c_horse_ardennes_bayroan', label = 'Ardennes Ruão Baio', rarity = 'raro', price = 380, gold = 0, vip = false, stats = { 5, 5, 8, 8, 5 } },
        { model = 'a_c_horse_shire_ravenblack', label = 'Shire Corvo', rarity = 'raro', price = 400, gold = 0, vip = false, stats = { 5, 4, 8, 10, 4 } },
        { model = 'a_c_horse_thoroughbred_blackchestnut', label = 'Puro-Sangue Alazão Negro', rarity = 'raro', price = 460, gold = 0, vip = false, stats = { 8, 7, 5, 5, 6 } },
        { model = 'a_c_horse_turkoman_darkbay', label = 'Turcomano Baio Escuro', rarity = 'raro', price = 430, gold = 0, vip = false, stats = { 7, 7, 6, 6, 5 } },
        { model = 'a_c_horse_arabian_black', label = 'Árabe Negro', rarity = 'lendario', price = 5000, gold = 150, vip = false, stats = { 8, 8, 7, 6, 8 } },
        { model = 'a_c_horse_arabian_redchestnut', label = 'Árabe Alazão Vermelho', rarity = 'lendario', price = 4500, gold = 135, vip = false, stats = { 8, 8, 6, 6, 9 } },
        { model = 'a_c_horse_arabian_white', label = 'Árabe Branco', rarity = 'lendario', price = 4700, gold = 140, vip = false, stats = { 8, 7, 7, 6, 9 } },
        { model = 'a_c_horse_breton_sealbrown', label = 'Bretão Castanho Foca', rarity = 'lendario', price = 3900, gold = 115, vip = false, stats = { 6, 5, 9, 10, 7 } },
        { model = 'a_c_horse_gang_kieran', label = 'Tennessee Baio Rodado', rarity = 'lendario', price = 3600, gold = 110, vip = false, stats = { 7, 7, 8, 7, 8 } },
        { model = 'a_c_horse_gang_sadie', label = 'Turcomano Ouro Velho', rarity = 'lendario', price = 4200, gold = 125, vip = false, stats = { 7, 8, 8, 7, 7 } },
        { model = 'a_c_horse_kladruber_cremello', label = 'Kladruber Cremelo', rarity = 'lendario', price = 3900, gold = 115, vip = false, stats = { 6, 7, 8, 8, 8 } },
        { model = 'a_c_horse_kladruber_white', label = 'Kladruber Branco', rarity = 'lendario', price = 4000, gold = 120, vip = false, stats = { 6, 7, 9, 7, 8 } },
        { model = 'a_c_horse_breton_grullodun', label = 'Bretão Grullo', rarity = 'vip', price = 0, gold = 165, vip = true, stats = { 6, 6, 10, 10, 7 } },
        { model = 'a_c_horse_criollo_sorrelovero', label = 'Crioulo Alazão Overo', rarity = 'vip', price = 0, gold = 150, vip = true, stats = { 8, 7, 8, 8, 8 } },
        { model = 'a_c_horse_gang_dutch', label = 'Árabe Albino', rarity = 'vip', price = 0, gold = 220, vip = true, stats = { 9, 9, 7, 6, 8 } },
        { model = 'a_c_horse_kentuckysaddle_chestnutpinto', label = 'Kentucky Alazão Pintado', rarity = 'vip', price = 0, gold = 155, vip = true, stats = { 8, 9, 8, 6, 8 } },
        { model = 'a_c_horse_kladruber_black', label = 'Kladruber Negro', rarity = 'vip', price = 0, gold = 170, vip = true, stats = { 8, 6, 8, 9, 8 } },
        { model = 'a_c_horse_norfolkroadster_black', label = 'Norfolk Negro', rarity = 'vip', price = 0, gold = 180, vip = true, stats = { 9, 9, 7, 7, 7 } },
        { model = 'a_c_horse_norfolkroadster_spottedtricolor', label = 'Norfolk Tricolor Pintado', rarity = 'vip', price = 0, gold = 185, vip = true, stats = { 9, 8, 7, 7, 8 } },
        { model = 'a_c_horse_gypsycob_palominoblagdon', label = 'Cigano Palomino Blagdon', rarity = 'vip', price = 0, gold = 170, vip = true, stats = { 6, 6, 10, 10, 7 } },
        { model = 'a_c_horse_missourifoxtrotter_blacktovero', label = 'Missouri Tovero Negro', rarity = 'vip', price = 0, gold = 200, vip = true, stats = { 9, 9, 7, 6, 8 } },
        { model = 'a_c_horse_mustang_blackovero', label = 'Mustang Overo Negro', rarity = 'vip', price = 0, gold = 160, vip = true, stats = { 8, 7, 8, 8, 8 } },
        { model = 'a_c_horse_turkoman_black', label = 'Turcomano Negro', rarity = 'vip', price = 0, gold = 210, vip = true, stats = { 9, 9, 7, 6, 8 } },
        { model = 'a_c_horse_turkoman_chestnut', label = 'Turcomano Alazão', rarity = 'vip', price = 0, gold = 195, vip = true, stats = { 9, 8, 8, 6, 8 } },
        { model = 'a_c_horsemulepainted_01', label = 'Mula Pintada', rarity = 'sazonal', price = 2600, gold = 90, vip = false, stats = { 5, 5, 9, 9, 6 } },
        { model = 'a_c_horse_mustang_goldendun', label = 'Mustang Baio Dourado', rarity = 'sazonal', price = 3000, gold = 100, vip = false, stats = { 7, 6, 7, 7, 7 } },
        { model = 'a_c_horse_gypsycob_piebald', label = 'Cigano Malhado', rarity = 'sazonal', price = 2800, gold = 95, vip = false, stats = { 5, 5, 9, 9, 6 } },
        { model = 'a_c_horse_mustang_reddunovero', label = 'Mustang Baio Vermelho Overo', rarity = 'sazonal', price = 3200, gold = 105, vip = false, stats = { 7, 7, 7, 7, 6 } },
    },
    wagons = {
        -- 22/11/2026 · comum = pequena, 1 lugar · raro = 2 a 4 pessoas · lendario = mais lugares · vip = elegantes e diferentonas (só Bufunfas)
        { model = 'cart01',            label = 'Carroça simples',       rarity = 'comum',    price = 60,   gold = 0,   vip = false, slots = 20, weight = 60000 },
        { model = 'cart03',            label = 'Carroça de fazenda',    rarity = 'comum',    price = 90,   gold = 0,   vip = false, slots = 30, weight = 90000 },
        { model = 'cart06',            label = 'Carrinho de carga',     rarity = 'comum',    price = 110,  gold = 0,   vip = false, slots = 30, weight = 100000 },
        { model = 'buggy01',           label = 'Charrete',              rarity = 'raro',     price = 380,  gold = 0,   vip = false, slots = 10, weight = 25000 },
        { model = 'buggy02',           label = 'Charrete coberta',      rarity = 'raro',     price = 440,  gold = 0,   vip = false, slots = 12, weight = 30000 },
        { model = 'chuckwagon000x',    label = 'Carroça de cozinha',    rarity = 'raro',     price = 520,  gold = 0,   vip = false, slots = 45, weight = 160000 },
        { model = 'wagon02x',          label = 'Carroção coberto',      rarity = 'lendario', price = 2800, gold = 85,  vip = false, slots = 50, weight = 180000 },
        { model = 'stagecoach001x',    label = 'Diligência de linha',   rarity = 'lendario', price = 3400, gold = 100, vip = false, slots = 30, weight = 90000 },
        { model = 'coach2',            label = 'Diligência de viagem',  rarity = 'lendario', price = 3800, gold = 110, vip = false, slots = 30, weight = 80000 },
        { model = 'buggy03',           label = 'Charrete de luxo',      rarity = 'vip',      price = 0,    gold = 120, vip = true,  slots = 10, weight = 25000 },
        { model = 'coach3',            label = 'Carruagem elegante',    rarity = 'vip',      price = 0,    gold = 160, vip = true,  slots = 30, weight = 80000 },
        { model = 'coach4',            label = 'Carruagem de passeio',  rarity = 'vip',      price = 0,    gold = 170, vip = true,  slots = 30, weight = 80000 },
        { model = 'coach5',            label = 'Carruagem de gala',     rarity = 'vip',      price = 0,    gold = 180, vip = true,  slots = 30, weight = 80000 },
        { model = 'coach6',            label = 'Carruagem imperial',    rarity = 'vip',      price = 0,    gold = 190, vip = true,  slots = 30, weight = 80000 },
        { model = 'wagondairy01x',     label = 'Carroça do leiteiro',   rarity = 'vip',      price = 0,    gold = 130, vip = true,  slots = 35, weight = 120000 },
        { model = 'wagondoc01x',       label = 'Carroça do boticário',  rarity = 'vip',      price = 0,    gold = 140, vip = true,  slots = 35, weight = 120000 },
        { model = 'wagoncircus01x',    label = 'Carroça de circo',      rarity = 'vip',      price = 0,    gold = 150, vip = true,  slots = 40, weight = 140000 },
        { model = 'wagontraveller01x', label = 'Carroça de viajante',   rarity = 'vip',      price = 0,    gold = 160, vip = true,  slots = 40, weight = 140000 },
    },
}


-- ----------------------------------------------------------------------------
-- Customizar a carroça (estábulo → Minhas carroças → Customizar)
--   Pintura e cor: o script testa sozinho quais existem em cada modelo.
--   Acessórios: as peças extras que o modelo tem (os que já vêm de fábrica são grátis).
--   Lanternas e Carga: nomes de propset do jogo. Preencha com os que você quiser vender
--   (lista vazia = a aba não aparece). Ex.: { name = 'nome_do_propset', label = { pt = 'Lanterna dupla', en = 'Double lantern' } }
--   Cada coisa é comprada uma vez por carroça: trocar para algo já comprado é grátis.
-- ----------------------------------------------------------------------------
Config.WagonCustom = {
    Enabled   = true,
    MaxLivery = 12,          -- até quantas pinturas testar por modelo
    MaxTint   = 12,          -- até quantas cores testar por modelo
    Prices    = { livery = 6.00, tint = 3.00, extra = 2.00, lantern = 4.00, cargo = 5.00, clean = 0.50 },
    Lanterns  = {
        -- { name = 'pg_veh_cart06_lantern01', label = { pt = 'Lanterna simples', en = 'Simple lantern' } },
    },
    Cargo     = {
        -- { name = 'pg_teamster_wagon04x_gen', label = { pt = 'Caixotes', en = 'Crates' } },
    },
}

-- 28/11: domar, cruzar e os outros trabalhos de barra usam o minijogo do Garden-UI (ESPAÇO na hora certa). false = só a barra.
Config.WorkMinigame = true
