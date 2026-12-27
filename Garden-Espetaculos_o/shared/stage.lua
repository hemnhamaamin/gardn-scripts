-- ============================================================================
--  Garden-Espetaculos · dados técnicos do palco e dos filmes (não precisa mexer)
--  Stage acts and films data (no need to edit).
--
--  Os números são as cenas animadas do próprio jogo (animscene) que o teatro de
--  Saint Denis usa no modo história. Nomes das cenas, figurantes e objetos vêm do
--  estudo aberto redm_theatre (xK3LY, licença MIT), adaptados para a cidade.
--  Acts are the game's own animscenes; names from xK3LY/redm_theatre (MIT), adapted.
-- ============================================================================
ESP_STAGE = {}

-- cortina do palco do teatro / theatre curtain
ESP_STAGE.Curtain = {
    model = 'p_new_theater_curtain',
    pos   = vector3(2546.522, -1307.835, 48.26664),
    dict  = 'script@shows@curtains@curtains',
    soundPos = { vector3(2548.749, -1305.267, 50.01453), vector3(2543.801, -1305.251, 50.01453) },
}
ESP_STAGE.CurtainMusic = {
    Curtain_Open_Music  = '3160317806_action',
    Curtain_Opens_Music = '2245181467_action',
}

-- cenários do palco (interior new_theater_int) ligados durante cada número
ESP_STAGE.Interior = { pos = vector3(2546.0, -1297.757, 51.0), sets = {
    cancan = { 'new_theater_cancan', 'new_theatre_int_CanCan' },
    fire   = { 'new_theater_fireperformer', 'new_theatre_int_Fire' },
    magic  = { 'new_theater_magician', 'new_theatre_int_Magician' },
    snake  = { 'new_theater_snakedancer', 'new_theatre_int_Sdance' },
    strong = { 'new_theater_strongwoman', 'new_theatre_int_Swoman' },
    odd    = { 'new_theater_theOddFellows' },
} }

-- números do palco / stage acts
--   scene = { dicionário, flags, lista inicial } · ents = figurantes e objetos · seq = trechos que vêm depois
--   endAt = fecha a cortina quando chega nessa fração · set = cenário do palco
--   risk = número de risco: o 1º trecho da sequência é o final 'deu certo', o 2º o 'deu errado' (apostas do Ponto)
local SD = 'SAINTDENIS'
ESP_STAGE.Acts = {
    BIGBAND_A = { scene = { 'script@shows@band_play@p1_and_p2', 2, 'PL_P1' }, endAt = 0.95, ents = {
        { 'CS_BANDSINGER', 'CS_BANDSINGER' }, { 'CS_BANDBASSIST', 'CS_BANDBASSIST' }, { 'CS_BANDPIANIST', 'CS_BANDPIANIST' }, { 'CS_BANDDRUMMER', 'CS_BANDDRUMMER' },
        { 'p_benchpiano02x', 'P_BENCHPIANO02X' }, { 'p_benchPiano02x^1', 'P_BENCHPIANO02X' }, { 'p_cs_contrabass01x', 'P_CS_CONTRABASS01X' },
        { 'p_cs_drumkit01x', 'P_CS_DRUMKIT01X' }, { 'p_drumstick01x', 'P_DRUMSTICK01X' }, { 'p_drumstick01x^1', 'P_DRUMSTICK01X' }, { 'p_piano01x', 'P_NBXPIANO01X' } } },
    BIGBAND_B = { scene = { 'script@shows@band_play@p1_and_p2', 2, 'PL_P2' }, endAt = 0.95, ents = {
        { 'CS_BANDSINGER', 'CS_BANDSINGER' }, { 'CS_BANDBASSIST', 'CS_BANDBASSIST' }, { 'CS_BANDPIANIST', 'CS_BANDPIANIST' }, { 'CS_BANDDRUMMER', 'CS_BANDDRUMMER' },
        { 'p_benchpiano02x', 'P_BENCHPIANO02X' }, { 'p_benchPiano02x^1', 'P_BENCHPIANO02X' }, { 'p_cs_contrabass01x', 'P_CS_CONTRABASS01X' },
        { 'p_cs_drumkit01x', 'P_CS_DRUMKIT01X' }, { 'p_drumstick01x', 'P_DRUMSTICK01X' }, { 'p_drumstick01x^1', 'P_DRUMSTICK01X' }, { 'p_piano01x', 'P_NBXPIANO01X' } } },
    BULLETCATCH = { scene = { 'script@shows@bulletcatcher@action', 2, 'PL_A_Performance' }, set = 'magic', ents = {
        { 'Benjamin', 'CS_ESCAPEARTIST', flags = { 263, 245, 19, 18, 17, 16, 6 }, ragdollFlag = 524369, noRagdoll = true },
        { 'Assistant', 'CS_ESCAPEARTISTASSISTANT' }, { 'BUCKET', 'P_BUCKET03X' }, { 'Stool', 'P_BARSTOOL01X' }, { 'BOTTLE', 'P_BOTTLEBEER01X' },
        { 'Gun', 'WEAPON_REVOLVER_CATTLEMAN', weapon = true }, { 'Crowd_Member', 'A_M_O_BlWUpperClass_01' }, { 'Crowd_Member_Gun', 'WEAPON_REVOLVER_CATTLEMAN', weapon = true } },
        seq = { { 'PL_E_Volunteer_Challenge', 'PL_E_Volunteer_Challenge_ALT' } } },
    CANCAN_A = { scene = { 'script@shows@cancan_dance@CanCanDanceP1', 2, 'PB_MAIN' }, set = 'cancan',
        origin = { vector3(2546.41, -1303.55, 46.9), vector3(0.0, 0.0, 40.0) }, ents = {
        { 'CS_CANCAN_01', 'CS_CANCAN_01' }, { 'CS_CANCAN_02', 'CS_CANCAN_02' }, { 'CS_CANCAN_03', 'CS_CANCAN_03' }, { 'CS_CANCAN_04', 'CS_CANCAN_04' }, { 'CS_CANCANMAN_01', 'CS_CANCANMAN_01' } } },
    CANCAN_B = { scene = { 'script@shows@cancan_dance@CanCanDanceP2', 2, 0 }, set = 'cancan',
        origin = { vector3(2546.41, -1303.55, 46.9), vector3(0.0, 0.0, 40.0) }, ents = {
        { 'CS_CANCAN_01', 'CS_CANCAN_01' }, { 'CS_CANCAN_02', 'CS_CANCAN_02' }, { 'CS_CANCAN_03', 'CS_CANCAN_03' }, { 'CS_CANCAN_04', 'CS_CANCAN_04' }, { 'CS_CANCANMAN_01', 'CS_CANCANMAN_01' } } },
    ESCAPEARTIST = { scene = { 'script@shows@escape_artist@act2_p1@action', 2, 'PL_A_Performance' }, set = 'magic', ents = {
        { 'Benjamin', 'CS_ESCAPEARTIST' }, { 'ASSISTANT_', 'CS_ESCAPEARTISTASSISTANT' }, { 'BOX', 'S_ESCAPEBOX01X' }, { 'Knife', 'W_MELEE_KNIFE05' }, { 'mask', 'P_CS_ESCAPEARTIST_MASK' } },
        seq = { { 'PL_C_Reappears_Among_Crowd', 'PL_C_Reappears_Among_Crowd_AI' }, 'PL_E_Outro' } },
    ESCAPENOOSE = { scene = { 'script@shows@escape_noose@act3_p1@action', 2, 'PL_A_Performance' }, set = 'magic', endAt = 0.65, noose = true, ents = {
        { 'BENJAMIN_NO_JACKET', 'CS_ESCAPEARTIST' }, { 'Assistant', 'CS_ESCAPEARTISTASSISTANT' }, { 'NOOSE_STAND', 'S_NOOSESTAND01X' },
        { 'JACKET', 'P_CS_STRAIGHTJACKET' }, { 'DIVIDER', 'P_DIVIDER01X' }, { 'Noose', 'P_CS_NOOSE01XB' } },
        seq = { 'PL_B_Trying_To_Escape', 'PL_C_Choking', 'PL_E_Shoot_Rope' } },
    FIREBREATH = { risk = true, scene = { 'script@shows@fire_breather@act2_p1@action', 2, 'PL_Dance' }, set = 'fire', ents = {
        { 'DANCER', 'CS_FIRE_BREATHER' }, { 'BOTTLE', 'P_BOTTLE03X' }, { 'STICK_0_', 'S_FIRESTICK01X' }, { 'STICK_1_', 'S_FIRESTICK01X' },
        { 'TABLE', 'P_TABLE_SD_THEATER01X' }, { 'lantern', 'P_LIGHT_SD_THEATER01X' } },
        seq = { { 'Pl_BreathWin', 'Pl_BreathFail' } } },
    FIREDANCE_A = { scene = { 'script@shows@fire_performer@act1_p1@action', 2, 0 }, set = 'fire', ents = {
        { 'PERFORMER', 'CS_FIRE_BREATHER' }, { 'BOTTLE', 'P_BOTTLE03X' }, { 'lantern', 'P_LIGHT_SD_THEATER01X' }, { 'TABLE', 'P_TABLE_SD_THEATER01X' }, { 'BATON', 'S_FIREBATON01X' } } },
    FIREDANCE_B = { scene = { 'script@shows@fire_dancer@act3_p1@action', 2, 0 }, set = 'fire', ents = {
        { 'DANCER', 'CS_FIRE_BREATHER' }, { 'LOTUS_0', 'S_LOTUSFIREPALM_01X' }, { 'LOTUS_1', 'S_LOTUSFIREPALM_01X' }, { 'LANTERN', 'P_LIGHT_SD_THEATER01X' } } },
    FLEXFIGHT = { scene = { 'script@shows@flex_fight@act2@action', 2, 'pbl_FightIntro' }, set = 'strong', ents = {
        { 'PERFORMER', 'CS_FEATSOFSTRENGTH' }, { 'Stool', 'P_BARSTOOL01X' }, { 'Chair', 'P_THEATERCHAIR01B01X' }, { 'Chair^1', 'P_THEATERCHAIR01B01X' }, { 'CrowdMember', 'A_M_O_BlWUpperClass_01' } },
        seq = { { 'pbl_CrowdChallenge_P2', 'pbl_CrowdChallenge_P1' } } },
    ODDFELLOWS = { scene = { 'script@rcm@roddf@ig@roddf_s3@roddf_s3', 2, 'pl_Performance' }, set = 'odd', ents = {
        { 'CS_GENSTORYFEMALE', 'CS_MISSMARJORIE' }, { 'CS_ODDFELLOWSPINHEAD', 'CS_ODDFELLOWSPINHEAD' }, { 'CS_MAGNIFICO', 'CS_MAGNIFICO' },
        { 'p_cs_bullwhip01x', 'P_CS_BULLWHIP01X' }, { 'CS_GENSTORYMALE', 'A_M_O_BlWUpperClass_01' } } },
    SNAKEDANCE_A = { risk = true, scene = { 'script@shows@snake_dancer@act1_p1@action', 2, 'PL_DANCE' }, set = 'snake', ents = {
        { 'DANCER', 'CS_SWORDDANCER' }, { 'SNAKE', 'A_C_SNAKEREDBOA10FT_01' } }, seq = { { 'PL_KISSWIN', 'PL_KISSFAIL' } } },
    SNAKEDANCE_B = { risk = true, scene = { 'script@shows@snake_dancer@act2_p1@action', 2, 'PL_DANCE' }, set = 'snake', ents = {
        { 'DANCER', 'CS_SWORDDANCER' }, { 'SNAKE', 'A_C_SNAKEREDBOA10FT_01' } }, seq = { { 'PL_KISSWIN', 'PL_KISSFAIL' } } },
    STRONGWOMAN = { risk = true, scene = { 'script@shows@feats_of_strength@act1@action', 2, 'Pbl_Intro' }, set = 'strong', ents = {
        { 'Female', 'CS_FEATSOFSTRENGTH' }, { 'male', 'U_M_M_SDSTRONGWOMANASSISTANT_01' }, { 'BAR', 'S_RE_STRONGBAR01X' }, { 'CHEST', 'P_SDTHEATER_CHEST01X' },
        { 'HAMMER', 'P_SLEDGEHAMMER01X' }, { 'Block', 'S_CINDERBLOCK01X' }, { 'BOOK', 'S_RIPPABLEBOOK01X' } },
        seq = { { 'PBL_SUCCESS', 'pbl_Fail' } } },
    SWORDDANCE = { scene = { 'script@shows@sword_dancer@act3_p1@action', 2, 's_Performance' }, set = 'snake', ents = {
        { 'DANCER', 'CS_SWORDDANCER' }, { 'Sword', 'P_SWORD01X' } }, seq = { { 's_Breakout_DownStage', 's_Breakout_CenterStage' } } },
}

-- filmes do Fontana / films
--   clip = lista do projetor (TV) · audio = trilha · scene = projecionista trocando os quadros
ESP_STAGE.Films = {
    BEAR = { clip = 'PL_MLAN_BEAR', audio = 'ML_Bear_Story_Soundset', scene = 'script@shows@magic_lantern@ig2_projectionist@thebear' },
    JOSIAH = { clip = 'PL_MLAN_JOSIAH_BLACKWATER', audio = 'ML_Blackwater_Soundset', scene = 'script@shows@magic_lantern@ig2_projectionist@legendofblackwater' },
    SECRET_OF_MANFLIGHT = { clip = 'PL_MLAN_SECRET_OF_MANFLIGHT', audio = 'ML_Man_Flight_Soundset', scene = 'script@shows@magic_lantern@ig2_projectionist@manflight' },
    SAVIORS_AND_SAVAGES = { clip = 'PL_MLAN_SAVIORS_AND_SAVAGES', audio = 'ML_See_The_World_Soundset', scene = 'script@shows@magic_lantern@ig2_projectionist@saviorsandsavages' },
    GHOST_STORY = { clip = 'PL_MLAN_GHOST_STORY', audio = 'ML_Ghost_Story_Soundset', scene = 'script@shows@magic_lantern@ig2_projectionist@ghastlyserenade' },
    DIRECT_CURRENT_DAMNATION = { clip = 'PL_TOON_DIRECT_CURRENT_DAMNATION', audio = 'Cartoon_Direct_Current_Soundset' },
    FARMERS_DAUGHTER = { clip = 'PL_TOON_FARMERS_DAUGHTER', audio = 'Cartoon_Farmers_Daughter_Soundset' },
    MODERN_MEDICINE = { clip = 'PL_TOON_MODERN_MEDICINE', audio = 'Cartoon_Modern_Medicine_Soundset' },
    WORLDS_STRONGEST_MAN = { clip = 'PL_TOON_WORLDS_STRONGEST_MAN', audio = 'Cartoon_Strongest_Man_Soundset' },
    SKETCHING_FOR_SWEETHEART = { clip = 'PL_TOON_SKETCHING_FOR_SWEETHEART', audio = 'Cartoon_Sketching_For_Sweetheart_Soundset' },
}
ESP_STAGE.FilmDefaultScene = 'script@shows@magic_lantern@ig2_projectionist@thebear'
-- figurantes da projeção / projection extras
ESP_STAGE.FilmEnts = {
    { 'PROJECTIONIST', 'S_M_M_MAGICLANTERN_01' }, { 'SLIDE0', 'P_MAGICLANTERNSLIDE01X' }, { 'SLIDE1', 'P_MAGICLANTERNSLIDE01X' },
    { 'SLIDE2', 'P_MAGICLANTERNSLIDE01X' }, { 'SLIDE3', 'P_MAGICLANTERNSLIDE01X' }, { 'SLIDE4', 'P_MAGICLANTERNSLIDE01X' },
}
