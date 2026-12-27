-- ============================================================================
--  Garden Moonshine · compartilhado (servidor e cliente)
-- ============================================================================
GMS = GMS or {}

-- texto { pt, en } no idioma pedido
function GMS.L(t, lang)
    if type(t) ~= 'table' then return t or '' end
    lang = lang or Config.Language
    return t[lang] or t.pt or t.en or ''
end

-- receitas por id
GMS.Recipes = {}
for i, r in ipairs(Config.Recipes) do r.order = i GMS.Recipes[r.id] = r end

-- item da garrafa de cada receita/qualidade
function GMS.ShineItem(recipe, q) return ('gms_shine_%s_%d'):format(recipe, q) end
function GMS.ParseShine(item)
    local r, q = tostring(item or ''):match('^gms_shine_([%w]+)_(%d)$')
    if r and GMS.Recipes[r] then return r, tonumber(q) end
end
function GMS.Key(recipe, q) return recipe .. ':' .. q end
function GMS.ParseKey(k)
    local r, q = tostring(k or ''):match('^([%w]+):(%d)$')
    if r and GMS.Recipes[r] then return r, tonumber(q) end
end

-- valor de uma garrafa
function GMS.BottleValue(recipe, q)
    local r = GMS.Recipes[recipe]
    if not r then return 0 end
    return Config.BottleValue * (r.value or 1) * (Config.Still.QualityValue[q] or 1)
end

-- níveis: XP necessário para passar do nível n
function GMS.XpFor(n) return math.floor(Config.Levels.Base * (Config.Levels.Growth ^ (n - 1))) end
function GMS.LevelOf(xp)
    local lvl, need = 1, GMS.XpFor(1)
    xp = xp or 0
    while xp >= need and lvl < Config.Levels.Max do
        xp = xp - need
        lvl = lvl + 1
        need = GMS.XpFor(lvl)
    end
    return lvl, xp, need
end

-- melhorias por id
GMS.Upgrades = {}
for _, u in ipairs(Config.Upgrades) do GMS.Upgrades[u.id] = u end

-- tema por id
GMS.Themes = {}
for _, t in ipairs(Config.InteriorSets.themes) do GMS.Themes[t.id] = t end

-- conjunto de entidades do interior de acordo com o estado da cabana
function GMS.InteriorSetsFor(shack)
    local preset = shack.preset and Config.Presets[shack.preset]
    if not preset then return nil end
    local up = shack.upgrades or {}
    local list = {}
    for _, s in ipairs(preset.sets or {}) do list[#list + 1] = s end
    local still = Config.InteriorSets.still[up.still or 1] or Config.InteriorSets.still[1]
    if still then list[#list + 1] = still end
    if up.bar then list[#list + 1] = Config.InteriorSets.bar end
    if up.band then list[#list + 1] = Config.InteriorSets.band end
    local th = GMS.Themes[shack.theme or ''] or Config.InteriorSets.themes[1]
    if th then list[#list + 1] = th.set end
    return list
end

-- todos os conjuntos que este script mexe (para desligar os que não valem mais)
function GMS.AllManagedSets()
    local all = {}
    for _, s in ipairs(Config.InteriorSets.still) do all[#all + 1] = s end
    all[#all + 1] = Config.InteriorSets.bar
    all[#all + 1] = Config.InteriorSets.band
    for _, t in ipairs(Config.InteriorSets.themes) do all[#all + 1] = t.set end
    return all
end

GMS.PointTypes = { 'entrance', 'exit', 'still', 'mash', 'ledger', 'supply', 'bar', 'wagon', 'buyer' }
