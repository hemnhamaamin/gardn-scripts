---------------------------------------------------------------------------
-- Garden Fauna · PEIXES / FISH (catalogados pescando com o Garden-Fishing)
-- group  = lake | river | swamp | sea (filtro no livro)
-- marks  = catch (pescou) · trophy (pescou um exemplar troféu)
-- trophy = modelos que já contam como troféu (o maior tamanho da espécie)
-- trophyKg = ou pescou acima desse peso (kg)
---------------------------------------------------------------------------
local function F(id, pt, en, latin, group, habitats, rarity, img, models, trophy, trophyKg)
    GNAT_ANIMALS[#GNAT_ANIMALS + 1] = {
        id = id, models = models, name = { pt = pt, en = en }, latin = latin, cat = 'fish', group = group,
        habitats = habitats, size = 'small', rarity = rarity, img = img, sample = false,
        marks = { 'catch', 'trophy' }, trophy = trophy or {}, trophyKg = trophyKg or 4.0, fishing = true,
    }
end

F('fish_bluegill',   'Bluegill', 'Bluegill', 'Lepomis macrochirus', 'lake', { 'forest', 'plains', 'farm' }, 1, 'provision_fish_bluegill.png',
  { 'a_c_fishbluegil_01_sm', 'a_c_fishbluegil_01_ms' }, { 'a_c_fishbluegil_01_ms' }, 1.2)
F('fish_bullhead',   'Bagre-cabeçudo', 'Bullhead Catfish', 'Ameiurus nebulosus', 'swamp', { 'swamp', 'plains' }, 1, 'provision_fish_bullhead_catfish.png',
  { 'a_c_fishbullheadcat_01_sm', 'a_c_fishbullheadcat_01_ms' }, { 'a_c_fishbullheadcat_01_ms' }, 1.2)
F('fish_chainpickerel', 'Lúcio-corrente', 'Chain Pickerel', 'Esox niger', 'swamp', { 'swamp', 'forest' }, 1, 'provision_fish_chain_pickerel.png',
  { 'a_c_fishchainpickerel_01_sm', 'a_c_fishchainpickerel_01_ms' }, { 'a_c_fishchainpickerel_01_ms' }, 1.2)
F('fish_redfinpickerel', 'Lúcio-nadadeira-vermelha', 'Redfin Pickerel', 'Esox americanus', 'river', { 'forest', 'plains' }, 1, 'provision_fish_redfin_pickerel.png',
  { 'a_c_fishredfinpickerel_01_sm', 'a_c_fishredfinpickerel_01_ms' }, { 'a_c_fishredfinpickerel_01_ms' }, 1.2)
F('fish_perch',      'Perca-amarela', 'Yellow Perch', 'Perca flavescens', 'lake', { 'forest', 'plains', 'farm' }, 1, 'provision_fish_perch.png',
  { 'a_c_fishperch_01_sm', 'a_c_fishperch_01_ms' }, { 'a_c_fishperch_01_ms' }, 1.2)
F('fish_rockbass',   'Robalo-de-pedra', 'Rock Bass', 'Ambloplites rupestris', 'river', { 'forest', 'mountain' }, 1, 'provision_fish_rock_bass.png',
  { 'a_c_fishrockbass_01_sm', 'a_c_fishrockbass_01_ms' }, { 'a_c_fishrockbass_01_ms' }, 1.2)
F('fish_largemouth', 'Black-bass boca-grande', 'Largemouth Bass', 'Micropterus salmoides', 'lake', { 'swamp', 'plains', 'forest' }, 2, 'provision_fish_largemouth_bass.png',
  { 'a_c_fishlargemouthbass_01_ms', 'a_c_fishlargemouthbass_01_lg' }, { 'a_c_fishlargemouthbass_01_lg' }, 2.5)
F('fish_smallmouth', 'Black-bass boca-pequena', 'Smallmouth Bass', 'Micropterus dolomieu', 'river', { 'forest', 'mountain' }, 2, 'provision_fish_smallmouth_bass.png',
  { 'a_c_fishsmallmouthbass_01_ms', 'a_c_fishsmallmouthbass_01_lg' }, { 'a_c_fishsmallmouthbass_01_lg' }, 2.5)
F('fish_trout',      'Truta-arco-íris', 'Rainbow Trout', 'Oncorhynchus mykiss', 'river', { 'mountain', 'forest' }, 2, 'provision_fish_steelhead_trout.png',
  { 'a_c_fishrainbowtrout_01_ms', 'a_c_fishrainbowtrout_01_lg' }, { 'a_c_fishrainbowtrout_01_lg' }, 2.5)
F('fish_salmon',     'Salmão-vermelho', 'Sockeye Salmon', 'Oncorhynchus nerka', 'river', { 'mountain', 'forest' }, 2, 'provision_fish_sockeye_salmon.png',
  { 'a_c_fishsalmonsockeye_01_ms', 'a_c_fishsalmonsockeye_01_ml', 'a_c_fishsalmonsockeye_01_lg' }, { 'a_c_fishsalmonsockeye_01_lg' }, 3.0)
F('fish_channelcat', 'Bagre-do-canal', 'Channel Catfish', 'Ictalurus punctatus', 'swamp', { 'swamp', 'plains' }, 2, 'provision_fish_channel_catfish.png',
  { 'a_c_fishchannelcatfish_01_lg', 'a_c_fishchannelcatfish_01_xl' }, { 'a_c_fishchannelcatfish_01_xl' }, 5.0)
F('fish_gar',        'Peixe-agulha', 'Longnose Gar', 'Lepisosteus osseus', 'swamp', { 'swamp' }, 3, 'provision_fish_longnose_gar.png',
  { 'a_c_fishlongnosegar_01_lg' }, nil, 5.0)
F('fish_pike',       'Lúcio-do-norte', 'Northern Pike', 'Esox lucius', 'lake', { 'mountain', 'forest' }, 3, 'provision_fish_northern_pike.png',
  { 'a_c_fishnorthernpike_01_lg' }, nil, 5.0)
F('fish_muskie',     'Muskie', 'Muskellunge', 'Esox masquinongy', 'river', { 'forest', 'swamp' }, 3, 'provision_fish_muskie.png',
  { 'a_c_fishmuskie_01_lg' }, nil, 5.0)
F('fish_sturgeon',   'Esturjão-do-lago', 'Lake Sturgeon', 'Acipenser fulvescens', 'lake', { 'plains', 'mountain' }, 3, 'provision_fish_lake_sturgeon.png',
  { 'a_c_fishlakesturgeon_01_lg' }, nil, 5.0)
