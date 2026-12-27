---------------------------------------------------------------------------
-- Garden Fauna · LENDÁRIOS / LEGENDARY
-- model  = modelo do animal | outfit = variação (pelagem) do modelo
--          >> confira as pelagens no jogo com /gardenlendario <id> (admin) e ajuste aqui
-- area   = onde ele pode aparecer (centro + raio) | cond = condição (hora / clima)
-- Eles só nascem perto do jogador que está na área, com a condição certa e com sorte.
-- Página rasgada (pista) e feromônio aumentam muito a chance.
---------------------------------------------------------------------------
GNAT_LEGENDARY = {}

local NIGHT  = { hours = { 21, 5 } }
local MIST   = { weather = { 'fog', 'misty', 'overcastdark', 'overcast' } }
local DUSK   = { hours = { 17, 21 } }
local VAR = {
    { pt = 'Sombrio', en = 'Shadow',  cond = NIGHT },
    { pt = 'Pálido',  en = 'Pale',    cond = MIST },
    { pt = 'Rubro',   en = 'Crimson', cond = DUSK },
}

local function L(base, model, pt, en, latin, region, areas, img, ptFem)
    for i = 1, 3 do
        local v = VAR[i]
        local adj = ptFem and (v.pt:gsub('o$', 'a')) or v.pt
        GNAT_LEGENDARY[#GNAT_LEGENDARY + 1] = {
            id = ('leg_%s_%d'):format(base, i), base = base, model = model, outfit = i,
            name = { pt = ('%s %s'):format(pt, adj), en = ('%s %s'):format(v.en, en) },
            latin = latin, cat = 'legendary', size = 'legendary', rarity = 4,
            img = ('mp_animal_%s_legendary_%02d.png'):format(img, i),
            region = region[i], area = areas[i], radius = 450.0, cond = v.cond,
        }
    end
end

--  base         modelo                pt              en            latin                    regiões                                              centros
L('bear',      'mp_a_c_bear_01',      'Urso',         'Bear',       'Ursus arctos',          { 'grizzlies_west', 'roanoke', 'big_valley' },        { vec3(-1700.0, 1600.0, 0), vec3(2500.0, 1500.0, 0), vec3(-1500.0, 300.0, 0) }, 'bear')
L('alligator', 'mp_a_c_alligator_01', 'Jacaré',       'Alligator',  'Alligator mississippiensis', { 'bayou_nwa', 'bluewater_marsh', 'bayou_nwa' }, { vec3(2200.0, -800.0, 0), vec3(1900.0, -200.0, 0), vec3(2300.0, -400.0, 0) }, 'alligator')
L('beaver',    'mp_a_c_beaver_01',    'Castor',       'Beaver',     'Castor canadensis',     { 'big_valley', 'roanoke', 'cumberland' },            { vec3(-1900.0, 0.0, 0), vec3(2400.0, 900.0, 0), vec3(800.0, 900.0, 0) }, 'beaver')
L('bison',     'mp_a_c_buffalo_01',   'Bisão',        'Bison',      'Bison bison',           { 'great_plains', 'hennigans', 'heartlands' },        { vec3(-900.0, -1600.0, 0), vec3(-2500.0, -2700.0, 0), vec3(600.0, 500.0, 0) }, 'bison')
L('boar',      'mp_a_c_boar_01',      'Javali',       'Boar',       'Sus scrofa',            { 'bayou_nwa', 'bluewater_marsh', 'scarlett_meadows' }, { vec3(2400.0, -900.0, 0), vec3(1800.0, 100.0, 0), vec3(1000.0, -900.0, 0) }, 'boar')
L('buck',      'mp_a_c_buck_01',      'Cervo',        'Buck',       'Odocoileus virginianus', { 'big_valley', 'heartlands', 'roanoke' },           { vec3(-1600.0, -100.0, 0), vec3(300.0, 300.0, 0), vec3(2700.0, 1100.0, 0) }, 'buck')
L('cougar',    'mp_a_c_cougar_01',    'Puma',         'Cougar',     'Puma concolor',         { 'gaptooth', 'cholla', 'grizzlies_east' },           { vec3(-5400.0, -2600.0, 0), vec3(-3300.0, -2300.0, 0), vec3(1100.0, 1700.0, 0) }, 'cougar')
L('coyote',    'mp_a_c_coyote_01',    'Coiote',       'Coyote',     'Canis latrans',         { 'cholla', 'rio_bravo', 'hennigans' },               { vec3(-3700.0, -2600.0, 0), vec3(-4400.0, -3100.0, 0), vec3(-2300.0, -2500.0, 0) }, 'coyote')
L('elk',       'mp_a_c_elk_01',       'Uapiti',       'Elk',        'Cervus canadensis',     { 'grizzlies_west', 'grizzlies_east', 'cumberland' }, { vec3(-1300.0, 1900.0, 0), vec3(700.0, 1900.0, 0), vec3(500.0, 1200.0, 0) }, 'elk')
L('fox',       'mp_a_c_fox_01',       'Raposa',       'Fox',        'Vulpes vulpes',         { 'big_valley', 'tall_trees', 'roanoke' },            { vec3(-1800.0, 200.0, 0), vec3(-2300.0, -1500.0, 0), vec3(2700.0, 1400.0, 0) }, 'fox', true)
L('moose',     'mp_a_c_moose_01',     'Alce',         'Moose',      'Alces alces',           { 'grizzlies_east', 'roanoke', 'grizzlies_west' },    { vec3(1000.0, 2000.0, 0), vec3(2800.0, 1600.0, 0), vec3(-1700.0, 1900.0, 0) }, 'moose')
L('panther',   'mp_a_c_panther_01',   'Pantera',      'Panther',    'Puma concolor coryi',   { 'bayou_nwa', 'bayou_nwa', 'scarlett_meadows' },     { vec3(2000.0, -900.0, 0), vec3(2300.0, -600.0, 0), vec3(1300.0, -1200.0, 0) }, 'panther', true)
L('ram',       'mp_a_c_bighornram_01','Carneiro',     'Ram',        'Ovis canadensis',       { 'grizzlies_west', 'gaptooth', 'grizzlies_east' },   { vec3(-1400.0, 2100.0, 0), vec3(-5700.0, -2900.0, 0), vec3(900.0, 2100.0, 0) }, 'ram')
L('wolf',      'mp_a_c_wolf_01',      'Lobo',         'Wolf',       'Canis lupus',           { 'grizzlies_west', 'grizzlies_east', 'cumberland' }, { vec3(-1200.0, 1600.0, 0), vec3(1200.0, 1900.0, 0), vec3(400.0, 1300.0, 0) }, 'wolf')

-- Lendários únicos (modelos próprios do jogo)
GNAT_LEGENDARY[#GNAT_LEGENDARY + 1] = {
    id = 'leg_giant_boar', base = 'boar', model = 'a_c_boarlegendary_01', outfit = nil,
    name = { pt = 'Javali Gigante', en = 'Giant Boar' }, latin = 'Sus scrofa', cat = 'legendary', size = 'legendary', rarity = 4,
    img = 'animal_legendary_boar.png', region = 'bluewater_marsh', area = vec3(2100.0, -100.0, 0), radius = 500.0, cond = nil,
}
GNAT_LEGENDARY[#GNAT_LEGENDARY + 1] = {
    id = 'leg_tatanka', base = 'bison', model = 'a_c_buffalo_tatanka_01', outfit = nil,
    name = { pt = 'Bisão Tatanka', en = 'Tatanka Bison' }, latin = 'Bison bison', cat = 'legendary', size = 'legendary', rarity = 4,
    img = 'animal_legendary_buffalo_takanta.png', region = 'great_plains', area = vec3(-1100.0, -1700.0, 0), radius = 500.0,
    cond = { weather = { 'rain', 'drizzle', 'shower', 'thunderstorm', 'thunder' } },
}
