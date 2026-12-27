-- ============================================================================
--  Garden-Narrador · cliente: NPCs das cenas (cada um desenha os de perto),
--  ALT → Revistar / Soltar, e o painel do dono.
-- ============================================================================
local Scenes, Peds = {}, {}
local lang = Config.Language == 'en' and 'en' or 'pt'
NarrLang = lang
local T = {
    pt = { search = 'Revistar', free = 'Soltar', dead = 'Corpo de %s', hostage = '%s (amarrado)', searching = 'Revistando...', freeing = 'Soltando...', nothing = 'Não tinha nada.', found = 'Você achou: %s', saved = 'Você salvou %s.' },
    en = { search = 'Search', free = 'Untie', dead = "%s's body", hostage = '%s (tied up)', searching = 'Searching...', freeing = 'Untying...', nothing = 'Nothing there.', found = 'You found: %s', saved = 'You saved %s.' },
}
local function t(k, ...) local s = (T[lang] or T.pt)[k] or k return select('#', ...) > 0 and s:format(...) or s end
local function notify(msg, kind) lib.notify({ description = msg, type = kind or 'inform', duration = 6000 }) end

RegisterNetEvent('narr:scenes', function(list)
    local keep = {}
    for _, s in ipairs(list or {}) do keep[s.id] = true Scenes[s.id] = s end
    for id in pairs(Scenes) do if not keep[id] then Scenes[id] = nil end end
    for id, ped in pairs(Peds) do
        local s = Scenes[id]
        if not s or (Peds[id] and Peds[id].state ~= s.state and s.state ~= 'salvo') then
            if DoesEntityExist(ped.e) then DeleteEntity(ped.e) end
            Peds[id] = nil
        end
    end
end)
CreateThread(function() Wait(3000) TriggerServerEvent('narr:hello') end)

local function loadModel(m)
    local h = joaat(m)
    if not IsModelValid(h) then return nil end
    RequestModel(h)
    local n = 0
    while not HasModelLoaded(h) and n < 200 do Wait(10) n = n + 1 end
    return HasModelLoaded(h) and h or nil
end
local function loadDict(d) RequestAnimDict(d) local n = 0 while not HasAnimDictLoaded(d) and n < 200 do Wait(10) n = n + 1 end return HasAnimDictLoaded(d) end

local function spawn(s)
    local h = loadModel(s.model) or loadModel(Config.Models[1])
    if not h then return end
    local e = CreatePed(h, s.x, s.y, s.z - 1.0, s.h or 0.0, false, false, false, false)
    Citizen.InvokeNative(0x283978A15512B2FE, e, true) -- _SET_RANDOM_OUTFIT_VARIATION (sem isso o NPC fica invisível)
    SetEntityAsMissionEntity(e, true, true)
    SetBlockingOfNonTemporaryEvents(e, true)
    SetModelAsNoLongerNeeded(h)
    if s.state == 'refem' then
        SetEntityInvincible(e, true)
        FreezeEntityPosition(e, true)
        local A = Config.HostageAnim
        if A and loadDict(A.dict) then TaskPlayAnim(e, A.dict, A.name, 8.0, -8.0, -1, 1, 0, false, false, false) end
    else
        SetEntityHealth(e, 0, 0)
        SetTimeout(4000, function() if DoesEntityExist(e) then FreezeEntityPosition(e, true) end end)
    end
    Peds[s.id] = { e = e, state = s.state }
end

-- usado pela Garden-CentralMedica: NPC de cena do Narrador = laudo "Assassinado" e não dá para reanimar
exports('ScenePed', function(ped)
    for id, p in pairs(Peds) do
        if p.e == ped then local s = Scenes[id] return { id = id, name = s and s.name or '', state = s and s.state or p.state } end
    end
    return nil
end)

-- desenha só o que está perto
CreateThread(function()
    while true do
        Wait(1500)
        local pc = GetEntityCoords(PlayerPedId())
        for id, s in pairs(Scenes) do
            local d = #(pc - vector3(s.x, s.y, s.z))
            local p = Peds[id]
            if s.state ~= 'salvo' and d < Config.DrawDist and not p then spawn(s)
            elseif p and d > Config.DrawDist + 15.0 then
                if DoesEntityExist(p.e) then DeleteEntity(p.e) end
                Peds[id] = nil
            end
        end
    end
end)

RegisterNetEvent('narr:died', function(id)
    local p = Peds[id]
    if p and DoesEntityExist(p.e) then
        ClearPedTasksImmediately(p.e)
        FreezeEntityPosition(p.e, false)
        SetEntityInvincible(p.e, false)
        SetEntityHealth(p.e, 0, 0)
        p.state = 'morto'
        SetTimeout(4000, function() if DoesEntityExist(p.e) then FreezeEntityPosition(p.e, true) end end)
    end
end)
RegisterNetEvent('narr:freed', function(id)
    local p = Peds[id]
    if p and DoesEntityExist(p.e) then
        local e = p.e
        Peds[id] = nil
        FreezeEntityPosition(e, false)
        ClearPedTasks(e)
        TaskWanderStandard(e, 10.0, 10)
        SetTimeout(30000, function() if DoesEntityExist(e) then DeleteEntity(e) end end)
    end
end)

-- ALT: perto aparece o nome; segurando ALT, as opções
local current = nil
local function hint(s)
    if not s then
        if current then TriggerEvent('garden-ui:prompts', 'gardennarrador', nil) current = nil end
        return
    end
    local key = s.id .. s.state .. tostring(s.searched)
    if current == key then return end
    current = key
    local items = {}
    if s.state == 'morto' and not s.searched then items[#items + 1] = { key = 'ALT', label = t('search'), act = 'search' } end
    if s.state == 'refem' then items[#items + 1] = { key = 'ALT', label = t('free'), act = 'free' } end
    local title = s.state == 'refem' and t('hostage', s.name) or t('dead', s.name)
    TriggerEvent('garden-ui:prompts', 'gardennarrador', { title = title, items = items, alt = true })
end

local nearScene, working = nil, false
CreateThread(function()
    while true do
        local wait = 700
        local ped = PlayerPedId()
        local pc = GetEntityCoords(ped)
        local best, bd = nil, Config.Interact
        if not working and not IsPedInAnyVehicle(ped, false) and not IsEntityDead(ped) then
            for id, s in pairs(Scenes) do
                if s.state ~= 'salvo' and Peds[id] then
                    local d = #(pc - vector3(s.x, s.y, s.z))
                    if d < bd then best, bd = s, d end
                end
            end
        end
        nearScene = best
        hint(best)
        if best then wait = 250 end
        Wait(wait)
    end
end)

local function work(secs, label)
    working = true
    hint(nil)
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, joaat(Config.SearchScenario), 0, true, false, false, false)
    local ok = lib.progressBar({ duration = secs * 1000, label = label, canCancel = true, disable = { move = true, car = true, combat = true } })
    ClearPedTasks(ped)
    working = false
    return ok
end

AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= 'gardennarrador' or not nearScene or working then return end
    local s = nearScene
    CreateThread(function()
        if act == 'search' then
            if not work(Config.SearchSecs, t('searching')) then return end
            local got = lib.callback.await('narr:search', false, s.id)
            if type(got) == 'table' then notify(#got > 0 and t('found', table.concat(got, ', ')) or t('nothing'), #got > 0 and 'success' or 'inform') end
        elseif act == 'free' then
            if not work(Config.FreeSecs, t('freeing')) then return end
            if lib.callback.await('narr:free', false, s.id) then notify(t('saved', s.name), 'success') end
        end
    end)
end)

-- ------------------------------------------------------------------ painel
local open = false
local function refresh()
    local d = lib.callback.await('narr:data', false)
    if d then SendNUIMessage({ action = 'data', data = d }) end
end
RegisterNetEvent('narr:open', function()
    if open then return end
    open = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', lang = lang })
    refresh()
end)
RegisterNUICallback('close', function(_, cb) cb(1) open = false SetNuiFocus(false, false) end)
RegisterNUICallback('lang', function(d, cb) cb(1) if d.lang == 'pt' or d.lang == 'en' then lang = d.lang NarrLang = lang end end)
RegisterNUICallback('refresh', function(_, cb) cb(1) refresh() end)
RegisterNUICallback('create', function(d, cb)
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local fwd = GetEntityForwardVector(ped)
    local pos = { x = c.x + fwd.x * 1.2, y = c.y + fwd.y * 1.2, z = c.z, h = (GetEntityHeading(ped) + 180.0) % 360.0 }
    local id = lib.callback.await('narr:create', false, d, pos)
    cb({ ok = id and true or false })
    refresh()
end)
RegisterNUICallback('action', function(d, cb)
    local ok = lib.callback.await('narr:action', false, d.act, d.id)
    cb({ ok = ok })
    if d.act == 'goto' then open = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) else refresh() end
end)
RegisterNUICallback('hijack', function(d, cb)
    local ok = lib.callback.await('narr:hijack', false, d.on and true or false, d.title or '')
    cb({ ok = ok })
    refresh()
end)
-- usados pelo client/extra.lua (ecos, rastros, pistas)
AddEventHandler('narr:closePanel', function()
    if not open then return end
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end)
AddEventHandler('narr:refreshPanel', function() if open then refresh() end end)
RegisterNetEvent('narr:x:refresh', function() if open then refresh() end end)

RegisterNetEvent('narr:goto', function(x, y, z)
    local ped = PlayerPedId()
    DoScreenFadeOut(300) Wait(350)
    SetEntityCoords(ped, x + 1.5, y, z, false, false, false, false)
    Wait(300) DoScreenFadeIn(300)
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    for _, p in pairs(Peds) do if DoesEntityExist(p.e) then DeleteEntity(p.e) end end
    TriggerEvent('garden-ui:prompts', 'gardennarrador', nil)
    if open then SetNuiFocus(false, false) end
end)
