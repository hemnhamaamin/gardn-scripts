-- ============================================================================
--  Garden Pets · ponte (cliente) / bridge (client)
--  Avisos: Config.Notify (Garden-UI · ox_lib · RSG · VORP · próprio) · Fome/sede: RSG · VORP · evento
-- ============================================================================
ClientBridge = {}

local function fw()
    if GetResourceState('rsg-core') == 'started' then return 'rsg' end
    if GetResourceState('vorp_core') == 'started' then return 'vorp' end
    return 'standalone'
end
ClientBridge.Framework = fw

local function started(list) for _, r in ipairs(list) do if GetResourceState(r) == 'started' then return true end end return false end
local function pickNotify()
    local m = Config.Notify or 'auto'
    if m ~= 'auto' then return m end
    if LocalPlayer.state.gardenUI or started({ 'Garden-UI', 'Garden-UI_o', 'Garden-UI_c' }) then return 'garden-ui' end
    if started({ 'ox_lib' }) then return 'ox_lib' end
    if started({ 'rsg-core' }) then return 'rsg' end
    if started({ 'vorp_core' }) then return 'vorp' end
    return 'own'
end
function ClientBridge.Notify(msg, kind)
    if not msg or msg == '' then return end
    kind = kind or 'info'
    if type(Config.NotifyCustom) == 'function' then
        local ok = pcall(Config.NotifyCustom, msg, kind)
        if ok then return end
    end
    local title = type(Config.NotifyTitle) == 'table' and LL(Config.NotifyTitle, GPE and GPE.lang and GPE.lang() or Config.Language) or (Config.NotifyTitle or 'Pets')
    local ms = Config.NotifyTime or 4500
    local how = pickNotify()
    local ok = false
    if how == 'garden-ui' then
        ok = pcall(TriggerEvent, 'garden-ui:notify', { title = title, description = msg, type = kind, duration = ms })
    elseif how == 'ox_lib' then
        ok = pcall(function() exports.ox_lib:notify({ title = title, description = msg, type = kind == 'info' and 'inform' or kind, duration = ms }) end)
    elseif how == 'rsg' then
        ok = pcall(TriggerEvent, 'RSGCore:Notify', msg, kind == 'info' and 'primary' or kind, ms)
    elseif how == 'vorp' then
        ok = pcall(function() TriggerEvent('vorp:TipRight', msg, ms) end)
    end
    if not ok then SendNUIMessage({ action = 'toast', text = msg, kind = kind }) end
end

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

-- fome/sede/stamina (0–100) / hunger/thirst/stamina
function ClientBridge.Feed(use)
    if type(use) ~= 'table' then return end
    local ped = PlayerPedId()
    local f = fw()
    if f == 'rsg' then
        if (use.hunger or 0) ~= 0 then TriggerEvent('hud:client:UpdateHunger', clamp((LocalPlayer.state.hunger or 0) + use.hunger, 0, 100)) end
        if (use.thirst or 0) ~= 0 then TriggerEvent('hud:client:UpdateThirst', clamp((LocalPlayer.state.thirst or 0) + use.thirst, 0, 100)) end
    elseif f == 'vorp' then
        if (use.hunger or 0) ~= 0 then TriggerEvent('vorpmetabolism:changeValue', 'Hunger', use.hunger * 10) end
        if (use.thirst or 0) ~= 0 then TriggerEvent('vorpmetabolism:changeValue', 'Thirst', use.thirst * 10) end
    end
    if (use.stamina or 0) ~= 0 then SetAttributeCoreValue(ped, 1, clamp(GetAttributeCoreValue(ped, 1) + use.stamina, 0, 100)) end
    -- para seu próprio sistema de necessidades / for your own needs system
    TriggerEvent('garden_pets:feed', use.hunger or 0, use.thirst or 0, use.stamina or 0)
end

-- algemado? / cuffed?
function ClientBridge.IsCuffed()
    local ped = PlayerPedId()
    if IsPedCuffed and IsPedCuffed(ped) then return true end
    if LocalPlayer.state.isCuffed or LocalPlayer.state.handcuffed then return true end
    return false
end

-- curar (vida + núcleo de vida) / heal (health + health core)
function ClientBridge.Heal(ped, amount)
    if not ped or ped == 0 or not DoesEntityExist(ped) or IsEntityDead(ped) then return end
    amount = tonumber(amount) or 0
    local max = GetEntityMaxHealth(ped)
    SetEntityHealth(ped, math.min(max, GetEntityHealth(ped) + math.floor(max * amount / 100)), 0)
    local ok, core = pcall(GetAttributeCoreValue, ped, 0)
    if ok and core then pcall(SetAttributeCoreValue, ped, 0, clamp(core + amount, 0, 100)) end
    -- seu próprio sistema de vida / your own health system
    if ped == PlayerPedId() then TriggerEvent('garden_pets:heal', amount) end
end
