-- ============================================================================
--  Garden Pets · cliente (núcleo) / client (core)
--  telas: loja · ficha · veterinário · roda · adestramento · mestre · bolsa
-- ============================================================================
GPE = GPE or {}
GPE.view = nil
GPE.Mine = {}       -- meus pets (resumo do servidor) / my pets (server summary)

local lang = Config.Language
do local k = GetResourceKvpString('gpe_lang') if k == 'pt' or k == 'en' then lang = k end end
function GPE.lang() return lang end
function GPE.T(key, ...) return LT(lang, key, ...) end
function GPE.notify(msg, kind) ClientBridge.Notify(msg, kind) end
RegisterNetEvent('gpe:notify', function(msg, kind) GPE.notify(msg, kind) end)

CreateThread(function() Wait(3000) TriggerServerEvent('gpe:ready', lang) end)

-- configuração do mestre / master configuration
local cfgSig = nil
local function applyCfg(v)
    local sig = json.encode(v or {})
    if sig == cfgSig then return end
    cfgSig = sig
    GPE.applyCfg(v)
end
applyCfg(GlobalState.gpeCfg)
AddStateBagChangeHandler('gpeCfg', 'global', function(_, _, v) applyCfg(v) end)

RegisterNetEvent('gpe:mine', function(list)
    if type(list) ~= 'table' then return end
    GPE.Mine = list
    if GPE.onMine then GPE.onMine(list) end
end)
function GPE.mineById(id) for _, p in ipairs(GPE.Mine) do if p.id == id then return p end end return nil end

-- ---------------------------------------------------------------------------
-- RPC
-- ---------------------------------------------------------------------------
local rpcSeq, rpcWait = 0, {}
RegisterNetEvent('gpe:rpc', function(id, res)
    local p = rpcWait[id]
    if p then rpcWait[id] = nil p:resolve(res) end
end)
function GPE.rpc(name, data)
    rpcSeq = rpcSeq + 1
    local id = rpcSeq
    local p = promise.new()
    rpcWait[id] = p
    TriggerServerEvent('gpe:rpc', id, name, data or {})
    SetTimeout(10000, function() if rpcWait[id] then rpcWait[id] = nil p:resolve({ ok = false, timeout = true }) end end)
    return Citizen.Await(p)
end

-- ---------------------------------------------------------------------------
-- modelos, animações, partículas / models, animations, particles
-- ---------------------------------------------------------------------------
function GPE.loadModel(model)
    if model == nil or model == '' or model == 0 then return nil end
    local m = type(model) == 'number' and model or joaat(tostring(model))
    if not IsModelValid(m) then return nil end
    RequestModel(m)
    local t = GetGameTimer() + 6000
    while not HasModelLoaded(m) and GetGameTimer() < t do Wait(20) end
    return HasModelLoaded(m) and m or nil
end
function GPE.loadDict(dict)
    if not DoesAnimDictExist(dict) then return false end
    RequestAnimDict(dict)
    local t = GetGameTimer() + 4000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < t do Wait(20) end
    return HasAnimDictLoaded(dict)
end
function GPE.anim(ped, dict, name, flag, ms)
    if not GPE.loadDict(dict) then return false end
    TaskPlayAnim(ped, dict, name, 4.0, -4.0, ms or -1, flag or 0, 0.0, false, 0, false, '', false)
    return true
end
-- toca a animação configurada (Config.Anims) e devolve o tempo / plays a configured animation
function GPE.play(key, ped)
    ped = ped or PlayerPedId()
    local a = Config.Anims[key]
    if not a then return 0 end
    local flag = a.loop and 1 or 0
    if a.upper then flag = flag + 16 + 32 end
    GPE.anim(ped, a.dict, a.name, flag, a.loop and -1 or (a.ms or -1))
    return a.ms or 0
end
function GPE.stopAnim(ped) ClearPedTasks(ped or PlayerPedId()) end

-- cenário num bicho / scenario on an animal
function GPE.scenario(e, name, ms)
    if not name or not e or not DoesEntityExist(e) then return false end
    ClearPedTasks(e)
    TaskStartScenarioInPlace(e, joaat(name), ms or -1, true, false, false, false)
    return true
end

local ptfxLoaded = {}
local function loadFx(dict)
    if ptfxLoaded[dict] then return true end
    local h = joaat(dict)
    if not HasNamedPtfxAssetLoaded(h) then
        RequestNamedPtfxAsset(h)
        local t = GetGameTimer() + 4000
        while not HasNamedPtfxAssetLoaded(h) do if GetGameTimer() > t then return false end Wait(10) end
    end
    ptfxLoaded[dict] = true
    return true
end
function GPE.fxAt(key, c, scale)
    local f = Config.Fx[key]
    if not f or not c or not loadFx(f[1]) then return end
    UseParticleFxAsset(f[1])
    StartParticleFxNonLoopedAtCoord(f[2], c.x + 0.0, c.y + 0.0, c.z + 0.0, 0.0, 0.0, 0.0, (scale or 1.0) + 0.0, false, false, false)
end

local busy = false
function GPE.busy() return busy end
function GPE.setBusy(b) busy = b LocalPlayer.state:set('inv_busy', b, true) end

-- sons / sounds
function GPE.sfxLocal(kind, dist, range) SendNUIMessage({ action = 'sfx', kind = kind, vol = dist and math.max(0.06, 1.0 - dist / (range or 30.0)) or 1.0 }) end
RegisterNetEvent('gpe:sfx', function(kind, dist, range) GPE.sfxLocal(kind, dist, range) end)

-- controle de rede / network control
function GPE.control(e)
    if not e or not DoesEntityExist(e) then return false end
    local t = GetGameTimer() + 1500
    NetworkRequestControlOfEntity(e)
    while not NetworkHasControlOfEntity(e) and GetGameTimer() < t do Wait(40) NetworkRequestControlOfEntity(e) end
    return NetworkHasControlOfEntity(e)
end
function GPE.netOf(e)
    if not e or not DoesEntityExist(e) then return 0 end
    if not NetworkGetEntityIsNetworked(e) then pcall(NetworkRegisterEntityAsNetworked, e) end
    return NetworkGetEntityIsNetworked(e) and NetworkGetNetworkIdFromEntity(e) or 0
end

-- ---------------------------------------------------------------------------
-- telas (NUI) / windows
-- ---------------------------------------------------------------------------
function GPE.show(view, payload)
    GPE.view = view
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', view = view, lang = lang, data = payload or {}, img = Config.ImagePath })
end
function GPE.close()
    if not GPE.view then return end
    GPE.view = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if GPE.onClose then GPE.onClose() end
end

local RPCS = { shop = 'shop', pet = 'pet', vet = 'vet', admin = 'admin', bag = 'state', shelter = 'shelter' }
function GPE.open(view, extra)
    if GPE.view or busy then return end
    local data = view == 'admin' and { op = 'view' } or (extra or {})
    local r = GPE.rpc(RPCS[view] or 'state', data)
    if not r or not r.ok then return end
    if view == 'admin' then
        local st = GPE.rpc('state')
        if not st or not st.ok then return end
        st.admin = r.admin
        r = st
    end
    for k, v in pairs(extra or {}) do if r[k] == nil then r[k] = v end end
    GPE.show(view, r)
end
RegisterNetEvent('gpe:open', function(view, payload) GPE.open(view, payload) end)

RegisterNUICallback('close', function(_, cb) if GPE.view == 'stray' or GPE.view == 'fit' then cb('ok') return end GPE.close() if GPE.previewOff then GPE.previewOff() end cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then
        lang = d.lang
        SetResourceKvp('gpe_lang', lang)
        TriggerServerEvent('gpe:lang', lang)
    end
    local v = GPE.view or ''
    if v == 'wheel' or v == 'train' or v == 'stray' or v == 'fit' then cb({ ok = true }) return end
    cb(GPE.rpc(RPCS[v] or 'state', v == 'admin' and { op = 'view' } or {}))
end)

-- ações das telas / window actions
local ALLOWED = { state = true, shop = true, adopt = true, buy = true, sell = true, pet = true, rename = true, release = true, transfer = true,
                  care = true, vet = true, vetDo = true, admin = true, use = true, call = true, store = true, shelter = true, shelterGive = true }
RegisterNUICallback('act', function(d, cb)
    local name, data = d.name, d.data or {}
    if GPE.uiAct[name] then cb(GPE.uiAct[name](data) or { ok = true }) return end
    if not ALLOWED[name] then cb({ ok = false }) return end
    local r = GPE.rpc(name, data)
    if name == 'use' and r and r.used then GPE.close() end
    cb(r or { ok = false })
end)
RegisterNUICallback('sfx', function(_, cb) cb('ok') end)
GPE.uiAct = {}
GPE.uiAct.place = function(data) GPE.close() CreateThread(function() Wait(150) GPE.adminPlace(data) end) return { ok = true } end
GPE.uiAct.tp = function(data)
    GPE.close()
    CreateThread(function()
        local x, y, z = tonumber(data.x), tonumber(data.y), tonumber(data.z)
        if not x then return end
        DoScreenFadeOut(300) Wait(350)
        SetEntityCoordsNoOffset(PlayerPedId(), x + 1.5, y, z + 0.5, false, false, false)
        Wait(500) DoScreenFadeIn(400)
    end)
    return { ok = true }
end

-- subiu de nível / level up
RegisterNetEvent('gpe:levelUp', function(id, name, lv)
    GPE.sfxLocal('levelup')
    SendNUIMessage({ action = 'levelup', level = lv, label = name, lang = lang })
end)

-- ---------------------------------------------------------------------------
-- HUD dos pets fora / HUD of pets out
-- ---------------------------------------------------------------------------
function GPE.hud()
    if not Config.Hud then return end
    local list = {}
    for _, p in ipairs(GPE.Mine) do
        if p.out and GPE.petEnt and GPE.petEnt(p.id) then
            list[#list + 1] = { id = p.id, name = p.name, level = p.level, health = p.health, needs = p.needs, mood = p.mood, species = p.species, kind = p.kind }
        end
    end
    SendNUIMessage({ action = 'hud', list = list, lang = lang })
end
GPE.onMine = function() GPE.hud() end

-- ---------------------------------------------------------------------------
-- comandos / commands
-- ---------------------------------------------------------------------------
RegisterCommand(Config.LangCommand, function(_, args)
    local l = (args[1] or ''):lower()
    if l ~= 'pt' and l ~= 'en' then l = lang == 'pt' and 'en' or 'pt' end
    lang = l
    SetResourceKvp('gpe_lang', lang)
    TriggerServerEvent('gpe:lang', lang)
    GPE.notify(GPE.T('lang_set'), 'info')
    GPE.hud()
end, false)

CreateThread(function()
    Wait(1500)
    local en = lang == 'en'
    TriggerEvent('chat:addSuggestion', '/' .. Config.Command, en and 'Pets: quick wheel (call, store, tricks, play)' or 'Pets: roda rápida (chamar, guardar, truques, brincar)', {})
    TriggerEvent('chat:addSuggestion', '/' .. Config.AdminCommand, en and 'Pets: central panel (admin · tester)' or 'Pets: painel central (admin · tester)', {})
    TriggerEvent('chat:addSuggestion', '/' .. Config.LangCommand, 'pt | en', { { name = 'idioma', help = 'pt | en' } })
end)

GPE.cleanups = GPE.cleanups or {}
function GPE.onCleanup(fn) GPE.cleanups[#GPE.cleanups + 1] = fn end
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if GPE.view then SetNuiFocus(false, false) end
    for _, fn in ipairs(GPE.cleanups) do pcall(fn) end
end)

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
    -- 28/11: minijogo do Garden-UI (sequência de letras: ganhar a confiança do bicho). Errou, só recomeça.
    if Config.WorkMinigame ~= false and ms >= 2500 and GetResourceState('Garden-UI') == 'started' then
        local okCall, res = pcall(function()
            return exports['Garden-UI']:minigame('keys', { count = ms >= 15000 and 5 or 3, minMs = ms, time = ms // 1000 + 15,
                label = tostring(d.label or ''):gsub('%.+$', ''), icon = 'paw' })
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
