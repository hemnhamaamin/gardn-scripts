---------------------------------------------------------------------------
-- Garden Fauna · cliente · Varmint com tranquilizante, amostras e tônico
---------------------------------------------------------------------------
local function u32(h) h = tonumber(h) or 0 if h < 0 then h = h + 4294967296 end return h end
local VARMINT = {}
for _, n in ipairs(Config.Items.varmint) do VARMINT[u32(GetHashKey(n))] = true end
local TRANQ = u32(GetHashKey(Config.Items.tranqAmmo))

local revive -- definido lá embaixo (tônico)
local Hits = {}       -- [ent] = { n, health }
local Sedated = {}    -- [ent] = { untilT, species, hits, perfect }
GC.Sedated = Sedated

local function sizeOf(sp, kind)
    if kind == 'legend' then return 'legendary' end
    local a = GNAT_ANIMAL_BY_ID[sp]
    return a and a.size or 'medium'
end

local function currentWeapon(ped)
    local ok, _, w = pcall(function() local a, b = GetCurrentPedWeapon(ped, true, 0, true) return a, b end)
    return ok and w or nil
end

local function usingTranq(ped, w)
    local ok, ammo = pcall(Citizen.InvokeNative, 0x7FEAD38B326B9F74, ped, w, Citizen.ResultAsInteger()) -- GET_PED_AMMO_TYPE_FROM_WEAPON
    if ok and ammo then return u32(ammo) == TRANQ end
    return false
end

local function sleepPed(ent, ms)
    if not GC.Control(ent) then return end
    SetBlockingOfNonTemporaryEvents(ent, true)
    SetPedToRagdoll(ent, ms, ms, 0, false, false, false)
end

-- o jogo marca o animal tranquilizado com a config flag 580 (é isso que faz aparecer o "Reanimar" nativo)
local function nativeTranq(ent)
    local ok, r = pcall(GetPedConfigFlag, ent, 580, true)
    return ok and (r == true or r == 1)
end
GC.NativeTranq = nativeTranq

local function sedate(ent, sp, kind, perfect)
    local size = sizeOf(sp, kind)
    local secs = Config.Sedate.SleepTime[size] or 60
    Sedated[ent] = { untilT = GetGameTimer() + secs * 1000, species = sp, kind = kind, perfect = perfect }
    if GC.Control(ent) then
        Entity(ent).state:set('gnatSedated', true, true)
        ClearPedTasksImmediately(ent)
    end
    sleepPed(ent, secs * 1000)
    GC.Toast('info', GT('sedated'))
end

local function wake(ent, gently)
    local s = Sedated[ent]
    Sedated[ent] = nil
    if not DoesEntityExist(ent) then return end
    if GC.Control(ent) then
        Entity(ent).state:set('gnatSedated', false, true)
        pcall(SetPedConfigFlag, ent, 580, false)
        SetBlockingOfNonTemporaryEvents(ent, false)
        ClearPedTasksImmediately(ent)
        if not gently then
            pcall(TaskSmartFleePed, ent, PlayerPedId(), 120.0, -1, 0, 3.0, 0)
        end
    end
end

-- recria um animal caído (animais não voltam com ResurrectPed no RDR2)
function GC.CloneAnimal(ent)
    if not DoesEntityExist(ent) then return nil end
    local model, c, h = GetEntityModel(ent), GetEntityCoords(ent), GetEntityHeading(ent)
    local leg = Entity(ent).state.gnatLegend
    local ok = GC.LoadModel(model)
    if not ok then return nil end
    local new = CreatePed(model, c.x, c.y, c.z + 0.2, h, true, true, false, false)
    SetModelAsNoLongerNeeded(model)
    if not new or new == 0 then return nil end
    local legDef = leg and GNAT_LEGEND_BY_ID[leg]
    if legDef and legDef.outfit then pcall(Citizen.InvokeNative, 0x77FF8D35EEC6BBC4, new, legDef.outfit, false)
    else Citizen.InvokeNative(0x283978A15512B2FE, new, true) end
    if leg then Entity(new).state:set('gnatLegend', leg, true) end
    if GC.Control(ent) then SetEntityAsMissionEntity(ent, true, true) DeleteEntity(ent) end
    return new
end

-- um dardo acertou o animal
local function onDart(ent)
    if Sedated[ent] or not DoesEntityExist(ent) or IsPedHuman(ent) then return end
    local sp, kind = GC.SpeciesOf(ent)
    if not sp then return end
    local h = Hits[ent] or { n = 0, health = GetEntityMaxHealth(ent), t = 0 }
    if GetGameTimer() - h.t < 250 then return end -- o mesmo dardo contado duas vezes
    h.t = GetGameTimer()
    h.n = h.n + 1
    Hits[ent] = h
    -- o dardo não mata: se caiu, volta (recriado) já sedado
    if Config.Sedate.KeepAlive and (IsEntityDead(ent) or GetEntityHealth(ent) <= 0) then
        local new = GC.CloneAnimal(ent)
        if not new then return end
        Hits[ent] = nil
        ent = new
        Hits[ent] = h
    elseif Config.Sedate.KeepAlive and GC.Control(ent) then
        SetEntityHealth(ent, math.max(GetEntityHealth(ent), math.floor(h.health * 0.8)))
    end
    local need = Config.Sedate.Hits[sizeOf(sp, kind)] or 2
    if h.n >= need then
        Hits[ent] = nil
        sedate(ent, sp, kind, h.n == need)
    else
        GC.Toast('info', GT('hit_more', h.n, need))
    end
end

-- detector 1: evento de dano do jogo (pega o tipo de munição)
AddEventHandler('gameEventTriggered', function(name, args)
    if name ~= 'EVENT_ENTITY_DAMAGED' or not GC.Ready then return end
    local victim, attacker = args[1], args[2]
    if attacker ~= PlayerPedId() or not victim or victim == attacker then return end
    local weapon, ammo = u32(args[3]), u32(args[4])
    local isTranq = ammo == TRANQ
    if not isTranq and VARMINT[weapon] then isTranq = usingTranq(attacker, args[3]) end
    if isTranq then onDart(victim) end
end)

-- detector 2 (reserva): atirou com a Varmint com dardo -> procura quem levou dano por ~1,5 s
CreateThread(function()
    while true do
        local sleep = 500
        local ped = PlayerPedId()
        if GC.Ready then
            local w = currentWeapon(ped)
            if w and VARMINT[u32(w)] then
                sleep = 0
                if IsPedShooting(ped) and usingTranq(ped, w) then
                    local t0 = GetGameTimer()
                    CreateThread(function()
                        while GetGameTimer() - t0 < 1500 do
                            Wait(100)
                            local pc = GetEntityCoords(ped)
                            for _, ent in ipairs(GetGamePool('CPed')) do
                                if ent ~= ped and not IsPedHuman(ent) and not Sedated[ent]
                                    and #(GetEntityCoords(ent) - pc) < Config.Sedate.ScanRadius
                                    and HasEntityBeenDamagedByEntity(ent, ped, true, true) then
                                    ClearEntityLastDamageEntity(ent)
                                    onDart(ent)
                                end
                            end
                        end
                    end)
                end
            end
        end
        Wait(sleep)
    end
end)

-- detector 3: o próprio jogo já derruba o animal com o dardo (aparece o "Reanimar" nativo).
-- Animal caído perto de você que levou dano da Varmint conta como sedado.
local VARMINT_LIST = {}
for _, n in ipairs(Config.Items.varmint) do VARMINT_LIST[#VARMINT_LIST + 1] = GetHashKey(n) end
local function hitByVarmint(ent)
    for _, h in ipairs(VARMINT_LIST) do
        local ok, r = pcall(Citizen.InvokeNative, 0xDCF06D0CDFF68424, ent, h, 0, Citizen.ResultAsInteger()) -- HAS_ENTITY_BEEN_DAMAGED_BY_WEAPON
        if ok and r and r ~= 0 then return true end
    end
    -- reserva: você está com a Varmint na mão e foi você quem acertou
    local me = PlayerPedId()
    local w = currentWeapon(me)
    if w and VARMINT[u32(w)] and HasEntityBeenDamagedByEntity(ent, me, true, true) then return true end
    return false
end
CreateThread(function()
    while true do
        Wait(600)
        if GC.Ready then
            local me = PlayerPedId()
            local pc = GetEntityCoords(me)
            for _, ent in ipairs(GetGamePool('CPed')) do
                if ent ~= me and not Sedated[ent] and not IsPedHuman(ent) and #(GetEntityCoords(ent) - pc) < 40.0 then
                    local down = IsPedRagdoll(ent) or IsEntityDead(ent) or IsPedInjured(ent) or GetEntityHealth(ent) <= 0
                    if (not IsEntityDead(ent) and nativeTranq(ent)) or (down and hitByVarmint(ent)) then
                        local sp, kind = GC.SpeciesOf(ent)
                        if sp then
                            local secs = Config.Sedate.SleepTime[sizeOf(sp, kind)] or 60
                            Sedated[ent] = { untilT = GetGameTimer() + secs * 1000, species = sp, kind = kind, perfect = true, native = true }
                            Hits[ent] = nil
                            if GC.Control(ent) then Entity(ent).state:set('gnatSedated', true, true) end
                            GC.Toast('info', GT('sedated'))
                        end
                    end
                end
            end
        end
    end
end)

-- mantém dormindo e acorda no tempo
CreateThread(function()
    while true do
        Wait(1500)
        local t = GetGameTimer()
        for ent, s in pairs(Sedated) do
            if not DoesEntityExist(ent) or (IsEntityDead(ent) and not s.native) then
                Sedated[ent] = nil
            elseif t >= s.untilT then
                if s.native and IsEntityDead(ent) then
                    Sedated[ent] = nil -- ficou caído: o tônico ainda reanima
                    if GC.Control(ent) then Entity(ent).state:set('gnatSedated', false, true) end
                else
                    wake(ent, false)
                    GC.Toast('info', GT('woke'))
                end
            elseif s.native and not IsEntityDead(ent) and not nativeTranq(ent) and not IsPedRagdoll(ent) then
                Sedated[ent] = nil -- o jogo acordou o animal
            elseif not s.native and not IsPedRagdoll(ent) then
                sleepPed(ent, s.untilT - t)
            end
        end
        for ent in pairs(Hits) do if not DoesEntityExist(ent) then Hits[ent] = nil end end
    end
end)

-- balão: coletar amostra
local function nearestSedated(pc)
    local best, bd
    for ent, s in pairs(Sedated) do
        if DoesEntityExist(ent) then
            local d = #(GetEntityCoords(ent) - pc)
            if d < Config.Sedate.SampleRange and (not bd or d < bd) then best, bd = ent, d end
        end
    end
    -- animais sedados por outros jogadores (state bag)
    if not best then
        for _, ent in ipairs(GetGamePool('CPed')) do
            if (Entity(ent).state.gnatSedated or (not IsEntityDead(ent) and nativeTranq(ent))) and not Entity(ent).state.gnatSampled then
                local d = #(GetEntityCoords(ent) - pc)
                if d < Config.Sedate.SampleRange and (not bd or d < bd) then best, bd = ent, d end
            end
        end
    end
    return best, bd
end

local function collect(ent)
    local sp, kind = GC.SpeciesOf(ent)
    if not sp then return end
    local _, def = GNAT_Species(sp)
    if def.sample == false then return end
    if not GC.Unlocked('sample') then GC.Toast('error', GT('need_level', Config.Unlocks.sample)) return end
    if not GC.MyKit then GC.Toast('error', GT('need_kit')) return end
    if not GC.KitNear(GetEntityCoords(ent)) then GC.Toast('error', GT('kit_far')) return end
    if Config.Kit.NeedVial and not GC.Has(Config.Items.vial) then GC.Toast('error', GT('need_vial')) return end
    local ped = PlayerPedId()
    TaskTurnPedToFaceEntity(ped, ent, 800)
    Wait(800)
    local A = Config.Anims and Config.Anims.sample or {}
    GC.PlayAnim(A.loop or { scenario = 'WORLD_HUMAN_CROUCH_INSPECT' })
    local ok = GC.Progress(Config.Sedate.SampleTime, GT('progress_sample'), {
        check = function() return DoesEntityExist(ent) and (Sedated[ent] ~= nil or Entity(ent).state.gnatSedated or GC.NativeTranq(ent)) end })
    GC.StopAnim()
    if not ok then return end
    GC.FinishAnim(A.finish)
    local s = Sedated[ent]
    local q = (s and s.perfect) and 3 or 2
    local done = lib.callback.await('gfauna:sample', false, { species = sp, netId = GC.NetId(ent), quality = q, ctx = GC.Ctx(ent) })
    if done then GC.Toast('good', GT('sampled', GName(def)), def.img) end
end

GC.AddProvider(function(pc)
    local ent, d = nearestSedated(pc)
    if not ent then return end
    local sp = GC.SpeciesOf(ent)
    local _, def = GNAT_Species(sp or '')
    if not def or def.sample == false or Entity(ent).state.gnatSampled then return end
    local ok = GC.MyKit and GC.KitNear(GetEntityCoords(ent))
    local keys = { { key = 'G', label = ok and GT('interact_sample') or GT('need_kit'), control = Config.Keys.Secondary, fn = function() collect(ent) end } }
    if GC.Has(Config.Items.tonic) then
        keys[#keys + 1] = { key = 'E', label = GT('interact_revive'), control = Config.Keys.Interact, fn = function() revive(ent, true) end }
    end
    return { id = 'smp' .. ent .. (ok and 'k' or '') .. #keys, coords = GetEntityCoords(ent), dist = d, height = 0.4, title = GName(def), keys = keys }
end)

-- TÔNICO REANIMADOR
local function findReviveTarget()
    local ped = PlayerPedId()
    local pc = GetEntityCoords(ped)
    local target, td, wasSedated
    for _, ent in ipairs(GetGamePool('CPed')) do
        if ent ~= ped and not IsPedHuman(ent) and GC.SpeciesOf(ent) then
            local d = #(GetEntityCoords(ent) - pc)
            if d < 3.5 and (not td or d < td) then
                if Sedated[ent] or Entity(ent).state.gnatSedated or (not IsEntityDead(ent) and nativeTranq(ent)) then target, td, wasSedated = ent, d, true
                elseif IsEntityDead(ent) or GetEntityHealth(ent) <= 0 or IsPedInjured(ent) then target, td, wasSedated = ent, d, false end
            end
        end
    end
    return target, wasSedated
end

revive = function(target, wasSedated)
    if not target then target, wasSedated = findReviveTarget() end
    if not target then GC.Toast('error', GT('no_target')) return end
    if not GC.Has(Config.Items.tonic) then GC.Toast('error', GT('need_tonic')) return end
    local ped = PlayerPedId()
    TaskTurnPedToFaceEntity(ped, target, 600)
    Wait(600)
    GC.Scenario('WORLD_HUMAN_CROUCH_INSPECT')
    local ok = GC.Progress(3500, GT('progress_revive'))
    ClearPedTasks(ped)
    if not ok then return end
    if not lib.callback.await('gfauna:tonicDone', false) then return end
    if IsEntityDead(target) or not wasSedated then
        Sedated[target] = nil
        local new = GC.CloneAnimal(target)
        if new then SetEntityHealth(new, GetEntityMaxHealth(new)) pcall(TaskWanderStandard, new, 10.0, 10) end
    else
        if not Sedated[target] then Sedated[target] = { untilT = 0 } end
        wake(target, true)
        if DoesEntityExist(target) then pcall(TaskWanderStandard, target, 10.0, 10) end
    end
    GC.Toast('good', GT('revived'), Config.ItemDefs.tonico_reanimador.image)
end

RegisterNetEvent('gfauna:useTonic', function() revive() end)
