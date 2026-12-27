---------------------------------------------------------------------------
-- Garden Fauna · cliente · principal (livro, sincronização, NUI)
---------------------------------------------------------------------------
local staticSent = false

local function langFromStorage()
    local kvp = GetResourceKvpString('gfauna_lang')
    if kvp == 'pt' or kvp == 'en' then GNAT_LANG = kvp end
end
langFromStorage()

-- dados fixos que a NUI precisa (espécies, coleções, regiões...)
local function staticData()
    local function strip(list, fields)
        local out = {}
        for i, d in ipairs(list) do
            local o = {}
            for _, f in ipairs(fields) do o[f] = d[f] end
            out[i] = o
        end
        return out
    end
    local leg = {}
    for i, l in ipairs(GNAT_LEGENDARY) do
        local r = GNAT_REGION_BY_ID[l.region]
        leg[i] = { id = l.id, base = l.base, name = l.name, latin = l.latin, img = l.img, rarity = 4, cat = 'legendary',
                   region = r and r.name or l.region, cond = l.cond, size = 'legendary' }
    end
    local regions = {}
    for i, r in ipairs(GNAT_REGIONS) do regions[i] = { id = r.id, name = r.name, habitats = r.habitats } end
    local levels = {}
    for i, l in ipairs(Config.Levels) do levels[i] = { xp = l.xp, title = l.title, rewards = l.rewards } end
    -- regiões onde cada espécie aparece (pelo habitat)
    local function regionsFor(habitats)
        local names = {}
        for _, r in ipairs(GNAT_REGIONS) do
            for _, h in ipairs(r.habitats) do
                for _, x in ipairs(habitats or {}) do if x == h then names[#names + 1] = r.name goto continue_r end end
            end
            ::continue_r::
        end
        if habitats then for _, x in ipairs(habitats) do if x == 'town' then table.insert(names, 1, 'town') end end end
        return names
    end
    local animals = strip(GNAT_ANIMALS, { 'id', 'name', 'latin', 'cat', 'habitats', 'size', 'rarity', 'img', 'sample', 'group', 'marks', 'coats', 'trophyKg', 'fishing', 'horse', 'featherImg' })
    for i, a in ipairs(animals) do a.regions = regionsFor(GNAT_ANIMALS[i].habitats) end
    return {
        edition = 'fauna', animals = animals, plants = {}, legendary = leg,
        collections = strip(GNAT_COLLECTIONS, { 'id', 'kind', 'color', 'icon', 'name', 'items', 'reward', 'master' }),
        regions = regions, levels = levels, unlocks = Config.Unlocks, imagePath = Config.ImagePath,
        hintPrice = Config.Hints.Price, hintPoints = Config.Hints.PointsPrice, hintsEnabled = Config.Hints.Enabled,
        items = Config.Items, marks = GNAT_MARKS,
        archive = Config.Points.archive, qmult = Config.XP.quality,
        itemLabels = (function() local t = {} for k, v in pairs(Config.ItemDefs) do t[k] = v.label end return t end)(),
    }
end

local function sendStatic()
    if staticSent then return end
    staticSent = true
    GC.Nui('static', { data = staticData(), lang = GNAT_LANG })
end

---------------------------------------------------------------------------
-- INIT / SYNC
---------------------------------------------------------------------------
local function init()
    local d = lib.callback.await('gfauna:init', false)
    if not d then return false end
    GC.Xp, GC.Points, GC.Level = d.xp, d.points, d.level
    GC.Marks, GC.Hints, GC.IsAdmin = d.marks or {}, d.hints or {}, d.isAdmin
    local offset = d.now - GetCloudTimeAsInt()
    GC.TimeOffset = offset
    staticSent = false
    GC.Ready = true
    sendStatic()
    return true
end

CreateThread(function()
    while not LocalPlayer.state.isLoggedIn and not (exports['rsg-core']:GetCoreObject().Functions.GetPlayerData() or {}).citizenid do Wait(1000) end
    Wait(2000)
    while not init() do Wait(5000) end
end)
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() Wait(2000) init() end)

function GC.Now() return GetCloudTimeAsInt() + (GC.TimeOffset or 0) end

-- trocou de job: atualiza se pode administrar (naturalista / tester)
RegisterNetEvent('RSGCore:Client:OnJobUpdate', function()
    Wait(500)
    GC.IsAdmin = lib.callback.await('gfauna:isAdmin', false) == true
end)

RegisterNetEvent('gfauna:sync', function(d)
    local prevLevel = GC.Level
    GC.Xp, GC.Points, GC.Level = d.xp, d.points, d.level
    GC.Marks, GC.Hints = d.marks or GC.Marks, d.hints or GC.Hints
    local e = d.extra
    if e and e.species then
        local kind, def = GNAT_Species(e.species)
        if def then
            if e.isNew then
                GC.Nui('discovery', { kind = kind, species = e.species, mark = e.mark, xp = e.xp, points = e.points })
            elseif e.isNewMark then
                GC.Nui('markToast', { kind = kind, species = e.species, mark = e.mark, xp = e.xp, points = e.points })
            else
                GC.Nui('noteToast', { kind = kind, species = e.species, xp = e.xp })
            end
        end
    elseif e and (e.xp or e.points) then
        GC.Nui('xpFloat', { xp = e.xp, points = e.points })
    end
    GC.Nui('stats', { xp = GC.Xp, points = GC.Points, level = GC.Level })
end)

RegisterNetEvent('gfauna:levelup', function(d) GC.Nui('levelup', d) end)
RegisterNetEvent('gfauna:seal', function(d) GC.Nui('seal', d) end)

---------------------------------------------------------------------------
-- LIVRO
---------------------------------------------------------------------------
local function openBook(tab)
    if GC.BookOpen then return end
    sendStatic()
    local d = lib.callback.await('gfauna:book', false)
    if not d then return end
    GC.BookOpen = true
    GC.IsAdmin = d.isAdmin
    SetNuiFocus(true, true)
    GC.Nui('book', { open = true, data = d, tab = tab, lang = GNAT_LANG })
    -- animação de ler o livro
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) and not IsPedOnMount(ped) then
        TaskStartScenarioInPlace(ped, GetHashKey('WORLD_HUMAN_WRITE_NOTEBOOK'), -1, true, false, false, false)
    end
end
GC.OpenBook = openBook

local function closeBook()
    if not GC.BookOpen then return end
    GC.BookOpen = false
    SetNuiFocus(false, false)
    GC.Nui('book', { open = false })
    local ped = PlayerPedId()
    if IsPedUsingAnyScenario(ped) then ClearPedTasks(ped) end
end

RegisterNetEvent('gfauna:openBook', function() openBook() end)

if Config.Command and Config.Command ~= '' then
    RegisterCommand(Config.Command, function()
        if Config.CommandNeedsBook and not GC.Has(Config.Items.book) then GC.Toast('error', GT('no_book')) return end
        openBook()
    end, false)
end

RegisterNUICallback('close', function(_, cb) closeBook() cb('ok') end)
RegisterNUICallback('setLang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then GNAT_LANG = d.lang SetResourceKvp('gfauna_lang', d.lang) end
    cb('ok')
end)
RegisterNUICallback('refresh', function(_, cb) cb(lib.callback.await('gfauna:book', false) or {}) end)
RegisterNUICallback('pressFeather', function(d, cb)
    local ok = lib.callback.await('gfauna:pressFeather', false, d.species)
    cb({ ok = ok, data = ok and lib.callback.await('gfauna:book', false) or nil })
end)
RegisterNUICallback('archive', function(d, cb)
    local ok = lib.callback.await('gfauna:archive', false, d.slot)
    cb({ ok = ok, data = ok and lib.callback.await('gfauna:book', false) or nil })
end)
RegisterNUICallback('buyHint', function(d, cb)
    local ok = lib.callback.await('gfauna:buyHint', false, d.mode)
    cb({ ok = ok, data = ok and lib.callback.await('gfauna:book', false) or nil })
end)
RegisterNUICallback('redeem', function(d, cb)
    local ok = lib.callback.await('gfauna:redeem', false, d.id)
    cb({ ok = ok, data = ok and lib.callback.await('gfauna:book', false) or nil })
end)
RegisterNUICallback('adminSaveReward', function(d, cb)
    local ok, err = lib.callback.await('gfauna:adminSaveReward', false, d)
    cb({ ok = ok, err = err, data = ok and lib.callback.await('gfauna:book', false) or nil })
end)
RegisterNUICallback('adminDeleteReward', function(d, cb)
    local ok = lib.callback.await('gfauna:adminDeleteReward', false, d.id)
    cb({ ok = ok, data = ok and lib.callback.await('gfauna:book', false) or nil })
end)
RegisterNUICallback('adminTool', function(d, cb)
    cb('ok')
    closeBook()
    if d.tool == 'region' then GC.AdminRegion()
    elseif d.tool == 'legend' then GC.AdminLegendPreview(d.id) end
end)
RegisterNUICallback('itemImages', function(_, cb)
    -- lista dos itens do rsg-core para o editor de recompensas
    local core = exports['rsg-core']:GetCoreObject()
    local list = {}
    for name, it in pairs(core.Shared.Items or {}) do list[#list + 1] = { name = name, label = it.label, image = it.image } end
    table.sort(list, function(a, b) return a.name < b.name end)
    cb(list)
end)

---------------------------------------------------------------------------
-- PÁGINA RASGADA
---------------------------------------------------------------------------
RegisterNetEvent('gfauna:readHint', function(target, minutes)
    sendStatic()
    GC.Nui('hint', { species = target })
    SetNuiFocus(true, true)
    GC.HintOpen = true
    local kind, def = GNAT_Species(target)
    local area
    if kind == 'legend' then
        area = { c = def.area, r = def.radius }
    elseif def then
        -- marca a região mais provável pelo habitat
        for _, r in ipairs(GNAT_REGIONS) do
            for _, h in ipairs(r.habitats) do
                for _, x in ipairs(def.habitats or {}) do
                    if h == x and not area then area = { c = vec3(r.center.x, r.center.y, 0.0), r = 700.0 } end
                end
            end
        end
    end
    if area and minutes and minutes > 0 then GC.RadiusBlip(area.c, area.r, minutes) end
end)
RegisterNUICallback('closeHint', function(_, cb)
    GC.HintOpen = false
    SetNuiFocus(false, false)
    GC.Toast('good', GT('hint_read'))
    cb('ok')
end)

---------------------------------------------------------------------------
-- MAPA DE LENDÁRIOS
---------------------------------------------------------------------------
-- usar o mapa liga; usar de novo desliga (não polui o mapa do jogador)
local LegendBlips, LegendToken = nil, 0
local function clearLegendMap()
    for _, b in ipairs(LegendBlips or {}) do if DoesBlipExist(b) then RemoveBlip(b) end end
    LegendBlips = nil
end
RegisterNetEvent('gfauna:legendMap', function(minutes)
    LegendToken = LegendToken + 1
    if LegendBlips then
        clearLegendMap()
        GC.Toast('info', GT('legend_map_off'), Config.ItemDefs.mapa_lendarios.image)
        return
    end
    LegendBlips = {}
    for _, l in ipairs(GNAT_LEGENDARY) do
        local b = GC.RadiusBlip(l.area, l.radius, nil)
        if b then LegendBlips[#LegendBlips + 1] = b end
    end
    GC.Toast('good', GT('legend_map', minutes), Config.ItemDefs.mapa_lendarios.image)
    local my = LegendToken
    SetTimeout(minutes * 60000, function() if my == LegendToken then clearLegendMap() end end)
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if GC.BookOpen or GC.HintOpen then SetNuiFocus(false, false) end
    clearLegendMap()
end)
