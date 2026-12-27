---------------------------------------------------------------------------
-- Garden Fauna · CAVALOS / HORSES (catálogo por raça + pelagens vistas)
-- group = draft (tração) | war (guerra) | race (corrida) | riding (montaria) | work (trabalho)
-- marks = study (binóculo) · record (câmera) · ride (montar um da raça)
-- coats = { 'sufixo do modelo', 'Nome da pelagem' } -> modelo = a_c_horse_<raça>_<sufixo>
---------------------------------------------------------------------------
local function H(id, prefix, pt, en, group, rarity, coats)
    local models, list = {}, {}
    for i, c in ipairs(coats) do
        local m = ('a_c_horse_%s_%s'):format(prefix, c[1])
        models[i] = m
        list[i] = { model = m, name = c[2] }
    end
    GNAT_ANIMALS[#GNAT_ANIMALS + 1] = {
        id = id, models = models, name = { pt = pt, en = en }, latin = 'Equus ferus caballus', cat = 'horse', group = group,
        habitats = { 'plains', 'farm', 'town' }, size = 'large', rarity = rarity, img = 'animal_horse.png', sample = false,
        marks = { 'study', 'record', 'ride' }, coats = list, horse = true,
    }
end

-- TRAÇÃO
H('horse_shire', 'shire', 'Shire', 'Shire', 'draft', 1, { { 'darkbay', 'Dark Bay' }, { 'lightgrey', 'Light Grey' }, { 'ravenblack', 'Raven Black' } })
H('horse_suffolk', 'suffolkpunch', 'Suffolk Punch', 'Suffolk Punch', 'draft', 1, { { 'redchestnut', 'Red Chestnut' }, { 'sorrel', 'Sorrel' } })
H('horse_belgian', 'belgian', 'Belga de Tração', 'Belgian Draft', 'draft', 1, { { 'blondchestnut', 'Blond Chestnut' }, { 'mealychestnut', 'Mealy Chestnut' } })
H('horse_dutch', 'dutchwarmblood', 'Dutch Warmblood', 'Dutch Warmblood', 'draft', 1, { { 'chocolateroan', 'Chocolate Roan' }, { 'sealbrown', 'Seal Brown' }, { 'sootybuckskin', 'Sooty Buckskin' } })
H('horse_gypsy', 'gypsycob', 'Gypsy Cob', 'Gypsy Cob', 'draft', 2, { { 'palominoblagdon', 'Palomino Blagdon' }, { 'piebald', 'Piebald' }, { 'skewbald', 'Skewbald' }, { 'splashedbay', 'Splashed Bay' }, { 'splashedpiebald', 'Splashed Piebald' }, { 'whiteblagdon', 'White Blagdon' } })
-- GUERRA
H('horse_ardennes', 'ardennes', 'Ardenês', 'Ardennes', 'war', 2, { { 'bayroan', 'Bay Roan' }, { 'irongreyroan', 'Iron Grey Roan' }, { 'strawberryroan', 'Strawberry Roan' } })
H('horse_andalusian', 'andalusian', 'Andaluz', 'Andalusian', 'war', 2, { { 'darkbay', 'Dark Bay' }, { 'perlino', 'Perlino' }, { 'rosegray', 'Rose Gray Bay' } })
H('horse_hungarian', 'hungarianhalfbred', 'Meio-sangue Húngaro', 'Hungarian Half-bred', 'war', 2, { { 'darkdapplegrey', 'Dark Dapple Grey' }, { 'flaxenchestnut', 'Flaxen Chestnut' }, { 'liverchestnut', 'Liver Chestnut' }, { 'piebaldtobiano', 'Piebald Tobiano' } })
H('horse_kladruber', 'kladruber', 'Kladruber', 'Kladruber', 'war', 2, { { 'black', 'Black' }, { 'cremello', 'Cremello' }, { 'dapplerosegrey', 'Dapple Rose Grey' }, { 'grey', 'Grey' }, { 'silver', 'Silver' }, { 'white', 'White' } })
H('horse_turkoman', 'turkoman', 'Turcomano', 'Turkoman', 'war', 3, { { 'black', 'Black' }, { 'chestnut', 'Chestnut' }, { 'darkbay', 'Dark Bay' }, { 'gold', 'Gold' }, { 'grey', 'Grey' }, { 'perlino', 'Perlino' }, { 'silver', 'Silver' } })
-- CORRIDA
H('horse_arabian', 'arabian', 'Árabe', 'Arabian', 'race', 3, { { 'black', 'Black' }, { 'grey', 'Grey' }, { 'redchestnut', 'Red Chestnut' }, { 'rosegreybay', 'Rose Grey Bay' }, { 'warpedbrindle_pc', 'Warped Brindle' }, { 'white', 'White' }, { 'redchestnut_pc', 'Red Chestnut (PC)' } })
H('horse_thoroughbred', 'thoroughbred', 'Puro-sangue Inglês', 'Thoroughbred', 'race', 2, { { 'blackchestnut', 'Black Chestnut' }, { 'bloodbay', 'Blood Bay' }, { 'brindle', 'Brindle' }, { 'dapplegrey', 'Dapple Grey' }, { 'reversedappleblack', 'Reverse Dapple Black' } })
H('horse_mft', 'missourifoxtrotter', 'Missouri Fox Trotter', 'Missouri Fox Trotter', 'race', 3, { { 'amberchampagne', 'Amber Champagne' }, { 'blacktovero', 'Black Tovero' }, { 'blueroan', 'Blue Roan' }, { 'buckskinbrindle', 'Buckskin Brindle' }, { 'dapplegrey', 'Dapple Grey' }, { 'sablechampagne', 'Sable Champagne' }, { 'silverdapplepinto', 'Silver Dapple Pinto' } })
H('horse_standardbred', 'americanstandardbred', 'Standardbred Americano', 'American Standardbred', 'race', 1, { { 'black', 'Black' }, { 'buckskin', 'Buckskin' }, { 'lightbuckskin', 'Light Buckskin' }, { 'palominodapple', 'Palomino Dapple' }, { 'silvertailbuckskin', 'Silver Tail Buckskin' } })
H('horse_norfolk', 'norfolkroadster', 'Norfolk Roadster', 'Norfolk Roadster', 'race', 2, { { 'black', 'Black' }, { 'dappledbuckskin', 'Dappled Buckskin' }, { 'piebaldroan', 'Piebald Roan' }, { 'rosegrey', 'Rose Grey' }, { 'speckledgrey', 'Speckled Grey' }, { 'spottedtricolor', 'Spotted Tricolor' } })
H('horse_breton', 'breton', 'Bretão', 'Breton', 'race', 2, { { 'grullodun', 'Grullo Dun' }, { 'mealydapplebay', 'Mealy Dapple Bay' }, { 'redroan', 'Red Roan' }, { 'sealbrown', 'Seal Brown' }, { 'sorrel', 'Sorrel' }, { 'steelgrey', 'Steel Grey' } })
-- MONTARIA
H('horse_morgan', 'morgan', 'Morgan', 'Morgan', 'riding', 1, { { 'bay', 'Bay' }, { 'bayroan', 'Bay Roan' }, { 'flaxenchestnut', 'Flaxen Chestnut' }, { 'liverchestnut_pc', 'Liver Chestnut' }, { 'palomino', 'Palomino' } })
H('horse_kentucky', 'kentuckysaddle', 'Kentucky Saddler', 'Kentucky Saddler', 'riding', 1, { { 'black', 'Black' }, { 'buttermilkbuckskin_pc', 'Buttermilk Buckskin' }, { 'chestnutpinto', 'Chestnut Pinto' }, { 'grey', 'Grey' }, { 'silverbay', 'Silver Bay' } })
H('horse_tennessee', 'tennesseewalker', 'Tennessee Walker', 'Tennessee Walker', 'riding', 1, { { 'blackrabicano', 'Black Rabicano' }, { 'chestnut', 'Chestnut' }, { 'dapplebay', 'Dapple Bay' }, { 'flaxenroan', 'Flaxen Roan' }, { 'goldpalomino_pc', 'Gold Palomino' }, { 'mahoganybay', 'Mahogany Bay' }, { 'redroan', 'Red Roan' } })
H('horse_nokota', 'nokota', 'Nokota', 'Nokota', 'riding', 2, { { 'blueroan', 'Blue Roan' }, { 'reversedappleroan', 'Reverse Dapple Roan' }, { 'whiteroan', 'White Roan' } })
-- TRABALHO
H('horse_paint', 'americanpaint', 'Paint Americano', 'American Paint', 'work', 2, { { 'greyovero', 'Grey Overo' }, { 'overo', 'Overo' }, { 'splashedwhite', 'Splashed White' }, { 'tobiano', 'Tobiano' } })
H('horse_appaloosa', 'appaloosa', 'Appaloosa', 'Appaloosa', 'work', 2, { { 'blacksnowflake', 'Black Snowflake' }, { 'blanket', 'Blanket' }, { 'brownleopard', 'Brown Leopard' }, { 'fewspotted_pc', 'Few-Spotted' }, { 'leopard', 'Leopard' }, { 'leopardblanket', 'Leopard Blanket' } })
H('horse_mustang', 'mustang', 'Mustang', 'Mustang', 'work', 2, { { 'blackovero', 'Black Overo' }, { 'buckskin', 'Buckskin' }, { 'chestnuttovero', 'Chestnut Tovero' }, { 'goldendun', 'Golden Dun' }, { 'grullodun', 'Grullo Dun' }, { 'reddunovero', 'Red Dun Overo' }, { 'tigerstripedbay', 'Tiger Striped Bay' }, { 'wildbay', 'Wild Bay' } })
H('horse_criollo', 'criollo', 'Crioulo', 'Criollo', 'work', 2, { { 'baybrindle', 'Bay Brindle' }, { 'bayframeovero', 'Bay Frame Overo' }, { 'blueroanovero', 'Blue Roan Overo' }, { 'dun', 'Dun' }, { 'marblesabino', 'Marble Sabino' }, { 'sorrelovero', 'Sorrel Overo' } })
