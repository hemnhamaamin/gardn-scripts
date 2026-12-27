-- ============================================================================
--  Garden Curral · cliente (base): idioma, RPC, avisos, animações, minigames
-- ============================================================================
UC = {}
local lang = GetResourceKvpString('gardenc:lang') or Config.Language
function UC.lang() return lang end
function UC.T(k, ...) return T(k, lang, ...) end
CreateThread(function() Wait(1500) TriggerServerEvent('gardenc:lang', lang) end)
RegisterCommand(Config.Commands.lang, function(_, a)
    local l = a[1]
    if l ~= 'pt' and l ~= 'en' then l = lang == 'pt' and 'en' or 'pt' end
    lang = l SetResourceKvp('gardenc:lang', l) TriggerServerEvent('gardenc:lang', l)
    UC.notify(UC.T('lang_set'))
end, false)

function UC.notify(msg, kind)
    if not msg or msg == '' then return end
    TriggerEvent('garden-ui:notify', { title = UC.T('title'), description = msg, type = kind or 'info', duration = 4500 })
end
RegisterNetEvent('gardenc:notify', function(msg, kind) UC.notify(msg, kind) end)

-- RPC
local calls, rid = {}, 0
function UC.rpc(name, data)
    rid = rid + 1
    local id = rid
    local p = promise.new()
    calls[id] = p
    TriggerServerEvent('gardenc:rpc', id, name, data or {})
    SetTimeout(10000, function() if calls[id] then calls[id]:resolve({ ok = false }) calls[id] = nil end end)
    local r = Citizen.Await(p)
    calls[id] = nil
    return r or { ok = false }
end
RegisterNetEvent('gardenc:rpc', function(id, res) if calls[id] then calls[id]:resolve(res) calls[id] = nil end end)
-- confere antes de animar; avisa o erro / checks before animating; shows the error
function UC.check(name, data)
    data = data or {} data.check = true
    local r = UC.rpc(name, data)
    data.check = nil
    if not r.ok then UC.notify(r.msg or UC.T('failed'), 'error') end
    return r.ok
end

-- ocupado / busy
local busy = false
function UC.busy() return busy end
function UC.setBusy(b) busy = b LocalPlayer.state:set('inv_busy', b, true) end

-- ---------------------------------------------------------------------------
-- animações / animations
-- ---------------------------------------------------------------------------
local function loadDict(d)
    if not DoesAnimDictExist(d) then return false end
    RequestAnimDict(d)
    local t = GetGameTimer() + 4000
    while not HasAnimDictLoaded(d) and GetGameTimer() < t do Wait(20) end
    return HasAnimDictLoaded(d)
end
-- 27/11: logo ao entrar o jogo ainda está carregando tudo e 5 s não bastava (porco dava "modelo inválido").
-- Agora espera até 15 s por padrão e pede o modelo de novo enquanto espera.
local function loadModel(m, ms)
    local h = type(m) == 'number' and m or joaat(m)
    if not IsModelValid(h) and not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + (ms or 15000)
    local again = GetGameTimer() + 2000
    while not HasModelLoaded(h) and GetGameTimer() < t do
        Wait(20)
        if GetGameTimer() > again then RequestModel(h) again = GetGameTimer() + 2000 end
    end
    return HasModelLoaded(h) and h or nil
end
UC.loadModel = loadModel
local held = nil
local function dropProp() if held and DoesEntityExist(held) then DeleteObject(held) end held = nil end
local function attach(a, ped)
    if not a.prop then return end
    local h = loadModel(a.prop) if not h then return end
    local c = GetEntityCoords(ped)
    held = CreateObject(h, c.x, c.y, c.z, true, true, false)
    local p, r = a.pos or { 0, 0, 0 }, a.rot or { 0, 0, 0 }
    AttachEntityToEntity(held, ped, GetEntityBoneIndexByName(ped, a.bone or 'SKEL_R_Hand'), p[1], p[2], p[3], r[1], r[2], r[3], true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(h)
end
-- começa a animação (key de Config.Anims ou um cenário) / starts an animation
function UC.anim(key, face, scenario)
    local ped = PlayerPedId()
    if face then TaskTurnPedToFaceCoord(ped, face.x, face.y, face.z, 700) Wait(700) end
    local a = Config.Anims[key] or {}
    local sc = scenario or a.scenario
    if not sc and a.dict and loadDict(a.dict) then
        TaskPlayAnim(ped, a.dict, a.name, a.blendIn or 4.0, a.blendOut or -4.0, a.loop and -1 or (a.ms or -1), a.flag or (a.loop and 1 or 0), 0.0, false, 0, false, '', false)
        if a.rate then
            local t = GetGameTimer() + 1000
            while not IsEntityPlayingAnim(ped, a.dict, a.name, 3) and GetGameTimer() < t do Wait(0) end
            SetEntityAnimSpeed(ped, a.dict, a.name, a.rate + 0.0)
        end
        attach(a, ped)
    else
        sc = sc or a.fallback or 'WORLD_HUMAN_CROUCH_INSPECT'
        TaskStartScenarioInPlace(ped, joaat(sc), a.ms or -1, true, false, false, false)
    end
    return a.ms or 5000
end
function UC.stop()
    local ped = PlayerPedId()
    dropProp()
    ClearPedTasks(ped)
    -- cenários deixam o objeto na mão: solta / scenarios can leave the prop in hand
    SetTimeout(600, function() if IsPedUsingAnyScenario(ped) then ClearPedTasksImmediately(ped) end end)
end
-- anima por um tempo com barra pequena no canto; X cancela / timed animation with a small corner bar; X cancels
function UC.timed(key, label, face, scenario, ms)
    UC.setBusy(true)
    local dur = ms or UC.anim(key, face, scenario)
    SendNUIMessage({ action = 'bar', show = true, label = label, ms = dur, hint = UC.T('mg_cancel') })
    local t, ok = GetGameTimer() + dur, true
    while GetGameTimer() < t do
        Wait(0)
        DisableControlAction(0, 0x8CC9CD42, true)
        if IsDisabledControlJustPressed(0, 0x8CC9CD42) then ok = false break end   -- X
    end
    SendNUIMessage({ action = 'bar', show = false })
    UC.stop()
    UC.setBusy(false)
    if not ok then UC.notify(UC.T('cancelled')) end
    return ok
end

-- ---------------------------------------------------------------------------
-- seguir o animal (comida e ovos): a barra enche perto dele e volta quando se afasta
-- ---------------------------------------------------------------------------
function UC.follow(label, ped)
    local F = Config.Follow or { Seconds = 60, Dist = 3.0 }
    UC.setBusy(true)
    local need, prog, last, sent, ok = (F.Seconds or 60) * 1000, 0, GetGameTimer(), 0, true
    SendNUIMessage({ action = 'barp', show = true, label = label, pct = 0, hint = UC.T('follow_h') })
    while true do
        Wait(0)
        DisableControlAction(0, 0x8CC9CD42, true)
        if IsDisabledControlJustPressed(0, 0x8CC9CD42) then ok = false break end   -- X
        if not ped or not DoesEntityExist(ped) or IsEntityDead(PlayerPedId()) then ok = false break end
        local now = GetGameTimer()
        local dt = now - last
        last = now
        local near = #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(ped)) <= (F.Dist or 3.0)
        prog = near and (prog + dt) or math.max(0, prog - dt)
        if now - sent > 100 then
            sent = now
            SendNUIMessage({ action = 'barp', show = true, label = label, pct = prog / need, far = not near, hint = UC.T(near and 'follow_h' or 'follow_far') })
        end
        if prog >= need then break end
    end
    SendNUIMessage({ action = 'barp', show = false })
    UC.setBusy(false)
    if not ok then UC.notify(UC.T('cancelled')) end
    return ok
end

-- ---------------------------------------------------------------------------
-- minigames no canto / corner minigames  → true/false, nota 0..1
-- ---------------------------------------------------------------------------
local mg = nil
function UC.minigame(kind)
    local p = promise.new()
    mg = p
    SetNuiFocus(true, false)
    SendNUIMessage({ action = 'mg', kind = kind, cfg = Config.Minigames[kind] or {}, title = UC.T('mg_' .. kind), hint = UC.T('mg_' .. kind .. '_h'), cancel = UC.T('mg_cancel') })
    local r = Citizen.Await(p)
    mg = nil
    SetNuiFocus(false, false)
    return r and r.win == true, tonumber(r and r.score) or 0
end
RegisterNUICallback('mgDone', function(d, cb) cb(1) if mg then mg:resolve(d) end end)
AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    dropProp()
    if mg then SetNuiFocus(false, false) end
end)

-- painel pequeno de informação (colmeia) / small info card
function UC.card(data) SendNUIMessage({ action = 'card', data = data }) end

-- ---------------------------------------------------------------------------
-- ALT (Garden-UI): perto aparece só o nome, segurando ALT aparecem as opções
-- ---------------------------------------------------------------------------
local Groups, sig, UI = {}, {}, 'gardencurral'
function UC.offer(id, title, items)
    local labels = {}
    for _, it in ipairs(items or {}) do labels[#labels + 1] = it[1] end
    local s = title and (title .. '|' .. table.concat(labels, ',')) or nil
    if s == sig[id] then if title then Groups[id].items = items end return end
    sig[id] = s
    if title and items and #items > 0 then
        Groups[id] = { title = title, items = items }
        local list = {}
        for i, it in ipairs(items) do list[#list + 1] = { key = i == 1 and Config.Interact.Label or tostring(i), label = it[1], act = id .. ':' .. i } end
        TriggerEvent('garden-ui:prompts', UI .. '_' .. id, { title = title, alt = true, items = list })
    else
        Groups[id] = nil
        TriggerEvent('garden-ui:prompts', UI .. '_' .. id, nil)
    end
end
AddEventHandler('garden-ui:choose', function(id, act)
    if type(id) ~= 'string' or id:sub(1, #UI + 1) ~= UI .. '_' then return end
    local gid, i = tostring(act or ''):match('^(.-):(%d+)$')
    local g = gid and Groups[gid]
    local it = g and g.items[tonumber(i)]
    if it and it[2] and not busy then CreateThread(it[2]) end
end)
AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    for id in pairs(Groups) do TriggerEvent('garden-ui:prompts', UI .. '_' .. id, nil) end
end)

-- ---------------------------------------------------------------------------
-- regras do painel chegam do servidor / panel rules from the server
-- ---------------------------------------------------------------------------
local rulesV = -1
local function setPath(path, v)
    local t, parts = Config, {}
    for part in path:gmatch('[^%.]+') do parts[#parts + 1] = part end
    for i = 1, #parts - 1 do t = t[parts[i]] if type(t) ~= 'table' then return end end
    t[parts[#parts]] = v
end
CreateThread(function()
    while true do
        local g = GlobalState.curralRules
        if g and g.v ~= rulesV then rulesV = g.v for path, v in pairs(g.r or {}) do setPath(path, v) end end
        Wait(3000)
    end
end)

-- ---------------------------------------------------------------------------
-- painel central / central panel  (/curral_mestre)
-- ---------------------------------------------------------------------------
local RULES = {
    { 'Needs.FedHours', 'num', { pt = 'Comida dura (horas)', en = 'Food lasts (hours)' } },
    { 'Needs.CleanHours', 'num', { pt = 'Curral limpo dura (horas)', en = 'Clean pen lasts (hours)' } },
    { 'Needs.Cooldown', 'num', { pt = 'Espera para coletar do mesmo animal (min)', en = 'Wait to collect from the same animal (min)' } },
    { 'Needs.BrushBonusHours', 'num', { pt = 'Escovado dá bônus por (horas)', en = 'Brushing bonus lasts (hours)' } },
    { 'Needs.NeedWater', 'bool', { pt = 'Precisa de água no bebedouro', en = 'Needs water in the trough' } },
    { 'Trough.PerBucket', 'num', { pt = 'Um balde enche (%)', en = 'One bucket fills (%)' } },
    { 'Trough.DecayPerHour', 'num', { pt = 'Bebedouro seca por hora (%)', en = 'Trough dries per hour (%)' } },
    { 'Dung.Every', 'num', { pt = 'Esterco novo a cada (min)', en = 'New manure every (min)' } },
    { 'Dung.MaxPerPen', 'num', { pt = 'Máximo de esterco por cercado', en = 'Max manure per pen' } },
    { 'Dung.Native', 'bool', { pt = 'Recolher esterco nativo do mapa', en = 'Collect native map manure' } },
    { 'Hive.HoneyPerFlowerHour', 'num', { pt = 'Mel por flor por hora', en = 'Honey per flower per hour' } },
    { 'Hive.MaxHoney', 'num', { pt = 'Mel máximo na colmeia', en = 'Max honey in a hive' } },
    { 'Hive.MaxPerPlayer', 'num', { pt = 'Colmeias por pessoa', en = 'Hives per person' } },
    { 'Hive.FlowerRadius', 'num', { pt = 'Raio das flores (m)', en = 'Flower radius (m)' } },
    { 'Hive.Model', 'text', { pt = 'Prop da colmeia', en = 'Hive prop' } },
    { 'ShopNeedsJob', 'bool', { pt = 'Armazém só para o emprego', en = 'Store only for the job' } },
    { 'Kit.Enabled', 'bool', { pt = 'Kit grátis ligado', en = 'Free kit on' } },
    { 'Kit.Every', 'num', { pt = 'Kit grátis a cada (min)', en = 'Free kit every (min)' } },
    { 'FeedPen', 'bool', { pt = 'Cocho alimenta o cercado todo', en = 'Trough feeds the whole pen' } },
    { 'Follow.Seconds', 'num', { pt = 'Comida e ovos: tempo seguindo o animal (s)', en = 'Feed and eggs: time following the animal (s)' } },
    { 'Follow.Dist', 'num', { pt = 'Comida e ovos: distância do animal (m)', en = 'Feed and eggs: distance to the animal (m)' } },
    { 'Minigames.milk.pulls', 'num', { pt = 'Ordenha: puxadas', en = 'Milking: pulls' } },
}
for _, n in ipairs(Config.Shop) do RULES[#RULES + 1] = { 'Items.' .. n .. '.price', 'num', { pt = 'Preço: ' .. LL(Config.Items[n].label, 'pt'), en = 'Price: ' .. LL(Config.Items[n].label, 'en') } } end
local function getPath(path)
    local t = Config
    for part in path:gmatch('[^%.]+') do if type(t) ~= 'table' then return nil end t = t[part] end
    return t
end
local panelOpen = false
function UC.openPanel()
    local r = UC.rpc('adminData')
    if not r.ok then return UC.notify(UC.T('failed'), 'error') end
    local rules = {}
    for _, x in ipairs(RULES) do rules[#rules + 1] = { path = x[1], kind = x[2], label = LL(x[3], UC.lang()), value = getPath(x[1]), changed = r.rules[x[1]] ~= nil } end
    r.ruleList = rules
    r.lang = UC.lang()
    panelOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'admin', data = r })
end
local function closePanel() panelOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'admin', close = true }) end
RegisterCommand('curral_mestre', function() CreateThread(function() if UC.rpc('isAdmin').ok then UC.openPanel() end end) end, false)
RegisterNUICallback('admClose', function(_, cb) cb(1) closePanel() end)
RegisterNUICallback('adm', function(d, cb)
    CreateThread(function()
        local r = UC.rpc(d.name, d.data or {})
        cb(r)
        if r.ok and d.reload then Wait(150) UC.openPanel() end
    end)
end)
RegisterNUICallback('admPlace', function(d, cb)
    cb(1) closePanel()
    CreateThread(function() Wait(200) UC.addPoint(d.kind, d.pen, d.sp, d.prop, tonumber(d.count) or 1, d.multi == true) Wait(300) UC.openPanel() end)
end)
RegisterNUICallback('admGo', function(d, cb)
    cb(1) closePanel()
    local ped = PlayerPedId()
    SetEntityCoords(ped, (tonumber(d.x) or 0) + 0.0, (tonumber(d.y) or 0) + 0.0, (tonumber(d.z) or 0) + 1.0, false, false, false, false)
end)
RegisterNUICallback('admShow', function(_, cb) cb({ on = UC.togglePoints() }) end)
