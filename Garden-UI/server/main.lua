-- Garden-UI server API and standalone commands.
local function player(src)
    return GardenSrv and GardenSrv.player(src) or nil
end

-- The bridge calls these exports by name.  Keep the names stable: third-party
-- Garden resources rely on this small API.
exports('GetItems', function(id) return GardenStore.GetItems(id) end)
exports('GetMoney', function(id) return GardenStore.GetMoney(id) end)
exports('AddMoney', function(id, kind, amount) return GardenStore.AddMoney(id, kind, amount) end)
exports('GetMeta', function(id) return GardenStore.GetMeta(id) end)
exports('SetMeta', function(id, key, value) return GardenStore.SetMeta(id, key, value) end)
exports('AddItem', function(id, name, amount, info) return GardenStore.AddItem(id, name, amount, info) end)
exports('RemoveItem', function(id, name, amount, slot) return GardenStore.RemoveItem(id, name, amount, slot) end)
exports('SetItemInfo', function(id, slot, info) return GardenStore.SetItemInfo(id, slot, info) end)
exports('ClearItems', function(id) return GardenStore.ClearItems(id) end)
exports('RegisterItems', function(definitions) return GardenStore.RegisterItems(definitions) end)
exports('ItemDef', function(name) return GardenStore.ItemDef(name) end)
exports('AllItems', function() return GardenStore.AllItems() end)
exports('MarkUsable', function(name) return GardenStore.MarkUsable(name) end)
exports('UseItem', function(src, name, slot) return GardenStore.UseItem(src, name, slot) end)
exports('Player', player)
exports('GetPlayer', player)
exports('PlayerIds', function() return GardenStore.PlayerIds() end)
exports('PlayerRecord', function(id)
    local record = GardenStore.PlayerRecord(id)
    return record and GardenSrv.copy(record) or nil
end)
exports('IsAdmin', function(src, permission) return GardenSrv.isAdmin(src, permission) end)
exports('Notify', function(src, text, kind, duration) return GardenSrv.notify(src, text, kind, duration) end)

-- Namespaced persistent data for resource-specific servers.  The key is
-- scoped by the calling resource's own KVP partition.
exports('DataGet', function(key, fallback)
    return GardenSrv and GardenSrv.dataGet(key, fallback) or fallback
end)
exports('DataSet', function(key, value) return GardenSrv and GardenSrv.dataSet(key, value) or false end)
exports('DataDelete', function(key) return GardenSrv and GardenSrv.dataDelete(key) or false end)

if GardenFW ~= 'rsg' and GardenFW ~= 'vorp' then
    GardenSrv.command(Config.StandaloneUseCommand or 'usar', function(src, args)
        local name = args and (args[1] or args.name)
        if not name then
            GardenSrv.notify(src, 'Usage: /' .. (Config.StandaloneUseCommand or 'usar') .. ' <item>', 'error')
            return
        end
        if not GardenStore.UseItem(src, name) then
            GardenSrv.notify(src, 'This item cannot be used.', 'error')
        end
    end, false)

    GardenSrv.command(Config.StandaloneBagCommand or 'bolsa', function(src)
        local items = GardenSrv.items(src)
        if not next(items) then
            GardenSrv.notify(src, 'Your bag is empty.', 'info')
            return
        end
        local lines = {}
        for _, item in pairs(items) do
            lines[#lines + 1] = ('%s x%s'):format(item.label or item.name, item.amount or item.count or 1)
        end
        GardenSrv.notify(src, table.concat(lines, '\n'), 'info', 6000)
    end, false)
end

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then GardenSrv.log('standalone store stopped') end
end)
