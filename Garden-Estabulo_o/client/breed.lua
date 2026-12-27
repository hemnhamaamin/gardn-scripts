-- ============================================================================
--  Garden Estábulo · cliente: CRUZAMENTO (curral do domador → aba Cruzamento)
--  O casal aparece no curral com a câmera neles, você conduz no minijogo do
--  ritmo e o servidor decide se a égua ficou prenha.
-- ============================================================================
GES = GES or {}
local B = { peds = {}, cam = nil, tk = nil }

local function stageEnd()
    for _, p in ipairs(B.peds) do if DoesEntityExist(p) then DeleteEntity(p) end end
    B.peds = {}
    if B.cam then RenderScriptCams(false, true, 600, true, true, 0) DestroyCam(B.cam, false) B.cam = nil end
end
table.insert(GES.cleanup, stageEnd)

-- o casal no curral, um de frente para o outro
local function stage(p, r)
    stageEnd()
    local rad = math.rad(p.h or 0.0)
    local fx, fy = -math.sin(rad), math.cos(rad)
    local rx, ry = math.cos(rad), math.sin(rad)
    local cx, cy = p.x + fx * 6.0, p.y + fy * 6.0
    local ok, gz = GetGroundZFor_3dCoord(cx, cy, p.z + 3.0, false)
    local cz = ok and gz or p.z
    local spots = { { r.male, cx + rx * 1.4, cy + ry * 1.4 }, { r.female, cx - rx * 1.4, cy - ry * 1.4 } }
    for i, s in ipairs(spots) do
        local h = joaat(s[1].model)
        if GES.loadModel(h) then
            local ped = CreatePed(h, s[2], s[3], cz, 0.0, false, false, false, false)
            GES.setupHorse(ped, s[1], true)
            SetBlockingOfNonTemporaryEvents(ped, true)
            SetEntityInvincible(ped, true)
            SetModelAsNoLongerNeeded(h)
            B.peds[i] = ped
        end
    end
    if B.peds[1] and B.peds[2] then
        TaskTurnPedToFaceEntity(B.peds[1], B.peds[2], -1)
        TaskTurnPedToFaceEntity(B.peds[2], B.peds[1], -1)
    end
    B.cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamCoord(B.cam, cx + fx * 6.5 + rx * 1.2, cy + fy * 6.5 + ry * 1.2, cz + 2.0)
    PointCamAtCoord(B.cam, cx, cy, cz + 0.9)
    SetCamFov(B.cam, 45.0)
    RenderScriptCams(true, true, 900, true, true, 0)
end

local function pid() return GES.tamerPoint and GES.tamerPoint.id end

RegisterNUICallback('breedPredict', function(d, cb) cb(lib.callback.await('ges:breedPredict', false, d.male, d.female) or false) end)

RegisterNUICallback('breedStart', function(d, cb)
    local r = lib.callback.await('ges:breedStart', false, pid(), d.male, d.female)
    cb(r and true or false)
    if not r then return end
    GES.close()
    B.tk = r.token
    GES.busy = true
    stage(GES.tamerPoint, r)
    Wait(900)
    GES.uiOpen = true
    SetNuiFocus(true, false)
    SendNUIMessage({ action = 'open', view = 'breed', lang = GES.lang(), data = { male = r.male.name, female = r.female.name, hard = r.hard, color = r.color, chance = r.chance } })
end)

RegisterNUICallback('breedDone', function(d, cb)
    cb('ok')
    local tk = B.tk
    B.tk = nil
    GES.uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    local res = tk and lib.callback.await('ges:breedEnd', false, tk, tonumber(d.score) or 0)
    if res and res.ok then
        SendNUIMessage({ action = 'sfx', k = 'win' })
    end
    Wait(2600)
    stageEnd()
    GES.busy = false
    -- volta para a aba do cruzamento
    local data = lib.callback.await('ges:tamer', false, pid())
    if data then data.tab = 'tbreed' GES.open('tamer', data) end
end)
