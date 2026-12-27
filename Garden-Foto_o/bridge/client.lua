-- ============================================================================
--  Garden Foto · ponte (cliente) / bridge (client)
--  Avisos: Config.Notify (Garden-UI · ox_lib · RSG · VORP · próprio)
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
    local title = type(Config.NotifyTitle) == 'table' and LL(Config.NotifyTitle, GFO and GFO.lang and GFO.lang() or Config.Language) or (Config.NotifyTitle or 'Foto')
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
