---------------------------------------------------------------------------
-- Garden Fauna · COLEÇÕES / COLLECTIONS (selos de cera)
-- Registrar todas as espécies da coleção (qualquer marca) = selo de cera + recompensa.
-- Completar TODAS as marcas de todas as espécies = selo de MESTRE (dourado) + recompensa extra.
-- reward / master = { xp = , points = , item = 'nome_do_item', amount = }
---------------------------------------------------------------------------
GNAT_COLLECTIONS = {
    -- ===================== ANIMAIS =====================
    { id = 'swamp', kind = 'animal', color = '#3f6b4f', icon = 'P', name = { pt = 'Criaturas dos Pântanos', en = 'Swamp Creatures' },
      items = { 'alligator', 'muskrat', 'panther', 'turtle_snap', 'bullfrog', 'ferdelance', 'watersnake', 'egret', 'heron', 'spoonbill', 'parakeet', 'cormorant' },
      reward = { xp = 600, points = 150 }, master = { xp = 1500, points = 400 } },
    { id = 'forest', kind = 'animal', color = '#4d5d2b', icon = 'F', name = { pt = 'Habitantes da Floresta', en = 'Forest Dwellers' },
      items = { 'bear_black', 'beaver', 'buck', 'deer', 'fox', 'opossum', 'raccoon', 'squirrel', 'chipmunk', 'skunk', 'owl', 'woodpecker', 'bluejay', 'cardinal' },
      reward = { xp = 600, points = 150 }, master = { xp = 1500, points = 400 } },
    { id = 'plains', kind = 'animal', color = '#9a7b32', icon = 'C', name = { pt = 'Senhores das Campinas', en = 'Lords of the Plains' },
      items = { 'bison', 'pronghorn', 'rabbit', 'badger', 'coyote', 'prairiechicken', 'pheasant', 'hawk', 'goose', 'crow' },
      reward = { xp = 500, points = 120 }, master = { xp = 1300, points = 350 } },
    { id = 'mountain', kind = 'animal', color = '#5b6a7a', icon = 'M', name = { pt = 'Gigantes das Montanhas', en = 'Mountain Giants' },
      items = { 'bear', 'elk', 'moose', 'wolf', 'bighorn', 'cougar', 'eagle', 'loon', 'raven' },
      reward = { xp = 700, points = 180 }, master = { xp = 1800, points = 450 } },
    { id = 'desert', kind = 'animal', color = '#a8562c', icon = 'D', name = { pt = 'Sobreviventes do Deserto', en = 'Desert Survivors' },
      items = { 'armadillo', 'javelina', 'gila', 'iguana_desert', 'blacktail', 'quail', 'vulture', 'condor' },
      reward = { xp = 600, points = 150 }, master = { xp = 1500, points = 400 } },
    { id = 'farm', kind = 'animal', color = '#7a4b2a', icon = 'R', name = { pt = 'Vida no Rancho', en = 'Ranch Life' },
      items = { 'bull', 'cow', 'ox', 'pig', 'sheep', 'goat', 'chicken', 'rooster', 'donkey', 'mule', 'cat', 'dog' },
      reward = { xp = 300, points = 80 }, master = { xp = 800, points = 200 } },
    { id = 'raptors', kind = 'animal', color = '#6d2f2f', icon = 'A', name = { pt = 'Aves de Rapina', en = 'Birds of Prey' },
      items = { 'eagle', 'hawk', 'owl', 'condor', 'vulture' },
      reward = { xp = 400, points = 100 }, master = { xp = 1000, points = 250 } },
    { id = 'songbirds', kind = 'animal', color = '#2f5d7a', icon = 'S', name = { pt = 'Aves Canoras', en = 'Songbirds' },
      items = { 'bluejay', 'cardinal', 'robin', 'oriole', 'songbird', 'sparrow', 'waxwing' },
      reward = { xp = 400, points = 100 }, master = { xp = 1000, points = 250 } },
    { id = 'reptiles', kind = 'animal', color = '#55602f', icon = 'E', name = { pt = 'Escamas e Venenos', en = 'Scales & Venom' },
      items = { 'rattlesnake', 'blacktail', 'ferdelance', 'redboa', 'watersnake', 'gila', 'iguana', 'iguana_desert', 'turtle_snap' },
      reward = { xp = 500, points = 130 }, master = { xp = 1300, points = 350 } },
    { id = 'tropical', kind = 'animal', color = '#1f6d6a', icon = 'G', name = { pt = 'Expedição a Guarma', en = 'Guarma Expedition' },
      items = { 'macaw', 'booby', 'redboa', 'iguana', 'turtle_sea', 'shark_hammer', 'shark_tiger' },
      reward = { xp = 800, points = 200 }, master = { xp = 2000, points = 500 } },


    -- ===================== LENDÁRIOS =====================
    { id = 'legend_shadow', kind = 'legend', color = '#2a2a3a', icon = 'I', name = { pt = 'Lendas Sombrias', en = 'Shadow Legends' },
      items = 'legend:1', reward = { xp = 3000, points = 800 }, master = { xp = 6000, points = 1500 } },
    { id = 'legend_pale', kind = 'legend', color = '#7a8a8a', icon = 'II', name = { pt = 'Lendas Pálidas', en = 'Pale Legends' },
      items = 'legend:2', reward = { xp = 3000, points = 800 }, master = { xp = 6000, points = 1500 } },
    { id = 'legend_crimson', kind = 'legend', color = '#7a1f1f', icon = 'III', name = { pt = 'Lendas Rubras', en = 'Crimson Legends' },
      items = 'legend:3', reward = { xp = 3000, points = 800 }, master = { xp = 6000, points = 1500 } },
    { id = 'legend_unique', kind = 'legend', color = '#b08a3e', icon = 'U', name = { pt = 'Lendas Únicas', en = 'Unique Legends' },
      items = { 'leg_giant_boar', 'leg_tatanka' }, reward = { xp = 1500, points = 400 }, master = { xp = 3000, points = 800 } },
}

-- 'legend:N' = todos os lendários daquela variação (1 Sombrio, 2 Pálido, 3 Rubro)
for _, c in ipairs(GNAT_COLLECTIONS) do
    if type(c.items) == 'string' then
        local n = c.items:match('legend:(%d)')
        local list = {}
        for _, l in ipairs(GNAT_LEGENDARY) do
            if l.id:match('_' .. n .. '$') then list[#list + 1] = l.id end
        end
        c.items = list
    end
end

-- ===================== PEIXES / CAVALOS (Garden Fauna 1.1) =====================
local extra = {
    { id = 'fish_lake', kind = 'fish', color = '#2f6f8a', icon = 'L', name = { pt = 'Peixes de Lago', en = 'Lake Fish' },
      items = { 'fish_bluegill', 'fish_perch', 'fish_largemouth', 'fish_pike', 'fish_sturgeon' },
      reward = { xp = 500, points = 120 }, master = { xp = 1300, points = 320 } },
    { id = 'fish_river', kind = 'fish', color = '#3a7f74', icon = 'R', name = { pt = 'Peixes de Rio', en = 'River Fish' },
      items = { 'fish_redfinpickerel', 'fish_rockbass', 'fish_smallmouth', 'fish_trout', 'fish_salmon', 'fish_muskie' },
      reward = { xp = 550, points = 140 }, master = { xp = 1400, points = 350 } },
    { id = 'fish_swamp', kind = 'fish', color = '#4f5d2f', icon = 'B', name = { pt = 'Peixes do Pântano', en = 'Swamp Fish' },
      items = { 'fish_bullhead', 'fish_chainpickerel', 'fish_channelcat', 'fish_gar', 'crawfish' },
      reward = { xp = 500, points = 120 }, master = { xp = 1300, points = 320 } },
    { id = 'fish_giants', kind = 'fish', color = '#1d5f7a', icon = 'T', name = { pt = 'Gigantes das Águas', en = 'Giants of the Water' },
      items = { 'fish_sturgeon', 'fish_muskie', 'fish_pike', 'fish_gar', 'fish_channelcat' },
      reward = { xp = 800, points = 200 }, master = { xp = 2000, points = 500 } },
    { id = 'horse_draft', kind = 'horse', color = '#6b4a2b', icon = 'D', name = { pt = 'Cavalos de Tração', en = 'Draft Horses' },
      items = { 'horse_shire', 'horse_suffolk', 'horse_belgian', 'horse_dutch', 'horse_gypsy' },
      reward = { xp = 500, points = 120 }, master = { xp = 1300, points = 320 } },
    { id = 'horse_war', kind = 'horse', color = '#5a2f2f', icon = 'W', name = { pt = 'Cavalos de Guerra', en = 'War Horses' },
      items = { 'horse_ardennes', 'horse_andalusian', 'horse_hungarian', 'horse_kladruber', 'horse_turkoman' },
      reward = { xp = 600, points = 150 }, master = { xp = 1500, points = 380 } },
    { id = 'horse_race', kind = 'horse', color = '#8a6a2a', icon = 'C', name = { pt = 'Cavalos de Corrida', en = 'Race Horses' },
      items = { 'horse_arabian', 'horse_thoroughbred', 'horse_mft', 'horse_standardbred', 'horse_norfolk', 'horse_breton' },
      reward = { xp = 700, points = 180 }, master = { xp = 1800, points = 450 } },
    { id = 'horse_riding', kind = 'horse', color = '#3f5a6e', icon = 'M', name = { pt = 'Cavalos de Montaria', en = 'Riding Horses' },
      items = { 'horse_morgan', 'horse_kentucky', 'horse_tennessee', 'horse_nokota' },
      reward = { xp = 400, points = 100 }, master = { xp = 1000, points = 250 } },
    { id = 'horse_work', kind = 'horse', color = '#7a5230', icon = 'T', name = { pt = 'Cavalos de Trabalho', en = 'Work Horses' },
      items = { 'horse_paint', 'horse_appaloosa', 'horse_mustang', 'horse_criollo' },
      reward = { xp = 500, points = 120 }, master = { xp = 1300, points = 320 } },
}
for _, c in ipairs(extra) do GNAT_COLLECTIONS[#GNAT_COLLECTIONS + 1] = c end
