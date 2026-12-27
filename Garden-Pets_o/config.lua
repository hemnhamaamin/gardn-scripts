Config = {}

-- ============================================================================
--  Garden Pets v1.0 · Garden Studios
--  Adoção sazonal com raros, vários pets por jogador, necessidades, personalidade,
--  crescimento, nível e truques com adestramento, buscar a bola, caça ao tesouro,
--  guarda, pássaro no ombro e na gaiola, veterinário, comedouro e cama.
--  Seasonal adoption with rares, several pets per player, needs, personality,
--  growth, levels and tricks with training, fetch, treasure hunt, guard,
--  shoulder & cage birds, vet, food bowl and bed.
--  O mestre (/pets_mestre → Configurar) muda espécies, preços, loja e regras
--  sem mexer neste arquivo. / The master edits species, prices, shop and rules in game.
--  Standalone · RSG · VORP (detecta sozinho / auto-detected)
-- ============================================================================

-- Idioma padrão / Default language: 'pt' | 'en'  (cada jogador troca no botão PT/EN das telas)
Config.Language = 'pt'

-- Comandos / Commands
Config.Command      = 'pets'          -- roda rápida dos pets / pets quick wheel
Config.AdminCommand = 'pets_mestre'   -- painel central: pontos, espécies, loja, regras, jogadores (admin · tester)
Config.LangCommand  = 'pets_idioma'   -- /pets_idioma pt|en
Config.BagCommand   = 'pets_bolsa'    -- só no modo standalone (bolsa própria) / standalone satchel only
Config.StrayCommand    = 'pets_rua'   -- /pets_rua faz aparecer um pet de rua perto de você, pra testar (admin · tester)
-- Tecla opcional para a roda (RegisterKeyMapping). '' = sem tecla / none
Config.WheelKey = ''

-- ---------------------------------------------------------------------------
-- Avisos / Notifications
--   'auto' = Garden-UI → ox_lib → RSG → VORP → aviso próprio
--   Config.NotifyCustom = function(msg, kind) TriggerEvent('meu_hud:aviso', msg, kind) end
-- ---------------------------------------------------------------------------
Config.Notify       = 'auto'
Config.NotifyTitle  = { pt = 'Pets', en = 'Pets' }
Config.NotifyTime   = 4500
Config.NotifyCustom = nil

-- ---------------------------------------------------------------------------
-- Permissões / Permissions  (o job tester sempre entra / the tester job always gets in)
-- ---------------------------------------------------------------------------
Config.AdminAce    = 'gardenpets.admin'
Config.AdminGroups = { 'admin', 'god', 'superadmin', 'mod' }
Config.AdminJobs   = { 'tester' }
-- Jobs que trabalham no Veterinário com desconto e podem cuidar dos pets dos outros (nil = ninguém)
-- Jobs that work at the Vet (discount, can treat other players' pets)
Config.VetJobs     = { 'veterinario', 'tester' }

-- ---------------------------------------------------------------------------
-- Inventário e dinheiro / Inventory & money
-- ---------------------------------------------------------------------------
Config.Inventory     = 'auto'
Config.RegisterItems = true
Config.ImagePath     = GardenImagePath or 'nui://rsg-inventory/html/images/'
Config.Money         = { rsgAccount = 'cash', vorpCurrency = 0 }
Config.Standalone    = { chargeShop = false }   -- true = trate o evento 'garden_pets:charge'

-- Banco: 'auto' (oxmysql se estiver ligado, senão KVP) · 'mysql' · 'kvp'
Config.Database = 'auto'

-- ---------------------------------------------------------------------------
-- Interação no mundo / World interaction
--   Perto aparece só o NOME. SEGURANDO ALT aparecem as opções (com Garden-UI usa o menu dele).
-- ---------------------------------------------------------------------------
Config.Interact = { Key = 0x8AAA0AD4, Label = 'ALT', Range = 2.6 }
Config.Keys     = { confirm = 0x07CE1E61, cancel = 0x8CC9CD42, back = 0xF84FA74F }   -- clique confirma na mira · X ou botão direito volta (nunca E: perto de NPC o E agarra)
Config.SpawnRange = 80.0

-- ---------------------------------------------------------------------------
-- Regiões de animais / Animal regions  (/pets_mestre → Regiões)
--   O mestre marca um centro + raio e a lista de animais (quantidade, horário e dias opcionais).
--   Um jogador perto vira o "anfitrião" e cria os bichos em rede: todos veem os mesmos.
--   The master marks a center + radius and the animal list. One nearby player hosts them (networked).
-- ---------------------------------------------------------------------------
Config.Regions = {
    Enabled        = true,
    ActivateDist   = 120.0,   -- metros além do raio para acordar a região / meters beyond the radius to wake it up
    CheckMs        = 2500,    -- de quanto em quanto tempo o cliente confere / client check interval
    MaxPerRegion   = 12,      -- animais por região (soma dos modelos) / animals per region
    MaxPerHost     = 24,      -- animais que um único jogador mantém / animals one player keeps
    MaxTotal       = 80,      -- animais de região no servidor todo / server-wide
    RespawnSeconds = 180,     -- tempo para repor um animal morto/caçado / respawn delay
    MinRadius      = 5,
    MaxRadius      = 300,
    -- sugestões no painel (pode digitar qualquer modelo) / suggestions in the panel (any model works)
    Models = {
        'a_c_deer_01', 'a_c_buck_01', 'a_c_elk_01', 'a_c_moose_01', 'a_c_rabbit_01', 'a_c_squirrel_01', 'a_c_raccoon_01',
        'a_c_fox_01', 'a_c_coyote_01', 'a_c_wolf', 'a_c_bear_01', 'a_c_boar_01', 'a_c_pronghorn_01', 'a_c_bighornram_01',
        'a_c_turkey_01', 'a_c_chicken_01', 'a_c_rooster_01', 'a_c_pig_01', 'a_c_sheep_01', 'a_c_goat_01', 'a_c_cow',
        'a_c_bull_01', 'a_c_ox_01', 'a_c_duck_01', 'a_c_goosecanada_01', 'a_c_cat_01', 'a_c_dogstreet_01', 'a_c_crow_01',
        'a_c_pigeon', 'a_c_skunk_01', 'a_c_possum_01', 'a_c_armadillo_01', 'a_c_beaver_01', 'a_c_muskrat_01', 'a_c_alligator_01',
    },
}

-- ---------------------------------------------------------------------------
-- Limites / Limits
-- ---------------------------------------------------------------------------
Config.Limits = {
    Owned = 4,          -- pets por personagem / pets per character
    Out   = 2,          -- pets fora ao mesmo tempo / pets out at once
    Places = 3,         -- comedouros + camas + gaiolas por personagem / bowls + beds + cages per character
}
-- Dono do servidor pode dar mais vagas (VIP etc.): devolva um número / return a number for more slots
Config.ExtraOwned = function(src) return 0 end

-- ---------------------------------------------------------------------------
-- Pontos (cadastrados com a mira: /pets_mestre → Pontos → Novo)
--   mode: 'npc' (cria a pessoa), 'prop' (cria o objeto) ou 'ponto' (só o lugar)
--   extras: objetos a mais { modelo, x, y, z, giro }
-- ---------------------------------------------------------------------------
Config.PointTypes = {
    loja = {
        label  = { pt = 'Loja de Pets', en = 'Pet Shop' },
        prompt = { pt = 'Adotar e comprar', en = 'Adopt & shop' },
        mode   = 'npc', npc = 'cs_mp_harriet_davenport', npcFallback = 'u_m_m_valgenstoreowner_01', scenario = 'WORLD_HUMAN_STAND_WAITING',
        extras = {},   -- só o NPC / NPC only  (ex.: { { 'p_birdcage01x', -1.2, 0.5, 0.0, 0.0 } })
        blip   = 'blip_shop_animal_trapper', range = 2.6,
    },
    vet = {
        label  = { pt = 'Veterinário', en = 'Veterinarian' },
        prompt = { pt = 'Cuidar dos pets', en = 'Pet care' },
        mode   = 'npc', npc = 'u_m_m_valdoctor_01', npcFallback = 'u_m_m_rhddoctor_01', scenario = 'WORLD_HUMAN_STAND_WAITING',
        extras = {},   -- só o NPC / NPC only
        blip   = 'blip_shop_doctor', range = 2.6,
    },
    -- Abrigo: onde você entrega os pets de rua que resgatou; famílias (NPCs) vêm buscar e levam embora
    -- Shelter: where you hand in the rescued strays; families (NPCs) come and take them home
    abrigo = {
        label  = { pt = 'Abrigo de Pets', en = 'Pet Shelter' },
        prompt = { pt = 'Entregar para adoção', en = 'Hand in for adoption' },
        mode   = 'npc', npc = 'a_f_m_valtownfolk_01', npcFallback = 'a_m_m_valtownfolk_01', scenario = 'WORLD_HUMAN_STAND_WAITING',
        extras = {},
        blip   = 'blip_animal', range = 2.6,
    },
}

-- ---------------------------------------------------------------------------
-- Pets de rua / Strays
--   Bichos abandonados aparecem nas cidades. Chegue perto, segure ALT (ou use a Coleira) e ganhe a
--   confiança dele no minijogo. Deu certo: ele vira seu. Leve ao Abrigo e uma família adota.
--   Abandoned animals show up in towns. Get close, hold ALT (or use the Collar) and win its trust
--   in the minigame. Success: it's yours. Take it to the Shelter and a family adopts it.
-- ---------------------------------------------------------------------------
Config.Strays = {
    Enabled  = true,
    Max      = 8,           -- quantos ficam espalhados ao mesmo tempo / how many at once
    Every    = 3,           -- minutos para aparecer outro / minutes between new ones
    Life     = 45,          -- minutos até ir embora sozinho / minutes until it wanders off
    Radius   = 18.0,        -- espalha em volta do ponto da cidade / spread around the town spot
    Collar   = 'gp_coleira',-- item gasto ao conquistar / item spent when tamed
    KeepCollarOnFail = true,-- errou: a coleira não some / failed: the collar is kept
    Blips    = false,       -- true = pets de rua aparecem no mapa / strays show on the map
    -- Bichos do mapa: a coleira também conquista qualquer animal do mundo que esteja no catálogo (Config.Pets)
    -- (galinha, gato, cachorro, porco, cabra, coelho, guaxinim, pássaros...). false = só os pets de rua
    -- Map animals: the collar also wins over any world animal that is in the catalog. false = strays only
    Wild     = true,
    WildScripted = true,
    -- bichos do mapa que a coleira NUNCA conquista (o pombo é do correio: pousa para entregar carta)
    -- map animals the collar NEVER wins over (pigeons belong to the post: they land to deliver letters)
    NoWild   = { a_c_pigeon = true },     -- também bichos criados por outros scripts (fazenda, fauna). false = só os nascidos do jogo
    -- modelos extras do mapa → espécie do catálogo / extra map models → catalog species
    Models   = { a_c_dogcatahoulacur_01 = 'catahoula', a_c_cat_01 = 'gato', a_c_chicken_01 = 'galinha', a_c_rooster_01 = 'galo',
                 a_c_pig_01 = 'porco', a_c_cow = 'vaca', a_c_ox_01 = 'boi' },   -- porco, vaca e boi do mapa também
    -- espécies que aparecem na rua e o peso de cada uma / species found on the street and their weight
    Species  = { { 'viralata', 30 }, { 'andarilho', 22 }, { 'gato', 25 }, { 'sabujo', 8 }, { 'collie', 6 }, { 'catahoula', 4 }, { 'husky', 3 }, { 'poodle', 2 } },
    -- lugares (nome, x, y) — o chão é achado sozinho / spots (name, x, y) — the ground is found automatically
    Spots    = {
        { 'Valentine', -297.0, 791.0 },   { "Saint Denis", 2629.0, -1311.0 }, { 'Rhodes', 1291.0, -1301.0 },
        { 'Strawberry', -1792.0, -397.0 }, { 'Blackwater', -799.0, -1292.0 }, { 'Annesburg', 2925.0, 1338.0 },
        { 'Van Horn', 2980.0, 570.0 },    { 'Emerald Ranch', 1416.0, 311.0 }, { 'Armadillo', -3700.0, -2600.0 },
        { 'Crystal Lake', 2120.0, -600.0 },
    },
    -- minijogo por raridade: acertos, erros permitidos, velocidade e tamanho da zona do coração
    -- minigame per rarity: hits needed, misses allowed, speed and heart zone size
    Game = {
        comum    = { hits = 4, misses = 3, speed = 1.0, zone = 22 },
        incomum  = { hits = 5, misses = 3, speed = 1.2, zone = 18 },
        raro     = { hits = 6, misses = 2, speed = 1.45, zone = 15 },
        lendario = { hits = 7, misses = 2, speed = 1.7, zone = 12 },
    },
    Name = { pt = 'De Rua', en = 'Stray' },   -- sobrenome que o pet ganha / pet name suffix
}

-- Abrigo / Shelter
--   Só pets resgatados da rua podem ser entregues (OnlyRescued). Cada um espera um pouco no abrigo,
--   uma família chega, faz carinho e leva embora. Você ganha a recompensa (mais se ele estiver bem cuidado).
--   Only rescued strays can be handed in. Each waits a bit, a family arrives, pets it and takes it home.
--   You get the reward (more if it is well cared for).
Config.Shelter = {
    OnlyRescued = true,
    Max     = 6,                    -- pets esperando por abrigo / pets waiting per shelter
    Wait    = { 40, 120 },          -- segundos até a família chegar / seconds until the family arrives
    Reward  = { comum = 3, incomum = 5, raro = 8, lendario = 14 },   -- com o Garden Bank ligado, passa pelo teto do Comprador Municipal
    CareBonus = 0.5,                -- até +50% se fome, sede, diversão, limpeza e energia estiverem altas
    Adopters = { 'a_m_m_valtownfolk_01', 'a_f_m_valtownfolk_01', 'a_m_m_rhdtownfolk_01', 'a_f_m_rhdtownfolk_01', 'a_m_o_sdupperclass_01', 'a_f_o_sdupperclass_01', 'a_m_m_valfarmer_01' },
    Slots   = { { 1.3, 1.2 }, { -1.3, 1.2 }, { 2.0, 0.0 }, { -2.0, 0.0 }, { 0.7, 2.1 }, { -0.7, 2.1 } },   -- onde os pets esperam (em volta do NPC)
}
-- Vitrine: lugar onde o pet aparece no "Ver de perto" (o mestre marca em Pontos → Novo: Vitrine)
-- Showcase: spot where the pet shows up on "Look closer" (master places it at Spots → New: Showcase)
Config.PointTypes.vitrine = {
    label = { pt = 'Vitrine (ver de perto)', en = 'Showcase (look closer)' },
    mode = 'ponto', showcase = true, range = 0.0, ghost = 'a_c_dogstreet_01',   -- o cachorro mostra para onde o pet vai olhar
}
Config.Preview = {
    Range     = 60.0,   -- usa a vitrine mais perto até esta distância; sem vitrine, o pet aparece na sua frente
    CamDist   = 2.4,    -- distância da câmera / camera distance
    CamHeight = 0.55,   -- altura da câmera / camera height
}
Config.NpcFallback = 'a_m_m_valtownfolk_01'

-- ---------------------------------------------------------------------------
-- Raridade / Rarity  (cor do selo na loja e chance de aparecer na rotação)
-- ---------------------------------------------------------------------------
Config.Rarities = {
    comum    = { label = { pt = 'Comum', en = 'Common' },       color = '#9aa3ad', always = true },
    incomum  = { label = { pt = 'Incomum', en = 'Uncommon' },   color = '#5fdc8c', chance = 0.80, stock = 3 },
    raro     = { label = { pt = 'Raro', en = 'Rare' },          color = '#2bb5d8', chance = 0.45, stock = 2 },
    lendario = { label = { pt = 'Lendário', en = 'Legendary' }, color = '#f2c14e', chance = 0.15, stock = 1 },
}
-- Rotação da loja: os não-comuns trocam a cada X horas reais (e respeitam a estação)
-- Shop rotation: non-commons rotate every X real hours (and follow the season)
Config.Rotation = { Hours = 24 }

-- Estações (pelo mês real) / Seasons (by the real month)
--   Hemisfério norte como no jogo (dez–fev = inverno). Troque se quiser.
Config.Seasons = {
    labels = { primavera = { pt = 'Primavera', en = 'Spring' }, verao = { pt = 'Verão', en = 'Summer' }, outono = { pt = 'Outono', en = 'Autumn' }, inverno = { pt = 'Inverno', en = 'Winter' } },
    months = { [12] = 'inverno', [1] = 'inverno', [2] = 'inverno', [3] = 'primavera', [4] = 'primavera', [5] = 'primavera',
               [6] = 'verao', [7] = 'verao', [8] = 'verao', [9] = 'outono', [10] = 'outono', [11] = 'outono' },
}

-- ---------------------------------------------------------------------------
-- Tipos de bicho: cenários do jogo para cada ação / Animal kinds: game scenarios per action
--   sit, rest, sleep, sniff, dig, beg, roll, bark, howl, dead (fingir de morto), eat, drink, growl, claw, mud, perch
-- ---------------------------------------------------------------------------
Config.Kinds = {
    dog = { follow = true, scale = 0.6,
        sc = { sit = 'WORLD_ANIMAL_DOG_SITTING', rest = 'WORLD_ANIMAL_DOG_RESTING', sleep = 'WORLD_ANIMAL_DOG_SLEEPING', sniff = 'WORLD_ANIMAL_DOG_SNIFFING_GROUND',
               dig = 'WORLD_ANIMAL_DOG_DIGGING', beg = 'WORLD_ANIMAL_DOG_BEGGING', roll = 'WORLD_ANIMAL_DOG_ROLL_GROUND', bark = 'WORLD_ANIMAL_DOG_BARKING_UP',
               howl = 'WORLD_ANIMAL_DOG_HOWLING_SITTING', dead = 'WORLD_ANIMAL_DOG_INJURED_ON_GROUND', eat = 'WORLD_ANIMAL_DOG_EATING_GROUND',
               drink = 'WORLD_ANIMAL_DOG_DRINK_GROUND', growl = 'WORLD_ANIMAL_DOG_GUARD_GROWL' } },
    cat = { follow = true, scale = 0.6,
        sc = { sit = 'WORLD_ANIMAL_CAT_SITTING', rest = 'WORLD_ANIMAL_CAT_RESTING', sleep = 'WORLD_ANIMAL_CAT_SLEEPING', eat = 'WORLD_ANIMAL_CAT_EATING',
               drink = 'WORLD_ANIMAL_CAT_DRINKING', claw = 'WORLD_ANIMAL_CAT_CLAW_SHARPEN' } },
    fox = { follow = true, scale = 0.6,
        sc = { sit = 'WORLD_ANIMAL_FOX_SITTING', rest = 'WORLD_ANIMAL_FOX_RESTING', sleep = 'WORLD_ANIMAL_FOX_SLEEPING', dig = 'WORLD_ANIMAL_FOX_DIGGING',
               eat = 'WORLD_ANIMAL_FOX_EATING_GROUND', drink = 'WORLD_ANIMAL_FOX_DRINK_GROUND', dead = 'WORLD_ANIMAL_FOX_INJURED_ON_GROUND' } },
    wolf = { follow = true, scale = 0.55,
        sc = { sit = 'WORLD_ANIMAL_WOLF_SMALL_SITTING', rest = 'WORLD_ANIMAL_WOLF_SMALL_RESTING', sleep = 'WORLD_ANIMAL_WOLF_SMALL_SLEEPING',
               sniff = 'WORLD_ANIMAL_WOLF_SMALL_SNIFFING_GROUND', howl = 'WORLD_ANIMAL_WOLF_SMALL_HOWLING_SITTING', eat = 'WORLD_ANIMAL_WOLF_SMALL_EATING',
               drink = 'WORLD_ANIMAL_WOLF_SMALL_DRINKING', dead = 'WORLD_ANIMAL_WOLF_SMALL_INJURED_ON_GROUND' } },
    pig = { follow = true, scale = 0.5,
        sc = { sit = 'WORLD_ANIMAL_PIG_SITTING', rest = 'WORLD_ANIMAL_PIG_RESTING', sleep = 'WORLD_ANIMAL_PIG_SLEEPING', eat = 'WORLD_ANIMAL_PIG_GRAZING',
               dig = 'WORLD_ANIMAL_PIG_GRAZING', drink = 'WORLD_ANIMAL_PIG_DRINK_GROUND', mud = 'WORLD_ANIMAL_PIG_ROLL_MUD', dead = 'WORLD_ANIMAL_PIG_INJURED_ON_GROUND' } },
    goat = { follow = true, scale = 0.55,
        sc = { rest = 'WORLD_ANIMAL_GOAT_RESTING_DOMESTIC', sleep = 'WORLD_ANIMAL_GOAT_SLEEPING_DOMESTIC', eat = 'WORLD_ANIMAL_GOAT_GRAZING_DOMESTIC',
               drink = 'WORLD_ANIMAL_GOAT_DRINK_GROUND_DOMESTIC', dead = 'WORLD_ANIMAL_GOAT_INJURED_ON_GROUND' } },
    poultry = { follow = true, scale = 0.6,
        sc = { rest = 'WORLD_ANIMAL_CHICKEN_RESTING', sleep = 'WORLD_ANIMAL_CHICKEN_SLEEPING', eat = 'WORLD_ANIMAL_CHICKEN_EATING' } },
    critter = { follow = true, scale = 0.7, sc = {} },
    -- gado (vaca e boi) · sem cenários próprios por enquanto: segue o dono, come e descansa do jeito do jogo
    cow = { follow = true, scale = 1.0, sc = {} },
    bird = { follow = false, bird = true, scale = 0.8, sc = { perch = 'WORLD_ANIMAL_BIRD_ON_PERCH' } },
}

-- ---------------------------------------------------------------------------
-- Espécies / Species  (o mestre edita tudo em Configurar → Espécies)
--   kind = Config.Kinds · rarity = Config.Rarities · season = 'all' ou estação
--   can = habilidades: fetch (buscar bola), dig (caça ao tesouro), hunt (caçar), guard (proteger o dono),
--         track (farejar rastro), shoulder (pousa no ombro), cage (mora na gaiola), fly (voa e volta)
--   coats = quantas pelagens (presets do jogo) dá para escolher · sc = cenários próprios (por cima do tipo)
--   loot = tabela de achados da caça ao tesouro (Config.Loot: comum · raros · lendarios; sem loot = comum)
-- ---------------------------------------------------------------------------
Config.Pets = {
    -- cães / dogs
    { id = 'viralata',  model = 'a_c_dogstreet_01',            kind = 'dog', rarity = 'comum',    season = 'all',     price = 20,  coats = 4, can = { fetch = true, dig = true, guard = true },
      label = { pt = 'Vira-lata', en = 'Street Mutt' }, lore = { pt = 'Esperto, leal e sempre com fome.', en = 'Clever, loyal and always hungry.' } },
    { id = 'andarilho', model = 'a_c_doghobo_01',              kind = 'dog', rarity = 'comum',    season = 'all',     price = 15,  coats = 3, can = { fetch = true, dig = true },
      label = { pt = 'Cão Andarilho', en = 'Drifter Dog' }, lore = { pt = 'Já viu de tudo na estrada. Acha coisa onde ninguém procura.', en = 'Has seen it all on the road. Finds things nobody looks for.' }, loot = 'comum' },
    { id = 'labrador',  model = 'a_c_doglab_01',               kind = 'dog', rarity = 'comum',    season = 'all',     price = 45,  coats = 4, can = { fetch = true, dig = true, track = true },
      label = { pt = 'Labrador', en = 'Labrador' }, lore = { pt = 'Ama buscar a bola e nadar.', en = 'Loves fetching and swimming.' } },
    { id = 'collie',    model = 'a_c_dogcollie_01',            kind = 'dog', rarity = 'comum',    season = 'all',     price = 55, coats = 3, can = { fetch = true, guard = true },
      label = { pt = 'Collie', en = 'Collie' }, lore = { pt = 'Pastor nato, aprende truques rápido.', en = 'A born herder that learns tricks fast.' } },
    { id = 'pastor',    model = 'a_c_dogaustraliansheperd_01', kind = 'dog', rarity = 'incomum',  season = 'all',     price = 60, coats = 3, can = { fetch = true, guard = true, track = true },
      label = { pt = 'Pastor Australiano', en = 'Australian Shepherd' }, lore = { pt = 'Energia sem fim e olhos de duas cores.', en = 'Endless energy and two-colored eyes.' } },
    { id = 'foxhound',  model = 'a_c_dogamericanfoxhound_01',  kind = 'dog', rarity = 'incomum',  season = 'outono',  price = 50, coats = 3, can = { fetch = true, hunt = true, track = true },
      label = { pt = 'Foxhound Americano', en = 'American Foxhound' }, lore = { pt = 'Cão de caça de faro fino.', en = 'A hunting hound with a keen nose.' } },
    { id = 'coonhound', model = 'a_c_dogbluetickcoonhound_01', kind = 'dog', rarity = 'incomum',  season = 'all',     price = 50, coats = 3, can = { fetch = true, hunt = true, track = true },
      label = { pt = 'Coonhound Bluetick', en = 'Bluetick Coonhound' }, lore = { pt = 'Late alto quando acha um rastro.', en = 'Bays loud when it finds a trail.' } },
    { id = 'catahoula', model = 'a_c_dogcatahoulacur_01',      kind = 'dog', rarity = 'incomum',  season = 'all',     price = 60, coats = 3, can = { fetch = true, guard = true, hunt = true },
      label = { pt = 'Catahoula', en = 'Catahoula Cur' }, lore = { pt = 'Cão de trabalho da Louisiana, pelagem manchada.', en = 'A Louisiana working dog with a spotted coat.' } },
    { id = 'retriever', model = 'a_c_dogchesbayretriever_01',  kind = 'dog', rarity = 'incomum',  season = 'verao',   price = 65, coats = 3, can = { fetch = true, hunt = true },
      label = { pt = 'Retriever de Chesapeake', en = 'Chesapeake Retriever' }, lore = { pt = 'Busca qualquer coisa, até na água.', en = 'Retrieves anything, even from water.' } },
    { id = 'sabujo',    model = 'a_c_doghound_01',             kind = 'dog', rarity = 'comum',    season = 'all',     price = 45,  coats = 3, can = { fetch = true, track = true, dig = true },
      label = { pt = 'Sabujo', en = 'Hound' }, lore = { pt = 'Orelhas compridas, nariz melhor ainda.', en = 'Long ears, even better nose.' } },
    { id = 'husky',     model = 'a_c_doghusky_01',             kind = 'dog', rarity = 'raro',     season = 'inverno', price = 80, coats = 3, can = { fetch = true, guard = true },
      label = { pt = 'Husky', en = 'Husky' }, lore = { pt = 'Veio do norte gelado. Uiva para a lua.', en = 'From the frozen north. Howls at the moon.' } },
    { id = 'poodle',    model = 'a_c_dogpoodle_01',            kind = 'dog', rarity = 'raro',     season = 'primavera', price = 75, coats = 3, can = { fetch = true },
      label = { pt = 'Poodle', en = 'Poodle' }, lore = { pt = 'Elegante, vaidoso e muito inteligente.', en = 'Elegant, vain and very smart.' } },
    { id = 'mastim',    model = 'a_c_doglion_01',              kind = 'dog', rarity = 'raro',     season = 'all',     price = 90, coats = 2, can = { fetch = true, guard = true, hunt = true },
      label = { pt = 'Mastim', en = 'Mastiff' }, lore = { pt = 'Grande como um leão. Protege o dono de tudo.', en = 'Big as a lion. Guards its owner from anything.' } },
    { id = 'rufus',     model = 'a_c_dogrufus_01',             kind = 'dog', rarity = 'lendario', season = 'all',     price = 175, coats = 1, can = { fetch = true, dig = true, guard = true, track = true },
      label = { pt = 'Cão de Fazenda Lendário', en = 'Legendary Farm Dog' }, lore = { pt = 'Dizem que já salvou uma família inteira.', en = 'They say it once saved a whole family.' }, loot = 'raros' },
    -- gatos e raposas / cats & foxes
    { id = 'gato',      model = 'a_c_cat_01',                  kind = 'cat', rarity = 'comum',    season = 'all',     price = 18,  coats = 6, can = {},
      label = { pt = 'Gato', en = 'Cat' }, lore = { pt = 'Segue você quando quer. Ronrona quando gosta.', en = 'Follows you when it wants. Purrs when it likes you.' } },
    { id = 'raposa',    model = 'a_c_fox_01',                  kind = 'fox', rarity = 'raro',     season = 'outono',  price = 70, coats = 3, can = { dig = true, hunt = true },
      label = { pt = 'Raposa', en = 'Fox' }, lore = { pt = 'Criada desde filhote. Cava atrás de tesouros.', en = 'Raised from a kit. Digs for treasure.' } },
    -- selvagens criados / raised wild ones
    { id = 'lobinho',   model = 'a_c_wolf_small',              kind = 'wolf', rarity = 'raro',    season = 'inverno', price = 130, coats = 3, can = { guard = true, hunt = true, track = true },
      label = { pt = 'Lobinho', en = 'Wolf Pup' }, lore = { pt = 'Um lobo criado por gente. Nunca esquece quem o salvou.', en = 'A wolf raised by people. Never forgets who saved it.' } },
    { id = 'coiote',    model = 'a_c_coyote_01',               kind = 'wolf', rarity = 'incomum', season = 'verao',   price = 60, coats = 2, can = { hunt = true, dig = true },
      label = { pt = 'Coiote', en = 'Coyote' }, lore = { pt = 'Desconfiado, mas fiel ao dono.', en = 'Wary, but loyal to its owner.' },
      sc = { sit = 'WORLD_ANIMAL_COYOTE_RESTING', rest = 'WORLD_ANIMAL_COYOTE_RESTING', sleep = 'WORLD_ANIMAL_COYOTE_SLEEPING', sniff = 'WORLD_ANIMAL_COYOTE_SNIFFING_GROUND',
             howl = 'WORLD_ANIMAL_COYOTE_HOWLING_SITTING', dig = 'WORLD_ANIMAL_COYOTE_DIGGING', eat = 'WORLD_ANIMAL_COYOTE_EATING_GROUND', drink = 'WORLD_ANIMAL_COYOTE_DRINK_GROUND' } },
    -- fazenda / farm
    { id = 'porco',     model = 'a_c_pig_01',                  kind = 'pig', rarity = 'comum',    season = 'all',     price = 30,  coats = 3, can = { dig = true },
      label = { pt = 'Porquinho', en = 'Piglet' }, lore = { pt = 'Fuça a terra e acha trufas.', en = 'Roots in the dirt and finds truffles.' }, loot = 'lendarios' },
    { id = 'cabra',     model = 'a_c_goat_01',                 kind = 'goat', rarity = 'comum',   season = 'all',     price = 25,  coats = 3, can = {},
      label = { pt = 'Cabrita', en = 'Little Goat' }, lore = { pt = 'Come de tudo. De tudo mesmo.', en = 'Eats anything. Really anything.' } },
    { id = 'galinha',   model = 'a_c_chicken_01',              kind = 'poultry', rarity = 'comum', season = 'all',    price = 8,  coats = 3, can = {},
      label = { pt = 'Galinha', en = 'Hen' }, lore = { pt = 'Cisca atrás de você o dia todo.', en = 'Pecks along behind you all day.' } },
    { id = 'galo',      model = 'a_c_rooster_01',              kind = 'poultry', rarity = 'comum', season = 'all',    price = 10,  coats = 2, can = {},
      label = { pt = 'Galo', en = 'Rooster' }, lore = { pt = 'O despertador da fazenda.', en = 'The farm alarm clock.' },
      sc = { rest = 'WORLD_ANIMAL_ROOSTER_RESTING', eat = 'WORLD_ANIMAL_ROOSTER_EATING' } },
    -- vaca e boi (os mesmos modelos do Curral) · a coleira conquista os do mapa; os do Curral nunca (são da fazenda)
    { id = 'vaca',      model = 'a_c_cow',                     kind = 'cow', rarity = 'incomum', season = 'all',     price = 40,  coats = 4, can = {},
      label = { pt = 'Vaquinha', en = 'Little Cow' }, lore = { pt = 'Mansa, curiosa e sempre com fome. Atende pelo nome.', en = 'Gentle, curious and always hungry. Comes when called.' } },
    { id = 'boi',       model = 'a_c_ox_01',                   kind = 'cow', rarity = 'raro',    season = 'all',     price = 60,  coats = 3, can = { guard = true },
      label = { pt = 'Boi', en = 'Ox' }, lore = { pt = 'Grande, calmo e teimoso. Ninguém chega perto do dono.', en = 'Big, calm and stubborn. Nobody gets close to its owner.' } },
    -- bichinhos / critters
    { id = 'guaxinim',  model = 'a_c_raccoon_01',              kind = 'critter', rarity = 'incomum', season = 'all',  price = 45,  coats = 2, can = { dig = true },
      label = { pt = 'Guaxinim', en = 'Raccoon' }, lore = { pt = 'Ladrãozinho de mãos pequenas. Acha moedas.', en = 'A tiny-handed thief. Finds coins.' }, loot = 'comum',
      sc = { eat = 'WORLD_ANIMAL_RACCOON_EATING_GROUND', dig = 'WORLD_ANIMAL_RACCOON_EATING_GROUND' } },
    { id = 'gamba',     model = 'a_c_possum_01',               kind = 'critter', rarity = 'comum', season = 'all',    price = 35,  coats = 2, can = {},
      label = { pt = 'Gambá', en = 'Opossum' }, lore = { pt = 'Finge de morto melhor que ninguém.', en = 'Plays dead better than anyone.' },
      sc = { eat = 'WORLD_ANIMAL_POSSUM_EAT_GROUND', drink = 'WORLD_ANIMAL_POSSUM_DRINK_GROUND' } },
    { id = 'cangamba',  model = 'a_c_skunk_01',                kind = 'critter', rarity = 'raro', season = 'primavera', price = 75, coats = 2, can = { dig = true },
      label = { pt = 'Cangambá', en = 'Skunk' }, lore = { pt = 'Ninguém mexe com você quando ele está perto.', en = 'Nobody bothers you while it is around.' },
      sc = { dig = 'WORLD_ANIMAL_SKUNK_DIGGING', eat = 'WORLD_ANIMAL_SKUNK_EATING' } },
    { id = 'coelho',    model = 'a_c_rabbit_01',               kind = 'critter', rarity = 'incomum', season = 'primavera', price = 22, coats = 3, can = {},
      label = { pt = 'Coelho', en = 'Rabbit' }, lore = { pt = 'Pula atrás de você e mexe o nariz sem parar.', en = 'Hops after you, nose always twitching.' },
      sc = { eat = 'WORLD_ANIMAL_RABBIT_GRAZING', drink = 'WORLD_ANIMAL_RABBIT_DRINKING' } },
    { id = 'esquilo',   model = 'a_c_squirrel_01',             kind = 'critter', rarity = 'comum', season = 'all',    price = 20,  coats = 2, can = { shoulder = true },
      label = { pt = 'Esquilo', en = 'Squirrel' }, lore = { pt = 'Sobe no seu ombro e guarda nozes nos bolsos.', en = 'Climbs your shoulder and hides nuts in your pockets.' },
      sc = { eat = 'WORLD_ANIMAL_SQUIRREL_EATING' }, shoulder = { bone = 'root', pos = { 0.17, -0.03, 0.52 }, rot = { 0.0, 0.0, 0.0 } } },
    { id = 'tatu',      model = 'a_c_armadillo_01',            kind = 'critter', rarity = 'raro', season = 'verao',   price = 60, coats = 1, can = { dig = true },
      label = { pt = 'Tatu', en = 'Armadillo' }, lore = { pt = 'Cava buracos melhor que pá.', en = 'Digs better than a shovel.' } },
    -- pássaros / birds  (ombro, gaiola e voo / shoulder, cage & flight)
    { id = 'papagaio',  model = 'a_c_parrot_01',               kind = 'bird', rarity = 'raro',   season = 'verao',   price = 110, coats = 3, can = { shoulder = true, cage = true, fly = true },
      label = { pt = 'Papagaio', en = 'Parrot' }, lore = { pt = 'Repete o que ouve. Ama um ombro.', en = 'Repeats what it hears. Loves a shoulder.' },
      sc = { perch = 'WORLD_ANIMAL_PARROT_ON_PERCH' } },
    { id = 'periquito', model = 'a_c_carolinaparakeet_01',     kind = 'bird', rarity = 'lendario', season = 'all',   price = 150, coats = 1, can = { shoulder = true, cage = true, fly = true },
      label = { pt = 'Periquito-da-Carolina', en = 'Carolina Parakeet' }, lore = { pt = 'Quase não existem mais. Um tesouro vivo.', en = 'Almost none are left. A living treasure.' },
      sc = { perch = 'WORLD_ANIMAL_CAROLINAPARAKEET_ON_PERCH' } },
    { id = 'cardeal',   model = 'a_c_cardinal_01',             kind = 'bird', rarity = 'comum',  season = 'all',     price = 30,  coats = 1, can = { shoulder = true, cage = true, fly = true },
      label = { pt = 'Cardeal', en = 'Cardinal' }, lore = { pt = 'Vermelho vivo e canto bonito.', en = 'Bright red with a lovely song.' } },
    { id = 'gaio',      model = 'a_c_bluejay_01',              kind = 'bird', rarity = 'comum',  season = 'primavera', price = 30, coats = 1, can = { shoulder = true, cage = true, fly = true },
      label = { pt = 'Gaio-Azul', en = 'Blue Jay' }, lore = { pt = 'Barulhento e corajoso.', en = 'Loud and brave.' } },
    { id = 'corvo',     model = 'a_c_raven_01',                kind = 'bird', rarity = 'incomum', season = 'outono', price = 55, coats = 1, can = { shoulder = true, fly = true, track = true },
      label = { pt = 'Corvo', en = 'Raven' }, lore = { pt = 'Inteligente demais. Traz coisas brilhantes.', en = 'Too clever. Brings back shiny things.' }, loot = 'comum' },
    { id = 'coruja',    model = 'a_c_owl_01',                  kind = 'bird', rarity = 'raro',   season = 'inverno', price = 100, coats = 1, can = { shoulder = true, fly = true, track = true },
      label = { pt = 'Coruja', en = 'Owl' }, lore = { pt = 'Enxerga tudo de noite.', en = 'Sees everything at night.' },
      sc = { perch = 'WORLD_ANIMAL_OWL_ON_PERCH' }, shoulder = { bone = 'root', pos = { -0.19, -0.03, 0.58 }, rot = { 0.0, 0.0, 0.0 } } },
    { id = 'gaviao',    model = 'a_c_hawk_01',                 kind = 'bird', rarity = 'raro',   season = 'all',     price = 120, coats = 1, can = { shoulder = true, fly = true, track = true, hunt = true },
      label = { pt = 'Gavião', en = 'Hawk' }, lore = { pt = 'Voa alto e mostra onde estão os bichos.', en = 'Flies high and shows where the animals are.' },
      shoulder = { bone = 'root', pos = { -0.19, -0.03, 0.58 }, rot = { 0.0, 0.0, 0.0 } } },
    { id = 'pombo',     model = 'a_c_pigeon',                  kind = 'bird', rarity = 'comum',  season = 'all',     price = 12,  coats = 2, can = { shoulder = true, cage = true, fly = true },
      label = { pt = 'Pombo', en = 'Pigeon' }, lore = { pt = 'Sempre sabe voltar para casa.', en = 'Always finds the way home.' },
      sc = { perch = 'WORLD_ANIMAL_PIGEON_ON_PERCH' } },
}

-- ---------------------------------------------------------------------------
-- Necessidades (0–100) / Needs  · quanto cai por hora real / how much drops per real hour
--   out = fora com você · home = guardado
-- ---------------------------------------------------------------------------
Config.Needs = {
    hunger = { out = 6,  home = 2 },
    thirst = { out = 8,  home = 3 },
    fun    = { out = 3,  home = 5 },     -- em casa fica entediado / bored at home
    clean  = { out = 4,  home = 1 },
    energy = { out = 8,  home = -25 },   -- negativo = recupera / negative = recovers
    Starve = 6,          -- vida perdida por hora com fome OU sede zeradas / health lost per hour when starving
    Grumpy = 30,         -- humor abaixo disso: pode recusar truques / below this mood: may refuse tricks
    Tired  = 15,         -- energia abaixo disso: não brinca nem cava / below this energy: won't play or dig
}

-- Crescimento: nasce filhote e cresce até adulto / Growth: born young, grows to adult
--   tamanho inicial = scale do tipo (ou da espécie) · adulto = 1.0 (ou maxScale)
Config.Growth = { Hours = 48 }

-- Nível (afeto e experiência) / Level (bond & experience)
Config.Levels = { 0, 30, 80, 150, 250, 380, 540, 740, 980, 1260 }   -- XP de cada nível 1..10
Config.Xp = { pet = 2, feed = 3, water = 2, play = 4, fetch = 6, trick = 3, train = 8, treasure = 12, hunt = 10, groom = 3, walk = 1 }
-- O que cada nível libera / What each level unlocks
Config.Unlock = { fetch = 2, dig = 3, track = 4, hunt = 5, guard = 5, fly = 2 }

-- Personalidades (cada pet nasce com 2) / Personalities (each pet is born with 2)
Config.Traits = {
    brincalhao = { label = { pt = 'Brincalhão', en = 'Playful' },   fun = 1.5, funDecay = 1.3 },
    guloso     = { label = { pt = 'Guloso', en = 'Greedy' },        hungerDecay = 1.3, food = 1.3 },
    dorminhoco = { label = { pt = 'Dorminhoco', en = 'Sleepy' },    energyDecay = 1.3 },
    corajoso   = { label = { pt = 'Corajoso', en = 'Brave' },       guard = 1.5 },
    faro       = { label = { pt = 'Faro Fino', en = 'Keen Nose' },  luck = 1 },
    carinhoso  = { label = { pt = 'Carinhoso', en = 'Cuddly' },     bond = 1.5 },
    limpinho   = { label = { pt = 'Limpinho', en = 'Tidy' },        cleanDecay = 0.6 },
    esperto    = { label = { pt = 'Esperto', en = 'Smart' },        learn = 1.5 },
    teimoso    = { label = { pt = 'Teimoso', en = 'Stubborn' },     learn = 0.7, refuse = 0.15 },
    preguicoso = { label = { pt = 'Preguiçoso', en = 'Lazy' },      xp = 0.85, energyDecay = 0.8 },
}

-- ---------------------------------------------------------------------------
-- Truques (aprendidos no Adestramento) / Tricks (learned in Training)
--   sc = ação do Config.Kinds (o bicho precisa ter esse cenário) · level = nível mínimo · steps = comandos do minijogo
-- ---------------------------------------------------------------------------
Config.Tricks = {
    { id = 'sentar',  sc = 'sit',   level = 1, steps = 4, label = { pt = 'Sentar', en = 'Sit' } },
    { id = 'deitar',  sc = 'rest',  level = 1, steps = 4, label = { pt = 'Deitar', en = 'Lie Down' } },
    { id = 'pedir',   sc = 'beg',   level = 2, steps = 5, label = { pt = 'Pedir', en = 'Beg' } },
    { id = 'latir',   sc = 'bark',  level = 2, steps = 5, label = { pt = 'Falar', en = 'Speak' } },
    { id = 'rolar',   sc = 'roll',  level = 3, steps = 6, label = { pt = 'Rolar', en = 'Roll Over' } },
    { id = 'uivar',   sc = 'howl',  level = 3, steps = 6, label = { pt = 'Uivar', en = 'Howl' } },
    { id = 'dormir',  sc = 'sleep', level = 2, steps = 5, label = { pt = 'Soneca', en = 'Nap' } },
    { id = 'unhas',   sc = 'claw',  level = 2, steps = 5, label = { pt = 'Afiar as Unhas', en = 'Sharpen Claws' } },
    { id = 'lama',    sc = 'mud',   level = 2, steps = 5, label = { pt = 'Rolar na Lama', en = 'Mud Roll' } },
    { id = 'morto',   sc = 'dead',  level = 5, steps = 7, label = { pt = 'Fingir de Morto', en = 'Play Dead' } },
}
Config.Training = { Cost = { 'gp_petisco', 1 }, Gain = 34, Window = 1.6 }   -- Gain = % por sessão perfeita · Window = segundos por comando

-- ---------------------------------------------------------------------------
-- Morte / Fainting  (ninguém morre de vez por padrão)
--   o pet desmaia; reanime com o Tônico ou no Veterinário. Sem isso, volta sozinho depois de X minutos.
-- ---------------------------------------------------------------------------
Config.Faint = { Minutes = 30, ReviveHealth = 40, PermaDeath = false }

-- Proteção do dono / Owner guard  (cães e lobos com guard e nível)
Config.Guard = { Range = 25.0, Players = false }   -- Players = true: defende também de jogadores
-- Caça / Hunt
Config.Hunt = { Players = false, Range = 60.0 }
-- Caça ao tesouro / Treasure hunt
Config.Treasure = { Cooldown = 8, MinDist = 35.0, MaxDist = 90.0, Timeout = 6 }   -- minutos

-- Achados da caça ao tesouro / Treasure finds  { item, qtd mín, qtd máx, peso }
--   Itens do próprio Garden Pets (vêm com imagem). pocket_watch é do rsg-core. Ponha itens do seu servidor se quiser.
--   Garden Pets own items (images included). pocket_watch is an rsg-core item. Add your server's items if you like.
Config.Loot = {
    comum     = { { 'gp_osso', 1, 1, 35 }, { 'gp_moeda', 1, 2, 30 }, { 'gp_pena', 1, 1, 20 }, { 'gp_anel', 1, 1, 8 } },
    raros     = { { 'gp_moeda', 2, 4, 30 }, { 'gp_trufa', 1, 1, 25 }, { 'gp_pena', 1, 2, 15 }, { 'gp_anel', 1, 1, 12 }, { 'pocket_watch', 1, 1, 8 } },
    lendarios = { { 'gp_trufa', 1, 2, 40 }, { 'gp_anel', 1, 2, 25 }, { 'gp_moeda', 3, 6, 20 }, { 'pocket_watch', 1, 1, 15 } },
}

-- ---------------------------------------------------------------------------
-- Itens / Items
--   use: hunger, thirst, fun, clean, health, revive · keep = não gasta ao usar
--   price = loja de pets (0 = não vende) · sell = a loja compra de volta (achados)
-- ---------------------------------------------------------------------------
Config.Items = {
    { name = 'gp_coleira',  label = { pt = 'Coleira', en = 'Collar' },                    price = 2,  useable = true,
      lore = { pt = 'Para conquistar um pet de rua. Chegue perto dele e use.', en = 'To win over a stray. Get close to it and use.' } },
    { name = 'gp_apito',    label = { pt = 'Apito de Pet', en = 'Pet Whistle' },          price = 1.5,  useable = true, keep = true,
      lore = { pt = 'Chama e guarda seus pets. Abre a roda.', en = 'Calls and stores your pets. Opens the wheel.' } },
    { name = 'gp_racao',    label = { pt = 'Ração', en = 'Pet Food' },                     price = 0.4,  useable = true, use = { hunger = 45 },
      lore = { pt = 'Um pote de ração para o pet perto de você.', en = 'A bowl of food for the pet near you.' } },
    { name = 'gp_agua',     label = { pt = 'bebedouro', en = 'Water bowl' },              price = 0.2,  useable = true, use = { thirst = 60 },
      lore = { pt = 'Água fresca para o pet beber.', en = 'Fresh water for your pet.' } },
    { name = 'gp_alpiste',  label = { pt = 'Alpiste', en = 'Birdseed' },                   price = 0.3,  useable = true, use = { hunger = 50, thirst = 20 }, birds = true,
      lore = { pt = 'Sementes para pássaros.', en = 'Seeds for birds.' } },
    { name = 'gp_petisco',  label = { pt = 'Petisco', en = 'Pet Treat' },                  price = 0.3,  useable = true, use = { hunger = 10, fun = 10 },
      lore = { pt = 'Usado no adestramento. Todo pet ama.', en = 'Used in training. Every pet loves it.' } },
    { name = 'gp_bola',     label = { pt = 'Bola', en = 'Ball' },                          price = 1.5,  useable = true, keep = true,
      lore = { pt = 'Jogue para o pet buscar.', en = 'Throw it for your pet to fetch.' } },
    { name = 'gp_osso',     label = { pt = 'Osso de Brinquedo', en = 'Chew Bone' },        price = 0.8,  useable = true, use = { fun = 40 }, sell = 0.3,
      lore = { pt = 'Diversão garantida por um tempo.', en = 'Fun guaranteed for a while.' } },
    { name = 'gp_escova',   label = { pt = 'Escova', en = 'Grooming Brush' },              price = 2,  useable = true, keep = true, use = { clean = 25, fun = 5 },
      lore = { pt = 'Escove o pet: mais limpo e mais feliz.', en = 'Brush your pet: cleaner and happier.' } },
    { name = 'gp_remedio',  label = { pt = 'Remédio Veterinário', en = 'Vet Medicine' },   price = 3, useable = true, use = { health = 50 },
      lore = { pt = 'Cura metade da vida do pet.', en = 'Heals half of the pet health.' } },
    { name = 'gp_tonico',   label = { pt = 'Tônico Reanimador', en = 'Reviving Tonic' },   price = 8, useable = true, use = { revive = true },
      lore = { pt = 'Reanima um pet desmaiado na hora.', en = 'Revives a fainted pet on the spot.' } },
    -- objetos para colocar / placeables
    { name = 'gp_comedouro', label = { pt = 'Comedouro', en = 'Food Bowl' },               price = 3, useable = true, place = 'bowl',
      lore = { pt = 'Coloque no chão e encha. Os pets comem e bebem sozinhos.', en = 'Place it and fill it. Pets eat and drink by themselves.' } },
    { name = 'gp_cama',      label = { pt = 'Caminha', en = 'Pet Bed' },                   price = 5, useable = true, place = 'bed',
      lore = { pt = 'Lugar para o pet dormir e recuperar a energia.', en = 'A spot for your pet to sleep and recover energy.' } },
    { name = 'gp_gaiola',    label = { pt = 'Gaiola', en = 'Birdcage' },                   price = 8, useable = true, place = 'cage',
      lore = { pt = 'Casa para o seu pássaro. Ele canta lá dentro.', en = 'A home for your bird. It sings inside.' } },
    -- móveis de pet (modelos ath_cat* / ath_dog*) · buffs maiores e melhores para a espécie certa
    { name = 'gp_gato_comedouro', label = { pt = 'Comedouro de Gato', en = 'Cat Feeder' }, image = 'gp_gato_comedouro.png', price = 4, useable = true, place = 'cat_bowl',
      lore = { pt = 'Comedouro e bebedouro. Rende 10 porções e o gato come mais.', en = 'Food and water bowl. Holds 10 portions and cats eat better.' } },
    { name = 'gp_gato_casinha',   label = { pt = 'Casinha Arranhador', en = 'Cat Tree House' }, image = 'gp_gato_casinha.png', price = 10, useable = true, place = 'cat_house',
      lore = { pt = 'Casinha com arranhador. O gato descansa e se diverte.', en = 'A house with a scratching post. Cats rest and have fun.' } },
    { name = 'gp_gato_caminha',   label = { pt = 'Caminha de Gato', en = 'Cat Bed' },      image = 'gp_gato_caminha.png', price = 6, useable = true, place = 'cat_bed',
      lore = { pt = 'O gato dorme melhor e recupera mais energia.', en = 'Cats sleep better and recover more energy.' } },
    { name = 'gp_cao_caminha',    label = { pt = 'Caminha de Cachorro', en = 'Dog Bed' },  image = 'gp_cao_caminha.png', price = 6, useable = true, place = 'dog_bed',
      lore = { pt = 'O cão dorme melhor e recupera mais energia.', en = 'Dogs sleep better and recover more energy.' } },
    { name = 'gp_cao_casinha',    label = { pt = 'Casinha de Cachorro', en = 'Dog House' }, image = 'gp_cao_casinha.png', price = 10, useable = true, place = 'dog_house',
      lore = { pt = 'O cão descansa protegido e fica mais feliz.', en = 'Dogs rest sheltered and get happier.' } },
    { name = 'gp_cao_comedouro',  label = { pt = 'Comedouro de Cachorro', en = 'Dog Feeder' }, image = 'gp_cao_comedouro.png', price = 4, useable = true, place = 'dog_bowl',
      lore = { pt = 'Comedouro e bebedouro. Rende 10 porções e o cão come mais.', en = 'Food and water bowl. Holds 10 portions and dogs eat better.' } },
    -- achados (a loja compra) / finds (the shop buys them)
    { name = 'gp_moeda',    label = { pt = 'Moeda 1888', en = '1888 Coin' },                price = 0, sell = 1.5,  lore = { pt = 'Achada pelo seu pet.', en = 'Found by your pet.' } },
    { name = 'gp_pena',     label = { pt = 'Pena Rara', en = 'Rare Feather' },             price = 0, sell = 1,  lore = { pt = 'Bonita e leve.', en = 'Pretty and light.' } },
    { name = 'gp_anel',     label = { pt = 'Anel de cobre', en = 'Copper ring' },           price = 0, sell = 5, lore = { pt = 'Alguém vai sentir falta.', en = 'Someone will miss it.' } },
    { name = 'gp_trufa',    label = { pt = 'Trufa', en = 'Truffle' },                      price = 0, sell = 4,  lore = { pt = 'Os restaurantes pagam bem.', en = 'Restaurants pay well.' } },
}

-- Objetos colocáveis / Placeables
Config.Places = {
    bowl = { prop = 's_dogbowl01x',       label = { pt = 'Comedouro', en = 'Food Bowl' }, fill = 'gp_racao', portions = 6 },
    bed  = { prop = 'p_blanketground02x', label = { pt = 'Caminha', en = 'Pet Bed' } },
    cage = { prop = 'p_birdcage01x',      label = { pt = 'Gaiola', en = 'Birdcage' }, bird = { 0.0, 0.0, 0.32 } },   -- onde o pássaro fica dentro
    -- móveis de pet (já vêm na pasta stream deste script) / pet furniture (shipped in this script's stream folder) · as = funciona como · forKind = espécie que ganha o bônus
    --   food/energy = multiplicador do que recupera · fun/clean = ganho extra ao usar · point = permite "só o ponto" na mira
    cat_bowl  = { prop = 'ath_cat1', as = 'bowl', label = { pt = 'Comedouro de Gato', en = 'Cat Feeder' },        fill = 'gp_racao', portions = 10, forKind = 'cat', food = 1.4, point = true },
    cat_house = { prop = 'ath_cat2', as = 'bed',  label = { pt = 'Casinha Arranhador', en = 'Cat Tree House' },   forKind = 'cat', energy = 1.3, fun = 25, point = true },
    cat_bed   = { prop = 'ath_cat3', as = 'bed',  label = { pt = 'Caminha de Gato', en = 'Cat Bed' },             forKind = 'cat', energy = 1.6, point = true },
    dog_bed   = { prop = 'ath_dog1', as = 'bed',  label = { pt = 'Caminha de Cachorro', en = 'Dog Bed' },         forKind = 'dog', energy = 1.6, point = true },
    dog_house = { prop = 'ath_dog2', as = 'bed',  label = { pt = 'Casinha de Cachorro', en = 'Dog House' },       forKind = 'dog', energy = 1.3, fun = 15, clean = 10, point = true },
    dog_bowl  = { prop = 'ath_dog3', as = 'bowl', label = { pt = 'Comedouro de Cachorro', en = 'Dog Feeder' },    fill = 'gp_racao', portions = 10, forKind = 'dog', food = 1.4, point = true },
}
-- pets entram em casas (espaço separado da Garden-Imobiliaria) e em interiores com o dono
Config.FollowIndoors = { Enabled = true, TeleportDist = 6.0 }   -- dono num interior diferente do pet e longe: o pet aparece atrás dele
-- Ombro padrão dos pássaros / default bird shoulder spot
--   bone = 'root' → os números são do corpo inteiro: x = lado (− esquerda, + direita), y = frente/trás, z = altura
--   (o osso da clavícula gira com a animação e jogava o pássaro nas costas). Cada dono ajusta o seu com o gizmo (ALT no pet → Ajustar no ombro).
--   bone = 'root' → numbers are body-relative: x = side (− left, + right), y = front/back, z = height. Each owner tunes theirs with the gizmo (ALT → Adjust on shoulder).
Config.Shoulder = { bone = 'root', pos = { -0.18, -0.03, 0.55 }, rot = { 0.0, 0.0, 0.0 } }
-- Todo pet pode ir no ombro (ALT no pet → "No ombro"; já no ombro → "Ajustar no ombro" abre o gizmo e salva por pet)
-- Every pet can ride the shoulder (ALT → "On shoulder"; then "Adjust" opens the gizmo, saved per pet)
Config.ShoulderAll = true
-- posição padrão por tipo de bicho (deitado atravessado nos ombros) · sc = pose que ele faz lá em cima
-- default spot per animal kind (lying across the shoulders) · sc = pose it holds up there
Config.ShoulderKinds = {
    dog     = { bone = 'root', pos = { 0.00, -0.12, 0.50 }, rot = { 0.0, 0.0, 90.0 }, sc = 'rest' },
    cat     = { bone = 'root', pos = { 0.00, -0.10, 0.56 }, rot = { 0.0, 0.0, 90.0 }, sc = 'rest' },
    fox     = { bone = 'root', pos = { 0.00, -0.12, 0.52 }, rot = { 0.0, 0.0, 90.0 }, sc = 'rest' },
    wolf    = { bone = 'root', pos = { 0.00, -0.12, 0.50 }, rot = { 0.0, 0.0, 90.0 }, sc = 'rest' },
    pig     = { bone = 'root', pos = { 0.00, -0.12, 0.48 }, rot = { 0.0, 0.0, 90.0 }, sc = 'rest' },
    goat    = { bone = 'root', pos = { 0.00, -0.12, 0.48 }, rot = { 0.0, 0.0, 90.0 }, sc = 'rest' },
    poultry = { bone = 'root', pos = { -0.18, -0.03, 0.58 }, rot = { 0.0, 0.0, 0.0 }, sc = 'rest' },
    critter = { bone = 'root', pos = { 0.17, -0.03, 0.55 }, rot = { 0.0, 0.0, 0.0 } },
}

-- ---------------------------------------------------------------------------
-- Veterinário / Vet  (preços por serviço; quem tem Config.VetJobs paga Discount)
-- ---------------------------------------------------------------------------
Config.Vet = {
    Discount = 0.5,
    Services = {
        { id = 'cura',    price = 3,  label = { pt = 'Consulta e cura', en = 'Checkup & heal' },     lore = { pt = 'Vida cheia.', en = 'Full health.' } },
        { id = 'reviver', price = 6, label = { pt = 'Reanimar', en = 'Revive' },                    lore = { pt = 'Para pets desmaiados.', en = 'For fainted pets.' } },
        { id = 'banho',   price = 1.5,  label = { pt = 'Banho e tosa', en = 'Bath & grooming' },       lore = { pt = 'Limpeza total e um carinho.', en = 'Fully clean plus some love.' } },
        { id = 'vacina',  price = 4, label = { pt = 'Vacina', en = 'Vaccine' },                     lore = { pt = 'Por 7 dias as necessidades caem 25% mais devagar.', en = 'For 7 days needs drop 25% slower.' }, days = 7, slow = 0.75 },
        { id = 'ficha',   price = 0.5,  label = { pt = 'Ficha completa', en = 'Full record' },         lore = { pt = 'Mostra a personalidade escondida do pet.', en = 'Reveals the pet hidden personality.' } },
    },
}

-- HUD dos pets fora (cartõezinhos no canto) / HUD cards for pets out
Config.Hud = true

-- Blips dos pets / pet blips
Config.Blips = { Pet = 'blip_animal', PetStyle = 'BLIP_STYLE_MP_CAMP_FOLLOWER', Treasure = 'blip_ambient_quarry' }

-- ---------------------------------------------------------------------------
-- Animações / Animations
-- ---------------------------------------------------------------------------
Config.Anims = {
    pet     = { dict = 'amb_work@world_human_crouch_inspect@male_a@idle_a', name = 'idle_a', ms = 3000 },
    feed    = { dict = 'amb_work@world_human_crouch_inspect@male_a@idle_a', name = 'idle_c', ms = 2600 },
    brush   = { dict = 'amb_work@world_human_crouch_inspect@male_a@idle_a', name = 'idle_b', ms = 4200 },
    place   = { dict = 'amb_work@world_human_crouch_inspect@male_a@idle_a', name = 'idle_c', ms = 2200 },
    throw   = { dict = 'amb_camp@world_camp_jack_throw_rocks_casual@male_a@idle_a', name = 'idle_a', ms = 1500, release = 750 },
    whistle = { dict = 'script_mp@emotes@beckon@male@unarmed@upper', name = 'action', ms = 1500, upper = true },
    command = { dict = 'script_mp@emotes@follow_me@male@unarmed@upper', name = 'action', ms = 1600, upper = true },
    point   = { dict = 'script_mp@emotes@point@male@unarmed@upper', name = 'action', ms = 1500, upper = true },
}
Config.Fx = {
    heart = { 'scr_net_camp', 'scr_net_animal_ghost' },
    dust  = { 'anm_impacts', 'ent_anim_impact_dust' },
    herbs = { 'anm_crafting', 'ent_anim_spirit_ped_herb_drop' },
    sparkle = { 'eagle_eye', 'eagle_eye_lootable_plant' },
}

Config.Webhook = ''
Config.Debug = false

-- ============================================================================
--  Garden · REGRAS NOVAS
-- ============================================================================
-- Adoção só com a COLEIRA (vendida no VIP). A loja não adota, não vende coleira e o abrigo fica fechado.
-- O jeito de ter pet: achar o bicho (região cadastrada pelo mestre, com horário) e usar a coleira nele.
Config.VipOnly = false   -- true = adoção só com a coleira (VIP) / adoption only with the collar
-- Vida do pet: depois desses dias ele morre (o dono recebe o aviso). 0 = nunca
Config.LifeDays = 0   -- dias de vida do pet (0 = nunca morre) / pet lifetime in days (0 = never)
-- Lado oculto: FURTAR (gatos e bichos pequenos) e FAREJAR (cães)
Config.Unlock.steal = 3
Config.Unlock.sniff = 2
Config.Steal = {
    Kinds    = { cat = true },                  -- tipos que furtam (além de quem tem can.steal no catálogo)
    Range    = 15.0,                            -- distância até a vítima (NPC)
    Chance   = { base = 35, perLevel = 5 },     -- % de dar certo (sobe com o nível do pet)
    Cooldown = 10,                              -- minutos entre furtos do mesmo pet
    Loot     = { { 'gp_moeda', 45 }, { 'gp_pena', 25 }, { 'gp_anel', 20 }, { 'pocket_watch', 10 } },   -- troque pelos itens do seu servidor
}
Config.Sniff = {
    Kinds    = { dog = true },                  -- tipos que farejam
    Range    = 40.0,                            -- raio do faro
    Cooldown = 3,                               -- minutos
    -- o que o faro acha em quem está perto: ponha aqui os itens ilegais/roubados do seu servidor
    -- what the nose finds on nearby players: list your server's illegal or stolen items here
    Items    = { 'gp_anel', 'pocket_watch' },
}

-- conquistar e adestrar usam o minijogo do Garden-UI (sequência de letras). false = só a barra.
Config.WorkMinigame = true
