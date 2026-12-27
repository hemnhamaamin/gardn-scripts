Config = {}

-- ============================================================================
--  Garden-Memoria · a cidade lembra · Garden Studios
--  Inspirado no enRage (Living World e Nemesis System) do RDR2, refeito para o RedM:
--    • Todo NPC comum da cidade ganha IDENTIDADE: nome e sobrenome, data de nascimento,
--      idade, ofício, temperamento e FAMÍLIA (pais, filhos, irmãos, esposo/esposa).
--    • Ele LEMBRA de você (do seu personagem): cumprimentar, provocar, dar gorjeta, ferir,
--      amarrar, assaltar, matar alguém da família dele... tudo vira memória.
--    • Rancor alto vira NÊMESIS: um dia ele volta, do mesmo jeito, com o mesmo nome,
--      e cobra. Cada temperamento cobra de um jeito (briga, duelo, emboscada, extorsão,
--      bando, vingança da família). Se ele vence ou você foge, ele sobe de nível.
--      Abaixo de 30% de vida ele se rende: você decide se poupa ou não.
--    • Os boatos correm: a cidade comenta o que aconteceu (sem citar o nome dos jogadores).
--  Jogadores NUNCA entram no sistema: só NPCs comuns (nada de NPC de loja, emprego ou cena).
--  Perto de um NPC, SEGURE ALT: Cumprimentar (descobre o nome), Conversar, Gorjeta, Provocar.
--  Mirando uma arma nele: Assaltar.  /memoria abre o caderno (quem lembra de você).
-- ============================================================================

Config.Language = 'pt'                 -- 'pt' | 'en' (cada pessoa troca no botão PT/EN)
Config.Currency = '$'
Config.LoreYear = 1888                 -- ano da cidade (para calcular o nascimento)

-- Permissões (o job tester sempre entra)
Config.AdminAce    = 'gardenmemoria.admin'
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { tester = 0 }

Config.Commands = {
    panel   = 'memoria',               -- caderno: quem lembra de você, famílias, boatos
    lang    = 'memoria_idioma',        -- troca PT/EN
    nemesis = 'memoria_nemesis',       -- (staff) chama um nêmesis agora, para testar
    forget  = 'memoria_esquecer',      -- (staff) apaga o que os NPCs lembram de um personagem
    toggle  = 'memoria_nemesis_onoff', -- (staff) liga/desliga os nêmesis na cidade toda
}

-- ---------------------------------------------------------------------------
-- Identidade dos NPCs
-- ---------------------------------------------------------------------------
Config.Scan = {
    Radius   = 45.0,     -- NPCs comuns até essa distância ganham identidade (longe, para a roupa trocar sem ninguém ver)
    Interval = 1500,     -- ms entre uma varredura e outra
    PerScan  = 6,        -- quantos por varredura (no máximo)
}
Config.Outfit = true     -- fixa a roupa do NPC (para ele voltar IGUAL quando aparecer de novo)

Config.Age = { Min = 17, Max = 76 }

Config.Family = {
    JoinChance = 0.45,   -- chance de um NPC novo entrar numa família que já existe na mesma região
    MaxSize    = 6,
    SpouseChance = 0.5,
}

-- Nome em cima da cabeça (só de quem você CONHECE ou de quem tem algo com você)
Config.Tags = {
    Dist    = 12.0,
    Max     = 4,
    Strangers = false,   -- true = mostra "Desconhecido" em cima de todo NPC
}

Config.TalkDist = 2.6    -- distância do ALT (cumprimentar, conversar...)
Config.RobDist  = 9.0    -- mirando: distância para Assaltar

-- ---------------------------------------------------------------------------
-- Temperamentos: peso (chance de sair), como cobra (nêmesis) e como reage a uma provocação
--   mode: brawl (no braço) · duel (duelo) · ambush (emboscada de longe) · extort (cobra dinheiro)
--         gang (vem com a família) · avenge (vingança) · random
--   insult: fight (parte pra cima) · flee (foge) · ignore
--   grudge = multiplica o rancor que ele guarda · forgive = multiplica o perdão (poupar, pagar)
-- ---------------------------------------------------------------------------
Config.Tempers = {
    esquentado = { w = 15, mode = 'brawl',  insult = 'fight',  grudge = 1.3, forgive = 0.6 },
    orgulhoso  = { w = 15, mode = 'duel',   insult = 'fight',  grudge = 1.2, forgive = 0.8 },
    frio       = { w = 12, mode = 'ambush', insult = 'ignore', grudge = 1.0, forgive = 0.5 },
    covarde    = { w = 15, mode = 'gang',   insult = 'flee',   grudge = 0.8, forgive = 1.2 },
    ganancioso = { w = 14, mode = 'extort', insult = 'ignore', grudge = 1.0, forgive = 1.0, tip = 1.6 },
    leal       = { w = 15, mode = 'avenge', insult = 'ignore', grudge = 1.0, forgive = 1.0, family = 1.5 },
    andarilho  = { w = 14, mode = 'random', insult = 'ignore', grudge = 0.9, forgive = 1.3, decay = 2.0 },
}

-- Ofícios (chave do texto no locale)
Config.Trades = {
    'ferreiro', 'lavrador', 'pescador', 'carpinteiro', 'costureiro', 'padeiro', 'cocheiro', 'cacador',
    'mineiro', 'vaqueiro', 'comerciante', 'professor', 'lavadeiro', 'boticario', 'jornaleiro', 'estivador',
    'garcom', 'musico', 'barbeiro', 'sapateiro', 'tropeiro', 'pedreiro', 'alfaiate', 'tintureiro',
    'relojoeiro', 'leiteiro', 'acougueiro', 'vidraceiro', 'tipografo', 'telegrafista',
}

-- ---------------------------------------------------------------------------
-- O que cada ação vale (rancor = gr, afeição = af)
-- ---------------------------------------------------------------------------
Config.Acts = {
    greet   = { af = 5,   cd = 600 },          -- cd = segundos até contar de novo
    talk    = { af = 2,   cd = 900 },
    tip     = { af = 12,  gr = -10, cd = 300, cost = 0.5 },
    insult  = { gr = 15,  af = -10, cd = 120 },
    threat  = { gr = 10,  af = -5,  cd = 300 },  -- ficou mirando nele
    hurt    = { gr = 25,  af = -20, cd = 60 },
    hogtie  = { gr = 35,  af = -25, cd = 120 },
    rob     = { gr = 45,  af = -35, cd = 0 },
    witness = { gr = 12,  af = -10, cd = 300 },  -- viu você matar alguém
    family  = { gr = 70,  af = -60 },            -- você matou alguém da família dele
    mercy   = { gr = -45, af = 20 },             -- poupou a vida dele
    paid    = { gr = -30, af = 0 },              -- pagou o que ele cobrou
}
Config.WitnessDist = 25.0
Config.Decay = { PerDay = 4 }                  -- rancor que esfria por dia sem se ver

-- Assalto (mirando + ALT → Assaltar)
Config.Rob = {
    Enabled = true,
    Min = 0.20, Max = 1.60,      -- dinheiro que o NPC entrega
    Hold = 3000,                 -- ms com ele de mãos para cima
    PlayerCooldown = 600,        -- s entre um assalto e outro (por personagem)
    FightBack = { esquentado = 0.35, orgulhoso = 0.25 },   -- chance de reagir depois
}

-- ---------------------------------------------------------------------------
-- Nêmesis
-- ---------------------------------------------------------------------------
Config.Nemesis = {
    Enabled        = true,
    GrudgeMin      = 40,         -- rancor mínimo para ele vir atrás
    CheckMinutes   = 6,          -- de quanto em quanto tempo o servidor sorteia
    Chance         = 0.35,       -- chance a cada sorteio (por jogador com rancor)
    PlayerCooldown = 35,         -- minutos entre um nêmesis e outro (por personagem)
    NpcCooldown    = 90,         -- minutos até o MESMO NPC voltar
    MinOnline      = 10,         -- minutos online antes do primeiro
    MaxRank        = 5,
    SpawnDist      = { 75, 115 },
    Lifetime       = 420,        -- s até ele desistir
    FleeDist       = 180.0,      -- você fugiu
    Surrender      = 0.30,       -- vida (fração) em que ele se rende
    Companions     = 2,          -- máximo de parentes que vêm junto (gang e avenge)
    ExtortBase     = 2.0,        -- quanto ele cobra (vezes o nível + 1)
    ExtortWait     = 20,         -- s para decidir pagar
    -- armas por nível (0 a 5)
    Weapons = {
        brawl  = { nil, nil, 'WEAPON_MELEE_KNIFE', 'WEAPON_MELEE_KNIFE', 'WEAPON_MELEE_MACHETE', 'WEAPON_MELEE_MACHETE' },
        duel   = { 'WEAPON_REVOLVER_CATTLEMAN', 'WEAPON_REVOLVER_CATTLEMAN', 'WEAPON_REVOLVER_SCHOFIELD', 'WEAPON_REVOLVER_SCHOFIELD', 'WEAPON_REVOLVER_DOUBLEACTION', 'WEAPON_REVOLVER_LEMAT' },
        ambush = { 'WEAPON_REPEATER_CARBINE', 'WEAPON_REPEATER_CARBINE', 'WEAPON_RIFLE_SPRINGFIELD', 'WEAPON_RIFLE_SPRINGFIELD', 'WEAPON_RIFLE_BOLTACTION', 'WEAPON_RIFLE_BOLTACTION' },
        extort = { 'WEAPON_REVOLVER_CATTLEMAN', 'WEAPON_REVOLVER_CATTLEMAN', 'WEAPON_PISTOL_VOLCANIC', 'WEAPON_PISTOL_VOLCANIC', 'WEAPON_PISTOL_MAUSER', 'WEAPON_PISTOL_MAUSER' },
        gang   = { 'WEAPON_REVOLVER_CATTLEMAN', 'WEAPON_REVOLVER_CATTLEMAN', 'WEAPON_REPEATER_CARBINE', 'WEAPON_REPEATER_CARBINE', 'WEAPON_SHOTGUN_DOUBLEBARREL', 'WEAPON_SHOTGUN_PUMP' },
        avenge = { 'WEAPON_REVOLVER_CATTLEMAN', 'WEAPON_REVOLVER_SCHOFIELD', 'WEAPON_REVOLVER_SCHOFIELD', 'WEAPON_REPEATER_WINCHESTER', 'WEAPON_REPEATER_WINCHESTER', 'WEAPON_REVOLVER_LEMAT' },
    },
    Health   = { 150, 200, 260, 320, 400, 480 },   -- vida por nível
    Accuracy = { 20, 30, 40, 50, 60, 70 },
    -- lugares onde nunca aparece (centro x, y, z, raio). Ex.: delegacia, igreja, prefeitura.
    SafeZones = {
        -- { x = 2508.0, y = -1308.0, z = 48.0, r = 60.0 },
    },
}

-- ---------------------------------------------------------------------------
-- Regiões (nome do lugar nos boatos e na ficha). Fora de todas = "Arredores".
-- ---------------------------------------------------------------------------
Config.Regions = {
    { name = "Saint Denis", x = 2632.0,  y = -1312.0, r = 700.0 },
    { name = 'Rhodes',         x = 1300.0,  y = -1300.0, r = 260.0 },
    { name = 'Valentine',      x = -281.0,  y = 780.0,   r = 260.0 },
    { name = 'Annesburg',      x = 2930.0,  y = 1340.0,  r = 260.0 },
    { name = 'Van Horn',       x = 2960.0,  y = 540.0,   r = 200.0 },
    { name = 'Blackwater',     x = -800.0,  y = -1300.0, r = 320.0 },
    { name = 'Strawberry',     x = -1790.0, y = -380.0,  r = 230.0 },
    { name = 'Armadillo',      x = -3660.0, y = -2600.0, r = 260.0 },
    { name = 'Tumbleweed',     x = -5500.0, y = -2950.0, r = 220.0 },
    { name = 'Sisika',         x = 3330.0,  y = -620.0,  r = 260.0 },
}

Config.Rumors = { Keep = 60 }  -- boatos guardados (os mais novos)
