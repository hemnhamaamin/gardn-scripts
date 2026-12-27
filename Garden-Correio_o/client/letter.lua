-- ============================================================================
--  Garden Correio · ler cartas e telegramas (item na bolsa)
-- ============================================================================
GCC = GCC or {}

local READ_SCENARIO = 'WORLD_PLAYER_INSPECT_LETTER_45CM_PAPER_W15_1_H24_FOLDVERTICAL_P_CS_LETTER03X'

RegisterNetEvent('gco:useLetter', function(lid, slot)
    if GCC.uiOpen or not lid then return end
    local d = lib.callback.await('gco:read', false, lid)
    if not d then return end
    d.slot = slot
    d.myCode = GCC.code
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) and not IsPedOnMount(ped) then
        TaskStartScenarioInPlace(ped, joaat(READ_SCENARIO), -1, true, false, false, false)
    end
    GCC.open('read', d)
    GCC.onClose = function() ClearPedTasks(PlayerPedId()) end
end)

-- papel de anúncio: em branco = escrever; escrito = ler
RegisterNetEvent('gco:useNotice', function(slot, info)
    if GCC.uiOpen then return end
    info = info or {}
    local ped = PlayerPedId()
    if info.title then
        GCC.open('notice', { mode = 'read', title = info.title, body = info.body, name = info.name, code = info.code })
        return
    end
    if not IsPedInAnyVehicle(ped, false) and not IsPedOnMount(ped) then
        TaskStartScenarioInPlace(ped, joaat('WORLD_HUMAN_WRITE_NOTEBOOK'), -1, true, false, false, false)
    end
    GCC.open('notice', { mode = 'write', slot = slot, limits = Config.Limits, code = GCC.code })
    GCC.onClose = function() ClearPedTasks(PlayerPedId()) end
end)
RegisterNUICallback('noticeWrite', function(d, cb)
    local ok = lib.callback.await('gco:noticeWrite', false, d)
    cb({ ok = ok })
    if ok then GCC.close() end
end)

RegisterNUICallback('tear', function(d, cb)
    local ok = lib.callback.await('gco:tear', false, d.slot)
    cb({ ok = ok })
    if ok then GCC.close() end
end)

-- responder: ao lado do correio abre o balcão já na aba Escrever; longe dele, com pombo, abre o pombo
RegisterNUICallback('reply', function(d, cb)
    cb('ok')
    local pc = GetEntityCoords(PlayerPedId())
    local best, bd = nil, 999.0
    for _, p in pairs(GCC.Points) do
        if p.type == 'letters' or p.type == 'mailbox' then
            local dd = #(pc - vector3(p.x, p.y, p.z))
            if dd < bd then best, bd = p, dd end
        end
    end
    GCC.close()
    Wait(150)
    if Config.CounterWrite and best and bd < 6.0 then
        local data = lib.callback.await('gco:counter', false, best.id)
        if data then
            GCC.point = best.id
            data.tab = 'write'
            data.replyTo = d.code
            data.replySubject = d.subject
            GCC.open('counter', data)
        end
    elseif GCC.openPigeon then
        GCC.openPigeon(d.code, d.subject)
    end
end)

