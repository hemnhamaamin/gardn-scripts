-- ============================================================================
--  Garden-Espetaculos · palco do teatro / theatre stage
--  Cada pessoa com ingresso vê o show na própria tela (cena animada do jogo,
--  cortina, cenário e música). Todos começam juntos quando a sessão abre.
--  Each ticket holder plays the game's animscene locally; all start together.
-- ============================================================================
local ST = { stop = false, running = false, ents = {}, scene = nil, rope = nil, ropeAtt = nil, sets = {} }
local C = { obj = nil, scene = nil }
local CUR = ESP_STAGE.Curtain

local function N(h, ...) local ok, r = pcall(Citizen.InvokeNative, h, ...) if ok then return r end end
local function sceneLoaded(a) return N(0x477122B8D05E7968, a, 1, 0) end
local function sceneStarted(a) return N(0xCBFC7725DE6CE2E0, a, true) end
local function phase(a) return N(0x3FBC3F51BF12DFBF, a, Citizen.ResultAsFloat()) or 0.0 end
local function playList(a, name) N(0xAB5E7CAB074D6B84, a, name) N(0x15598CFB25F3DC7E, a, name, true) end
local function waitUntil(fn, ms)
    local t = GetGameTimer() + (ms or 10000)
    while not ST.stop and GetGameTimer() < t do
        if fn() then return true end
        Wait(10)
    end
    return false
end

-- ---------------------------------------------------------------- cortina / curtain
local function curtainExists() return C.obj and DoesEntityExist(C.obj) and C.scene end
local function makeCurtain()
    if curtainExists() then return true end
    local h = ESPC.loadModel(CUR.model)
    if not h then return false end
    C.obj = CreateObject(h, CUR.pos.x, CUR.pos.y, CUR.pos.z, false, false, false, false, false)
    SetModelAsNoLongerNeeded(h)
    C.scene = N(0x1FCA98E33C1437B3, CUR.dict, 0, 'PBL_IDLE_CLOSED', false, true)
    if C.scene then N(0x8B720AD451CA2AB3, C.scene, 'CURTAIN', C.obj, 0) end
    return true
end
local function dropCurtain()
    if C.scene then N(0x84EEDB2C6E650000, C.scene) end
    if C.obj and DoesEntityExist(C.obj) then DeleteEntity(C.obj) end
    C.obj, C.scene = nil, nil
end
local function resetCurtain()
    if not curtainExists() then return end
    N(0x8FDF221F13537936, C.scene, 0)
    N(0x8B720AD451CA2AB3, C.scene, 'CURTAIN', C.obj, 0)
    playList(C.scene, 'PBL_IDLE_CLOSED')
end
local function curtainMusic()
    local names = {}
    for k in pairs(ESP_STAGE.CurtainMusic) do names[#names + 1] = k end
    local name = names[math.random(1, #names)]
    local set = ESP_STAGE.CurtainMusic[name]
    local t = GetGameTimer() + 1500
    while not N(0x1F1F957154EC51DF, name, set) and GetGameTimer() < t do Wait(10) end
    local stream = N(0x0556C784FA056628, name, set)
    if stream and stream ~= -1 then
        for i, p in ipairs(CUR.soundPos) do N(0x839C9F124BE74D94, stream, i - 1, p.x, p.y, p.z) end
        N(0x21442F412E8DE56B, CUR.soundPos[1].x, CUR.soundPos[1].y, CUR.soundPos[1].z, stream)
    end
end
local function openCurtain(scene)
    if not curtainExists() then return end
    resetCurtain()
    N(0xAF068580194D9DC7, C.scene)
    waitUntil(function() return sceneLoaded(C.scene) end, 8000)
    if scene then N(0xF4D94AF761768700, scene) N(0xD6824B7D24DC0CE0, scene, true) end
    N(0xF4D94AF761768700, C.scene)
    waitUntil(function() return sceneStarted(C.scene) end, 5000)
    curtainMusic()
    playList(C.scene, 'PBL_OPEN_SLOW')
    waitUntil(function() return sceneStarted(C.scene) end, 3000)
    waitUntil(function() return phase(C.scene) > 0.5 end, 12000)
    playList(C.scene, 'PBL_IDLE_OPEN')
    if scene then N(0xD6824B7D24DC0CE0, scene, false) end
end
local function closeCurtain()
    if not curtainExists() then return end
    local was = ST.stop
    ST.stop = false                      -- fecha mesmo parando / always close
    playList(C.scene, 'PBL_CLOSE_SLOW')
    waitUntil(function() return sceneStarted(C.scene) end, 3000)
    waitUntil(function() return phase(C.scene) > 0.5 end, 10000)
    playList(C.scene, 'PBL_IDLE_CLOSED')
    ST.stop = was
end

-- a cortina existe só para quem está perto do teatro / curtain only near the theatre
CreateThread(function()
    while true do
        local d = #(GetEntityCoords(PlayerPedId()) - CUR.pos)
        if d < 70.0 then makeCurtain() elseif d > 90.0 and not ST.running then dropCurtain() end
        Wait(2000)
    end
end)

-- ---------------------------------------------------------------- cenário / stage sets
local function interior()
    local p = ESP_STAGE.Interior.pos
    local i = N(0xCDD36C9E5C469070, p.x, p.y, p.z)
    return (i and i ~= 0) and i or nil
end
local function setSet(name, on)
    if not (GlobalState.espOpts and GlobalState.espOpts.stageSets) then return end
    local i = interior()
    if not i then return end
    for _, s in ipairs(ESP_STAGE.Interior.sets[name] or {}) do
        if on then
            if not N(0x32810CA2125F5842, i, s) then N(0x174D0AAB11CED739, i, s, 0) ST.sets[s] = true end
        elseif ST.sets[s] then
            N(0x33B81A2C07A51FFF, i, s, true) ST.sets[s] = nil
        end
    end
end
local function clearSets()
    local i = interior()
    if i then for s in pairs(ST.sets) do N(0x33B81A2C07A51FFF, i, s, true) end end
    ST.sets = {}
end

-- ---------------------------------------------------------------- figurantes / performers
local function spawnEnt(e)
    local name, model = e[1], e[2]
    if e.weapon then
        local h = joaat(model)
        return N(0x9888652B8BA77F73, h, 0, 0.0, 0.0, 0.0, true, 1.0)
    end
    local h = ESPC.loadModel(model)
    if not h then return nil end
    local ent
    if IsModelAPed(h) then
        ent = CreatePed(h, 0.0, 0.0, -500.0, 0.0, false, false, true, true)
        pcall(AddEntityToAudioMixGroup, ent, 'Default_Show_Performers_Group', -1.0)
        N(0x283978A15512B2FE, ent, true)
        SetBlockingOfNonTemporaryEvents(ent, true)
        SetEntityInvincible(ent, true)
        for _, f in ipairs(e.flags or {}) do SetPedConfigFlag(ent, f, true) end
        if e.noRagdoll then SetPedCanRagdoll(ent, false) end
        if e.ragdollFlag then pcall(SetRagdollBlockingFlags, ent, e.ragdollFlag) end
    else
        ent = CreateObject(h, 0.0, 0.0, -500.0, false, false, false, true, true)
    end
    SetModelAsNoLongerNeeded(h)
    return ent
end
local function cleanAct()
    if ST.rope then pcall(DeleteRope, ST.rope) ST.rope = nil end
    if ST.ropeAtt and DoesEntityExist(ST.ropeAtt) then DeleteEntity(ST.ropeAtt) end
    ST.ropeAtt = nil
    for _, e in ipairs(ST.ents) do if e and DoesEntityExist(e) then DeleteEntity(e) end end
    ST.ents = {}
    if ST.scene then N(0x84EEDB2C6E650000, ST.scene) ST.scene = nil end
end
local function makeNoose(scene)
    local noose = N(0xFB5674687A1B2814, scene, 'Noose', false)
    if not noose or not DoesEntityExist(noose) then return end
    local h = ESPC.loadModel('P_SHOTGLASS01X')
    if not h then return end
    local p = GetOffsetFromEntityInWorldCoords(noose, 0.0, -0.6, 0.6023343)
    ST.ropeAtt = CreateObject(h, p.x, p.y, p.z, false, false, false, false, false)
    SetModelAsNoLongerNeeded(h)
    ST.rope = N(0xE9C59F6809373A99, 2546.724, -1309.638, 50.76665, 0.0, 0.0, 0.0, 0.3, 1, 0, -1, -1082130432)
    if ST.rope then
        N(0x462FF2A432733A44, ST.rope, ST.ropeAtt, noose, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0, 0)
        N(0x522FA3F490E2F7AC, ST.rope, 1, 1)
    end
end

-- ---------------------------------------------------------------- um número / one act
local function playAct(id, outcome)
    local A = ESP_STAGE.Acts[id]
    if not A or ST.stop then return end
    local scene = N(0x1FCA98E33C1437B3, A.scene[1], A.scene[2], A.scene[3], false, true)
    if not scene or scene == 0 then return end
    ST.scene = scene
    if A.origin then
        local o, r = A.origin[1], A.origin[2]
        N(0x020894BF17A02EF2, scene, o.x, o.y, o.z, r.x, r.y, r.z, 2)
    end
    for _, e in ipairs(A.ents) do
        local ent = spawnEnt(e)
        if ent and ent ~= 0 then
            ST.ents[#ST.ents + 1] = ent
            N(0x8B720AD451CA2AB3, scene, e[1], ent, 0)
        end
    end
    N(0xAF068580194D9DC7, scene)
    if not waitUntil(function() return sceneLoaded(scene) end, 15000) then cleanAct() return end
    if A.set then setSet(A.set, true) end
    openCurtain(scene)
    if A.noose then makeNoose(scene) end
    waitUntil(function() if not sceneStarted(scene) then N(0xF4D94AF761768700, scene) end return sceneStarted(scene) end, 8000)
    -- sem sequência: espera acabar / no sequence: wait to finish
    if not A.seq then
        if A.endAt then waitUntil(function() return phase(scene) >= A.endAt end, 900000)
        else waitUntil(function() return phase(scene) >= 0.999 end, 900000) end
    else
        waitUntil(function() return phase(scene) >= 0.999 end, 900000)
        for i, tr in ipairs(A.seq) do
            if ST.stop then break end
            if type(tr) == 'table' then
                -- número de risco: o final sorteado no servidor (igual para todos) / risk act: server-rolled ending
                if A.risk and i == 1 and outcome and outcome[id] ~= nil then tr = outcome[id] and tr[1] or tr[2]
                else tr = tr[math.random(1, #tr)] end
            end
            playList(scene, tr)
            waitUntil(function() return sceneStarted(scene) end, 4000)
            if A.noose and tr == 'PL_E_Shoot_Rope' and ST.rope then
                local noose = N(0xFB5674687A1B2814, scene, 'Noose', false)
                if noose then pcall(DetachRopeFromEntity, ST.rope, noose) end
            end
            if i == #A.seq and A.endAt then
                waitUntil(function() return phase(scene) >= A.endAt end, 900000)
                break
            end
            Wait(300)
            waitUntil(function() return phase(scene) >= 0.999 end, 900000)
        end
    end
    closeCurtain()
    if A.set then setSet(A.set, false) end
    cleanAct()
end

-- ---------------------------------------------------------------- show inteiro / whole show
function ESPC.playTheatre(showId, done, outcome)
    local show
    for _, s in ipairs(Config.Theatre.Shows) do if s.id == showId then show = s end end
    if not show or ST.running then if done then done(false) end return end
    ST.running, ST.stop = true, false
    CreateThread(function()
        makeCurtain()
        for i, act in ipairs(show.acts or {}) do
            if ST.stop then break end
            playAct(act, outcome)
            if i < #show.acts and not ST.stop then Wait(2500) end
        end
        local finished = not ST.stop
        clearSets()
        cleanAct()
        resetCurtain()
        ST.running, ST.stop = false, false
        if done then done(finished) end
    end)
end
function ESPC.stopTheatre()
    if not ST.running then return end
    ST.stop = true
end
function ESPC.theatreRunning() return ST.running end

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    clearSets()
    cleanAct()
    dropCurtain()
end)
