Config = {}

-- ============================================================================
--  Garden Music · fonógrafos que tocam música de verdade no mundo
--  PT: a biblioteca de discos, os fonógrafos fixos e os ajustes também são
--      feitos no jogo pela central da staff (/musica). Vale na hora.
--  EN: the record library, fixed phonographs and settings are also managed
--      in game from the staff central (/musica). Applies right away.
-- ============================================================================

Config.Language     = 'pt'              -- 'pt' ou 'en'
Config.AdminCommand = 'musica'          -- central da staff / staff central
Config.LangCommand  = 'musica_idioma'
Config.AdminAce     = 'gardenmusic.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

-- Item que vira um fonógrafo no chão (usar o item abre a prévia para colocar)
Config.Item       = 'gm_phonograph'
Config.CreateItem = true                -- cria o item sozinho no RSG / standalone (VORP: items_vorp.sql)
Config.Model      = 'p_phonograph01x'   -- fonógrafo nativo do jogo
Config.MaxPerPlayer = 2                 -- fonógrafos colocados por personagem

-- Som / sound
Config.Range        = 18.0              -- distância máxima que se ouve (m)
Config.MaxRange     = 35.0              -- teto do alcance que o dono pode escolher
Config.Volume       = 0.6               -- volume inicial (0 a 1)
Config.InteractDist = 2.0
Config.Muffle       = true              -- som mais baixo atrás de paredes (dentro x fora de interior)

-- Corda / wind-up: o fonógrafo toca enquanto tiver corda. No fim, o disco desacelera e para.
Config.WindUp = {
    Enabled  = true,
    Minutes  = 6,       -- minutos de música por corda
    Max      = 18,      -- corda máxima acumulada (min)
    Minigame = true,    -- minijogo do Garden-UI para dar corda
}

-- Quem pode tocar link próprio (https .mp3/.ogg) além da biblioteca
Config.AllowCustomUrl = false
Config.CustomUrlJobs  = { tester = 0 }

-- Biblioteca inicial (a central da staff adiciona mais). file = arquivo em html/music/ ou link https direto.
-- Initial library (the staff central adds more). file = file in html/music/ or a direct https link.
Config.Tracks = {
    -- { title = 'Minha música', artist = 'Artista', file = 'music/minha_musica.mp3', genre = 'Ragtime' },
}

Config.Genres = { 'Ragtime', 'Blues', 'Waltz', 'Folk', 'Opera', 'Brass band', 'Gospel', 'Other' }

-- Item (para items_rsg.txt / items_vorp.sql) / item definition
Config.Items = {
    gm_phonograph = { pt = 'Fonógrafo', en = 'Phonograph', w = 4000, use = true },
}
