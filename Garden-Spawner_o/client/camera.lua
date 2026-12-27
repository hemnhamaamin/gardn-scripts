-- ============================================================================
--  Garden Spawner · câmera livre (voar, olhar, orbitar, arrastar)
-- ============================================================================
local U, S = GS.U, GS.S
local C = {}
GS.C = C

function C.basis()
    return U.eulerToBasis(S.camPitch, 0.0, S.camYaw)
end

function C.create()
    local p = GetGameplayCamCoord()
    local r = GetGameplayCamRot(2)
    S.camPos = vector3(p.x, p.y, p.z)
    S.camPitch = U.clamp(r.x, -89.0, 89.0)
    S.camYaw = r.z
    S.fov = S.fov or Config.Camera.Fov
    S.keys = {}
    S.cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    C.apply()
    SetCamActive(S.cam, true)
    RenderScriptCams(true, true, 400, true, true)
end

function C.destroy()
    if S.cam then
        RenderScriptCams(false, true, 400, true, true)
        SetCamActive(S.cam, false)
        DestroyCam(S.cam, true)
        S.cam = nil
    end
    S.keys = {}
    ClearFocus()
end

function C.apply()
    if not S.cam then return end
    SetCamCoord(S.cam, S.camPos.x, S.camPos.y, S.camPos.z)
    SetCamRot(S.cam, S.camPitch, 0.0, S.camYaw, 2)
    SetCamFov(S.cam, S.fov + 0.0)
    SetFocusPosAndVel(S.camPos.x, S.camPos.y, S.camPos.z, 0.0, 0.0, 0.0)
end

function C.speed()
    local list = Config.Camera.Speeds
    return list[U.clamp(S.speedIndex, 1, #list)] or 5.0
end

function C.update(dt)
    local k = S.keys
    local right, fwd = C.basis()
    local move = vector3(0.0, 0.0, 0.0)
    if k.W then move = move + fwd end
    if k.S then move = move - fwd end
    if k.D then move = move + right end
    if k.A then move = move - right end
    if k.E or k.Space then move = move + vector3(0.0, 0.0, 1.0) end
    if k.Q then move = move - vector3(0.0, 0.0, 1.0) end
    if move.x ~= 0.0 or move.y ~= 0.0 or move.z ~= 0.0 then
        local sp = C.speed()
        if k.Shift then sp = sp * Config.Camera.FastMultiplier end
        if k.Ctrl then sp = sp * Config.Camera.SlowMultiplier end
        S.camPos = S.camPos + U.norm(move) * (sp * dt)
    end
    if Config.Camera.MaxDistanceFromPlayer and Config.Camera.MaxDistanceFromPlayer > 0 then
        local me = GetEntityCoords(PlayerPedId())
        local d = S.camPos - me
        local dist = #d
        if dist > Config.Camera.MaxDistanceFromPlayer then
            S.camPos = me + d / dist * Config.Camera.MaxDistanceFromPlayer
        end
    end
    C.apply()
end

function C.look(dx, dy)
    local s = (S.sensitivity or Config.Camera.Sensitivity)
    S.camYaw = S.camYaw - dx * s
    S.camPitch = U.clamp(S.camPitch - dy * s, -89.0, 89.0)
    C.apply()
end

-- Centro para orbitar: seleção > ponto embaixo do mouse > 10 m à frente
function C.pickCenter()
    local piv = GS.selectionPivot and GS.selectionPivot('median')
    if piv then return piv end
    if S.hit.ok then return S.hit.pos end
    local _, fwd = C.basis()
    return S.camPos + fwd * 10.0
end

function C.orbitStart()
    S.orbitCenter = C.pickCenter()
end

function C.orbit(dx, dy)
    local c = S.orbitCenter or C.pickCenter()
    S.orbitCenter = c
    local off = S.camPos - c
    local dist = #off
    if dist < 0.05 then return end
    local s = (S.sensitivity or Config.Camera.Sensitivity)
    local dyaw = -dx * s
    local pitch = U.clamp(S.camPitch - dy * s, -89.0, 89.0)
    local dpitch = pitch - S.camPitch
    -- gira o "conjunto" câmera+distância em volta do centro, sem dar pulo
    off = U.rotateAxis(off, vector3(0.0, 0.0, 1.0), dyaw)
    local right = U.eulerToBasis(S.camPitch, 0.0, S.camYaw + dyaw)
    off = U.rotateAxis(off, right, dpitch)
    S.camPos = c + off
    S.camYaw, S.camPitch = S.camYaw + dyaw, pitch
    C.apply()
end

function C.pan(dx, dy)
    local right, _, up = C.basis()
    local ref = S.orbitCenter or (S.hit.ok and S.hit.pos) or (S.camPos + select(2, C.basis()) * 10.0)
    local dist = math.max(1.0, #(ref - S.camPos))
    local f = dist * math.tan(math.rad(S.fov) * 0.5) * 2.0 / 900.0
    S.camPos = S.camPos - right * (dx * f) + up * (dy * f)
    C.apply()
end

function C.dolly(steps)
    local _, fwd = C.basis()
    local dist = S.hit.ok and #(S.hit.pos - S.camPos) or 10.0
    local amount = math.max(0.3, dist * 0.12) * steps
    if steps > 0 and S.hit.ok then amount = math.min(amount, math.max(0.0, dist - 0.5)) end
    S.camPos = S.camPos + fwd * amount
    C.apply()
end

function C.speedStep(d)
    S.speedIndex = U.clamp(S.speedIndex + d, 1, #Config.Camera.Speeds)
end

function C.lookAt(target, dist)
    local _, fwd = C.basis()
    S.camPos = target - fwd * (dist or 6.0)
    C.apply()
end

function C.frameSelection()
    local piv, radius = GS.selectionPivot('bounds')
    if not piv then return false end
    C.lookAt(piv, math.max(2.5, (radius or 1.0) * 2.6))
    return true
end

function C.gotoPos(pos)
    C.lookAt(pos, 6.0)
end
