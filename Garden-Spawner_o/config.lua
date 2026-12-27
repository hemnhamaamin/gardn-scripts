-- ============================================================================
--  Garden Spawner · configuração
-- ============================================================================
Config = {}

-- Comando e tecla para abrir/fechar o editor
Config.Command = 'gspawner'
Config.AliasCommands = {}                  -- comandos extras que também abrem (ex.: { 'mapa' })
Config.OpenKey = 'F6'                      -- tecla (RegisterKeyMapping). '' desliga
Config.ToggleControl = 'INPUT_FRONTEND_DELETE' -- tecla Delete também abre/fecha ('' desliga)

-- Idioma padrão da interface: 'pt' ou 'en' (o usuário pode trocar nos Ajustes)
Config.Language = 'pt'

-- ----------------------------------------------------------------------------
-- Permissão
--   * quem tem a ACE abaixo (add_ace group.admin gardenspawner.use allow)
--   * ou é admin do framework (RSG / VORP), se Config.FrameworkAdmin = true
--   * ou todo mundo, se Config.AllowEveryone = true (só para testes!)
-- ----------------------------------------------------------------------------
Config.Ace = 'gardenspawner.use'
Config.AceNoLimit = 'gardenspawner.nolimit'
Config.FrameworkAdmin = true
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AllowEveryone = false

-- Jobs que também podem usar (RSG/VORP). Ex.: o job de testers da Garden Studios
Config.Jobs = { 'tester' }

-- Convidados (job do Garden Welcome): podem ABRIR e USAR o editor, mas sem mexer no servidor.
-- O que eles colocam só eles veem (some quando saem do servidor). true = liberado | false = bloqueado
Config.GuestJobs = { 'convidado' }
Config.Guest = {
    MaxEntities = 40,      -- objetos ao mesmo tempo (0 = sem limite)
    Networked   = false,   -- false = só o convidado vê o que colocou
    Save        = false,   -- salvar projetos, kits e backups (lista é de todos)
    Delete      = false,   -- apagar / renomear projetos salvos
    Export      = false,   -- salvar arquivo na pasta exports/
    Generate    = false,   -- "Gerar recurso" (grava arquivos no servidor)
}

-- Limite de entidades do projeto para quem NÃO tem a ACE gardenspawner.nolimit (0 = sem limite)
Config.MaxEntities = 0

-- Entidades criadas em rede (os outros jogadores veem). false = só você vê
Config.Networked = true

-- Remove as entidades do projeto quando o recurso para
Config.CleanUpOnStop = true

-- ----------------------------------------------------------------------------
-- Câmera
-- ----------------------------------------------------------------------------
Config.Camera = {
    Fov = 55.0,
    Speeds = { 0.5, 1.0, 2.0, 3.5, 5.0, 8.0, 12.0, 18.0, 28.0, 45.0, 70.0, 110.0 }, -- metros/segundo
    DefaultSpeed = 5,          -- índice da lista acima
    FastMultiplier = 3.0,      -- segurando SHIFT
    SlowMultiplier = 0.25,     -- segurando CTRL
    Sensitivity = 0.14,        -- graus por pixel do mouse
    MaxDistanceFromPlayer = 0, -- 0 = livre
}

-- ----------------------------------------------------------------------------
-- Editor
-- ----------------------------------------------------------------------------
Config.PickDistance = 250.0        -- alcance do mouse para escolher/colocar
Config.LabelDistance = 30.0        -- distância dos rótulos (tecla N)
Config.MaxSelectionBoxes = 80      -- caixas de seleção desenhadas por frame
Config.MaxFillPreview = 400        -- máximo de props na prévia do "Preencher área"
Config.PreviewDistance = 3.0       -- distância da prévia 3D do catálogo
Config.Decor = {                   -- Ferramentas > Decorar automaticamente
    MaxProject = 1000,             -- o projeto inteiro não passa disso (inclui o que você colocou à mão)
    Range = 60.0,                  -- até onde a câmera "procura" chão
}
Config.ModelTimeout = 20000       -- ms esperando um modelo carregar (prédios e pedras grandes demoram na 1ª vez)

-- ----------------------------------------------------------------------------
-- Armazenamento (projetos, kits, backups, favoritos)
--   'auto'  = usa oxmysql se estiver ligado, senão o arquivo data/storage.json
--   'mysql' = sempre oxmysql
--   'file'  = sempre arquivo
-- ----------------------------------------------------------------------------
Config.Storage = 'auto'
Config.TableName = 'garden_spawner'
Config.MaxBackups = 15             -- backups automáticos guardados
Config.ExportFolder = 'exports'    -- arquivos exportados (.ymap.xml etc.) dentro da pasta do recurso
Config.GeneratedFolder = 'generated' -- recursos gerados ("Gerar recurso")

-- ----------------------------------------------------------------------------
-- Equipe: vários staffs usando o editor ao mesmo tempo
-- ----------------------------------------------------------------------------
Config.Team = {
    ShowOthers = true,       -- mostra no mundo onde está a câmera dos outros staffs (nome + marcador)
    ShowDistance = 400.0,    -- até que distância aparece
    LockProjects = true,     -- avisa quando outro staff está com o mesmo projeto aberto e impede sobrescrever sem querer
}

-- ----------------------------------------------------------------------------
-- Permissões por ação (ACE). '' = qualquer um que já pode usar o editor (ACE, admin do framework,
-- Config.Jobs como o job tester). Se colocar uma ACE aqui, só quem tiver ela faz aquela ação
-- (lembre de dar a ACE também para os testers, se eles precisarem).
-- ----------------------------------------------------------------------------
Config.Perms = {
    delete = '',   -- apagar / renomear projetos, kits e mapas ao vivo
    world  = '',   -- remover objetos do jogo para todos e restaurar
    export = '',   -- salvar arquivo e gerar recurso
    import = '',   -- importar YMAP / JSON / XML
    maps   = '',   -- publicar, ligar/desligar e editar mapas ao vivo
    logs   = '',   -- ver o registro de ações
}

-- ----------------------------------------------------------------------------
-- Mapas ao vivo: o projeto vai para o servidor e aparece para TODOS os jogadores,
-- sem precisar gerar recurso. Dá para editar depois direto no jogo.
-- ----------------------------------------------------------------------------
Config.Live = {
    Enabled = true,
    StreamDistance = 250.0,  -- os objetos aparecem quando o jogador chega a essa distância
    DespawnDistance = 300.0, -- e somem quando ele se afasta
    PerTick = 6,             -- quantos objetos nascem por vez (evita travadinha quando um mapa chega)
    ModelTimeout = 6000,     -- ms esperando cada modelo carregar
    Peds = true,             -- peds e animais dos mapas ao vivo
    Vehicles = true,         -- carroças, barcos etc. dos mapas ao vivo
}

-- Objetos do jogo removidos para todos (ferramenta "Pegar do mapa" e conta-gotas > "Remover para todos")
Config.WorldRemoveDistance = 250.0

-- ----------------------------------------------------------------------------
-- Segurança e registro
-- ----------------------------------------------------------------------------
Config.RateLimit = {
    PerSecond = 20,          -- pedidos por segundo por jogador (acima disso é recusado)
    HeavyMs = 1500,          -- intervalo mínimo entre ações pesadas (gerar recurso, salvar arquivo, publicar mapa)
}
Config.Logs = {
    Enabled = true,          -- grava as ações (salvar, apagar, publicar, remover objeto do jogo...)
    Days = 45,               -- apaga registros mais velhos que isso
    Webhook = '',            -- URL de webhook do Discord (opcional)
}

-- Mostrar mensagens de depuração no F8
Config.Debug = false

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
