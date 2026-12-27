-- ============================================================================
--  Garden-Sono · Garden Studios
--  • Barra de SONO (0-100) que vai de cheia a vazia em 3 horas reais acordado.
--  • Dormir: chega perto de qualquer cama do jogo, SEGURA ALT → Cochilar / Dormir.
--    Deita na cama, tela escurece, enche o sono. Cama da própria casa rende mais.
--  • Café, tônico e charuto SEGURAM o sono por um tempo (não enchem), com aviso.
--  • Sono baixo: aviso → piscadas → micro-sono → no zero, cansaço tira um pouco de vida.
--  • Sem bônus de combate. Job tester liberado. PT/EN.
-- ============================================================================
Config = {}
Config.Language    = 'pt'                       -- 'pt' | 'en' (cada um troca com /sono_idioma)
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { 'tester' }
Config.AdminAce    = 'command'
Config.Commands    = { status = 'sono', admin = 'sono_admin', set = 'sono_set', lang = 'sono_idioma' }

-- ritmo: de 100 a 0 em quantas HORAS REAIS acordado
Config.HoursAwake  = 3.0
Config.Start       = 100                        -- valor de quem nunca teve sono salvo

-- dormir
Config.Nap   = { add = 30, own = 45, secs = 11, cooldown = 10, cooldownOwn = 5 }   -- cochilo: soma · na própria casa · tempo de tela escura (s) · espera (min)
Config.Night = { set = 100, own = 100, secs = 17, cooldown = 30, cooldownOwn = 15 }   -- cooldownOwn = espera (min) na cama da própria casa
-- cutscene do sono: céu estrelado P&B + frases. every = troca de frase (s) · nightmare = chance de pesadelo (0 a 1)
Config.Dream = {
    every = 5, nightmare = 0.3,
    -- efeito nativo (timelapse do céu). Opções: skytl_0000_01clear (meia-noite, estrelado) · skytl_0300_01clear (madrugada)
    -- · skytl_0000_03clouds / skytl_0000_04storm (nublado / tempestade) · versões _nofade sem o fade do próprio efeito
    fx = { night = 'skytl_0000_01clear', nap = 'skytl_0300_01clear' },
    -- quando o efeito acaba antes do sono, emenda com a versão sem fade (não pisca)
    fxLoop = { night = 'SkyTL_0000_01Clear_nofade', nap = 'SkyTL_0300_01Clear_nofade' },
}  -- noite: vai para · na própria casa · tempo · espera (min)
Config.OwnBedRadius = 25.0                      -- cama dentro de casa sua (Garden-Imobiliaria) = cama própria
Config.BedDist      = 2.0                       -- metros para aparecer o ALT perto da cama
Config.Scenario     = 'PROP_HUMAN_SLEEP_BED_PILLOW'
Config.GroundScenario = 'WORLD_HUMAN_SLEEP_GROUND_PILLOW'   -- pontos marcados sem móvel

-- efeitos quando o sono está baixo
Config.Warn      = 30    -- aviso "Você está com sono" (repete a cada WarnEvery min)
Config.WarnEvery = 10
Config.Blink     = 15    -- abaixo disso: piscadas de vez em quando
Config.Micro     = 7     -- abaixo disso: micro-sono (apaga 1-2 s)
Config.Zero      = { damage = 8, every = 180 }  -- no zero: tira 'damage' de vida a cada 'every' segundos

-- bebidas / fumo que SEGURAM o sono (minutos parado, sem cair). add = soma na hora (pequeno).
-- after = humor que cai quando o efeito acaba (precisa do Garden-Humor)
Config.Buffs = {
    cafe          = { mins = 20, add = 5 },
    gcz_cafe      = { mins = 20, add = 5 },
    tonic_hardy   = { mins = 25, add = 10 },
    tonic         = { mins = 15, add = 5 },
    potent_tonic  = { mins = 20, add = 8 },
    cigar         = { mins = 12, add = 0, after = -3 },
    cigarette_box = { mins = 8,  add = 0, after = -2 },
    cigarette     = { mins = 8,  add = 0, after = -2 },
}

-- o item 'cafe' (Café) é usado por aqui: bebe com animação e segura o sono
Config.Coffee = { item = 'cafe', scenario = 'WORLD_HUMAN_COFFEE_DRINK', secs = 6 }

-- camas do jogo (o mesmo catálogo do Garden-Poses). Camas novas: /sono_admin → marcar a cama que estou olhando.
Config.Beds = {
    'p_bed01x', 'p_bed02x', 'p_bed02bx', 'p_bed03x', 'p_bed04x', 'p_bed05x', 'p_bed08x', 'p_bed09x', 'p_bed10x', 'p_bed12x', 'p_bed13x',
    'p_bed14x', 'p_bed15brassx', 'p_bed17x', 'p_bed18x', 'p_bed20x', 'p_bed20madex', 'p_bed21x', 'p_bed22x', 'p_bedking01x', 'p_bedking02x',
    'p_bedlog01x', 'p_bedindian01x', 'p_bedindian02x', 'p_cot01x',
}
Config.BedOffset = { 0.0, 0.0, 0.60, 180.0 }    -- onde deita em cima da cama (x, y, z, giro)
