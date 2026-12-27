-- ============================================================================
--  Garden Itens · client
--  Tudo usa as interações NATIVAS do Red Dead (as mesmas da bolsa do jogo):
--  TaskItemInteraction / TaskItemInteraction_2 com os estados do
--  iteminteractioninfo.meta (câmera, zoom, prompts e animações do próprio jogo).
-- ============================================================================
local busy = false
local PRIMARY = joaat('PrimaryItem')

-- ---------------------------------------------------------------------------
-- Ajudantes
-- ---------------------------------------------------------------------------
local function loadModel(m)
    m = type(m) == 'string' and joaat(m) or m
    if not m or not IsModelInCdimage(m) then return nil end
    RequestModel(m)
    local limit = GetGameTimer() + 5000
    while not HasModelLoaded(m) and GetGameTimer() < limit do Wait(10) end
    return HasModelLoaded(m) and m or nil
end

local function makeProp(ped, model)
    if not model or model == 'none' then return nil end
    local m = loadModel(model)
    if not m then return nil end
    local c = GetEntityCoords(ped)
    local obj = CreateObject(m, c.x, c.y, c.z + 0.2, true, true, false, false, true)
    SetModelAsNoLongerNeeded(m)
    return obj
end

local function running(ped)
    return Citizen.InvokeNative(0xEC7E480FF8BD0BED, ped)   -- IS_PED_RUNNING_TASK_ITEM_INTERACTION
end

-- espera a interação nativa terminar (o próprio jogo controla tempo, câmera e prompts)
local function waitNative(ped, maxMs)
    local start = GetGameTimer() + 1500
    while not running(ped) and GetGameTimer() < start do Wait(50) end
    local limit = GetGameTimer() + (maxMs or 20000)
    while running(ped) and GetGameTimer() < limit and not IsEntityDead(ped) do Wait(100) end
end

-- mão certa, como o jogo faz: desarmado = mão direita, revólver = mão esquerda, arma longa = rifle
local function handOf(ped)
    local held = Citizen.InvokeNative(0x8425C5F057012DAB, ped)   -- GET_PED_CURRENT_HELD_WEAPON
    if not held or held == joaat('WEAPON_UNARMED') or held == 0 then return 'unarmed' end
    if Citizen.InvokeNative(0x0556E9D2ECF39D01, held) then return 'rifle' end   -- IS_WEAPON_TWO_HANDED
    return 'left'
end

local function itemHash(it, fallback)
    return joaat(it.item or fallback or ('CONSUMABLE_' .. it.name:upper()))
end

-- interação nativa com objeto na mão
local function interact(ped, it, state, prop, maxMs)
    local obj = makeProp(ped, prop)
    if obj then
        TaskItemInteraction_2(ped, itemHash(it), obj, PRIMARY, joaat(state), 1, 0, -1.0)
    else
        TaskItemInteraction(ped, itemHash(it), joaat(state), 1, 0, 0)
    end
    waitNative(ped, maxMs)
    return { obj }
end

local function notify(msg, kind) lib.notify({ description = msg, type = kind or 'inform' }) end

local function isHorse(e)
    return e and e ~= 0 and DoesEntityExist(e) and Citizen.InvokeNative(0x772A1969F649E902, GetEntityModel(e))
end

local function findHorse(ped)
    local m = GetMount(ped)
    if isHorse(m) then return m, true end
    local pc = GetEntityCoords(ped)
    local best, bd = nil, Config.HorseRange or 3.0
    for _, e in ipairs(GetGamePool('CPed')) do
        if e ~= ped and isHorse(e) then
            local d = #(GetEntityCoords(e) - pc)
            if d < bd then best, bd = e, d end
        end
    end
    return best, false
end

lib.callback.register('garden-itens:hasHorse', function()
    return findHorse(PlayerPedId()) ~= nil
end)

-- ---------------------------------------------------------------------------
-- Presets nativos
-- ---------------------------------------------------------------------------
local P = {}
local SIDE = { unarmed = 'RIGHT_HAND', left = 'LEFT_HAND', rifle = 'LEFT_HAND_RIFLE' }

local function bite(kind)
    return function(ped, it)
        local h = handOf(ped)
        return interact(ped, it, ('EAT_MULTI_BITE_FOOD_%s_%s'):format(kind, SIDE[h]), it.prop)
    end
end
P.fruit    = bite('SPHERE_D8-2_FRUIT_QUICK_BITES')
P.sandwich = bite('SPHERE_D8-2_SANDWICH_QUICK')
P.eat      = bite('SPHERE_D8-2_SANDWICH_QUICK')
P.rod      = bite('PINCH_ROD_D2-5_H19_CARROT_QUICK_BITES')
P.wedge    = bite('WEDGE_A4-2_B0-75_W8_H9-4_CHEESE_QUICK_BITES')

P.canned = function(ped, it)
    local h = handOf(ped)
    local st = h == 'unarmed' and 'QUICK_RIGHT' or (h == 'rifle' and 'QUICK_LEFT_RIFLE' or 'QUICK_LEFT')
    return interact(ped, it, 'EAT_CANNED_FOOD_CYLINDER@D8-2_H10-5_' .. st, it.prop or 's_canrigbeans01x')
end

local function satchel(kind)
    return function(ped, it)
        local h = handOf(ped)
        local st = h == 'unarmed' and 'UNARMED_QUICK' or (h == 'rifle' and 'RIFLE_QUICK' or 'LEFT_HAND_QUICK')
        return interact(ped, it, ('USE_%s_SATCHEL_%s'):format(kind, st), nil)
    end
end
P.handful      = satchel('HANDFULL')
P.tonic        = satchel('TONIC')
P.tonic_potent = satchel('TONIC_POTENT')

P.drink = function(ped, it)
    local h = handOf(ped)
    local side = h == 'unarmed' and 'RIGHT_HAND' or (h == 'rifle' and 'RIFLE' or 'LEFT_HAND')
    return interact(ped, it, 'DRINK_Bottle_Cylinder_d1-55_H18_Neck_A8_B1-8_QUICK_' .. side, it.prop or 'p_bottlejd01x')
end

P.stew = function(ped)
    local bowl = makeProp(ped, 'p_bowl04x_stew')
    local spoon = makeProp(ped, 'p_spoon01x')
    if not bowl or not spoon then return { bowl, spoon } end
    Citizen.InvokeNative(0x669655FFB29EF1A9, bowl, 0, 'Stew_Fill', 1.0)
    Citizen.InvokeNative(0xCAAF2BCCFEF37F77, bowl, 20)
    Citizen.InvokeNative(0xCAAF2BCCFEF37F77, spoon, 82)
    TaskItemInteraction_2(ped, 599184882, bowl, joaat('p_bowl04x_stew_ph_l_hand'), -583731576, 1, 0, 0.0)
    TaskItemInteraction_2(ped, 599184882, spoon, joaat('p_spoon01x_ph_r_hand'), -583731576, 1, 0, 0.0)
    Citizen.InvokeNative(0xB35370D5353995CB, ped, -583731576, 1.0)
    waitNative(ped, 20000)
    return { bowl, spoon }
end

P.pomade = function(ped, it)
    local hat = Citizen.InvokeNative(0xFB4891BD7578CDC1, ped, 0x9925C067)   -- tem chapéu?
    return interact(ped, it, hat and 'APPLY_POMADE_WITH_HAT' or 'APPLY_POMADE_WITH_NO_HAT', it.prop or 'p_tin_pomade01x')
end

P.lotion = function(ped, it)
    return interact(ped, it, 'APPLY_LOTION_BOTH_HANDS', nil)
end

P.cigar = function(ped, it)
    local h = handOf(ped)
    return interact(ped, it, 'QUICK_SMOKE_CIGAR_' .. (h == 'unarmed' and 'RIGHT_HAND' or (h == 'rifle' and 'RIFLE' or 'LEFT_HAND')), it.prop or 'p_cigar02x')
end
P.cigarette = function(ped, it)
    local h = handOf(ped)
    return interact(ped, it, 'QUICK_SMOKE_CIGARETTE_' .. (h == 'unarmed' and 'RIGHT_HAND' or (h == 'rifle' and 'RIFLE' or 'LEFT_HAND')), it.prop or 'p_cigarette01x')
end

-- cachimbo: emote nativo do Red Dead Online
P.pipe = function(ped)
    Citizen.InvokeNative(0xB31A277C1AC7B7FF, ped, 0, 0, joaat('KIT_EMOTE_ACTION_SMOKE_PIPE_1'), true, true, false, false, false) -- _TASK_PLAY_EMOTE_WITH_HASH
    Wait(12000)
    return {}
end

-- relógio de bolso: a interação nativa (puxa o relógio, câmera aproxima, guarda pelo prompt do jogo)
P.watch = function(ped, it)
    local obj = makeProp(ped, it.prop or 's_inv_pocketwatch01x')
    TaskItemInteraction_2(ped, joaat('KIT_PLAYER_POCKETWATCH'), obj, PRIMARY, joaat('POCKET_WATCH_INSPECT_UNHOLSTER'), 1, 0, -1.0)
    local start = GetGameTimer() + 1500
    while not running(ped) and GetGameTimer() < start do Wait(50) end
    while running(ped) and not IsEntityDead(ped) do Wait(0) end
    return { obj }, true
end

P.horse = function(ped, it)
    local horse, onIt = findHorse(ped)
    if not horse then return {} end
    if not onIt then
        TaskAnimalInteraction(ped, horse, joaat('INTERACTION_INJECTION_QUICK'), joaat(it.prop or 'p_cs_syringe01x'), 0)
    else
        TaskItemInteraction(ped, itemHash(it), joaat('USE_STIMULANT_INJECTION_QUICK_LEFT_HAND'), 1, 0, 0)
    end
    Wait(3500)
    local e = it.effects or {}
    if e.revive and IsEntityDead(horse) then pcall(function() ResurrectPed(horse) end) end
    local max = GetEntityMaxHealth(horse)
    if (e.health or 0) > 0 then
        SetEntityHealth(horse, math.min(max, GetEntityHealth(horse) + math.floor(max * e.health / 100)), 0)
        SetAttributeCoreValue(horse, 0, math.min(100, GetAttributeCoreValue(horse, 0) + e.health))
    end
    if (e.stamina or 0) > 0 then SetAttributeCoreValue(horse, 1, math.min(100, GetAttributeCoreValue(horse, 1) + e.stamina)) end
    if (e.core or 0) > 0 then SetAttributeCoreValue(horse, 0, 100); SetAttributeCoreValue(horse, 1, 100) end
    notify(GI_T('horse_ok'), 'success')
    return {}, true
end

P.bait = function(ped, it)
    if IsPedOnMount(ped) or IsPedInAnyVehicle(ped, false) then return {} end
    TaskStartScenarioInPlace(ped, joaat('WORLD_HUMAN_CROUCH_INSPECT'), 3000, true, false, false, false)
    Wait(3000)
    local c = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.8, 0.0)
    local m = loadModel(it.prop or 's_inv_baitherb01x')
    if m then
        local obj = CreateObject(m, c.x, c.y, c.z, true, true, false, false, true)
        PlaceObjectOnGroundProperly(obj); FreezeEntityPosition(obj, true); SetModelAsNoLongerNeeded(m)
        SetTimeout((Config.BaitTime or 300) * 1000, function() if DoesEntityExist(obj) then DeleteObject(obj) end end)
    end
    notify(GI_T('bait_done'), 'success')
    return {}
end

P.none = function() return {} end

-- ---------------------------------------------------------------------------
-- Efeitos
-- ---------------------------------------------------------------------------
local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

local function applyEffects(e)
    local ped = PlayerPedId()
    if (e.hunger or 0) ~= 0 then TriggerEvent('hud:client:UpdateHunger', clamp((LocalPlayer.state.hunger or 0) + e.hunger, 0, 100)) end
    if (e.thirst or 0) ~= 0 then TriggerEvent('hud:client:UpdateThirst', clamp((LocalPlayer.state.thirst or 0) + e.thirst, 0, 100)) end
    if (e.stress or 0) > 0 then TriggerEvent('hud:client:RelieveStress', e.stress)
    elseif (e.stress or 0) < 0 then TriggerEvent('hud:client:GainStress', -e.stress) end
    if (e.health or 0) ~= 0 then
        local max = GetEntityMaxHealth(ped)
        SetEntityHealth(ped, clamp(GetEntityHealth(ped) + math.floor(max * e.health / 100), 1, max), 0)
        SetAttributeCoreValue(ped, 0, clamp(GetAttributeCoreValue(ped, 0) + e.health, 0, 100))
    end
    if (e.stamina or 0) ~= 0 then
        SetAttributeCoreValue(ped, 1, clamp(GetAttributeCoreValue(ped, 1) + e.stamina, 0, 100))
    end
end

local drunkUntil = 0
local function getDrunk(level)
    drunkUntil = math.max(drunkUntil, GetGameTimer()) + level * (Config.DrunkSeconds or 45) * 1000
    pcall(function() AnimpostfxPlay('PlayerDrunk01') end)
    pcall(function() Citizen.InvokeNative(0x406CCF555B04FAD3, PlayerPedId(), true, math.min(1.0, 0.35 * level)) end) -- _SET_PED_DRUNKNESS
    CreateThread(function()
        while GetGameTimer() < drunkUntil do Wait(1000) end
        pcall(function() AnimpostfxStop('PlayerDrunk01') end)
        pcall(function() Citizen.InvokeNative(0x406CCF555B04FAD3, PlayerPedId(), false, 0.0) end)
    end)
end

-- ---------------------------------------------------------------------------
-- Uso
-- ---------------------------------------------------------------------------
local function play(it)
    if busy then return end
    local ped = PlayerPedId()
    if IsEntityDead(ped) then return end
    local fn = P[it.preset or 'none'] or P.none
    busy = true
    LocalPlayer.state:set('inv_busy', true, true)
    local ok, objs, noEffects = pcall(fn, ped, it)
    if not ok then print('[Garden Itens] erro (' .. tostring(it.preset) .. '): ' .. tostring(objs)); objs = {} end
    for _, o in pairs(objs or {}) do
        if o and DoesEntityExist(o) then DetachEntity(o, true, true); DeleteObject(o) end
    end
    if not noEffects then
        applyEffects(it.effects or {})
        if it.drunk then getDrunk(it.drunk) end
        if it.name == 'scent_blocker' then notify(GI_T('scent'), 'success') end
    end
    LocalPlayer.state:set('inv_busy', false, true)
    busy = false
end

-- ---------------------------------------------------------------------------
-- Leque e sombrinha: usar liga, usar de novo guarda (não gasta o item)
-- ---------------------------------------------------------------------------
local TX = {
    pt = { fan_m = 'O leque é só para personagem feminino.', fan_off = 'Leque guardado.', par_on = 'Sombrinha aberta.', par_off = 'Sombrinha fechada.', no_model = 'Não deu para carregar a sombrinha.', mir_off = 'Espelho guardado.' },
    en = { fan_m = 'The fan is for female characters only.', fan_off = 'Fan put away.', par_on = 'Parasol opened.', par_off = 'Parasol closed.', no_model = 'Could not load the parasol.', mir_off = 'Mirror put away.' },
}
local function tx(k) return (TX[Config.Language] or TX.pt)[k] or k end
local FAN = joaat('WORLD_HUMAN_FAN')
local fanOn = false
local parasol = nil

local function fanStop(silent)
    if not fanOn then return end
    fanOn = false
    local ped = PlayerPedId()
    if IsPedUsingAnyScenario(ped) then ClearPedTasks(ped) end
    if not silent then notify(tx('fan_off')) end
end
local function parasolDown(silent)
    if parasol and DoesEntityExist(parasol) then DetachEntity(parasol, true, true) DeleteObject(parasol) end
    if parasol then
        local a = (Config.Parasol or {}).Anim
        if a then StopAnimTask(PlayerPedId(), a[1], a[2], 1.0) end
        if not silent then notify(tx('par_off')) end
    end
    parasol = nil
end

-- espelho de bolso: cenário nativo (o jogo põe o espelho na mão)
local MIRROR = joaat('WORLD_HUMAN_POCKET_MIRROR')
local mirrorOn = false
local function mirrorStop(silent)
    if not mirrorOn then return end
    mirrorOn = false
    local ped = PlayerPedId()
    if IsPedUsingAnyScenario(ped) then ClearPedTasks(ped) end
    if not silent then notify(tx('mir_off')) end
end

local T = {}
T.fan = function(it)
    local ped = PlayerPedId()
    if fanOn then fanStop() return end
    if IsPedMale(ped) then notify(tx('fan_m'), 'error') return end
    parasolDown(true) mirrorStop(true)
    TaskStartScenarioInPlace(ped, FAN, -1, true, false, false, false)   -- o jogo põe o leque na mão
    fanOn = true
    CreateThread(function()
        Wait(1500)
        while fanOn do
            local p = PlayerPedId()
            if IsEntityDead(p) or not IsPedUsingAnyScenario(p) then fanOn = false break end
            Wait(500)
        end
    end)
end
T.mirror = function(it)
    local ped = PlayerPedId()
    if mirrorOn then mirrorStop() return end
    fanStop(true) parasolDown(true)
    TaskStartScenarioInPlace(ped, MIRROR, -1, true, false, false, false)
    mirrorOn = true
    CreateThread(function()
        Wait(1500)
        while mirrorOn do
            local p = PlayerPedId()
            if IsEntityDead(p) or not IsPedUsingAnyScenario(p) then mirrorOn = false break end
            Wait(500)
        end
    end)
end
T.parasol = function(it)
    local ped = PlayerPedId()
    if parasol then parasolDown() return end
    fanStop(true) mirrorStop(true)
    local obj = makeProp(ped, it.prop or 'p_parasol02x')
    if not obj then notify(tx('no_model'), 'error') return end
    SetEntityCollision(obj, false, false)
    local c = Config.Parasol or {}
    local s = (IsPedMale(ped) and c.Male or c.Female) or { BoneIndex = 396, Pos = { 0.07, -0.03, -0.03 }, Rot = { -90.0, 0.0, 0.0 } }
    local p, r = s.Pos, s.Rot
    AttachEntityToEntity(obj, ped, s.BoneIndex, p[1], p[2], p[3], r[1], r[2], r[3], false, false, false, true, 2, true)
    local a = c.Anim
    if a then
        RequestAnimDict(a[1])
        local lim = GetGameTimer() + 3000
        while not HasAnimDictLoaded(a[1]) and GetGameTimer() < lim do Wait(10) end
        if HasAnimDictLoaded(a[1]) then TaskPlayAnim(ped, a[1], a[2], 5.0, 5.0, -1, 31, 0, false, false, false) end
    end
    parasol = obj
    notify(tx('par_on'), 'success')
    -- arma na mão, morreu, montou, nadou: fecha sozinha
    CreateThread(function()
        while parasol do
            local pd = PlayerPedId()
            local _, w = GetCurrentPedWeapon(pd, true, 0, true)
            if IsEntityDead(pd) or IsPedOnMount(pd) or IsPedSwimming(pd) or (w and w ~= 0 and w ~= joaat('WEAPON_UNARMED')) or not DoesEntityExist(parasol) then parasolDown(true) break end
            Wait(400)
        end
    end)
end

-- 29/11: /sombrinha_ajuste · gira a sombrinha aberta ao vivo para achar o Rot certo do Config.Parasol
--   04/12: R troca para MOVER (Pos): setas cima/baixo = X · esquerda/direita = Z (sobe/desce) · Q/E = Y · SHIFT 5 cm · CTRL 2 mm
--   setas cima/baixo = giro X · setas esquerda/direita = giro Z · Q/E = giro Y · CTRL segurado = 1 grau (senão 5)
--   ENTER = mostra os números (F8 e aviso) e termina · BACKSPACE = desiste e volta ao que era
RegisterCommand('sombrinha_ajuste', function()
    local ped = PlayerPedId()
    if not parasol or not DoesEntityExist(parasol) then
        notify(Config.Language == 'en' and 'Open the parasol first (use the item).' or 'Abra a sombrinha primeiro (use o item).', 'error') return
    end
    local c = Config.Parasol or {}
    local s = (IsPedMale(ped) and c.Male or c.Female) or { BoneIndex = 396, Pos = { 0.07, -0.03, -0.03 }, Rot = { 0.0, 0.0, 0.0 } }
    local p0, r0 = s.Pos, s.Rot
    local p = { p0[1], p0[2], p0[3] }
    local r = { r0[1], r0[2], r0[3] }
    local move = false   -- R troca: GIRAR <-> MOVER
    local function apply()
        AttachEntityToEntity(parasol, PlayerPedId(), s.BoneIndex, p[1], p[2], p[3], r[1], r[2], r[3], false, false, false, true, 2, true)
        lib.showTextUI(('[%s]  Pos = { %.3f, %.3f, %.3f }  Rot = { %.1f, %.1f, %.1f }  ·  setas / Q E · R troca girar/mover · SHIFT grande · CTRL fino · ENTER ok · BACKSPACE sai')
            :format(move and 'MOVER' or 'GIRAR', p[1], p[2], p[3], r[1], r[2], r[3]))
    end
    apply()
    local keys = { { 0x6319DB71, 1, 1 }, { 0x05CA7C52, 1, -1 }, { 0xDEB34313, 3, 1 }, { 0xA65EBAB4, 3, -1 }, { 0xCEFD9220, 2, 1 }, { 0xDE794E3E, 2, -1 } }
    while parasol and DoesEntityExist(parasol) do
        Wait(0)
        for _, k in ipairs(keys) do DisableControlAction(0, k[1], true) end
        DisableControlAction(0, 0xC7B5340A, true) DisableControlAction(0, 0x156F7119, true)
        DisableControlAction(0, 0x8FFC75D6, true) DisableControlAction(0, 0xE30CD707, true)
        if IsDisabledControlJustPressed(0, 0xE30CD707) then move = not move apply() end
        local ctrl, shift = IsDisabledControlPressed(0, 0xDB096B85), IsDisabledControlPressed(0, 0x8FFC75D6)
        for _, k in ipairs(keys) do
            if IsDisabledControlJustPressed(0, k[1]) then
                if move then
                    -- mover: setas cima/baixo = X · esquerda/direita = Z (sobe/desce) · Q/E = Y
                    local step = ctrl and 0.002 or (shift and 0.05 or 0.01)
                    p[k[2]] = p[k[2]] + k[3] * step
                else
                    local step = ctrl and 1.0 or (shift and 45.0 or 5.0)   -- CTRL 1 grau · SHIFT 45 graus
                    r[k[2]] = ((r[k[2]] + k[3] * step + 180.0) % 360.0) - 180.0
                end
                apply()
            end
        end
        if IsDisabledControlJustPressed(0, 0xC7B5340A) then
            local line = ('%s = { BoneIndex = %d, Pos = { %.3f, %.3f, %.3f }, Rot = { %.1f, %.1f, %.1f } },'):format(IsPedMale(ped) and 'Male  ' or 'Female', s.BoneIndex, p[1], p[2], p[3], r[1], r[2], r[3])
            print('[Garden-Itens] sombrinha: ' .. line)
            notify(line, 'success')
            s.Pos, s.Rot = p, r   -- vale até reiniciar o script (para valer sempre, cole a linha no shared/config.lua)
            break
        end
        if IsDisabledControlJustPressed(0, 0x156F7119) then p = { p0[1], p0[2], p0[3] } r = { r0[1], r0[2], r0[3] } apply() break end
    end
    lib.hideTextUI()
end, false)

AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then fanStop(true) parasolDown(true) mirrorStop(true) end end)

RegisterNetEvent('garden-itens:use', function(name)
    local it = GI_ByName[name]
    if not it then return end
    if it.toggle and T[it.preset] then T[it.preset](it) return end
    play(it)
end)
