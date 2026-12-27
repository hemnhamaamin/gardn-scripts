-- ============================================================================
--  Garden Estábulo · cliente: CUSTOMIZAR A CARROÇA
-- ============================================================================
GES = GES or {}
local C = { wagon = nil, base = nil }

local N = {
    Livery = 0xF89D82A0582E46ED, GetLivery = 0xBB765B8FD49A796C,
    Tint = 0x8268B098F6FCA4E2, GetTint = 0xA44D65E6C624526F,
    Extra = 0xBB6F89150BC9D16B, ExtraExists = 0xAF5E7E9A7620FFB5, ExtraOn = 0xFA9A55D9C4351625,
    AddProp = 0x75F90E4051CC084C, RemoveProps = 0x3BCF32FF37EA9F1D,
    AddLight = 0xC0F0417A90402742, RemoveLights = 0xE31C0CB1C3186D40,
    Tarp = 0x31F343383F19C987, Dirt = 0x758C3460EE915D0A,
}
local function inv(h, ...) local ok, r = pcall(Citizen.InvokeNative, h, ...) return ok and r end
local function invI(h, a, b)
    local ok, r
    if b == nil then ok, r = pcall(Citizen.InvokeNative, h, a, Citizen.ResultAsInteger())
    else ok, r = pcall(Citizen.InvokeNative, h, a, b, Citizen.ResultAsInteger()) end
    return ok and r or nil
end
local function isTrue(v) return v == true or v == 1 end

-- aplica a customização numa carroça (vaga, J, vitrine)
function GES.applyWagonCustom(veh, c)
    if not veh or not DoesEntityExist(veh) or type(c) ~= 'table' then return end
    if c.livery then inv(N.Livery, veh, c.livery) end
    if c.tint then inv(N.Tint, veh, c.tint) end
    if type(c.extras) == 'table' then
        for k, on in pairs(c.extras) do
            local id = tonumber(k)
            if id and isTrue(invI(N.ExtraExists, veh, id)) then inv(N.Extra, veh, id, not on) end
        end
    end
    if c.lantern ~= nil then inv(N.RemoveLights, veh) if c.lantern then inv(N.AddLight, veh, joaat(c.lantern)) end end
    if c.cargo ~= nil then inv(N.RemoveProps, veh) if c.cargo then inv(N.AddProp, veh, joaat(c.cargo)) end end
    if c.tarp then inv(N.Tarp, veh, c.tarp + 0.0, true) end
    inv(N.Dirt, veh, 0.0)
end
RegisterNetEvent('ges:wagonRestyle', function(id, c)
    local veh = GES.wagonEntity and GES.wagonEntity(id)
    if veh then GES.applyWagonCustom(veh, c) end
end)

-- o que esta carroça aceita (testando na carroça da vitrine)
local function detect(veh, d)
    local o = { liveries = {}, tints = {}, extras = {} }
    local lv0, tn0 = invI(N.GetLivery, veh), invI(N.GetTint, veh)
    for i = 0, d.maxLivery or 12 do
        inv(N.Livery, veh, i)
        if invI(N.GetLivery, veh) == i then o.liveries[#o.liveries + 1] = i end
    end
    for i = 0, d.maxTint or 12 do
        inv(N.Tint, veh, i)
        if invI(N.GetTint, veh) == i then o.tints[#o.tints + 1] = i end
    end
    for i = 0, 20 do
        if isTrue(invI(N.ExtraExists, veh, i)) then o.extras[#o.extras + 1] = { id = i, on = isTrue(invI(N.ExtraOn, veh, i)) } end
    end
    if lv0 and lv0 >= 0 then inv(N.Livery, veh, lv0) end
    if tn0 and tn0 >= 0 then inv(N.Tint, veh, tn0) end
    o.livery0, o.tint0 = lv0, tn0
    return o
end

RegisterNUICallback('wcOpen', function(d, cb)
    local data = lib.callback.await('ges:wagonCustomData', false, tonumber(d.id))
    if not data then cb(false) return end
    C.wagon = data.wagon
    C.lastLantern, C.lastCargo = (data.custom or {}).lantern, (data.custom or {}).cargo
    GES.preview(data.wagon.model, 'wagon')
    local t = GetGameTimer() + 3000
    while not (GES.PV.ent and DoesEntityExist(GES.PV.ent)) and GetGameTimer() < t do Wait(20) end
    if not GES.PV.ent then cb(false) return end
    Wait(150)
    data.opts = detect(GES.PV.ent, data)
    GES.applyWagonCustom(GES.PV.ent, data.custom)
    cb(data)
end)
RegisterNUICallback('wcTry', function(d, cb)
    cb('ok')
    if not C.wagon then return end
    local c = d.custom or {}
    -- lanterna/carga mudou: recria a carroça da vitrine para tirar a anterior
    if c.lantern ~= C.lastLantern or c.cargo ~= C.lastCargo then
        GES.preview(C.wagon.model, 'wagon', nil, {})
        C.lastLantern, C.lastCargo = c.lantern, c.cargo
    end
    local veh = GES.PV and GES.PV.ent
    if veh and DoesEntityExist(veh) then GES.applyWagonCustom(veh, c) end
end)
RegisterNUICallback('wcSave', function(d, cb)
    if not C.wagon then cb(false) return end
    local r = lib.callback.await('ges:wagonCustomSave', false, GES.stablePoint and GES.stablePoint.id, C.wagon.id, d.custom, d.factory)
    cb(r or false)
    if r then C.wagon = nil GES.previewEnd() end
end)
RegisterNUICallback('wcCancel', function(_, cb)
    C.wagon = nil
    GES.previewEnd()
    cb(lib.callback.await('ges:stable', false, GES.stablePoint and GES.stablePoint.id) or false)
end)
