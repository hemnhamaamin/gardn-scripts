-- ============================================================================
--  Garden Estábulo · cliente (base: telas, ALT, pontos/NPCs/blips, início)
-- ============================================================================
local RSGCore = GardenCore
AddEventHandler('RSGCore:Client:UpdateObject', function() RSGCore = GardenCore end) -- Garden: enxerga itens criados por outros scripts (nome do item, não o de spawn)
GES = GES or {}
GES.Points, GES.admin, GES.cid, GES.uiOpen, GES.busy, GES.placing = {}, false, nil, false, false, false
GES.shift, GES.trainerJob, GES.mapOn = false, false, false

local lang = Config.Language
do local k = GetResourceKvpString('ges_lang') if k == 'pt' or k == 'en' then lang = k end end
function GES.lang() return lang end
function GES.T(key, ...) return GES_T(key, lang, ...) end
function GES.en() return lang == 'en' end

function GES.notify(msg, kind)
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:notify', { title = GES.en() and 'Stable' or 'Estábulo', description = msg, type = kind or 'info' })
    else
        SendNUIMessage({ action = 'toast', msg = msg, kind = kind or 'info' })
    end
end
RegisterNetEvent('ges:toast', function(msg, kind) GES.notify(msg, kind) end)
RegisterNetEvent('ges:tamerLv', function(lv) GES.tamerLv = lv end)
-- mapa dos cavalos (item): liga/desliga as zonas no mapa
RegisterNetEvent('ges:mapToggle', function()
    GES.mapOn = not GES.mapOn
    GES.refreshBlips()
    GES.notify(GES.T(GES.mapOn and 'map_on' or 'map_off'), GES.mapOn and 'success' or 'info')
end)

function GES.has(name)
    local pd = RSGCore.Functions.GetPlayerData()
    for _, v in pairs(pd and pd.items or {}) do if v and v.name == name and (v.amount or 1) > 0 then return true end end
    return false
end
function GES.gold() return LocalPlayer.state.gardenGold or 0 end

-- ---------------------------------------------------------------------------
-- telas
-- ---------------------------------------------------------------------------
function GES.open(view, data, keepInput)
    GES.uiOpen = true
    GES.adminOpen = view == 'admin'   -- marcadores de vaga/zona só aparecem com o painel /estabulo aberto
    GES.prompt(nil)
    SetNuiFocus(true, not keepInput)
    SendNUIMessage({ action = 'open', view = view, data = data, lang = lang, img = Config.ImagePath, icons = Config.Icons, gold = GES.gold() })
end
function GES.close()
    GES.uiOpen = false
    GES.adminOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if GES.onClose then local f = GES.onClose GES.onClose = nil f() end
end
RegisterNUICallback('close', function(_, cb) GES.close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('ges_lang', lang) TriggerServerEvent('ges:lang', lang) end
    cb('ok')
end)
AddStateBagChangeHandler('gardenGold', nil, function(bag, _, v)
    if bag == ('player:%s'):format(GetPlayerServerId(PlayerId())) then SendNUIMessage({ action = 'gold', gold = v or 0 }) end
end)

-- ---------------------------------------------------------------------------
-- ALT: perto aparece só o NOME; segurando ALT aparecem as opções (Garden-UI)
-- ---------------------------------------------------------------------------
local promptSig, promptActs = nil, {}
function GES.prompt(title, opts)
    if not title then
        promptActs = {}
        if promptSig then promptSig = nil
            if LocalPlayer.state.gardenUI then TriggerEvent('garden-ui:prompts', 'gardenestabulo', nil) else SendNUIMessage({ action = 'hint', show = false }) end
        end
        return
    end
    local sig = title
    local items = {}
    promptActs = {}
    for i, o in ipairs(opts or {}) do
        sig = sig .. '|' .. o[1]
        promptActs['o' .. i] = o[2]
        items[#items + 1] = { key = tostring(i), label = o[1], act = 'o' .. i }
    end
    if sig == promptSig then return end
    promptSig = sig
    if LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:prompts', 'gardenestabulo', { title = title, alt = true, items = items })
    else
        SendNUIMessage({ action = 'hint', show = true, key = Config.Keys.InteractLabel, text = title .. (items[1] and (' · ' .. items[1].label) or '') })
    end
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= 'gardenestabulo' or GES.uiOpen or GES.busy then return end
    local f = promptActs[act]
    if f then GES.prompt(nil) CreateThread(f) end
end)

-- quem quiser mostrar algo no ALT registra aqui: fn() -> dist, title, { {label, fn}, ... }
GES.Providers = {}
function GES.provide(fn) GES.Providers[#GES.Providers + 1] = fn end
CreateThread(function()
    while true do
        local sleep = 350
        if not GES.uiOpen and not GES.busy and not GES.placing then
            local best, bd, bt, bo = nil, 999.0, nil, nil
            for _, fn in ipairs(GES.Providers) do
                local ok, d, t, o = pcall(fn)
                if ok and d and d < bd then best, bd, bt, bo = fn, d, t, o end
            end
            if best then
                GES.prompt(bt, bo)
                sleep = 0
                if not LocalPlayer.state.gardenUI and IsControlJustPressed(0, Config.Keys.Interact) and bo and bo[1] then
                    GES.prompt(nil)
                    CreateThread(bo[1][2])
                    Wait(400)
                end
            else
                GES.prompt(nil)
            end
        elseif promptSig and (GES.uiOpen or GES.busy or GES.placing) then
            GES.prompt(nil)
        end
        Wait(sleep)
    end
end)

-- ---------------------------------------------------------------------------
-- modelos
-- ---------------------------------------------------------------------------
function GES.loadModel(h)
    if type(h) == 'string' then h = joaat(h) end
    if not IsModelInCdimage(h) then return false end
    RequestModel(h)
    local t = GetGameTimer() + 8000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h)
end

-- ---------------------------------------------------------------------------
-- pontos: NPCs e blips
-- ---------------------------------------------------------------------------
local Peds, Blips, ZoneBlips = {}, {}, {}
function GES.pointLabel(p) local t = Config.PointTypes[p.type] return (p.label and p.label ~= '') and p.label or (t and GES_L(t.label, lang) or '?') end
local function clearPoint(id)
    if Peds[id] and DoesEntityExist(Peds[id]) then DeletePed(Peds[id]) end
    if Blips[id] and DoesBlipExist(Blips[id]) then RemoveBlip(Blips[id]) end
    Peds[id], Blips[id] = nil, nil
end
function GES.refreshBlips()
    for id, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end Blips[id] = nil end
    for id, b in pairs(ZoneBlips) do if DoesBlipExist(b) then RemoveBlip(b) end ZoneBlips[id] = nil end
    for id, p in pairs(GES.Points) do
        local t = Config.PointTypes[p.type]
        if p.type == 'zona' then
            if (GES.shift or GES.admin) and (GES.mapOn or not Config.Tame.MapItem) then
                local b = Citizen.InvokeNative(0x45F13B7E0A15C880, -1282792512, p.x, p.y, p.z, (p.radius or 60.0) + 0.0)   -- área no mapa
                Citizen.InvokeNative(0x9CB1A1623062F402, b, GES.pointLabel(p))
                ZoneBlips[id] = b
                if GetResourceState('Garden-Map') == 'started' then pcall(function() exports['Garden-Map']:AreaTrack(b, p.x, p.y, p.radius or 60.0, GES.pointLabel(p)) end) end   -- círculo no mapa de Saint Denis
            end
        elseif p.blip and t and t.blip then
            local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, p.x, p.y, p.z)
            SetBlipSprite(b, joaat(t.blip), true)
            Citizen.InvokeNative(0x9CB1A1623062F402, b, GES.pointLabel(p))
            if GetResourceState('Garden-Chaves') == 'started' then b = exports['Garden-Chaves']:track(b, 'ponto:' .. id, { name = GES.pointLabel(p), sprite = t.blip, x = p.x, y = p.y, z = p.z }) end
            Blips[id] = b
        end
    end
end

RegisterNetEvent('ges:points', function(list)
    local new = {}
    for _, p in ipairs(list or {}) do new[p.id] = p end
    for id, old in pairs(GES.Points) do
        local np = new[id]
        if not np or np.x ~= old.x or np.y ~= old.y or np.z ~= old.z or np.h ~= old.h or np.npc ~= old.npc or np.type ~= old.type then clearPoint(id) end
    end
    GES.Points = new
    GES.refreshBlips()
    if GES.onPoints then GES.onPoints() end
end)

CreateThread(function()
    while true do
        Wait(1500)
        local pc = GetEntityCoords(PlayerPedId())
        for id, p in pairs(GES.Points) do
            local t = Config.PointTypes[p.type]
            if t and t.npc then
                local d = #(pc - vector3(p.x, p.y, p.z))
                if d < 90.0 and not (Peds[id] and DoesEntityExist(Peds[id])) then
                    local h = joaat(p.npc or t.npc or Config.NpcFallback[1])
                    if not GES.loadModel(h) then h = joaat(Config.NpcFallback[1]) GES.loadModel(h) end
                    if HasModelLoaded(h) then
                        local ped = CreatePed(h, p.x, p.y, p.z, p.h or 0.0, false, false, false, false)
                        Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
                        SetEntityInvincible(ped, true)
                        SetBlockingOfNonTemporaryEvents(ped, true)
                        FreezeEntityPosition(ped, true)
                        SetModelAsNoLongerNeeded(h)
                        Peds[id] = ped
                    end
                elseif d > 120.0 and Peds[id] then
                    if DoesEntityExist(Peds[id]) then DeletePed(Peds[id]) end
                    Peds[id] = nil
                end
            end
        end
    end
end)

-- ponto mais perto de um tipo
function GES.nearest(kind, maxd)
    local pc = GetEntityCoords(PlayerPedId())
    local best, bd = nil, maxd or 2.0
    for _, p in pairs(GES.Points) do
        if p.type == kind then
            local d = #(pc - vector3(p.x, p.y, p.z))
            if d < bd then best, bd = p, d end
        end
    end
    return best, bd
end

-- admin vê as zonas e as vagas com marcadores
CreateThread(function()
    while true do
        local any = false
        if GES.admin and GES.adminOpen then
            local pc = GetEntityCoords(PlayerPedId())
            for _, p in pairs(GES.Points) do
                if p.type == 'zona' and #(pc - vector3(p.x, p.y, p.z)) < 400.0 then
                    any = true
                    local r = (p.radius or 60.0) * 2
                    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, p.x, p.y, p.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, r, r, 2.0, 241, 240, 235, 30, false, false, 2, false, 0, 0, false)
                elseif p.type == 'estabulo' and #(pc - vector3(p.x, p.y, p.z)) < 40.0 then
                    for _, s in ipairs({ p.preview, p.wagon }) do
                        if s then
                            any = true
                            Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, s.x, s.y, s.z - 0.05, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.2, 1.2, 0.12, 241, 240, 235, 150, false, false, 2, false, 0, 0, false)
                        end
                    end
                end
            end
        end
        Wait(any and 0 or 900)
    end
end)

-- ---------------------------------------------------------------------------
-- ALT nos pontos: estábulo, treinador e domador (cada ponto, uma função)
-- ---------------------------------------------------------------------------
GES.provide(function()
    local p, d = GES.nearest('estabulo', 2.4)
    if not p then return end
    local opts = { { GES_L(Config.PointTypes.estabulo.prompt, lang), function() GES.openStable(p) end } }
    if GES.storeOption then local o = GES.storeOption() if o then opts[#opts + 1] = o end end
    return d, GES.pointLabel(p), opts
end)
GES.provide(function()
    local p, d = GES.nearest('treinador', 2.4)
    if not p then return end
    return d, GES.pointLabel(p), { { GES_L(Config.PointTypes.treinador.prompt, lang), function()
        local data = lib.callback.await('ges:trainer', false, p.id)
        if data then GES.trainerPoint = p GES.open('trainer', data) end
    end } }
end)
GES.provide(function()
    local p, d = GES.nearest('domador', 2.4)
    if not p then return end
    return d, GES.pointLabel(p), { { GES_L(Config.PointTypes.domador.prompt, lang), function()
        local data = lib.callback.await('ges:tamer', false, p.id)
        if data then GES.tamerPoint = p GES.tamerLv = data.tamer and data.tamer.level or GES.tamerLv GES.open('tamer', data) end
    end } }
end)

RegisterNUICallback('gps', function(d, cb)
    cb('ok')
    if tonumber(d.x) then
        pcall(function()   -- RedM não tem SetNewWaypoint: linha do GPS
            Citizen.InvokeNative(0x6563C0B1E1E6C1CE)
            Citizen.InvokeNative(0x3D3D15AF7BCAAF83, joaat('COLOR_WHITE'), true, true)
            Citizen.InvokeNative(0x64C59DD6834FA942, d.x + 0.0, d.y + 0.0, (tonumber(d.z) or 0.0) + 0.0, false)
            Citizen.InvokeNative(0x4426D65E029A4DC0, true)
        end)
        GES.notify(GES.en() and 'Marked on the map.' or 'Marcado no mapa.', 'success')
    end
end)

-- ---------------------------------------------------------------------------
-- início
-- ---------------------------------------------------------------------------
local function boot()
    local d = lib.callback.await('ges:init', false)
    if not d then return end
    GES.admin, GES.cid, GES.shift, GES.trainerJob, GES.tamerLv = d.admin, d.cid, d.shift, d.trainerJob, d.tamerLv or 1
    TriggerEvent('ges:points', d.points)
    TriggerServerEvent('ges:lang', lang)
    SendNUIMessage({ action = 'boot', lang = lang, img = Config.ImagePath })
    if GES.onBoot then GES.onBoot(d) end
end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() Wait(2500) boot() end)
RegisterNetEvent('RSGCore:Client:OnJobUpdate', function() local d = lib.callback.await('ges:init', false) if d then GES.trainerJob = d.trainerJob end end)
CreateThread(function() Wait(3000) if LocalPlayer.state.isLoggedIn then boot() end end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for id in pairs(GES.Points) do clearPoint(id) end
    for _, b in pairs(ZoneBlips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    if GES.uiOpen then SetNuiFocus(false, false) end
    GES.prompt(nil)
    if GES.cleanup then for _, f in ipairs(GES.cleanup) do pcall(f) end end
end)
GES.cleanup = {}

-- ---------------------------------------------------------------------------
-- Garden: barra padrão de trabalho (Garden-UI) — só a barra e o texto, acima do HUD.
-- O boneco fica parado na animação, a câmera fica livre; X cancela.
-- ---------------------------------------------------------------------------
RegisterNUICallback('gardenWork', function(d, cb)
    d = type(d) == 'table' and d or {}
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    local ms = math.max(500, math.floor(tonumber(d.ms) or 1000))
    local ok
    -- 28/11: minijogo do Garden-UI (ESPAÇO na hora certa; mais acertos quanto mais longo o trabalho). Errou, só recomeça.
    if Config.WorkMinigame ~= false and ms >= 4000 and GetResourceState('Garden-UI') == 'started' then
        local okCall, res = pcall(function()
            return exports['Garden-UI']:minigame('timing', { hits = math.max(3, math.min(6, ms // 6000 + 2)), misses = 2, minMs = ms, time = ms // 1000 + 15,
                label = tostring(d.label or ''):gsub('%.+$', ''), icon = 'horse' })
        end)
        if okCall then ok = res and true or false end
    end
    if ok == nil then ok = exports.ox_lib:progressBar({
        duration = math.max(500, math.floor(tonumber(d.ms) or 1000)),
        label = tostring(d.label or ''),
        canCancel = true,
        disable = { move = true, sprint = true, car = true, combat = true },
    }) end
    if d.refocus then SetNuiFocus(true, true) end
    cb(ok == true)
end)
