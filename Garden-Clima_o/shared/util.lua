-- ============================================================================
--  Garden Clima · contas de tempo (servidor e cliente usam as mesmas)
-- ============================================================================
GCLU = {}

function GCLU.L(o, lang)
    if type(o) ~= 'table' then return o end
    return o[lang or Config.Language] or o.pt or o.en or ''
end

function GCLU.clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
function GCLU.lerp(a, b, t) return a + (b - a) * t end
function GCLU.smooth(t) t = GCLU.clamp(t, 0.0, 1.0) return t * t * (3 - 2 * t) end

-- ---------------------------------------------------------------- horário real
function GCLU.utc(clk) return (clk and clk.utc) or Config.Time.UTCOffset or -3 end
function GCLU.brt(epoch, clk) return math.floor(epoch + GCLU.utc(clk) * 3600) end
function GCLU.slotLen() return math.max(1, Config.Plan.SlotMinutes or 15) * 60 end
function GCLU.slot(epoch, clk) return math.floor(GCLU.brt(epoch, clk) / GCLU.slotLen()) end
function GCLU.slotStart(slot, clk) return slot * GCLU.slotLen() - GCLU.utc(clk) * 3600 end
function GCLU.slotsPerDay() return math.floor(86400 / GCLU.slotLen()) end
-- dia real (Brasília) de um epoch: número do dia desde 1970
function GCLU.realDay(epoch, clk) return math.floor(GCLU.brt(epoch, clk) / 86400) end
-- hora/min reais de Brasília
function GCLU.realHM(epoch, clk)
    local s = GCLU.brt(epoch, clk) % 86400
    return math.floor(s / 3600), math.floor(s / 60) % 60, s % 60
end

-- ---------------------------------------------------------------- relógio do jogo
function GCLU.scale(clk)
    if clk.mode == 'real' then return 1 end
    if clk.mode == 'custom' then return math.max(0.01, tonumber(clk.scale) or 24) end
    return 24
end
-- segundos absolutos do jogo (dias * 86400 + segundos do dia)
function GCLU.gameAbs(epoch, clk)
    if clk.frozen then return math.floor(clk.fAbs or 0) end
    return math.floor(GCLU.brt(epoch, clk) * GCLU.scale(clk) + (clk.off or 0))
end
function GCLU.gameSec(epoch, clk) return GCLU.gameAbs(epoch, clk) % 86400 end
function GCLU.gameHMS(epoch, clk)
    local s = GCLU.gameSec(epoch, clk)
    return math.floor(s / 3600), math.floor(s / 60) % 60, s % 60
end
function GCLU.gameDayIdx(epoch, clk) return math.floor(GCLU.gameAbs(epoch, clk) / 86400) end

-- ---------------------------------------------------------------- calendário
local DIM = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
local function leap(y) return (y % 4 == 0 and y % 100 ~= 0) or y % 400 == 0 end
function GCLU.dim(y, m) if m == 2 and leap(y) then return 29 end return DIM[m] end
function GCLU.dateAdd(y, m, d, n)
    n = math.floor(n or 0)
    while n > 0 do
        local left = GCLU.dim(y, m) - d
        if n <= left then d = d + n n = 0
        else n = n - left - 1 d = 1 m = m + 1 if m > 12 then m = 1 y = y + 1 end end
    end
    while n < 0 do
        if -n < d then d = d + n n = 0
        else n = n + d m = m - 1 if m < 1 then m = 12 y = y - 1 end d = GCLU.dim(y, m) end
    end
    return y, m, d
end
-- 0 = domingo
function GCLU.dow(y, m, d)
    local t = { 0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4 }
    if m < 3 then y = y - 1 end
    return (y + math.floor(y / 4) - math.floor(y / 100) + math.floor(y / 400) + t[m] + d) % 7
end
function GCLU.gameDate(epoch, clk)
    local c = clk.cal or {}
    local y, m, d = GCLU.dateAdd(c.y or 1899, c.m or 6, c.d or 1, GCLU.gameDayIdx(epoch, clk) - (c.idx0 or 0))
    return y, m, d
end
-- fase da lua 0..7 (0 nova, 4 cheia) pelo dia do jogo
function GCLU.moon(dayIdx)
    local p = ((dayIdx or 0) % 29.53) / 29.53
    return math.floor(p * 8 + 0.5) % 8, p
end

GCLU.Months = {
    pt = { 'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro' },
    en = { 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December' },
}
GCLU.Days = {
    pt = { 'Domingo', 'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado' },
    en = { 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday' },
}

-- período (madrugada/manhã/tarde/noite) de uma hora do jogo
function GCLU.period(h)
    local idx = 1
    for i, p in ipairs(GCL_Periods) do if h >= p.from then idx = i end end
    return idx
end

-- clima do jogo → clima da região (neve nas montanhas, areia no deserto)
function GCLU.region(w, x, y)
    for _, r in ipairs(Config.Regions or {}) do
        local b = r.box or {}
        if (not b.xMin or x >= b.xMin) and (not b.xMax or x <= b.xMax) and (not b.yMin or y >= b.yMin) and (not b.yMax or y <= b.yMax) then
            return (r.map and r.map[w]) or w, r.name
        end
    end
    return w, nil
end

-- sorteio determinístico (mesma semente = mesmo resultado em todo lugar)
function GCLU.rand(seed)
    local x = math.floor(seed) % 2147483647
    x = (x * 48271) % 2147483647
    x = (x * 48271) % 2147483647
    return x / 2147483647
end
