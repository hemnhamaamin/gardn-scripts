-- ============================================================================
--  Garden Poses · aba Sentar / sit tab
--  kind = chair (cadeira/banquinho) · bench (banco/sofá) · ground (chão)
--         ledge (beirada/degrau) · lean (encostar) · lie (deitar)
--  sex  = 'm' só masculino | 'f' só feminino | nil os dois (o painel esconde o que não serve)
-- ============================================================================
GPO_KINDS = {
    { id = 'chair',  icon = 'chair', label = { pt = 'Cadeira', en = 'Chair' } },
    { id = 'bench',  icon = 'bench', label = { pt = 'Banco', en = 'Bench' } },
    { id = 'ground', icon = 'ground', label = { pt = 'Chão', en = 'Ground' } },
    { id = 'ledge',  icon = 'steps', label = { pt = 'Degrau', en = 'Ledge' } },
    { id = 'lean',   icon = 'lean',  label = { pt = 'Encostar', en = 'Lean' } },
    { id = 'lie',    icon = 'bed',   label = { pt = 'Deitar', en = 'Lie' } },
}

-- c = animação condicional do cenário (opcional): força a versão certa quando o cenário tem mais de uma
-- c = scenario conditional anim (optional): forces the right variant when the scenario has more than one
local function P(id, kind, s, pt, en, sex, c) return { id = id, kind = kind, s = s, sex = sex, c = c, label = { pt = pt, en = en } } end

GPO_POSES = {
    -- cadeira
    P('c_sit',     'chair', 'PROP_HUMAN_SEAT_CHAIR', 'Sentado', 'Seated'),
    P('c_relax',   'chair', 'MP_LOBBY_PROP_HUMAN_SEAT_CHAIR', 'Relaxado', 'Relaxed', 'm'),
    P('c_porch',   'chair', 'PROP_HUMAN_SEAT_CHAIR_PORCH', 'Na varanda', 'On the porch'),
    P('c_fan',     'chair', 'PROP_HUMAN_SEAT_CHAIR_FAN', 'Com leque', 'With fan', 'f'),
    P('c_tfan',    'chair', 'PROP_HUMAN_SEAT_CHAIR_TABLE_FAN_WHORE', 'Leque à mesa', 'Fan at table', 'f'),
    P('c_read',    'chair', 'PROP_HUMAN_SEAT_CHAIR_READING', 'Lendo livro', 'Reading'),
    P('c_news',    'chair', 'PROP_HUMAN_SEAT_CHAIR_READ_NEWSPAPER', 'Lendo jornal', 'Newspaper', 'm'),
    P('c_knit',    'chair', 'PROP_HUMAN_SEAT_CHAIR_KNITTING', 'Tricotando', 'Knitting', 'f'),
    P('c_sew',     'chair', 'PROP_HUMAN_SEAT_CHAIR_SEWING', 'Costurando', 'Sewing', 'f'),
    P('c_sketch',  'chair', 'PROP_HUMAN_SEAT_CHAIR_SKETCHING', 'Desenhando', 'Sketching'),
    P('c_write',   'chair', 'PROP_HUMAN_SEAT_CHAIR_DESK_WRITING', 'Escrevendo', 'Writing', 'm'),
    P('c_tdrink',  'chair', 'PROP_HUMAN_SEAT_CHAIR_TABLE_DRINKING', 'Bebendo à mesa', 'Drinking at table'),
    P('c_whiskey', 'chair', 'PROP_HUMAN_SEAT_CHAIR_TABLE_DRINKING_WHISKEY', 'Uísque à mesa', 'Whiskey at table', 'm'),
    P('c_badbeer', 'chair', 'PROP_HUMAN_SEAT_CHAIR_TABLE_DRINKING_BADASS_BEER', 'Cerveja marrenta', 'Badass beer', 'm'),
    P('c_eat',     'chair', 'PROP_HUMAN_SEAT_CHAIR_TABLE_EATING_KNIFE_FORK', 'Comendo à mesa', 'Eating at table'),
    P('c_drink',   'chair', 'PROP_HUMAN_SEAT_CHAIR_DRINKING', 'Bebendo', 'Drinking'),
    P('c_moon',    'chair', 'PROP_HUMAN_SEAT_CHAIR_DRINKING_MOONSHINE', 'Moonshine', 'Moonshine'),
    P('c_cigar',   'chair', 'PROP_HUMAN_SEAT_CHAIR_CIGAR', 'Charuto', 'Cigar', 'm'),
    P('c_smoke',   'chair', 'PROP_HUMAN_SEAT_CHAIR_SMOKING', 'Fumando', 'Smoking'),
    P('c_roll',    'chair', 'PROP_HUMAN_SEAT_CHAIR_SMOKE_ROLL', 'Enrolando fumo', 'Rolling smoke'),
    P('c_whittle', 'chair', 'PROP_HUMAN_SEAT_CHAIR_WHITTLE', 'Entalhando', 'Whittling', 'm'),
    P('c_lure',    'chair', 'PROP_HUMAN_SEAT_CHAIR_CARVE_LURE', 'Fazendo isca', 'Carving lure', 'm'),
    P('c_crab',    'chair', 'PROP_HUMAN_SEAT_CHAIR_CRAB_TRAP', 'Armadilha de caranguejo', 'Crab trap', 'm'),
    P('c_axe',     'chair', 'PROP_HUMAN_SEAT_CHAIR_SHARPEN_AXE', 'Afiando machado', 'Sharpen axe', 'm'),
    P('c_knife',   'chair', 'PROP_HUMAN_SEAT_CHAIR_PLAY_KNIFE', 'Brincando com faca', 'Knife play', 'm'),
    P('c_pistol',  'chair', 'PROP_HUMAN_SEAT_CHAIR_TABLE_CLEAN_PISTOL', 'Limpando revólver', 'Clean pistol', 'm'),
    P('c_rod',     'chair', 'PROP_HUMAN_SEAT_CHAIR_FISHING_ROD', 'Vara de pesca', 'Fishing rod', 'm'),
    P('c_groom',   'chair', 'PROP_HUMAN_SEAT_CHAIR_GROOMING_POSH', 'Se arrumando', 'Grooming', 'f'),
    P('c_gross',   'chair', 'PROP_HUMAN_SEAT_CHAIR_GROOMING_GROSS', 'Se coçando', 'Scratching', 'm'),
    P('c_mortar',  'chair', 'PROP_HUMAN_SEAT_CHAIR_MORTAR_PESTLE', 'Pilão de ervas', 'Mortar & pestle'),
    P('c_sad',     'chair', 'PROP_HUMAN_SEAT_CHAIR_SAD', 'Pensativa', 'Sad', 'f'),
    P('c_theater', 'chair', 'PROP_HUMAN_SEAT_CHAIR_BLUES_GUITAR', 'Violão blues', 'Blues guitar', 'm'),
    P('c_guitar',  'chair', 'PROP_HUMAN_SEAT_CHAIR_GUITAR', 'Violão', 'Guitar', 'm'),
    P('c_banjo',   'chair', 'PROP_HUMAN_SEAT_CHAIR_BANJO', 'Banjo', 'Banjo', 'm'),
    -- piano: sente no banquinho do piano e escolha (o jogo toca a música do cenário)
    P('c_piano',     'chair', 'PROP_HUMAN_PIANO', 'Piano', 'Piano'),
    P('c_piano_chic', 'chair', 'PROP_HUMAN_PIANO_UPPERCLASS', 'Piano (salão chique)', 'Piano (upper class)'),
    P('c_piano_rio', 'chair', 'PROP_HUMAN_PIANO_RIVERBOAT', 'Piano (barco a vapor)', 'Piano (riverboat)'),
    P('c_piano_bar', 'chair', 'PROP_HUMAN_PIANO_SKETCHY', 'Piano (saloon)', 'Piano (saloon)'),
    P('c_piano_dama', 'chair', 'PROP_HUMAN_ABIGAIL_PIANO', 'Piano (dama)', 'Piano (lady)', 'f', 'PROP_HUMAN_PIANO_FEMALE_A'),   -- o piano da Abigail / Abigail's piano
    -- banco
    P('b_sit',      'bench', 'PROP_HUMAN_SEAT_BENCH', 'Sentado', 'Seated'),
    P('b_back',     'bench', 'PROP_HUMAN_SEAT_BENCH_BACK', 'Encostado', 'Leaning back', 'm'),
    P('b_porch',    'bench', 'PROP_HUMAN_SEAT_BENCH_PORCH', 'Na varanda', 'On the porch', 'm'),
    P('b_pdrink',   'bench', 'MP_LOBBY_PROP_HUMAN_SEAT_BENCH_PORCH_DRINKING', 'Bebendo', 'Drinking', 'm'),
    P('b_psmoke',   'bench', 'MP_LOBBY_PROP_HUMAN_SEAT_BENCH_PORCH_SMOKING', 'Fumando', 'Smoking', 'm'),
    P('b_tired',    'bench', 'PROP_HUMAN_SEAT_BENCH_TIRED', 'Cansado', 'Tired', 'm'),
    P('b_fiddle',   'bench', 'PROP_HUMAN_SEAT_BENCH_FIDDLE', 'Violino', 'Fiddle'),
    P('b_harmonica', 'bench', 'PROP_HUMAN_SEAT_BENCH_HARMONICA', 'Gaita', 'Harmonica'),
    P('b_concertina', 'bench', 'PROP_HUMAN_SEAT_BENCH_CONCERTINA', 'Sanfona', 'Concertina', 'm'),
    P('b_mandolin', 'bench', 'PROP_HUMAN_SEAT_BENCH_MANDOLIN', 'Bandolim', 'Mandolin', 'm'),
    P('b_jawharp',  'bench', 'PROP_HUMAN_SEAT_BENCH_JAW_HARP', 'Berimbau de boca', 'Jaw harp', 'm'),
    -- chão
    P('g_sit',     'ground', 'WORLD_HUMAN_SIT_GROUND', 'Sentado', 'Sit'),
    P('g_back',    'ground', 'WORLD_HUMAN_SIT_BACK_EXHAUSTED', 'Relaxado', 'Laid back'),
    P('g_reading', 'ground', 'WORLD_HUMAN_SIT_GROUND_READING', 'Lendo', 'Reading'),
    P('g_book',    'ground', 'WORLD_HUMAN_SIT_GROUND_READING_BOOK', 'Lendo livro', 'Book'),
    P('g_journal', 'ground', 'WORLD_HUMAN_SIT_GROUND_READING_JOURNAL', 'Diário', 'Journal', 'f'),
    P('g_news',    'ground', 'WORLD_HUMAN_SIT_GROUND_READ_NEWSPAPER', 'Lendo jornal', 'Newspaper', 'm'),
    P('g_sketch',  'ground', 'WORLD_HUMAN_SIT_GROUND_SKETCHING', 'Desenhando', 'Sketching', 'f'),
    P('g_whittle', 'ground', 'WORLD_HUMAN_SIT_GROUND_WHITTLE', 'Entalhando', 'Whittling', 'm'),
    P('g_coffee',  'ground', 'WORLD_HUMAN_SIT_GROUND_COFFEE_DRINK', 'Café', 'Coffee'),
    P('g_guitar',  'ground', 'WORLD_HUMAN_SIT_GUITAR', 'Violão', 'Guitar', 'm'),
    P('g_smoke',   'ground', 'WORLD_HUMAN_SIT_SMOKE', 'Fumando', 'Smoking'),
    P('g_drink',   'ground', 'WORLD_HUMAN_SIT_DRINK', 'Bebendo', 'Drinking'),
    P('g_drunk',   'ground', 'WORLD_HUMAN_SIT_GROUND_DRINK_DRUNK', 'Bêbado', 'Drunk', 'm'),
    P('g_nap',     'ground', 'WORLD_HUMAN_SIT_FALL_ASLEEP', 'Cochilando', 'Dozing off'),
    P('g_fire',    'ground', 'WORLD_CAMP_FIRE_SIT_GROUND', 'Na fogueira', 'By the fire'),
    P('g_fire2',   'ground', 'WORLD_HUMAN_FIRE_SIT', 'Fogueira 2', 'Fire 2', 'm'),
    P('g_stew',    'ground', 'WORLD_CAMP_SIT_GROUND_STEW', 'Com ensopado', 'Stew', 'm'),
    P('g_recline', 'ground', 'WORLD_CAMP_FIRE_SIT_GROUND_RECLINE', 'Reclinado', 'Reclined'),
    P('g_pose1',   'ground', 'MP_LOBBY_SEATED_A', 'Pose 1', 'Pose 1'),
    P('g_pose2',   'ground', 'MP_LOBBY_SEATED_B', 'Pose 2', 'Pose 2'),
    P('g_pose3',   'ground', 'MP_LOBBY_SEATED_C', 'Pose 3', 'Pose 3'),
    P('g_pose4',   'ground', 'MP_LOBBY_SEATED_D', 'Pose 4', 'Pose 4'),
    P('g_pose5',   'ground', 'MP_LOBBY_SEATED_E', 'Pose 5', 'Pose 5'),
    P('g_pose6',   'ground', 'MP_LOBBY_SEATED_F', 'Pose 6', 'Pose 6'),
    -- beirada
    P('l_ledge',     'ledge', 'WORLD_HUMAN_SEAT_LEDGE', 'Na beirada', 'On a ledge', 'm'),
    P('l_steps',     'ledge', 'WORLD_HUMAN_SEAT_STEPS', 'No degrau', 'On the steps', 'm'),
    P('l_harmonica', 'ledge', 'WORLD_HUMAN_SEAT_LEDGE_HARMONICA', 'Com gaita', 'Harmonica'),
    P('l_jawharp',   'ledge', 'WORLD_HUMAN_SEAT_LEDGE_JAW_HARP', 'Berimbau de boca', 'Jaw harp', 'm'),
    -- encostar
    P('w_wall',      'lean', 'WORLD_HUMAN_LEAN_BACK_WALL', 'Parede', 'Wall'),
    P('w_wallplain', 'lean', 'WORLD_HUMAN_LEAN_BACK_WALL_NO_PROPS', 'Parede (mãos livres)', 'Wall (hands free)'),
    P('w_wsmoke',    'lean', 'WORLD_HUMAN_LEAN_BACK_WALL_SMOKING', 'Parede fumando', 'Wall smoking'),
    P('w_wdrink',    'lean', 'WORLD_HUMAN_LEAN_BACK_WALL_DRINKING', 'Parede bebendo', 'Wall drinking'),
    P('w_walldrink', 'lean', 'WORLD_HUMAN_LEAN_WALL_DRINKING', 'De lado bebendo', 'Side drinking'),
    P('w_wallL',     'lean', 'WORLD_HUMAN_LEAN_WALL_LEFT', 'Ombro esquerdo', 'Left shoulder'),
    P('w_wallR',     'lean', 'WORLD_HUMAN_LEAN_WALL_RIGHT', 'Ombro direito', 'Right shoulder', 'm'),
    P('w_guard',     'lean', 'WORLD_HUMAN_GUARD_LEAN_WALL', 'Guarda na parede', 'Guard lean', 'm'),
    P('w_whittle',   'lean', 'WORLD_HUMAN_LEAN_BACK_WHITTLE', 'Entalhando', 'Whittling', 'm'),
    P('w_pistol',    'lean', 'WORLD_HUMAN_LEAN_CHECK_PISTOL', 'Conferindo revólver', 'Check pistol', 'm'),
    P('w_paper',     'lean', 'WORLD_HUMAN_LEAN_READ_PAPER', 'Lendo papel', 'Reading paper', 'm'),
    P('w_drunk',     'lean', 'WORLD_HUMAN_DRUNK_BRACE_WALL_NO_VOMIT', 'Bêbado na parede', 'Drunk on wall'),
    P('w_rail',      'lean', 'WORLD_HUMAN_LEAN_RAILING', 'Parapeito', 'Railing'),
    P('w_railplain', 'lean', 'WORLD_HUMAN_LEAN_RAILING_NO_PROPS', 'Parapeito (mãos livres)', 'Railing (hands free)'),
    P('w_rdrink',    'lean', 'WORLD_HUMAN_LEAN_RAILING_DRINKING', 'Parapeito bebendo', 'Railing drinking', 'm'),
    P('w_rsmoke',    'lean', 'WORLD_HUMAN_LEAN_RAILING_SMOKING', 'Parapeito fumando', 'Railing smoking'),
    P('w_railR',     'lean', 'WORLD_HUMAN_LEAN_RAILING_RIGHT', 'Parapeito (lado)', 'Railing (side)', 'f'),
    P('w_backrail',  'lean', 'WORLD_HUMAN_LEAN_BACK_RAILING', 'Costas no parapeito', 'Back on railing', 'm'),
    P('w_fence',     'lean', 'WORLD_HUMAN_LEAN_FENCE_FWD_CHECK_OUT_LIVESTOCK', 'Na cerca', 'On the fence', 'm'),
    P('w_postl',     'lean', 'WORLD_HUMAN_LEAN_POST_LEFT', 'Poste (esq.)', 'Post (left)'),
    P('w_postr',     'lean', 'WORLD_HUMAN_LEAN_POST_RIGHT', 'Poste (dir.)', 'Post (right)'),
    P('w_barrel',    'lean', 'WORLD_HUMAN_LEAN_BARREL', 'No barril', 'On a barrel', 'm'),
    P('w_bar',       'lean', 'WORLD_HUMAN_LEAN_BAR_READ_NEWSPAPER', 'Balcão com jornal', 'Bar newspaper', 'm'),
    P('w_knife',     'lean', 'WORLD_HUMAN_LEAN_TABLE_SHARPEN_KNIFE', 'Mesa: afiando faca', 'Table: sharpen knife', 'm'),
    -- deitar
    P('z_arm',      'lie', 'WORLD_HUMAN_SLEEP_GROUND_ARM', 'No chão', 'On the ground'),
    P('z_pillow',   'lie', 'WORLD_HUMAN_SLEEP_GROUND_PILLOW', 'Com travesseiro', 'With pillow'),
    P('z_nopillow', 'lie', 'WORLD_HUMAN_SLEEP_GROUND_PILLOW_NO_PILLOW', 'Sem travesseiro', 'No pillow'),
    P('z_side',     'lie', 'WORLD_CAMP_FIRE_LAY_GROUND_SIDE', 'De lado', 'On the side'),
    P('z_back',     'lie', 'WORLD_CAMP_FIRE_LAY_BACK_GROUND', 'De costas', 'On the back', 'm'),
    P('z_passed',   'lie', 'WORLD_HUMAN_SIT_GROUND_DRINKING_DRUNK_PASSED_OUT', 'Apagado sentado', 'Passed out sitting'),
    P('z_drunk',    'lie', 'WORLD_HUMAN_DRUNK_PASSED_OUT_FLOOR', 'Bêbado no chão', 'Passed out', 'm'),
    P('z_bed',      'lie', 'PROP_HUMAN_SLEEP_BED_PILLOW', 'Na cama', 'In bed'),
    P('z_bedhigh',  'lie', 'PROP_HUMAN_SLEEP_BED_PILLOW_HIGH', 'Cama (alto)', 'Bed (high)', 'm'),
}

-- ----------------------------------------------------------------------------
-- Assentos conhecidos: a mira encaixa sozinha neles.
--   off = posição do assento em relação ao objeto { x, y, z, giro }
--   wide = banco comprido: o fantasma desliza para onde a mira aponta
--   Dá para acrescentar props (inclusive os seus, do Garden Spawner).
-- ----------------------------------------------------------------------------
GPO_SEAT_KINDS = {
    chair = { kind = 'chair', off = { 0.0, 0.0, 0.50, 180.0 } },
    stool = { kind = 'chair', off = { 0.0, 0.0, 0.62, 180.0 } },
    bench = { kind = 'bench', off = { 0.0, 0.0, 0.50, 180.0 }, wide = true },
    bed   = { kind = 'lie',   off = { 0.0, 0.0, 0.60, 180.0 }, wide = true },
}

GPO_SEAT_MODELS = {
    chair = { 'p_armchair01x', 'p_chair02x', 'p_chair04x', 'p_chair05x', 'p_chair06x', 'p_chair07x', 'p_chair09x', 'p_chair_10x', 'p_chair11x', 'p_chair12x', 'p_chair12bx',
        'p_chair13x', 'p_chair14x', 'p_chair15x', 'p_chair16x', 'p_chair17x', 'p_chair18x', 'p_chair19x', 'p_chair20x', 'p_chair21x', 'p_chair22x', 'p_chair23x', 'p_chair24x',
        'p_chair25x', 'p_chair26x', 'p_chair27x', 'p_chair30x', 'p_chair31x', 'p_chair34x', 'p_chair37x', 'p_chair38x', 'p_chair_barrel04b', 'p_chair_crate02x', 'p_chair_crate15x',
        'p_chair_cs05x', 'p_chair_privatedining01x', 'p_chaircomfy01x', 'p_chaircomfy02', 'p_chaircomfy03x', 'p_chaircomfy04x', 'p_chaircomfy05x', 'p_chaircomfy06x', 'p_chaircomfy07x',
        'p_chaircomfy08x', 'p_chaircomfy09x', 'p_chaircomfy10x', 'p_chaircomfy11x', 'p_chaircomfy12x', 'p_chaircomfy14x', 'p_chaircomfy16x', 'p_chaircomfy17x', 'p_chaircomfy18x',
        'p_chaircomfy22x', 'p_chaircomfy23x', 'p_chairconvoround01x', 'p_chairdeck01x', 'p_chairdesk01x', 'p_chairdesk02x', 'p_chairdining01x', 'p_chairdining02x', 'p_chairdining03x',
        'p_chairdoctor01x', 'p_chairdoctor02x', 'p_chaireagle01x', 'p_chairfolding02x', 'p_chairhob01x', 'p_chairhob02x', 'p_chairironnbx01x', 'p_chairmed01x', 'p_chairmed02x',
        'p_chairnbx02x', 'p_chairoffice02x', 'p_chairpokerfancy01x', 'p_chairporch01x', 'p_chairrocking02x', 'p_chairrocking03x', 'p_chairrocking04x', 'p_chairrocking05x',
        'p_chairrocking06x', 'p_chairrustic01x', 'p_chairrustic02x', 'p_chairrustic03x', 'p_chairrustic04x', 'p_chairrustic05x', 'p_chairrusticsav01x', 'p_chairsalon01x',
        'p_chairtall01x', 'p_chairvictorian01x', 'p_chairwhite01x', 'p_chairwicker01x', 'p_chairwicker02x', 'p_chairwicker03x', 'p_rockingchair01x', 'p_rockingchair02x', 'p_rockingchair03x' },
    stool = { 'p_barstool01x', 'p_stool01x', 'p_stool02x', 'p_stool03x', 'p_stool04x', 'p_stool05x', 'p_stool06x', 'p_stool07x', 'p_stool08x', 'p_stool09x', 'p_stool10x',
        'p_stool11x', 'p_stool12x', 'p_stool13x', 'p_stool14x', 'p_stool15x', 'p_stool16x', 'p_stoolcomfy01x', 'p_stoolcomfy02x', 'p_stoolfolding01x', 'p_stoolfolding01bx', 'p_stoolwinter01x' },
    bench = { 'p_bench03x', 'p_bench06x', 'p_bench08bx', 'p_bench09x', 'p_bench11x', 'p_bench15x', 'p_bench16x', 'p_bench17x', 'p_bench18x', 'p_bench20x', 'p_bench_log01x',
        'p_bench_log02x', 'p_bench_log03x', 'p_bench_log04x', 'p_bench_log05x', 'p_bench_log06x', 'p_bench_log07x', 'p_benchannsaloon01x', 'p_benchbear01x', 'p_benchch01x',
        'p_benchironnbx01x', 'p_benchironnbx02x', 'p_benchlong05x', 'p_benchnbx01x', 'p_benchnbx02x', 'p_benchnbx03x', 'p_benchpiano02x', 'p_seatbench01x', 'p_couch01x',
        'p_couch02x', 'p_couch03x', 'p_couch05x', 'p_couch06x', 'p_couch08x', 'p_couch09x', 'p_couch10x', 'p_couch11x', 'p_couchwicker01x', 'p_loveseat01x', 'p_loveseat02x',
        'p_settee01x', 'p_settee02x', 'p_settee02bx', 'p_settee03x', 'p_settee03bx', 'p_settee04x', 'p_settee_05x', 'p_sofa01x', 'p_sofa02x' },
    bed = { 'p_bed01x', 'p_bed02x', 'p_bed02bx', 'p_bed03x', 'p_bed04x', 'p_bed05x', 'p_bed08x', 'p_bed09x', 'p_bed10x', 'p_bed12x', 'p_bed13x', 'p_bed14x', 'p_bed15brassx',
        'p_bed17x', 'p_bed18x', 'p_bed20x', 'p_bed20madex', 'p_bed21x', 'p_bed22x', 'p_bedking01x', 'p_bedking02x', 'p_bedlog01x', 'p_bedindian01x', 'p_bedindian02x', 'p_cot01x' },
}

-- índices
GPO_ANIM_BY_ID, GPO_POSE_BY_ID = {}, {}
for _, a in ipairs(GPO_ANIMS) do GPO_ANIM_BY_ID[a.id] = a end
for _, p in ipairs(GPO_POSES) do GPO_POSE_BY_ID[p.id] = p end

function GPO_L(o, lang)
    if type(o) ~= 'table' then return o or '' end
    return o[lang] or o.pt or o.en or ''
end
