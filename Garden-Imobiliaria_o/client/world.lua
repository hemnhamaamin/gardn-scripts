-- ============================================================================
--  Garden-Imobiliaria · mundo: portas, pontos de dentro, ponto do corretor
--  Perto aparece só o nome; SEGURANDO ALT aparecem as opções (padrão Garden, nunca E)
-- ============================================================================
local ALT_ID = 'garden-imobiliaria'
local hintSig, altActs
function IMVC.hint(title, items, key)
    local sig = title and ((key or title) .. #(items or {}) .. IMVC.lang()) or nil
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
    if id ~= ALT_ID or IMVC.uiOpen then return end
    local f = altActs and altActs[act]
    if f then IMVC.hint(nil) CreateThread(f) end
end)
local T = IMVC.T

local function mounted() local ped = PlayerPedId() return IsPedOnMount(ped) or IsPedInAnyVehicle(ped, false) end
local function v3(p) return vector3(p.x + 0.0, p.y + 0.0, p.z + 0.0) end

local function enter(h)
    if mounted() then IMVC.notify(T('dismount'), 'error') return end
    if LocalPlayer.state.gardenProcurado then   -- 28/11: com a patrulha atrás, não entra em casa
        IMVC.notify(IMVC.lang() == 'en' and 'The law is after you. Lose them before going in.' or 'A lei está atrás de você. Despiste antes de entrar.', 'error')
        return
    end
    local r = lib.callback.await('imv:enter', false, h.id)
    if r == 'facade' then IMVC.houseMenu(h.id) end
end
local function leave() lib.callback.await('imv:leave', false) end
local function toggleLock(h) lib.callback.await('imv:lock', false, h.id) end

-- opções na porta de fora
local function doorItems(h)
    local acc = IMVC.access[h.id]
    local items = {}
    if h.pick and not h.sold then
        -- casa sem interior fixo à venda: ninguém entra; o corretor mostra cada interior à venda
        if IMVC.broker then
            for _, it in pairs(IMVC.interiors or {}) do
                if it.sale then items[#items + 1] = { T('visit_int', it.name or ''), function() lib.callback.await('imv:visit', false, h.id, it.id) end } end
            end
            items[#items + 1] = { T('sell'), function() IMVC.brokerMenu() end }
        end
        return items
    end
    if h.facade then
        if acc then items[#items + 1] = { T('house_menu'), function() IMVC.houseMenu(h.id) end } end
    else
        items[#items + 1] = { T('enter'), function() enter(h) end }
        if acc then items[#items + 1] = { (h.locked == false) and T('lock') or T('unlock'), function() toggleLock(h) end } end
        items[#items + 1] = { T('knock'), function() TriggerServerEvent('imv:knock', h.id) end }
    end
    if acc == 'res' and (h.rent or 0) > 0 and h.sold then items[#items + 1] = { T('pay_rent'), function() IMVC.houseMenu(h.id) end } end
    if IMVC.broker and not h.sold then
        if not h.facade then items[#items + 1] = { T('visit'), function() lib.callback.await('imv:visit', false, h.id) end } end
        items[#items + 1] = { T('sell'), function() IMVC.brokerMenu() end }
    end
    return items
end
-- opções dentro de casa
local function insideItems(h, it, me)
    local items = {}
    local nearExit = (it.exit and #(me - v3(it.exit)) < 2.5) or (it.entry and #(me - v3(it.entry)) < 1.6)
    if nearExit then
        items[#items + 1] = { T('leave'), leave }
        local acc = it.res or IMVC.access[h.id] or IMVC.admin
        if acc then items[#items + 1] = { (h.locked == false) and T('lock') or T('unlock'), function() toggleLock(h) end } end
        for _, k in ipairs(IMVC.knockList or {}) do
            items[#items + 1] = { T('let_in', k.name), function()
                lib.callback.await('imv:letIn', false, k.src)
                IMVC.knockList = lib.callback.await('imv:knocks', false) or {}
            end }
        end
        if it.res or IMVC.access[h.id] == 'res' then items[#items + 1] = { T('house_menu'), function() IMVC.houseMenu(h.id) end } end
        return T('leave'), items
    end
    local res = it.res or IMVC.access[h.id] == 'res' or IMVC.admin
    local stash = it.stash
    if stash and #(me - v3(stash)) < 2.2 and res then
        return T('stash'), { { T('stash'), function() lib.callback.await('imv:stash', false, h.id) end } }
    end
    local wr = it.wardrobe or h.wardrobePos
    local ex = it.extras or h.extras or {}
    if (ex.wardrobe or ex.wardrobeFull or IMVC.admin) and wr and #(me - v3(wr)) < 2.2 and res then
        local list = {}
        local function open(kind) local k = lib.callback.await('imv:wardrobe', false, h.id, kind) if k then IMVC.openWardrobe(k) end end
        if ex.wardrobeFull or IMVC.admin then list[#list + 1] = { T('wardrobe_full'), function() open('full') end } end
        if ex.wardrobe or ex.wardrobeFull or IMVC.admin then list[#list + 1] = { T('wardrobe_looks'), function() open('looks') end } end
        return T('wardrobe'), list
    end
    return nil
end

CreateThread(function()
    while true do
        local wait = 600
        if not IMVC.uiOpen then
            local ped = PlayerPedId()
            local me = GetEntityCoords(ped)
            local inId = LocalPlayer.state.imvHouse
            local testId = LocalPlayer.state.imvTest
            local title, items, key
            if testId and not inId then
                -- teste de interior (staff): a porta de saída tira do teste e volta para onde estava
                local it = (IMVC.interiors or {})[IMVC.ikey(testId)]
                if it and it.exit and #(me - v3(it.exit)) < 2.5 then
                    title, items, key = (it.name or '') .. ' · ' .. T('leave'), { { T('leave'), function() lib.callback.await('imv:adminBack', false) end } }, 'test' .. testId
                end
                wait = 250
            elseif inId then
                -- pontos de dentro vêm direto do servidor (não dependem da lista geral)
                local info = IMVC.inside
                if not info or info.house ~= inId or GetGameTimer() > (IMVC.insideAt or 0) then
                    info = lib.callback.await('imv:insideInfo', false) or {}
                    IMVC.inside, IMVC.insideAt = info, GetGameTimer() + 15000
                end
                local h = IMVC.houses[inId] or { id = inId, name = info.name, extras = info.extras }
                -- saiu da área do interior (morreu, foi levado): volta ao mundo normal.
                -- Só depois de ter chegado lá dentro (o teleporte leva um instante; antes disso ele ainda está na fachada)
                if info.entry then
                    local far = #(me - v3(info.entry)) > (info.radius or 120.0)
                    if not far then IMVC.arrived = inId end
                    if far and IMVC.arrived == inId and GetGameTimer() > (IMVC.tpGrace or 0) then IMVC.arrived = nil TriggerServerEvent('imv:leftArea') end
                end
                title, items = insideItems(h, info, me)
                key = 'in' .. inId
                if title then title = (info.name or h.name or '') .. ' · ' .. title end
                wait = 250
            elseif IMVC.strayCheck(me) then
                -- dentro de um interior cadastrado sem estar numa casa: Sair leva para a fachada
                local info = IMVC.stray
                title, items, key = (info.name or '') .. ' · ' .. T('leave'), { { T('leave'), function() lib.callback.await('imv:leave', false) IMVC.stray = nil end } }, 'stray' .. tostring(info.interior)
                wait = 250
            else
                local best, bd = nil, (Config.InteractDist + 0.6)
                for _, h in pairs(IMVC.houses) do
                    if h.door then
                        local d = #(me - v3(h.door))
                        if d < 30.0 then wait = 250 end
                        if d < bd then best, bd = h, d end
                    end
                end
                if best then title, items, key = best.name or best.code, doorItems(best), 'd' .. best.id .. (IMVC.access[best.id] or '') .. tostring(best.locked) end
                -- ponto do corretor
                local dp = IMVC.settings.duty
                if not best and IMVC.broker and dp and #(me - v3(dp)) < (Config.Broker.DutyDist or 3.0) then
                    title, items, key = T('title'), {
                        { IMVC.lang() == 'en' and 'Clock in / out' or 'Bater o ponto', function()
                            local r = lib.callback.await('imv:duty', false)
                            if r then IMVC.brokerMenu() end
                        end },
                        { IMVC.lang() == 'en' and 'Broker desk' or 'Mesa do corretor', function() IMVC.brokerMenu() end },
                    }, 'duty'
                    wait = 250
                end
            end
            if title and items and #items > 0 then IMVC.hint(title, items, key) else IMVC.hint(nil) end
        end
        Wait(wait)
    end
end)

-- o servidor manda só o resumo dos interiores; aqui acha o da casa
-- fora de casa, perto da porta de saída ou da entrada de um interior cadastrado?
function IMVC.strayCheck(me)
    for _, i in pairs(IMVC.interiors or {}) do
        local near = (i.exit and #(me - v3(i.exit)) < 2.5) or (i.entry and #(me - v3(i.entry)) < 1.6)
        if near then
            if not IMVC.stray or GetGameTimer() > (IMVC.strayAt or 0) then
                IMVC.stray = lib.callback.await('imv:insideInfo', false) or {}
                IMVC.strayAt = GetGameTimer() + 10000
            end
            return IMVC.stray and IMVC.stray.stray and IMVC.stray.door ~= nil
        end
    end
    return false
end
-- chave sempre inteira: 1.0 (número quebrado vindo do JSON) vira "1"
local function ikey(v) v = tonumber(v) if not v then return nil end return tostring(math.tointeger(v) or math.floor(v + 0.5)) end
IMVC.ikey = ikey
function IMVC.interiorOf(h)
    return h.interiorId and (IMVC.interiors or {})[ikey(h.interiorId)] or nil
end

-- dentro de casa: atualiza quem bateu
CreateThread(function()
    while true do
        if LocalPlayer.state.imvHouse then IMVC.knockList = lib.callback.await('imv:knocks', false) or {} Wait(4000) else IMVC.knockList = {} Wait(2000) end
    end
end)
AddEventHandler('onResourceStop', function(res) if res == GetCurrentResourceName() then TriggerEvent('garden-ui:prompts', ALT_ID, nil) end end)

-- /sairdecasa: sai da casa de onde estiver (se o ponto da porta de saída ficou errado)
RegisterCommand('sairdecasa', function() lib.callback.await('imv:leave', false) end, false)
-- /imvdebug: mostra no F8 o que o script está vendo (para investigar)
RegisterCommand('imvdebug', function()
    local me = GetEntityCoords(PlayerPedId())
    local info = lib.callback.await('imv:insideInfo', false) or {}
    print(('[Garden-Imobiliaria] estado imvHouse=%s imvTest=%s'):format(tostring(LocalPlayer.state.imvHouse), tostring(LocalPlayer.state.imvTest)))
    print(('[Garden-Imobiliaria] servidor: %s'):format(json.encode(info)))
    if info.exit then print(('[Garden-Imobiliaria] distância da porta de saída: %.2f m'):format(#(me - v3(info.exit)))) end
    if info.entry then print(('[Garden-Imobiliaria] distância da entrada: %.2f m'):format(#(me - v3(info.entry)))) end
    print(('[Garden-Imobiliaria] você está em %.2f, %.2f, %.2f · casas carregadas: %d · interiores: %s'):format(me.x, me.y, me.z,
        (function() local n = 0 for _ in pairs(IMVC.houses) do n = n + 1 end return n end)(), json.encode((function() local k = {} for x in pairs(IMVC.interiors or {}) do k[#k + 1] = tostring(x) end return k end)())))
    IMVC.notify('Diagnóstico no F8.', 'info')
end, false)
