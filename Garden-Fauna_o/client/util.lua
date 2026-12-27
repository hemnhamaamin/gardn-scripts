---------------------------------------------------------------------------
-- Garden Fauna · cliente · utilitários
---------------------------------------------------------------------------
GC = {
    Marks = {}, Hints = {}, Xp = 0, Points = 0, Level = 1, IsAdmin = false,
    Busy = false, Ready = false, Providers = {},
}
local RSGCore = exports['rsg-core']:GetCoreObject()
AddEventHandler('RSGCore:Client:UpdateObject', function() RSGCore = exports['rsg-core']:GetCoreObject() end)

-- chama um native sem quebrar se ele não existir
function GC.Call(name, ...)
    local f = _G[name]
    if not f then return nil end
    local ok, a, b, c = pcall(f, ...)
    if ok then return a, b, c end
end

function GC.Nui(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

function GC.Toast(kind, text, img, title)
    GC.Nui('toast', { kind = kind or 'info', text = text, img = img, title = title })
end
RegisterNetEvent('gfauna:toast', function(d) GC.Nui('toast', d) end)

---------------------------------------------------------------------------
-- itens (lado do cliente, só pra mostrar o balão; o servidor confere de verdade)
---------------------------------------------------------------------------
function GC.Count(name)
    local pd = RSGCore.Functions.GetPlayerData()
    local n = 0
    for _, it in pairs(pd and pd.items or {}) do
        if it and it.name == name then n = n + (it.amount or 0) end
    end
    return n
end
function GC.Has(list)
    if type(list) == 'string' then return GC.Count(list) > 0 end
    for _, it in ipairs(list) do if GC.Count(it) > 0 then return true end end
    return false
end
function GC.Unlocked(key) return GC.Level >= (Config.Unlocks[key] or 1) end

---------------------------------------------------------------------------
-- região / clima / hora
---------------------------------------------------------------------------
local function u32(h) return h and (h % 0x100000000) or nil end
local DISTRICT = {}
for _, r in ipairs(GNAT_REGIONS) do
    for _, d in ipairs(r.districts or {}) do DISTRICT[u32(GetHashKey(d))] = r end
end

function GC.DistrictHash(c)
    local ok, h = pcall(Citizen.InvokeNative, 0x43AD8FC02B429D33, c.x, c.y, c.z, 10, Citizen.ResultAsInteger())
    return ok and h or 0
end

function GC.Town(c)
    for _, t in ipairs(GNAT_TOWNS) do
        if #(c.xy - t.coords.xy) < t.radius then return t end
    end
end

-- retorna a região (tabela de GNAT_REGIONS) e se está numa cidade
function GC.Region(c)
    local r = DISTRICT[u32(GC.DistrictHash(c))]
    if not r then
        local best, bd = nil, math.huge
        for _, reg in ipairs(GNAT_REGIONS) do
            local d = #(c.xy - reg.center)
            if d < bd then best, bd = reg, d end
        end
        r = best
    end
    return r, GC.Town(c)
end

local WEATHERS = { 'sunny', 'clouds', 'overcast', 'overcastdark', 'rain', 'drizzle', 'shower', 'thunderstorm', 'thunder', 'hurricane',
    'fog', 'misty', 'snow', 'snowlight', 'snowclearing', 'blizzard', 'groundblizzard', 'whiteout', 'sleet', 'hail', 'highpressure', 'sandstorm' }
local WHASH = {}
for _, w in ipairs(WEATHERS) do WHASH[u32(GetHashKey(w))] = w end

function GC.Weather()
    local w = GlobalState.gfaunaWeather
    if w and w ~= '' then return w end
    local ok, h = pcall(Citizen.InvokeNative, 0x4BEB42AEBCA732E9, Citizen.ResultAsInteger())
    if ok and h then return WHASH[u32(h)] or 'sunny' end
    return 'sunny'
end

function GC.Hour() return GetClockHours(), GetClockMinutes() end

-- comportamento do animal para a anotação
function GC.Behavior(ent)
    local b = GT('behavior')
    if Entity(ent).state.gnatSedated then return b.sleep end
    if GC.Call('IsEntityInAir', ent) then return b.fly end
    if GC.Call('IsPedSwimming', ent) then return b.swim end
    if GC.Call('IsPedFleeing', ent) then return b.flee end
    if GC.Call('IsPedRunning', ent) or GC.Call('IsPedSprinting', ent) then return b.run end
    if GC.Call('IsPedWalking', ent) then return b.walk end
    return b.still
end

function GC.Ctx(ent, coords)
    local c = coords or (ent and GetEntityCoords(ent)) or GetEntityCoords(PlayerPedId())
    local r, town = GC.Region(c)
    local h, m = GC.Hour()
    return { region = town and town.name or (r and r.name) or '?', weather = GC.Weather(), hour = h, minute = m,
             behavior = ent and GC.Behavior(ent) or nil }
end

---------------------------------------------------------------------------
-- progresso (barra Garden) · retorna true se terminou
---------------------------------------------------------------------------
function GC.Progress(ms, label, opts)
    opts = opts or {}
    GC.Busy = true
    GC.Nui('progress', { show = true, label = label, ms = ms })
    local t0, ok = GetGameTimer(), true
    local ped = PlayerPedId()
    local start = GetEntityCoords(ped)
    while GetGameTimer() - t0 < ms do
        Wait(0)
        DisableControlAction(0, Config.Keys.Attack, true)
        DisableControlAction(0, Config.Keys.Aim, true)
        if IsDisabledControlJustPressed(0, Config.Keys.Cancel) or IsControlJustPressed(0, Config.Keys.Cancel)
            or IsEntityDead(ped) or #(GetEntityCoords(ped) - start) > (opts.maxMove or 1.5) then
            ok = false
            break
        end
        if opts.check and not opts.check() then ok = false break end
    end
    GC.Nui('progress', { show = false })
    GC.Busy = false
    return ok
end

function GC.Scenario(name)
    local ped = PlayerPedId()
    ClearPedTasks(ped)
    TaskStartScenarioInPlace(ped, GetHashKey(name), -1, true, false, false, false)
end

function GC.LoadModel(model)
    local h = type(model) == 'string' and GetHashKey(model) or model
    if not IsModelValid(h) then return false end
    RequestModel(h)
    local t = GetGameTimer()
    while not HasModelLoaded(h) and GetGameTimer() - t < 5000 do Wait(10) end
    return HasModelLoaded(h), h
end

function GC.Control(ent)
    if NetworkHasControlOfEntity(ent) then return true end
    NetworkRequestControlOfEntity(ent)
    local t = GetGameTimer()
    while not NetworkHasControlOfEntity(ent) and GetGameTimer() - t < 1000 do
        Wait(0)
        NetworkRequestControlOfEntity(ent)
    end
    return NetworkHasControlOfEntity(ent)
end

function GC.Ground(x, y, z)
    for _, h in ipairs({ z + 50.0, z + 150.0, 1000.0 }) do
        local ok, gz = GetGroundZFor_3dCoord(x, y, h, false)
        if ok and gz and gz ~= 0.0 then return gz end
    end
end

---------------------------------------------------------------------------
-- BALÃO DE INTERAÇÃO (um só na tela: o mais perto)
-- provider(pedCoords) -> { id, coords, dist, keys = { { key = 'E', label = '', control = hash, fn = function } } }
---------------------------------------------------------------------------
function GC.AddProvider(fn) GC.Providers[#GC.Providers + 1] = fn end

-- Garden Studios: com o Garden-UI ligado (e Config.AltMenu ~= false) perto aparece só o nome,
-- e as opções aparecem enquanto o jogador SEGURA o ALT. Sem o Garden-UI, volta para o balão com teclas.
local function useAlt() return Config.AltMenu ~= false and GetResourceState('Garden-UI') == 'started' end
local altBest, altKey = nil, nil
local function altSet(best)
    local key = best and (tostring(best.id) .. '|' .. #best.keys .. '|' .. (best.keys[1] and best.keys[1].label or '')) or nil
    altBest = best
    if key == altKey then return end
    altKey = key
    if best then
        local items = {}
        for i, k in ipairs(best.keys) do items[i] = { key = tostring(i), label = k.label, act = i } end
        TriggerEvent('garden-ui:prompts', 'garden-fauna', { alt = true, title = best.title or 'Fauna', items = items })
    else
        TriggerEvent('garden-ui:prompts', 'garden-fauna', nil)
    end
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= 'garden-fauna' or not altBest then return end
    local k = altBest.keys[tonumber(act) or 0]
    altSet(nil)
    if k and k.fn then CreateThread(k.fn) end
end)
AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then TriggerEvent('garden-ui:prompts', 'garden-fauna', nil) end end)

CreateThread(function()
    local lastId, lastX, lastY, lastSend = nil, 0, 0, 0
    while true do
        local sleep = 250
        if GC.Ready and not GC.Busy and not GC.BookOpen then
            local pc = GetEntityCoords(PlayerPedId())
            local best
            for _, p in ipairs(GC.Providers) do
                local ok, c = pcall(p, pc)
                if ok and c and (not best or c.dist < best.dist) then best = c end
            end
            if best and useAlt() then
                sleep = 0
                if lastId then GC.Nui('bubble', { show = false }) lastId = nil end
                altSet(best)
            elseif best then
                altSet(nil)
                sleep = 0
                local on, sx, sy = GetScreenCoordFromWorldCoord(best.coords.x, best.coords.y, best.coords.z + (best.height or 0.6))
                local t = GetGameTimer()
                if best.id ~= lastId or (t - lastSend > 30 and (math.abs(sx - lastX) > 0.002 or math.abs(sy - lastY) > 0.002)) then
                    local keys = {}
                    for i, k in ipairs(best.keys) do keys[i] = { key = k.key, label = k.label } end
                    GC.Nui('bubble', { show = true, x = on and sx or 0.5, y = on and sy or 0.75, keys = keys, title = best.title, img = best.img })
                    lastId, lastX, lastY, lastSend = best.id, sx, sy, t
                end
                for _, k in ipairs(best.keys) do
                    DisableControlAction(0, k.control, true)
                    if IsDisabledControlJustPressed(0, k.control) and k.fn then
                        GC.Nui('bubble', { show = false })
                        lastId = nil
                        CreateThread(k.fn)
                        break
                    end
                end
            else
                altSet(nil)
                if lastId then GC.Nui('bubble', { show = false }) lastId = nil end
            end
        else
            altSet(nil)
            if lastId then GC.Nui('bubble', { show = false }) lastId = nil end
        end
        Wait(sleep)
    end
end)

---------------------------------------------------------------------------
-- blips
---------------------------------------------------------------------------
function GC.RadiusBlip(coords, radius, minutes, name)
    local ok, blip = pcall(Citizen.InvokeNative, 0x45F13B7E0A15C880, -1282792512, coords.x, coords.y, coords.z or 0.0, radius + 0.0, Citizen.ResultAsInteger())
    if not ok or not blip then return end
    pcall(Citizen.InvokeNative, 0x662D364ABF16DE2F, blip, GetHashKey('BLIP_MODIFIER_AREA_PULSE'))
    if minutes then SetTimeout(minutes * 60000, function() RemoveBlip(blip) end) end
    return blip
end

---------------------------------------------------------------------------
-- animações (Config.Anims): { dict, clip, flag } ou { scenario = 'NOME' }
---------------------------------------------------------------------------
local curAnim = nil
function GC.PlayAnim(a)
    local ped = PlayerPedId()
    curAnim = a
    if not a then return end
    if a.scenario then
        ClearPedTasks(ped)
        TaskStartScenarioInPlace(ped, GetHashKey(a.scenario), -1, true, false, false, false)
        return
    end
    RequestAnimDict(a.dict)
    local limit = GetGameTimer() + 5000
    while not HasAnimDictLoaded(a.dict) and GetGameTimer() < limit do Wait(10) end
    TaskPlayAnim(ped, a.dict, a.clip, 8.0, -8.0, -1, a.flag or 1, 0.0, false, 0, false, '', false)
    RemoveAnimDict(a.dict)
end

function GC.StopAnim()
    local ped = PlayerPedId()
    if curAnim and curAnim.dict then StopAnimTask(ped, curAnim.dict, curAnim.clip, 1.0) end
    ClearPedTasks(ped, true, false)
    curAnim = nil
end

-- animação final curta (ex.: guardar a amostra)
function GC.FinishAnim(a)
    if not a then return end
    GC.PlayAnim({ dict = a.dict, clip = a.clip, flag = a.flag or 0, scenario = a.scenario })
    Wait(a.ms or 1500)
    GC.StopAnim()
end
