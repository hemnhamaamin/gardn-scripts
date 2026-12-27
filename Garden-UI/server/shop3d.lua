-- Server callbacks for the 3D shop-preview editor.
local editing = {}
local function staff(src) return GardenSrv.isAdmin(src, 'admin') end

GardenSrv.callback('garden3d:get', function(src, key, names)
    local value = GardenModels.Get(key)
    local models = {}
    for _, name in ipairs(names or {}) do
        local model = value.models[name]
        if not model then
            local definition = GardenStore.ItemDef(name)
            model = type(definition) == 'table' and definition.model or nil
        end
        if model then models[name] = model end
    end
    return { models = models, spot = value.spot, on = value.on, staff = staff(src) }
end)

GardenSrv.callback('garden3d:edit', function(src, key, items)
    if not staff(src) then return nil end
    editing[src] = key
    local value = GardenModels.Get(key)
    local list = {}
    for _, name in ipairs(items or {}) do
        local definition = GardenStore.ItemDef(name) or {}
        list[#list + 1] = {
            item = name,
            label = definition.label or name,
            model = value.models[name] or definition.model or '',
            image = definition.image,
        }
    end
    return { spot = value.spot, on = value.on, items = list }
end)

GardenSrv.callback('garden3d:setModel', function(src, item, model)
    local key = editing[src]
    return staff(src) and key and GardenModels.SetModel(key, item, model) or false
end)

GardenSrv.callback('garden3d:setOn', function(src, key, enabled)
    return staff(src) and GardenModels.SetOn(key, enabled) or false
end)

GardenSrv.callback('garden3d:setSpot', function(src, key, spot)
    return staff(src) and GardenModels.SetSpot(key, spot) or false
end)

GardenSrv.callback('garden3d:search', function(src, query)
    return GardenModels.Search(query)
end)
