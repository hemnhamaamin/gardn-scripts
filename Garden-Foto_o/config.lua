Config = {}

-- ============================================================================
--  Garden Foto v1.0 · Garden Studios — Modo Foto profissional
--  Câmera livre (freecam), orbitar e seguir o personagem, FOV/zoom com lentes de verdade,
--  inclinação (roll), suavidade, filtros nativos do Modo Foto do RDR (Game/Moderno/Vintage)
--  + gradações de cor do jogo, profundidade de campo, bordas de cinema (2.39, 2.76, 1.85...),
--  vinheta, grão, vazamento de luz, moldura, legenda, carimbo de data, grades de composição,
--  hora e clima só para você, luzes de estúdio, poses, olhar para a câmera, esconder o personagem,
--  temporizador, predefinições e pontos de câmera salvos. Esconde toda a interface.
--  Professional photo mode: freecam, orbit/follow, real lens FOV, roll, smoothing, native RDR
--  photo filters + color grades, depth of field, cinematic bars, vignette, grain, light leaks,
--  frame, caption, date stamp, composition guides, local time/weather, studio lights, poses,
--  look-at-camera, hide player, self timer, presets and saved camera spots. Hides all HUD.
--  Standalone · RSG · VORP (detecta sozinho / auto-detected)
-- ============================================================================

Config.Language = 'pt'                 -- 'pt' | 'en' (cada jogador troca no botão PT/EN)

Config.Command        = 'foto'         -- abre o Modo Foto com o painel / opens photo mode with the panel
Config.FreecamCommand = 'freecam'      -- abre só a câmera (painel escondido, TAB mostra) / camera only
Config.LangCommand    = 'foto_idioma'
Config.Key            = ''             -- tecla para abrir (ex.: 'F6'); vazio = só comando / key to open

Config.Notify       = 'auto'
Config.NotifyTitle  = { pt = 'Modo Foto', en = 'Photo Mode' }
Config.NotifyTime   = 4000
Config.NotifyCustom = nil

-- Quem pode usar / who can use it
Config.Everyone    = true              -- false = só admin, tester e Config.Jobs / only staff & jobs
Config.Jobs        = { 'fotografo', 'jornal' }
Config.AdminAce    = 'gardenfoto.admin'
Config.AdminGroups = { 'admin', 'god', 'superadmin', 'mod' }
Config.AdminJobs   = { 'tester' }

-- Limites da câmera / camera limits
Config.MaxDistance      = 0.0          -- distância máxima do personagem (m), 0 = câmera solta · staff = StaffDistance
Config.StaffDistance    = 0.0          -- 0 = sem limite para admin/tester
Config.Blocked = {                     -- não abre em: / can't open while:
    dead = true, vehicle = false, mount = false, swimming = true, combat = true,
}
Config.Collision        = true         -- câmera não atravessa o chão / camera doesn't go under the ground

-- Câmera / camera
Config.Camera = {
    Speed      = 4.0,     -- m/s
    Fast       = 4.0,     -- SHIFT ×
    Slow       = 0.2,     -- CTRL ×
    Sensitivity = 7.0,    -- mouse
    Smooth     = 0.18,    -- 0 = seco, 1 = bem suave / 0 = snappy, 1 = very smooth
    Fov        = 45.0,
    FovMin     = 5.0,
    FovMax     = 110.0,
    RollStep   = 25.0,    -- graus por segundo (Z / C)
}

-- Lentes (mm → FOV vertical de sensor full-frame) / lenses (mm → full-frame vertical FOV)
Config.Lenses = { 14, 18, 24, 35, 50, 85, 135, 200, 300 }

-- Filtros nativos do Modo Foto do RDR (animpostfx) / native RDR photo mode filters
Config.Filters = {
    { id = 'none',     label = { pt = 'Sem filtro', en = 'No filter' } },
}
for i = 1, 18 do Config.Filters[#Config.Filters + 1] = { id = ('PhotoMode_FilterGame%02d'):format(i), group = 'game', label = { pt = ('Jogo %d'):format(i), en = ('Game %d'):format(i) } } end
for i = 1, 10 do Config.Filters[#Config.Filters + 1] = { id = ('PhotoMode_FilterModern%02d'):format(i), group = 'modern', label = { pt = ('Moderno %d'):format(i), en = ('Modern %d'):format(i) } } end
for i = 1, 10 do Config.Filters[#Config.Filters + 1] = { id = ('PhotoMode_FilterVintage%02d'):format(i), group = 'vintage', label = { pt = ('Vintage %d'):format(i), en = ('Vintage %d'):format(i) } } end

-- Gradações de cor do jogo (timecycle) — somam com o filtro / game color grades (stack with the filter)
Config.Grades = {
    { id = 'none',                         label = { pt = 'Natural', en = 'Natural' } },
    { id = 'teaser_aaron_deer',            label = { pt = 'Trailer · Cervo', en = 'Trailer · Deer' } },
    { id = 'teaser_aaron_river',           label = { pt = 'Trailer · Rio', en = 'Trailer · River' } },
    { id = 'teaser_barnShot',              label = { pt = 'Trailer · Celeiro', en = 'Trailer · Barn' } },
    { id = 'teaser_buffaloShot',           label = { pt = 'Trailer · Búfalos', en = 'Trailer · Buffalo' } },
    { id = 'teaser_buffaloShot2',          label = { pt = 'Trailer · Búfalos 2', en = 'Trailer · Buffalo 2' } },
    { id = 'teaser_campMOD',               label = { pt = 'Trailer · Acampamento', en = 'Trailer · Camp' } },
    { id = 'teaser_canyon',                label = { pt = 'Trailer · Cânion', en = 'Trailer · Canyon' } },
    { id = 'teaser_caravan',               label = { pt = 'Trailer · Caravana', en = 'Trailer · Caravan' } },
    { id = 'teaser_caravan2',              label = { pt = 'Trailer · Caravana 2', en = 'Trailer · Caravan 2' } },
    { id = 'teaser_shot2',                 label = { pt = 'Trailer · Cena', en = 'Trailer · Shot' } },
    { id = 'teaser_train3',                label = { pt = 'Trailer · Trem', en = 'Trailer · Train' } },
    { id = 'teaser_trainShot2',            label = { pt = 'Trailer · Trem 2', en = 'Trailer · Train 2' } },
    { id = 'teaser_vanHorn',               label = { pt = 'Trailer · Van Horn', en = 'Trailer · Van Horn' } },
    { id = 'teaser_vanHorn2',              label = { pt = 'Trailer · Van Horn 2', en = 'Trailer · Van Horn 2' } },
    { id = 'EndCredits',                   label = { pt = 'Créditos', en = 'Credits' } },
    { id = 'EndCreditsDark',               label = { pt = 'Créditos escuro', en = 'Credits dark' } },
    { id = 'FlatProfile',                  label = { pt = 'Perfil chapado', en = 'Flat profile' } },
    { id = 'FlatProfileDark',              label = { pt = 'Chapado escuro', en = 'Flat dark' } },
    { id = 'FastTravelGrade01',            label = { pt = 'Viagem', en = 'Travel' } },
    { id = 'Bloom01',                      label = { pt = 'Brilho suave', en = 'Soft bloom' } },
    { id = 'swampDank',                    label = { pt = 'Pântano', en = 'Swamp' } },
    { id = 'sickSun',                      label = { pt = 'Sol doente', en = 'Sick sun' } },
    { id = 'rainBowMod',                   label = { pt = 'Arco-íris', en = 'Rainbow' } },
    { id = 'scarlet_FogColour',            label = { pt = 'Névoa vermelha', en = 'Scarlet fog' } },
    { id = 'EagleEyeBaseBasicNight',       label = { pt = 'Noite clara', en = 'Bright night' } },
    { id = 'DeadEyeLight',                 label = { pt = 'Sépia claro', en = 'Light sepia' } },
    { id = 'DeadEyeDark',                  label = { pt = 'Sépia escuro', en = 'Dark sepia' } },
    { id = 'KingCastle_Blue01',            label = { pt = 'Azulado', en = 'Blue tint' } },
    { id = 'KingCastle_Red01',             label = { pt = 'Avermelhado', en = 'Red tint' } },
    { id = 'CS_Gradient_type_top',         label = { pt = 'Céu escurecido', en = 'Dark sky gradient' } },
    { id = 'CS_Gradient_type_bottom',      label = { pt = 'Chão escurecido', en = 'Dark ground gradient' } },
    { id = 'CS_Gradient_type_top_bottom',  label = { pt = 'Gradiente cinema', en = 'Cinema gradient' } },
    { id = 'lensdistort01',                label = { pt = 'Lente distorcida', en = 'Lens distortion' } },
}

-- Clima (só para você) / weather (only for you)
Config.Weathers = { 'SUNNY', 'CLOUDS', 'HIGHPRESSURE', 'OVERCAST', 'OVERCASTDARK', 'MISTY', 'FOG', 'DRIZZLE', 'RAIN', 'SHOWER', 'THUNDER', 'THUNDERSTORM', 'SNOWLIGHT', 'SNOW', 'BLIZZARD', 'SANDSTORM', 'HAIL', 'WHITEOUT' }

-- Poses do personagem (animações nativas do estúdio de fotos do Online) / character poses
--  Cada grupo tem várias variações (1, 2, 3...). m = homem, f = mulher. Animações em loop.
--  Each group has several variations. m = male, f = female. Looping anims.
Config.PoseGroups = {
    { id = 'fun',       label = { pt = 'Alegre', en = 'Cheerful' },        n = 7, m = 'script_mp@photo_studio@fun@male',        f = 'script_mp@photo_studio@fun@female',        mc = 'idle_m%02d', fc = 'idle_f%02d' },
    { id = 'celebrate', label = { pt = 'Comemorar', en = 'Celebrate' },    n = 7, m = 'script_mp@photo_studio@celebrate@male',  f = 'script_mp@photo_studio@celebrate@female',  mc = 'idle_m%02d', fc = 'idle_f%02d' },
    { id = 'pistols',   label = { pt = 'Pistolas', en = 'Pistols' },       n = 7, m = 'script_mp@photo_studio@aimpistols_row',  f = 'script_mp@photo_studio@aimpistols_row',    mc = 'idle_m%02d', fc = 'idle_f%02d' },
    { id = 'vpistols',  label = { pt = 'Pistolas em V', en = 'Pistols V' }, n = 7, m = 'script_mp@photo_studio@aimpistols_vform', f = 'script_mp@photo_studio@aimpistols_vform', mc = 'idle_m%02d', fc = 'idle_f%02d' },
    { id = 'row',       label = { pt = 'Em fila', en = 'Row' },            n = 7, m = 'script_mp@photo_studio@row_staggered',   f = 'script_mp@photo_studio@row_staggered',     mc = 'idle_m%02d', fc = 'idle_f%02d' },
    { id = 'vform',     label = { pt = 'Formação', en = 'Formation' },     n = 7, m = 'script_mp@photo_studio@vformation',      f = 'script_mp@photo_studio@vformation',        mc = 'idle_m%02d', fc = 'idle_f%02d' },
    { id = 'rifle',     label = { pt = 'Rifle', en = 'Rifle' },            n = 7, m = 'script_mp@photo_studio@shoot_rifle',     f = 'script_mp@photo_studio@shoot_rifle',       mc = 'idle_m%02d', fc = 'idle_f%02d' },
    { id = 'bounty',    label = { pt = 'Caçador', en = 'Bounty' },         n = 7, m = 'script_mp@photo_studio@n_bounty@male',   f = 'script_mp@photo_studio@n_bounty@female',   mc = 'idle_m%02d', fc = 'idle_f%02d' },
    { id = 'vault',     label = { pt = 'Assalto', en = 'Heist' },          n = 7, m = 'script_mp@photo_studio@ig12_o_vault@male', f = 'script_mp@photo_studio@ig12_o_vault@female', mc = 'idle_m%02d', fc = 'idle_f%02d' },
    { id = 'drink',     label = { pt = 'Brinde', en = 'Toast' },           n = 7, m = 'script_mp@photo_studio@ig12_p_drink@male', f = 'script_mp@photo_studio@ig12_p_drink@female', mc = 'idle_m%02d', fc = 'idle_f%02d' },
    { id = 'banjo',     label = { pt = 'Música', en = 'Music' },           n = 7, m = 'script_mp@photo_studio@ig12_q_banjo@male', f = 'script_mp@photo_studio@ig12_q_banjo@female', mc = 'idle_m%02d', fc = 'idle_f%02d' },
    { id = 'portraitc', label = { pt = 'Retrato A', en = 'Portrait A' },   n = 3, m = 'script_mp@last_round@photos@solo_c',     f = 'script_mp@last_round@photos@solo_c',       mc = 'pose%d_m_c', fc = 'pose%d_f_c' },
    { id = 'portraitd', label = { pt = 'Retrato B', en = 'Portrait B' },   n = 3, m = 'script_mp@last_round@photos@solo_d',     f = 'script_mp@last_round@photos@solo_d',       mc = 'pose%d_m_d', fc = 'pose%d_f_d' },
    { id = 'portraite', label = { pt = 'Retrato C', en = 'Portrait C' },   n = 3, m = 'script_mp@last_round@photos@solo_e',     f = 'script_mp@last_round@photos@solo_e',       mc = 'pose%d_m_e', fc = 'pose%d_f_e' },
    { id = 'portraitf', label = { pt = 'Retrato D', en = 'Portrait D' },   n = 3, m = 'script_mp@last_round@photos@solo_f',     f = 'script_mp@last_round@photos@solo_f',       mc = 'pose%d_m_f', fc = 'pose%d_f_f' },
    { id = 'pairA1',    label = { pt = 'Casal A · esq.', en = 'Couple A · left' },  n = 2, m = 'script_mp@last_round@photos@pair_a', f = 'script_mp@last_round@photos@pair_a', mc = 'pose%d_m_a1', fc = 'pose%d_f_a1' },
    { id = 'pairA2',    label = { pt = 'Casal A · dir.', en = 'Couple A · right' }, n = 2, m = 'script_mp@last_round@photos@pair_a', f = 'script_mp@last_round@photos@pair_a', mc = 'pose%d_m_a2', fc = 'pose%d_f_a2' },
    { id = 'pairB1',    label = { pt = 'Casal B · esq.', en = 'Couple B · left' },  n = 2, m = 'script_mp@last_round@photos@pair_b', f = 'script_mp@last_round@photos@pair_b', mc = 'pose%d_m_b1', fc = 'pose%d_f_b1' },
    { id = 'pairB2',    label = { pt = 'Casal B · dir.', en = 'Couple B · right' }, n = 2, m = 'script_mp@last_round@photos@pair_b', f = 'script_mp@last_round@photos@pair_b', mc = 'pose%d_m_b2', fc = 'pose%d_f_b2' },
}
-- Cenas do mundo (o personagem faz a ação) / world scenarios
Config.Scenarios = {
    { id = 'WORLD_HUMAN_STAND_WAITING',         label = { pt = 'Esperando', en = 'Waiting' } },
    { id = 'WORLD_HUMAN_BADASS',                label = { pt = 'Durão', en = 'Badass' } },
    { id = 'WORLD_HUMAN_STARE_STOIC',           label = { pt = 'Olhar sério', en = 'Stoic stare' } },
    { id = 'WORLD_HUMAN_LEAN_BACK_WALL',        label = { pt = 'Encostado na parede', en = 'Lean on wall' } },
    { id = 'WORLD_HUMAN_LEAN_POST_LEFT',        label = { pt = 'Encostado no poste', en = 'Lean on post' } },
    { id = 'WORLD_HUMAN_SMOKE',                 label = { pt = 'Cigarro', en = 'Cigarette' } },
    { id = 'WORLD_HUMAN_SMOKE_CIGAR',           label = { pt = 'Charuto', en = 'Cigar' } },
    { id = 'WORLD_HUMAN_COFFEE_DRINK',          label = { pt = 'Café', en = 'Coffee' } },
    { id = 'WORLD_HUMAN_DRINKING',              label = { pt = 'Bebendo', en = 'Drinking' } },
    { id = 'WORLD_HUMAN_WRITE_NOTEBOOK',        label = { pt = 'Escrevendo', en = 'Writing' } },
    { id = 'WORLD_HUMAN_INSPECT',               label = { pt = 'Observando', en = 'Inspecting' } },
    { id = 'WORLD_HUMAN_CROUCH_INSPECT',        label = { pt = 'Agachado', en = 'Crouched' } },
    { id = 'GENERIC_SIT_GROUND_SCENARIO',       label = { pt = 'Sentado no chão', en = 'Sit on ground' } },
    { id = 'WORLD_HUMAN_SIT_GROUND_READING',    label = { pt = 'Lendo no chão', en = 'Reading' } },
    { id = 'WORLD_HUMAN_SIT_GROUND_COFFEE_DRINK', label = { pt = 'Café no chão', en = 'Coffee on ground' } },
    { id = 'WORLD_PLAYER_CAMP_FIRE_SIT',        label = { pt = 'Na fogueira', en = 'By the fire' } },
    { id = 'WORLD_HUMAN_TRUMPET',               label = { pt = 'Trompete', en = 'Trumpet' } },
    { id = 'WORLD_HUMAN_STAND_FISHING',         label = { pt = 'Pescando', en = 'Fishing' } },
}

-- Expressões do rosto (humor nativo) / facial expressions (native moods)
Config.Expressions = {
    { id = 'none',    hash = 0,          label = { pt = 'Natural', en = 'Natural' } },
    { id = 'happy',   hash = 746733444,  label = { pt = 'Feliz', en = 'Happy' } },
    { id = 'talk',    hash = 1697543443, label = { pt = 'Sorrindo', en = 'Smiling' } },
    { id = 'smug',    hash = 3347446607, label = { pt = 'Convencido', en = 'Smug' } },
    { id = 'cocky',   hash = 3070686211, label = { pt = 'Marrento', en = 'Cocky' } },
    { id = 'brave',   hash = 5493647,    label = { pt = 'Corajoso', en = 'Brave' } },
    { id = 'seduce',  hash = 456668268,  label = { pt = 'Sedutor', en = 'Seductive' } },
    { id = 'curious', hash = 3537998118, label = { pt = 'Curioso', en = 'Curious' } },
    { id = 'focus',   hash = 2627161094, label = { pt = 'Concentrado', en = 'Focused' } },
    { id = 'angry',   hash = 137506481,  label = { pt = 'Bravo', en = 'Angry' } },
    { id = 'sad',     hash = 1164001287, label = { pt = 'Triste', en = 'Sad' } },
    { id = 'scared',  hash = 3716590166, label = { pt = 'Assustado', en = 'Scared' } },
    { id = 'shock',   hash = 2583247227, label = { pt = 'Chocado', en = 'Shocked' } },
    { id = 'disgust', hash = 1116928067, label = { pt = 'Nojo', en = 'Disgust' } },
    { id = 'tired',   hash = 2403592533, label = { pt = 'Cansado', en = 'Tired' } },
    { id = 'drunk',   hash = 3032813660, label = { pt = 'Bêbado', en = 'Tipsy' } },
    { id = 'sleep',   hash = 188835728,  label = { pt = 'Olhos fechados', en = 'Eyes closed' } },
}

-- Luzes de estúdio / studio lights
Config.MaxLights = 4

-- Foto / shutter
Config.Shutter = {
    Hold  = 700,       -- ms de tela limpa depois do clique / ms of clean screen after the click
    Flash = true,      -- clarão depois da foto / flash after the photo
    Sound = true,
}
-- Galeria (precisa do recurso screenshot-basic) / gallery (needs screenshot-basic)
Config.Gallery = {
    Enabled = true,
    Max     = 12,      -- fotos guardadas na sessão / photos kept in the session
    Quality = 0.92,    -- jpg
}
-- Enviar foto para o Discord (Config.Webhook) / send photo to Discord
-- Salvar cada foto direto numa pasta do PC onde o servidor roda (base local) / save every photo to a folder on the server PC
--   Só admin/tester. Pasta precisa existir. Use / nas pastas. Formato png = máxima qualidade.
Config.SaveLocal = {
    Enabled = true,
    Folder  = 'E:/Garden Studios/Fotos-Jogo',
    Format  = 'png',   -- 'png' ou 'jpg'
    Quality = 1.0,     -- só para jpg
    -- 'desktop' = o servidor (no mesmo PC) tira print da tela inteira, igual Print Screen (funciona no DX12)
    -- 'desktop' = the server (same PC) grabs the whole screen like Print Screen (works on DX12)
    -- 'nui' = screenshot-basic (pode sair preto no RedM / may come out black on RedM)
    Mode    = 'desktop',
    Delay   = 1200,    -- ms com a tela limpa esperando o print / ms with clean screen while grabbing
}
Config.Upload = {
    Enabled  = true,
    Cooldown = 20,     -- segundos entre envios / seconds between sends
    MaxKB    = 7000,
}

-- Carimbo de data: ano mostrado (nil = ano real) / date stamp year (nil = real year)
Config.StampYear = 1899

-- Teclas no modo câmera (hash dos controles do RDR) / camera mode keys (RDR control hashes)
Config.Keys = {
    up      = 0xCEFD9220,  -- E   sobe / up
    down    = 0xDE794E3E,  -- Q   desce / down
    rollL   = 0x26E9DC00,  -- Z   inclina / roll
    rollR   = 0x9959A6F0,  -- C
    reset   = 0xE30CD707,  -- R   zera inclinação / reset roll
    hide    = 0x24978A28,  -- H   tela limpa / clean screen
    guides  = 0x760A9C6F,  -- G   grade / guides
    bars    = 0x4CC0E2FE,  -- B   bordas de cinema / cinematic bars
    mode    = 0x7F8D09B8,  -- V   livre ↔ orbitar / free ↔ orbit
    panel   = 0xB238FE0B,  -- TAB painel / panel
    shot    = 0xC7B5340A,  -- ENTER (ou clique / or click)
    exit    = 0x156F7119,  -- BACKSPACE
    fltPrev = 0xA65EBAB4,  -- ←   filtro / filter
    fltNext = 0xDEB34313,  -- →
    spdUp   = 0x6319DB71,  -- ↑   velocidade / speed
    spdDown = 0x05CA7C52,  -- ↓
}

-- Esconder outras interfaces / hide other HUDs
--  O script esconde o HUD e o radar do jogo e manda estes eventos (ligar/desligar) para os outros scripts.
--  Os HUDs Garden somem pelo LocalPlayer.state.gardenHideHud (o Modo Foto liga ao abrir).
Config.HideEvents = {
    -- Atenção: 'HideAllUI' do Garden-Hud/RSG é liga/desliga; o Garden Foto já esconde o HUD pelo estado gardenHideHud.
    -- Note: 'HideAllUI' is a toggle; Garden Foto already hides the HUD through the gardenHideHud state.
    -- { 'evento_ao_abrir', 'evento_ao_fechar' },
}

Config.Webhook = ''                    -- webhook do Discord para o botão Enviar / Discord webhook for the Send button
Config.Debug = false

-- ============================================================================
--  Lugares padrão (aba Lugares) / Standard places (Places tab)
--   Clicou, o personagem vai até lá escondido e a câmera fica posicionada.
--   anchor = onde o personagem fica · cam = deslocamento da câmera (x, y, altura acima do chão)
--   aim = para onde a câmera olha (deslocamento x, y) · pitch = inclinação · mm = lente
--   "Salvar ajuste" na aba guarda a sua correção e ela passa a valer sempre.
-- ============================================================================
Config.Lugares = {
    { id = 'valentine',  label = { pt = 'Valentine',            en = 'Valentine' },
      anchor = vector3(-282.1, 803.6, 119.4),  cam = { -35.0, -45.0, 22.0 }, aim = { 60.0, 90.0 },     pitch = -10.0, mm = 24, hour = 10, weather = 'SUNNY' },
    { id = 'strawberry', label = { pt = 'Strawberry',           en = 'Strawberry' },
      anchor = vector3(-1791.2, -390.7, 159.9), cam = { 10.0, -55.0, 25.0 },  aim = { 0.0, 120.0 },     pitch = -8.0,  mm = 24, hour = 11, weather = 'SUNNY' },
    { id = 'bigvalley',  label = { pt = 'Big Valley',           en = 'Big Valley' },
      anchor = vector3(-1290.0, 410.0, 95.0),   cam = { 0.0, 0.0, 45.0 },     aim = { -410.0, -310.0 }, pitch = -12.0, mm = 20, hour = 16, weather = 'HIGHPRESSURE' },
    { id = 'cumberland', label = { pt = 'Floresta Cumberland',  en = 'Cumberland Forest' },
      anchor = vector3(640.0, 1680.0, 205.0),   cam = { 0.0, 0.0, 35.0 },     aim = { -40.0, -580.0 },  pitch = -10.0, mm = 20, hour = 13, weather = 'SUNNY' },
    { id = 'bayou',      label = { pt = 'Bayou (Saint Denis)',  en = 'Bayou (Saint Denis)' },
      anchor = vector3(2314.8, -578.0, 42.0),   cam = { 0.0, 0.0, 8.0 },      aim = { -200.0, 150.0 },  pitch = -4.0,  mm = 24, hour = 9,  weather = 'SUNNY' },
    { id = 'emerald',    label = { pt = 'Emerald Ranch',        en = 'Emerald Ranch' },
      anchor = vector3(1424.3, 305.9, 88.5),    cam = { -30.0, -40.0, 30.0 }, aim = { 0.0, 400.0 },     pitch = -10.0, mm = 24, hour = 15, weather = 'SUNNY' },
}
