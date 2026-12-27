-- ============================================================================
--  Garden Underworld · Garden Studios · https://discord.gg/Gardenstudios
--  PT: Os bueiros da cidade levam ao Submundo (o mapa Garden-Underworld-Map, que fica fixo
--      longe de tudo, no deserto de New Austin, fora do alcance de quem está jogando).
--   • Você escolhe as ENTRADAS: no /underworld_admin marque quantos bueiros quiser, em qualquer
--     cidade (dá para marcar voando no noclip). Marque também as SAÍDAS lá embaixo.
--   • Lá em cima: perto aparece só o nome; SEGURANDO ALT → "Forçar a tampa" → código de
--     7 dígitos em 10 s. Acertou → desce e aparece numa SAÍDA sorteada do Submundo.
--   • Lá embaixo: SEGURANDO ALT → "Subir pela escada" → sai por um bueiro SORTEADO da cidade.
--   • Clima, névoa, hora, filtro de cor e sons próprios dentro do Submundo (/underworld_weather).
--  EN: City manholes lead to the Underworld (the Garden-Underworld-Map, fixed far away in the
--      New Austin desert, out of players' reach). You choose the ENTRANCES: mark as many manholes
--      as you want, in any town, in /underworld_admin, plus the EXITS down below. Hold ALT to pry
--      the lid (7-digit code in 10 s) or to climb back up. Own weather, fog and ambience below.
-- ============================================================================
Config = {}
Config.Language = 'pt'                       -- 'pt' | 'en' (cada pessoa troca com /underworld_lang)

Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { 'tester' }            -- job tester sempre liberado

Config.Commands = { admin = 'underworld_admin', lang = 'underworld_lang', clima = 'underworld_weather' }   -- troque os nomes à vontade / rename freely

-- Item exigido para forçar a tampa (ex.: 'crowbar'). false = não precisa de item, só acertar o código.
-- Item required to pry the lid (e.g. 'crowbar'). false = no item needed, just the code.
Config.Crowbar   = false
Config.Code      = { Digits = 7, Seconds = 10 }
Config.Distance  = 1.6                       -- metros: aparece o nome e o ALT
Config.Cooldown  = 20                        -- segundos entre uma descida/subida e outra (por pessoa)
Config.Scan      = 400                       -- ms entre buscas

-- Chegada (04/12): o mapa do Submundo é pesado. A pessoa fica PRESA na escada (parada, sem levar dano)
-- enquanto a tela de descida carrega os túneis. Quando estiver tudo pronto, ela SEGURA ALT → "Soltar da escada".
--   MinDown/MinUp = tempo mínimo de carregamento (ms) · Max = desiste de esperar e libera o ALT
--   AutoRelease = segundos parada antes de soltar sozinha (segurança, caso a pessoa saia do PC)
Config.Load = { MinDown = 7000, MinUp = 3500, Max = 25000, AutoRelease = 120 }

-- animação de forçar a tampa (agachado) enquanto digita
Config.Anim = { dict = 'amb_work@world_human_crouch_inspect@male_c@idle_a', name = 'idle_a' }
Config.Scenario = 'WORLD_HUMAN_CROUCH_INSPECT'   -- usado se a animação não carregar

Config.Labels = {
    up   = { pt = 'Bueiro', en = 'Manhole' },
    down = { pt = 'Saída do Submundo', en = 'Underworld exit' },
    open = { pt = 'Forçar a tampa', en = 'Pry the lid open' },
    climb = { pt = 'Subir pela escada', en = 'Climb the ladder' },
    ladder = { pt = 'Escada do bueiro', en = 'Manhole ladder' },
    release = { pt = 'Soltar da escada', en = 'Let go of the ladder' },
}

-- ============================================================================
--  CLIMA E SONS DO SUBMUNDO (04/12) · /underworld_weather
--   • Dentro da CAIXA do Submundo: clima escolhido pela staff, sem chuva, sem vento, sem neve,
--     filtro de cor (timecycle) e hora fixa opcionais. Sons: fundo em loop + barulhinhos soltos.
--   • NÃO mexe no Garden-Clima: avisa ele pelo mesmo sinal do Garden-Blackout (LocalPlayer.state.gardenDark)
--     só para quem está lá dentro. Saiu da caixa, o Garden-Clima volta sozinho com transição suave.
--   • Salvo em data/submundo.json e enviado para todos (GlobalState.gardenSubmundo). A Garden-Hud usa a mesma caixa.
-- ============================================================================
-- Caixa do Submundo (padrão; a staff troca no painel). center = posição do ymap (origem das peças).
--   A caixa vai de center.z - 3 até center.z - 3 + size.z (as peças começam no z da origem).
Config.Zone = { center = vector3(-4300.0, -3500.0, 120.0), size = vector3(176.0, 364.0, 76.0) }

-- Clima padrão lá dentro (a staff troca no painel)
Config.Clima = {
    weather = 'fog',        -- tipo de clima do jogo · 04/12: neblina densa
    noRain  = true,         -- bloqueia a chuva
    noWind  = true,         -- vento zero
    noSnow  = true,         -- sem neve no chão
    tc      = 'int_extlight_none_dark_fog', -- filtro de cor (timecycle). Vazio = nenhum · 04/12: escuro com névoa
    tcs     = 0.85,         -- força do filtro (0 a 1)
    hour    = 21,           -- hora fixa lá dentro (0 a 23). -1 = a hora da cidade · 04/12: noite, só o lampião ilumina
    ambVol  = 0.025,        -- 04/12: metade dos 5% que a staff tinha posto
    -- (antes) ambVol = 0.12,         -- volume do som de fundo (0 a 1) · 04/12: 0.12 x volume geral 0.3 = ~3,6% (a staff achou bom em 3%) · ambiente.ogg = gotas + esgoto + ratos mixados em loop (66 s), já sai bem baixinho
    fxVol   = 0.55,         -- volume dos barulhinhos (0 a 1)
    mig     = 0,            -- controle interno (não mexer)
}

Config.Weathers = { 'sunny', 'clouds', 'overcast', 'overcastdark', 'misty', 'fog', 'highpressure', 'drizzle', 'shower', 'rain', 'sandstorm' }   -- 04/12: sem trovoada (thunder/thunderstorm tirados)

-- Sons (arquivos em html/sfx/, .ogg ou .mp3). Arquivo que não existir é pulado sozinho.
Config.Sounds = {
    ambient = 'sfx/ambiente.ogg',                    -- fundo em loop (esgoto, água correndo, eco)
    oneShots = {},                                    -- 04/12: ratos e gotas já vão mixados no ambiente.ogg (pode pôr rato_1.ogg etc. aqui se quiser barulhos soltos)
    every = { 8, 25 },                                -- segundos entre um barulhinho e outro (mín, máx)
    fade  = 2.5,                                      -- segundos de fade ao entrar/sair
}

-- ============================================================================
--  BEBA-ME (04/12) · item sub_beba_me (extra opcional, desligado por padrão)
--   2 cliques no inventário → bebe (animação nativa) → sono profundo → acorda num ponto SORTEADO dos
--   lugares do sonho (qualquer lugar do mapa) → cronômetro de sonho lúcido na tela → acabou, volta para onde bebeu.
--   Os pontos do campo a staff marca no /underworld_admin, aba "Lugares do sonho" (pode ser voando).
--   Se o jogo fechar no meio do sonho, ao entrar de novo a pessoa volta para onde bebeu.
-- ============================================================================
Config.Dream = {
    Enabled = false,   -- extra opcional: item que leva a um "sonho" (lugares marcados no painel) / optional extra item
    Item = 'sub_beba_me', Seconds = 60, Prop = 'p_bottlejd01x',
    -- sono (v2): deita no chão → céu estrelado (o mesmo da cama, Garden-Sono) → aparece no lugar do sonho → cronômetro
    -- na volta: aparece deitado onde bebeu e levanta do chão. Sem efeito de bêbado.
    GroundScenario = 'WORLD_HUMAN_SLEEP_GROUND_PILLOW',
    LieMs = 4500,                                  -- tempo da animação de deitar antes das estrelas
    Stars = 'skytl_0000_01clear', StarsLoop = 'SkyTL_0000_01Clear_nofade',
    StarsMs = 7000,                                -- quanto tempo as estrelas passam
    FxDream = '',                                  -- efeito durante o sonho; vazio = nenhum
}

-- ============================================================================
--  RATOS DO SUBMUNDO (04/12) · client/ratos.lua
--   Ratos nascem em pontos sorteados dos túneis em volta de quem está lá embaixo (cada um vê os seus).
--   Quantidade sorteada entre Min e Max e muda de tempos em tempos. Andam sozinhos e fogem de gente.
-- ============================================================================
Config.Ratos = {
    Enabled = true,
    Models  = { 'a_c_rat_01' },
    Life = { 15, 45 },          -- s que cada rato fica; depois corre para longe e some (sorteado) · v3 04/12
    Walk = { 1.5, 9.0 },        -- m de cada andada (sorteado) · o script anda com eles (sem navmesh)
    Flee = 3.5,                 -- m: chegou alguém mais perto que isso, foge correndo
    Corpse = 30,                -- s que o rato morto fica no chão
    Min = 3, Max = 6,           -- quantos ratos ao mesmo tempo em volta da pessoa (sorteado) · 04/12: era 8 a 16, ficou demais
    NearMax = 3,                -- no máximo isso a menos de 15 m de você (parada não acumula)
    Near = 6.0, Far = 38.0,     -- distância em que nascem (não aparecem colados em você)
    Despawn = 55.0,             -- longe disso, o rato some e nasce outro
    Every = 5000,               -- ms entre um rato novo e outro
}
