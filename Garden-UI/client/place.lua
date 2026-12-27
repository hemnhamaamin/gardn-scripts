-- ============================================================================
--  Garden-UI · modo de colocar PADRÃO (objetos, NPCs ou pontos) para todos os scripts Garden
--
--  COMO USAR (no fxmanifest do seu recurso): client_scripts { '@Garden-UI/client/place.lua', ... }
--  e chame a função global (roda no SEU recurso, então pode esperar sem erro):
--  local r = GardenPlace({
--      title   = 'Colocar chaveiro',        -- texto do painel
--      models  = { 'p_chair01x' },          -- lista de modelos (G troca). Vazio = só marca o ponto
--      ped     = false,                     -- true = os modelos são NPCs
--      dist    = 25.0,                      -- alcance da mira
--      heading = nil,                       -- giro inicial (padrão: para onde o jogador olha)
--      offsetZ = 0.0,                       -- altura inicial
--      model   = nil,                       -- modelo inicial (se estiver na lista)
--      keys    = { { key = 'G', label = 'Remover', control = 0x760A9C6F, id = 'remove' } }, -- teclas extras
--  })
--  -> nil (cancelou)  |  { x, y, z, h, model }  |  { action = 'remove', x, y, z, h, model } (tecla extra)
--  BLOQUEIA: chame dentro de uma thread. Clique coloca, botão direito / X cancela,
--  roda (ou ← →) gira sem abrir a roda de armas, ↑ ↓ sobe e desce, Ctrl = ajuste fino,
--  dá para andar e correr enquanto mira.
-- ============================================================================
local K = {
    click = 0x07CE1E61, aim = 0xF84FA74F, x = 0x8CC9CD42, back = 0x156F7119,
    wheelUp = 0xCC1075A7, wheelDown = 0xFD0F0C2C, left = 0xA65EBAB4, right = 0xDEB34313,
    up = 0x6319DB71, down = 0x05CA7C52, fine = 0xDB096B85, cycle = 0x760A9C6F,
}
-- tudo que pode disparar arma, roda de armas, agarrar/estrangular NPC ou trocar de arma
local BLOCK = { 0x07CE1E61, 0xF84FA74F, 0xAC4BD4F1, 0xCC1075A7, 0xFD0F0C2C, 0xB2F377E8, 0x0283C582, 0xCEFD9220,
    0xDB096B85, 0x8CC9CD42, 0x156F7119, 0x760A9C6F, 0xA65EBAB4, 0xDEB34313, 0x6319DB71, 0x05CA7C52, 0xC1989F95,
    0x1F6D95E5, 0x4CC0E2FE, 0xE30CD707, 0x7DA48D2A, 0x9CC7A1A4, 0xADEAF48C, 0xF1301666, 0x2EAB0795, 0x0522B243,
    0x73846677, 0xE6F612E4, 0x1CE6D9EB, 0x4F49CC4C, 0x8F9F9E58, 0xAB62E997, 0xA1FDE2A6, 0xB03A913B, 0x42385422,
    0xD8F73058, 0x8AAA0AD4, 0x3B24C470, 0x2CD5343E, 0x50BBB7D5, 0x2EB75F75, 0xF8982F00 }
local busy = false

local function lang()
    local c = rawget(_G, 'Config')
    local l = c and (c.Language or c.Lang or c.Locale)
    if type(l) ~= 'string' then l = GetConvar('garden_lang', 'pt') end
    return l
end
local function T(pt, en) return (lang() == 'en') and en or pt end

local function camDir()
    local r = GetGameplayCamRot(2)
    local rx, rz = math.rad(r.x), math.rad(r.z)
    local c = math.abs(math.cos(rx))
    return vector3(-math.sin(rz) * c, math.cos(rz) * c, math.sin(rx))
end
local function ray(dist, ignore)
    local o = GetGameplayCamCoord()
    local e = o + camDir() * (dist or 25.0)
    local h = StartShapeTestLosProbe(o.x, o.y, o.z, e.x, e.y, e.z, 1 | 16, ignore or 0, 7)
    local st, hit, pos
    repeat st, hit, pos = GetShapeTestResult(h) if st == 1 then Wait(0) end until st ~= 1
    if hit == 1 or hit == true then return pos end
    return nil
end
local function loadModel(m)
    local h = type(m) == 'number' and m or joaat(m)
    if not IsModelValid(h) then return nil end
    RequestModel(h, false)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(h) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(h) and h or nil
end
local function del(e)
    if e and DoesEntityExist(e) then
        SetEntityAsMissionEntity(e, true, true)
        if IsEntityAPed(e) then DeletePed(e) else DeleteObject(e) end
    end
end

function GardenPlace(o)
    if busy then return nil end
    busy = true
    LocalPlayer.state:set('gardenPlacing', true, false)
    o = type(o) == 'table' and o or {}
    local me = PlayerPedId()
    local models = o.models or {}
    local mi = 1
    if o.model then for i, m in ipairs(models) do if m == o.model then mi = i end end end
    local heading = o.heading or GetEntityHeading(me)
    local dz = o.offsetZ or 0.0
    local ghost, gm
    local function setGhost()
        del(ghost) ghost, gm = nil, models[mi]
        if not gm or gm == '' then return end
        local h = loadModel(gm) if not h then return end
        local c = GetEntityCoords(me)
        if o.ped then
            ghost = CreatePed(h, c.x, c.y, c.z - 30.0, heading, false, false, false, false)
            Citizen.InvokeNative(0x283978A15512B2FE, ghost, true)
            SetEntityInvincible(ghost, true)
            SetBlockingOfNonTemporaryEvents(ghost, true)
        else
            ghost = CreateObject(h, c.x, c.y, c.z - 30.0, false, false, false, false, false)
        end
        SetEntityAlpha(ghost, 170, false)
        SetEntityCollision(ghost, false, false)
        FreezeEntityPosition(ghost, true)
        SetModelAsNoLongerNeeded(h)
    end
    setGhost()
    local keys = { { key = T('Clique', 'Click'), label = T('colocar', 'place') }, { key = T('Roda', 'Wheel'), label = T('girar', 'rotate') },
        { key = '↑ ↓', label = T('subir / descer', 'up / down') }, { key = 'Ctrl', label = T('ajuste fino', 'fine') } }
    if #models > 1 then keys[#keys + 1] = { key = 'G', label = T('trocar modelo', 'next model') } end
    for _, k in ipairs(o.keys or {}) do keys[#keys + 1] = { key = k.key, label = k.label } end
    keys[#keys + 1] = { key = T('Botão direito', 'Right click'), label = T('cancelar', 'cancel') }
    local result, last = nil, ''
    while true do
        Wait(0)
        for i = 1, #BLOCK do DisableControlAction(0, BLOCK[i], true) end
        DisablePlayerFiring(me, true)
        local fine = IsDisabledControlPressed(0, K.fine)
        local rs, hs = fine and 1.0 or 10.0, fine and 0.01 or 0.1
        if IsDisabledControlJustPressed(0, K.wheelUp) or IsDisabledControlJustPressed(0, K.left) then heading = heading + rs end
        if IsDisabledControlJustPressed(0, K.wheelDown) or IsDisabledControlJustPressed(0, K.right) then heading = heading - rs end
        if IsDisabledControlPressed(0, K.up) then dz = dz + hs * (fine and 1 or 0.3) end
        if IsDisabledControlPressed(0, K.down) then dz = dz - hs * (fine and 1 or 0.3) end
        if #models > 1 and IsDisabledControlJustPressed(0, K.cycle) then mi = mi % #models + 1 setGhost() end
        local pos = ray(o.dist or 25.0, me)
        -- dentro de interiores a mira às vezes não acha o chão: tenta tudo e, se não, marca na frente do jogador
        if not pos then
            local oc = GetGameplayCamCoord()
            local e = oc + camDir() * (o.dist or 25.0)
            local h2 = StartShapeTestLosProbe(oc.x, oc.y, oc.z, e.x, e.y, e.z, 511, me, 7)
            local st, hit, hp
            repeat st, hit, hp = GetShapeTestResult(h2) if st == 1 then Wait(0) end until st ~= 1
            if (hit == 1 or hit == true) and (not ghost or GetEntityCoords(ghost) ~= hp) then pos = hp end
        end
        if not pos then
            local f = GetOffsetFromEntityInWorldCoords(me, 0.0, 1.5, 0.0)
            pos = vector3(f.x, f.y, GetEntityCoords(me).z - 0.98)
        end
        local p = pos and vector3(pos.x, pos.y, pos.z + dz)
        if p then
            if ghost then
                SetEntityCoordsNoOffset(ghost, p.x, p.y, p.z + (o.ped and 1.0 or 0.0), false, false, false)
                SetEntityHeading(ghost, heading)
            else
                Citizen.InvokeNative(0x2A32FAA57B937173, 0x94FDAE17, p.x, p.y, p.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.6, 0.6, 1.2, 241, 240, 235, 150, false, false, 2, false, nil, nil, false)
            end
        end
        local info = ('%s · %d°%s'):format(o.title or T('Colocar', 'Place'), math.floor(heading % 360), dz ~= 0 and (' · %+.2fm'):format(dz) or '')
        if info ~= last then
            last = info
            TriggerEvent('garden-ui:prompts', 'garden-place', { title = info, items = keys })
        end
        local function pack(extra)
            local r = { x = p.x, y = p.y, z = p.z, h = heading % 360.0, model = gm or '' }
            if extra then r.action = extra end
            return r
        end
        if p and IsDisabledControlJustPressed(0, K.click) then result = pack() break end
        local stop = false
        for _, k in ipairs(o.keys or {}) do
            if k.control and IsDisabledControlJustPressed(0, k.control) then
                result = p and pack(k.id or k.key) or { action = k.id or k.key } stop = true break
            end
        end
        if stop then break end
        if IsDisabledControlJustPressed(0, K.aim) or IsDisabledControlJustPressed(0, K.x) or IsDisabledControlJustPressed(0, K.back) then break end
    end
    TriggerEvent('garden-ui:prompts', 'garden-place', nil)
    del(ghost)
    busy = false
    LocalPlayer.state:set('gardenPlacing', false, false)
    return result
end
-- export só existe no próprio Garden-UI (para quem não quer incluir o arquivo; aí chame de uma thread do Garden-UI)
if GetCurrentResourceName() == 'Garden-UI' then
    exports('place', GardenPlace)
    exports('placing', function() return busy end)
end
function GardenPlacing() return busy end
