-- ============================================================================
--  Garden-Espetaculos · projeção do cinema / cinema projection
--  Tela do Fontana com os filmes do próprio jogo (lanterna mágica e desenhos),
--  projecionista trocando os quadros e o som da sala.
--  Fontana screen with the game's own films, projectionist and room sound.
-- ============================================================================
local FL = { stop = false, running = false, ents = {}, scene = nil, screen = nil, stream = nil, rt = nil, rtName = nil }

local function N(h, ...) local ok, r = pcall(Citizen.InvokeNative, h, ...) if ok then return r end end
local function sceneLoaded(a) return N(0x477122B8D05E7968, a, 1, 0) end
local function sceneStarted(a) return N(0xCBFC7725DE6CE2E0, a, true) end
local function waitUntil(fn, ms)
    local t = GetGameTimer() + (ms or 8000)
    while not FL.stop and GetGameTimer() < t do
        if fn() then return true end
        Wait(10)
    end
    return false
end

local function cleanup()
    N(0x593FAF7FC9401A56, -1)                       -- SET_TV_CHANNEL(-1)
    SetTextRenderId(0)
    if FL.stream and FL.stream ~= -1 and N(0xD11FA52EB849D978, FL.stream) then N(0xA4718A1419D18151, FL.stream) end
    FL.stream = nil
    if FL.screen and DoesEntityExist(FL.screen) then DeleteEntity(FL.screen) end
    FL.screen = nil
    if FL.rtName and N(0x3EE32F7964C40FE6, FL.rtName) then N(0x0E692EE61761361F, FL.rtName) end
    FL.rtName, FL.rt = nil, nil
    for _, e in ipairs(FL.ents) do if e and DoesEntityExist(e) then DeleteEntity(e) end end
    FL.ents = {}
    if FL.scene then N(0x84EEDB2C6E650000, FL.scene) FL.scene = nil end
end

local function setupScreen(pj)
    local h = ESPC.loadModel(pj.targetModel)
    if not h then return false end
    local s = CreateObjectNoOffset(h, pj.screenPos.x, pj.screenPos.y, pj.screenPos.z, false, false, false, true)
    SetEntityRotation(s, pj.screenRot.x, pj.screenRot.y, pj.screenRot.z, 2, true)
    SetEntityVisible(s, false)
    SetEntityDynamic(s, false)
    FreezeEntityPosition(s, true)
    SetModelAsNoLongerNeeded(h)
    FL.screen = s
    if not N(0x3EE32F7964C40FE6, pj.renderTarget) then
        N(0x98AF2BB6F62BD588, pj.renderTarget, false)
        N(0x2F506B8556242DDB, h)
        if not N(0x707032835FF09AE7, h) then N(0x0E692EE61761361F, pj.renderTarget) return false end
    end
    FL.rtName = pj.renderTarget
    FL.rt = N(0xB6762A85EE29AA60, pj.renderTarget)
    return true
end

local function projectionist(film, pj)
    local scene = N(0x1FCA98E33C1437B3, film.scene or ESP_STAGE.FilmDefaultScene, 2, 'pl_action', false, true)
    if not scene or scene == 0 then return end
    FL.scene = scene
    N(0x020894BF17A02EF2, scene, pj.originPos.x, pj.originPos.y, pj.originPos.z, pj.originRot.x, pj.originRot.y, pj.originRot.z, 2)
    for _, e in ipairs(ESP_STAGE.FilmEnts) do
        local h = ESPC.loadModel(e[2])
        if h then
            local ent
            if IsModelAPed(h) then
                ent = CreatePed(h, 0.0, 0.0, -500.0, 0.0, false, false, true, true)
                N(0x283978A15512B2FE, ent, true)
                SetBlockingOfNonTemporaryEvents(ent, true)
                SetEntityInvincible(ent, true)
            else
                ent = CreateObject(h, 0.0, 0.0, -500.0, false, false, false, true, true)
            end
            SetModelAsNoLongerNeeded(h)
            FL.ents[#FL.ents + 1] = ent
            N(0x8B720AD451CA2AB3, scene, e[1], ent, 0)
        end
    end
    N(0xAF068580194D9DC7, scene)
    if not waitUntil(function() return sceneLoaded(scene) end, 12000) then return end
    waitUntil(function() if not sceneStarted(scene) then N(0xF4D94AF761768700, scene) end return sceneStarted(scene) end, 6000)
    N(0xAB5E7CAB074D6B84, scene, 'pl_action')
    N(0x15598CFB25F3DC7E, scene, 'pl_action', true)
end

function ESPC.playFilm(venue, showId, done)
    local show
    for _, s in ipairs(Config.Cinema.Shows) do if s.id == showId then show = s end end
    local film = show and ESP_STAGE.Films[show.film]
    local pj = Config.Venues[venue] and Config.Venues[venue].projection
    if not film or not pj or FL.running then if done then done(false) end return end
    FL.running, FL.stop = true, false
    CreateThread(function()
        local finished = false
        if setupScreen(pj) then
            projectionist(film, pj)
            -- imagem / picture
            N(0x64437C98FCC5F291, false)                   -- SET_TV_AUDIO_FRONTEND
            N(0x73A97068787D7231, (pj.volume or 6.0) + 0.0) -- SET_TV_VOLUME
            N(0x40866A418EB8EFDE, FL.screen)               -- ATTACH_TV_AUDIO_TO_ENTITY
            N(0xF49574E2332A8F06, FL.screen, 5.0)
            N(0x04D1D4E411CE52D0, FL.screen, FL.rt)
            N(0x593FAF7FC9401A56, -1)
            N(0xDEC6B25F5DC8925B, 0, film.clip, true)      -- SET_TV_CHANNEL_PLAYLIST
            N(0x593FAF7FC9401A56, 0)
            -- som da sala / room sound
            local t = GetGameTimer() + 1500
            while not N(0x1F1F957154EC51DF, 'Audience', film.audio) and GetGameTimer() < t do Wait(25) end
            FL.stream = N(0x0556C784FA056628, 'Audience', film.audio)
            local ap = pj.audiencePos
            if FL.stream and FL.stream ~= -1 then N(0x21442F412E8DE56B, ap.x, ap.y, ap.z, FL.stream) end
            Wait(100)
            SetEntityVisible(FL.screen, true)
            local r = pj.render or { 0.5, 0.5, 1.0, 1.0 }
            local untilT = GetGameTimer() + (show.dur or 240) * 1000 + 15000
            local hasStream = FL.stream and FL.stream ~= -1
            Wait(500)
            while not FL.stop do
                if hasStream then
                    if not N(0xD11FA52EB849D978, FL.stream) then finished = true break end
                elseif GetGameTimer() > untilT then finished = true break end
                if FL.rt then
                    SetTextRenderId(FL.rt)
                    N(0xC0A145540254A840, r[1], r[2], r[3], r[4], 0.0, 255, 255, 255, 220)   -- DRAW_TV_CHANNEL
                end
                Wait(0)
            end
        end
        cleanup()
        FL.running, FL.stop = false, false
        if done then done(finished) end
    end)
end
function ESPC.stopFilm() if FL.running then FL.stop = true end end
function ESPC.filmRunning() return FL.running end

AddEventHandler('onResourceStop', function(res) if res == GetCurrentResourceName() then cleanup() end end)
