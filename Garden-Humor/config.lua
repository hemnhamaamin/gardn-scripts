-- ============================================================================
--  Garden-Humor · Garden Studios
--  O status "guarda-chuva": junta os outros num sentido só.
--  SOBE com os lazeres que já existem: passeio a cavalo, pescar, andar de bonde,
--  comer, beber no bar, tomar banho, dormir bem (e qualquer script pode somar).
--  DESCE com fome, sede, sono, sujeira e ferimento.
--  Efeito leve (nunca combate): humor alto recupera um tiquinho de fôlego; avisos nas viradas.
-- ============================================================================
Config = {}
Config.Language    = 'pt'
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { 'tester' }
Config.AdminAce    = 'command'
Config.Commands    = { status = 'humor', set = 'humor_set', lang = 'humor_idioma' }
Config.Start       = 70

-- 26/11: o humor desce sozinho no mesmo ritmo do sono (de 100 a 0 em X horas REAIS acordado).
-- Os lazeres abaixo sobem mais rápido do que ele desce: 1 h de cavalo ou pesca deixa a pessoa feliz.
Config.HoursFull   = 3.0

-- a cada minuto o jogo confere o que a pessoa está fazendo (pontos por minuto)
Config.PerMinute = {
    horse   = 1.2,     -- andando a cavalo (qualquer passo)
    fishing = 1.5,     -- com a vara de pesca na mão
    trolley = 1.5,     -- andando de bonde
    radio   = 1.0,     -- ouvindo rádio (quando o Garden-Radio avisar: LocalPlayer.state.ouvindoRadio)
    relax   = 0.8,     -- sentado, fumando, tocando, lendo... (qualquer cena/pose de descanso)
    swim    = 1.5,     -- nadando ou dentro da água a pé (28/11: era 0.8, quase não aparecia)
    -- negativos
    hunger  = -1.0,    -- fome abaixo de 20
    thirst  = -1.0,    -- sede abaixo de 20
    sleep   = -1.0,    -- sono abaixo de 20
    dirty   = -0.5,    -- limpeza abaixo de 20
    hurt    = -1.0,    -- vida abaixo de 35%
}
Config.MaxPerMinute = 4    -- o servidor nunca aceita mais que isso por minuto (pra cima ou pra baixo)

-- coisas que acontecem uma vez (o servidor decide o valor; espera em segundos)
Config.Events = {
    eat     = { add = 2,  wait = 60 },
    drink   = { add = 1,  wait = 60 },
    alcohol = { add = 3,  wait = 120 },
    bath    = { add = 12, wait = 300 },
    nap     = { add = 10, wait = 600 },
    sleep   = { add = 25, wait = 1800 },
    collect = { add = 10, wait = 60 },   -- completar coleção (Garden-Selos/Moedas/Cartas podem chamar)
}
-- bebida alcoólica: nome do item contém algum destes pedaços
Config.Alcohol = { 'whisk', 'beer', 'cerveja', 'vinho', 'wine', 'rum', 'gin', 'moonshine', 'frisante', 'conhaque', 'brandy', 'absinto' }

-- faixas (avisos quando cruza)
Config.High = 80
Config.Low  = 25
Config.VeryLow = 10
Config.HighStamina = 4.0   -- humor alto: devolve este tanto de fôlego a cada 30 s (pequeno)

Config.TrolleyModels = { 'trolley01x', 'trolley02x', 'trolley03x' }
