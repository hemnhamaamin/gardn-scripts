// Garden-Narrador · painel do dono (PT/EN) + telas dos jogadores (eco, pista, P&B)
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d = {}) => fetch(`https://${GetParentResourceName()}/${n}`, { method: 'POST', body: JSON.stringify(d) }).then((r) => r.json()).catch(() => ({}));

// ícones (traço, padrão Garden)
const P = (d) => `<svg viewBox="0 0 24 24">${d}</svg>`;
const IC = {
  logo: P('<path d="M12 3a7 7 0 0 0-7 7c0 3 2 5 2 7h10c0-2 2-4 2-7a7 7 0 0 0-7-7z"/><path d="M9 21h6"/><circle cx="9.5" cy="10.5" r="1"/><circle cx="14.5" cy="10.5" r="1"/>'),
  scenes: P('<path d="M4 20h16"/><path d="M6 20v-6l6-4 6 4v6"/><path d="M10 20v-4h4v4"/>'),
  new: P('<path d="M12 5v14M5 12h14"/>'),
  echo: P('<path d="M3 12h2M19 12h2"/><path d="M7 8a6 6 0 0 0 0 8M17 8a6 6 0 0 1 0 8"/><circle cx="12" cy="12" r="2"/>'),
  trail: P('<circle cx="6" cy="18" r="2"/><circle cx="18" cy="6" r="2"/><path d="M8 18h6a3 3 0 0 0 0-6h-4a3 3 0 0 1 0-6h6"/>'),
  clue: P('<circle cx="11" cy="11" r="6"/><path d="m20 20-4.5-4.5"/>'),
  bw: P('<circle cx="12" cy="12" r="8"/><path d="M12 4v16" /><path d="M12 4a8 8 0 0 1 0 16z" fill="currentColor"/>'),
  radio: P('<rect x="3" y="8" width="18" height="12" rx="2"/><path d="m7 8 9-5"/><circle cx="15" cy="14" r="2.5"/><path d="M6 12h4M6 16h4"/>'),
  log: P('<path d="M8 6h12M8 12h12M8 18h12"/><circle cx="4" cy="6" r="1"/><circle cx="4" cy="12" r="1"/><circle cx="4" cy="18" r="1"/>'),
  eye: P('<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>'),
  play: P('<path d="M7 5v14l11-7z"/>'),
  stop: P('<rect x="6" y="6" width="12" height="12" rx="1"/>'),
  x: P('<path d="M6 6l12 12M18 6 6 18"/>'),
  item: P('<path d="M21 8 12 3 3 8v8l9 5 9-5z"/><path d="m3 8 9 5 9-5M12 13v8"/>'),
  ped: P('<circle cx="12" cy="6" r="3"/><path d="M8 21v-6l-2-4 6-1 6 1-2 4v6"/>'),
  prop: P('<path d="M12 3 4 7.5v9L12 21l8-4.5v-9z"/><path d="m4 7.5 8 4.5 8-4.5M12 12v9"/>'),
  audio: P('<path d="M9 18V6l11-2v12"/><circle cx="6" cy="18" r="3"/><circle cx="17" cy="16" r="3"/>'),
  info: P('<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>'),
  rec: P('<circle cx="12" cy="12" r="6" fill="currentColor"/>'),
  go: P('<path d="M5 12h14M13 6l6 6-6 6"/>'),
  trash: P('<path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/>'),
  edit: P('<path d="M4 20h4L19 9l-4-4L4 16z"/>'),
  power: P('<path d="M12 3v9"/><path d="M6.3 7.3a8 8 0 1 0 11.4 0"/>'),
  photo: P('<rect x="3" y="5" width="18" height="14" rx="2"/><circle cx="9" cy="11" r="2"/><path d="m21 17-5-5-8 7"/>'),
  pin: P('<path d="M12 21s-6-5.5-6-11a6 6 0 0 1 12 0c0 5.5-6 11-6 11z"/><circle cx="12" cy="10" r="2"/>'),
};

const I18N = {
  pt: { title: 'Narrador', sub: 'Só você vê isto', tScenes: 'Cenas', tNew: 'Nova cena', tEcho: 'Ecos', tTrail: 'Rastros', tClue: 'Pistas', tBW: 'P&B', tRadio: 'Rádio', tLog: 'Registro',
    name: 'Nome da vítima', model: 'Modelo do NPC',
    state: 'Estado', dead: 'Morto', host: 'Refém (pode ser salvo)', minutes: 'Prazo para salvar (min)', clues: 'Pistas no corpo', item: 'item', qty: 'qtd', desc: 'descrição (aparece no item)',
    addClue: 'Pista', create: 'Criar aqui na minha frente', none: 'Nenhuma cena.', goto: 'Ir até', kill: 'Matar agora', del: 'Apagar', reset: 'Liberar revista',
    searched: 'Revistado por', saved: 'Salvo por', left: 'Faltam', min: 'min', sDead: 'Morto', sHost: 'Refém', sSaved: 'Salvo',
    rTitle: 'Invadir a rádio', rText: 'Você entra no ar de qualquer lugar, com voz disfarçada e chiado. Corta qualquer programa. Postes e rádios de mesa com sinal escutam.',
    rTip: 'Para voz grossa e deformada de verdade, use um modificador de voz no PC (o jogo só aplica o filtro de rádio).', rLabel: 'Título (aparece para quem ouve)', rOn: 'Invadir agora', rOff: 'Sair do ar', rLive: 'No ar · sinal invadido',
    noLogs: 'Nada ainda.', ok: 'Pronto.',
    eNewT: 'Gravar um eco', eNewD: 'Faça a cena com o seu boneco. Jogadores perto (até {r} m) e NPCs envolvidos (carregados, mortos, caídos, brigando) entram sozinhos: andar, correr, briga, cair, carregar, mirar e agachar. Animações do AnimLab entram para você. Backspace para parar.',
    eName: 'Nome do eco (só você vê)', eRec: 'Gravar agora', eNone: 'Nenhum eco ainda.', eActors: 'ator(es)', eSeen: 'visto', eTimes: 'vez(es)', eTest: 'Ver', eAdd: 'Ator',
    eEdit: 'Editar', eClose: 'Fechar', eOn: 'Ligado', eOff: 'Desligado', eTurnOn: 'Ligar', eTurnOff: 'Desligar', eRadius: 'Raio (m) · vale para o caminho todo da cena', eAuto: 'Avisar quem chega perto ("algo aconteceu aqui") · o eco só começa pelo ALT', eItem: 'Item que precisa ter (vazio = nenhum)',
    eEagle: 'Só com os Olhos de Águia ligados', eCool: 'Mesma pessoa vê de novo depois de (min)', eText: 'Narração escrita (aparece embaixo, como legenda)', eAudio: 'Áudio da narração (html/audio)',
    eNoAudio: 'Sem áudio', eDelay: 'Narração começa depois de (s)', eSave: 'Salvar', eRm: 'Tirar', eHowTo: 'Quem chega perto com o item SEGURA ALT → Sentir o eco. A tela fica preto e branco e os fantasmas refazem a cena.', eJoin: 'entrou aos',
    tNewT: 'Desenhar um rastro', tNewD: 'Abre a câmera livre: WASD voa, Q/E desce e sobe, clique põe ponto, botão direito desfaz, G pega e solta um ponto, X apaga, roda muda a altura, Enter salva.',
    tName: 'Nome do rastro (só você vê)', tDraw: 'Desenhar com câmera livre', tNone: 'Nenhum rastro ainda.', tPts: 'pontos', tEditPts: 'Editar pontos', tRename: 'Renomear',
    tShow: 'Ver os rastros sem os Olhos de Águia (só você)', tHowTo: 'Os jogadores só veem a linha vermelha com os Olhos de Águia ligados (monóculo).',
    cNewT: 'Deixar uma pista', cEditT: 'Editar pista', cTitle: 'Título', cText: 'O que está escrito / o que a pessoa descobre', cPhotos: 'Fotos', cPhotoAdd: 'Link da foto (https://...)', cAdd: 'Pôr',
    cMine: 'Fotos do meu álbum', cItems: 'Itens que a pessoa leva', cMode: 'Quem leva os itens', mFirst: 'Só o primeiro que achar', mAll: 'Cada pessoa uma vez', mNone: 'Ninguém (só ler)',
    cEagle: 'Só acha com os Olhos de Águia (depois de achar, abre sem)', cProp: 'Objeto no lugar', cPlace: 'Colocar no mundo (mira)', cSave: 'Salvar', cMove: 'Mover (mira)',
    cNone: 'Nenhuma pista ainda.', cFound: 'achada por', cPeople: 'pessoa(s)', cReset: 'Zerar achados', cNew: 'Nova pista', cHowTo: 'Nos Olhos de Águia a pista solta as partículas douradas do jogo. Perto, SEGURANDO ALT → Examinar.',
    cNoPhotos: 'Nenhuma foto no seu álbum.', cCopy: 'Copiar texto (para o caderno)', cCopied: 'Copiado. Cole no seu caderno.', cClose: 'Fechar', cGot: 'Você pegou', cFirst: 'Nova pista',
    bT: 'Evento preto e branco', bD: 'A tela de todo mundo fica preto e branco. Só visual, para eventos de lore.', bFx: 'Efeito', bMin: 'Duração (min, 0 = até desligar)', bText: 'Frase na tela de todos (opcional)',
    bFlash: 'Piscar a tela ao ligar/desligar', bTest: 'Testar em mim (15 s)', bOn: 'Ligar para todos', bOff: 'Desligar', bLive: 'Ligado para todos', bIdle: 'Desligado', bUntil: 'até', eyeTag: 'olhos de águia',
    search: 'Procurar...', sItem: 'Procurar item...', sPed: 'Procurar NPC (nome do modelo)...', sProp: 'Procurar objeto...', sAudio: 'Procurar áudio...',
    kServer: 'servidor', kGame: 'jogo', kAnimal: 'animal', kSugg: 'sugerido', kHuman: 'pessoa', kNone: 'Nenhum (só a partícula)', more: 'Continue digitando para ver mais',
    nothing: 'Nada encontrado. Dá para usar o nome que você digitou.', pv: 'Ver em 3D', pvOn: 'Prévia 3D', pvHint: 'Passe o mouse na lista para trocar', pvStop: 'Fechar prévia', loading: 'Carregando a lista do servidor...' },
  en: { title: 'Narrator', sub: 'Only you can see this', tScenes: 'Scenes', tNew: 'New scene', tEcho: 'Echoes', tTrail: 'Trails', tClue: 'Clues', tBW: 'B&W', tRadio: 'Radio', tLog: 'Log',
    name: 'Victim name', model: 'NPC model',
    state: 'State', dead: 'Dead', host: 'Hostage (can be saved)', minutes: 'Time to save (min)', clues: 'Clues on the body', item: 'item', qty: 'qty', desc: 'description (shown on item)',
    addClue: 'Clue', create: 'Create in front of me', none: 'No scenes.', goto: 'Go to', kill: 'Kill now', del: 'Delete', reset: 'Allow search again',
    searched: 'Searched by', saved: 'Saved by', left: 'Left', min: 'min', sDead: 'Dead', sHost: 'Hostage', sSaved: 'Saved',
    rTitle: 'Hijack the radio', rText: 'Go on air from anywhere, disguised voice and static. Cuts any show. Posts and table radios with signal hear you.',
    rTip: 'For a truly deep, distorted voice use a voice changer on your PC (the game only applies the radio filter).', rLabel: 'Title (listeners see it)', rOn: 'Hijack now', rOff: 'Go off air', rLive: 'On air · hijacked signal',
    noLogs: 'Nothing yet.', ok: 'Done.',
    eNewT: 'Record an echo', eNewD: 'Act the scene with your character. Anyone close (up to {r} m) is recorded too: walking, running, fights, falls, aiming and crouching. AnimLab animations are recorded for you. Backspace to stop.',
    eName: 'Echo name (only you see it)', eRec: 'Record now', eNone: 'No echoes yet.', eActors: 'actor(s)', eSeen: 'seen', eTimes: 'time(s)', eTest: 'Watch', eAdd: 'Actor',
    eEdit: 'Edit', eClose: 'Close', eOn: 'On', eOff: 'Off', eTurnOn: 'Turn on', eTurnOff: 'Turn off', eRadius: 'Radius (m) · covers the whole path of the scene', eAuto: 'Warn whoever gets close ("something happened here") · the echo only starts via ALT', eItem: 'Required item (empty = none)',
    eEagle: 'Only with Eagle Eye on', eCool: 'Same person sees it again after (min)', eText: 'Written narration (shown as subtitle)', eAudio: 'Narration audio (html/audio)',
    eNoAudio: 'No audio', eDelay: 'Narration starts after (s)', eSave: 'Save', eRm: 'Remove', eHowTo: 'Whoever comes close with the item HOLDS ALT → Feel the echo. The screen turns black and white and the ghosts replay the scene.', eJoin: 'joined at',
    tNewT: 'Draw a trail', tNewD: 'Opens the free camera: WASD flies, Q/E down/up, click adds a point, right click undoes, G grabs/drops a point, X deletes, wheel changes height, Enter saves.',
    tName: 'Trail name (only you see it)', tDraw: 'Draw with free camera', tNone: 'No trails yet.', tPts: 'points', tEditPts: 'Edit points', tRename: 'Rename',
    tShow: 'See trails without Eagle Eye (only you)', tHowTo: 'Players only see the red line with Eagle Eye on (monocle).',
    cNewT: 'Leave a clue', cEditT: 'Edit clue', cTitle: 'Title', cText: 'What is written / what the person finds out', cPhotos: 'Photos', cPhotoAdd: 'Photo link (https://...)', cAdd: 'Add',
    cMine: 'My album photos', cItems: 'Items the person takes', cMode: 'Who takes the items', mFirst: 'Only the first finder', mAll: 'Each person once', mNone: 'Nobody (read only)',
    cEagle: 'Found only with Eagle Eye (after found, opens without)', cProp: 'Object on the spot', cPlace: 'Place in the world (aim)', cSave: 'Save', cMove: 'Move (aim)',
    cNone: 'No clues yet.', cFound: 'found by', cPeople: 'person(s)', cReset: 'Reset finds', cNew: 'New clue', cHowTo: 'With Eagle Eye the clue gives off the game\'s golden particles. Close by, HOLD ALT → Examine.',
    cNoPhotos: 'No photos in your album.', cCopy: 'Copy text (for the notebook)', cCopied: 'Copied. Paste it in your notebook.', cClose: 'Close', cGot: 'You took', cFirst: 'New clue',
    bT: 'Black and white event', bD: 'Everyone\'s screen turns black and white. Visual only, for lore events.', bFx: 'Effect', bMin: 'Duration (min, 0 = until off)', bText: 'Line on everyone\'s screen (optional)',
    bFlash: 'Flash the screen on/off', bTest: 'Test on me (15 s)', bOn: 'Turn on for everyone', bOff: 'Turn off', bLive: 'On for everyone', bIdle: 'Off', bUntil: 'until', eyeTag: 'eagle eye',
    search: 'Search...', sItem: 'Search item...', sPed: 'Search NPC (model name)...', sProp: 'Search object...', sAudio: 'Search audio...',
    kServer: 'server', kGame: 'game', kAnimal: 'animal', kSugg: 'suggested', kHuman: 'person', kNone: 'None (particle only)', more: 'Keep typing to see more',
    nothing: 'Nothing found. You can still use what you typed.', pv: 'See in 3D', pvOn: '3D preview', pvHint: 'Hover the list to switch', pvStop: 'Close preview', loading: 'Loading the server list...' },
};
const blankClue = () => ({ title: '', text: '', photos: [], items: [{ item: '', qty: 1, desc: '' }], mode: 'first', eagle: true, prop: 'p_letterenvelope01x' });
const S = { lang: 'pt', tab: 'scenes', data: null, cat: null, form: { name: '', model: '', state: 'morto', minutes: 120, clues: [{ item: '', qty: 1, desc: '' }] },
  eName: '', tName: '', editEcho: null, echoForm: null, showMine: false, clueEdit: null, clueForm: blankClue(), myPhotos: null, renameTrail: null,
  bw: { fx: '', minutes: 0, text: '', flash: true }, pv: null };
const t = (k) => (I18N[S.lang] || I18N.pt)[k] || k;
const L = (o) => (o && typeof o === 'object' ? (o[S.lang] || o.pt || '') : String(o ?? ''));

// ------------------------------------------------------------------ catálogo (itens, peds, objetos, áudios)
const ITEMS = new Map();
function setCatalog(c) {
  S.cat = c || {};
  ITEMS.clear();
  (S.cat.items || []).forEach((i) => ITEMS.set(i.name, i));
}
const itemImg = (i) => (i && i.image ? (/^(https?:|nui:)/.test(i.image) ? i.image : `nui://rsg-inventory/html/images/${i.image}`) : '');
const gameCat = () => window.NARR_CAT || { peds: [], props: [] };
const pedTag = (m) => (/^a_c_/.test(m) ? 'kAnimal' : 'kHuman');

// fonte de cada caixinha: devolve [{ v, label, sub, img, tag, tagSv }]
function source(kind, q) {
  q = (q || '').trim().toLowerCase();
  const hit = (...s) => !q || s.some((x) => String(x || '').toLowerCase().includes(q));
  const out = [];
  const cap = 80;
  if (kind === 'item') {
    for (const i of (S.cat && S.cat.items) || []) { if (hit(i.name, i.label)) out.push({ v: i.name, label: i.label || i.name, sub: i.name, img: itemImg(i) }); if (out.length > cap) break; }
    return out;
  }
  if (kind === 'audio') {
    for (const a of (S.cat && S.cat.audios) || []) if (hit(a)) out.push({ v: a, label: a, sub: 'html/audio', play: true });
    return out;
  }
  const seen = new Set();
  const add = (o) => { if (seen.has(o.v)) return; seen.add(o.v); out.push(o); };
  if (kind === 'ped') {
    const sugg = ((S.data && S.data.models) || []);
    if (!q) sugg.forEach((m) => add({ v: m, label: m, sub: t('kSugg'), tag: 'kSugg' }));
    for (const p of (S.cat && S.cat.peds) || []) if (hit(p.model, p.label, p.res)) add({ v: p.model, label: p.label || p.model, sub: p.res || '', tag: 'kServer', tagSv: true });
    for (const m of gameCat().peds) { if (out.length > cap) break; if (hit(m)) add({ v: m, label: m, sub: t(pedTag(m)), tag: 'kGame' }); }
    return out;
  }
  if (kind === 'prop') {
    const cfg = ((S.data && S.data.extra && S.data.extra.props) || []);
    cfg.forEach((p) => { if (hit(p.model, L(p.label)) || (!p.model && hit(t('kNone')))) add({ v: p.model, label: p.model ? L(p.label) : t('kNone'), sub: p.model || '—', tag: 'kSugg' }); });
    for (const p of (S.cat && S.cat.props) || []) if (hit(p.model, p.res)) add({ v: p.model, label: p.model, sub: p.res || '', tag: 'kServer', tagSv: true });
    for (const m of gameCat().props) { if (out.length > cap) break; if (q && hit(m)) add({ v: m, label: m, sub: '', tag: 'kGame' }); }
    return out;
  }
  return out;
}

// caixinha com busca: tipo, atributos do input, valor
function pk(kind, attrs, val, ph) {
  const it = kind === 'item' ? ITEMS.get(val) : null;
  const thumb = kind === 'item' && it && itemImg(it) ? `<img class="pi" src="${esc(itemImg(it))}" onerror="this.style.visibility='hidden'">` : `<span class="pi">${IC[kind]}</span>`;
  const btn = kind === 'ped' || kind === 'prop' ? `<button class="pv" data-pv="${kind}" title="${esc(t('pv'))}">${IC.eye}</button>` : kind === 'audio' ? `<button class="pv" data-play title="▶">${IC.play}</button>` : '';
  return `<div class="pk${btn ? ' btn-r' : ''}" data-kind="${kind}">${thumb}<input ${attrs} data-pick="${kind}" value="${esc(val)}" placeholder="${esc(ph || t('search'))}" autocomplete="off" spellcheck="false">${btn}</div>`;
}
const SPH = { item: 'sItem', ped: 'sPed', prop: 'sProp', audio: 'sAudio' };
const itemChip = (name, qty) => { const i = ITEMS.get(name); const im = itemImg(i); return `<span class="ich">${im ? `<img src="${esc(im)}" onerror="this.style.visibility='hidden'">` : ''}${qty ? qty + 'x ' : ''}${esc(i ? i.label : name)}</span>`; };

// ------------------------------------------------------------------ lista suspensa
const DD = { el: null, input: null, list: [], sel: -1, hoverT: null };
function ddClose() {
  if (DD.el) DD.el.remove();
  DD.el = null; DD.input = null; DD.list = []; DD.sel = -1;
  clearTimeout(DD.hoverT);
  if (S.pv && S.pv.fromList) pvStop();
}
function ddPlace() {
  if (!DD.el || !DD.input) return;
  const r = DD.input.getBoundingClientRect();
  const below = window.innerHeight - r.bottom;
  DD.el.style.left = `${r.left}px`;
  DD.el.style.width = `${Math.max(r.width, 300)}px`;
  if (below < 260 && r.top > below) { DD.el.style.top = ''; DD.el.style.bottom = `${window.innerHeight - r.top + 4}px`; DD.el.style.maxHeight = `${Math.min(r.top - 12, 340)}px`; }
  else { DD.el.style.bottom = ''; DD.el.style.top = `${r.bottom + 4}px`; DD.el.style.maxHeight = `${Math.min(below - 12, 340)}px`; }
}
function ddOpen(input) {
  const kind = input.dataset.pick;
  if (!S.cat && !S.catAsk) { S.catAsk = true; post('x_catalog'); setTimeout(() => { S.catAsk = false; }, 5000); }
  DD.input = input;
  DD.list = source(kind, input.value);
  DD.sel = -1;
  if (!DD.el) { DD.el = document.createElement('div'); DD.el.id = 'dd'; document.body.appendChild(DD.el); }
  const rows = DD.list.slice(0, 80).map((o, i) => {
    const th = o.img ? `<img src="${esc(o.img)}" onerror="this.style.visibility='hidden'">` : IC[kind];
    const tag = o.tag ? `<span class="tg${o.tagSv ? ' sv' : ''}">${esc(t(o.tag))}</span>` : '';
    const play = o.play ? `<span class="play" data-aplay="${esc(o.v)}">${IC.play}</span>` : '';
    return `<button class="o" data-i="${i}"><span class="th">${th}</span><span class="nm"><b>${esc(o.label)}</b>${o.sub ? `<small>${esc(o.sub)}</small>` : ''}</span>${tag}${play}</button>`;
  }).join('');
  DD.el.innerHTML = !S.cat && kind !== 'ped' && kind !== 'prop' ? `<div class="more">${esc(t('loading'))}</div>`
    : rows ? rows + (DD.list.length > 80 ? `<div class="more">${esc(t('more'))}</div>` : '') : `<div class="more">${esc(t('nothing'))}</div>`;
  ddPlace();
  $$('.o', DD.el).forEach((b) => {
    b.onmousedown = (e) => e.preventDefault();
    b.onclick = (e) => {
      const ap = e.target.closest('[data-aplay]');
      if (ap) { playAudio(ap.dataset.aplay); return; }
      ddPick(Number(b.dataset.i));
    };
    b.onmouseenter = () => { ddMark(Number(b.dataset.i)); ddHover(kind, DD.list[Number(b.dataset.i)]); };
  });
}
function ddMark(i) { DD.sel = i; $$('.o', DD.el || document.createElement('div')).forEach((b) => b.classList.toggle('on', Number(b.dataset.i) === i)); }
function ddHover(kind, o) {
  clearTimeout(DD.hoverT);
  if (!o || (kind !== 'ped' && kind !== 'prop') || !o.v) return;
  DD.hoverT = setTimeout(() => pvShow(kind, o.v, true), 420);
}
function ddPick(i) {
  const o = DD.list[i];
  const input = DD.input;
  if (!o || !input) return;
  input.value = o.v;
  deco(input);
  ddClose();
  keepForm();
  input.dispatchEvent(new Event('change'));
}
function deco(input) {
  const box = input.closest('.pk');
  if (!box || input.dataset.pick !== 'item') return;
  const it = ITEMS.get(input.value.trim());
  const old = box.querySelector('.pi');
  const im = itemImg(it);
  old.outerHTML = im ? `<img class="pi" src="${esc(im)}" onerror="this.style.visibility='hidden'">` : `<span class="pi">${IC.item}</span>`;
}

// prévia 3D (o NPC ou o objeto aparece na sua frente, girando)
function pvShow(kind, model, fromList) {
  if (!model) return;
  S.pv = { kind, model, fromList: !!fromList };
  post('x_pv', { kind, model });
  pvBar();
}
function pvStop() {
  if (!S.pv) return;
  S.pv = null;
  post('x_pvStop');
  pvBar();
  $$('.pv.on').forEach((b) => b.classList.remove('on'));
}
function pvBar() {
  let b = $('#pvbar');
  if (!S.pv) { if (b) b.remove(); return; }
  if (!b) { b = document.createElement('div'); b.id = 'pvbar'; document.body.appendChild(b); }
  b.innerHTML = `<span class="sticker" style="width:2rem;height:2rem">${IC[S.pv.kind]}</span><div><b>${esc(S.pv.model)}</b><small>${esc(t('pvOn'))} · ${esc(t('pvHint'))}</small></div><button class="x" id="pvx" title="${esc(t('pvStop'))}">${IC.x}</button>`;
  $('#pvx').onclick = pvStop;
}
let audioEl = null;
function playAudio(name) {
  if (audioEl) { audioEl.pause(); if (audioEl.dataset.n === name) { audioEl = null; return; } }
  if (!name) return;
  audioEl = new Audio(`audio/${name}`);
  audioEl.dataset.n = name;
  audioEl.volume = 0.8;
  audioEl.play().catch(() => {});
}

function bindPickers() {
  $$('input[data-pick]').forEach((el) => {
    el.addEventListener('focus', () => ddOpen(el));
    el.addEventListener('input', () => { ddOpen(el); if (el.dataset.pick === 'item') deco(el); });
    el.addEventListener('blur', () => setTimeout(() => { if (DD.input === el) ddClose(); }, 120));
    el.addEventListener('keydown', (e) => {
      if (!DD.el) return;
      const n = Math.min(DD.list.length, 80);
      if (e.key === 'ArrowDown') { e.preventDefault(); ddMark((DD.sel + 1) % n); scrollSel(); ddHover(el.dataset.pick, DD.list[DD.sel]); }
      else if (e.key === 'ArrowUp') { e.preventDefault(); ddMark((DD.sel - 1 + n) % n); scrollSel(); ddHover(el.dataset.pick, DD.list[DD.sel]); }
      else if (e.key === 'Enter' && DD.sel >= 0) { e.preventDefault(); ddPick(DD.sel); }
      else if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); ddClose(); el.blur(); }
    });
  });
  $$('[data-pv]').forEach((b) => (b.onclick = () => {
    const v = b.parentElement.querySelector('input').value.trim();
    if (S.pv && !S.pv.fromList && S.pv.model === v) { pvStop(); return; }
    $$('.pv.on').forEach((x) => x.classList.remove('on'));
    b.classList.add('on');
    pvShow(b.dataset.pv, v, false);
  }));
  $$('[data-play]').forEach((b) => (b.onclick = () => playAudio(b.parentElement.querySelector('input').value.trim())));
}
function scrollSel() { const b = DD.el && $(`.o[data-i="${DD.sel}"]`, DD.el); if (b) b.scrollIntoView({ block: 'nearest' }); }

// ------------------------------------------------------------------ telas do painel
const btn = (cls, attrs, icon, label) => `<button class="btn ${cls}" ${attrs}>${icon ? IC[icon] : ''}${label ? esc(label) : ''}</button>`;
const tip = (s) => `<div class="tip">${IC.info}<span>${esc(s)}</span></div>`;
const chk = (attrs, on, label) => `<label class="chk"><input type="checkbox" ${attrs} ${on ? 'checked' : ''}><i></i>${esc(label)}</label>`;
const tagOn = (on) => `<span class="tag ${on ? 'on' : ''}">${esc(on ? t('eOn') : t('eOff'))}</span>`;

function render() {
  const d = S.data || { scenes: [], logs: [], models: [] };
  const x = d.extra || { echoes: [], trails: [], clues: [], effects: [], audios: [], props: [] };
  const keys = { scenes: ['tScenes', 'scenes'], new: ['tNew', 'new'], echo: ['tEcho', 'echo'], trail: ['tTrail', 'trail'], clue: ['tClue', 'clue'], bw: ['tBW', 'bw'], radio: ['tRadio', 'radio'], log: ['tLog', 'log'] };
  const tabs = Object.keys(keys).map((k) => `<button data-tab="${k}" class="${S.tab === k ? 'on' : ''}">${IC[keys[k][1]]}${esc(t(keys[k][0]))}</button>`).join('');
  let body = '';
  if (S.tab === 'scenes') {
    body = d.scenes.length ? d.scenes.map((s) => {
      const tag = s.state === 'refem' ? `<span class="tag host">${t('sHost')}</span>` : s.state === 'salvo' ? `<span class="tag saved">${t('sSaved')}</span>` : `<span class="tag dead">${t('sDead')}</span>`;
      const left = s.state === 'refem' && s.limit ? ` · ${t('left')} ${Math.max(0, Math.round((s.limit - d.now) / 60))} ${t('min')}` : '';
      const by = s.by ? `<div class="mut">${t(s.state === 'salvo' ? 'saved' : 'searched')}: <b>${esc(s.by)}</b></div>` : '';
      const clues = (s.clues || []).length ? `<div class="ilist">${s.clues.map((c) => itemChip(c.item, c.qty)).join('')}</div>` : '';
      return `<div class="card"><h3><span class="id">#${s.id}</span> ${esc(s.name)} ${tag}</h3><div class="mut">${esc(s.model)}${left}</div>${clues}${by}
        <div class="acts">${btn('g sm', `data-act="goto" data-id="${s.id}"`, 'pin', t('goto'))}${s.state === 'refem' ? btn('r sm', `data-act="kill" data-id="${s.id}"`, '', t('kill')) : ''}${s.by && s.state === 'morto' ? btn('g sm', `data-act="reset" data-id="${s.id}"`, '', t('reset')) : ''}${btn('o sm', `data-act="delete" data-id="${s.id}"`, 'trash', t('del'))}</div></div>`;
    }).join('') : `<div class="empty">${t('none')}</div>`;
  } else if (S.tab === 'new') {
    const f = S.form;
    body = `<div class="card form">
      <div class="g2"><label>${t('name')}<input id="fName" value="${esc(f.name)}" maxlength="60"></label>
        <label>${t('model')}${pk('ped', 'id="fModel"', f.model, t('sPed'))}</label></div>
      <label>${t('state')}<div class="seg"><button data-st="morto" class="${f.state === 'morto' ? 'on' : ''}">${t('dead')}</button><button data-st="refem" class="${f.state === 'refem' ? 'on' : ''}">${t('host')}</button></div></label>
      ${f.state === 'refem' ? `<label>${t('minutes')}<input id="fMin" type="number" min="1" value="${f.minutes}"></label>` : ''}
      <h4>${t('clues')}</h4>
      ${f.clues.map((c, i) => `<div class="line3">${pk('item', `data-c="${i}" data-k="item"`, c.item, t('sItem'))}<input data-c="${i}" data-k="qty" type="number" min="1" value="${c.qty}" title="${t('qty')}"><input data-c="${i}" data-k="desc" placeholder="${t('desc')}" value="${esc(c.desc)}"><button class="x" data-rm="${i}">${IC.x}</button></div>`).join('')}
      <div class="acts">${btn('g sm', 'id="addClue"', 'new', t('addClue'))}<span style="flex:1"></span>${btn('w', 'id="create"', 'pin', t('create'))}</div></div>`;
  } else if (S.tab === 'echo') {
    body = `<div class="card form"><h3>${IC.echo}${t('eNewT')}</h3><div class="mut">${esc(t('eNewD').replace('{r}', d.recRadius || 30))}</div>
      <div class="row"><label>${t('eName')}<input id="eName" maxlength="60" value="${esc(S.eName)}"></label>${btn('r', 'id="eRec"', 'rec', t('eRec'))}</div>${tip(t('eHowTo'))}</div>`;
    body += x.echoes.length ? x.echoes.map((e) => {
      const secs = Math.max(0, ...e.actors.map((a) => (a.secs || 0) + (a.t0 || 0)));
      let edit = '';
      if (S.editEcho === e.id && S.echoForm) {
        const f = S.echoForm;
        edit = `<div class="card form">
          <label>${t('eName')}<input data-ef="name" value="${esc(f.name)}" maxlength="60"></label>
          <div class="g2"><label>${t('eRadius')}<input data-ef="radius" type="number" step="0.5" min="1" value="${f.radius}"></label>
            <label>${t('eItem')}${pk('item', 'data-ef="item"', f.item, t('sItem'))}</label></div>
          <div class="g2"><label>${t('eCool')}<input data-ef="cooldown" type="number" min="0" value="${f.cooldown}"></label>
            <label>${t('eDelay')}<input data-ef="delay" type="number" min="0" value="${f.delay}"></label></div>
          ${chk('data-ef="auto"', f.auto, t('eAuto'))}${chk('data-ef="eagle"', f.eagle, t('eEagle'))}
          <label>${t('eText')}<textarea data-ef="text" maxlength="1500">${esc(f.text)}</textarea></label>
          <label>${t('eAudio')}${pk('audio', 'data-ef="audio"', f.audio, t('eNoAudio'))}</label>
          <h4>${e.actors.length} ${t('eActors')}</h4>
          ${e.actors.map((a, i) => `<div class="log"><span class="when">#${i + 1}</span><span style="flex:1">${esc(a.model)} · ${a.secs}s${a.t0 ? ` · ${t('eJoin')} ${a.t0}s` : ''}</span>${e.actors.length > 1 ? btn('o sm', `data-eact="rmActor" data-id="${e.id}" data-n="${i + 1}"`, 'x', t('eRm')) : ''}</div>`).join('')}
          <div class="acts"><span style="flex:1"></span>${btn('w', `data-esave="${e.id}"`, '', t('eSave'))}</div></div>`;
      }
      return `<div class="card"><h3><span class="id">#${e.id}</span> ${esc(e.name)} ${tagOn(e.on)}</h3>
        <div class="mut">${e.actors.length} ${t('eActors')} · ${secs}s · ${e.radius}m${e.eagle ? ' · ' + t('eyeTag') : ''} · ${t('eSeen')} ${e.seen} ${t('eTimes')}</div>
        ${e.item ? `<div class="ilist">${itemChip(e.item)}</div>` : ''}
        <div class="acts">${btn('g sm', `data-eact="test" data-id="${e.id}"`, 'eye', t('eTest'))}${btn('g sm', `data-eact="goto" data-id="${e.id}"`, 'pin', t('goto'))}
          ${btn('g sm', `data-eadd="${e.id}"`, 'new', t('eAdd'))}${btn('g sm', `data-eedit="${e.id}"`, 'edit', S.editEcho === e.id ? t('eClose') : t('eEdit'))}
          ${btn('g sm', `data-eact="toggle" data-id="${e.id}"`, 'power', e.on ? t('eTurnOff') : t('eTurnOn'))}${btn('o sm', `data-eact="delete" data-id="${e.id}"`, 'trash', t('del'))}</div>${edit}</div>`;
    }).join('') : `<div class="empty">${t('eNone')}</div>`;
  } else if (S.tab === 'trail') {
    body = `<div class="card form"><h3>${IC.trail}${t('tNewT')}</h3><div class="mut">${t('tNewD')}</div>
      <div class="row"><label>${t('tName')}<input id="tName" maxlength="60" value="${esc(S.tName)}"></label>${btn('r', 'id="tDraw"', 'trail', t('tDraw'))}</div>
      ${chk('id="tShow"', S.showMine, t('tShow'))}${tip(t('tHowTo'))}</div>`;
    body += x.trails.length ? x.trails.map((tr) => {
      const ren = S.renameTrail === tr.id ? `<div class="row"><input id="tRen" value="${esc(tr.name)}" maxlength="60">${btn('w sm', `data-tren="${tr.id}"`, '', t('eSave'))}</div>` : '';
      return `<div class="card"><h3><span class="id">#${tr.id}</span> ${esc(tr.name)} ${tagOn(tr.on)}</h3><div class="mut">${tr.n} ${t('tPts')} · ${tr.len} m</div>
        <div class="acts">${btn('g sm', `data-tedit="${tr.id}"`, 'edit', t('tEditPts'))}${btn('g sm', `data-tact="goto" data-id="${tr.id}"`, 'pin', t('goto'))}
          ${btn('g sm', `data-trn="${tr.id}"`, '', t('tRename'))}${btn('g sm', `data-tact="toggle" data-id="${tr.id}"`, 'power', tr.on ? t('eTurnOff') : t('eTurnOn'))}
          ${btn('o sm', `data-tact="delete" data-id="${tr.id}"`, 'trash', t('del'))}</div>${ren}</div>`;
    }).join('') : `<div class="empty">${t('tNone')}</div>`;
  } else if (S.tab === 'clue') {
    const f = S.clueForm;
    const mine = S.myPhotos === null ? '' : S.myPhotos.length ? `<div class="thumbs">${S.myPhotos.map((p) => `<img src="${esc(p.url)}" data-pick-photo="${esc(p.id)}" data-url="${esc(p.url)}">`).join('')}</div>` : `<div class="mut">${t('cNoPhotos')}</div>`;
    body = `<div class="card form"><h3>${IC.clue}${S.clueEdit ? t('cEditT') + ' #' + S.clueEdit : t('cNewT')}</h3>
      <label>${t('cTitle')}<input id="cTitle" maxlength="80" value="${esc(f.title)}"></label>
      <label>${t('cText')}<textarea id="cText" maxlength="3000" style="min-height:6rem">${esc(f.text)}</textarea></label>
      <h4>${t('cPhotos')}</h4>
      ${f.photos.length ? `<div class="chips">${f.photos.map((p, i) => `<div class="photo">${p.url ? `<img src="${esc(p.url)}">` : ''}<button data-cprm="${i}">${IC.x}</button></div>`).join('')}</div>` : ''}
      <div class="row"><input id="cPhotoUrl" placeholder="${t('cPhotoAdd')}">${btn('g', 'id="cPhotoAdd"', 'new', t('cAdd'))}${btn('g', 'id="cMine"', 'photo', t('cMine'))}</div>
      ${mine}
      <h4>${t('cItems')}</h4>
      ${f.items.map((c, i) => `<div class="line3">${pk('item', `data-ci="${i}" data-k="item"`, c.item, t('sItem'))}<input data-ci="${i}" data-k="qty" type="number" min="1" value="${c.qty}" title="${t('qty')}"><input data-ci="${i}" data-k="desc" placeholder="${t('desc')}" value="${esc(c.desc)}"><button class="x" data-cirm="${i}">${IC.x}</button></div>`).join('')}
      <div class="acts">${btn('g sm', 'id="cItemAdd"', 'new', t('item'))}</div>
      <div class="g2"><label>${t('cMode')}<select id="cMode"><option value="first" ${f.mode === 'first' ? 'selected' : ''}>${t('mFirst')}</option><option value="all" ${f.mode === 'all' ? 'selected' : ''}>${t('mAll')}</option><option value="none" ${f.mode === 'none' ? 'selected' : ''}>${t('mNone')}</option></select></label>
        <label>${t('cProp')}${pk('prop', 'id="cProp"', f.prop, t('sProp'))}</label></div>
      ${chk('id="cEagle"', f.eagle, t('cEagle'))}${tip(t('cHowTo'))}
      <div class="acts"><span style="flex:1"></span>${S.clueEdit ? btn('g', 'id="cNew"', 'new', t('cNew')) + btn('g', 'id="cMove"', 'pin', t('cMove')) + btn('w', 'id="cSave"', '', t('cSave')) : btn('r', 'id="cPlace"', 'pin', t('cPlace'))}</div></div>`;
    body += x.clues.length ? x.clues.map((c) => `<div class="card"><h3><span class="id">#${c.id}</span> ${esc(c.title)} ${tagOn(c.on)}</h3>
        <div class="mut">${(c.photos || []).length} ${t('cPhotos').toLowerCase()} · ${t('cFound')} ${c.found} ${t('cPeople')}${c.eagle ? ' · ' + t('eyeTag') : ''}${c.prop ? ' · ' + esc(c.prop) : ''}</div>
        ${(c.items || []).length ? `<div class="ilist">${c.items.map((i) => itemChip(i.item, i.qty)).join('')}</div>` : ''}
        <div class="acts">${btn('g sm', `data-cedit="${c.id}"`, 'edit', t('eEdit'))}${btn('g sm', `data-cact="goto" data-id="${c.id}"`, 'pin', t('goto'))}
          ${btn('g sm', `data-cact="reset" data-id="${c.id}"`, '', t('cReset'))}${btn('g sm', `data-cact="toggle" data-id="${c.id}"`, 'power', c.on ? t('eTurnOff') : t('eTurnOn'))}
          ${btn('o sm', `data-cact="delete" data-id="${c.id}"`, 'trash', t('del'))}</div></div>`).join('') : `<div class="empty">${t('cNone')}</div>`;
  } else if (S.tab === 'bw') {
    const st = x.bw || {};
    const b = S.bw;
    if (!b.fx && (x.effects || [])[0]) b.fx = x.effects[0].id;
    const fx = (x.effects || []).map((e) => `<option value="${esc(e.id)}" ${b.fx === e.id ? 'selected' : ''}>${esc(L(e.label))} · ${esc(e.id)}</option>`).join('');
    const until = st.on && st.until_ ? ` · ${t('bUntil')} ${new Date(st.until_ * 1000).toLocaleTimeString(S.lang === 'en' ? 'en-US' : 'pt-BR', { hour: '2-digit', minute: '2-digit' })}` : '';
    body = `<div class="card form ${st.on ? 'onair' : ''}"><h3>${IC.bw}${t('bT')}</h3><div class="mut">${t('bD')}</div>
      <div class="st ${st.on ? 'live' : ''}">${esc(st.on ? t('bLive') + until : t('bIdle'))}</div>
      <div class="g2"><label>${t('bFx')}<select id="bFx">${fx}</select></label><label>${t('bMin')}<input id="bMin" type="number" min="0" value="${b.minutes}"></label></div>
      <label>${t('bText')}<input id="bText" maxlength="300" value="${esc(b.text)}"></label>
      ${chk('id="bFlash"', b.flash, t('bFlash'))}
      <div class="acts">${btn('g', 'id="bTest"', 'eye', t('bTest'))}<span style="flex:1"></span>${st.on ? btn('w', 'id="bOff"', 'power', t('bOff')) : ''}${btn('r', 'id="bOn"', 'bw', t('bOn'))}</div></div>`;
  } else if (S.tab === 'radio') {
    body = `<div class="card form ${d.hijack ? 'onair' : ''}"><h3>${IC.radio}${t('rTitle')}</h3><div class="mut">${t('rText')}</div>${tip(t('rTip'))}
      ${d.hijack ? `<div class="st live">${esc(t('rLive'))}</div><div class="acts">${btn('r', 'id="rOff"', 'power', t('rOff'))}</div>` : `<div class="row"><label>${t('rLabel')}<input id="rTitle" maxlength="60"></label>${btn('r', 'id="rOn"', 'radio', t('rOn'))}</div>`}</div>`;
  } else {
    body = (d.logs || []).length ? d.logs.map((l) => `<div class="log"><span class="when">${new Date(l.at * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR')}</span><span><b>${esc(l.name)}</b> · ${esc(l.action)} · ${esc(l.info)}</span></div>`).join('') : `<div class="empty">${t('noLogs')}</div>`;
  }
  const scroll = $('#app main') ? $('#app main').scrollTop : 0;
  ddClose();
  $('#app').innerHTML = `<div class="head"><span class="sticker">${IC.logo}</span><div class="tt"><h1>${t('title')}</h1><p>${t('sub')}</p></div>
    <button class="hb" id="lang">${S.lang.toUpperCase()}</button><button class="hb" id="close">${IC.x}</button></div><div class="tabs">${tabs}</div><main>${body}</main>`;
  $('#app main').scrollTop = scroll;
  $('#app main').addEventListener('scroll', ddPlace);
  bind();
  bindPickers();
}

function keepForm() {
  const f = S.form;
  if ($('#fName')) f.name = $('#fName').value;
  if ($('#fModel')) f.model = $('#fModel').value.trim();
  if ($('#fMin')) f.minutes = Number($('#fMin').value) || 120;
  $$('[data-c]').forEach((el) => { const c = f.clues[el.dataset.c]; if (c) c[el.dataset.k] = el.dataset.k === 'qty' ? Number(el.value) || 1 : el.value.trim(); });
  if ($('#eName')) S.eName = $('#eName').value;
  if ($('#tName')) S.tName = $('#tName').value;
  if (S.echoForm) $$('[data-ef]').forEach((el) => { S.echoForm[el.dataset.ef] = el.type === 'checkbox' ? el.checked : el.value; });
  const c = S.clueForm;
  if ($('#cTitle')) c.title = $('#cTitle').value;
  if ($('#cText')) c.text = $('#cText').value;
  if ($('#cMode')) c.mode = $('#cMode').value;
  if ($('#cProp')) c.prop = $('#cProp').value.trim();
  if ($('#cEagle')) c.eagle = $('#cEagle').checked;
  $$('[data-ci]').forEach((el) => { const it = c.items[el.dataset.ci]; if (it) it[el.dataset.k] = el.dataset.k === 'qty' ? Number(el.value) || 1 : el.value.trim(); });
  if ($('#bFx')) S.bw.fx = $('#bFx').value;
  if ($('#bMin')) S.bw.minutes = Number($('#bMin').value) || 0;
  if ($('#bText')) S.bw.text = $('#bText').value;
  if ($('#bFlash')) S.bw.flash = $('#bFlash').checked;
}
const cluePayload = () => {
  const c = S.clueForm;
  return { title: c.title, text: c.text, photos: c.photos.map((p) => p.id || p.url), items: c.items.filter((i) => i.item.trim()), mode: c.mode, eagle: c.eagle, prop: c.prop };
};
const on = (sel, fn) => $$(sel).forEach((b) => (b.onclick = () => { keepForm(); fn(b); }));
function closePanel() { keepForm(); ddClose(); pvStop(); if (audioEl) audioEl.pause(); $('#app').hidden = true; post('close'); }
function hidePanel() { ddClose(); pvStop(); $('#app').hidden = true; }

function bind() {
  $('#close').onclick = closePanel;
  $('#lang').onclick = () => { keepForm(); S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); };
  on('[data-tab]', (b) => { S.tab = b.dataset.tab; pvStop(); render(); });
  // cenas
  on('[data-act]', async (b) => { if (b.dataset.act === 'delete' && !confirmTwice(b)) return; await post('action', { act: b.dataset.act, id: Number(b.dataset.id) }); if (b.dataset.act === 'goto') hidePanel(); });
  on('[data-st]', (b) => { S.form.state = b.dataset.st; render(); });
  on('[data-rm]', (b) => { S.form.clues.splice(Number(b.dataset.rm), 1); if (!S.form.clues.length) S.form.clues.push({ item: '', qty: 1, desc: '' }); render(); });
  if ($('#addClue')) $('#addClue').onclick = () => { keepForm(); S.form.clues.push({ item: '', qty: 1, desc: '' }); render(); };
  if ($('#create')) $('#create').onclick = async () => {
    keepForm();
    pvStop();
    const f = S.form;
    const r = await post('create', { name: f.name, model: f.model, state: f.state, minutes: f.minutes, clues: f.clues.filter((c) => c.item.trim()) });
    if (r && r.ok) { S.form = { name: '', model: f.model, state: 'morto', minutes: 120, clues: [{ item: '', qty: 1, desc: '' }] }; S.tab = 'scenes'; }
  };
  if ($('#rOn')) $('#rOn').onclick = () => post('hijack', { on: true, title: $('#rTitle').value });
  if ($('#rOff')) $('#rOff').onclick = () => post('hijack', { on: false });
  // ecos
  if ($('#eRec')) $('#eRec').onclick = () => { keepForm(); hidePanel(); post('x_echoRec', { name: S.eName }); S.eName = ''; };
  on('[data-eadd]', (b) => { hidePanel(); post('x_echoRec', { id: Number(b.dataset.eadd) }); });
  on('[data-eact]', (b) => { if (b.dataset.eact === 'delete' && !confirmTwice(b)) return; post('x_echo', { act: b.dataset.eact, id: Number(b.dataset.id), d: b.dataset.n ? Number(b.dataset.n) : undefined }); if (b.dataset.eact === 'goto' || b.dataset.eact === 'test') hidePanel(); });
  on('[data-eedit]', (b) => {
    const id = Number(b.dataset.eedit);
    if (S.editEcho === id) { S.editEcho = null; S.echoForm = null; render(); return; }
    const e = ((S.data.extra || {}).echoes || []).find((v) => v.id === id);
    S.editEcho = id;
    S.echoForm = { name: e.name, auto: !!e.auto, radius: e.radius, item: e.item || '', eagle: !!e.eagle, cooldown: e.cooldown || 0, text: e.text || '', audio: e.audio || '', delay: e.delay || 0 };
    render();
  });
  on('[data-esave]', (b) => post('x_echo', { act: 'set', id: Number(b.dataset.esave), d: S.echoForm }));
  // rastros
  if ($('#tDraw')) $('#tDraw').onclick = () => { keepForm(); hidePanel(); post('x_trailDraw', { name: S.tName }); S.tName = ''; };
  if ($('#tShow')) $('#tShow').onchange = () => { S.showMine = $('#tShow').checked; post('x_trailShow', { on: S.showMine }); };
  on('[data-tedit]', (b) => { hidePanel(); post('x_trailDraw', { id: Number(b.dataset.tedit) }); });
  on('[data-tact]', (b) => { if (b.dataset.tact === 'delete' && !confirmTwice(b)) return; post('x_trail', { act: b.dataset.tact, id: Number(b.dataset.id) }); if (b.dataset.tact === 'goto') hidePanel(); });
  on('[data-trn]', (b) => { S.renameTrail = S.renameTrail === Number(b.dataset.trn) ? null : Number(b.dataset.trn); render(); });
  on('[data-tren]', (b) => { post('x_trail', { act: 'rename', id: Number(b.dataset.tren), d: $('#tRen').value }); S.renameTrail = null; });
  // pistas
  if ($('#cPhotoAdd')) $('#cPhotoAdd').onclick = () => { keepForm(); const u = $('#cPhotoUrl').value.trim(); if (/^https:\/\//.test(u) && S.clueForm.photos.length < 6) S.clueForm.photos.push({ url: u }); render(); };
  if ($('#cMine')) $('#cMine').onclick = async () => { keepForm(); S.myPhotos = await post('x_myPhotos'); if (!Array.isArray(S.myPhotos)) S.myPhotos = []; render(); };
  on('[data-pick-photo]', (b) => { if (S.clueForm.photos.length < 6 && !S.clueForm.photos.some((p) => p.id === b.dataset.pickPhoto)) S.clueForm.photos.push({ id: b.dataset.pickPhoto, url: b.dataset.url }); render(); });
  on('[data-cprm]', (b) => { S.clueForm.photos.splice(Number(b.dataset.cprm), 1); render(); });
  if ($('#cItemAdd')) $('#cItemAdd').onclick = () => { keepForm(); S.clueForm.items.push({ item: '', qty: 1, desc: '' }); render(); };
  on('[data-cirm]', (b) => { S.clueForm.items.splice(Number(b.dataset.cirm), 1); if (!S.clueForm.items.length) S.clueForm.items.push({ item: '', qty: 1, desc: '' }); render(); });
  if ($('#cPlace')) $('#cPlace').onclick = () => { keepForm(); pvStop(); post('x_clueNew', { data: cluePayload() }); S.clueForm = blankClue(); S.myPhotos = null; };
  if ($('#cSave')) $('#cSave').onclick = () => { keepForm(); post('x_clue', { act: 'set', id: S.clueEdit, d: cluePayload() }); };
  if ($('#cMove')) $('#cMove').onclick = () => { keepForm(); pvStop(); post('x_clueNew', { id: S.clueEdit, data: cluePayload() }); };
  if ($('#cNew')) $('#cNew').onclick = () => { S.clueEdit = null; S.clueForm = blankClue(); S.myPhotos = null; render(); };
  on('[data-cedit]', (b) => {
    const c = ((S.data.extra || {}).clues || []).find((v) => v.id === Number(b.dataset.cedit));
    if (!c) return;
    S.clueEdit = c.id;
    S.clueForm = { title: c.title, text: c.text || '', photos: (c.photos || []).map((p) => (/^https:\/\//.test(p) ? { url: p } : { id: p })), items: (c.items || []).length ? c.items.map((i) => ({ ...i })) : [{ item: '', qty: 1, desc: '' }],
      mode: c.mode || 'first', eagle: c.eagle !== false, prop: c.prop || '' };
    $('#app main').scrollTop = 0;
    render();
  });
  on('[data-cact]', (b) => { if (b.dataset.cact === 'delete' && !confirmTwice(b)) return; post('x_clue', { act: b.dataset.cact, id: Number(b.dataset.id) }); if (b.dataset.cact === 'goto') hidePanel(); });
  // preto e branco
  if ($('#bTest')) $('#bTest').onclick = () => { keepForm(); post('x_bwTest', { fx: S.bw.fx }); };
  if ($('#bOn')) $('#bOn').onclick = () => { keepForm(); post('x_bw', { on: true, d: { ...S.bw } }); };
  if ($('#bOff')) $('#bOff').onclick = () => { keepForm(); post('x_bw', { on: false, d: { flash: S.bw.flash } }); };
}
// apagar pede dois cliques (sem janelinha de confirmação)
function confirmTwice(b) {
  if (b.dataset.sure) return true;
  b.dataset.sure = '1';
  b.innerHTML = `${IC.trash}${S.lang === 'en' ? 'Sure?' : 'Certeza?'}`;
  b.classList.add('r');
  setTimeout(() => { if (b.isConnected) { delete b.dataset.sure; b.innerHTML = `${IC.trash}${esc(t('del'))}`; b.classList.remove('r'); } }, 3000);
  return false;
}

// ------------------------------------------------------------------ telas dos jogadores
// "tlim" dourado das pistas nos Olhos de Águia (som gerado aqui, sem arquivo)
let AC = null;
function ping(vol, near) {
  try {
    AC = AC || new AudioContext();
    const t0 = AC.currentTime;
    const base = 1046.5 * (1 + near * 0.12);
    [[base, 0, 1], [base * 1.5, 0.045, 0.6], [base * 2, 0.09, 0.35]].forEach(([f, dl, w]) => {
      const o = AC.createOscillator(); const g = AC.createGain();
      o.type = 'sine'; o.frequency.value = f;
      g.gain.setValueAtTime(0.0001, t0 + dl);
      g.gain.linearRampToValueAtTime(Math.max(0.0002, vol * 0.22 * w), t0 + dl + 0.012);
      g.gain.exponentialRampToValueAtTime(0.0001, t0 + dl + 1.1);
      o.connect(g); g.connect(AC.destination); o.start(t0 + dl); o.stop(t0 + dl + 1.2);
    });
  } catch (e) { /* sem áudio */ }
}
let narrTimer = null;
function narration(text, audio) {
  const n = $('#narr');
  clearInterval(narrTimer);
  n.textContent = '';
  if (audio) { const a = $('#aud'); a.src = 'audio/' + audio; a.volume = 0.9; a.play().catch(() => {}); }
  if (!text) return;
  n.classList.add('on');
  let i = 0;
  narrTimer = setInterval(() => {
    i += 1;
    n.textContent = text.slice(0, i);
    if (i >= text.length) { clearInterval(narrTimer); setTimeout(() => n.classList.remove('on'), Math.max(4000, text.length * 45)); }
  }, 42);
}
let clueText = '';
function showClue(c) {
  clueText = `${c.title}\n\n${c.text || ''}`;
  const got = (c.got || []).length ? `<div class="got">${t('cGot')}: ${c.got.map(esc).join(', ')}</div>` : '';
  $('#clue').innerHTML = `<div class="paper"><div class="k">${c.first ? t('cFirst') : t('tClue')}</div><h2>${esc(c.title)}</h2>
    ${c.text ? `<p>${esc(c.text)}</p>` : ''}
    ${(c.photos || []).length ? `<div class="ph">${c.photos.map((u) => `<img src="${esc(u)}" data-big="${esc(u)}">`).join('')}</div>` : ''}
    ${got}<div class="acts"><button class="btn o" id="clCopy">${t('cCopy')}</button><button class="btn w" id="clClose">${t('cClose')}</button></div></div>`;
  $('#clue').hidden = false;
  $('#clCopy').onclick = () => {
    const ta = $('#clip');
    ta.value = clueText; ta.select();
    try { document.execCommand('copy'); } catch (e) { /* sem área de transferência */ }
    $('#clCopy').textContent = t('cCopied');
  };
  $('#clClose').onclick = closeClue;
  $$('[data-big]').forEach((im) => (im.onclick = () => { $('#lb img').src = im.dataset.big; $('#lb').hidden = false; }));
}
function closeClue() { $('#clue').hidden = true; $('#lb').hidden = true; post('x_clueClose'); }
$('#lb').onclick = () => { $('#lb').hidden = true; };
let loreTimer = null;

window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') { if (m.lang) S.lang = m.lang; $('#app').hidden = false; render(); }
  else if (m.action === 'close') { keepForm(); hidePanel(); }
  else if (m.action === 'data') { if (!$('#app').hidden) keepForm(); S.data = m.data; if (!$('#app').hidden && !DD.el) render(); }
  else if (m.action === 'catalog') { setCatalog(m.data); if (!$('#app').hidden && !DD.el) render(); else if (DD.input) ddOpen(DD.input); }
  else if (m.action === 'pvEnd') { S.pv = null; pvBar(); $$('.pv.on').forEach((b) => b.classList.remove('on')); }
  else if (m.action === 'echoFx') { if (!m.on) { $('#narr').classList.remove('on'); $('#aud').pause(); } }
  else if (m.action === 'narration') narration(m.text || '', m.audio || '');
  else if (m.action === 'ping') ping(Number(m.vol) || 0.3, Number(m.near) || 0);
  else if (m.action === 'hud') {
    const h = $('#hud');
    if (!m.text) { h.hidden = true; return; }
    h.innerHTML = `${m.rec ? '<span class="dot"></span>' : ''}<span>${esc(m.text)}</span>${m.hint ? `<small>${esc(m.hint)}</small>` : ''}`;
    h.hidden = false;
  }
  else if (m.action === 'lore') {
    const l = $('#lore');
    l.textContent = m.text || '';
    l.classList.add('on');
    clearTimeout(loreTimer);
    loreTimer = setTimeout(() => l.classList.remove('on'), 8000);
  }
  else if (m.action === 'clue') { if (m.lang) S.lang = m.lang; showClue(m.clue || {}); }
});
window.addEventListener('resize', ddPlace);
window.addEventListener('keydown', (e) => {
  if (e.key !== 'Escape') return;
  if (DD.el) { ddClose(); return; }
  if (!$('#lb').hidden) { $('#lb').hidden = true; return; }
  if (!$('#clue').hidden) { closeClue(); return; }
  if (S.pv) { pvStop(); return; }
  if (!$('#app').hidden) closePanel();
});
