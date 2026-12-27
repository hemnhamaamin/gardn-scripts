Config = {}

-- ============================================================================
--  Garden Clima · Garden Studios
--  Central de meteorologia e tempo do servidor (substitui o weathersync):
--    • RELÓGIO: 1 hora real (horário de Brasília) = 24 horas no jogo.
--    • MISTURA DE CLIMAS: dois climas ao mesmo tempo (ex.: 70% nublado + 30% chuva).
--    • PROGRAMAÇÃO DA SEMANA: 7 dias reais, cada hora real dividida em 4 períodos
--      do jogo (madrugada, manhã, tarde, noite). Preencha à mão ou deixe no automático.
--    • TRANSIÇÃO SUAVE: cada mudança tem tempo de transição (em minutos reais).
--    • CLIMAS PERSONALIZADOS: mistura + chuva + vento + neve + filtro de cor +
--      temperatura + raios + efeitos (sede/fome). Salve e use na programação.
--    • EVENTOS: tempestade elétrica, onda de calor, frente polar, neblina, arco-íris...
--    • BOLETINS: mensagens meteorológicas para a cidade + alerta automático.
--    • JORNAL: a redação vê a previsão da semana (o "spoiler") e publica a edição.
--    • ITENS: barômetro, termômetro, almanaque e o jornal impresso.
--  Painel: /clima   ·   Jogadores: /tempo
-- ============================================================================

-- Idioma padrão: 'pt' = Português | 'en' = English (cada pessoa troca no botão PT/EN)
Config.Language = 'pt'

-- ----------------------------------------------------------------------------
-- Comandos e permissões
-- ----------------------------------------------------------------------------
Config.Command       = 'clima'      -- painel (admin, tester, redação, meteorologista)
Config.PlayerCommand = 'tempo'      -- todo mundo: clima agora, último boletim e jornal
Config.AdminAce      = 'gardenclima.admin'
Config.AdminGroups   = { 'admin', 'god', 'superadmin' }
Config.AdminJobs     = { tester = 0 }                 -- [job] = grau mínimo

-- Quem mais entra no painel e o que vê ([job] = grau mínimo)
--   redação (jornal): previsão da semana, boletins e a edição do jornal
--   meteorologista  : previsão da semana e boletins
Config.NewsJobs  = { jornal = 0, jornalista = 0, reporter = 0, tester = 0 }
Config.MeteoJobs = { meteorologista = 0, tester = 0 }

-- ----------------------------------------------------------------------------
-- Relógio
--   'brasilia24' = 1 hora real (Brasília) = 24 horas no jogo  ← padrão
--   'real'       = hora do jogo igual à hora de Brasília
--   'custom'     = Config.Time.Scale segundos do jogo por segundo real
--   No painel (aba Relógio) dá para trocar, ajustar, pular para uma hora e congelar.
-- ----------------------------------------------------------------------------
Config.Time = {
    Mode      = 'brasilia24',
    UTCOffset = -3,          -- Brasília (sem horário de verão)
    Scale     = 24,          -- só para o modo 'custom'
    StartHour = 0,           -- hora do jogo quando o relógio real vira (XX:00). 0 = meia-noite
    -- Calendário do jogo: no dia real 'Anchor' o jogo está em Year/Month/Day.
    -- No modo brasilia24 cada hora real é um dia novo no calendário.
    Calendar  = { Anchor = '2026-10-19', Year = 1899, Month = 6, Day = 1 },
    SetDate   = true,        -- aplica a data no relógio do jogo (SET_CLOCK_DATE)
}

-- ----------------------------------------------------------------------------
-- Programação (aba Semana)
--   Cada hora real tem 4 períodos de 15 min = madrugada / manhã / tarde / noite do jogo.
-- ----------------------------------------------------------------------------
Config.Plan = {
    SlotMinutes       = 15,   -- tamanho de cada período (minutos reais). 15 = 6 horas do jogo
    Days              = 7,    -- dias programados à frente
    DefaultTransition = 3,    -- transição padrão em minutos reais (3 min = 72 min do jogo)
    MaxTransition     = 30,
    Season            = 'verao',  -- estação inicial do gerador automático (troca no painel)
}

-- ----------------------------------------------------------------------------
-- Gerador automático (preenche os períodos que você não programou)
--   Pattern = o que costuma vir depois de cada clima (pesos, não precisa somar 100).
--   MinRun  = quantos períodos seguidos um clima fica no mínimo.
-- ----------------------------------------------------------------------------
Config.Auto = {
    Enabled = true,
    MinRun  = 2,
    Pattern = {
        sunny        = { sunny = 45, highpressure = 20, clouds = 25, g_brigadeiro = 10, g_abafado = 6 },
        highpressure = { highpressure = 30, sunny = 40, clouds = 20, g_abafado = 10 },
        clouds       = { clouds = 25, sunny = 30, overcast = 20, misty = 8, g_veranico = 8, g_ventania = 5 },
        overcast     = { overcast = 15, clouds = 25, overcastdark = 20, drizzle = 15, g_garoa = 10, shower = 10 },
        overcastdark = { overcastdark = 10, overcast = 25, rain = 25, thunder = 15, g_temporal = 8 },
        misty        = { misty = 20, fog = 20, clouds = 45, g_neblina = 15 },
        fog          = { fog = 20, misty = 35, clouds = 35, g_neblina = 10 },
        drizzle      = { drizzle = 20, g_garoa = 20, overcast = 30, clouds = 20, rain = 10 },
        shower       = { shower = 10, clouds = 40, g_calmaria = 30, overcast = 20 },
        rain         = { rain = 25, g_calmaria = 25, overcastdark = 25, thunderstorm = 10, drizzle = 15 },
        thunder      = { thunder = 15, thunderstorm = 35, rain = 30, overcastdark = 20 },
        thunderstorm = { thunderstorm = 15, rain = 40, g_calmaria = 30, thunder = 15 },
        hurricane    = { rain = 60, g_calmaria = 40 },
        sleet        = { sleet = 20, g_frente_fria = 30, overcastdark = 50 },
        snowlight    = { snowlight = 40, snow = 30, overcast = 30 },
        snow         = { snow = 40, snowlight = 30, blizzard = 10, overcast = 20 },
        blizzard     = { snow = 60, blizzard = 20, snowlight = 20 },
        g_brigadeiro = { sunny = 50, highpressure = 30, clouds = 20 },
        g_abafado    = { g_veranico = 35, overcast = 25, sunny = 25, thunder = 15 },
        g_veranico   = { g_calmaria = 45, clouds = 35, sunny = 20 },
        g_garoa      = { overcast = 40, drizzle = 30, clouds = 30 },
        g_neblina    = { misty = 40, clouds = 40, fog = 20 },
        g_temporal   = { rain = 45, g_calmaria = 40, thunderstorm = 15 },
        g_frente_fria= { overcast = 40, sleet = 30, clouds = 30 },
        g_ventania   = { clouds = 50, overcast = 30, sunny = 20 },
        g_calmaria   = { clouds = 50, sunny = 30, misty = 20 },
        g_inverno    = { snow = 50, snowlight = 30, g_inverno = 20 },
    },
}

-- Estações: multiplicam os pesos do gerador (0 = nunca aparece). Climas que não
-- estão na lista usam 1.0. Também mudam a temperatura base mostrada na previsão.
Config.Seasons = {
    verao     = { label = { pt = 'Verão', en = 'Summer' }, temp = 27, weights = { sunny = 1.4, g_abafado = 1.6, g_veranico = 1.6, thunderstorm = 1.3, fog = 0.4, sleet = 0, snow = 0, snowlight = 0, blizzard = 0, g_frente_fria = 0, g_inverno = 0 } },
    outono    = { label = { pt = 'Outono', en = 'Autumn' }, temp = 19, weights = { clouds = 1.3, overcast = 1.3, g_ventania = 1.8, misty = 1.4, g_abafado = 0.5, snow = 0, blizzard = 0, g_inverno = 0 } },
    inverno   = { label = { pt = 'Inverno', en = 'Winter' }, temp = 9,  weights = { fog = 1.6, misty = 1.6, g_neblina = 1.6, g_frente_fria = 1.8, sleet = 1.4, g_abafado = 0, g_veranico = 0, sunny = 0.7 } },
    primavera = { label = { pt = 'Primavera', en = 'Spring' }, temp = 22, weights = { clouds = 1.2, shower = 1.4, g_veranico = 1.3, g_brigadeiro = 1.4, snow = 0, blizzard = 0, g_inverno = 0 } },
    seca      = { label = { pt = 'Seca', en = 'Drought' }, temp = 31, weights = { sunny = 1.8, highpressure = 1.8, g_abafado = 1.8, rain = 0.2, thunderstorm = 0.2, drizzle = 0.3, shower = 0.3, g_temporal = 0.1, snow = 0, blizzard = 0, sleet = 0, g_inverno = 0 } },
    chuvosa   = { label = { pt = 'Temporada de chuvas', en = 'Rainy season' }, temp = 21, weights = { rain = 1.8, drizzle = 1.6, g_garoa = 1.8, thunderstorm = 1.5, g_temporal = 1.5, sunny = 0.5, highpressure = 0.4, snow = 0, blizzard = 0 } },
}

-- ----------------------------------------------------------------------------
-- Regiões: o mesmo clima vira outro em certas áreas do mapa (neve nas montanhas,
-- areia no deserto). test = caixa no mapa (x/y mínimos e máximos). Ajuste à vontade.
-- ----------------------------------------------------------------------------
Config.Regions = {
    { name = 'Montanhas (neve)', box = { xMax = -720.0, yMin = 1150.0 },
      map = { rain = 'snow', drizzle = 'snowlight', shower = 'snowlight', thunder = 'snow', thunderstorm = 'blizzard', hurricane = 'whiteout', sleet = 'snow', fog = 'snowlight', misty = 'snowlight', hail = 'snow' } },
    { name = 'Deserto', box = { xMax = -2100.0, yMax = -1800.0 },
      map = { rain = 'thunder', drizzle = 'sunny', shower = 'clouds', thunderstorm = 'thunder', hurricane = 'sandstorm', snow = 'sunny', snowlight = 'sunny', blizzard = 'sandstorm', sleet = 'clouds', fog = 'highpressure', misty = 'highpressure' } },
    { name = 'Guarma', box = { xMin = 0.0, yMax = -4100.0 },
      map = { snow = 'rain', snowlight = 'drizzle', blizzard = 'thunderstorm', whiteout = 'hurricane', groundblizzard = 'shower', sleet = 'rain', sandstorm = 'clouds' } },
}

-- ----------------------------------------------------------------------------
-- Boletins (mensagens meteorológicas)
-- ----------------------------------------------------------------------------
Config.Bulletins = {
    ShowSeconds  = 14,        -- tempo do cartão na tela
    Sound        = true,      -- sino ao chegar um boletim
    AutoAlert    = true,      -- alerta automático antes de clima perigoso
    AlertMinutes = 10,        -- minutos reais de antecedência
    AlertLevel   = 3,         -- 1 calmo · 2 atenção · 3 alerta · 4 perigo (a partir de qual avisa)
    Keep         = 60,        -- quantos boletins guardar no histórico
}

-- ----------------------------------------------------------------------------
-- Jornal (aba Redação)
-- ----------------------------------------------------------------------------
Config.Newspaper = {
    Name        = 'Gazeta da Cidade',
    Slogan      = { pt = 'O tempo, a cidade e tudo o que se passa debaixo deste céu.', en = 'The weather, the town and everything under this sky.' },
    Exact       = true,       -- true = a redação vê exatamente a programação | false = previsão com margem de erro
    Accuracy    = { 98, 92, 85, 78, 70, 62, 55 },   -- % de acerto por dia à frente (quando Exact = false)
    PrintPrice  = 0.25,       -- custo de cada exemplar impresso (pago por quem imprime)
    PrintMax    = 25,         -- máximo por impressão
    NotifyAll   = true,       -- avisa a cidade quando sai uma edição nova
}
Config.MoneyType  = 'cash'
Config.MoneyLabel = '$'

-- ----------------------------------------------------------------------------
-- Efeitos dos climas no corpo (sede/fome extras por minuto ao ar livre)
--   Cada clima tem os valores no painel (aba Climas). Aqui liga/desliga tudo.
-- ----------------------------------------------------------------------------
Config.Effects = { Enabled = true, ThirstKey = 'thirst', HungerKey = 'hunger', OnlyOutside = true }

-- Raios (climas com "raios por minuto" > 0): clarão e trovão perto do jogador
Config.Lightning = { Enabled = true, MinDist = 120.0, MaxDist = 480.0 }

-- Eventos aleatórios (aba Eventos)
Config.Events = {
    Random        = false,    -- sorteia eventos sozinho
    ChancePerHour = 6,        -- % de chance a cada hora real
    RainbowChance = 35,       -- % de aparecer arco-íris quando uma chuva termina (precisa Random = true)
    Pool          = { 'ev_tempestade', 'ev_calor', 'ev_neblina', 'ev_ventania' },
}

-- ----------------------------------------------------------------------------
-- Itens (RSG: criados sozinhos · VORP: rode o garden_clima_vorp.sql · Standalone: eventos)
-- Items (RSG: auto-created · VORP: run garden_clima_vorp.sql · Standalone: events)
-- ----------------------------------------------------------------------------
-- 'auto' = escolhe pelo framework (rsg-inventory / vorp_inventory) / picks by framework
Config.ImagePath     = 'auto'
Config.RegisterItems = true
Config.Items = {
    { name = 'garden_barometro', image = 'garden_barometro.png', weight = 900, useable = true,
      label = { pt = 'Barômetro', en = 'Barometer' },
      desc  = { pt = 'Mede a pressão do ar e mostra a tendência do tempo para as próximas horas.', en = 'Reads the air pressure and shows the weather trend for the next hours.' } },
    { name = 'garden_termometro', image = 'garden_termometro.png', weight = 200, useable = true,
      label = { pt = 'Termômetro', en = 'Thermometer' },
      desc  = { pt = 'Temperatura do lugar onde você está e a sensação térmica.', en = 'Temperature where you stand and how it feels.' } },
    { name = 'garden_almanaque', image = 'garden_almanaque.png', weight = 300, useable = true,
      label = { pt = 'Almanaque do Fazendeiro', en = "Farmer's Almanac" },
      desc  = { pt = 'Data, fase da lua, nascer e pôr do sol e conselhos para o tempo.', en = 'Date, moon phase, sunrise, sunset and weather lore.' } },
    { name = 'garden_gazeta', image = 'garden_gazeta.png', weight = 100, useable = true,
      label = { pt = 'Jornal', en = 'Newspaper' },
      desc  = { pt = 'Uma edição do jornal com a previsão do tempo da semana.', en = "A newspaper edition with the week's weather forecast." } },
}
Config.Barometer = { Periods = 3 }   -- quantos períodos à frente o barômetro mostra (3 = 18 h do jogo)

-- ----------------------------------------------------------------------------
-- Compatibilidade com o weathersync (recurso "weathersync" de ponte)
--   Os outros scripts (Spawn, Multicharacter, Tester Panel, Fauna, Flora...)
--   continuam chamando exports.weathersync e caem aqui.
--   AcceptExternal = false → scripts de fora NÃO mudam o clima do servidor
--   (ex.: a chuva do rsg-essentials antes do restart). Libere por nome em AllowFrom.
-- ----------------------------------------------------------------------------
Config.Bridge = { AcceptExternal = false, AllowFrom = { } }

-- ----------------------------------------------------------------------------
-- Avançado
--   ApplyMode 'mix'    = mistura real de dois climas (SET_CURR_WEATHER_STATE)
--             'simple' = só o clima dominante com transição do jogo (se a mistura der problema)
-- ----------------------------------------------------------------------------
Config.Advanced = {
    ApplyMode   = 'mix',
    TickMs      = 1000,       -- frequência do motor no servidor
    ClockMs     = 500,        -- frequência do relógio no cliente
    DefaultWind = 2.0,        -- vento quando o clima não define
    Debug       = false,
}

-- ----------------------------------------------------------------------------
-- Framework (detecta sozinho) / Framework (auto-detected)
--   'auto' · 'rsg' · 'vorp' · 'standalone'
--   Standalone: dinheiro, itens e sede/fome viram eventos para você ligar no seu sistema:
--     server: AddEventHandler('garden_clima:charge',   function(src, valor, motivo) end)
--     server: AddEventHandler('garden_clima:giveItem', function(src, item, qtd, info) end)
--     server: TriggerEvent('garden_clima:useItem', src, 'garden_barometro', info)   -- usar item
--     server/client: AddEventHandler('garden_clima:drain', function(src, sede, fome) end)
-- ----------------------------------------------------------------------------
Config.Framework  = 'auto'
Config.Standalone = { Items = false }   -- true = entrega itens (jornal) pelos eventos acima

-- =====================================================================
--  VISUAL / BRANDING
--  PT: troque nomes, títulos e cores da interface sem mexer no código.
--  EN: rename titles and recolor the interface without touching code.
-- =====================================================================
Config.Brand = {
    -- PT: nome da marca nos títulos (padrão 'Garden'). Use '' para tirar o nome.
    -- EN: brand name shown in titles (default 'Garden'). Use '' to remove it.
    Name = 'Garden',

    -- PT: troque qualquer título ou texto da interface: ['Texto original'] = 'Texto novo'
    -- EN: replace any title or text in the UI:          ['Original text'] = 'New text'
    Titles = {
        -- ['Garden Correio'] = 'Correios da Cidade',
    },

    -- PT: cores da interface (#RRGGBB). Mude só as que quiser.
    -- EN: interface colors (#RRGGBB). Change only the ones you want.
    Colors = {
        Accent       = '#2bb5d8', -- PT: cor principal (botões, destaques)  EN: main color (buttons, highlights)
        Success      = '#3fbf7f', -- PT: sucesso / confirmar                 EN: success / confirm
        SuccessLight = '#7fe0a8', -- PT: sucesso claro                       EN: light success
        Danger       = '#ff5a6a', -- PT: erro / apagar                       EN: error / delete
        DangerLight  = '#ff9aa4', -- PT: erro claro                          EN: light error
        Warning      = '#f2b34a', -- PT: aviso                               EN: warning
        Background   = '#18191b', -- PT: fundo                               EN: background
        Panel        = '#1b1c1f', -- PT: painéis                             EN: panels
        Border       = '#2a2c30', -- PT: bordas                              EN: borders
        Muted        = '#c9cdd2', -- PT: texto secundário                    EN: secondary text
        Replace = {
            -- PT: troque qualquer outra cor exata   EN: swap any other exact color
            -- ['#666a72'] = '#7a5c3e',
        },
    },

    -- PT: seu logo (link de imagem). '' mantém o nosso, false esconde.
    -- EN: your own logo (image URL). '' keeps ours, false hides it.
    Logo = '',
}

-- ----------------------------------------------------------------------------
-- Base de teste: toda vez que o servidor liga, a hora fica parada no meio-dia
-- e o céu limpo fixo. Dá para trocar no painel /clima para fotos; ao reiniciar volta.
-- Test base: on every start the clock is frozen at noon and the sky fixed clear.
-- ----------------------------------------------------------------------------
Config.BaseTeste = { Enabled = true, Hour = 12, Minute = 0, Weather = 'sunny' }
