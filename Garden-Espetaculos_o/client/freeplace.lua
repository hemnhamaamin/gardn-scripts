-- ============================================================================
--  Marcar com prévia · CÂMERA LIVRE + MODELO-FANTASMA (07/12)
--  Mesmo arquivo no Garden-Astros, Garden-Biblioteca e Garden-Espetaculos.
--  Place with preview · FREE CAMERA + GHOST MODEL. Same file in the three resources.
--
--  A câmera solta do boneco: mouse olha · WASD voa · Espaço sobe · Q desce · Shift rápido · Ctrl devagar
--  O modelo de verdade (luneta, Millense, quem passa pela porta) aparece transparente onde a mira cai,
--  sempre em pé (nunca tomba no chão inclinado).
--  Roda gira (15°, com Ctrl 1°) · R sobe / F desce a altura (com Shift mais rápido) · G volta ao chão
--  Clique confirma · Botão direito / Backspace cancela
--
--  O ponto salvo segue o padrão antigo dos scripts: z = chão + 1,0 (altura do corpo de quem marcava).
--  Saved point keeps the old convention: z = ground + 1.0.
-- ============================================================================
local FP = {
    W = 0x8FD015D8, S = 0xD27782E3, A = 0x7065027D, D = 0xB4E465B4, UP = 0xD9D0E1C0, DOWN = 0xDE794E3E,
    FAST = 0x8FFC75D6, SLOW = 0xDB096B85, LOOKX = 0xA987235F, LOOKY = 0xD2047988,
    CLICK = 0x07CE1E61, AIM = 0xF84FA74F, BACK = 0x156F7119, GROUND = 0x760A9C6F, WUP = 0xCC1075A7, WDOWN = 0xFD0F0C2C,
    RAISE = 0xE30CD707, LOWER = 0xCEFD9220,   -- R · F
}
local function fpForward(rot)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    return vector3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
end
local function fpRay(from, to, ignore)
    local h = StartShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 511, ignore or 0, 7)
    local st, hit, pos
    repeat st, hit, pos = GetShapeTestResult(h) if st == 1 then Wait(0) end until st ~= 1
    if hit == 1 or hit == true then return pos end
    return nil
end
local function fpMark(p, s, h, c, a)
    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, p.x, p.y, p.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, s, s, h, c[1], c[2], c[3], a or 200, false, false, 2, false, nil, nil, false)
end
local function fpLoad(m)
    local h = type(m) == 'string' and joaat(m) or m
    if not h or not IsModelInCdimage(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h) and h or nil
end

-- Onde o objeto fica para a base dele encostar no chão (a origem de alguns modelos não é a base).
-- Where to put an object so its base touches the ground.
function GardenPropZ(model, groundZ)
    local h = type(model) == 'string' and joaat(model) or model
    local mn = GetModelDimensions(h)
    return groundZ - ((mn and mn.z) or 0.0)
end

-- o: { en = bool, title = texto, model = nome/hash ou nil, ped = bool, start = {x,y,z,h} ou nil }
-- volta / returns { x, y, z, h } ou nil (cancelado / cancelled)
function GardenFreePlace(o)
    local ped = PlayerPedId()
    local start, startH = GetEntityCoords(ped), GetEntityHeading(ped)
    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    local rot = GetGameplayCamRot(2)
    local pos = GetGameplayCamCoord()
    local heading = startH
    if o.start and o.start.x then                                   -- mover: começa olhando o ponto atual
        heading = (o.start.h or heading) + 0.0
        pos = vector3(o.start.x, o.start.y - 3.0, o.start.z + 1.4)
        rot = vector3(-25.0, 0.0, 0.0)
    end
    SetCamCoord(cam, pos.x, pos.y, pos.z)
    SetCamRot(cam, rot.x, rot.y, rot.z, 2)
    SetCamFov(cam, 60.0)
    RenderScriptCams(true, false, 0, true, true, 0)
    SetEntityVisible(ped, false)
    SetEntityCollision(ped, false, false)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)

    -- fantasma / ghost
    local ghost, gModel
    if o.model then
        gModel = fpLoad(o.model)
        if gModel then
            if o.ped then
                ghost = CreatePed(gModel, pos.x, pos.y, pos.z - 50.0, heading, false, false, false, false)
                Citizen.InvokeNative(0x283978A15512B2FE, ghost, true)    -- roupa aleatória / random outfit
                SetBlockingOfNonTemporaryEvents(ghost, true)
                SetEntityInvincible(ghost, true)
            else
                ghost = CreateObjectNoOffset(gModel, pos.x, pos.y, pos.z - 50.0, false, false, false, false)
            end
            SetEntityCollision(ghost, false, false)
            FreezeEntityPosition(ghost, true)
            SetEntityAlpha(ghost, 175, false)
        end
    end

    local en = o.en
    local keys = {
        { key = en and 'Click' or 'Clique', label = en and 'confirm' or 'confirmar' },
        { key = en and 'Wheel' or 'Roda', label = en and 'rotate (Ctrl: fine)' or 'girar (Ctrl: fino)' },
        { key = 'R / F', label = en and 'raise / lower' or 'subir / descer' },
        { key = 'G', label = en and 'back to the ground' or 'voltar ao chão' },
        { key = 'WASD · Mouse', label = en and 'fly / look' or 'voar / olhar' },
        { key = en and 'Space / Q' or 'Espaço / Q', label = en and 'camera up / down' or 'câmera sobe / desce' },
        { key = en and 'Right click' or 'Botão direito', label = en and 'cancel' or 'cancelar' },
    }
    local off, lastInfo, result = 0.0, '', nil
    local WHITE, GOLD = { 241, 240, 235 }, { 217, 184, 108 }

    while true do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true)   -- falar / push to talk
        local lx, ly = GetDisabledControlNormal(0, FP.LOOKX), GetDisabledControlNormal(0, FP.LOOKY)
        rot = vector3(math.max(-89.0, math.min(89.0, rot.x - ly * 8.0)), 0.0, rot.z - lx * 8.0)
        SetCamRot(cam, rot.x, 0.0, rot.z, 2)
        local f = fpForward(rot)
        local rz = math.rad(rot.z)
        local r = vector3(math.cos(rz), math.sin(rz), 0.0)
        local fast, slow = IsDisabledControlPressed(0, FP.FAST), IsDisabledControlPressed(0, FP.SLOW)
        local sp = fast and 0.8 or (slow and 0.03 or 0.18)
        local mv = vector3(0.0, 0.0, 0.0)
        if IsDisabledControlPressed(0, FP.W) then mv = mv + f end
        if IsDisabledControlPressed(0, FP.S) then mv = mv - f end
        if IsDisabledControlPressed(0, FP.D) then mv = mv + r end
        if IsDisabledControlPressed(0, FP.A) then mv = mv - r end
        if IsDisabledControlPressed(0, FP.UP) then mv = mv + vector3(0.0, 0.0, 1.0) end
        if IsDisabledControlPressed(0, FP.DOWN) then mv = mv - vector3(0.0, 0.0, 1.0) end
        pos = pos + mv * sp
        SetCamCoord(cam, pos.x, pos.y, pos.z)
        SetEntityCoordsNoOffset(ped, pos.x, pos.y, pos.z - 2.0, false, false, false)   -- o mapa carrega em volta

        -- girar e altura / rotate and height
        local step = slow and 1.0 or 15.0
        if IsDisabledControlJustPressed(0, FP.WUP) then heading = (heading + step) % 360.0 end
        if IsDisabledControlJustPressed(0, FP.WDOWN) then heading = (heading - step) % 360.0 end
        local hs = fast and 0.05 or 0.01
        if IsDisabledControlPressed(0, FP.RAISE) then off = math.min(3.0, off + hs) end
        if IsDisabledControlPressed(0, FP.LOWER) then off = math.max(-1.5, off - hs) end
        if IsDisabledControlJustPressed(0, FP.GROUND) then off = 0.0 end

        local hit = fpRay(pos, pos + f * 60.0, ghost or ped)
        DrawRect(0.5, 0.5, 0.004, 0.007, 255, 255, 255, 220)
        local info
        if hit then
            local gz = hit.z + off                                    -- chão do ponto / point floor
            if ghost then
                if o.ped then
                    SetEntityCoordsNoOffset(ghost, hit.x, hit.y, gz + 1.0, false, false, false)
                    SetEntityHeading(ghost, heading)
                else
                    SetEntityCoordsNoOffset(ghost, hit.x, hit.y, GardenPropZ(gModel, gz), false, false, false)
                    SetEntityRotation(ghost, 0.0, 0.0, heading, 2, true)
                end
            end
            -- base e a seta da frente / base and the front arrow
            fpMark(vector3(hit.x, hit.y, gz), ghost and 0.5 or 0.7, 0.03, ghost and WHITE or GOLD, ghost and 120 or 190)
            if not ghost then fpMark(vector3(hit.x, hit.y, gz), 0.12, 1.6, GOLD, 170) end
            local fwd = vector3(-math.sin(math.rad(heading)), math.cos(math.rad(heading)), 0.0)
            for k = 1, 6 do fpMark(vector3(hit.x, hit.y, gz + 0.05) + fwd * (0.15 + k * 0.12), 0.05, 0.05, WHITE, 230) end
            info = ('%s · %d°%s'):format(o.title or '', math.floor(heading % 360), math.abs(off) > 0.004 and (' · %+.2f m'):format(off) or '')
            if IsDisabledControlJustPressed(0, FP.CLICK) then
                result = { x = hit.x, y = hit.y, z = gz + 1.0, h = heading % 360.0 }
                break
            end
        else
            info = (o.title or '') .. ' · ' .. (en and 'aim at the ground' or 'mire no chão')
        end
        if info ~= lastInfo then lastInfo = info TriggerEvent('garden-ui:prompts', 'garden-place', { title = info, items = keys }) end
        if IsDisabledControlJustPressed(0, FP.AIM) or IsDisabledControlJustPressed(0, FP.BACK) then break end
    end

    TriggerEvent('garden-ui:prompts', 'garden-place', nil)
    if ghost and DoesEntityExist(ghost) then DeleteEntity(ghost) end
    if gModel then SetModelAsNoLongerNeeded(gModel) end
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
