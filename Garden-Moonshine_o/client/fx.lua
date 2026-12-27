-- ============================================================================
--  Garden Moonshine · partículas do alambique, música do bar e beber moonshine
-- ============================================================================
GMC = GMC or {}

local function loadPtfx(dict)
    local h = joaat(dict)
    if not Citizen.InvokeNative(0x65BB72F29138F5D6, h) then          -- HAS_NAMED_PTFX_ASSET_LOADED
        Citizen.InvokeNative(0xF2B2353BBC0D4E8F, h)                    -- REQUEST_NAMED_PTFX_ASSET
        local t = GetGameTimer() + 3000
        while not Citizen.InvokeNative(0x65BB72F29138F5D6, h) and GetGameTimer() < t do Wait(10) end
    end
    Citizen.InvokeNative(0xA10DB07FC234DD12, dict)                     -- USE_PARTICLE_FX_ASSET
end

local function posFor(pt, off)
    off = off or { 0, 0, 0 }
    local ent = GMC.propOf and GMC.propOf(pt.id)
    if ent then return GetOffsetFromEntityInWorldCoords(ent, off[1] + 0.0, off[2] + 0.0, off[3] + 0.0) end
    local h = math.rad(pt.h or 0.0)
    return vector3(pt.x + off[1] * math.cos(h) - off[2] * math.sin(h), pt.y + off[1] * math.sin(h) + off[2] * math.cos(h), pt.z - 1.0 + off[3])
end

local function startFx(def, pt, looped)
    local ok, h = pcall(function()
        loadPtfx(def.dict)
        local p = posFor(pt, def.off)
        if looped then
            return Citizen.InvokeNative(0xBA32867E86125D3A, def.name, p.x, p.y, p.z, 0.0, 0.0, 0.0, (def.scale or 1.0) + 0.0, false, false, false, false, Citizen.ResultAsInteger())
        end
        return Citizen.InvokeNative(0x2E80BF72EF7C87AC, def.name, p.x, p.y, p.z, 0.0, 0.0, 0.0, (def.scale or 1.0) + 0.0, false, false, false)
    end)
    return ok and h or nil
end
local function stopFx(h) if h and h ~= 0 then pcall(function() Citizen.InvokeNative(0x22970F3A088B133B, h, false) end) end end

-- efeito rápido (vapor do barril, etc.)
function GMC.fxOnce(kind, pt)
    local def = Config.Fx[kind]
    if not def or not def.dict or not pt then return end
    local h = startFx(def, pt, true)
    if h then SetTimeout(4000, function() stopFx(h) end) end
end

-- alambique trabalhando: fogo, fumaça e vapor enquanto houver lote rodando
CreateThread(function()
    local active = {}   -- [pointId] = { handles }
    while true do
        Wait(1000)
        local pos = GetEntityCoords(PlayerPedId())
        for _, pt in pairs(GMC.Points) do
            if pt.type == 'still' then
                local sh = GMC.Shacks[pt.shack]
                local on = sh and sh.running and #(pos - vector3(pt.x, pt.y, pt.z)) < 35.0
                if on and not active[pt.id] then
                    local hs = {}
                    for _, def in ipairs(Config.Fx.still or {}) do
                        local h = startFx(def, pt, true)
                        if h then hs[#hs + 1] = h end
                    end
                    active[pt.id] = hs
                elseif not on and active[pt.id] then
                    for _, h in ipairs(active[pt.id]) do stopFx(h) end
                    active[pt.id] = nil
                end
            end
        end
        for id, hs in pairs(active) do
            if not GMC.Points[id] then for _, h in ipairs(hs) do stopFx(h) end active[id] = nil end
        end
    end
end)

-- música do bar (xsound) quando a banda está tocando
CreateThread(function()
    if (Config.Bar.Music or '') == '' then return end
    local playing = nil
    while true do
        Wait(2000)
        if GetResourceState('xsound') == 'started' then
            local pos = GetEntityCoords(PlayerPedId())
            local want = nil
            for _, pt in pairs(GMC.Points) do
                if pt.type == 'bar' then
                    local sh = GMC.Shacks[pt.shack]
                    if sh and sh.barOpen and (sh.upgrades or {}).band and #(pos - vector3(pt.x, pt.y, pt.z)) < 40.0 then want = pt end
                end
            end
            if want and playing ~= want.id then
                if playing then pcall(function() exports.xsound:Destroy('gms_bar') end) end
                pcall(function() exports.xsound:PlayUrlPos('gms_bar', Config.Bar.Music, Config.Bar.MusicVolume, vector3(want.x, want.y, want.z), true) end)
                pcall(function() exports.xsound:Distance('gms_bar', 30) end)
                playing = want.id
            elseif not want and playing then
                pcall(function() exports.xsound:Destroy('gms_bar') end)
                playing = nil
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- beber moonshine
-- ---------------------------------------------------------------------------
local SET_CORE = 0xC6258F41D86676E0
local GET_CORE = 0x36731AC041289BB1
local function core(ped, idx, add)
    local cur = Citizen.InvokeNative(GET_CORE, ped, idx, Citizen.ResultAsInteger()) or 0
    Citizen.InvokeNative(SET_CORE, ped, idx, math.min(100, math.floor(cur + add)))
end

local drunk, fxOn = 0.0, false
local function setDrunkVisual()
    local ped = PlayerPedId()
    pcall(function() Citizen.InvokeNative(0x406CCF555B04FAD3, ped, drunk > 0.15, drunk + 0.0) end) -- _SET_PED_DRUNKENNESS
    local want = drunk > 0.3
    if want and not fxOn and (Config.Drink.ScreenFx or '') ~= '' then
        AnimpostfxPlay(Config.Drink.ScreenFx)
        fxOn = true
    elseif not want and fxOn then
        AnimpostfxStop(Config.Drink.ScreenFx)
        fxOn = false
    end
end

RegisterNetEvent('gms:drink', function(recipe, q, shots)
    shots = math.max(1, tonumber(shots) or 1)
    q = math.max(1, math.min(3, tonumber(q) or 1))
    local ped = PlayerPedId()
    local a = Config.Drink.Anim
    if a and a.scenario then
        TaskStartScenarioInPlace(ped, joaat(a.scenario), a.ms or 4000, true, false, false, false)
        Wait(a.ms or 4000)
        ClearPedTasks(ped)
    end
    core(ped, 0, (Config.Drink.Health[q] or 10) * math.min(shots, 2))
    core(ped, 1, (Config.Drink.Stamina[q] or 15) * math.min(shots, 2))
    drunk = math.min(1.2, drunk + Config.Drink.DrunkEach * shots * (0.85 + 0.15 * q))
    setDrunkVisual()
    if drunk >= Config.Drink.PassOut then
        GMC.notify(GMC.T('passout'), 'error')
        DoScreenFadeOut(1500)
        Wait(1600)
        SetPedToRagdoll(ped, 9000, 9000, 0, false, false, false)
        Wait(4000)
        DoScreenFadeIn(2500)
        drunk = 0.45
        setDrunkVisual()
    elseif drunk > 0.3 then
        GMC.notify(GMC.T('drunk'), 'info')
    end
end)

CreateThread(function()
    while true do
        Wait(10000)
        if drunk > 0 then
            drunk = math.max(0, drunk - Config.Drink.DrunkDecay)
            setDrunkVisual()
        end
    end
end)
