-- ============================================================================
--  Garden Spawner · Decorar automaticamente
--  Espalha objetos do conjunto escolhido nos pisos que a câmera está vendo:
--  mais perto das paredes e cantos, em pequenos montes, sem encostar no que já existe.
--  Tudo entra numa camada própria e é um passo só no desfazer (Ctrl+Z).
-- ============================================================================
local U, S, E, H = GS.U, GS.S, GS.E, GS.H

-- Conjuntos (kits). Cada grupo pode ser ligado/desligado na interface.
-- Sem tecidos/trapos: são planos de um lado só e somem dependendo do ângulo.
local function M(s) local t = {} for w in s:gmatch('%S+') do t[#t + 1] = w end return t end
GS.DecorPresets = {
    dungeon = {
        order = 1, maxSize = 2.5, floorR = 0.45,
        label = { pt = 'Masmorra abandonada', en = 'Abandoned dungeon' },
        layer = { pt = 'Decoração · Masmorra', en = 'Decor · Dungeon' },
        cats = {
            { id = 'bones', w = 16, cluster = { 2, 5 }, r = 0.9, label = { pt = 'Ossos soltos', en = 'Loose bones' },
              models = M'p_boneshuman01x p_boneshuman02x p_boneshuman03x p_boneshuman04x p_boneshuman05x p_carcassbonesrat01x p_carcassbonessm01x p_dogbone01x' },
            { id = 'skulls', w = 8, cluster = { 1, 4 }, r = 0.7, label = { pt = 'Crânios e partes', en = 'Skulls and parts' },
              models = M'p_humanskull01x p_humanskull02x p_humanskeleton02x_arml p_humanskeleton02x_legl p_humanskeleton02x_thighr p_humanskeleton02x_forearmr p_humanskeleton02x_handr p_humanskeleton02x_footr p_humanskeleton02x_calfr p_humanskeleton02x_upperarmr p_humanskeleton02x_torso' },
            { id = 'skeletons', w = 3, label = { pt = 'Esqueletos inteiros', en = 'Full skeletons' },
              models = M'p_bonesskeleton01x p_bonesskeleton02x p_bonesskeleton03x p_bonesskeleton04x s_male_skeleton01 s_male_skeleton02 s_male_skeleton03 s_male_skeleton04' },
            { id = 'bonepiles', w = 3, label = { pt = 'Montes de ossos', en = 'Bone piles' },
              models = M'p_spookyskulls01x p_spookyskulls02x p_spookyskulls03x p_spookyskulls05x p_carcassbonesmd01x p_carcassboneslg01x' },
            { id = 'chains', w = 7, cluster = { 1, 2 }, r = 0.5, label = { pt = 'Correntes e grilhões', en = 'Chains and shackles' },
              models = M'p_cs_shackleleg01x p_cs_shackleleg02x p_cs_shackleleg03x p_cs_shackleleg04x p_cs_shackleleg05x p_cs_shacklewrist01x p_cs_shacklewrist02x s_shackle01x s_shackle02x p_cs_chain01x p_cs_chainlink01x p_cs_chainlink02x' },
            { id = 'debris', w = 12, cluster = { 1, 3 }, r = 1.2, label = { pt = 'Entulho', en = 'Debris' },
              models = M'p_debrispile01x p_debrispile02x p_debrispile03x p_debrispile04x new_p_debrispilestd01x_static new_p_debrispilestd02x_static new_p_debrispilestd03x_static new_p_debrispilestd04x_static p_debris01x p_debris02x p_debris03x p_debris07x p_debris08x p_cratedamagedebris01x' },
            { id = 'boards', w = 10, cluster = { 2, 4 }, r = 1.0, label = { pt = 'Tábuas e gravetos', en = 'Boards and sticks' },
              models = M'p_debrisboard01x p_debrisboard02x p_debrisboard03x p_debrisboard04x p_debrisboard05x p_debrisboard06x p_debrisboard07x p_debrisboard08x p_debrisboard09x p_debrisboard10x p_debrisboard11x p_debrisboard12x p_plankbrk_01a brokensticks_aa brokensticks_ab' },
            { id = 'rubble', w = 9, cluster = { 1, 4 }, r = 1.0, label = { pt = 'Pedras caídas', en = 'Fallen stones' },
              models = M'gua_rubble_rock_01 gua_rubble_rock_02 gua_rubble_rock_03 gua_rubble_rock_04' },
            { id = 'straw', w = 5, label = { pt = 'Palha', en = 'Straw' },
              models = M'p_haypile01x p_haypile02x p_haypile03x p_cs_haypiece01x' },
            { id = 'junk', w = 7, cluster = { 1, 3 }, r = 0.7, label = { pt = 'Lixo e cacos', en = 'Junk and shards' },
              models = M'p_brokenbeerbottle01x p_potsbroken02 p_potsbroken03 p_brokenparts02x w_melee_brokensword01 s_scrap_metal01x p_bucket01x p_bucket03x p_ashbucket01x' },
        },
    },
    broken = {
        order = 2, maxSize = 3.0, floorR = 0.5,
        label = { pt = 'Coisas quebradas', en = 'Broken things' },
        layer = { pt = 'Decoração · Quebrados', en = 'Decor · Broken' },
        cats = {
            { id = 'furniture', w = 6, label = { pt = 'Móveis quebrados', en = 'Broken furniture' },
              models = M'p_chairbroken01x p_benchbroken02x s_lootablecampcase_broken s_cratejunk01x' },
            { id = 'pots', w = 8, cluster = { 1, 3 }, r = 0.7, label = { pt = 'Potes e garrafas quebrados', en = 'Broken pots and bottles' },
              models = M'p_potsbroken02 p_potsbroken03 new_p_potsbrokenstd02_static new_p_potsbrokenstd03_static p_brokenbeerbottle01x' },
            { id = 'boards', w = 10, cluster = { 2, 4 }, r = 1.0, label = { pt = 'Tábuas e gravetos', en = 'Boards and sticks' },
              models = M'p_debrisboard01x p_debrisboard03x p_debrisboard05x p_debrisboard07x p_debrisboard09x p_debrisboard11x p_plankbrk_01a brokensticks_aa brokensticks_ab' },
            { id = 'parts', w = 7, cluster = { 1, 2 }, r = 0.8, label = { pt = 'Peças e caixotes rachados', en = 'Parts and split crates' },
              models = M'p_brokenparts02x p_cratedamagedebris01x w_melee_brokensword01' },
            { id = 'wheels', w = 4, label = { pt = 'Rodas soltas', en = 'Loose wheels' },
              models = M'p_bea_brokencoach_wheel p_cs_wagonwheel01x p_wagonwheel01' },
            { id = 'graves', w = 2, label = { pt = 'Lápides quebradas', en = 'Broken gravestones' },
              models = M'p_gravestonebroken01x p_gravestonebroken02x p_gravestonebroken05x' },
        },
    },
    wagons = {
        order = 3, maxSize = 9.0, floorR = 1.3, spacing = 3.5,
        label = { pt = 'Carroças e rodas', en = 'Wagons and wheels' },
        layer = { pt = 'Decoração · Carroças', en = 'Decor · Wagons' },
        cats = {
            { id = 'wagons', w = 4, label = { pt = 'Carroças quebradas', en = 'Broken wagons' },
              models = M'p_wagonbroken01x p_wagonbroken02x p_brokenwagon01x p_cs_wagon02xbroken' },
            { id = 'wheels', w = 6, cluster = { 1, 2 }, r = 1.2, label = { pt = 'Rodas', en = 'Wheels' },
              models = M'p_wagonwheel01 p_cs_wagonwheel01x p_stagecoachwheel01x p_bea_brokencoach_wheel' },
            { id = 'barrows', w = 4, label = { pt = 'Carrinhos de mão', en = 'Wheelbarrows' },
              models = M'p_wheelbarrow01x p_wheelbarrow02x p_wheelbarrow03x p_wheelbarrel01x' },
        },
    },
    crates = {
        order = 4, maxSize = 3.0, floorR = 0.6, spacing = 1.0,
        label = { pt = 'Caixas, barris e sacos', en = 'Crates, barrels and sacks' },
        layer = { pt = 'Decoração · Caixas', en = 'Decor · Crates' },
        cats = {
            { id = 'crates', w = 8, cluster = { 1, 3 }, r = 1.2, label = { pt = 'Caixotes', en = 'Crates' },
              models = M'p_crate01x p_crate02x p_crate012x p_crate03b p_crate03c p_crate03d s_cratejunk01x' },
            { id = 'boxes', w = 6, cluster = { 1, 2 }, r = 0.9, label = { pt = 'Caixas e baús velhos', en = 'Old boxes' },
              models = M'p_boxlrgbirch01x p_boxmedcharred01x p_boxmedburied01x p_boxgroup01x p_boxgroup02x p_boxgroup03x p_boxsmlbirch01x' },
            { id = 'barrels', w = 7, cluster = { 1, 3 }, r = 1.0, label = { pt = 'Barris', en = 'Barrels' },
              models = M'p_barrel02x p_barrel03x p_barrel04x p_barrel05x p_barrel06x p_barrel09x' },
            { id = 'sacks', w = 6, cluster = { 1, 3 }, r = 0.8, label = { pt = 'Sacos', en = 'Sacks' },
              models = M'p_sack04x p_sack05x p_sack06x p_sack07x p_sack_01x p_sack_02x p_floursack01x p_cs_sacklarge01x' },
        },
    },
    trash = {
        order = 5, maxSize = 1.5, floorR = 0.3, spacing = 0.5,
        label = { pt = 'Lixo', en = 'Trash' },
        layer = { pt = 'Decoração · Lixo', en = 'Decor · Trash' },
        cats = {
            { id = 'cans', w = 8, cluster = { 1, 4 }, r = 0.7, label = { pt = 'Latas', en = 'Cans' },
              models = M'p_can01x p_can02x p_can03x p_can04x p_can05x p_can06x p_can07x p_can08x p_can09x p_can10x p_can11x p_canempty09x p_canempty11x p_tincan01x p_tincan02x' },
            { id = 'bottles', w = 8, cluster = { 1, 3 }, r = 0.6, label = { pt = 'Garrafas', en = 'Bottles' },
              models = M'p_bottle001x p_bottle002x p_bottle003x p_bottle004x p_bottle005x p_bottle006x p_bottle007x p_bottle008x p_bottle009x p_bottle010x p_bottlebeer01x p_brokenbeerbottle01x' },
            { id = 'kitchen', w = 4, label = { pt = 'Panelas e baldes', en = 'Pots and buckets' },
              models = M'p_pan01x p_pot01x p_cs_pot01x p_kettle01x p_bucket01x p_ashbucket01x' },
            { id = 'scrap', w = 6, cluster = { 1, 3 }, r = 0.8, label = { pt = 'Sucata e entulho miúdo', en = 'Scrap and small debris' },
              models = M's_scrap_metal01x p_debris01x p_debris02x p_debris03x p_brokenparts02x' },
        },
    },
}

-- lista para a interface (conjuntos e grupos com nome no idioma)
function GS.decorList(lang)
    local out = {}
    for id, p in pairs(GS.DecorPresets) do
        local cats = {}
        for _, c in ipairs(p.cats) do cats[#cats + 1] = { id = c.id, label = c.label[lang] or c.label.pt, n = #c.models } end
        out[#out + 1] = { id = id, order = p.order or 99, label = p.label[lang] or p.label.pt, cats = cats }
    end
    table.sort(out, function(a, b) return a.order < b.order end)
    return out
end

local function activeCats(preset, enabled)
    if type(enabled) ~= 'table' or #enabled == 0 then return preset.cats end
    local on, list = {}, {}
    for _, id in ipairs(enabled) do on[id] = true end
    for _, c in ipairs(preset.cats) do if on[c.id] then list[#list + 1] = c end end
    return list
end

-- piso de verdade em volta (não é topo de muro, mureta, beirada nem degrau quebrado)
local function floorOk(pos, r, skip)
    local me = PlayerPedId()
    for i = 0, 3 do
        local a = i * math.pi / 2 + math.pi / 4
        local q = pos + vector3(math.cos(a) * r, math.sin(a) * r, 0.0)
        local hit, p2, n2, ent = U.raycast(q + vector3(0.0, 0.0, 0.5), q - vector3(0.0, 0.0, 0.6), me, -1)
        if not hit or n2.z < 0.82 or math.abs(p2.z - pos.z) > 0.18 or (skip and skip[ent]) then return false end
    end
    return true
end

local function settle(uid, on)
    if not on then return end
    local ent = E.handle(uid)
    if ent and DoesEntityExist(ent) then
        Citizen.InvokeNative(0x58A850EAEE20FAA3, ent, true)   -- PLACE_OBJECT_ON_GROUND_PROPERLY
        FreezeEntityPosition(ent, true)
        E.readTransform(uid)
    end
end

local function pickCat(cats)
    local total = 0
    for _, c in ipairs(cats) do total = total + c.w end
    local r = math.random() * total
    for _, c in ipairs(cats) do
        r = r - c.w
        if r <= 0 then return c end
    end
    return cats[1]
end

-- encostado em parede? (raios curtos na horizontal, um pouco acima do chão)
local function wallNear(pos, dist, skip)
    local o = pos + vector3(0.0, 0.0, 0.35)
    for i = 0, 7 do
        local a = i * math.pi / 4
        local hit, _, n, ent = U.raycast(o, o + vector3(math.cos(a) * dist, math.sin(a) * dist, 0.0), PlayerPedId(), -1)
        if hit and math.abs(n.z) < 0.5 and not (skip and skip[ent]) then return true end
    end
    return false
end

local function farFromAll(list, p, d)
    local d2 = d * d
    for i = #list, 1, -1 do
        local q = list[i]
        local dx, dy, dz = q.x - p.x, q.y - p.y, q.z - p.z
        if dx * dx + dy * dy < d2 and math.abs(dz) < 1.5 then return false end
    end
    return true
end

local function layerFor(preset, lang)
    local name = preset.layer[lang] or preset.layer.pt
    for _, l in ipairs(S.layers) do if l.name == name then return l.id end end
    local keep = S.activeLayer
    GS.layerOp('add', { name = name })
    local id = S.activeLayer
    S.activeLayer = keep
    return id
end

local function okSize(model, maxSize)
    local mn, mx = U.dims(model)
    return (mx.x - mn.x) <= maxSize and (mx.y - mn.y) <= maxSize and (mx.z - mn.z) <= maxSize * 1.2
end

-- coloca um montinho do grupo a partir de um ponto de piso
local function placeCluster(spot, cat, ctx)
    local k = cat.cluster and math.random(cat.cluster[1], cat.cluster[2]) or 1
    local n = 0
    for i = 1, k do
        if #ctx.created >= ctx.target then break end
        local pos = spot
        if i > 1 then
            local a, rr = math.random() * math.pi * 2, (cat.r or 0.8) * (0.3 + math.random() * 0.7)
            local s = spot + vector3(math.cos(a) * rr, math.sin(a) * rr, 0.0)
            local h2, p2, n2, e2 = U.raycast(s + vector3(0.0, 0.0, 0.8), s - vector3(0.0, 0.0, 1.2), PlayerPedId(), -1)
            pos = (h2 and n2.z > 0.82 and not ctx.skip[e2]) and p2 or nil
            if pos and ctx.floorOnly and not floorOk(pos, math.min(ctx.floorR, 0.35), ctx.skip) then pos = nil end
        end
        if pos and farFromAll(ctx.taken, pos, ctx.spacing * (i > 1 and 0.6 or 1.0)) then
            local name = cat.models[math.random(#cat.models)]
            local model = GetHashKey(name)
            if not ctx.bad[model] and U.loadModel(model, 8000) and okSize(model, ctx.maxSize) then
                local mn = U.dims(model)
                local uid = E.create('object', model, name, vector3(pos.x, pos.y, pos.z - mn.z - 0.01), vector3(0.0, 0.0, math.random() * 360.0), { layer = ctx.layer })
                if uid then
                    settle(uid, ctx.ground)
                    ctx.created[#ctx.created + 1] = uid
                    ctx.taken[#ctx.taken + 1] = { x = pos.x, y = pos.y, z = pos.z }
                    local h = E.handle(uid) if h then ctx.skip[h] = true end
                    n = n + 1
                end
            else
                ctx.bad[model] = true
            end
        end
    end
    return n
end

local function newCtx(preset, p, target)
    local ctx = {
        created = {}, taken = {}, skip = {}, bad = {}, target = target,
        layer = layerFor(preset, p.lang or Config.Language),
        spacing = math.max(tonumber(p.spacing) or 0.6, preset.spacing or 0.0),
        maxSize = preset.maxSize or 2.5, floorR = preset.floorR or 0.45,
        floorOnly = p.floorOnly ~= false, ground = p.ground ~= false,
        cats = activeCats(preset, p.cats),
        wall = math.max(0.0, math.min(1.0, tonumber(p.wall) or 0.0)),
    }
    for _, rec in pairs(S.db) do ctx.taken[#ctx.taken + 1] = rec.pos end
    for _, uid in ipairs(S.order) do local h = E.handle(uid) if h then ctx.skip[h] = true end end
    return ctx
end

local function finish(ctx)
    if #ctx.created > 0 then
        local snaps = {}
        for _, uid in ipairs(ctx.created) do snaps[#snaps + 1] = E.snapshot(uid) end
        H.push({ t = 'create', snaps = snaps })
        GS.markDb()
        if GS.sendHistory then GS.sendHistory() end
    end
end

-- aceita o ponto? (chão de verdade + preferência por parede, se o usuário quiser)
local function acceptSpot(ctx, pos)
    if ctx.floorOnly and not floorOk(pos, ctx.floorR, ctx.skip) then return false end
    if ctx.wall <= 0.01 then return true end
    local nearWall = wallNear(pos, 1.6, ctx.skip)
    return nearWall or math.random() > ctx.wall
end

-- p = { preset, cats = {ids}, count, spacing, wall (0-1), floorOnly, ground, lang }
function GS.decorate(p)
    p = p or {}
    local preset = GS.DecorPresets[p.preset or 'dungeon']
    if not preset then return 0, 'preset' end
    local cfg = Config.Decor or {}
    local maxProject = cfg.MaxProject or 1000
    local room = maxProject - GS.count()
    if room <= 0 then return 0, 'full', GS.count(), maxProject end
    local target = math.min(tonumber(p.count) or 40, room, 300)
    local ctx = newCtx(preset, p, target)
    if #ctx.cats == 0 then return 0, 'no_cats', GS.count(), maxProject end
    local range = cfg.Range or 60.0
    local camRot = vector3(S.camPitch, 0.0, S.camYaw)
    local tries = 0
    while #ctx.created < target and tries < target * 40 do
        tries = tries + 1
        local nx, ny = 0.04 + math.random() * 0.92, 0.2 + math.random() * 0.78
        local from, dir = U.screenRay(S.camPos, camRot, S.fov, S.aspect, nx, ny, S.fovHorizontal)
        local hit, pos, n, ent = U.raycast(from, from + dir * range, PlayerPedId(), -1)
        if hit and n.z > 0.82 and not ctx.skip[ent] and farFromAll(ctx.taken, pos, ctx.spacing * 1.6) and acceptSpot(ctx, pos) then
            placeCluster(pos, pickCat(ctx.cats), ctx)
        end
        if tries % 6 == 0 then Wait(0) end
    end
    finish(ctx)
    return #ctx.created, nil, GS.count(), maxProject
end

-- Decorar a área inteira do projeto (todos os andares, sem depender da câmera):
-- desce raios em colunas e acha cada piso (embaixo de pontes também). Só vale piso
-- com teto em cima (lado de dentro) e com espaço livre para uma pessoa.
function GS.decorateArea(p)
    p = p or {}
    local preset = GS.DecorPresets[p.preset or 'dungeon']
    if not preset then return 0, 'preset' end
    local cfg = Config.Decor or {}
    local maxProject = cfg.MaxProject or 1000
    local room = maxProject - GS.count()
    if room <= 0 then return 0, 'full', GS.count(), maxProject end
    local target = math.min(tonumber(p.count) or room, room)
    local ctx = newCtx(preset, p, target)

    local mn, mx
    for _, rec in pairs(S.db) do
        if rec.layer ~= ctx.layer then
            local q = rec.pos
            if not mn then mn = { x = q.x, y = q.y, z = q.z } mx = { x = q.x, y = q.y, z = q.z }
            else
                mn.x, mn.y, mn.z = math.min(mn.x, q.x), math.min(mn.y, q.y), math.min(mn.z, q.z)
                mx.x, mx.y, mx.z = math.max(mx.x, q.x), math.max(mx.y, q.y), math.max(mx.z, q.z)
            end
        end
    end
    if not mn then return 0, 'no_area' end
    local m = tonumber(p.margin) or 12.0
    mn.x, mn.y, mx.x, mx.y = mn.x - m, mn.y - m, mx.x + m, mx.y + m
    local zTop, zBot = mx.z + 10.0, mn.z - 15.0
    local step, me = 1.3, PlayerPedId()
    local floors, rays = {}, 0
    for x = mn.x, mx.x, step do
        for y = mn.y, mx.y, step do
            local cx, cy = x + (math.random() - 0.5) * step, y + (math.random() - 0.5) * step
            local z = zTop
            for _ = 1, 8 do
                local hit, pos, n, ent = U.raycast(vector3(cx, cy, z), vector3(cx, cy, zBot), me, -1)
                rays = rays + 1
                if not hit then break end
                if n.z > 0.82 and not ctx.skip[ent] then
                    local o = pos + vector3(0.0, 0.0, 0.15)
                    local blocked = U.raycast(o, o + vector3(0.0, 0.0, 1.7), me, -1)
                    local roof = U.raycast(o, o + vector3(0.0, 0.0, 120.0), me, -1)
                    rays = rays + 2
                    if not blocked and roof then floors[#floors + 1] = pos end
                end
                z = pos.z - 0.25
                if z <= zBot then break end
            end
            if rays % 60 < 3 then Wait(0) end
        end
    end
    if #floors == 0 then return 0, 'no_floor' end
    for i = #floors, 2, -1 do local j = math.random(i) floors[i], floors[j] = floors[j], floors[i] end
    for _, pos in ipairs(floors) do
        if #ctx.created >= target then break end
        if farFromAll(ctx.taken, pos, ctx.spacing * 1.8) and acceptSpot(ctx, pos) then
            placeCluster(pos, pickCat(ctx.cats), ctx)
            Wait(0)
        end
    end
    finish(ctx)
    return #ctx.created, nil, GS.count(), maxProject, #floors
end

-- ---------------------------------------------------------------------------
-- Comandos (com o editor aberto):
--   /gspawner_decorar [qtd]                  espalha no que a câmera vê
--   /gspawner_decorar_area [qtd] [margem]    espalha na área inteira do projeto
--   /gspawner_abrir nome do projeto          carrega um projeto salvo (substitui)
-- ---------------------------------------------------------------------------
local CMD = Config.Command or 'gspawner'
local running = false
local function say(msg) print('[Garden Spawner] ' .. msg) if GS.toast then GS.toast('t_raw', 'info', { m = msg }) end end

RegisterCommand(CMD .. '_decorar', function(_, args)
    if not S.open then return say('abra o editor primeiro') end
    if running then return say('já está espalhando, aguarde') end
    running = true
    CreateThread(function()
        local n, err, total, max = GS.decorate({ count = tonumber(args[1]) or 60, preset = args[2] })
        running = false
        say(err and ('nada colocado (' .. err .. ')') or ('%d objetos · projeto %d / %d'):format(n, total, max))
    end)
end, false)

RegisterCommand(CMD .. '_decorar_area', function(_, args)
    if not S.open then return say('abra o editor primeiro') end
    if running then return say('já está espalhando, aguarde') end
    running = true
    say('procurando os pisos da área do projeto...')
    CreateThread(function()
        local n, err, total, max, floors = GS.decorateArea({ count = tonumber(args[1]), margin = tonumber(args[2]), preset = args[3] })
        running = false
        say(err and ('nada colocado (' .. err .. ')') or ('%d objetos em %d pontos de piso · projeto %d / %d'):format(n, floors or 0, total, max))
    end)
end, false)

RegisterCommand(CMD .. '_abrir', function(_, args)
    local name = table.concat(args, ' ')
    if name == '' then return say('uso: /' .. CMD .. '_abrir nome do projeto') end
    GS.server('list', { kind = 'project' }, function(r)
        local id
        for _, it in ipairs((r and r.list) or {}) do if (it.name or ''):lower() == name:lower() then id = it.id end end
        if not id then return say('projeto não encontrado: ' .. name) end
        GS.server('get', { id = id }, function(g)
            if not g or not g.ok then return say('não deu para abrir: ' .. name) end
            CreateThread(function()
                H.clear()
                local created = E.loadProject(g.record.data or {}, { replace = true })
                S.projectName = g.record.name
                S.dirty = false
                GS.markDb()
                say(('projeto %s aberto (%d objetos)'):format(g.record.name, #created))
            end)
        end)
    end)
end, false)
