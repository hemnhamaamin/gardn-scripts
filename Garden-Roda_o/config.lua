Config = {}

-- Idioma / Language: 'pt' ou 'en'
Config.Language = 'pt'

-- Tecla da roda: a mesma da roda nativa (TAB). Segurar abre, soltar escolhe.
Config.Key = 0xAC4BD4F1          -- INPUT_OPEN_WHEEL_MENU (TAB)
Config.KeyLabel = 'TAB'
Config.KeyMapping = 'TAB'        -- tecla padrão do mapeamento (o jogador pode trocar nas Configurações)
Config.Debug = false

-- Mostrar também as armas que estão só na bolsa (ainda não equipadas).
-- Escolher uma delas equipa pelo inventário (mesmo que usar o item).
Config.ShowSatchelWeapons = true

-- Tipos de item do rsg-core que entram na roda
Config.ItemTypes = { weapon = true, weapon_thrown = true, equipment = true }   -- armas de fogo, arremesso/machados, armas brancas e ferramentas

-- Arremessáveis (machado, faca de arremesso, bolas, dinamite...): o item some da bolsa ao usar e vira "munição" no corpo.
-- A roda mostra estes também quando o personagem tem a munição no corpo (ex.: pegou o machado do chão de volta).
-- nome do item = tipo de munição (igual ao Config.ThrowableWeaponAmmoTypes do rsg-weapons)
Config.Thrown = {
    weapon_thrown_throwing_knives = 'AMMO_THROWING_KNIVES', weapon_thrown_tomahawk = 'AMMO_TOMAHAWK',
    weapon_thrown_tomahawk_ancient = 'AMMO_TOMAHAWK_ANCIENT', weapon_thrown_bolas = 'AMMO_BOLAS',
    weapon_thrown_bolas_hawkmoth = 'AMMO_BOLAS_HAWKMOTH', weapon_thrown_bolas_ironspiked = 'AMMO_BOLAS_IRONSPIKED',
    weapon_thrown_bolas_intertwined = 'AMMO_BOLAS_INTERTWINED', weapon_thrown_dynamite = 'AMMO_DYNAMITE',
    weapon_thrown_molotov = 'AMMO_MOLOTOV', weapon_thrown_poisonbottle = 'AMMO_POISONBOTTLE',
}

-- 29/11 · MUNIÇÕES: arma com mais de um tipo de munição no corpo (Varmint normal/tranquilizante, flechas, expressa...)
--   Passe o mouse na arma com a roda aberta e aperte R para trocar a munição. Soltar o TAB nela já puxa com a munição escolhida.
--   pat = começo do nome da arma · list = tipos de munição (iguais ao rsg-ammo), na ordem da troca
Config.AmmoKey = 'R'
Config.Ammo = {
    { pat = '^weapon_rifle_varmint',  list = { 'AMMO_22', 'AMMO_22_TRANQUILIZER' } },
    { pat = '^weapon_rifle_elephant', list = { 'AMMO_RIFLE_ELEPHANT' } },
    { pat = '^weapon_bow',            list = { 'AMMO_ARROW', 'AMMO_ARROW_IMPROVED', 'AMMO_ARROW_SMALL_GAME', 'AMMO_ARROW_FIRE', 'AMMO_ARROW_POISON', 'AMMO_ARROW_DYNAMITE',
                                               'AMMO_ARROW_CONFUSION', 'AMMO_ARROW_DISORIENT', 'AMMO_ARROW_TRACKING', 'AMMO_ARROW_TRAIL', 'AMMO_ARROW_WOUND' } },
    { pat = '^weapon_revolver',       list = { 'AMMO_REVOLVER', 'AMMO_REVOLVER_HIGH_VELOCITY', 'AMMO_REVOLVER_SPLIT_POINT', 'AMMO_REVOLVER_EXPRESS', 'AMMO_REVOLVER_EXPRESS_EXPLOSIVE' } },
    { pat = '^weapon_pistol',         list = { 'AMMO_PISTOL', 'AMMO_PISTOL_HIGH_VELOCITY', 'AMMO_PISTOL_SPLIT_POINT', 'AMMO_PISTOL_EXPRESS', 'AMMO_PISTOL_EXPRESS_EXPLOSIVE' } },
    { pat = '^weapon_repeater',       list = { 'AMMO_REPEATER', 'AMMO_REPEATER_HIGH_VELOCITY', 'AMMO_REPEATER_SPLIT_POINT', 'AMMO_REPEATER_EXPRESS', 'AMMO_REPEATER_EXPRESS_EXPLOSIVE' } },
    { pat = '^weapon_rifle',          list = { 'AMMO_RIFLE', 'AMMO_RIFLE_HIGH_VELOCITY', 'AMMO_RIFLE_SPLIT_POINT', 'AMMO_RIFLE_EXPRESS', 'AMMO_RIFLE_EXPRESS_EXPLOSIVE' } },
    { pat = '^weapon_sniperrifle',    list = { 'AMMO_RIFLE', 'AMMO_RIFLE_HIGH_VELOCITY', 'AMMO_RIFLE_SPLIT_POINT', 'AMMO_RIFLE_EXPRESS', 'AMMO_RIFLE_EXPRESS_EXPLOSIVE' } },
    { pat = '^weapon_shotgun',        list = { 'AMMO_SHOTGUN', 'AMMO_SHOTGUN_SLUG', 'AMMO_SHOTGUN_BUCKSHOT_INCENDIARY', 'AMMO_SHOTGUN_SLUG_EXPLOSIVE' } },
}
-- nome curto de cada munição na roda { pt, en }
Config.AmmoLabels = {
    AMMO_22 = { 'Normal', 'Regular' }, AMMO_22_TRANQUILIZER = { 'Tranquilizante', 'Tranquilizer' }, AMMO_RIFLE_ELEPHANT = { 'Elefante', 'Elephant' },
    AMMO_ARROW = { 'Comum', 'Regular' }, AMMO_ARROW_IMPROVED = { 'Melhorada', 'Improved' }, AMMO_ARROW_SMALL_GAME = { 'Caça pequena', 'Small game' },
    AMMO_ARROW_FIRE = { 'Fogo', 'Fire' }, AMMO_ARROW_POISON = { 'Veneno', 'Poison' }, AMMO_ARROW_DYNAMITE = { 'Dinamite', 'Dynamite' },
    AMMO_ARROW_CONFUSION = { 'Confusão', 'Confusion' }, AMMO_ARROW_DISORIENT = { 'Desorientar', 'Disorient' }, AMMO_ARROW_TRACKING = { 'Rastreio', 'Tracking' },
    AMMO_ARROW_TRAIL = { 'Rastro', 'Trail' }, AMMO_ARROW_WOUND = { 'Ferimento', 'Wound' },
}
Config.AmmoKinds = {   -- sufixo do tipo (revólver, pistola, repetição, rifle, escopeta)
    [''] = { 'Normal', 'Regular' }, _HIGH_VELOCITY = { 'Alta velocidade', 'High velocity' }, _SPLIT_POINT = { 'Ponta dividida', 'Split point' },
    _EXPRESS = { 'Expressa', 'Express' }, _EXPRESS_EXPLOSIVE = { 'Explosiva', 'Explosive' },
    _SLUG = { 'Bala única', 'Slug' }, _BUCKSHOT_INCENDIARY = { 'Incendiária', 'Incendiary' }, _SLUG_EXPLOSIVE = { 'Bala explosiva', 'Explosive slug' },
}

-- Aba "Itens" (igual à roda nativa): itens usáveis da bolsa (comida, bebida, remédio, kits...)
Config.ItemsTab = true
-- Itens que nunca aparecem na aba Itens (nomes do rsg-core)
Config.ItemExclude = { dollar = true, cent = true, blood_dollar = true, blood_cent = true }

-- Máximo de espaços na roda (além do centro)
Config.MaxSlots = 12

-- Recurso do inventário (para as imagens dos itens)
Config.InventoryResource = 'rsg-inventory'

Config.Text = {
    pt = { title = 'Armas', hands = 'Guardar no corpo', handsSub = 'coldre, cinto e costas', holster = 'Guardar na bolsa', holsterSub = 'tira do corpo e volta para a bolsa',
        equipped = 'equipada', satchel = 'na bolsa', help = 'Solte em cima para escolher · solte no meio guarda no corpo', empty = 'Nenhuma arma',
        tabWeapons = 'Armas', tabItems = 'Itens', items = 'Itens', emptyItems = 'Nenhum item usável', switch = 'Q / E ou roda do mouse troca a aba',
        ammo = 'Munição', ammoKey = 'troca a munição' },
    en = { title = 'Weapons', hands = 'Holster on body', handsSub = 'holster, belt and back', holster = 'Back to satchel', holsterSub = 'takes it off and puts it in the satchel',
        equipped = 'equipped', satchel = 'in satchel', help = 'Release on one to pick · release in the middle to holster', empty = 'No weapons',
        tabWeapons = 'Weapons', tabItems = 'Items', items = 'Items', emptyItems = 'No usable items', switch = 'Q / E or mouse wheel switches tab',
        ammo = 'Ammo', ammoKey = 'switches ammo' },
}
