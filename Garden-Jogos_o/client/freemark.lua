-- ============================================================================
--  Marcar com a mira · CÂMERA LIVRE (04/12) · mesmo arquivo no Garden-Bueiros e no Garden-Vasculhar (Garden-Jogos: o.mark pode devolver 'stop' para sair depois de 1 marca)
--  A câmera solta do boneco e voa: mouse olha · WASD anda · Espaço sobe · Q desce · Shift rápido · Ctrl devagar
--  1 clique marca exatamente no ponto da mira (o ponto branco no centro) · G apaga o mais perto da mira
--  Roda gira a direção (para onde a pessoa fica virada) · botão direito / Backspace sai
--  O boneco fica invisível embaixo da câmera (o mapa carrega em volta) e volta para onde estava ao sair.
-- ============================================================================
local FM = {
    W = 0x8FD015D8, S = 0xD27782E3, A = 0x7065027D, D = 0xB4E465B4, UP = 0xD9D0E1C0, DOWN = 0xDE794E3E,
    FAST = 0x8FFC75D6, SLOW = 0xDB096B85, LOOKX = 0xA987235F, LOOKY = 0xD2047988,
    CLICK = 0x07CE1E61, AIM = 0xF84FA74F, BACK = 0x156F7119, DEL = 0x760A9C6F, WUP = 0xCC1075A7, WDOWN = 0xFD0F0C2C,
}
local function camForward(rot)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    return vector3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
end
local function aimHit(cam, ignore)
    local from = GetCamCoord(cam)
    local to = from + camForward(GetCamRot(cam, 2)) * 80.0
    local h = StartShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 511, ignore, 7)
    local st, hit, pos
    repeat st, hit, pos = GetShapeTestResult(h) if st == 1 then Wait(0) end until st ~= 1
    if hit == 1 or hit == true then return pos end
    return nil
end
-- o: { title = function(n) -> texto, en = bool, color = {r,g,b}, points = function() -> lista {x,y,z,on}, mark = function(pos, h) -> ok, remove = function(pos) }
function GardenFreeMark(o)
    local ped = PlayerPedId()
    local start = GetEntityCoords(ped)
    local startH = GetEntityHeading(ped)
    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    local rot = GetGameplayCamRot(2)
    local pos = GetGameplayCamCoord()
    SetCamCoord(cam, pos.x, pos.y, pos.z)
    SetCamRot(cam, rot.x, rot.y, rot.z, 2)
    SetCamFov(cam, 60.0)
    RenderScriptCams(true, false, 0, true, true, 0)
    SetEntityVisible(ped, false)
    SetEntityCollision(ped, false, false)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    local heading, n, busy, lastInfo, stop = startH, 0, false, '', false
    local en = o.en
    local keys = {
        { key = en and 'Click' or 'Clique', label = en and 'mark' or 'marcar' }, { key = 'G', label = en and 'remove nearest' or 'apagar o mais perto' },
        { key = 'Mouse', label = en and 'look' or 'olhar' }, { key = 'WASD', label = en and 'fly' or 'voar' },
        { key = en and 'Space / Q' or 'Espaço / Q', label = en and 'up / down' or 'subir / descer' }, { key = 'Shift / Ctrl', label = en and 'fast / slow' or 'rápido / devagar' },
        { key = en and 'Wheel' or 'Roda', label = en and 'facing' or 'direção' }, { key = en and 'Right click' or 'Botão direito', label = en and 'exit' or 'sair' },
    }
    while true do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true)   -- push to talk
        -- olhar
        local lx, ly = GetDisabledControlNormal(0, FM.LOOKX), GetDisabledControlNormal(0, FM.LOOKY)
        rot = vector3(math.max(-89.0, math.min(89.0, rot.x - ly * 8.0)), 0.0, rot.z - lx * 8.0)
        SetCamRot(cam, rot.x, 0.0, rot.z, 2)
        -- voar
        local f = camForward(rot)
        local rz = math.rad(rot.z)
        local r = vector3(math.cos(rz), math.sin(rz), 0.0)
        local sp = IsDisabledControlPressed(0, FM.FAST) and 1.2 or (IsDisabledControlPressed(0, FM.SLOW) and 0.06 or 0.35)
        local mv = vector3(0.0, 0.0, 0.0)
        if IsDisabledControlPressed(0, FM.W) then mv = mv + f end
        if IsDisabledControlPressed(0, FM.S) then mv = mv - f end
        if IsDisabledControlPressed(0, FM.D) then mv = mv + r end
        if IsDisabledControlPressed(0, FM.A) then mv = mv - r end
        if IsDisabledControlPressed(0, FM.UP) then mv = mv + vector3(0.0, 0.0, 1.0) end
        if IsDisabledControlPressed(0, FM.DOWN) then mv = mv - vector3(0.0, 0.0, 1.0) end
        pos = pos + mv * sp
        SetCamCoord(cam, pos.x, pos.y, pos.z)
        SetEntityCoordsNoOffset(ped, pos.x, pos.y, pos.z - 2.0, false, false, false)   -- o mapa carrega em volta da câmera
        -- direção (roda)
        if IsDisabledControlJustPressed(0, FM.WUP) then heading = heading + 15.0 end
        if IsDisabledControlJustPressed(0, FM.WDOWN) then heading = heading - 15.0 end
        -- mira: ponto no centro e marcador onde vai marcar
        local hit = aimHit(cam, ped)
        DrawRect(0.5, 0.5, 0.004, 0.007, 255, 255, 255, 220)
        if hit then
            local c = o.color or { 241, 240, 235 }
            Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, hit.x, hit.y, hit.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.35, 0.35, 1.0, c[1], c[2], c[3], 200, false, false, 2, false, nil, nil, false)
        end
        for _, p in ipairs(o.points and o.points() or {}) do
            if #(pos - vector3(p.x, p.y, p.z)) < 90.0 then
                local c = p.color or { 241, 240, 235 }
                Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, p.x, p.y, p.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.6, 0.6, 1.6, c[1], c[2], c[3], p.on and 150 or 60, false, false, 2, false, nil, nil, false)
            end
        end
        local info = ('%s · %d°'):format(o.title(n), math.floor(heading % 360))
        if info ~= lastInfo then lastInfo = info TriggerEvent('garden-ui:prompts', 'garden-place', { title = info, items = keys }) end
        -- 1 clique = marca (o pedido ao servidor roda à parte; a câmera não trava)
        if hit and not busy and IsDisabledControlJustPressed(0, FM.CLICK) then
            busy = true
            local at, hh = hit, heading % 360.0
            CreateThread(function() local r = o.mark(at, hh) if r then n = n + 1 end if r == 'stop' then stop = true end busy = false end)
        end
        if hit and not busy and IsDisabledControlJustPressed(0, FM.DEL) then
            busy = true
            local at = hit
            CreateThread(function() o.remove(at) busy = false end)
        end
        if stop or IsDisabledControlJustPressed(0, FM.AIM) or IsDisabledControlJustPressed(0, FM.BACK) then break end
    end
    TriggerEvent('garden-ui:prompts', 'garden-place', nil)
    RenderScriptCams(false, false, 0, true, true, 0)
    DestroyCam(cam, false)
    SetEntityCoordsNoOffset(ped, start.x, start.y, start.z, false, false, false)
    SetEntityHeading(ped, startH)
    FreezeEntityPosition(ped, false)
    SetEntityCollision(ped, true, true)
    SetEntityVisible(ped, true)
    SetEntityInvincible(ped, false)
    return n
end
