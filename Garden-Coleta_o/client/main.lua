-- ============================================================================
--  Garden-Coleta · cliente (idioma, avisos, painel da staff)
-- ============================================================================
COLC = { trees = {}, uiOpen = false }
local lang = Config.Language
do local k = GetResourceKvpString('col_lang') if k == 'pt' or k == 'en' then lang = k end end
function COLC.lang() return lang end
function COLC.T(k, ...) return COL_T(k, lang, ...) end
function COLC.notify(msg, kind)
    TriggerEvent('garden-ui:notify', { title = COL_T('title', lang), description = msg, type = kind or 'info' })
end
RegisterNetEvent('col:toast', function(msg, kind) COLC.notify(msg, kind) end)

local function hello() TriggerServerEvent('col:lang', lang) TriggerServerEvent('col:hello') end
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', hello)
CreateThread(function()
    for _ = 1, 60 do if LocalPlayer.state.isLoggedIn then hello() break end Wait(1000) end
end)

-- ------------------------------------------------------------------ painel da staff
function COLC.open(data)
    COLC.uiOpen = true
    if COLC.hint then COLC.hint(nil) end
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', data = data, lang = lang })
end
function COLC.close() COLC.uiOpen = false SetNuiFocus(false, false) SendNUIMessage({ action = 'close' }) end
RegisterNetEvent('col:openAdmin', function(d) COLC.open(d) end)
RegisterNUICallback('close', function(_, cb) COLC.close() cb('ok') end)
RegisterNUICallback('lang', function(d, cb)
    if d.lang == 'pt' or d.lang == 'en' then lang = d.lang SetResourceKvp('col_lang', lang) TriggerServerEvent('col:lang', lang) end
    cb('ok')
end)
RegisterNUICallback('cb', function(d, cb)
    if type(d.name) ~= 'string' or d.name:sub(1, 4) ~= 'col:' then cb(false) return end
    local ok, r = pcall(function() return lib.callback.await(d.name, false, table.unpack(d.args or {})) end)
    cb(ok and (r == nil and false or r) or false)
end)
-- marcar árvore com a mira (ou na posição)
--  • árvore NOVA + mira = modo em lote: cada clique marca uma, botão direito desfaz a última, G salva todas de uma vez
--  • árvore que já existe (ou "na minha posição") = um ponto só, como antes
local MARK = 0x94FDAE17
local function drawMark(p, r, g, b)
    Citizen.InvokeNative(0x2A32FAA57B937173, MARK, p.x, p.y, p.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.7, 0.7, 1.6, r, g, b, 170, false, false, 2, false, nil, nil, false)
end
-- navegação livre para marcar em lote: a câmera voa (WASD + mouse), clique marca onde a mira bate,
-- botão direito desfaz a última (sem nenhuma, sai), G salva todas. O boneco fica parado no lugar.
local FK = { fwd = 0x8FD015D8, back = 0xD27782E3, left = 0x7065027D, right = 0xB4E465B4, fast = 0x8FFC75D6, slow = 0xDB096B85,
    lookLR = 0xA987235F, lookUD = 0xD2047988, wheelUp = 0xCC1075A7, wheelDown = 0xFD0F0C2C, click = 0x07CE1E61, aim = 0xF84FA74F, save = 0x760A9C6F }
function COLC.flyMark(name)
    local ped = PlayerPedId()
    local list = {}
    local pos = GetGameplayCamCoord()
    local rot = GetGameplayCamRot(2)
    local pitch, yaw, speed = rot.x, rot.z, 12.0
    local home = GetEntityCoords(ped)
    local cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', pos.x, pos.y, pos.z, pitch, 0.0, yaw, 55.0, false, 0)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 300, true, true, 0)
    FreezeEntityPosition(ped, true)
    LocalPlayer.state:set('gardenPlacing', true, false)
    local far, last, save = false, '', false
    local en = COLC.lang() == 'en'
    while true do
        Wait(0)
        DisableAllControlActions(0)
        EnableControlAction(0, 0x4BC9DABB, true)   -- 07/12 · falar (push to talk) continua funcionando
        DisablePlayerFiring(ped, true)
        local dt = GetFrameTime()
        yaw = (yaw - GetDisabledControlNormal(0, FK.lookLR) * 6.0) % 360.0
        pitch = math.max(-89.0, math.min(89.0, pitch - GetDisabledControlNormal(0, FK.lookUD) * 6.0))
        if IsDisabledControlJustPressed(0, FK.wheelUp) then speed = math.min(80.0, speed * 1.25) end
        if IsDisabledControlJustPressed(0, FK.wheelDown) then speed = math.max(2.0, speed / 1.25) end
        local rp, ry = math.rad(pitch), math.rad(yaw)
        local cp = math.cos(rp)
        local dir = vector3(-math.sin(ry) * cp, math.cos(ry) * cp, math.sin(rp))
        local right = vector3(math.cos(ry), math.sin(ry), 0.0)
        local v = speed * dt
        if IsDisabledControlPressed(0, FK.fast) then v = v * 4.0 end
        if IsDisabledControlPressed(0, FK.slow) then v = v * 0.25 end
        if IsDisabledControlPressed(0, FK.fwd) then pos = pos + dir * v end
        if IsDisabledControlPressed(0, FK.back) then pos = pos - dir * v end
        if IsDisabledControlPressed(0, FK.right) then pos = pos + right * v end
        if IsDisabledControlPressed(0, FK.left) then pos = pos - right * v end
        SetCamCoord(cam, pos.x, pos.y, pos.z)
        SetCamRot(cam, pitch, 0.0, yaw, 2)
        -- carrega o mundo onde a câmera está
        if #(pos - home) > 40.0 then
            Citizen.InvokeNative(0x25F6EF88664540E2, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0)
            far = true
        elseif far then ClearFocus() far = false end
        -- onde a mira bate
        local e = pos + dir * 120.0
        local hnd = StartShapeTestLosProbe(pos.x, pos.y, pos.z, e.x, e.y, e.z, 1 | 16 | 256, ped, 7)
        local st, hit, hp
        repeat st, hit, hp = GetShapeTestResult(hnd) if st == 1 then Wait(0) end until st ~= 1
        local aimAt = (hit == 1 or hit == true) and hp or nil
        if aimAt then drawMark(aimAt, 241, 240, 235) end
        for i = 1, #list do drawMark(list[i], 43, 181, 216) end
        local info = ('%s · %s%s'):format(name, COLC.T('batch_n', #list), aimAt and '' or (' · ' .. COLC.T('fly_noground')))
        if info ~= last then
            last = info
            TriggerEvent('garden-ui:prompts', 'garden-coleta-fly', { title = info, items = {
                { key = en and 'Click' or 'Clique', label = COLC.T('fly_mark') }, { key = 'G', label = COLC.T('batch_save') },
                { key = en and 'Right click' or 'Botão direito', label = COLC.T('fly_undo') }, { key = 'W A S D', label = COLC.T('fly_move') },
                { key = 'Shift / Ctrl', label = COLC.T('fly_fast') }, { key = en and 'Wheel' or 'Roda', label = COLC.T('fly_speed') } } })
        end
        if aimAt and #list < 200 and IsDisabledControlJustPressed(0, FK.click) then
            list[#list + 1] = { x = aimAt.x, y = aimAt.y, z = aimAt.z }
        end
        if IsDisabledControlJustPressed(0, FK.aim) then
            if #list == 0 then break end
            list[#list] = nil
            COLC.notify(COLC.T('batch_undo'), 'info')
        end
        if IsDisabledControlJustPressed(0, FK.save) then save = true break end
    end
    TriggerEvent('garden-ui:prompts', 'garden-coleta-fly', nil)
    RenderScriptCams(false, true, 300, true, true, 0)
    SetCamActive(cam, false)
    DestroyCam(cam, false)
    if far then ClearFocus() end
    FreezeEntityPosition(ped, false)
    LocalPlayer.state:set('gardenPlacing', false, false)
    return save and list or {}
end
RegisterNUICallback('place', function(d, cb)
    cb('ok')
    COLC.close()
    CreateThread(function()
        local pt = d.point or {}
        local data
        if d.here or pt.id then
            local r
            if d.here then
                local c = GetEntityCoords(PlayerPedId())
                r = { x = c.x, y = c.y, z = c.z }
            else
                r = GardenPlace({ title = COLC.T('tree'), models = {}, dist = 40.0 })
            end
            if r then
                pt.x, pt.y, pt.z = r.x, r.y, r.z
                data = lib.callback.await('col:adminTree', false, pt)
            end
        else
            local name = (type(pt.tname) == 'string' and pt.tname ~= '') and pt.tname or COLC.T('tree')
            local list = COLC.flyMark(name)
            if #list > 0 then
                data = lib.callback.await('col:adminTrees', false, { type = pt.type, label = pt.label, blip = pt.blip, points = list })
            end
        end
        data = data or lib.callback.await('col:adminData', false)
        if data then data.tab = 'trees' COLC.open(data) end
    end)
end)
-- catalogar modelos de árvore com a mira
RegisterNUICallback('aimModel', function(d, cb)
    cb('ok')
    COLC.close()
    CreateThread(function()
        COLC.aimModels(d.type)
        local data = lib.callback.await('col:adminData', false)
        if data then data.tab = 'models' COLC.open(data) end
    end)
end)
RegisterNUICallback('tp', function(d, cb)
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if x then SetEntityCoords(PlayerPedId(), x, y, z, false, false, false, false) end
    cb('ok')
end)
AddEventHandler('onResourceStop', function(res) if res == GetCurrentResourceName() and COLC.uiOpen then SetNuiFocus(false, false) end end)
