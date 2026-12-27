-- ============================================================================
--  Garden-Imobiliaria · móveis de casa (cliente) · 04/12
--  Perto aparece o nome; SEGURANDO ALT aparecem as opções (padrão Garden).
-- ============================================================================
local C = Config.Moveis or { Types = {} }
local ALT_ID = 'garden-moveis'
local List, Props, Opts = {}, {}, {}
local placing = false
local lg = function() return (IMVC and IMVC.lang and IMVC.lang()) or Config.Language end
local function TX(pt, en) return lg() == 'en' and en or pt end
local function toast(msg, kind) TriggerEvent('garden-ui:notify', { title = TX('Casa', 'Home'), description = msg, type = kind or 'info' }) end
local function inHouse(m) return m.hs == LocalPlayer.state.imvHouse end
local function lbl(t) local d = C.Types[t] return d and (d.label[lg()] or d.label.pt) or t end

-- ------------------------------------------------------------------ objetos (só perto e só na casa certa)
local function delProp(id) if Props[id] and DoesEntityExist(Props[id]) then DeleteObject(Props[id]) end Props[id] = nil end
RegisterNetEvent('imv:moveis', function(list)
    local keep = {}
    for _, m in ipairs(list or {}) do keep[m.id] = true local o = List[m.id] if o and (o.m ~= m.m or o.x ~= m.x or o.h ~= m.h) then delProp(m.id) end end
    for id in pairs(Props) do if not keep[id] then delProp(id) end end
    List = {}
    for _, m in ipairs(list or {}) do List[m.id] = m end
    Opts = {}
end)
CreateThread(function() Wait(2500) TriggerServerEvent('imv:movHello') end)
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() Wait(2000) TriggerServerEvent('imv:movHello') end)
CreateThread(function()
    while true do
        local me = GetEntityCoords(PlayerPedId())
        for id, m in pairs(List) do
            local d = #(me - vector3(m.x, m.y, m.z))
            local want = m.m ~= '' and inHouse(m) and d < 50.0
            if want and not (Props[id] and DoesEntityExist(Props[id])) then
                local h = joaat(m.m)
                if IsModelValid(h) then
                    RequestModel(h)
                    local t = GetGameTimer() + 3000
                    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(20) end
                    if HasModelLoaded(h) then
                        local o = CreateObject(h, m.x, m.y, m.z, false, false, false, false, false)
                        SetEntityCoordsNoOffset(o, m.x, m.y, m.z, false, false, false)
                        SetEntityHeading(o, m.h or 0.0)
                        FreezeEntityPosition(o, true)
                        SetModelAsNoLongerNeeded(h)
                        Props[id] = o
                    end
                end
            elseif not want and Props[id] then delProp(id) end
        end
        Wait(1500)
    end
end)
AddStateBagChangeHandler('imvHouse', ('player:%s'):format(GetPlayerServerId(PlayerId())), function() SetTimeout(300, function() for id in pairs(Props) do delProp(id) end end) end)

-- ------------------------------------------------------------------ colocar
local function chooseLock(id)
    local r = lib.inputDialog(TX('Tranca do baú', 'Chest lock'), {
        { type = 'select', label = TX('Como vai trancar?', 'How will it lock?'), required = true, default = 'key',
          options = { { value = 'key', label = TX('Com chave (cópias no chaveiro)', 'With a key (copies at the locksmith)') },
                      { value = 'code', label = TX('Com código de 6 dígitos', 'With a 6-digit code') } } },
        { type = 'input', label = TX('Código (só se escolher código)', 'Code (only if you picked code)'), password = true, min = 0, max = 6 },
    })
    if not r or r[1] ~= 'code' then return end   -- já veio com chave
    lib.callback.await('imv:movSetLock', false, id, 'code', r[2])
end
RegisterNetEvent('imv:movPlace', function(tid)
    local t = C.Types[tid]
    if not t or placing or type(GardenPlace) ~= 'function' then return end
    placing = true
    CreateThread(function()
        local r = GardenPlace({ title = TX('Colocar', 'Place') .. ' · ' .. lbl(tid) .. TX(' · G troca o modelo (o último é só o ponto)', ' · G swaps the model (last one is point only)'),
            models = t.models or { '' }, dist = 8.0 })
        placing = false
        if not r or not r.x then return end
        local res = lib.callback.await('imv:movPlace', false, { t = tid, model = r.model or '', pos = { x = r.x, y = r.y, z = r.z, h = (r.h or 0.0) % 360.0 } })
        if res and res.kind == 'bau' then Wait(300) chooseLock(res.id) end
    end)
end)

-- ------------------------------------------------------------------ ALT
local acts, sig = {}, nil
local function hint(title, items, key)
    local s = title and (key .. #(items or {}) .. lg()) or nil
    if s == sig then return end
    sig = s
    acts = {}
    local list = {}
    for i, it in ipairs(items or {}) do acts['a' .. i] = it[2] list[#list + 1] = { key = tostring(i), label = it[1], act = 'a' .. i } end
    TriggerEvent('garden-ui:prompts', ALT_ID, title and { title = title, alt = true, items = list } or nil)
end
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= ALT_ID then return end
    local f = acts[act]
    if f then hint(nil) Opts = {} CreateThread(f) end
end)
local function opts(id)
    local o = Opts[id]
    if o and GetGameTimer() - o.at < 3000 then return o.v end
    local v = lib.callback.await('imv:movOpts', false, id)
    Opts[id] = { at = GetGameTimer(), v = v }
    return v
end
local function pickLock(m)
    local s = lib.callback.await('imv:movPickStart', false, m.id)
    if not s then return end
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, joaat('WORLD_HUMAN_CROUCH_INSPECT'), -1, true, false, false, false)
    local ok = false
    if GetResourceState('Garden-UI') == 'started' then
        local okCall, res = pcall(function() return exports['Garden-UI']:minigame('keys', { strict = true, count = s.keys, time = s.secs, label = TX('Arrombando', 'Picking'), hint = TX('Digite a sequência', 'Type the sequence') }) end)
        ok = okCall and res and true or false
    end
    ClearPedTasks(ped)
    lib.callback.await('imv:movPickEnd', false, s.token, ok)
end
CreateThread(function()
    while true do
        local wait = 700
        local me = GetEntityCoords(PlayerPedId())
        local best, bd = nil, (C.Dist or 1.8)
        for _, m in pairs(List) do
            if inHouse(m) then
                local d = #(me - vector3(m.x, m.y, m.z))
                if d < 10.0 then wait = 250 end
                if d < bd then best, bd = m, d end
            end
        end
        if best and not placing and not IsPedInAnyVehicle(PlayerPedId(), false) then
            local o = opts(best.id)
            local items = {}
            if o and o.kind == 'bau' then
                if o.can then items[#items + 1] = { TX('Abrir baú', 'Open chest'), function() TriggerServerEvent('imv:movOpen', best.id) end }
                else
                    if o.lock == 'code' then items[#items + 1] = { TX('Digitar código', 'Enter code'), function()
                        local r = lib.inputDialog(o.label, { { type = 'input', label = TX('Código de 6 dígitos', '6-digit code'), password = true, required = true, min = 6, max = 6 } })
                        if r and r[1] then lib.callback.await('imv:movCode', false, best.id, r[1]) end
                    end } end
                    if o.pick then items[#items + 1] = { TX('Arrombar com a gazua', 'Pick the lock'), function() pickLock(best) end } end
                end
                if o.mine then
                    items[#items + 1] = { o.lock == 'code' and TX('Trocar código', 'Change code') or TX('Usar código no lugar da chave', 'Use a code instead of the key'), function() chooseLock(best.id) end }
                    items[#items + 1] = { o.lock == 'key' and TX('Trocar fechadura (chave nova)', 'Change lock (new key)') or TX('Usar chave no lugar do código', 'Use a key instead of the code'),
                        function() lib.callback.await('imv:movSetLock', false, best.id, 'key') end }
                end
            elseif o and o.kind == 'mesa' then
                items[#items + 1] = { TX('Escrever carta', 'Write a letter'), function()
                    if GetResourceState('Garden-Correio') == 'started' then TriggerEvent('gco:openDesk', best.id) else toast(TX('O Correio está fechado.', 'The Post Office is closed.'), 'error') end
                end }
            elseif o and o.kind == 'penteadeira' and o.can then
                items[#items + 1] = { TX('Arrumar o cabelo', 'Do your hair'), function()
                    if GetResourceState('Garden-Camarim') ~= 'started' then toast(TX('O espelho está embaçado.', 'The mirror is fogged up.'), 'error') return end
                    if lib.callback.await('imv:movBarber', false, best.id) then exports['Garden-Camarim']:OpenWardrobe('barber') end
                end }
            end
            if o and (o.mine or o.admin) then items[#items + 1] = { TX('Recolher', 'Pick up'), function() lib.callback.await('imv:movPickup', false, best.id) end } end
            if #items > 0 then hint((o and o.label) or lbl(best.t), items, 'm' .. best.id .. tostring(o and o.can) .. tostring(o and o.lock)) else hint(nil) end
        else
            hint(nil)
        end
        Wait(wait)
    end
end)
AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then TriggerEvent('garden-ui:prompts', ALT_ID, nil) for id in pairs(Props) do delProp(id) end end end)
