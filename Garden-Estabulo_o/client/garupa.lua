-- ============================================================================
--  Garden-Estabulo · Garupa (06/12 · v3, 100% do jogo)
--  Subir atrás de outro jogador do jeito do próprio RedM: andar até o cavalo,
--  animação de subir, balançar junto, cair junto se o cavalo cair, descer com F.
--  Nada de "garupa presa": o cavalo de dono libera a garupa pelas regras de
--  transporte do jogo (_SET_TRANSPORT_USAGE_FLAGS), no PC do dono.
--    · E do jogo perto do cavalo com cavaleiro = garupa (nunca derruba quem está na sela).
--    · ALT: "Subir na garupa" (sentado normal) ou "Subir na garupa de lado".
--  Passenger seat using the game's own transport rules (no attach).
-- ============================================================================
local SEAT_DRIVER, SEAT_PASSENGER = -1, 0
local RANGE = 3.0
-- eTransportUsageFlags
local DRIVER_ME, DRIVER_ANYONE, PASS_ME, PASS_ANYONE = 1, 16, 32, 512

local function isHorse(ped)
    local r = Citizen.InvokeNative(0x772A1969F649E902, GetEntityModel(ped))
    return r == 1 or r == true
end
local function riderOf(horse)
    local r = Citizen.InvokeNative(0xB676EFDA03DADA52, horse, false)   -- _GET_RIDER_OF_MOUNT
    if r and r ~= 0 and DoesEntityExist(r) then return r end
end

-- ---------------------------------------------------------------- dono: libera a garupa
-- com cavaleiro: sela só do dono + garupa para todos · vazio: sela para todos (se AnyoneDrives)
local function flagsFor(h)
    local f = DRIVER_ME + PASS_ME + PASS_ANYONE
    if not riderOf(h) and (Config.Garupa or {}).AnyoneDrives ~= false then f = f + DRIVER_ANYONE end
    return f
end
local function liberar(h, force)
    if not h or not DoesEntityExist(h) then return end
    local f = flagsFor(h)
    if force or Entity(h).state.gesTuf ~= f then
        Citizen.InvokeNative(0xE2487779957FE897, h, f)                -- _SET_TRANSPORT_USAGE_FLAGS
        Citizen.InvokeNative(0x11E6B9629C46D6EC, h, false)            -- _SET_MOUNT_SECURITY_ENABLED = false
        Citizen.InvokeNative(0x1913FE4CBF41C463, h, 136, false)       -- PCF_CannotBeMounted = false
        Citizen.InvokeNative(0x1913FE4CBF41C463, h, 419, false)       -- PCF_BlockMountHorsePrompt = false
        Entity(h).state:set('gesTuf', f, false)
    end
end
CreateThread(function()
    while true do
        local h = GES.myHorsePed and GES.myHorsePed() or nil
        if h and DoesEntityExist(h) and NetworkHasControlOfEntity(h) then liberar(h) end
        Wait(500)
    end
end)
RegisterNetEvent('ges:garupaLiberar', function(netId)
    local h = NetworkGetEntityFromNetworkId(netId)
    if h and h ~= 0 and DoesEntityExist(h) and isHorse(h) then liberar(h, true) end
end)

-- ---------------------------------------------------------------- quem sobe
local function nearestRiddenHorse()
    local me = PlayerPedId()
    local pc = GetEntityCoords(me)
    local mine = GES.myHorsePed and GES.myHorsePed() or nil
    local best, bd
    for _, p in ipairs(GetGamePool('CPed')) do
        if p ~= me and p ~= mine and not IsPedAPlayer(p) and not IsEntityDead(p) and isHorse(p) then
            local d = #(pc - GetEntityCoords(p))
            if d < RANGE and (not bd or d < bd) then
                local r = riderOf(p)
                if r and r ~= me and IsPedAPlayer(r) and not Citizen.InvokeNative(0x2E2E06023D07631E, p, SEAT_PASSENGER) then best, bd = p, d end   -- garupa livre
            end
        end
    end
    return best, bd
end

local pedindo = {}
local function pedirLiberar(h)
    if not NetworkGetEntityIsNetworked(h) then return end
    local id = NetworkGetNetworkIdFromEntity(h)
    if (pedindo[id] or 0) > GetGameTimer() then return end
    pedindo[id] = GetGameTimer() + 4000
    TriggerServerEvent('ges:garupaPedir', id)
end

local function subir(h, lado)
    local me = PlayerPedId()
    if not DoesEntityExist(h) or IsPedOnMount(me) then return end
    GES.garupaLado = lado
    pedirLiberar(h)
    Wait(250)
    TaskMountAnimal(me, h, 8000, SEAT_PASSENGER, 1.0, 1, 0, 0)       -- anda até o cavalo e sobe com a animação do jogo
end
GES.mountOther = function(h) subir(h, nil) end

-- perto de cavalo com cavaleiro: já pede a liberação (o E do jogo funciona de primeira)
local naGarupa = false
CreateThread(function()
    while true do
        local sleep = 700
        local me = PlayerPedId()
        if not IsPedOnMount(me) and not IsPedInAnyVehicle(me, false) and not IsEntityDead(me) then
            local h = nearestRiddenHorse()
            if h then
                pedirLiberar(h)
                sleep = 0
                if IsControlJustPressed(0, Config.Keys.Mount) then GES.garupaLado = nil end   -- E do jogo = sentado normal
            end
        end
        -- desceu da garupa: volta ao normal / reset after dismount
        if IsPedOnMount(me) then naGarupa = true
        elseif naGarupa then naGarupa = false GES.garupaLado = nil end
        Wait(sleep)
    end
end)

-- ALT: garupa normal ou de lado
GES.provide(function()
    local me = PlayerPedId()
    if IsPedOnMount(me) or IsPedInAnyVehicle(me, false) then return end
    local h, d = nearestRiddenHorse()
    if not h then return end
    local en = GES.en()
    local sid = GetPlayerServerId(NetworkGetPlayerIndexFromPed(riderOf(h)))
    return d + 0.3, (en and 'Horse of #%d' or 'Cavalo do #%d'):format(sid), {
        { en and 'Ride behind' or 'Subir na garupa', function() subir(h, nil) end },
        { en and 'Ride behind (sidesaddle)' or 'Subir na garupa de lado', function() subir(h, 'left') end },
    }
end)
