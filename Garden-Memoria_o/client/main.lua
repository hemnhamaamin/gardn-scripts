-- ============================================================================
--  Garden-Memoria · cliente
--    • varre os NPCs comuns por perto e pede identidade ao servidor
--    • nome em cima da cabeça de quem você conhece (ou de quem tem algo com você)
--    • ALT perto do NPC: cumprimentar, conversar, gorjeta, provocar · mirando: assaltar
--    • percebe ferir, amarrar, mirar e matar (só o que VOCÊ fez)
-- ============================================================================
Mem = { Lang = Config.Language, Bonds = {}, Ready = false, GMin = 40, UI = false }
local Lang = Config.Language
local Bonds = Mem.Bonds

local function T(k, ...) return ML(Mem.Lang, k, ...) end
function Mem.notify(msg, typ) lib.notify({ description = msg, type = typ or 'inform' }) end
function Mem.nui(action, d) d = d or {} d.action = action SendNUIMessage(d) end
function Mem.sub(text, who, ms) if text and text ~= '' then Mem.nui('sub', { text = text, who = who, ms = ms }) end end
RegisterNetEvent('gardenmem:sub', function(text, who) Mem.sub(text, who) end)

-- ---------------------------------------------------------------------------
-- entrada
-- ---------------------------------------------------------------------------
local function init()
    local r = lib.callback.await('gardenmem:init', false, Mem.Lang)
    if not r then return false end
    for k in pairs(Bonds) do Bonds[k] = nil end
    for _, b in ipairs(r.bonds or {}) do Bonds[b.i] = b end
    Mem.GMin = r.gmin or 40
    Mem.Ready = true
    Mem.nui('init', { lang = Mem.Lang, gmin = Mem.GMin, cur = Config.Currency or '$' })
    return true
end
CreateThread(function()
    Wait(1500)
    while not Mem.Ready do
        if LocalPlayer.state.isLoggedIn then init() end
        Wait(3000)
    end
end)
RegisterNetEvent('RSGCore:Client:OnPlayerLoaded', function() Wait(1500) init() end)
RegisterNetEvent('RSGCore:Client:OnPlayerUnload', function() Mem.Ready = false end)

RegisterNetEvent('gardenmem:bond', function(id, b)
    Bonds[id] = b
    -- id temporário que virou permanente: tira o antigo
    if b and b.n and b.n.i ~= id then Bonds[b.n.i] = b end
end)
RegisterNetEvent('gardenmem:reset', function() for k in pairs(Bonds) do Bonds[k] = nil end end)

-- ---------------------------------------------------------------------------
-- ajudas
-- ---------------------------------------------------------------------------
function Mem.ctrl(ent)
    if NetworkHasControlOfEntity(ent) then return true end
    local t = GetGameTimer() + 700
    NetworkRequestControlOfEntity(ent)
    while not NetworkHasControlOfEntity(ent) and GetGameTimer() < t do Wait(0) NetworkRequestControlOfEntity(ent) end
    return NetworkHasControlOfEntity(ent)
end

-- roupa fixa: o mesmo NPC volta igual
function Mem.outfit(ped, o)
    if not Config.Outfit or not o then return end
    local cnt = Citizen.InvokeNative(0x10C70A515BC03707, ped, Citizen.ResultAsInteger())   -- _GET_NUM_META_PED_OUTFITS
    if cnt and cnt > 0 then Citizen.InvokeNative(0x77FF8D35EEC6BBC4, ped, o % cnt, false) end   -- _EQUIP_META_PED_OUTFIT_PRESET
end

function Mem.bag(ped) local s = Entity(ped).state.gardenMem return type(s) == 'table' and s or nil end
function Mem.name(v) return (v.f or '?') .. ' ' .. (v.l or '?') end

-- relação para a etiqueta: nem · grudge · friend · known · stranger
function Mem.rel(v)
    if v.sp == 'nem' and v.tg == GetPlayerServerId(PlayerId()) then return 'nem' end
    local b = Bonds[v.i]
    if not b then return 'stranger' end
    if b.gr >= Mem.GMin then return 'grudge' end
    if b.af >= 40 then return 'friend' end
    if b.k then return 'known' end
    return 'stranger'
end
function Mem.known(v)
    if v.sp == 'nem' and v.tg == GetPlayerServerId(PlayerId()) then return true end
    local b = Bonds[v.i]
    return b and b.k or false
end

local Applied = setmetatable({}, { __mode = 'k' })
AddStateBagChangeHandler('gardenMem', nil, function(bag, _, v)
    if type(v) ~= 'table' or v.sp then return end
    CreateThread(function()
        local ent, t = 0, 0
        while ent == 0 and t < 30 do ent = GetEntityFromStateBagName(bag) if ent == 0 then Wait(100) end t = t + 1 end
        if ent ~= 0 and not Applied[ent] and NetworkHasControlOfEntity(ent) then
            Applied[ent] = true
            Mem.outfit(ent, v.o)
        end
    end)
end)

-- ---------------------------------------------------------------------------
-- varredura: NPC comum sem identidade → pede ao servidor
--   fora: jogadores, animais, mortos, não sincronizados e NPC de script (missão: loja, emprego, cena)
-- ---------------------------------------------------------------------------
local Asked = {}
CreateThread(function()
    while true do
        Wait(Config.Scan.Interval or 1500)
        if Mem.Ready then
            local me = PlayerPedId()
            local mc = GetEntityCoords(me)
            local list, tnow = {}, GetGameTimer()
            for _, ped in ipairs(GetGamePool('CPed')) do
                if #list >= (Config.Scan.PerScan or 6) then break end
                if ped ~= me and not Asked[ped] and not IsPedAPlayer(ped) and IsPedHuman(ped) and not IsEntityDead(ped)
                    and NetworkGetEntityIsNetworked(ped) and not IsEntityAMissionEntity(ped) then
                    local st = Entity(ped).state
                    if not st.gardenMem and not st.gardenNoMem and #(GetEntityCoords(ped) - mc) < (Config.Scan.Radius or 45.0) then
                        Asked[ped] = tnow
                        list[#list + 1] = { n = NetworkGetNetworkIdFromEntity(ped), s = IsPedMale(ped) and 0 or 1 }
                    end
                end
            end
            if #list > 0 then TriggerServerEvent('gardenmem:seen', list) end
            for p, t in pairs(Asked) do if tnow - t > 20000 then Asked[p] = nil end end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- quem está perto (para etiquetas, ALT e o vigia)
-- ---------------------------------------------------------------------------
Mem.Near = {}      -- ped -> bag (até 150 m)
CreateThread(function()
    while true do
        Wait(500)
        local near = {}
        if Mem.Ready then
            local me = PlayerPedId()
            local mc = GetEntityCoords(me)
            for _, ped in ipairs(GetGamePool('CPed')) do
                if ped ~= me and not IsPedAPlayer(ped) then
                    local v = Mem.bag(ped)
                    if v and #(GetEntityCoords(ped) - mc) < 150.0 then near[ped] = v end
                end
            end
        end
        Mem.Near = near
    end
end)

-- ---------------------------------------------------------------------------
-- etiquetas em cima da cabeça
-- ---------------------------------------------------------------------------
CreateThread(function()
    local shown = false
    while true do
        local wait = 400
        if Mem.Ready and not Mem.UI and not IsPauseMenuActive() then
            local me = PlayerPedId()
            local mc = GetEntityCoords(me)
            local cand = {}
            local dist = Config.Tags.Dist or 12.0
            for ped, v in pairs(Mem.Near) do
                if DoesEntityExist(ped) and not IsEntityDead(ped) then
                    local d = #(GetEntityCoords(ped) - mc)
                    local r = Mem.rel(v)
                    local maxd = (r == 'nem') and 40.0 or dist
                    if d <= maxd and (r ~= 'stranger' or Config.Tags.Strangers) then cand[#cand + 1] = { ped = ped, v = v, d = d, r = r } end
                end
            end
            if #cand > 0 then
                table.sort(cand, function(a, b) return a.d < b.d end)
                wait = 0
                local out = {}
                for i = 1, math.min(#cand, Config.Tags.Max or 4) do
                    local c = cand[i]
                    if HasEntityClearLosToEntity(me, c.ped, 17) then
                        local p = GetEntityCoords(c.ped)
                        local on, sx, sy = GetScreenCoordFromWorldCoord(p.x, p.y, p.z + 1.12)
                        if on then
                            local v = c.v
                            local kn = Mem.known(v)
                            out[#out + 1] = { x = sx, y = sy, s = math.max(0.6, 1.0 - c.d / 40.0), r = c.r, k = kn,
                                f = kn and v.f or nil, l = kn and v.l or nil, a = v.a, j = v.j, sx = v.s, t = v.t, rk = v.rk }
                        end
                    end
                end
                Mem.nui('tags', { list = out })
                shown = true
            elseif shown then
                Mem.nui('tags', { list = {} })
                shown = false
            end
        elseif shown then
            Mem.nui('tags', { list = {} })
            shown = false
        end
        Wait(wait)
    end
end)

-- ---------------------------------------------------------------------------
-- ALT: alvo mais perto (ou o que você está mirando)
-- ---------------------------------------------------------------------------
local Target = nil        -- { ped, v, aim }
local GroupKey = nil
local AimT = { ped = nil, t = 0 }

local function setGroup(data, key)
    if key == GroupKey then return end
    GroupKey = key
    TriggerEvent('garden-ui:prompts', 'gardenmem', data)
end

CreateThread(function()
    while true do
        Wait(200)
        local tgt
        if Mem.Ready and not Mem.UI and not Mem.Nem then
            local me = PlayerPedId()
            local mc = GetEntityCoords(me)
            local pid = PlayerId()
            if not IsEntityDead(me) then
                -- mirando
                if IsPlayerFreeAiming(pid) then
                    local ok, ent = GetEntityPlayerIsFreeAimingAt(pid)
                    local v = ok and ent and ent ~= 0 and Mem.Near[ent]
                    if v and not IsEntityDead(ent) and not v.sp then
                        local d = #(GetEntityCoords(ent) - mc)
                        -- mirou por 2 s = ameaça
                        if AimT.ped ~= ent then AimT.ped, AimT.t = ent, GetGameTimer()
                        elseif GetGameTimer() - AimT.t > 2000 and AimT.t > 0 then
                            AimT.t = -1
                            if d < 40.0 then TriggerServerEvent('gardenmem:ev', v.i, 'threat') end
                        end
                        if Config.Rob.Enabled and d <= (Config.RobDist or 9.0) then tgt = { ped = ent, v = v, aim = true } end
                    else AimT.ped = nil end
                else AimT.ped = nil end
                -- perto
                if not tgt and not IsPedOnMount(me) and not IsPedInAnyVehicle(me, false) then
                    local best, bd = nil, (Config.TalkDist or 2.6)
                    for ped, v in pairs(Mem.Near) do
                        if not v.sp and DoesEntityExist(ped) and not IsEntityDead(ped) then
                            local d = #(GetEntityCoords(ped) - mc)
                            if d < bd then best, bd = { ped = ped, v = v }, d end
                        end
                    end
                    tgt = best
                end
            end
        end
        Target = tgt
        if tgt then
            local v = tgt.v
            local kn = Mem.known(v)
            local items = {}
            if tgt.aim then
                items[#items + 1] = { key = '1', label = T('o_rob'), act = 'rob' }
            else
                if not kn then items[#items + 1] = { key = '1', label = T('o_greet'), act = 'greet' }
                else
                    items[#items + 1] = { key = '1', label = T('o_talk'), act = 'talk' }
                    items[#items + 1] = { key = '2', label = T('o_greet'), act = 'greet' }
                end
                items[#items + 1] = { key = tostring(#items + 1), label = T('o_tip', (Config.Currency or '$') .. string.format('%.2f', Config.Acts.tip.cost or 0.5)), act = 'tip' }
                items[#items + 1] = { key = tostring(#items + 1), label = T('o_insult'), act = 'insult' }
            end
            if not tgt.aim and (IsControlPressed(0, 0x8AAA0AD4) or IsDisabledControlPressed(0, 0x8AAA0AD4)) then Mem.hold(tgt.ped, 2500) end   -- ALT aberto: ele espera
            local title = kn and Mem.name(v) or T('stranger')
            setGroup({ alt = true, title = title, items = items }, ('%d:%s:%s:%s'):format(tgt.ped, v.i, tostring(kn), tostring(tgt.aim)))
        else
            setGroup(nil, nil)
        end
    end
end)

-- 04/12 · SEGURAR o NPC parado enquanto você conversa/interage (senão ele sai andando e a ficha some).
--   Fica virado para você enquanto o menu ALT estiver aberto nele, durante a ação e enquanto a ficha estiver na tela.
--   Soltou (ou você se afastou): ele volta a andar.
local Hold = {}   -- [ped] = até quando (GetGameTimer)
local Holding = {}
function Mem.hold(ped, ms) if ped and DoesEntityExist(ped) then Hold[ped] = math.max(Hold[ped] or 0, GetGameTimer() + (ms or 3000)) end end
function Mem.release(ped) Hold[ped] = 0 end
CreateThread(function()
    while true do
        Wait(300)
        local now, me = GetGameTimer(), PlayerPedId()
        local mc = GetEntityCoords(me)
        for ped, t in pairs(Hold) do
            local alive = DoesEntityExist(ped) and not IsEntityDead(ped)
            local far = alive and #(GetEntityCoords(ped) - mc) > 7.0
            if not alive or far or t <= now then
                if alive and Holding[ped] and Mem.ctrl(ped) and t ~= 0 then
                    ClearPedTasks(ped)
                    TaskWanderStandard(ped, 10.0, 10)
                end
                Hold[ped], Holding[ped] = nil, nil
            elseif Mem.ctrl(ped) then
                if not Holding[ped] then
                    Holding[ped] = true
                    ClearPedTasks(ped)
                    TaskStandStill(ped, -1)
                end
                TaskTurnPedToFaceEntity(ped, me, 1500)
                TaskLookAtEntity(ped, me, 1500, 0, 51)
            end
        end
    end
end)

local function face(ped)
    if Mem.ctrl(ped) then
        ClearPedTasks(ped)
        TaskTurnPedToFaceEntity(ped, PlayerPedId(), 2500)
        TaskLookAtEntity(ped, PlayerPedId(), 4000, 0, 51)
    end
    Mem.hold(ped, 8000)
end

local Busy = false
AddEventHandler('garden-ui:choose', function(id, act)
    if id ~= 'gardenmem' or Busy or not Target then return end
    local tgt = Target
    local ped, v = tgt.ped, tgt.v
    Busy = true
    CreateThread(function()
        if act == 'rob' then
            Mem.release(ped)
            if Mem.ctrl(ped) then
                ClearPedTasks(ped)
                TaskHandsUp(ped, (Config.Rob.Hold or 3000) + 2500, PlayerPedId(), -1, false)
            end
            local t = GetGameTimer() + (Config.Rob.Hold or 3000)
            local ok = true
            while GetGameTimer() < t do
                Wait(100)
                if IsEntityDead(ped) or not IsPlayerFreeAiming(PlayerId()) or #(GetEntityCoords(ped) - GetEntityCoords(PlayerPedId())) > (Config.RobDist or 9.0) + 2.0 then ok = false break end
            end
            if ok then
                local r = lib.callback.await('gardenmem:rob', false, v.i)
                if r and not r.ok and r.msg then Mem.notify(r.msg, 'error') end
                if r and r.fight and Mem.ctrl(ped) then
                    Wait(1200)
                    TaskCombatPed(ped, PlayerPedId(), 0, 16)
                end
            end
        elseif act == 'talk' then
            face(ped)
            local r = lib.callback.await('gardenmem:do', false, v.i, 'talk')
            if r and r.ok then Mem.sub(r.line, r.who) end
            local info = lib.callback.await('gardenmem:info', false, v.i)
            if info then Mem.card(info, ped) end
        else
            face(ped)
            local r = lib.callback.await('gardenmem:do', false, v.i, act)
            if r and not r.ok and r.msg then Mem.notify(r.msg, 'error') end
            if r and r.ok then
                Mem.sub(r.line, r.who)
                if r.react == 'fight' and Mem.ctrl(ped) then
                    Mem.release(ped)
                    Wait(900)
                    TaskCombatPed(ped, PlayerPedId(), 0, 16)
                elseif r.react == 'flee' and Mem.ctrl(ped) then
                    Mem.release(ped)
                    TaskReactAndFleePed(ped, PlayerPedId())
                end
            end
        end
        Busy = false
    end)
end)

-- ficha na tela (sem tirar o controle): some sozinha ao se afastar
local CardPed
function Mem.card(info, ped)
    CardPed = ped
    Mem.nui('card', { info = info })
    CreateThread(function()
        local t = GetGameTimer() + 15000
        while CardPed == ped and GetGameTimer() < t do
            Wait(300)
            Mem.hold(ped, 1200)
            if not DoesEntityExist(ped) or #(GetEntityCoords(ped) - GetEntityCoords(PlayerPedId())) > 6.0 then break end
        end
        if CardPed == ped then CardPed = nil Mem.nui('card', { hide = true }) end
    end)
end

-- ---------------------------------------------------------------------------
-- vigia: o que VOCÊ fez com os NPCs por perto (ferir, amarrar, matar)
-- ---------------------------------------------------------------------------
local Dead, Hog = {}, {}
CreateThread(function()
    while true do
        Wait(250)
        if Mem.Ready then
            local me = PlayerPedId()
            local mc = GetEntityCoords(me)
            local mount = IsPedOnMount(me) and GetMount(me) or 0
            for ped, v in pairs(Mem.Near) do
                if DoesEntityExist(ped) and not v.sp then
                    if IsEntityDead(ped) then
                        if not Dead[ped] then
                            Dead[ped] = GetGameTimer()
                            local k = GetPedSourceOfDeath(ped)
                            if k == me or (mount ~= 0 and k == mount) then TriggerServerEvent('gardenmem:ev', v.i, 'kill') end
                        end
                    else
                        if HasEntityBeenDamagedByEntity(ped, me, true) then
                            ClearEntityLastDamageEntity(ped)
                            TriggerServerEvent('gardenmem:ev', v.i, 'hurt')
                        end
                        local hog = Citizen.InvokeNative(0x3AA24CCC0D451379, ped)       -- IS_PED_HOGTIED
                        if hog and not Hog[ped] then
                            Hog[ped] = true
                            if #(GetEntityCoords(ped) - mc) < 5.0 then TriggerServerEvent('gardenmem:ev', v.i, 'hogtie') end
                        elseif not hog then Hog[ped] = nil end
                    end
                end
            end
            local tn = GetGameTimer()
            for p, t in pairs(Dead) do if tn - t > 120000 or not DoesEntityExist(p) then Dead[p] = nil end end
            for p in pairs(Hog) do if not DoesEntityExist(p) then Hog[p] = nil end end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- caderno (/memoria)
-- ---------------------------------------------------------------------------
local function openPanel()
    if Mem.UI then return end
    local d = lib.callback.await('gardenmem:panel', false)
    if not d then return end
    Mem.UI = true
    SetNuiFocus(true, true)
    Mem.nui('open', { lang = Mem.Lang, data = d })
end
local function closePanel()
    Mem.UI = false
    SetNuiFocus(false, false)
    Mem.nui('close')
end
RegisterNUICallback('close', function(_, cb) cb(1) closePanel() end)
RegisterNUICallback('lang', function(d, cb)
    cb(1)
    if d and (d.lang == 'pt' or d.lang == 'en') then
        Mem.Lang = d.lang
        TriggerServerEvent('gardenmem:lang', Mem.Lang)
    end
end)
RegisterNUICallback('info', function(d, cb)
    local r = d and d.id and lib.callback.await('gardenmem:info', false, d.id)
    cb(r or {})
end)

RegisterCommand(Config.Commands.panel or 'memoria', function() CreateThread(openPanel) end, false)
RegisterCommand(Config.Commands.lang or 'memoria_idioma', function()
    Mem.Lang = Mem.Lang == 'pt' and 'en' or 'pt'
    TriggerServerEvent('gardenmem:lang', Mem.Lang)
    Mem.nui('init', { lang = Mem.Lang, gmin = Mem.GMin, cur = Config.Currency or '$' })
    Mem.notify(T('lang', Mem.Lang:upper()), 'success')
end, false)

exports('GetIdentity', function(ped) return Mem.bag(ped) end)
exports('OpenPanel', function() CreateThread(openPanel) end)

AddEventHandler('onResourceStop', function(r)
    if r ~= GetCurrentResourceName() then return end
    TriggerEvent('garden-ui:prompts', 'gardenmem', nil)
    TriggerEvent('garden-ui:prompts', 'gardenmem_nem', nil)
    if Mem.UI then SetNuiFocus(false, false) end
end)
