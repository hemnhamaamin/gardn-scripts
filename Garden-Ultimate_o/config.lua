Config = {}

-- ============================================================================
--  Garden Ultimate · configuração
-- ============================================================================

-- Comando e tecla que abrem a ferramenta (a tecla pode ser trocada pelo jogador em
-- Configurações > Teclas > FiveM/RedM). Deixe OpenKey = "" para usar só o comando.
Config.Command = "gultimate"
Config.OpenKey = "F10"

-- Idioma da interface: 'pt', 'en' ou 'es'
Config.Language = "pt"

-- ----------------------------------------------------------------------------
-- Permissão
-- ----------------------------------------------------------------------------
-- Quem pode abrir a ferramenta:
--   * quem tiver a ACE abaixo (ex.: add_ace group.admin gardenultimate.use allow)
--   * ou for admin no framework (RSG / VORP), se Config.FrameworkAdmin = true
--   * ou todo mundo, se Config.AllowEveryone = true (só para testes!)
Config.Ace = "gardenultimate.use"
Config.FrameworkAdmin = true
Config.AdminGroups = { "admin", "god", "superadmin" }
Config.AllowEveryone = false

-- Jobs que também podem usar (RSG/VORP). Ex.: o job de testers da Garden Studios
Config.Jobs = { "tester" }

-- Convidados (job do Garden Welcome): podem ABRIR e USAR a ferramenta, mas sem mexer
-- no servidor. true = liberado para o convidado | false = bloqueado
Config.GuestJobs = { "convidado" }
Config.Guest = {
    Save       = false,   -- salvar favoritos / mundo salvo (aparece para todos)
    Delete     = false,   -- apagar coisas salvas
    Generate   = false,   -- "Gerar recurso" (grava arquivos no servidor)
    Explosions = false,   -- aba Explosões (machuca quem está perto)
}

-- ----------------------------------------------------------------------------
-- Banco de dados
-- ----------------------------------------------------------------------------
-- 'auto'  = usa o oxmysql se ele estiver ligado; se não estiver, salva em arquivo
-- 'mysql' = sempre oxmysql
-- 'file'  = sempre no arquivo data/storage.json (não precisa de banco)
-- A tabela é criada sozinha (garden_ultimate). Dá para ver e editar pelo HeidiSQL.
Config.Storage = "auto"
Config.TableName = "garden_ultimate"

-- ----------------------------------------------------------------------------
-- Mundo salvo (vegetação, partículas pintadas, props, luzes, props escondidos)
-- ----------------------------------------------------------------------------
-- Tudo que você salvar como "ativo no mundo" aparece para TODOS os jogadores.
-- Só carrega perto do jogador, para não pesar.
Config.World = {
    StreamDistance = 150.0, -- distância para carregar partículas, props e luzes
    VegDistance = 250.0,    -- distância para aplicar a vegetação
    CheckInterval = 1000,   -- ms entre as checagens de distância
}

-- ----------------------------------------------------------------------------
-- IMAPs / IPLs fixos (aba Mapa > IMAP)
-- ----------------------------------------------------------------------------
-- AutoSave = true: ligar/desligar um IMAP no painel SALVA na hora para TODOS os
-- jogadores e continua assim depois de reiniciar o servidor.
-- Interval: de quanto em quanto tempo (ms) o script confere e força os IMAPs salvos
-- (vence outros scripts que ligam o IPL de volta).
-- Comandos (só admin): /gultimate_imaps (lista)  ·  /gultimate_imapclear <hash|all> (desfaz)
--
-- AutoSave = true: toggling an IMAP in the panel SAVES it for EVERY player and it
-- stays that way after a server restart. Interval (ms) re-checks and forces saved IMAPs
-- (beats other scripts that turn the IPL back on).
-- Commands (admin only): /gultimate_imaps (list)  ·  /gultimate_imapclear <hash|all> (undo)
Config.Imaps = {
    AutoSave = true,
    Interval = 2000,
}

-- Código gerado: formato padrão ('standalone', 'rsg' ou 'vorp')
Config.DefaultFramework = "rsg"

-- Pasta onde o botão "Gerar recurso" grava os arquivos (dentro deste recurso)
Config.GeneratedFolder = "generated"

-- ----------------------------------------------------------------------------
-- Teclas do modo mundo (hash dos controles do RedM)
-- ----------------------------------------------------------------------------
Config.Keys = {
    Primary   = 0x07CE1E61, -- botão esquerdo do mouse: ação principal
    Secondary = 0xF84FA74F, -- botão direito do mouse: ação secundária
    Confirm   = 0xC7B5340A, -- ENTER: concluir
    Undo      = 0x156F7119, -- BACKSPACE: desfazer
    Delete    = 0x4AF4D473, -- DELETE: apagar / limpar
    WheelUp   = 0xCC1075A7, -- roda do mouse para cima
    WheelDown = 0xFD0F0C2C, -- roda do mouse para baixo
    Shift     = 0x8FFC75D6, -- SHIFT: ajuste grosso / mais rápido
    Ctrl      = 0xDB096B85, -- CTRL: ajuste fino / mais devagar
    Panel     = 0x8AAA0AD4, -- ALT: voltar para o painel
    FreeCam   = 0x7F8D09B8, -- V: liga/desliga a câmera livre no modo mundo
    Copy      = 0xCEFD9220, -- E: copiar
    Rotate    = 0xE30CD707, -- R: trocar eixo de rotação
    Snap      = 0xA1ABB953, -- G: colar no chão
    Up        = 0x6319DB71, -- setas
    Down      = 0x05CA7C52,
    Left      = 0xA65EBAB4,
    Right     = 0xDEB34313,
    PageUp    = 0x446258B6, -- PAGE UP: subir
    PageDown  = 0x3C3DD371, -- PAGE DOWN: descer
    -- câmera livre
    CamForward = 0x8FD015D8, -- W
    CamBack    = 0xD27782E3, -- S
    CamLeft    = 0x7065027D, -- A
    CamRight   = 0xB4E465B4, -- D
    CamUp      = 0xD9D0E1C0, -- SPACE
    CamDown    = 0xDE794E3E, -- Q
    LookX      = 0xA987235F,
    LookY      = 0xD2047988,
}

-- Câmera livre
Config.FreeCam = {
    Speed = 6.0,          -- metros por segundo
    FastMultiplier = 4.0, -- segurando SHIFT
    SlowMultiplier = 0.2, -- segurando CTRL
    Sensitivity = 8.0,
    MouseSensitivity = 0.15, -- graus por pixel ao olhar/orbitar com o painel aberto (estilo Blender)
    Fov = 50.0,
}

-- Peds de teste da aba Animações (um masculino e um feminino, lado a lado)
Config.TestPeds = {
    { model = "player_zero", outfit = 4 },    -- masculino
    { model = "cs_marylinton", outfit = 1 },  -- feminino
}

-- Limites de segurança
Config.MaxRaycast = 150.0     -- alcance da mira no modo mundo
Config.MaxPaintedPtfx = 400   -- máximo de partículas numa pintura
Config.ModelTimeout = 5000    -- ms esperando um modelo carregar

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
