-- Garden Gazette server: newsroom, classifieds, printing, stands and newspaper items.
-- Published editions are immutable snapshots; inventory and money remain owned by
-- the active framework (RSG, VORP through Garden-UI, or standalone Garden-UI).
local WORLD_KEY = 'gazette:world'
local lastBuy = {}

local function num(value, fallback) value = tonumber(value); return value == nil and fallback or value end
local function text(value, max) return tostring(value or ''):sub(1, max or 200) end
local function list(map, field)
    local out = {}
    for _, value in pairs(map or {}) do if type(value) == 'table' then out[#out + 1] = value end end
    table.sort(out, function(a, b)
        local av = num(a[field or 'id'] or a.id or a.number, 0)
        local bv = num(b[field or 'id'] or b.id or b.number, 0)
        return av < bv
    end)
    return out
end
local function find(map, id, field)
    for _, value in pairs(map or {}) do
        if type(value) == 'table' and tostring(value[field or 'id'] or value.id or value.number) == tostring(id) then return value end
    end
    return nil
end
local function remove(map, id, field)
    for key, value in pairs(map or {}) do
        if type(value) == 'table' and tostring(value[field or 'id'] or value.id or value.number) == tostring(id) then map[key] = nil return true end
    end
    return false
end
local function nextId(map, field)
    local highest = 0
    for _, value in pairs(map or {}) do highest = math.max(highest, num(value[field or 'id'] or value.id or value.number, 0)) end
    return highest + 1
end
local function decodeInfo(info)
    if type(info) == 'table' then return info end
    if type(info) == 'string' and info ~= '' then
        local ok, value = pcall(json.decode, info)
        if ok and type(value) == 'table' then return value end
    end
    return {}
end

local function defaults()
    local d = Config.Defaults or {}
    return {
        name = d.name or 'The Garden Gazette', motto = d.motto or '',
        price = math.max(0, num(d.price, 0.5)), adPrice = math.max(0, num(d.adPrice, 1)),
        printCost = math.max(0, num(d.printCost, 0.1)), fund = 0,
    }
end

local function world()
    local value = GardenSrv.dataGet(WORLD_KEY, nil)
    if type(value) ~= 'table' then value = {} end
    value.settings = type(value.settings) == 'table' and value.settings or defaults()
    local d = defaults()
    for key, fallback in pairs(d) do if value.settings[key] == nil then value.settings[key] = fallback end end
    value.stands = type(value.stands) == 'table' and value.stands or {}
    value.articles = type(value.articles) == 'table' and value.articles or {}
    value.ads = type(value.ads) == 'table' and value.ads or {}
    value.editions = type(value.editions) == 'table' and value.editions or {}
    value.log = type(value.log) == 'table' and value.log or {}
    return value
end
local function save(value) return GardenSrv.dataSet(WORLD_KEY, value) end

local function nameOf(src)
    local data = GardenSrv.data(src)
    return GetPlayerName(src) or (data and data.name) or ('Player ' .. tostring(src))
end
local function langOf(src)
    local meta = GardenSrv.meta(src)
    return meta.gzLang == 'en' and 'en' or (meta.gzLang == 'pt' and 'pt' or (Config.Language or 'pt'))
end
local function say(src, pt, en)
    GardenSrv.notify(src, langOf(src) == 'en' and en or pt, 'info')
end
local function logAction(src, action, info)
    local value = world()
    value.log[#value.log + 1] = { at = os.time(), who = nameOf(src), action = text(action, 40), info = text(info, 180) }
    while #value.log > 100 do table.remove(value.log, 1) end
    save(value)
end

local function staff(src) return GardenSrv.staff(src, Config) end
local function jobInfo(src)
    local data = GardenSrv.data(src)
    local job = data and data.job or {}
    local grade = num(job.grade and job.grade.level, num(job.grade, 0))
    return job.name, grade
end
local function press(src)
    local job, grade = jobInfo(src)
    for name, minimum in pairs(Config.PressJobs or {}) do
        if job == name and grade >= num(minimum, 0) then return true end
    end
    if type(Config.PressJobs) == 'table' then
        for _, name in ipairs(Config.PressJobs) do if job == name then return true end end
    end
    return false
end
local function editor(src)
    local _, grade = jobInfo(src)
    return press(src) and grade >= num(Config.EditorGrade, 2)
end

local function broadcastStands()
    local value = world()
    local stands = list(value.stands)
    for _, player in ipairs(GetPlayers()) do
        TriggerClientEvent('gz:stands', tonumber(player), stands, value.settings.name)
    end
end
local function editionSummary(edition)
    return {
        number = edition.number, title = edition.title, at = edition.at,
        copies = num(edition.copies, 0), sold = num(edition.sold, 0), printed = num(edition.printed, 0),
    }
end
local function latestEdition(value)
    local latest
    for _, edition in pairs(value.editions) do
        if not latest or num(edition.number, 0) > num(latest.number, 0) then latest = edition end
    end
    return latest
end
local function paperPayload(edition, value)
    value = value or world()
    local head = edition.head or {}
    local articles = {}
    for _, article in ipairs(edition.articles or {}) do articles[#articles + 1] = GardenSrv.copy(article) end
    local ads = {}
    for _, ad in ipairs(edition.ads or {}) do ads[#ads + 1] = { text = ad.text, who = ad.who } end
    return {
        number = edition.number, title = edition.title, at = edition.at, editor = edition.editor,
        printed = num(edition.printed, 0), sold = num(edition.sold, 0), copies = num(edition.copies, 0),
        name = edition.name or value.settings.name, motto = edition.motto or value.settings.motto,
        price = num(edition.price, value.settings.price), cats = Config.Categories or {},
        head = GardenSrv.copy(head), articles = articles, ads = ads,
    }
end
local function newsroomPayload(src, value)
    value = value or world()
    local ads = {}
    for _, ad in ipairs(list(value.ads)) do if not ad.edition then ads[#ads + 1] = GardenSrv.copy(ad) end end
    local editions = list(value.editions, 'number')
    table.sort(editions, function(a, b) return num(a.number, 0) > num(b.number, 0) end)
    local summaries = {}
    for _, edition in ipairs(editions) do summaries[#summaries + 1] = editionSummary(edition) end
    return {
        name = value.settings.name, motto = value.settings.motto, price = value.settings.price,
        adPrice = value.settings.adPrice, printCost = value.settings.printCost, fund = value.settings.fund,
        articles = list(value.articles), ads = ads, editions = summaries,
        cats = Config.Categories or {}, editor = editor(src), maxArticles = num(Config.MaxArticles, 6),
        maxPrint = num(Config.MaxPrint, 200), money = Config.MoneyLabel or '$',
    }
end
local function centralPayload(src, value)
    value = value or world()
    local editions = list(value.editions, 'number')
    table.sort(editions, function(a, b) return num(a.number, 0) > num(b.number, 0) end)
    local summaries = {}
    for _, edition in ipairs(editions) do summaries[#summaries + 1] = editionSummary(edition) end
    return {
        name = value.settings.name, motto = value.settings.motto, price = value.settings.price,
        adPrice = value.settings.adPrice, printCost = value.settings.printCost, fund = value.settings.fund,
        stands = list(value.stands), editions = summaries, models = Config.StandModels or {},
        log = GardenSrv.copy(value.log), money = Config.MoneyLabel or '$',
    }
end
local function standPayload(src, value, stand)
    value = value or world()
    local latest = latestEdition(value)
    local back = {}
    for _, edition in ipairs(list(value.editions, 'number')) do back[#back + 1] = editionSummary(edition) end
    table.sort(back, function(a, b) return num(a.number, 0) > num(b.number, 0) end)
    return {
        name = value.settings.name, motto = value.settings.motto, price = value.settings.price,
        adPrice = value.settings.adPrice, cash = GardenSrv.money(src, Config.Money or 'cash'),
        latest = latest and editionSummary(latest) or nil, back = back,
        stand = stand and stand.label or 'Newsstand', money = Config.MoneyLabel or '$',
    }
end
local function nearestStand(src, value)
    local stands = list(value.stands)
    if #stands == 0 then return nil end
    local position = GardenSrv.position(src)
    if not position then return nil end
    local best, distance
    for _, stand in ipairs(stands) do
        local dx, dy, dz = position.x - num(stand.x, 0), position.y - num(stand.y, 0), position.z - num(stand.z, 0)
        local d = math.sqrt(dx * dx + dy * dy + dz * dz)
        if not distance or d < distance then best, distance = stand, d end
    end
    return distance <= 4.0 and best or nil
end

local function registerItems()
    if not Config.CreateItems or not GardenItems then return end
    for name, definition in pairs(Config.Items or {}) do
        if type(definition) == 'table' then
            local normalized = GardenSrv.copy(definition)
            normalized.label = normalized.label or definition[Config.Language or 'pt'] or definition.pt or name
            normalized.weight = normalized.weight or definition.w or 0
            normalized.image = normalized.image or (name .. '.png')
            if name == 'gz_newspaper' then normalized.use = true end
            local ok = pcall(function() return GardenItems:AddItem(name, normalized) end)
            if not ok and GardenItems.AddItem then pcall(function() return GardenItems.AddItem(name, normalized) end) end
        end
    end
end

local function useNewspaper(src, item)
    if type(src) == 'table' then item = src; src = item.source end
    src = tonumber(src)
    if not src then return end
    item = item or {}
    local info = decodeInfo(item.info or item.metadata)
    local value = world()
    local edition = info.edition and find(value.editions, info.edition, 'number') or latestEdition(value)
    if edition then TriggerClientEvent('gz:read', src, paperPayload(edition, value)) end
end

GardenSrv.event('gz:hello', function(src)
    local value = world()
    TriggerClientEvent('gz:stands', src, list(value.stands), value.settings.name)
end)
GardenSrv.event('gz:lang', function(src, lang)
    if lang == 'pt' or lang == 'en' then GardenSrv.setMeta(src, 'gzLang', lang) end
end)

GardenSrv.callback('gz:stand', function(src)
    local value = world()
    local stand = nearestStand(src, value)
    if not stand then return nil end
    return standPayload(src, value, stand)
end)
GardenSrv.callback('gz:pos', function(src) return GardenSrv.position(src) end)

GardenSrv.callback('gz:buy', function(src, number)
    local value = world()
    if not nearestStand(src, value) then return false end
    local edition = find(value.editions, number, 'number')
    if not edition or num(edition.copies, 0) <= 0 then return false end
    local now = os.time()
    if lastBuy[src] and now - lastBuy[src] < num(Config.BuyCooldown, 3) then return false end
    local price = num(value.settings.price, 0)
    if price > 0 and not GardenSrv.removeMoney(src, Config.Money or 'cash', price, 'newspaper') then return false end
    if not GardenSrv.addItem(src, 'gz_newspaper', 1, { edition = edition.number }) then
        GardenSrv.addMoney(src, Config.Money or 'cash', price, 'newspaper refund')
        return false
    end
    edition.copies = num(edition.copies, 0) - 1
    edition.sold = num(edition.sold, 0) + 1
    value.settings.fund = num(value.settings.fund, 0) + price
    local stand = nearestStand(src, value)
    if stand then stand.sold = num(stand.sold, 0) + 1 end
    lastBuy[src] = now
    save(value)
    broadcastStands()
    say(src, 'Jornal comprado.', 'Newspaper purchased.')
    return true
end)
GardenSrv.callback('gz:ad', function(src, body)
    body = text(body, 220)
    if body == '' then return false end
    local value = world()
    if not nearestStand(src, value) then return false end
    local price = num(value.settings.adPrice, 0)
    if price > 0 and not GardenSrv.removeMoney(src, Config.Money or 'cash', price, 'classified') then return false end
    local id = nextId(value.ads)
    value.ads[id] = {
        id = id, text = body, who = nameOf(src), cid = GardenSrv.citizenId(src), paid = price,
        at = os.time(), status = 'pending',
    }
    save(value)
    logAction(src, 'ad_submit', body)
    say(src, 'Classificado enviado para aprovação.', 'Classified submitted for approval.')
    return true
end)

GardenSrv.callback('gz:article', function(src, data)
    if not press(src) or type(data) ~= 'table' then return nil end
    local title, body = text(data.title, 120), text(data.body, 6000)
    if title == '' or body == '' then return nil end
    local category = text(data.cat, 40)
    local valid = false
    for _, cat in ipairs(Config.Categories or {}) do if cat.id == category then valid = true break end end
    if not valid then return nil end
    local image = text(data.img, 300)
    if image ~= '' and not image:match('^https://') then return nil end
    local value = world()
    local id = num(data.id, nil)
    local article = id and find(value.articles, id) or nil
    if article and article.status == 'published' then return nil end
    if not article then
        id = nextId(value.articles)
        article = { id = id, status = 'draft' }
        value.articles[id] = article
    end
    article.title, article.sub, article.cat = title, text(data.sub, 200), category
    article.body, article.img = body, image
    article.author, article.at = nameOf(src), os.time()
    save(value)
    logAction(src, 'article_save', title)
    return newsroomPayload(src, value)
end)
GardenSrv.callback('gz:articleDel', function(src, id)
    if not press(src) then return nil end
    local value = world()
    local article = find(value.articles, id)
    if not article or article.status == 'published' then return newsroomPayload(src, value) end
    remove(value.articles, id)
    save(value)
    logAction(src, 'article_delete', tostring(id))
    return newsroomPayload(src, value)
end)
GardenSrv.callback('gz:adSet', function(src, id, status)
    if not editor(src) or (status ~= 'pending' and status ~= 'approved' and status ~= 'rejected') then return nil end
    local value = world()
    local ad = find(value.ads, id)
    if not ad then return newsroomPayload(src, value) end
    ad.status = status
    save(value)
    logAction(src, 'ad_' .. status, ad.text)
    return newsroomPayload(src, value)
end)
GardenSrv.callback('gz:publish', function(src, data)
    if not editor(src) or type(data) ~= 'table' then return nil end
    local value = world()
    local head = find(value.articles, data.head)
    if not head or head.status == 'published' then return nil end
    local selected, seen = {}, { [tostring(head.id)] = true }
    for _, id in ipairs(data.articles or {}) do
        local article = find(value.articles, id)
        if article and article.status ~= 'published' and not seen[tostring(article.id)] and #selected < num(Config.MaxArticles, 6) then
            seen[tostring(article.id)] = true
            selected[#selected + 1] = article
        end
    end
    local number = nextId(value.editions, 'number')
    local edition = {
        number = number, title = text((data.title and data.title ~= '' and data.title) or head.title, 120), at = os.time(),
        editor = nameOf(src), printed = 0, sold = 0, copies = 0,
        name = value.settings.name, motto = value.settings.motto, price = value.settings.price,
        head = GardenSrv.copy(head), articles = {}, ads = {},
    }
    for _, article in ipairs(selected) do
        edition.articles[#edition.articles + 1] = GardenSrv.copy(article)
        article.status, article.edition = 'published', number
    end
    head.status, head.edition = 'published', number
    local adCount = 0
    for _, ad in ipairs(list(value.ads)) do
        if ad.status == 'approved' and not ad.edition and adCount < num(Config.MaxAds, 10) then
            edition.ads[#edition.ads + 1] = GardenSrv.copy(ad)
            ad.edition = number
            adCount = adCount + 1
        end
    end
    value.editions[number] = edition
    save(value)
    logAction(src, 'edition_publish', edition.title)
    if data.breaking then
        local alert = { name = value.settings.name, number = number, title = edition.title, text = 'EXTRA! ' .. edition.title }
        for _, player in ipairs(GetPlayers()) do TriggerClientEvent('gz:breaking', tonumber(player), alert) end
    end
    broadcastStands()
    return newsroomPayload(src, value)
end)
GardenSrv.callback('gz:print', function(src, number, quantity)
    if not editor(src) then return nil end
    local value = world()
    local edition = find(value.editions, number, 'number')
    quantity = math.floor(num(quantity, 0))
    if not edition or quantity < 1 or quantity > num(Config.MaxPrint, 200) then return newsroomPayload(src, value) end
    local cost = quantity * num(value.settings.printCost, 0)
    if num(value.settings.fund, 0) < cost then return newsroomPayload(src, value) end
    value.settings.fund = num(value.settings.fund, 0) - cost
    edition.printed = num(edition.printed, 0) + quantity
    edition.copies = num(edition.copies, 0) + quantity
    save(value)
    logAction(src, 'edition_print', ('%s x%d'):format(tostring(number), quantity))
    return newsroomPayload(src, value)
end)
GardenSrv.callback('gz:withdraw', function(src, amount)
    if not editor(src) then return nil end
    amount = num(amount, 0)
    local value = world()
    if amount <= 0 or num(value.settings.fund, 0) < amount then return newsroomPayload(src, value) end
    if not GardenSrv.addMoney(src, Config.Money or 'cash', amount, 'newspaper fund') then return newsroomPayload(src, value) end
    value.settings.fund = num(value.settings.fund, 0) - amount
    save(value)
    logAction(src, 'fund_withdraw', tostring(amount))
    return newsroomPayload(src, value)
end)

GardenSrv.callback('gz:preview', function(src, number)
    if not press(src) then return nil end
    local value = world()
    local edition = find(value.editions, number, 'number')
    return edition and paperPayload(edition, value) or nil
end)
GardenSrv.callback('gz:read', function(src, number)
    if not staff(src) then return nil end
    local value = world()
    local edition = find(value.editions, number, 'number')
    return edition and paperPayload(edition, value) or nil
end)

GardenSrv.callback('gz:settings', function(src, data)
    if not staff(src) or type(data) ~= 'table' then return nil end
    local value = world()
    for _, key in ipairs({ 'name', 'motto' }) do if data[key] ~= nil then value.settings[key] = text(data[key], key == 'name' and 60 or 100) end end
    for _, key in ipairs({ 'price', 'adPrice', 'printCost', 'fund' }) do
        if data[key] ~= nil and num(data[key], -1) >= 0 then value.settings[key] = num(data[key], value.settings[key]) end
    end
    save(value)
    broadcastStands()
    logAction(src, 'settings_save', value.settings.name)
    return centralPayload(src, value)
end)
GardenSrv.callback('gz:standSave', function(src, data)
    if not staff(src) or type(data) ~= 'table' then return nil end
    local x, y, z = num(data.x, nil), num(data.y, nil), num(data.z, nil)
    if not x or not y or not z then return nil end
    local value = world()
    local id = num(data.id, nil)
    local stand = id and find(value.stands, id) or nil
    if not stand then id = nextId(value.stands); stand = { id = id, sold = 0 }; value.stands[id] = stand end
    stand.label = text(data.label or stand.label or 'Newsstand', 60)
    stand.model = text(data.model or stand.model or (Config.StandModels or {})[1] or '', 100)
    stand.blip = data.blip ~= false
    stand.x, stand.y, stand.z, stand.h = x, y, z, num(data.h, 0)
    save(value)
    broadcastStands()
    logAction(src, 'stand_save', stand.label)
    return centralPayload(src, value)
end)
GardenSrv.callback('gz:standDel', function(src, id)
    if not staff(src) then return nil end
    local value = world(); remove(value.stands, id)
    save(value); broadcastStands(); logAction(src, 'stand_delete', tostring(id))
    return centralPayload(src, value)
end)
GardenSrv.callback('gz:edSet', function(src, number, copies)
    if not staff(src) then return nil end
    local value = world(); local edition = find(value.editions, number, 'number')
    if edition and num(copies, -1) >= 0 then edition.copies = math.floor(num(copies, 0)) end
    save(value); logAction(src, 'stock_set', tostring(number))
    return centralPayload(src, value)
end)
GardenSrv.callback('gz:edDel', function(src, number)
    if not staff(src) then return nil end
    local value = world(); remove(value.editions, number, 'number')
    save(value); broadcastStands(); logAction(src, 'edition_delete', tostring(number))
    return centralPayload(src, value)
end)

GardenSrv.command(Config.Command or 'gazeta', function(src)
    if not press(src) then say(src, 'Apenas a redação pode abrir este painel.', 'Only the newsroom can open this panel.') return end
    TriggerClientEvent('gz:open', src, 'newsroom', newsroomPayload(src))
end, false)
GardenSrv.command(Config.AdminCommand or 'gazeta_admin', function(src)
    if not staff(src) then say(src, 'Sem permissão.', 'No permission.') return end
    TriggerClientEvent('gz:open', src, 'central', centralPayload(src))
end, false)
GardenSrv.command(Config.LangCommand or 'gazeta_idioma', function(src)
    TriggerClientEvent('gz:toggleLang', src)
end, false)

registerItems()
if GardenCore and GardenCore.Functions and GardenCore.Functions.CreateUseableItem then
    pcall(function() GardenCore.Functions.CreateUseableItem('gz_newspaper', useNewspaper) end)
end
