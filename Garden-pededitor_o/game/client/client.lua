-- ============================================================================
--  Garden Studios - Ped Editor (client)
-- ============================================================================
local N = Citizen.InvokeNative

local state = {
    open = false,
    cam = nil,
    camPos = vector3(0.0, 0.0, 0.0),
    pitch = 0.0,
    yaw = 0.0,
    fov = 45.0,
    camControl = false,
    fast = false,
    keys = {},
    walkMode = false,
    armsOpen = false,
    baseHeading = 0.0,
    headingOffset = 0.0,
    radarWasOn = true,
    timeOverride = false,
    weatherOverride = false,
    watchUntil = 0,
}

-- ----------------------------------------------------------------------------
-- Helpers
-- ----------------------------------------------------------------------------
local function u32(v)
    v = math.tointeger(v) or 0
    return v & 0xFFFFFFFF
end

local function hex(v)
    return string.format("0x%08X", u32(v))
end

-- Accepts: number, "123", "0xABC", "name_0xABC" (Codex format) or a plain name
local function parseHash(v)
    if v == nil then return 0 end
    if type(v) == "number" then return math.tointeger(v) or 0 end
    if type(v) ~= "string" then return 0 end
    v = v:gsub("^%s+", ""):gsub("%s+$", "")
    if v == "" or v == "0" then return 0 end
    local tail = v:match("_0[xX](%x+)$")
    if tail then return tonumber(tail, 16) or 0 end
    local h = v:match("^0[xX](%x+)$")
    if h then return tonumber(h, 16) or 0 end
    if v:match("^%-?%d+$") then return math.tointeger(tonumber(v)) or 0 end
    return GetHashKey(v)
end

local function clamp(v, a, b)
    if v < a then return a elseif v > b then return b end
    return v
end

-- ----------------------------------------------------------------------------
-- Manequim: um ped na frente do jogador para editar sem trocar o próprio ped.
-- Mannequin: a ped in front of the player to edit without changing your own ped.
-- ----------------------------------------------------------------------------
local mannequin = nil
local function EP()
    if mannequin and DoesEntityExist(mannequin) then return mannequin end
    return PlayerPedId()
end

local function waitPedReady(ped, timeout)
    local limit = GetGameTimer() + (timeout or Config.PedReadyTimeout)
    while not N(0xA0BC8FAED8CFEB3C, ped) do -- IS_PED_READY_TO_RENDER
        if GetGameTimer() > limit then return false end
        Wait(0)
    end
    return true
end

-- Refresh sequence for metaped components
local function updateVariation(ped)
    N(0x704C908E9C405136, ped)                              -- component loading (paired with the two below)
    N(0xCC8CA3E88256E58F, ped, false, true, true, true, false) -- _UPDATE_PED_VARIATION
    N(0xAAB86462966168CE, ped, true)                        -- _SET_ACTIVE_META_PED_COMPONENTS_UPDATED
end

-- Commits the pending metaped changes and waits until the game has finished loading them.
-- The ready check must come AFTER the update: checked before, it still says "ready" from the
-- previous state and the next change lands while the ped is half loaded (the ped turns invisible).
local function settle(ped, timeout)
    updateVariation(ped)
    Wait(30)
    return waitPedReady(ped, timeout)
end

-- True when the ped is loaded and has something to draw
local function pedVisible(ped)
    if not DoesEntityExist(ped) then return false end
    if not N(0xA0BC8FAED8CFEB3C, ped) then return false end -- IS_PED_READY_TO_RENDER
    local n = N(0x90403E8107B60E81, ped, Citizen.ResultAsInteger()) or 0 -- _GET_NUM_COMPONENTS_IN_PED
    return n > 0
end

local function equipPreset(ped, preset)
    N(0x77FF8D35EEC6BBC4, ped, math.tointeger(tonumber(preset) or 0) or 0, false) -- _EQUIP_META_PED_OUTFIT_PRESET
end

local function isMpPed(ped)
    local model = GetEntityModel(ped)
    return model == GetHashKey("mp_male") or model == GetHashKey("mp_female")
end

-- Custom peds built on the MP skeleton (ex.: cs_marcela, MetaPed type MPT_FEMALE) accept MP shop items.
-- _GET_META_PED_TYPE: 0 = male, 1 = female (adults). Used only for shop items, never for MP creator data.
-- Peds custom em esqueleto MP (ex.: cs_marcela) aceitam itens da loja MP. Só para itens de loja.
local function isHumanMeta(ped)
    local t = N(0xEC9A1261BF0CE510, ped, Citizen.ResultAsInteger())
    return t == 0 or t == 1
end

local function shopMp(ped)
    return isMpPed(ped) or isHumanMeta(ped)
end

-- ----------------------------------------------------------------------------
-- NPC "doador": um NPC escondido debaixo do mapa mantém carregadas as texturas das peças dele.
-- Sem ele, peças de NPC num ped custom ficam INVISÍVEIS. Os doadores que o look atual usa ficam
-- vivos também depois de fechar o editor (antes eram apagados e o ped sumia).
-- NPC "donor": a hidden NPC keeps its pieces' textures loaded. Without it NPC pieces turn invisible.
-- ----------------------------------------------------------------------------
local donors = {}          -- [key] = { model, outfit, ped, t }
local needed = {}          -- [key] = true (pieces worn right now)
local function donorKey(model, outfit) return tostring(u32(model)) .. ":" .. tostring(math.tointeger(tonumber(outfit) or 0) or 0) end
local function killPed(ped)
    if ped and DoesEntityExist(ped) then DeletePed(ped) if DoesEntityExist(ped) then DeleteEntity(ped) end end
end
local function trimDonors()
    local max = math.max(0, math.tointeger(tonumber(Config.MaxNpcDonors) or 12) or 12)
    local list = {}
    for k, d in pairs(donors) do if not needed[k] then list[#list + 1] = { k = k, t = d.t } end end
    table.sort(list, function(a, b) return a.t < b.t end)
    local total = 0 for _ in pairs(donors) do total = total + 1 end
    local i = 1
    while total > max and list[i] do
        killPed(donors[list[i].k].ped)
        donors[list[i].k] = nil
        total = total - 1
        i = i + 1
    end
end
function keepDonor(model, ped, outfit)
    if Config.KeepNpcTextures == false then killPed(ped) return end
    local k = donorKey(model, outfit)
    if donors[k] and donors[k].ped ~= ped then killPed(donors[k].ped) end
    donors[k] = { model = model, outfit = outfit or 0, ped = ped, t = GetGameTimer() }
    trimDonors()
end

-- cria um ped escondido debaixo do jogador / spawns a hidden ped under the player
local function spawnHidden(model, outfit)
    if model == 0 or not IsModelInCdimage(model) or not IsModelValid(model) then return nil end
    RequestModel(model)
    local limit = GetGameTimer() + Config.ModelLoadTimeout
    while not HasModelLoaded(model) do
        if GetGameTimer() > limit then SetModelAsNoLongerNeeded(model) return nil end
        Wait(10)
    end
    local p = GetEntityCoords(PlayerPedId())
    local npc = CreatePed(model, p.x, p.y, p.z - 25.0, 0.0, false, false, false, false)
    SetModelAsNoLongerNeeded(model)
    if not npc or npc == 0 or not DoesEntityExist(npc) then return nil end
    SetEntityAsMissionEntity(npc, true, true) -- o jogo nao apaga sozinho / never auto-cleaned
    SetEntityVisible(npc, false)
    SetEntityCollision(npc, false, false)
    FreezeEntityPosition(npc, true)
    SetEntityInvincible(npc, true)
    SetBlockingOfNonTemporaryEvents(npc, true)
    waitPedReady(npc, 3000)
    equipPreset(npc, outfit or 0)
    settle(npc, 3000)
    return npc
end

-- garante o doador de um NPC/outfit / makes sure the donor of an NPC/outfit exists
local function ensureDonor(model, outfit)
    if Config.KeepNpcTextures == false then return true end
    local m = parseHash(model)
    if m == 0 then return false end
    local k = donorKey(m, outfit)
    local d = donors[k]
    if d and DoesEntityExist(d.ped) then d.t = GetGameTimer() return true end
    local ped = spawnHidden(m, outfit)
    if not ped then return false end
    donors[k] = { model = m, outfit = outfit or 0, ped = ped, t = GetGameTimer() }
    return true
end

-- de onde a peça veio / where a piece came from (srcModel + srcOutfit, ou "modelo #3" antigo)
local function srcOf(t)
    if type(t) ~= "table" then return nil end
    local model, outfit = t.srcModel, tonumber(t.srcOutfit)
    if (not model or model == "") and type(t.src) == "string" then
        local m, o = t.src:match("^(%S+)%s*#(%d+)")
        model, outfit = m, tonumber(o)
    end
    if not model or model == "" then return nil end
    return model, math.tointeger(outfit or 0) or 0
end

-- carrega os doadores das peças e marca como "em uso" / loads donors for the pieces and marks them in use
local shareSig = nil
local function useDonors(tags, replace)
    if replace then needed = {} end
    local share = {}
    for _, t in ipairs(tags or {}) do
        if not t.hidden then
            local m, o = srcOf(t)
            if m then
                ensureDonor(m, o)
                needed[donorKey(parseHash(m), o)] = true
            end
        end
    end
    for k, d in pairs(donors) do if needed[k] then share[#share + 1] = { m = d.model, o = d.outfit } end end
    trimDonors()
    -- os outros jogadores também carregam esses doadores (senão você some para eles)
    local sig = json.encode(share)
    if Config.ShareDonors ~= false and sig ~= shareSig then
        shareSig = sig
        LocalPlayer.state:set("gpeDonors", #share > 0 and share or nil, true)
    end
end

-- fechar o editor: só sai quem o look não usa / closing: only donors the look does not use go away
local function clearDonors(all)
    for k, d in pairs(donors) do
        if all or not needed[k] then killPed(d.ped) donors[k] = nil end
    end
    if all then needed = {} LocalPlayer.state:set("gpeDonors", nil, true) shareSig = nil end
end
AddEventHandler("onResourceStop", function(res) if res == GetCurrentResourceName() then clearDonors(true) end end)

-- doadores dos OUTROS jogadores (para eles não ficarem invisíveis na sua tela)
-- donors of OTHER players (so they do not turn invisible on your screen)
local remote = {}   -- [key] = { ped, seen }
CreateThread(function()
    while true do
        Wait(2000)
        if Config.ShareDonors ~= false then
            local me = GetEntityCoords(PlayerPedId())
            local want = {}
            for _, pl in ipairs(GetActivePlayers()) do
                if pl ~= PlayerId() then
                    local ped = GetPlayerPed(pl)
                    local list = Player(GetPlayerServerId(pl)).state.gpeDonors
                    if type(list) == "table" and DoesEntityExist(ped) and #(GetEntityCoords(ped) - me) < 250.0 then
                        for _, d in ipairs(list) do
                            local m = math.tointeger(tonumber(d.m)) or 0
                            if m ~= 0 then want[donorKey(m, d.o)] = { m = m, o = d.o } end
                        end
                    end
                end
            end
            for k, d in pairs(want) do
                if not donors[k] and not (remote[k] and DoesEntityExist(remote[k].ped)) then
                    local ped = spawnHidden(d.m, d.o)
                    if ped then remote[k] = { ped = ped } end
                end
            end
            for k, r in pairs(remote) do
                if not want[k] then killPed(r.ped) remote[k] = nil end
            end
        end
    end
end)
AddEventHandler("onResourceStop", function(res) if res == GetCurrentResourceName() then for _, r in pairs(remote) do killPed(r.ped) end end end)

-- ----------------------------------------------------------------------------
-- Job queue: every ped change runs one at a time, so two clicks never fight
-- over the same ped (a common source of crashes and half-applied outfits).
-- ----------------------------------------------------------------------------
local jobs = {}
local jobRunning = false
-- key: pedidos repetidos do mesmo tipo (arrastar controle, passar peças rápido) viram um só,
-- o último. Assim o boneco não é refeito 30 vezes por segundo (cada troca vai pela rede).
local function queue(fn, cb, key)
    if key then
        for _, j in ipairs(jobs) do
            if j.key == key then
                local old = j.cb
                j.fn, j.cb = fn, cb
                if old then old({ ok = true, merged = true }) end
                return
            end
        end
    end
    jobs[#jobs + 1] = { fn = fn, cb = cb, key = key }
end

-- controles deslizantes que mexem direto no boneco: no máximo 1 aplicação a cada 120 ms (sempre a última)
local thrNext, thrPend = {}, {}
local function throttle(key, fn)
    thrPend[key] = fn
    if thrNext[key] then return end
    thrNext[key] = true
    CreateThread(function()
        while thrPend[key] do
            local f = thrPend[key]; thrPend[key] = nil
            pcall(f)
            Wait(120)
        end
        thrNext[key] = nil
    end)
end

CreateThread(function()
    while true do
        if #jobs > 0 then
            local job = table.remove(jobs, 1)
            jobRunning = true
            local ok, res = pcall(job.fn)
            jobRunning = false
            if ok then
                if type(res) ~= "table" then res = { ok = true } end
                if res.ok == nil then res.ok = true end
            else
                print(("^1[Garden Ped Editor]^7 %s"):format(tostring(res)))
                res = { ok = false, err = tostring(res) }
            end
            if job.cb then job.cb(res) end
            Wait(0)
        else
            Wait(50)
        end
    end
end)

-- ----------------------------------------------------------------------------
-- Ped operations
-- ----------------------------------------------------------------------------
local function pedInfo(ped)
    return {
        model = hex(GetEntityModel(ped)),
        outfits = N(0x10C70A515BC03707, ped, Citizen.ResultAsInteger()) or 0, -- GET_NUM_META_PED_OUTFITS
        metaType = N(0xEC9A1261BF0CE510, ped, Citizen.ResultAsInteger()) or 4, -- _GET_META_PED_TYPE
        isMp = isMpPed(ped),
        male = IsPedMale(ped) and true or false,   -- 05/12: o guia de estampas mostra as do sexo do ped
    }
end

-- cria o manequim / creates the mannequin
function makeMannequin(model, coords, heading)
    if not HasModelLoaded(model) then
        RequestModel(model)
        local limit = GetGameTimer() + Config.ModelLoadTimeout
        while not HasModelLoaded(model) do
            if GetGameTimer() > limit then return nil end
            Wait(10)
        end
    end
    local p = CreatePed(model, coords.x, coords.y, coords.z, heading or 0.0, false, false, false, false)
    if not p or p == 0 or not DoesEntityExist(p) then return nil end
    SetEntityAsMissionEntity(p, true, true)
    SetEntityInvincible(p, true)
    SetBlockingOfNonTemporaryEvents(p, true)
    N(0x9587913B9E772D29, p, true) -- PLACE_ENTITY_ON_GROUND_PROPERLY
    waitPedReady(p, 3000)
    FreezeEntityPosition(p, true)
    TaskStandStill(p, -1)
    return p
end

local function setModel(modelName, outfit)
    local model = parseHash(modelName)
    if model == 0 or not IsModelInCdimage(model) or not IsModelValid(model) then
        return { ok = false, err = "invalid_model" }
    end
    RequestModel(model)
    local limit = GetGameTimer() + Config.ModelLoadTimeout
    while not HasModelLoaded(model) do
        if GetGameTimer() > limit then
            SetModelAsNoLongerNeeded(model)
            return { ok = false, err = "model_timeout" }
        end
        Wait(10)
    end

    if mannequin and DoesEntityExist(mannequin) then
        local old = mannequin
        local np = makeMannequin(model, GetEntityCoords(old), GetEntityHeading(old))
        SetModelAsNoLongerNeeded(model)
        if not np then return { ok = false, err = "model_timeout" } end
        DeleteEntity(old)
        mannequin = np
        equipPreset(np, outfit)
        settle(np)
        local mi = pedInfo(np)
        mi.ok = true
        mi.mannequin = true
        return mi
    end

    local oldPed = PlayerPedId()
    local coords = GetEntityCoords(oldPed)
    local heading = GetEntityHeading(oldPed)

    SetPlayerModel(PlayerId(), model, false)
    SetModelAsNoLongerNeeded(model)

    local ped = PlayerPedId()
    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(ped, heading)
    waitPedReady(ped)
    equipPreset(ped, outfit)
    settle(ped)
    if state.open and not state.walkMode then FreezeEntityPosition(ped, true) end

    local info = pedInfo(ped)
    info.ok = true
    return info
end

-- Categories kept when undressing. "head" keeps only the head; "body" also keeps the body meshes
-- (needed on mp_male / mp_female, otherwise the ped turns invisible).
local HEAD_CATS = { "HEADS", "HAIR", "BEARDS_COMPLETE", "BEARDS_MUSTACHE", "BEARDS_CHIN", "BEARDS_CHOPS", "BEARDS", "EYES", "TEETH", "EYEBROWS" }
local BODY_CATS = { "BODIES_UPPER", "BODIES_LOWER" }
local function catSet(...)
    local set = {}
    for _, list in ipairs({ ... }) do
        for _, name in ipairs(list) do set[u32(GetHashKey(name))] = true end
    end
    return set
end

-- Category of the metaped component at an index.
-- _GET_PED_COMPONENT_CATEGORY_BY_INDEX (0xCCB97B51893C662F) is NOT this: it follows another list,
-- so heads/bodies were taken for clothes (undress made the ped vanish, hide took off the wrong piece).
local function catAt(ped, i)
    local pedType = N(0x772A1969F649E902, GetEntityModel(ped)) and 6 or 0 -- IS_THIS_MODEL_A_HORSE
    local c = N(0x9B90842304C938A7, ped, i, pedType, Citizen.ResultAsInteger()) -- _GET_CATEGORY_OF_COMPONENT_AT_INDEX
    if not c or u32(c) == 0 then return 0 end
    c = u32(c)
    if c == u32(GetHashKey("neckerchiefs")) then c = u32(GetHashKey("neckwear")) end
    return c
end

-- ----------------------------------------------------------------------------
-- Ordem das camadas de roupa: camisa por baixo, colete no meio, casaco por cima.
-- O jogo só esconde a parte da camisa que fica embaixo do colete/casaco quando a peça de cima
-- entra DEPOIS. Se a camisa entra por último, ela atravessa o casaco ("camisa rasgando").
-- Clothing layer order: shirt underneath, vest in the middle, coat on top.
-- The game only hides the part of the shirt under a vest/coat when the outer piece goes on AFTER it.
-- If the shirt goes on last, it pokes through the coat.
-- ----------------------------------------------------------------------------
local LAYER_RANK = {}
do
    local groups = {
        { "bodies_upper", "bodies_lower" },                                                   -- 1 corpo / body
        { "shirts_full", "pants", "skirts", "dresses", "unionsuits_full", "unionsuit_legs" },  -- 2 base
        { "boots", "spats", "chaps", "boot_accessories", "gloves" },                          -- 3
        { "neckwear", "neckties", "suspenders", "vests" },                                    -- 4 meio / middle
        { "coats", "coats_closed", "ponchos", "cloaks" },                                     -- 5 por cima / outer
        { "gunbelts", "belts", "belt_buckles", "holsters_left", "holsters_right", "holsters_crossdraw",
          "satchels", "loadouts", "gauntlets", "armor", "badges", "ammo_pistols", "ammo_rifles" }, -- 6 equipamento / gear
    }
    for r, list in ipairs(groups) do
        for _, n in ipairs(list) do LAYER_RANK[u32(GetHashKey(n))] = r end
    end
end
local LAYER_DEFAULT = 7   -- chapéu, máscara, joias e o resto: por último, como antes / hats, masks, jewelry: last
local function layerRank(cat) return LAYER_RANK[u32(cat or 0)] or LAYER_DEFAULT end

-- categoria de uma peça de loja / category of a shop item
local function shopCat(ped, item)
    if type(item) == "table" and item.category and item.category ~= "" then return u32(parseHash(item.category)) end
    local h = parseHash(type(item) == "table" and item.hash or item)
    if h == 0 then return 0 end
    local ok, c = pcall(function()
        local metaType = N(0xEC9A1261BF0CE510, ped, Citizen.ResultAsInteger()) or 0  -- _GET_META_PED_TYPE
        return N(0x5FF9A878C3D115B8, h, metaType, shopMp(ped), Citizen.ResultAsInteger()) -- _GET_SHOP_ITEM_COMPONENT_CATEGORY
    end)
    return (ok and c) and u32(c) or 0
end

-- lista de peças de loja na ordem certa (empate mantém a ordem original)
-- shop items in layer order (ties keep the original order)
local function sortShopByLayer(ped, items)
    local list = {}
    for i, it in ipairs(items or {}) do list[#list + 1] = { it = it, i = i, r = layerRank(shopCat(ped, it)) } end
    table.sort(list, function(a, b) if a.r ~= b.r then return a.r < b.r end return a.i < b.i end)
    local out = {}
    for k, e in ipairs(list) do out[k] = e.it end
    return out
end

-- Depois de vestir uma peça de baixo (ex.: camisa com casaco já no corpo), as peças de cima que o
-- ped já usa (colete, lenço, casaco) saem e voltam, para ficarem por cima de novo, com a mesma cor.
-- After putting on an under piece (e.g. a shirt with a coat already on), the outer pieces the ped
-- wears (vest, neckwear, coat) come off and go back on, so they sit on top again, same colours.
local function restackAbove(ped, cat)
    local r = layerRank(cat)
    if r >= 5 then return end
    local above, seen = {}, {}
    local n = N(0x90403E8107B60E81, ped, Citizen.ResultAsInteger()) or 0 -- _GET_NUM_COMPONENTS_IN_PED
    for i = 0, math.min(n, 120) - 1 do
        local c = catAt(ped, i)
        local rc = layerRank(c)
        if c ~= 0 and c ~= u32(cat) and rc > r and rc <= 5 then
            local shop = N(0x77BA37622E22023B, ped, i, true, -- _GET_SHOP_ITEM_COMPONENT_AT_INDEX
                Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.ResultAsInteger())
            if shop and u32(shop) ~= 0 and not seen[u32(shop)] then
                seen[u32(shop)] = true
                local _, pal, t0, t1, t2 = N(0xE7998FEC53A33BBE, ped, i, -- GET_META_PED_ASSET_TINT
                    Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(),
                    Citizen.ReturnResultAnyway(), Citizen.ResultAsInteger())
                above[#above + 1] = { shop = shop, cat = c, r = rc, pal = pal, t0 = t0 or 0, t1 = t1 or 0, t2 = t2 or 0 }
            end
        end
    end
    if #above == 0 then return end
    table.sort(above, function(a, b) return a.r < b.r end)
    for _, a in ipairs(above) do N(0x0D7FFA1B2F69ED82, ped, a.shop, 0, false) end   -- _REMOVE_SHOP_ITEM_FROM_PED
    settle(ped)
    local mp = shopMp(ped)
    for _, a in ipairs(above) do N(0xD3A7B003ED343FD9, ped, a.shop, true, mp, false) end -- _APPLY_SHOP_ITEM_TO_PED
    settle(ped)
    for _, a in ipairs(above) do
        if a.pal and u32(a.pal) ~= 0 then N(0x4EFC1F8FF1AD94DE, ped, a.cat, a.pal, a.t0, a.t1, a.t2) end -- _SET_TEXTURE_OUTFIT_TINTS
    end
    settle(ped)
end

local function componentCategories(ped)
    local cats = {}
    local n = N(0x90403E8107B60E81, ped, Citizen.ResultAsInteger()) or 0 -- _GET_NUM_COMPONENTS_IN_PED
    for i = 0, math.min(n, 120) - 1 do
        local c = catAt(ped, i)
        if c ~= 0 then cats[#cats + 1] = c end
    end
    return cats
end

-- Drawables the ped has right now, grouped by category
local function drawablesByCat(ped)
    local by = {}
    local n = N(0x90403E8107B60E81, ped, Citizen.ResultAsInteger()) or 0 -- _GET_NUM_COMPONENTS_IN_PED
    for i = 0, math.min(n, 120) - 1 do
        local _, d = N(0xA9C28516A6DC9D56, ped, i, -- GET_META_PED_ASSET_GUIDS
            Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(),
            Citizen.ReturnResultAnyway(), Citizen.ResultAsInteger())
        local c = catAt(ped, i)
        if d and u32(d) ~= 0 and c ~= 0 then
            by[c] = by[c] or {}
            by[c][u32(d)] = true
        end
    end
    return by
end

-- Dois cabelos (ou duas peças da mesma categoria) / two pieces in the same category:
-- o _SET_META_PED_TAG troca a peça que já está na categoria, então um segundo cabelo apaga o primeiro.
-- Peds de NPC trazem os dois cabelos juntos no próprio outfit. Quando o look pede exatamente as peças
-- que o outfit já tem naquela categoria, a categoria fica como veio do outfit e essas peças não são
-- vestidas de novo (vestir de novo deixaria só uma).
-- _SET_META_PED_TAG replaces the piece already in the category, so a second hair removes the first.
-- NPC outfits carry both hairs. When the look asks for exactly the pieces the outfit already has in a
-- category, that category is kept from the outfit and those pieces are not put on again.
local function sharedFromPreset(ped, look)
    local want = {}
    for _, t in ipairs(look.tags or {}) do
        if not t.hidden then
            local c, d = u32(parseHash(t.category)), u32(parseHash(t.drawable))
            if c ~= 0 and d ~= 0 then want[c] = want[c] or {}; want[c][d] = true end
        end
    end
    local have = drawablesByCat(ped)
    local keepCats, skip = {}, {}
    for c, ds in pairs(want) do
        local n = 0
        for _ in pairs(ds) do n = n + 1 end
        if n >= 2 and have[c] then
            local same = true
            for d in pairs(ds) do if not have[c][d] then same = false break end end
            for d in pairs(have[c]) do if not ds[d] then same = false break end end
            if same then
                keepCats[c] = true
                for d in pairs(ds) do skip[d] = true end
            end
        end
    end
    return keepCats, skip
end

-- mode: "body" (default: only the clothes come off), "head" (only the head stays) or
-- "all" (nothing stays: an empty ped to build from scratch)
local function undress(ped, mode, extraKeep)
    local mp = shopMp(ped)
    if mode ~= "body" and mode ~= "head" and mode ~= "all" then mode = "body" end
    local keep = mode == "all" and {} or (mode == "head" and catSet(HEAD_CATS) or catSet(HEAD_CATS, BODY_CATS))
    for c in pairs(extraKeep or {}) do keep[c] = true end
    local removed = {}
    for _, cat in ipairs(componentCategories(ped)) do
        if not keep[cat] and not removed[cat] then
            removed[cat] = true
            N(0xD710A5007C2AC539, ped, cat, 0) -- REMOVE_TAG_FROM_META_PED
            if mp then N(0xDF631E4BCE1B1FC4, ped, cat, 0, false) end -- REMOVE_SHOP_ITEM_FROM_PED_BY_CATEGORY
        end
    end
    settle(ped)
end

local function applyTag(ped, t)
    local drawable = parseHash(t.drawable)
    local albedo = parseHash(t.albedo)
    if drawable == 0 then return false, "missing_drawable" end
    N(0xBC6DF00D7A4A6819, ped, drawable, albedo, parseHash(t.normal), parseHash(t.material), parseHash(t.palette),
        clamp(math.tointeger(tonumber(t.tint0) or 0) or 0, 0, 255),
        clamp(math.tointeger(tonumber(t.tint1) or 0) or 0, 0, 255),
        clamp(math.tointeger(tonumber(t.tint2) or 0) or 0, 0, 255)) -- _SET_META_PED_TAG
    return true
end

local function applyShop(ped, item, check)
    local hash = type(item) == "table" and item.hash or item
    local h = parseHash(hash)
    if h == 0 then return false end
    local mp = shopMp(ped)
    N(0xD3A7B003ED343FD9, ped, h, true, mp, false) -- _APPLY_SHOP_ITEM_TO_PED
    -- custom peds: if the item did not stick, try again with the other MP flag
    -- peds custom: se a peça não entrou, tenta de novo com o outro modo
    if check and not isMpPed(ped) then
        settle(ped)
        if not N(0xFB4891BD7578CDC1, ped, h) then -- _IS_METAPED_USING_COMPONENT
            N(0xD3A7B003ED343FD9, ped, h, true, not mp, false)
        end
    end
    return true
end

-- Recolors a shop item through its category (works on items whose albedo accepts tints)
local function applyShopTint(ped, item)
    if type(item) ~= "table" or not item.category or item.category == "" then return end
    if not item.palette or item.palette == "" then return end
    N(0x4EFC1F8FF1AD94DE, ped, parseHash(item.category), parseHash(item.palette), -- _SET_TEXTURE_OUTFIT_TINTS
        clamp(math.tointeger(tonumber(item.tint0) or 0) or 0, 0, 255),
        clamp(math.tointeger(tonumber(item.tint1) or 0) or 0, 0, 255),
        clamp(math.tointeger(tonumber(item.tint2) or 0) or 0, 0, 255))
end

local function applyBody(ped, look)
    -- MPCREATOR body types and weights only exist on mp_male / mp_female; on NPC peds they break the ped
    local mp = isMpPed(ped)
    if mp and look.bodyType and look.bodyType ~= "" then
        N(0x1902C4CFCC5BE57C, ped, parseHash(look.bodyType)) -- _EQUIP_META_PED_OUTFIT
    end
    if mp and look.weight and tonumber(look.weight) then
        N(0x1902C4CFCC5BE57C, ped, math.tointeger(tonumber(look.weight)))
    end
    if type(look.face) == "table" then
        for k, v in pairs(look.face) do
            local idx = math.tointeger(tonumber(k))
            local val = tonumber(v)
            if idx and val then N(0x5653AB26C82938CF, ped, idx, clamp(val, -2.0, 2.0)) end -- _SET_CHAR_EXPRESSION
        end
    end
end

-- ----------------------------------------------------------------------------
-- Expressions: facial idle, facial mood, walk style (loco) and player mood
-- ----------------------------------------------------------------------------
local function loadDict(dict)
    if not dict or dict == "" or not DoesAnimDictExist(dict) then return false end
    RequestAnimDict(dict)
    local limit = GetGameTimer() + 4000
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() > limit then return false end
        Wait(10)
    end
    return true
end

local function applyFacial(ped, f)
    if type(f) ~= "table" or not f.dict or f.dict == "" then
        N(0x726256CC1EEB182F, ped) -- CLEAR_FACIAL_IDLE_ANIM_OVERRIDE
        return true
    end
    if not loadDict(f.dict) then return false end
    N(0xFFC24B988B938B38, ped, tostring(f.anim or ""), f.dict) -- SET_FACIAL_IDLE_ANIM_OVERRIDE
    return true
end

local function applyLoco(ped, name)
    if not name or name == "" then
        N(0x4FD80C3DD84B817B, ped) -- _CLEAR_PED_DESIRED_LOCO_FOR_MODEL
    else
        N(0x923583741DC87BCE, ped, tostring(name)) -- _SET_PED_DESIRED_LOCO_FOR_MODEL
    end
end

local function applyPlayerMood(mood)
    local m = math.tointeger(tonumber(mood))
    if m and m >= 0 and m <= 7 then N(0x39BED552DB46FFA9, PlayerId(), m) end -- _SET_PLAYER_MOOD
end

-- ----------------------------------------------------------------------------
-- Sujeira, sangue e marcas (decals nativos), roupa molhada e desgaste
-- Dirt, blood and marks (native ped decals), wet clothes and wear
-- ----------------------------------------------------------------------------
local function clearDamage(ped, what)
    if what == "blood" or what == "all" then
        N(0x8FE22675A5A45817, ped)                         -- CLEAR_PED_BLOOD_DAMAGE
        N(0x7F5D88333EE8A86F, ped, 0)                      -- _CLEAR_PED_BLOOD_DAMAGE_FACIAL
    end
    if what == "dirt" or what == "all" then
        N(0x6585D955A68452A5, ped)                         -- CLEAR_PED_ENV_DIRT
        N(0xE3144B932DFDFF65, ped, 0.0, -1, true, true)    -- _SET_PED_DIRT_CLEANED
    end
    if what == "all" then
        N(0x523C79AEEFCC4A2A, ped, 10, "ALL")              -- CLEAR_PED_DAMAGE_DECAL_BY_ZONE (todas as zonas)
        N(0x0E5173C163976E38, ped)                         -- CLEAR_PED_DECORATIONS
        N(0x9C720776DAA43E7E, ped)                         -- CLEAR_PED_WETNESS
    end
end
local function applyDecal(ped, name)
    if type(name) ~= "string" or name == "" then return end
    N(0x46DF918788CB093F, ped, name, 0.0, 1.0)             -- APPLY_PED_DAMAGE_PACK
end
local function applyWet(ped, v)
    v = clamp(tonumber(v) or 0, 0, 100)
    state.wet = v > 0 and v or nil
    if v > 0 then
        N(0x44CB6447D2571AA0, ped, v / 100.0 * 2.0)        -- SET_PED_WETNESS_HEIGHT
        N(0xF9CFF5BB70E8A2CB, ped, v / 100.0)              -- _SET_PED_WETNESS_AMOUNT
    else
        N(0x9C720776DAA43E7E, ped)                         -- CLEAR_PED_WETNESS
    end
end
local function applyDamage(ped, look)
    if look.decals == nil and look.wet == nil and look.clean == nil then return end
    clearDamage(ped, "all")
    for _, d in ipairs(look.decals or {}) do applyDecal(ped, d) end
    applyWet(ped, look.wet or 0)
    local c = tonumber(look.clean)
    if c and c >= 0 then N(0x7528720101A807A5, ped, math.tointeger(c) or 0) end -- _SET_PED_DAMAGE_CLEANLINESS
end
-- molhado: o jogo seca sozinho, então mantém a roupa molhada a cada quadro / keep the clothes wet every frame
CreateThread(function()
    while true do
        if state.wet then
            N(0xB5485E4907B53019, EP())          -- SET_PED_WETNESS_ENABLED_THIS_FRAME
            Wait(0)
        else
            Wait(500)
        end
    end
end)

local function applyExpressions(ped, look)
    applyDamage(ped, look)
    if look.facial ~= nil then applyFacial(ped, look.facial) end
    if look.loco ~= nil then applyLoco(ped, look.loco) end
    if look.playerMood ~= nil then applyPlayerMood(look.playerMood) end
    state.facialMood = (look.mood and tonumber(look.mood) and tonumber(look.mood) ~= 0) and math.tointeger(tonumber(look.mood)) or nil
end

-- ----------------------------------------------------------------------------
-- Skin tone for mp_male / mp_female: head + upper/lower body in the tone variant,
-- plus the matching head texture (same method as the native character creator)
-- ----------------------------------------------------------------------------
local SKIN_SC = { 8, 1, 2, 3, 4, 5 } -- tone 1..6 -> mp_head_?r1_scXX albedo
local skinTexture = -1

local function applySkin(ped, skin)
    if type(skin) ~= "table" or not isMpPed(ped) then return false end
    local tone = clamp(math.tointeger(tonumber(skin.tone) or 1) or 1, 1, 6)
    local head = clamp(math.tointeger(tonumber(skin.head) or 1) or 1, 1, 30)
    local body = clamp(math.tointeger(tonumber(skin.body) or 1) or 1, 1, 5)
    local female = GetEntityModel(ped) == GetHashKey("mp_female")
    local g = female and "F" or "M"
    local items = {
        ("CLOTHING_ITEM_%s_HEAD_%03d_V_%03d"):format(g, head, tone),
        ("CLOTHING_ITEM_%s_BODIES_UPPER_%03d_V_%03d"):format(g, body, tone),
        ("CLOTHING_ITEM_%s_BODIES_LOWER_%03d_V_%03d"):format(g, body, tone),
    }
    for _, name in ipairs(items) do N(0xD3A7B003ED343FD9, ped, GetHashKey(name), true, true, false) end
    settle(ped)

    local gl = female and "f" or "m"
    local albedo = GetHashKey(("mp_head_%sr1_sc%02d_c0_000_ab"):format(gl, SKIN_SC[tone]))
    local normal = GetHashKey(("mp_head_%sr1_008_nm"):format(gl))
    local material = GetHashKey(("mp_head_%sr1_000_m"):format(gl))
    if skinTexture ~= -1 then
        N(0xB63B9178D0F58D82, skinTexture) -- _CLEAR_PED_TEXTURE
        N(0x6BEFAA907B076859, skinTexture) -- _RELEASE_TEXTURE
        skinTexture = -1
    end
    local id = N(0xC5E7204F322E49EB, albedo, normal, material, Citizen.ResultAsInteger()) -- _REQUEST_TEXTURE
    if not id or id == -1 then return true end
    local limit = GetGameTimer() + 3000
    while not N(0x31DC8D3F216D8509, id) do -- _IS_TEXTURE_VALID
        if GetGameTimer() > limit then break end
        Wait(0)
    end
    skinTexture = id
    N(0x92DAABA2C1C10B0E, id)                          -- _UPDATE_PED_TEXTURE
    N(0x0B46E25761519058, ped, GetHashKey("heads"), id) -- _APPLY_TEXTURE_ON_PED
    updateVariation(ped)
    return true
end

local function applyScale(ped, look)
    local s = tonumber(look.scale)
    if s then N(0x25ACFC650B65C538, ped, clamp(s, 0.5, 1.5)) end -- _SET_PED_SCALE
end

-- Rebuilds the ped from a full "look" (used for remove, hide, undo/redo and loading saved looks).
-- The ped must never end up invisible: every stage waits for the game to finish loading, a piece
-- that breaks the ped is found and left out, and as a last resort the last good look comes back.
local lastGood = nil

-- Model / outfit preset, undress, skin and shop items
local function buildBase(look)
    local ped = EP()
    if look.model and look.model ~= "" and u32(GetEntityModel(ped)) ~= u32(parseHash(look.model)) then
        local r = setModel(look.model, look.outfit or 0)
        if not r.ok then return nil, r end
        ped = EP()
    else
        equipPreset(ped, look.outfit or 0)
        settle(ped)
    end
    local keepCats, skip = sharedFromPreset(ped, look)
    if look.undressed then undress(ped, look.undressMode, keepCats) end
    if look.skin then applySkin(ped, look.skin) end

    local count = 0
    -- camisa antes do colete, colete antes do casaco / shirt before vest, vest before coat
    for _, item in ipairs(sortShopByLayer(ped, look.shop)) do
        if count >= Config.MaxItemsPerList then break end
        if applyShop(ped, item) then count = count + 1 end
    end
    if #(look.shop or {}) > 0 then
        settle(ped)
        for _, item in ipairs(look.shop) do applyShopTint(ped, item) end
        settle(ped)
    end
    return ped, nil, skip
end

-- Face, body, scale and expressions (after the pieces)
local function finishLook(ped, look)
    applyBody(ped, look)
    settle(ped)
    applyScale(ped, look)
    applyExpressions(ped, look)
end

local function visibleTags(look)
    local list = {}
    for i, t in ipairs(look.tags or {}) do
        if #list >= Config.MaxItemsPerList then break end
        if not t.hidden then list[#list + 1] = { i = i, t = t } end
    end
    -- mesma regra das camadas para metatags / same layer order for metatags
    table.sort(list, function(a, b)
        local ra, rb = layerRank(parseHash(a.t.category or 0)), layerRank(parseHash(b.t.category or 0))
        if ra ~= rb then return ra < rb end
        return a.i < b.i
    end)
    return list
end

local function rebuildCore(look)
    -- doadores ANTES das peças: peça de NPC sem a textura carregada deixa o ped invisível
    useDonors(look.tags, true)
    local ped, err, skip = buildBase(look)
    if not ped then return nil, err end
    local tags = visibleTags(look)
    for _, e in ipairs(tags) do
        if not (skip and skip[u32(parseHash(e.t.drawable))]) then applyTag(ped, e.t) end
    end
    -- an empty ped (built from scratch, nothing on it yet) is meant to be invisible
    local expectEmpty = look.undressed and look.undressMode == "all" and #tags == 0
    local ok = settle(ped, 6000) and (expectEmpty or pedVisible(ped))
    if not ok then ok = settle(ped, 4000) and pedVisible(ped) end -- slow streaming: one more chance
    finishLook(ped, look)
    return ped, nil, {}, ok and (expectEmpty or pedVisible(ped))
end

-- Acha a(s) peça(s) que deixam o ped invisível: monta a base e veste uma por uma.
-- Finds the piece(s) that make the ped invisible: builds the base and adds them one by one.
local function rebuildIsolating(look)
    local base = json.decode(json.encode(look))   -- as peças não são vestidas aqui, só servem para achar os pares do outfit
    local ped, _, skip = buildBase(base)
    if not ped then return nil, {}, false end
    if not (settle(ped, 5000) and pedVisible(ped)) then
        -- nem a base aparece: preset 0 do modelo / not even the base shows: model preset 0
        equipPreset(ped, 0)
        settle(ped, 5000)
    end
    local bad = {}
    for _, e in ipairs(visibleTags(look)) do
        if not (skip and skip[u32(parseHash(e.t.drawable))]) then applyTag(ped, e.t) end
        if not (settle(ped, 2500) and pedVisible(ped)) then
            -- essa peça quebrou: tira a categoria dela e devolve as outras que dividiam a categoria
            local c = u32(parseHash(e.t.category))
            if c ~= 0 then N(0xD710A5007C2AC539, ped, c, 0) end
            for _, k in ipairs(visibleTags(look)) do
                if k.i < e.i and u32(parseHash(k.t.category)) == c then applyTag(ped, k.t) end
            end
            settle(ped, 2500)
            bad[#bad + 1] = e.i - 1
        end
    end
    finishLook(ped, look)
    return ped, bad, pedVisible(ped)
end

-- ============================================================================
--  29/11 · CAMADAS EXTRAS: dois cabelos (ou duas peças) da mesma categoria, independentes
--  O jogo só mostra UMA peça por categoria num ped. A peça que sobra vai para uma "cabeça fantasma":
--  um ped invisível, do mesmo modelo, só com essa peça, que acompanha a cabeça do ped editado.
--  É prévia do editor. No código final (XML do outfit no CodeX / código GPE1) as peças vão juntas,
--  e o outfit do ped aceita duas peças na mesma categoria (igual aos NPCs que vêm com dois cabelos).
--  EXTRA LAYERS: the game shows ONE piece per category; the extra one goes on a hidden "ghost head".
-- ============================================================================
local Layers = { list = {}, sig = nil, ped = nil }
local function headPos(p)
    local i = GetEntityBoneIndexByName(p, "SKEL_Head")
    if i and i ~= -1 then return GetWorldPositionOfEntityBone(p, i) end
    return GetEntityCoords(p) + vector3(0.0, 0.0, 0.65)
end
local function layersClear()
    for _, g in ipairs(Layers.list) do if g and DoesEntityExist(g) then DeleteEntity(g) end end
    Layers.list, Layers.sig, Layers.ped = {}, nil, nil
end
local function layerSpawn(ped, tag, look)
    local model = GetEntityModel(ped)
    RequestModel(model)
    local limit = GetGameTimer() + (Config.ModelLoadTimeout or 8000)
    while not HasModelLoaded(model) and GetGameTimer() < limit do Wait(10) end
    if not HasModelLoaded(model) then return nil end
    local c = GetEntityCoords(ped)
    local g = CreatePed(model, c.x, c.y, c.z, GetEntityHeading(ped), false, false, false, false)
    if not g or g == 0 or not DoesEntityExist(g) then return nil end
    SetEntityCollision(g, false, false)
    SetEntityInvincible(g, true)
    SetBlockingOfNonTemporaryEvents(g, true)
    FreezeEntityPosition(g, true)
    -- tira tudo (corpo, cabeça, olhos, roupa): sobra só a peça extra
    equipPreset(g, 0)
    settle(g, 3000)
    local mp = shopMp(g)
    for _, cat in ipairs(componentCategories(g)) do
        N(0xD710A5007C2AC539, g, cat, 0)                          -- REMOVE_TAG_FROM_META_PED
        if mp then N(0xDF631E4BCE1B1FC4, g, cat, 0, false) end    -- REMOVE_SHOP_ITEM_FROM_PED_BY_CATEGORY
    end
    settle(g, 3000)
    applyTag(g, tag)
    settle(g, 5000)
    if look then pcall(applyScale, g, look) end
    return g
end
-- olha o look: peça do look que o ped NÃO está mostrando (outra da mesma categoria tomou o lugar,
-- ex.: 2 ou 3 cabelos colados do XML) → vira camada. Até Config.MaxLayers (padrão 4).
local function layersSync(ped, look)
    if type(look) ~= "table" then layersClear() return end
    local shown = {}
    for _, ds in pairs(drawablesByCat(ped)) do for d in pairs(ds) do shown[d] = true end end
    local extra, sig, seen = {}, tostring(u32(GetEntityModel(ped))), {}
    -- 05/12: camada fantasma só para cabelo/barba/enfeite de cabelo (peça grande como capa virava uma sombra na frente da câmera)
    -- ghost layer only for hair pieces (big pieces like cloaks became a shadow in front of the camera)
    local LAYER_OK = {}
    for _, c in ipairs({ 'hair', 'hair_accessories', 'hair_bonnet', 'beards_complete', 'beards_chin', 'beards_chops', 'beards_mustache', 'eyebrows' }) do LAYER_OK[u32(GetHashKey(c))] = true end
    for _, t in ipairs(look.tags or {}) do
        local d = u32(parseHash(t.drawable))
        local c = u32(parseHash(t.category or 0))
        if not t.hidden and d ~= 0 and LAYER_OK[c] and not shown[d] and not seen[d] and #extra < (Config.MaxLayers or 4) then
            seen[d] = true
            extra[#extra + 1] = t
            sig = sig .. "|" .. d .. ":" .. tostring(t.albedo) .. ":" .. tostring(t.palette) .. ":" .. tostring(t.tint0) .. tostring(t.tint1) .. tostring(t.tint2)
        end
    end
    if #extra == 0 then layersClear() return end
    if sig == Layers.sig and Layers.ped == ped then return end
    layersClear()
    for _, t in ipairs(extra) do
        local g = layerSpawn(ped, t, look)
        if g then Layers.list[#Layers.list + 1] = g end
    end
    Layers.sig, Layers.ped = sig, ped
end
-- cada quadro: a cabeça fantasma fica exatamente na cabeça do ped (posição e direção)
CreateThread(function()
    while true do
        if #Layers.list > 0 and Layers.ped and DoesEntityExist(Layers.ped) then
            local ped = Layers.ped
            local ph, hd = headPos(ped), GetEntityHeading(ped)
            for _, g in ipairs(Layers.list) do
                if DoesEntityExist(g) then
                    SetEntityHeading(g, hd)
                    local gh, gp = headPos(g), GetEntityCoords(g)
                    SetEntityCoordsNoOffset(g, gp.x + (ph.x - gh.x), gp.y + (ph.y - gh.y), gp.z + (ph.z - gh.z), false, false, false)
                end
            end
            Wait(0)
        else
            if #Layers.list > 0 then layersClear() end
            Wait(500)
        end
    end
end)
AddEventHandler("onResourceStop", function(res) if res == GetCurrentResourceName() then layersClear() end end)

local function rebuild(look)
    look.fromSaved = nil
    local ped, err, bad, ok = rebuildCore(look)
    if not ped then return err end

    if not ok then
        -- algo deixou o ped invisível: separa as peças culpadas e monta sem elas
        local p2, bad2, ok2 = rebuildIsolating(look)
        if p2 then ped, bad, ok = p2, bad2, ok2 end
    end

    if not ok and lastGood then
        -- still nothing on screen: put the last look that worked back on
        local p2 = rebuildCore(lastGood)
        local info = pedInfo(p2 or EP())
        info.ok = false
        info.err = "ped_invisible"
        info.lastGood = lastGood
        return info
    end
    if not ok then
        -- sem look anterior: o ped volta para a roupa padrão do modelo (nunca fica invisível)
        local p3 = EP()
        equipPreset(p3, 0)
        settle(p3, 5000)
        local info = pedInfo(p3)
        info.ok = false
        info.err = "ped_invisible"
        return info
    end
    lastGood = json.decode(json.encode(look))
    for _, idx in ipairs(bad or {}) do
        local t = lastGood.tags[idx + 1]
        if t then t.hidden = true end
    end

    layersSync(ped, lastGood)   -- 29/11: dois cabelos na mesma categoria → o extra vira camada
    local info = pedInfo(ped)
    info.ok = true
    info.bad = bad
    return info
end

local FACE_IDS = {
    0x84D6, 41396, 12281, 13059, 36277, 60890, 0x3303, 0x2FF9, 0x4AD1, 0xEE44, 0xD266, 0xA54E, 0xDDFB, 0x8B2B,
    0x1B6B, 52902, 22421, 0xC04F, 0xB6CE, 0x2844, 0xED30, 0x6A0B, 0xABCF, 0x358D, 0x8D0A, 0xEBAE, 0x1DF6, 0x3C0F,
    0xC3B2, 0xE323, 0x6E7F, 0x3471, 0x03F5, 0x34B1, 0xF156, 0x561E, 0xF065, 0xAA69, 0x7AC3, 0x410D, 0x1A00, 0x91C1,
    0xC375, 0xBB4D, 0xB0B0, 0x5D16, 46032, 50039, 7010, 18046, 27779, 50460, 49787, 64834, 42067,
}

-- Reads everything the ped is wearing right now
local function readPed(target)
    local ped = target or EP()
    local out = pedInfo(ped)
    out.tags, out.shop = {}, {}
    local n = N(0x90403E8107B60E81, ped, Citizen.ResultAsInteger()) or 0 -- _GET_NUM_COMPONENTS_IN_PED
    for i = 0, math.min(n, 120) - 1 do
        local _, d, a, nm, m = N(0xA9C28516A6DC9D56, ped, i, -- GET_META_PED_ASSET_GUIDS
            Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(),
            Citizen.ReturnResultAnyway(), Citizen.ResultAsInteger())
        local _, pal, t0, t1, t2 = N(0xE7998FEC53A33BBE, ped, i, -- GET_META_PED_ASSET_TINT
            Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(),
            Citizen.ReturnResultAnyway(), Citizen.ResultAsInteger())
        local cat = catAt(ped, i)
        if d and u32(d) ~= 0 then
            out.tags[#out.tags + 1] = {
                drawable = hex(d), albedo = hex(a), normal = hex(nm), material = hex(m),
                palette = (pal and u32(pal) ~= 0) and hex(pal) or "",
                tint0 = t0 or 0, tint1 = t1 or 0, tint2 = t2 or 0,
                category = (cat and cat ~= 0) and hex(cat) or "",
            }
        end
        local shop = N(0x77BA37622E22023B, ped, i, true, -- _GET_SHOP_ITEM_COMPONENT_AT_INDEX
            Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.ResultAsInteger())
        if shop and u32(shop) ~= 0 then out.shop[#out.shop + 1] = hex(shop) end
    end
    if out.isMp then
        out.face = {}
        for _, id in ipairs(FACE_IDS) do
            local v = N(0xFD1BA1EEF7985BB8, ped, id, Citizen.ResultAsFloat()) -- _GET_CHAR_EXPRESSION
            if v then out.face[tostring(id)] = v end
        end
    end
    out.ok = true
    return out
end

-- The skin the player had when the editor was first opened (restored by "Restore original")
local original = nil
local function captureOriginal()
    local r = readPed()
    original = {
        model = r.model, outfit = 0, undressed = true, tags = r.tags, shop = {},
        face = r.face or {}, scale = 1.0,
    }
    if not lastGood then lastGood = json.decode(json.encode(original)) end
end

local function cleanPed(ped)
    N(0x6585D955A68452A5, ped)                         -- CLEAR_PED_ENV_DIRT
    N(0x8FE22675A5A45817, ped)                         -- CLEAR_PED_BLOOD_DAMAGE
    N(0x9C720776DAA43E7E, ped)                         -- CLEAR_PED_WETNESS
    N(0x523C79AEEFCC4A2A, ped, 10, "ALL")              -- CLEAR_PED_DAMAGE_DECAL_BY_ZONE
    N(0xE3144B932DFDFF65, ped, 0.0, -1, true, true)    -- _SET_PED_DIRT_CLEANED
end

-- ----------------------------------------------------------------------------
-- Animations
-- ----------------------------------------------------------------------------
local function stopAnim(ped)
    ClearPedTasksImmediately(ped, false, false)
end

local function playAnim(data)
    local ped = EP()
    state.armsOpen = false
    stopAnim(ped)
    if data.type == "emote" then
        local cat = math.tointeger(tonumber(data.category) or 1) or 1
        N(0xB31A277C1AC7B7FF, ped, cat, 2, GetHashKey(data.name or ""), 0, 0, 0, 0, 0) -- _TASK_EMOTE (full body)
        return { ok = true }
    elseif data.type == "scenario" then
        N(0x524B54361229154F, ped, GetHashKey(data.name or ""), -1, true, 0, GetEntityHeading(ped), false) -- TASK_START_SCENARIO_IN_PLACE_HASH
        return { ok = true }
    elseif data.type == "dict" then
        local dict, name = tostring(data.dict or ""), tostring(data.name or "")
        if dict == "" or name == "" or not DoesAnimDictExist(dict) then return { ok = false, err = "invalid_anim" } end
        RequestAnimDict(dict)
        local limit = GetGameTimer() + 5000
        while not HasAnimDictLoaded(dict) do
            if GetGameTimer() > limit then return { ok = false, err = "anim_timeout" } end
            Wait(10)
        end
        TaskPlayAnim(ped, dict, name, 8.0, -8.0, -1, data.loop and 1 or 0, 0.0, false, 0, false, "", false)
        RemoveAnimDict(dict)
        return { ok = true }
    end
    return { ok = false, err = "invalid_anim" }
end

-- ----------------------------------------------------------------------------
-- Camera
-- ----------------------------------------------------------------------------
local function dirFromRot(pitch, yaw)
    local p, y = math.rad(pitch), math.rad(yaw)
    return vector3(-math.sin(y) * math.cos(p), math.cos(y) * math.cos(p), math.sin(p))
end

local function lookAt(from, to)
    local d = to - from
    local horiz = math.sqrt(d.x * d.x + d.y * d.y)
    state.pitch = math.deg(math.atan(d.z, horiz))
    state.yaw = math.deg(math.atan(-d.x, d.y))
end

local function applyCam()
    if not state.cam then return end
    SetCamCoord(state.cam, state.camPos.x, state.camPos.y, state.camPos.z)
    SetCamRot(state.cam, state.pitch, 0.0, state.yaw, 2)
    SetCamFov(state.cam, state.fov)
end

local PRESETS = {
    full  = { dist = 3.4, h = 0.20, th = 0.00, fov = 50.0 },
    face  = { dist = 1.25, h = 0.62, th = 0.60, fov = 45.0 },
    torso = { dist = 2.00, h = 0.35, th = 0.25, fov = 48.0 },
    legs  = { dist = 2.20, h = -0.25, th = -0.45, fov = 48.0 },
    feet  = { dist = 1.70, h = -0.55, th = -0.80, fov = 48.0 },
    back  = { dist = -3.4, h = 0.20, th = 0.00, fov = 50.0 },
}

local function camPreset(name)
    local p = PRESETS[name] or PRESETS.full
    local ped = EP()
    local pos = GetEntityCoords(ped)
    local fwd = GetEntityForwardVector(ped)
    state.camPos = pos + fwd * p.dist + vector3(0.0, 0.0, p.h)
    lookAt(state.camPos, pos + vector3(0.0, 0.0, p.th))
    state.fov = p.fov
    applyCam()
end

-- Orbit around the ped: angle (degrees, 0 = in front), height (target height offset), dist (metres)
local function camOrbit(o)
    local ped = EP()
    local pos = GetEntityCoords(ped)
    local h = math.rad(GetEntityHeading(ped) + (tonumber(o.angle) or 0.0))
    local dir = vector3(-math.sin(h), math.cos(h), 0.0)
    local target = pos + vector3(0.0, 0.0, clamp(tonumber(o.height) or 0.0, -1.2, 1.2))
    state.camPos = target + dir * clamp(tonumber(o.dist) or 2.5, 0.3, (tonumber(Config.Camera.MaxDistance) or 0) > 0 and Config.Camera.MaxDistance or 50.0) + vector3(0.0, 0.0, tonumber(o.lift) or 0.05)
    lookAt(state.camPos, target)
    if o.fov then state.fov = tonumber(o.fov) or state.fov end
    applyCam()
end

local function createCam()
    if state.cam and DoesCamExist(state.cam) then return end
    state.cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    camPreset("full")
    SetCamActive(state.cam, true)
    RenderScriptCams(true, true, 500, true, true)
end

local function destroyCam()
    if state.cam and DoesCamExist(state.cam) then
        RenderScriptCams(false, true, 500, true, true)
        SetCamActive(state.cam, false)
        DestroyCam(state.cam, true)
    end
    state.cam = nil
    state.keys = {}
    if state.camFocus then ClearFocus() state.camFocus = false end
end

-- Per-frame loop only while the editor is open
local function editorLoop()
    CreateThread(function()
        while state.open do
            local ped = EP()
            if state.cam and not state.walkMode then
                local dt = GetFrameTime()
                -- câmera solta (igual ao Spawner): WASD anda, E/Espaço sobe, Q desce, SHIFT rápido, CTRL lento
                -- loose camera (like the Spawner): WASD moves, E/Space up, Q down, SHIFT fast, CTRL slow
                local k = state.keys
                local sp = Config.Camera.MoveSpeed
                if k.Shift or state.fast then sp = sp * Config.Camera.FastMultiplier end
                if k.Ctrl then sp = sp * (Config.Camera.SlowMultiplier or 0.25) end
                local speed = sp * dt
                local fwd = dirFromRot(state.pitch, state.yaw)
                local right = vector3(math.cos(math.rad(state.yaw)), math.sin(math.rad(state.yaw)), 0.0)
                local move = vector3(0.0, 0.0, 0.0)
                if k.W then move = move + fwd end
                if k.S then move = move - fwd end
                if k.D then move = move + right end
                if k.A then move = move - right end
                if k.E or k.Space then move = move + vector3(0.0, 0.0, 1.0) end
                if k.Q then move = move - vector3(0.0, 0.0, 1.0) end
                if state.camControl then
                    local rs = Config.Camera.RotateSpeed * dt
                    if k.UpArrow then state.pitch = state.pitch + rs end
                    if k.DownArrow then state.pitch = state.pitch - rs end
                    if k.LeftArrow then state.yaw = state.yaw + rs end
                    if k.RightArrow then state.yaw = state.yaw - rs end
                end
                state.camPos = state.camPos + move * speed
                state.pitch = clamp(state.pitch, -89.0, 89.0)
                state.fov = clamp(state.fov, Config.Camera.MinFov, Config.Camera.MaxFov)

                -- limite opcional (Config.Camera.MaxDistance = 0: sem limite) / optional limit (0 = none)
                local pedPos = GetEntityCoords(ped)
                local diff = state.camPos - pedPos
                local dist = #diff
                local maxD = tonumber(Config.Camera.MaxDistance) or 0
                if maxD > 0 and dist > maxD then
                    state.camPos = pedPos + diff / dist * maxD
                    dist = maxD
                end
                applyCam()
                -- carrega o mundo onde a câmera está / stream the world where the camera is
                if dist > 40.0 then
                    N(0x25F6EF88664540E2, state.camPos.x, state.camPos.y, state.camPos.z, 0.0, 0.0, 0.0) -- SET_FOCUS_POS_AND_VEL
                    state.camFocus = true
                elseif state.camFocus then
                    ClearFocus()
                    state.camFocus = false
                end
            end
            if state.armsOpen and not state.walkMode then
                ClearPedTasksImmediately(ped, false, false)
            end
            if state.facialMood then
                N(0x8B3B71C80A29A4BB, ped, state.facialMood, 6) -- _REQUEST_PED_FACIAL_MOOD_THIS_FRAME
            end
            Wait(0)
        end
    end)
end



-- ----------------------------------------------------------------------------
-- Open / close
-- ----------------------------------------------------------------------------
local function restoreWorld()
    if state.timeOverride then N(0xD972DF67326F966E); state.timeOverride = false end -- NETWORK_CLEAR_CLOCK_TIME_OVERRIDE
    if state.weatherOverride then
        N(0xD74ACDF7DB8114AF, false) -- _SET_WEATHER_TYPE_FROZEN
        N(0x80A398F16FFE3CC3)        -- CLEAR_OVERRIDE_WEATHER
        state.weatherOverride = false
    end
end

-- ----------------------------------------------------------------------------
-- Studio: every time the editor opens, the player is placed on the pedestal
-- ----------------------------------------------------------------------------
local function studioCfg() return Config.Studio or {} end

local function moveTo(x, y, z, h)
    local ped = PlayerPedId()
    ClearPedTasksImmediately(ped, false, false)
    FreezeEntityPosition(ped, false)
    RequestCollisionAtCoord(x, y, z)
    SetEntityCoords(ped, x, y, z, false, false, false, false)
    SetEntityHeading(ped, h or 0.0)
    local limit = GetGameTimer() + 5000
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < limit do
        RequestCollisionAtCoord(x, y, z)
        Wait(0)
    end
    -- Put the feet on whatever is under the coordinate (the pedestal) and let the ped land
    -- before the editor freezes it, otherwise it stays hanging in the air.
    N(0x9587913B9E772D29, ped, true) -- PLACE_ENTITY_ON_GROUND_PROPERLY
    SetEntityHeading(ped, h or 0.0)
    Wait(100)
    limit = GetGameTimer() + 2000
    while GetGameTimer() < limit do
        local v = GetEntityVelocity(ped)
        if not IsEntityInAir(ped) and math.abs(v.z) < 0.05 then break end
        Wait(0)
    end
end

local opening = false
local function openEditor()
    if state.open then
        SetNuiFocus(true, true)
        return
    end
    if opening then return end
    opening = true

    local cfg = studioCfg()
    if cfg.Enabled and cfg.Coords then
        moveTo(cfg.Coords.x, cfg.Coords.y, cfg.Coords.z, cfg.Coords.w)
    end

    local ped = PlayerPedId()
    state.open = true
    LocalPlayer.state:set('gardenHideHud', true, false)
    LocalPlayer.state:set('pedEditorOpen', true, false)   -- avisa outros scripts que o editor está aberto / tells other scripts the editor is open
    state.walkMode = false
    state.armsOpen = false
    state.headingOffset = 0.0
    state.baseHeading = GetEntityHeading(ped)
    FreezeEntityPosition(ped, true)
    DisplayRadar(false)
    createCam()
    editorLoop()

    if not original then captureOriginal() end
    local info = pedInfo(ped)
    SendNUIMessage({
        action = "open", language = Config.Language, ped = info, resource = GetCurrentResourceName(),
        customPeds = customPedList(),
        materials = Config.Materials or {},
    })
    SetNuiFocus(true, true)
    opening = false
end

-- Peds custom do servidor: os do Config + todo recurso que registra PED_METADATA_FILE (ex.: [peds]/cs_mabel).
-- Assim as roupas e cabelos custom deles entram na lista de Peds e na Loja NPC sem cadastrar na mão.
-- Server custom peds: Config ones + every resource that registers PED_METADATA_FILE (e.g. [peds]/cs_mabel).
local customCache = nil
function customPedList()
    if customCache then return customCache end
    local out, seen = {}, {}
    local function add(n) n = tostring(n or ""):lower() if n ~= "" and not seen[n] then seen[n] = true out[#out + 1] = n end end
    for _, n in ipairs(Config.CustomPeds or {}) do add(n) end
    if Config.AutoCustomPeds ~= false then
        for i = 0, GetNumResources() - 1 do
            local res = GetResourceByFindIndex(i)
            if res and GetResourceState(res) == "started" then
                local n = GetNumResourceMetadata(res, "data_file") or 0
                for j = 0, n - 1 do
                    if GetResourceMetadata(res, "data_file", j) == "PED_METADATA_FILE" then
                        if IsModelInCdimage(GetHashKey(res)) then add(res) end
                        break
                    end
                end
            end
        end
    end
    customCache = out
    return out
end
AddEventHandler("onClientResourceStart", function() customCache = nil end)

local function closeEditor()
    if not state.open then return end
    state.open = false
    LocalPlayer.state:set('gardenHideHud', false, false)
    LocalPlayer.state:set('pedEditorOpen', false, false)
    state.walkMode = false
    state.armsOpen = false
    state.camControl = false
    destroyCam()
    layersClear()   -- 29/11: a camada extra é só prévia do editor
    if mannequin and DoesEntityExist(mannequin) then DeleteEntity(mannequin) end
    mannequin = nil
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, false)
    ClearPedTasks(ped)
    DisplayRadar(true)
    restoreWorld()
    clearDonors(false)
    state.watchUntil = GetGameTimer() + 60000   -- vigia o ped mais 1 min / watch the ped 1 more minute
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
end

-- permission check (server decides, see Config.Permission)
local permWaiting = false
RegisterNetEvent("garden_pededitor:canUseResult", function(allowed)
    permWaiting = false
    if allowed then
        openEditor()
    else
        local msg = (Config.Language == "pt") and "Voce nao tem permissao para usar o Ped Editor."
            or (Config.Language == "es") and "No tienes permiso para usar el Ped Editor."
            or "You don't have permission to use the Ped Editor."
        if GetResourceState("ox_lib") == "started" then
            TriggerEvent("ox_lib:notify", { title = "Garden Ped Editor", description = msg, type = "error" })
        else
            print("^1[Garden Ped Editor]^7 " .. msg)
        end
    end
end)

local function requestOpen()
    if state.open or (Config.Permission and Config.Permission.Enabled == false) then return openEditor() end
    if permWaiting then return end
    permWaiting = true
    TriggerServerEvent("garden_pededitor:canUse")
    SetTimeout(5000, function() permWaiting = false end)
end

RegisterCommand(Config.Command, requestOpen, false)
if Config.OpenKey and Config.OpenKey ~= "" and type(RegisterKeyMapping) == "function" then
    RegisterKeyMapping(Config.Command, "Garden Ped Editor", "keyboard", Config.OpenKey)
end

-- ----------------------------------------------------------------------------
-- NUI callbacks
-- ----------------------------------------------------------------------------
local function reply(cb) return function(res) cb(res) end end

RegisterNUICallback("close", function(_, cb) closeEditor(); cb({ ok = true }) end)

-- liga/desliga o manequim / toggles the mannequin
RegisterNUICallback("mannequin", function(data, cb)
    queue(function()
        if data and data.on then
            if mannequin and DoesEntityExist(mannequin) then DeleteEntity(mannequin) end
            mannequin = nil
            local me = PlayerPedId()
            local model = (data.model and data.model ~= "") and parseHash(data.model) or GetEntityModel(me)
            if model == 0 or not IsModelInCdimage(model) or not IsModelValid(model) then return { ok = false, err = "invalid_model" } end
            local dist = tonumber(Config.MannequinDistance) or 3.0
            local pos = GetEntityCoords(me) + GetEntityForwardVector(me) * dist
            local np = makeMannequin(model, pos, (GetEntityHeading(me) + 180.0) % 360.0)
            SetModelAsNoLongerNeeded(model)
            if not np then return { ok = false, err = "model_timeout" } end
            mannequin = np
            equipPreset(np, 0)
            settle(np)
            state.baseHeading = GetEntityHeading(np)
            state.headingOffset = 0.0
            camPreset("full")
            local info = pedInfo(np)
            info.ok = true
            info.mannequin = true
            return info
        else
            if mannequin and DoesEntityExist(mannequin) then DeleteEntity(mannequin) end
            mannequin = nil
            local me = PlayerPedId()
            state.baseHeading = GetEntityHeading(me)
            state.headingOffset = 0.0
            camPreset("full")
            local info = pedInfo(me)
            info.ok = true
            info.mannequin = false
            return info
        end
    end, reply(cb))
end)

RegisterNUICallback("setPed", function(data, cb)
    queue(function()
        local r = setModel(data.model, data.outfit or 0)
        if r.ok then lastGood = { model = data.model, outfit = data.outfit or 0, tags = {}, shop = {}, face = {} } end
        return r
    end, reply(cb))
end)

RegisterNUICallback("setOutfit", function(data, cb)
    queue(function()
        local ped = EP()
        equipPreset(ped, data.outfit or 0)
        settle(ped)
        lastGood = { model = hex(GetEntityModel(ped)), outfit = data.outfit or 0, tags = {}, shop = {}, face = {} }
        return pedInfo(ped)
    end, reply(cb), "setOutfit")
end)

RegisterNUICallback("randomOutfit", function(_, cb)
    queue(function()
        local ped = EP()
        if isMpPed(ped) then
            local n = N(0x10C70A515BC03707, ped, Citizen.ResultAsInteger()) or 1
            local pick = math.random(0, math.max(0, n - 1))
            equipPreset(ped, pick)
            settle(ped)
            local info = pedInfo(ped)
            info.outfit = pick
            return info
        end
        N(0x283978A15512B2FE, ped, true) -- _SET_RANDOM_OUTFIT_VARIATION
        settle(ped)
        return pedInfo(ped)
    end, reply(cb))
end)

RegisterNUICallback("undress", function(data, cb)
    queue(function() undress(EP(), data and data.mode) end, reply(cb))
end)

RegisterNUICallback("applyTags", function(data, cb)
    queue(function()
        local ped = EP()
        local applied, failed = 0, 0
        for i, t in ipairs(data.tags or {}) do
            if i > Config.MaxItemsPerList then break end
            if applyTag(ped, t) then applied = applied + 1 else failed = failed + 1 end
        end
        settle(ped)
        return { ok = true, applied = applied, failed = failed }
    end, reply(cb))
end)

-- Live tint preview: skips the queue wait so sliders feel instant
-- Live tint preview: only the latest request is applied, and only once the ped finished loading
-- the previous one (stacking changes while the ped loads is what makes it blink / vanish)
local previewPending, previewBusy = nil, false
RegisterNUICallback("previewTag", function(data, cb)
    cb({ ok = true })
    if type(data) ~= "table" or not data.drawable or data.drawable == "" then return end
    previewPending = data
    if previewBusy then return end
    previewBusy = true
    CreateThread(function()
        while previewPending do
            while jobRunning or #jobs > 0 do Wait(20) end
            local t = previewPending
            previewPending = nil
            local ped = EP()
            waitPedReady(ped, 1500)
            if applyTag(ped, t) then settle(ped, 1500) end
        end
        previewBusy = false
    end)
end)

-- Category the game put a drawable in, so the piece can later be hidden or replaced on its own
local function categoryOf(ped, drawable)
    local want = u32(parseHash(drawable))
    if want == 0 then return "" end
    local n = N(0x90403E8107B60E81, ped, Citizen.ResultAsInteger()) or 0 -- _GET_NUM_COMPONENTS_IN_PED
    for i = 0, math.min(n, 120) - 1 do
        local _, d = N(0xA9C28516A6DC9D56, ped, i, -- GET_META_PED_ASSET_GUIDS
            Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(),
            Citizen.ReturnResultAnyway(), Citizen.ResultAsInteger())
        if d and u32(d) == want then
            local c = catAt(ped, i)
            if c ~= 0 then return hex(c) end
        end
    end
    return ""
end

-- Piece-by-piece changes (wear, replace, hide, remove) without rebuilding the whole ped.
-- data.remove = categories to take off first, data.tags = pieces to put on, data.look = the look after the change
RegisterNUICallback("wearTags", function(data, cb)
    queue(function()
        local ped = EP()
        -- duas peças da mesma categoria (ex.: dois cabelos de um ped importado): vestir uma por uma deixaria
        -- só a última, então a tela refaz o look inteiro, que guarda as duas a partir do outfit do ped.
        -- two pieces in one category (e.g. two hairs from an imported ped): wearing them one by one keeps
        -- only the last, so the page rebuilds the whole look, which keeps both from the ped outfit.
        local seen = {}
        for _, t in ipairs(data.tags or {}) do
            local c = u32(parseHash(t.category))
            if c ~= 0 then
                if seen[c] and seen[c] ~= u32(parseHash(t.drawable)) and type(data.look) == "table" then
                    return { ok = false, err = "same_category" }
                end
                seen[c] = u32(parseHash(t.drawable))
            end
        end
        for _, c in ipairs(data.remove or {}) do
            local h = parseHash(c)
            if h ~= 0 then N(0xD710A5007C2AC539, ped, h, 0) end -- REMOVE_TAG_FROM_META_PED
        end
        local list = data.tags or {}
        useDonors(list, false)   -- textura carregada antes de vestir / texture loaded before wearing
        for i, t in ipairs(list) do
            if i > Config.MaxItemsPerList then break end
            applyTag(ped, t)
        end
        local ok = settle(ped, 6000) and pedVisible(ped)
        if not ok then ok = settle(ped, 4000) and pedVisible(ped) end
        local cats = {}
        for i, t in ipairs(list) do
            cats[i] = (t.category and t.category ~= "") and t.category or categoryOf(ped, t.drawable)
        end
        if ok and type(data.look) == "table" then
            lastGood = json.decode(json.encode(data.look)) useDonors(data.look.tags, true)
            -- 29/11: as categorias que o jogo acabou de dizer entram no look antes de olhar as camadas
            for i, t in ipairs(list) do
                if cats[i] and cats[i] ~= "" then
                    for _, lt in ipairs(lastGood.tags or {}) do
                        if (not lt.category or lt.category == "") and u32(parseHash(lt.drawable)) == u32(parseHash(t.drawable)) then lt.category = cats[i] end
                    end
                end
            end
            layersSync(ped, lastGood)
        end
        return { ok = ok, err = (not ok) and "not_ready" or nil, categories = cats }
    end, reply(cb))
end)

-- Takes ONE piece off the ped and keeps everything else exactly as it is (used by hide and delete).
-- REMOVE_TAG_FROM_META_PED takes off a whole category, so every other piece that shares that
-- category (body, head, other clothes) is read before and put back right after. The ped is never
-- re-dressed from its preset here, so nothing else changes or disappears.
RegisterNUICallback("takeOffTag", function(data, cb)
    queue(function()
        local ped = EP()
        local want = u32(parseHash(data.drawable))
        if want == 0 then return { ok = false, err = "missing_drawable" } end
        local before = readPed(ped).tags
        local cats, found = {}, false
        for _, t in ipairs(before) do
            if u32(parseHash(t.drawable)) == want then
                found = true
                local c = u32(parseHash(t.category))
                if c ~= 0 then cats[c] = true end
            end
        end
        if not found then return { ok = true, gone = true } end
        if next(cats) == nil and data.category and data.category ~= "" then
            local c = u32(parseHash(data.category))
            if c ~= 0 then cats[c] = true end
        end
        if next(cats) == nil then return { ok = false, err = "no_category" } end

        local keep = {}
        for _, t in ipairs(before) do
            if u32(parseHash(t.drawable)) ~= want and cats[u32(parseHash(t.category))] then keep[#keep + 1] = t end
        end
        for c in pairs(cats) do N(0xD710A5007C2AC539, ped, c, 0) end -- REMOVE_TAG_FROM_META_PED
        for _, t in ipairs(keep) do applyTag(ped, t) end
        local ok = settle(ped, 6000) and pedVisible(ped)
        if not ok then ok = settle(ped, 4000) and pedVisible(ped) end
        if not ok then
            -- safety net: put back every piece the ped had, except the one taken off
            for _, t in ipairs(before) do
                if u32(parseHash(t.drawable)) ~= want then applyTag(ped, t) end
            end
            ok = settle(ped, 6000) and pedVisible(ped)
        end
        if not ok then
            -- last resort: the ped goes back exactly as it was (piece included)
            for _, t in ipairs(before) do applyTag(ped, t) end
            settle(ped, 6000)
            return { ok = false, err = "kept" }
        end
        if type(data.look) == "table" then lastGood = json.decode(json.encode(data.look)) useDonors(data.look.tags, true) layersSync(ped, lastGood) end
        return { ok = true, kept = #keep }
    end, reply(cb))
end)

RegisterNUICallback("applyShop", function(data, cb)
    queue(function()
        local ped = EP()
        -- one piece per category: clears the old shop item AND any metatag of that category first
        -- (neckwear used to stack: the outfit's own scarf is a metatag, not a shop item)
        -- uma peça por categoria: tira o item antigo E a metatag da categoria (lenço não empilha mais)
        local cat = parseHash(data.category)
        if cat ~= 0 then
            N(0xDF631E4BCE1B1FC4, ped, cat, 0, false) -- REMOVE_SHOP_ITEM_FROM_PED_BY_CATEGORY
            N(0xD710A5007C2AC539, ped, cat, 0)        -- REMOVE_TAG_FROM_META_PED
            settle(ped)
        end
        local ok = applyShop(ped, data.hash, true)
        settle(ped)
        -- peça de baixo vestida por último: o que já estava por cima volta por cima
        -- under piece put on last: what was already on top goes back on top
        if ok then restackAbove(ped, cat ~= 0 and u32(cat) or shopCat(ped, data)) end
        return { ok = ok }
    end, reply(cb))
end)

RegisterNUICallback("removeShopCategory", function(data, cb)
    queue(function()
        local ped = EP()
        local cat = parseHash(data.category)
        N(0xDF631E4BCE1B1FC4, ped, cat, 0, false) -- REMOVE_SHOP_ITEM_FROM_PED_BY_CATEGORY
        N(0xD710A5007C2AC539, ped, cat, 0)        -- REMOVE_TAG_FROM_META_PED (metatags too / metatags também)
        settle(ped)
    end, reply(cb))
end)

RegisterNUICallback("shopTint", function(data, cb)
    cb({ ok = true })
    throttle("tint:" .. tostring(data and data.category), function() applyShopTint(EP(), data) end)
end)

-- Layers (drawable/albedo/normal/material) behind a shop item, found by removing the item and
-- comparing what disappeared from the ped. Used by "Sewing" and "Copy item".
local function tagKey(t) return (t.drawable or "") .. "|" .. (t.albedo or "") end
RegisterNUICallback("shopLayers", function(data, cb)
    queue(function()
        local ped = EP()
        local cat = parseHash(data.category)
        local before = readPed(ped).tags
        if cat ~= 0 then
            N(0xDF631E4BCE1B1FC4, ped, cat, 0, false)
            N(0xD710A5007C2AC539, ped, cat, 0)
        end
        N(0x0D7FFA1B2F69ED82, ped, parseHash(data.hash), 0, false) -- _REMOVE_SHOP_ITEM_FROM_PED
        settle(ped)
        Wait(50)
        local afterSet = {}
        for _, t in ipairs(readPed(ped).tags) do afterSet[tagKey(t)] = true end
        local layers = {}
        for _, t in ipairs(before) do
            if not afterSet[tagKey(t)] then layers[#layers + 1] = t end
        end
        -- put the item back exactly as it was
        applyShop(ped, data)
        settle(ped)
        applyShopTint(ped, data)
        if #layers == 0 then
            local metaType = N(0xEC9A1261BF0CE510, ped, Citizen.ResultAsInteger()) or 0
            local _, d, a, nm, m = N(0x63342C50EC115CE8, parseHash(data.hash), 0, ped, metaType, true, -- _GET_SHOP_ITEM_BASE_LAYERS
                Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(),
                Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueInt(),
                Citizen.ReturnResultAnyway(), Citizen.ResultAsInteger())
            if d and u32(d) ~= 0 then
                layers[1] = { drawable = hex(d), albedo = hex(a), normal = hex(nm), material = hex(m), palette = "", tint0 = 0, tint1 = 0, tint2 = 0 }
            end
        end
        if #layers == 0 then return { ok = false, err = "no_layers" } end
        return { ok = true, layers = layers }
    end, reply(cb))
end)

-- NPC wardrobe: spawns the NPC hidden under the map, reads every piece it wears and deletes it

-- ============================================================================
--  Ajuste de chapéu: um chapéu-objeto preso no osso da cabeça, com posição e ângulo ao vivo.
--  Hat fitting: a hat object attached to the head bone, live position and angle.
--  Serve para achar o encaixe; depois o chapéu do outfit é refeito no Blender com esses números.
--  Used to find the fit; the outfit hat is then rebuilt in Blender with these numbers.
-- ============================================================================
local hatObj = nil
local hatHidden = nil   -- chapéu do outfit escondido durante o ajuste / outfit hat hidden while fitting
local hatKnocked = nil  -- chapéu do ped tirado da cabeça (objeto do próprio jogo) / ped hat knocked off (game object)
local HATS_CAT = GetHashKey("hats")
local function hatRestore()
    if hatKnocked then
        local ped, k = EP(), hatKnocked
        hatKnocked = nil
        N(0xACA45DDCEF6071C4, PlayerId(), true)            -- _SET_PLAYER_CAN_PICKUP_HAT
        if k.tag or k.shop then
            if hatObj and DoesEntityExist(hatObj) then DetachEntity(hatObj, false, false) DeleteObject(hatObj) end
            hatObj = nil
            if k.tag then applyTag(ped, k.tag)
            else applyShop(ped, k.shop, true) applyShopTint(ped, k.shop) end
            settle(ped)
        elseif hatObj and DoesEntityExist(hatObj) then
            -- chapéu que não sabemos de onde veio: põe de volta do jeito do jogo / unknown origin: the game puts it back
            DetachEntity(hatObj, false, false)
            N(0xAA0AF6025160243A, hatObj, ped)             -- _TASK_EQUIP_HAT
            hatObj = nil
        end
        return
    end
    if hatHidden then
        local ped = EP()
        applyTag(ped, hatHidden)
        hatHidden = nil
        settle(ped)
    end
end
local HAT_BONES = { PH_Hat_loc = 37762, SKEL_Head = 21030 }
local function hatBoneIndex(ped, name)
    name = HAT_BONES[name] and name or "PH_Hat_loc"
    local idx = GetEntityBoneIndexByName(ped, name)
    if not idx or idx < 0 then idx = GetPedBoneIndex(ped, HAT_BONES[name]) end
    return idx
end
local function hatDelete()
    if hatObj and DoesEntityExist(hatObj) then DetachEntity(hatObj, false, false) DeleteObject(hatObj) end
    if hatObj and DoesEntityExist(hatObj) then DeleteEntity(hatObj) end
    hatObj = nil
end
local function num(v) return (tonumber(v) or 0) + 0.0 end
local function hatAttach(d)
    if not hatObj or not DoesEntityExist(hatObj) or type(d) ~= "table" then return false end
    local ped = EP()
    AttachEntityToEntity(hatObj, ped, hatBoneIndex(ped, d.bone),
        num(d.x), num(d.y), num(d.z), num(d.rx), num(d.ry), num(d.rz),
        false, false, false, false, 2, true)
    return true
end

-- tira o chapéu que o ped está usando (loja, NPC ou metatag) e devolve o objeto dele
-- knocks off whatever hat the ped wears (shop, NPC or metatag) and returns its object
local function knockHat(ped)
    local before = N(0x1F714E7A9DADFC42, ped)              -- _GET_PED_LAST_DROPPED_HAT
    for _, p in ipairs({ { true, true, true, true }, { false, true, false, false }, { true, false, false, false } }) do
        N(0x6FD7816A36615F48, ped, p[1], p[2], p[3], p[4]) -- KNOCK_OFF_PED_PROP
        local limit = GetGameTimer() + 900
        while GetGameTimer() < limit do
            Wait(50)
            local o = N(0x1F714E7A9DADFC42, ped)
            if o and o ~= 0 and o ~= before and DoesEntityExist(o) then return o end
        end
    end
    return nil
end

RegisterNUICallback("hatSpawn", function(data, cb)
    queue(function()
        -- chapéu do próprio ped: usa o chapéu de verdade (qualquer chapéu de loja ou NPC)
        -- the ped's own hat: uses the real hat (any shop or NPC hat)
        if data.fromPed then
            local ped = EP()
            if not (hatKnocked and hatObj and DoesEntityExist(hatObj)) then
                hatDelete()
                N(0xACA45DDCEF6071C4, PlayerId(), false)    -- _SET_PLAYER_CAN_PICKUP_HAT (sem prompt de pegar)
                local o = knockHat(ped)
                if not o then N(0xACA45DDCEF6071C4, PlayerId(), true) return { ok = false, err = "no_hat" } end
                SetEntityAsMissionEntity(o, true, true)
                SetEntityCollision(o, false, false)
                SetEntityInvincible(o, true)
                hatObj = o
                hatKnocked = { tag = type(data.hide) == "table" and data.hide.drawable and data.hide or nil,
                               shop = type(data.shop) == "table" and data.shop.hash and data.shop or nil }
            end
            hatAttach(data)
            return { ok = true }
        end
        local model = parseHash(data.model)
        if model == 0 or not IsModelInCdimage(model) then
            return { ok = false, err = (type(data.hide) == "table") and "no_preview" or "invalid_model" }
        end
        if hatKnocked then hatRestore() end
        RequestModel(model)
        local limit = GetGameTimer() + Config.ModelLoadTimeout
        while not HasModelLoaded(model) do
            if GetGameTimer() > limit then SetModelAsNoLongerNeeded(model) return { ok = false, err = "model_timeout" } end
            Wait(10)
        end
        hatDelete()
        -- chapéu do próprio ped: esconde o do outfit enquanto a prévia está na cabeça
        -- ped's own hat: hides the outfit one while the preview is on the head
        if type(data.hide) == "table" and data.hide.drawable then
            if not hatHidden then hatHidden = data.hide end
            N(0xD710A5007C2AC539, EP(), HATS_CAT, 0) -- REMOVE_TAG_FROM_META_PED
            settle(EP())
        end
        local p = GetEntityCoords(EP())
        hatObj = CreateObject(model, p.x, p.y, p.z + 1.0, false, false, false, false, false)
        SetModelAsNoLongerNeeded(model)
        if not hatObj or hatObj == 0 or not DoesEntityExist(hatObj) then hatObj = nil return { ok = false, err = "spawn_failed" } end
        SetEntityCollision(hatObj, false, false)
        SetEntityInvincible(hatObj, true)
        hatAttach(data)
        return { ok = true }
    end, reply(cb))
end)

-- live: fora da fila para os sliders ficarem instantâneos / outside the queue so sliders are instant
RegisterNUICallback("hatMove", function(data, cb) cb({ ok = hatAttach(data) }) end)
RegisterNUICallback("hatClear", function(_, cb)
    queue(function() hatRestore() hatDelete() hatRestore() return { ok = true } end, reply(cb))
end)
AddEventHandler("onResourceStop", function(res) if res == GetCurrentResourceName() then hatDelete() end end)

RegisterNUICallback("npcClothes", function(data, cb)
    queue(function()
        local model = parseHash(data.model)
        if model == 0 or not IsModelInCdimage(model) or not IsModelValid(model) then return { ok = false, err = "invalid_model" } end
        RequestModel(model)
        local limit = GetGameTimer() + Config.ModelLoadTimeout
        while not HasModelLoaded(model) do
            if GetGameTimer() > limit then SetModelAsNoLongerNeeded(model); return { ok = false, err = "model_timeout" } end
            Wait(10)
        end
        local p = GetEntityCoords(EP())
        local npc = CreatePed(model, p.x, p.y, p.z - 25.0, 0.0, false, false, false, false)
        SetModelAsNoLongerNeeded(model)
        if not npc or npc == 0 or not DoesEntityExist(npc) then return { ok = false, err = "spawn_failed" } end
        SetEntityAsMissionEntity(npc, true, true) -- o jogo nao apaga sozinho / never auto-cleaned
        SetEntityVisible(npc, false)
        SetEntityCollision(npc, false, false)
        FreezeEntityPosition(npc, true)
        SetEntityInvincible(npc, true)
        SetBlockingOfNonTemporaryEvents(npc, true)
        waitPedReady(npc)
        equipPreset(npc, data.outfit or 0)
        settle(npc)
        Wait(100)
        local r = readPed(npc)
        keepDonor(model, npc, data.outfit or 0)
        r.ok = true
        return r
    end, reply(cb))
end)

RegisterNUICallback("expression", function(data, cb)
    queue(function()
        local ped = EP()
        local ok = true
        if data.facial ~= nil then ok = applyFacial(ped, data.facial) end
        if data.loco ~= nil then applyLoco(ped, data.loco) end
        if data.playerMood ~= nil then applyPlayerMood(data.playerMood) end
        if data.mood ~= nil then
            local m = math.tointeger(tonumber(data.mood))
            state.facialMood = (m and m ~= 0) and m or nil
        end
        if data.dmgClear then clearDamage(ped, data.dmgClear) end
        if type(data.decalAdd) == "string" then applyDecal(ped, data.decalAdd) end
        if type(data.decals) == "table" then
            clearDamage(ped, "all")
            for _, d in ipairs(data.decals) do applyDecal(ped, d) end
            if data.wet == nil then applyWet(ped, state.wet or 0) end
        end
        if data.wet ~= nil then applyWet(ped, data.wet) end
        if data.clean ~= nil then
            local c = math.tointeger(tonumber(data.clean))
            if c and c >= 0 then N(0x7528720101A807A5, ped, c) end
        end
        return { ok = ok, err = ok and nil or "invalid_anim" }
    end, reply(cb))
end)

RegisterNUICallback("skin", function(data, cb)
    queue(function()
        local ped = EP()
        if not isMpPed(ped) then return { ok = false, err = "mp_only" } end
        applySkin(ped, data)
        return { ok = true }
    end, reply(cb))
end)

RegisterNUICallback("restoreOriginal", function(_, cb)
    queue(function()
        if not original then return { ok = false, err = "no_original" } end
        local r = rebuild(original)
        r.original = original
        return r
    end, reply(cb))
end)

RegisterNUICallback("setOriginal", function(_, cb)
    queue(function() captureOriginal(); return { ok = true, original = original } end, reply(cb))
end)

RegisterNUICallback("clean", function(_, cb)
    cleanPed(EP())
    cb({ ok = true })
end)

RegisterNUICallback("anim", function(data, cb)
    if data.stop then
        stopAnim(EP())
        cb({ ok = true })
        return
    end
    queue(function() return playAnim(data) end, reply(cb))
end)

-- ----------------------------------------------------------------------------
-- Server storage (piece names and saved looks), see game/server/server.lua
-- ----------------------------------------------------------------------------
local srvReq, srvSeq = {}, 0
RegisterNetEvent("garden_pededitor:res", function(id, res)
    local p = srvReq[id]
    if p then srvReq[id] = nil; p:resolve(res) end
end)
RegisterNetEvent("garden_pededitor:name", function(key, name)
    if state.open then SendNUIMessage({ action = "name", key = key, name = name }) end
end)
-- uma chamada ao servidor por vez (clicar várias vezes não dispara um monte de pedidos juntos)
local srvBusy = false
local function serverCall(op, data)
    local waitUntil = GetGameTimer() + 30000
    while srvBusy and GetGameTimer() < waitUntil do Wait(50) end
    srvBusy = true
    srvSeq = srvSeq + 1
    local id, p = srvSeq, promise.new()
    srvReq[id] = p
    TriggerServerEvent("garden_pededitor:req", id, op, data or {})
    SetTimeout(30000, function()   -- respostas grandes chegam em segundo plano: espera mais
        if srvReq[id] then srvReq[id] = nil; p:resolve({ ok = false, err = "timeout" }) end
    end)
    local res = Citizen.Await(p)
    srvBusy = false
    return res
end
RegisterNUICallback("db", function(data, cb)
    CreateThread(function()
        local ok, res = pcall(serverCall, tostring(data and data.op or ""), data and data.data or {})
        cb(ok and res or { ok = false, err = "server" })
    end)
end)

RegisterNUICallback("rebuild", function(data, cb)
    queue(function() return rebuild(data or {}) end, reply(cb))
end)

RegisterNUICallback("readPed", function(_, cb)
    queue(readPed, reply(cb))
end)

RegisterNUICallback("body", function(data, cb)
    queue(function()
        local ped = EP()
        applyBody(ped, data)
        settle(ped)
        applyScale(ped, data)
    end, reply(cb))
end)

RegisterNUICallback("faceFeature", function(data, cb)
    cb({ ok = true })
    local idx, val = math.tointeger(tonumber(data.index)), tonumber(data.value)
    if not (idx and val) then return end
    throttle("face:" .. idx, function()
        local ped = EP()
        N(0x5653AB26C82938CF, ped, idx, clamp(val, -2.0, 2.0))
        N(0xCC8CA3E88256E58F, ped, false, true, true, true, false)
    end)
end)

RegisterNUICallback("scale", function(data, cb)
    cb({ ok = true })
    throttle("scale", function() applyScale(EP(), data) end)
end)

RegisterNUICallback("pose", function(data, cb)
    local ped = EP()
    if data.arms ~= nil then
        state.armsOpen = data.arms and true or false
        if not state.armsOpen then ClearPedTasks(ped) end
    end
    if data.heading ~= nil then
        state.headingOffset = tonumber(data.heading) or 0.0
        SetEntityHeading(ped, (state.baseHeading + state.headingOffset) % 360.0)
    end
    cb({ ok = true })
end)

RegisterNUICallback("camera", function(data, cb)
    if data.control ~= nil then
        state.camControl = data.control and true or false
        if not state.camControl then state.keys = {} end
    end
    if data.fast ~= nil then state.fast = data.fast and true or false end
    if data.preset then camPreset(data.preset) end
    if type(data.orbit) == "table" then camOrbit(data.orbit) end
    if data.key then state.keys[data.key] = data.down and true or false end
    if data.releaseKeys then state.keys = {} end
    if data.dx or data.dy then
        local s = Config.Camera.MouseSensitivity
        state.yaw = state.yaw - (tonumber(data.dx) or 0) * s
        state.pitch = state.pitch - (tonumber(data.dy) or 0) * s
    end
    if data.zoom then state.fov = state.fov + (tonumber(data.zoom) or 0) end
    if data.fov then state.fov = tonumber(data.fov) or state.fov end
    cb({ ok = true, fov = state.fov })
end)

RegisterNUICallback("world", function(data, cb)
    if data.hour ~= nil then
        local h = clamp(math.tointeger(tonumber(data.hour) or 12) or 12, 0, 23)
        local m = clamp(math.tointeger(tonumber(data.minute) or 0) or 0, 0, 59)
        N(0x669E223E64B1903C, h, m, 0, 0, true) -- _NETWORK_CLOCK_TIME_OVERRIDE
        state.timeOverride = true
    end
    if data.weather then
        if data.weather == "" then
            N(0xD74ACDF7DB8114AF, false)
            N(0x80A398F16FFE3CC3)
            state.weatherOverride = false
        else
            N(0x59174F1AFE095B5A, GetHashKey(data.weather), true, true, true, 0.0, false) -- SET_WEATHER_TYPE
            N(0xD74ACDF7DB8114AF, true)
            state.weatherOverride = true
        end
    end
    if data.reset then restoreWorld() end
    cb({ ok = true })
end)

-- Release the mouse so the player can walk around; the refocus control brings the editor back
RegisterNUICallback("walk", function(_, cb)
    cb({ ok = true })
    if state.walkMode or not state.open then return end
    state.walkMode = true
    state.armsOpen = false
    state.keys = {}
    SetNuiFocus(false, false)
    RenderScriptCams(false, true, 400, true, true)
    FreezeEntityPosition(PlayerPedId(), false)
    CreateThread(function()
        while state.walkMode and state.open do
            if IsControlJustReleased(0, Config.RefocusControl) or IsDisabledControlJustReleased(0, Config.RefocusControl) then
                state.walkMode = false
                local ped = PlayerPedId()
                FreezeEntityPosition(ped, true)
                state.baseHeading = GetEntityHeading(ped)
                state.headingOffset = 0.0
                camPreset("full")
                RenderScriptCams(true, true, 400, true, true)
                SetNuiFocus(true, true)
                SendNUIMessage({ action = "walkEnd" })
            end
            Wait(0)
        end
    end)
end)

-- ----------------------------------------------------------------------------
-- Cleanup
-- ----------------------------------------------------------------------------
AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then return end
    if mannequin and DoesEntityExist(mannequin) then DeleteEntity(mannequin) end
    if state.open then
        LocalPlayer.state:set('gardenHideHud', false, false)
    LocalPlayer.state:set('pedEditorOpen', false, false)
        destroyCam()
        FreezeEntityPosition(EP(), false)
        DisplayRadar(true)
        restoreWorld()
        SetNuiFocus(false, false)
    end
end)


-- ----------------------------------------------------------------------------
-- Resgate: o ped NUNCA fica invisível. Botão "Resgatar ped" + vigia automático.
-- Rescue: the ped NEVER stays invisible. "Rescue ped" button + automatic watchdog.
-- ----------------------------------------------------------------------------
local function rescue()
    if lastGood then
        local info = rebuild(json.decode(json.encode(lastGood)))
        if type(info) == "table" and info.ok then return info end
    end
    local ped = EP()
    equipPreset(ped, 0)
    settle(ped, 5000)
    local info = pedInfo(ped)
    info.ok = true
    info.reset = true
    return info
end
RegisterNUICallback("rescue", function(_, cb) queue(rescue, reply(cb)) end)

CreateThread(function()
    local strikes = 0
    while true do
        Wait(1500)
        local active = state.open or GetGameTimer() < (state.watchUntil or 0)
        local emptyOnPurpose = lastGood and lastGood.undressed and lastGood.undressMode == "all" and #(lastGood.tags or {}) == 0
        if active and not jobRunning and #jobs == 0 and not previewBusy and not emptyOnPurpose then
            local ped = EP()
            if DoesEntityExist(ped) and not IsEntityDead(ped) and not pedVisible(ped) then strikes = strikes + 1 else strikes = 0 end
            if strikes >= 3 then
                strikes = 0
                queue(function()
                    local r = rescue()
                    if state.open then SendNUIMessage({ action = "rescued", info = r }) end
                    return r
                end)
            end
        else
            strikes = 0
        end
    end
end)

-- ----------------------------------------------------------------------------
-- Guardião do look depois de fechar o editor: os doadores do look ficam sempre vivos e perto do
-- jogador. Se o jogo apagar um doador ou o ped ficar invisível, o último look bom volta sozinho.
-- Look guardian after closing the editor: the look's donors are kept alive and near the player.
-- If the game deletes a donor or the ped turns invisible, the last good look comes back by itself.
-- ----------------------------------------------------------------------------
CreateThread(function()
    local strikes = 0
    while true do
        Wait(3000)
        if not state.open and Config.KeepNpcTextures ~= false and not jobRunning and #jobs == 0 then
            local ped = EP()
            local pos = GetEntityCoords(ped)
            local respawned = false
            -- meus doadores / my donors
            for k in pairs(needed) do
                local d = donors[k]
                if d and DoesEntityExist(d.ped) then
                    if #(GetEntityCoords(d.ped) - pos) > 100.0 then
                        SetEntityCoordsNoOffset(d.ped, pos.x, pos.y, pos.z - 25.0, false, false, false)
                    end
                else
                    local m, o = k:match("^(%d+):(%d+)$")
                    if m then
                        if d then donors[k] = nil end
                        if ensureDonor(math.tointeger(tonumber(m)), math.tointeger(tonumber(o))) then respawned = true end
                    end
                end
            end
            -- doadores dos outros jogadores / other players' donors
            for _, r in pairs(remote) do
                if DoesEntityExist(r.ped) and #(GetEntityCoords(r.ped) - pos) > 100.0 then
                    SetEntityCoordsNoOffset(r.ped, pos.x, pos.y, pos.z - 25.0, false, false, false)
                end
            end
            -- o ped ainda é o do look? (outro script pode ter trocado o personagem)
            -- is the ped still the look's ped? (another script may have changed the character)
            local mine = lastGood and lastGood.model and lastGood.model ~= ""
                and u32(GetEntityModel(ped)) == u32(parseHash(lastGood.model))
            local emptyOnPurpose = lastGood and lastGood.undressed and lastGood.undressMode == "all" and #(lastGood.tags or {}) == 0
            if mine and not emptyOnPurpose and not previewBusy and DoesEntityExist(ped) and not IsEntityDead(ped) then
                -- outro script de roupa avisou que tem peças por cima: doador recriado não refaz o look (evita piscar)
                -- another clothing script flagged pieces on top: a recreated donor does not rebuild the look (avoids flicker)
                if LocalPlayer.state.camLook then respawned = false end
                if respawned or not pedVisible(ped) then strikes = strikes + 1 else strikes = 0 end
                if respawned or strikes >= 2 then
                    strikes = 0
                    queue(rescue)
                end
            else
                strikes = 0
            end
        else
            strikes = 0
        end
    end
end)

-- ----------------------------------------------------------------------------
-- Loja NPC: gera o catálogo (todas as roupas de todos os NPCs) e entrega para a tela
-- NPC shop: builds the catalog (every piece of every NPC) and hands it to the UI
-- ----------------------------------------------------------------------------
-- BODIES_UPPER (braços e peito) entra no catálogo: camisa aberta pede outro braço/peito
-- BODIES_UPPER (arms and chest) is part of the catalog: open shirts need another arm/chest
local SKIP_CATS = catSet({ "HEADS", "BODIES_LOWER", "EYES", "TEETH" })
local BODY_UPPER = u32(GetHashKey("BODIES_UPPER"))
RegisterNUICallback("scanModel", function(d, cb)
    CreateThread(function()
        local model = parseHash(d.model)
        local outfits = clamp(math.tointeger(tonumber(d.outfits) or 1) or 1, 1, 200)
        local askCount = (tonumber(d.outfits) or 0) <= 0
        if model == 0 or not IsModelInCdimage(model) or not IsModelValid(model) then cb({ ok = false }) return end
        RequestModel(model)
        local limit = GetGameTimer() + Config.ModelLoadTimeout
        while not HasModelLoaded(model) do
            if GetGameTimer() > limit then SetModelAsNoLongerNeeded(model) cb({ ok = false }) return end
            Wait(10)
        end
        local p = GetEntityCoords(EP())
        local npc = CreatePed(model, p.x + math.random(-8, 8), p.y + math.random(-8, 8), p.z - 30.0, 0.0, false, false, false, false)
        SetModelAsNoLongerNeeded(model)
        if not npc or npc == 0 or not DoesEntityExist(npc) then cb({ ok = false }) return end
        SetEntityAsMissionEntity(npc, true, true) -- o jogo nao apaga sozinho / never auto-cleaned
        SetEntityVisible(npc, false)
        SetEntityCollision(npc, false, false)
        FreezeEntityPosition(npc, true)
        SetEntityInvincible(npc, true)
        SetBlockingOfNonTemporaryEvents(npc, true)
        waitPedReady(npc, 4000)
        -- ped custom (lista não sabe quantos outfits): pergunta ao jogo / custom ped: ask the game how many outfits
        if askCount then
            local n = N(0x10C70A515BC03707, npc, Citizen.ResultAsInteger()) or 0 -- _GET_NUM_META_PED_OUTFITS
            if n and n > 0 then outfits = clamp(n, 1, 200) end
        end
        local male = IsPedMale(npc) and 1 or 0
        local rows, seen = {}, {}
        for o = 0, outfits - 1 do
            equipPreset(npc, o)
            settle(npc, 2500)
            for _, t in ipairs(readPed(npc).tags) do
                local c = u32(parseHash(t.category))
                if c ~= 0 and not SKIP_CATS[c] and (not d.bodyOnly or c == BODY_UPPER) then
                    local row = { c, male, u32(parseHash(t.drawable)), u32(parseHash(t.albedo)), u32(parseHash(t.normal)), u32(parseHash(t.material)),
                        u32(parseHash(t.palette)), t.tint0 or 0, t.tint1 or 0, t.tint2 or 0, o }
                    local key = table.concat({ row[2], row[3], row[4], row[7], row[8], row[9], row[10] }, ":")
                    if not seen[key] then seen[key] = true rows[#rows + 1] = row end
                end
            end
        end
        killPed(npc)
        TriggerLatentServerEvent("garden_pededitor:scanPut", 64000, tostring(d.model), rows, true)   -- 64 KB/s, sem entupir
        -- as peças voltam para a tela na hora (a loja enche enquanto carrega)
        -- pieces go back to the UI right away (the shop fills up while loading)
        cb({ ok = true, n = #rows, rows = rows, model = tostring(d.model):lower() })
    end)
end)

-- catálogo guardado no cliente: chega uma vez por sessão e só volta se mudar
local CATALOG, CATALOG_VER = nil, nil
RegisterNUICallback("catalog", function(_, cb)
    cb({ ok = true })
    if CATALOG then SendNUIMessage({ action = "catalog", data = CATALOG }) end   -- mostra na hora o que já tem
    TriggerServerEvent("garden_pededitor:catalogGet", CATALOG_VER)
end)
RegisterNetEvent("garden_pededitor:catalog", function(data)
    CATALOG, CATALOG_VER = data, data and data.ver
    if state.open then SendNUIMessage({ action = "catalog", data = data }) end
end)
RegisterNetEvent("garden_pededitor:catalogSame", function() end)

-- veste uma peça do catálogo: carrega o NPC doador certo antes / wears a catalog piece: loads the donor first
RegisterNUICallback("donor", function(d, cb)
    queue(function()
        local ok = ensureDonor(d.model, d.outfit or 0)
        return { ok = ok }
    end, reply(cb))
end)
