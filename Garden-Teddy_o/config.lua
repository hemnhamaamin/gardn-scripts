-- ============================================================================
--  Garden Teddy · configuração / configuration
--  Standalone · RSG · VORP (detecta sozinho / auto-detected)
-- ============================================================================
Config = {}

-- Idioma padrão (cada jogador troca PT/EN no painel) / default language (each player switches PT/EN in the panel)
Config.Language = 'pt'            -- 'pt' | 'en'

-- ---------------------------------------------------------------------------
-- PACOTES / PACKS
--   pelucias = pacote de pelúcias (ursinhos fantasiados, fazenda, floresta, fofos, pássaros, golfinhos)
--   voo      = pacote com hélice (biplano, avião e helicóptero que voam ao redor do jogador)
--   Comprou só um pacote? Deixe o outro em false: os itens dele não são criados nem aparecem no painel.
--   Bought only one pack? Set the other to false: its items are not created and do not show in the panel.
-- ---------------------------------------------------------------------------
Config.Packs = {
    -- 'auto' = liga sozinho quando o recurso do pacote está rodando (ensure Garden-Teddy-Fazenda etc.)
    -- 'auto' = turns on by itself when the pack resource is running (ensure Garden-Teddy-Fazenda etc.)
    -- true = sempre ligado (modelos em outro recurso) · false = desligado
    -- true = always on (models in another resource) · false = off
    base     = true,     -- 1-12   Halloween + Natal (vem no script / ships with the script)
    fazenda  = 'auto',     -- 13-23  Fazenda / Farm            → Garden-Teddy-Fazenda
    floresta = 'auto',     -- 24-30  Floresta / Forest         → Garden-Teddy-Floresta
    passaros = 'auto',     -- 31-40  Pássaros / Birds          → Garden-Teddy-Passaros
    lagomar  = 'auto',     -- 41-47  Lago & Mar / Lake & Sea   → Garden-Teddy-LagoMar
    voo      = 'auto',     -- 48-53  Voo / Flight              → Garden-Teddy-Voo
    custom   = true,       -- pelúcias próprias do servidor (Config.CustomTeddies, no fim deste arquivo)
                           -- server's own plushies (Config.CustomTeddies, at the end of this file)
}

-- Avisos / notifications: 'auto' (Garden-UI → ox_lib → RSG → VORP → próprio) | 'garden-ui' | 'ox_lib' | 'rsg' | 'vorp' | 'own'
Config.Notify = 'auto'
Config.NotifyTitle = { pt = 'Garden Teddy', en = 'Garden Teddy' }
Config.NotifyTime = 4000

-- Inventário: 'auto' (rsg-inventory / vorp_inventory) | 'internal' (sem inventário: usa a Coleção do painel)
Config.Inventory = 'auto'
Config.RegisterItems = true       -- RSG: cria os itens sozinho se não existirem / creates the items if missing
Config.ItemWeight = 200

-- Sem framework/inventário: todo mundo pode tirar qualquer pelúcia pela aba Coleção do painel
-- Without framework/inventory: everyone can take any plushie from the panel Collection tab
Config.Standalone = { FreeUse = true }

-- Permissão de equipe (Coleção liberada + /teddydar) / staff permission (Collection unlocked + /teddydar)
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { 'tester' }
Config.AdminAce    = 'gardenteddy.admin'

-- Comandos / commands
Config.Commands = {
    panel = 'teddy',          -- abre o painel fixo (sem segurar ALT) / opens the pinned panel
    store = 'teddyguardar',   -- guarda a pelúcia / stores the plushie
    give  = 'teddydar',       -- equipe: /teddydar [id] [número 1-52] [qtd] / staff
}

-- ---------------------------------------------------------------------------
-- COMO ABRIR O PAINEL / HOW TO OPEN THE PANEL
--   'hold'    = SEGURAR a tecla com a pelúcia fora: painel aparece; soltou, some (padrão Garden)
--   'toggle'  = APERTAR a tecla: abre; apertar de novo (ou ESC / ✕) fecha. Não precisa segurar.
--   'command' = só pelo comando /teddy (nenhuma tecla). Bom para servidor com ox_target no ALT.
--   'hold'    = HOLD the key with a plushie out: panel shows; release and it hides (Garden default)
--   'toggle'  = PRESS the key: opens; press again (or ESC / ✕) closes. No holding.
--   'command' = only the /teddy command (no key). Good for servers using ox_target on ALT.
--   O comando /teddy (Config.Commands.panel) funciona em todos os modos.
--   The /teddy command (Config.Commands.panel) works in every mode.
-- ---------------------------------------------------------------------------
Config.OpenMode = 'hold'          -- 'hold' | 'toggle' | 'command'

-- Tecla dos modos 'hold' e 'toggle' / key for 'hold' and 'toggle' modes
--   Nomes aceitos / accepted names:
--   LALT · LCTRL · LSHIFT · SPACE · ENTER · BACKSPACE · TAB · DEL · PGUP · PGDN · F1 · F4 · F6
--   B · C · G · H · I · J · L · M · N · O · P · U · V · X · Z · 1 a/to 8
--   Ou o hash do controle do RedM / or a RedM control hash:  Config.OpenKey = 0x8AAA0AD4
--   Servidor com ox_target no ALT? Use outra tecla, ex.: Config.OpenMode = 'toggle' e Config.OpenKey = 'PGDN'
--   Server with ox_target on ALT? Use another key, e.g. Config.OpenMode = 'toggle' and Config.OpenKey = 'PGDN'
Config.OpenKey = 'LALT'

Config.PanelSide = 'right'        -- 'right' | 'left'

Config.StreamDistance = 60.0      -- distância para ver a pelúcia dos outros / distance to see others' plushies
Config.CheckItemEvery = 30        -- s · guarda sozinho se o item saiu do inventário / auto-stores if the item left the inventory

-- ---------------------------------------------------------------------------
-- LUGARES / SPOTS
--   bone = 'root' → números em relação ao corpo: x = lado (− esquerda, + direita), y = frente (+) / trás (−), z = altura
--   bone = 'SKEL_R_Hand' etc. → números em relação ao osso (segue a animação)
--   rot = { inclina, rola, gira } em graus. Cada jogador ajusta o seu no painel (salvo no PC dele, por pelúcia).
--   O botão "Copiar" do painel escreve no F8 a linha pronta para colar aqui.
--   anim (opcional) = animação do braço enquanto segura: { dict = '...', name = '...', flag = 31 }
-- ---------------------------------------------------------------------------
Config.Slots = {
    ombro_e = { bone = 'root', pos = { -0.17, -0.04, 0.55 }, rot = { 0.0, 0.0, 180.0 }, label = { pt = 'Ombro esq.', en = 'Left shoulder' } },
    ombro_d = { bone = 'root', pos = {  0.17, -0.04, 0.55 }, rot = { 0.0, 0.0, 180.0 }, label = { pt = 'Ombro dir.', en = 'Right shoulder' } },
    braco   = { bone = 'root', pos = {  0.10,  0.24, 0.05 }, rot = { 0.0, 0.0, 180.0 }, label = { pt = 'No braço',   en = 'In the arm' } },
    mao     = { bone = 'SKEL_R_Hand', pos = { 0.10, 0.0, -0.06 }, rot = { 0.0, 90.0, 0.0 }, label = { pt = 'Na mão', en = 'In the hand' } },
}
Config.SlotOrder = { 'ombro_e', 'ombro_d', 'braco', 'mao' }

-- Acompanhar o tronco ao andar: lugares com bone = 'root' ficam presos no primeiro osso desta lista
-- que existir no personagem (os números continuam em relação ao corpo; a conversão é automática).
-- Para um lugar NÃO acompanhar, ponha follow = false nele.
-- Follow the torso while walking: 'root' spots are attached to the first bone of this list found on the ped
-- (numbers stay body-relative; conversion is automatic). Set follow = false on a spot to disable it.
Config.Follow = { 'SKEL_Spine5', 'SKEL_Spine4', 'SKEL_Spine3', 'SKEL_Spine2', 'SKEL_Spine1' }

-- Lugar e animação iniciais / starting spot and animation
Config.Default       = { slot = 'ombro_e', anim = 'parado' }
Config.DefaultFlyer  = { slot = 'ombro_d', anim = 'voar' }

-- ---------------------------------------------------------------------------
-- ANIMAÇÕES / ANIMATIONS
-- ---------------------------------------------------------------------------
Config.Anims = {
    parado   = { pt = 'Parado',        en = 'Still' },
    flutuar  = { pt = 'Flutuar',       en = 'Float',     amp = 0.03, speed = 2.2, dur = 4 },
    balancar = { pt = 'Balançar',      en = 'Sway',      deg = 14.0, speed = 2.6, dur = 4 },
    girar    = { pt = 'Girar',         en = 'Spin',      speed = 90.0, dur = 4 },   -- graus/s
    pular    = { pt = 'Pular',         en = 'Hop',       height = 0.07, speed = 4.5, dur = 3 },
    orbitar  = { pt = 'Girar ao redor', en = 'Orbit',     radius = 0.95, height = 0.75, speed = 55.0, bob = 0.06, dur = 12 },
    jogar    = { pt = 'Jogar pro alto', en = 'Toss up',   height = 0.9, time = 1.1, dur = 1.1 },
    voar     = { pt = 'Voar ao redor', en = 'Fly around', radius = 1.4, height = 1.05, speed = 70.0, bank = 22.0, bob = 0.12, flyer = true, dur = 15 },
}
-- Ações automáticas: 0 = manual (a ação fica ligada direto); senão repete a cada N segundos
-- Auto actions: 0 = manual (action stays on); otherwise repeats every N seconds (dur = seconds it lasts)
Config.Intervals = { 0, 30, 60, 120, 300 }

-- Limpeza fixa: depois de X minutos a pelúcia é guardada sozinha (0 = nunca). Para ver de novo, usar o item.
-- Fixed cleanup: after X minutes the plushie is put away automatically (0 = never). Use the item again to bring it back.
Config.AutoStoreMinutes = 5

Config.AnimOrder = { 'parado', 'flutuar', 'balancar', 'girar', 'pular', 'orbitar', 'jogar', 'voar' }

-- velocidade da hélice (graus por segundo) / propeller speed (degrees per second)
Config.PropellerSpeed = 1440.0

-- Passo do ajuste no painel / panel nudge step
Config.Step = { move = 0.01, moveFine = 0.002, rot = 5.0, rotFine = 1.0 }

-- Prefixo dos itens: gt_teddy1, gt_teddy2 ... / item prefix
Config.ItemPrefix = 'gt_teddy'

-- ============================================================================
-- PELÚCIAS PRÓPRIAS DO SERVIDOR / YOUR OWN PLUSHIES
--   Fez ou comprou outro modelo? Adicione aqui. Ele vira item, aparece no painel e funciona igual aos outros.
--   Made or bought another model? Add it here. It becomes an item, shows in the panel and works like the others.
--
--   1) Coloque o .ydr e o .ytyp do modelo num recurso seu (stream/) com:
--        data_file 'DLC_ITYP_REQUEST' 'stream/*.ytyp'
--      e dê ensure nele ANTES do Garden-Teddy.
--      Put the model's .ydr and .ytyp in your own resource (stream/) with the line above
--      and ensure it BEFORE Garden-Teddy.
--   2) Adicione uma linha abaixo / add a line below:
--        id    = número único (use 100 para cima) · item criado = gt_teddy<id> (ex.: gt_teddy100)
--                unique number (use 100 and up) · item created = gt_teddy<id> (e.g. gt_teddy100)
--        model = nome do modelo (.ydr sem extensão) / model name (.ydr without extension)
--        label = nome que aparece / display name · cat = categoria no painel / panel category
--      Pelúcia que voa com hélice (opcional) / flying plushie with propeller (optional):
--        flyer = true, prop = { model = 'hélice', pos = { x, y, z }, axis = 'x' | 'y' | 'z' }
--   3) RSG: o item é criado sozinho (Config.RegisterItems). Imagem do inventário: gt_teddy<id>.png
--      VORP: crie o item gt_teddy<id> na tabela items (igual ao garden_teddy_vorp.sql).
--      RSG: the item is created automatically. Inventory image: gt_teddy<id>.png
--      VORP: create item gt_teddy<id> in the items table (same as garden_teddy_vorp.sql).
-- ============================================================================
Config.CustomTeddies = {
    -- { id = 100, model = 'meu_ursinho', cat = { pt = 'Extras', en = 'Extras' }, label = { pt = 'Meu Ursinho', en = 'My Teddy' } },
    -- { id = 101, model = 'meu_aviao',  cat = { pt = 'Extras', en = 'Extras' }, label = { pt = 'Meu Avião', en = 'My Plane' },
    --   flyer = true, prop = { model = 'meu_aviao_helice', pos = { 0.0, -0.15, 0.09 }, axis = 'y' } },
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
