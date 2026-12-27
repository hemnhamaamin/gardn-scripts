-- ============================================================================
--  Garden Rádio · cliente: conserto de antenas e postes (emprego)
--  ALT perto → Consertar (gasta 1 kit). Minijogo: apertar os parafusos e
--  sintonizar a onda. Em serviço (ponto batido no escritório) recebe por isso.
-- ============================================================================
GRD = GRD or {}
local cur = nil

local function nearRepairable()
    local pc = GetEntityCoords(PlayerPedId())
    local best, bd = nil, 999.0
    for _, p in pairs(GRD.Points) do
        if p.type == 'antena' or p.type == 'poste' then
            local reach = GRD.fit(p.type, p.prop).reach or (p.type == 'antena' and 4.0 or 2.5)
            -- 29/11: muitos postes foram marcados no topo do poste do mapa (6 a 9 m acima do chão):
            --   conta a distância no chão e aceita o ponto até 14 m acima (ou 3 m abaixo) de quem está embaixo
            local dz = p.z - pc.z
            local d = #(vector2(pc.x, pc.y) - vector2(p.x, p.y))
            if d < reach + 0.5 and dz > -3.0 and dz < 14.0 and d < bd then best, bd = p, d end
        end
    end
    return best, bd
end

GRD.provide(function()
    local p, d = nearRepairable()
    if not p then return end
    local en = GRD.en()
    local h = p.health or 100
    local title = GRD.pointLabel(p) .. (' · %d%%'):format(h)
    if p.type == 'antena' and h <= 0 then title = title .. (en and ' · OFF THE AIR' or ' · FORA DO AR') end
    local opts
    if h > 100 - Config.Job.MinRepair then
        opts = { { en and 'In good shape' or 'Em bom estado', function() GRD.notify(GRD.T('rep_notneed', h), 'info') end } }
    else
        opts = { { (en and 'Repair' or 'Consertar') .. (GRD.has(Config.Job.Kit) and '' or (en and ' (needs kit)' or ' (precisa de kit)')), function() GRD.repair(p) end } }
    end
    -- staff: tirar o alto-falante deste poste (26/11)
    if GRD.admin and p.type == 'poste' then
        opts[#opts + 1] = { en and 'Remove loudspeaker (staff)' or 'Tirar alto-falante (staff)', function() lib.callback.await('grd:adminDelete', false, p.id) end }
    end
    return d + (h > 100 - Config.Job.MinRepair and 0.5 or 0.0), title, opts
end)

function GRD.repair(p)
    if GRD.busy then return end
    local r = lib.callback.await('grd:repairStart', false, p.id)
    if not r then return end
    GRD.busy = true
    cur = { token = r.token, id = p.id }
    local ped = PlayerPedId()
    local obj = GRD.pointEntity(p.id)
    local tx, ty = p.x, p.y
    if obj and DoesEntityExist(obj) then local c = GetEntityCoords(obj) tx, ty = c.x, c.y end
    TaskTurnPedToFaceCoord(ped, tx, ty, p.z, 800)
    Wait(800)
    TaskStartScenarioInPlace(ped, joaat(Config.Repair.Scenario), -1, true, false, false, false)
    -- Garden: sem minijogo — barra de progresso com tempo (antena demora mais que poste)
    local secs = (Config.Repair.Seconds or {})[r.kind] or 30
    -- 29/11: o conserto dura `secs` (30 s). Nesse tempo os minijogos vêm um atrás do outro: terminou um, aparece o próximo.
    --   Cada um concluído é um acerto e soma bônus no pagamento. Acabou o tempo, está consertado (mesmo sem acerto nenhum).
    --   Errou uma letra, só recomeça aquela sequência. BACKSPACE: com pelo menos 1 acerto termina na hora; sem acerto, cancela.
    local ok, rounds, cancelled = nil, 0, false
    if Config.Repair.Minigame ~= false and GetResourceState('Garden-UI') == 'started' then
        local en = GRD.en()
        local t0 = GetGameTimer()
        local fin = t0 + secs * 1000
        local timedOut, running, failed = false, true, false
        CreateThread(function()                                   -- acabou o tempo: fecha o minijogo que estiver aberto
            while running and GetGameTimer() < fin do Wait(100) end
            if running then timedOut = true pcall(function() exports['Garden-UI']:minigameCancel() end) end
        end)
        local name = tostring(GRD.pointLabel(p) or (en and 'Repair' or 'Conserto'))
        while GetGameTimer() < fin do
            local left = math.max(1, math.ceil((fin - GetGameTimer()) / 1000))
            local okCall, res = pcall(function()
                return exports['Garden-UI']:minigame('keys', { count = (Config.Repair.Bolts or {})[r.kind] or 3, time = left + 10,
                    label = ('%s · %d'):format(name, rounds), icon = 'tower-broadcast',
                    hint = (en and '%d s left · each one done adds a bonus · BACKSPACE finishes' or 'Faltam %d s · cada um concluído soma bônus · BACKSPACE termina'):format(left) })
            end)
            if not okCall then failed = true break end      -- minijogo indisponível: cai na barra de tempo
            if res then
                rounds = rounds + 1
                Wait(150)
            elseif timedOut then
                break
            else
                -- BACKSPACE
                if rounds == 0 then cancelled = true end
                break
            end
        end
        running = false
        if not failed then ok = not cancelled end
        if ok and GetGameTimer() - t0 < 5000 then Wait(5000 - (GetGameTimer() - t0)) end   -- o servidor não aceita conserto em menos de 4 s
    end
    if ok == nil and not cancelled then ok = lib.progressBar({ duration = secs * 1000, label = GRD.pointLabel(p) or 'Conserto', canCancel = true,
        disable = { move = true, car = true, combat = true } }) end
    local c = cur
    cur = nil
    ClearPedTasks(PlayerPedId())
    if c then
        if cancelled then lib.callback.await('grd:repairCancel', false, c.token)        -- desistiu sem acerto: não perde o kit
        else lib.callback.await('grd:repairEnd', false, c.token, ok and true or false, rounds) end
    end
    GRD.busy = false
end

RegisterNUICallback('repairDone', function(d, cb)
    cb('ok')
    GRD.close()
    local c = cur
    cur = nil
    ClearPedTasks(PlayerPedId())
    if c then lib.callback.await('grd:repairEnd', false, c.token, d.ok and true or false) end
    GRD.busy = false
end)
