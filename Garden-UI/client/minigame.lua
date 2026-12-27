-- ============================================================================
--  Garden-UI · minijogos minimalistas / minimalist minigames  (28/11)
--
--  local ok = exports['Garden-UI']:minigame('keys',   { count = 4, time = 15, minMs = 3000, label = 'Vasculhando' })
--  local ok = exports['Garden-UI']:minigame('timing', { hits = 3, misses = 2, time = 15, label = 'Cavando' })
--  local ok = exports['Garden-UI']:minigame('mash',   { time = 12, label = 'Esfregando' })
--  local ok = exports['Garden-UI']:minigame('timing', { skin = 'vine', hits = 3, label = 'Colhendo' })   -- tesoura cortando a vinha
--  strict = true → pode perder (tempo/erros). Sem strict (padrão, empregos legais) → só recomeça, nunca pune.
--  exports['Garden-UI']:minigameCancel()   ·   exports['Garden-UI']:minigameActive()
--
--  Devolve dois valores: ok, perfeito. perfeito = terminou sem nenhum erro nem recomeço (para dar um bônus).
--  Chame de dentro de uma thread (a função espera o jogo acabar e devolve true/false).
--  Enquanto o minijogo está na tela, as letras NÃO mexem o boneco nem abrem nada: todos os
--  controles do jogo ficam desligados (menos a voz e a câmera) e as teclas são lidas direto
--  do teclado. Não usa foco de tela (sem cursor, sem travar outros painéis).
-- ============================================================================
local C = Config.Minigame or {}
local TALK = 0x4BC9DABB
local LOOK = { 0xA987235F, 0xD2047988 }
local hasRaw = type(IsRawKeyDown) == 'function'

-- letras usadas nas sequências: nenhuma delas é atalho de painel, chat ou voz
local POOL = C.Keys or { 'W', 'A', 'S', 'D', 'Q', 'E', 'R', 'F', 'C', 'V' }
-- se o RedM não tiver leitura direta de tecla: os mesmos botões pelos controles do jogo
local CTRL = { W = 0x8FD015D8, A = 0x7065027D, S = 0xD27782E3, D = 0xB4E465B4, E = 0xCEFD9220, Q = 0xDE794E3E, R = 0xE30CD707,
               F = 0xB2F377E8, C = 0x9959A6F0, V = 0x7F8D09B8, SPACE = 0xD9D0E1C0 }
local function vk(k) return k == 'SPACE' and 0x20 or string.byte(k) end

local active = nil
local function finish(ok, perfect)
    local a = active
    if not a then return end
    active = nil
    LocalPlayer.state:set('gardenNoHotbar', false, false)   -- 04/12: atalhos 1-5 voltam
    SendNUIMessage({ action = 'mg', data = { op = 'stop' } })
    a.p:resolve({ ok and true or false, (ok and perfect) and true or false })
end
RegisterNUICallback('mgDone', function(d, cb) cb(1) finish(d and d.ok, d and d.perfect) end)

local function minigame(kind, o)
    if active or C.Enabled == false then return C.Enabled == false end   -- desligado no config = passa direto
    o = type(o) == 'table' and o or {}
    kind = (kind == 'timing' or kind == 'mash') and kind or 'keys'
    local time = math.max(3, tonumber(o.time) or 15)
    -- strict = true: errou demais ou acabou o tempo, perde (crimes, vasculhar). Sem strict (empregos legais): só recomeça,
    --   quantas vezes precisar, sem perder nada. BACKSPACE sai do minijogo quando quiser.
    local strict = o.strict and true or false
    local pt = (Config.Language or 'pt') ~= 'en'
    local d = { op = 'start', lang = pt and 'pt' or 'en', kind = kind, time = time, minMs = tonumber(o.minMs) or 0, label = o.label or '', strict = strict, skin = o.skin, icon = o.icon,
                hint = o.hint or (not strict and (pt and 'Errou? Recomeça sem perder nada · BACKSPACE sai' or 'Missed? It just restarts · BACKSPACE quits') or nil),
                corner = o.corner == nil and (C.Corner and true or false) or (o.corner and true or false) }
    local watch = {}
    if kind == 'keys' then
        local n = math.max(2, math.min(8, tonumber(o.count) or 4))
        local seq, last = {}, nil
        for i = 1, n do
            local k
            repeat k = POOL[math.random(#POOL)] until k ~= last
            seq[i] = k last = k
        end
        d.keys = o.keys or seq
        -- 04/12: sequência própria (ex.: código de números do Garden-Bueiros) → vigia essas teclas também
        local seen = {}
        for _, k in ipairs(POOL) do if not seen[k] then seen[k] = true watch[#watch + 1] = k end end
        for _, k in ipairs(o.keys or {}) do k = tostring(k):upper() if not seen[k] then seen[k] = true watch[#watch + 1] = k end end
    elseif kind == 'timing' then
        d.hits, d.misses, d.speed, d.zone, d.key = tonumber(o.hits) or 3, tonumber(o.misses) or 2, o.speed, o.zone, o.key or 'SPACE'
        watch = { d.key }
    else
        d.keys = o.keys or { 'A', 'D' }
        d.step, d.decay = o.step, o.decay
        watch = { d.keys[1], d.keys[2] }
    end
    local me = { p = promise.new() }
    active = me
    LocalPlayer.state:set('gardenNoHotbar', true, false)    -- 04/12: números do minijogo não usam os itens do atalho (1-5)
    SendNUIMessage({ action = 'mg', data = d })
    CreateThread(function()
        local down = {}
        for _, k in ipairs(watch) do down[k] = hasRaw and IsRawKeyDown(vk(k)) or false end   -- tecla que já vinha apertada não conta
        local limit = GetGameTimer() + (strict and (time * 1000 + 2500) or 600000)
        local bsDown = hasRaw and IsRawKeyDown(0x08) or false
        while active == me do
            DisableAllControlActions(0)
            EnableControlAction(0, TALK, true)
            for _, c in ipairs(LOOK) do EnableControlAction(0, c, true) end
            for _, k in ipairs(watch) do
                local now
                if hasRaw then now = IsRawKeyDown(vk(k))
                else now = CTRL[k] and IsDisabledControlPressed(0, CTRL[k]) or false end
                if now and not down[k] then SendNUIMessage({ action = 'mg', data = { op = 'key', k = k } }) end
                down[k] = now
            end
            if hasRaw then   -- BACKSPACE: desistir (sem punição)
                local bs = IsRawKeyDown(0x08)
                if bs and not bsDown then SendNUIMessage({ action = 'mg', data = { op = 'cancel' } }) end
                bsDown = bs
            end
            local ped = PlayerPedId()
            if IsEntityDead(ped) or IsPedRagdoll(ped) or GetGameTimer() > limit then finish(false) break end
            Wait(0)
        end
    end)
    local r = Citizen.Await(me.p)
    return r[1], r[2]   -- deu certo? · foi perfeito (sem nenhum erro)? → quem chama pode dar um bônus
end
exports('minigame', minigame)
exports('minigameCancel', function() finish(false) end)
exports('minigameActive', function() return active ~= nil end)
AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then finish(false) end end)

-- teste rápido (staff e testers pelo F8): /minijogo keys | timing | mash
RegisterCommand(C.TestCommand or 'minijogo', function(_, a)
    CreateThread(function()
        local pt = (Config.Language or 'pt') ~= 'en'
        if active then finish(false) Wait(500) end   -- sobrou um teste aberto: fecha e abre o novo
        local ok, perfect = minigame(a[1] == 'vine' and 'timing' or a[1], { time = 15, skin = a[1] == 'vine' and 'vine' or nil, strict = a[2] == 'strict', label = pt and 'Teste de minijogo' or 'Minigame test' })
        if lib and lib.notify then lib.notify({ description = ok and (perfect and (pt and 'Perfeito, sem nenhum erro.' or 'Perfect, no mistakes.') or (pt and 'Acertou.' or 'Success.')) or (pt and 'Não deu.' or 'Failed.'), type = ok and 'success' or 'error' }) end
    end)
end, false)

-- ============================================================================
--  Caixinha de trabalho / job box  (28/11) · canto direito da tela
--  exports['Garden-UI']:jobHud('coveiro', { kicker = 'Trabalho', title = 'Cemitério', text = 'Cave 2 covas', done = 0, need = 2, icon = 'monument', hint = '...' })
--  exports['Garden-UI']:jobHud('coveiro', nil)   -- some
--  Pode chamar todo quadro: só manda para a tela quando algo muda. Se o script dono parar, a caixinha some sozinha.
-- ============================================================================
local JH, JHOwner = {}, {}
local function jobHud(id, d)
    id = tostring(id or 'job')
    local key = type(d) == 'table' and json.encode(d) or nil
    if JH[id] == key then return end
    JH[id] = key
    JHOwner[id] = key and (GetInvokingResource() or JHOwner[id]) or nil
    SendNUIMessage({ action = 'jobhud', id = id, data = key and d or nil })
end
exports('jobHud', jobHud)
AddEventHandler('onClientResourceStop', function(r)
    for id, owner in pairs(JHOwner) do
        if owner == r then JH[id], JHOwner[id] = nil, nil SendNUIMessage({ action = 'jobhud', id = id }) end
    end
end)
