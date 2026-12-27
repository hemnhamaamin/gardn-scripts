-- ============================================================================
--  Garden-Craft · cliente
--  Bancadas (ALT perto -> Abrir bancada), tela de fabricação com câmera de cena e
--  prévia 3D em cima da mesa, fila de produção com animação, pasta de receitas
--  (guardar / tirar / copiar blueprint) e a Central da staff (/craft).
-- ============================================================================
local lang = Config.Language
do local k = GetResourceKvpString('gardenc_lang') if k == 'pt' or k == 'en' then lang = k end end
local function T(k, ...) return GardenC_T(k, lang, ...) end

local Benches, Props = {}, {}
local uiOpen, curBench, cam, preview, crafting = false, nil, nil, nil, false

local function notify(msg, kind)
    if GetResourceState('Garden-UI') == 'started' then
        TriggerEvent('garden-ui:notify', { title = T('title'), description = msg, type = kind or 'info' })
    else
        lib.notify({ title = T('title'), description = msg, type = kind == 'info' and 'inform' or kind })
    end
end
RegisterNetEvent('gardenc:toast', function(msg, kind) notify(msg, kind) end)

local function nui(action, data) data = data or {} data.action = action data.lang = lang data.money = Config.MoneyLabel SendNUIMessage(data) end
-- tela aberta: some a HUD (relógio, minimapa, barra de baixo e o que segue ela); fechou, volta
local hudHidden = false
local function hideHud(on)
    if on == hudHidden then return end
    hudHidden = on
    LocalPlayer.state:set('gardenHideHud', on, false)
end
local function focus(on) uiOpen = on SetNuiFocus(on, on) hideHud(on) end

-- ------------------------------------------------------------------ bancadas no mundo
local function loadModel(m)
    local h = type(m) == 'number' and m or joaat(m)
    if not IsModelValid(h) then return nil end
    RequestModel(h)
    local t = GetGameTimer() + 4000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(20) end
    return HasModelLoaded(h) and h or nil
end
local function clearProps() for id, o in pairs(Props) do if DoesEntityExist(o) then DeleteObject(o) end Props[id] = nil end end
RegisterNetEvent('gardenc:benchSync', function(list) clearProps() Benches = list or {} end)
RegisterNetEvent('gardenc:benches', function() Benches = lib.callback.await('gardenc:benches', false) or {} end)
CreateThread(function()
    Wait(2500)
    Benches = lib.callback.await('gardenc:benches', false) or {}
    TriggerServerEvent('gardenc:lang', lang)
end)

-- objetos das bancadas (só perto, locais)
CreateThread(function()
    while true do
        local me = GetEntityCoords(PlayerPedId())
        for _, b in ipairs(Benches) do
            local d = #(me - vector3(b.x, b.y, b.z))
            if b.prop and d < 60.0 and not Props[b.id] then
                local h = loadModel(b.prop)
                if h then
                    local o = CreateObjectNoOffset(h, b.x, b.y, b.z - 1.0, false, false, false)
                    SetEntityHeading(o, b.h or 0.0)
                    PlaceObjectOnGroundProperly(o)
                    FreezeEntityPosition(o, true)
                    SetModelAsNoLongerNeeded(h)
                    Props[b.id] = o
                end
            elseif Props[b.id] and d > 70.0 then
                if DoesEntityExist(Props[b.id]) then DeleteObject(Props[b.id]) end
                Props[b.id] = nil
            end
        end
        Wait(1500)
    end
end)

-- perto da bancada: nome; segurando ALT: "Abrir bancada"
local nearB = nil
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= 'gardencraft' or not nearB or uiOpen or crafting then return end
    TriggerEvent('garden-ui:prompts', 'gardencraft', nil)
    if act == 'open' then CreateThread(function() OpenBench(nearB) end) end
end)
CreateThread(function()
    local shown = nil
    while true do
        local sleep = 600
        local found = nil
        if not uiOpen and not crafting and LocalPlayer.state.isLoggedIn then
            local ped = PlayerPedId()
            if not IsEntityDead(ped) and not IsPedInAnyVehicle(ped, false) then
                local me = GetEntityCoords(ped)
                local bd = Config.BenchRange
                for _, b in ipairs(Benches) do
                    local d = #(me - vector3(b.x, b.y, b.z))
                    if d < bd then found, bd = b, d end
                end
            end
        end
        if found then
            sleep = 200
            nearB = found
            if shown ~= found.id then
                shown = found.id
                if LocalPlayer.state.gardenUI then
                    TriggerEvent('garden-ui:prompts', 'gardencraft', { title = found.label, alt = true, items = { { key = 'ALT', label = found.tab == 'cartorio' and T('open_shop') or T('open'), act = 'open' } } })
                else
                    lib.showTextUI('[ALT] ' .. (found.tab == 'cartorio' and T('open_shop') or T('open')) .. ' · ' .. found.label)
                end
            end
            if not LocalPlayer.state.gardenUI then
                sleep = 0
                if IsControlJustPressed(0, 0x8AAA0AD4) then lib.hideTextUI() shown = nil CreateThread(function() OpenBench(found) end) end
            end
        elseif shown then
            shown, nearB = nil, nil
            TriggerEvent('garden-ui:prompts', 'gardencraft', nil)
            if not LocalPlayer.state.gardenUI then lib.hideTextUI() end
        end
        Wait(sleep)
    end
end)

-- ------------------------------------------------------------------ câmera de cena + prévia 3D
local spin = 0.0
local previewAt = nil
local function centerSpin(ob, a, hd)
    local r = math.rad(hd)
    local c, s = math.cos(r), math.sin(r)
    SetEntityHeading(ob, hd)
    SetEntityCoordsNoOffset(ob, a.x - (a.ox * c - a.oy * s), a.y - (a.ox * s + a.oy * c), a.z, false, false, false)
end
local function dropPreview() if preview and DoesEntityExist(preview) then DeleteObject(preview) end preview = nil end
local function stopScene()
    dropPreview()
    if cam then RenderScriptCams(false, true, 500, true, true) DestroyCam(cam, false) cam = nil end
end
local function startScene(b)
    if not Config.Scene.Cam or not b.cam then return end
    local S = Config.Scene
    local p = b.prev
    if p and tonumber(p.x) then
        -- câmera entre a pessoa e o local marcado, olhando para o item que gira
        local me = GetEntityCoords(PlayerPedId())
        local dx, dy = me.x - p.x, me.y - p.y
        local len = math.sqrt(dx * dx + dy * dy)
        if len < 0.05 then local hh = math.rad(p.h or 0.0) dx, dy, len = -math.sin(hh), math.cos(hh), 1.0 end
        dx, dy = dx / len, dy / len
        local dist = S.PrevDist or 0.9
        cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', p.x + dx * dist, p.y + dy * dist, p.z + (S.PrevHeight or 0.35), 0.0, 0.0, 0.0, S.Fov, false, 0)
        PointCamAtCoord(cam, p.x, p.y, p.z + (S.PrevLook or 0.12))
        SetCamActive(cam, true)
        RenderScriptCams(true, true, 700, true, true)
        return
    end
    local h = math.rad((b.h or 0.0))
    local fx, fy = -math.sin(h), math.cos(h)
    local cx, cy = b.x - fx * S.Back, b.y - fy * S.Back
    cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', cx, cy, b.z + S.Height, 0.0, 0.0, 0.0, S.Fov, false, 0)
    PointCamAtCoord(cam, b.x + fx * 0.35, b.y + fy * 0.35, b.z - 0.05)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 700, true, true)
end
local function showPreview(model)
    dropPreview()
    if not curBench or not model or model == '' then return end
    local h = loadModel(model)
    if not h then return end
    local b = curBench
    local px, py, pz
    if b.prev and tonumber(b.prev.x) then
        px, py, pz = b.prev.x, b.prev.y, b.prev.z + (Config.Scene.PrevLift or 0.02)
    else
        local hd = math.rad(b.h or 0.0)
        px, py, pz = b.x - math.sin(hd) * 0.35, b.y + math.cos(hd) * 0.35, b.z + (Config.Scene.PreviewUp - 1.0)
    end
    -- gira em volta do meio do modelo (muitos props têm a origem num canto)
    local mn, mx = GetModelDimensions(h)
    previewAt = { x = px, y = py, z = pz, ox = (mn.x + mx.x) / 2.0, oy = (mn.y + mx.y) / 2.0 }
    preview = CreateObjectNoOffset(h, px, py, pz, false, false, false)
    SetEntityCollision(preview, false, false)
    FreezeEntityPosition(preview, true)
    SetModelAsNoLongerNeeded(h)
end
CreateThread(function()
    while true do
        if preview and DoesEntityExist(preview) then
            spin = (spin + Config.Scene.PreviewSpin * GetFrameTime()) % 360.0
            if previewAt then centerSpin(preview, previewAt, spin) else SetEntityHeading(preview, spin) end
            local Lt = Config.Scene.Light
            if Lt and Lt.On then   -- luz quente de cima para clarear o modelo
                local c = GetEntityCoords(preview)
                DrawLightWithRange(c.x, c.y, c.z + Lt.Up, Lt.R, Lt.G, Lt.B, Lt.Range, Lt.Power)
            end
            Wait(0)
        else
            Wait(300)
        end
    end
end)

-- ------------------------------------------------------------------ abrir bancada / fabricar
function OpenBench(b)
    if uiOpen or crafting then return end
    local d = lib.callback.await('gardenc:bench', false, b.id)
    if not d then return end
    curBench = { id = b.id, x = b.x, y = b.y, z = b.z, h = b.h, prev = d.prev }
    if d.shop then focus(true) nui('shop', { data = d }) return end   -- Cartório
    startScene({ x = b.x, y = b.y, z = b.z, h = b.h, cam = d.cam, prev = d.prev })
    focus(true)
    nui('bench', { data = d })
end
local function closeUi()
    focus(false)
    nui('close')
    stopScene()
end
RegisterNUICallback('close', function(_, cb) cb(1) closeUi() end)
RegisterNUICallback('preview', function(d, cb) cb(1) showPreview(d and d.prop) end)
RegisterNUICallback('lang', function(d, cb)
    cb(1)
    if d and (d.lang == 'pt' or d.lang == 'en') then lang = d.lang SetResourceKvp('gardenc_lang', lang) TriggerServerEvent('gardenc:lang', lang) end
end)

local function playAnim(a)
    if not a then return nil end
    if a.scenario then return { scenario = a.scenario } end
    if a.dict then return { dict = a.dict, clip = a.name, flag = a.loop and 1 or 0 } end
end
-- minijogo minimalista do Garden-UI no lugar da barra (28/11). Devolve true/false, ou nil para usar a barra de sempre.
--   Trabalho legal: errou ou acabou o tempo, só recomeça (sem punição). BACKSPACE sai.
local function gardenMini(kind, ms, label, o)
    if GetResourceState('Garden-UI') ~= 'started' then return nil end
    o = o or {}
    o.minMs = ms
    o.time = o.time or (math.floor(ms / 1000) + 12)
    o.label = tostring(label or ''):gsub('%.+$', '')
    local okCall, res = pcall(function() return exports['Garden-UI']:minigame(kind, o) end)
    if not okCall then return nil end
    return res and true or false
end
local function runQueue(start)
    crafting = true
    local ped = PlayerPedId()
    local MG = Config.Minigame or {}
    for i = 1, start.qty do
        local lbl = ('%s  %d/%d'):format(start.label, i, start.qty)
        local ok
        -- 28/11: minijogo na 1ª unidade de cada fornada (ou em todas, com EveryUnit); as outras seguem na barra
        if MG.Enabled ~= false and (i == 1 or MG.EveryUnit) then
            local a = start.anim
            if a and a.scenario then TaskStartScenarioInPlace(ped, joaat(a.scenario), (start.time + 30) * 1000, true, false, false, false)
            elseif a and a.dict and lib.requestAnimDict(a.dict, 2000) then TaskPlayAnim(ped, a.dict, a.name, 3.0, -3.0, -1, 1, 0.0, false, false, false, '', false) end
            ok = gardenMini('keys', start.time * 1000, lbl, { count = MG.Keys or 4, icon = MG.Icon or 'mortar-pestle' })
            ClearPedTasks(ped)
        end
        if ok == nil then ok = lib.progressBar({ duration = start.time * 1000, label = lbl, useWhileDead = false, canCancel = true,
            disable = { move = true, car = true, combat = true }, anim = playAnim(start.anim) }) end
        if not ok then lib.callback.await('gardenc:cancel', false) break end
        local r = lib.callback.await('gardenc:unit', false, start.token)
        if not r or r.stop then lib.callback.await('gardenc:cancel', false) break end
        if r.finished then break end
    end
    ClearPedTasks(ped)
    crafting = false
end
RegisterNUICallback('craft', function(d, cb)
    local s = lib.callback.await('gardenc:start', false, curBench and curBench.id, d and d.id, d and d.qty)
    cb(s and 1 or 0)
    if not s then return end
    closeUi()
    CreateThread(function() runQueue(s) end)
end)

-- ------------------------------------------------------------------ cartório (comprar / renovar / copiar / papelaria)
RegisterNUICallback('shopBuy', function(d, cb) cb(lib.callback.await('gardenc:shopBuy', false, curBench and curBench.id, d and d.key) or 0) end)
RegisterNUICallback('shopRenew', function(d, cb) cb(lib.callback.await('gardenc:shopRenew', false, curBench and curBench.id, d and d.ref) or 0) end)
RegisterNUICallback('shopCopy', function(d, cb) cb(lib.callback.await('gardenc:shopCopy', false, curBench and curBench.id, d and d.ref) or 0) end)
RegisterNUICallback('shopGood', function(d, cb) cb(lib.callback.await('gardenc:shopGood', false, curBench and curBench.id, d and d.item, d and d.qty) or 0) end)

-- ------------------------------------------------------------------ pasta de receitas
local curFolder = nil
RegisterNetEvent('gardenc:folder', function(data)
    curFolder = data.serial
    focus(true)
    nui('folder', { data = data })
end)
RegisterNUICallback('folderPut', function(d, cb) cb(lib.callback.await('gardenc:folderPut', false, curFolder, d.slot) or 0) end)
RegisterNUICallback('folderTake', function(d, cb) cb(lib.callback.await('gardenc:folderTake', false, curFolder, d.i) or 0) end)
RegisterNUICallback('folderCopy', function(d, cb)
    local s = lib.callback.await('gardenc:copyStart', false, curFolder, d.i)
    cb(s and 1 or 0)
    if not s then return end
    closeUi()
    CreateThread(function()
        local ok = lib.progressBar({ duration = s.seconds * 1000, label = T('title'), canCancel = true, disable = { move = true, car = true, combat = true },
            anim = { scenario = 'WORLD_HUMAN_WRITE_NOTEBOOK' } })
        ClearPedTasks(PlayerPedId())
        if not ok then return end
        local data = lib.callback.await('gardenc:copyFinish', false)
        if data then focus(true) nui('folder', { data = data }) end
    end)
end)

-- ------------------------------------------------------------------ Central
RegisterNetEvent('gardenc:central', function(home, go)
    focus(true)
    nui('central', { data = home, go = go })
end)
-- testar o modelo 3D de uma receita: gira na sua frente por 6 s e volta para a Central
RegisterNUICallback('test3d', function(d, cb)
    cb(1)
    if type(d) ~= 'table' or type(d.model) ~= 'string' or d.model == '' or GetResourceState('Garden-UI') ~= 'started' then return end
    focus(false)
    nui('close')
    CreateThread(function()
        local ped = PlayerPedId()
        local c = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.2, 0.0)
        local ok = exports['Garden-UI']:preview3d({ model = d.model, at = { x = c.x, y = c.y, z = c.z, h = GetEntityHeading(ped) } })
        if not ok then lib.notify({ type = 'error', description = T('model_bad') .. ' ' .. d.model }) end
        Wait(ok and 6000 or 0)
        pcall(function() exports['Garden-UI']:previewStop() end)
        lib.callback.await('gardenc:aReopen', false, d.tab, d.rec)
    end)
end)
-- prévia 3D da bancada: fecha a Central, marca com a mira e volta para a mesma bancada
RegisterNUICallback('place3d', function(d, cb)
    cb(1)
    local id = d and tonumber(d.id)
    if not id then return end
    focus(false)
    nui('close')
    CreateThread(function()
        local r = GardenPlace({ title = T('prev3d_spot'), models = { Config.Scene.PrevDummy or 'p_bottlejd01x' }, dist = 15.0 })
        local spot = (r and r.x) and { x = r.x, y = r.y, z = r.z, h = (r.h or 0.0) % 360.0 } or nil
        lib.callback.await('gardenc:aBenchPrev', false, id, spot, true)
    end)
end)
-- a tela chama os callbacks da Central por aqui (só os da staff, o servidor confere de novo)
RegisterNUICallback('cb', function(d, cb)
    if type(d) ~= 'table' or type(d.name) ~= 'string' or not d.name:find('^gardenc:a') then cb(0) return end
    local args = d.args or {}
    if d.name == 'gardenc:aBenchSave' and type(args[1]) == 'table' and args[1].here then
        local c = GetEntityCoords(PlayerPedId())
        args[1].pos = { x = c.x, y = c.y, z = c.z }
    end
    cb(lib.callback.await(d.name, false, table.unpack(args)) or 0)
end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    stopScene()
    clearProps()
    hideHud(false)
    TriggerEvent('garden-ui:prompts', 'gardencraft', nil)
    if uiOpen then SetNuiFocus(false, false) end
end)
