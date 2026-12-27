-- ============================================================================
--  Garden Pets · catálogo montado a partir do config / catalog built from the config
--  O mestre muda espécies, loja e regras pelo jogo (/pets_mestre → Configurar).
--  As mudanças ficam salvas no servidor e chegam a todos pelo GlobalState.gpeCfg.
--  The master edits species, shop and rules in game; shared through GlobalState.gpeCfg.
-- ============================================================================
GPE = GPE or {}

local function copy(v)
    if type(v) ~= 'table' then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = copy(x) end
    return out
end
GPE.copy = copy

-- originais do config.lua (para "restaurar padrão") / config.lua originals
GPE.Defaults = GPE.Defaults or {
    Pets = copy(Config.Pets), Items = copy(Config.Items), Needs = copy(Config.Needs), Limits = copy(Config.Limits),
    Growth = copy(Config.Growth), Faint = copy(Config.Faint), Rotation = copy(Config.Rotation), Vet = copy(Config.Vet),
    Treasure = copy(Config.Treasure),
}

-- monta tudo a partir do Config atual / builds everything from the current Config
function GPE.build()
    GPE.Pets, GPE.PetList = {}, {}
    for _, p in ipairs(Config.Pets) do
        if p.id and p.model and Config.Kinds[p.kind or ''] then
            p.can = p.can or {}
            if Config.Steal and Config.Steal.Kinds and Config.Steal.Kinds[p.kind] then p.can.steal = true end
            if Config.Sniff and Config.Sniff.Kinds and Config.Sniff.Kinds[p.kind] then p.can.sniff = true end
            GPE.Pets[p.id] = p
            GPE.PetList[#GPE.PetList + 1] = p
        end
    end
    GPE.Items = {}
    for _, it in ipairs(Config.Items) do GPE.Items[it.name] = it end
    GPE.Tricks = {}
    for _, t in ipairs(Config.Tricks) do GPE.Tricks[t.id] = t end
    GPE.Services = {}
    for _, s in ipairs(Config.Vet.Services) do GPE.Services[s.id] = s end
end
GPE.build()

-- aplica a configuração do mestre por cima do config.lua / applies the master configuration
--   ov = { pets = { [id] = {...} }, newPets = { {...} }, items = { [name] = { price, sell, off } }, rules = {...} }
function GPE.applyCfg(ov)
    ov = type(ov) == 'table' and ov or {}
    local pets = copy(GPE.Defaults.Pets)
    for _, n in ipairs(ov.newPets or {}) do if type(n) == 'table' and n.id then pets[#pets + 1] = copy(n) end end
    local out = {}
    for _, p in ipairs(pets) do
        local o = ov.pets and ov.pets[p.id]
        if type(o) == 'table' then
            for _, k in ipairs({ 'label', 'lore', 'price', 'rarity', 'season', 'coats', 'model', 'kind', 'scale', 'off' }) do
                if o[k] ~= nil then p[k] = copy(o[k]) end
            end
            if type(o.can) == 'table' then p.can = copy(o.can) end
        end
        if not p.off then out[#out + 1] = p end
    end
    Config.Pets = out
    local items = copy(GPE.Defaults.Items)
    for _, it in ipairs(items) do
        local o = ov.items and ov.items[it.name]
        if type(o) == 'table' then
            if o.price ~= nil then it.price = tonumber(o.price) or it.price end
            if o.sell ~= nil then it.sell = tonumber(o.sell) or it.sell end
            if o.off ~= nil then it.off = o.off == true end
        end
    end
    Config.Items = items
    local r = type(ov.rules) == 'table' and ov.rules or {}
    Config.Needs = copy(GPE.Defaults.Needs)
    for k, v in pairs(r.needs or {}) do
        if type(v) == 'table' and Config.Needs[k] then
            Config.Needs[k].out = tonumber(v.out) or Config.Needs[k].out
            Config.Needs[k].home = tonumber(v.home) or Config.Needs[k].home
        end
    end
    Config.Limits = copy(GPE.Defaults.Limits)
    for k, v in pairs(r.limits or {}) do if Config.Limits[k] ~= nil then Config.Limits[k] = tonumber(v) or Config.Limits[k] end end
    Config.Growth = { Hours = tonumber(r.growHours) or GPE.Defaults.Growth.Hours }
    Config.Faint = copy(GPE.Defaults.Faint)
    if r.faintMinutes then Config.Faint.Minutes = tonumber(r.faintMinutes) or Config.Faint.Minutes end
    Config.Rotation = { Hours = tonumber(r.rotationHours) or GPE.Defaults.Rotation.Hours }
    Config.Treasure = copy(GPE.Defaults.Treasure)
    if r.treasureCd then Config.Treasure.Cooldown = tonumber(r.treasureCd) or Config.Treasure.Cooldown end
    Config.Vet = copy(GPE.Defaults.Vet)
    for _, s in ipairs(Config.Vet.Services) do
        local p = r.vet and r.vet[s.id]
        if p ~= nil then s.price = tonumber(p) or s.price end
    end
    GPE.build()
end

-- ---------------------------------------------------------------------------
-- ajudantes / helpers
-- ---------------------------------------------------------------------------
function GPE.label(name, lang)
    local it = GPE.Items[name]
    if it then return LL(it.label, lang) end
    local p = GPE.Pets[name]
    if p then return LL(p.label, lang) end
    -- itens de outros scripts (achados gil_*, pocket_watch): nome do rsg-core / other scripts' items: rsg-core label
    local ok, core = pcall(function() return exports['rsg-core']:GetCoreObject() end)
    local sh = ok and core and core.Shared and core.Shared.Items and core.Shared.Items[name]
    if sh and sh.label then return sh.label end
    return name
end

-- cenário de uma ação para a espécie (o da espécie vence o do tipo) / scenario of an action
function GPE.sc(pet, action)
    local s = GPE.Pets[pet] or pet
    if type(s) ~= 'table' then return nil end
    if s.sc and s.sc[action] then return s.sc[action] end
    local k = Config.Kinds[s.kind or '']
    return k and k.sc and k.sc[action] or nil
end
function GPE.isBird(pet) local s = GPE.Pets[pet] or pet return type(s) == 'table' and s.kind == 'bird' end

-- truques que a espécie consegue fazer / tricks the species can do
function GPE.tricksFor(pet)
    local out = {}
    for _, t in ipairs(Config.Tricks) do if GPE.sc(pet, t.sc) then out[#out + 1] = t end end
    return out
end

function GPE.levelOf(xp)
    xp = tonumber(xp) or 0
    local lv = 1
    for i, need in ipairs(Config.Levels) do if xp >= need then lv = i end end
    return lv
end
function GPE.levelInfo(xp)
    local lv = GPE.levelOf(xp)
    return lv, Config.Levels[lv] or 0, Config.Levels[lv + 1]
end

-- estação pelo mês / season by month
function GPE.season(month) return Config.Seasons.months[tonumber(month) or 1] or 'primavera' end

-- humor = média do que importa / mood = average of what matters
function GPE.mood(n)
    if type(n) ~= 'table' then return 50 end
    return math.floor(((n.hunger or 0) + (n.thirst or 0) + (n.fun or 0) + (n.clean or 0) + (n.energy or 0)) / 5 + 0.5)
end

-- multiplicador de personalidade / personality multiplier
--   def = 1 (padrão): multiplica · def = 0: soma (luck, refuse) / def 1 multiplies, def 0 adds
function GPE.trait(traits, key, def)
    local add = def == 0
    local v = add and 0 or 1.0
    for _, id in ipairs(traits or {}) do
        local t = Config.Traits[id]
        local x = t and tonumber(t[key])
        if x then if add then v = v + x else v = v * x end end
    end
    return v
end
