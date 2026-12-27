-- Persistent model assignments for Garden-UI 3D shop previews.
GardenModels = GardenModels or {}
local KEY = 'gardenui:models:v1'

local function blank() return { shops = {} } end
local function load()
    local ok, raw = pcall(function() return GetResourceKvpString(KEY) end)
    if not ok or not raw or raw == '' then return blank() end
    local decoded, value = pcall(json.decode, raw)
    if not decoded or type(value) ~= 'table' then return blank() end
    value.shops = type(value.shops) == 'table' and value.shops or {}
    return value
end
local function save(data) SetResourceKvp(KEY, json.encode(data or blank())) end

local function shop(data, key, create)
    key = key and tostring(key) or nil
    if not key then return nil end
    data.shops[key] = data.shops[key] or (create and { models = {}, on = false } or nil)
    local value = data.shops[key]
    if value then value.models = type(value.models) == 'table' and value.models or {} end
    return value
end

local function validSpot(spot)
    if spot == false or spot == nil then return false end
    if type(spot) ~= 'table' then return nil end
    local x, y, z = tonumber(spot.x), tonumber(spot.y), tonumber(spot.z)
    if not x or not y or not z then return nil end
    return { x = x, y = y, z = z, h = (tonumber(spot.h) or 0) % 360 }
end

function GardenModels.Get(key)
    local data = load()
    local value = shop(data, key, false) or {}
    return {
        spot = value.spot,
        on = value.on == true,
        models = GardenSrv.copy(value.models or {}),
    }
end

function GardenModels.SetModel(key, item, model)
    if not key or not item or type(model) ~= 'string' or model == '' or #model > 128 then return false end
    local data = load()
    local value = shop(data, key, true)
    value.models[tostring(item)] = model
    save(data)
    return true
end

function GardenModels.SetOn(key, enabled)
    if not key then return false end
    local data = load()
    local value = shop(data, key, true)
    value.on = enabled == true
    save(data)
    return true
end

function GardenModels.SetSpot(key, spot)
    if not key then return false end
    local clean = validSpot(spot)
    if clean == nil then return false end
    local data = load()
    local value = shop(data, key, true)
    value.spot = clean or nil
    save(data)
    return true
end

function GardenModels.Search(query)
    query = tostring(query or ''):lower()
    local out = {}
    local definitions = GardenStore.AllItems()
    for name, definition in pairs(definitions) do
        if type(definition) == 'table' and (query == '' or tostring(name):lower():find(query, 1, true) or tostring(definition.label or ''):lower():find(query, 1, true)) then
            out[#out + 1] = {
                item = name,
                label = definition.label or name,
                model = definition.model,
                image = definition.image,
            }
        end
    end
    table.sort(out, function(a, b) return tostring(a.label) < tostring(b.label) end)
    if #out > 50 then
        local trimmed = {}
        for i = 1, 50 do trimmed[i] = out[i] end
        return trimmed
    end
    return out
end
