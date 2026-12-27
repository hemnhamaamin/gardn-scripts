-- ============================================================================
--  Garden-Jogos · cadastro da mesa no mundo (staff)
--  Câmera livre com uma garrafinha-fantasma na mira, como no modelo 3D:
--   · CENTRO: mire no meio do tampo e clique. Pega o centro, o chão e a altura do tampo de uma vez.
--     Mirando num objeto de mesa, gruda no centro dele (F liga/desliga o grude). Roda gira a frente.
--   · CADEIRAS: clique em cada cadeira (gruda na cadeira de verdade). R acha as cadeiras sozinho.
--     G apaga a mais perto da mira. Botão direito / Backspace termina.
--  A câmera solta do boneco: mouse olha · WASD anda · Espaço sobe · Q desce · Shift rápido · Ctrl devagar
-- ============================================================================
local K = {
    W = 0x8FD015D8, S = 0xD27782E3, A = 0x7065027D, D = 0xB4E465B4, UP = 0xD9D0E1C0, DOWN = 0xDE794E3E,
    FAST = 0x8FFC75D6, SLOW = 0xDB096B85, LOOKX = 0xA987235F, LOOKY = 0xD2047988,
    CLICK = 0x07CE1E61, AIM = 0xF84FA74F, BACK = 0x156F7119, DEL = 0x760A9C6F, WUP = 0xCC1075A7, WDOWN = 0xFD0F0C2C,
    SNAP = 0xCEFD9220, AUTO = 0xE30CD707,   -- F · R
}
local GHOSTS = { 'p_bottlebeer01x', 'p_bottlejd01x', 'p_bottlewine01x', 'p_bottlewhiskey01x', 'p_bottle008x' }

local function camForward(rot)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    return vector3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
end
local function ray(from, to, ignore, flags)
    local h = StartShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, flags or 511, ignore or 0, 7)
    local st, hit, pos, _, ent
    repeat st, hit, pos, _, ent = GetShapeTestResult(h) if st == 1 then Wait(0) end until st ~= 1
    if hit == 1 or hit == true then return pos, ent end
    return nil
end
local function floorUnder(p, ignore)
    local f = ray(p - vector3(0.0, 0.0, 0.03), p - vector3(0.0, 0.0, 3.0), ignore, 1)
    if f then return f.z end
    local ok, gz = GetGroundZFor_3dCoord(p.x, p.y, p.z, false)
    return ok and gz or (p.z - 0.8)
end
local function isObj(e) return e and e ~= 0 and DoesEntityExist(e) and GetEntityType(e) == 3 end
local function dims(e)
    local mn, mx = GetModelDimensions(GetEntityModel(e))
    return mx.x - mn.x, mx.y - mn.y, mx.z - mn.z, mx.z
end
local function mark(p, s, h, c, a)
    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, p.x, p.y, p.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, s, s, h, c[1], c[2], c[3], a or 200, false, false, 2, false, nil, nil, false)
end
local function txt3d(p, s)
    local ok, x, y = GetScreenCoordFromWorldCoord(p.x, p.y, p.z)
    if not ok then return end
    SetTextScale(0.42, 0.42)
    SetTextColor(255, 255, 252, 235)
    SetTextCentre(true)
    SetTextDropshadow(1, 0, 0, 0, 255)
    DisplayText(CreateVarString(10, 'LITERAL_STRING', s), x, y)
end
local function headingTo(from, to)
    local d = to - from
    return (math.deg(math.atan(-d.x, d.y)) + 360.0) % 360.0
end
local GOLD, WHITE, GREEN = { 217, 184, 108 }, { 241, 240, 235 }, { 159, 211, 168 }

-- cadeiras perto do centro (objetos com cara de cadeira: altura de 0,6 a 1,5 m, mais estreitos que 1 m)
function GardenJogosFindChairs(center, ignoreEnt)
    local out = {}
    local ok, pool = pcall(GetGamePool, 'CObject')
    if not ok or type(pool) ~= 'table' then return out end
    for _, e in ipairs(pool) do
        if e ~= ignoreEnt and DoesEntityExist(e) then
            local p = GetEntityCoords(e)
            local d = #(vector3(p.x, p.y, 0.0) - vector3(center.x, center.y, 0.0))
            if d > 0.45 and d < 2.2 and math.abs(p.z - center.z) < 1.2 then
                local w, l, h = dims(e)
                if h > 0.55 and h < 1.6 and w < 1.1 and l < 1.1 and w > 0.3 then
                    out[#out + 1] = { x = p.x, y = p.y, z = floorUnder(p + vector3(0.0, 0.0, 0.3), e), ent = e }
                end
            end
        end
    end
    return out
end

-- o: { mode = 'center' | 'chairs', en = bool, center = {x,y,z,h} (cadeiras), chairs = lista atual, max = número de lugares do jogo }
function GardenJogosPlace(o)
    local ped = PlayerPedId()
    local start, startH = GetEntityCoords(ped), GetEntityHeading(ped)
    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    local rot = GetGameplayCamRot(2)
    local pos = GetGameplayCamCoord()
    if o.mode == 'chairs' and o.center then                      -- começa olhando a mesa de cima
        pos = vector3(o.center.x, o.center.y - 1.6, o.center.z + 2.3)
        rot = vector3(-48.0, 0.0, 0.0)
    end
    SetCamCoord(cam, pos.x, pos.y, pos.z)
    SetCamRot(cam, rot.x, rot.y, rot.z, 2)
    SetCamFov(cam, 60.0)
    RenderScriptCams(true, false, 0, true, true, 0)
    SetEntityVisible(ped, false)
    SetEntityCollision(ped, false, false)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)

    local en = o.en
    local heading = (o.center and o.center.h) or startH
    local snap = true
    local result = nil
    local chairs = {}
    for _, c in ipairs(o.chairs or {}) do chairs[#chairs + 1] = { x = c.x, y = c.y, z = c.z } end

    -- garrafinha-fantasma
    local ghost
    for _, m in ipairs(GHOSTS) do
        local h = joaat(m)
        if IsModelInCdimage(h) then
            RequestModel(h)
            local t = GetGameTimer() + 2000
            while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
            if HasModelLoaded(h) then
                ghost = CreateObjectNoOffset(h, pos.x, pos.y, pos.z, false, false, false, false)
                SetEntityCollision(ghost, false, false)
                SetEntityAlpha(ghost, 170, false)
                FreezeEntityPosition(ghost, true)
                SetModelAsNoLongerNeeded(h)
                break
            end
        end
    end

    local keys
    if o.mode == 'center' then
        keys = {
            { key = en and 'Click' or 'Clique', label = en and 'confirm the table center' or 'confirmar o centro da mesa' },
            { key = 'F', label = en and 'stick to table on/off' or 'grudar na mesa liga/desliga' },
            { key = en and 'Wheel' or 'Roda', label = en and 'table front' or 'frente da mesa' },
            { key = 'WASD · Mouse', label = en and 'fly / look' or 'voar / olhar' },
            { key = en and 'Right click' or 'Botão direito', label = en and 'cancel' or 'cancelar' },
        }
    else
        keys = {
            { key = en and 'Click' or 'Clique', label = en and 'add chair' or 'marcar cadeira' },
            { key = 'R', label = en and 'find chairs automatically' or 'achar as cadeiras sozinho' },
            { key = en and 'Wheel' or 'Roda', label = en and 'arrow points to the dealer chair (blackjack)' or 'setinha aponta a cadeira do crupiê (vinte-e-um)' },
            { key = 'G', label = en and 'remove nearest' or 'apagar a mais perto' },
            { key = 'WASD · Mouse', label = en and 'fly / look' or 'voar / olhar' },
            { key = en and 'Right click' or 'Botão direito', label = en and 'finish' or 'terminar' },
        }
    end
    local lastInfo = ''
    local function addChair(p)
        for _, c in ipairs(chairs) do if #(vector3(c.x, c.y, 0.0) - vector3(p.x, p.y, 0.0)) < 0.35 then return false end end
        if o.max and #chairs >= 8 then return false end
        chairs[#chairs + 1] = { x = p.x, y = p.y, z = p.z }
        return true
    end

    while true do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true)
        local lx, ly = GetDisabledControlNormal(0, K.LOOKX), GetDisabledControlNormal(0, K.LOOKY)
        rot = vector3(math.max(-89.0, math.min(89.0, rot.x - ly * 8.0)), 0.0, rot.z - lx * 8.0)
        SetCamRot(cam, rot.x, 0.0, rot.z, 2)
        local f = camForward(rot)
        local rz = math.rad(rot.z)
        local r = vector3(math.cos(rz), math.sin(rz), 0.0)
        local sp = IsDisabledControlPressed(0, K.FAST) and 0.6 or (IsDisabledControlPressed(0, K.SLOW) and 0.02 or 0.12)
        local mv = vector3(0.0, 0.0, 0.0)
        if IsDisabledControlPressed(0, K.W) then mv = mv + f end
        if IsDisabledControlPressed(0, K.S) then mv = mv - f end
        if IsDisabledControlPressed(0, K.D) then mv = mv + r end
        if IsDisabledControlPressed(0, K.A) then mv = mv - r end
        if IsDisabledControlPressed(0, K.UP) then mv = mv + vector3(0.0, 0.0, 1.0) end
        if IsDisabledControlPressed(0, K.DOWN) then mv = mv - vector3(0.0, 0.0, 1.0) end
        pos = pos + mv * sp
        SetCamCoord(cam, pos.x, pos.y, pos.z)
        SetEntityCoordsNoOffset(ped, pos.x, pos.y, pos.z - 2.0, false, false, false)
        if IsDisabledControlJustPressed(0, K.WUP) then heading = (heading + 7.5) % 360.0 end
        if IsDisabledControlJustPressed(0, K.WDOWN) then heading = (heading - 7.5) % 360.0 end
        if IsDisabledControlJustPressed(0, K.SNAP) then snap = not snap end

        local hit, ent = ray(pos, pos + f * 40.0, ghost or ped)
        DrawRect(0.5, 0.5, 0.004, 0.007, 255, 255, 255, 220)
        local info

        if o.mode == 'center' then
            local c, top, stuck = nil, nil, false
            if hit then
                c = hit
                top = hit.z
                if snap and isObj(ent) then
                    local w, l, h, mz = dims(ent)
                    if w > 0.7 and l > 0.7 and h > 0.5 and h < 1.4 then                       -- tem cara de mesa: gruda no centro dela
                        local ep = GetEntityCoords(ent)
                        c = vector3(ep.x, ep.y, hit.z)
                        top = ep.z + mz
                        stuck = true
                    end
                end
            end
            if c then
                local floorZ = floorUnder(vector3(c.x, c.y, (top or c.z) + 0.02), ghost)
                if ghost then SetEntityCoordsNoOffset(ghost, c.x, c.y, (top or c.z), false, false, false) SetEntityHeading(ghost, heading) end
                -- círculo da mesa e a frente (de onde o crupiê fica no vinte-e-um)
                local rad = o.radius or 1.0
                for k = 0, 23 do
                    local a = math.rad(k * 15)
                    mark(vector3(c.x + math.cos(a) * rad, c.y + math.sin(a) * rad, floorZ + 0.02), 0.06, 0.06, stuck and GREEN or GOLD, 170)
                end
                local fwd = vector3(-math.sin(math.rad(heading)), math.cos(math.rad(heading)), 0.0)
                for k = 1, 5 do local p = vector3(c.x, c.y, (top or c.z) + 0.02) + fwd * (k * 0.1) mark(p, 0.05, 0.05, WHITE, 220) end
                mark(vector3(c.x, c.y, floorZ), 0.12, 0.12, stuck and GREEN or GOLD, 200)
                txt3d(vector3(c.x, c.y, (top or c.z) + 0.35), (stuck and (en and 'Table found · ' or 'Mesa encontrada · ') or '') .. ('%.2f m'):format((top or c.z) - floorZ))
                info = (en and 'Table center' or 'Centro da mesa') .. ' · ' .. math.floor(heading) .. '°' .. (snap and '' or (en and ' · free' or ' · solto'))
                if IsDisabledControlJustPressed(0, K.CLICK) then
                    result = { x = c.x, y = c.y, z = floorZ, h = heading, top = math.floor(((top or c.z) - floorZ) * 1000 + 0.5) / 1000 }
                    break
                end
            else
                info = en and 'Aim at the table top' or 'Mire em cima da mesa'
            end
        else
            local ctr = vector3(o.center.x, o.center.y, o.center.z)
            mark(ctr, 0.12, 0.12, GOLD, 200)
            local fwd = vector3(-math.sin(math.rad(heading)), math.cos(math.rad(heading)), 0.0)
            for k = 1, 6 do mark(ctr + fwd * (k * 0.12) + vector3(0.0, 0.0, 0.85), 0.05, 0.05, WHITE, 220) end
            -- mira: gruda na cadeira de verdade
            local tgt
            if hit then
                tgt = hit
                if isObj(ent) then
                    local w, l, h = dims(ent)
                    if h > 0.55 and h < 1.6 and w < 1.1 and l < 1.1 then
                        local ep = GetEntityCoords(ent)
                        tgt = vector3(ep.x, ep.y, floorUnder(ep + vector3(0.0, 0.0, 0.3), ent))
                    end
                else
                    tgt = vector3(hit.x, hit.y, floorUnder(hit + vector3(0.0, 0.0, 0.3), ghost))
                end
                if ghost then SetEntityCoordsNoOffset(ghost, tgt.x, tgt.y, tgt.z + 0.55, false, false, false) end
                mark(tgt, 0.35, 0.35, WHITE, 120)
            end
            -- cadeiras marcadas, em ordem em volta da mesa, cada uma virada para o centro
            table.sort(chairs, function(a, b)
                local ha = (headingTo(ctr, vector3(a.x, a.y, a.z)) - heading + 360.0) % 360.0
                local hb = (headingTo(ctr, vector3(b.x, b.y, b.z)) - heading + 360.0) % 360.0
                return ha < hb
            end)
            -- vinte-e-um com uma cadeira a mais: a mais perto da setinha da frente é do crupiê
            local dealerI
            if o.dealer and o.max and #chairs > o.max then
                local best = 999
                for i, c in ipairs(chairs) do
                    local diff = math.abs(((headingTo(ctr, vector3(c.x, c.y, c.z)) - heading) + 540.0) % 360.0 - 180.0)
                    if diff < best then best, dealerI = diff, i end
                end
            end
            local num = 0
            for i, c in ipairs(chairs) do
                local p = vector3(c.x, c.y, c.z)
                if i ~= dealerI then num = num + 1 end
                local over = o.max and i ~= dealerI and num > o.max
                mark(p, 0.45, 0.45, over and { 224, 163, 154 } or GREEN, 160)
                local toC = vector3(ctr.x - p.x, ctr.y - p.y, 0.0)
                local L = #toC
                if L > 0.01 then for k = 1, 3 do mark(p + toC / L * (k * 0.12) + vector3(0.0, 0.0, 0.05), 0.04, 0.04, WHITE, 220) end end
                if i == dealerI then
                    mark(p, 0.5, 0.5, WHITE, 200)
                    txt3d(p + vector3(0.0, 0.0, 1.15), en and 'Dealer' or 'Crupiê')
                else
                    txt3d(p + vector3(0.0, 0.0, 1.15), tostring(num) .. (over and (en and ' (extra)' or ' (sobra)') or ''))
                end
            end
            info = (en and 'Chairs: ' or 'Cadeiras: ') .. #chairs .. (o.max and (' / ' .. o.max) or '')
            if tgt and IsDisabledControlJustPressed(0, K.CLICK) then addChair(tgt) end
            if IsDisabledControlJustPressed(0, K.AUTO) then
                for _, c in ipairs(GardenJogosFindChairs(ctr, o.tableEnt)) do addChair(vector3(c.x, c.y, c.z)) end
            end
            if hit and IsDisabledControlJustPressed(0, K.DEL) and #chairs > 0 then
                local bi, bd = nil, 1.2
                for i, c in ipairs(chairs) do local d = #(vector3(c.x, c.y, 0.0) - vector3(hit.x, hit.y, 0.0)) if d < bd then bi, bd = i, d end end
                if bi then table.remove(chairs, bi) end
            end
        end
        if info ~= lastInfo then lastInfo = info TriggerEvent('garden-ui:prompts', 'garden-place', { title = info, items = keys }) end
        if IsDisabledControlJustPressed(0, K.AIM) or IsDisabledControlJustPressed(0, K.BACK) then
            if o.mode == 'chairs' then result = { chairs = chairs, h = heading } end
            break
        end
    end

    TriggerEvent('garden-ui:prompts', 'garden-place', nil)
    if ghost and DoesEntityExist(ghost) then DeleteObject(ghost) end
    RenderScriptCams(false, false, 0, true, true, 0)
    DestroyCam(cam, false)
    SetEntityCoordsNoOffset(ped, start.x, start.y, start.z, false, false, false)
    SetEntityHeading(ped, startH)
    FreezeEntityPosition(ped, false)
    SetEntityCollision(ped, true, true)
    SetEntityVisible(ped, true)
    SetEntityInvincible(ped, false)
    return result
end
