-- ============================================================================
--  Garden Estábulo · cliente: DOMADOR
--  Em serviço: cavalos selvagens aparecem nas zonas. Laçar → montar → segurar
--  firme no minijogo (A / D) → levar ao curral do domador → entregar ou ficar.
-- ============================================================================
GES = GES or {}
local Wild = {}        -- [token] = { ped, blip, model, rarity, hard, zone, tamed }
local Herded = {}      -- [zoneId] = (GetGameTimer() // 1000) do último pedido
local TAMING = nil     -- token em doma

local function mpid() return GES.tamerPoint and GES.tamerPoint.id end
local function rarityOf(id) local r = GES_Rarity(id) return r end

local function removeWild(tk, tell)
    local w = Wild[tk]
    if not w then return end
    if w.blip and DoesBlipExist(w.blip) then RemoveBlip(w.blip) end
    if w.ped and DoesEntityExist(w.ped) then SetEntityAsMissionEntity(w.ped, true, true) DeleteEntity(w.ped) end
    Wild[tk] = nil
    if tell then TriggerServerEvent('ges:wildGone', tk) end
end
local function clearAll() for tk in pairs(Wild) do removeWild(tk, false) end Herded = {} end
table.insert(GES.cleanup, clearAll)

RegisterNetEvent('ges:shiftState', function(on)
    GES.shift = on
    if not on then clearAll() GES.mapOn = false end
    GES.refreshBlips()
end)

RegisterNUICallback('tamerBuyMap', function(_, cb) cb(lib.callback.await('ges:tamerBuyMap', false, mpid()) or false) end)
RegisterNUICallback('tameShift', function(d, cb) cb(lib.callback.await('ges:tameShift', false, mpid(), d.on == true) or false) end)
RegisterNUICallback('tamerRefresh', function(_, cb) local r = lib.callback.await('ges:tamer', false, mpid()) if r and r.tamer then GES.tamerLv = r.tamer.level end cb(r or false) end)

-- ---------------------------------------------------------------------------
-- manada: perto de uma zona, pede ao servidor e cria os cavalos (só para você)
-- ---------------------------------------------------------------------------
local function spawnWild(z, e)
    local h = joaat(e.model)
    if not GES.loadModel(h) then return end
    local ang, rr = math.random() * math.pi * 2, math.random() * (z.radius or 60) * 0.8
    local x, y = z.x + math.cos(ang) * rr, z.y + math.sin(ang) * rr
    local ok, gz = GetGroundZFor_3dCoord(x, y, z.z + 40.0, false)
    local ped = CreatePed(h, x, y, ok and gz or z.z, math.random(0, 359) + 0.0, true, true, false, false)
    local t = GetGameTimer() + 2000
    while not DoesEntityExist(ped) and GetGameTimer() < t do Wait(10) end
    if not DoesEntityExist(ped) then return end
    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)
    Citizen.InvokeNative(0xAEB97D84CDF3C00B, ped, true)       -- selvagem
    SetModelAsNoLongerNeeded(h)
    TaskWanderInArea(ped, z.x, z.y, z.z, (z.radius or 60) * 0.8, 6.0, 8.0, 0)
    local r = rarityOf(e.rarity)
    local b = Citizen.InvokeNative(0x23F74C2FDA6E7C61, -1230993421, ped)
    Citizen.InvokeNative(0x9CB1A1623062F402, b, (GES.en() and 'Wild · ' or 'Selvagem · ') .. GES_L(r.label, GES.lang()))
    Wild[e.token] = { ped = ped, blip = b, model = e.model, rarity = e.rarity, hard = e.hard or 1.0, zone = z.id, tier = e.tier }
end

-- E perto de um selvagem: o horse.lua usa para montar
function GES.wildMountable(pc)
    for _, w in pairs(Wild) do
        if w.ped and DoesEntityExist(w.ped) and not IsEntityDead(w.ped) and #(pc - GetEntityCoords(w.ped)) < 2.8 then return w.ped end
    end
end

CreateThread(function()
    while true do
        Wait(2500)
        if GES.shift then
            local pc = GetEntityCoords(PlayerPedId())
            for id, p in pairs(GES.Points) do
                if p.type == 'zona' then
                    local d = #(vector2(pc.x, pc.y) - vector2(p.x, p.y))
                    local r = p.radius or 60.0
                    if d < r + 120.0 and (not Herded[id] or (GetGameTimer() // 1000) - Herded[id] > 20) then
                        Herded[id] = (GetGameTimer() // 1000)
                        local res = lib.callback.await('ges:herd', false, id)
                        if res and res.list then for _, e in ipairs(res.list) do spawnWild(p, e) end end
                    end
                end
            end
            -- longe da zona: some (os domados ficam)
            for tk, w in pairs(Wild) do
                if not w.tamed then
                    local z = GES.Points[w.zone]
                    if not DoesEntityExist(w.ped) or IsEntityDead(w.ped) then removeWild(tk, true)
                    elseif z and #(vector2(pc.x, pc.y) - vector2(z.x, z.y)) > (z.radius or 60) + 260.0 then removeWild(tk, true) end
                end
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- doma: montou num selvagem → minijogo de equilíbrio
-- ---------------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(250)
        if GES.shift and not TAMING then
            local me = PlayerPedId()
            if IsPedOnMount(me) then
                local m = GetMount(me)
                for tk, w in pairs(Wild) do
                    if w.ped == m and not w.tamed and (not w.cool or GetGameTimer() > w.cool) then
                        TAMING = tk
                        FreezeEntityPosition(m, true)
                        ShakeGameplayCam('DRUNK_SHAKE', 1.4)
                        GES.notify(GES.T('tm_go'), 'info')
                        GES.uiOpen = true
                        SetNuiFocus(true, false)
                        SendNUIMessage({ action = 'open', view = 'tame', lang = GES.lang(), data = { hard = w.hard, rarity = w.rarity, tier = w.tier, rlabel = GES_L(rarityOf(w.rarity).label, GES.lang()), color = rarityOf(w.rarity).color } })
                        break
                    end
                end
            end
        end
    end
end)

RegisterNUICallback('tameDone', function(d, cb)
    cb('ok')
    local tk = TAMING
    TAMING = nil
    GES.uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    StopGameplayCamShaking(true)
    local w = tk and Wild[tk]
    if not w then return end
    if DoesEntityExist(w.ped) then FreezeEntityPosition(w.ped, false) end
    if d.ok and lib.callback.await('ges:tamed', false, tk) then
        w.tamed = true
        Citizen.InvokeNative(0xAEB97D84CDF3C00B, w.ped, false)
        Citizen.InvokeNative(0xE6D4E435B56D5BD0, PlayerId(), w.ped)
        Citizen.InvokeNative(0x11E6B9629C46D6EC, w.ped, false)   -- 04/12: sem trava de dono (garupa/roubo liberados)
        SetEntityAsMissionEntity(w.ped, true, true)
        if w.blip and DoesBlipExist(w.blip) then Citizen.InvokeNative(0x9CB1A1623062F402, w.blip, (GES.en() and 'Tamed · ' or 'Domado · ') .. GES_L(rarityOf(w.rarity).label, GES.lang())) end
        SendNUIMessage({ action = 'sfx', k = 'win' })
    else
        local me = PlayerPedId()
        GES.notify(GES.T('tm_fail'), 'error')
        TaskDismountAnimal(me, 0, 0, 0, 0, 0)
        Wait(300)
        SetPedToRagdoll(me, 2200, 2600, 0, false, false, false)
        w.cool = GetGameTimer() + 6000
        if DoesEntityExist(w.ped) then TaskFleePed(w.ped, me, 4, -1, -1.0, -1, 0) SetTimeout(4000, function() if DoesEntityExist(w.ped) then ClearPedTasks(w.ped) end end) end
    end
end)

-- ---------------------------------------------------------------------------
-- curral: entregar ou ficar com o domado
-- ---------------------------------------------------------------------------
local function tamedNear(maxd)
    local pc = GetEntityCoords(PlayerPedId())
    for tk, w in pairs(Wild) do
        if w.tamed and DoesEntityExist(w.ped) and #(pc - GetEntityCoords(w.ped)) < (maxd or 6.0) then return tk, w end
    end
end
local function deliver(keep, name)
    local tk, w = tamedNear(8.0)
    if not tk then GES.notify(GES.T('tm_notamed'), 'error') return end
    local me = PlayerPedId()
    if IsPedOnMount(me) then TaskDismountAnimal(me, 0, 0, 0, 0, 0) Wait(1600) end
    local r = lib.callback.await('ges:deliver', false, { token = tk, point = GES.tamerPoint and GES.tamerPoint.id, keep = keep, name = name })
    if r then
        removeWild(tk, false)
        if keep then TriggerEvent('ges:activeChanged') end
    end
end
GES.provide(function()
    if not GES.shift then return end
    local p, d = GES.nearest('domador', 9.0)
    if not p then return end
    local tk, w = tamedNear(8.0)
    if not tk then return end
    GES.tamerPoint = p
    local en = GES.en()
    local r = rarityOf(w.rarity)
    local opts = { { (en and 'Deliver · ' or 'Entregar · ') .. (Config.MoneyLabel or '$') .. string.format('%.2f', r.tamePay), function() deliver(false) end } }
    if (GES.tamerLv or 1) >= (Config.Tame.KeepLevel or 1) then
        opts[2] = { (en and 'Keep it · fee ' or 'Ficar com ele · taxa ') .. (Config.MoneyLabel or '$') .. string.format('%.2f', Config.Tame.KeepFee), function()
            GES.open('keep', { rarity = w.rarity, rlabel = GES_L(r.label, GES.lang()), color = r.color, fee = Config.Tame.KeepFee, model = w.model })
        end }
    else
        opts[2] = { (en and ('Keep it · needs tamer level %d'):format(Config.Tame.KeepLevel) or ('Ficar com ele · precisa domador nível %d'):format(Config.Tame.KeepLevel)), function()
            GES.notify(GES.T('tm_keeplvl', Config.Tame.KeepLevel), 'error')
        end }
    end
    return d - 1.0, (en and 'Tamed horse · ' or 'Cavalo domado · ') .. GES_L(r.label, GES.lang()), opts
end)
RegisterNUICallback('tameKeep', function(d, cb) cb('ok') GES.close() deliver(true, d.name) end)
