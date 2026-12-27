-- ============================================================================
--  Garden-Coleta · lenhador (árvores marcadas pela staff)
--  Perto aparece só o nome; SEGURANDO ALT aparece "Cortar madeira" (padrão Garden)
-- ============================================================================
local T = COLC.T
local ALT_ID = 'garden-coleta'
local hintSig, altActs
function COLC.hint(title, items, key)
    local sig = title and ((key or title) .. #(items or {}) .. COLC.lang()) or nil
    if sig == hintSig then return end
    hintSig = sig
    altActs = {}
    local list = {}
    for i, it in ipairs(items or {}) do
        altActs['a' .. i] = it[2]
        list[#list + 1] = { key = tostring(i), label = it[1], act = 'a' .. i }
    end
    TriggerEvent('garden-ui:prompts', ALT_ID, title and { title = title, alt = true, items = list } or nil)
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= ALT_ID or COLC.uiOpen then return end
    local f = altActs and altActs[act]
    if f then COLC.hint(nil) CreateThread(f) end
end)

local Blips = {}
RegisterNetEvent('col:trees', function(list)
    for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    Blips = {}
    COLC.trees = list or {}
    local bl = Config.Wood.Blip or {}
    for _, t in ipairs(COLC.trees) do
        if t.blip or bl.show then
            local b = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, t.x + 0.0, t.y + 0.0, t.z + 0.0)
            SetBlipSprite(b, GetHashKey(bl.sprite or 'blip_mp_collector_tree'), true)
            SetBlipScale(b, bl.scale or 0.15)
            Citizen.InvokeNative(0x9CB1A1623062F402, b, t.label or T('tree'))
            Blips[t.id] = b
        end
    end
end)
RegisterNetEvent('col:tree', function(id, charges)
    for _, t in ipairs(COLC.trees or {}) do if t.id == id then t.charges = charges end end
end)

local chopping = false
local function u32(h) h = tonumber(h) or 0 if h < 0 then h = h + 4294967296 end return math.floor(h) end

-- ------------------------------------------------------------------ animação + barra de progresso
-- machado na mão batendo na árvore enquanto a barra Garden enche. Devolve true se terminou (false = cancelou / saiu de perto)
local function chopWork(at)
    local ped = PlayerPedId()
    local A = Config.Wood.Anim or {}
    local secs = COLC.woodSeconds or Config.Wood.Seconds
    TaskTurnPedToFaceCoord(ped, at.x + 0.0, at.y + 0.0, at.z + 0.0, 700)
    Wait(700)
    -- guarda a arma que estiver na mão para o machado não ficar em dobro
    SetCurrentPedWeapon(ped, GetHashKey('WEAPON_UNARMED'), true, 0, false, false)
    local axe, played
    if A.dict and A.name then
        RequestAnimDict(A.dict)
        local lim = GetGameTimer() + 3000
        while not HasAnimDictLoaded(A.dict) and GetGameTimer() < lim do Wait(10) end
        if HasAnimDictLoaded(A.dict) then
            if A.prop then
                local h = GetHashKey(A.prop)
                RequestModel(h, false)
                local l2 = GetGameTimer() + 3000
                while not HasModelLoaded(h) and GetGameTimer() < l2 do Wait(10) end
                if HasModelLoaded(h) then
                    local c = GetEntityCoords(ped)
                    axe = CreateObject(h, c.x, c.y, c.z + 0.2, true, true, false, false, true)
                    SetEntityCollision(axe, false, false)
                    local po, ro = A.pos or { 0.0, 0.0, 0.0 }, A.rot or { 0.0, 0.0, 0.0 }
                    AttachEntityToEntity(axe, ped, GetEntityBoneIndexByName(ped, A.bone or 'PH_R_Hand'), po[1], po[2], po[3], ro[1], ro[2], ro[3], true, true, false, true, 1, true)
                    SetModelAsNoLongerNeeded(h)
                end
            end
            TaskPlayAnim(ped, A.dict, A.name, 4.0, 4.0, -1, 1, 0, false, false, false)
            played = true
        end
    end
    if not played and A.scenario then TaskStartScenarioInPlace(ped, GetHashKey(A.scenario), -1, true, false, false, false) end
    -- barra de progresso padrão Garden; sair de perto ou morrer cancela
    local done
    local guard = true
    CreateThread(function()
        while guard do
            Wait(250)
            local p = PlayerPedId()
            if IsPedDeadOrDying(p, true) or #(GetEntityCoords(p) - vector3(at.x + 0.0, at.y + 0.0, at.z + 0.0)) > Config.Wood.Dist + 4.0 then
                if lib and lib.cancelProgress then lib.cancelProgress() end
                break
            end
        end
    end)
    if lib and lib.progressBar then
        done = lib.progressBar({ duration = secs * 1000, label = T('chopping'), canCancel = true, useWhileDead = false,
            disable = { move = true, combat = true, car = true } })
    else
        Wait(secs * 1000) done = true
    end
    guard = false
    if played then StopAnimTask(ped, A.dict, A.name, 2.0) end
    ClearPedTasks(ped)
    if axe and DoesEntityExist(axe) then DetachEntity(axe, true, true) DeleteObject(axe) end
    return done and true or false
end

local function chop(t)
    if chopping then return end
    local ped = PlayerPedId()
    if IsPedOnMount(ped) or IsPedInAnyVehicle(ped, false) then return end
    local ok = lib.callback.await('col:chopStart', false, t.id)
    if not ok then return end
    chopping = true
    local fin = chopWork(t)
    chopping = false
    if fin then lib.callback.await('col:chopEnd', false, t.id) end
end

-- ------------------------------------------------------------------ árvores reconhecidas pelo MODELO
COLC.models = {}
RegisterNetEvent('col:models', function(list, secs)
    COLC.models = {}
    for h, m in pairs(list or {}) do COLC.models[u32(h)] = m end
    COLC.woodSeconds = tonumber(secs) or Config.Wood.Seconds
end)

local function shape(o, e, radius, flags, ignore)
    local h = radius and StartShapeTestCapsule(o.x, o.y, o.z, e.x, e.y, e.z, radius, flags, ignore or 0, 7)
        or StartShapeTestLosProbe(o.x, o.y, o.z, e.x, e.y, e.z, flags, ignore or 0, 7)
    local st, hit, pos, _, ent
    repeat st, hit, pos, _, ent = GetShapeTestResult(h) if st == 1 then Wait(0) end until st ~= 1
    if (hit == 1 or hit == true) then return pos, ent end
end
local function modelOf(ent)
    if not ent or ent == 0 or not DoesEntityExist(ent) then return nil end
    local ok, m = pcall(GetEntityModel, ent)
    return ok and m and m ~= 0 and u32(m) or nil
end

-- acha uma árvore catalogada encostada no jogador. Dois jeitos (o que funcionar primeiro):
--  1) o jogo diz se existe um objeto daquele modelo ali perto (não depende de mira)
--  2) um "toque" em volta do boneco devolve o objeto e a gente confere o modelo
function COLC.treeNear(ped)
    if not next(COLC.models) then return nil end
    local me = GetEntityCoords(ped)
    local dist = Config.Wood.ModelDist or 2.0
    for hash, m in pairs(COLC.models) do
        local sh = hash > 2147483647 and hash - 4294967296 or hash
        if Citizen.InvokeNative(0xBFA48E2FF417213F, me.x, me.y, me.z, dist + 0.0, sh, false) then   -- DOES_OBJECT_OF_TYPE_EXIST_AT_COORDS
            local ent = GetClosestObjectOfType(me.x, me.y, me.z, dist + 1.0, sh, false, false, false)
            if ent and ent ~= 0 and DoesEntityExist(ent) then
                local c = GetEntityCoords(ent)
                return { hash = hash, type = m.type, x = c.x, y = c.y, z = me.z, exact = true }
            end
            return { hash = hash, type = m.type, x = me.x, y = me.y, z = me.z, exact = false }
        end
    end
    local f = GetOffsetFromEntityInWorldCoords(ped, 0.0, dist, 0.3)
    for _, flags in ipairs({ 256, 16, 1 }) do
        local _, ent = shape(vector3(me.x, me.y, me.z + 0.3), f, 0.7, flags, ped)
        local h = modelOf(ent)
        local m = h and COLC.models[h]
        if m then
            local c = GetEntityCoords(ent)
            return { hash = h, type = m.type, x = c.x, y = c.y, z = me.z, exact = true }
        end
    end
    return nil
end

local function chopModel(tr)
    if chopping then return end
    local ped = PlayerPedId()
    if IsPedOnMount(ped) or IsPedInAnyVehicle(ped, false) then return end
    local d = { hash = tr.hash, x = tr.x, y = tr.y, z = tr.z, exact = tr.exact }
    if not lib.callback.await('col:chopModelStart', false, d) then return end
    chopping = true
    local fin = chopWork(tr)
    chopping = false
    if fin then lib.callback.await('col:chopModelEnd', false, d) end
end

-- ------------------------------------------------------------------ staff: catalogar modelos com a mira
-- mostra o modelo do que está na mira; clique cataloga no tipo escolhido, botão direito sai
function COLC.aimModels(typ)
    local K = { click = 0x07CE1E61, aim = 0xF84FA74F }
    local last, lastHash = '', nil
    while true do
        Wait(0)
        local ped = PlayerPedId()
        DisableControlAction(0, K.click, true) DisableControlAction(0, K.aim, true) DisableControlAction(0, 0xAC4BD4F1, true)
        DisablePlayerFiring(ped, true)
        local o = GetGameplayCamCoord()
        local r = GetGameplayCamRot(2)
        local rx, rz = math.rad(r.x), math.rad(r.z)
        local cs = math.abs(math.cos(rx))
        local e = o + vector3(-math.sin(rz) * cs, math.cos(rz) * cs, math.sin(rx)) * 40.0
        local pos, hash
        for _, flags in ipairs({ 256, 16, 1, 511 }) do
            local p, ent = shape(o, e, nil, flags, ped)
            local h = modelOf(ent)
            if h then pos, hash = p, h break end
            pos = pos or p
        end
        if pos then Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 241, 240, 235, 160, false, false, 2, false, nil, nil, false) end
        local has = hash and COLC.models[hash]
        local info = hash and (('%s · %d'):format(has and T('aim_has') or T('aim_new'), hash)) or T('aim_none')
        if info ~= last then
            last = info
            TriggerEvent('garden-ui:prompts', 'garden-coleta-aim', { title = info, items = {
                { key = COLC.lang() == 'en' and 'Click' or 'Clique', label = T('aim_add') }, { key = COLC.lang() == 'en' and 'Right click' or 'Botão direito', label = T('aim_exit') } } })
        end
        if hash and IsDisabledControlJustPressed(0, K.click) then
            lib.callback.await('col:adminModel', false, { hash = hash, type = typ })
            last = ''
        end
        if IsDisabledControlJustPressed(0, K.aim) then break end
    end
    TriggerEvent('garden-ui:prompts', 'garden-coleta-aim', nil)
end

CreateThread(function()
    while true do
        local wait = 800
        if not COLC.uiOpen and not chopping and Config.Wood.Enabled then
            local ped = PlayerPedId()
            local me = GetEntityCoords(ped)
            local title, items, key
            for _, t in ipairs(COLC.trees or {}) do
                local d = #(me - vector3(t.x + 0.0, t.y + 0.0, t.z + 0.0))
                if d < Config.Wood.Dist then
                    title, key = (t.label or T('tree')) .. ((t.charges or 0) > 0 and '' or ' · 0'), 't' .. t.id .. ':' .. (t.charges or 0)
                    items = { { T('chop'), function() chop(t) end } }
                    wait = 250
                    break
                elseif d < 20.0 then wait = 350 end
            end
            -- árvore reconhecida pelo modelo (a pé)
            if not title and not IsPedOnMount(ped) and not IsPedInAnyVehicle(ped, false) then
                local tr = COLC.treeNear(ped)
                if tr then
                    local def = Config.Wood.Trees[tr.type] or {}
                    title, key = COL_L(def.label, COLC.lang()) ~= '' and COL_L(def.label, COLC.lang()) or T('tree'), ('m%s:%d:%d'):format(tr.hash, math.floor(tr.x), math.floor(tr.y))
                    items = { { T('chop'), function() chopModel(tr) end } }
                    wait = 400
                elseif next(COLC.models) then wait = 500 end
            end
            COLC.hint(title, items, key)
        end
        Wait(wait)
    end
end)
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, b in pairs(Blips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    TriggerEvent('garden-ui:prompts', ALT_ID, nil)
end)
