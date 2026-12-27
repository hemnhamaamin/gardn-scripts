Config = {}

-- ============================================================================
--  Garden Bounty · caçador de recompensas
--  PT: quadros de recompensa com cartazes de procurados. O caçador (com
--      licença) aceita um cartaz, vai até o esconderijo marcado no mapa,
--      enfrenta o bando e traz o procurado VIVO (amarrado) ou a PROVA da
--      morte. Vivo paga mais. Tempo limite, nível de dificuldade e ranking.
--  EN: bounty boards with wanted posters. The hunter (with a license) takes a
--      poster, rides to the hideout marked on the map, faces the gang and
--      brings the target in ALIVE (hogtied) or the PROOF of death. Alive pays
--      more. Time limit, difficulty and a ranking.
-- ============================================================================

Config.Language      = 'pt'
Config.AdminCommand  = 'recompensa'
Config.LangCommand   = 'recompensa_idioma'
Config.AdminAce      = 'gardenbounty.admin'
Config.AdminGroups   = { 'admin', 'god', 'superadmin' }
Config.AdminJobs     = { tester = 0 }

Config.Money         = 'cash'
Config.MoneyLabel    = '$'
Config.CreateItems   = true
Config.Items = {
    rec_license = { pt = 'Licença de caçador de recompensas', en = 'Bounty hunter license', w = 0.1 },
    rec_poster  = { pt = 'Cartaz de procurado',               en = 'Wanted poster',          w = 0.1 },
}
Config.LicensePrice  = 25.0     -- comprada no quadro / bought at the board
Config.LicenseJobs   = nil      -- ex.: { 'bountyhunter', 'sheriff' } para limitar / to restrict

Config.Posters       = 5        -- cartazes abertos por quadro / open posters per board
Config.TimeLimit     = 25       -- minutos para entregar / minutes to deliver
Config.Cooldown      = 3        -- minutos entre contratos / minutes between contracts
Config.SpawnDist     = 140.0    -- o bando aparece quando o caçador chega perto / gang spawns when the hunter is near
Config.SearchRadius  = 90.0     -- círculo de busca no mapa / search circle on the map
Config.DeliverRadius = 8.0

-- Dificuldade / difficulty: tamanho do bando, recompensa vivo/morto, vida dos inimigos
Config.Levels = {
    { pt = 'Fácil',   en = 'Easy',   gang = { 0, 1 }, alive = 22.0, dead = 12.0, health = 150 },
    { pt = 'Médio',   en = 'Medium', gang = { 2, 3 }, alive = 38.0, dead = 20.0, health = 220 },
    { pt = 'Difícil', en = 'Hard',   gang = { 4, 6 }, alive = 60.0, dead = 32.0, health = 300 },
}

-- Nomes e crimes dos procurados (fictícios) / wanted names and crimes (fictional)
Config.FirstNames = { 'Jeb', 'Silas', 'Ezra', 'Cole', 'Amos', 'Wade', 'Hollis', 'Rufus', 'Clem', 'Otis', 'Bess', 'Nell', 'Ida', 'Mae', 'Virgil', 'Lyle' }
Config.LastNames  = { 'Harlan', 'Crowe', 'Bannon', 'Pike', 'Mercer', 'Duggan', 'Rourke', 'Tate', 'Voss', 'Kincaid', 'Slade', 'Hargrove', 'Fenn', 'Quill' }
Config.Crimes = {
    { pt = 'Roubo de cavalos', en = 'Horse theft' }, { pt = 'Assalto à diligência', en = 'Stagecoach robbery' }, { pt = 'Assalto a banco', en = 'Bank robbery' },
    { pt = 'Contrabando de bebida', en = 'Moonshine smuggling' }, { pt = 'Falsificação de dinheiro', en = 'Counterfeiting' }, { pt = 'Fuga da prisão', en = 'Jailbreak' },
    { pt = 'Roubo de gado', en = 'Cattle rustling' }, { pt = 'Ataque ao trem', en = 'Train robbery' },
}

-- Modelos / models
Config.TargetModels = { 'g_m_m_unibanditos_01', 'a_m_m_rancher_01', 'g_m_m_unicriminals_01', 'a_m_m_valcriminals_01' }
Config.GangModels   = { 'g_m_m_unibanditos_01', 'g_m_m_unicriminals_01', 'a_m_m_valcriminals_01', 'g_m_m_unicriminals_02' }
Config.GangWeapons  = { 'WEAPON_REVOLVER_CATTLEMAN', 'WEAPON_REPEATER_CARBINE', 'WEAPON_SHOTGUN_DOUBLEBARREL' }
Config.BoardModels  = { 'mp001_p_mp_bountyboard02x', 'p_bountyboard01x', 'p_bulletinboard01x' }

-- Esconderijos iniciais (só entram se a tabela estiver vazia; depois edite na central)
-- Starting hideouts (only used when the table is empty; edit them in the central)
Config.DefaultHideouts = {
    { label = 'Cumberland Falls',   x = 640.0,   y = 1680.0,  z = 205.0 },
    { label = 'Hanging Dog Ranch',  x = -2183.0, y = 714.0,   z = 121.0 },
    { label = "Shady Belle",        x = 1890.0,  y = -1860.0, z = 44.0 },
    { label = 'Six Point Cabin',    x = -1965.0, y = -1650.0, z = 115.0 },
    { label = 'Fort Riggs',         x = -1680.0, y = -1450.0, z = 85.0 },
    { label = 'Granger’s Hoggery',  x = 1300.0,  y = 250.0,   z = 85.0 },
    { label = 'Watson’s Cabin',     x = -1830.0, y = 1310.0,  z = 195.0 },
    { label = 'Butcher Creek',      x = 2550.0,  y = 820.0,   z = 76.0 },
}
