-- ============================================================================
--  Garden Foto · cliente (câmera) / client (camera)
--   Livre ou orbitar, suavidade, FOV/zoom, inclinação, tremor de mão, limite de distância,
--   não atravessa o chão, enquadramentos rápidos e pontos de câmera salvos.
--   Free or orbit, smoothing, FOV/zoom, roll, hand shake, distance limit, ground clamp,
--   quick framings and saved camera spots.
-- ============================================================================
local K = Config.Keys
local CK = {
    fwd = 0x8FD015D8, back = 0xD27782E3, left = 0x7065027D, right = 0xB4E465B4,
    fast = 0x8FFC75D6, slow = 0xDB096B85, lookLR = 0xA987235F, lookUD = 0xD2047988,
    wheelUp = 0xCC1075A7, wheelDown = 0xFD0F0C2C, attack = 0x07CE1E61,
    ptt = 0x4BC9DABB, chat = 0x9720FCEE,
}
local CAM = { cam = nil }
GFO.cam = CAM

local function rotToDir(pitch, yaw)
    local rx, rz = math.rad(pitch), math.rad(yaw)
    local c = math.abs(math.cos(rx))
    return vector3(-math.sin(rz) * c, math.cos(rz) * c, math.sin(rx))
end
local function dirToRot(d)
    local len = #d
    if len < 0.0001 then return 0.0, 0.0 end
    d = d / len
    return math.deg(math.asin(d.z)), math.deg(math.atan(-d.x, d.y))
end
local function wrap(a) a = a % 360.0 if a > 180.0 then a = a - 360.0 end return a end
local function lerp(a, b, t) return a + (b - a) * t end
local function lerpAng(a, b, t) return a + wrap(b - a) * t end
local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
GFO.rotToDir, GFO.dirToRot = rotToDir, dirToRot

-- FOV ↔ lente (sensor full-frame, FOV vertical) / FOV ↔ lens mm
function GFO.fovToMm(fov) return 12.0 / math.tan(math.rad(fov) / 2.0) end
function GFO.mmToFov(mm) return math.deg(2.0 * math.atan(12.0 / mm)) end

local function pedHead()
    local ped = PlayerPedId()
    local ok, b = pcall(GetPedBoneIndex, ped, 21030) -- SKEL_Head
    if ok and b and b ~= -1 then
        local p = GetWorldPositionOfEntityBone(ped, b)
        if p and #p > 1.0 then return p end
    end
    return GetEntityCoords(ped) + vector3(0.0, 0.0, 0.62)
end
GFO.pedHead = pedHead

local function maxDist()
    if GFO.staff then
        local d = tonumber(Config.StaffDistance) or 0
        return d > 0 and d or nil
    end
    local d = tonumber(Config.MaxDistance) or 0
    return d > 0 and d or nil
end

-- abre a câmera onde está a câmera do jogo / open at the gameplay cam
GFO.on_('open', function()
    local pos, rot = GetGameplayCamCoord(), GetGameplayCamRot(2)
    CAM.pos, CAM.tpos = pos, pos
    CAM.pitch, CAM.yaw = rot.x, rot.z
    CAM.tpitch, CAM.tyaw = rot.x, rot.z
    CAM.fov, CAM.roll = GFO.st.fov, 0.0
    GFO.st.roll = 0.0
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local d = pos - c
    CAM.oyaw = wrap(math.deg(math.atan(-d.x, d.y)) + 180.0)
    CAM.opitch = -12.0
    CAM.odist = clamp(#d, 1.2, 12.0)
    CAM.oh = 0.0
    CAM.cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', pos.x, pos.y, pos.z, rot.x, 0.0, rot.z, CAM.fov, false, 0)
    SetCamActive(CAM.cam, true)
    RenderScriptCams(true, true, 350, true, true, 0)
    CAM.far = false
    CAM.warned = 0
    CAM.hud = 0
end)
GFO.on_('close', function()
    if CAM.cam then
        RenderScriptCams(false, true, 350, true, true, 0)
        SetCamActive(CAM.cam, false)
        DestroyCam(CAM.cam, false)
        CAM.cam = nil
    end
    if CAM.far then ClearFocus() CAM.far = false end
end)
GFO.on_('set', function(k, v)
    if k == 'fov' then CAM.tfov = clamp(v, Config.Camera.FovMin, Config.Camera.FovMax)
    elseif k == 'roll' then CAM.troll = v
    elseif k == 'mode' then GFO.switchMode(v, true)
    elseif k == 'shake' and CAM.cam then
        if v > 0.01 then pcall(ShakeCam, CAM.cam, 'HAND_SHAKE', v * 2.0) else pcall(StopCamShaking, CAM.cam, true) end
    elseif k == 'mblur' and CAM.cam then pcall(Citizen.InvokeNative, 0x45FD891364181F9E, CAM.cam, v + 0.0)
    end
end)

-- livre ↔ orbitar / free ↔ orbit
function GFO.switchMode(m, silent)
    if m ~= 'orbit' then m = 'free' end
    if m == 'orbit' and CAM.pos then
        local head = GetEntityCoords(PlayerPedId()) + vector3(0.0, 0.0, 0.55)
        local d = CAM.pos - head
        CAM.odist = clamp(#d, 0.8, 30.0)
        local p, y = dirToRot(head - CAM.pos)
        CAM.opitch, CAM.oyaw = clamp(p, -85.0, 85.0), y
        CAM.oh = 0.0
    elseif CAM.pos then
        CAM.tpos = CAM.pos
        CAM.tpitch, CAM.tyaw = CAM.pitch, CAM.yaw
    end
    GFO.st.mode = m
    if not silent then GFO.nui('st', { k = 'mode', v = m }) end
end

-- enquadramentos rápidos / quick framings
local FRAMES = {
    front = { 0.0, 2.6, 0.55, 0.0, 0.5 },      -- ox, oy, oz(alt da câm), alvo z
    face  = { 0.0, 1.1, 0.7, 0.0, 0.65 },
    side  = { 2.6, 0.0, 0.5, 0.0, 0.45 },
    back  = { 0.0, -2.8, 0.6, 0.0, 0.5 },
    low   = { 0.6, 2.2, -0.75, 0.0, 0.55 },     -- herói / hero (de baixo)
    high  = { 0.0, 3.2, 2.8, 0.0, 0.2 },
    drone = { 0.0, 0.6, 9.0, 0.0, 0.0 },
    wide  = { 1.5, 7.5, 0.9, 0.0, 0.3 },
}
function GFO.frame(id)
    local f = FRAMES[id]
    if not f or not CAM.cam then return end
    local ped = PlayerPedId()
    local p = GetOffsetFromEntityInWorldCoords(ped, f[1], f[2], f[3])
    local t = GetOffsetFromEntityInWorldCoords(ped, f[4], 0.0, f[5])
    local pitch, yaw = dirToRot(t - p)
    GFO.switchMode('free')
    CAM.tpos, CAM.tpitch, CAM.tyaw = p, pitch, yaw
    if id == 'face' then GFO.set('fov', GFO.mmToFov(85)) end
    if id == 'wide' then GFO.set('fov', GFO.mmToFov(24)) end
end

-- pontos de câmera / camera spots
function GFO.spotSave(name)
    if not CAM.pos then return end
    local list = GFO.kget('gfo:spots', {})
    while #list >= 16 do table.remove(list, 1) end
    list[#list + 1] = {
        name = tostring(name or ''):sub(1, 30),
        x = CAM.tpos.x, y = CAM.tpos.y, z = CAM.tpos.z, p = CAM.tpitch, w = CAM.tyaw, r = GFO.st.roll, f = GFO.st.fov,
    }
    GFO.kput('gfo:spots', list)
    return list
end
function GFO.spotGo(i)
    local s = GFO.kget('gfo:spots', {})[i]
    if not s then return false end
    local p = vector3(s.x, s.y, s.z)
    local md = maxDist()
    if md and #(p - GetEntityCoords(PlayerPedId())) > md then GFO.notify(GFO.T('too_far'), 'error') return false end
    GFO.switchMode('free')
    CAM.tpos, CAM.tpitch, CAM.tyaw = p, s.p, s.w
    GFO.set('roll', s.r or 0.0)
    GFO.set('fov', s.f or GFO.st.fov)
    return true
end
function GFO.spotDel(i)
    local list = GFO.kget('gfo:spots', {})
    table.remove(list, i)
    GFO.kput('gfo:spots', list)
    return list
end

-- câmera para os outros módulos / camera for other modules
function GFO.camPos() return CAM.pos, CAM.pitch, CAM.yaw end

-- câmera solta com o painel aberto (igual ao Spawner): a tela manda teclas, arrasto e roda
-- loose camera with the panel open (like the Spawner): the window sends keys, drag and wheel
local NK = {}
GFO.ui.navKey = function(d) NK[tostring(d.k or '')] = d.down == true end
GFO.ui.navOff = function() NK = {} end
GFO.ui.navLook = function(d)
    CAM.ldx = (CAM.ldx or 0.0) + (tonumber(d.dx) or 0.0)
    CAM.ldy = (CAM.ldy or 0.0) + (tonumber(d.dy) or 0.0)
end
GFO.ui.navZoom = function(d)
    local tf = CAM.tfov or GFO.st.fov
    tf = (tonumber(d.d) or 0) > 0 and tf * 1.12 or tf / 1.12
    tf = clamp(tf, Config.Camera.FovMin, Config.Camera.FovMax)
    CAM.tfov, GFO.st.fov = tf, tf
end
GFO.on_('close', function() NK = {} end)

-- teclas de atalho / hotkeys
local BAR_CYCLE = { 'off', '2.39', '2.76', '1.85', '4:3', '1:1', '4:5', '9:16' }
local GRID_CYCLE = { 'none', 'thirds', 'phi', 'grid', 'diag', 'center' }
local function jp(h) return IsDisabledControlJustPressed(0, h) end
local function pr(h) return IsDisabledControlPressed(0, h) end
local function cycle(list, cur, dir)
    local idx = 1
    for i, v in ipairs(list) do if v == cur then idx = i break end end
    idx = ((idx - 1 + (dir or 1)) % #list) + 1
    return list[idx]
end

local function hotkeys()
    if jp(K.exit) then GFO.close() return true end
    if jp(K.panel) then GFO.setEdit(true) return true end
    if jp(K.hide) then GFO.setClean(not GFO.clean) end
    if jp(K.shot) or jp(CK.attack) then GFO.shoot() end
    if jp(K.mode) then GFO.switchMode(GFO.st.mode == 'orbit' and 'free' or 'orbit') end
    if jp(K.reset) then GFO.set('roll', 0.0) end
    if jp(K.bars) then GFO.set('bars', cycle(BAR_CYCLE, GFO.st.bars, 1)) end
    if jp(K.guides) then GFO.nui('key', { k = 'guides' }) end
    if jp(K.fltNext) or jp(K.fltPrev) then
        local ids = {}
        for _, f in ipairs(Config.Filters) do ids[#ids + 1] = f.id end
        GFO.set('filter', cycle(ids, GFO.st.filter, jp(K.fltNext) and 1 or -1))
    end
    if jp(K.spdUp) then GFO.set('speed', clamp(GFO.st.speed * 1.5, 0.2, 40.0)) end
    if jp(K.spdDown) then GFO.set('speed', clamp(GFO.st.speed / 1.5, 0.2, 40.0)) end
    return false
end
GFO.cycles = { bars = BAR_CYCLE, grid = GRID_CYCLE }

-- laço da câmera / camera loop
CreateThread(function()
    while true do
        if not GFO.on or not CAM.cam then
            Wait(250)
        else
            Wait(0)
            local dt = math.min(GetFrameTime(), 0.1)
            local st = GFO.st
            local ped = PlayerPedId()
            local pedPos = GetEntityCoords(ped)

            DisableAllControlActions(0)
            EnableControlAction(0, CK.ptt, true)
            EnableControlAction(0, CK.chat, true)
            Citizen.InvokeNative(0x36CDD81627A6FCD2)      -- HIDE_HUD_AND_RADAR_THIS_FRAME
            Citizen.InvokeNative(0xF1622CE88A1946FB)      -- _UI_PROMPT_DISABLE_PROMPTS_THIS_FRAME

            local input = not GFO.edit and not GFO.shooting
            if input and hotkeys() then goto continue end

            do
                -- painel aberto: as teclas e o mouse vêm da tela / panel open: keys and mouse come from the window
                local nav = input or (GFO.edit and not GFO.shooting)
                local function hold(name, hash) if input then return pr(hash) end return NK[name] == true end
                local fovNow = CAM.fov or st.fov
                local fscale = clamp(fovNow / 50.0, 0.12, 1.4)
                local look = (st.sens or 7.0) * fscale
                local lx, ly = 0.0, 0.0
                if input then
                    lx = GetDisabledControlNormal(0, CK.lookLR) * look
                    ly = GetDisabledControlNormal(0, CK.lookUD) * look
                    CAM.ldx, CAM.ldy = 0.0, 0.0
                elseif nav then
                    local px = 0.02 * (st.sens or 7.0) * fscale   -- graus por pixel / degrees per pixel
                    lx, ly = (CAM.ldx or 0.0) * px, (CAM.ldy or 0.0) * px
                    CAM.ldx, CAM.ldy = 0.0, 0.0
                end
                local spd = st.speed
                if nav then
                    if hold('shift', CK.fast) then spd = spd * Config.Camera.Fast end
                    if hold('control', CK.slow) then spd = spd * Config.Camera.Slow end
                    if input then
                        -- zoom na roda / wheel zoom
                        local tf = CAM.tfov or st.fov
                        if jp(CK.wheelUp) then tf = tf / 1.12 end
                        if jp(CK.wheelDown) then tf = tf * 1.12 end
                        tf = clamp(tf, Config.Camera.FovMin, Config.Camera.FovMax)
                        if tf ~= (CAM.tfov or st.fov) then CAM.tfov = tf st.fov = tf end
                    end
                    -- inclinação / roll
                    local rs = (Config.Camera.RollStep or 25.0) * dt
                    if hold('z', K.rollL) then st.roll = clamp(st.roll - rs, -90.0, 90.0) CAM.troll = st.roll end
                    if hold('c', K.rollR) then st.roll = clamp(st.roll + rs, -90.0, 90.0) CAM.troll = st.roll end
                end

                if st.mode == 'orbit' then
                    if nav then
                        CAM.oyaw = wrap(CAM.oyaw - lx)
                        CAM.opitch = clamp(CAM.opitch - ly, -85.0, 85.0)
                        local s = spd * dt
                        if hold('w', CK.fwd) then CAM.odist = clamp(CAM.odist - s, 0.6, maxDist() or 2000.0) end
                        if hold('s', CK.back) then CAM.odist = clamp(CAM.odist + s, 0.6, maxDist() or 2000.0) end
                        if hold('a', CK.left) then CAM.oyaw = wrap(CAM.oyaw - 40.0 * dt * clamp(spd / 4.0, 0.25, 3.0)) end
                        if hold('d', CK.right) then CAM.oyaw = wrap(CAM.oyaw + 40.0 * dt * clamp(spd / 4.0, 0.25, 3.0)) end
                        if hold('e', K.up) or hold(' ', K.up) then CAM.oh = clamp(CAM.oh + s * 0.5, -1.5, 3.0) end
                        if hold('q', K.down) then CAM.oh = clamp(CAM.oh - s * 0.5, -1.5, 3.0) end
                    end
                    local target = pedPos + vector3(0.0, 0.0, 0.55 + CAM.oh)
                    local dir = rotToDir(CAM.opitch, CAM.oyaw)
                    CAM.tpos = target - dir * CAM.odist
                    CAM.tpitch, CAM.tyaw = CAM.opitch, CAM.oyaw
                else
                    if nav then
                        CAM.tyaw = wrap(CAM.tyaw - lx)
                        CAM.tpitch = clamp(CAM.tpitch - ly, -89.0, 89.0)
                        local fwd = rotToDir(CAM.tpitch, CAM.tyaw)
                        local yr = math.rad(CAM.tyaw)
                        local right = vector3(math.cos(yr), math.sin(yr), 0.0)
                        local mv = vector3(0.0, 0.0, 0.0)
                        if hold('w', CK.fwd) then mv = mv + fwd end
                        if hold('s', CK.back) then mv = mv - fwd end
                        if hold('d', CK.right) then mv = mv + right end
                        if hold('a', CK.left) then mv = mv - right end
                        if hold('e', K.up) or (not input and NK[' ']) then mv = mv + vector3(0.0, 0.0, 1.0) end
                        if hold('q', K.down) then mv = mv - vector3(0.0, 0.0, 1.0) end
                        if #mv > 0.001 then CAM.tpos = CAM.tpos + (mv / #mv) * spd * dt end
                    end
                    if st.lookMe then
                        local p, y = dirToRot(pedHead() - CAM.tpos)
                        CAM.tpitch, CAM.tyaw = p, y
                    end
                end

                -- limite de distância / distance limit
                local md = maxDist()
                if md then
                    local d = CAM.tpos - pedPos
                    if #d > md then
                        CAM.tpos = pedPos + d / #d * md
                        if GetGameTimer() > CAM.warned then CAM.warned = GetGameTimer() + 4000 GFO.nui('warn', { k = 'far' }) end
                    end
                end
                -- não atravessa o chão / ground clamp
                if Config.Collision then
                    local ok, gz = GetGroundZFor_3dCoord(CAM.tpos.x, CAM.tpos.y, CAM.tpos.z + 0.3, false)
                    if ok and gz and gz ~= 0.0 and CAM.tpos.z < gz + 0.12 and CAM.tpos.z > gz - 3.0 then
                        CAM.tpos = vector3(CAM.tpos.x, CAM.tpos.y, gz + 0.12)
                    end
                end

                -- suavidade / smoothing
                local sm = clamp(st.smooth or 0.0, 0.0, 0.97)
                local t = sm <= 0.001 and 1.0 or (1.0 - sm ^ (dt * 20.0))
                CAM.pos = sm <= 0.001 and CAM.tpos or (CAM.pos + (CAM.tpos - CAM.pos) * t)
                CAM.pitch = lerpAng(CAM.pitch, CAM.tpitch, t)
                CAM.yaw = lerpAng(CAM.yaw, CAM.tyaw, t)
                CAM.roll = lerp(CAM.roll or 0.0, st.roll or 0.0, math.min(1.0, t * 1.5))
                CAM.fov = lerp(CAM.fov or st.fov, CAM.tfov or st.fov, math.min(1.0, t * 1.2 + 0.05))

                SetCamCoord(CAM.cam, CAM.pos.x, CAM.pos.y, CAM.pos.z)
                SetCamRot(CAM.cam, CAM.pitch, CAM.roll, CAM.yaw, 2)
                SetCamFov(CAM.cam, CAM.fov)

                -- carrega o mundo onde a câmera está / stream the world around the camera
                if #(CAM.pos - pedPos) > 40.0 then
                    Citizen.InvokeNative(0x25F6EF88664540E2, CAM.pos.x, CAM.pos.y, CAM.pos.z, 0.0, 0.0, 0.0)
                    CAM.far = true
                elseif CAM.far then ClearFocus() CAM.far = false end

                -- informações para a tela (10x por segundo) / HUD info
                if GetGameTimer() > CAM.hud then
                    CAM.hud = GetGameTimer() + 100
                    GFO.nui('cam', {
                        fov = CAM.fov, mm = GFO.fovToMm(CAM.fov), roll = CAM.roll, pitch = CAM.pitch, yaw = CAM.yaw,
                        speed = st.speed, mode = st.mode, dist = #(CAM.pos - pedPos), alt = CAM.pos.z,
                        focus = GFO.focusDist and GFO.focusDist() or nil, max = md,
                    })
                end
            end
            ::continue::
        end
    end
end)
