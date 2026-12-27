-- ============================================================================
--  Garden Moonshine · cabanas (interiores nativos, entrada e saída animadas)
-- ============================================================================
GMC = GMC or {}

local loadedImaps = {}

local function requestImaps(preset)
    for _, name in ipairs(preset.imaps or {}) do
        if not loadedImaps[name] then
            pcall(function() RequestImap(joaat(name)) end)
            loadedImaps[name] = true
        end
    end
end

local function interiorOf(sh)
    local preset = sh and sh.preset and Config.Presets[sh.preset]
    if not preset then return nil end
    local id = preset.interior
    if not id or not IsValidInterior(id) then
        local ex = preset.exit
        id = GetInteriorAtCoords(ex.x, ex.y, ex.z)
    end
    if id and id ~= 0 and IsValidInterior(id) then return id end
end

-- liga os conjuntos certos (alambique do nível, bar, banda, tema) e desliga os outros
function GMC.applyInterior(sh)
    local preset = sh and sh.preset and Config.Presets[sh.preset]
    if not preset then return end
    requestImaps(preset)
    local interior = interiorOf(sh)
    if not interior then return end
    local want = {}
    for _, s in ipairs(GMS.InteriorSetsFor(sh) or {}) do want[s] = true end
    for _, s in ipairs(GMS.AllManagedSets()) do
        if not want[s] and IsInteriorEntitySetActive(interior, s) then DeactivateInteriorEntitySet(interior, s, true) end
    end
    for s in pairs(want) do
        if not IsInteriorEntitySetActive(interior, s) then ActivateInteriorEntitySet(interior, s, 0) end
    end
end

-- imaps de todas as cabanas cadastradas (para a cabana aparecer por fora)
GMC.onData = function()
    for _, sh in pairs(GMC.Shacks) do
        local preset = sh.preset and Config.Presets[sh.preset]
        if preset then requestImaps(preset) end
    end
end

-- reaplica o interior de quem está perto da saída (porão) quando algo muda
CreateThread(function()
    local lastSig = {}
    while true do
        Wait(2000)
        local pos = GetEntityCoords(PlayerPedId())
        for _, pt in pairs(GMC.Points) do
            if pt.type == 'exit' then
                local sh = GMC.Shacks[pt.shack]
                if sh and #(pos - vector3(pt.x, pt.y, pt.z)) < 90.0 then
                    local sig = json.encode({ sh.upgrades or {}, sh.theme })
                    if lastSig[sh.id] ~= sig then
                        GMC.applyInterior(sh)
                        lastSig[sh.id] = sig
                    end
                else
                    lastSig[pt.shack] = nil
                end
            end
        end
    end
end)

local function pointOf(sh, ptype)
    for _, pt in pairs(GMC.Points) do if pt.shack == sh.id and pt.type == ptype then return pt end end
end

-- ---------------------------------------------------------------------------
-- animação de porta (igual ao Online)
-- ---------------------------------------------------------------------------
local function loadDict(dict)
    RequestAnimDict(dict)
    local t = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < t do Wait(10) end
    return HasAnimDictLoaded(dict)
end

local function doorCam(ped)
    local c = Config.Door.Cam
    if not c.Enabled then return nil end
    local back = GetOffsetFromEntityInWorldCoords(ped, c.Side, -c.Dist, c.Height)
    local look = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.6, 0.4)
    local cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', back.x, back.y, back.z, 0.0, 0.0, 0.0, c.Fov, false, 0)
    PointCamAtCoord(cam, look.x, look.y, look.z)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 600, true, true, 0)
    return cam
end

local function travel(from, to, sh)
    if GMC.busy then return end
    GMC.busy = true
    local ped = PlayerPedId()
    local W = Config.Door

    -- 1) anda até a porta
    TaskGoStraightToCoord(ped, from.x, from.y, from.z, 1.0, W.WalkMs, from.h or 0.0, 0.3)
    Wait(W.WalkMs)
    SetEntityHeading(ped, from.h or GetEntityHeading(ped))
    local cam = doorCam(ped)

    -- 2) abre o alçapão
    local a = W.Anim
    if a and a.dict and loadDict(a.dict) then
        TaskPlayAnim(ped, a.dict, a.clip, 4.0, -4.0, a.ms or 1500, a.flag or 0, 0.0, false, 0, false, '', false)
    end
    Wait(math.floor((a and a.ms or 1500) * 0.7))

    -- 3) tela escurece, prepara o outro lado e teleporta
    DoScreenFadeOut(W.FadeOut)
    local t = GetGameTimer() + 3000
    while not IsScreenFadedOut() and GetGameTimer() < t do Wait(20) end
    if sh then GMC.applyInterior(sh) end
    RequestCollisionAtCoord(to.x, to.y, to.z)
    SetEntityCoordsNoOffset(ped, to.x, to.y, to.z, false, false, false)
    SetEntityHeading(ped, to.h or 0.0)
    t = GetGameTimer() + 4000
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < t do Wait(50) end
    ClearPedTasksImmediately(ped)
    if cam then
        RenderScriptCams(false, false, 0, true, true, 0)
        DestroyCam(cam, false)
    end
    Wait(250)
    DoScreenFadeIn(W.FadeIn)

    -- 4) desce a escada / sai pela porta
    local step = W.StepIn or 1.5
    if step > 0 then
        local fwd = GetOffsetFromEntityInWorldCoords(ped, 0.0, step, 0.0)
        TaskGoStraightToCoord(ped, fwd.x, fwd.y, fwd.z, 1.0, 2500, to.h or 0.0, 0.2)
    end
    Wait(800)
    GMC.busy = false
end

function GMC.doorEnter(sh)
    local from, to = pointOf(sh, 'entrance'), pointOf(sh, 'exit')
    if not from or not to then return GMC.notify(GMC.T('bad'), 'error') end
    travel(from, to, sh)
end

function GMC.doorExit(sh)
    local from, to = pointOf(sh, 'exit'), pointOf(sh, 'entrance')
    if not from or not to then return GMC.notify(GMC.T('bad'), 'error') end
    travel(from, to, nil)
end

-- ---------------------------------------------------------------------------
-- animações das estações
-- ---------------------------------------------------------------------------
local stationToken = 0
function GMC.stationAnim(kind)
    local a = Config.Anims[kind]
    if not a then return end
    stationToken = stationToken + 1
    local my = stationToken
    local ped = PlayerPedId()
    if a.scenario then
        TaskStartScenarioInPlace(ped, joaat(a.scenario), -1, true, false, false, false)
    elseif a.dict and loadDict(a.dict) then
        TaskPlayAnim(ped, a.dict, a.clip, 4.0, -4.0, a.ms or -1, a.flag or 1, 0.0, false, 0, false, '', false)
    end
    if a.ms then SetTimeout(a.ms, function() if my == stationToken then ClearPedTasks(PlayerPedId()) end end) end
end
function GMC.stopStationAnim()
    stationToken = stationToken + 1
    if not GMC.delivery then ClearPedTasks(PlayerPedId()) end
end
