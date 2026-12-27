-- ============================================================================
--  Garden Clima · cliente (telas, boletins, jornal, itens)
-- ============================================================================
GCL = GCL or {}
GCL.uiOpen = false

local lang = Config.Language
do local k = GetResourceKvpString('gcl_lang') if k == 'pt' or k == 'en' then lang = k end end
function GCL.lang() return lang end
CreateThread(function() Wait(2000) TriggerServerEvent('gcl:lang', lang) end)

function GCL.notify(msg, kind)
    if GetResourceState('Garden-UI') == 'started' or LocalPlayer.state.gardenUI then
        TriggerEvent('garden-ui:notify', { title = 'Clima', description = msg, type = kind or 'info' })
    else
        SendNUIMessage({ action = 'toast', msg = msg, kind = kind or 'info' })
    end
end
RegisterNetEvent('gcl:toast', function(msg, kind) GCL.notify(msg, kind) end)

-- ---------------------------------------------------------------------------
-- telas
-- ---------------------------------------------------------------------------
local liveView = nil
local function liveLoop()
    CreateThread(function()
        while GCL.uiOpen and liveView do
            SendNUIMessage({ action = 'live', st = GCL.current and GCL.current() or GlobalState.gclima, clock = GlobalState.gclimaClock, meta = GlobalState.gclimaMeta,
                now = GCL.nowEpoch(), temp = GCL.localTemp(), localMode = not GCL.syncEnabled(), game = GCL.gameWeather() })
            Wait(1000)
        end
    end)
end

function GCL.open(view, data, keepInput)
    GCL.uiOpen = true
    liveView = view
    SetNuiFocus(true, true)
    if keepInput then SetNuiFocusKeepInput(true) end
    SendNUIMessage({ action = 'open', view = view, data = data, lang = lang, now = GCL.nowEpoch(), clock = GlobalState.gclimaClock, cfg = { img = GlobalState.gclimaImg or Config.ImagePath } })
    liveLoop()
end
function GCL.close()
    GCL.uiOpen = false
    liveView = nil
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({ action = 'close' })
end
RegisterNUICallback('close', function(_, cb) GCL.close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('gcl_lang', lang) TriggerServerEvent('gcl:lang', lang) end
    cb('ok')
end)
RegisterNUICallback('act', function(d, cb)
    local r = lib.callback.await('gcl:act', false, d.name, d.data or {})
    if r and r.msg and d.name ~= 'refresh' then GCL.notify(r.msg, r.kind or (r.ok == false and 'error' or 'info')) end
    cb(r or { ok = false })
end)
RegisterNUICallback('stopPreview', function(_, cb) GCL.stopPreview() cb('ok') end)

-- temperatura local (jogo + ajuste do clima)
function GCL.localTemp()
    local c = GetEntityCoords(PlayerPedId())
    local ok, t = pcall(GetTemperatureAtCoords, c.x, c.y, c.z)
    if not ok or type(t) ~= 'number' then t = 20.0 end
    local st = GlobalState.gclima or {}
    local metric = true
    pcall(function() metric = ShouldUseMetricTemperature() end)
    return { c = math.floor((t + (st.temp or 0)) * 10 + 0.5) / 10, metric = metric, wind = math.floor((GetWindSpeed() or 0) * 3.6), interior = GetInteriorFromEntity(PlayerPedId()) ~= 0 }
end

-- painel
local function openPanel()
    local d = lib.callback.await('gcl:panel', false)
    if not d or not d.ok then return end
    GCL.open('panel', d)
end
RegisterNetEvent('gcl:openPanel', openPanel)
AddEventHandler('gcl:openPanelLocal', function() TriggerServerEvent('gcl:requestPanel') end)

-- itens e /tempo
RegisterNetEvent('gcl:item', function(view, data)
    if GCL.uiOpen then return end
    data = data or {}
    if view == 'thermo' then data.temp = GCL.localTemp() end
    if view == 'player' then data.temp = GCL.localTemp() end
    GCL.open(view, data)
end)

-- boletins e jornal
local lastB = nil
RegisterNetEvent('gcl:bulletin', function(b)
    lastB = b
    SendNUIMessage({ action = 'bulletin', b = b, lang = lang, secs = Config.Bulletins.ShowSeconds, sound = Config.Bulletins.Sound, now = GCL.nowEpoch(), clock = GlobalState.gclimaClock })
end)
RegisterNetEvent('gcl:edition', function(e)
    GCL.notify(GCL_T('ed_new', lang, e.name or 'Jornal', e.title or ''), 'info')
end)

-- sugestões do chat
CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/' .. Config.Command, lang == 'en' and 'Weather center: live, week, climates, events, bulletins, newspaper and clock' or 'Central do clima: ao vivo, semana, climas, eventos, boletins, jornal e relógio', {})
    TriggerEvent('chat:addSuggestion', '/' .. Config.PlayerCommand, lang == 'en' and 'Weather now, latest bulletin and newspaper' or 'Clima agora, último boletim e jornal', {})
end)

AddEventHandler('onResourceStop', function(res) if res == GetCurrentResourceName() and GCL.uiOpen then SetNuiFocus(false, false) end end)
