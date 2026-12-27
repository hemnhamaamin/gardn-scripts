-- ============================================================================
--  Garden-Roda · roda de armas própria no visual Garden (substitui a roda do TAB)
--  Segurar TAB abre; mover o mouse escolhe; soltar TAB (ou clicar) confirma.
--  Botão direito / ESC fecha sem trocar.
-- ============================================================================
local RSGCore = GardenCore
AddEventHandler('RSGCore:Client:UpdateObject', function() RSGCore = GardenCore end) -- Garden: enxerga itens criados por outros scripts (nome do item, não o de spawn)
local open = false
local UNARMED = `WEAPON_UNARMED`

local function lang() return (Config.Language == 'en') and 'en' or 'pt' end
local function T(k) return (Config.Text[lang()] or Config.Text.pt)[k] or k end

local function itemDef(name) return RSGCore.Shared.Items[name] or RSGCore.Shared.Items[string.lower(name)] end

local function bagWeapons()
    local pd = RSGCore.Functions.GetPlayerData() or {}
    local items = {}
    for _, it in pairs(pd.items or {}) do
        local def = itemDef(it.name) or {}
        if Config.ItemTypes[it.type or def.type] then items[#items + 1] = it end
    end
    table.sort(items, function(a, b) return (a.slot or 0) < (b.slot or 0) end)
    return items
end

-- 29/11: munições da arma que estão no corpo (só as que têm bala) · atual = a que a arma está usando
local function ammoLabel(t)
    local en = lang() == 'en' and 2 or 1
    local l = (Config.AmmoLabels or {})[t]
    if l then return l[en] end
    local best, bl = nil, -1
    for suf, v in pairs(Config.AmmoKinds or {}) do
        if (suf == '' or t:sub(-#suf) == suf) and #suf > bl then best, bl = v, #suf end
    end
    return best and best[en] or t
end
local function ammoFor(ped, name, hash)
    local grp
    for _, g in ipairs(Config.Ammo or {}) do if name:lower():find(g.pat) then grp = g break end end
    if not grp then return nil end
    local cur = Citizen.InvokeNative(0x7FEAD38B326B9F74, ped, hash, Citizen.ResultAsInteger())   -- GET_PED_AMMO_TYPE_FROM_WEAPON
    local out, curHas = {}, false
    for _, t in ipairs(grp.list) do
        local h = joaat(t)
        local n = GetPedAmmoByType(ped, h) or 0
        local isCur = (cur == h) or ((cur & 0xFFFFFFFF) == (h & 0xFFFFFFFF))
        if n > 0 then
            out[#out + 1] = { id = t, label = ammoLabel(t), n = n, cur = isCur or nil }
            if isCur then curHas = true end
        end
    end
    if #out >= 2 or (#out == 1 and not curHas) then
        if not curHas then out[1].cur = true end
        return out
    end
    return nil
end

-- Só aparece o que está NA BOLSA do jogador (inventário do rsg).
-- O boneco do jogo "tem" várias armas nativas (bolas, dinamite, facas de arremesso...) que não são dele: essas nunca entram.
local function buildList()
    local ped = PlayerPedId()
    local _, cur = GetCurrentPedWeapon(ped, true, 0, true)
    local list, seenHash = {}, {}
    local bag = bagWeapons()
    -- 1) da bolsa e já no corpo (mão, coldre, cinto, costas)
    for _, it in ipairs(bag) do
        local def = itemDef(it.name) or {}
        local h = joaat(it.name)
        if not seenHash[h] and HasPedGotWeapon(ped, h, 0, false) then
            seenHash[h] = true
            list[#list + 1] = { id = 'eq:' .. it.name, kind = 'equipped', hash = h, label = def.label or it.label or it.name,
                image = def.image or it.image or (it.name .. '.png'), sub = T('equipped'), active = (cur == h), ammo = ammoFor(ped, it.name, h) }
        end
    end
    -- 1b) arremessáveis que estão NO CORPO (o item já saiu da bolsa): ex. machado que voltou do chão
    for name, ammoName in pairs(Config.Thrown or {}) do
        local h = joaat(name)
        local ammo = GetPedAmmoByType(ped, joaat(ammoName)) or 0
        if not seenHash[h] and ammo > 0 and HasPedGotWeapon(ped, h, 0, false) then
            seenHash[h] = true
            local def = itemDef(name) or {}
            list[#list + 1] = { id = 'eq:' .. name, kind = 'equipped', hash = h, label = def.label or name,
                image = def.image or (name .. '.png'), sub = T('equipped') .. ' · ' .. ammo, active = (cur == h) }
        end
    end
    -- 2) da bolsa e ainda não estão no corpo
    if Config.ShowSatchelWeapons then
        for _, it in ipairs(bag) do
            local def = itemDef(it.name) or {}
            local h = joaat(it.name)
            if not seenHash[h] then
                seenHash[h] = true
                list[#list + 1] = { id = 'bag:' .. tostring(it.slot), kind = 'satchel', slot = it.slot, label = def.label or it.label or it.name,
                    image = def.image or it.image or (it.name .. '.png'), sub = T('satchel') }
            end
        end
    end
    while #list > Config.MaxSlots do table.remove(list) end
    return list, (cur == UNARMED or cur == 0)
end

-- guarda no corpo (coldre / cinto / costas), igual a tocar o TAB na roda nativa
local function holsterToBody()
    local ped = PlayerPedId()
    Citizen.InvokeNative(0x94A3C1B804D291EC, ped, false, false)   -- HIDE_PED_WEAPONS com animação: rifle vai para as costas
end

local ROD = joaat('WEAPON_FISHINGROD')
local function fishing()
    local _, cur = GetCurrentPedWeapon(PlayerPedId(), true, 0, true)
    return cur == ROD
end

-- aba Itens: usáveis da bolsa (agrupa pelo nome, mostra a quantidade)
local function buildItems()
    if not Config.ItemsTab then return {} end
    local pd = RSGCore.Functions.GetPlayerData() or {}
    local all = {}
    for _, it in pairs(pd.items or {}) do all[#all + 1] = it end
    -- 26/11: com a vara de pesca na mão, as iscas vêm primeiro (e a roda abre na aba Itens)
    local rod = fishing()
    local function bait(n) return rod and type(n) == 'string' and (n:find('^p_bait') or n:find('^p_finis') or n:find('^p_lgoc') or n:find('^p_crawdad')) and true or false end
    table.sort(all, function(a, b)
        local ba, bb = bait(a.name), bait(b.name)
        if ba ~= bb then return ba end
        return (a.slot or 0) < (b.slot or 0)
    end)
    local list, byName = {}, {}
    for _, it in ipairs(all) do
        local def = itemDef(it.name) or {}
        local typ = it.type or def.type
        local useable = (it.useable ~= nil) and it.useable or def.useable
        if useable and not Config.ItemTypes[typ] and typ ~= 'weapon' and not Config.ItemExclude[it.name] then
            local key = it.name
            if byName[key] then
                byName[key].amount = byName[key].amount + (it.amount or 1)
            elseif #list < Config.MaxSlots then
                local v = { id = 'it:' .. tostring(it.slot), kind = 'item', slot = it.slot, label = def.label or it.label or it.name,
                    image = def.image or it.image or (it.name .. '.png'), amount = it.amount or 1 }
                byName[key] = v
                list[#list + 1] = v
            end
        end
    end
    return list
end

local List, Items = {}, {}
local LastTab = 'weapons'
local function close()
    if not open then return end
    open = false
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({ action = 'close' })
end

local function openWheel()
    if open or IsPauseMenuActive() or LocalPlayer.state.gardenPlacing then return end
    local ped = PlayerPedId()
    if IsEntityDead(ped) or IsPedRagdoll(ped) then return end
    local unarmed
    List, unarmed = buildList()
    Items = buildItems()
    open = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)
    SendNUIMessage({ action = 'open', items = List, things = Items, tab = fishing() and 'items' or LastTab, unarmed = unarmed, text = Config.Text[lang()] or Config.Text.pt,
        inv = Config.InventoryResource, key = Config.KeyLabel, ammoKey = Config.AmmoKey or 'R' })
end

local function choose(id)
    local ped = PlayerPedId()
    if id == 'hands' or id == 'body' then
        holsterToBody()
        return
    end
    if id == 'holster' then
        if GetResourceState('rsg-weapons') == 'started' then pcall(function() exports['rsg-weapons']:HolsterAll(false) end)
        else SetCurrentPedWeapon(ped, UNARMED, true, 0, false, false) end
        return
    end
    for _, v in ipairs(Items) do
        if v.id == id then TriggerServerEvent('rsg-inventory:server:useItem', { slot = v.slot }) return end
    end
    for _, v in ipairs(List) do
        if v.id == id then
            if v.kind == 'equipped' then
                -- false = com animação: puxa das costas / do coldre
                if HasPedGotWeapon(ped, v.hash, 0, false) then SetCurrentPedWeapon(ped, v.hash, false, 0, false, false) end
            elseif v.kind == 'satchel' then
                -- mesmo caminho de usar o item no inventário (o rsg-weapons equipa e põe na mão)
                TriggerServerEvent('rsg-inventory:server:useItem', { slot = v.slot })
            end
            return
        end
    end
end

RegisterNUICallback('pick', function(d, cb) cb(1) close() if d and d.id then choose(d.id) end end)
-- 29/11: trocou a munição da arma na roda (R): a arma passa a usar essa
RegisterNUICallback('ammo', function(d, cb)
    cb(1)
    if type(d) ~= 'table' then return end
    local ped = PlayerPedId()
    for _, v in ipairs(List) do
        if v.id == d.id and v.ammo then
            for _, a in ipairs(v.ammo) do
                if a.id == d.ammo then
                    local ah = joaat(a.id)
                    if (GetPedAmmoByType(ped, ah) or 0) > 0 then
                        Citizen.InvokeNative(0x23FB9FACA28779C1, ped, v.hash, ah)   -- _ENABLE_AMMO_TYPE_FOR_PED_WEAPON
                        Citizen.InvokeNative(0xCC9C4393523833E2, ped, v.hash, ah)   -- _SET_AMMO_TYPE_FOR_PED_WEAPON
                        for _, x in ipairs(v.ammo) do x.cur = (x.id == a.id) or nil end
                    end
                    return
                end
            end
        end
    end
end)
RegisterNUICallback('close', function(_, cb) cb(1) close() end)
RegisterNUICallback('tap', function(_, cb) cb(1) close() holsterToBody() end)
RegisterNUICallback('tab', function(d, cb) cb(1) if d and (d.tab == 'weapons' or d.tab == 'items') then LastTab = d.tab end end)

-- TAB pelo mapeamento de tecla do FiveM/RedM (funciona mesmo com o controle nativo desligado)
-- o jogador pode trocar em Configurações > Teclas > FiveM/RedM
local holding = false
RegisterCommand('+gardenroda', function() holding = true openWheel() end, false)
RegisterCommand('-gardenroda', function()
    holding = false
    if open then SendNUIMessage({ action = 'release' }) SetTimeout(150, function() if open then close() end end) end
end, false)
RegisterKeyMapping('+gardenroda', (lang() == 'en') and 'Weapon wheel (Garden)' or 'Roda de armas (Garden)', 'keyboard', Config.KeyMapping or 'TAB')

CreateThread(function()
    while true do
        Wait(0)
        -- a roda nativa nunca abre
        DisableControlAction(0, Config.Key, true)
        DisableControlAction(0, 0x1F6D95E5, true)   -- atalho nativo da roda (quando houver)
        if open then
            DisableAllControlActions(0)
            EnableControlAction(0, 0x4BC9DABB, true) -- voz (push to talk) continua funcionando
            -- deixa o boneco andar com a roda aberta
            for _, c in ipairs({ 0x4D8FB4C1, 0xFDA83190, 0x8FFC75D6 }) do EnableControlAction(0, c, true) end
            DisablePlayerFiring(PlayerId(), true)
            -- reserva: se o comando de soltar não chegar, solta pelo controle
            if not holding and not IsDisabledControlPressed(0, Config.Key) then
                SendNUIMessage({ action = 'release' })
                Wait(150)
                if open then close() end
            end
        elseif IsDisabledControlJustPressed(0, Config.Key) and not holding then
            holding = true
            openWheel()
            CreateThread(function()
                while IsDisabledControlPressed(0, Config.Key) do Wait(0) end
                holding = false
            end)
        end
    end
end)

AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() and open then SetNuiFocus(false, false) SetNuiFocusKeepInput(false) end end)
