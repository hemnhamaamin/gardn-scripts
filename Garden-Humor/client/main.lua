-- ============================================================================
--  Garden-Humor · cliente: vê o que a pessoa está fazendo e manda 1 tick por minuto
-- ============================================================================
local Lang = Config.Language
local function T(k, ...) return HumorT(Lang, k, ...) end
local function notify(msg, kind) lib.notify({ description = msg, type = kind or 'inform', duration = 6000 }) end
local function humor() return tonumber(LocalPlayer.state.humor) or Config.Start end
RegisterNetEvent('gardenhumor:sync', function(key, value) if key then LocalPlayer.state:set(key, value, false) end end)

local ROD = joaat('WEAPON_FISHINGROD')
local Trolley = {}
for _, m in ipairs(Config.TrolleyModels) do Trolley[joaat(m)] = true end

CreateThread(function() Wait(3000) TriggerServerEvent('gardenhumor:ready') end)
AddEventHandler('RSGCore:Client:OnPlayerLoaded', function() TriggerServerEvent('gardenhumor:ready') end)

-- ------------------------------------------------------------------ 1 amostra a cada 5 s, 1 tick por minuto
CreateThread(function()
    local S = { horse = 0, fishing = 0, trolley = 0, radio = 0, relax = 0, swim = 0 }
    local DECAY = -100 / ((Config.HoursFull or 3.0) * 60)   -- 26/11: desce sozinho, igual ao sono
    local n = 0
    local lastClean = nil
    while true do
        Wait(5000)
        local ped = PlayerPedId()
        if not IsEntityDead(ped) then
            n = n + 1
            if IsPedOnMount(ped) then
                local sp = GetEntitySpeed(GetMount(ped))
                if sp > 0.5 then S.horse = S.horse + 1 end
            end
            local _, w = GetCurrentPedWeapon(ped, true, 0, false)
            if w == ROD then S.fishing = S.fishing + 1 end
            if IsPedInAnyVehicle(ped, false) and Trolley[GetEntityModel(GetVehiclePedIsIn(ped, false))] then S.trolley = S.trolley + 1 end
            if LocalPlayer.state.ouvindoRadio then S.radio = S.radio + 1 end
            if Citizen.InvokeNative(0x57AB4A3080F85143, ped) or LocalPlayer.state.sentado then S.relax = S.relax + 1 end   -- IS_PED_USING_ANY_SCENARIO
            if IsPedSwimming(ped) or (IsEntityInWater(ped) and IsPedOnFoot(ped)) then S.swim = S.swim + 1 end   -- 28/11: entrar na água a pé também conta
            -- banho: a limpeza subiu de uma vez
            local c = tonumber(LocalPlayer.state.cleanliness)
            if c and lastClean and c - lastClean >= 25 then TriggerServerEvent('gardenhumor:event', 'bath') end
            lastClean = c
        end
        if n >= 12 then
            local G, d = Config.PerMinute, DECAY
            for k, v in pairs(S) do if v >= 6 then d = d + (G[k] or 0) end S[k] = 0 end
            local st = LocalPlayer.state
            if (tonumber(st.hunger) or 100) < 20 then d = d + G.hunger end
            if (tonumber(st.thirst) or 100) < 20 then d = d + G.thirst end
            if (tonumber(st.sono) or 100) < 20 then d = d + G.sleep end
            if (tonumber(st.cleanliness) or 100) < 20 then d = d + G.dirty end
            if GetEntityHealth(ped) < GetEntityMaxHealth(ped) * 0.35 then d = d + G.hurt end
            if d ~= 0 then TriggerServerEvent('gardenhumor:tick', d) end
            n = 0
        end
    end
end)

-- ------------------------------------------------------------------ comer / beber (Garden-Cozinha e Garden-Itens avisam)
local function isAlcohol(name)
    name = tostring(name or ''):lower()
    for _, w in ipairs(Config.Alcohol) do if name:find(w, 1, true) then return true end end
    return false
end
local function consumed(name, use)
    if isAlcohol(name) then TriggerServerEvent('gardenhumor:event', 'alcohol') return end
    if type(use) == 'table' and (use.thirst or 0) > 0 and (use.hunger or 0) <= 0 then TriggerServerEvent('gardenhumor:event', 'drink') return end
    TriggerServerEvent('gardenhumor:event', 'eat')
end
RegisterNetEvent('gcz:consume', function(name, use) consumed(name, use) end)
RegisterNetEvent('garden-itens:use', function(name) consumed(name) end)

-- ------------------------------------------------------------------ viradas e efeito leve
CreateThread(function()
    local band, lastStam = nil, 0
    while true do
        Wait(2000)
        local v = humor()
        local b = v >= Config.High and 'high' or v <= Config.VeryLow and 'verylow' or v <= Config.Low and 'low' or 'mid'
        if band and b ~= band then
            if b == 'high' then notify(T('high'), 'success')
            elseif b == 'low' then notify(T('low'), 'warning')
            elseif b == 'verylow' then notify(T('verylow'), 'error')
            elseif band == 'low' or band == 'verylow' then notify(T('normal'), 'success') end
        end
        band = b
        if b == 'high' and GetGameTimer() - lastStam > 30000 then
            lastStam = GetGameTimer()
            Citizen.InvokeNative(0xC41F4B6E23FE6A4A, PlayerId(), Config.HighStamina + 0.0)   -- RESTORE_PLAYER_STAMINA (pouquinho)
        end
    end
end)

-- ------------------------------------------------------------------ comandos
RegisterCommand(Config.Commands.status, function() notify(T('status', humor())) end, false)
RegisterCommand(Config.Commands.set, function(_, args)
    local ok, msg = lib.callback.await('gardenhumor:set', false, tonumber(args[1]) or Config.Start)
    if msg then notify(msg, ok and 'success' or 'error') end
end, false)
RegisterCommand(Config.Commands.lang, function()
    Lang = Lang == 'pt' and 'en' or 'pt'
    TriggerServerEvent('gardenhumor:lang', Lang)
    notify(T('lang', Lang:upper()), 'success')
end, false)
