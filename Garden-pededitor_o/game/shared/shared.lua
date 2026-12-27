Config = {}

-- Command that opens the editor
Config.Command = "gardenped"

-- Key that opens the editor (leave "" to use only the command). Players can change it in
-- Settings > Key Bindings > FiveM/RedM. Note: F6 is the game's photo mode.
Config.OpenKey = "F7"

-- Who can open the editor
--   Enabled = false -> everyone can open it
--   otherwise: ACE (add_ace group.admin gardenped.use allow), one of the Jobs, or one of the admin Groups (RSG / VORP)
Config.Permission = {
    Enabled = true,
    Ace     = "gardenped.use",
    Jobs    = { "tester" },                       -- Garden Studios testers
    Groups  = { "admin", "god", "superadmin" },
}

-- Guests (Garden Welcome job): can OPEN and USE the editor (change their own look, save their own looks),
-- but cannot rename pieces for the whole team or share looks with the team.
Config.GuestJobs = { "convidado" }
Config.Guest = {
    RenamePieces = false,   -- piece names are shared with everyone
    ShareLooks   = false,   -- share a look with the team
}

-- Custom / addon peds from your server. They show up first in the Peds list ("Server" category).
-- true = also finds custom peds by itself: every started resource with data_file 'PED_METADATA_FILE'
-- whose name is a ped model (e.g. [peds]/cs_mabel). Their custom clothes and hair go into the NPC shop too.
Config.AutoCustomPeds = true
Config.CustomPeds = {
    -- "my_custom_ped_01",
}

-- Studio: quando ligado, o editor leva o jogador para o pedestal ao abrir.
-- Desligado (padrão): o editor abre onde o jogador estiver. / Off (default): opens where the player is.
Config.Studio = {
    Enabled = false,
    Coords = vector4(2951.10, 2357.17, 194.68, 136.80), -- x, y, z, heading (centre of the pedestal)
}

-- Interface language: 'pt', 'en' or 'es' 
Config.Language = 'pt'

-- While the mouse is released (walk mode), this control brings the editor back.
-- 0xC7B5340A = ENTER
Config.RefocusControl = 0xC7B5340A

-- Free camera
Config.Camera = {
    MoveSpeed = 2.5,      -- metres per second (WASD, E/Space up, Q down)
    FastMultiplier = 4.0, -- holding SHIFT or "fast" enabled in the UI
    SlowMultiplier = 0.25, -- holding CTRL
    RotateSpeed = 70.0,   -- degrees per second (arrow keys)
    MouseSensitivity = 0.15,
    MinFov = 12.0,
    MaxFov = 110.0,
    MaxDistance = 0,      -- 0 = loose camera (no limit, like the Spawner); > 0 pulls it back to this distance
}

-- Safety limits
Config.ModelLoadTimeout = 8000  -- ms to wait for a ped model before giving up
Config.PedReadyTimeout = 5000   -- ms to wait for the ped to be ready to render
Config.MaxItemsPerList = 200    -- max <Item> blocks applied at once from a pasted list

-- Database: names the team gives to pieces and saved looks (shared looks are seen by everyone).
-- With oxmysql running, everything goes to MySQL / MariaDB (open it in HeidiSQL; tables are
-- created automatically, the same SQL is in garden_pededitor.sql). Without oxmysql, it is kept
-- in the server's own storage (KVP) and the script stays standalone.
Config.Database = {
    Enabled = true,           -- false = never use the database, keep everything in KVP
    Resource = "oxmysql",     -- name of the oxmysql resource
    AutoCreateTables = true,  -- create the tables on start if they do not exist
}

-- NPC clothing on custom peds: the NPC that was read stays hidden under the studio while the editor
-- is open, so its textures stay loaded and its pieces work on your custom peds.
Config.KeepNpcTextures = true
Config.MaxNpcDonors = 12         -- how many NPCs stay loaded at the same time (the ones your look uses never count)
-- Other players also load the hidden NPCs your look uses, so you do not turn invisible on their screen.
-- Os outros jogadores também carregam os NPCs escondidos do seu look (você não some na tela deles).
Config.ShareDonors = true

-- Material library (Metatag tab): ready-made materials for the whole server.
-- Your team can also save its own in game (they go to the database).
--   { material = "0x5DAA1CE5", label = { pt = "Couro", en = "Leather" } },
Config.Materials = {
}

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
