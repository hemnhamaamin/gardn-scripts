/* ==========================================================================
   Garden Studios · Garden Foto · tela / window
   ========================================================================== */
'use strict';
const isCEF = typeof GetParentResourceName === 'function';
const RES = isCEF ? GetParentResourceName() : 'Garden-Foto';
const $ = (s, r = document) => r.querySelector(s);
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));

/* ------------------------------------------------------------------ textos */
const I18N = {
  pt: {
    photo_mode: 'Modo Foto', free: 'Livre', orbit: 'Orbitar', panel: 'Painel', exit: 'Sair', shoot: 'Fotografar', clean: 'Tela limpa',
    t_cam: 'Câmera', t_color: 'Cor', t_fx: 'Efeitos', t_frame: 'Moldura', t_guides: 'Guias', t_world: 'Mundo', t_me: 'Personagem', t_light: 'Luz', t_saved: 'Salvos', t_gallery: 'Galeria', t_places: 'Lugares', s_places: 'Lugares padrão com um clique', pl_note: 'Clique num lugar: você vai até lá escondido e a câmera fica posicionada, sempre com a mesma hora e clima. Ajustou a câmera? Use <b>Salvar ajuste</b> e ela fica assim para sempre.', pl_go: 'Ir', pl_here: 'Aqui', pl_save: 'Salvar ajuste', pl_reset: 'Voltar ao padrão', pl_back: 'Voltar para onde eu estava', pl_fixed: 'ajustado', pl_wait: 'Indo...',
    s_cam: 'Lente, movimento e enquadramento', s_color: 'Filtros nativos do Modo Foto e gradação de cor', s_fx: 'Vinheta, grão, luz e foco', s_frame: 'Bordas de cinema, moldura, legenda e data',
    s_guides: 'Grades de composição e o que aparece na tela', s_world: 'Hora e clima só para você', s_me: 'Pose, expressão e quem aparece', s_light: 'Luzes de estúdio (só você vê)', s_saved: 'Seus visuais e pontos de câmera', s_gallery: 'Fotos desta sessão',
    mode: 'Modo', lens: 'Lente', fov: 'Campo de visão', roll: 'Inclinação', speed: 'Velocidade', smooth: 'Suavidade', sens: 'Sensibilidade do mouse', shake: 'Mão tremida', mblur: 'Desfoque de movimento',
    lookMe: 'Mirar em mim', lookMe_d: 'A câmera livre fica sempre apontada para você', framing: 'Enquadramentos rápidos',
    f_front: 'Frente', f_face: 'Rosto', f_side: 'Perfil', f_back: 'Costas', f_low: 'Herói', f_high: 'De cima', f_drone: 'Drone', f_wide: 'Aberto',
    spots: 'Pontos de câmera', spot_name: 'Nome do ponto', save: 'Salvar', go: 'Ir', no_spots: 'Salve posições de câmera para voltar nelas depois.',
    looks: 'Visuais prontos', filter: 'Filtro', strength: 'Força', grade: 'Gradação de cor', all: 'Todos', g_game: 'Jogo', g_modern: 'Moderno', g_vintage: 'Vintage',
    vig: 'Vinheta', grain: 'Grão de filme', wash: 'Clarear', dark: 'Escurecer', leak: 'Vazamento de luz', side: 'Lado', tint: 'Véu de cor',
    l_none: 'Nada', l_warm: 'Quente', l_cool: 'Frio', l_rose: 'Rosa', l_gold: 'Dourado',
    blurBg: 'Desfocar fundo', blurBg_d: 'Modo retrato: você nítido e o fundo desfocado', blurStr: 'Força do desfoque',
    dof: 'Profundidade de campo', dof_d: 'Desfoca o que está fora do foco', dofAuto: 'Foco em mim', dofAuto_d: 'O foco segue a distância até você', focus: 'Distância do foco', depth: 'Área nítida',
    dof_note: 'Usa o desfoque nativo do jogo. Funciona melhor com lentes longas (85 mm ou mais).',
    bars: 'Bordas de cinema', bar_color: 'Cor das bordas', off: 'Sem', frame: 'Moldura', frame_color: 'Cor da moldura',
    fr_none: 'Sem', fr_thin: 'Fina', fr_polaroid: 'Instantânea', fr_film: 'Filme', fr_old: 'Álbum', fr_museum: 'Galeria', fr_cabinet: 'Estúdio 1899',
    caption: 'Legenda', caption_ph: 'Escreva uma legenda...', font: 'Letra', ft_fell: 'Antiga', ft_oswald: 'Cartaz', ft_inter: 'Simples', ft_mono: 'Máquina', pos: 'Posição', size: 'Tamanho',
    date: 'Carimbo de data', date_d: 'Data no canto da foto', ds_orange: 'Digital', ds_white: 'Branca', ds_old: 'Antiga', date_text: 'Texto do carimbo (vazio = data de hoje)',
    grid: 'Grade', gr_none: 'Sem', gr_thirds: 'Terços', gr_phi: 'Áurea', gr_grid: 'Quadros', gr_diag: 'Diagonais', gr_center: 'Centro',
    level: 'Nível do horizonte', level_d: 'Linha que mostra a inclinação', safe: 'Área segura', safe_d: 'Margem de 10% para cortes', info: 'Informações da câmera', info_d: 'Lente, FOV e distância embaixo',
    keys: 'Teclas', time: 'Hora', time_d: 'Muda a hora só para você', clearAir: 'Sem neblina', clearAir_d: 'Tira névoa, fumaça e poeira só para você', weather: 'Clima', weather_d: 'Muda o clima só para você', hour: 'Hora', minute: 'Minuto',
    tm_dawn: 'Amanhecer', tm_morning: 'Manhã', tm_noon: 'Meio-dia', tm_after: 'Tarde', tm_sunset: 'Pôr do sol', tm_dusk: 'Anoitecer', tm_night: 'Noite', tm_late: 'Madrugada',
    freezeMe: 'Travar personagem', freezeMe_d: 'Você não sai do lugar', hideMe: 'Esconder eu', hideMe_d: 'Some só na sua tela', hideOthers: 'Esconder outros jogadores', hideOthers_d: 'Paisagem sem ninguém (só na sua tela)',
    lookCam: 'Olhar para a câmera', lookCam_d: 'A cabeça segue a câmera', heading: 'Girar personagem', faceCam: 'Virar para a câmera', expr: 'Expressão', poses: 'Poses do estúdio', scen: 'Cenas', stop: 'Parar pose',
    light_add: 'Luz aqui', light_cam: 'Luz na câmera', light: 'Luz', on: 'Ligada', intensity: 'Intensidade', range: 'Alcance', here: 'Mover para cá', del: 'Apagar', follow: 'Presa na câmera',
    no_lights: 'Coloque até %d luzes. "Luz aqui" fica fixa onde a câmera está; "Luz na câmera" anda com ela, como um rebatedor.',
    presets: 'Meus visuais', preset_name: 'Nome do visual', apply: 'Usar', no_presets: 'Monte um visual (filtro, efeitos, moldura...) e salve aqui.', reset_all: 'Voltar ao padrão',
    gallery_off: 'A galeria precisa do recurso <b>screenshot-basic</b>. Sem ele, aperte <b>H</b> para limpar a tela e tire o print com <b>F12</b> (Steam) ou <b>PrtSc</b>.',
    no_photos: 'Suas fotos aparecem aqui. Aperte <b>ENTER</b> ou clique para fotografar.', send: 'Enviar', close: 'Fechar', sending: 'Enviando...', caption_send: 'Legenda para o envio (opcional)',
    timer: 'Temporizador', far: 'Limite de distância da câmera', speed_u: 'm/s',
    nav_note: 'Com o painel aberto a câmera continua solta: <b>WASD</b> anda, <b>E/Q</b> sobe e desce, <b>SHIFT/CTRL</b> rápido e lento, <b>arraste fora do painel</b> para olhar e use a <b>roda</b> para zoom.',
    k_move: 'Mover', k_updown: 'Subir / descer', k_look: 'Olhar', k_zoom: 'Zoom', k_roll: 'Inclinar', k_fast: 'Rápido / lento', k_shot: 'Fotografar', k_panel: 'Painel', k_clean: 'Tela limpa',
    k_mode: 'Livre / orbitar', k_bars: 'Bordas', k_grid: 'Grade', k_filter: 'Filtro', k_speed: 'Velocidade', k_reset: 'Zerar inclinação', k_exit: 'Sair', k_more: 'TAB painel · H tela limpa · ENTER foto',
    lk_clean: 'Limpo', lk_clean_d: 'Sem efeitos', lk_west: 'Faroeste', lk_west_d: 'Cânion e cinema', lk_sepia: 'Sépia 1899', lk_sepia_d: 'Álbum antigo', lk_moody: 'Sombrio', lk_moody_d: 'Escuro e chapado',
    lk_trailer: 'Trailer', lk_trailer_d: 'Bordas 2.76', lk_insta: 'Instantânea', lk_insta_d: 'Moldura e data', lk_studio: 'Estúdio', lk_studio_d: 'Retrato de época', lk_dream: 'Sonho', lk_dream_d: 'Brilho e rosa',
  },
  en: {
    photo_mode: 'Photo Mode', free: 'Free', orbit: 'Orbit', panel: 'Panel', exit: 'Exit', shoot: 'Take photo', clean: 'Clean screen',
    t_cam: 'Camera', t_color: 'Color', t_fx: 'Effects', t_frame: 'Frame', t_guides: 'Guides', t_world: 'World', t_me: 'Character', t_light: 'Light', t_saved: 'Saved', t_gallery: 'Gallery', t_places: 'Places', s_places: 'One-click standard places', pl_note: 'Click a place: you go there hidden and the camera is set, always with the same time and weather. Adjusted the camera? Use <b>Save adjustment</b> and it stays like that.', pl_go: 'Go', pl_here: 'Here', pl_save: 'Save adjustment', pl_reset: 'Back to default', pl_back: 'Back to where I was', pl_fixed: 'adjusted', pl_wait: 'Going...',
    s_cam: 'Lens, movement and framing', s_color: 'Native photo filters and color grades', s_fx: 'Vignette, grain, light and focus', s_frame: 'Cinematic bars, frame, caption and date',
    s_guides: 'Composition grids and on-screen info', s_world: 'Time and weather only for you', s_me: 'Pose, expression and who shows up', s_light: 'Studio lights (only you see them)', s_saved: 'Your looks and camera spots', s_gallery: 'Photos from this session',
    mode: 'Mode', lens: 'Lens', fov: 'Field of view', roll: 'Roll', speed: 'Speed', smooth: 'Smoothing', sens: 'Mouse sensitivity', shake: 'Hand shake', mblur: 'Motion blur',
    lookMe: 'Aim at me', lookMe_d: 'The free camera always points at you', framing: 'Quick framing',
    f_front: 'Front', f_face: 'Face', f_side: 'Profile', f_back: 'Back', f_low: 'Hero', f_high: 'High', f_drone: 'Drone', f_wide: 'Wide',
    spots: 'Camera spots', spot_name: 'Spot name', save: 'Save', go: 'Go', no_spots: 'Save camera positions to come back to them later.',
    looks: 'Ready looks', filter: 'Filter', strength: 'Strength', grade: 'Color grade', all: 'All', g_game: 'Game', g_modern: 'Modern', g_vintage: 'Vintage',
    vig: 'Vignette', grain: 'Film grain', wash: 'Lighten', dark: 'Darken', leak: 'Light leak', side: 'Side', tint: 'Color veil',
    l_none: 'None', l_warm: 'Warm', l_cool: 'Cool', l_rose: 'Rose', l_gold: 'Gold',
    blurBg: 'Blur background', blurBg_d: 'Portrait mode: you sharp, background blurred', blurStr: 'Blur strength',
    dof: 'Depth of field', dof_d: 'Blurs what is out of focus', dofAuto: 'Focus on me', dofAuto_d: 'Focus follows the distance to you', focus: 'Focus distance', depth: 'Sharp area',
    dof_note: "Uses the game's native blur. Works best with long lenses (85 mm or more).",
    bars: 'Cinematic bars', bar_color: 'Bar color', off: 'Off', frame: 'Frame', frame_color: 'Frame color',
    fr_none: 'None', fr_thin: 'Thin', fr_polaroid: 'Instant', fr_film: 'Film', fr_old: 'Album', fr_museum: 'Gallery', fr_cabinet: 'Studio 1899',
    caption: 'Caption', caption_ph: 'Write a caption...', font: 'Font', ft_fell: 'Old', ft_oswald: 'Poster', ft_inter: 'Plain', ft_mono: 'Typewriter', pos: 'Position', size: 'Size',
    date: 'Date stamp', date_d: 'Date in the corner', ds_orange: 'Digital', ds_white: 'White', ds_old: 'Old', date_text: 'Stamp text (empty = today)',
    grid: 'Grid', gr_none: 'None', gr_thirds: 'Thirds', gr_phi: 'Golden', gr_grid: 'Squares', gr_diag: 'Diagonals', gr_center: 'Center',
    level: 'Horizon level', level_d: 'Line that shows the roll', safe: 'Safe area', safe_d: '10% margin for crops', info: 'Camera info', info_d: 'Lens, FOV and distance at the bottom',
    keys: 'Keys', time: 'Time', time_d: 'Changes the time only for you', clearAir: 'No fog', clearAir_d: 'Removes fog, smoke and dust only for you', weather: 'Weather', weather_d: 'Changes the weather only for you', hour: 'Hour', minute: 'Minute',
    tm_dawn: 'Dawn', tm_morning: 'Morning', tm_noon: 'Noon', tm_after: 'Afternoon', tm_sunset: 'Sunset', tm_dusk: 'Dusk', tm_night: 'Night', tm_late: 'Late night',
    freezeMe: 'Lock character', freezeMe_d: "You don't move", hideMe: 'Hide me', hideMe_d: 'Only on your screen', hideOthers: 'Hide other players', hideOthers_d: 'Empty landscape (only on your screen)',
    lookCam: 'Look at camera', lookCam_d: 'The head follows the camera', heading: 'Turn character', faceCam: 'Face the camera', expr: 'Expression', poses: 'Studio poses', scen: 'Scenes', stop: 'Stop pose',
    light_add: 'Light here', light_cam: 'Camera light', light: 'Light', on: 'On', intensity: 'Intensity', range: 'Range', here: 'Move here', del: 'Delete', follow: 'Follows the camera',
    no_lights: 'Place up to %d lights. "Light here" stays where the camera is; "Camera light" moves with it, like a reflector.',
    presets: 'My looks', preset_name: 'Look name', apply: 'Use', no_presets: 'Build a look (filter, effects, frame...) and save it here.', reset_all: 'Back to default',
    gallery_off: 'The gallery needs the <b>screenshot-basic</b> resource. Without it, press <b>H</b> to clear the screen and take your screenshot with <b>F12</b> (Steam) or <b>PrtSc</b>.',
    no_photos: 'Your photos show up here. Press <b>ENTER</b> or click to take one.', send: 'Send', close: 'Close', sending: 'Sending...', caption_send: 'Caption for sending (optional)',
    timer: 'Self timer', far: 'Camera distance limit', speed_u: 'm/s',
    nav_note: 'The camera stays loose with the panel open: <b>WASD</b> moves, <b>E/Q</b> up and down, <b>SHIFT/CTRL</b> fast and slow, <b>drag outside the panel</b> to look and use the <b>wheel</b> to zoom.',
    k_move: 'Move', k_updown: 'Up / down', k_look: 'Look', k_zoom: 'Zoom', k_roll: 'Roll', k_fast: 'Fast / slow', k_shot: 'Take photo', k_panel: 'Panel', k_clean: 'Clean screen',
    k_mode: 'Free / orbit', k_bars: 'Bars', k_grid: 'Grid', k_filter: 'Filter', k_speed: 'Speed', k_reset: 'Reset roll', k_exit: 'Exit', k_more: 'TAB panel · H clean · ENTER photo',
    lk_clean: 'Clean', lk_clean_d: 'No effects', lk_west: 'Western', lk_west_d: 'Canyon & cinema', lk_sepia: 'Sepia 1899', lk_sepia_d: 'Old album', lk_moody: 'Moody', lk_moody_d: 'Dark and flat',
    lk_trailer: 'Trailer', lk_trailer_d: '2.76 bars', lk_insta: 'Instant', lk_insta_d: 'Frame and date', lk_studio: 'Studio', lk_studio_d: 'Period portrait', lk_dream: 'Dream', lk_dream_d: 'Glow and rose',
  },
};
const WEATHER = {
  pt: { SUNNY: 'Sol', CLOUDS: 'Nuvens', HIGHPRESSURE: 'Céu limpo', OVERCAST: 'Nublado', OVERCASTDARK: 'Nublado escuro', MISTY: 'Neblina leve', FOG: 'Neblina', DRIZZLE: 'Garoa', RAIN: 'Chuva', SHOWER: 'Pancada', THUNDER: 'Trovões', THUNDERSTORM: 'Tempestade', SNOWLIGHT: 'Neve fraca', SNOW: 'Neve', BLIZZARD: 'Nevasca', SANDSTORM: 'Areia', HAIL: 'Granizo', WHITEOUT: 'Branco total' },
  en: { SUNNY: 'Sunny', CLOUDS: 'Clouds', HIGHPRESSURE: 'Clear sky', OVERCAST: 'Overcast', OVERCASTDARK: 'Dark overcast', MISTY: 'Misty', FOG: 'Fog', DRIZZLE: 'Drizzle', RAIN: 'Rain', SHOWER: 'Shower', THUNDER: 'Thunder', THUNDERSTORM: 'Storm', SNOWLIGHT: 'Light snow', SNOW: 'Snow', BLIZZARD: 'Blizzard', SANDSTORM: 'Sandstorm', HAIL: 'Hail', WHITEOUT: 'Whiteout' },
};
let lang = 'pt';
const T = (k, ...a) => { let s = (I18N[lang] || I18N.pt)[k] ?? I18N.pt[k] ?? k; a.forEach(v => { s = s.replace(/%[ds]/, v); }); return s; };

/* ------------------------------------------------------------------ ícones */
const P = {
  cam: '<path d="M14.5 4h-5L7 7H4a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-3l-2.5-3z"/><circle cx="12" cy="13" r="3.5"/>',
  color: '<circle cx="13.5" cy="6.5" r="1.3"/><circle cx="17.5" cy="10.5" r="1.3"/><circle cx="8.5" cy="7.5" r="1.3"/><circle cx="6.5" cy="12.5" r="1.3"/><path d="M12 2C6.5 2 2 6.5 2 12s4.5 10 10 10c.9 0 1.6-.7 1.6-1.6 0-.4-.2-.8-.4-1.1-.3-.3-.4-.7-.4-1.1 0-.9.7-1.6 1.6-1.6H16c3.1 0 5.6-2.5 5.6-5.6C21.9 6 17.5 2 12 2z"/>',
  fx: '<path d="M12 3l1.9 5.8L20 10l-6.1 1.2L12 17l-1.9-5.8L4 10l6.1-1.2z"/><path d="M19 15l.9 2.1L22 18l-2.1.9L19 21l-.9-2.1L16 18l2.1-.9z"/>',
  frame: '<rect x="3" y="3" width="18" height="18" rx="2"/><rect x="7" y="7" width="10" height="10" rx="1"/>',
  guides: '<rect x="3" y="3" width="18" height="18" rx="2"/><path d="M9 3v18M15 3v18M3 9h18M3 15h18"/>',
  world: '<path d="M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9z"/>',
  me: '<circle cx="12" cy="7" r="4"/><path d="M5.5 21a6.5 6.5 0 0 1 13 0"/>',
  light: '<path d="M9 18h6M10 22h4M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.2 1 2V18h6v-1.3c0-.8.4-1.5 1-2A7 7 0 0 0 12 2z"/>',
  saved: '<path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z"/>',
  places: '<path d="M3 7l6-3 6 3 6-3v13l-6 3-6-3-6 3z"/><path d="M9 4v13M15 7v13"/>',
  gallery: '<rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><path d="M21 15l-5-5L5 21"/>',
  x: '<path d="M18 6L6 18M6 6l12 12"/>', eye: '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/>',
  eyeoff: '<path d="M17.9 17.9A10.1 10.1 0 0 1 12 20C5 20 1 12 1 12a18.5 18.5 0 0 1 5.1-5.9M9.9 4.2A9.1 9.1 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.2 3.2M1 1l22 22"/>',
  timer: '<circle cx="12" cy="13" r="8"/><path d="M12 9v4l2 2M10 2h4"/>', aperture: '<circle cx="12" cy="12" r="10"/><path d="M14.3 8l5.7 9.9M9.7 8h11.5M7.4 12l5.7-9.9M9.7 16L4 6.1M14.3 16H2.8M16.6 12l-5.7 9.9"/>',
  trash: '<path d="M3 6h18M8 6V4h8v2M19 6l-1 14H6L5 6"/>', pin: '<path d="M12 22s7-6.2 7-12a7 7 0 0 0-14 0c0 5.8 7 12 7 12z"/><circle cx="12" cy="10" r="2.5"/>',
  send: '<path d="M22 2L11 13M22 2l-7 20-4-9-9-4z"/>', min: '<path d="M15 3h6v6M9 21H3v-6M21 3l-7 7M3 21l7-7"/>', play: '<path d="M6 4l14 8-14 8z"/>', stop: '<rect x="6" y="6" width="12" height="12" rx="1"/>',
  rot: '<path d="M21 12a9 9 0 1 1-3-6.7L21 8M21 3v5h-5"/>', face: '<circle cx="12" cy="12" r="10"/><path d="M8 14s1.5 2 4 2 4-2 4-2M9 9h.01M15 9h.01"/>',
  front: '<circle cx="12" cy="8" r="3"/><path d="M6 21v-2a6 6 0 0 1 12 0v2"/>', side: '<path d="M10 4a3 3 0 1 1 0 6M9 21v-5l-2-4 4-2 4 3v8"/>', back: '<circle cx="12" cy="8" r="3"/><path d="M6 21v-2a6 6 0 0 1 12 0v2M9 8h6"/>',
  low: '<path d="M12 3v14M7 12l5 5 5-5"/><path d="M5 21h14"/>', high: '<path d="M12 21V7M7 12l5-5 5 5"/><path d="M5 3h14"/>', drone: '<circle cx="5" cy="5" r="2.5"/><circle cx="19" cy="5" r="2.5"/><circle cx="5" cy="19" r="2.5"/><circle cx="19" cy="19" r="2.5"/><rect x="9" y="9" width="6" height="6" rx="1"/><path d="M7 7l2 2M17 7l-2 2M7 17l2-2M17 17l-2-2"/>',
  wide: '<path d="M2 12h20M5 9l-3 3 3 3M19 9l3 3-3 3"/>',
};
const ic = (n, cls = 'i') => `<svg class="${cls}" viewBox="0 0 24 24">${P[n] || ''}</svg>`;

/* ------------------------------------------------------------------ estado */
const NUI_DEF = { vig: 0, grain: 0, leak: 'none', leakStr: 0.5, leakSide: 'tl', tint: '#ff9a3c', tintStr: 0, wash: 0, dark: 0,
  frame: 'none', frameColor: '', cap: '', capFont: 'fell', capPos: 'bl', capSize: 4, date: false, dateStyle: 'orange', dateText: '',
  grid: 'none', level: true, safe: false, info: true };
const LUA_KEYS = new Set(['mode', 'speed', 'smooth', 'sens', 'fov', 'roll', 'lookMe', 'shake', 'mblur', 'filter', 'filterStr', 'grade', 'gradeStr', 'dof', 'dofAuto', 'focus', 'depth', 'bars', 'barColor',
  'timeOn', 'hour', 'minute', 'weatherOn', 'weather', 'hideMe', 'hideOthers', 'freezeMe', 'expr', 'lookCam', 'timer', 'clearAir', 'blurBg', 'blurStr']);
const LOOK_KEYS = ['filter', 'filterStr', 'grade', 'gradeStr', 'bars', 'barColor', 'vig', 'grain', 'leak', 'leakStr', 'leakSide', 'tint', 'tintStr', 'wash', 'dark',
  'frame', 'frameColor', 'capFont', 'capPos', 'capSize', 'date', 'dateStyle', 'dof', 'depth', 'blurBg', 'blurStr', 'grid', 'level', 'safe', 'info'];
let S = { ...NUI_DEF }, DEF_LUA = {}, DATA = {}, tab = 'cam', fgroup = 'game';
let presets = [], spots = [], lights = [], gallery = [], camI = {}, edit = false, clean = false, open = false, posed = null, heading = 0, viewIdx = -1;

async function post(name, data = {}) {
  if (!isCEF) return mockPost(name, data);
  try { const r = await fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(data) }); return await r.json(); }
  catch (e) { return {}; }
}
const act = (op, d = {}) => post('act', { op, ...d });

const SND = {};
function snd(n, v = 0.5) { try { if (!SND[n]) SND[n] = new Audio(`sfx/${n}.ogg`); const a = SND[n].cloneNode(); a.volume = v; a.play().catch(() => {}); } catch (e) {} }

function toast(text, kind = 'info') {
  const el = document.createElement('div');
  el.className = 'toast ' + kind; el.innerHTML = `<i></i><span>${esc(text)}</span>`;
  $('#toasts').appendChild(el);
  setTimeout(() => el.remove(), 4200);
}

/* ------------------------------------------------------------------ mudar valores / set */
let lastTimer = 0;
function saveLast() {
  clearTimeout(lastTimer);
  lastTimer = setTimeout(() => { const look = {}; LOOK_KEYS.forEach(k => look[k] = S[k]); post('last', { look }); }, 600);
}
function set(k, v, opt = {}) {
  S[k] = v;
  if (LUA_KEYS.has(k) && !opt.local) post('set', { k, v });
  if (LOOK_KEYS.includes(k)) saveLast();
  renderFx();
  if (!opt.keep) renderPane();
}
function setMany(obj) {
  const lua = {};
  Object.entries(obj).forEach(([k, v]) => { S[k] = v; if (LUA_KEYS.has(k)) lua[k] = v; });
  if (Object.keys(lua).length) post('set', { many: lua });
  saveLast(); renderFx(); renderPane();
}

/* ------------------------------------------------------------------ visuais prontos / built-in looks */
const LOOKS = [
  { id: 'clean', c: 'linear-gradient(135deg,#3a3d42,#26282c)', v: {} },
  { id: 'west', c: 'linear-gradient(135deg,#c2783c,#5b2f17)', v: { grade: 'teaser_canyon', gradeStr: 0.9, vig: 0.45, grain: 0.22, bars: '2.39' } },
  { id: 'sepia', c: 'linear-gradient(135deg,#b39466,#4d3a22)', v: { filter: 'PhotoMode_FilterVintage01', filterStr: 1, grade: 'DeadEyeLight', gradeStr: 0.5, vig: 0.6, grain: 0.45, frame: 'old', date: true, dateStyle: 'old' } },
  { id: 'moody', c: 'linear-gradient(135deg,#3b4652,#121518)', v: { grade: 'FlatProfileDark', gradeStr: 1, dark: 0.12, vig: 0.7, grain: 0.3, bars: '1.85' } },
  { id: 'trailer', c: 'linear-gradient(135deg,#6f7f6a,#2b3326)', v: { grade: 'teaser_buffaloShot', gradeStr: 1, vig: 0.3, bars: '2.76', grain: 0.12 } },
  { id: 'insta', c: 'linear-gradient(135deg,#f0e6d2,#b9a27c)', v: { frame: 'polaroid', wash: 0.08, leak: 'warm', leakStr: 0.35, date: true, dateStyle: 'orange', vig: 0.25, grain: 0.18 } },
  { id: 'studio', c: 'linear-gradient(135deg,#5a3b22,#1c120b)', v: { frame: 'cabinet', grade: 'DeadEyeLight', gradeStr: 0.6, vig: 0.5, grain: 0.3, capFont: 'fell' } },
  { id: 'dream', c: 'linear-gradient(135deg,#f3a7c4,#7e5aa8)', v: { grade: 'Bloom01', gradeStr: 1, wash: 0.12, leak: 'rose', leakStr: 0.4, vig: 0.2 } },
];
function lookReset() {
  const o = {};
  LOOK_KEYS.forEach(k => { o[k] = NUI_DEF[k] !== undefined ? NUI_DEF[k] : DEF_LUA[k]; });
  return o;
}

/* ------------------------------------------------------------------ área da foto / viewport */
function ratioOf(id) {
  if (!id || id === 'off') return null;
  const m = String(id).match(/^(\d+):(\d+)$/);
  return m ? (+m[1] / +m[2]) : parseFloat(id);
}
function layoutVP() {
  const W = innerWidth, H = innerHeight, r = ratioOf(S.bars);
  let x = 0, y = 0, w = W, h = H;
  if (r) { if (r > W / H) { h = W / r; y = (H - h) / 2; } else { w = H * r; x = (W - w) / 2; } }
  const vp = $('#vp');
  Object.assign(vp.style, { left: x + 'px', top: y + 'px', width: w + 'px', height: h + 'px' });
  const c = S.barColor || '#000';
  document.querySelectorAll('.bars i').forEach(b => b.style.background = c);
  $('.bars .bt').style.height = y + 'px'; $('.bars .bb').style.height = y + 'px';
  $('.bars .bl').style.width = x + 'px'; $('.bars .br').style.width = x + 'px';
}
const LEAK = { warm: ['255,140,40', '255,214,120'], cool: ['40,170,255', '140,240,255'], rose: ['255,70,140', '255,170,200'], gold: ['255,190,60', '255,240,170'] };
const SIDE = { tl: ['0% 0%', '20% 10%'], tr: ['100% 0%', '80% 10%'], bl: ['0% 100%', '20% 90%'], br: ['100% 100%', '80% 90%'] };
function stampText() {
  if (S.dateText) return S.dateText;
  const d = new Date(), y = DATA.year || d.getFullYear(), m = d.getMonth(), day = d.getDate();
  const mpt = ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'];
  const men = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  const p2 = n => String(n).padStart(2, '0');
  if (S.dateStyle === 'orange') return `'${String(y).slice(-2)} ${p2(m + 1)} ${p2(day)}`;
  if (S.dateStyle === 'white') return `${p2(day)}.${p2(m + 1)}.${y}`;
  return lang === 'en' ? `${men[m]} ${day}, ${y}` : `${day} de ${mpt[m]} de ${y}`;
}
function renderGuides() {
  const g = $('#guides'); let s = '';
  const L = (x1, y1, x2, y2, c = '') => `<line class="${c}" x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}"/>`;
  if (S.grid === 'thirds') s += L(33.33, 0, 33.33, 100) + L(66.67, 0, 66.67, 100) + L(0, 33.33, 100, 33.33) + L(0, 66.67, 100, 66.67);
  if (S.grid === 'phi') s += L(38.2, 0, 38.2, 100) + L(61.8, 0, 61.8, 100) + L(0, 38.2, 100, 38.2) + L(0, 61.8, 100, 61.8);
  if (S.grid === 'grid') for (let i = 1; i < 4; i++) s += L(i * 25, 0, i * 25, 100) + L(0, i * 25, 100, i * 25);
  if (S.grid === 'diag') s += L(0, 0, 100, 100) + L(100, 0, 0, 100) + L(0, 0, 61.8, 100) + L(100, 100, 38.2, 0);
  if (S.grid === 'center') s += L(47, 50, 53, 50, 'c') + L(50, 46, 50, 54, 'c') + L(0, 50, 8, 50) + L(92, 50, 100, 50) + L(50, 0, 50, 8) + L(50, 92, 50, 100);
  if (S.safe) s += '<rect x="5" y="5" width="90" height="90" stroke-dasharray="4 4"/>';
  g.innerHTML = s;
}
function renderFx() {
  layoutVP();
  $('#fxVig').style.opacity = S.vig;
  $('#fxWash').style.opacity = S.wash * 0.45;
  $('#fxDark').style.opacity = S.dark * 0.7;
  $('#fxTint').style.background = S.tint; $('#fxTint').style.opacity = S.tintStr * 0.45;
  const lk = $('#fxLeak');
  if (S.leak !== 'none' && LEAK[S.leak]) {
    const [a, b] = LEAK[S.leak], [p1, p2] = SIDE[S.leakSide] || SIDE.tl;
    lk.style.background = `radial-gradient(ellipse 70% 85% at ${p1}, rgba(${a},.95), rgba(${a},.0) 70%), radial-gradient(circle at ${p2}, rgba(${b},.6), transparent 35%)`;
    lk.style.opacity = S.leakStr;
  } else lk.style.opacity = 0;
  $('#fxGrain').style.opacity = S.grain * 0.32;
  // moldura / frame
  const fr = $('#frame');
  fr.className = 'frame ' + (S.frame !== 'none' ? S.frame : '');
  fr.style.setProperty('--fc', S.frameColor || '');
  fr.innerHTML = S.frame === 'film' ? '<span class="fl t">GARDEN 400</span><span class="fl b">▸ 24A</span>' : '';
  // legenda / caption
  const cp = $('#cap'), inF = ['polaroid', 'cabinet', 'museum'].includes(S.frame);
  cp.textContent = S.cap || '';
  cp.hidden = !S.cap;
  cp.className = `cap ${S.capFont} ${inF ? 'inframe' + (S.frame === 'cabinet' ? ' dk' : '') : S.capPos}`;
  cp.style.fontSize = (inF ? Math.min(S.capSize, 4.2) : S.capSize) * 0.85 + 'vh';
  // data / date
  const st = $('#stamp');
  st.hidden = !S.date; st.className = 'stamp ' + S.dateStyle; st.textContent = stampText();
  renderGuides();
  $('#level').hidden = !S.level;
  $('#focusRing').hidden = !S.dof;
  $('#root').classList.toggle('noinfo', !S.info);
  grainLoop();
}
let grainOn = false;
function grainLoop() {
  if (grainOn || S.grain <= 0 || !open) return;
  grainOn = true;
  const cv = $('#fxGrain'), cx = cv.getContext('2d');
  const img = cx.createImageData(cv.width, cv.height);
  let last = 0;
  const step = t => {
    if (S.grain <= 0 || !open) { grainOn = false; cx.clearRect(0, 0, cv.width, cv.height); return; }
    if (t - last > 42) {
      last = t;
      const d = img.data;
      for (let i = 0; i < d.length; i += 4) { const v = Math.random() * 255 | 0; d[i] = d[i + 1] = d[i + 2] = v; d[i + 3] = Math.random() * 200 | 0; }
      cx.putImageData(img, 0, 0);
    }
    requestAnimationFrame(step);
  };
  requestAnimationFrame(step);
}

/* ------------------------------------------------------------------ informações / HUD */
function renderBadge() {
  $('#badge').innerHTML = `<div class="logo"><img src="img/g-white.png" alt=""></div><div class="t"><b>${T('photo_mode')}</b><small>${S.mode === 'orbit' ? T('orbit') : T('free')} · ${Math.round(camI.mm || 35)} mm</small></div><div class="rec"></div>`;
}
function filterLabel() {
  const f = (DATA.filters || []).find(x => x.id === S.filter), g = (DATA.grades || []).find(x => x.id === S.grade);
  return [S.filter !== 'none' && f ? f.label : null, S.grade !== 'none' && g ? g.label : null].filter(Boolean).join(' + ');
}
function renderInfo() {
  const c = camI, fl = filterLabel();
  $('#info').innerHTML = `<span class="on"><b>${S.mode === 'orbit' ? T('orbit') : T('free')}</b></span>
    <span><b>${Math.round(c.mm || 35)}</b>mm</span><span><b>${(c.fov || S.fov).toFixed(0)}°</b>FOV</span>
    <span>↺ <b>${(c.roll || 0).toFixed(1)}°</b></span><span><b>${(c.speed || S.speed).toFixed(1)}</b>${T('speed_u')}</span>
    <span><b>${(c.dist || 0).toFixed(1)}</b>${c.max ? '/ ' + Math.round(c.max) + ' ' : ''}m</span>${fl ? `<span class="sep"></span><span>${esc(fl)}</span>` : ''}`;
  const lv = $('#level'), r = c.roll || 0;
  lv.querySelector('i').style.transform = `rotate(${-r}deg)`;
  lv.querySelector('b').textContent = `${r >= 0 ? '+' : ''}${r.toFixed(1)}°`;
  lv.classList.toggle('ok', Math.abs(r) < 0.3);
  if (S.dof) $('#focusRing span').textContent = `${(c.focus || S.focus).toFixed(1)} m`;
}
let keysTimer = 0;
function keysHTML(full) {
  const k = (keys, label) => `<div class="kk">${keys.map(x => `<kbd>${x}</kbd>`).join('')}</div><span>${label}</span>`;
  return full ? [
    k(['W', 'A', 'S', 'D'], T('k_move')), k(['Q', 'E'], T('k_updown')), k(['🖱'], T('k_look')), k(['⇅'], T('k_zoom')), k(['Z', 'C'], T('k_roll')),
    k(['⇧', 'CTRL'], T('k_fast')), k(['ENTER'], T('k_shot')), k(['TAB'], T('k_panel')), k(['H'], T('k_clean')), k(['V'], T('k_mode')),
    k(['B'], T('k_bars')), k(['G'], T('k_grid')), k(['←', '→'], T('k_filter')), k(['↑', '↓'], T('k_speed')), k(['R'], T('k_reset')), k(['⌫'], T('k_exit')),
  ].join('') : `<div class="kk"><kbd>TAB</kbd></div><span>${T('k_more')}</span>`;
}
function renderKeys(full) {
  const el = $('#keys');
  el.innerHTML = keysHTML(full);
  el.classList.toggle('mini', !full);
}

/* ------------------------------------------------------------------ peças do painel / pane widgets */
const TABS = ['cam', 'places', 'color', 'fx', 'frame', 'guides', 'world', 'me', 'light', 'saved', 'gallery'];
const pct = (v, a, b) => ((v - a) / (b - a) * 100).toFixed(1) + '%';
function slider(k, label, min, max, step, fmt = v => v, opt = {}) {
  const v = opt.value !== undefined ? opt.value : S[k];
  return `<div class="sl"><label>${label}</label><output>${fmt(+v)}</output>
    <input type="range" min="${min}" max="${max}" step="${step}" value="${v}" style="--p:${pct(v, min, max)}" ${opt.act ? `data-act-range="${opt.act}"` : `data-k="${k}"`} data-fmt="${opt.fmtId || ''}"></div>`;
}
function tg(k, label, desc = '') {
  return `<button class="tg ${S[k] ? 'on' : ''}" data-tg="${k}"><div class="tx"><b>${label}</b>${desc ? `<small>${desc}</small>` : ''}</div><div class="sw"></div></button>`;
}
function seg(k, opts) { return `<div class="seg">${opts.map(([v, l]) => `<button class="${String(S[k]) === String(v) ? 'on' : ''}" data-set="${k}" data-v="${esc(v)}">${l}</button>`).join('')}</div>`; }
function chips(k, opts) { return `<div class="chips">${opts.map(([v, l, sw]) => `<button class="chip ${String(S[k]) === String(v) ? 'on' : ''}" data-set="${k}" data-v="${esc(v)}">${sw ? `<i class="sw" style="background:${sw}"></i>` : ''}${esc(l)}</button>`).join('')}</div>`; }
function colors(k, list) {
  return `<div class="colors">${list.map(c => `<button class="${(S[k] || '').toLowerCase() === c.toLowerCase() ? 'on' : ''}" style="background:${c}" data-set="${k}" data-v="${c}"></button>`).join('')}
    <input type="color" value="${S[k] || '#ffffff'}" data-k="${k}"></div>`;
}
const FMT = { pct: v => Math.round(v * 100) + '%', deg: v => v.toFixed(1) + '°', fov: v => v.toFixed(0) + '°', m: v => v.toFixed(1) + ' m', ms: v => v.toFixed(1) + ' m/s', n: v => String(v), x: v => v.toFixed(1), h: v => String(v).padStart(2, '0') + 'h', mi: v => String(v).padStart(2, '0'), hd: v => (v > 0 ? '+' : '') + v + '°' };
const sl = (k, l, a, b, s, f, o = {}) => slider(k, l, a, b, s, FMT[f], { ...o, fmtId: f });

function paneCam() {
  const mm = camI.mm || (12 / Math.tan(S.fov * Math.PI / 360));
  const lens = (DATA.lenses || []).map(x => `<button class="lens ${Math.abs(mm - x) < x * 0.04 ? 'on' : ''}" data-act="lens" data-mm="${x}"><b>${x}</b><small>mm</small></button>`).join('');
  const fr = [['front', 'front'], ['face', 'face'], ['side', 'side'], ['back', 'back'], ['low', 'low'], ['high', 'high'], ['drone', 'drone'], ['wide', 'wide']]
    .map(([id, icn]) => `<button class="tile" data-act="frame" data-id="${id}">${ic(icn)}${T('f_' + id)}</button>`).join('');
  const sp = spots.length ? `<div class="list">${spots.map((s, i) => `<div class="it">${ic('pin')}<div class="tx"><b>${esc(s.name || T('spots') + ' ' + (i + 1))}</b><small>${Math.round(12 / Math.tan((s.f || 45) * Math.PI / 360))} mm · ${(s.r || 0).toFixed(1)}°</small></div>
    <button class="btn sm" data-act="spotGo" data-i="${i + 1}">${T('go')}</button><button class="ibtn" data-act="spotDel" data-i="${i + 1}">${ic('trash')}</button></div>`).join('')}</div>` : `<div class="empty">${T('no_spots')}</div>`;
  return `${tg('clearAir', T('clearAir'), T('clearAir_d'))}<p class="note">${T('nav_note')}</p><h3>${T('mode')}</h3>${seg('mode', [['free', T('free')], ['orbit', T('orbit')]])}
    <h3>${T('lens')}</h3><div class="grid3" style="grid-template-columns:repeat(5,1fr)">${lens}</div>
    ${sl('fov', T('fov'), DATA.cam?.fovMin || 3, DATA.cam?.fovMax || 110, 0.5, 'fov', { value: (camI.fov || S.fov).toFixed(1) })}
    <div class="row2" style="align-items:end"><div style="flex:1">${sl('roll', T('roll'), -45, 45, 0.5, 'deg', { value: (camI.roll ?? S.roll).toFixed(1) })}</div><button class="ibtn" data-act="resetCam" title="R">${ic('rot')}</button></div>
    ${sl('speed', T('speed'), 0.2, 30, 0.1, 'ms')}${sl('smooth', T('smooth'), 0, 0.95, 0.01, 'pct')}${sl('sens', T('sens'), 1, 20, 0.5, 'x')}
    ${sl('shake', T('shake'), 0, 1, 0.05, 'pct')}${sl('mblur', T('mblur'), 0, 1, 0.05, 'pct')}
    ${tg('lookMe', T('lookMe'), T('lookMe_d'))}
    <h3>${T('framing')}</h3><div class="grid4">${fr}</div>
    <h3>${T('spots')}</h3><div class="row2"><input class="inp" id="spotName" maxlength="30" placeholder="${T('spot_name')}"><button class="btn sm pri" data-ui="spotSave">${T('save')}</button></div>${sp}`;
}
function paneColor() {
  const looks = LOOKS.map(l => `<button style="background:${l.c}" data-ui="look" data-id="${l.id}"><b>${T('lk_' + l.id)}</b><small>${T('lk_' + l.id + '_d')}</small></button>`).join('');
  const fl = (DATA.filters || []).filter(f => f.id === 'none' || fgroup === 'all' || f.group === fgroup).map(f => [f.id, f.label]);
  const gr = (DATA.grades || []).map(g => [g.id, g.label]);
  return `<h3>${T('looks')}</h3><div class="preset">${looks}</div>
    <h3>${T('filter')}<span class="x">← →</span></h3>
    <div class="seg">${[['game', T('g_game')], ['modern', T('g_modern')], ['vintage', T('g_vintage')], ['all', T('all')]].map(([v, l]) => `<button class="${fgroup === v ? 'on' : ''}" data-ui="fgroup" data-v="${v}">${l}</button>`).join('')}</div>
    ${chips('filter', fl)}${S.filter !== 'none' ? sl('filterStr', T('strength'), 0, 1, 0.01, 'pct') : ''}
    <h3>${T('grade')}</h3>${chips('grade', gr)}${S.grade !== 'none' ? sl('gradeStr', T('strength'), 0, 1, 0.01, 'pct') : ''}`;
}
function paneFx() {
  return `${sl('vig', T('vig'), 0, 1, 0.01, 'pct')}${sl('grain', T('grain'), 0, 1, 0.01, 'pct')}${sl('wash', T('wash'), 0, 1, 0.01, 'pct')}${sl('dark', T('dark'), 0, 1, 0.01, 'pct')}
    <h3>${T('leak')}</h3>${seg('leak', [['none', T('l_none')], ['warm', T('l_warm')], ['cool', T('l_cool')], ['rose', T('l_rose')], ['gold', T('l_gold')]])}
    ${S.leak !== 'none' ? `${seg('leakSide', [['tl', '↖'], ['tr', '↗'], ['bl', '↙'], ['br', '↘']])}${sl('leakStr', T('strength'), 0, 1, 0.01, 'pct')}` : ''}
    <h3>${T('tint')}</h3>${colors('tint', ['#ff9a3c', '#ffcf6a', '#d94f2b', '#3fa7ff', '#2bd8b0', '#9b6bff', '#ff5aa5', '#6b4a2a'])}${sl('tintStr', T('strength'), 0, 1, 0.01, 'pct')}
    <h3>${T('blurBg')}</h3>${tg('blurBg', T('blurBg'), T('blurBg_d'))}${S.blurBg ? sl('blurStr', T('blurStr'), 0, 1, 0.05, 'pct') : ''}
    <h3>${T('dof')}</h3>${tg('dof', T('dof'), T('dof_d'))}
    ${S.dof ? `${tg('dofAuto', T('dofAuto'), T('dofAuto_d'))}${S.dofAuto ? '' : sl('focus', T('focus'), 0.3, 80, 0.1, 'm')}${sl('depth', T('depth'), 0.1, 20, 0.1, 'm')}<p class="note">${T('dof_note')}</p>` : ''}`;
}
function paneFrame() {
  const bars = [['off', T('off')], ['2.76', '2.76'], ['2.39', '2.39'], ['2.0', '2:1'], ['1.85', '1.85'], ['16:9', '16:9'], ['4:3', '4:3'], ['1:1', '1:1'], ['4:5', '4:5'], ['9:16', '9:16']];
  const frames = ['none', 'thin', 'polaroid', 'film', 'old', 'museum', 'cabinet'].map(f => `<button class="tile ${S.frame === f ? 'on' : ''}" data-set="frame" data-v="${f}">${ic('frame')}${T('fr_' + f)}</button>`).join('');
  const pos = ['tl', 'tc', 'tr', 'cc', 'bl', 'bc', 'br'].map(p => [p, { tl: '↖', tc: '↑', tr: '↗', cc: '•', bl: '↙', bc: '↓', br: '↘' }[p]]);
  return `<h3>${T('bars')}<span class="x">B</span></h3>${chips('bars', bars)}
    ${S.bars !== 'off' ? `<div class="row2"><span class="note" style="flex:1">${T('bar_color')}</span>${colors('barColor', ['#000000', '#ffffff', '#efe6d2', '#1b1c1f'])}</div>` : ''}
    <h3>${T('frame')}</h3><div class="grid4">${frames}</div>
    ${S.frame !== 'none' ? `<div class="row2"><span class="note" style="flex:1">${T('frame_color')}</span>${colors('frameColor', ['#ffffff', '#f3efe6', '#e9dfc7', '#2a1c12', '#0d0d0d', '#c9a45a'])}</div>` : ''}
    <h3>${T('caption')}</h3><textarea class="inp" id="capIn" maxlength="140" placeholder="${T('caption_ph')}">${esc(S.cap)}</textarea>
    ${seg('capFont', [['fell', T('ft_fell')], ['oswald', T('ft_oswald')], ['inter', T('ft_inter')], ['mono', T('ft_mono')]])}
    ${['polaroid', 'cabinet', 'museum'].includes(S.frame) ? '' : seg('capPos', pos)}
    ${sl('capSize', T('size'), 2, 10, 0.1, 'x')}
    <h3>${T('date')}</h3>${tg('date', T('date'), T('date_d'))}
    ${S.date ? `${seg('dateStyle', [['orange', T('ds_orange')], ['white', T('ds_white')], ['old', T('ds_old')]])}<input class="inp" id="dateIn" maxlength="40" placeholder="${T('date_text')}" value="${esc(S.dateText)}">` : ''}`;
}
function paneGuides() {
  const g = ['none', 'thirds', 'phi', 'grid', 'diag', 'center'].map(x => `<button class="tile ${S.grid === x ? 'on' : ''}" data-set="grid" data-v="${x}">${ic('guides')}${T('gr_' + x)}</button>`).join('');
  return `<h3>${T('grid')}<span class="x">G</span></h3><div class="grid3">${g}</div>
    ${tg('level', T('level'), T('level_d'))}${tg('safe', T('safe'), T('safe_d'))}${tg('info', T('info'), T('info_d'))}
    <h3>${T('keys')}</h3><div class="keys" style="position:static;max-width:none;background:var(--tile)" id="keysPane"></div>`;
}
function paneWorld() {
  const tm = [['dawn', 6, 0], ['morning', 9, 0], ['noon', 12, 0], ['after', 16, 0], ['sunset', 19, 0], ['dusk', 20, 30], ['night', 22, 30], ['late', 3, 0]];
  const W = WEATHER[lang] || WEATHER.pt;
  return `${tg('timeOn', T('time'), T('time_d'))}
    ${S.timeOn ? `<div class="chips">${tm.map(([id, h, m]) => `<button class="chip ${S.hour === h && S.minute === m ? 'on' : ''}" data-ui="time" data-h="${h}" data-m="${m}">${T('tm_' + id)}</button>`).join('')}</div>
      ${sl('hour', T('hour'), 0, 23, 1, 'h')}${sl('minute', T('minute'), 0, 59, 1, 'mi')}` : ''}
    ${tg('weatherOn', T('weather'), T('weather_d'))}
    ${S.weatherOn ? chips('weather', (DATA.weathers || []).map(w => [w, W[w] || w])) : ''}`;
}
function paneMe() {
  const ex = (DATA.expr || []).map(e => [e.id, e.label]);
  const pg = (DATA.poses || []).map(g => `<div class="pg"><span>${esc(g.label)}</span><div class="nums">${Array.from({ length: g.n }, (_, i) => `<button class="${posed && posed.g === g.id && posed.n === i + 1 ? 'on' : ''}" data-ui="pose" data-g="${g.id}" data-n="${i + 1}">${i + 1}</button>`).join('')}</div></div>`).join('');
  const sc = (DATA.scen || []).map(s => `<button class="chip ${posed && posed.s === s.id ? 'on' : ''}" data-ui="scen" data-id="${s.id}">${esc(s.label)}</button>`).join('');
  return `${tg('freezeMe', T('freezeMe'), T('freezeMe_d'))}${tg('hideMe', T('hideMe'), T('hideMe_d'))}${tg('hideOthers', T('hideOthers'), T('hideOthers_d'))}${tg('lookCam', T('lookCam'), T('lookCam_d'))}
    <div class="row2" style="align-items:end"><div style="flex:1">${slider('', T('heading'), -180, 180, 1, FMT.hd, { value: heading, act: 'heading', fmtId: 'hd' })}</div><button class="btn sm" data-ui="faceCam">${ic('face')}${T('faceCam')}</button></div>
    <h3>${T('expr')}</h3>${chips('expr', ex)}
    <h3>${T('poses')}${posed ? `<span class="x"><button class="chip cy" data-ui="poseStop">${ic('stop')}${T('stop')}</button></span>` : ''}</h3><div class="poseg">${pg}</div>
    <h3>${T('scen')}</h3><div class="chips">${sc}</div>`;
}
function paneLight() {
  const max = DATA.maxLights || 4;
  const L = lights.map((l, i) => `<div class="light"><div class="top"><div class="bulb" style="background:${l.color};color:${l.color}">${ic('light')}</div><b>${T('light')} ${i + 1}</b>
      <button class="tg ${l.on ? 'on' : ''}" style="width:auto;padding:.3rem" data-ui="lOn" data-i="${i + 1}"><div class="sw"></div></button>
      <button class="ibtn" data-ui="lDel" data-i="${i + 1}">${ic('trash')}</button></div>
    <div class="colors">${['#ffd9a8', '#ffffff', '#ffb347', '#ff6a3d', '#7fc8ff', '#6b7cff', '#b06bff', '#4dffb0'].map(c => `<button class="${l.color === c ? 'on' : ''}" style="background:${c}" data-ui="lColor" data-i="${i + 1}" data-c="${c}"></button>`).join('')}
      <input type="color" value="${l.color}" data-lcolor="${i + 1}"></div>
    ${slider('', T('intensity'), 0, 40, 0.5, FMT.x, { value: l.int, act: 'lInt:' + (i + 1), fmtId: 'x' })}${slider('', T('range'), 0.5, 30, 0.5, FMT.m, { value: l.range, act: 'lRange:' + (i + 1), fmtId: 'm' })}
    <div class="row2"><button class="tg ${l.cam ? 'on' : ''}" data-ui="lCam" data-i="${i + 1}"><div class="tx"><b>${T('follow')}</b></div><div class="sw"></div></button>
      <button class="btn sm" data-ui="lHere" data-i="${i + 1}">${ic('pin')}${T('here')}</button></div></div>`).join('');
  return `<div class="grid2"><button class="btn pri" data-ui="lAdd" ${lights.length >= max ? 'disabled style="opacity:.4"' : ''}>${ic('light')}${T('light_add')}</button>
    <button class="btn" data-ui="lAddCam" ${lights.length >= max ? 'disabled style="opacity:.4"' : ''}>${ic('cam')}${T('light_cam')}</button></div>
    ${L || `<div class="empty">${T('no_lights', max)}</div>`}`;
}
function paneSaved() {
  const list = presets.length ? `<div class="list">${presets.map((p, i) => `<div class="it">${ic('saved')}<div class="tx"><b>${esc(p.name)}</b><small>${esc(p.desc || '')}</small></div>
    <button class="btn sm pri" data-ui="pApply" data-i="${i}">${T('apply')}</button><button class="ibtn" data-ui="pDel" data-i="${i}">${ic('trash')}</button></div>`).join('')}</div>` : `<div class="empty">${T('no_presets')}</div>`;
  return `<h3>${T('presets')}</h3><div class="row2"><input class="inp" id="presetName" maxlength="28" placeholder="${T('preset_name')}"><button class="btn sm pri" data-ui="pSave">${T('save')}</button></div>${list}
    <button class="btn red" data-ui="resetAll">${ic('rot')}${T('reset_all')}</button>`;
}
function paneGallery() {
  if (!DATA.gallery) return `<div class="empty">${T('gallery_off')}</div>`;
  if (!gallery.length) return `<div class="empty">${T('no_photos')}</div>`;
  return `<div class="gal">${gallery.map((g, i) => `<button style="background-image:url('${g.img}')" data-ui="view" data-i="${i}"></button>`).join('')}</div>`;
}
function panePlaces() {
  const list = DATA.places || [];
  const W = WEATHER[lang] || WEATHER.pt;
  const items = list.map(p => `<div class="it">${ic('pin')}<div class="tx"><b>${esc(p.label)}</b><small>${String(p.hour).padStart(2, '0')}h · ${esc(W[p.weather] || p.weather)} · ${p.mm} mm${p.fixed ? ' · ' + T('pl_fixed') : ''}</small></div>
    <button class="btn sm ${placeCur === p.id ? 'pri' : ''}" data-ui="placeGo" data-id="${esc(p.id)}">${placeBusy === p.id ? T('pl_wait') : placeCur === p.id ? T('pl_here') : T('pl_go')}</button></div>`).join('');
  const cur = placeCur ? `<div class="row2"><button class="btn sm pri grow" data-ui="placeSave">${T('pl_save')}</button><button class="btn sm grow" data-ui="placeReset">${T('pl_reset')}</button></div><div class="row2"><button class="btn sm grow" data-ui="placeBack">${T('pl_back')}</button></div>` : '';
  return `<p class="note">${T('pl_note')}</p><div class="list">${items}</div>${cur}`;
}
let placeCur = null, placeBusy = null;
const PANES = { places: panePlaces, cam: paneCam, color: paneColor, fx: paneFx, frame: paneFrame, guides: paneGuides, world: paneWorld, me: paneMe, light: paneLight, saved: paneSaved, gallery: paneGallery };

function renderDock() {
  const rail = TABS.map(t => `<button class="${tab === t ? 'on' : ''}" data-tab="${t}">${ic(t)}<span class="tip">${T('t_' + t)}</span></button>`).join('');
  $('#dock').innerHTML = `<nav class="rail"><div class="lg"><img src="img/g-white.png" alt=""></div>${rail}<div class="sp"></div>
      <button data-ui="lang"><b style="font:700 .7rem Inter">${lang.toUpperCase()}</b><span class="tip">PT / EN</span></button></nav>
    <section class="pane"><header class="ph"><h1 id="phT"></h1><button class="ibtn" data-ui="fly" title="TAB">${ic('min')}</button></header>
      <div class="body" id="paneBody"></div>
      <footer class="foot"><div class="seg" style="flex:none">${[0, 3, 5, 10].map(n => `<button class="${S.timer === n ? 'on' : ''}" data-set="timer" data-v="${n}">${n ? n + 's' : ic('timer')}</button>`).join('')}</div>
        <button class="btn pri shoot" data-ui="shoot">${ic('aperture')}${T('shoot')}</button>
        <button class="ibtn" data-ui="clean" title="H">${ic('eyeoff')}</button><button class="ibtn" data-ui="exit" title="${T('exit')}">${ic('x')}</button></footer></section>`;
  renderPane(true);
}
function renderPane(scrollTop) {
  const body = $('#paneBody'); if (!body) return;
  const st = body.scrollTop;
  $('#phT').innerHTML = `${T('t_' + tab)}<small>${T('s_' + tab)}</small>`;
  body.innerHTML = PANES[tab]();
  if (tab === 'guides') $('#keysPane').innerHTML = keysHTML(true);
  document.querySelectorAll('.foot .seg button').forEach(b => b.classList.toggle('on', String(S.timer) === b.dataset.v));
  body.scrollTop = scrollTop === true ? 0 : st;
}

/* ------------------------------------------------------------------ cliques / clicks */
function parseV(k, v) {
  const cur = S[k] !== undefined ? S[k] : NUI_DEF[k];
  if (typeof cur === 'number') return parseFloat(v);
  if (typeof cur === 'boolean') return v === 'true';
  return v;
}
document.addEventListener('click', async e => {
  const t = e.target.closest('[data-tab],[data-set],[data-tg],[data-act],[data-ui]');
  if (!t || t.disabled) return;
  snd('tick', 0.25);
  if (t.dataset.tab) { tab = t.dataset.tab; renderDock(); return; }
  if (t.dataset.set) { set(t.dataset.set, parseV(t.dataset.set, t.dataset.v)); if (t.dataset.set === 'timer') renderDock(); return; }
  if (t.dataset.tg) { set(t.dataset.tg, !S[t.dataset.tg]); return; }
  if (t.dataset.act) {
    const d = { ...t.dataset }; delete d.act;
    if (d.mm) d.mm = +d.mm; if (d.i) d.i = +d.i;
    const r = await act(t.dataset.act, d);
    if (r && r.spots) spots = r.spots;
    renderPane();
    return;
  }
  const u = t.dataset.ui, i = +t.dataset.i;
  switch (u) {
    case 'fly': post('edit', { on: false }); break;
    case 'clean': post('clean', { on: true }); break;
    case 'exit': post('close'); break;
    case 'shoot': post('act', { op: 'shoot' }); break;
    case 'lang': { const r = await post('lang'); if (r && r.lang) { lang = r.lang; DATA = { ...DATA, ...(r.data || {}) }; } renderAll(); break; }
    case 'fgroup': fgroup = t.dataset.v; renderPane(); break;
    case 'look': { const l = LOOKS.find(x => x.id === t.dataset.id); if (l) setMany({ ...lookReset(), ...l.v }); break; }
    case 'spotSave': { const r = await act('spotSave', { name: $('#spotName').value }); if (r && r.spots) spots = r.spots; renderPane(); break; }
    case 'placeGo': placeBusy = t.dataset.id; renderPane(); await act('placeGo', { id: t.dataset.id }); break;
    case 'placeBack': await act('placeBack'); placeCur = null; renderPane(); break;
    case 'placeSave': case 'placeReset': { const r = await act(u, {}); if (r && r.data) DATA = { ...DATA, ...r.data }; renderPane(); break; }
    case 'time': setMany({ hour: +t.dataset.h, minute: +t.dataset.m }); break;
    case 'pose': { const r = await act('pose', { g: t.dataset.g, n: +t.dataset.n }); if (r && r.ok) posed = { g: t.dataset.g, n: +t.dataset.n }; renderPane(); break; }
    case 'scen': await act('scenario', { id: t.dataset.id }); posed = { s: t.dataset.id }; renderPane(); break;
    case 'poseStop': await act('poseStop'); posed = null; renderPane(); break;
    case 'faceCam': { const r = await act('faceCam'); if (r && r.rel !== undefined) heading = Math.round(r.rel); renderPane(); break; }
    case 'lAdd': case 'lAddCam': { const r = await act('lightAdd', { cam: u === 'lAddCam' }); if (r && r.lights) lights = r.lights; renderPane(); break; }
    case 'lOn': await lightSet(i, { on: !lights[i - 1].on }); break;
    case 'lCam': await lightSet(i, { cam: !lights[i - 1].cam }); break;
    case 'lHere': await lightSet(i, { here: true }); break;
    case 'lColor': await lightSet(i, { color: t.dataset.c }); break;
    case 'lDel': { const r = await act('lightDel', { i }); if (r && r.lights) lights = r.lights; renderPane(); break; }
    case 'pSave': {
      const name = ($('#presetName').value || '').trim() || `${T('presets')} ${presets.length + 1}`;
      const look = {}; LOOK_KEYS.forEach(k => look[k] = S[k]);
      presets.unshift({ name, desc: filterLabel() || '', look }); presets = presets.slice(0, 30);
      post('presets', { list: presets }); renderPane(); break;
    }
    case 'pApply': { const p = presets[i]; if (p) setMany({ ...lookReset(), ...p.look }); break; }
    case 'pDel': presets.splice(i, 1); post('presets', { list: presets }); renderPane(); break;
    case 'resetAll': setMany(lookReset()); break;
    case 'view': openViewer(i); break;
    case 'vClose': $('#viewer').hidden = true; break;
    case 'vDel': gallery.splice(viewIdx, 1); $('#viewer').hidden = true; renderPane(); break;
    case 'vSend': {
      const g = gallery[viewIdx]; if (!g) break;
      t.disabled = true; t.innerHTML = T('sending');
      await act('upload', { img: g.img, caption: $('#vCap').value || S.cap || '' });
      break;
    }
  }
});
async function lightSet(i, d) { const r = await act('lightSet', { i, ...d }); if (r && r.lights) lights = r.lights; renderPane(); }

document.addEventListener('input', e => {
  const el = e.target;
  if (el.type === 'range') {
    el.style.setProperty('--p', pct(+el.value, +el.min, +el.max));
    const out = el.parentElement.querySelector('output');
    const f = FMT[el.dataset.fmt] || (v => v);
    if (out) out.textContent = f(+el.value);
    if (el.dataset.k) set(el.dataset.k, +el.value, { keep: true });
    else if (el.dataset.actRange) {
      const [op, idx] = el.dataset.actRange.split(':');
      if (op === 'heading') { heading = +el.value; act('heading', { v: heading }); }
      if (op === 'lInt' || op === 'lRange') { const l = lights[+idx - 1]; if (l) { l[op === 'lInt' ? 'int' : 'range'] = +el.value; act('lightSet', { i: +idx, [op === 'lInt' ? 'int' : 'range']: +el.value }); } }
    }
    return;
  }
  if (el.type === 'color') {
    if (el.dataset.k) set(el.dataset.k, el.value, { keep: true });
    if (el.dataset.lcolor) { const i = +el.dataset.lcolor; lights[i - 1].color = el.value; act('lightSet', { i, color: el.value }); }
    return;
  }
  if (el.id === 'capIn') { S.cap = el.value; renderFx(); }
  if (el.id === 'dateIn') { S.dateText = el.value; renderFx(); }
});
document.addEventListener('change', e => { if (e.target.type === 'range' || e.target.type === 'color') renderPane(); });

document.addEventListener('keydown', e => {
  if (!open) return;
  const typing = /INPUT|TEXTAREA/.test(document.activeElement?.tagName || '') && document.activeElement.type !== 'range' && document.activeElement.type !== 'color';
  if (e.key === 'Escape') { if (!$('#viewer').hidden) { $('#viewer').hidden = true; return; } post('edit', { on: false }); return; }
  if (e.key === 'Tab') { e.preventDefault(); post('edit', { on: false }); return; }
  if (typing) return;
  if (e.key === 'Enter') post('act', { op: 'shoot' });
  if (e.key === 'h' || e.key === 'H') post('clean', { on: true });
  const k = navKey(e);
  if (k && edit && !held.has(k)) { e.preventDefault(); held.add(k); act('navKey', { k, down: true }); }
});

/* ------------------------------------------------------------------ câmera solta com o painel (igual ao Spawner)
   WASD/QE/espaço movem, SHIFT/CTRL velocidade, Z/C inclinam, arrastar fora do painel olha, roda dá zoom.
   loose camera with the panel open (like the Spawner) */
const NAV = new Set(['w', 'a', 's', 'd', 'q', 'e', ' ', 'shift', 'control', 'z', 'c']);
const held = new Set();
function navKey(e) { const k = (e.key || '').toLowerCase(); return NAV.has(k) ? k : null; }
document.addEventListener('keyup', e => { const k = navKey(e); if (k && held.has(k)) { held.delete(k); act('navKey', { k, down: false }); } });
window.addEventListener('blur', () => { if (held.size) { held.clear(); act('navOff'); } });
const onEmpty = el => !el.closest('.dock, .viewer, .toasts');
let drag = null, dacc = { dx: 0, dy: 0 }, dT = 0;
function flushLook() { dT = 0; if (dacc.dx || dacc.dy) { act('navLook', dacc); dacc = { dx: 0, dy: 0 }; } }
document.addEventListener('mousedown', e => { if (!open || !edit || !onEmpty(e.target)) return; drag = { x: e.clientX, y: e.clientY }; document.body.style.cursor = 'grabbing'; });
window.addEventListener('mousemove', e => {
  if (!drag) return;
  dacc.dx += e.clientX - drag.x; dacc.dy += e.clientY - drag.y; drag.x = e.clientX; drag.y = e.clientY;
  if (!dT) dT = setTimeout(flushLook, 16);
});
window.addEventListener('mouseup', () => { if (drag) { drag = null; document.body.style.cursor = ''; flushLook(); } });
document.addEventListener('wheel', e => { if (!open || !edit || !onEmpty(e.target)) return; act('navZoom', { d: e.deltaY > 0 ? 1 : -1 }); }, { passive: true });
document.addEventListener('contextmenu', e => e.preventDefault());

function openViewer(i) {
  const g = gallery[i]; if (!g) return;
  viewIdx = i;
  const v = $('#viewer');
  v.innerHTML = `<img src="${g.img}" alt=""><div class="bar">${DATA.upload ? `<input class="inp" id="vCap" maxlength="200" placeholder="${T('caption_send')}" value="${esc(S.cap)}"><button class="btn pri" data-ui="vSend">${ic('send')}${T('send')}</button>` : '<span style="flex:1"></span>'}
    <button class="btn red" data-ui="vDel">${ic('trash')}${T('del')}</button><button class="btn" data-ui="vClose">${T('close')}</button></div>`;
  v.hidden = false;
}

/* ------------------------------------------------------------------ foto / shot */
function onShot(d) {
  const root = $('#root');
  if (d.phase === 'timer') { root.classList.add('shot'); }
  else if (d.phase === 'clean') { root.classList.add('shot'); $('#count').hidden = true; }
  else if (d.phase === 'flash') {
    if (d.sound) snd('shutter', 0.7);
    if (d.flash) { const f = $('#flash'); f.classList.remove('go'); void f.offsetWidth; f.classList.add('go'); }
    if (d.img) { gallery.unshift({ img: d.img, t: Date.now() }); gallery = gallery.slice(0, DATA.galleryMax || 12); }
    if (d.img) setTimeout(() => { const tf = $('#thumbfly'); tf.style.backgroundImage = `url('${d.img}')`; tf.hidden = false; tf.style.animation = 'none'; void tf.offsetWidth; tf.style.animation = ''; setTimeout(() => tf.hidden = true, 2400); }, 450);
  } else if (d.phase === 'done') {
    root.classList.remove('shot');
    if (tab === 'gallery') renderPane();
  }
}
function onCount(n) { const c = $('#count'); c.hidden = false; c.textContent = n; c.classList.remove('pop'); void c.offsetWidth; c.classList.add('pop'); snd('tick', 0.6); }

/* ------------------------------------------------------------------ mensagens do jogo / game messages */
function renderAll() { renderBadge(); renderInfo(); renderKeys(!keysMini); renderDock(); renderFx(); }
let keysMini = false;
function setEdit(on, cl) {
  edit = on; clean = !!cl;
  const root = $('#root');
  root.classList.toggle('edit', edit);
  root.classList.toggle('clean', clean);
  $('#keys').hidden = edit;
}
window.addEventListener('message', ({ data: m }) => {
  if (!m || !m.action) return;
  switch (m.action) {
    case 'place': placeCur = m.cur; placeBusy = null; if (tab === 'places') renderPane(); break;
    case 'open': {
      lang = m.lang || 'pt'; DATA = m.data || {};
      DEF_LUA = { ...(m.st || {}) };
      S = { ...NUI_DEF, ...(m.st || {}) };
      presets = Array.isArray(m.presets) ? m.presets : []; spots = Array.isArray(m.spots) ? m.spots : [];
      lights = []; posed = null; heading = 0; camI = {}; gallery = gallery || [];
      if (m.last && typeof m.last === 'object') {
        const lk = {}; LOOK_KEYS.forEach(k => { if (m.last[k] !== undefined) lk[k] = m.last[k]; });
        Object.assign(S, lk);
        const lua = {}; Object.keys(lk).forEach(k => { if (LUA_KEYS.has(k)) lua[k] = lk[k]; });
        if (Object.keys(lua).length) post('set', { many: lua });
      }
      open = true; keysMini = false;
      $('#root').hidden = false;
      setEdit(false, false);
      renderAll();
      post('act', { op: 'screen', w: innerWidth, h: innerHeight });
      snd('open', 0.45);
      clearTimeout(keysTimer); keysTimer = setTimeout(() => { keysMini = true; renderKeys(false); }, 9000);
      break;
    }
    case 'close': open = false; $('#root').hidden = true; $('#viewer').hidden = true; setEdit(false, false); break;
    case 'edit': setEdit(m.on, m.clean); if (m.on) renderPane(); break;
    case 'st': S[m.k] = m.v; renderFx(); if (['mode', 'filter', 'bars', 'speed', 'roll', 'fov', 'grade'].includes(m.k)) { renderBadge(); renderInfo(); } if (edit) renderPane(); break;
    case 'cam': { const mm = Math.round(m.mm || 0), chg = mm !== Math.round(camI.mm || 0) || m.mode !== camI.mode; camI = m; renderInfo(); if (chg) renderBadge(); break; }
    case 'key': if (m.k === 'guides') { const c = ['none', 'thirds', 'phi', 'grid', 'diag', 'center']; set('grid', c[(c.indexOf(S.grid) + 1) % c.length], { keep: !edit }); } break;
    case 'warn': { const w = $('#warn'); w.textContent = T(m.k === 'far' ? 'far' : m.k); w.hidden = false; clearTimeout(w._t); w._t = setTimeout(() => w.hidden = true, 2200); break; }
    case 'shot': onShot(m); break;
    case 'count': onCount(m.n); break;
    case 'toast': toast(m.text, m.kind); break;
    case 'lang': lang = m.lang; DATA = { ...DATA, ...(m.data || {}) }; renderAll(); break;
    case 'uploaded': if (!$('#viewer').hidden) $('#viewer').hidden = true; break;
  }
});
window.addEventListener('resize', () => { if (open) { renderFx(); post('act', { op: 'screen', w: innerWidth, h: innerHeight }); } });

/* ------------------------------------------------------------------ prévia no navegador / browser mock */
function mockPost(name, d) {
  if (name === 'act') {
    if (d.op === 'lightAdd') { lights.push({ on: true, color: '#ffd9a8', int: 6, range: 8, cam: !!d.cam }); return { ok: true, lights }; }
    if (d.op === 'lightSet') { const l = lights[d.i - 1]; if (l) Object.assign(l, d); return { ok: true, lights }; }
    if (d.op === 'lightDel') { lights.splice(d.i - 1, 1); return { ok: true, lights }; }
    if (d.op === 'spotSave') { spots.push({ name: d.name, f: 40, r: 0 }); return { ok: true, spots }; }
    if (d.op === 'faceCam') return { ok: true, rel: 25 };
    if (d.op === 'pose') return { ok: true };
    return { ok: true };
  }
  if (name === 'edit') { setEdit(d.on, false); return { ok: true }; }
  if (name === 'clean') { setEdit(false, d.on); return { ok: true }; }
  if (name === 'lang') return { ok: true, lang: lang === 'pt' ? 'en' : 'pt' };
  return { ok: true };
}
if (!isCEF) {
  document.body.classList.add('mock');
  const q = new URLSearchParams(location.search);
  const filters = [{ id: 'none', label: 'Sem filtro' }];
  for (let i = 1; i <= 18; i++) filters.push({ id: 'PhotoMode_FilterGame' + String(i).padStart(2, '0'), group: 'game', label: 'Jogo ' + i });
  for (let i = 1; i <= 10; i++) filters.push({ id: 'PhotoMode_FilterModern' + String(i).padStart(2, '0'), group: 'modern', label: 'Moderno ' + i });
  for (let i = 1; i <= 10; i++) filters.push({ id: 'PhotoMode_FilterVintage' + String(i).padStart(2, '0'), group: 'vintage', label: 'Vintage ' + i });
  const grades = [['none', 'Natural'], ['teaser_canyon', 'Trailer · Cânion'], ['teaser_buffaloShot', 'Trailer · Búfalos'], ['EndCredits', 'Créditos'], ['FlatProfile', 'Perfil chapado'], ['Bloom01', 'Brilho suave'], ['swampDank', 'Pântano'], ['DeadEyeLight', 'Sépia claro']].map(([id, label]) => ({ id, label }));
  const poses = [['fun', 'Alegre', 7], ['celebrate', 'Comemorar', 7], ['pistols', 'Pistolas', 7], ['portraitc', 'Retrato A', 3], ['pairA1', 'Casal A · esq.', 2]].map(([id, label, n]) => ({ id, label, n }));
  const st = { mode: 'free', speed: 4, smooth: 0.18, sens: 7, fov: 45, roll: 0, lookMe: false, shake: 0, mblur: 0, filter: 'none', filterStr: 1, grade: 'none', gradeStr: 1, dof: false, dofAuto: true, focus: 5, depth: 2.5,
    bars: q.get('bars') || 'off', barColor: '#000000', timeOn: false, hour: 18, minute: 30, weatherOn: false, weather: 'SUNNY', hideMe: false, hideOthers: false, freezeMe: true, expr: 'none', lookCam: false, timer: 0, clearAir: false };
  const last = q.get('look') ? LOOKS.find(l => l.id === q.get('look'))?.v : null;
  setTimeout(() => {
    window.postMessage({ action: 'open', lang: q.get('lang') || 'pt', st, last: last ? { ...last, grid: q.get('grid') || 'thirds' } : { grid: q.get('grid') || 'none' }, presets: [{ name: 'Pôr do sol', desc: 'Trailer · Cânion', look: LOOKS[1].v }], spots: [{ name: 'Varanda', f: 40, r: 0 }],
      data: { filters, grades, weathers: ['SUNNY', 'CLOUDS', 'FOG', 'RAIN', 'THUNDERSTORM', 'SNOW'], expr: [{ id: 'none', label: 'Natural' }, { id: 'happy', label: 'Feliz' }, { id: 'smug', label: 'Convencido' }, { id: 'angry', label: 'Bravo' }],
        scen: [{ id: 'a', label: 'Esperando' }, { id: 'b', label: 'Durão' }, { id: 'c', label: 'Cigarro' }], poses, lenses: [14, 18, 24, 35, 50, 85, 135, 200, 300], cam: { fovMin: 3, fovMax: 110 }, maxLights: 4, year: 1899, gallery: true, upload: true } }, '*');
    setTimeout(() => {
      window.postMessage({ action: 'cam', fov: 45, mm: 29, roll: 2.4, speed: 4, mode: 'free', dist: 6.2, max: 60, focus: 6 }, '*');
      if (q.get('tab')) tab = q.get('tab');
      if (q.get('edit') !== '0') { setEdit(true, false); renderDock(); }
      if (q.get('lights')) { lights = [{ on: true, color: '#ffb347', int: 8, range: 10, cam: false }, { on: false, color: '#7fc8ff', int: 4, range: 6, cam: true }]; renderPane(); }
    }, 60);
  }, 50);
}
