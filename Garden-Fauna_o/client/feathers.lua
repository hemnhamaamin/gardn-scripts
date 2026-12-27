---------------------------------------------------------------------------
-- Garden Fauna · cliente · penas das aves
-- Ave caída: depenar no balão [G] ou pelo próprio loot/pegar do jogo -> Pena de Ave -> prensar no livro
---------------------------------------------------------------------------
local Plucked = {}   -- [ent] = true (já pedido)

local function birdOf(ent)
    if not ent or ent == 0 or not DoesEntityExist(ent) then return nil end
    local sp = GNAT_MODEL_TO_ANIMAL[GetEntityModel(ent)]
    local def = sp and GNAT_ANIMAL_BY_ID[sp]
    if def and def.cat == 'bird' then return def end
end

local function pluck(ent, silent)
    local def = birdOf(ent)
    if not def or Plucked[ent] or Entity(ent).state.gnatPlucked then return end
    Plucked[ent] = true
    if not silent then
        local ped = PlayerPedId()
        TaskTurnPedToFaceEntity(ped, ent, 600)
        Wait(600)
        local A = Config.Anims and Config.Anims.feather or {}
        GC.PlayAnim(A.loop or { scenario = 'WORLD_HUMAN_CROUCH_INSPECT' })
        local ok = GC.Progress(2500, GT('progress_feather'))
        GC.StopAnim()
        if not ok then Plucked[ent] = nil return end
        GC.FinishAnim(A.finish)
    end
    local done = lib.callback.await('gfauna:feather', false, { species = def.id, netId = GC.NetId(ent), ctx = GC.Ctx(ent) })
    if not done then Plucked[ent] = nil end
end

-- loot / carregar do próprio jogo
AddEventHandler('gfauna:nativeLoot', function(initiator, target, success)
    if success and initiator == PlayerPedId() and birdOf(target) then CreateThread(function() pluck(target, true) end) end
end)
AddEventHandler('gfauna:nativeCarry', function(target, carrier)
    if carrier == PlayerPedId() and birdOf(target) and IsEntityDead(target) then CreateThread(function() pluck(target, true) end) end
end)

-- balão nas aves caídas
GC.AddProvider(function(pc)
    local best, bd
    for _, ent in ipairs(GetGamePool('CPed')) do
        if IsEntityDead(ent) and not Plucked[ent] then
            local d = #(GetEntityCoords(ent) - pc)
            if d < 2.2 and (not bd or d < bd) and birdOf(ent) and not Entity(ent).state.gnatPlucked then best, bd = ent, d end
        end
    end
    if not best then return end
    local def = birdOf(best)
    local m = GC.Marks[def.id]
    local known = m and GNAT_Known(m)
    return { id = 'fth' .. best, coords = GetEntityCoords(best), dist = bd, height = 0.3, title = known and GName(def) or '???',
        img = def.featherImg, keys = { { key = 'G', label = GT('interact_feather'), control = Config.Keys.Secondary, fn = function() pluck(best) end } } }
end)
