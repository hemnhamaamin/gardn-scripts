-- ============================================================================
--  Garden-Memoria · nêmesis (cliente)
--  O servidor manda quem vem e como (mode). Aqui ele nasce longe, atrás de você,
--  chega, fala e cobra. Abaixo de Config.Nemesis.Surrender de vida ele se rende.
-- ============================================================================
local N = Config.Nemesis

local function T(k, ...) return ML(Mem.Lang, k, ...) end

local function loadModel(md)
    md = tonumber(md) or GetHashKey(tostring(md))
    if not IsModelValid(md) then return nil end
    RequestModel(md)
    local t = GetGameTimer() + 8000
    while not HasModelLoaded(md) and GetGameTimer() < t do Wait(50) end
    return HasModelLoaded(md) and md or nil
end

-- lugar para nascer: atrás da câmera, longe e fora de vista
local function spawnPoint()
    local me = PlayerPedId()
    local mc = GetEntityCoords(me)
    local rot = GetGameplayCamRot(2)
    local best
    for i = 1, 14 do
        local ang = math.rad(rot.z + 180.0 + math.random(-60, 60))
        local dist = math.random(N.SpawnDist[1], N.SpawnDist[2])
        local x, y = mc.x - math.sin(ang) * dist, mc.y + math.cos(ang) * dist
        local ok, z = GetGroundZFor_3dCoord(x, y, mc.z + 60.0, false)
        if ok and math.abs(z - mc.z) < 35.0 then
            -- já nasce atrás da câmera: fica fora de vista
            return vector3(x, y, z + 0.3)
        end
        Wait(0)
    end
    return best or (mc - GetEntityForwardVector(me) * 60.0)
end

local function weaponFor(mode, rank)
    local list = N.Weapons[mode] or N.Weapons.duel
    return list[(rank or 0) + 1]
end

local function makePed(v, pos, mode, rank)
    local md = loadModel(v.md)
    if not md then return nil end
    local ped = CreatePed(md, pos.x, pos.y, pos.z, 0.0, true, true, false, false)
    if not ped or ped == 0 then return nil end
    Citizen.InvokeNative(0x283978A15512B2FE, ped, true)            -- _SET_RANDOM_OUTFIT_VARIATION (deixa visível)
    Mem.outfit(ped, v.o)
    SetModelAsNoLongerNeeded(md)
    SetEntityAsMissionEntity(ped, true, true)
    local hp = N.Health[(rank or 0) + 1] or 200
    SetEntityMaxHealth(ped, hp)
    SetEntityHealth(ped, hp, 0)
    SetPedAccuracy(ped, N.Accuracy[(rank or 0) + 1] or 30)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCombatAttributes(ped, 46, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    local w = weaponFor(mode, rank)
    if w then
        Citizen.InvokeNative(0x5E3BDDBCB83F3D84, ped, GetHashKey(w), 120, true, false, 0, false, 0.5, 1.0, 752097756, false, 0.0, false)   -- GIVE_WEAPON_TO_PED
    end
    local net = NetworkGetNetworkIdFromEntity(ped)
    SetNetworkIdExistsOnAllMachines(net, true)
    TriggerServerEvent('gardenmem:spawned', v.i, net)
    return ped
end

local function fight(p)
    if DoesEntityExist(p) and not IsEntityDead(p) and Mem.ctrl(p) then
        SetBlockingOfNonTemporaryEvents(p, false)
        TaskCombatPed(p, PlayerPedId(), 0, 16)
    end
end

local function leave(p)
    if DoesEntityExist(p) and not IsEntityDead(p) and Mem.ctrl(p) then
        ClearPedTasks(p)
        SetBlockingOfNonTemporaryEvents(p, true)
        TaskWanderStandard(p, 10.0, 10)
    end
end

local function prompts(items, title)
    if items then TriggerEvent('garden-ui:prompts', 'gardenmem_nem', { alt = true, title = title, items = items })
    else TriggerEvent('garden-ui:prompts', 'gardenmem_nem', nil) end
end

local Choice
AddEventHandler('garden-ui:choose', function(id, act) if id == 'gardenmem_nem' then Choice = act end end)

RegisterNetEvent('gardenmem:nemesis', function(d)
    if Mem.Nem or type(d) ~= 'table' or not d.npc then return end
    Mem.Nem = d
    CreateThread(function()
        local v = d.npc
        local name = Mem.name(v)
        local base = spawnPoint()
        local peds = {}      -- { ped, id, main, ended }
        local mp = makePed(v, base, d.mode, d.rank)
        if not mp then
            TriggerServerEvent('gardenmem:nem_end', v.i, 'fled')
            TriggerServerEvent('gardenmem:nem_done')
            Mem.Nem = nil
            return
        end
        peds[1] = { ped = mp, id = v.i, main = true }
        for i, c in ipairs(d.comps or {}) do
            local off = vector3(math.random(-4, 4) + 0.0, math.random(-4, 4) + 0.0, 0.0)
            local cp = makePed(c, base + off, d.mode, math.max(0, (d.rank or 0) - 1))
            if cp then peds[#peds + 1] = { ped = cp, id = c.i } else TriggerServerEvent('gardenmem:nem_end', c.i, 'fled') end
        end
        Mem.sub(d.lines and d.lines.coming, nil)
        -- vem até você
        for _, p in ipairs(peds) do TaskGoToEntity(p.ped, PlayerPedId(), -1, 6.0, 2.0, 0, 0) end

        local engage = (d.mode == 'ambush') and 38.0 or 12.0
        local stage = 'approach'
        local t0 = GetGameTimer()
        local surrendered = false
        local deadline = t0 + (N.Lifetime or 420) * 1000
        local extortEnd, duelAt = 0, 0
        Choice = nil

        local function finish(p, res)
            if p.ended then return end
            p.ended = res
            TriggerServerEvent('gardenmem:nem_end', p.id, res)
        end
        local function allEnded() for _, p in ipairs(peds) do if not p.ended then return false end end return true end

        while true do
            Wait(200)
            local me = PlayerPedId()
            local mc = GetEntityCoords(me)
            local main = peds[1]
            local mped = main.ped
            -- mortos
            for _, p in ipairs(peds) do
                if not p.ended and (not DoesEntityExist(p.ped) or IsEntityDead(p.ped)) then finish(p, 'killed') end
            end
            -- você caiu: ele venceu
            if IsEntityDead(me) or LocalPlayer.state.isDead then
                for _, p in ipairs(peds) do if not p.ended then finish(p, 'won') leave(p.ped) end end
            end
            -- você fugiu / o tempo acabou
            if not main.ended and (#(GetEntityCoords(mped) - mc) > (N.FleeDist or 180.0) or GetGameTimer() > deadline) then
                for _, p in ipairs(peds) do if not p.ended then finish(p, 'fled') end end
            end
            if allEnded() then break end

            local dm = DoesEntityExist(mped) and #(GetEntityCoords(mped) - mc) or 9999.0
            if stage == 'approach' then
                if not main.ended and DoesEntityExist(mped) and not IsPedInCombat(mped, me) then
                    if GetGameTimer() % 3000 < 220 then TaskGoToEntity(mped, me, -1, 6.0, 2.0, 0, 0) end
                end
                if dm <= engage then
                    Mem.sub(d.line, name, 6000)
                    if d.mode == 'extort' then
                        stage = 'extort'
                        extortEnd = GetGameTimer() + (N.ExtortWait or 20) * 1000
                        for _, p in ipairs(peds) do if Mem.ctrl(p.ped) then ClearPedTasks(p.ped) TaskTurnPedToFaceEntity(p.ped, me, -1) end end
                        prompts({ { key = '1', label = T('o_pay', (Config.Currency or '$') .. string.format('%.2f', d.amount or 0)), act = 'pay' }, { key = '2', label = T('o_refuse'), act = 'refuse' } }, name)
                    elseif d.mode == 'duel' then
                        stage = 'duel'
                        duelAt = GetGameTimer() + 3000
                        if Mem.ctrl(mped) then ClearPedTasks(mped) TaskTurnPedToFaceEntity(mped, me, 3000) end
                    else
                        stage = 'fight'
                        for _, p in ipairs(peds) do fight(p.ped) end
                    end
                end
            elseif stage == 'duel' then
                if GetGameTimer() >= duelAt or HasEntityBeenDamagedByEntity(mped, me, true) then
                    stage = 'fight'
                    for _, p in ipairs(peds) do fight(p.ped) end
                end
            elseif stage == 'extort' then
                local c = Choice
                if c == 'pay' then
                    Choice = nil
                    local r = lib.callback.await('gardenmem:pay', false)
                    if r and r.ok then
                        prompts(nil)
                        Mem.sub(d.lines and d.lines.paid, name)
                        for _, p in ipairs(peds) do finish(p, 'paid') leave(p.ped) end
                    elseif r and r.msg then Mem.notify(r.msg, 'error') end
                elseif c == 'refuse' or GetGameTimer() > extortEnd or HasEntityBeenDamagedByEntity(mped, me, true) then
                    Choice = nil
                    prompts(nil)
                    Mem.sub(d.lines and d.lines.refuse, name)
                    stage = 'fight'
                    for _, p in ipairs(peds) do fight(p.ped) end
                end
            elseif stage == 'fight' then
                -- rendição do principal
                if not main.ended and not surrendered and DoesEntityExist(mped) and not IsEntityDead(mped) then
                    local hp, mx = GetEntityHealth(mped), GetEntityMaxHealth(mped)
                    if mx > 0 and hp / mx <= (N.Surrender or 0.3) then
                        surrendered = true
                        stage = 'surrender'
                        for _, p in ipairs(peds) do
                            if not p.ended and Mem.ctrl(p.ped) then
                                ClearPedTasksImmediately(p.ped)
                                SetBlockingOfNonTemporaryEvents(p.ped, true)
                                if p.main then TaskHandsUp(p.ped, -1, me, -1, false) else TaskReactAndFleePed(p.ped, me) end
                            end
                        end
                        Mem.sub(d.lines and d.lines.surrender, name, 5000)
                        prompts({ { key = '1', label = T('o_spare'), act = 'spare' } }, name)
                    end
                end
            elseif stage == 'surrender' then
                if main.ended then prompts(nil)
                elseif Choice == 'spare' then
                    Choice = nil
                    prompts(nil)
                    for _, p in ipairs(peds) do if not p.ended then finish(p, p.main and 'mercy' or 'fled') leave(p.ped) end end
                elseif dm > 25.0 then
                    -- foi embora sem decidir: conta como misericórdia
                    prompts(nil)
                    for _, p in ipairs(peds) do if not p.ended then finish(p, p.main and 'mercy' or 'fled') leave(p.ped) end end
                end
            end
        end

        prompts(nil)
        TriggerServerEvent('gardenmem:nem_done')
        Mem.Nem = nil
        -- some com os bonecos quando ninguém estiver olhando
        Wait(25000)
        for _, p in ipairs(peds) do
            if DoesEntityExist(p.ped) then
                if IsEntityDead(p.ped) then SetEntityAsNoLongerNeeded(p.ped)
                elseif Mem.ctrl(p.ped) then DeleteEntity(p.ped) end
            end
        end
    end)
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() or not Mem.Nem then return end
    TriggerEvent('garden-ui:prompts', 'gardenmem_nem', nil)
end)
