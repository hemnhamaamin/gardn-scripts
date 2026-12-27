---------------------------------------------------------------------------
-- Garden Fauna · ANIMAIS / ANIMALS
-- id       = identificador único (não troque depois de lançar, é o que fica salvo no banco)
-- models   = modelos de ped que contam como essa espécie
-- name     = nome em cada idioma | latin = nome científico
-- cat      = mammal | bird | reptile | amphibian | fish | domestic
-- habitats = swamp | forest | plains | mountain | desert | farm | coast | town | tropical
-- size     = small | medium | large (define quantos tiros de tranquilizante precisa)
-- rarity   = 1 comum · 2 incomum · 3 raro
-- img      = imagem na pasta de imagens do inventário (Config.ImagePath)
-- sample   = false -> não dá pra tirar amostra (só observar / registrar)
---------------------------------------------------------------------------
GNAT_ANIMALS = {}

local function A(id, models, pt, en, latin, cat, habitats, size, rarity, img, extra)
    local a = { id = id, models = models, name = { pt = pt, en = en }, latin = latin, cat = cat,
        habitats = habitats, size = size, rarity = rarity, img = img }
    if extra then for k, v in pairs(extra) do a[k] = v end end
    GNAT_ANIMALS[#GNAT_ANIMALS + 1] = a
end

-- ===================== MAMÍFEROS / MAMMALS =====================
A('alligator',   { 'a_c_alligator_01', 'a_c_alligator_02', 'a_c_alligator_03' }, 'Jacaré-americano', 'American Alligator', 'Alligator mississippiensis', 'reptile', { 'swamp' }, 'large', 2, 'animal_alligator.png')
A('armadillo',   { 'a_c_armadillo_01' }, 'Tatu-galinha', 'Nine-banded Armadillo', 'Dasypus novemcinctus', 'mammal', { 'desert', 'plains' }, 'small', 1, 'animal_armadillo.png')
A('badger',      { 'a_c_badger_01' }, 'Texugo-americano', 'American Badger', 'Taxidea taxus', 'mammal', { 'plains', 'mountain' }, 'small', 2, 'animal_badger.png')
A('bat',         { 'a_c_bat_01' }, 'Morcego-marrom', 'Big Brown Bat', 'Eptesicus fuscus', 'mammal', { 'forest', 'swamp' }, 'small', 2, 'animal_bat.png', { sample = false })
A('bear',        { 'a_c_bear_01' }, 'Urso-pardo', 'Grizzly Bear', 'Ursus arctos horribilis', 'mammal', { 'mountain', 'forest' }, 'large', 2, 'animal_bear.png')
A('bear_black',  { 'a_c_bearblack_01' }, 'Urso-negro', 'American Black Bear', 'Ursus americanus', 'mammal', { 'forest', 'mountain' }, 'large', 2, 'animal_bear_black.png')
A('beaver',      { 'a_c_beaver_01' }, 'Castor-americano', 'North American Beaver', 'Castor canadensis', 'mammal', { 'forest', 'swamp' }, 'medium', 2, 'animal_beaver.png')
A('bighorn',     { 'a_c_bighornram_01' }, 'Carneiro-selvagem', 'Bighorn Sheep', 'Ovis canadensis', 'mammal', { 'mountain' }, 'medium', 2, 'animal_bighornram.png')
A('boar',        { 'a_c_boar_01' }, 'Javali', 'Wild Boar', 'Sus scrofa', 'mammal', { 'swamp', 'forest' }, 'medium', 1, 'animal_boar.png')
A('buck',        { 'a_c_buck_01' }, 'Cervo-de-cauda-branca', 'Whitetail Buck', 'Odocoileus virginianus', 'mammal', { 'forest', 'plains' }, 'medium', 1, 'animal_buck.png')
A('deer',        { 'a_c_deer_01' }, 'Corça-de-cauda-branca', 'Whitetail Doe', 'Odocoileus virginianus', 'mammal', { 'forest', 'plains' }, 'medium', 1, 'animal_deer.png')
A('bison',       { 'a_c_buffalo_01' }, 'Bisão-americano', 'American Bison', 'Bison bison', 'mammal', { 'plains' }, 'large', 2, 'animal_buffalo.png')
A('cougar',      { 'a_c_cougar_01' }, 'Puma', 'Cougar', 'Puma concolor', 'mammal', { 'mountain', 'desert' }, 'large', 3, 'animal_cougar.png')
A('coyote',      { 'a_c_coyote_01' }, 'Coiote', 'Coyote', 'Canis latrans', 'mammal', { 'plains', 'desert' }, 'medium', 1, 'animal_coyote.png')
A('elk',         { 'a_c_elk_01' }, 'Uapiti', 'Elk', 'Cervus canadensis', 'mammal', { 'mountain', 'forest' }, 'large', 2, 'animal_elk.png')
A('fox',         { 'a_c_fox_01' }, 'Raposa-vermelha', 'Red Fox', 'Vulpes vulpes', 'mammal', { 'forest', 'plains' }, 'small', 1, 'animal_fox_red.png')
A('javelina',    { 'a_c_javelina_01' }, 'Caititu', 'Collared Peccary', 'Pecari tajacu', 'mammal', { 'desert' }, 'medium', 1, 'animal_javelina.png')
A('lion',        { 'a_c_lionmangy_01' }, 'Leão-fugitivo', 'Escaped Lion', 'Panthera leo', 'mammal', { 'plains', 'swamp' }, 'large', 3, 'provision_lions_paw.png')
A('moose',       { 'a_c_moose_01' }, 'Alce', 'Moose', 'Alces alces', 'mammal', { 'mountain', 'forest' }, 'large', 3, 'animal_moose.png')
A('muskrat',     { 'a_c_muskrat_01' }, 'Rato-almiscarado', 'Muskrat', 'Ondatra zibethicus', 'mammal', { 'swamp' }, 'small', 1, 'animal_muskrat.png')
A('panther',     { 'a_c_panther_01' }, 'Pantera-da-flórida', 'Florida Panther', 'Puma concolor coryi', 'mammal', { 'swamp', 'tropical' }, 'large', 3, 'animal_panther.png')
A('opossum',     { 'a_c_possum_01' }, 'Gambá-norte-americano', 'Virginia Opossum', 'Didelphis virginiana', 'mammal', { 'forest', 'swamp' }, 'small', 1, 'animal_opossum.png')
A('pronghorn',   { 'a_c_pronghorn_01' }, 'Antilocapra', 'Pronghorn', 'Antilocapra americana', 'mammal', { 'plains', 'desert' }, 'medium', 2, 'animal_pronghorn.png')
A('rabbit',      { 'a_c_rabbit_01' }, 'Coelho-de-cauda-de-algodão', 'Cottontail Rabbit', 'Sylvilagus floridanus', 'mammal', { 'plains', 'forest' }, 'small', 1, 'animal_rabbit.png')
A('raccoon',     { 'a_c_raccoon_01' }, 'Guaxinim', 'North American Raccoon', 'Procyon lotor', 'mammal', { 'forest', 'swamp' }, 'small', 1, 'animal_raccoon.png')
A('rat',         { 'a_c_rat_01' }, 'Ratazana', 'Brown Rat', 'Rattus norvegicus', 'mammal', { 'town', 'swamp' }, 'small', 1, 'animal_rat.png')
A('skunk',       { 'a_c_skunk_01' }, 'Cangambá', 'Striped Skunk', 'Mephitis mephitis', 'mammal', { 'forest', 'plains' }, 'small', 1, 'animal_skunk.png')
A('squirrel',    { 'a_c_squirrel_01' }, 'Esquilo-cinzento', 'Eastern Gray Squirrel', 'Sciurus carolinensis', 'mammal', { 'forest' }, 'small', 1, 'animal_squirrel_grey.png')
A('chipmunk',    { 'a_c_chipmunk_01' }, 'Tâmia', 'Eastern Chipmunk', 'Tamias striatus', 'mammal', { 'forest', 'mountain' }, 'small', 1, 'animal_chipmunk.png')
A('wolf',        { 'a_c_wolf', 'a_c_wolf_medium', 'a_c_wolf_small' }, 'Lobo-cinzento', 'Gray Wolf', 'Canis lupus', 'mammal', { 'mountain', 'forest' }, 'medium', 2, 'animal_wolf_gray.png')

-- ===================== RÉPTEIS E ANFÍBIOS / REPTILES & AMPHIBIANS =====================
A('gila',        { 'a_c_gilamonster_01' }, 'Monstro-de-gila', 'Gila Monster', 'Heloderma suspectum', 'reptile', { 'desert' }, 'small', 3, 'animal_gila_monster.png')
A('iguana',      { 'a_c_iguana_01' }, 'Iguana-verde', 'Green Iguana', 'Iguana iguana', 'reptile', { 'swamp', 'tropical' }, 'small', 2, 'animal_iguana.png')
A('iguana_desert', { 'a_c_iguanadesert_01' }, 'Iguana-do-deserto', 'Desert Iguana', 'Dipsosaurus dorsalis', 'reptile', { 'desert' }, 'small', 2, 'animal_iguanadesert.png')
A('turtle_snap', { 'a_c_turtlesnapping_01' }, 'Tartaruga-mordedora', 'Snapping Turtle', 'Chelydra serpentina', 'reptile', { 'swamp' }, 'small', 1, 'animal_snapping_turtle.png')
A('turtle_sea',  { 'a_c_turtlesea_01' }, 'Tartaruga-marinha', 'Sea Turtle', 'Chelonia mydas', 'reptile', { 'coast', 'tropical' }, 'medium', 3, 'animal_turtle_sea.png', { sample = false })
A('rattlesnake', { 'a_c_snake_01', 'a_c_snake_pelt_01' }, 'Cascavel', 'Rattlesnake', 'Crotalus horridus', 'reptile', { 'plains', 'forest', 'desert' }, 'small', 1, 'animal_snake.png')
A('blacktail',   { 'a_c_snakeblacktailrattle_01', 'a_c_snakeblacktailrattle_pelt_01' }, 'Cascavel-de-cauda-preta', 'Black-tailed Rattlesnake', 'Crotalus molossus', 'reptile', { 'desert' }, 'small', 2, 'animal_snakeblacktailrattle.png')
A('ferdelance',  { 'a_c_snakeferdelance_01', 'a_c_snakeferdelance_pelt_01' }, 'Jararaca', 'Fer-de-lance', 'Bothrops asper', 'reptile', { 'swamp', 'tropical' }, 'small', 2, 'animal_snakeferdelance.png')
A('redboa',      { 'a_c_snakeredboa_01', 'a_c_snakeredboa10ft_01', 'a_c_snakeredboa_pelt_01' }, 'Jiboia-vermelha', 'Red Boa', 'Boa constrictor', 'reptile', { 'swamp', 'tropical' }, 'medium', 3, 'animal_snakeredboa.png')
A('watersnake',  { 'a_c_snakewater_01', 'a_c_snakewater_pelt_01' }, "Cobra-d'água", 'Northern Water Snake', 'Nerodia sipedon', 'reptile', { 'swamp', 'forest' }, 'small', 1, 'animal_snakewater.png')
A('bullfrog',    { 'a_c_frogbull_01' }, 'Rã-touro', 'American Bullfrog', 'Lithobates catesbeianus', 'amphibian', { 'swamp' }, 'small', 1, 'animal_bullfrog.png')
A('toad',        { 'a_c_toad_01' }, 'Sapo-americano', 'American Toad', 'Anaxyrus americanus', 'amphibian', { 'forest', 'swamp' }, 'small', 1, 'animal_toad.png')
A('crab',        { 'a_c_crab_01' }, 'Siri-azul', 'Blue Crab', 'Callinectes sapidus', 'fish', { 'coast', 'swamp' }, 'small', 1, 'animal_crab.png', { sample = false, group = 'sea' })
A('crawfish',    { 'a_c_crawfish_01' }, 'Lagostim', 'Crayfish', 'Procambarus clarkii', 'fish', { 'swamp' }, 'small', 1, 'animal_crawfish.png', { sample = false, group = 'swamp' })
A('shark_hammer', { 'a_c_sharkhammerhead_01' }, 'Tubarão-martelo', 'Hammerhead Shark', 'Sphyrna mokarran', 'fish', { 'coast', 'tropical' }, 'large', 3, 'animal_shark_hammerhead.png', { sample = false, group = 'sea' })
A('shark_tiger', { 'a_c_sharktiger' }, 'Tubarão-tigre', 'Tiger Shark', 'Galeocerdo cuvier', 'fish', { 'coast', 'tropical' }, 'large', 3, 'animal_shark_tiger.png', { sample = false, group = 'sea' })

-- ===================== AVES / BIRDS =====================
A('bluejay',     { 'a_c_bluejay_01' }, 'Gaio-azul', 'Blue Jay', 'Cyanocitta cristata', 'bird', { 'forest' }, 'small', 1, 'animal_bluejay.png')
A('condor',      { 'a_c_californiacondor_01' }, 'Condor-da-califórnia', 'California Condor', 'Gymnogyps californianus', 'bird', { 'mountain', 'desert' }, 'medium', 3, 'animal_californiancondor.png')
A('cardinal',    { 'a_c_cardinal_01' }, 'Cardeal-do-norte', 'Northern Cardinal', 'Cardinalis cardinalis', 'bird', { 'forest', 'plains' }, 'small', 1, 'animal_cardinal.png')
A('parakeet',    { 'a_c_carolinaparakeet_01' }, 'Periquito-da-carolina', 'Carolina Parakeet', 'Conuropsis carolinensis', 'bird', { 'swamp' }, 'small', 3, 'animal_carolinaparakeet.png')
A('waxwing',     { 'a_c_cedarwaxwing_01' }, 'Tordo-cedro', 'Cedar Waxwing', 'Bombycilla cedrorum', 'bird', { 'forest' }, 'small', 2, 'animal_cedarwaxwing.png')
A('cormorant',   { 'a_c_cormorant_01' }, 'Corvo-marinho', 'Double-crested Cormorant', 'Phalacrocorax auritus', 'bird', { 'swamp', 'coast' }, 'medium', 1, 'animal_cormorant.png')
A('crane',       { 'a_c_cranewhooping_01' }, 'Grou-americano', 'Whooping Crane', 'Grus americana', 'bird', { 'swamp', 'plains' }, 'medium', 3, 'animal_cranewhooping_whooping.png')
A('crow',        { 'a_c_crow_01' }, 'Corvo-americano', 'American Crow', 'Corvus brachyrhynchos', 'bird', { 'plains', 'town', 'farm' }, 'small', 1, 'animal_crow.png')
A('duck',        { 'a_c_duck_01' }, 'Pato-real', 'Mallard', 'Anas platyrhynchos', 'bird', { 'swamp', 'forest' }, 'small', 1, 'animal_duck_mallard.png')
A('eagle',       { 'a_c_eagle_01' }, 'Águia-de-cabeça-branca', 'Bald Eagle', 'Haliaeetus leucocephalus', 'bird', { 'mountain', 'forest' }, 'medium', 2, 'animal_eagle_bald.png')
A('egret',       { 'a_c_egret_01' }, 'Garça-branca-pequena', 'Snowy Egret', 'Egretta thula', 'bird', { 'swamp' }, 'small', 1, 'animal_egret_snowy.png')
A('goose',       { 'a_c_goosecanada_01' }, 'Ganso-do-canadá', 'Canada Goose', 'Branta canadensis', 'bird', { 'plains', 'swamp' }, 'medium', 1, 'animal_goosecanada.png')
A('hawk',        { 'a_c_hawk_01' }, 'Gavião-de-cauda-vermelha', 'Red-tailed Hawk', 'Buteo jamaicensis', 'bird', { 'plains', 'desert' }, 'medium', 1, 'animal_hawk_redtailed.png')
A('heron',       { 'a_c_heron_01' }, 'Garça-azul-grande', 'Great Blue Heron', 'Ardea herodias', 'bird', { 'swamp' }, 'medium', 1, 'animal_heron_greatblue.png')
A('loon',        { 'a_c_loon_01' }, 'Mergulhão-grande', 'Common Loon', 'Gavia immer', 'bird', { 'forest', 'mountain' }, 'medium', 2, 'animal_loon_common.png')
A('oriole',      { 'a_c_oriole_01' }, 'Corrupião-de-baltimore', 'Baltimore Oriole', 'Icterus galbula', 'bird', { 'forest' }, 'small', 2, 'animal_oriole_baltimore.png')
A('owl',         { 'a_c_owl_01' }, 'Corujão-orelhudo', 'Great Horned Owl', 'Bubo virginianus', 'bird', { 'forest', 'mountain' }, 'medium', 2, 'animal_owl_great.png')
A('macaw',       { 'a_c_parrot_01' }, 'Arara-vermelha', 'Scarlet Macaw', 'Ara macao', 'bird', { 'tropical' }, 'small', 3, 'animal_parrot_scarlet.png')
A('pelican',     { 'a_c_pelican_01' }, 'Pelicano-pardo', 'Brown Pelican', 'Pelecanus occidentalis', 'bird', { 'coast', 'swamp' }, 'medium', 2, 'animal_pelican_brown.png')
A('pheasant',    { 'a_c_pheasant_01' }, 'Faisão-de-coleira', 'Ring-necked Pheasant', 'Phasianus colchicus', 'bird', { 'plains', 'farm' }, 'small', 2, 'animal_pheasant_ringneck.png')
A('pigeon',      { 'a_c_pigeon' }, 'Pombo-doméstico', 'Rock Pigeon', 'Columba livia', 'bird', { 'town', 'farm' }, 'small', 1, 'animal_pigeon.png')
A('prairiechicken', { 'a_c_prairiechicken_01' }, 'Galo-da-pradaria', 'Greater Prairie Chicken', 'Tympanuchus cupido', 'bird', { 'plains' }, 'small', 2, 'animal_prairie_chicken.png')
A('quail',       { 'a_c_quail_01' }, 'Codorna-da-califórnia', 'California Quail', 'Callipepla californica', 'bird', { 'desert', 'plains' }, 'small', 1, 'animal_quail.png')
A('raven',       { 'a_c_raven_01' }, 'Corvo-comum', 'Common Raven', 'Corvus corax', 'bird', { 'mountain', 'desert' }, 'small', 1, 'animal_raven.png')
A('booby',       { 'a_c_redfootedbooby_01' }, 'Atobá-de-pés-vermelhos', 'Red-footed Booby', 'Sula sula', 'bird', { 'tropical', 'coast' }, 'medium', 3, 'animal_red_footed_booby.png')
A('robin',       { 'a_c_robin_01' }, 'Tordo-americano', 'American Robin', 'Turdus migratorius', 'bird', { 'forest', 'plains' }, 'small', 1, 'animal_robin.png')
A('spoonbill',   { 'a_c_roseatespoonbill_01' }, 'Colhereiro-rosado', 'Roseate Spoonbill', 'Platalea ajaja', 'bird', { 'swamp' }, 'medium', 2, 'animal_roseate_spoonbill.png')
A('seagull',     { 'a_c_seagull_01' }, 'Gaivota-prateada', 'Herring Gull', 'Larus argentatus', 'bird', { 'coast', 'town' }, 'small', 1, 'animal_seagull.png')
A('songbird',    { 'a_c_songbird_01' }, 'Sanhaço-escarlate', 'Scarlet Tanager', 'Piranga olivacea', 'bird', { 'forest' }, 'small', 2, 'animal_songbird_scarlet.png')
A('sparrow',     { 'a_c_sparrow_01' }, 'Pardal', 'House Sparrow', 'Passer domesticus', 'bird', { 'town', 'farm', 'plains' }, 'small', 1, 'animal_sparrow.png')
A('turkey',      { 'a_c_turkeywild_01', 'a_c_turkey_01', 'a_c_turkey_02' }, 'Peru-selvagem', 'Wild Turkey', 'Meleagris gallopavo', 'bird', { 'forest', 'plains' }, 'small', 1, 'animal_turkey_eastern.png')
A('vulture',     { 'a_c_vulture_01' }, 'Urubu-de-cabeça-vermelha', 'Turkey Vulture', 'Cathartes aura', 'bird', { 'desert', 'plains' }, 'medium', 1, 'animal_vulture_western.png')
A('woodpecker',  { 'a_c_woodpecker_01' }, 'Pica-pau-grande', 'Pileated Woodpecker', 'Dryocopus pileatus', 'bird', { 'forest' }, 'small', 2, 'animal_woodpecker_pileated.png')
A('woodpecker_red', { 'a_c_woodpecker_02' }, 'Pica-pau-de-barriga-vermelha', 'Red-bellied Woodpecker', 'Melanerpes carolinus', 'bird', { 'forest', 'swamp' }, 'small', 2, 'animal_woodpecker_redbellied.png')

-- ===================== DOMÉSTICOS / DOMESTIC =====================
A('bull',        { 'a_c_bull_01' }, 'Touro', 'Bull', 'Bos taurus', 'domestic', { 'farm' }, 'large', 1, 'animal_bull_angus.png')
A('cow',         { 'a_c_cow' }, 'Vaca', 'Cow', 'Bos taurus', 'domestic', { 'farm' }, 'large', 1, 'animal_cow.png')
A('ox',          { 'a_c_ox_01' }, 'Boi', 'Ox', 'Bos taurus', 'domestic', { 'farm' }, 'large', 1, 'animal_ox_angus.png')
A('pig',         { 'a_c_pig_01' }, 'Porco', 'Pig', 'Sus domesticus', 'domestic', { 'farm' }, 'medium', 1, 'animal_pig_berkshire.png')
A('sheep',       { 'a_c_sheep_01' }, 'Ovelha', 'Sheep', 'Ovis aries', 'domestic', { 'farm' }, 'medium', 1, 'animal_sheep.png')
A('goat',        { 'a_c_goat_01' }, 'Cabra', 'Goat', 'Capra hircus', 'domestic', { 'farm', 'mountain' }, 'medium', 1, 'animal_goat.png')
A('chicken',     { 'a_c_chicken_01' }, 'Galinha', 'Chicken', 'Gallus gallus domesticus', 'domestic', { 'farm', 'town' }, 'small', 1, 'animal_chicken_leghorn.png')
A('rooster',     { 'a_c_rooster_01' }, 'Galo', 'Rooster', 'Gallus gallus domesticus', 'domestic', { 'farm', 'town' }, 'small', 1, 'animal_rooster.png')
A('donkey',      { 'a_c_donkey_01' }, 'Burro', 'Donkey', 'Equus asinus', 'domestic', { 'farm', 'town' }, 'large', 1, 'animal_donkey.png')
A('mule',        { 'a_c_horsemule_01', 'a_c_horsemulepainted_01' }, 'Mula', 'Mule', 'Equus asinus × caballus', 'domestic', { 'farm', 'town' }, 'large', 1, 'animal_mule.png')
A('cat',         { 'a_c_cat_01' }, 'Gato', 'Cat', 'Felis catus', 'domestic', { 'town', 'farm' }, 'small', 1, 'animal_cat.png')
A('dog',         { 'a_c_dogamericanfoxhound_01', 'a_c_dogaustraliansheperd_01', 'a_c_dogbluetickcoonhound_01', 'a_c_dogcatahoulacur_01',
                   'a_c_dogchesbayretriever_01', 'a_c_dogcollie_01', 'a_c_doghobo_01', 'a_c_doghound_01', 'a_c_doghusky_01', 'a_c_doglab_01',
                   'a_c_doglion_01', 'a_c_dogpoodle_01', 'a_c_dogrufus_01', 'a_c_dogstreet_01' },
                 'Cão', 'Dog', 'Canis lupus familiaris', 'domestic', { 'town', 'farm' }, 'medium', 1, 'animal_dog_collie.png')
