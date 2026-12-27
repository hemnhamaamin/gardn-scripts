---------------------------------------------------------------------------
-- Garden Fauna · REGIÕES / REGIONS
-- O script descobre a região pelo distrito do jogo (GetMapZoneAtCoords).
-- Se o distrito não bater com nenhum nome abaixo, usa o centro mais próximo.
-- Use /gardenregiao no jogo (admin) pra ver o distrito onde você está.
---------------------------------------------------------------------------
GNAT_REGIONS = {
    { id = 'bayou_nwa',        name = 'Bayou Nwa',          center = vec2(2100.0, -700.0),   habitats = { 'swamp' },                     districts = { 'BAYOU_NWA' } },
    { id = 'bluewater_marsh',  name = 'Bluewater Marsh',    center = vec2(2000.0, -100.0),   habitats = { 'swamp', 'forest' },           districts = { 'BLUEWATER_MARSH' } },
    { id = 'scarlett_meadows', name = 'Scarlett Meadows',   center = vec2(1200.0, -1000.0),  habitats = { 'plains', 'farm', 'swamp' },   districts = { 'SCARLETT_MEADOWS' } },
    { id = 'heartlands',       name = 'Heartlands',         center = vec2(500.0, 400.0),     habitats = { 'plains', 'farm' },            districts = { 'HEARTLANDS', 'THE_HEARTLANDS' } },
    { id = 'big_valley',       name = 'Big Valley',         center = vec2(-1700.0, 100.0),   habitats = { 'forest', 'mountain' },        districts = { 'BIG_VALLEY' } },
    { id = 'great_plains',     name = 'Great Plains',       center = vec2(-1000.0, -1500.0), habitats = { 'plains', 'farm' },            districts = { 'GREAT_PLAINS' } },
    { id = 'tall_trees',       name = 'Tall Trees',         center = vec2(-2200.0, -1400.0), habitats = { 'forest' },                    districts = { 'TALL_TREES' } },
    { id = 'cumberland',       name = 'Cumberland Forest',  center = vec2(600.0, 1100.0),    habitats = { 'forest', 'mountain' },        districts = { 'CUMBERLAND_FOREST', 'CUMBERLAND' } },
    { id = 'roanoke',          name = 'Roanoke Ridge',      center = vec2(2600.0, 1300.0),   habitats = { 'forest', 'swamp' },           districts = { 'ROANOKE_RIDGE', 'ROANOKE' } },
    { id = 'grizzlies_west',   name = 'Grizzlies West',     center = vec2(-1500.0, 1700.0),  habitats = { 'mountain', 'forest' },        districts = { 'GRIZZLIES_WEST' } },
    { id = 'grizzlies_east',   name = 'Grizzlies East',     center = vec2(900.0, 1800.0),    habitats = { 'mountain', 'forest' },        districts = { 'GRIZZLIES_EAST' } },
    { id = 'hennigans',        name = "Hennigan's Stead",   center = vec2(-2400.0, -2600.0), habitats = { 'plains', 'desert', 'farm' },  districts = { 'HENNIGANS_STEAD', 'HENNIGAN_STEAD' } },
    { id = 'cholla',           name = 'Cholla Springs',     center = vec2(-3500.0, -2400.0), habitats = { 'desert' },                    districts = { 'CHOLLA_SPRINGS' } },
    { id = 'rio_bravo',        name = 'Rio Bravo',          center = vec2(-4600.0, -3200.0), habitats = { 'desert' },                    districts = { 'RIO_BRAVO' } },
    { id = 'gaptooth',         name = 'Gaptooth Ridge',     center = vec2(-5600.0, -2800.0), habitats = { 'desert', 'mountain' },        districts = { 'GAPTOOTH_RIDGE' } },
    { id = 'guarma',           name = 'Guarma',             center = vec2(1300.0, -6900.0),  habitats = { 'tropical', 'coast', 'swamp' }, districts = { 'GUARMA', 'GUARMA_D' } },
}

-- Cidades: nenhuma planta nasce dentro desse raio, e conta como habitat 'town'
GNAT_TOWNS = {
    { name = 'Valentine',        coords = vec3(-281.0, 785.0, 119.0),   radius = 180.0 },
    { name = 'Saint Denis',      coords = vec3(2632.0, -1312.0, 52.0),  radius = 450.0 },
    { name = 'Rhodes',           coords = vec3(1301.0, -1300.0, 77.0),  radius = 180.0 },
    { name = 'Blackwater',       coords = vec3(-813.0, -1324.0, 43.0),  radius = 250.0 },
    { name = 'Strawberry',       coords = vec3(-1791.0, -434.0, 155.0), radius = 160.0 },
    { name = 'Annesburg',        coords = vec3(2930.0, 1349.0, 44.0),   radius = 200.0 },
    { name = 'Van Horn',         coords = vec3(2965.0, 538.0, 44.0),    radius = 150.0 },
    { name = 'Armadillo',        coords = vec3(-3666.0, -2603.0, -14.0), radius = 180.0 },
    { name = 'Tumbleweed',       coords = vec3(-5512.0, -2936.0, -2.0), radius = 180.0 },
    { name = 'Emerald Ranch',    coords = vec3(1420.0, 300.0, 89.0),    radius = 120.0 },
    { name = 'Lagras',           coords = vec3(2125.0, -580.0, 42.0),   radius = 100.0 },
    { name = 'Wapiti',           coords = vec3(450.0, 2230.0, 247.0),   radius = 120.0 },
    { name = 'Colter',           coords = vec3(-1350.0, 2420.0, 307.0), radius = 100.0 },
    { name = "MacFarlane's Ranch", coords = vec3(-2380.0, -2400.0, 61.0), radius = 120.0 },
    { name = 'Manzanita Post',   coords = vec3(-1960.0, -1630.0, 117.0), radius = 80.0 },
}
