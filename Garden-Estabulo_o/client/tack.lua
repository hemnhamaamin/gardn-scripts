-- ============================================================================
--  Garden Estábulo · cliente: CUSTOMIZAR o cavalo (estábulo → Meus cavalos)
--  O cavalo aparece no curral, cada clique prova a peça nele e só no fim paga
--  o que ainda não foi comprado para este cavalo.
-- ============================================================================
GES = GES or {}
local T = { horse = nil }

local function horseOf(id)
    local a = lib.callback.await('ges:stable', false, GES.stablePoint and GES.stablePoint.id)
    for _, h in ipairs(a and a.horses or {}) do if h.id == id then return h end end
end

RegisterNUICallback('tackOpen', function(d, cb)
    local h = horseOf(tonumber(d.id))
    local data = h and lib.callback.await('ges:tackData', false, h.id)
    if not h or not data then cb(false) return end
    T.horse = h
    GES.preview(h.model, 'horse', h.gender, { id = h.id, look = h.look, gender = h.gender, tack = h.tack })
    data.horse = { id = h.id, name = h.name, model = h.model, rarity = h.rarity }
    cb(data)
end)

-- provar: veste o cavalo do curral com a seleção
RegisterNUICallback('tackTry', function(d, cb)
    cb('ok')
    local ped = GES.PV and GES.PV.ent
    if not T.horse or not ped or not DoesEntityExist(ped) then return end
    local h = T.horse
    GES.applyLook(ped, h)
    GES.applyTack(ped, d.tack)
    Citizen.InvokeNative(0x5653AB26C82938CF, ped, 41611, h.gender == 'female' and 1.0 or 0.0)
    Citizen.InvokeNative(0xCC8CA3E88256E58F, ped, false, true, true, true, false)
end)

RegisterNUICallback('tackSave', function(d, cb)
    if not T.horse then cb(false) return end
    local r = lib.callback.await('ges:tackSave', false, GES.stablePoint and GES.stablePoint.id, T.horse.id, d.tack)
    cb(r or false)
    if r then T.horse = nil GES.previewEnd() end
end)

RegisterNUICallback('tackCancel', function(_, cb)
    T.horse = nil
    GES.previewEnd()
    cb(lib.callback.await('ges:stable', false, GES.stablePoint and GES.stablePoint.id) or false)
end)
