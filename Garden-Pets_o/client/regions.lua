-- ============================================================================
--  Garden Pets · regiões de animais (cliente) / animal regions (client)
--   • conta ao servidor de quais regiões está perto
--   • quando é o anfitrião, cria/mantém os animais em rede (todos veem os mesmos)
--   • no painel: desenha o raio no chão enquanto o mestre edita
--   • tells the server which regions are near · as host spawns/keeps networked animals
--   • draws the radius on the ground while the master edits
-- ============================================================================
local RC = Config.Regions or {}
local Hosted = {}      -- [rid] = { ents = { [ped] = idx }, cap, cool = { [idx] = gameTimer } }
local lastSent, lastSig = 0, ''

local function regions() return GlobalState.gpeRegions or {} end
local function regionById(id) for _, r in ipairs(regions()) do if r.id == id then return r end end return nil end

-- ---------------------------------------------------------------------------
-- perto de quais regiões / which regions are near
-- ---------------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(RC.CheckMs or 2500)
        if RC.Enabled ~= false then
            local c = GetEntityCoords(PlayerPedId())
            local near, keys = {}, {}
            for _, r in ipairs(regions()) do
                if r.on ~= false and r.x and #(r.animals or {}) > 0 then
                    local d = #(vector2(c.x, c.y) - vector2(r.x, r.y))
                    if d < (r.r or 40.0) + (RC.ActivateDist or 120.0) then
                        near[tostring(r.id)] = math.floor(d)
                        keys[#keys + 1] = r.id
                    end
                end
            end
            table.sort(keys)
            local sig = table.concat(keys, ',')
            if sig ~= lastSig or (sig ~= '' and GetGameTimer() - lastSent > 15000) then
                lastSig, lastSent = sig, GetGameTimer()
                TriggerServerEvent('gpe:regNear', near)
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- anfitrião / host
-- ---------------------------------------------------------------------------
local function inWindow(a)
    if a.days and #a.days > 0 then
        local ok, dow = pcall(GetClockDayOfWeek)
        if ok and dow then
            local hit = false
            for _, d in ipairs(a.days) do if d == dow then hit = true break end end
            if not hit then return false end
        end
    end
    if a.from and a.to and a.from ~= a.to then
        local h = GetClockHours()
        if a.from < a.to then return h >= a.from and h < a.to end
        return h >= a.from or h < a.to
    end
    return true
end

local function control(e)
    if NetworkHasControlOfEntity(e) then return true end
    NetworkRequestControlOfEntity(e)
    local t = GetGameTimer() + 1000
    while not NetworkHasControlOfEntity(e) and GetGameTimer() < t do Wait(25) NetworkRequestControlOfEntity(e) end
    return NetworkHasControlOfEntity(e)
end

local function wander(e, r)
    ClearPedTasks(e)
    Citizen.InvokeNative(0xE054346CA3A0F315, e, r.x + 0.0, r.y + 0.0, r.z + 0.0, (r.r or 40.0) + 0.0, 2.0, 6.0) -- TASK_WANDER_IN_AREA
end

local function groundAt(x, y, zHint)
    local ok, gz = GetGroundZFor_3dCoord(x, y, zHint + 60.0, false)
    if ok and gz and gz ~= 0.0 then return gz end
    return nil
end

local function spawnOne(rid, r, idx, a)
    local m = GPE.loadModel(a.model)
    if not m then return nil end
    local x, y, z
    for _ = 1, 6 do
        local ang, dist = math.random() * math.pi * 2, math.sqrt(math.random()) * (r.r or 40.0) * 0.9
        x, y = r.x + math.cos(ang) * dist, r.y + math.sin(ang) * dist
        z = groundAt(x, y, r.z)
        if z then break end
    end
    if not z then x, y, z = r.x, r.y, r.z end
    local e = CreatePed(m, x, y, z + 0.2, math.random() * 360.0, true, true, false, false)
    if not e or e == 0 then return nil end
    Citizen.InvokeNative(0x283978A15512B2FE, e, true)   -- roupa/pelagem aleatória / random outfit
    SetEntityAsMissionEntity(e, true, true)
    pcall(function() Entity(e).state:set('gpeRegion', rid, true) end)
    SetModelAsNoLongerNeeded(m)
    wander(e, r)
    return e
end

local function report(rid)
    local h = Hosted[rid]
    if not h then return end
    local nets = {}
    for e in pairs(h.ents) do
        if DoesEntityExist(e) and NetworkGetEntityIsNetworked(e) then nets[#nets + 1] = PedToNet(e) end
    end
    TriggerServerEvent('gpe:regEnts', rid, nets)
end

local function release(rid, delete)
    local h = Hosted[rid]
    Hosted[rid] = nil
    if not h then return end
    for e in pairs(h.ents) do
        if DoesEntityExist(e) then
            if delete then
                if control(e) then SetEntityAsMissionEntity(e, true, true) DeleteEntity(e) end
            end
        end
    end
end
RegisterNetEvent('gpe:regRelease', function(rid, delete) release(tonumber(rid), delete) end)

RegisterNetEvent('gpe:regHost', function(rid, nets, cap)
    rid = tonumber(rid)
    local r = rid and regionById(rid)
    if not r then return end
    local h = { ents = {}, cap = tonumber(cap) or 0, cool = {}, sent = 0 }
    Hosted[rid] = h
    -- assume os animais que o anfitrião anterior deixou / adopt the previous host's animals
    CreateThread(function()
        for _, net in ipairs(nets or {}) do
            if NetworkDoesNetworkIdExist(net) then
                local e = NetToPed(net)
                if e and e ~= 0 and DoesEntityExist(e) and not IsEntityDead(e) and control(e) then
                    local idx = 1
                    local mh = GetEntityModel(e)
                    for i, a in ipairs(r.animals or {}) do if joaat(a.model) == mh then idx = i break end end
                    h.ents[e] = idx
                    SetEntityAsMissionEntity(e, true, true)
                    wander(e, r)
                end
            end
        end
        report(rid)
    end)
end)

-- mantém a população / keeps the population
CreateThread(function()
    while true do
        Wait(3000)
        local myTotal = 0
        for _, h in pairs(Hosted) do for _ in pairs(h.ents) do myTotal = myTotal + 1 end end
        for rid, h in pairs(Hosted) do
            local r = regionById(rid)
            if not r or r.on == false then
                release(rid, true)
            else
                local changed = false
                local alive = {}
                for e, idx in pairs(h.ents) do
                    if not DoesEntityExist(e) then
                        h.ents[e] = nil changed = true
                        h.cool[idx] = GetGameTimer() + (RC.RespawnSeconds or 180) * 1000
                    elseif IsEntityDead(e) then
                        -- morto (caça): deixa o corpo para o jogo limpar e espera para repor
                        h.ents[e] = nil changed = true
                        SetEntityAsNoLongerNeeded(e)
                        h.cool[idx] = GetGameTimer() + (RC.RespawnSeconds or 180) * 1000
                    else
                        alive[idx] = (alive[idx] or 0) + 1
                        -- coleira invisível: longe do centro volta a passear dentro do raio
                        local c = GetEntityCoords(e)
                        if #(vector2(c.x, c.y) - vector2(r.x, r.y)) > (r.r or 40.0) * 1.25 and NetworkHasControlOfEntity(e) then
                            TaskGoToCoordAnyMeans(e, r.x + 0.0, r.y + 0.0, r.z + 0.0, 1.2, 0, false, 786603, 0xbf800000)
                            SetTimeout(9000, function() if DoesEntityExist(e) and NetworkHasControlOfEntity(e) then wander(e, r) end end)
                        end
                    end
                end
                local total = 0
                for _, n in pairs(alive) do total = total + n end
                for idx, a in ipairs(r.animals or {}) do
                    local want = inWindow(a) and (tonumber(a.max) or 0) or 0
                    local have = alive[idx] or 0
                    if have > want then
                        -- fora do horário: some com os extras / out of hours: remove extras
                        for e, i in pairs(h.ents) do
                            if have <= want then break end
                            if i == idx and control(e) then DeleteEntity(e) h.ents[e] = nil have = have - 1 total = total - 1 myTotal = myTotal - 1 changed = true end
                        end
                    elseif have < want and total < h.cap and myTotal < (RC.MaxPerHost or 24) and GetGameTimer() >= (h.cool[idx] or 0) then
                        local e = spawnOne(rid, r, idx, a)   -- um por vez (suave) / one at a time
                        if e then h.ents[e] = idx total = total + 1 myTotal = myTotal + 1 changed = true end
                    end
                end
                if changed or GetGameTimer() - h.sent > 20000 then h.sent = GetGameTimer() report(rid) end
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for rid in pairs(Hosted) do release(rid, true) end
end)

-- ---------------------------------------------------------------------------
-- mestre: rascunho da região (desenho do raio) / master: region draft (radius drawing)
-- ---------------------------------------------------------------------------
GPE.regDraft = nil
local posts, postsSig = {}, ''
local function buildPosts(d)
    local sig = ('%.1f:%.1f:%.1f:%.1f'):format(d.x, d.y, d.z, d.r)
    if sig == postsSig then return end
    postsSig, posts = sig, {}
    local n = math.max(24, math.min(72, math.floor(d.r / 2.5)))
    for i = 1, n do
        local a = (i / n) * math.pi * 2
        local x, y = d.x + math.cos(a) * d.r, d.y + math.sin(a) * d.r
        posts[#posts + 1] = { x, y, groundAt(x, y, d.z) or d.z }
    end
end
local function mk(x, y, z, sx, sz, a)
    Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, x, y, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, sx, sx, sz, 241, 240, 235, a, false, false, 2, false, nil, nil, false)
end
CreateThread(function()
    while true do
        local d = GPE.regDraft
        if d and d.x and d.r then
            Wait(0)
            buildPosts(d)
            mk(d.x, d.y, d.z - 0.2, 0.6, 3.0, 200)                     -- centro / center
            for _, p in ipairs(posts) do mk(p[1], p[2], p[3] - 0.1, 0.35, 1.4, 160) end
        else
            Wait(400)
        end
    end
end)

-- fechou o painel: para de desenhar / panel closed: stop drawing
local baseClose = GPE.close
GPE.close = function(...) GPE.regDraft = nil return baseClose(...) end

GPE.uiAct = GPE.uiAct or {}
GPE.uiAct.regDraft = function(d)
    local x, y, z, r = tonumber(d.x), tonumber(d.y), tonumber(d.z), tonumber(d.r)
    if d.off or not x or not r then GPE.regDraft = nil else GPE.regDraft = { x = x, y = y, z = z or 0.0, r = r } end
    return { ok = true }
end
GPE.uiAct.regHere = function()
    local c = GetEntityCoords(PlayerPedId())
    return { ok = true, x = c.x, y = c.y, z = c.z - 0.9 }
end
-- colocar o centro com o padrão Garden-UI (GardenPlace) / place the center with GardenPlace
GPE.uiAct.regPlace = function(d)
    if type(GardenPlace) ~= 'function' then
        GPE.notify(GPE.lang() == 'en' and 'Garden-UI place tool not loaded (@Garden-UI/client/place.lua).' or 'Ferramenta de colocar do Garden-UI não carregou (@Garden-UI/client/place.lua).', 'error')
        return { ok = false }
    end
    GPE.close()
    CreateThread(function()
        Wait(150)
        local ok, r = pcall(GardenPlace, { title = (GPE.lang() == 'en' and 'Region center' or 'Centro da região') .. ((d.name and d.name ~= '') and (' · ' .. d.name) or ''), dist = 60.0 })
        Wait(100)
        GPE.open('admin')
        Wait(200)
        if ok and r and r.x then SendNUIMessage({ action = 'regPlaced', pos = { x = r.x, y = r.y, z = r.z } }) end
    end)
    return { ok = true }
end
