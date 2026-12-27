-- Shared server-side utilities for Garden resources.
-- This file is loaded into the consuming resource; it does not implement any
-- resource gameplay. Framework operations are attempted only when the shipped
-- bridge/core.lua or the active framework actually provides them.
if GardenSrv then return end
if not IsDuplicityVersion() then return end

GardenSrv = { _callbacks = {}, _events = {}, _commands = {} }
local RES = GetCurrentResourceName()
local DATA_PREFIX = 'garden:data:' .. tostring(RES) .. ':'

local function isTable(value) return type(value) == 'table' end
local function number(value, fallback)
    value = tonumber(value)
    return value == nil and fallback or value
end
local function started(resource)
    return GetResourceState and GetResourceState(resource) == 'started'
end

local function copy(value, seen)
    if type(value) ~= 'table' then return value end
    seen = seen or {}
    if seen[value] then return nil end
    seen[value] = true
    local result = {}
    for key, item in pairs(value) do
        local newKey, newItem = copy(key, seen), copy(item, seen)
        if newKey ~= nil and newItem ~= nil then result[newKey] = newItem end
    end
    seen[value] = nil
    return result
end
GardenSrv.copy = copy

function GardenSrv.log(message)
    print(('^2[%s]^7 %s'):format(RES, tostring(message)))
end

function GardenSrv.identifier(src)
    src = tonumber(src)
    if not src then return nil end
    local ok, identifier = pcall(function()
        return GetPlayerIdentifierByType and GetPlayerIdentifierByType(src, 'license') or nil
    end)
    if ok and identifier and identifier ~= '' then return identifier end
    local okIds, identifiers = pcall(function()
        return GetPlayerIdentifiers and GetPlayerIdentifiers(src) or {}
    end)
    if okIds and isTable(identifiers) then
        for _, value in ipairs(identifiers) do
            if value and value ~= '' then return value end
        end
    end
    return nil
end

local function storeCall(method, ...)
    local args = table.pack(...)
    if RES == 'Garden-UI' and GardenStore and GardenStore[method] then
        local ok, a, b = pcall(function() return GardenStore[method](table.unpack(args, 1, args.n)) end)
        if ok then return a, b end
        return nil
    end
    if not started('Garden-UI') then return nil end
    local ok, a, b = pcall(function()
        return exports['Garden-UI'][method](exports['Garden-UI'], table.unpack(args, 1, args.n))
    end)
    if ok then return a, b end
    return nil
end

local function fallbackId(src)
    local identifier = GardenSrv.identifier(src)
    return identifier and ('lic:' .. identifier) or ('src:' .. tostring(src))
end

function GardenSrv.player(src)
    src = tonumber(src)
    if not src then return nil end

    if GardenCore and GardenCore.Functions and GardenCore.Functions.GetPlayer then
        local ok, player = pcall(function() return GardenCore.Functions.GetPlayer(src) end)
        if ok and isTable(player) then return player end
    end
    if started('rsg-core') then
        local ok, core = pcall(function() return exports['rsg-core']:GetCoreObject() end)
        if ok and core and core.Functions and core.Functions.GetPlayer then
            local playerOk, player = pcall(function() return core.Functions.GetPlayer(src) end)
            if playerOk and isTable(player) then return player end
        end
    end
    if RES ~= 'Garden-UI' and started('Garden-UI') then
        local ok, player = pcall(function() return exports['Garden-UI']:Player(src) end)
        if ok and isTable(player) then return player end
    end

    -- Standalone fallback. Read the real Garden-UI record when available; do
    -- not manufacture a zero-money/empty-inventory player over a saved record.
    local id = fallbackId(src)
    local data = {
        source = src, citizenid = id, cid = id, license = GardenSrv.identifier(src),
        name = GetPlayerName(src) or ('Player ' .. tostring(src)),
        money = { cash = 0, bank = 0, gold = 0, bloodmoney = 0 },
        metadata = {}, items = {},
        job = { name = 'unemployed', label = 'Unemployed', grade = { level = 0, name = '0' } },
    }
    local money = storeCall('GetMoney', id)
    if isTable(money) then data.money = money end
    local metadata = storeCall('GetMeta', id)
    if isTable(metadata) then data.metadata = metadata end
    local items = storeCall('GetItems', id)
    if isTable(items) then data.items = items end
    return { PlayerData = data, Functions = {} }
end

function GardenSrv.data(src)
    local player = GardenSrv.player(src)
    return player and (player.PlayerData or player) or nil
end

function GardenSrv.citizenId(src)
    src = tonumber(src)
    if not src then return nil end
    local data = GardenSrv.data(src)
    if data and (data.citizenid or data.cid) then return tostring(data.citizenid or data.cid) end
    return fallbackId(src)
end

local function playerFunction(player, name)
    return player and isTable(player.Functions) and player.Functions[name] or nil
end

-- RSG's Player.Functions table contains closures over the player object:
-- AddMoney(type, amount, reason), RemoveItem(name, amount, slot), etc. The
-- Garden-UI VORP/standalone bridge uses the same closure convention. Do not
-- prepend the player object as a self argument; doing so shifts every argument.
-- Never retry a failed mutation with another calling convention: the first
-- call may already have changed state before raising an error.
local function callPlayer(player, name, ...)
    local fn = playerFunction(player, name)
    if not fn then return nil, false end
    local args = table.pack(...)
    local ok, a, b = pcall(function()
        return fn(table.unpack(args, 1, args.n))
    end)
    if ok then return a, true end
    return nil, false
end

local function playerResult(result, ok, allowNil)
    if not ok or result == false then return false end
    if result == nil and not allowNil then return false end
    return true
end

local function configuredJobAllowed(data, jobs)
    if not isTable(jobs) or not data or not data.job then return false end
    local name = data.job.name
    local grade = number(data.job.grade and data.job.grade.level, 0)
    for key, value in pairs(jobs) do
        if type(key) == 'string' and key == name and type(value) == 'number' and grade >= value then return true end
        if type(value) == 'string' and value == name then return true end
        if type(key) == 'number' and type(value) == 'string' and value == name then return true end
    end
    return false
end

function GardenSrv.isAdmin(src, permission)
    src = tonumber(src)
    if not src then return false end
    if src == 0 then return true end
    permission = permission or 'admin'
    if GardenCore and GardenCore.Functions and GardenCore.Functions.HasPermission then
        local ok, allowed = pcall(function() return GardenCore.Functions.HasPermission(src, permission) end)
        if ok and allowed then return true end
    end
    if IsPlayerAceAllowed then
        local okCommand, commandAllowed = pcall(function() return IsPlayerAceAllowed(src, 'command') end)
        local okGarden, gardenAllowed = pcall(function() return IsPlayerAceAllowed(src, 'garden.' .. tostring(permission)) end)
        local okConfig, configAllowed = false, false
        if Config and type(Config.AdminAce) == 'string' and Config.AdminAce ~= '' then
            okConfig, configAllowed = pcall(function() return IsPlayerAceAllowed(src, Config.AdminAce) end)
        end
        if (okCommand and commandAllowed) or (okGarden and gardenAllowed) or (okConfig and configAllowed) then return true end
    end
    local data = GardenSrv.data(src)
    if configuredJobAllowed(data, Config and Config.AdminJobs) then return true end
    if data then
        local job = data.job and data.job.name
        local groups = data.groups or data.group
        if type(groups) == 'string' then groups = { groups } end
        if isTable(groups) then
            for _, group in ipairs(Config and Config.AdminGroups or { 'admin', 'god', 'superadmin' }) do
                for _, actual in ipairs(groups) do if actual == group then return true end end
            end
        end
        -- These are the roles used by the shipped Garden configurations. Do
        -- not treat an arbitrary unemployed/test player as staff.
        return job == 'admin' or job == 'god' or job == 'superadmin'
    end
    return false
end

-- Resource-specific staff check, including the ACE/group/job tables shipped in
-- each config. Resources can use this instead of duplicating permission logic.
function GardenSrv.staff(src, config)
    config = config or Config or {}
    if GardenSrv.isAdmin(src, 'admin') then return true end
    if IsPlayerAceAllowed and type(config.AdminAce) == 'string' and config.AdminAce ~= '' then
        local ok, allowed = pcall(function() return IsPlayerAceAllowed(src, config.AdminAce) end)
        if ok and allowed then return true end
    end
    local data = GardenSrv.data(src)
    if configuredJobAllowed(data, config.AdminJobs) then return true end
    if GardenCore and GardenCore.Functions and GardenCore.Functions.HasPermission then
        for _, group in ipairs(config.AdminGroups or {}) do
            local ok, allowed = pcall(function() return GardenCore.Functions.HasPermission(src, group) end)
            if ok and allowed then return true end
        end
    end
    return false
end

function GardenSrv.notify(src, text, kind, duration)
    src = tonumber(src)
    if not src or text == nil then return false end
    local player = GardenSrv.player(src)
    if playerFunction(player, 'Notify') then
        local result, ok = callPlayer(player, 'Notify', tostring(text), kind or 'info', duration)
        if playerResult(result, ok, true) then return true end
    end
    TriggerClientEvent('garden-ui:client:notify', src, {
        description = tostring(text), type = kind or 'info', duration = number(duration, nil),
    })
    return true
end

function GardenSrv.money(src, kind)
    src = tonumber(src)
    if not src then return 0 end
    kind = kind or 'cash'
    local player = GardenSrv.player(src)
    if playerFunction(player, 'GetMoney') then
        local value, ok = callPlayer(player, 'GetMoney', kind)
        if ok and type(value) == 'number' then return value end
    end
    local data = player and (player.PlayerData or player) or nil
    if data and isTable(data.money) and data.money[kind] ~= nil then return number(data.money[kind], 0) end
    local value = storeCall('GetMoney', GardenSrv.citizenId(src))
    if isTable(value) then return number(value[kind], 0) end
    return 0
end

function GardenSrv.addMoney(src, kind, amount, reason)
    src = tonumber(src)
    amount = number(amount, 0)
    if not src or amount <= 0 then return false end
    kind = kind or 'cash'
    local player = GardenSrv.player(src)
    if playerFunction(player, 'AddMoney') then
        local result, ok = callPlayer(player, 'AddMoney', kind, amount, reason)
        return playerResult(result, ok, false)
    end
    local id = GardenSrv.citizenId(src)
    if not id then return false end
    local result = storeCall('AddMoney', id, kind, amount)
    return result ~= false and result ~= nil
end

function GardenSrv.removeMoney(src, kind, amount, reason)
    src = tonumber(src)
    amount = number(amount, 0)
    if not src or amount <= 0 or GardenSrv.money(src, kind or 'cash') < amount then return false end
    kind = kind or 'cash'
    local player = GardenSrv.player(src)
    if playerFunction(player, 'RemoveMoney') then
        local result, ok = callPlayer(player, 'RemoveMoney', kind, amount, reason)
        return playerResult(result, ok, false)
    end
    if playerFunction(player, 'SetMoney') then
        local result, ok = callPlayer(player, 'SetMoney', kind, GardenSrv.money(src, kind) - amount)
        return playerResult(result, ok, false)
    end
    -- The standalone store implements signed AddMoney. Never route a negative
    -- amount through GardenSrv.addMoney, which intentionally rejects it.
    if GardenFW == 'standalone' then
        local result = storeCall('AddMoney', GardenSrv.citizenId(src), kind, -amount)
        return result ~= false and result ~= nil
    end
    return false
end

function GardenSrv.items(src)
    src = tonumber(src)
    if not src then return {} end
    if GardenInv and GardenInv.GetInventory then
        local ok, value = pcall(function() return GardenInv:GetInventory(src) end)
        if ok and isTable(value) then return value end
    end
    local data = GardenSrv.data(src)
    if data and isTable(data.items) then return data.items end
    local value = storeCall('GetItems', GardenSrv.citizenId(src))
    return isTable(value) and value or {}
end

function GardenSrv.itemCount(src, name)
    src = tonumber(src)
    if not src or not name then return 0 end
    if GardenInv and GardenInv.GetItemCount then
        local ok, value = pcall(function() return GardenInv:GetItemCount(src, name) end)
        if ok and type(value) == 'number' then return value end
    end
    local total = 0
    for _, item in pairs(GardenSrv.items(src)) do
        if isTable(item) and item.name == name then total = total + number(item.amount or item.count, 0) end
    end
    return total
end

function GardenSrv.hasItem(src, name, amount)
    return GardenSrv.itemCount(src, name) >= number(amount, 1)
end

function GardenSrv.addItem(src, name, amount, info)
    src = tonumber(src)
    amount = number(amount, 1)
    if not src or not name or name == '' or amount <= 0 then return false end
    info = isTable(info) and copy(info) or {}
    -- RSG's current player item methods are closures, not colon methods. Use
    -- the inventory API directly; it has one consistent target/name/amount
    -- signature on RSG, VORP and the standalone adapter.
    if GardenInv and GardenInv.AddItem then
        local ok, result = pcall(function() return GardenInv:AddItem(src, name, amount, nil, info) end)
        if ok then return result ~= false and result ~= nil end
    end
    local player = GardenSrv.player(src)
    if playerFunction(player, 'AddItem') then
        local result, ok = callPlayer(player, 'AddItem', name, amount, nil, info)
        return playerResult(result, ok, false)
    end
    local id = GardenSrv.citizenId(src)
    if not id then return false end
    local result = storeCall('AddItem', id, name, amount, info)
    return result ~= false and result ~= nil
end

function GardenSrv.removeItem(src, name, amount, slot)
    src = tonumber(src)
    amount = number(amount, 1)
    if not src or not name or name == '' or amount <= 0 or not GardenSrv.hasItem(src, name, amount) then return false end
    if GardenInv and GardenInv.RemoveItem then
        local ok, result = pcall(function() return GardenInv:RemoveItem(src, name, amount, slot) end)
        if ok then return result ~= false and result ~= nil end
    end
    local player = GardenSrv.player(src)
    if playerFunction(player, 'RemoveItem') then
        local result, ok = callPlayer(player, 'RemoveItem', name, amount, slot)
        return playerResult(result, ok, false)
    end
    local id = GardenSrv.citizenId(src)
    if not id then return false end
    local result = storeCall('RemoveItem', id, name, amount, slot)
    return result ~= false and result ~= nil
end

function GardenSrv.meta(src)
    local data = GardenSrv.data(src)
    if data and isTable(data.metadata) then return data.metadata end
    local value = storeCall('GetMeta', GardenSrv.citizenId(src))
    return isTable(value) and value or {}
end

function GardenSrv.setMeta(src, key, value)
    src = tonumber(src)
    if not src or not key or key == '' then return false end
    local player = GardenSrv.player(src)
    if playerFunction(player, 'SetMetaData') then
        local result, ok = callPlayer(player, 'SetMetaData', key, value)
        return playerResult(result, ok, true)
    end
    if playerFunction(player, 'SetMetadata') then
        local result, ok = callPlayer(player, 'SetMetadata', key, value)
        return playerResult(result, ok, true)
    end
    local id = GardenSrv.citizenId(src)
    if not id then return false end
    local result = storeCall('SetMeta', id, key, value)
    return result ~= false and result ~= nil
end

function GardenSrv.dataGet(key, fallback)
    if not key or key == '' then return copy(fallback) end
    local ok, raw = pcall(function() return GetResourceKvpString(DATA_PREFIX .. key) end)
    if not ok or not raw or raw == '' then return copy(fallback) end
    local decoded, value = pcall(json.decode, raw)
    return decoded and value or copy(fallback)
end

function GardenSrv.dataSet(key, value)
    if not key or key == '' then return false end
    if value == nil then return GardenSrv.dataDelete(key) end
    local ok, encoded = pcall(function() return json.encode(value) end)
    if not ok or not encoded then return false end
    local writeOk = pcall(function() SetResourceKvp(DATA_PREFIX .. key, encoded) end)
    return writeOk
end

function GardenSrv.dataDelete(key)
    if not key or key == '' then return false end
    local full = DATA_PREFIX .. key
    if DeleteResourceKvp then return pcall(function() DeleteResourceKvp(full) end) end
    return pcall(function() SetResourceKvp(full, '') end)
end

function GardenSrv.dataUpdate(key, fallback, mutator)
    local value = GardenSrv.dataGet(key, fallback)
    if type(mutator) ~= 'function' then return value end
    local ok, result = pcall(mutator, value)
    if not ok then return nil end
    if result ~= nil then value = result end
    if not GardenSrv.dataSet(key, value) then return nil end
    return value
end

function GardenSrv.callback(name, handler)
    if not name or type(handler) ~= 'function' or GardenSrv._callbacks[name] then return false end
    if not lib or not lib.callback or not lib.callback.register then
        GardenSrv.log('ox_lib callback support is required for ' .. tostring(name))
        return false
    end
    lib.callback.register(name, function(src, ...)
        local results = table.pack(pcall(handler, tonumber(src) or src, ...))
        if not results[1] then
            GardenSrv.log(('callback %s failed: %s'):format(tostring(name), tostring(results[2])))
            return nil
        end
        return table.unpack(results, 2, results.n)
    end)
    GardenSrv._callbacks[name] = true
    return true
end

function GardenSrv.event(name, handler)
    if not name or type(handler) ~= 'function' or GardenSrv._events[name] then return false end
    RegisterNetEvent(name)
    AddEventHandler(name, function(...)
        local src = tonumber(source)
        local ok, err
        if src and src > 0 and GetPlayerName(src) then
            ok, err = pcall(handler, src, ...)
        else
            ok, err = pcall(handler, ...)
        end
        if not ok then GardenSrv.log(('event %s failed: %s'):format(tostring(name), tostring(err))) end
    end)
    GardenSrv._events[name] = true
    return true
end

function GardenSrv.localEvent(name, handler)
    if not name or type(handler) ~= 'function' then return false end
    AddEventHandler(name, function(...)
        local ok, err = pcall(handler, ...)
        if not ok then GardenSrv.log(('event %s failed: %s'):format(tostring(name), tostring(err))) end
    end)
    return true
end

function GardenSrv.command(name, handler, adminOnly)
    if not name or type(handler) ~= 'function' or GardenSrv._commands[name] then return false end
    RegisterCommand(name, function(src, args)
        src = tonumber(src) or src
        if adminOnly and src ~= 0 and not GardenSrv.isAdmin(src, 'admin') then
            GardenSrv.notify(src, 'You do not have permission to use this command.', 'error')
            return
        end
        local ok, err = pcall(handler, src, args or {})
        if not ok then GardenSrv.log(('command /%s failed: %s'):format(tostring(name), tostring(err))) end
    -- Permission is enforced by GardenSrv.isAdmin above. FiveM's restricted
    -- flag would additionally require the command ACE and exclude the
    -- job-based tester/admin roles shipped in these configurations.
    end, false)
    GardenSrv._commands[name] = true
    return true
end

function GardenSrv.position(src)
    src = tonumber(src)
    if not src or not GetPlayerPed then return nil end
    local ok, ped = pcall(function() return GetPlayerPed(src) end)
    if not ok or not ped then return nil end
    local coordsOk, coords = pcall(function() return GetEntityCoords(ped) end)
    if not coordsOk or not coords then return nil end
    local headingOk, heading = pcall(function() return GetEntityHeading(ped) end)
    return { x = coords.x, y = coords.y, z = coords.z, h = headingOk and heading or 0 }
end
