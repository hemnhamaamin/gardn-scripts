-- ============================================================================
--  Garden Clima · cliente (aplica a hora e o clima do servidor no jogo)
--  Também guarda as funções "locais" usadas pela ponte weathersync
--  (cena da criação de personagem, Tester Panel etc.).
-- ============================================================================
GCL = GCL or {}

local N = {
    SetCurrWeatherState = 0xFA3E3CA8A1DE6D5D,
    SetWeatherType      = 0x59174F1AFE095B5A,
    ClearOverride       = 0x80A398F16FFE3CC3,
    ClearPersist        = 0xD85DFE5C131E4AE9,
    SetRain             = 0x193DFC0526830FD6,
    SnowCoverage        = 0xF02A9C330BBFC5C7,
    SnowLevel           = 0xF6BEE7E80EC5CA40,
    WindSpeed           = 0xD00C2D82DC04A99F,
    WindDir             = 0xB56C4F5F57A45600,
    ClockOverride       = 0x669E223E64B1903C,
    ClockClear          = 0xD972DF67326F966E,
    ClockDate           = 0x02AD3092562941E2,
    Lightning           = 0x369DB5B2510FA080,
    LightningAt         = 0x67943537D179597C,
    FxPlay              = 0x4102732DF6B4005F,
    FxStop              = 0xB4FD7446BAB2F394,
}
local function inv(h, ...) local ok, r = pcall(Citizen.InvokeNative, h, ...) return ok, r end

-- ---------------------------------------------------------------------------
-- hora do servidor
-- ---------------------------------------------------------------------------
local srvBase, srvAt = 0, 0
local function syncSrv(clk) if clk and clk.srv then srvBase, srvAt = clk.srv, GetGameTimer() end end
function GCL.nowEpoch() if srvBase == 0 then return 0 end return srvBase + (GetGameTimer() - srvAt) / 1000.0 end
AddStateBagChangeHandler('gclimaClock', 'global', function(_, _, v) syncSrv(v) end)
CreateThread(function() Wait(500) syncSrv(GlobalState.gclimaClock) end)

-- ---------------------------------------------------------------------------
-- estado local (ponte weathersync)
-- ---------------------------------------------------------------------------
local sync = true
local localTime, localWeather = nil, nil
local preview, previewUntil = nil, 0
local applied = {}
-- refaz tudo, mas lembra o filtro/efeito/chuva que estão ligados para conseguir desligar depois
local function forceReapply() applied = { tc = applied.tc, fx = applied.fx, rain = applied.rain, init = applied.init } end

function GCL.syncEnabled() return sync end

local function setWeatherNow(w, trans)
    local h = GetHashKey(w)
    inv(N.SetWeatherType, h, true, false, true, (trans or 1.0) + 0.0, false)
    inv(N.SetCurrWeatherState, h, h, 0.0, true)
end

function GCL.setSyncEnabled(on)
    on = on and true or false
    if sync == on then return end
    sync = on
    if on then localTime, localWeather = nil, nil forceReapply() end
end
function GCL.toggleSync() GCL.setSyncEnabled(not sync) end
function GCL.setMyTime(h, m, s, t)
    GCL.setSyncEnabled(false)
    localTime = { math.floor(tonumber(h) or 12), math.floor(tonumber(m) or 0), math.floor(tonumber(s) or 0) }
    inv(N.ClockOverride, localTime[1], localTime[2], localTime[3], math.floor(tonumber(t) or 0), true)
end
function GCL.setMyWeather(w, t, snow)
    GCL.setSyncEnabled(false)
    localWeather = { w = tostring(w or 'sunny'):lower(), snow = snow }
    setWeatherNow(localWeather.w, tonumber(t) or 1.0)
    inv(N.SnowCoverage, snow and 3 or 0)
end
function GCL.isSnowOnGround() return (applied.snow or 0) > 0 end

exports('setSyncEnabled', GCL.setSyncEnabled)
exports('toggleSync', GCL.toggleSync)
exports('setMyTime', GCL.setMyTime)
exports('setMyWeather', GCL.setMyWeather)
exports('isSnowOnGround', GCL.isSnowOnGround)
exports('getState', function() return GlobalState.gclima end)
exports('isLocal', function() return not sync end)

-- prévia só para quem está no painel
local function rOfDef(d)
    return { a = d.a, b = d.b or d.a, p = tonumber(d.mix) or 0, rain = d.rain, snow = d.snow, wind = d.wind, tc = d.tc ~= '' and d.tc or nil, tcs = tonumber(d.tcs) or 1, fx = d.fx ~= '' and d.fx or nil, bolt = tonumber(d.bolt) or 0, temp = tonumber(d.temp) or 0 }
end
RegisterNetEvent('gcl:preview', function(def, secs)
    if type(def) ~= 'table' or not def.a then return end
    preview = rOfDef(def)
    previewUntil = GetGameTimer() + (tonumber(secs) or 30) * 1000
    forceReapply()
end)
function GCL.stopPreview() preview = nil previewUntil = 0 forceReapply() end

-- ---------------------------------------------------------------------------
-- relógio
-- ---------------------------------------------------------------------------
CreateThread(function()
    local dateAt = 0
    while true do
        local ms = Config.Advanced.ClockMs or 500
        if not sync then
            if localTime then inv(N.ClockOverride, localTime[1], localTime[2], localTime[3], 0, true) end
        else
            local clk = GlobalState.gclimaClock
            local now = GCL.nowEpoch()
            if clk and now > 0 then
                local h, m, s = GCLU.gameHMS(now, clk)
                inv(N.ClockOverride, h, m, s, clk.frozen and 0 or ms, true)
                if Config.Time.SetDate and GetGameTimer() > dateAt then
                    dateAt = GetGameTimer() + 30000
                    local y, mo, d = GCLU.gameDate(now, clk)
                    inv(N.ClockDate, d, mo - 1, y)
                end
            end
        end
        Wait(ms)
    end
end)

-- ---------------------------------------------------------------------------
-- clima
-- ---------------------------------------------------------------------------
local SNOWY = { snow = 3, blizzard = 3, whiteout = 3, groundblizzard = 2, snowlight = 1 }
-- hash → nome (para ler o clima que o jogo está mostrando de verdade)
local U32 = function(h) h = math.floor(tonumber(h) or 0) if h < 0 then h = h + 4294967296 end return h end
local BYHASH = {}
for _, n in ipairs(GCL_Natives) do BYHASH[U32(GetHashKey(n.id))] = n.id BYHASH[U32(GetHashKey(n.id:upper()))] = n.id end
function GCL.gameWeather()
    local ok, h1, h2, pc = pcall(Citizen.InvokeNative, 0x0AC679B2342F14F2, Citizen.PointerValueInt(), Citizen.PointerValueInt(), Citizen.PointerValueFloat())
    if not ok then return nil end
    local a, b = BYHASH[U32(h1)], BYHASH[U32(h2)]
    pc = tonumber(pc) or 0.0
    return { a = a or tostring(h1), b = b or tostring(h2), p = math.floor(pc * 100 + 0.5) / 100, dom = (pc < 0.5 and a or b) or a }
end
exports('getGameWeather', function() return GCL.gameWeather() end)

local lastSet = 0
local function apply(st)
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local a = GCLU.region(st.a or 'sunny', c.x, c.y)
    local b = GCLU.region(st.b or st.a or 'sunny', c.x, c.y)
    local p = GCLU.clamp(tonumber(st.p) or 0.0, 0.0, 1.0)
    local dom = p < 0.5 and a or b

    if not applied.init then
        applied.init = true
        inv(N.ClearOverride) inv(N.ClearPersist)
    end
    -- 1) clima dominante com persistência (o jogo para de trocar sozinho)
    if applied.dom ~= dom then
        setWeatherNow(dom, applied.dom and 8.0 or 0.5)
        applied.dom = dom
        lastSet = GetGameTimer()
    end
    -- 2) mistura dos dois climas
    if Config.Advanced.ApplyMode ~= 'simple' and a ~= b and p > 0.03 and p < 0.97 and GetGameTimer() - lastSet > 9000 then
        inv(N.SetCurrWeatherState, GetHashKey(a), GetHashKey(b), p + 0.0, true)
    end
    -- 3) confere o que o jogo está mostrando; se outro script mudou, corrige
    if GetGameTimer() - lastSet > 10000 then
        local g = GCL.gameWeather()
        local want = (a == b or p <= 0.03 or p >= 0.97 or Config.Advanced.ApplyMode == 'simple') and dom or nil
        if g and want and g.dom ~= want then
            if Config.Advanced.Debug then print(('[Garden-Clima] jogo mostrava %s, corrigindo para %s'):format(tostring(g.dom), want)) end
            setWeatherNow(want, 2.0)
            lastSet = GetGameTimer()
        elseif g and not want and g.a ~= a and g.a ~= b and g.b ~= a and g.b ~= b then
            setWeatherNow(dom, 2.0)
            lastSet = GetGameTimer()
        end
    end

    -- chuva
    if st.rain ~= nil then inv(N.SetRain, (tonumber(st.rain) or 0) + 0.0) applied.rain = true
    elseif applied.rain then inv(N.SetRain, -1.0) applied.rain = nil end

    -- neve no chão
    local snow = st.snow
    if snow == nil then snow = math.max(SNOWY[a] and p < 0.6 and SNOWY[a] or 0, SNOWY[b] and p > 0.4 and SNOWY[b] or 0) end
    if applied.snow ~= snow then inv(N.SnowCoverage, math.floor(snow)) applied.snow = snow end

    -- vento
    if st.wind then
        inv(N.WindSpeed, (tonumber(st.wind) or 0) + 0.0)
        inv(N.WindDir, (tonumber(st.wdir) or 0) + 0.0)
    end

    -- filtro de cor (timecycle)
    local tc = (st.tc and st.tc ~= '' and (tonumber(st.tcs) or 0) > 0.01) and st.tc or nil
    if tc then
        if applied.tc ~= tc then
            if applied.tc then ClearTimecycleModifier() end
            SetTimecycleModifier(tc)
            applied.tc = tc
        end
        SetTimecycleModifierStrength((tonumber(st.tcs) or 1.0) + 0.0)
    elseif applied.tc then
        ClearTimecycleModifier()
        SetTimecycleModifierStrength(0.0)
        applied.tc = nil
    end

    -- efeito de tela
    local fx = (st.fx and st.fx ~= '') and st.fx or nil
    if fx ~= applied.fx then
        if applied.fx then inv(N.FxStop, applied.fx) end
        if fx then inv(N.FxPlay, fx) end
        applied.fx = fx
    end
end
function GCL.current() if preview and GetGameTimer() < previewUntil then return preview end return GlobalState.gclima end

CreateThread(function()
    while true do
        if preview and GetGameTimer() >= previewUntil then GCL.stopPreview() end
        if sync then
            local st = GCL.current()
            if st and st.a then local ok, err = pcall(apply, st) if not ok and Config.Advanced.Debug then print('[Garden-Clima] ' .. tostring(err)) end end
        elseif localWeather then
            local h = GetHashKey(localWeather.w)
            inv(N.SetCurrWeatherState, h, h, 0.0, true)
        end
        Wait(1000)
    end
end)
AddStateBagChangeHandler('gclima', 'global', function()
    -- muda na hora quando o admin aplica algo (sem esperar o próximo segundo)
    if sync then local st = GCL.current() if st and st.a then pcall(apply, st) end end
end)

-- ---------------------------------------------------------------------------
-- raios
-- ---------------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(1000)
        local st = GCL.current()
        if Config.Lightning.Enabled and sync and st and (st.bolt or 0) > 0.05 then
            if math.random() < (st.bolt / 60.0) then
                local c = GetEntityCoords(PlayerPedId())
                local ang = math.random() * math.pi * 2
                local dist = Config.Lightning.MinDist + math.random() * (Config.Lightning.MaxDist - Config.Lightning.MinDist)
                local ok = inv(N.LightningAt, c.x + math.cos(ang) * dist, c.y + math.sin(ang) * dist, c.z + 60.0, 1.0)
                if not ok then inv(N.Lightning) end
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- efeitos no corpo (sede/fome) quando está ao ar livre
-- ---------------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(60000)
        local st = GlobalState.gclima
        if Config.Effects.Enabled and sync and st and LocalPlayer.state.isLoggedIn ~= false then
            local ped = PlayerPedId()
            local outside = GetInteriorFromEntity(ped) == 0
            if (outside or not Config.Effects.OnlyOutside) and not IsEntityDead(ped) then TriggerServerEvent('gcl:effect') end
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if applied.tc then ClearTimecycleModifier() end
    if applied.fx then inv(N.FxStop, applied.fx) end
    if applied.rain then inv(N.SetRain, -1.0) end
    inv(N.ClockClear)
end)
