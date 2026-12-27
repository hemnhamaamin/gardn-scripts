---------------------------------------------------------------------------
-- Garden Fauna · índices e utilitários compartilhados
---------------------------------------------------------------------------
GNAT_ANIMAL_BY_ID, GNAT_LEGEND_BY_ID = {}, {}
GNAT_MODEL_TO_ANIMAL = {}     -- [hash do modelo] = id da espécie
GNAT_HORSE_COAT = {}          -- [hash do modelo] = índice da pelagem na raça
GNAT_FISH_TROPHY = {}         -- [hash do modelo] = true (tamanho troféu)
GNAT_COLLECTION_BY_ID = {}
GNAT_REGION_BY_ID = {}

-- AVES: não dá amostra de sangue -> pena (depenar a ave caída) e prensar a pena no livro
local FEATHER_IMG = {
    crow = 'provision_crow_feather.png', raven = 'provision_raven_feather.png', hawk = 'provision_hawk_feather.png',
    owl = 'provision_owl_feather.png', egret = 'provision_egret_feather.png', vulture = 'provision_vulture_feather.png',
    condor = 'provision_vulture_feather.png', pelican = 'provision_pelican_feather.png', cormorant = 'provision_cormorant_feather.png',
    parakeet = 'provision_parrot_feather.png', macaw = 'provision_parrot_feather.png', booby = 'provision_booby_feather.png',
    heron = 'provision_trinket_heron_feather.png', duck = 'provision_trinket_duck_feather.png', crane = 'provision_whooping_crane_feather.png',
    eagle = 'feathers_plume.png', spoonbill = 'provision_egret_feather.png',
}
for _, a in ipairs(GNAT_ANIMALS) do
    if a.cat == 'bird' then
        a.marks = { 'study', 'record', 'feather' }
        a.sample = false
        a.featherImg = FEATHER_IMG[a.id] or 'provision_bird_feather_flight.png'
    end
end

for _, a in ipairs(GNAT_ANIMALS) do
    GNAT_ANIMAL_BY_ID[a.id] = a
    for _, m in ipairs(a.models) do GNAT_MODEL_TO_ANIMAL[GetHashKey(m)] = a.id end
    for i, c in ipairs(a.coats or {}) do GNAT_HORSE_COAT[GetHashKey(c.model)] = i end
    for _, m in ipairs(a.trophy or {}) do GNAT_FISH_TROPHY[GetHashKey(m)] = true end
end
GNAT_LEGEND_BY_MODEL = {}     -- [hash do modelo] = { lendários desse modelo }
for _, l in ipairs(GNAT_LEGENDARY) do
    GNAT_LEGEND_BY_ID[l.id] = l
    local h = GetHashKey(l.model)
    GNAT_LEGEND_BY_MODEL[h] = GNAT_LEGEND_BY_MODEL[h] or {}
    table.insert(GNAT_LEGEND_BY_MODEL[h], l)
end
for _, c in ipairs(GNAT_COLLECTIONS) do GNAT_COLLECTION_BY_ID[c.id] = c end
for _, r in ipairs(GNAT_REGIONS) do GNAT_REGION_BY_ID[r.id] = r end

-- 'animal' | 'legend', def
function GNAT_Species(id)
    if GNAT_ANIMAL_BY_ID[id] then return 'animal', GNAT_ANIMAL_BY_ID[id] end
    if GNAT_LEGEND_BY_ID[id] then return 'legend', GNAT_LEGEND_BY_ID[id] end
end

-- marcas possíveis de cada tipo
GNAT_MARKS = {
    animal = { 'study', 'record', 'sample' },
    legend = { 'study', 'record', 'sample' },
}
GNAT_ALL_MARKS = { 'study', 'record', 'sample', 'catch', 'trophy', 'ride', 'feather' }

-- marcas de uma espécie (peixes e cavalos têm as próprias)
function GNAT_MarksOf(kind, def)
    return (def and def.marks) or GNAT_MARKS[kind] or {}
end

-- já registrou alguma marca?
function GNAT_Known(m)
    if not m then return false end
    for _, k in ipairs(GNAT_ALL_MARKS) do if m[k] then return true end end
    return false
end

function GNAT_HourIn(h, range)
    local a, b = range[1], range[2]
    if a <= b then return h >= a and h < b end
    return h >= a or h < b
end

-- cond = { hours = {de, até}, weather = {...} }
function GNAT_CondOk(cond, hour, weather)
    if not cond then return true end
    if cond.hours and not GNAT_HourIn(hour or 12, cond.hours) then return false end
    if cond.weather then
        local w = (weather or ''):lower()
        local ok = false
        for _, x in ipairs(cond.weather) do if x == w then ok = true break end end
        if not ok then return false end
    end
    return true
end

function GNAT_Level(xp)
    local lvl = 1
    for i = 1, #Config.Levels do
        if xp >= Config.Levels[i].xp then lvl = i else break end
    end
    return lvl
end

function GNAT_DbgPrint(...)
    if Config.Debug then print('[Garden-Fauna]', ...) end
end
