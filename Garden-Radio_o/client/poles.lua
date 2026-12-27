-- ============================================================================
--  Garden-Radio · cadastrar alto-falante nos postes do próprio mapa (staff)
--  Encoste num poste de energia/telégrafo do mapa e segure ALT:
--  "Cadastrar alto-falante". Vira um ponto (sem objeto), igual às árvores do lenhador.
--  O poste é reconhecido pelo formato: objeto alto e fino (ou pelo nome em Config.Post.PoleModels).
-- ============================================================================
GRD = GRD or {}

local KNOWN = {}
for _, m in ipairs((Config.Post and Config.Post.PoleModels) or {}) do KNOWN[joaat(m) & 0xFFFFFFFF] = true end
local dimCache = {}

local function u32(h) return h and (h & 0xFFFFFFFF) or nil end

-- é poste? (modelo da lista, ou alto e fino)
local function isPole(model)
    local h = u32(model)
    if not h or h == 0 then return false end
    if KNOWN[h] then return true end
    if dimCache[h] == nil then
        local ok, mn, mx = pcall(GetModelDimensions, model)
        if ok and mn and mx then
            local tall = mx.z - mn.z
            local wide = math.max(mx.x - mn.x, mx.y - mn.y)
            dimCache[h] = tall >= ((Config.Post and Config.Post.PoleMinHeight) or 4.5) and wide <= ((Config.Post and Config.Post.PoleMaxWidth) or 1.8)
        else
            dimCache[h] = false
        end
    end
    return dimCache[h]
end

-- objeto bem na frente do boneco (um "toque" curto)
local function touch(ped)
    local me = GetEntityCoords(ped)
    local f = GetOffsetFromEntityInWorldCoords(ped, 0.0, 2.2, 0.3)
    for _, flags in ipairs({ 16, 256, 1 }) do
        local h = StartShapeTestCapsule(me.x, me.y, me.z + 0.3, f.x, f.y, f.z, 0.6, flags, ped, 7)
        local st, hit, _, _, ent
        repeat st, hit, _, _, ent = GetShapeTestResult(h) if st == 1 then Wait(0) end until st ~= 1
        if (hit == 1 or hit == true) and ent and ent ~= 0 and DoesEntityExist(ent) and GetEntityType(ent) == 3 then
            if isPole(GetEntityModel(ent)) then return ent end
        end
    end
    return nil
end

local function postNear(x, y, z, dist)
    for _, p in pairs(GRD.Points) do
        if p.type == 'poste' and #(vector3(p.x, p.y, p.z) - vector3(x, y, z)) < dist then return p end
    end
    return nil
end

local lastCheck, lastEnt = 0, nil
GRD.provide(function()
    if not GRD.admin then return end
    local ped = PlayerPedId()
    if IsPedOnMount(ped) or IsPedInAnyVehicle(ped, false) then return end
    local now = GetGameTimer()
    if now - lastCheck > 300 then lastCheck = now lastEnt = touch(ped) end
    local ent = lastEnt
    if not ent or not DoesEntityExist(ent) then return end
    local c = GetEntityCoords(ent)
    local me = GetEntityCoords(ped)
    local en = GRD.en()
    -- o ponto fica no pé do poste, do lado de quem cadastrou
    local ok, gz = GetGroundZFor_3dCoord(c.x, c.y, me.z + 1.0, false)
    local z = (ok and gz and math.abs(gz - me.z) < 3.0) and (gz + 0.1) or me.z
    if postNear(c.x, c.y, z, 3.0) then return end   -- já é alto-falante: aparece o Consertar normal
    local d = #(vector2(me.x, me.y) - vector2(c.x, c.y))
    return d + 0.3, en and 'Pole · staff' or 'Poste · staff', {
        { en and 'Register loudspeaker' or 'Cadastrar alto-falante', function()
            local r = lib.callback.await('grd:adminPosts', false, { { x = c.x, y = c.y, z = z, h = GetEntityHeading(ped) } })
            if r and r > 0 then lastEnt = nil end
        end },
    }
end)

-- ============================================================================
--  27/11 · /radio_postes_auto (staff): varredura automática dos postes nativos
--  Liga e anda/voa pela cidade: todo poste da lista Config.Post.PoleModels que
--  aparecer perto vira alto-falante (manda em lote pro servidor). Use de novo pra desligar.
-- ============================================================================
local autoOn, sentNow = false, 0
local function knownNear(x, y, z, gap, extra)
    if postNear(x, y, z, gap) then return true end
    for _, q in ipairs(extra) do if #(vector3(q.x, q.y, q.z) - vector3(x, y, z)) < gap then return true end end
    return false
end
RegisterCommand('radio_postes_auto', function()
    if not GRD.admin then return end
    autoOn = not autoOn
    local en = GRD.en and GRD.en()
    if not autoOn then
        GRD.notify((en and 'Pole scan off. %s new posts this run.' or 'Varredura de postes desligada. %s postes novos nesta volta.'):format(sentNow), 'info')
        return
    end
    sentNow = 0
    GRD.notify(en and 'Pole scan ON: walk around town, poles become loudspeakers on their own.' or 'Varredura de postes LIGADA: ande pela cidade, os postes viram alto-falante sozinhos.', 'success')
    CreateThread(function()
        local A = (Config.Post and Config.Post.AutoScan) or {}
        local R, gap, every, max = A.Radius or 140.0, A.MinGap or 6.0, A.Every or 1500, A.Max or 1500
        local sent = {}
        while autoOn do
            local me = GetEntityCoords(PlayerPedId())
            local cam = GetFinalRenderedCamCoord and GetFinalRenderedCamCoord() or me
            local batch = {}
            for _, obj in ipairs(GetGamePool('CObject')) do
                local h = u32(GetEntityModel(obj))
                if h and KNOWN[h] then
                    local c = GetEntityCoords(obj)
                    if #(c - me) < R or #(c - cam) < R then
                        if not knownNear(c.x, c.y, c.z, gap, sent) and not knownNear(c.x, c.y, c.z, gap, batch) then
                            batch[#batch + 1] = { x = c.x, y = c.y, z = c.z + 0.1, h = GetEntityHeading(obj) }
                        end
                    end
                end
            end
            if #batch > 0 then
                local count = 0
                for _, p in pairs(GRD.Points) do if p.type == 'poste' then count = count + 1 end end
                if count + #batch <= max then
                    local r = lib.callback.await('grd:adminPosts', false, batch)
                    if r and r > 0 then sentNow = sentNow + r for _, b in ipairs(batch) do sent[#sent + 1] = b end end
                else
                    autoOn = false
                    GRD.notify('Limite de postes atingido (Config.Post.AutoScan.Max).', 'error')
                end
            end
            Wait(every)
        end
    end)
end, false)
