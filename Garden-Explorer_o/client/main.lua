-- ============================================================================
--  Garden Explorer · cliente
--  Mapa (M) e minimapa apagados; áreas fixas sempre visíveis; o resto se
--  revela andando e fica salvo por personagem. Regiões, cidades e pontos de
--  descoberta entram no diário do explorador.
-- ============================================================================
local N = {
    HIDE_FOW        = 0x4B8F743A4A6D2FF8, -- SET_MINIMAP_HIDE_FOW (bool)  true = mapa todo revelado
    RESET_FOW       = 0xEB3CB3386C775D72,
    REVEAL_REGION   = 0xF8096DF9B87246E3, -- REVEAL_MINIMAP_FOW (hash da região)
    PLAYER_OVERRIDE = 0x63E7279D04160477, -- SET_FOW_UPDATE_PLAYER_OVERRIDE
    REVEAL_COORD    = 0x73348402566ECB6E, -- SET_MINIMAP_FOW_REVEAL_COORDINATE (x, y, z, hash), até 8 por frame
    REVEAL_VOLUME   = 0x63CBBD6CA6F321F9,
    SHOULD_UPDATE   = 0x632AA10BF7EA53D3,
    SET_ZONE        = 0xA657EC9DBC6CC900,
    VOLUME_SPHERE   = 0xB3FB80A32BAE3065,
    DELETE_VOLUME   = 0x43F867EF5C463A53,
    ZONE_AT         = 0x43AD8FC02B429D33, -- GET_MAP_ZONE_AT_COORDS (x, y, z, tipo) 1 = cidade, 10 = distrito
}
local P = 0
if type(Config.FowParam) == 'string' and Config.FowParam ~= '' then P = joaat(Config.FowParam)
elseif tonumber(Config.FowParam) then P = tonumber(Config.FowParam) end

local lang = Config.Language
do local k = GetResourceKvpString('exp_lang') if k == 'pt' or k == 'en' then lang = k end end
local function T(k, ...) return EXP_T(k, lang, ...) end
local function notify(msg, kind) TriggerEvent('garden-ui:notify', { title = T('title'), description = msg, type = kind or 'info' }) end
RegisterNetEvent('exp:toast', function(msg, kind) notify(msg, kind) end)

local S = {
    ready = false, peek = false, cells = {}, cellCount = 0, dirty = false,
    areas = {}, volumes = {}, marks = {}, found = {}, districts = {}, towns = {},
    set = { enabled = Config.Enabled, explore = Config.Explore, manualTrail = Config.ManualTrail, trailRadius = Config.TrailRadius },
    uiOpen = false,
}

-- hash das regiões e cidades -> id do config
local DH, TH = {}, {}
for _, d in ipairs(Config.Districts) do DH[joaat(d.id)] = d.id DH[joaat(d.id:lower())] = d.id end
for _, t in ipairs(Config.Towns) do TH[joaat(t.id)] = t.id TH[joaat(t.id:lower())] = t.id end
local function u32(h) h = tonumber(h) or 0 if h < 0 then h = h + 4294967296 end return math.floor(h) end
do
    local d2, t2 = {}, {}
    for h, v in pairs(DH) do d2[u32(h)] = v end
    for h, v in pairs(TH) do t2[u32(h)] = v end
    DH, TH = d2, t2
end

-- ------------------------------------------------------------------ névoa
local function fogOn()
    Citizen.InvokeNative(N.SET_ZONE, joaat('WORLD'))
    Citizen.InvokeNative(N.HIDE_FOW, false)
    Citizen.InvokeNative(N.SHOULD_UPDATE, true, 0)
    Citizen.InvokeNative(N.PLAYER_OVERRIDE, S.set.explore and true or false, 0)
end
local function fogOff() Citizen.InvokeNative(N.HIDE_FOW, true) end
local function revealPoint(x, y, z) Citizen.InvokeNative(N.REVEAL_COORD, x + 0.0, y + 0.0, z + 0.0, P) end

local function revealCircle(a)
    if not a or not a.radius then return end
    local r = a.radius + 0.0
    local vol = Citizen.InvokeNative(N.VOLUME_SPHERE, a.x + 0.0, a.y + 0.0, a.z + 0.0, 0.0, 0.0, 0.0, r, r, r, Citizen.ResultAsInteger())
    if vol and vol ~= 0 then
        Citizen.InvokeNative(N.REVEAL_VOLUME, vol, P)
        S.volumes[#S.volumes + 1] = vol
    end
    local step = math.max(40.0, (S.set.trailRadius or 120.0) * 0.6)
    local n = 0
    for dx = -r, r, step do
        for dy = -r, r, step do
            if dx * dx + dy * dy <= r * r then
                revealPoint(a.x + dx, a.y + dy, a.z)
                n = n + 1
                if n % 8 == 0 then Wait(0) end
            end
        end
    end
end
local function clearVolumes()
    for _, v in ipairs(S.volumes) do Citizen.InvokeNative(N.DELETE_VOLUME, v) end
    S.volumes = {}
end
local function revealFixed()
    for _, reg in ipairs(Config.RevealedRegions or {}) do Citizen.InvokeNative(N.REVEAL_REGION, type(reg) == 'number' and reg or joaat(reg)) end
    for _, a in ipairs(S.areas) do revealCircle(a) end
end
local function restoreCells()
    local n = 0
    for _, v in pairs(S.cells) do
        revealPoint(v[1], v[2], v[3])
        n = n + 1
        if n % 8 == 0 then Wait(0) end
    end
end
local applying = false
local function applyAll(reset)
    if applying then return end
    if not S.set.enabled then fogOff() S.ready = true return end
    applying = true
    fogOn()
    if reset then Citizen.InvokeNative(N.RESET_FOW, joaat('world')) clearVolumes() end
    revealFixed()
    restoreCells()
    S.ready = true
    applying = false
end

-- ------------------------------------------------------------------ exploração
local function cellKey(x, y) local s = Config.CellSize return math.floor(x / s) .. ':' .. math.floor(y / s) end
local function save(force)
    if not S.dirty and not force then return end
    TriggerServerEvent('exp:save', S.cells)
    S.dirty = false
end
local function zoneAt(c, typ) return u32(Citizen.InvokeNative(N.ZONE_AT, c.x, c.y, c.z, typ, Citizen.ResultAsInteger())) end
local function addCell(c)
    local k = cellKey(c.x, c.y)
    if S.cells[k] then return end
    S.cells[k] = { math.floor(c.x), math.floor(c.y), math.floor(c.z) }
    S.cellCount = S.cellCount + 1
    S.dirty = true
    -- região e cidade só são checadas quando entra num quadrado novo
    local d = DH[zoneAt(c, 10)]
    if d and not S.districts[d] then S.districts[d] = true TriggerServerEvent('exp:visit', 'district', d) end
    local t = TH[zoneAt(c, 1)]
    if t and not S.towns[t] then S.towns[t] = true TriggerServerEvent('exp:visit', 'town', t) end
end

CreateThread(function()
    local lastSave = GetGameTimer()
    while true do
        if S.ready and S.set.enabled and S.set.explore and not S.peek then
            local c = GetEntityCoords(PlayerPedId())
            addCell(c)
            if S.set.manualTrail then revealPoint(c.x, c.y, c.z) end
            if GetGameTimer() - lastSave > (Config.SaveInterval or 30000) then save() lastSave = GetGameTimer() end
            Wait(S.set.manualTrail and 0 or 1000)
        else
            Wait(500)
        end
    end
end)

-- pontos de descoberta
CreateThread(function()
    while true do
        Wait(Config.DiscoveryCheck or 1500)
        if S.ready and #S.marks > 0 then
            local c = GetEntityCoords(PlayerPedId())
            for _, m in ipairs(S.marks) do
                if not S.found[tostring(m.id)] and #(c - vector3(m.x, m.y, m.z)) <= (m.radius or 25.0) then
                    -- The server confirms proximity and grants the reward before
                    -- exp:found marks this point as discovered locally.
                    TriggerServerEvent('exp:discover', m.id)
                end
            end
        end
    end
end)
RegisterNetEvent('exp:found', function(id, name)
    S.found[tostring(id)] = true
    if Config.DiscoverySound then
        pcall(function() Citizen.InvokeNative(0x67C540AA08E4A6F5, 'Mission_Pass_Notify', 'Ledger_Sounds', true, 0) end)
    end
    SendNUIMessage({ action = 'discover', name = name, lang = lang })
end)

-- ------------------------------------------------------------------ dados do servidor
local function setWorld(d)
    if d.areas then S.areas = d.areas end
    if d.marks then S.marks = d.marks end
    if d.settings then S.set = d.settings end
end
RegisterNetEvent('exp:data', function(d)
    d = d or {}
    S.cells, S.cellCount = {}, 0
    for k, v in pairs(d.cells or {}) do S.cells[k] = v S.cellCount = S.cellCount + 1 end
    S.found, S.districts, S.towns = {}, {}, {}
    for _, id in ipairs(d.found or {}) do S.found[tostring(id)] = (d.foundAt and d.foundAt[id]) or true end
    for k, v in pairs(d.districts or {}) do S.districts[k] = v end
    for k, v in pairs(d.towns or {}) do S.towns[k] = v end
    setWorld(d)
    if d.coreReveals then print('[Garden-Explorer] ' .. T('warn_core')) end
    CreateThread(function() applyAll(true) end)
end)
RegisterNetEvent('exp:world', function(d)
    local before = json.encode(S.areas) .. tostring(S.set.enabled) .. tostring(S.set.explore)
    setWorld(d or {})
    if S.ready and before ~= json.encode(S.areas) .. tostring(S.set.enabled) .. tostring(S.set.explore) then CreateThread(function() applyAll(false) end) end
end)
RegisterNetEvent('exp:reapply', function() if S.ready and not S.peek then CreateThread(function() applyAll(true) end) end end)
RegisterNetEvent('exp:wipe', function()
    S.cells, S.cellCount, S.dirty, S.found, S.districts, S.towns = {}, 0, false, {}, {}, {}
    CreateThread(function() applyAll(true) end)
end)
RegisterNetEvent('exp:revealArea', function(a, keep)
    if type(a) ~= 'table' or not tonumber(a.x) then return end
    CreateThread(function()
        revealCircle(a)
        if keep then
            local r, s = a.radius or 200.0, Config.CellSize
            for dx = -r, r, s do
                for dy = -r, r, s do
                    if dx * dx + dy * dy <= r * r then
                        local k = cellKey(a.x + dx, a.y + dy)
                        if not S.cells[k] then S.cells[k] = { math.floor(a.x + dx), math.floor(a.y + dy), math.floor(a.z or 0.0) } S.cellCount = S.cellCount + 1 end
                    end
                end
            end
            S.dirty = true
            save(true)
        end
    end)
end)

local function load()
    Wait(Config.ApplyDelay or 4000)
    TriggerServerEvent('exp:lang', lang)
    TriggerServerEvent('exp:load')
end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() CreateThread(load) end)
RegisterNetEvent('vorp:SelectedCharacter', function() CreateThread(load) end)
RegisterNetEvent('RSGCore:Client:OnPlayerUnload', function() save() S.ready = false end)
CreateThread(function() Wait(1500) if LocalPlayer.state.isLoggedIn or GardenFW == 'standalone' then load() end end)
AddEventHandler('onResourceStop', function(res) if res ~= GetCurrentResourceName() then return end save() clearVolumes() end)

RegisterNetEvent('exp:toggleLang', function()
    lang = lang == 'pt' and 'en' or 'pt'
    SetResourceKvp('exp_lang', lang) TriggerServerEvent('exp:lang', lang)
    notify(T('lang'))
end)

-- ------------------------------------------------------------------ NUI
local function open(kind, data)
    save(true)
    S.uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', kind = kind, data = data, lang = lang, local_ = { cells = S.cellCount, peek = S.peek } })
end
local function close() S.uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end
RegisterNetEvent('exp:openJournal', function()
    Wait(300)
    local d = lib.callback.await('exp:journal', false)
    if d then open('journal', d) end
end)
RegisterNetEvent('exp:openAdmin', function(d) open('admin', d) end)
RegisterNUICallback('close', function(_, cb) close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('exp_lang', lang) TriggerServerEvent('exp:lang', lang) end
    cb('ok')
end)
RegisterNUICallback('cb', function(d, cb)
    if type(d.name) ~= 'string' or d.name:sub(1, 4) ~= 'exp:' then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)
RegisterNUICallback('tp', function(d, cb)
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if x then SetEntityCoords(PlayerPedId(), x, y, z, false, false, false, false) end
    cb('ok')
end)
RegisterNUICallback('pos', function(_, cb) local c = GetEntityCoords(PlayerPedId()) cb({ x = c.x, y = c.y, z = c.z }) end)
RegisterNUICallback('peek', function(_, cb)
    S.peek = not S.peek
    if S.peek then fogOff() notify(T('peek_on')) else CreateThread(function() applyAll(true) end) notify(T('peek_off')) end
    cb({ peek = S.peek })
end)
RegisterNUICallback('reapply', function(_, cb)
    S.peek = false
    CreateThread(function() applyAll(true) end)
    notify(T('reapplied'), 'success')
    cb('ok')
end)
