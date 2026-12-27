-- ============================================================================
--  Garden-Coleta · caça
--  • Perto de um bicho morto, o aviso do jogo (Pegar / Esfolar / nome) é trocado
--    pelo aviso no visual Garden, com as MESMAS teclas e textos no mesmo lugar.
--    O esfolamento continua o do jogo (TASK_LOOT_ENTITY: a animação nativa).
--  • Terminou de esfolar/depenar: o servidor dá os insumos + aviso do que ganhou.
--    A pele/carcaça que o jogo põe na mão é apagada (aqui não se vende pele).
--  • Também vale quem esfolar pelo jeito antigo (evento EVENT_LOOT_COMPLETE).
-- ============================================================================
local N = Citizen.InvokeNative
local EVENT_LOOT_COMPLETE = 1376140891
local KEY = { pick = 0xE30CD707, skin = 0xCEFD9220, name = 0xDE794E3E } -- R · E · Q
local HOLD_MS = 900
local RANGE = 2.4

local Done = {}      -- entidades já pagas (não paga duas vezes)
local Busy = false
local Shown = nil

-- grupos sem pele: depenar / limpar (dá os insumos sem precisar de pele)
local SMALL = { aves_carne = true, aves = true, agua = true, miudos = true, ratos = true, cobras = true }   -- 29/11: rato e cobra = limpar rápido

-- nomes dos bichos (o aviso do jogo mostra o nome; aqui também)
local NAMES = {
    a_c_chicken_01 = { 'Galinha-Dominicana', 'Dominique Chicken' }, a_c_rooster_01 = { 'Galo', 'Rooster' }, a_c_pig_01 = { 'Porco', 'Pig' },
    a_c_cow = { 'Vaca', 'Cow' }, a_c_bull_01 = { 'Touro', 'Bull' }, a_c_ox_01 = { 'Boi', 'Ox' }, a_c_sheep_01 = { 'Ovelha', 'Sheep' }, a_c_goat_01 = { 'Cabra', 'Goat' },
    a_c_deer_01 = { 'Cervo', 'Deer' }, a_c_buck_01 = { 'Veado', 'Buck' }, a_c_elk_01 = { 'Alce', 'Elk' }, a_c_moose_01 = { 'Alce-americano', 'Moose' },
    a_c_pronghorn_01 = { 'Antilocapra', 'Pronghorn' }, a_c_bighornram_01 = { 'Carneiro-selvagem', 'Bighorn Ram' }, a_c_boar_01 = { 'Javali', 'Boar' },
    a_c_javelina_01 = { 'Queixada', 'Javelina' }, a_c_buffalo_01 = { 'Bisão', 'Bison' }, a_c_bear_01 = { 'Urso-pardo', 'Grizzly Bear' }, a_c_bearblack_01 = { 'Urso-negro', 'Black Bear' },
    a_c_alligator_01 = { 'Jacaré', 'Alligator' }, a_c_alligator_02 = { 'Jacaré', 'Alligator' }, a_c_alligator_03 = { 'Jacaré', 'Alligator' },
    a_c_raccoon_01 = { 'Guaxinim', 'Raccoon' }, a_c_possum_01 = { 'Gambá', 'Opossum' }, a_c_beaver_01 = { 'Castor', 'Beaver' }, a_c_muskrat_01 = { 'Rato-almiscarado', 'Muskrat' },
    a_c_badger_01 = { 'Texugo', 'Badger' }, a_c_skunk_01 = { 'Cangambá', 'Skunk' }, a_c_armadillo_01 = { 'Tatu', 'Armadillo' }, a_c_fox_01 = { 'Raposa', 'Fox' },
    a_c_coyote_01 = { 'Coiote', 'Coyote' }, a_c_wolf = { 'Lobo', 'Wolf' }, a_c_wolf_medium = { 'Lobo', 'Wolf' }, a_c_wolf_small = { 'Lobo', 'Wolf' },
    a_c_cougar_01 = { 'Puma', 'Cougar' }, a_c_panther_01 = { 'Pantera', 'Panther' }, a_c_rabbit_01 = { 'Coelho', 'Rabbit' }, a_c_squirrel_01 = { 'Esquilo', 'Squirrel' },
    a_c_chipmunk_01 = { 'Tâmia', 'Chipmunk' }, a_c_duck_01 = { 'Pato', 'Duck' }, a_c_goosecanada_01 = { 'Ganso', 'Goose' }, a_c_turkey_01 = { 'Peru', 'Turkey' },
    a_c_turkey_02 = { 'Peru', 'Turkey' }, a_c_turkeywild_01 = { 'Peru-selvagem', 'Wild Turkey' }, a_c_pheasant_01 = { 'Faisão', 'Pheasant' },
    a_c_prairiechicken_01 = { 'Galo-da-pradaria', 'Prairie Chicken' }, a_c_crab_01 = { 'Siri', 'Crab' }, a_c_crawfish_01 = { 'Lagostim', 'Crawfish' },
    a_c_turtlesnapping_01 = { 'Tartaruga', 'Snapping Turtle' }, a_c_seagull_01 = { 'Gaivota', 'Seagull' }, a_c_crow_01 = { 'Corvo', 'Crow' }, a_c_raven_01 = { 'Corvo', 'Raven' },
    a_c_hawk_01 = { 'Gavião', 'Hawk' }, a_c_eagle_01 = { 'Águia', 'Eagle' }, a_c_owl_01 = { 'Coruja', 'Owl' }, a_c_vulture_01 = { 'Urubu', 'Vulture' },
    a_c_rat_01 = { 'Rato', 'Rat' }, a_c_snake_01 = { 'Cobra', 'Snake' }, a_c_snakeblacktailrattle_01 = { 'Cascavel', 'Rattlesnake' },
    a_c_snakeferdelance_01 = { 'Jararaca', 'Fer-de-lance' }, a_c_snakeredboa_01 = { 'Jiboia', 'Red Boa' }, a_c_snakewater_01 = { 'Cobra-d\'água', 'Water Snake' },
    a_c_snakeredboa10ft_01 = { 'Jiboia', 'Red Boa' },
    a_c_pelican_01 = { 'Pelicano', 'Pelican' }, a_c_heron_01 = { 'Garça', 'Heron' }, a_c_egret_01 = { 'Garça-branca', 'Egret' }, a_c_pigeon = { 'Pombo', 'Pigeon' },
}
local MODEL = {}  -- hash -> { m, group, names }
CreateThread(function()
    for g, def in pairs(Config.Hunt.Groups or {}) do
        for _, m in ipairs(def.models or {}) do MODEL[GetHashKey(m)] = { m = m, group = g } end
    end
    for m, n in pairs(NAMES) do local h = GetHashKey(m) MODEL[h] = MODEL[h] or { m = m } MODEL[h].names = n end
end)

local function isAnimal(ent) return ent ~= 0 and DoesEntityExist(ent) and IsEntityAPed(ent) and N(0x9A100F1CF4546629, ent, Citizen.ResultAsInteger()) == 1 end -- GET_IS_ANIMAL
local function isSkinned(ent) return N(0x88A5564B19C15391, ent, Citizen.ResultAsInteger()) == 1 end -- _IS_ANIMAL_SKINNED
local function carrying(ped) local h = N(0xD806CD2A4F2C2996, ped, Citizen.ResultAsInteger()) return h and h ~= 0 end
local function L() return (COLC and COLC.lang and COLC.lang()) or Config.Language end
local function nameOf(ent)
    local d = MODEL[GetEntityModel(ent)]
    if d and d.names then return L() == 'en' and d.names[2] or d.names[1] end
    return 'Animal'
end

local function dropPelt(ped)
    if not Config.Hunt.DeletePelt then return end
    for _ = 1, 20 do
        Wait(150)
        local held = N(0xD806CD2A4F2C2996, ped, Citizen.ResultAsInteger()) -- _GET_FIRST_ENTITY_PED_IS_CARRYING
        if held and held ~= 0 and DoesEntityExist(held) and not IsEntityAPed(held) then
            NetworkRequestControlOfEntity(held)
            SetEntityAsMissionEntity(held, true, true)
            DeleteEntity(held)
            break
        end
    end
end

local function removeCarcass(ent)
    if not DoesEntityExist(ent) then return end
    NetworkRequestControlOfEntity(ent)
    for _ = 1, 10 do if NetworkHasControlOfEntity(ent) then break end Wait(50) NetworkRequestControlOfEntity(ent) end
    SetEntityAsMissionEntity(ent, true, true)
    DeleteEntity(ent)
end

-- paga uma vez por bicho
local function grant(ent, model)
    if Done[ent] then return end
    Done[ent] = GetGameTimer()
    local q = DoesEntityExist(ent) and N(0x7BCC6087D130312A, ent, Citizen.ResultAsInteger()) or -1 -- GET_PED_QUALITY
    local net = DoesEntityExist(ent) and NetworkGetEntityIsNetworked(ent) and NetworkGetNetworkIdFromEntity(ent) or 0
    TriggerServerEvent('col:skinned', model or GetEntityModel(ent), q, net)
end

-- ------------------------------------------------------------------ aviso Garden (no lugar do aviso do jogo)
local function show(p)
    local key = p and (p.ent .. ':' .. table.concat(p.rows, '|') .. ':' .. (p.prog or 0) .. ':' .. p.name) or nil
    if key == Shown then return end
    Shown = key
    if p then SendNUIMessage({ action = 'hprompt', rows = p.rowsData, name = p.name, nameKey = 'Q', prog = p.prog or 0 })
    else SendNUIMessage({ action = 'hprompt' }) end
end

local function nearestCarcass(ped)
    local me = GetEntityCoords(ped)
    local best, bd = nil, RANGE
    for _, e in ipairs(GetGamePool('CPed')) do
        if e ~= ped and IsEntityDead(e) and not Done[e] and isAnimal(e) then
            local d = #(GetEntityCoords(e) - me)
            if d < bd then best, bd = e, d end
        end
    end
    return best
end

local function skinAction(ent)
    local d = MODEL[GetEntityModel(ent)] or {}
    local small = d.group and SMALL[d.group] or false
    if small then return (L() == 'en' and 'Pluck' or 'Depenar'), true end
    return (L() == 'en' and 'Skin' or 'Esfolar'), false
end

-- esfolar / depenar com a animação do jogo
local function doSkin(ent)
    Busy = true
    show(nil)
    local ped, model = PlayerPedId(), GetEntityModel(ent)
    local _, small = skinAction(ent)
    N(0x48FAE038401A2888, ped, ent) -- TASK_LOOT_ENTITY
    local t0, limit = GetGameTimer(), small and 4500 or 16000
    while GetGameTimer() - t0 < limit do
        Wait(200)
        if Done[ent] then break end
        if DoesEntityExist(ent) and isSkinned(ent) then
            Wait(800)
            grant(ent, model)
            CreateThread(function() dropPelt(ped) end)
            break
        end
    end
    -- aves/siri: o jogo depena com a animação dele e não marca como "esfolado".
    -- Sem animação extra: terminou a do jogo, paga e tira a carcaça.
    if not Done[ent] and small and DoesEntityExist(ent) then
        grant(ent, model)
        removeCarcass(ent)
    end
    Busy = false
end

local NativeUntil = 0   -- depois de apertar R: o aviso do jogo volta por uns segundos (pegar do jeito do jogo)
CreateThread(function()
    local target, holdAt = nil, nil
    while true do
        local wait = 300
        local ped = PlayerPedId()
        if Config.Hunt.Enabled and Config.Hunt.Prompt ~= false and not Busy and not (COLC and COLC.uiOpen) and GetGameTimer() > NativeUntil
            and not IsEntityDead(ped) and not IsPedOnMount(ped) and not IsPedInAnyVehicle(ped, false) and not carrying(ped) then
            if not target or not DoesEntityExist(target) or Done[target] or #(GetEntityCoords(target) - GetEntityCoords(ped)) > RANGE + 0.3 then
                target = nearestCarcass(ped)
                holdAt = nil
            end
            if target then
                wait = 0
                N(0xF1622CE88A1946FB) -- _UI_PROMPT_DISABLE_PROMPTS_THIS_FRAME: some o aviso do jogo (o nosso fica no lugar)
                DisableControlAction(0, KEY.pick, true)
                DisableControlAction(0, KEY.skin, true)
                DisableControlAction(0, KEY.name, true)
                local canSkin = not isSkinned(target)
                -- todo bicho morto pode ser pego (o próprio jogo decide se cabe no ombro/mão)
                local canPick = true
                local skinLabel = skinAction(target)
                local rows, rowsData = {}, {}
                if canPick then rows[#rows + 1] = 'R' rowsData[#rowsData + 1] = { label = L() == 'en' and 'Pick up' or 'Pegar', key = 'R' } end
                if canSkin then rows[#rows + 1] = 'E' rowsData[#rowsData + 1] = { label = skinLabel, key = 'E', hold = true } end
                local prog = 0
                if canSkin and IsDisabledControlPressed(0, KEY.skin) then
                    holdAt = holdAt or GetGameTimer()
                    prog = math.min(100, math.floor((GetGameTimer() - holdAt) / HOLD_MS * 100))
                    if prog >= 100 then
                        holdAt = nil
                        local e = target
                        target = nil
                        CreateThread(function() doSkin(e) end)
                    end
                else holdAt = nil end
                if target then
                    show({ ent = target, rows = rows, rowsData = rowsData, name = nameOf(target), prog = math.floor(prog / 10) * 10 })
                    if canPick and IsDisabledControlJustPressed(0, KEY.pick) then
                        local e = target
                        target = nil
                        show(nil)
                        N(0x502EC17B1BED4BFA, ped, e) -- TASK_PICKUP_CARRIABLE_ENTITY (pega do jeito do jogo)
                        Wait(1200)
                        -- não pegou? solta o aviso do jogo por 6 s: o "Pegar" nativo (segurar R) resolve
                        if not carrying(ped) then NativeUntil = GetGameTimer() + 6000 end
                    end
                else show(nil) end
            else show(nil) end
        else
            target = nil
            show(nil)
        end
        Wait(wait)
    end
end)

-- quem esfolar pelo jeito do jogo também recebe
CreateThread(function()
    while true do
        Wait(0)
        if Config.Hunt.Enabled then
            local n = GetNumberOfEvents(0)
            for i = 0, n - 1 do
                if GetEventAtIndex(0, i) == EVENT_LOOT_COMPLETE then
                    local buf = DataView.ArrayBuffer(8 * 3)
                    buf:SetInt32(0, 0) buf:SetInt32(8, 0) buf:SetInt32(16, 0)
                    if N(0x57EC5FA4D4D6AFCA, 0, i, buf:Buffer(), 3) then -- GET_EVENT_DATA
                        local looter, ent, ok = buf:GetInt32(0), buf:GetInt32(8), buf:GetInt32(16)
                        local me = PlayerPedId()
                        if looter == me and ok == 1 and ent ~= 0 and DoesEntityExist(ent) and IsEntityAPed(ent) and not Done[ent] then
                            grant(ent, GetEntityModel(ent))
                            CreateThread(function() dropPelt(me) end)
                        end
                    end
                end
            end
        else Wait(1000) end
    end
end)

-- limpa a lista de bichos já pagos
CreateThread(function()
    while true do
        Wait(60000)
        local now = GetGameTimer()
        for e, t in pairs(Done) do if now - t > 900000 or not DoesEntityExist(e) then Done[e] = nil end end
    end
end)

AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then SendNUIMessage({ action = 'hprompt' }) end end)
