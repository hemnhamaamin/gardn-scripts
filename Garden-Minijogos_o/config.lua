Config = {}

-- ============================================================================
--  Garden Mini-jogos · 10 minijogos prontos + presets + estações no mapa
--  PT: cadastre presets (dificuldade, tempo, texto) e estações no mundo (roubo,
--      coleta, conserto...) pela central (/minijogos). Outros scripts chamam:
--        local ok = exports['Garden-Minijogos']:Play('lockpick', { difficulty = 3 })
--        local ok = exports['Garden-Minijogos']:Play('roubo_cofre')   -- nome de um preset
--  EN: register presets and world stations in the central (/minijogos).
-- ============================================================================

Config.Language     = 'pt'
Config.AdminCommand = 'minijogos'
Config.LangCommand  = 'minijogos_idioma'
Config.AdminAce     = 'gardenminigames.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

Config.Money        = 'cash'
Config.MoneyLabel   = '$'
Config.InteractDist = 1.8

-- Os 10 minijogos / the 10 minigames
Config.Games = {
    { id = 'lockpick', pt = 'Gazua',             en = 'Lockpick' },
    { id = 'safe',     pt = 'Cofre',             en = 'Safe dial' },
    { id = 'wires',    pt = 'Fios',              en = 'Wires' },
    { id = 'timing',   pt = 'Barra de tempo',    en = 'Timing bar' },
    { id = 'keys',     pt = 'Sequência de teclas', en = 'Key sequence' },
    { id = 'mash',     pt = 'Força',             en = 'Mash' },
    { id = 'hold',     pt = 'Segurar e soltar',  en = 'Hold & release' },
    { id = 'memory',   pt = 'Memória',           en = 'Memory' },
    { id = 'circle',   pt = 'Círculo',           en = 'Skill circle' },
    { id = 'balance',  pt = 'Equilíbrio',        en = 'Balance' },
}

-- Presets de fábrica (a central cria mais). difficulty 1 (fácil) a 5 (difícil)
Config.Presets = {
    { name = 'roubo_cofre',   game = 'safe',     difficulty = 3, time = 40, label_pt = 'Abrindo o cofre',     label_en = 'Cracking the safe' },
    { name = 'porta_trancada',game = 'lockpick', difficulty = 2, time = 30, label_pt = 'Forçando a fechadura', label_en = 'Picking the lock' },
    { name = 'colher_ervas',  game = 'timing',   difficulty = 1, time = 15, label_pt = 'Colhendo',            label_en = 'Harvesting' },
    { name = 'consertar',     game = 'wires',    difficulty = 2, time = 25, label_pt = 'Consertando',         label_en = 'Repairing' },
}

-- Estação: o que acontece ao errar (perde o item exigido?)
Config.ConsumeOnFail = true
