---------------------------------------------------------------------------
-- Garden Fauna · cliente · binóculo (observar) e câmera (registrar)
---------------------------------------------------------------------------
local BINOC, CAMERA = {}, {}
for _, n in ipairs(Config.Items.binoculars) do BINOC[GetHashKey(n)] = true end
for _, n in ipairs(Config.Items.camera) do CAMERA[GetHashKey(n)] = true end

local S = { target = nil, progress = 0.0, lastSeen = 0, recent = {}, lastShot = 0, lastHud = 0, hudOn = false, sending = false }

local function weapon()
    local ped = PlayerPedId()
    local ok, _, w = pcall(function() local a, b = GetCurrentPedWeapon(ped, true, 0, true) return a, b end)
    if not ok then return nil end
    return w
end

local function aiming()
    local k = Config.Keys.Aim
    return IsControlPressed(0, k) or IsDisabledControlPressed(0, k) or GC.Call('IsAimCamActive') == true
        or GC.Call('IsFirstPersonAimCamActive') == true
end

local function camForward()
    local rot = GetFinalRenderedCamRot(2)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    return vector3(-math.sin(rz) * math.cos(rx), math.cos(rz) * math.cos(rx), math.sin(rx))
end

GC.LocalLegend = GC.LocalLegend or {}   -- [ent] = id do lendário (spawn local / prévia)

-- lendário sem marcação (spawner, outro script): descobre pelo modelo; com 3 pelagens usa a que bate com hora/clima
local function legendByModel(ent)
    local list = GNAT_LEGEND_BY_MODEL[GetEntityModel(ent)]
    if not list then return nil end
    if #list == 1 then return list[1].id end
    local hour, weather = GetClockHours(), GC.Weather()
    for _, l in ipairs(list) do if l.cond and GNAT_CondOk(l.cond, hour, weather) then return l.id end end
    return list[1].id
end

function GC.SpeciesOf(ent)
    local leg = Entity(ent).state.gnatLegend or GC.LocalLegend[ent]
    if leg and GNAT_LEGEND_BY_ID[leg] then return leg, 'legend' end
    leg = legendByModel(ent)
    if leg then return leg, 'legend' end
    local id = GNAT_MODEL_TO_ANIMAL[GetEntityModel(ent)]
    if id and not GNAT_ANIMAL_BY_ID[id].fishing then return id, 'animal' end
end

function GC.NetId(ent)
    if ent and DoesEntityExist(ent) and NetworkGetEntityIsNetworked(ent) then return NetworkGetNetworkIdFromEntity(ent) end
    return 0
end

local function findTarget(maxDist)
    local me = PlayerPedId()
    local cc, fwd, fov = GetFinalRenderedCamCoord(), camForward(), GetFinalRenderedCamFov()
    local tol = math.max(1.0, fov * Config.Study.AngleFactor)
    local best, bestAng, bestDist, bestSp
    for _, ped in ipairs(GetGamePool('CPed')) do
        if ped ~= me and not IsPedHuman(ped) and not IsEntityDead(ped) then
            local sp = GC.SpeciesOf(ped)
            if sp then
                local v = (GetEntityCoords(ped) + vector3(0.0, 0.0, 0.3)) - cc
                local d = #v
                if d <= maxDist and d >= Config.Study.MinDistance then
                    local dot = (v.x * fwd.x + v.y * fwd.y + v.z * fwd.z) / d
                    local ang = math.deg(math.acos(math.max(-1.0, math.min(1.0, dot))))
                    local t = tol + math.deg(math.atan(0.9 / d))
                    if ang < t and (not bestAng or ang / t < bestAng) then best, bestAng, bestDist, bestSp = ped, ang / t, d, sp end
                end
            end
        end
    end
    if best and HasEntityClearLosToEntity(me, best, 17) then return best, bestSp, bestDist, bestAng end
end

local function quality(ent, dist, mode, centered)
    local s, me = 0, PlayerPedId()
    local bd = Config.Study.BestDistance
    if mode == 'cam' then
        if dist >= 5.0 and dist <= 35.0 then s = s + 1 end
        if centered < 0.35 then s = s + 1 end
    else
        if dist >= bd[1] and dist <= bd[2] then s = s + 1 end
        if GetEntitySpeed(me) < 0.4 then s = s + 1 end
    end
    if not GC.Call('IsPedFleeing', ent) then s = s + 1 end
    return s >= 3 and 3 or (s >= 1 and 2 or 1)
end

local CUR_ENT = nil
-- cavalo com pelagem nova ainda conta como "não anotado"
local function hasMark(sp, mark)
    local m = GC.Marks[sp]
    if not (m and m[mark]) then return false end
    local coat = CUR_ENT and GNAT_HORSE_COAT[GetEntityModel(CUR_ENT)]
    if coat and not (m.cs and m.cs[tostring(coat)]) then return false end
    return true
end
local function known(sp) local m = GC.Marks[sp] return m and next(m) ~= nil end

local function hud(show, d)
    if not show then
        if S.hudOn then GC.Nui('study', { show = false }) S.hudOn = false end
        return
    end
    local t = GetGameTimer()
    if t - S.lastHud < 90 then return end
    S.lastHud = t
    S.hudOn = true
    d.show = true
    GC.Nui('study', d)
end

local function submit(ent, sp, mark, q)
    if S.sending then return end
    S.sending = true
    CreateThread(function()
        lib.callback.await('gfauna:observe', false, { species = sp, mark = mark, netId = GC.NetId(ent), model = GetEntityModel(ent), quality = q, ctx = GC.Ctx(ent) })
        S.sending = false
    end)
end

CreateThread(function()
    while true do
        local sleep = 400
        if GC.Ready and not GC.BookOpen then
            local w = weapon()
            local isBino, isCam = w and BINOC[w], w and CAMERA[w]
            if (isBino or isCam) and aiming() then
                sleep = 0
                local mode = isCam and 'cam' or 'bino'
                local ent, sp, dist, centered = findTarget(isCam and Config.Study.CameraMaxDistance or Config.Study.MaxDistance)
                local now = GetGameTimer()
                if ent then
                    CUR_ENT = ent
                    local q = quality(ent, dist, mode, centered)
                    if mode == 'bino' then
                        if S.target ~= ent then S.target, S.progress = ent, 0.0 end
                        S.lastSeen = now
                        local done = hasMark(sp, 'study')
                        local recentOk = not S.recent[sp] or (now - S.recent[sp]) > Config.Study.RepeatCooldown * 1000
                        if S.progress < 1.0 and (not done or recentOk) then
                            S.progress = math.min(1.0, S.progress + GetFrameTime() / Config.Study.StudyTime)
                            if S.progress >= 1.0 then
                                S.recent[sp] = now
                                submit(ent, sp, 'study', q)
                            end
                        end
                        hud(true, { mode = 'bino', species = sp, known = known(sp), done = done and not recentOk, progress = S.progress, quality = q, dist = math.floor(dist) })
                    else
                        local unlocked = GC.Unlocked('camera')
                        hud(true, { mode = 'cam', species = sp, known = known(sp), done = hasMark(sp, 'record'), quality = q, dist = math.floor(dist), locked = not unlocked and Config.Unlocks.camera or nil })
                        if (IsControlJustPressed(0, Config.Keys.Attack) or IsDisabledControlJustPressed(0, Config.Keys.Attack))
                            and now - S.lastShot > Config.Study.CameraCooldown * 1000 then
                            S.lastShot = now
                            GC.Nui('flash', {})
                            if unlocked then
                                if not hasMark(sp, 'record') or not S.recent['cam_' .. sp] or now - S.recent['cam_' .. sp] > Config.Study.RepeatCooldown * 1000 then
                                    S.recent['cam_' .. sp] = now
                                    submit(ent, sp, 'record', q)
                                end
                            else
                                GC.Toast('error', GT('need_level', Config.Unlocks.camera))
                            end
                        end
                    end
                else
                    if mode == 'bino' and S.target and now - S.lastSeen > Config.Study.LoseTime * 1000 then S.target, S.progress = nil, 0.0 end
                    if mode == 'cam' and (IsControlJustPressed(0, Config.Keys.Attack) or IsDisabledControlJustPressed(0, Config.Keys.Attack)) and now - S.lastShot > 600 then
                        S.lastShot = now
                        GC.Nui('flash', {})
                    end
                    hud(true, { mode = mode, searching = true, progress = S.progress })
                end
            else
                S.target, S.progress = nil, 0.0
                hud(false)
            end
        else
            hud(false)
        end
        Wait(sleep)
    end
end)
