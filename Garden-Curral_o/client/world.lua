local Reported = {}   -- animais mortos já avisados ao servidor
-- ============================================================================
--  Garden Curral · cliente (mundo): animais fixos, esterco, colmeias, ALT e tarefas
-- ============================================================================
local Peds, Dung, Hives = {}, {}, {}        -- [pointId] = ped · [dungId] = obj · [hiveId] = { obj, fx }
local Points, Task = {}, nil
local showPoints = false

local function v3(p) return vector3(p.x + 0.0, p.y + 0.0, p.z + 0.0) end
local function me() return GetEntityCoords(PlayerPedId()) end
local function spLabel(sp) return LL(Config.Species[sp].label, UC.lang()) end
local function itemLabel(n) return LL((Config.Items[n] or {}).label or n, UC.lang()) end

-- ---------------------------------------------------------------------------
-- spawn local (cada jogador vê os mesmos animais nos mesmos pontos)
-- ---------------------------------------------------------------------------
-- o servidor pede para este jogador criar os animais (em rede: todos veem os mesmos)
-- bicho do curral que já existe perto (não cria outro igual) / existing pen animal nearby (no duplicate)
local function existing(id, x, y, z)
    for _, ped in ipairs(GetGamePool('CPed')) do
        if DoesEntityExist(ped) and not IsPedAPlayer(ped) and not IsEntityDead(ped) and Entity(ped).state.gardenc == id
            and #(GetEntityCoords(ped) - vector3(x, y, z)) < 80.0 and NetworkGetEntityIsNetworked(ped) then
            return NetworkGetNetworkIdFromEntity(ped)
        end
    end
end
RegisterNetEvent('gardenc:spawnAnimals', function(list)
    for i, p in ipairs(list or {}) do
        if i > 1 then Wait(200) end   -- um de cada vez, sem sobrecarregar a rede
        local sp = Config.Species[p.sp]
        local net = existing(p.id, p.x, p.y, p.z) or 0
        if net ~= 0 then sp = nil end
        if sp then
            local mdl = sp.models[math.random(1, #sp.models)]
            local h = UC.loadModel(mdl)
            for _ = 1, 2 do                       -- 27/11: mais 2 tentativas antes de desistir
                if h then break end
                Wait(3000)
                h = UC.loadModel(mdl)
            end
            if h then
                -- 27/11: até 3 tentativas (pool de NPCs cheio ou área ainda carregando)
                local ped = 0
                for try = 1, 3 do
                    Citizen.InvokeNative(0x0A3720F162A033C9, p.x + 0.0, p.y + 0.0, p.z + 0.0)   -- REQUEST_COLLISION_AT_COORD
                    ped = CreatePed(h, p.x + 0.0, p.y + 0.0, p.z + 0.2, (p.h or 0.0) + 0.0, true, true, false, false)
                    local t = GetGameTimer() + 2000
                    while not DoesEntityExist(ped) and GetGameTimer() < t do Wait(20) end
                    if DoesEntityExist(ped) then break end
                    Wait(1500)
                end
                if DoesEntityExist(ped) then
                    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)          -- pelagem (sem isso fica invisível)
                    SetEntityAsMissionEntity(ped, true, true)
                    PlaceEntityOnGroundProperly(ped, true)
                    Entity(ped).state:set('gardenc', p.id, true)
                    UC.calm(ped)
                    Citizen.InvokeNative(0xE054346CA3A0F315, ped, p.cx + 0.0, p.cy + 0.0, p.cz + 0.0, p.r + 0.0, 3.0, 8.0)
                    local tn = GetGameTimer() + 2000
                    while not NetworkGetEntityIsNetworked(ped) and GetGameTimer() < tn do NetworkRegisterEntityAsNetworked(ped) Wait(20) end
                    net = NetworkGetNetworkIdFromEntity(ped)
                    SetNetworkIdExistsOnAllMachines(net, true)
                else
                    print(('^1[Garden-Curral] não consegui criar %s no ponto #%d^0'):format(p.sp, p.id))
                end
                SetModelAsNoLongerNeeded(h)
            else
                print(('^1[Garden-Curral] não carregou o modelo de %s (%s) depois de 3 tentativas^0'):format(p.sp, tostring(mdl)))
            end
        end
        UC.rpc('liveSet', { id = p.id, net = net })
    end
end)

local Troughs = {}   -- cochos postos pelo script (id do ponto → objeto, ou false quando o mapa já tem um)
local function spawnObj(model, x, y, z, h)
    local m = UC.loadModel(model) if not m then return nil end
    local o = CreateObject(m, x + 0.0, y + 0.0, z + 0.0, false, false, false)
    SetEntityHeading(o, (h or 0.0) + 0.0)
    PlaceObjectOnGroundProperly(o)
    FreezeEntityPosition(o, true)
    SetModelAsNoLongerNeeded(m)
    return o
end
-- abelhas: sempre em volta da colmeia (presas no objeto, no centro da casinha)
-- tenta os efeitos da lista Config.Hive.Fx até um funcionar / tries each effect until one works
local fxAssets = {}
local function loadAsset(d)
    if fxAssets[d] ~= nil then return fxAssets[d] end
    local h = joaat(d)
    RequestNamedPtfxAsset(h)
    local t = GetGameTimer() + 4000
    while not HasNamedPtfxAssetLoaded(h) and GetGameTimer() < t do Wait(20) end
    fxAssets[d] = HasNamedPtfxAssetLoaded(h)
    return fxAssets[d]
end
local fxWorks = nil   -- índice do efeito que funcionou
local function fxList()
    local f = Config.Hive.Fx
    if type(f) == 'table' and type(f[1]) == 'string' then return { f } end
    return f or {}
end
local function startFx(f, obj, c)
    if not loadAsset(f[1]) then return 0 end
    UseParticleFxAsset(f[1])
    local z = Config.Hive.FxHeight or 0.6
    if obj and DoesEntityExist(obj) then
        return StartParticleFxLoopedOnEntity(f[2], obj, 0.0, 0.0, z + 0.0, 0.0, 0.0, 0.0, (f[3] or 1.0) + 0.0, false, false, false) or 0
    end
    return StartParticleFxLoopedAtCoord(f[2], c.x, c.y, c.z + z, 0.0, 0.0, 0.0, (f[3] or 1.0) + 0.0, false, false, false, false) or 0
end
local function beeFx(c, obj)
    local list = fxList()
    if fxWorks then return startFx(list[fxWorks], obj, c) end
    for i, f in ipairs(list) do
        local h = startFx(f, obj, c)
        if h and h ~= 0 then fxWorks = i return h end
    end
    return nil
end
-- teste: /colmeia_fx [asset] [efeito] [escala] · solta o efeito 2 m à sua frente por 15 s
RegisterCommand('colmeia_fx', function(_, a)
    CreateThread(function()
        if not UC.rpc('isAdmin').ok then return end
        local ped = PlayerPedId()
        local c = GetOffsetFromEntityInWorldCoords(ped, 0.0, 2.0, 0.0)
        local list = a[1] and { { a[2] and a[1] or 'core', a[2] or a[1], tonumber(a[3]) or 1.0 } } or fxList()
        for _, f in ipairs(list) do
            local h = startFx(f, nil, c)
            print(('[Garden-Curral] fx %s / %s -> %s'):format(f[1], f[2], (h and h ~= 0) and 'OK' or 'NÃO EXISTE'))
            if h and h ~= 0 then SetTimeout(15000, function() StopParticleFxLooped(h, false) end) return end
        end
    end)
end, false)
local function clearHive(id)
    local x = Hives[id] if not x then return end
    if x.fx and x.fx ~= 0 then StopParticleFxLooped(x.fx, false) end
    if x.obj and DoesEntityExist(x.obj) then DeleteObject(x.obj) end
    Hives[id] = nil
end

CreateThread(function()
    while true do
        Wait(2000)
        local c, R = me(), Config.SpawnRange
        Points = GlobalState.curralPoints or {}
        -- animais (em rede, criados pelo servidor quando tem alguém na região)
        Peds = {}
        for sid, net in pairs(GlobalState.curralLive or {}) do
            if NetworkDoesNetworkIdExist(net) then
                local ped = NetToPed(net)
                if ped and ped ~= 0 and DoesEntityExist(ped) then
                    if IsEntityDead(ped) then
                        -- morreu: avisa o servidor (antes o morto saía da lista antes de ser avisado)
                        if not Reported[ped] then Reported[ped] = true local i = tonumber(sid) CreateThread(function() UC.rpc('animalDead', { id = i, net = net }) end) end
                    else
                        Peds[tonumber(sid)] = ped
                    end
                end
            end
        end
        -- esterco
        local wd = {}
        for _, d in ipairs(GlobalState.curralDung or {}) do
            if #(c - v3(d)) < R then
                wd[d.id] = true
                if not Dung[d.id] then Dung[d.id] = { obj = spawnObj(d.m, d.x, d.y, d.z), d = d } end
            end
        end
        for id, x in pairs(Dung) do if not wd[id] then if x.obj and DoesEntityExist(x.obj) then DeleteObject(x.obj) end Dung[id] = nil end end
        -- colmeias
        local wh = {}
        for _, h in ipairs(GlobalState.curralHives or {}) do
            if #(c - v3(h)) < R then
                wh[h.id] = true
                local x = Hives[h.id]
                if not x then x = { obj = spawnObj(Config.Hive.Model, h.x, h.y, h.z, h.h) } Hives[h.id] = x end
                x.h = h
                -- 29/11: só tem abelhas voando se a colmeia tiver abelhas (b = 1)
                if h.b ~= 0 and not x.fx and x.obj and DoesEntityExist(x.obj) then x.fx = beeFx(v3(h), x.obj)
                elseif h.b == 0 and x.fx then if x.fx ~= 0 then StopParticleFxLooped(x.fx, false) end x.fx = nil end
            end
        end
        for id in pairs(Hives) do if not wh[id] then clearHive(id) end end
        -- bebedouros e pontos de água: prop escolhido pela staff no ponto; sem escolha, o bebedouro usa o cocho do mapa
        -- (ou o Trough.Model quando o mapa não tem um ali) e a água fica só o ponto
        local tm = Config.Trough.Model
        local wt = {}
        for _, p in pairs(Points) do
            local fixed = (Config.FixedProps or {})[p.k or '']
            if fixed == '' then fixed = nil end
            if type(p) == 'table' and p.id and p.x and (p.k == 'trough' or fixed or (p.prop and p.prop ~= '')) and #(c - v3(p)) < R then
                wt[p.id] = true
                local want = fixed or ((p.prop and p.prop ~= '') and p.prop or nil)
                -- bebedouro: se o mapa já tem um cocho ali, usa o do mapa (não duplica)
                if want and p.k == 'trough' and not Troughs[p.id] then
                    for _, m in ipairs(Config.Trough.SnapModels or {}) do
                        if GetClosestObjectOfType(p.x + 0.0, p.y + 0.0, p.z + 0.0, 3.0, joaat(m), false, false, false) ~= 0 then want = nil break end
                    end
                    if not want then Troughs[p.id] = false end
                end
                local cur = Troughs[p.id]
                if cur ~= nil and (cur and cur.model or false) ~= (want or (cur and cur.auto and cur.model) or false) then
                    if cur and cur.obj and DoesEntityExist(cur.obj) then DeleteObject(cur.obj) end
                    Troughs[p.id] = nil cur = nil
                end
                if cur == nil then
                    if want then
                        Troughs[p.id] = { obj = spawnObj(want, p.x, p.y, p.z, p.h), model = want }
                    elseif p.k == 'trough' and tm and tm ~= '' then
                        local has = false
                        for _, m in ipairs(Config.Trough.SnapModels or {}) do
                            if GetClosestObjectOfType(p.x + 0.0, p.y + 0.0, p.z + 0.0, 3.0, joaat(m), false, false, false) ~= 0 then has = true break end
                        end
                        Troughs[p.id] = (not has) and { obj = spawnObj(tm, p.x, p.y, p.z, p.h), model = tm, auto = true } or false
                    else
                        Troughs[p.id] = false
                    end
                end
            end
        end
        for id, o in pairs(Troughs) do
            if not wt[id] then if o and o.obj and DoesEntityExist(o.obj) then DeleteObject(o.obj) end Troughs[id] = nil end
        end
    end
end)
AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    for _, x in pairs(Dung) do if x.obj and DoesEntityExist(x.obj) then DeleteObject(x.obj) end end
    for id in pairs(Hives) do clearHive(id) end
    for _, o in pairs(Troughs) do if o and o.obj and DoesEntityExist(o.obj) then DeleteObject(o.obj) end end
    if Task then for _, b in pairs(Task.blips) do RemoveBlip(b) end end
end)

-- ---------------------------------------------------------------------------
-- ações / actions
-- ---------------------------------------------------------------------------
local function pointById(id) for _, p in ipairs(Points) do if p.id == id then return p end end end
local function nearestAnimal(food, test)
    local c, best, bd = me(), nil, 3.2
    for id, ped in pairs(Peds) do
        local p = pointById(id)
        if p and DoesEntityExist(ped) and (not food or Config.Species[p.sp].food == food) and (not test or test(Config.Species[p.sp])) then
            local d = #(c - GetEntityCoords(ped))
            if d < bd then best, bd = id, d end
        end
    end
    return best
end
-- calmos: não fogem, não atacam, não reagem a quem chega perto
-- grupo "amigo" do jogador: o animal não vê a pessoa como ameaça
local calmGrp = nil
local function calmGroup()
    if not calmGrp then
        local ok, a, b = pcall(AddRelationshipGroup, 'GardenC_ANIMALS')
        calmGrp = (ok and (type(b) == 'number' and b or a)) or joaat('GardenC_ANIMALS')
    end
    local pg = GetPedRelationshipGroupHash(PlayerPedId())
    SetRelationshipBetweenGroups(0, calmGrp, pg) SetRelationshipBetweenGroups(0, pg, calmGrp)
    SetRelationshipBetweenGroups(0, calmGrp, joaat('PLAYER')) SetRelationshipBetweenGroups(0, joaat('PLAYER'), calmGrp)
    return calmGrp
end
CreateThread(function() while true do calmGroup() Wait(10000) end end)
function UC.calm(ped)
    pcall(SetPedRelationshipGroupHash, ped, calmGroup())
    SetBlockingOfNonTemporaryEvents(ped, true)
    pcall(TaskSetBlockingOfNonTemporaryEvents, ped, true)
    pcall(SetPedConfigFlag, ped, 6, true)
    pcall(SetPedFleeAttributes, ped, 0, false)
    pcall(SetPedCombatAttributes, ped, 46, true)
    pcall(SetPedConfigFlag, ped, 208, true)      -- não reage a armas apontadas
    SetPedCanRagdoll(ped, false)
end
local Held = {}
CreateThread(function()
    while true do
        Wait(1000)
        for id, ped in pairs(Peds) do
            local p = pointById(id)
            if p and DoesEntityExist(ped) then
                if IsEntityDead(ped) then
                    if not Reported[ped] then Reported[ped] = true local n = NetworkGetNetworkIdFromEntity(ped) UC.rpc('animalDead', { id = id, net = n }) end
                elseif NetworkHasControlOfEntity(ped) and not Held[ped] then
                    UC.calm(ped)
                    local d = #(GetEntityCoords(ped) - v3(p))
                    local R = (Config.Wander or 6.0) + (Config.Leash or 3.0)
                    if d > R then
                        ClearPedTasks(ped)
                        TaskGoToCoordAnyMeans(ped, p.x + 0.0, p.y + 0.0, p.z + 0.0, 1.0, 0, false, 786603, 0xbf800000)
                    elseif GetEntitySpeed(ped) < 0.05 and math.random() < 0.2 then   -- parado à toa: volta a passear perto do ponto
                        Citizen.InvokeNative(0xE054346CA3A0F315, ped, p.x + 0.0, p.y + 0.0, p.z + 0.0, (Config.Wander or 6.0) + 0.0, 3.0, 8.0)
                    end
                end
            end
        end
    end
end)
local function control(ped)
    if not ped or not DoesEntityExist(ped) then return false end
    local t = GetGameTimer() + 1000
    NetworkRequestControlOfEntity(ped)
    while not NetworkHasControlOfEntity(ped) and GetGameTimer() < t do Wait(20) NetworkRequestControlOfEntity(ped) end
    return NetworkHasControlOfEntity(ped)
end
local function hold(ped)
    if not control(ped) then return end
    Held[ped] = true
    ClearPedTasksImmediately(ped)
    TaskStandStill(ped, -1)
    FreezeEntityPosition(ped, true)
end
local function release(id)
    local ped, p = Peds[id], pointById(id)
    if not (ped and p) then return end
    Held[ped] = nil
    if not control(ped) then return end
    FreezeEntityPosition(ped, false)
    ClearPedTasks(ped)
    Citizen.InvokeNative(0xE054346CA3A0F315, ped, p.x + 0.0, p.y + 0.0, p.z + 0.0, (Config.Wander or 6.0) + 0.0, 3.0, 8.0)
end

-- 28/11: minijogo do Garden-UI para cuidar do bicho (comida, ovos) e da colmeia. O animal fica parado enquanto rola.
--   Devolve true/false, ou nil se não der para usar (aí cai no jeito antigo de seguir o animal).
local function careGame(kind, label, ped, id, icon, o)
    local M = Config.CareMinigame
    if not M or M.Enabled == false or GetResourceState('Garden-UI') ~= 'started' then return nil end
    UC.setBusy(true)
    if ped then hold(ped) end
    local me = PlayerPedId()
    if ped and DoesEntityExist(ped) then local c = GetEntityCoords(ped) TaskTurnPedToFaceCoord(me, c.x, c.y, c.z, 600) Wait(600) end
    TaskStartScenarioInPlace(me, joaat('WORLD_HUMAN_CROUCH_INSPECT'), ((M.Seconds or 8) + 30) * 1000, true, false, false, false)
    o = o or {}
    o.minMs, o.time, o.label, o.icon = (M.Seconds or 8) * 1000, (M.Seconds or 8) + 14, tostring(label or ''), icon
    local okCall, res = pcall(function() return exports['Garden-UI']:minigame(kind, o) end)
    ClearPedTasks(me)
    if id then release(id) end
    UC.setBusy(false)
    if not okCall then return nil end
    return res and true or false
end

local function feed(id, food)
    local p = pointById(id) if not p then return end
    local sp = Config.Species[p.sp]
    food = food or sp.food
    if UC.busy() or not UC.check('feed', { id = id, item = food }) then return end
    local ped = Peds[id]
    -- sem minigame: segue o animal com a barra até completar
    local win = careGame('mash', UC.T('mg_feed'), ped, id, 'wheat-awn')          -- dar comida: alterna A e D
    if win == nil then win = UC.follow(UC.T('mg_feed'), ped) end
    if not win then return end
    local r = UC.rpc('feed', { id = id, item = food, win = win })
    UC.notify(r.msg or UC.T('failed'), r.ok and 'success' or 'error')
end
RegisterNetEvent('gardenc:useFood', function(food)
    local id = nearestAnimal(food)
    if not id then return UC.notify(UC.T('no_animal'), 'error') end
    feed(id, food)
end)

local function brush(id)
    if UC.busy() or not UC.check('brush', { id = id }) then return end
    local ped = Peds[id]
    hold(ped)
    local ok = UC.timed('brush', UC.T('a_brush'), ped and GetEntityCoords(ped))
    release(id)
    if not ok then return end
    local r = UC.rpc('brush', { id = id })
    UC.notify(r.msg or UC.T('failed'), r.ok and 'success' or 'error')
end

local function collect(id)
    local p = pointById(id) if not p then return end
    local pr = Config.Species[p.sp].product
    if UC.busy() or not UC.check('collect', { id = id }) then return end
    local ped = Peds[id]
    local win, score
    if pr.task == 'milk' then
        -- ordenha continua com o minigame (vaca parada)
        UC.setBusy(true)
        hold(ped)
        UC.anim(pr.task, ped and GetEntityCoords(ped))
        win, score = UC.minigame(pr.task)
        UC.stop() UC.setBusy(false) release(id)
    else
        win = careGame('keys', UC.T('mg_' .. pr.task), ped, id, 'egg', { count = 3 })   -- ovos: 3 letras
        if win == nil then win = UC.follow(UC.T('mg_' .. pr.task), ped) end
        score = 1
        if not win then return end
    end
    local r = UC.rpc('collect', { id = id, win = win, score = score })
    if not r.ok then UC.notify(r.msg or UC.T('failed'), 'error') end
end

local function status(id)
    local r = UC.rpc('status', { id = id })
    UC.notify(r.msg, r.ok and 'info' or 'error')
end

local function fill()
    if UC.busy() or not UC.check('fill') then return end
    if not UC.timed('fill', UC.T('w_fill')) then return end
    local r = UC.rpc('fill')
    UC.notify(r.msg or UC.T('failed'), r.ok and 'success' or 'error')
end
local function pour(id)
    if UC.busy() or not UC.check('pour', { id = id }) then return end
    local p = pointById(id)
    if not UC.timed('pour', UC.T('t_pour'), p and v3(p)) then return end
    local r = UC.rpc('pour', { id = id })
    UC.notify(r.msg or UC.T('failed'), r.ok and 'success' or 'error')
end

-- cocho: alimenta o cercado inteiro / trough: feeds the whole pen
local function feedPen(id, food)
    if UC.busy() or not UC.check('feedPen', { id = id, item = food }) then return end
    local p = pointById(id)
    if not UC.timed('feedpen', UC.T('fp_doing'), p and v3(p)) then return end
    local r = UC.rpc('feedPen', { id = id, item = food })
    UC.notify(r.msg or UC.T('failed'), r.ok and 'success' or 'error')
end
local function takeKit(id)
    if UC.busy() then return end
    local r = UC.rpc('kit', { id = id })
    if not r.ok then UC.notify(r.msg or UC.T('failed'), 'error') end
end

-- limpeza com blips / sweeping with blips
local function endTask() if Task then for _, b in pairs(Task.blips) do RemoveBlip(b) end end Task = nil end
local function cleanStart(pen)
    if UC.busy() then return end
    local r = UC.rpc('cleanStart', { pen = pen })
    if not r.ok then return UC.notify(r.msg or UC.T('failed'), 'error') end
    endTask()
    Task = { pen = pen, spots = {}, blips = {} }
    for _, id in ipairs(r.spots or {}) do
        local p = pointById(id)
        if p then
            Task.spots[id] = p
            local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, p.x + 0.0, p.y + 0.0, p.z + 0.0)
            SetBlipSprite(b, joaat(Config.CleanBlip or 'blip_ambient_chore'), true)
            Citizen.InvokeNative(0x9CB1A1623062F402, b, UC.T('c_blip'))
            Task.blips[id] = b
        end
    end
    UC.notify(r.msg, 'info')
end
local function sweep(id)
    if UC.busy() or not Task then return end
    local p = Task.spots[id]
    if not UC.timed('sweep', UC.T('c_spot'), p and v3(p)) then return end
    local r = UC.rpc('cleanSpot', { id = id })
    if r.ok then
        if Task.blips[id] then RemoveBlip(Task.blips[id]) end
        Task.blips[id], Task.spots[id] = nil, nil
        if r.done then endTask() end
    end
    UC.notify(r.msg or UC.T('failed'), r.ok and (r.done and 'success' or 'info') or 'error')
end

local function shovel(data, face)
    if UC.busy() or not UC.check('dung', data) then return end
    if not UC.timed('shovel', UC.T('d_take'), face) then return end
    local r = UC.rpc('dung', data)
    if not r.ok then UC.notify(r.msg or UC.T('failed'), 'error') end
end

-- colmeia / hive
-- conta flores do mapa em volta da colmeia (modelos de Config.Hive.FlowerModels)
local FlowerHash = nil
local function countFlowers(c)
    if not FlowerHash then
        FlowerHash = {}
        for _, m in ipairs(Config.Hive.FlowerModels or {}) do FlowerHash[joaat(m)] = m end
    end
    local R, seen, n = Config.Hive.ScanRadius or 15.0, {}, 0
    -- objetos soltos (props, decoração)
    for _, o in ipairs(GetGamePool('CObject')) do
        if FlowerHash[GetEntityModel(o)] and #(GetEntityCoords(o) - c) <= R then seen[o] = true n = n + 1 end
    end
    -- objetos do próprio mapa: procura os mais próximos de cada modelo em volta
    for h in pairs(FlowerHash) do
        for _, off in ipairs({ vector3(0, 0, 0), vector3(R * 0.6, 0, 0), vector3(-R * 0.6, 0, 0), vector3(0, R * 0.6, 0), vector3(0, -R * 0.6, 0) }) do
            local p = c + off
            local o = GetClosestObjectOfType(p.x, p.y, p.z, R * 0.6, h, false, false, false)
            if o and o ~= 0 and not seen[o] and #(GetEntityCoords(o) - c) <= R then seen[o] = true n = n + 1 end
        end
    end
    return n
end
local function hiveScan(id)
    local x = GlobalState.curralHives or {}
    for _, h in ipairs(x) do
        if h.id == id then
            local n = countFlowers(vector3(h.x, h.y, h.z))
            return UC.rpc('hiveScan', { id = id, n = n }), n
        end
    end
end
-- busca automática enquanto alguém está perto da colmeia
CreateThread(function()
    local last = {}
    while true do
        Wait(5000)
        local c = me()
        for _, h in ipairs(GlobalState.curralHives or {}) do
            if #(c - vector3(h.x, h.y, h.z)) < 30.0 and GetGameTimer() - (last[h.id] or -1e9) > (Config.Hive.ScanEvery or 300) * 1000 then
                last[h.id] = GetGameTimer()
                hiveScan(h.id)
            end
        end
    end
end)
local function hiveStatus(id)
    hiveScan(id)
    local r = UC.rpc('hiveStatus', { id = id })
    if not r.ok then return UC.notify(r.msg or UC.T('failed'), 'error') end
    UC.card({ title = UC.T('h_name'), flowers = r.flowers, honey = r.honey, max = r.max, rate = r.rate, tip = r.tip, lang = UC.lang() })
end
local function hiveHarvest(id)
    if UC.busy() or not UC.check('hiveHarvest', { id = id }) then return end
    local x = Hives[id]
    -- 28/11: cuidar das abelhas com minijogo (ESPAÇO na hora certa: fumaça no ritmo); sem o Garden-UI, a barra de sempre
    local won = careGame('timing', UC.T('h_harvest'), nil, nil, 'jar', { hits = 3, misses = 2 })
    if won == false then return end
    if won == nil and not UC.timed('smoke', UC.T('h_harvest'), x and x.h and v3(x.h)) then return end
    local r = UC.rpc('hiveHarvest', { id = id })
    if not r.ok then UC.notify(r.msg or UC.T('failed'), 'error') end
end
-- 29/11: depositar as Abelhas Engarrafadas na colmeia vazia
local function hiveBees(id)
    if UC.busy() or not UC.check('hiveBees', { id = id }) then return end
    local x = Hives[id]
    if not UC.timed('smoke', UC.T('h_bees'), x and x.h and v3(x.h)) then return end
    local r = UC.rpc('hiveBees', { id = id })
    UC.notify(r.msg or UC.T('failed'), r.ok and 'success' or 'error')
end
local function hivePickup(id)
    if UC.busy() or not UC.check('hivePickup', { id = id }) then return end
    if not UC.timed('place', UC.T('h_pickup')) then return end
    local r = UC.rpc('hivePickup', { id = id })
    UC.notify(r.msg or UC.T('failed'), r.ok and 'success' or 'error')
end
RegisterNetEvent('gardenc:placeHive', function()
    if UC.busy() or not UC.check('hivePlace') then return end
    local r = GardenPlace({ title = UC.T('h_place'), models = { Config.Hive.Model }, dist = 8.0 })
    if not r then return end
    if not UC.timed('place', UC.T('h_place'), vector3(r.x, r.y, r.z)) then return end
    local res = UC.rpc('hivePlace', { x = r.x, y = r.y, z = r.z, h = r.h })
    UC.notify(res.msg or UC.T('failed'), res.ok and 'success' or 'error')
end)

local function buy(shop, item)
    local r = UC.rpc('buy', { shop = shop, item = item })
    UC.notify(r.msg or UC.T('failed'), r.ok and 'success' or 'error')
end

-- ---------------------------------------------------------------------------
-- o que está perto → opções do ALT / what is near → ALT options
-- ---------------------------------------------------------------------------
hungryCache = nil
local nativeDung = {}
CreateThread(function() for _, m in ipairs(Config.Dung.Models) do nativeDung[#nativeDung + 1] = joaat(m) end end)

CreateThread(function()
    while true do
        Wait(300)
        local c, R = me(), Config.Interact.Range
        local ped = PlayerPedId()
        if UC.busy() or IsPedOnMount(ped) or IsPedInAnyVehicle(ped, false) then
            for _, g in ipairs({ 'animal', 'trough', 'clean', 'water', 'shop', 'dung', 'hive', 'spot', 'kit' }) do UC.offer(g, nil) end
        else
            -- animal
            local aid = nearestAnimal()
            if aid then
                local p = pointById(aid)
                local sp = Config.Species[p.sp]
                local it = { { UC.T('a_feed', itemLabel(sp.food)), function() feed(aid) end } }
                if sp.brush then it[#it + 1] = { UC.T('a_brush'), function() brush(aid) end } end
                if sp.product then it[#it + 1] = { UC.T(sp.product.task == 'milk' and 'a_milk' or 'a_eggs'), function() collect(aid) end } end
                it[#it + 1] = { UC.T('a_status'), function() status(aid) end }
                UC.offer('animal', spLabel(p.sp), it)
            else UC.offer('animal', nil) end
            -- pontos fixos
            local tr, cl, wa, sh, sp, kt = nil, nil, nil, nil, nil, nil
            for _, p in ipairs(Points) do
                local d = #(c - v3(p))
                if d < R + 0.8 then
                    if p.k == 'trough' then tr = p
                    elseif p.k == 'clean' then if Task and Task.spots[p.id] then sp = p elseif not Task then cl = p end
                    elseif p.k == 'water' then wa = p
                    elseif p.k == 'shop' then sh = p
                    elseif p.k == 'kit' then kt = p end
                end
            end
            if tr then
                local lvl = (GlobalState.curralTroughs or {})[tostring(tr.id)] or 0
                local it = { { UC.T('t_pour'), function() pour(tr.id) end } }
                if Config.FeedPen then
                    -- quais comidas o cercado está precisando (consulta a cada 4 s) / which foods the pen needs
                    if not hungryCache or hungryCache.id ~= tr.id or GetGameTimer() > hungryCache.at then
                        local r = UC.rpc('penHungry', { id = tr.id })
                        hungryCache = { id = tr.id, at = GetGameTimer() + 4000, foods = r.foods or {} }
                    end
                    for food, n in pairs(hungryCache.foods or {}) do
                        if n > 0 then it[#it + 1] = { UC.T('fp_put', itemLabel(food)) .. (' (%d)'):format(n), function() feedPen(tr.id, food) end } end
                    end
                end
                UC.offer('trough', UC.T('t_name', lvl), it)
            else UC.offer('trough', nil) end
            if sp then UC.offer('spot', UC.T('c_blip'), { { UC.T('c_spot'), function() sweep(sp.id) end } })
            else UC.offer('spot', nil) end
            if cl then UC.offer('clean', UC.T('c_name', cl.pen), { { UC.T('c_start'), function() cleanStart(cl.pen) end } })
            else UC.offer('clean', nil) end
            if wa or (Config.Water.AnyWater and IsEntityInWater(ped)) then UC.offer('water', UC.T('w_fill'), { { UC.T('w_fill'), fill } })
            else UC.offer('water', nil) end
            if sh then
                local it = {}
                if Config.Kit and Config.Kit.Enabled and Config.Kit.AtShop then it[#it + 1] = { UC.T('kit_take'), function() takeKit(sh.id) end } end
                for _, n in ipairs(Config.Shop) do it[#it + 1] = { UC.T('s_buy', itemLabel(n), Config.Items[n].price), function() buy(sh.id, n) end } end
                UC.offer('shop', UC.T('s_name'), it)
            else UC.offer('shop', nil) end
            if kt and Config.Kit and Config.Kit.Enabled then UC.offer('kit', UC.T('kit_name'), { { UC.T('kit_take'), function() takeKit(kt.id) end } })
            else UC.offer('kit', nil) end
            -- esterco (do curral ou nativo)
            local dg = nil
            for id, x in pairs(Dung) do if #(c - v3(x.d)) < R then dg = { id = id, at = v3(x.d) } break end end
            if not dg and Config.Dung.Native then
                for _, h in ipairs(nativeDung) do
                    local o = GetClosestObjectOfType(c.x, c.y, c.z, R, h, false, false, false)
                    if o ~= 0 then
                        local oc = GetEntityCoords(o)
                        local mine = false
                        for _, x in pairs(Dung) do if x.obj == o then mine = true end end
                        if not mine then dg = { native = true, at = oc } break end
                    end
                end
            end
            UC.near = { trough = tr, clean = cl, spot = sp, water = wa or (Config.Water.AnyWater and IsEntityInWater(ped)), dung = dg }
            if dg then
                local data = dg.native and { native = true, x = dg.at.x, y = dg.at.y, z = dg.at.z } or { id = dg.id }
                UC.offer('dung', UC.T('d_name'), { { UC.T('d_take'), function() shovel(data, dg.at) end } })
            else UC.offer('dung', nil) end
            -- colmeia
            local hv = nil
            for id, x in pairs(Hives) do if x.h and #(c - v3(x.h)) < R + 0.6 then hv = id break end end
            UC.near.hive = hv
            if hv then
                local hx = Hives[hv] and Hives[hv].h
                local opts = {}
                if hx and hx.b == 0 then opts[#opts + 1] = { UC.T('h_bees'), function() hiveBees(hv) end } end   -- 29/11: colmeia vazia
                opts[#opts + 1] = { UC.T('h_status'), function() hiveStatus(hv) end }
                opts[#opts + 1] = { UC.T('h_harvest'), function() hiveHarvest(hv) end }
                opts[#opts + 1] = { UC.T('h_pickup'), function() hivePickup(hv) end }
                UC.offer('hive', UC.T('h_name'), opts)
            else UC.offer('hive', nil) end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- cartão do animal: aparece perto de um bicho do curral com tudo o que ele precisa
-- animal card: shows next to a pen animal with everything it needs
-- ---------------------------------------------------------------------------
CreateThread(function()
    local shown, lastId, at = false, nil, 0
    while true do
        Wait(500)
        local id = (not UC.busy()) and nearestAnimal() or nil
        if id then
            if id ~= lastId or GetGameTimer() > at then
                lastId, at = id, GetGameTimer() + 2500
                local r = UC.rpc('animalInfo', { id = id })
                if r.ok then
                    local miss = {}
                    if not r.food then miss[#miss + 1] = UC.T('need_food') end
                    if not r.water then miss[#miss + 1] = UC.T('need_water') end
                    if not r.clean then miss[#miss + 1] = UC.T('need_clean') end
                    local st
                    if not r.task then st = UC.T('ac_none')
                    elseif r.ready then st = UC.T('ac_ready', UC.T(r.task == 'milk' and 'ac_milk' or 'ac_eggs'))
                    elseif #miss > 0 then st = UC.T('ac_need', table.concat(miss, ', '))
                    else st = UC.T('ac_wait', r.wait or 0) end
                    SendNUIMessage({ action = 'acard', show = true, title = r.sp, pen = r.pen, ready = r.ready, status = st,
                        needs = { { UC.T('ac_food'), r.food }, { UC.T('ac_water'), r.water }, { UC.T('ac_clean'), r.clean }, r.canBrush and { UC.T('ac_brush'), r.brush } or nil } })
                    shown = true
                end
            end
        elseif shown then
            shown, lastId = false, nil
            SendNUIMessage({ action = 'acard', show = false })
        end
    end
end)

-- ---------------------------------------------------------------------------
-- admin: marcar pontos no jogo / mark points in game
-- ---------------------------------------------------------------------------
local snapTrough = {}
CreateThread(function() for _, m in ipairs(Config.Trough.SnapModels) do snapTrough[#snapTrough + 1] = joaat(m) end end)
-- marca um ponto mirando (usado pelo comando e pelo painel) / marks a point by aiming
function UC.addPoint(kind, pen, sp, prop, count, multi)
    if not kind then UC.notify(UC.T('p_usage'), 'error') return false end
    if prop == '' then prop = nil end
    local any = false
    repeat
        local ok = UC.addOne(kind, pen, sp, prop, count)
        any = any or ok
    until not multi or not ok
    return any
end
local KIND_KEY = { bebedouro = 'trough', limpeza = 'clean', esterco = 'dung', agua = 'water', loja = 'shop', kit = 'kit' }
function UC.addOne(kind, pen, sp, prop, count)
    -- 26/11: fantasma do prop que vai ficar no ponto (fixo do tipo > escolhido no painel), pra girar e ajustar antes de salvar
    local fixed = (Config.FixedProps or {})[KIND_KEY[kind] or '']
    if fixed == '' then fixed = nil end
    local ghost = fixed or prop or (kind == 'bebedouro' and Config.Trough and Config.Trough.Model) or nil
    local r = GardenPlace({ title = ('%s %s %s%s'):format(kind, pen or '', sp or '', (count or 1) > 1 and (' ×' .. count) or ''), models = ghost and { ghost } or {}, dist = 20.0 })
    if not r then return false end
    if kind == 'bebedouro' and not prop then
        for _, h in ipairs(snapTrough) do
            local o = GetClosestObjectOfType(r.x, r.y, r.z, 3.0, h, false, false, false)
            if o ~= 0 then local oc = GetEntityCoords(o) r.x, r.y, r.z = oc.x, oc.y, oc.z break end
        end
    end
    local res = UC.rpc('padd', { kind = kind, pen = pen, sp = sp, prop = prop, count = count, x = r.x, y = r.y, z = r.z, h = r.h })
    UC.notify(res.msg or UC.T('p_usage'), res.ok and 'success' or 'error')
    return res.ok
end
RegisterCommand(Config.Commands.add, function(_, a)
    CreateThread(function()
        if not UC.rpc('isAdmin').ok then return end
        UC.addPoint(a[1], a[2], a[3], nil, tonumber(a[4]) or 1)
    end)
end, false)
function UC.togglePoints(on) if on == nil then showPoints = not showPoints else showPoints = on end return showPoints end
RegisterCommand(Config.Commands.del, function()
    CreateThread(function()
        local res = UC.rpc('pdel')
        UC.notify(res.msg or UC.T('failed'), res.ok and 'success' or 'error')
    end)
end, false)
RegisterCommand(Config.Commands.show, function()
    CreateThread(function()
        if not UC.rpc('isAdmin').ok then return end
        showPoints = not showPoints
        UC.notify(UC.T('p_show', showPoints and 'on' or 'off'))
    end)
end, false)
local function text3d(x, y, z, s)
    local on, sx, sy = GetScreenCoordFromWorldCoord(x, y, z)
    if not on then return end
    SetTextScale(0.28, 0.28) SetTextColor(255, 255, 252, 220) SetTextCentre(true) SetTextDropshadow(1, 0, 0, 0, 255)
    DisplayText(CreateVarString(10, 'LITERAL_STRING', s), sx, sy)
end
CreateThread(function()
    while true do
        if showPoints or Task then
            Wait(0)
            local c = me()
            for _, p in ipairs(Points) do
                local show = showPoints or (Task and Task.spots[p.id])
                if show and #(c - v3(p)) < 40.0 then
                    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, p.x + 0.0, p.y + 0.0, p.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.7, 0.7, 0.35, 255, 255, 252, 70, false, false, 2, false, nil, nil, false)
                    if showPoints then text3d(p.x, p.y, p.z + 0.3, ('#%d %s %s %s'):format(p.id, p.k, p.pen or '', p.sp or '')) end
                end
            end
        else
            Wait(500)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- usar a ferramenta pelo inventário / menu rápido (faz a tarefa certa do que está perto)
-- ---------------------------------------------------------------------------
RegisterNetEvent('gardenc:useTool', function(item)
    local N = UC.near or {}
    if UC.busy() then return UC.notify(UC.T('busy'), 'error') end
    local hasProduct = function(task) return function(sp) return sp.product and sp.product.task == task end end
    if item == 'cur_balde' then
        if N.water then return fill() end
        local id = nearestAnimal(nil, hasProduct('milk'))
        if id then return collect(id) end
    elseif item == 'cur_balde_agua' then
        if N.trough then return pour(N.trough.id) end
    elseif item == 'cur_escova' then
        local id = nearestAnimal(nil, function(sp) return sp.brush end)
        if id then return brush(id) end
    elseif item == 'cur_cesto' then
        local id = nearestAnimal(nil, hasProduct('eggs'))
        if id then return collect(id) end
    elseif item == 'cur_pa' then
        local dg = N.dung
        if dg then return shovel(dg.native and { native = true, x = dg.at.x, y = dg.at.y, z = dg.at.z } or { id = dg.id }, dg.at) end
    elseif item == 'cur_vassoura' then
        if N.spot then return sweep(N.spot.id) end
        if N.clean then return cleanStart(N.clean.pen) end
    elseif item == 'cur_fumigador' then
        if N.hive then return hiveHarvest(N.hive) end
    elseif item == Config.Hive.Bees then
        if N.hive then return hiveBees(N.hive) end
        return UC.notify(UC.T('h_usebees'), 'inform')
    end
    -- 29/11: pá, vassoura e fumigador também são ferramentas de outros empregos (coveiro, dedetizador):
    --   longe das coisas do curral, fica quieto (sem "Chegue mais perto")
    if item == 'cur_pa' or item == 'cur_vassoura' or item == 'cur_fumigador' then return end
    UC.notify(UC.T('too_far'), 'error')
end)
