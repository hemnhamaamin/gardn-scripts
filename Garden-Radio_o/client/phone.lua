-- ============================================================================
--  Garden Rádio · cliente: telefones fixos
--  ALT no telefone → Usar (lista telefônica + discador) · Atender · Desligar.
--  Se afastar do telefone (fio) desliga.
-- ============================================================================
GRD = GRD or {}
GRD.call = nil
local Rings = {}   -- [phoneId] = { call, phone, x, y, z, from, number }

RegisterNetEvent('grd:ring', function(r) Rings[r.phone] = r end)
RegisterNetEvent('grd:ringStop', function(callId)
    for pid, r in pairs(Rings) do if r.call == callId then Rings[pid] = nil end end
end)
RegisterNetEvent('grd:callState', function(c)
    GRD.call = c
    SendNUIMessage({ action = 'callhud', call = c, now = GRD.serverTime() })
end)

-- campainha: toca perto do telefone chamado
CreateThread(function()
    local was = false
    while true do
        local pc = GetEntityCoords(PlayerPedId())
        local best = 0
        for _, r in pairs(Rings) do
            local d = #(pc - vector3(r.x, r.y, r.z))
            if d < Config.Phone.RingHear then
                local f = 1.0 - d / Config.Phone.RingHear
                if f > best then best = f end
            end
        end
        local back = GRD.call and GRD.call.state == 'ring' and GRD.call.side == 'a'
        if best > 0 or back or was then
            SendNUIMessage({ action = 'ring', level = best, back = back and true or false })
            was = best > 0 or back
        end
        Wait(was and 250 or 800)
    end
end)

GRD.provide(function()
    local p, d = GRD.nearest('telefone', GRD.fit('telefone').reach or 1.6)
    if not p then return end
    local en = GRD.en()
    local title = (en and 'Telephone · ' or 'Telefone · ') .. GRD.pointLabel(p) .. ((p.number and p.number ~= '') and (' (' .. p.number .. ')') or '')
    if p.exp and p.owner and p.owner == GRD.cid then
        local left = math.max(0, p.exp - GRD.serverTime())
        local dd, hh = math.floor(left / 86400), math.floor((left % 86400) / 3600)
        title = title .. (en and (' · line: %dd %dh') or (' · linha: %dd %dh')):format(dd, hh)
    end
    local c = GRD.call
    if c and c.phone == p.id then
        return d, title, { { c.state == 'ring' and (en and 'Hang up (calling...)' or 'Desligar (chamando...)') or (en and 'Hang up' or 'Desligar'),
            function() lib.callback.await('grd:hangup', false) end } }
    end
    local r = Rings[p.id]
    if r and not c then
        return d, title, { { (en and 'Answer · ' or 'Atender · ') .. (r.from or '?'), function() lib.callback.await('grd:answer', false, p.id) end } }
    end
    if c then return end
    return d, title, { { en and 'Use the telephone' or 'Usar o telefone', function() GRD.openPhone(p.id) end } }
end)

function GRD.openPhone(id)
    local d = lib.callback.await('grd:phone', false, id)
    if not d then return end
    GRD.phoneId = id
    GRD.open('phone', d)
end
RegisterNUICallback('dial', function(d, cb)
    local ok = lib.callback.await('grd:dial', false, GRD.phoneId, tostring(d.number or ''), tonumber(d.coins) or 0)
    cb({ ok = ok })
    if ok then GRD.close() end
end)
RegisterNUICallback('hangup', function(_, cb) lib.callback.await('grd:hangup', false) cb({ ok = true }) end)

-- ---------------------------------------------------------------------------
-- telefone de parede (item): usar o item → mirar numa parede → clique instala
-- ---------------------------------------------------------------------------
local function rotToDir(rot)
    local z, x = math.rad(rot.z), math.rad(rot.x)
    local n = math.abs(math.cos(x))
    return vector3(-math.sin(z) * n, math.cos(z) * n, math.sin(x))
end
local function aimWall(dist)
    local cam = GetGameplayCamCoord()
    local to = cam + rotToDir(GetGameplayCamRot(2)) * (dist or 10.0)
    local ray = StartShapeTestRay(cam.x, cam.y, cam.z, to.x, to.y, to.z, 1 | 16, PlayerPedId(), 0)
    local _, hit, pos, normal = GetShapeTestResult(ray)
    if hit ~= 1 then return nil end
    return pos, normal
end

-- 28/11 · ajuste na mão: o giro e a profundidade ficam guardados enquanto a pessoa não sair do jogo
--   (acertou uma vez, os próximos telefones já saem certos). Padrão em Config.Phone.Place.
local adjYaw, adjDepth = nil, nil
RegisterNetEvent('grd:placePhone', function()
    if GRD.placing or GRD.busy or GRD.uiOpen then return end
    local en = GRD.en()
    local m = GRD.modelFor('telefone')
    if not m or not GRD.loadModel(m) then GRD.notify(en and 'Telephone model not found.' or 'Modelo do telefone não encontrado.', 'error') return end
    if not lib.callback.await('grd:phoneTake', false) then return end
    local mn, mx = GetModelDimensions(m)
    -- caixa do modelo: centro (cx, cy, cz) e meia largura em cada eixo (ex, ey, ez)
    local cx, cy, cz = (mn.x + mx.x) / 2, (mn.y + mx.y) / 2, (mn.z + mx.z) / 2
    local ex, ey, ez = (mx.x - mn.x) / 2, (mx.y - mn.y) / 2, (mx.z - mn.z) / 2
    local ghost = CreateObject(m, GetEntityCoords(PlayerPedId()), false, false, false, false, false)
    SetEntityCollision(ghost, false, false)
    FreezeEntityPosition(ghost, true)
    GRD.placing = true
    local ok, pos, heading, lift = false, nil, 0.0, 0.0
    local PL = Config.Phone.Place or {}
    adjYaw, adjDepth = adjYaw or (PL.Yaw or 0.0), adjDepth or (PL.Depth or 0.0)
    local wallYaw = GetEntityHeading(PlayerPedId())
    local offR, offF = 0.0, 0.0     -- empurrões na mão: para a direita e para o fundo (metros)
    local maxd = Config.Phone.PlaceDist or 4.0
    while GRD.placing do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true) -- voz (push to talk) continua funcionando
        for _, c in ipairs({ 0xA987235F, 0xD2047988, 0x4D8FB4C1, 0xFDA83190 }) do EnableControlAction(0, c, true) end
        local fine = IsDisabledControlPressed(0, 0xDB096B85)                 -- CTRL: ajuste fino (igual ao modo de colocar padrão)
        local stepM, stepD = fine and 0.002 or 0.01, fine and 1.0 or 5.0
        if IsDisabledControlPressed(0, 0x6319DB71) then lift = math.min(lift + stepM, 1.5) end        -- seta cima
        if IsDisabledControlPressed(0, 0x05CA7C52) then lift = math.max(lift - stepM, -1.5) end       -- seta baixo
        -- girar: roda do mouse (um passo por clique da roda) ou setas esquerda/direita (segurando)
        if IsDisabledControlJustPressed(0, 0xCC1075A7) then adjYaw = (adjYaw + stepD) % 360.0 end
        if IsDisabledControlJustPressed(0, 0xFD0F0C2C) then adjYaw = (adjYaw - stepD) % 360.0 end
        -- empurrar o prop na mão, sempre do ponto de vista da câmera (não depende da parede):
        --   setas esquerda/direita = para os lados · Q = traz para você · E = empurra para o fundo
        if IsDisabledControlPressed(0, 0xA65EBAB4) then offR = math.max(offR - stepM, -3.0) end
        if IsDisabledControlPressed(0, 0xDEB34313) then offR = math.min(offR + stepM, 3.0) end
        if IsDisabledControlJustPressed(0, 0xE30CD707) then adjYaw = (adjYaw + 90.0) % 360.0 end      -- R: vira 90 graus
        if IsDisabledControlPressed(0, 0xDE794E3E) then offF = math.max(offF - stepM, -3.0) end       -- Q: traz para você
        if IsDisabledControlPressed(0, 0xCEFD9220) then offF = math.min(offF + stepM, 3.0) end        -- E: empurra para o fundo
        local p, n = aimWall(maxd + 6.0)
        local me = GetEntityCoords(PlayerPedId())
        ok = false
        if p and n then
            local wall = math.abs(n.z) < 0.5
            if wall then wallYaw = math.deg(math.atan(n.x, -n.y)) end      -- parede: de costas para ela; outra superfície: mantém o último giro
            heading = (wallYaw + adjYaw) % 360.0
            -- 28/11: o ponto de origem do modelo não fica no meio dele. Em vez de usar a origem, o CENTRO da caixa do
            -- modelo é que vai para o ponto mirado, encostado na superfície pela espessura que ele tem naquele giro.
            local hr = math.rad(heading)
            local ch, sh = math.cos(hr), math.sin(hr)
            local ox, oy = cx * ch - cy * sh, cx * sh + cy * ch            -- centro da caixa, já girado
            local nx, ny, nz = n.x, n.y, n.z
            local lx, ly = nx * ch + ny * sh, -nx * sh + ny * ch           -- a normal vista pelo modelo
            local thick = math.abs(lx) * ex + math.abs(ly) * ey + math.abs(nz) * ez
            local d = thick + 0.005 + adjDepth
            local cz2 = math.rad(GetGameplayCamRot(2).z)
            local fx, fy = -math.sin(cz2), math.cos(cz2)                   -- frente da câmera (no plano)
            local rx, ry = fy, -fx                                          -- direita da câmera
            pos = vector3(p.x + nx * d - ox + rx * offR + fx * offF, p.y + ny * d - oy + ry * offR + fy * offF, p.z + nz * d - cz + lift)
            ok = #(p - me) <= maxd
            SetEntityCoordsNoOffset(ghost, pos.x, pos.y, pos.z, false, false, false)
            SetEntityHeading(ghost, heading)
        end
        SetEntityAlpha(ghost, ok and 210 or 70, false)
        SendNUIMessage({ action = 'aim', show = true, lock = ok, title = en and 'Wall telephone' or 'Telefone de parede',
            info = ok and ((en and 'Click to install' or 'Clique para instalar') .. (' · %s %d° · %s %.2f · %s %.2f'):format(en and 'turn' or 'giro', math.floor(adjYaw + 0.5) % 360, en and 'side' or 'lado', offR, en and 'depth' or 'fundo', offF))
                or (p and (en and 'Too far: get closer' or 'Longe demais: chegue mais perto') or (en and 'Aim at a wall' or 'Mire numa parede')),
            keys = { { Config.Keys.PlaceLabel, en and 'install' or 'instalar' }, { '↑ ↓', en and 'up/down' or 'subir/descer' }, { en and 'WHEEL' or 'RODA', en and 'turn' or 'girar' }, { '← →', en and 'left/right' or 'esquerda/direita' },
                     { 'R', '90°' }, { 'Q E', en and 'pull/push' or 'puxar/empurrar' }, { 'CTRL', en and 'fine' or 'fino' }, { Config.Keys.CancelLabel, en and 'cancel' or 'cancelar' } } })
        if ok and IsDisabledControlJustPressed(0, Config.Keys.Place) then break end
        if IsDisabledControlJustPressed(0, Config.Keys.Cancel) then ok = false GRD.placing = false end
    end
    DeleteObject(ghost)
    SendNUIMessage({ action = 'aim', show = false })
    if not ok or not GRD.placing then
        GRD.placing = false
        lib.callback.await('grd:phoneCancel', false)
        return
    end
    GRD.placing = false
    local opts = {}
    for _, c in ipairs(Config.Phone.Categories) do opts[#opts + 1] = { value = c.id, label = GRD_L(c.label, GRD.lang()) } end
    local r = lib.inputDialog(en and 'Wall telephone' or 'Telefone de parede', {
        { type = 'input', label = en and 'Name in the phone book' or 'Nome na lista telefônica', placeholder = en and 'e.g. Smith House' or 'ex.: Casa dos Smith', max = 60 },
        { type = 'select', label = en and 'Category' or 'Categoria', options = opts, default = 'casa' },
        { type = 'input', label = en and 'Address (optional)' or 'Endereço (opcional)', max = 60 },
        { type = 'checkbox', label = en and 'Show in the phone book' or 'Aparecer na lista telefônica', checked = true },
    })
    if not r then lib.callback.await('grd:phoneCancel', false) return end
    TaskStartScenarioInPlace(PlayerPedId(), joaat('WORLD_HUMAN_CROUCH_INSPECT'), 1500, true, false, false, false)
    Wait(1500)
    ClearPedTasks(PlayerPedId())
    lib.callback.await('grd:phoneInstall', false, { x = pos.x, y = pos.y, z = pos.z, h = heading % 360.0, label = r[1] or '', cat = r[2] or 'casa', addr = r[3] or '', listed = r[4] ~= false })
end)
