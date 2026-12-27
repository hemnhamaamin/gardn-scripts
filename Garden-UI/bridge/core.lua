-- ============================================================================
--  Garden Studios · ponte de frameworks / framework bridge
--  Usada por todos os scripts Garden: shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', ... }
--  RSG Core  -> usa o núcleo de verdade (nada muda)
--  VORP Core -> traduz as chamadas para o VORP (vorp_core + vorp_inventory)
--  Standalone -> guarda dinheiro, itens e dados no Garden-UI (KVP), sem framework
--
--  Globais criadas / globals:
--    GardenFW    'rsg' | 'vorp' | 'standalone'
--    GardenCore  mesmo formato do RSGCore (Functions, Shared, PlayerData)
--    GardenInv   mesmo formato das exports do rsg-inventory (GardenInv:AddItem(src, ...))
--    GardenItems AddItem / AddItems / UpdateItem / RemoveItem do cadastro de itens
-- ============================================================================
if GardenCore and GardenInv then return end

local SERVER = IsDuplicityVersion()
local RES = GetCurrentResourceName()
local function ligado(r) local s = GetResourceState(r) return s == 'started' or s == 'starting' end

GardenFW = (ligado('rsg-core') and 'rsg') or (ligado('vorp_core') and 'vorp') or 'standalone'
-- pasta das imagens dos itens do inventário / inventory item images folder
GardenImagePath = (GardenFW == 'vorp') and 'nui://vorp_inventory/html/img/items/' or 'nui://rsg-inventory/html/images/'

-- ---------------------------------------------------------------------------
-- RSG: tudo passa direto para o rsg-core / rsg-inventory
-- ---------------------------------------------------------------------------
local function proxy(res)
    return setmetatable({}, { __index = function(t, k)
        local f = function(_, ...) return exports[res][k](exports[res], ...) end
        rawset(t, k, f) return f
    end })
end

if GardenFW == 'rsg' and SERVER then
    local ok, core = pcall(function() return exports['rsg-core']:GetCoreObject() end)
    if ok then GardenCore = core end
    GardenInv = proxy('rsg-inventory')
    GardenItems = proxy('rsg-core')
    -- The client adapter uses this same resource-local callback when the RSG
    -- core object does not expose a synchronous GetPlayerData function.
    if lib and lib.callback and GardenCore and GardenCore.Functions then
        lib.callback.register('garden:core:pd:' .. RES, function(src)
            local player = GardenCore.Functions.GetPlayer and GardenCore.Functions.GetPlayer(src)
            return player and player.PlayerData or nil
        end)
    end
    return
end
if GardenFW == 'rsg' then
    local ok, core = pcall(function() return exports['rsg-core']:GetCoreObject() end)
    if ok then GardenCore = core end
end

-- ---------------------------------------------------------------------------
-- Comum (VORP e standalone)
-- ---------------------------------------------------------------------------
local UI = 'Garden-UI'
local function ui(fn, ...)
    if RES == UI and GardenStore and GardenStore[fn] then return GardenStore[fn](...) end
    local args = table.pack(...)
    local ok, a, b = pcall(function()
        return exports[UI][fn](exports[UI], table.unpack(args, 1, args.n))
    end)
    if ok then return a, b end
    return nil
end
local function resultOk(value) return value ~= nil and value ~= false end

local itemCache = {}
local SharedItems = setmetatable({}, {
    __index = function(_, k)
        if k == nil then return nil end
        local v = itemCache[k]
        if v == nil then v = ui('ItemDef', k) or false itemCache[k] = v end
        return v or nil
    end,
    __newindex = function(_, k, v)
        itemCache[k] = v
        if SERVER and v then ui('RegisterItems', { [k] = v }) end
    end,
    __pairs = function() return next, ui('AllItems') or {}, nil end,
})
local SharedJobs = setmetatable({}, { __index = function(_, k)
    if type(k) ~= 'string' then return nil end
    return { label = k, grades = { ['0'] = { name = k } } }
end })

if not GardenCore then
    GardenCore = { Functions = {}, Shared = { Items = SharedItems, Jobs = SharedJobs, Weapons = {} }, Config = {}, Framework = GardenFW }
end
GardenCore.Functions = GardenCore.Functions or {}
GardenCore.Shared = GardenCore.Shared or { Items = SharedItems, Jobs = SharedJobs, Weapons = {} }
GardenCore.Config = GardenCore.Config or {}
GardenCore.Framework = GardenCore.Framework or GardenFW

-- ===========================================================================
-- SERVIDOR
-- ===========================================================================
if SERVER then
    local VORP = nil
    local VINV = 'vorp_inventory'
    if GardenFW == 'vorp' then
        local ok, c = pcall(function() return exports.vorp_core:GetCore() end)
        if ok then VORP = c end
    end

    local function licenca(src)
        return (GetPlayerIdentifierByType and GetPlayerIdentifierByType(src, 'license'))
            or (GetPlayerIdentifiers(src) or {})[1] or ('src:' .. tostring(src))
    end
    local function personagem(src)
        if not VORP then return nil end
        local u = VORP.getUser and VORP.getUser(src)
        return u and u.getUsedCharacter, u
    end
    -- id do personagem (o "citizenid" dos scripts)
    local function idDe(src)
        if GardenFW == 'vorp' then
            local c = personagem(src)
            if c and c.charIdentifier then return tostring(c.charIdentifier) end
            return nil
        end
        return 'lic:' .. licenca(src)
    end

    -- itens no formato do rsg-inventory: { name, label, amount, info, slot, weight, type, image }
    local function normalizeVorpItem(it, fallbackSlot)
        if type(it) ~= 'table' or not it.name then return nil end
        local id = it.id or it.mainid or it.crafted_id
        local slot = tonumber(it.slot) or tonumber(id) or tonumber(fallbackSlot) or fallbackSlot
        local amount = tonumber(it.amount or it.count) or 1
        return {
            name = it.name, label = it.label or it.name, amount = amount, count = amount,
            info = type(it.info) == 'table' and it.info or (type(it.metadata) == 'table' and it.metadata or {}),
            slot = slot, weight = tonumber(it.weight) or 0, type = it.type or 'item',
            image = it.image or (it.name .. '.png'), id = id,
        }
    end
    local function normalizeVorpList(lista)
        local out = {}
        if type(lista) ~= 'table' then return out end
        local index = 0
        for key, it in pairs(lista) do
            index = index + 1
            local item = normalizeVorpItem(it, tonumber(key) or index)
            if item then out[item.slot or index] = item end
        end
        return out
    end
    local function itensVorp(src)
        local ok, lista = pcall(function() return exports[VINV]:getUserInventoryItems(src) end)
        return ok and normalizeVorpList(lista) or {}
    end
    local function itensDe(src)
        if GardenFW == 'vorp' then return itensVorp(src) end
        return ui('GetItems', idDe(src)) or {}
    end

    local function dinheiroVorp(c, tipo)
        if tipo == 'gold' then return tonumber(c.gold) or 0 end
        if tipo == 'rol' or tipo == 'bloodmoney' then return tonumber(c.rol) or 0 end
        return tonumber(c.money) or 0
    end
    local function moedaVorp(tipo) if tipo == 'gold' then return 1 elseif tipo == 'rol' or tipo == 'bloodmoney' then return 2 end return 0 end

    local function montar(src)
        src = tonumber(src)
        if not src or not GetPlayerName(src) then return nil end
        local id = idDe(src)
        if not id then return nil end
        local c = GardenFW == 'vorp' and personagem(src) or nil
        local meta = ui('GetMeta', id) or {}
        local pd = { source = src, citizenid = id, cid = id, license = licenca(src), name = GetPlayerName(src) }
        if c then
            pd.charinfo = { firstname = c.firstname or GetPlayerName(src), lastname = c.lastname or '', birthdate = tostring(c.age or ''), gender = (c.isMale == false) and 1 or 0 }
            pd.job = { name = c.job or 'unemployed', label = c.jobLabel or c.job or 'unemployed', grade = { level = tonumber(c.jobGrade) or 0, name = tostring(c.jobGrade or 0) }, isboss = false, onduty = true, type = 'none' }
            pd.money = { cash = dinheiroVorp(c, 'cash'), bank = dinheiroVorp(c, 'cash'), gold = dinheiroVorp(c, 'gold'), bloodmoney = dinheiroVorp(c, 'rol') }
        else
            local nome = meta._nome or GetPlayerName(src) or ('#' .. src)
            local a, b = nome:match('^(%S+)%s*(.*)$')
            local job = meta._job or { name = 'unemployed', label = 'Unemployed', grade = { level = 0, name = '0' } }
            pd.charinfo = { firstname = a or nome, lastname = b or '', birthdate = meta._nasc or '', gender = 0 }
            pd.job = { name = job.name, label = job.label or job.name, grade = job.grade or { level = 0, name = '0' }, isboss = job.isboss == true, onduty = true, type = 'none' }
            local m = ui('GetMoney', id) or {}
            pd.money = { cash = m.cash or 0, bank = m.bank or 0, gold = m.gold or 0, bloodmoney = m.bloodmoney or 0 }
        end
        pd.gang = { name = 'none', label = 'None', grade = { level = 0 } }
        pd.metadata = meta
        pd.items = itensDe(src)

        local P = { PlayerData = pd, Functions = {} }
        local F = P.Functions
        local function recarregar() local n = montar(src) if n then P.PlayerData = n.PlayerData end end

        function F.GetMoney(tipo) return pd.money[tipo or 'cash'] or 0 end
        function F.AddMoney(tipo, qtd, motivo)
            qtd = tonumber(qtd) or 0 if qtd <= 0 then return false end
            tipo = tipo or 'cash'
            local result
            if c then
                result = c.addCurrency(moedaVorp(tipo), qtd)
                if result == false then return false end
            else
                result = ui('AddMoney', id, tipo, qtd)
                if not resultOk(result) then return false end
            end
            pd.money[tipo] = (pd.money[tipo] or 0) + qtd
            TriggerEvent('RSGCore:Server:OnMoneyChange', src, tipo, qtd, 'add', motivo)
            return true
        end
        function F.RemoveMoney(tipo, qtd, motivo)
            qtd = tonumber(qtd) or 0 if qtd <= 0 then return false end
            tipo = tipo or 'cash'
            if (pd.money[tipo] or 0) < qtd then return false end
            local result
            if c then
                result = c.removeCurrency(moedaVorp(tipo), qtd)
                if result == false then return false end
            else
                result = ui('AddMoney', id, tipo, -qtd)
                if not resultOk(result) then return false end
            end
            pd.money[tipo] = (pd.money[tipo] or 0) - qtd
            TriggerEvent('RSGCore:Server:OnMoneyChange', src, tipo, qtd, 'remove', motivo)
            return true
        end
        function F.SetMoney(tipo, qtd)
            qtd = tonumber(qtd) or 0
            local atual = pd.money[tipo or 'cash'] or 0
            if qtd > atual then return F.AddMoney(tipo, qtd - atual) elseif qtd < atual then return F.RemoveMoney(tipo, atual - qtd) end
            return true
        end
        function F.AddItem(nome, qtd, slot, info) return GardenInv:AddItem(src, nome, qtd, slot, info) end
        function F.RemoveItem(nome, qtd, slot) return GardenInv:RemoveItem(src, nome, qtd, slot) end
        function F.GetItemByName(nome) for _, it in pairs(pd.items) do if it.name == nome then return it end end return nil end
        function F.GetItemsByName(nome) local r = {} for _, it in pairs(pd.items) do if it.name == nome then r[#r + 1] = it end end return r end
        function F.GetItemBySlot(slot) return pd.items[tonumber(slot)] end
        function F.HasItem(nome, qtd) return GardenInv:HasItem(src, nome, qtd) end
        function F.SetMetaData(k, v)
            local result = ui('SetMeta', id, k, v)
            if not resultOk(result) then return false end
            pd.metadata[k] = v
            return true
        end
        function F.GetMetaData(k) return pd.metadata[k] end
        function F.SetPlayerData(k, v)
            if k == 'metadata' and type(v) == 'table' then for a, b in pairs(v) do F.SetMetaData(a, b) end return end
            pd[k] = v
        end
        function F.SetJob(job, grau)
            grau = tonumber(grau) or 0
            if c then pcall(function() c.setJob(job) c.setJobGrade(grau) end)
            else ui('SetMeta', id, '_job', { name = job, label = job, grade = { level = grau, name = tostring(grau) } }) end
            recarregar()
            TriggerEvent('RSGCore:Server:OnJobUpdate', src, P.PlayerData.job)
            TriggerClientEvent('RSGCore:Client:OnJobUpdate', src, P.PlayerData.job)
            return true
        end
        function F.SetJobDuty() return true end
        function F.GetIdentifier(tipo) return GetPlayerIdentifierByType(src, tipo or 'license') end
        function F.Save() return true end
        function F.UpdatePlayerData() end
        return P
    end

    local Fn = GardenCore.Functions
    function Fn.GetPlayer(src) return montar(src) end
    function Fn.GetPlayers() local r = {} for _, s in ipairs(GetPlayers()) do r[#r + 1] = tonumber(s) end return r end
    function Fn.GetPlayerByCitizenId(cid)
        cid = tostring(cid)
        for _, s in ipairs(GetPlayers()) do
            s = tonumber(s)
            if idDe(s) == cid then return montar(s) end
        end
        return nil
    end
    function Fn.GetOfflinePlayerByCitizenId(cid) return Fn.GetPlayerByCitizenId(cid) end
    function Fn.GetIdentifier(src, tipo) return GetPlayerIdentifierByType(src, tipo or 'license') end
    function Fn.GetSource(id) for _, s in ipairs(GetPlayers()) do if licenca(tonumber(s)) == id then return tonumber(s) end end return 0 end
    function Fn.HasPermission(src, perm)
        if src == 0 then return true end
        if IsPlayerAceAllowed(src, 'command') then return true end
        if type(perm) == 'table' then for _, p in ipairs(perm) do if Fn.HasPermission(src, p) then return true end end return false end
        if perm and IsPlayerAceAllowed(src, 'garden.' .. tostring(perm)) then return true end
        if VORP then
            local u = VORP.getUser and VORP.getUser(src)
            local g = u and (u.getGroup or (u.getUsedCharacter and u.getUsedCharacter.group))
            if g and (g == perm or g == 'admin' or g == 'superadmin' or g == 'god') then return true end
        end
        return false
    end
    function Fn.Notify(src, texto, tipo, dur)
        TriggerClientEvent('garden-ui:client:notify', src, { description = texto, type = tipo or 'inform', duration = dur })
    end

    -- itens usáveis
    function Fn.CreateUseableItem(nome, cb)
        if GardenFW == 'vorp' then
            local ok = pcall(function()
                exports[VINV]:registerUsableItem(nome, function(data)
                    local it = data and data.item or {}
                    cb(data.source, { name = nome, label = it.label, amount = tonumber(it.count) or 1, info = it.metadata or {}, slot = tonumber(it.id or it.mainid) or it.id, id = it.id })
                end, RES)
            end)
            if not ok then print(('^3[%s]^7 vorp_inventory sem registerUsableItem para %s'):format(RES, nome)) end
        else
            AddEventHandler('garden:core:use:' .. nome, function(src, it) cb(src, it) end)
            ui('MarkUsable', nome)
        end
    end
    function Fn.CanUseItem() return true end

    -- cadastro de itens
    GardenItems = {}
    function GardenItems:AddItem(nome, def)
        itemCache[nome] = def
        return resultOk(ui('RegisterItems', { [nome] = def }))
    end
    function GardenItems:AddItems(tab)
        for k, v in pairs(tab or {}) do itemCache[k] = v end
        return resultOk(ui('RegisterItems', tab))
    end
    function GardenItems:UpdateItem(nome, def) return GardenItems:AddItem(nome, def) end
    function GardenItems:RemoveItem(nome) itemCache[nome] = nil return true end

    -- inventário (mesmos nomes do rsg-inventory)
    GardenInv = {}
    local function isStash(id) return tostring(id or ''):sub(1, 6) == 'stash:' end
    local function stashId(id)
        id = tostring(id)
        return isStash(id) and id or ('stash:' .. id)
    end
    local function stashName(id) return tostring(id):sub(1, 6) == 'stash:' and tostring(id):sub(7) or tostring(id) end
    local function inventoryFor(src)
        if type(src) == 'number' then return itensDe(src) end
        return GardenInv:GetInventory(src) or {}
    end
    local function soma(src, nomes)
        if not nomes then return 0 end
        local tot, set = 0, {}
        if type(nomes) == 'table' then
            for k, v in pairs(nomes) do set[type(k) == 'number' and v or k] = true end
        else
            set[nomes] = true
        end
        for _, it in pairs(inventoryFor(src)) do
            if set[it.name] then tot = tot + (it.amount or it.count or 0) end
        end
        return tot
    end
    function GardenInv:GetItemCount(src, nomes) return soma(src, nomes) end
    function GardenInv:HasItem(src, nomes, qtd)
        qtd = tonumber(qtd) or 1
        if type(nomes) == 'table' and #nomes == 0 then
            for n, q in pairs(nomes) do if soma(src, n) < (tonumber(q) or 1) then return false end end
            return true
        end
        if type(nomes) == 'table' then
            for _, n in ipairs(nomes) do if soma(src, n) < qtd then return false end end
            return true
        end
        return soma(src, nomes) >= qtd
    end
    function GardenInv:GetItemsByName(src, nome)
        local r = {}
        for _, it in pairs(inventoryFor(src)) do if it.name == nome then r[#r + 1] = it end end
        return r
    end
    function GardenInv:GetItemByName(src, nome)
        for _, it in pairs(inventoryFor(src)) do if it.name == nome then return it end end
        return nil
    end
    function GardenInv:GetItemBySlot(src, slot)
        slot = tonumber(slot)
        for key, item in pairs(inventoryFor(src)) do
            if item.slot == slot or key == slot then return item end
        end
        return nil
    end
    function GardenInv:GetInventory(id)
        if type(id) == 'number' then return itensDe(id) end
        if GardenFW == 'vorp' then
            if not isStash(id) then return {} end
            local ok, items = pcall(function() return exports[VINV]:getCustomInventoryItems(stashName(id)) end)
            return ok and normalizeVorpList(items) or {}
        end
        -- Player records and stash records have different ids. Never turn a
        -- citizen/license id into a stash id implicitly.
        return ui('GetItems', tostring(id)) or {}
    end
    function GardenInv:CanAddItem(src, nome, qtd)
        if GardenFW == 'vorp' and type(src) == 'number' then
            local ok, result = pcall(function() return exports[VINV]:canCarryItem(src, nome, tonumber(qtd) or 1) end)
            return ok and result == true
        end
        return true
    end
    function GardenInv:AddItem(src, nome, qtd, slot, info, motivo)
        qtd = tonumber(qtd) or 1
        if qtd <= 0 then return false end
        if type(src) ~= 'number' then
            if GardenFW == 'standalone' then
                return resultOk(ui('AddItem', tostring(src), nome, qtd, info))
            end
            -- VORP's addItemsToCustomInventory requires a character owner in
            -- addition to the stash id. A bare stash id cannot supply it;
            -- fail explicitly rather than calling a nonexistent export or
            -- writing to the player's inventory by mistake.
            return false
        end
        if GardenFW == 'vorp' then
            local ok, result = pcall(function() return exports[VINV]:addItem(src, nome, qtd, info or {}) end)
            return ok and resultOk(result)
        end
        return resultOk(ui('AddItem', idDe(src), nome, qtd, info))
    end
    function GardenInv:RemoveItem(src, nome, qtd, slot, motivo)
        qtd = tonumber(qtd) or 1
        if qtd <= 0 then return false end
        if type(src) ~= 'number' then
            if GardenFW == 'standalone' then
                return resultOk(ui('RemoveItem', tostring(src), nome, qtd, slot))
            end
            if isStash(src) then
                local ok, result = pcall(function()
                    return exports[VINV]:removeItemFromCustomInventory(stashName(src), nome, qtd, tonumber(slot))
                end)
                return ok and resultOk(result)
            end
            return false
        end
        if GardenFW == 'vorp' then
            if slot then
                local it = GardenInv:GetItemBySlot(src, slot)
                if it and it.name == nome then
                    if qtd > (it.amount or it.count or 0) then return false end
                    if it.id then
                        local ok, result = pcall(function()
                            return exports[VINV]:subItemID(src, it.id, nil, nil, qtd)
                        end)
                        return ok and resultOk(result)
                    end
                end
            end
            if soma(src, nome) < qtd then return false end
            local ok, result = pcall(function() return exports[VINV]:subItem(src, nome, qtd) end)
            return ok and resultOk(result)
        end
        return resultOk(ui('RemoveItem', idDe(src), nome, qtd, slot))
    end
    function GardenInv:SetItemData(src, nome, chave, valor, slot)
        local it = GardenInv:GetItemBySlot(src, slot) or GardenInv:GetItemByName(src, nome)
        if not it or not it.id and GardenFW == 'vorp' then return false end
        local info = type(it.info) == 'table' and it.info or {}
        if chave == 'info' and type(valor) == 'table' then info = valor else info[chave] = valor end
        if GardenFW == 'vorp' then
            local ok, result = pcall(function()
                return exports[VINV]:setItemMetadata(src, it.id, info, it.amount or it.count or 1)
            end)
            return ok and resultOk(result)
        end
        return resultOk(ui('SetItemInfo', idDe(src), it.slot, info))
    end
    function GardenInv:OpenInventory(src, id, dados)
        if GardenFW == 'vorp' and id then
            local d = dados or {}
            local ok, result = pcall(function()
                if not exports[VINV]:isCustomInventoryRegistered(id) then
                    exports[VINV]:registerInventory({ id = id, name = d.label or id, limit = d.slots or d.maxweight or 50, acceptWeapons = true, shared = true, ignoreItemStackLimit = true })
                end
                return exports[VINV]:openInventory(src, id)
            end)
            -- openInventory returns nil on its normal asynchronous path, but
            -- an explicit false is a failure and must not be hidden by pcall.
            return ok and result ~= false
        end
        Fn.Notify(src, GardenFW == 'standalone' and 'Inventário de baú precisa de RSG ou VORP / Stash needs RSG or VORP' or id, 'error')
        return false
    end
    function GardenInv:OpenInventoryById(src, alvo)
        if GardenFW == 'vorp' then
            local ok, result = pcall(function() return exports[VINV]:openPlayerInventory({ source = src, target = alvo }) end)
            return ok and resultOk(result)
        end
        return false
    end
    function GardenInv:SaveStash() return true end
    function GardenInv:ClearStash(id)
        if GardenFW == 'vorp' then
            local ok, result = pcall(function() return exports[VINV]:deleteCustomInventory(stashName(id)) end)
            return ok and resultOk(result)
        end
        return resultOk(ui('ClearItems', stashId(id)))
    end

    -- dados do jogador para o cliente deste recurso
    CreateThread(function()
        while not lib or not lib.callback do Wait(100) end
        lib.callback.register('garden:core:pd:' .. RES, function(src)
            local p = montar(src)
            return p and p.PlayerData or nil
        end)
    end)

    -- eventos de entrada/saída no formato do RSG
    if GardenFW == 'vorp' then
        AddEventHandler('vorp:SelectedCharacter', function(src)
            local p = montar(src)
            if p then TriggerEvent('RSGCore:Server:PlayerLoaded', p) TriggerEvent('RSGCore:Server:OnPlayerLoaded', src, p) end
        end)
    else
        RegisterNetEvent('garden:core:carregado:' .. RES, function()
            local src = source
            local p = montar(src)
            if p then TriggerEvent('RSGCore:Server:PlayerLoaded', p) TriggerEvent('RSGCore:Server:OnPlayerLoaded', src, p) end
        end)
    end
    AddEventHandler('playerDropped', function() TriggerEvent('RSGCore:Server:OnPlayerUnload', source) end)
    return
end

-- ===========================================================================
-- CLIENTE
-- ===========================================================================
local rsgGetPlayerData = GardenFW == 'rsg' and GardenCore and GardenCore.Functions and GardenCore.Functions.GetPlayerData or nil
local cache, ultimo, pedindo = {}, 0, false
local function guardar(pd)
    if type(pd) == 'table' then cache = pd GardenCore.PlayerData = pd end
end
-- forcar = espera a resposta (só nos momentos de entrada); sem forcar = atualiza em segundo plano
local function atualizar(forcar)
    if rsgGetPlayerData then
        local ok, pd = pcall(rsgGetPlayerData)
        if ok and type(pd) == 'table' then guardar(pd) end
        return cache
    end
    if not lib or not lib.callback then return cache end
    if forcar then
        ultimo = GetGameTimer()
        local ok, pd = pcall(lib.callback.await, 'garden:core:pd:' .. RES, false)
        if ok then guardar(pd) end
        return cache
    end
    if not pedindo and GetGameTimer() - ultimo > 3000 then
        ultimo, pedindo = GetGameTimer(), true
        lib.callback('garden:core:pd:' .. RES, false, function(pd) pedindo = false guardar(pd) end)
    end
    return cache
end
GardenCore.PlayerData = cache

local Fn = GardenCore.Functions
function Fn.GetPlayerData(cb)
    local pd = atualizar(false)
    if cb then cb(pd) end
    return pd
end
function Fn.Notify(texto, tipo, dur)
    if type(texto) == 'table' then texto = texto.text or texto.caption or '' end
    pcall(function() exports[UI]:notify({ description = texto, type = tipo or 'inform', duration = dur }) end)
end
function Fn.HasItem(nomes, qtd)
    local pd = atualizar(false) or {}
    pd.items = type(pd.items) == 'table' and pd.items or {}
    local tot, set = 0, {}
    if type(nomes) == 'table' then for _, n in ipairs(nomes) do set[n] = true end else set[nomes] = true end
    for _, it in pairs(pd.items or {}) do if set[it.name] then tot = tot + (it.amount or 0) end end
    return tot >= (tonumber(qtd) or 1)
end
function Fn.TriggerCallback(nome, cb, ...)
    if lib and lib.callback then cb(lib.callback.await(nome, false, ...)) end
end
GardenInv = setmetatable({}, { __index = function(t, k)
    local f
    if k == 'HasItem' then f = function(_, n, q) return Fn.HasItem(n, q) end
    elseif k == 'GetItemCount' then f = function(_, n) local tot, pd = 0, atualizar(false) or {} for _, it in pairs(pd.items or {}) do if it.name == n then tot = tot + (it.amount or it.count or 0) end end return tot end
    else f = function() return nil end end
    rawset(t, k, f) return f
end })
GardenItems = setmetatable({}, { __index = function() return function() return nil end end })

-- "jogador carregou" no formato do RSG
local carregou = false
local function entrou()
    if carregou then return end
    carregou = true
    LocalPlayer.state:set('isLoggedIn', true, false)
    CreateThread(function()
        atualizar(true)
        if GardenFW == 'standalone' then TriggerServerEvent('garden:core:carregado:' .. RES) end
        TriggerEvent('RSGCore:Client:OnPlayerLoaded')
    end)
end
if GardenFW == 'vorp' then
    RegisterNetEvent('vorp:SelectedCharacter', entrou)
    AddEventHandler('vorp:SelectedCharacter', entrou)
else
    AddEventHandler('playerSpawned', entrou)
end
CreateThread(function()
    -- recurso reiniciado com o jogador já dentro
    Wait(1500)
    if NetworkIsPlayerActive(PlayerId()) and (GardenFW == 'standalone' or LocalPlayer.state.Character or LocalPlayer.state.IsInSession) then entrou() end
    while true do Wait(15000) if carregou then atualizar(true) end end
end)
