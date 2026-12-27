-- ============================================================================
--  Garden Crops · cliente (campos, plantas, ALT por fileira, balde, armazém, NUI)
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('lv_lang') if k == 'pt' or k == 'en' then lang = k end end
local function notify(msg, kind) TriggerEvent('garden-ui:notify', { title = lang == 'en' and 'Garden Crops' or 'Garden Lavoura', description = msg, type = kind or 'info' }) end
RegisterNetEvent('lv:toast', function(msg, kind) notify(msg, kind) end)
RegisterNetEvent('lv:toggleLang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp('lv_lang', lang) TriggerServerEvent('lv:lang', lang)
    notify(lang == 'pt' and 'Idioma: Português' or 'Language: English')
end)
local W = {
    pt = { row = 'Fileira %d', hoe = 'Lavrar a fileira', sow = 'Semear', water = 'Regar', fert = 'Adubar', weed = 'Arrancar o mato', harvest = 'Colher', clear = 'Limpar a fileira', view = 'Ver o campo',
        fill = 'Encher o balde', store = 'Ver o armazém', blipF = 'Lavoura', blipS = 'Armazém agrícola', hoeing = 'Lavrando', harvesting = 'Colhendo', weeding = 'Arrancando o mato',
        wild = 'mato', tilled = 'lavrada', planted = 'crescendo %d%%', ripe = 'madura', rotten = 'estragada', harvested = 'colhida' },
    en = { row = 'Row %d', hoe = 'Hoe the row', sow = 'Sow', water = 'Water', fert = 'Fertilize', weed = 'Pull the weeds', harvest = 'Harvest', clear = 'Clear the row', view = 'View the field',
        fill = 'Fill the bucket', store = 'Browse the store', blipF = 'Crop field', blipS = 'Farm store', hoeing = 'Hoeing', harvesting = 'Harvesting', weeding = 'Pulling weeds',
        wild = 'overgrown', tilled = 'hoed', planted = 'growing %d%%', ripe = 'ripe', rotten = 'rotten', harvested = 'harvested' },
}
local function w(k) return (W[lang] or W.pt)[k] or k end

local Fields, Stores, Plants, StorePeds, Blips, uiOpen, working = {}, {}, {}, {}, {}, false, false
local function hello() TriggerServerEvent('lv:lang', lang) TriggerServerEvent('lv:hello') end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', hello)
RegisterNetEvent('vorp:SelectedCharacter', hello)
CreateThread(function() Wait(2500) hello() end)

local function loadModel(m)
    local h = type(m) == 'number' and m or joaat(m)
    if not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h) and h or nil
end
local function groundZ(x, y, z) local ok, gz = GetGroundZFor_3dCoord(x, y, z + 1.5, false) return ok and gz or z end

-- geometria: fileira r, planta c (a frente do campo aponta para o heading)
local function plotPos(f, r, c)
    local rad = math.rad(f.h or 0)
    local fx, fy = -math.sin(rad), math.cos(rad)
    local rx, ry = math.cos(rad), math.sin(rad)
    local g = f.gap or 1.6
    return f.x + rx * (r - 1) * g + fx * (c - 1) * g, f.y + ry * (r - 1) * g + fy * (c - 1) * g
end
local function rowCenter(f, r) local x, y = plotPos(f, r, ((f.cols or 1) + 1) / 2) return vector3(x, y, f.z) end

-- ------------------------------------------------------------------ plantas
local function clearField(id) for _, e in pairs(Plants[id] or {}) do if DoesEntityExist(e) then DeleteEntity(e) end end Plants[id] = nil end
local function stageOf(rd)
    if rd.state == 'planted' then return rd.pct < 35 and 'seed' or 'grow' end
    if rd.state == 'ripe' then return 'ripe' end
    if rd.state == 'rotten' then return 'rot' end
    return nil
end
local function buildField(f)
    clearField(f.id)
    local ents = {}
    for r = 1, f.rows do
        local rd = f.rowsData[r]
        local st = rd and stageOf(rd)
        local crop = rd and Config.Crops[rd.crop]
        if st then
            local model = (st == 'seed') and Config.SeedlingProp or (crop and crop.prop) or Config.SeedlingProp
            local m = loadModel(model)
            if m then
                for c = 1, f.cols do
                    local x, y = plotPos(f, r, c)
                    local z = groundZ(x, y, f.z)
                    if st == 'grow' then z = z - 0.45 + 0.45 * (rd.pct / 100) end
                    if st == 'rot' then z = z - 0.55 end
                    local o = CreateObject(m, x, y, z, false, false, false, false, false)
                    SetEntityHeading(o, (f.h or 0) + (c * 37) % 360)
                    FreezeEntityPosition(o, true)
                    SetEntityCollision(o, false, false)
                    ents[#ents + 1] = o
                end
                SetModelAsNoLongerNeeded(m)
            end
        end
    end
    Plants[f.id] = ents
end
local function sig(f) local s = '' for r = 1, f.rows do local rd = f.rowsData[r] or {} s = s .. (rd.state or '') .. (rd.crop or '') .. (stageOf(rd) == 'grow' and math.floor((rd.pct or 0) / 20) or '') .. ';' end return s end
CreateThread(function()
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        for id, f in pairs(Fields) do
            local near = #(pc - vector3(f.x, f.y, f.z)) < (Config.DrawDistance or 70.0)
            if near then
                local s = sig(f)
                if f._sig ~= s or not Plants[id] then f._sig = s buildField(f) end
            elseif Plants[id] then clearField(id) f._sig = nil end
        end
        Wait(1000)
    end
end)

-- marcadores das fileiras lavradas/vazias quando o jogador está perto
CreateThread(function()
    while true do
        local wait = 800
        local pc = GetEntityCoords(PlayerPedId())
        for _, f in pairs(Fields) do
            if #(pc - vector3(f.x, f.y, f.z)) < 25.0 then
                wait = 0
                for r = 1, f.rows do
                    local rd = f.rowsData[r] or {}
                    if rd.state ~= 'planted' and rd.state ~= 'ripe' then
                        for c = 1, f.cols do
                            local x, y = plotPos(f, r, c)
                            local col = rd.state == 'tilled' and { 120, 84, 52 } or { 241, 240, 235 }
                            Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, x, y, f.z - 0.05, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.7, 0.7, 0.12, col[1], col[2], col[3], rd.state == 'tilled' and 150 or 40, false, false, 2, false, nil, nil, false)
                        end
                    end
                end
            end
        end
        Wait(wait)
    end
end)

-- ------------------------------------------------------------------ dados do servidor
local function clearBlips() for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end Blips = {} end
local function makeBlips()
    clearBlips()
    for id, f in pairs(Fields) do
        if f.blip then local c = rowCenter(f, (f.rows + 1) / 2) local b = BlipAddForCoords(1664425300, c.x, c.y, c.z) SetBlipSprite(b, joaat('blip_ambient_chore'), true) Citizen.InvokeNative(0x9CB1A1623062F402, b, f.name) Blips['f' .. id] = b end
    end
    for _, s in ipairs(Stores) do
        if s.blip then local b = BlipAddForCoords(1664425300, s.x + 0.0, s.y + 0.0, s.z + 0.0) SetBlipSprite(b, joaat('blip_shop_store'), true) Citizen.InvokeNative(0x9CB1A1623062F402, b, s.label) Blips['s' .. s.id] = b end
    end
end
RegisterNetEvent('lv:all', function(fs, ss)
    for id in pairs(Plants) do clearField(id) end
    for _, e in pairs(StorePeds) do if DoesEntityExist(e) then DeleteEntity(e) end end
    Fields, Stores, StorePeds = {}, ss or {}, {}
    for _, f in ipairs(fs or {}) do Fields[f.id] = f end
    makeBlips()
end)
RegisterNetEvent('lv:field', function(f) local old = Fields[f.id] if old then f._sig = old._sig end Fields[f.id] = f end)
CreateThread(function()
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        for _, s in ipairs(Stores) do
            local d = #(pc - vector3(s.x, s.y, s.z))
            if d < 60.0 and not StorePeds[s.id] then
                local m = loadModel(s.model) or loadModel(Config.StoreModels[1])
                if m then
                    local e = CreatePed(m, s.x, s.y, s.z, s.h or 0.0, false, false, false, false)
                    Citizen.InvokeNative(0x283978A15512B2FE, e, true)
                    SetEntityAsMissionEntity(e, true, true) SetBlockingOfNonTemporaryEvents(e, true) SetEntityInvincible(e, true) FreezeEntityPosition(e, true)
                    SetModelAsNoLongerNeeded(m)
                    StorePeds[s.id] = e
                end
            elseif d > 80.0 and StorePeds[s.id] then if DoesEntityExist(StorePeds[s.id]) then DeleteEntity(StorePeds[s.id]) end StorePeds[s.id] = nil end
        end
        Wait(1500)
    end
end)

-- ------------------------------------------------------------------ NUI
local function openUI(kind, data)
    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', kind = kind, data = data, lang = lang })
end
local function closeUI() uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end
RegisterNUICallback('close', function(_, cb) closeUI() cb('ok') end)
RegisterNUICallback('lang', function(d, cb) if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('lv_lang', lang) TriggerServerEvent('lv:lang', lang) end cb('ok') end)
RegisterNUICallback('cb', function(d, cb)
    if type(d.name) ~= 'string' or d.name:sub(1, 3) ~= 'lv:' or d.name == 'lv:start' or d.name == 'lv:done' then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)
RegisterNUICallback('tp', function(d, cb) local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z) if x then SetEntityCoords(PlayerPedId(), x, y, z + 0.5, false, false, false, false) end cb('ok') end)
RegisterNetEvent('lv:open', function(kind, d) openUI(kind, d) end)

-- ------------------------------------------------------------------ trabalho na fileira
local function minigame(kind, label, cols)
    if kind then
        local ok, res = pcall(function()
            if kind == 'timing' then return exports['Garden-UI']:minigame('timing', { hits = 3, time = 25, label = label }) end
            if kind == 'mash' then return exports['Garden-UI']:minigame('mash', { time = 12, label = label }) end
            return exports['Garden-UI']:minigame('keys', { count = math.min(8, 3 + math.floor((cols or 4) / 2)), time = 18, label = label })
        end)
        if ok then return res and true or false end
    end
    if lib and lib.progressBar then return lib.progressBar({ duration = 6000, label = label, canCancel = true, disable = { move = true, combat = true, car = true } }) and true or false end
    Wait(6000) return true
end
local function work(f, r, act, crop)
    if working then return end
    local info = lib.callback.await('lv:start', false, f.id, r, act, crop)
    if not info then return end
    working = true
    local ped = PlayerPedId()
    local c = rowCenter(f, r)
    TaskTurnPedToFaceCoord(ped, c.x, c.y, c.z, 800) Wait(700)
    if info.scenario then TaskStartScenarioInPlace(ped, joaat(info.scenario), -1, true, false, false, false) end
    local ok
    local label = act == 'hoe' and w('hoeing') or act == 'harvest' and w('harvesting') or act == 'weed' and w('weeding') or nil
    if label then ok = minigame(info.game, label, info.cols)
    else
        if lib and lib.progressBar then ok = lib.progressBar({ duration = 4000 + (info.cols or 4) * 400, label = w(act), canCancel = true, disable = { move = true, combat = true, car = true } }) and true or false
        else Wait(5000) ok = true end
    end
    ClearPedTasks(ped)
    lib.callback.await('lv:done', false, f.id, r, ok)
    working = false
end
RegisterNUICallback('sow', function(d, cb)
    cb('ok')
    local f = Fields[tonumber(d.field) or -1]
    if f then closeUI() CreateThread(function() work(f, tonumber(d.row), 'sow', d.crop) end) end
end)
local function fieldPanel(f, row)
    local r = lib.callback.await('lv:fieldInfo', false, f.id)
    if r then r.focus = row openUI('field', r) end
end
local function fill()
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, joaat('WORLD_HUMAN_BUCKET_FILL'), -1, true, false, false, false)
    Wait(3500)
    ClearPedTasks(ped)
    lib.callback.await('lv:fill', false)
end

-- ------------------------------------------------------------------ ALT
local ALT_ID = 'garden-lavoura'
local hintSig, acts
local function hint(title, items, key)
    local s = title and ((key or title) .. '|' .. #(items or {})) or nil
    if s == hintSig then return end
    hintSig = s
    acts = {}
    local list = {}
    for i, it in ipairs(items or {}) do acts['a' .. i] = it[2] list[#list + 1] = { key = tostring(i), label = it[1], act = 'a' .. i } end
    TriggerEvent('garden-ui:prompts', ALT_ID, title and { title = title, alt = true, items = list } or nil)
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= ALT_ID or uiOpen or working then return end
    local f = acts and acts[act]
    if f then hintSig = nil CreateThread(f) end
end)
local function nearestRow(pc)
    local best, bf, br
    for _, f in pairs(Fields) do
        if #(pc - vector3(f.x, f.y, f.z)) < 40.0 then
            for r = 1, f.rows do
                for c = 1, f.cols do
                    local x, y = plotPos(f, r, c)
                    local d = #(vector2(pc.x, pc.y) - vector2(x, y))
                    if d < 1.4 and math.abs(pc.z - f.z) < 3.0 and (not best or d < best) then best, bf, br = d, f, r end
                end
            end
        end
    end
    return bf, br
end
CreateThread(function()
    while true do
        local wait = 600
        if uiOpen or working then hint(nil)
        else
            local ped = PlayerPedId()
            local pc = GetEntityCoords(ped)
            local shown = false
            local f, r = nearestRow(pc)
            if f then
                wait = 250
                local rd = f.rowsData[r] or {}
                local items = {}
                if rd.state == 'wild' or rd.state == 'harvested' then items[#items + 1] = { w('hoe'), function() work(f, r, 'hoe') end }
                elseif rd.state == 'rotten' then items[#items + 1] = { w('clear'), function() work(f, r, 'hoe') end }
                elseif rd.state == 'tilled' then items[#items + 1] = { w('sow'), function() fieldPanel(f, r) end }
                elseif rd.state == 'planted' then
                    if (rd.water or 0) < 95 then items[#items + 1] = { w('water'), function() work(f, r, 'water') end } end
                    if not rd.fert then items[#items + 1] = { w('fert'), function() work(f, r, 'fert') end } end
                    if rd.weeds then items[#items + 1] = { w('weed'), function() work(f, r, 'weed') end } end
                elseif rd.state == 'ripe' then
                    items[#items + 1] = { w('harvest'), function() work(f, r, 'harvest') end }
                    if rd.weeds then items[#items + 1] = { w('weed'), function() work(f, r, 'weed') end } end
                end
                items[#items + 1] = { w('view'), function() fieldPanel(f, r) end }
                local crop = Config.Crops[rd.crop or '']
                local st = rd.state == 'planted' and w('planted'):format(rd.pct or 0) or w(rd.state or 'wild')
                hint(('%s · %s%s'):format(f.name, w('row'):format(r), crop and (' · ' .. (lang == 'en' and crop.en or crop.pt) .. ' ' .. st) or (' · ' .. st)), items, ('f%d:%d:%s:%s:%s:%s'):format(f.id, r, rd.state or '', tostring(rd.fert), tostring(rd.weeds), tostring((rd.water or 0) < 95)))
                shown = true
            end
            if not shown then
                for _, s in ipairs(Stores) do
                    if #(pc - vector3(s.x, s.y, s.z)) < 2.4 then
                        wait = 250
                        hint(s.label, { { w('store'), function() local d = lib.callback.await('lv:store', false) if d then openUI('store', d) end end } }, 's' .. s.id)
                        shown = true break
                    end
                end
            end
            if not shown and IsEntityInWater(ped) and not IsPedSwimming(ped) then
                wait = 300
                hint(w('fill'), { { w('fill'), fill } }, 'water')
                shown = true
            end
            if not shown then hint(nil) end
        end
        Wait(wait)
    end
end)
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for id in pairs(Plants) do clearField(id) end
    for _, e in pairs(StorePeds) do if DoesEntityExist(e) then DeleteEntity(e) end end
    clearBlips()
    hint(nil)
    if uiOpen then SetNuiFocus(false, false) end
end)
