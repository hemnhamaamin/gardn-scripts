-- ============================================================================
--  Garden Teddy · ponte (cliente) / bridge (client)
-- ============================================================================
ClientBridge = {}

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

function ClientBridge.Notify(msg, kind, lang)
    if not msg or msg == '' then return end
    kind = kind or 'info'
    local title = LL(Config.NotifyTitle, lang or Config.Language)
    local ms = Config.NotifyTime or 4000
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
    if not ok then SendNUIMessage({ action = 'toast', title = title, text = msg, kind = kind }) end
end
