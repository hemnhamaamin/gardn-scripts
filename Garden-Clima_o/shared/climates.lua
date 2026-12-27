-- ============================================================================
--  Garden Clima · catálogo de climas
--  kind: native (clima do jogo) · preset (Garden) · event (eventos especiais)
--  Os climas criados no painel ficam no banco (kind = custom).
--
--  Campos de um clima:
--    a, b      = dois climas do jogo e mix = quanto do "b" (0.0 a 1.0)
--    rain      = força da chuva fixa (0..1) · nil = a do próprio clima
--    snow      = neve no chão (0 nada, 1 pouca, 2 média, 3 muita) · nil = automático
--    wind      = vento (m/s) · nil = padrão
--    tc / tcs  = filtro de cor (timecycle) e força · fx = efeito de tela (animpostfx)
--    temp      = graus a mais/menos na temperatura · bolt = raios por minuto
--    thirst / hunger = sede/fome extras por minuto ao ar livre
--    sev       = 1 calmo · 2 atenção · 3 alerta · 4 perigo
--    hpa       = pressão mostrada no barômetro · icon / color = visual no painel
-- ============================================================================
GCL_Natives = {
    { id = 'sunny',          label = { pt = 'Ensolarado', en = 'Sunny' },               icon = 'sun',      color = '#f2c14e', sev = 1, temp = 2,   hpa = 1018 },
    { id = 'highpressure',   label = { pt = 'Céu limpo', en = 'Clear sky' },            icon = 'sun',      color = '#ffd36b', sev = 1, temp = 3,   hpa = 1026 },
    { id = 'clouds',         label = { pt = 'Poucas nuvens', en = 'Partly cloudy' },    icon = 'cloudsun', color = '#b9d4e3', sev = 1, temp = 0,   hpa = 1013 },
    { id = 'overcast',       label = { pt = 'Nublado', en = 'Overcast' },               icon = 'cloud',    color = '#9aa5ae', sev = 1, temp = -1,  hpa = 1008 },
    { id = 'overcastdark',   label = { pt = 'Nublado escuro', en = 'Dark overcast' },   icon = 'clouds',   color = '#6f7b85', sev = 2, temp = -2,  hpa = 1003 },
    { id = 'misty',          label = { pt = 'Névoa', en = 'Mist' },                     icon = 'fog',      color = '#c7d0d6', sev = 1, temp = -1,  hpa = 1011 },
    { id = 'fog',            label = { pt = 'Neblina', en = 'Fog' },                    icon = 'fog',      color = '#a9b3ba', sev = 2, temp = -2,  hpa = 1010 },
    { id = 'drizzle',        label = { pt = 'Garoa', en = 'Drizzle' },                  icon = 'drizzle',  color = '#8fb8cf', sev = 1, temp = -3,  hpa = 1005 },
    { id = 'shower',         label = { pt = 'Pancadas de chuva', en = 'Showers' },      icon = 'rain',     color = '#6fa3c2', sev = 2, temp = -3,  hpa = 1002 },
    { id = 'rain',           label = { pt = 'Chuva', en = 'Rain' },                     icon = 'rain',     color = '#4f8db3', sev = 2, temp = -4,  hpa = 998 },
    { id = 'thunder',        label = { pt = 'Trovoadas', en = 'Thunder' },              icon = 'storm',    color = '#7b6fb3', sev = 3, temp = -4,  hpa = 995, bolt = 2 },
    { id = 'thunderstorm',   label = { pt = 'Tempestade', en = 'Thunderstorm' },        icon = 'storm',    color = '#5a4f9a', sev = 3, temp = -5,  hpa = 990, bolt = 4 },
    { id = 'hurricane',      label = { pt = 'Furacão', en = 'Hurricane' },              icon = 'hurricane',color = '#3d3570', sev = 4, temp = -6,  hpa = 965, bolt = 3 },
    { id = 'hail',           label = { pt = 'Granizo', en = 'Hail' },                   icon = 'hail',     color = '#a6c7dd', sev = 3, temp = -8,  hpa = 994 },
    { id = 'sleet',          label = { pt = 'Chuva congelada', en = 'Sleet' },          icon = 'sleet',    color = '#a9cbe0', sev = 2, temp = -10, hpa = 999 },
    { id = 'snowlight',      label = { pt = 'Neve fraca', en = 'Light snow' },          icon = 'snow',     color = '#dfeaf2', sev = 1, temp = -12, hpa = 1006 },
    { id = 'snow',           label = { pt = 'Neve', en = 'Snow' },                      icon = 'snow',     color = '#eef4f8', sev = 2, temp = -15, hpa = 1000 },
    { id = 'blizzard',       label = { pt = 'Nevasca', en = 'Blizzard' },               icon = 'blizzard', color = '#d6e4ee', sev = 4, temp = -22, hpa = 985 },
    { id = 'groundblizzard', label = { pt = 'Ventania de neve', en = 'Ground blizzard' },icon = 'blizzard', color = '#c9dae6', sev = 3, temp = -18, hpa = 992 },
    { id = 'whiteout',       label = { pt = 'Branco total', en = 'Whiteout' },          icon = 'blizzard', color = '#f4f7f9', sev = 4, temp = -25, hpa = 980 },
    { id = 'sandstorm',      label = { pt = 'Tempestade de areia', en = 'Sandstorm' },  icon = 'sand',     color = '#d9a35b', sev = 3, temp = 6,   hpa = 1000 },
}

GCL_Presets = {
    { id = 'g_brigadeiro', kind = 'preset', label = { pt = 'Céu de Brigadeiro', en = 'Bluebird Sky' }, icon = 'sun', color = '#45c1e8',
      desc = { pt = 'Azul sem uma nuvem, sol firme e ar leve.', en = 'Deep blue, not a cloud, crisp air.' },
      a = 'highpressure', b = 'sunny', mix = 0.35, wind = 1.0, temp = 2, sev = 1, hpa = 1028 },
    { id = 'g_abafado', kind = 'preset', label = { pt = 'Tarde Abafada', en = 'Muggy Afternoon' }, icon = 'heat', color = '#f39a4b',
      desc = { pt = 'Calor parado e nuvens pesadas. Dá sede.', en = 'Still heat under heavy clouds. Thirsty weather.' },
      a = 'highpressure', b = 'overcast', mix = 0.35, wind = 0.5, temp = 6, thirst = 1, sev = 2, hpa = 1009 },
    { id = 'g_veranico', kind = 'preset', label = { pt = 'Chuva de Verão', en = 'Summer Shower' }, icon = 'cloudrain', color = '#5fb7d6',
      desc = { pt = 'Sol e chuva ao mesmo tempo. Passa rápido.', en = 'Sun and rain together. Over soon.' },
      a = 'sunny', b = 'shower', mix = 0.55, rain = 0.35, temp = 1, sev = 1, hpa = 1006 },
    { id = 'g_garoa', kind = 'preset', label = { pt = 'Garoa Fina', en = 'Fine Drizzle' }, icon = 'drizzle', color = '#8fb0c4',
      desc = { pt = 'Céu cinza e aquela garoa que não para.', en = 'Grey sky and a drizzle that never stops.' },
      a = 'overcast', b = 'drizzle', mix = 0.6, rain = 0.15, temp = -3, sev = 1, hpa = 1004 },
    { id = 'g_neblina', kind = 'preset', label = { pt = 'Neblina do Pântano', en = 'Bayou Fog' }, icon = 'fog', color = '#9fb5a8',
      desc = { pt = 'Névoa grossa e úmida subindo da água.', en = 'Thick, damp fog rising from the water.' },
      a = 'fog', b = 'misty', mix = 0.45, wind = 0.3, temp = -2, sev = 2, hpa = 1010 },
    { id = 'g_temporal', kind = 'preset', label = { pt = 'Temporal', en = 'Downpour' }, icon = 'storm', color = '#4a5fa8',
      desc = { pt = 'Chuva forte, vento e raios. Fique em casa.', en = 'Heavy rain, wind and lightning. Stay inside.' },
      a = 'thunderstorm', b = 'rain', mix = 0.3, rain = 1.0, wind = 12.0, bolt = 5, temp = -5, sev = 3, hpa = 988 },
    { id = 'g_frente_fria', kind = 'preset', label = { pt = 'Frente Fria', en = 'Cold Front' }, icon = 'cold', color = '#7fa7d8',
      desc = { pt = 'Vento gelado e chuva congelada. Agasalhe-se.', en = 'Icy wind and sleet. Wrap up.' },
      a = 'overcastdark', b = 'sleet', mix = 0.35, wind = 8.0, temp = -9, hunger = 1, sev = 2, hpa = 997 },
    { id = 'g_ventania', kind = 'preset', label = { pt = 'Ventania', en = 'Gale' }, icon = 'wind', color = '#9cc9c1',
      desc = { pt = 'Nuvens correndo e vento forte nas árvores.', en = 'Racing clouds and strong wind in the trees.' },
      a = 'clouds', b = 'overcast', mix = 0.3, wind = 16.0, temp = -2, sev = 2, hpa = 1001 },
    { id = 'g_calmaria', kind = 'preset', label = { pt = 'Calmaria pós-chuva', en = 'After the Rain' }, icon = 'cloudsun', color = '#a8d3c9',
      desc = { pt = 'O chão molhado, o ar limpo e o sol voltando.', en = 'Wet ground, clean air, sun coming back.' },
      a = 'clouds', b = 'misty', mix = 0.25, rain = 0.0, wind = 1.0, temp = -1, sev = 1, hpa = 1012 },
    { id = 'g_inverno', kind = 'preset', label = { pt = 'Inverno Rigoroso', en = 'Hard Winter' }, icon = 'snow', color = '#dbe9f5',
      desc = { pt = 'Neve caindo e o chão todo branco.', en = 'Falling snow and white ground.' },
      a = 'snow', b = 'blizzard', mix = 0.35, snow = 3, wind = 6.0, temp = -16, hunger = 1, sev = 3, hpa = 994 },
}

-- Eventos: climas especiais com duração, aviso automático e mecânicas
GCL_Events = {
    { id = 'ev_tempestade', kind = 'event', label = { pt = 'Tempestade Elétrica', en = 'Electric Storm' }, icon = 'bolt', color = '#8a6cff', dur = 20,
      desc = { pt = 'O céu acende: raios caindo por toda parte.', en = 'The sky lights up: lightning everywhere.' },
      news = { pt = 'Tempestade elétrica sobre a cidade! Fiquem longe de árvores e campos abertos.', en = 'Electric storm over town! Keep away from trees and open fields.' },
      a = 'thunderstorm', b = 'thunder', mix = 0.4, rain = 1.0, wind = 14.0, bolt = 12, temp = -5, sev = 4, hpa = 982 },
    { id = 'ev_calor', kind = 'event', label = { pt = 'Onda de Calor', en = 'Heat Wave' }, icon = 'heat', color = '#ff7a3d', dur = 45,
      desc = { pt = 'Sol de rachar: a sede vem muito mais rápido.', en = 'Scorching sun: thirst comes much faster.' },
      news = { pt = 'Onda de calor! Bebam bastante água e evitem o sol forte.', en = 'Heat wave! Drink plenty of water and avoid the midday sun.' },
      a = 'highpressure', b = 'sunny', mix = 0.5, wind = 0.2, temp = 12, thirst = 3, sev = 3, hpa = 1030 },
    { id = 'ev_polar', kind = 'event', label = { pt = 'Frente Polar', en = 'Polar Front' }, icon = 'cold', color = '#7fd3ff', dur = 30,
      desc = { pt = 'Frio de congelar e neve cobrindo tudo.', en = 'Freezing cold and snow covering everything.' },
      news = { pt = 'Frente polar chegando! Casacos, luvas e fogo aceso.', en = 'Polar front incoming! Coats, gloves and a lit fire.' },
      a = 'blizzard', b = 'snow', mix = 0.5, snow = 3, wind = 10.0, temp = -24, hunger = 2, sev = 4, hpa = 978 },
    { id = 'ev_neblina', kind = 'event', label = { pt = 'Neblina Misteriosa', en = 'Eerie Fog' }, icon = 'fog', color = '#9ab0a0', dur = 20,
      desc = { pt = 'Ninguém enxerga um palmo. Ótimo para mistérios.', en = 'You cannot see your own hand. Perfect for mysteries.' },
      news = { pt = 'Neblina densa cobre a cidade. Cuidado nas estradas.', en = 'Thick fog covers the town. Careful on the roads.' },
      a = 'fog', b = 'misty', mix = 0.25, wind = 0.0, temp = -3, tc = 'Smuggler1FOG', tcs = 0.6, sev = 2, hpa = 1009 },
    { id = 'ev_arcoiris', kind = 'event', label = { pt = 'Arco-íris', en = 'Rainbow' }, icon = 'rainbow', color = '#ff9ad5', dur = 8,
      desc = { pt = 'Depois da chuva, um arco-íris no céu.', en = 'After the rain, a rainbow in the sky.' },
      news = { pt = 'Olhem para o céu: arco-íris sobre a cidade!', en = 'Look up: a rainbow over town!' },
      a = 'clouds', b = 'sunny', mix = 0.6, rain = 0.0, tc = 'rainBowMod', tcs = 1.0, temp = 0, sev = 1, hpa = 1014 },
    { id = 'ev_ventania', kind = 'event', label = { pt = 'Vendaval', en = 'Windstorm' }, icon = 'wind', color = '#5fd0b5', dur = 15,
      desc = { pt = 'Rajadas fortíssimas, poeira e galhos voando.', en = 'Huge gusts, dust and flying branches.' },
      news = { pt = 'Vendaval! Amarrem os cavalos e fechem as janelas.', en = 'Windstorm! Tie up the horses and shut the windows.' },
      a = 'overcast', b = 'groundblizzard', mix = 0.0, wind = 22.0, temp = -3, sev = 3, hpa = 992 },
    { id = 'ev_furacao', kind = 'event', label = { pt = 'Furacão', en = 'Hurricane' }, icon = 'hurricane', color = '#5b4fd6', dur = 15,
      desc = { pt = 'O pior que o céu tem. Use com moderação.', en = 'The worst the sky has. Use sparingly.' },
      news = { pt = 'ALERTA MÁXIMO: furacão se aproximando! Procurem abrigo agora.', en = 'MAXIMUM ALERT: hurricane approaching! Take shelter now.' },
      a = 'hurricane', b = 'thunderstorm', mix = 0.3, rain = 1.0, wind = 26.0, bolt = 7, temp = -6, sev = 4, hpa = 960 },
    { id = 'ev_areia', kind = 'event', label = { pt = 'Tempestade de Areia', en = 'Dust Storm' }, icon = 'sand', color = '#e0a458', dur = 15,
      desc = { pt = 'Poeira cobrindo o sol e vento quente.', en = 'Dust covering the sun and hot wind.' },
      news = { pt = 'Tempestade de areia! Cubram o rosto e protejam os olhos.', en = 'Dust storm! Cover your faces and protect your eyes.' },
      a = 'sandstorm', b = 'highpressure', mix = 0.2, wind = 18.0, temp = 5, thirst = 1, tc = 'SANDSTORM', tcs = 0.7, sev = 3, hpa = 999 },
}

-- Modelos de semana (aba Semana → Modelos). Cada linha = ciclo de climas que se repete
-- (um por período). O gerador completa o resto com o automático.
GCL_Templates = {
    { id = 'sol',      label = { pt = 'Semana ensolarada', en = 'Sunny week' },       cycle = { 'sunny', 'g_brigadeiro', 'sunny', 'clouds', 'highpressure', 'sunny', 'clouds', 'sunny' } },
    { id = 'chuvosa',  label = { pt = 'Semana chuvosa', en = 'Rainy week' },          cycle = { 'overcast', 'g_garoa', 'rain', 'rain', 'g_calmaria', 'overcastdark', 'shower', 'drizzle' } },
    { id = 'verao',    label = { pt = 'Verão com pancadas', en = 'Summer storms' },   cycle = { 'sunny', 'g_abafado', 'g_veranico', 'g_calmaria', 'sunny', 'highpressure', 'g_temporal', 'g_calmaria' } },
    { id = 'fria',     label = { pt = 'Frente fria', en = 'Cold front' },             cycle = { 'clouds', 'g_ventania', 'g_frente_fria', 'g_frente_fria', 'sleet', 'overcast', 'fog', 'misty' } },
    { id = 'inverno',  label = { pt = 'Inverno na cidade', en = 'Winter in town' }, cycle = { 'snowlight', 'snow', 'g_inverno', 'snow', 'overcast', 'snowlight', 'fog', 'snow' } },
    { id = 'misterio', label = { pt = 'Semana de mistério', en = 'Mystery week' },    cycle = { 'g_neblina', 'fog', 'misty', 'overcastdark', 'g_neblina', 'thunder', 'fog', 'misty' } },
}

-- Períodos do dia do jogo (rótulos da programação)
GCL_Periods = {
    { from = 0,  label = { pt = 'Madrugada', en = 'Night' } },
    { from = 6,  label = { pt = 'Manhã', en = 'Morning' } },
    { from = 12, label = { pt = 'Tarde', en = 'Afternoon' } },
    { from = 18, label = { pt = 'Noite', en = 'Evening' } },
}
