/* ==========================================================================
   Garden Studios · Garden Clima — interface
   ========================================================================== */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Clima';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const esc = v => String(v ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const post = (name, data) => fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data || {}) }).then(r => r.json()).catch(() => ({}));
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const pad = n => String(Math.floor(n)).padStart(2, '0');

let LANG = 'pt';
const S = { open: null, d: null, view: null, st: null, clock: null, meta: null, temp: null, nowBase: 0, nowAt: 0, cfg: {}, sel: new Set(), day: 0, tc: [], fx: [] };

/* ---------------------------------------------------------------- textos */
const TX = {
  pt: {
    title: 'Clima', lead: 'Central de meteorologia e tempo: misture climas, programe a semana, dispare eventos, mande boletins e entregue a previsão para o jornal.',
    close: 'Fechar', gameTime: 'Hora do jogo', realTime: 'Brasília',
    nav_live: 'Ao vivo', nav_week: 'Semana', nav_timeline: 'Linha do tempo', nav_climates: 'Climas', nav_events: 'Eventos', nav_bulletins: 'Boletins', nav_news: 'Redação', nav_forecast: 'Previsão', nav_clock: 'Relógio', nav_log: 'Registro',
    src_plan: 'Programação', src_live: 'Ao vivo', src_event: 'Evento', temp: 'Temperatura', wind: 'Vento', rain: 'Chuva', pressure: 'Pressão', auto: 'Auto',
    transition: 'Transição', trTo: 'Mudando para', nextPeriods: 'Próximos períodos', now: 'Agora',
    mixT: 'Mistura de climas', mixE: 'dois climas do jogo ao mesmo tempo', tabMix: 'Misturar', tabReady: 'Climas prontos', climA: 'Clima A', climB: 'Clima B',
    fine: 'Ajustes finos', fixed: 'Fixo', snow: 'Neve no chão', tempAdj: 'Temperatura extra', bolts: 'Raios por minuto', none: 'Nada', little: 'Pouca', medium: 'Média', lots: 'Muita',
    trT: 'Transição', trHint: '%s min reais = %s do jogo', durT: 'Quanto tempo fica', dur_slot: 'Até o próximo período', dur_15: '15 min', dur_30: '30 min', dur_60: '1 hora', dur_fixed: 'Fixo',
    apply: 'Aplicar agora', test: 'Testar só para mim', saveAs: 'Salvar como clima', backPlan: 'Voltar à programação', liveOn: 'Ao vivo no ar', liveUntil: 'até %s', liveSlot: 'até o próximo período', liveFixed: 'fixo até você voltar',
    eventOn: 'Evento em andamento', ends: 'termina em %s', stop: 'Encerrar', by: 'por %s',
    season: 'Estação', regen: 'Gerar automáticos de novo', regenAsk: 'Isso sorteia de novo todos os períodos automáticos daqui para frente (os feitos à mão ficam). Edições do jornal já publicadas podem ficar diferentes. Continuar?',
    templates: 'Modelos', copyDay: 'Copiar dia', selDay: 'Selecionar dia', clearSel: 'Limpar seleção', realHour: 'Hora real', gameDay: 'dia %s',
    brushT: 'Pincel', brushE: '%s selecionado(s)', schedule: 'Programar seleção', toAuto: 'Voltar ao automático', selHint: 'Clique e arraste nas células para selecionar. Shift + clique pega um intervalo. Clique na hora para pegar a linha toda.',
    legManual: 'feito à mão', legEvent: 'evento', legNow: 'agora', keepManual: 'manter os feitos à mão', applyTo: 'Aplicar em', copyTo: 'Copiar este dia para',
    all: 'Todos', native: 'Do jogo', preset: 'Garden', custom: 'Meus', event: 'Eventos', search: 'Procurar clima...',
    tlT: 'Próximas 6 horas', tlE: 'cada bloco = um período do jogo', changes: 'Mudanças programadas', inMin: 'em %s', at: 'às %s', game: 'jogo %s', manual: 'à mão', autoT: 'automático',
    quickT: 'Agendar mudança', quickE: '"em 1 hora vai mudar para..."', inDelay: 'Daqui a', unitMin: 'min', unitH: 'horas', changeTo: 'Mudar para', forP: 'Por quantos períodos', schedBtn: 'Agendar', quickPrev: 'Começa às %s de Brasília · %s do jogo',
    cNew: 'Novo clima', cEmpty: 'Escolha um clima na lista para ver os detalhes, ou crie um novo do zero.', namePt: 'Nome (PT)', nameEn: 'Nome (EN)', descPt: 'Descrição (PT)', descEn: 'Descrição (EN)',
    icon: 'Ícone', color: 'Cor', mix: 'Mistura', sev: 'Nível', sev1: 'Calmo', sev2: 'Atenção', sev3: 'Alerta', sev4: 'Perigo', hpa: 'Pressão (barômetro)', thirst: 'Sede extra / min', hunger: 'Fome extra / min',
    tc: 'Filtro de cor (timecycle)', tcs: 'Força do filtro', fx: 'Efeito de tela (postfx)', dur: 'Duração como evento (min)', newsPt: 'Aviso automático (PT)', newsEn: 'Aviso automático (EN)', effects: 'Efeitos', look: 'Visual',
    save: 'Salvar', del: 'Apagar', dup: 'Duplicar para editar', readonly: 'Clima de fábrica: duplique para criar o seu.', copyOf: '%s (cópia)', delAsk: 'Apagar este clima?',
    evRandom: 'Eventos aleatórios', evRandomH: 'sorteia um evento por hora real (chance no config)', alerts: 'Alertas automáticos', alertsH: 'boletim sozinho antes de clima perigoso', alertLv: 'Avisar a partir de', alertMin: 'Antecedência',
    duration: 'Duração', announce: 'Avisar a cidade', fire: 'Disparar agora', planIt: 'Programar na semana',
    kind_boletim: 'Boletim', kind_alerta: 'Alerta', kind_urgente: 'Urgente', kind_noticia: 'Notícia', bTitle: 'Título', bText: 'Mensagem', attach: 'Anexar previsão', noAttach: 'Sem', periods: '%s períodos',
    publish: 'Publicar para a cidade', preview: 'Como a cidade vê', history: 'Histórico', quickTpl: 'Prontos', noneYet: 'Nada por aqui ainda.',
    tpl_bomdia: 'Bom dia', tpl_chuva: 'Chuva chegando', tpl_frio: 'Frio', tpl_calor: 'Calor', tpl_tempestade: 'Tempestade', tpl_firme: 'Tempo firme',
    fcT: 'Previsão da semana', fcE: 'o "spoiler" para a redação', acc: '%s%% de acerto', headline: 'Manchete', subtitle: 'Linha fina', column: 'Texto da edição', seePaper: 'Ver como jornal', pubEd: 'Publicar edição',
    editions: 'Edições', print: 'Imprimir', copies: 'exemplares', each: '%s cada', view: 'Ver', inclDays: 'Dias que vão no jornal',
    clockT: 'Relógio do jogo', mode: 'Modo', m_brasilia24: '1h real = 24h', m_real: 'Igual a Brasília', m_custom: 'Personalizado', scaleL: 'Segundos do jogo por segundo real', applyMode: 'Aplicar modo',
    jump: 'Pular para', jumpBtn: 'Pular', freeze: 'Congelar a hora', freezeH: 'o relógio para até você soltar', align: 'Realinhar', alignH: 'volta ao padrão: hora do jogo %s quando o relógio real vira', reset: 'Restaurar padrão',
    bridge: 'Scripts de fora podem mudar o clima', bridgeH: 'ex.: chuva do rsg-essentials antes do restart', convT: 'Conversão', convH: 'Cada hora real é um dia inteiro no jogo. Cada período de %s min = %s horas do jogo.',
    logT: 'Registro', dow: ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'], dowL: ['Domingo', 'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado'],
    months: ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'], monS: ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'],
    p1: 'Madrugada', p2: 'Manhã', p3: 'Tarde', p4: 'Noite', rp1: 'Madrugada', rp2: 'Manhã', rp3: 'Tarde', rp4: 'Noite', today: 'Hoje', tomorrow: 'Amanhã',
    // jogador e itens
    tempoT: 'Tempo', lastB: 'Últimos boletins', todayFc: 'Previsão de hoje', fromPaper: 'segundo a %s', buyPaper: 'Para ver a previsão da semana, compre o jornal.', edition: 'Edição nº %s',
    baroT: 'Barômetro', baroLead: 'A agulha mostra a pressão do ar. Pressão caindo = tempo virando.', up: 'Subindo: tempo melhorando', down: 'Caindo: tempo piorando', flat: 'Estável',
    b_storm: 'Tempestade', b_rain: 'Chuva', b_change: 'Variável', b_fair: 'Bom tempo', b_dry: 'Muito seco',
    thermoT: 'Termômetro', feels: 'Sensação', f1: 'Congelando', f2: 'Muito frio', f3: 'Frio', f4: 'Fresco', f5: 'Agradável', f6: 'Quente', f7: 'Muito quente', f8: 'Escaldante', inside: 'Você está num lugar fechado.',
    almT: 'Almanaque do Fazendeiro', moon: 'Lua', sunrise: 'Nascer do sol', sunset: 'Pôr do sol', lore: 'Dito do dia', moonN: ['Lua nova', 'Lua crescente', 'Quarto crescente', 'Crescente gibosa', 'Lua cheia', 'Minguante gibosa', 'Quarto minguante', 'Lua minguante'],
    lores: ['Céu vermelho ao entardecer, dia bonito vai amanhecer.', 'Quando a andorinha voa baixo, a chuva vem logo abaixo.', 'Lua com anel, chuva no quartel.', 'Névoa no vale, sol que sobe e vale.', 'Formiga de asa no ar, chuva vai chegar.', 'Vento que vira para o sul traz o céu mais azul.', 'Galo que canta fora de hora anuncia tempo de fora.', 'Fumaça que desce ao chão, chuva na estação.'],
    news: 'Jornal', editionN: 'Edição nº %s', weatherSec: 'Previsão do Tempo', warnEv: 'Atenção: %s previsto(a)!', rainP: 'chuva %s%%',
    inGame: 'No jogo', k_b: 'Boletim meteorológico', k_a: 'Alerta meteorológico', k_u: 'Urgente', k_n: 'Notícia do tempo', localMode: 'Cena local ativa (o clima do servidor está pausado só para você)',
  },
  en: {
    title: 'Weather', lead: 'Weather and time center: mix weathers, schedule the week, fire events, send bulletins and hand the forecast to the newspaper.',
    close: 'Close', gameTime: 'Game time', realTime: 'Brasília',
    nav_live: 'Live', nav_week: 'Week', nav_timeline: 'Timeline', nav_climates: 'Climates', nav_events: 'Events', nav_bulletins: 'Bulletins', nav_news: 'Newsroom', nav_forecast: 'Forecast', nav_clock: 'Clock', nav_log: 'Log',
    src_plan: 'Schedule', src_live: 'Live', src_event: 'Event', temp: 'Temperature', wind: 'Wind', rain: 'Rain', pressure: 'Pressure', auto: 'Auto',
    transition: 'Transition', trTo: 'Changing to', nextPeriods: 'Next periods', now: 'Now',
    mixT: 'Weather mixer', mixE: 'two game weathers at once', tabMix: 'Mix', tabReady: 'Ready climates', climA: 'Weather A', climB: 'Weather B',
    fine: 'Fine tuning', fixed: 'Fixed', snow: 'Snow on ground', tempAdj: 'Extra temperature', bolts: 'Lightning per minute', none: 'None', little: 'Light', medium: 'Medium', lots: 'Heavy',
    trT: 'Transition', trHint: '%s real min = %s in game', durT: 'How long it stays', dur_slot: 'Until next period', dur_15: '15 min', dur_30: '30 min', dur_60: '1 hour', dur_fixed: 'Fixed',
    apply: 'Apply now', test: 'Preview just for me', saveAs: 'Save as climate', backPlan: 'Back to schedule', liveOn: 'Live on air', liveUntil: 'until %s', liveSlot: 'until next period', liveFixed: 'fixed until you go back',
    eventOn: 'Event running', ends: 'ends in %s', stop: 'Stop', by: 'by %s',
    season: 'Season', regen: 'Roll automatic again', regenAsk: 'This re-rolls every automatic period from now on (hand-made ones stay). Already published newspaper editions may not match anymore. Continue?',
    templates: 'Templates', copyDay: 'Copy day', selDay: 'Select day', clearSel: 'Clear selection', realHour: 'Real hour', gameDay: 'day %s',
    brushT: 'Brush', brushE: '%s selected', schedule: 'Schedule selection', toAuto: 'Back to automatic', selHint: 'Click and drag over cells to select. Shift + click picks a range. Click the hour to take the whole row.',
    legManual: 'hand-made', legEvent: 'event', legNow: 'now', keepManual: 'keep hand-made periods', applyTo: 'Apply to', copyTo: 'Copy this day to',
    all: 'All', native: 'Game', preset: 'Garden', custom: 'Mine', event: 'Events', search: 'Search weather...',
    tlT: 'Next 6 hours', tlE: 'each block = one game period', changes: 'Scheduled changes', inMin: 'in %s', at: 'at %s', game: 'game %s', manual: 'by hand', autoT: 'automatic',
    quickT: 'Schedule a change', quickE: '"in 1 hour it turns into..."', inDelay: 'In', unitMin: 'min', unitH: 'hours', changeTo: 'Change to', forP: 'For how many periods', schedBtn: 'Schedule', quickPrev: 'Starts at %s Brasília · %s in game',
    cNew: 'New climate', cEmpty: 'Pick a climate on the list to see it, or create a new one from scratch.', namePt: 'Name (PT)', nameEn: 'Name (EN)', descPt: 'Description (PT)', descEn: 'Description (EN)',
    icon: 'Icon', color: 'Color', mix: 'Mix', sev: 'Level', sev1: 'Calm', sev2: 'Watch', sev3: 'Alert', sev4: 'Danger', hpa: 'Pressure (barometer)', thirst: 'Extra thirst / min', hunger: 'Extra hunger / min',
    tc: 'Color filter (timecycle)', tcs: 'Filter strength', fx: 'Screen effect (postfx)', dur: 'Duration as event (min)', newsPt: 'Auto warning (PT)', newsEn: 'Auto warning (EN)', effects: 'Effects', look: 'Look',
    save: 'Save', del: 'Delete', dup: 'Duplicate to edit', readonly: 'Built-in climate: duplicate it to make your own.', copyOf: '%s (copy)', delAsk: 'Delete this climate?',
    evRandom: 'Random events', evRandomH: 'rolls an event every real hour (chance in config)', alerts: 'Automatic alerts', alertsH: 'bulletin by itself before dangerous weather', alertLv: 'Warn from', alertMin: 'Notice',
    duration: 'Duration', announce: 'Warn the town', fire: 'Fire now', planIt: 'Schedule in the week',
    kind_boletim: 'Bulletin', kind_alerta: 'Alert', kind_urgente: 'Urgent', kind_noticia: 'News', bTitle: 'Title', bText: 'Message', attach: 'Attach forecast', noAttach: 'None', periods: '%s periods',
    publish: 'Publish to the town', preview: 'What the town sees', history: 'History', quickTpl: 'Ready-made', noneYet: 'Nothing here yet.',
    tpl_bomdia: 'Good morning', tpl_chuva: 'Rain coming', tpl_frio: 'Cold', tpl_calor: 'Heat', tpl_tempestade: 'Storm', tpl_firme: 'Fair weather',
    fcT: 'Week forecast', fcE: 'the newsroom "spoiler"', acc: '%s%% accurate', headline: 'Headline', subtitle: 'Subhead', column: 'Edition text', seePaper: 'See as newspaper', pubEd: 'Publish edition',
    editions: 'Editions', print: 'Print', copies: 'copies', each: '%s each', view: 'View', inclDays: 'Days in the newspaper',
    clockT: 'Game clock', mode: 'Mode', m_brasilia24: '1 real h = 24 h', m_real: 'Same as Brasília', m_custom: 'Custom', scaleL: 'Game seconds per real second', applyMode: 'Apply mode',
    jump: 'Jump to', jumpBtn: 'Jump', freeze: 'Freeze time', freezeH: 'the clock stops until you release it', align: 'Realign', alignH: 'back to default: game hour %s when the real clock turns', reset: 'Restore default',
    bridge: 'Outside scripts can change the weather', bridgeH: 'e.g. rsg-essentials rain before restart', convT: 'Conversion', convH: 'Every real hour is a whole day in game. Each %s-min period = %s game hours.',
    logT: 'Log', dow: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'], dowL: ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'],
    months: ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'], monS: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    p1: 'Night', p2: 'Morning', p3: 'Afternoon', p4: 'Evening', rp1: 'Late night', rp2: 'Morning', rp3: 'Afternoon', rp4: 'Evening', today: 'Today', tomorrow: 'Tomorrow',
    tempoT: 'Weather', lastB: 'Latest bulletins', todayFc: "Today's forecast", fromPaper: 'according to the %s', buyPaper: "Buy the newspaper to see the week's forecast.", edition: 'Edition #%s',
    baroT: 'Barometer', baroLead: 'The needle shows the air pressure. Falling pressure = weather turning.', up: 'Rising: weather improving', down: 'Falling: weather getting worse', flat: 'Steady',
    b_storm: 'Stormy', b_rain: 'Rain', b_change: 'Change', b_fair: 'Fair', b_dry: 'Very dry',
    thermoT: 'Thermometer', feels: 'Feels', f1: 'Freezing', f2: 'Very cold', f3: 'Cold', f4: 'Cool', f5: 'Pleasant', f6: 'Warm', f7: 'Hot', f8: 'Scorching', inside: 'You are indoors.',
    almT: "Farmer's Almanac", moon: 'Moon', sunrise: 'Sunrise', sunset: 'Sunset', lore: 'Saying of the day', moonN: ['New moon', 'Waxing crescent', 'First quarter', 'Waxing gibbous', 'Full moon', 'Waning gibbous', 'Last quarter', 'Waning crescent'],
    lores: ['Red sky at night, sailor’s delight.', 'Swallows flying low, rain will soon show.', 'Ring around the moon, rain is coming soon.', 'Fog in the valley, fair skies to rally.', 'When ants take wing, rain they bring.', 'Wind turning south brings a bluer sky.', 'A rooster crowing at odd hours calls for showers.', 'Smoke that hugs the ground, rain is bound.'],
    news: 'Newspaper', editionN: 'Edition #%s', weatherSec: 'Weather Forecast', warnEv: 'Warning: %s expected!', rainP: 'rain %s%%',
    inGame: 'In game', k_b: 'Weather bulletin', k_a: 'Weather alert', k_u: 'Urgent', k_n: 'Weather news', localMode: 'Local scene active (server weather paused just for you)',
  },
};
const t = (k, ...a) => { let s = (TX[LANG] && TX[LANG][k]) ?? TX.pt[k] ?? k; a.forEach(v => { s = String(s).replace('%s', v); }); return String(s).replace('%%', '%'); };
const tl = k => (TX[LANG] && TX[LANG][k]) || TX.pt[k];
const L = o => (o && typeof o === 'object') ? (o[LANG] ?? o.pt ?? o.en ?? '') : (o ?? '');

/* ---------------------------------------------------------------- ícones (desenho próprio) */
const CL = 'M7 18h10.5a4 4 0 0 0 .4-7.98A6 6 0 0 0 6.3 10.6 3.8 3.8 0 0 0 7 18Z';
const CLU = 'M7 14h10.5a3.6 3.6 0 0 0 .4-7.18A5.5 5.5 0 0 0 6.6 7 3.5 3.5 0 0 0 7 14Z';
const ICONS = {
  sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2.5v2M12 19.5v2M4.6 4.6l1.4 1.4M18 18l1.4 1.4M2.5 12h2M19.5 12h2M4.6 19.4 6 18M18 6l1.4-1.4"/>',
  cloudsun: '<path d="M8 3.5v1.3M3.6 5.3l.9.9M2.5 9.6h1.3M11.6 6.2l.9-.9"/><path d="M5.6 11.2A3.4 3.4 0 0 1 11.3 8"/><path d="' + CL + '"/>',
  cloud: '<path d="' + CL + '"/>',
  clouds: '<path d="M9.5 9.3A5 5 0 0 1 18.8 8a3.3 3.3 0 0 1 1.2 6.3"/><path d="M6 20h8.5a3.4 3.4 0 0 0 .3-6.8 5 5 0 0 0-9.6.4A3.2 3.2 0 0 0 6 20Z"/>',
  fog: '<path d="M7 11h10.5a3.6 3.6 0 0 0 .4-7.18A5.5 5.5 0 0 0 6.6 4 3.5 3.5 0 0 0 7 11Z"/><path d="M3 15h18M5 18.5h14M7 22h10"/>',
  drizzle: '<path d="' + CLU + '"/><path d="M8 17.5v.5M12 18.5v.5M16 17.5v.5M10 21v.5M14 21v.5"/>',
  rain: '<path d="' + CLU + '"/><path d="m8 17-1 3M12 17l-1 4M16 17l-1 3"/>',
  cloudrain: '<path d="M7.5 2.8v1M3.8 4.5l.7.7M2.5 8h1"/><path d="M5.2 9.7A3 3 0 0 1 10 6.6"/><path d="' + CLU + '"/><path d="m9 17-1 3M13 17l-1 3M17 17l-1 3"/>',
  storm: '<path d="' + CLU + '"/><path d="m12.5 14-2.5 4h3.5l-2 4"/>',
  bolt: '<path d="M13 2 4.5 13.5H11L10 22l8.5-11.5H12L13 2Z"/>',
  hurricane: '<circle cx="12" cy="12" r="2.4"/><path d="M12 4.5c-6 0-9 4-9 7.5M12 19.5c6 0 9-4 9-7.5M19 6.5A9 9 0 0 0 9.6 5M5 17.5a9 9 0 0 0 9.4 1.5"/>',
  hail: '<path d="' + CLU + '"/><circle cx="8" cy="18.5" r="1"/><circle cx="12" cy="20.5" r="1"/><circle cx="16" cy="18.5" r="1"/>',
  sleet: '<path d="' + CLU + '"/><path d="m8 17-1 3M16 17l-1 3"/><circle cx="12" cy="19" r="1"/>',
  snow: '<path d="M12 2.5v19M3.8 7.2l16.4 9.6M3.8 16.8l16.4-9.6"/><path d="m9.5 4 2.5 2 2.5-2M9.5 20l2.5-2 2.5 2M4.3 10.4l3.1-.6-1-3M19.7 13.6l-3.1.6 1 3M4.3 13.6l3.1.6-1 3M19.7 10.4l-3.1-.6 1-3"/>',
  blizzard: '<path d="M3 7h10a2.5 2.5 0 1 0-2.5-2.5M3 11h15a2.5 2.5 0 1 1-2.5 2.5"/><path d="M6 17v4M4 19h4M14 18v4M12 20h4"/>',
  sand: '<path d="M3 8h11a2.5 2.5 0 1 0-2.5-2.5M3 12h15a2.5 2.5 0 1 1-2.5 2.5M3 16h7"/><circle cx="14" cy="20" r=".6"/><circle cx="18" cy="18.5" r=".6"/><circle cx="7" cy="20" r=".6"/>',
  wind: '<path d="M3 8h11a3 3 0 1 0-3-3M3 12h15.5a3 3 0 1 1-3 3M3 16h8"/>',
  heat: '<path d="M10 14.5V5a2 2 0 0 1 4 0v9.5a4 4 0 1 1-4 0Z"/><path d="M12 9v7"/><path d="M18.5 4.5l1.5-1M19.5 9H21M18.5 13.5l1.5 1"/>',
  cold: '<path d="M8 14.5V5a2 2 0 0 1 4 0v9.5a4 4 0 1 1-4 0Z"/><path d="M10 11v5"/><path d="M18 3v8M15 5l6 4M21 5l-6 4"/>',
  rainbow: '<path d="M2.5 18a9.5 9.5 0 0 1 19 0"/><path d="M6 18a6 6 0 0 1 12 0"/><path d="M9.5 18a2.5 2.5 0 0 1 5 0"/>',
  mix: '<circle cx="9" cy="12" r="6"/><circle cx="15" cy="12" r="6"/>',
  moon: '<path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5Z"/>',
  live: '<circle cx="12" cy="12" r="2"/><path d="M8.2 8.2a5.4 5.4 0 0 0 0 7.6M15.8 8.2a5.4 5.4 0 0 1 0 7.6M5.3 5.3a9.5 9.5 0 0 0 0 13.4M18.7 5.3a9.5 9.5 0 0 1 0 13.4"/>',
  cal: '<rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/><path d="M8 14h2M12 14h2M16 14h.01M8 17h2"/>',
  timeline: '<path d="M3 12h18"/><circle cx="7" cy="12" r="2"/><circle cx="14" cy="12" r="2"/><path d="M7 6v4M14 14v4M20 9v6"/>',
  palette: '<path d="M12 3a9 9 0 1 0 0 18c1.2 0 1.8-.9 1.5-1.9-.4-1.3.5-2.6 1.9-2.6H17a4 4 0 0 0 4-4c0-5-4-9.5-9-9.5Z"/><circle cx="7.5" cy="11" r="1"/><circle cx="10" cy="7" r="1"/><circle cx="15" cy="7.5" r="1"/>',
  spark: '<path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8L12 3ZM19 16l.8 2.2L22 19l-2.2.8L19 22l-.8-2.2L16 19l2.2-.8L19 16Z"/>',
  mega: '<path d="M3 10v4a1 1 0 0 0 1 1h3l6 4V5L7 9H4a1 1 0 0 0-1 1Z"/><path d="M17 8.5a5 5 0 0 1 0 7M19.5 6a8.5 8.5 0 0 1 0 12"/>',
  news: '<path d="M4 5h13v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V5Z"/><path d="M17 9h3v10a2 2 0 0 1-2 2"/><path d="M7 9h7M7 12.5h7M7 16h4"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3.5 2"/>',
  list: '<path d="M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01"/>',
  x: '<path d="M6 6l12 12M18 6 6 18"/>', check: '<path d="M5 12.5l4.5 4.5L19 7"/>', plus: '<path d="M12 5v14M5 12h14"/>',
  play: '<path d="M7 4.5v15L19 12 7 4.5Z"/>', stop: '<rect x="6" y="6" width="12" height="12" rx="2"/>',
  copy: '<rect x="8" y="8" width="12" height="12" rx="2.5"/><path d="M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2"/>',
  wand: '<path d="m4 20 11-11M14 4v2M19 9h2M17.5 5.5 19 4M17.5 12.5 19 14M12.5 5.5 11 4"/>',
  trash: '<path d="M4 7h16M10 11v6M14 11v6M6 7l1 12a2 2 0 0 0 2 2h6a2 2 0 0 0 2-2l1-12M9 7V4h6v3"/>',
  eye: '<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12Z"/><circle cx="12" cy="12" r="3"/>',
  thermo: '<path d="M10 14.5V5a2 2 0 0 1 4 0v9.5a4 4 0 1 1-4 0Z"/><path d="M12 10v6"/>',
  gauge: '<path d="M4 18a8 8 0 1 1 16 0"/><path d="m12 18 4-6"/>',
  book: '<path d="M4 5.5A2.5 2.5 0 0 1 6.5 3H20v15H6.5A2.5 2.5 0 0 0 4 20.5v-15Z"/><path d="M4 20.5A2.5 2.5 0 0 0 6.5 23H20v-5"/>',
  sunrise: '<path d="M4 18h16M7 14a5 5 0 0 1 10 0M12 4v4M9.5 6.5 12 4l2.5 2.5M3.5 11l1.4 1M20.5 11l-1.4 1"/>',
  sunset: '<path d="M4 18h16M7 14a5 5 0 0 1 10 0M12 4v4M9.5 5.5 12 8l2.5-2.5M3.5 11l1.4 1M20.5 11l-1.4 1"/>',
  refresh: '<path d="M20 12a8 8 0 1 1-2.3-5.6M20 4v4.5h-4.5"/>', arrow: '<path d="M5 12h14M13 6l6 6-6 6"/>',
  up: '<path d="M12 19V5M6 11l6-6 6 6"/>', down: '<path d="M12 5v14M6 13l6 6 6-6"/>', flat: '<path d="M5 12h14M13 6l6 6-6 6"/>',
  lock: '<rect x="5" y="11" width="14" height="10" rx="2.5"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>', drop: '<path d="M12 3s6.5 7 6.5 11.5a6.5 6.5 0 0 1-13 0C5.5 10 12 3 12 3Z"/>',
  bell: '<path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15L6 16Z"/><path d="M10 21h4"/>',
};
const ic = (n, cls) => `<svg viewBox="0 0 24 24"${cls ? ` class="${cls}"` : ''}>${ICONS[n] || ICONS.cloud}</svg>`;
const WEATHER_ICONS = ['sun', 'cloudsun', 'cloud', 'clouds', 'fog', 'drizzle', 'rain', 'cloudrain', 'storm', 'bolt', 'hurricane', 'hail', 'sleet', 'snow', 'blizzard', 'sand', 'wind', 'heat', 'cold', 'rainbow', 'moon', 'mix'];
const SWATCH = ['#f2c14e', '#ff9a3d', '#ff5a6a', '#ff9ad5', '#8a6cff', '#5a4f9a', '#4f8db3', '#2bb5d8', '#5fd0b5', '#9fb5a8', '#9aa5ae', '#dbe9f5'];

/* climas do jogo (para nomes sem o catálogo) */
const NAT = {
  sunny: ['Ensolarado', 'Sunny', '#f2c14e', 'sun'], highpressure: ['Céu limpo', 'Clear sky', '#ffd36b', 'sun'], clouds: ['Poucas nuvens', 'Partly cloudy', '#b9d4e3', 'cloudsun'],
  overcast: ['Nublado', 'Overcast', '#9aa5ae', 'cloud'], overcastdark: ['Nublado escuro', 'Dark overcast', '#6f7b85', 'clouds'], misty: ['Névoa', 'Mist', '#c7d0d6', 'fog'], fog: ['Neblina', 'Fog', '#a9b3ba', 'fog'],
  drizzle: ['Garoa', 'Drizzle', '#8fb8cf', 'drizzle'], shower: ['Pancadas de chuva', 'Showers', '#6fa3c2', 'rain'], rain: ['Chuva', 'Rain', '#4f8db3', 'rain'], thunder: ['Trovoadas', 'Thunder', '#7b6fb3', 'storm'],
  thunderstorm: ['Tempestade', 'Thunderstorm', '#5a4f9a', 'storm'], hurricane: ['Furacão', 'Hurricane', '#3d3570', 'hurricane'], hail: ['Granizo', 'Hail', '#a6c7dd', 'hail'], sleet: ['Chuva congelada', 'Sleet', '#a9cbe0', 'sleet'],
  snowlight: ['Neve fraca', 'Light snow', '#dfeaf2', 'snow'], snow: ['Neve', 'Snow', '#eef4f8', 'snow'], blizzard: ['Nevasca', 'Blizzard', '#d6e4ee', 'blizzard'], groundblizzard: ['Ventania de neve', 'Ground blizzard', '#c9dae6', 'blizzard'],
  whiteout: ['Branco total', 'Whiteout', '#f4f7f9', 'blizzard'], sandstorm: ['Tempestade de areia', 'Sandstorm', '#d9a35b', 'sand'],
};
const NAT_IDS = Object.keys(NAT);
const natL = id => NAT[id] ? NAT[id][LANG === 'en' ? 1 : 0] : id;
const cat = id => (S.catMap && S.catMap[id]) || (NAT[id] ? { id, label: { pt: NAT[id][0], en: NAT[id][1] }, color: NAT[id][2], icon: NAT[id][3], kind: 'native', a: id, b: id, mix: 0, sev: 1 } : { id, label: id, color: '#9aa5ae', icon: 'cloud', sev: 1 });
const hexRgb = h => { h = String(h || '#999').replace('#', ''); if (h.length === 3) h = h.split('').map(c => c + c).join(''); const n = parseInt(h, 16) || 0; return [(n >> 16) & 255, (n >> 8) & 255, n & 255]; };
const tint = (h, a) => { const [r, g, b] = hexRgb(h); return `rgba(${r},${g},${b},${a})`; };
const shade = (h, k, to = [11, 18, 34]) => { const [r, g, b] = hexRgb(h); const m = (x, y) => Math.round(x + (y - x) * k); return `rgb(${m(r, to[0])},${m(g, to[1])},${m(b, to[2])})`; };
const cvars = c => `--c:${c};--ct:${tint(c, .22)};--ct2:${tint(c, .5)}`;
const wi = (d, cls = 'wi') => `<i class="${cls}" style="${cvars(d.color || '#999')}">${ic(d.icon)}</i>`;

/* ---------------------------------------------------------------- tempo (igual ao Lua) */
const nowEpoch = () => S.nowBase ? S.nowBase + (performance.now() - S.nowAt) / 1000 : Date.now() / 1000;
const utc = c => (c && c.utc != null) ? c.utc : -3;
const brt = (e, c) => Math.floor(e + utc(c) * 3600);
const slotLen = () => (S.cfg.slotMin || 15) * 60;
const slotOf = (e, c) => Math.floor(brt(e, c) / slotLen());
const slotStart = (s, c) => s * slotLen() - utc(c) * 3600;
const scaleOf = c => c.mode === 'real' ? 1 : (c.mode === 'custom' ? Math.max(.01, +c.scale || 24) : 24);
const gameAbs = (e, c) => c.frozen ? Math.floor(c.fAbs || 0) : Math.floor(brt(e, c) * scaleOf(c) + (c.off || 0));
const gameHMS = (e, c) => { const s = ((gameAbs(e, c) % 86400) + 86400) % 86400; return [Math.floor(s / 3600), Math.floor(s / 60) % 60, s % 60]; };
const gameDayIdx = (e, c) => Math.floor(gameAbs(e, c) / 86400);
const DIM = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
const dim = (y, m) => (m === 2 && ((y % 4 === 0 && y % 100 !== 0) || y % 400 === 0)) ? 29 : DIM[m - 1];
function dateAdd(y, m, d, n) {
  n = Math.floor(n || 0);
  while (n > 0) { const left = dim(y, m) - d; if (n <= left) { d += n; n = 0; } else { n -= left + 1; d = 1; m++; if (m > 12) { m = 1; y++; } } }
  while (n < 0) { if (-n < d) { d += n; n = 0; } else { n += d; m--; if (m < 1) { m = 12; y--; } d = dim(y, m); } }
  return [y, m, d];
}
const dow = (y, m, d) => { const tt = [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]; if (m < 3) y--; return (y + Math.floor(y / 4) - Math.floor(y / 100) + Math.floor(y / 400) + tt[m - 1] + d) % 7; };
const gameDate = (e, c) => { const k = c.cal || {}; return dateAdd(k.y || 1899, k.m || 6, k.d || 1, gameDayIdx(e, c) - (k.idx0 || 0)); };
const realHM = (e, c) => { const s = ((brt(e, c) % 86400) + 86400) % 86400; return [Math.floor(s / 3600), Math.floor(s / 60) % 60, s % 60]; };
const realDay = (e, c) => Math.floor(brt(e, c) / 86400);
const realDate = day => dateAdd(1970, 1, 1, day);
const gLabel = (e, c) => { const [h, m] = gameHMS(e, c); return `${pad(h)}:${pad(m)}`; };
const rLabel = (e, c) => { const [h, m] = realHM(e, c); return `${pad(h)}:${pad(m)}`; };
const periodOf = h => h < 6 ? 1 : h < 12 ? 2 : h < 18 ? 3 : 4;
const gDateL = (e, c, long) => { const [y, m, d] = gameDate(e, c); return long ? `${tl('dowL')[dow(y, m, d)]}, ${d} ${LANG === 'en' ? '' : 'de '}${tl('months')[m - 1]}${LANG === 'en' ? ',' : ' de'} ${y}` : `${d} ${tl('monS')[m - 1]}`; };
const fmtDur = s => { s = Math.max(0, Math.floor(s)); const h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60; return h ? `${h}h${pad(m)}` : `${m} min`; };
const fmtIn = s => { s = Math.max(0, s); return s < 3600 ? `${Math.max(1, Math.round(s / 60))} min` : `${Math.floor(s / 3600)}h${pad(Math.round(s / 60) % 60)}`; };
const gameSpan = mins => { const g = mins * scaleOf(S.clock || { mode: 'brasilia24' }); return g >= 60 ? `${Math.round(g / 6) / 10} h` : `${Math.round(g)} min`; };
const fmtAt = at => { const d = new Date(at * 1000); return `${pad(d.getDate())}/${pad(d.getMonth() + 1)} ${pad(d.getHours())}:${pad(d.getMinutes())}`; };

/* ---------------------------------------------------------------- toasts e som */
function toast(msg, kind) {
  const el = document.createElement('div');
  el.className = `toast ${kind || ''}`; el.textContent = msg;
  $('#toasts').appendChild(el);
  setTimeout(() => el.classList.add('out'), 3200); setTimeout(() => el.remove(), 3600);
}
let AC = null;
function bell(urgent) {
  try {
    AC = AC || new (window.AudioContext || window.webkitAudioContext)();
    const notes = urgent ? [880, 660, 880, 660] : [784, 1046];
    notes.forEach((f, i) => {
      const o = AC.createOscillator(), g = AC.createGain();
      o.type = 'sine'; o.frequency.value = f;
      const t0 = AC.currentTime + i * .22;
      g.gain.setValueAtTime(0, t0); g.gain.linearRampToValueAtTime(.12, t0 + .02); g.gain.exponentialRampToValueAtTime(.001, t0 + .9);
      o.connect(g).connect(AC.destination); o.start(t0); o.stop(t0 + 1);
    });
  } catch (e) { }
}

/* ---------------------------------------------------------------- ações */
async function act(name, data) {
  const r = await post('act', { name, data });
  if (r && r.role && r.ok !== false) { setData(r); render(); }
  if (r && !S.isGame && r.msg) toast(r.msg, r.kind || (r.ok === false ? 'error' : 'info'));
  return r || {};
}
const arr = v => Array.isArray(v) ? v : (v && typeof v === 'object' ? Object.values(v) : []);
function setData(d) {
  ['catalog', 'plan', 'forecast', 'bulletins', 'editions', 'logs', 'templates', 'seasons'].forEach(k => { if (d[k] != null) d[k] = arr(d[k]); });
  (d.forecast || []).forEach(D => { D.periods = arr(D.periods); D.events = arr(D.events); });
  S.d = d;
  S.cfg = Object.assign(S.cfg || {}, d.cfg || {});
  S.clock = d.clock || S.clock;
  S.st = d.st || S.st; S.meta = d.meta || S.meta;
  if (d.now) { S.nowBase = d.now; S.nowAt = performance.now(); }
  S.catMap = {}; (d.catalog || []).forEach(c => { S.catMap[c.id] = c; });
  S.planMap = {}; (d.plan || []).forEach(p => { S.planMap[p.s] = p; });
}
const isAdmin = () => S.d && S.d.role === 'admin';
const hasPlan = () => S.d && Array.isArray(S.d.plan) && S.d.plan.length > 0;
const curSlot = () => slotOf(nowEpoch(), S.clock);

/* ---------------------------------------------------------------- abrir/fechar */
function close() { post('close'); }
function hideAll() { $('#app').hidden = true; $('#card').hidden = true; $('#card').innerHTML = ''; S.open = null; }

window.addEventListener('message', e => {
  const m = e.data || {};
  if (m.action === 'open') {
    S.isGame = true;
    LANG = m.lang || LANG; S.cfg = Object.assign(S.cfg || {}, m.cfg || {});
    if (m.clock) S.clock = m.clock;
    if (m.now) { S.nowBase = m.now; S.nowAt = performance.now(); }
    openView(m.view, m.data || {});
  } else if (m.action === 'close') hideAll();
  else if (m.action === 'live') {
    S.st = m.st || S.st; S.clock = m.clock || S.clock; S.meta = m.meta || S.meta; S.temp = m.temp || S.temp; S.localMode = m.localMode; S.game = m.game || S.game;
    if (m.now) { S.nowBase = m.now; S.nowAt = performance.now(); }
    tick();
  } else if (m.action === 'bulletin') showBulletin(m.b, m.secs, m.sound, m.lang);
  else if (m.action === 'toast') toast(m.msg, m.kind);
});
document.addEventListener('keydown', e => {
  if (e.key !== 'Escape') return;
  if (S.preview) { closePreview(); return; }
  if (S.open) close();
});

function openView(view, data) {
  S.open = view;
  if (view === 'panel') {
    setData(data);
    S.view = S.view && navItems().some(n => n[0] === S.view) ? S.view : navItems()[0][0];
    initEditors();
    $('#card').hidden = true;
    $('#app').hidden = false;
    render();
  } else {
    $('#app').hidden = true;
    ['bulletins', 'periods', 'days'].forEach(k => { if (data[k] != null) data[k] = arr(data[k]); });
    (data.days || []).forEach(D => { D.periods = arr(D.periods); D.events = arr(D.events); });
    if (data.today) { data.today.periods = arr(data.today.periods); data.today.events = arr(data.today.events); }
    S.cardData = data;
    S.st = data.st || S.st; S.clock = data.clock || S.clock; S.temp = data.temp || S.temp;
    const host = $('#card'); host.hidden = false;
    host.innerHTML = (CARDS[view] || CARDS.player)(data);
    bindCard(host);
  }
}

/* ---------------------------------------------------------------- estado dos editores */
function initEditors() {
  const tDef = S.cfg.tDef || 3;
  S.mix = S.mix || { tab: 'mix', a: 'sunny', b: 'clouds', mix: .3, rainOn: false, rain: .4, windOn: false, wind: 4, snow: null, temp: 0, bolt: 0, t: tDef, dur: 'slot', preset: null, q: '' };
  S.brush = S.brush || { c: 'rain', t: tDef, tab: 'all', q: '', keep: true };
  S.quick = S.quick || { n: 1, unit: 'h', c: 'rain', per: 4, t: tDef };
  S.cf = S.cf || { tab: 'all', q: '' };
  S.evDur = S.evDur || {}; if (S.evAnn == null) S.evAnn = true;
  S.b = S.b || { kind: 'boletim', title: '', text: '', attach: 2 };
  S.n = S.n || { title: '', sub: '', text: '', days: new Set([0, 1, 2]) };
}

/* ---------------------------------------------------------------- painel */
function navItems() {
  const r = S.d ? S.d.role : null;
  if (r === 'admin') return [['live', 'live'], ['week', 'cal'], ['timeline', 'timeline'], ['climates', 'palette'], ['events', 'spark'], ['sep'], ['bulletins', 'mega'], ['news', 'news'], ['sep'], ['clock', 'clock'], ['log', 'list']];
  const out = [['forecast', 'cal']];
  if (hasPlan()) out.push(['timeline', 'timeline']);
  out.push(['bulletins', 'mega']);
  if (r === 'news') out.push(['news', 'news']);
  return out;
}
function render() {
  if (!S.d) return;
  const p = $('#panel');
  const keepScroll = {};
  $$('.col, .plan', p).forEach((el, i) => { keepScroll[i] = el.scrollTop; });
  p.className = 'panel';
  p.innerHTML = `
    <header class="head">
      <div class="title"><h1>${esc(t('title'))}</h1><span class="sticker"><img src="img/g-white.png" alt=""></span></div>
      <p class="lead">${esc(t('lead'))}</p>
      <div class="hchips">
        <div class="clockchip"><span class="ic">${ic('clock')}</span><div><b id="gclock">--:--</b><small id="gdate"></small></div></div>
        <div class="clockchip real"><span class="ic">${ic('sun')}</span><div><b id="rclock">--:--</b><small>${esc(t('realTime'))}</small></div></div>
      </div>
      <div class="topr">
        <div class="lang"><button data-l="pt" class="${LANG === 'pt' ? 'on' : ''}">PT</button><button data-l="en" class="${LANG === 'en' ? 'on' : ''}">EN</button></div>
        <button class="close-pill" data-close>${esc(t('close'))}<span class="x">${ic('x')}</span></button>
      </div>
    </header>
    <div class="layout">
      <nav class="nav">${navItems().map(n => n[0] === 'sep' ? '<div class="sep"></div>' : `<button data-view="${n[0]}" class="${S.view === n[0] ? 'on' : ''}"><i>${ic(n[1])}</i><span>${esc(t('nav_' + n[0]))}</span></button>`).join('')}</nav>
      <section class="host" id="host">${(VIEWS[S.view] || VIEWS.forecast)()}</section>
    </div>`;
  bindPanel(p);
  if (S.lastRV === S.view) $$('.col, .plan', p).forEach((el, i) => { if (keepScroll[i]) el.scrollTop = keepScroll[i]; });
  S.lastRV = S.view;
  if (S.view === 'week' && S.day === 0 && !S.scrolledNow) { const n = $('.cell.now', p); const pl = $('#plan', p); if (n && pl) { pl.scrollTop = n.offsetTop - pl.offsetTop - pl.clientHeight / 3; S.scrolledNow = true; } }
  tick();
}
function bindPanel(p) {
  $$('[data-close]', p).forEach(b => b.onclick = close);
  $$('.lang button', p).forEach(b => b.onclick = () => { LANG = b.dataset.l; post('lang', { lang: LANG }); render(); });
  $$('.nav [data-view]', p).forEach(b => b.onclick = () => { S.view = b.dataset.view; S.sel.clear(); S.scrolledNow = false; render(); });
  (BINDS[S.view] || (() => { }))(p);
  $$('input[type=range]', p).forEach(rangeFill);
}
function rangeFill(r) { const f = () => r.style.setProperty('--p', `${((r.value - r.min) / (r.max - r.min)) * 100}%`); f(); r.addEventListener('input', f); }

/* atualização por segundo (sem redesenhar formulários) */
let lastHero = '';
function tick() {
  if (!S.clock) return;
  const now = nowEpoch();
  const g = $('#gclock'); if (g) { const [h, m] = gameHMS(now, S.clock); g.textContent = `${pad(h)}:${pad(m)}`; }
  const gd = $('#gdate'); if (gd) gd.textContent = `${gDateL(now, S.clock)} · ${t('gameDay', gameDayIdx(now, S.clock) - ((S.clock.cal || {}).idx0 || 0) + 1)}`;
  const r = $('#rclock'); if (r) r.textContent = rLabel(now, S.clock);
  const hero = $('#hero');
  if (hero) { const k = JSON.stringify([S.st, S.temp, LANG, S.localMode, S.game]); if (k !== lastHero) { lastHero = k; hero.outerHTML = heroHTML(); } }
  const bc = $('#bigclock'); if (bc) { const [h, m, s] = gameHMS(now, S.clock); bc.textContent = `${pad(h)}:${pad(m)}:${pad(s)}`; const ring = $('#ringdot'); if (ring) ring.style.left = `${((h * 3600 + m * 60 + s) / 86400) * 100}%`; const bd = $('#bigdate'); if (bd) bd.textContent = gDateL(now, S.clock, true); const br = $('#bigreal'); if (br) { const [rh, rm, rs] = realHM(now, S.clock); br.textContent = `${pad(rh)}:${pad(rm)}:${pad(rs)}`; } }
  const tn = $('#tnow'); if (tn && S.tl) tn.style.left = `${clamp((now - S.tl.from) / (S.tl.to - S.tl.from), 0, 1) * 100}%`;
  $$('[data-ends]').forEach(el => { el.textContent = t('ends', fmtIn(+el.dataset.ends - now)); });
  if (S.open === 'thermo' || S.open === 'player') { const tt = $('#thermoval'); if (tt && S.temp) tt.textContent = tempStr(S.temp.c); }
  if (S.lastSlot != null && S.lastSlot !== curSlot() && S.open === 'panel') { S.lastSlot = curSlot(); act('refresh'); }
  S.lastSlot = curSlot();
}
const tempStr = c => (S.temp && S.temp.metric === false) ? `${Math.round(c * 9 / 5 + 32)}°F` : `${Math.round(c)}°C`;

/* ---------------------------------------------------------------- céu (hero) */
function skyColors(st) {
  const c = st.color || cat(st.id).color || '#4f8db3';
  const [h] = gameHMS(nowEpoch(), S.clock || { mode: 'brasilia24' });
  const night = (h < 5 || h >= 21) ? .78 : (h < 7 || h >= 19) ? .45 : 0;
  const dusk = (h >= 17 && h < 20) || (h >= 5 && h < 7);
  return [shade(c, .45 + night * .4), dusk ? shade('#f08a5b', .25 + night * .3) : shade(c, .05 + night * .6, [255, 255, 255])];
}
function srcTag(st) {
  const s = st.src || 'plan';
  const cls = s === 'event' ? 'vi' : s === 'live' ? 'cy' : 'white';
  return `<span class="tag ${cls}">${ic(s === 'event' ? 'spark' : s === 'live' ? 'live' : 'cal')}${esc(t('src_' + s))}</span>`;
}
function heroHTML(compact) {
  const st = S.st || {};
  if (!st.a) return `<div class="sky" id="hero"></div>`;
  const [s1, s2] = skyColors(st);
  const p = Math.round((st.p || 0) * 100);
  const mixl = st.a === st.b || p === 0 ? natL(st.a) : (p >= 100 ? natL(st.b) : `${natL(st.a)} ${100 - p}% · ${natL(st.b)} ${p}%`);
  const rainy = ['rain', 'shower', 'drizzle', 'thunderstorm', 'thunder', 'hurricane', 'sleet', 'hail'];
  const rainV = st.rain != null ? st.rain : ((rainy.includes(st.a) ? 1 - st.p : 0) + (rainy.includes(st.b) ? st.p : 0)) * .8;
  const tr = st.tr ? `<div class="trbar"><div class="l"><span>${esc(t('trTo'))} ${esc(L(st.tr.label || cat(st.tr.to).label))}</span><span>${st.tr.k}%</span></div><div class="t"><i style="width:${st.tr.k}%"></i></div></div>` : '';
  const temp = S.temp ? tempStr(S.temp.c) : `${st.temp > 0 ? '+' : ''}${st.temp || 0}°`;
  const sev = st.sev >= 3 ? `<span class="tag ${st.sev >= 4 ? 'red' : 'warn'}">${esc(t('sev' + st.sev))}</span>` : '';
  let gameTag = '';
  if (S.game && S.game.a) {
    const g = S.game, gp = Math.round((g.p || 0) * 100);
    const gl = g.a === g.b || gp <= 3 ? natL(g.a) : gp >= 97 ? natL(g.b) : `${natL(g.a)} ${100 - gp}% · ${natL(g.b)} ${gp}%`;
    const want = (st.p || 0) < 0.5 ? st.a : st.b;
    const okk = [g.a, g.b].includes(want) || [g.a, g.b].includes(st.a) || [g.a, g.b].includes(st.b);
    gameTag = `<span class="tag ${okk ? 'ok' : 'red'}">${ic(okk ? 'check' : 'refresh')}${esc(t('inGame'))}: ${esc(gl)}</span>`;
  }
  return `<div class="sky" id="hero" style="--s1:${s1};--s2:${s2};--rain:${clamp(rainV, 0, 1).toFixed(2)}${compact ? ';min-height:13rem' : ''}">
    <div class="rainfx"></div><div class="big">${ic(st.icon || 'cloud')}</div>
    <div class="src">${srcTag(st)}${sev}${gameTag}${S.localMode ? `<span class="tag warn">${esc(t('localMode'))}</span>` : ''}</div>
    <div><div class="nm">${esc(L(st.label) || natL(st.a))}</div><div class="mixl">${esc(mixl)}</div>
    <div class="stats"><div><b id="thermoval">${temp}</b><small>${esc(t('temp'))}</small></div><div><b>${Math.round((st.wind || 0) * 3.6)} km/h</b><small>${esc(t('wind'))}</small></div>
    <div><b>${st.rain != null ? Math.round(st.rain * 100) + '%' : t('auto')}</b><small>${esc(t('rain'))}</small></div><div><b>${st.hpa || 1010}</b><small>hPa</small></div></div>${tr}</div></div>`;
}

/* ---------------------------------------------------------------- views */
const VIEWS = {}, BINDS = {};

function bannersHTML() {
  const m = S.meta || {};
  let h = '';
  if (m.event) h += `<div class="banner ev"><span class="bi">${ic('spark')}</span><div class="bt"><b>${esc(t('eventOn'))}: ${esc(L(m.event.label))}</b><small data-ends="${m.event.to}"></small> <small>· ${esc(t('by', m.event.by || ''))}</small></div>${isAdmin() ? `<button class="btn sm red" data-evstop>${esc(t('stop'))}</button>` : ''}</div>`;
  if (m.live) h += `<div class="banner"><span class="bi">${ic('live')}</span><div class="bt"><b>${esc(t('liveOn'))}: ${esc(L(m.live.label))}</b><small>${m.live.to ? `<span data-ends="${m.live.to}"></span>` : esc(m.live.slot ? t('liveSlot') : t('liveFixed'))} · ${esc(t('by', m.live.by || ''))}</small></div>${isAdmin() ? `<button class="btn sm" data-back>${esc(t('backPlan'))}</button>` : ''}</div>`;
  return h;
}
function nextHTML(n) {
  if (!hasPlan()) return '';
  const cur = curSlot();
  let h = '';
  for (let i = 0; i < n; i++) {
    const s = cur + i, p = S.planMap[s]; if (!p || !p.c) continue;
    const d = cat(p.c), at = slotStart(s, S.clock), [gh] = gameHMS(at, S.clock);
    h += `<div class="nx ${i === 0 ? 'now' : ''}"><span class="gt">${i === 0 ? esc(t('now')) : gLabel(at, S.clock)}</span>${wi(d)}<b>${esc(L(d.label))}</b><small>${esc(t('p' + periodOf(gh)))} · ${rLabel(at, S.clock)}</small></div>`;
  }
  return `<div class="next">${h}</div>`;
}
function bindCommon(p) {
  $$('[data-evstop]', p).forEach(b => b.onclick = () => act('evStop'));
  $$('[data-back]', p).forEach(b => b.onclick = () => act('back', { t: 2 }));
}

/* --- AO VIVO --- */
function natGrid(sel, key) {
  return `<div class="wgrid sm">${NAT_IDS.map(id => `<button class="wbtn ${sel === id ? 'on ' + key : ''}" data-${key}="${id}"><i style="--c:${NAT[id][2]}">${ic(NAT[id][3])}</i>${esc(natL(id))}</button>`).join('')}</div>`;
}
function catList(filter, q, selId, attr) {
  const list = (S.d.catalog || []).filter(c => (filter === 'all' || c.kind === filter) && (!q || L(c.label).toLowerCase().includes(q.toLowerCase()) || c.id.includes(q.toLowerCase())));
  if (!list.length) return `<div class="empty">${esc(t('noneYet'))}</div>`;
  return `<div class="clist">${list.map(c => `<button class="citem ${selId === c.id ? 'on' : ''}" data-${attr}="${c.id}">${wi(c, '')}<span class="t"><b>${esc(L(c.label))}</b><small>${esc(c.kind === 'native' ? t('native') : (c.a === c.b || !c.mix ? natL(c.a) : `${natL(c.a)} + ${natL(c.b)} ${Math.round(c.mix * 100)}%`))}${c.kind === 'event' ? ' · ' + esc(t('event')) : ''}</small></span><span class="sevdot s${c.sev || 1}"></span></button>`).join('')}</div>`;
}
function catTabs(cur, attr) { return `<div class="ctabs">${['all', 'native', 'preset', 'custom', 'event'].map(k => `<button class="${cur === k ? 'on' : ''}" data-${attr}="${k}">${esc(t(k))}</button>`).join('')}</div>`; }

VIEWS.live = () => {
  const M = S.mix;
  const scale = scaleOf(S.clock || {});
  const fine = `
    <div class="grid2">
      <label class="f"><span>${esc(t('rain'))} <b>${M.rainOn ? Math.round(M.rain * 100) + '%' : t('auto')}</b></span><div class="optrow"><input type="range" min="0" max="1" step=".05" value="${M.rain}" data-m="rain" ${M.rainOn ? '' : 'disabled'}><span class="toggle ${M.rainOn ? 'on' : ''}" data-mt="rainOn"><i></i></span></div></label>
      <label class="f"><span>${esc(t('wind'))} <b>${M.windOn ? Math.round(M.wind * 3.6) + ' km/h' : t('auto')}</b></span><div class="optrow"><input type="range" min="0" max="30" step=".5" value="${M.wind}" data-m="wind" ${M.windOn ? '' : 'disabled'}><span class="toggle ${M.windOn ? 'on' : ''}" data-mt="windOn"><i></i></span></div></label>
      <label class="f"><span>${esc(t('tempAdj'))} <b>${M.temp > 0 ? '+' : ''}${M.temp}°</b></span><input type="range" min="-30" max="30" step="1" value="${M.temp}" data-m="temp"></label>
      <label class="f"><span>${esc(t('bolts'))} <b>${M.bolt}</b></span><input type="range" min="0" max="20" step="1" value="${M.bolt}" data-m="bolt"></label>
    </div>
    <label class="f"><span>${esc(t('snow'))}</span><div class="seg">${[[null, t('auto')], [0, t('none')], [1, t('little')], [2, t('medium')], [3, t('lots')]].map(o => `<button class="${M.snow === o[0] ? 'on' : ''}" data-snow="${o[0]}">${esc(o[1])}</button>`).join('')}</div></label>`;
  const a = M.tab === 'mix' ? `
      <div class="grid2"><div><div class="abtitle"><i></i>${esc(t('climA'))}</div>${natGrid(M.a, 'a')}</div><div><div class="abtitle"><i class="b"></i>${esc(t('climB'))}</div>${natGrid(M.b, 'b')}</div></div>
      <div class="mixbar"><span class="end"><i style="--c:${NAT[M.a][2]}">${ic(NAT[M.a][3])}</i>${esc(natL(M.a))} ${100 - Math.round(M.mix * 100)}%</span>
        <input type="range" min="0" max="1" step=".01" value="${M.mix}" data-m="mix">
        <span class="end r">${esc(natL(M.b))} ${Math.round(M.mix * 100)}%<i style="--c:${NAT[M.b][2]}">${ic(NAT[M.b][3])}</i></span></div>
      <div class="box"><div class="fold ${M.fine ? 'open' : ''}" data-fold>${ic('arrow', 'chev')}<h3 style="flex:1">${esc(t('fine'))}<em>${M.rainOn || M.windOn || M.snow !== null || M.temp || M.bolt ? '●' : ''}</em></h3></div>${M.fine ? fine : ''}</div>`
    : `<div class="search">${ic('eye')}<input id="mq" placeholder="${esc(t('search'))}" value="${esc(M.q)}"></div>${catList('all', M.q, M.preset, 'preset')}`;
  return `<div class="view">
    <div class="col w34">${heroHTML()}${bannersHTML()}<h3>${esc(t('nextPeriods'))}</h3>${nextHTML(8)}</div>
    <div class="col grow">
      <h3>${esc(t('mixT'))}<em>${esc(t('mixE'))}</em></h3>
      <div class="ctabs"><button class="${M.tab === 'mix' ? 'on' : ''}" data-mtab="mix">${esc(t('tabMix'))}</button><button class="${M.tab === 'ready' ? 'on' : ''}" data-mtab="ready">${esc(t('tabReady'))}</button></div>
      ${a}
      <div class="box sticky">
        <div class="grid2">
          <label class="f"><span>${esc(t('trT'))} <b>${M.t} min</b></span><input type="range" min="0" max="${S.cfg.tMax || 30}" step=".5" value="${M.t}" data-m="t"><small class="hint" id="trh">${esc(t('trHint', M.t, gameSpan(M.t)))}</small></label>
          <label class="f"><span>${esc(t('durT'))}</span><div class="seg">${['slot', '15', '30', '60', 'fixed'].map(k => `<button class="${M.dur === k ? 'on' : ''}" data-dur="${k}">${esc(t('dur_' + k))}</button>`).join('')}</div></label>
        </div>
        <div class="row"><button class="btn cy big" style="flex:1" data-apply>${ic('play')}${esc(t('apply'))}</button><button class="btn big" data-test title="${esc(t('test'))}">${ic('eye')}${esc(t('test'))}</button>${M.tab === 'mix' ? `<button class="btn gh big sq" data-saveas title="${esc(t('saveAs'))}">${ic('plus')}</button>` : ''}</div>
      </div>
    </div></div>`;
};
function mixPayload() {
  const M = S.mix;
  if (M.tab === 'ready') return M.preset ? { c: M.preset, t: M.t, dur: M.dur } : null;
  const d = { a: M.a, b: M.b, mix: M.mix, temp: M.temp, bolt: M.bolt, t: M.t, dur: M.dur };
  if (M.rainOn) d.rain = M.rain; if (M.windOn) d.wind = M.wind; if (M.snow !== null) d.snow = M.snow;
  return d;
}
BINDS.live = p => {
  bindCommon(p);
  const M = S.mix;
  $$('[data-mtab]', p).forEach(b => b.onclick = () => { M.tab = b.dataset.mtab; render(); });
  $$('[data-a]', p).forEach(b => b.onclick = () => { M.a = b.dataset.a; render(); });
  $$('[data-b]', p).forEach(b => b.onclick = () => { M.b = b.dataset.b; render(); });
  $$('[data-preset]', p).forEach(b => b.onclick = () => { M.preset = b.dataset.preset; $$('[data-preset]', p).forEach(x => x.classList.toggle('on', x === b)); });
  const mq = $('#mq', p); if (mq) mq.oninput = () => { M.q = mq.value; const pos = mq.selectionStart; render(); const n = $('#mq'); n.focus(); n.setSelectionRange(pos, pos); };
  $$('[data-m]', p).forEach(r => {
    r.oninput = () => {
      M[r.dataset.m] = +r.value;
      const lab = r.closest('label') && $('span b', r.closest('label'));
      if (r.dataset.m === 'mix') { const e = $$('.mixbar .end', p); e[0].lastChild.textContent = `${natL(M.a)} ${100 - Math.round(M.mix * 100)}%`; e[1].firstChild.textContent = `${natL(M.b)} ${Math.round(M.mix * 100)}%`; }
      else if (lab) lab.textContent = r.dataset.m === 'rain' ? Math.round(M.rain * 100) + '%' : r.dataset.m === 'wind' ? Math.round(M.wind * 3.6) + ' km/h' : r.dataset.m === 'temp' ? `${M.temp > 0 ? '+' : ''}${M.temp}°` : r.dataset.m === 't' ? `${M.t} min` : M[r.dataset.m];
      if (r.dataset.m === 't') { const h = $('#trh'); if (h) h.textContent = t('trHint', M.t, gameSpan(M.t)); }
    };
  });
  $$('[data-mt]', p).forEach(b => b.onclick = () => { M[b.dataset.mt] = !M[b.dataset.mt]; render(); });
  const fo = $('[data-fold]', p); if (fo) fo.onclick = () => { M.fine = !M.fine; render(); };
  $$('[data-snow]', p).forEach(b => b.onclick = () => { M.snow = b.dataset.snow === 'null' ? null : +b.dataset.snow; render(); });
  $$('[data-dur]', p).forEach(b => b.onclick = () => { M.dur = b.dataset.dur; render(); });
  $('[data-apply]', p).onclick = () => { const d = mixPayload(); if (d) act('apply', d); };
  $('[data-test]', p).onclick = () => {
    const d = mixPayload(); if (!d) return;
    const def = d.c ? cat(d.c) : Object.assign({}, d);
    act('preview', { def, secs: 30 });
  };
  const sa = $('[data-saveas]', p); if (sa) sa.onclick = () => {
    S.ce = { id: null, kind: 'custom', label: { pt: '', en: '' }, desc: { pt: '', en: '' }, icon: 'mix', color: '#2bb5d8', a: M.a, b: M.b, mix: M.mix, rain: M.rainOn ? M.rain : null, wind: M.windOn ? M.wind : null, snow: M.snow, temp: M.temp, bolt: M.bolt, sev: 1, hpa: 1010, tcs: 1, dur: 15 };
    S.view = 'climates'; render();
  };
};

/* --- SEMANA --- */
function dayStrip() {
  const fc = S.d.forecast || [];
  return `<div class="days">${fc.map((D, i) => `<button class="day ${S.day === i ? 'on' : ''}" data-day="${i}">
      <b>${i === 0 ? esc(t('today')) : esc(tl('dow')[D.dow])}</b><small>${pad(D.d)}/${pad(D.m)}</small>
      <span class="pp">${(D.periods || []).map(P => P.c ? `<i style="--c:${P.color}">${ic(P.icon)}</i>` : '<i></i>').join('')}</span>
      <span class="tt"><span class="lo">${D.tmin}°</span><span>${D.tmax}°</span></span></button>`).join('')}</div>`;
}
function planDay(di) { const spd = S.cfg.spd || 96; const from = S.d.planFrom + di * spd; const out = []; for (let s = from; s < from + spd; s++) out.push(S.planMap[s] || { s }); return out; }
VIEWS.week = () => {
  if (!hasPlan()) return VIEWS.forecast();
  const B = S.brush;
  const spd = S.cfg.spd || 96, perH = Math.max(1, Math.round(spd / 24));
  const rows = planDay(S.day);
  const cur = curSlot();
  const firstAt = slotStart(rows[0].s, S.clock);
  const heads = []; for (let k = 0; k < perH; k++) { const [gh] = gameHMS(firstAt + k * slotLen(), S.clock); heads.push(`${t('p' + periodOf(gh))} · ${pad(gh)}h`); }
  let grid = `<div class="hdr"><span>${esc(t('realHour'))}</span>${heads.map(h => `<span>${esc(h)}</span>`).join('')}</div>`;
  for (let r = 0; r < 24; r++) {
    const cells = rows.slice(r * perH, r * perH + perH);
    const at = slotStart(cells[0].s, S.clock);
    const past = cells[cells.length - 1].s < cur;
    grid += `<div class="prow ${past ? 'past' : ''}"><div class="hl" data-row="${r}"><b>${pad(r)}h</b><small>${esc(gDateL(at, S.clock))}</small></div>${cells.map(c => {
      const d = cat(c.c || 'sunny');
      return `<button class="cell ${c.m === 'm' ? 'man' : ''} ${d.kind === 'event' ? 'ev' : ''} ${c.s === cur ? 'now' : ''} ${c.s < cur ? 'past' : ''} ${S.sel.has(c.s) ? 'sel' : ''}" data-s="${c.s}" style="${cvars(d.color)}"><i>${ic(d.icon)}</i><span>${esc(L(d.label))}</span>${c.t && c.t !== S.cfg.tDef ? `<em>${c.t}′</em>` : ''}</button>`;
    }).join('')}</div>`;
  }
  const seasons = (S.d.seasons || []).map(s => `<option value="${s.id}" ${S.d.season === s.id ? 'selected' : ''}>${esc(L(s.label))} · ${s.temp}°</option>`).join('');
  const fc = S.d.forecast || [];
  return `<div class="view">
    <div class="col grow" style="overflow:hidden">
      ${dayStrip()}
      <div class="wtool">
        <select class="inp" id="season" style="width:13rem">${seasons}</select>
        <button class="btn sm gh" data-regen>${ic('refresh')}${esc(t('regen'))}</button>
        <div class="pop"><button class="btn sm gh" data-pop="tpl">${ic('wand')}${esc(t('templates'))}</button>${S.popup === 'tpl' ? `<div class="menu">${(S.d.templates || []).map(tp => `<button class="citem" data-tpl="${tp.id}"><span class="t"><b>${esc(L(tp.label))}</b><small>${tp.cycle.slice(0, 4).map(c => esc(L(cat(c).label))).join(' · ')}...</small></span></button>`).join('')}<span class="toggle ${B.keep ? 'on' : ''}" data-keep><i></i>${esc(t('keepManual'))}</span></div>` : ''}</div>
        <div class="pop"><button class="btn sm gh" data-pop="copy">${ic('copy')}${esc(t('copyDay'))}</button>${S.popup === 'copy' ? `<div class="menu"><small class="hint">${esc(t('copyTo'))}</small><div class="chips">${fc.map((D, i) => i === S.day ? '' : `<button class="chipb" data-copyto="${i}">${esc(tl('dow')[D.dow])} ${pad(D.d)}/${pad(D.m)}</button>`).join('')}</div></div>` : ''}</div>
        <button class="btn sm gh" data-selday>${esc(t('selDay'))}</button>
        <span class="legend" style="margin-left:auto"><span><i class="dm"></i>${esc(t('legManual'))}</span><span style="color:#b6a4ff">▢ ${esc(t('legEvent'))}</span></span>
      </div>
      <div class="plan" id="plan">${grid}</div>
    </div>
    <div class="col w26">
      <div class="box brush">
        <h3>${esc(t('brushT'))}<em id="selc">${esc(t('brushE', S.sel.size))}</em></h3>
        ${catTabs(B.tab, 'btab')}
        <div class="search">${ic('eye')}<input id="bq" placeholder="${esc(t('search'))}" value="${esc(B.q)}"></div>
        <div style="max-height:22rem;overflow-y:auto">${catList(B.tab, B.q, B.c, 'bc')}</div>
        <label class="f"><span>${esc(t('trT'))} <b id="btl">${B.t} min</b></span><input type="range" min="0.5" max="${S.cfg.tMax || 30}" step=".5" value="${B.t}" id="bt"></label>
        <button class="btn cy full" data-paint>${ic('check')}${esc(t('schedule'))}</button>
        <div class="row"><button class="btn sm gh" style="flex:1" data-toauto>${ic('refresh')}${esc(t('toAuto'))}</button><button class="btn sm gh" data-clearsel>${ic('x')}</button></div>
        <p class="hint">${esc(t('selHint'))}</p>
      </div>
    </div></div>`;
};
BINDS.week = p => {
  if (!hasPlan()) return BINDS.forecast(p);
  const B = S.brush;
  $$('[data-day]', p).forEach(b => b.onclick = () => { S.day = +b.dataset.day; S.sel.clear(); S.scrolledNow = false; const pl = $('#plan'); if (pl) pl.scrollTop = 0; render(); });
  const se = $('#season', p); if (se) se.onchange = () => act('season', { id: se.value });
  $('[data-regen]', p).onclick = e => { if (armed(e.currentTarget, t('regenAsk'))) act('regen'); };
  $$('[data-pop]', p).forEach(b => b.onclick = e => { e.stopPropagation(); S.popup = S.popup === b.dataset.pop ? null : b.dataset.pop; render(); });
  $$('[data-tpl]', p).forEach(b => b.onclick = () => { S.popup = null; act('template', { id: b.dataset.tpl, days: [S.day], keep: B.keep }); });
  const kp = $('[data-keep]', p); if (kp) kp.onclick = e => { e.stopPropagation(); B.keep = !B.keep; kp.classList.toggle('on', B.keep); };
  $$('[data-copyto]', p).forEach(b => b.onclick = () => { S.popup = null; act('planCopy', { from: S.day, to: [+b.dataset.copyto] }); });
  $('[data-selday]', p).onclick = () => { planDay(S.day).forEach(c => { if (c.s >= curSlot()) S.sel.add(c.s); }); render(); };
  $$('[data-btab]', p).forEach(b => b.onclick = () => { B.tab = b.dataset.btab; render(); });
  const bq = $('#bq', p); if (bq) bq.oninput = () => { B.q = bq.value; const pos = bq.selectionStart; render(); const n = $('#bq'); n.focus(); n.setSelectionRange(pos, pos); };
  $$('[data-bc]', p).forEach(b => b.onclick = () => { B.c = b.dataset.bc; $$('[data-bc]', p).forEach(x => x.classList.toggle('on', x === b)); });
  const bt = $('#bt', p); bt.oninput = () => { B.t = +bt.value; $('#btl').textContent = `${B.t} min`; };
  $('[data-paint]', p).onclick = () => { if (!S.sel.size) return; const slots = [...S.sel]; S.sel.clear(); act('planSet', { slots, c: B.c, t: B.t }); };
  $('[data-toauto]', p).onclick = () => { if (!S.sel.size) return; const slots = [...S.sel]; S.sel.clear(); act('planAuto', { slots }); };
  $('[data-clearsel]', p).onclick = () => { S.sel.clear(); $$('.cell.sel', p).forEach(c => c.classList.remove('sel')); upSel(); };
  // seleção por arraste
  let drag = null, lastS = null;
  const setSel = (el, on) => { const s = +el.dataset.s; if (on) S.sel.add(s); else S.sel.delete(s); el.classList.toggle('sel', on); };
  $$('.cell', p).forEach(el => {
    el.onmousedown = e => {
      const s = +el.dataset.s;
      if (e.shiftKey && lastS != null) { const [a, b] = [Math.min(lastS, s), Math.max(lastS, s)]; $$('.cell', p).forEach(x => { const v = +x.dataset.s; if (v >= a && v <= b && v >= curSlot()) setSel(x, true); }); upSel(); return; }
      drag = !S.sel.has(s); setSel(el, drag); lastS = s; upSel();
    };
    el.onmouseenter = () => { if (drag !== null) { setSel(el, drag); upSel(); } };
  });
  $$('.hl', p).forEach(h => h.onclick = () => { const cells = $$('.cell', h.parentElement).filter(c => !c.classList.contains('past')); const on = !cells.every(c => S.sel.has(+c.dataset.s)); cells.forEach(c => setSel(c, on)); upSel(); });
  document.onmouseup = () => { drag = null; };
  p.onclick = e => { if (S.popup && !e.target.closest('.pop')) { S.popup = null; render(); } };
};
function upSel() { const e = $('#selc'); if (e) e.textContent = t('brushE', S.sel.size); }
// confirmação em dois cliques (o NUI não tem janela de confirmação)
function armed(btn, msg) {
  if (btn.dataset.armed) return true;
  btn.dataset.armed = '1'; const old = btn.innerHTML;
  btn.innerHTML = `${ic('check')}${esc(LANG === 'en' ? 'Click again to confirm' : 'Clique de novo para confirmar')}`;
  toast(msg, 'info');
  setTimeout(() => { if (btn.isConnected) { delete btn.dataset.armed; btn.innerHTML = old; } }, 4000);
  return false;
}

/* --- LINHA DO TEMPO --- */
VIEWS.timeline = () => {
  const cur = curSlot(); const n = Math.max(4, Math.round((S.cfg.spd || 96) / 4));
  const segs = []; for (let i = 0; i < n; i++) { const s = cur + i, p = S.planMap[s]; const c = p ? p.c : null; if (segs.length && segs[segs.length - 1].c === c) segs[segs.length - 1].n++; else segs.push({ c, s, n: 1 }); }
  S.tl = { from: slotStart(cur, S.clock), to: slotStart(cur + n, S.clock) };
  const bar = segs.map(g => { const d = cat(g.c || 'sunny'); const at = slotStart(g.s, S.clock); return `<div class="tseg" style="flex:${g.n};${cvars(d.color)}"><i>${ic(d.icon)}</i><b>${esc(L(d.label))}</b><small>${g.s === cur ? esc(t('now')) : gLabel(at, S.clock)}</small></div>`; }).join('');
  const ticks = []; for (let i = 0; i <= n; i += Math.max(1, Math.round(n / 6))) ticks.push(`<span>${rLabel(slotStart(cur + i, S.clock), S.clock)}</span>`);
  // mudanças
  const changes = []; let prev = S.planMap[cur] ? S.planMap[cur].c : null; const now = nowEpoch();
  const max = (S.cfg.spd || 96) * 2;
  for (let i = 1; i < max && changes.length < 40; i++) {
    const s = cur + i, p = S.planMap[s]; if (!p || !p.c) continue;
    if (p.c !== prev) { changes.push({ s, p }); prev = p.c; }
  }
  const list = changes.map(({ s, p }) => {
    const d = cat(p.c), at = slotStart(s, S.clock);
    let run = 0; while (S.planMap[s + run] && S.planMap[s + run].c === p.c) run++;
    const slots = []; for (let k = 0; k < run; k++) slots.push(s + k);
    return `<div class="chg"><div class="when"><b>${esc(t('inMin', fmtIn(at - now)))}</b><small>${esc(t('at', rLabel(at, S.clock)))} · ${esc(t('game', gLabel(at, S.clock)))}</small></div><span class="arrow">${ic('arrow')}</span>${wi(d)}
      <div class="t"><b>${esc(L(d.label))}</b><small>${esc(t('trT'))} ${p.t || S.cfg.tDef} min (${gameSpan(p.t || S.cfg.tDef)}) · ${run}× · <span class="tag ${p.m === 'm' ? 'white' : ''}">${esc(p.m === 'm' ? t('manual') : t('autoT'))}</span></small></div>
      ${isAdmin() ? `<select class="inp" style="width:12rem" data-chg="${slots.join(',')}"><option value="">${esc(t('changeTo'))}...</option>${(S.d.catalog || []).map(c => `<option value="${c.id}">${esc(L(c.label))}</option>`).join('')}</select>${p.m === 'm' ? `<button class="btn sm gh" data-chgauto="${slots.join(',')}" title="${esc(t('toAuto'))}">${ic('refresh')}</button>` : ''}` : ''}</div>`;
  }).join('') || `<div class="empty">${esc(t('noneYet'))}</div>`;
  const Q = S.quick;
  const delay = Q.n * (Q.unit === 'h' ? 3600 : 60);
  const qs = slotOf(now + delay, S.clock), qat = slotStart(qs, S.clock);
  const quick = isAdmin() ? `<div class="box"><h3>${esc(t('quickT'))}<em>${esc(t('quickE'))}</em></h3>
    <div class="quick">
      <label class="f"><span>${esc(t('inDelay'))}</span><div class="row"><input class="inp" type="number" min="0" max="168" step="1" value="${Q.n}" id="qn" style="width:5rem"><div class="seg" style="flex:1"><button class="${Q.unit === 'min' ? 'on' : ''}" data-qu="min">${esc(t('unitMin'))}</button><button class="${Q.unit === 'h' ? 'on' : ''}" data-qu="h">${esc(t('unitH'))}</button></div></div></label>
      <label class="f"><span>${esc(t('changeTo'))}</span><select class="inp" id="qc">${(S.d.catalog || []).map(c => `<option value="${c.id}" ${Q.c === c.id ? 'selected' : ''}>${esc(L(c.label))}</option>`).join('')}</select></label>
      <label class="f"><span>${esc(t('forP'))}</span><select class="inp" id="qp">${[1, 2, 3, 4, 6, 8, 12, 16, 24].map(v => `<option value="${v}" ${Q.per === v ? 'selected' : ''}>${v} · ${fmtDur(v * slotLen())}</option>`).join('')}</select></label>
      <label class="f"><span>${esc(t('trT'))} (min)</span><input class="inp" type="number" min="0.5" max="${S.cfg.tMax || 30}" step=".5" value="${Q.t}" id="qt"></label>
      <button class="btn cy" data-quick>${ic('check')}${esc(t('schedBtn'))}</button>
    </div><p class="hint" id="qprev">${esc(t('quickPrev', rLabel(qat, S.clock), gLabel(qat, S.clock)))}</p></div>` : '';
  return `<div class="view"><div class="col grow">
    ${bannersHTML()}
    <h3>${esc(t('tlT'))}<em>${esc(t('tlE'))}</em></h3>
    <div class="tline">${bar}<div class="tnow" id="tnow"></div></div><div class="ticks">${ticks.join('')}</div>
    ${quick}
    <h3>${esc(t('changes'))}</h3>${list}
  </div></div>`;
};
BINDS.timeline = p => {
  bindCommon(p);
  const Q = S.quick;
  const upd = () => { const now = nowEpoch(); const qs = slotOf(now + Q.n * (Q.unit === 'h' ? 3600 : 60), S.clock), at = slotStart(qs, S.clock); const e = $('#qprev'); if (e) e.textContent = t('quickPrev', rLabel(at, S.clock), gLabel(at, S.clock)); };
  const qn = $('#qn', p); if (qn) qn.oninput = () => { Q.n = Math.max(0, +qn.value || 0); upd(); };
  $$('[data-qu]', p).forEach(b => b.onclick = () => { Q.unit = b.dataset.qu; render(); });
  const qc = $('#qc', p); if (qc) qc.onchange = () => { Q.c = qc.value; };
  const qp = $('#qp', p); if (qp) qp.onchange = () => { Q.per = +qp.value; };
  const qt = $('#qt', p); if (qt) qt.oninput = () => { Q.t = +qt.value || S.cfg.tDef; };
  const qb = $('[data-quick]', p); if (qb) qb.onclick = () => {
    const s0 = slotOf(nowEpoch() + Q.n * (Q.unit === 'h' ? 3600 : 60), S.clock);
    const slots = []; for (let k = 0; k < Q.per; k++) slots.push(s0 + k);
    act('planSet', { slots, c: Q.c, t: Q.t });
  };
  $$('[data-chg]', p).forEach(s => s.onchange = () => { if (!s.value) return; act('planSet', { slots: s.dataset.chg.split(',').map(Number), c: s.value, t: S.cfg.tDef }); });
  $$('[data-chgauto]', p).forEach(b => b.onclick = () => act('planAuto', { slots: b.dataset.chgauto.split(',').map(Number) }));
};

/* --- CLIMAS --- */
function blankClimate() { return { id: null, kind: 'custom', label: { pt: '', en: '' }, desc: { pt: '', en: '' }, icon: 'cloud', color: '#2bb5d8', a: 'clouds', b: 'rain', mix: .3, rain: null, wind: null, snow: null, temp: 0, bolt: 0, thirst: 0, hunger: 0, sev: 1, hpa: 1008, tc: '', tcs: 1, fx: '', dur: 15, news: { pt: '', en: '' } }; }
VIEWS.climates = () => {
  const F = S.cf;
  const list = (S.d.catalog || []).filter(c => (F.tab === 'all' || c.kind === F.tab) && (!F.q || L(c.label).toLowerCase().includes(F.q.toLowerCase())));
  const cards = list.map(c => `<button class="ccard ${S.ce && S.ce.id === c.id ? 'on' : ''}" data-ce="${c.id}" style="${cvars(c.color)}"><span class="tg"><span class="sevdot s${c.sev}"></span></span>${wi(c, '')}<b>${esc(L(c.label))}</b><small>${esc(c.kind === 'native' ? t('native') : c.desc ? L(c.desc) : (c.a === c.b || !c.mix ? natL(c.a) : `${natL(c.a)} + ${natL(c.b)}`))}</small></button>`).join('');
  return `<div class="view">
    <div class="col grow">
      <div class="row"><div class="search" style="flex:1">${ic('eye')}<input id="cq" placeholder="${esc(t('search'))}" value="${esc(F.q)}"></div><button class="btn cy sm" data-cnew>${ic('plus')}${esc(t('cNew'))}</button></div>
      ${catTabs(F.tab, 'cft')}
      <div class="ccards">${cards}</div>
    </div>
    <div class="col w34">${S.ce ? editorHTML(S.ce) : `<div class="box"><div class="empty">${ic('palette')}<br>${esc(t('cEmpty'))}</div><button class="btn cy" data-cnew>${ic('plus')}${esc(t('cNew'))}</button></div>`}</div></div>`;
};
function editorHTML(c) {
  const ro = c.kind && c.kind !== 'custom';
  const dis = ro ? 'disabled' : '';
  const natOpts = sel => NAT_IDS.map(id => `<option value="${id}" ${sel === id ? 'selected' : ''}>${esc(natL(id))}</option>`).join('');
  return `<div class="box">
    <div class="row">${wi(c, 'wi')}<div style="flex:1"><h3 style="font-size:1.3rem;color:#fff">${esc(L(c.label) || t('cNew'))}</h3></div>${c.kind ? `<span class="tag ${c.kind === 'event' ? 'vi' : c.kind === 'custom' ? 'cy' : ''}">${esc(t(c.kind))}</span>` : ''}</div>
    ${ro ? `<p class="hint">${esc(t('readonly'))}</p>` : ''}
    <div class="grid2"><label class="f"><span>${esc(t('namePt'))}</span><input class="inp" data-e="label.pt" value="${esc(c.label && c.label.pt)}" ${dis}></label><label class="f"><span>${esc(t('nameEn'))}</span><input class="inp" data-e="label.en" value="${esc(c.label && c.label.en)}" ${dis}></label></div>
    <div class="grid2"><label class="f"><span>${esc(t('descPt'))}</span><input class="inp" data-e="desc.pt" value="${esc(c.desc && c.desc.pt)}" ${dis}></label><label class="f"><span>${esc(t('descEn'))}</span><input class="inp" data-e="desc.en" value="${esc(c.desc && c.desc.en)}" ${dis}></label></div>
    ${ro ? '' : `<label class="f"><span>${esc(t('icon'))}</span><div class="icons">${WEATHER_ICONS.map(i => `<button class="${c.icon === i ? 'on' : ''}" data-icon="${i}">${ic(i)}</button>`).join('')}</div></label>
    <label class="f"><span>${esc(t('color'))}</span><div class="swatches">${SWATCH.map(s => `<button class="${c.color === s ? 'on' : ''}" data-color="${s}" style="--c:${s}"></button>`).join('')}</div></label>`}
    <h3>${esc(t('mix'))}</h3>
    <div class="grid2"><label class="f"><span>${esc(t('climA'))}</span><select class="inp" data-e="a" ${dis}>${natOpts(c.a)}</select></label><label class="f"><span>${esc(t('climB'))}</span><select class="inp" data-e="b" ${dis}>${natOpts(c.b)}</select></label></div>
    <label class="f"><span>${esc(t('mix'))} <b>${Math.round((c.mix || 0) * 100)}% ${esc(natL(c.b))}</b></span><input type="range" min="0" max="1" step=".01" value="${c.mix || 0}" data-n="mix" ${dis}></label>
    <div class="grid2">
      <label class="f"><span>${esc(t('rain'))} <b>${c.rain != null ? Math.round(c.rain * 100) + '%' : t('auto')}</b></span><div class="optrow"><input type="range" min="0" max="1" step=".05" value="${c.rain ?? .5}" data-n="rain" ${c.rain == null || ro ? 'disabled' : ''}><span class="toggle ${c.rain != null ? 'on' : ''}" data-opt="rain" data-def=".5"><i></i></span></div></label>
      <label class="f"><span>${esc(t('wind'))} <b>${c.wind != null ? Math.round(c.wind * 3.6) + ' km/h' : t('auto')}</b></span><div class="optrow"><input type="range" min="0" max="30" step=".5" value="${c.wind ?? 4}" data-n="wind" ${c.wind == null || ro ? 'disabled' : ''}><span class="toggle ${c.wind != null ? 'on' : ''}" data-opt="wind" data-def="4"><i></i></span></div></label>
    </div>
    <label class="f"><span>${esc(t('snow'))}</span><div class="seg">${[[null, t('auto')], [0, t('none')], [1, t('little')], [2, t('medium')], [3, t('lots')]].map(o => `<button class="${(c.snow ?? null) === o[0] ? 'on' : ''}" data-esnow="${o[0]}" ${dis}>${esc(o[1])}</button>`).join('')}</div></label>
    <div class="grid2">
      <label class="f"><span>${esc(t('tempAdj'))} <b>${c.temp > 0 ? '+' : ''}${c.temp || 0}°</b></span><input type="range" min="-30" max="30" step="1" value="${c.temp || 0}" data-n="temp" ${dis}></label>
      <label class="f"><span>${esc(t('bolts'))} <b>${c.bolt || 0}</b></span><input type="range" min="0" max="20" step="1" value="${c.bolt || 0}" data-n="bolt" ${dis}></label>
      <label class="f"><span>${esc(t('thirst'))} <b>${c.thirst || 0}</b></span><input type="range" min="0" max="5" step=".5" value="${c.thirst || 0}" data-n="thirst" ${dis}></label>
      <label class="f"><span>${esc(t('hunger'))} <b>${c.hunger || 0}</b></span><input type="range" min="0" max="5" step=".5" value="${c.hunger || 0}" data-n="hunger" ${dis}></label>
      <label class="f"><span>${esc(t('hpa'))} <b>${c.hpa || 1010} hPa</b></span><input type="range" min="950" max="1040" step="1" value="${c.hpa || 1010}" data-n="hpa" ${dis}></label>
      <label class="f"><span>${esc(t('dur'))} <b>${c.dur || 15}</b></span><input type="range" min="1" max="120" step="1" value="${c.dur || 15}" data-n="dur" ${dis}></label>
    </div>
    <label class="f"><span>${esc(t('sev'))}</span><div class="seg sev">${[1, 2, 3, 4].map(v => `<button class="${(c.sev || 1) === v ? 'on' : ''}" data-v="${v}" data-esev="${v}" ${dis}>${esc(t('sev' + v))}</button>`).join('')}</div></label>
    <h3>${esc(t('look'))}</h3>
    <div class="grid2"><label class="f"><span>${esc(t('tc'))}</span><input class="inp mono" list="tclist" data-e="tc" value="${esc(c.tc || '')}" ${dis}></label><label class="f"><span>${esc(t('tcs'))} <b>${Math.round((c.tcs ?? 1) * 100)}%</b></span><input type="range" min="0" max="1" step=".05" value="${c.tcs ?? 1}" data-n="tcs" ${dis}></label></div>
    <label class="f"><span>${esc(t('fx'))}</span><input class="inp mono" list="fxlist" data-e="fx" value="${esc(c.fx || '')}" ${dis}></label>
    ${ro ? '' : `<div class="grid2"><label class="f"><span>${esc(t('newsPt'))}</span><input class="inp" data-e="news.pt" value="${esc(c.news && c.news.pt)}"></label><label class="f"><span>${esc(t('newsEn'))}</span><input class="inp" data-e="news.en" value="${esc(c.news && c.news.en)}"></label></div>`}
    <datalist id="tclist">${S.tc.map(x => `<option value="${esc(x)}">`).join('')}</datalist><datalist id="fxlist">${S.fx.map(x => `<option value="${esc(x)}">`).join('')}</datalist>
    <div class="row wrap">
      ${ro ? `<button class="btn cy" data-cdup>${ic('copy')}${esc(t('dup'))}</button>` : `<button class="btn cy" data-csave>${ic('check')}${esc(t('save'))}</button>`}
      <button class="btn" data-ctest>${ic('eye')}${esc(t('test'))}</button>
      ${c.id ? `<button class="btn gh" data-capply>${ic('play')}${esc(t('apply'))}</button>` : ''}
      ${c.kind === 'custom' && c.id ? `<button class="btn red" data-cdel>${ic('trash')}</button>` : ''}
    </div></div>`;
}
const setPath = (o, path, v) => { const k = path.split('.'); let x = o; for (let i = 0; i < k.length - 1; i++) { x[k[i]] = x[k[i]] || {}; x = x[k[i]]; } x[k[k.length - 1]] = v; };
BINDS.climates = p => {
  const F = S.cf;
  $$('[data-cft]', p).forEach(b => b.onclick = () => { F.tab = b.dataset.cft; render(); });
  const cq = $('#cq', p); if (cq) cq.oninput = () => { F.q = cq.value; const pos = cq.selectionStart; render(); const n = $('#cq'); n.focus(); n.setSelectionRange(pos, pos); };
  $$('[data-cnew]', p).forEach(b => b.onclick = () => { S.ce = blankClimate(); render(); });
  $$('[data-ce]', p).forEach(b => b.onclick = () => { S.ce = JSON.parse(JSON.stringify(cat(b.dataset.ce))); if (S.ce.tcs == null) S.ce.tcs = 1; render(); });
  const C = S.ce; if (!C) return;
  $$('[data-e]', p).forEach(i => i.oninput = i.onchange = () => { setPath(C, i.dataset.e, i.value); if (i.tagName === 'SELECT') render(); });
  $$('[data-n]', p).forEach(r => r.oninput = () => { C[r.dataset.n] = +r.value; const b = $('span b', r.closest('label')); if (b) b.textContent = r.dataset.n === 'mix' ? `${Math.round(C.mix * 100)}% ${natL(C.b)}` : r.dataset.n === 'rain' ? Math.round(C.rain * 100) + '%' : r.dataset.n === 'wind' ? Math.round(C.wind * 3.6) + ' km/h' : r.dataset.n === 'hpa' ? `${C.hpa} hPa` : r.dataset.n === 'tcs' ? Math.round(C.tcs * 100) + '%' : r.dataset.n === 'temp' ? `${C.temp > 0 ? '+' : ''}${C.temp}°` : r.value; });
  $$('[data-opt]', p).forEach(b => b.onclick = () => { if (C.kind && C.kind !== 'custom') return; const k = b.dataset.opt; C[k] = C[k] == null ? +b.dataset.def : null; render(); });
  $$('[data-esnow]', p).forEach(b => b.onclick = () => { C.snow = b.dataset.esnow === 'null' ? null : +b.dataset.esnow; render(); });
  $$('[data-esev]', p).forEach(b => b.onclick = () => { C.sev = +b.dataset.esev; render(); });
  $$('[data-icon]', p).forEach(b => b.onclick = () => { C.icon = b.dataset.icon; render(); });
  $$('[data-color]', p).forEach(b => b.onclick = () => { C.color = b.dataset.color; render(); });
  const sv = $('[data-csave]', p); if (sv) sv.onclick = async () => { const r = await act('climSave', { def: C }); if (r && r.saved) S.ce = JSON.parse(JSON.stringify(cat(r.saved))); render(); };
  const du = $('[data-cdup]', p); if (du) du.onclick = () => { const n = JSON.parse(JSON.stringify(C)); n.id = null; n.kind = 'custom'; n.label = { pt: (C.label.pt || '') + ' (cópia)', en: (C.label.en || '') + ' (copy)' }; n.news = n.news || { pt: '', en: '' }; n.desc = n.desc || { pt: '', en: '' }; if (n.tc == null) n.tc = ''; if (n.fx == null) n.fx = ''; S.ce = n; render(); };
  $('[data-ctest]', p).onclick = () => act('preview', { def: C, secs: 30 });
  const ap = $('[data-capply]', p); if (ap) ap.onclick = () => act('apply', { c: C.id, t: S.cfg.tDef, dur: 'slot' });
  const de = $('[data-cdel]', p); if (de) de.onclick = e => { if (armed(e.currentTarget, t('delAsk'))) { act('climDel', { id: C.id }); S.ce = null; } };
};

/* --- EVENTOS --- */
VIEWS.events = () => {
  const evs = (S.d.catalog || []).filter(c => c.kind === 'event' || (c.kind === 'custom' && c.news && c.news.pt));
  const m = S.meta || {};
  const cfg = S.cfg;
  return `<div class="view"><div class="col grow">
    ${bannersHTML()}
    <div class="grid2">
      <div class="box"><div class="row sp"><div><b>${esc(t('evRandom'))}</b><p class="hint">${esc(t('evRandomH'))}</p></div><span class="toggle ${cfg.randomEv ? 'on' : ''}" data-evr><i></i></span></div></div>
      <div class="box"><div class="row sp"><div><b>${esc(t('alerts'))}</b><p class="hint">${esc(t('alertsH'))}</p></div><span class="toggle ${cfg.alert ? 'on' : ''}" data-alr><i></i></span></div>
        <div class="grid2"><label class="f"><span>${esc(t('alertLv'))}</span><div class="seg sev">${[2, 3, 4].map(v => `<button class="${cfg.alertLv === v ? 'on' : ''}" data-v="${v}" data-alv="${v}">${esc(t('sev' + v))}</button>`).join('')}</div></label>
        <label class="f"><span>${esc(t('alertMin'))}</span><div class="seg">${[5, 10, 15, 30].map(v => `<button class="${cfg.alertMin === v ? 'on' : ''}" data-alm="${v}">${v}′</button>`).join('')}</div></label></div></div>
    </div>
    <div class="evgrid">${evs.map(e => { const dur = S.evDur[e.id] || e.dur || 15; const live = m.event && m.event.id === e.id; return `<div class="evc ${live ? 'live' : ''}" style="${cvars(e.color)}">
      <div class="top">${wi(e, '')}<div><h4>${esc(L(e.label))}</h4><span class="sevdot s${e.sev}" style="display:inline-block"></span> <small class="muted">${esc(t('sev' + e.sev))}</small></div></div>
      <p>${esc(L(e.desc) || '')}</p>
      <label class="f"><span>${esc(t('duration'))} <b>${dur} min · ${gameSpan(dur)}</b></span><input type="range" min="2" max="120" step="1" value="${dur}" data-evd="${e.id}"></label>
      <div class="row"><button class="btn cy" style="flex:1" data-evgo="${e.id}">${ic('bolt')}${esc(t('fire'))}</button><button class="btn gh sm" data-evplan="${e.id}" title="${esc(t('planIt'))}">${ic('cal')}</button></div></div>`; }).join('')}</div>
    <div class="row"><span class="toggle ${S.evAnn ? 'on' : ''}" data-evann><i></i>${esc(t('announce'))}</span></div>
  </div></div>`;
};
BINDS.events = p => {
  bindCommon(p);
  $('[data-evr]', p).onclick = () => act('evRandom', { on: !S.cfg.randomEv });
  $('[data-alr]', p).onclick = () => act('alerts', { on: !S.cfg.alert });
  $$('[data-alv]', p).forEach(b => b.onclick = () => act('alerts', { on: S.cfg.alert, lv: +b.dataset.alv }));
  $$('[data-alm]', p).forEach(b => b.onclick = () => act('alerts', { on: S.cfg.alert, min: +b.dataset.alm }));
  $$('[data-evd]', p).forEach(r => r.oninput = () => { S.evDur[r.dataset.evd] = +r.value; $('span b', r.closest('label')).textContent = `${r.value} min · ${gameSpan(+r.value)}`; });
  $$('[data-evgo]', p).forEach(b => b.onclick = () => { const id = b.dataset.evgo; act('evStart', { id, min: S.evDur[id] || cat(id).dur || 15, announce: S.evAnn }); });
  $$('[data-evplan]', p).forEach(b => b.onclick = () => { S.brush.c = b.dataset.evplan; S.brush.tab = 'all'; S.view = 'week'; render(); });
  $('[data-evann]', p).onclick = () => { S.evAnn = !S.evAnn; render(); };
};

/* --- BOLETINS --- */
const KCOL = { boletim: '#2bb5d8', alerta: '#f3b44b', urgente: '#ff5a6a', noticia: '#8a6cff' };
const KICO = { boletim: 'mega', alerta: 'bell', urgente: 'bolt', noticia: 'news' };
function bulletinCard(b, preview) {
  const i18n = b.i18n && b.i18n[LANG];
  const title = i18n ? i18n.title : b.title, text = i18n ? i18n.text : b.text;
  const fc = (b.fc || []).map(f => `<span style="--c:${f.color}">${ic(f.icon)}${esc(gLabel(f.at, S.clock || { mode: 'brasilia24' }))} ${esc(L(f.label))}</span>`).join('');
  const kl = { boletim: t('k_b'), alerta: t('k_a'), urgente: t('k_u'), noticia: t('k_n') }[b.kind] || t('k_b');
  return `<div class="bcard ${b.kind}" style="--k:${KCOL[b.kind] || KCOL.boletim}${preview ? ';animation:none' : ''}"><span class="bi">${ic(b.icon || KICO[b.kind] || 'mega')}</span>
    <div><div class="kk">${esc(kl)}</div><h4>${esc(title)}</h4><p>${esc(text)}</p>${fc ? `<div class="fc">${fc}</div>` : ''}<div class="by">— ${esc(b.who || '')}</div></div></div>`;
}
function tplText(k) {
  const fc = (S.d.forecast || [])[0]; const per = []; const cur = curSlot();
  for (let i = 0; i < 8; i++) { const p = S.planMap[cur + i]; if (p) per.push({ at: slotStart(cur + i, S.clock), d: cat(p.c) }); }
  const lst = per.filter((x, i) => i === 0 || x.d.id !== per[i - 1].d.id).slice(0, 4).map(x => `${gLabel(x.at, S.clock)} ${L(x.d.label).toLowerCase()}`).join(', ');
  const find = f => per.find(x => f(x.d));
  const rainy = find(d => /rain|drizzle|shower|storm|thunder|hurricane/.test(d.a + d.b + d.icon));
  const en = LANG === 'en';
  const T = {
    bomdia: [en ? 'Good morning, town!' : 'Bom dia, cidade!', (en ? 'Today: ' : 'Hoje: ') + (lst || '...') + (fc ? (en ? `. Between ${fc.tmin}° and ${fc.tmax}°.` : `. Temperatura entre ${fc.tmin}° e ${fc.tmax}°.`) : '')],
    chuva: [en ? 'Rain on the way' : 'Chuva a caminho', rainy ? (en ? `${L(rainy.d.label)} expected from ${gLabel(rainy.at, S.clock)}. Keep your umbrella close.` : `${L(rainy.d.label)} prevista a partir das ${gLabel(rainy.at, S.clock)}. Deixem o guarda-chuva por perto.`) : (en ? 'Rain is coming later today.' : 'A chuva deve chegar mais tarde.')],
    frio: [en ? 'Cold front' : 'Frente fria', en ? 'Temperatures dropping. Coats, gloves and a lit fire tonight.' : 'A temperatura vai cair. Casacos, luvas e fogo aceso hoje à noite.'],
    calor: [en ? 'Hot day ahead' : 'Dia de muito calor', en ? 'Strong sun and dry air. Drink water and rest the horses in the shade.' : 'Sol forte e ar seco. Bebam água e deixem os cavalos na sombra.'],
    tempestade: [en ? 'Storm warning' : 'Aviso de tempestade', en ? 'Lightning and strong wind expected. Avoid open fields and tall trees.' : 'Raios e vento forte previstos. Evitem campos abertos e árvores altas.'],
    firme: [en ? 'Fair weather' : 'Tempo firme', en ? 'No rain in sight. A good day for the road and for business.' : 'Nada de chuva no horizonte. Bom dia para a estrada e para os negócios.'],
  };
  return T[k];
}
VIEWS.bulletins = () => {
  const B = S.b;
  const hist = (S.d.bulletins || []).map(b => `<div class="bitem" style="--k:${KCOL[b.kind]}"><div class="t"><b>${esc((b.i18n && b.i18n[LANG] ? b.i18n[LANG].title : b.title))}</b><p>${esc((b.i18n && b.i18n[LANG] ? b.i18n[LANG].text : b.text))}</p><small>${esc(t('kind_' + b.kind))} · ${esc(b.who || '')} · ${fmtAt(b.at)}${b.auto ? ' · auto' : ''}</small></div>${isAdmin() ? `<button class="btn sm gh" data-bdel="${b.id}">${ic('trash')}</button>` : ''}</div>`).join('') || `<div class="empty">${esc(t('noneYet'))}</div>`;
  const fakeFc = []; const cur = curSlot(); for (let i = 0; i < B.attach; i++) { const p = S.planMap[cur + i]; if (p) { const d = cat(p.c); fakeFc.push({ at: slotStart(cur + i, S.clock), label: d.label, icon: d.icon, color: d.color }); } }
  return `<div class="view">
    <div class="col grow">
      <h3>${esc(t('nav_bulletins'))}</h3>
      <div class="box">
        <div class="seg">${['boletim', 'alerta', 'urgente', 'noticia'].map(k => `<button class="${B.kind === k ? 'on' : ''}" data-bk="${k}">${ic(KICO[k])}${esc(t('kind_' + k))}</button>`).join('')}</div>
        <label class="f"><span>${esc(t('quickTpl'))}</span><div class="chips">${['bomdia', 'chuva', 'frio', 'calor', 'tempestade', 'firme'].map(k => `<button class="chipb" data-btpl="${k}">${ic('wand')}${esc(t('tpl_' + k))}</button>`).join('')}</div></label>
        <label class="f"><span>${esc(t('bTitle'))}</span><input class="inp" id="btitle" maxlength="110" value="${esc(B.title)}"></label>
        <label class="f"><span>${esc(t('bText'))}</span><textarea class="inp" id="btext" rows="5" maxlength="900">${esc(B.text)}</textarea></label>
        <label class="f"><span>${esc(t('attach'))}</span><div class="seg">${[0, 2, 4, 6].map(v => `<button class="${B.attach === v ? 'on' : ''}" data-ba="${v}">${v ? esc(t('periods', v)) : esc(t('noAttach'))}</button>`).join('')}</div></label>
        <button class="btn cy big" data-bsend>${ic('mega')}${esc(t('publish'))}</button>
      </div>
    </div>
    <div class="col w34">
      <h3>${esc(t('preview'))}</h3>
      <div id="bprev">${bulletinCard({ kind: B.kind, title: B.title || t('bTitle'), text: B.text || '...', who: S.d.me, fc: hasPlan() ? fakeFc : [] }, true)}</div>
      <h3>${esc(t('history'))}</h3><div class="list" style="display:flex;flex-direction:column;gap:.4rem">${hist}</div>
    </div></div>`;
};
BINDS.bulletins = p => {
  const B = S.b;
  const prev = () => { const cur = curSlot(); const fc = []; for (let i = 0; i < B.attach; i++) { const q = S.planMap[cur + i]; if (q) { const d = cat(q.c); fc.push({ at: slotStart(cur + i, S.clock), label: d.label, icon: d.icon, color: d.color }); } } $('#bprev').innerHTML = bulletinCard({ kind: B.kind, title: B.title || t('bTitle'), text: B.text || '...', who: S.d.me, fc: hasPlan() ? fc : [] }, true); };
  $$('[data-bk]', p).forEach(b => b.onclick = () => { B.kind = b.dataset.bk; render(); });
  $$('[data-ba]', p).forEach(b => b.onclick = () => { B.attach = +b.dataset.ba; render(); });
  $$('[data-btpl]', p).forEach(b => b.onclick = () => { const r = tplText(b.dataset.btpl); B.title = r[0]; B.text = r[1]; if (b.dataset.btpl === 'tempestade') B.kind = 'alerta'; render(); });
  $('#btitle', p).oninput = e => { B.title = e.target.value; prev(); };
  $('#btext', p).oninput = e => { B.text = e.target.value; prev(); };
  $('[data-bsend]', p).onclick = async () => { const r = await act('bulletin', { kind: B.kind, title: B.title, text: B.text, attach: B.attach }); if (r && r.ok !== false && r.role) { B.title = ''; B.text = ''; render(); } };
  $$('[data-bdel]', p).forEach(b => b.onclick = () => act('bulDel', { id: +b.dataset.bdel }));
};

/* --- PREVISÃO (redação / meteorologista) --- */
function fdayHTML(D, i, checkable) {
  const on = !!(S.n && S.n.days.has(D.di));
  return `<div class="fday ${checkable && !on ? 'off' : ''}">${checkable ? `<button class="ck ${on ? 'on' : ''}" data-fdk="${D.di}">${on ? ic('check') : ''}</button>` : `<span></span>`}
    <div class="dn"><b>${i === 0 ? esc(t('today')) : i === 1 ? esc(t('tomorrow')) : esc(tl('dowL')[D.dow])}</b><small>${pad(D.d)}/${pad(D.m)}${D.acc < 100 ? ` · <span class="acc">${esc(t('acc', D.acc))}</span>` : ''}</small></div>
    <div class="ps">${(D.periods || []).map((P, k) => P.c ? `<div class="p" style="--c:${P.color}"><i>${ic(P.icon)}</i><span><b>${esc(L(P.label))}</b>${esc(t('rp' + (k + 1)))} · ${P.rain}% ${ic('drop').replace('<svg', '<svg style="width:.6rem;height:.6rem"')}</span></div>` : '<div class="p"></div>').join('')}</div>
    <div class="tt">${D.tmin}° / ${D.tmax}°<small>${(D.events || []).map(e => esc(L(e.label))).join(', ')}</small></div></div>`;
}
VIEWS.forecast = () => `<div class="view"><div class="col grow">
    ${S.st ? heroHTML(true) : ''}
    <h3>${esc(t('fcT'))}<em>${esc(t('fcE'))}</em></h3>
    ${(S.d.forecast || []).map((D, i) => fdayHTML(D, i, false)).join('')}
    ${hasPlan() ? `<h3>${esc(t('nextPeriods'))}</h3>${nextHTML(8)}` : ''}
  </div></div>`;
BINDS.forecast = p => bindCommon(p);

/* --- REDAÇÃO --- */
VIEWS.news = () => {
  const N = S.n;
  const eds = (S.d.editions || []).map(e => `<div class="bitem" style="--k:#e9b949"><div class="t"><b>${esc(t('edition', e.id))} · ${esc(e.title)}</b><small>${esc(e.who || '')} · ${fmtAt(e.at)}</small>
      <div class="row" style="margin-top:.45rem"><button class="btn sm gh" data-edv="${e.id}">${ic('eye')}${esc(t('view'))}</button><input class="inp" type="number" min="1" max="${S.cfg.printMax || 25}" value="5" style="width:4.5rem;height:2.15rem" id="pq${e.id}"><button class="btn sm" data-edp="${e.id}">${ic('news')}${esc(t('print'))}</button><small class="muted">${esc(t('each', (S.cfg.money || '$') + (S.cfg.price || 0)))}</small>${isAdmin() ? `<button class="btn sm red" data-edd="${e.id}">${ic('trash')}</button>` : ''}</div></div></div>`).join('') || `<div class="empty">${esc(t('noneYet'))}</div>`;
  return `<div class="view">
    <div class="col grow"><h3>${esc(t('fcT'))}<em>${esc(t('inclDays'))}</em></h3>${(S.d.forecast || []).map((D, i) => fdayHTML(D, i, true)).join('')}</div>
    <div class="col w34">
      <div class="box">
        <h3>${esc(S.cfg.news || t('news'))}</h3>
        <label class="f"><span>${esc(t('headline'))}</span><input class="inp" id="nt" maxlength="150" value="${esc(N.title)}"></label>
        <label class="f"><span>${esc(t('subtitle'))}</span><input class="inp" id="ns" maxlength="220" value="${esc(N.sub)}"></label>
        <label class="f"><span>${esc(t('column'))}</span><textarea class="inp" id="nx" rows="8" maxlength="3000">${esc(N.text)}</textarea></label>
        <div class="row"><button class="btn" data-nprev>${ic('eye')}${esc(t('seePaper'))}</button><button class="btn cy" style="flex:1" data-npub>${ic('news')}${esc(t('pubEd'))}</button></div>
      </div>
      <h3>${esc(t('editions'))}</h3>${eds}
    </div></div>`;
};
function draftEdition() {
  const N = S.n; const now = nowEpoch(); const [y, m, d] = gameDate(now, S.clock);
  return { id: '—', title: N.title || t('headline'), sub: N.sub, text: N.text, who: S.d.me, at: now, name: S.cfg.news, slogan: S.cfg.slogan, gdate: { y, m, d }, days: (S.d.forecast || []).filter(D => N.days.has(D.di)) };
}
BINDS.news = p => {
  const N = S.n;
  $$('[data-fdk]', p).forEach(b => b.onclick = () => { const k = +b.dataset.fdk; if (N.days.has(k)) N.days.delete(k); else N.days.add(k); render(); });
  $('#nt', p).oninput = e => { N.title = e.target.value; };
  $('#ns', p).oninput = e => { N.sub = e.target.value; };
  $('#nx', p).oninput = e => { N.text = e.target.value; };
  $('[data-nprev]', p).onclick = () => openPreview(paperHTML(draftEdition(), true));
  $('[data-npub]', p).onclick = async () => { const r = await act('edition', { title: N.title, sub: N.sub, text: N.text, days: [...N.days] }); if (r && r.published) { N.title = ''; N.sub = ''; N.text = ''; render(); } };
  $$('[data-edv]', p).forEach(b => b.onclick = async () => { const r = await post('act', { name: 'edView', data: { id: +b.dataset.edv } }); if (r && r.edition) openPreview(paperHTML(r.edition, true)); });
  $$('[data-edp]', p).forEach(b => b.onclick = () => { const q = +($('#pq' + b.dataset.edp).value || 1); act('print', { id: +b.dataset.edp, qty: q }); });
  $$('[data-edd]', p).forEach(b => b.onclick = () => act('edDel', { id: +b.dataset.edd }));
};
function openPreview(html) { S.preview = true; const c = $('#card'); c.hidden = false; c.style.zIndex = 30; c.innerHTML = html; bindCard(c, true); }
function closePreview() { S.preview = false; const c = $('#card'); c.hidden = true; c.innerHTML = ''; c.style.zIndex = ''; }

/* --- RELÓGIO --- */
VIEWS.clock = () => {
  const c = S.clock || {}; const sc = scaleOf(c); const per = (S.cfg.slotMin || 15);
  const conv = [0, 15, 30, 45].map(mm => { const g = ((mm * 60 * sc + (c.off || 0)) % 86400 + 86400) % 86400; return `<div><b>${pad(g / 3600)}:${pad((g / 60) % 60)}</b><small>XX:${pad(mm)} ${esc(t('realTime'))}</small></div>`; }).join('');
  return `<div class="view">
    <div class="col grow">
      <div class="box">
        <h3>${esc(t('clockT'))}</h3>
        <div class="bigclock"><b id="bigclock">--:--:--</b><div><small id="bigdate"></small><em>${esc(t('realTime'))} <span id="bigreal"></span> · ${c.frozen ? `<span class="tag warn">${ic('lock')}${esc(t('freeze'))}</span>` : `<span class="tag cy">${esc(t('m_' + (c.mode || 'brasilia24')))}</span>`}</em></div></div>
        <div class="dayring"><i id="ringdot"></i></div>
      </div>
      ${c.mode === 'brasilia24' || !c.mode ? `<div class="box"><h3>${esc(t('convT'))}</h3><div class="dial24">${conv}</div><p class="hint">${esc(t('convH', per, Math.round(per * sc / 60 * 10) / 10))}</p></div>` : ''}
      <div class="box"><div class="row sp"><div><b>${esc(t('bridge'))}</b><p class="hint">${esc(t('bridgeH'))}</p></div><span class="toggle ${S.cfg.bridge ? 'on' : ''}" data-bridge><i></i></span></div></div>
    </div>
    <div class="col w30">
      <div class="box">
        <label class="f"><span>${esc(t('mode'))}</span><div class="seg">${['brasilia24', 'real', 'custom'].map(k => `<button class="${(S.cm || c.mode) === k ? 'on' : ''}" data-cm="${k}">${esc(t('m_' + k))}</button>`).join('')}</div></label>
        ${(S.cm || c.mode) === 'custom' ? `<label class="f"><span>${esc(t('scaleL'))}</span><input class="inp" type="number" min="0.1" max="240" step="0.5" id="csc" value="${c.scale || 24}"></label>` : ''}
        <button class="btn cy" data-capm>${esc(t('applyMode'))}</button>
      </div>
      <div class="box"><label class="f"><span>${esc(t('jump'))}</span><div class="row"><input class="inp" type="number" min="0" max="23" id="jh" value="12" style="width:5rem"><b>:</b><input class="inp" type="number" min="0" max="59" id="jm" value="0" style="width:5rem"><button class="btn" style="flex:1" data-jump>${ic('arrow')}${esc(t('jumpBtn'))}</button></div></label>
        <div class="chips">${[6, 9, 12, 15, 18, 21, 0].map(h => `<button class="chipb" data-jq="${h}">${pad(h)}:00</button>`).join('')}</div></div>
      <div class="box"><div class="row sp"><div><b>${esc(t('freeze'))}</b><p class="hint">${esc(t('freezeH'))}</p></div><span class="toggle ${c.frozen ? 'on' : ''}" data-frz><i></i></span></div></div>
      <div class="box"><label class="f"><span>${esc(t('align'))}</span><div class="row"><input class="inp" type="number" min="0" max="23" id="ah" value="${S.cfg.startHour || 0}" style="width:5rem"><button class="btn gh" style="flex:1" data-align>${esc(t('align'))}</button></div></label><p class="hint">${esc(t('alignH', pad(S.cfg.startHour || 0) + ':00'))}</p>
        <button class="btn sm red" data-creset>${esc(t('reset'))}</button></div>
    </div></div>`;
};
BINDS.clock = p => {
  $$('[data-cm]', p).forEach(b => b.onclick = () => { S.cm = b.dataset.cm; render(); });
  $('[data-capm]', p).onclick = () => { const m = S.cm || S.clock.mode; act('clock', { op: 'mode', mode: m, scale: m === 'custom' ? +($('#csc').value || 24) : undefined }); S.cm = null; };
  $('[data-jump]', p).onclick = () => act('clock', { op: 'jump', h: +$('#jh').value, m: +$('#jm').value });
  $$('[data-jq]', p).forEach(b => b.onclick = () => act('clock', { op: 'jump', h: +b.dataset.jq, m: 0 }));
  $('[data-frz]', p).onclick = () => act('clock', { op: 'freeze', on: !S.clock.frozen });
  $('[data-align]', p).onclick = () => act('clock', { op: 'align', h: +$('#ah').value });
  $('[data-creset]', p).onclick = () => act('clock', { op: 'reset' });
  $('[data-bridge]', p).onclick = () => act('bridge', { on: !S.cfg.bridge });
};

/* --- REGISTRO --- */
VIEWS.log = () => `<div class="view"><div class="col grow"><h3>${esc(t('logT'))}</h3><div class="logl">${(S.d.logs || []).map(l => `<div><small>${fmtAt(l.at)}</small><span class="tag">${esc(l.kind)}</span><b>${esc(l.who || '')}</b><span>${esc(l.text)}</span></div>`).join('') || `<div class="empty">${esc(t('noneYet'))}</div>`}</div></div></div>`;
BINDS.log = () => { };

/* ---------------------------------------------------------------- cartões (jogador e itens) */
const cardHead = (title, icon) => `<header class="head"><div class="title"><h1>${esc(title)}</h1><span class="sticker"><img src="img/g-white.png" alt=""></span></div>
  <div class="topr"><div class="lang"><button data-l="pt" class="${LANG === 'pt' ? 'on' : ''}">PT</button><button data-l="en" class="${LANG === 'en' ? 'on' : ''}">EN</button></div><button class="close-pill" data-close>${esc(t('close'))}<span class="x">${ic('x')}</span></button></div></header>`;
const CARDS = {};
CARDS.player = d => {
  S.cardData = d; S.meta = d.meta || S.meta;
  const today = d.today ? `<h3>${esc(t('todayFc'))}<em>${esc(t('fromPaper', d.news || t('news')))}</em></h3>${fdayHTML(d.today, 0, false)}` : `<p class="hint">${esc(t('buyPaper'))}${d.edition ? ` · ${esc(t('edition', d.edition.id))}: ${esc(d.edition.title)}` : ''}</p>`;
  const bl = (d.bulletins || []).filter(Boolean).map(b => bulletinCard(b, true)).join('');
  return `<div class="icard">${cardHead(t('tempoT'))}${heroHTML(true)}${today}${bl ? `<h3>${esc(t('lastB'))}</h3>${bl}` : ''}</div>`;
};
CARDS.thermo = d => {
  const c = d.temp ? d.temp.c : 20;
  const lvl = clamp((c + 30) / 75, .03, 1);
  const f = c < -10 ? 1 : c < 0 ? 2 : c < 8 ? 3 : c < 16 ? 4 : c < 25 ? 5 : c < 31 ? 6 : c < 38 ? 7 : 8;
  return `<div class="icard">${cardHead(t('thermoT'))}<div class="tube"><div class="glass"><i style="height:${lvl * 100}%"></i></div>
    <div class="read"><b id="thermoval">${tempStr(c)}</b><p>${esc(t('feels'))}: <b>${esc(t('f' + f))}</b></p><p class="hint">${esc(t('wind'))}: ${d.temp ? d.temp.wind : 0} km/h${d.temp && d.temp.interior ? ' · ' + esc(t('inside')) : ''}</p>
    </div></div>${heroHTML(true)}</div>`;
};
CARDS.baro = d => {
  const h = clamp(d.hpa || 1010, 950, 1050);
  const ang = -120 + ((h - 950) / 100) * 240;
  const words = [['b_storm', 965], ['b_rain', 990], ['b_change', 1008], ['b_fair', 1025], ['b_dry', 1042]];
  const lab = words.map(([k, v]) => { const a = (-120 + ((v - 950) / 100) * 240) * Math.PI / 180; return `<text x="${100 + Math.sin(a) * 66}" y="${104 - Math.cos(a) * 66}" fill="#c9cdd2" font-size="8.5" font-family="Oswald" text-anchor="middle" style="text-transform:uppercase;letter-spacing:.5px">${esc(t(k))}</text>`; }).join('');
  const ticks = []; for (let v = 950; v <= 1050; v += 5) { const a = (-120 + ((v - 950) / 100) * 240) * Math.PI / 180; const r1 = v % 25 === 0 ? 80 : 84; ticks.push(`<line x1="${100 + Math.sin(a) * r1}" y1="${100 - Math.cos(a) * r1}" x2="${100 + Math.sin(a) * 90}" y2="${100 - Math.cos(a) * 90}" stroke="#fff" stroke-opacity="${v % 25 === 0 ? .9 : .4}" stroke-width="${v % 25 === 0 ? 1.6 : 1}"/>`); }
  const dial = `<svg class="dial" viewBox="0 0 200 200"><circle cx="100" cy="100" r="96" fill="#15161a" stroke="#2bb5d8" stroke-width="3"/><circle cx="100" cy="100" r="92" fill="none" stroke="rgba(255,255,255,.08)"/>${ticks.join('')}${lab}
    <g style="transform:rotate(${ang}deg);transform-origin:100px 100px;transition:transform 1.5s cubic-bezier(.3,1.4,.5,1)"><path d="M100 100 L100 26" stroke="#ff5a6a" stroke-width="3"/><path d="M100 100 L100 118" stroke="#ff5a6a" stroke-width="5"/></g><circle cx="100" cy="100" r="7" fill="#fff"/>
    <text x="100" y="150" text-anchor="middle" fill="#fff" font-family="Oswald" font-size="16">${h} hPa</text></svg>`;
  const per = (d.periods || []).map(p => `<div class="nx"><span class="gt">${gLabel(p.at, S.clock)}</span>${wi(p)}<b>${esc(L(p.label))}</b><small>${p.temp}°</small></div>`).join('');
  return `<div class="icard">${cardHead(t('baroT'))}<p class="hint">${esc(t('baroLead'))}</p><div class="gauge">${dial}<div class="read"><b>${h}</b><small>hPa</small><br><span class="trend ${d.trend}">${ic(d.trend)}${esc(t(d.trend))}</span></div></div><div class="next">${per}</div></div>`;
};
function moonSVG(phase) {
  const k = phase / 8; const r = 40; const cx = 50;
  const lit = k <= .5 ? k * 2 : (1 - k) * 2;
  const dx = r * (1 - 2 * lit);
  const side = k <= .5 ? 1 : 0;
  return `<svg class="moon" viewBox="0 0 100 100" style="stroke:none"><circle cx="50" cy="50" r="${r}" fill="#2b2418"/><path d="M50 10 A40 40 0 0 ${side} 50 90 A${Math.abs(dx)} 40 0 0 ${(dx > 0) === (side === 1) ? 1 : 0} 50 10Z" fill="#f6eed8"/><circle cx="50" cy="50" r="${r}" fill="none" stroke="#2b2418" stroke-width="2"/></svg>`;
}
CARDS.almanac = d => {
  const now = nowEpoch(); const c = S.clock;
  const [y, m, dd] = gameDate(now, c);
  const idx = gameDayIdx(now, c);
  const phase = Math.round(((idx % 29.53) / 29.53) * 8) % 8;
  const len = 12 + 2.5 * Math.cos(((m - 6.5) / 12) * 2 * Math.PI);
  const rise = 12 - len / 2, set = 12 + len / 2;
  const hm = v => `${pad(Math.floor(v))}:${pad((v % 1) * 60)}`;
  const lore = tl('lores')[(d.seed || idx) % tl('lores').length];
  const nx = (d.periods || []).map(p => `<div>${ic(p.icon)}<b>${gLabel(p.at, c)}</b><br>${esc(L(p.label))}</div>`).join('');
  return `<div class="paper alm"><button class="x" data-close>${ic('x')}</button>
    <div class="mast"><h1>${esc(t('almT'))}</h1><p>${esc(gDateL(now, c, true))}${d.seasonLabel ? ' · ' + esc(L(d.seasonLabel)) : ''}</p></div>
    <div class="grid2" style="margin-top:1rem;grid-template-columns:auto 1fr;align-items:center">${moonSVG(phase)}<div><b style="font-size:1.6rem">${esc(tl('moonN')[phase])}</b><br><span>${esc(t('moon'))}</span></div></div>
    <div class="grid2" style="margin-top:1rem"><div class="cell2"><small>${esc(t('sunrise'))}</small><b>${hm(rise)}</b></div><div class="cell2"><small>${esc(t('sunset'))}</small><b>${hm(set)}</b></div></div>
    <div class="lore">“${esc(lore)}”<br><small style="font-size:.8rem;letter-spacing:.1em;text-transform:uppercase">${esc(t('lore'))}</small></div>
    <div class="nexts">${nx}</div></div>`;
};
function paperHTML(e, preview) {
  const c = S.clock || { mode: 'brasilia24' };
  const gd = e.gdate ? `${e.gdate.d} ${LANG === 'en' ? '' : 'de '}${tl('months')[e.gdate.m - 1]}${LANG === 'en' ? ',' : ' de'} ${e.gdate.y}` : '';
  const days = (e.days || []).map(D => `<div class="wd"><b>${esc(tl('dowL')[D.dow])}</b><small>${pad(D.d)}/${pad(D.m)}</small>
    <div class="ps">${(D.periods || []).map((P, k) => P.c ? `<span>${ic(P.icon)}${esc(t('rp' + (k + 1)))}</span>` : '<span></span>').join('')}</div>
    <small>${esc(L((D.periods.find(P => P.c) || {}).label || ''))}<br>${D.tmin}° – ${D.tmax}° · ${esc(t('rainP', Math.max(...D.periods.map(P => P.rain || 0))))}</small></div>`).join('');
  const ev = []; (e.days || []).forEach(D => (D.events || []).forEach(x => ev.push(`${L(x.label)} (${tl('dow')[D.dow]})`)));
  return `<div class="paper"><button class="x" data-close>${ic('x')}</button>
    <div class="mast"><h1>${esc(e.name || S.cfg.news || t('news'))}</h1><p>${esc(L(e.slogan) || '')}</p></div>
    <div class="dl"><span>${esc(gd)}</span><span>${esc(t('editionN', e.id))}</span></div>
    <h2>${esc(e.title)}</h2>${e.sub ? `<p class="sub">${esc(e.sub)}</p>` : ''}
    ${e.text ? `<div class="txt">${esc(e.text)}</div>` : ''}
    ${days ? `<div class="wx"><h3>${esc(t('weatherSec'))}</h3><div class="wdays">${days}</div>${ev.length ? `<div class="warn">${esc(t('warnEv', ev.join(', ')))}</div>` : ''}</div>` : ''}
    <p class="sig">— ${esc(e.who || '')}</p></div>`;
}
CARDS.paper = d => paperHTML(d);
function bindCard(host, isPreview) {
  $$('[data-close]', host).forEach(b => b.onclick = () => isPreview ? closePreview() : close());
  $$('.lang button', host).forEach(b => b.onclick = () => { LANG = b.dataset.l; post('lang', { lang: LANG }); if (S.open && CARDS[S.open]) { host.innerHTML = CARDS[S.open](S.cardData || {}); bindCard(host); } });
}

/* ---------------------------------------------------------------- boletim na tela */
function showBulletin(b, secs, sound, lang) {
  if (lang) LANG = lang;
  const wrap = $('#bulletins');
  const el = document.createElement('div');
  el.innerHTML = bulletinCard(b);
  const card = el.firstElementChild;
  const life = document.createElement('i'); life.className = 'life'; life.style.animationDuration = `${secs || 14}s`; card.appendChild(life);
  wrap.prepend(card);
  while (wrap.children.length > 2) wrap.lastElementChild.remove();
  if (sound !== false) bell(b.kind === 'urgente');
  setTimeout(() => card.classList.add('out'), (secs || 14) * 1000);
  setTimeout(() => card.remove(), (secs || 14) * 1000 + 450);
}

/* ---------------------------------------------------------------- listas de filtros (timecycle/postfx) */
fetch('data/timecycles.json').then(r => r.json()).then(j => { S.tc = j; }).catch(() => { });
fetch('data/animpostfx.json').then(r => r.json()).then(j => { S.fx = j; }).catch(() => { });
setInterval(() => { if (S.open) tick(); }, 1000);
