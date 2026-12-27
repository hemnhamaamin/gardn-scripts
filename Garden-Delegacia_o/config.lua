Config = {}

-- ============================================================================
--  Garden Delegacia · algemas, escolta, revista, prisão, multas, fichas e procurados
--  PT: a polícia usa ALT perto de um jogador (algemar, escoltar, revistar, prender,
--      multar, ver ficha). /delegacia abre a central: fichas criminais, procurados,
--      presos, multas, locais (celas, soltura, trabalhos e balcões) e registro.
--  EN: police hold ALT near a player (cuff, escort, search, jail, fine, record).
--      /delegacia opens the central: records, wanted, inmates, fines, places and log.
-- ============================================================================

Config.Language     = 'pt'
Config.Command      = 'delegacia'          -- central da polícia / police central
Config.LangCommand  = 'delegacia_idioma'
Config.AdminAce     = 'gardenpolice.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }

-- jobs da lei e grau mínimo / law jobs and minimum grade
Config.PoliceJobs   = { sheriff = 0, police = 0, marshal = 0, tester = 0 }
-- grau de chefe (soltar preso, apagar registros, locais) / chief grade
Config.ChiefGrade   = { sheriff = 3, police = 3, marshal = 2, tester = 0 }

Config.Money        = 'cash'
Config.MoneyLabel   = '$'
Config.InteractDist = 2.2               -- distância para agir num jogador
Config.CuffItem     = nil               -- ex.: 'handcuffs' para exigir item / require an item
Config.JailNeedsCuffs = true            -- só prende quem está algemado
Config.MaxJailMinutes = 120
Config.MaxFine      = 1000
Config.JailRadius   = 30.0              -- saiu desse raio da cela, volta / leave it, go back
Config.ChoreSeconds = 30                -- cada trabalho tira X segundos da pena
Config.ChoreCooldown = 20               -- segundos entre trabalhos
Config.FineToBank   = nil               -- nome de uma conta/sociedade que recebe as multas (opcional)
Config.CountOffline = false             -- pena corre com o jogador desconectado?

-- Código penal: soma minutos e multa ao marcar / penal code: adds time and fine
Config.Charges = {
    { id = 'vadiagem',   pt = 'Vadiagem',               en = 'Vagrancy',             min = 3,  fine = 5 },
    { id = 'desacato',   pt = 'Desacato',               en = 'Contempt of the law',  min = 5,  fine = 10 },
    { id = 'briga',      pt = 'Briga em público',       en = 'Public brawl',         min = 5,  fine = 15 },
    { id = 'embriaguez', pt = 'Embriaguez',             en = 'Drunk and disorderly', min = 4,  fine = 8 },
    { id = 'porte',      pt = 'Porte ilegal de arma',   en = 'Illegal firearm',      min = 10, fine = 25 },
    { id = 'furto',      pt = 'Furto',                  en = 'Theft',                min = 10, fine = 30 },
    { id = 'contrabando',pt = 'Contrabando de bebida',  en = 'Moonshine smuggling',  min = 15, fine = 40 },
    { id = 'cavalo',     pt = 'Roubo de cavalo',        en = 'Horse theft',          min = 20, fine = 50 },
    { id = 'assalto',    pt = 'Assalto',                en = 'Robbery',              min = 25, fine = 60 },
    { id = 'banco',      pt = 'Assalto a banco',        en = 'Bank robbery',         min = 45, fine = 150 },
    { id = 'agressao',   pt = 'Agressão a agente',      en = 'Assaulting an officer',min = 30, fine = 80 },
    { id = 'homicidio',  pt = 'Homicídio',              en = 'Murder',               min = 60, fine = 200 },
}

-- Trabalhos da prisão (cenários do jogo) / prison chores (game scenarios)
Config.Chores = {
    { id = 'broom', pt = 'Varrer',          en = 'Sweep',        scenario = 'WORLD_HUMAN_BROOM_WORKING' },
    { id = 'dig',   pt = 'Cavar',           en = 'Dig',          scenario = 'WORLD_HUMAN_GRAVEDIG' },
    { id = 'chop',  pt = 'Rachar lenha',    en = 'Chop wood',    scenario = 'WORLD_HUMAN_TREE_CHOP_NEW' },
    { id = 'wash',  pt = 'Lavar roupa',     en = 'Wash clothes', scenario = 'WORLD_HUMAN_WASHBOARD' },
    { id = 'hammer',pt = 'Martelar',        en = 'Hammer',       scenario = 'WORLD_HUMAN_HAMMER_TABLE' },
}

-- Tipos de local cadastrados na central / place kinds
--   cell    = cela (onde o preso fica)        / where inmates stay
--   release = saída (onde o preso é solto)    / where inmates are released
--   chore   = trabalho (ALT reduz a pena)     / ALT reduces the sentence
--   desk    = balcão (pagar multas, cartazes) / pay fines, wanted posters
