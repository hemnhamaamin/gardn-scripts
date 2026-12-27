/* Garden · volume das telas em 30% (28/11): todo som desta página passa por um volume geral de 0.3 */
(function () {
  if (window.__gardenVol) return; var V = window.__gardenVol = 0.3;
  try {
    var oc = AudioNode.prototype.connect, M = new WeakMap();
    AudioNode.prototype.connect = function (dest) {
      if (typeof AudioDestinationNode !== 'undefined' && dest instanceof AudioDestinationNode) {
        var m = M.get(dest.context); if (!m) { m = dest.context.createGain(); m.gain.value = V; oc.call(m, dest); M.set(dest.context, m); }
        var a = Array.prototype.slice.call(arguments); a[0] = m; return oc.apply(this, a);
      }
      return oc.apply(this, arguments);
    };
  } catch (e) {}
  try {
    var d = Object.getOwnPropertyDescriptor(HTMLMediaElement.prototype, 'volume');
    Object.defineProperty(HTMLMediaElement.prototype, 'volume', { configurable: true, get: function () { return d.get.call(this); },
      set: function (v) { this.__gardenv = 1; d.set.call(this, Math.max(0, Math.min(1, v * V))); } });
    var op = HTMLMediaElement.prototype.play;
    HTMLMediaElement.prototype.play = function () { if (!this.__gardenv) { this.__gardenv = 1; d.set.call(this, V); } return op.apply(this, arguments); };
  } catch (e) {}
})();
// ============================================================================
//  Garden Cozinha · NUI
// ============================================================================
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Cozinha';
const DEV = typeof GetParentResourceName !== 'function';
const MOCK = window.__GCZ_MOCK || {};
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const fmt = (v) => Number(v || 0).toFixed(2);
const clone = (o) => JSON.parse(JSON.stringify(o));
const post = (n, d) => (DEV ? Promise.resolve(MOCK[n] ? MOCK[n](d || {}) : {}) : fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) })
  .then((r) => r.json()).catch(() => ({})));
const adm = (ev, data) => post('adm', { ev, data }).then((r) => (r ? r.r : null));
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));

const IC = {
  pot: '<path d="M4 10h16v6a4 4 0 0 1-4 4H8a4 4 0 0 1-4-4z"/><path d="M2 10h20M9 6c0-1 1-1 1-2M14 6c0-1 1-1 1-2"/>',
  fire: '<path d="M12 22c4 0 7-3 7-7 0-5-5-7-5-12-3 2-4 5-4 7-1-1-2-2-2-4-2 2-3 5-3 9 0 4 3 7 7 7z"/>',
  oven: '<rect x="3" y="3" width="18" height="18" rx="2"/><rect x="6" y="9" width="12" height="8" rx="1"/><path d="M7 6h.01M11 6h.01"/>',
  knife: '<path d="M3 21 15 9l2 2L7 21z"/><path d="m15 9 5-5a2 2 0 0 1 0 3l-3 4"/>',
  glass: '<path d="M6 3h12l-2 18H8z"/><path d="M7 8h10"/>',
  home: '<path d="M3 11 12 4l9 7"/><path d="M5 10v10h14V10"/>',
  book: '<path d="M4 19.5V5a2 2 0 0 1 2-2h14v16H6.5A2.5 2.5 0 0 0 4 21.5v-2z"/><path d="M9 7h7M9 11h5"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/>',
  store: '<path d="M3 9 5 4h14l2 5"/><path d="M4 9v11h16V9M9 20v-6h6v6"/>',
  x: '<path d="M18 6 6 18M6 6l12 12"/>', plus: '<path d="M12 5v14M5 12h14"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>',
  check: '<path d="M20 6 9 17l-5-5"/>', aim: '<circle cx="12" cy="12" r="8"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>',
  tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', save: '<path d="M5 3h11l3 3v15H5z"/><path d="M8 3v5h7M8 21v-7h8v7"/>',
  search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>', pin: '<path d="M12 21s-7-6.2-7-11.5A7 7 0 0 1 19 9.5C19 14.8 12 21 12 21z"/><circle cx="12" cy="9.5" r="2.5"/>',
  bag: '<path d="M5 8h14l-1 12H6z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>', star: '<path d="m12 2 3.1 6.3 6.9 1-5 4.9 1.2 6.8L12 17.8 5.8 21l1.2-6.8-5-4.9 6.9-1z"/>',
  leaf: '<path d="M5 21c0-9 6-15 15-16-1 9-7 15-15 16z"/><path d="M5 21 14 12"/>', refresh: '<path d="M21 12a9 9 0 1 1-3-6.7L21 8"/><path d="M21 3v5h-5"/>',
  lock: '<rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.pot}</svg>`;
const STATION_IC = { fogao: 'fire', forno: 'oven', preparo: 'knife', bar: 'glass', casa: 'home' };

const T = {
  pt: {
    kitchen: 'Cozinha', book: 'Livro de receitas', all: 'Tudo', comida: 'Comidas', bebida: 'Bebidas', sobremesa: 'Sobremesas', search: 'Buscar receita...', searchA: 'Buscar...',
    canMake: 'Posso fazer', cooking: 'Preparando…', level: 'Nível', yields: 'Rende', portions: 'porção(ões)', steps: 'Etapas', ingredients: 'Ingredientes', herbs: 'Ervas do campo (bônus de sabor)',
    herbsHint: 'Até {n} ervas. Cada uma soma +{b} de qualidade.', batch: 'Fornadas', cook: 'Cozinhar', cookN: 'Cozinhar {n}x', locked: 'Nível {n} de cozinheiro', missing: 'Faltam ingredientes',
    effects: 'Ao consumir', fresh: 'Validade', minutes: 'min', noDecay: 'não estraga', group: 'qualquer um',
    hunger: 'Fome', thirst: 'Sede', stress: 'Calma', health: 'Vida', stamina: 'Energia', drunk: 'Álcool',
    tierCasa: 'Cozinha de casa: receitas simples, 1 fornada e no máximo ★★.', tierEst: 'Estabelecimento: cardápio completo, fornadas grandes e até ★★★.',
    noRecipes: 'Nenhuma receita aqui.', pick: 'Escolha uma receita no livro.',
    escCancel: 'ESC: abandonar (perde os ingredientes)',
    st: { cortar: 'Cortar', mexer: 'Mexer', fogo: 'Ponto do fogo', temperar: 'Temperar', forno: 'Forno', agitar: 'Agitar', servir: 'Servir', montar: 'Montar o prato' },
    howto: {
      cortar: 'Aperte ESPAÇO quando a faca passar em cima da marca', mexer: 'Alterne A e D (ou ← →) no ritmo: fique na faixa verde',
      fogo: 'Segure ESPAÇO para esquentar, solte para baixar: fique na faixa verde', temperar: 'Aperte ESPAÇO na faixa verde: 3 pitadas',
      forno: 'Aperte ESPAÇO para tirar do forno quando estiver dourado', agitar: 'Alterne W e S (ou ↑ ↓) bem rápido',
      servir: 'Segure ESPAÇO para servir e solte na linha verde', montar: 'Aperte as setas na ordem',
    },
    perfect: 'Perfeito!', good: 'Bom!', ok: 'Quase', miss: 'Errou!', burnt: 'Queimou!', overflow: 'Transbordou!',
    resBurnt: 'Virou carvão...', resDone: 'Pronto!', quality: 'Qualidade', got: 'Você fez', xp: 'experiência', master: 'Obra-prima!', lvup: 'Subiu de nível!', again: 'Cozinhar de novo', close: 'Fechar',
    shop: 'Fornecedor', shopSub: 'Ingredientes frescos todo dia', discount: 'Desconto da equipe', cart: 'Carrinho', total: 'Total', buy: 'Comprar', cash: 'Na mão', clear: 'Limpar',
    staff: 'Equipe', staffSub: 'Contrate e demita quem cozinha aqui', owner: 'Dono', nearby: 'Pessoas por perto', hire: 'Contratar', fire: 'Demitir', noStaff: 'Ninguém na equipe ainda.', noNear: 'Ninguém por perto.',
    title: 'Garden Cozinha', sub: 'Estabelecimentos, estações, fornecedores e receitas',
    places: 'Estabelecimentos', stations: 'Estações', suppliers: 'Fornecedores', recipes: 'Receitas',
    chefs: 'Cozinheiros', chefsOnline: 'Jogadores online', xpAmount: 'Quantidade de XP', xpAdd: 'Dar XP', xpRem: 'Tirar XP', xpSet: 'Definir XP exato', lvSet: 'Mandar para o nível', lvShort: 'Nível', dishes: 'pratos', xpNext: 'para o próximo nível', xpMax: 'Nível máximo', pickChef: 'Escolha um jogador na lista.',
    newPlace: 'Novo estabelecimento', newStation: 'Nova estação', newSupplier: 'Novo fornecedor', name: 'Nome', kind: 'Tipo', jobs: 'Jobs da equipe (grau mínimo)', addJob: 'Job',
    ownerF: 'Dono', none: 'Ninguém', manual: 'Citizen ID', showBlip: 'Blip no mapa', position: 'Posição', here: 'Onde estou', placeAim: 'Colocar com a mira', save: 'Salvar', del: 'Apagar', tp: 'Ir até',
    confirmDel: 'Clique de novo', noPos: 'Sem posição ainda.', p3d: 'Prévia 3D (onde a comida gira e a câmera olha)', p3n: 'Sem local: usa o ponto da estação', p3m: 'Marcar com a mira', p3x: 'Tirar', type: 'Equipamento', place: 'Estabelecimento', homeKitchen: '— Cozinha de casa —', label: 'Nome na tela (opcional)', prop: 'Objeto',
    mapFurniture: 'Usar o móvel do mapa', npc: 'Modelo do NPC', empty: 'Nada cadastrado.', blipPos: 'Posição do blip', staffN: 'na equipe', stove: 'Fogareiro de', tierLbl: { casa: 'Casa', estabelecimento: 'Estabelecimento' },
  },
  en: {
    kitchen: 'Kitchen', book: 'Recipe book', all: 'All', comida: 'Food', bebida: 'Drinks', sobremesa: 'Desserts', search: 'Search recipe...', searchA: 'Search...',
    canMake: 'Can make', cooking: 'Cooking…', level: 'Level', yields: 'Yields', portions: 'portion(s)', steps: 'Steps', ingredients: 'Ingredients', herbs: 'Field herbs (flavor bonus)',
    herbsHint: 'Up to {n} herbs. Each adds +{b} quality.', batch: 'Batches', cook: 'Cook', cookN: 'Cook {n}x', locked: 'Cook level {n}', missing: 'Missing ingredients',
    effects: 'When consumed', fresh: 'Shelf life', minutes: 'min', noDecay: 'never spoils', group: 'any of',
    hunger: 'Hunger', thirst: 'Thirst', stress: 'Calm', health: 'Health', stamina: 'Stamina', drunk: 'Alcohol',
    tierCasa: 'Home kitchen: simple recipes, 1 batch, up to ★★.', tierEst: 'Establishment: full menu, big batches, up to ★★★.',
    noRecipes: 'No recipes here.', pick: 'Pick a recipe from the book.',
    escCancel: 'ESC: give up (ingredients are lost)',
    st: { cortar: 'Chop', mexer: 'Stir', fogo: 'Heat control', temperar: 'Season', forno: 'Bake', agitar: 'Shake', servir: 'Pour', montar: 'Plate it' },
    howto: {
      cortar: 'Press SPACE when the knife is over the mark', mexer: 'Alternate A and D (or ← →) in rhythm: stay in the green band',
      fogo: 'Hold SPACE to heat up, release to cool: stay in the green band', temperar: 'Press SPACE in the green band: 3 pinches',
      forno: 'Press SPACE to take it out when golden', agitar: 'Alternate W and S (or ↑ ↓) really fast',
      servir: 'Hold SPACE to pour and release on the green line', montar: 'Press the arrows in order',
    },
    perfect: 'Perfect!', good: 'Good!', ok: 'Almost', miss: 'Missed!', burnt: 'Burnt!', overflow: 'Overflow!',
    resBurnt: 'Turned to charcoal...', resDone: 'Ready!', quality: 'Quality', got: 'You made', xp: 'experience', master: 'Masterpiece!', lvup: 'Level up!', again: 'Cook again', close: 'Close',
    shop: 'Supplier', shopSub: 'Fresh ingredients every day', discount: 'Staff discount', cart: 'Cart', total: 'Total', buy: 'Buy', cash: 'Cash', clear: 'Clear',
    staff: 'Staff', staffSub: 'Hire and fire who cooks here', owner: 'Owner', nearby: 'People nearby', hire: 'Hire', fire: 'Fire', noStaff: 'Nobody on staff yet.', noNear: 'Nobody nearby.',
    title: 'Garden Kitchen', sub: 'Establishments, stations, suppliers and recipes',
    places: 'Establishments', stations: 'Stations', suppliers: 'Suppliers', recipes: 'Recipes',
    chefs: 'Chefs', chefsOnline: 'Online players', xpAmount: 'XP amount', xpAdd: 'Give XP', xpRem: 'Remove XP', xpSet: 'Set exact XP', lvSet: 'Send to level', lvShort: 'Level', dishes: 'dishes', xpNext: 'to next level', xpMax: 'Max level', pickChef: 'Pick a player in the list.',
    newPlace: 'New establishment', newStation: 'New station', newSupplier: 'New supplier', name: 'Name', kind: 'Type', jobs: 'Staff jobs (min grade)', addJob: 'Job',
    ownerF: 'Owner', none: 'Nobody', manual: 'Citizen ID', showBlip: 'Map blip', position: 'Position', here: 'Where I am', placeAim: 'Place with aim', save: 'Save', del: 'Delete', tp: 'Go to',
    confirmDel: 'Click again', noPos: 'No position yet.', p3d: '3D preview (where the food spins and the camera looks)', p3n: 'No spot: uses the station point', p3m: 'Mark with aim', p3x: 'Remove', type: 'Equipment', place: 'Establishment', homeKitchen: '— Home kitchen —', label: 'On-screen name (optional)', prop: 'Object',
    mapFurniture: 'Use map furniture', npc: 'NPC model', empty: 'Nothing yet.', blipPos: 'Blip position', staffN: 'on staff', stove: 'Stove of', tierLbl: { casa: 'Home', estabelecimento: 'Establishment' },
  },
};

const S = { view: null, d: {}, lang: 'pt', img: 'nui://rsg-inventory/html/images/', mg: {} };
const t = (k) => (T[S.lang] && T[S.lang][k] !== undefined ? T[S.lang][k] : T.pt[k] ?? k);
const tf = (k, o) => String(t(k)).replace(/\{(\w+)\}/g, (_, x) => o[x]);
const L = (o) => (o && typeof o === 'object') ? (o[S.lang] || o.pt || o.en || '') : (o || '');
const img = (f) => (!f ? '' : (/^(nui|https?):/.test(f) ? f : S.img + f));
const panel = () => $('panel');

function toast(msg, kind) {
  const el = document.createElement('div');
  el.className = 'toast ' + (kind || '');
  el.textContent = msg;
  $('toasts').appendChild(el);
  setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 320); }, 4200);
}
function close() {
  if (typeof tipHide === 'function') tipHide();
  GAME.abort();
  mgHide();
  S.view = null;
  panel().hidden = true;
  post('close');
}
function head(title, sub, icon, extra) {
  return `<div class="head"><div class="tt"><h1>${esc(title)}</h1><p>${esc(sub || '')}</p></div><span class="sticker" style="background:var(--warm);box-shadow:0 .5rem 1.2rem rgba(125, 130, 139, .35)">${ic(icon || 'pot')}</span><div class="grow"></div>${extra || ''}
    <button class="hb" data-a="lang">${S.lang.toUpperCase()}</button><button class="hb x" data-a="close">${ic('x')}</button></div>`;
}
function bindHead(root) {
  root.querySelectorAll('[data-a="close"]').forEach((b) => b.onclick = close);
  root.querySelectorAll('[data-a="lang"]').forEach((b) => b.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); });
}
function getPath(o, p) { return p.split('.').reduce((a, k) => (a == null ? a : a[k]), o); }
function setPath(o, p, v) { const ks = p.split('.'); let a = o; ks.slice(0, -1).forEach((k) => { if (a[k] == null || typeof a[k] !== 'object') a[k] = {}; a = a[k]; }); a[ks[ks.length - 1]] = v; }
function bindFields(root, obj, onChange) {
  root.querySelectorAll('[data-b]').forEach((el) => {
    const p = el.dataset.b, ty = el.dataset.t;
    const v = getPath(obj, p);
    if (el.type === 'checkbox') el.checked = !!v; else el.value = v ?? '';
    el.addEventListener(el.type === 'checkbox' || el.tagName === 'SELECT' ? 'change' : 'input', () => {
      let val = el.type === 'checkbox' ? el.checked : el.value;
      if (ty === 'num') val = val === '' ? '' : Number(val);
      setPath(obj, p, val);
      if (onChange) onChange(p, val, el);
    });
  });
}
const field = (label, b, attrs) => `<label class="f"><span>${esc(label)}</span><input class="inp" data-b="${b}" ${attrs || ''} spellcheck="false"></label>`;
const toggle = (label, b) => `<label class="check"><input type="checkbox" data-b="${b}"><i></i><span>${esc(label)}</span></label>`;
const confirmBtn = (btn, fn) => btn.addEventListener('click', () => {
  if (btn.dataset.armed) { fn(); return; }
  btn.dataset.armed = '1';
  const old = btn.innerHTML;
  btn.innerHTML = ic('trash') + ' ' + esc(t('confirmDel'));
  setTimeout(() => { if (btn.isConnected) { btn.innerHTML = old; delete btn.dataset.armed; } }, 2500);
});
const starStr = (n) => '★'.repeat(n) + '☆'.repeat(3 - n);

// ============================================================================
//  COZINHA
// ============================================================================
const K = { cat: 'all', q: '', sel: null, batch: 1, herbs: [], mode: 'book', cook: null, result: null, onlyCan: false };

function effects(u) {
  if (!u) return '';
  const out = [];
  [['hunger', '+'], ['thirst', '+'], ['stress', '+'], ['health', '+'], ['stamina', '+'], ['drunk', '+']].forEach(([k, sign]) => {
    if (u[k]) out.push(`<span class="eff">${esc(t(k))} <b>${u[k] > 0 ? sign : ''}${u[k]}</b></span>`);
  });
  return out.join('');
}

function kitchen() {
  const p = panel();
  const d = S.d;
  K.m3 = null;
  if (K.mode === 'cook') { p.hidden = true; renderCook(); return; }
  p.className = 'panel v-kitchen' + (K.mode === 'result' ? ' v-result' : '') + (d.scene3d ? ' scene3d' : '');
  p.hidden = false;
  const c = d.chef || {};
  const pct = c.next ? Math.round(((c.xp - c.cur) / (c.next - c.cur)) * 100) : 100;
  const chip = `<div class="chefchip"><span class="lv">${c.level || 1}</span><div><b>${esc(c.title || '')}</b><small>${c.xp || 0}${c.next ? ' / ' + c.next : ''} XP</small><div class="xpbar"><i style="width:${pct}%"></i></div></div></div>`;
  const sub = [d.typeLabel, d.place].filter(Boolean).join(' · ');
  // 04/12: na cena 3D não tem barra no topo · o título vai no folheto da esquerda e PT/fechar no da direita
  K.anim = true;
  K.leaf = d.scene3d ? { sub, chip, tier: `<span class="tierpill ${esc(d.tier)}">${esc(d.tierLabel || '')}</span>` } : null;
  p.innerHTML = (d.scene3d ? '' : head(t('kitchen'), sub, STATION_IC[d.type] || 'pot', `<span class="tierpill ${esc(d.tier)}">${esc(d.tierLabel || '')}</span>${chip}`)) + `<div class="cols" id="kc"></div>`;
  bindHead(p);
  renderBook();
}

function renderBook() {
  const d = S.d;
  const box = $('kc');
  box.style.gridTemplateColumns = '';
  const q = K.q.toLowerCase();
  const list = (d.recipes || []).filter((r) => (K.cat === 'all' || r.cat === K.cat) && (!q || r.label.toLowerCase().includes(q)) && (!K.onlyCan || (r.can && !r.locked)))
    .sort((a, b) => (a.locked - b.locked) || (b.can - a.can) || (a.level - b.level) || a.label.localeCompare(b.label));
  if (!K.sel || !(d.recipes || []).find((r) => r.id === K.sel)) K.sel = (list.find((r) => r.can && !r.locked) || list[0] || {}).id || null;
  const r = (d.recipes || []).find((x) => x.id === K.sel);
  const cats = ['all', 'comida', 'bebida', 'sobremesa'];
  const LF = K.leaf;
  const enter = K.anim; K.anim = false;
  box.classList.toggle('enter', !!(enter && LF));
  box.innerHTML = `<div class="col">${LF ? `<div class="lf-head"><span class="lf-ic">${ic(STATION_IC[d.type] || 'pot')}</span><div><h1>${esc(t('kitchen'))}</h1><p>${esc(LF.sub || '')}</p></div></div>${LF.chip}` : ''}
      <div class="seg">${cats.map((c) => `<button class="${K.cat === c ? 'on' : ''}" data-cat="${c}">${esc(t(c))}</button>`).join('')}</div>
      <div class="search">${ic('search')}<input class="inp" id="kq" placeholder="${esc(t('search'))}" value="${esc(K.q)}" spellcheck="false"></div>
      <label class="check"><input type="checkbox" id="kcan" ${K.onlyCan ? 'checked' : ''}><i></i><span>${esc(t('canMake'))}</span></label>
      <div class="rlist">${list.map((x, i) => `<button class="rc ${x.id === K.sel ? 'on' : ''} ${x.locked ? 'locked' : ''}" data-r="${esc(x.id)}" style="--i:${i}"><span class="im"><img src="${esc(img(x.image))}" alt=""></span>
        <span class="nm"><b>${esc(x.label)}</b><small>${x.locked ? '🔒 ' + esc(tf('locked', { n: x.level })) : esc(t('st')[x.steps[0]] ? x.steps.map((s) => t('st')[s]).join(' · ') : '')}</small></span><span class="dot ${x.can && !x.locked ? 'ok' : ''}"></span></button>`).join('') || `<div class="empty">${esc(t('noRecipes'))}</div>`}</div>
      <div class="hint2">${esc(d.tier === 'casa' ? t('tierCasa') : t('tierEst'))}</div></div>
    <div class="col" id="kdet"></div>`;
  box.querySelectorAll('[data-cat]').forEach((b) => b.onclick = () => { K.cat = b.dataset.cat; renderBook(); });
  box.querySelectorAll('[data-r]').forEach((b) => b.onclick = () => { K.sel = b.dataset.r; K.batch = 1; K.herbs = []; tipHide(); renderBook(); });
  // 04/12: passar o mouse na receita mostra a descrição num cartãozinho
  if (LF) box.querySelectorAll('[data-r]').forEach((b) => {
    const x = (d.recipes || []).find((q) => q.id === b.dataset.r);
    b.onmouseenter = (e) => tipShow(x, e); b.onmousemove = tipMove; b.onmouseleave = tipHide;
  });
  const kq = $('kq');
  kq.oninput = () => { K.q = kq.value; const pos = kq.selectionStart; renderBook(); const n = $('kq'); n.focus(); n.setSelectionRange(pos, pos); };
  $('kcan').onchange = (e) => { K.onlyCan = e.target.checked; renderBook(); };
  renderDetail(r);
}

// 04/12: cartãozinho de descrição da receita (folhetos da cena 3D)
function tipEl() { let e = $('ktip'); if (!e) { e = document.createElement('div'); e.id = 'ktip'; e.className = 'ktip'; document.body.appendChild(e); } return e; }
function tipShow(x, ev) {
  if (!x) return;
  const e = tipEl();
  const decay = x.decay > 0 ? (x.decay >= 120 ? Math.round(x.decay / 60) + ' h' : x.decay + ' ' + t('minutes')) : t('noDecay');
  e.innerHTML = `<div class="kt-h"><img src="${esc(img(x.image))}" alt=""><div><b>${esc(x.label)}</b><small>${esc(t('level'))} ${x.level} · +${x.xp} XP · ${esc(t('fresh'))}: ${esc(decay)}</small></div></div>
    ${x.desc ? `<p>${esc(x.desc)}</p>` : ''}<div class="kt-s">${x.steps.map((s, i) => `<span><i>${i + 1}</i>${esc(t('st')[s] || s)}</span>`).join('')}</div>
    <div class="kt-e">${effects(x.use)}</div>`;
  e.classList.add('on'); tipMove(ev);
}
function tipMove(ev) { const e = $('ktip'); if (!e || !ev) return; const w = e.offsetWidth, h = e.offsetHeight; let x = ev.clientX + 22, y = ev.clientY - 14;
  if (x + w > innerWidth - 12) x = ev.clientX - w - 22; if (y + h > innerHeight - 12) y = innerHeight - h - 12; e.style.transform = `translate(${x}px, ${y}px)`; }
function tipHide() { const e = $('ktip'); if (e) e.classList.remove('on'); }

function renderDetail(r) {
  const el = $('kdet');
  const d = S.d;
  if (d.scene3d) { const m = (r && r.m3d) || ''; if (K.m3 !== m) { K.m3 = m; post('k3d', { model: m }); } }
  const top = K.leaf ? `<div class="lf-top">${K.leaf.tier}<div class="grow"></div><button class="hb" data-a="lang">${S.lang.toUpperCase()}</button><button class="hb x" data-a="close">${ic('x')}</button></div>` : '';
  if (!r) { el.innerHTML = top + `<div class="empty">${esc(t('pick'))}</div>`; bindHead(el); return; }
  const maxB = Math.max(1, r.max || 1);
  K.batch = clamp(K.batch, 1, maxB);
  const decay = r.decay > 0 ? (r.decay >= 120 ? Math.round(r.decay / 60) + ' h' : r.decay + ' ' + t('minutes')) : t('noDecay');
  const blocked = r.locked || r.noBp || !r.can;
  el.classList.remove('swap'); void el.offsetWidth; el.classList.add('swap');
  el.innerHTML = top + `
    <div class="hero"><div class="big"><img src="${esc(img(r.image))}" alt=""></div><div class="grow"><h2>${esc(r.label)}</h2><p>${esc(r.desc)}</p>
      <div class="tags" style="margin-top:.5rem"><span class="tag">${esc(t('level'))} ${r.level}</span>${r.noBp ? '' : `<span class="tag cy">${'★'.repeat(r.stars || 0)}${'☆'.repeat(3 - (r.stars || 0))} · ${esc(t('yields'))} ${r.stars || 0} ${esc(t('portions'))}</span>`}<span class="tag">+${r.xp} XP</span><span class="tag">${esc(t('fresh'))}: ${esc(decay)}</span></div></div></div>
    <div class="card"><h3>${ic('book')} ${esc(t('steps'))}</h3><div class="steps">${r.steps.map((s, i) => `<span class="stepchip"><i>${i + 1}</i>${esc(t('st')[s] || s)}</span>`).join('')}</div></div>
    <div class="card"><h3>${ic('bag')} ${esc(t('ingredients'))}</h3><div class="ings">${r.ing.map((i) => {
      const need = i.need * K.batch;
      return `<div class="ing"><img src="${esc(img(i.image))}" alt=""><div><span>${esc(i.label)}</span>${i.group ? `<small>${esc(t('group'))}</small>` : ''}</div><b class="q ${i.have >= need ? 'ok' : 'no'}">${i.have}/${need}</b></div>`;
    }).join('')}</div></div>
    <div class="card"><h3>${ic('star')} ${esc(t('effects'))}</h3><div class="effects">${effects(r.use)}</div></div>
    <div class="cookbar sticky">${(d.maxBatch || 1) > 1 ? `<div class="qty"><button id="bm">−</button><b>${K.batch}</b><button id="bp">+</button></div>` : ''}
      <button class="btn cy" id="go" ${blocked ? 'disabled' : ''}>${ic('pot')} ${esc(r.locked ? tf('locked', { n: r.level }) : r.noBp ? (S.lang === 'en' ? 'Needs the blueprint' : 'Precisa do blueprint') : (!r.can ? t('missing') : (K.batch > 1 ? tf('cookN', { n: K.batch }) : t('cook'))))}</button></div>`;
  bindHead(el);
  if ($('bm')) { $('bm').onclick = () => { K.batch = clamp(K.batch - 1, 1, maxB); renderDetail(r); }; $('bp').onclick = () => { K.batch = clamp(K.batch + 1, 1, maxB); renderDetail(r); }; }
  $('go').onclick = async () => {
    if (blocked) return;
    $('go').disabled = true;
    const res = await post('cookStart', { recipe: r.id, batch: K.batch });
    if (!res || !res.ok) { const nd = await post('kitchenRefresh'); if (nd && nd.recipes) S.d = nd; kitchen(); return; }
    K.mode = 'cook';
    K.cook = { recipe: r, steps: res.steps, secs: Number(res.secs) || 10, batch: res.batch || K.batch };
    kitchen();
  };
}

// ---------------------------------------------------------------- minijogos (widget compacto no canto da tela)
// Cada etapa da receita roda num cartãozinho no canto (Config.Minigame.Position) e devolve uma nota 0–100,
// igual antes: a lista de notas vai no cookFinish e o servidor calcula qualidade, estrelas e XP.
Object.assign(T.pt, {
  mgSub: {
    fogo: 'Segure o ponteiro na faixa clara', cortar: 'Corte quando a marca passar na faca', mexer: 'Gire no ritmo da faixa clara',
    temperar: 'Aperte a tecla quando o anel fechar', forno: 'Tire cada pão quando dourar', agitar: 'Alterne no ritmo, sem derramar',
    servir: 'Solte antes da linha: a espuma assenta', montar: 'Arraste cada peça para o seu lugar',
  },
  fx: { p: 'Perfeito', g: 'Bom', o: 'Quase', m: 'Errou' },
  kSpace: 'Espaço', kMouse: 'Mouse', kHold: 'segurar', kCut: 'cortar', kSpin: 'girar', kPress: 'tecla da vez', kPull: 'tirar', kAlt: 'alternar', kDrag: 'arrastar', kQuit: 'sair',
  ready: 'Prepare-se', inZone: 'no ponto', flare: 'Labareda!', burnt2: 'Queimou', spill: 'Derramou', overflow2: 'Transbordou', faster: 'Mais rápido', slower: 'Mais devagar', steady: 'Isso!',
  combo: 'Combo', next: 'Próxima', pace: 'Ritmo', froth: 'Espuma', glassN: 'Copo {n}/{t}', wrongKey: 'Tecla errada', golden: 'Dourado', score: 'nota',
});
Object.assign(T.en, {
  mgSub: {
    fogo: 'Keep the needle in the light band', cortar: 'Chop as each mark meets the knife', mexer: 'Stir at the pace of the light band',
    temperar: 'Hit the key as the ring closes', forno: 'Pull each roll when golden', agitar: 'Alternate in rhythm, no spills',
    servir: 'Release before the line: foam settles', montar: 'Drag each piece onto its spot',
  },
  fx: { p: 'Perfect', g: 'Good', o: 'Almost', m: 'Miss' },
  kSpace: 'Space', kMouse: 'Mouse', kHold: 'hold', kCut: 'chop', kSpin: 'spin', kPress: 'shown key', kPull: 'pull', kAlt: 'alternate', kDrag: 'drag', kQuit: 'quit',
  ready: 'Get ready', inZone: 'on point', flare: 'Flare-up!', burnt2: 'Burnt', spill: 'Spilled', overflow2: 'Overflow', faster: 'Faster', slower: 'Slower', steady: 'Nice!',
  combo: 'Combo', next: 'Next', pace: 'Pace', froth: 'Froth', glassN: 'Glass {n}/{t}', wrongKey: 'Wrong key', golden: 'Golden', score: 'score',
});

const GAME = {
  raf: 0, keys: {}, onDown: null, onUp: null, alive: false, pending: null, off: [],
  stop() {
    this.alive = false; cancelAnimationFrame(this.raf); this.onDown = this.onUp = null; this.keys = {};
    const off = this.off; this.off = []; off.forEach((f) => { try { f(); } catch (e) { /* */ } });
  },
  // roda um minijogo; abort() (ESC / fechar) resolve com null
  run(fn, st, d) {
    return new Promise((res) => {
      this.pending = res;
      fn(st, d).then((v) => { if (this.pending === res) { this.pending = null; res(v); } });
    });
  },
  abort() { this.stop(); const p = this.pending; this.pending = null; if (p) p(null); },
  listen(el, ev, fn) { el.addEventListener(ev, fn); this.off.push(() => el.removeEventListener(ev, fn)); },
};
document.addEventListener('keydown', (e) => {
  if (!S.view) return;
  if (e.key === 'Escape') { if (S.view === 'menu') menuClose(); else close(); return; }
  if (GAME.onDown && [' ', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight'].includes(e.key)) e.preventDefault();
  if (e.repeat) return;
  const k = e.key.length === 1 ? e.key.toLowerCase() : e.key;
  GAME.keys[k] = true;
  if (GAME.onDown) GAME.onDown(k);
});
document.addEventListener('keyup', (e) => {
  const k = e.key.length === 1 ? e.key.toLowerCase() : e.key;
  GAME.keys[k] = false;
  if (GAME.onUp) GAME.onUp(k);
});
function loop(fn) {
  GAME.alive = true;
  let last = performance.now();
  const step = (now) => {
    if (!GAME.alive) return;
    const dt = Math.min(0.05, (now - last) / 1000);
    last = now;
    if (fn(dt, now) === false) return;
    GAME.raf = requestAnimationFrame(step);
  };
  GAME.raf = requestAnimationFrame(step);
}
const SPACE = (k) => k === ' ';
const ARROW = { w: 'ArrowUp', d: 'ArrowRight', s: 'ArrowDown', a: 'ArrowLeft' };
const arrow = (k) => ARROW[k] || k;
const UP = (k) => arrow(k) === 'ArrowUp';
const DOWN = (k) => arrow(k) === 'ArrowDown';
const avg = (a) => (a.length ? a.reduce((x, y) => x + y, 0) / a.length : 0);
const rnd = (a, b) => a + Math.random() * (b - a);
const shuffle = (a) => { for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; };
const grade = (s) => (s >= 90 ? 'p' : s >= 65 ? 'g' : s >= 35 ? 'o' : 'm');
const praise = (s) => [t('fx')[grade(s)], '#2bb5d8']; // compat

// sons curtinhos (WebAudio, sem arquivos) · Config.Minigame.Sound / Volume
const SFX = {
  ctx: null,
  play(f, d, type, v, f2) {
    const c = S.mg || {};
    if (c.Sound === false) return;
    try {
      const a = this.ctx || (this.ctx = new (window.AudioContext || window.webkitAudioContext)());
      const o = a.createOscillator(), g = a.createGain(), t0 = a.currentTime;
      o.type = type || 'sine';
      o.frequency.setValueAtTime(f, t0);
      if (f2) o.frequency.exponentialRampToValueAtTime(f2, t0 + d);
      g.gain.setValueAtTime(0.0001, t0);
      g.gain.exponentialRampToValueAtTime(Math.max(0.0002, (v || 0.05) * 0.4 * (c.Volume != null ? Number(c.Volume) : 1)), t0 + 0.008);
      g.gain.exponentialRampToValueAtTime(0.0001, t0 + d);
      o.connect(g); g.connect(a.destination); o.start(t0); o.stop(t0 + d + 0.03);
    } catch (e) { /* sem áudio */ }
  },
};
const sfx = {
  tick: () => SFX.play(1500, 0.035, 'square', 0.018),
  chop: () => SFX.play(240, 0.08, 'triangle', 0.08, 90),
  pop: () => SFX.play(620, 0.06, 'sine', 0.04, 900),
  p: () => { SFX.play(880, 0.08, 'sine', 0.05); setTimeout(() => SFX.play(1320, 0.12, 'sine', 0.05), 70); },
  g: () => SFX.play(740, 0.1, 'sine', 0.045),
  o: () => SFX.play(500, 0.1, 'triangle', 0.04),
  m: () => SFX.play(170, 0.16, 'sawtooth', 0.028, 95),
  warn: () => SFX.play(320, 0.14, 'square', 0.022, 640),
  done: () => [660, 880, 1180].forEach((f, i) => setTimeout(() => SFX.play(f, 0.13, 'sine', 0.04), i * 85)),
};

// ícones das etapas (SVG, traço branco/cinza)
const MGI = {
  fogo: IC.fire, cortar: IC.knife, forno: IC.oven, servir: IC.glass,
  mexer: '<path d="M4 11h16v3a6 6 0 0 1-6 6h-4a6 6 0 0 1-6-6z"/><path d="M13 11 18 3"/>',
  temperar: '<path d="M8 10h8l1 10H7z"/><path d="M9 10V7a3 3 0 0 1 6 0v3"/><path d="M11 6h.01M13 6h.01M12 4h.01"/>',
  agitar: '<path d="M7 9h10l-1.5 12h-7z"/><path d="M8 9V7h8v2M10 3h4v4h-4z"/>',
  montar: '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/><path d="M12 7v-.01"/>',
};
const kb = (k) => `<kbd>${esc(k)}</kbd>`;
function keysLine(step) {
  const sp = kb(t('kSpace'));
  const L = {
    fogo: `${sp}${esc(t('kHold'))}`, cortar: `${sp}${esc(t('kCut'))}`, mexer: `${kb(t('kMouse'))}${kb('↑→↓←')}${esc(t('kSpin'))}`,
    temperar: `${kb('↑ ← ↓ →')}${esc(t('kPress'))}`, forno: `${kb('1')}${kb('2')}${kb('3')}${esc(t('kPull'))}`, agitar: `${kb('W')}${kb('S')}${esc(t('kAlt'))}`,
    servir: `${sp}${esc(t('kHold'))}`, montar: `${kb(t('kMouse'))}${esc(t('kDrag'))}`,
  };
  return `<span>${L[step] || ''}</span><i>·</i><span>${kb('ESC')}${esc(t('kQuit'))}</span>`;
}

// widget
const MG_POS = { 'bottom-right': 'br', 'bottom-left': 'bl', 'top-right': 'tr', 'top-left': 'tl', right: 'mr', left: 'ml', 'bottom-center': 'bc', br: 'br', bl: 'bl', tr: 'tr', tl: 'tl' };
const mgPos = () => MG_POS[String((S.mg && S.mg.Position) || 'bottom-right').toLowerCase()] || 'br';
function mgWidget() {
  let w = $('mgw');
  if (!w) { w = document.createElement('div'); w.id = 'mgw'; w.hidden = true; document.body.appendChild(w); }
  return w;
}
function mgShow() {
  const w = mgWidget(), pos = mgPos();
  w.className = 'mgw ' + pos;
  const sc = Number(S.mg && S.mg.Scale) || 1;
  w.style.fontSize = clamp(sc, 0.7, 1.6) + 'rem';
  w.hidden = false;
  document.body.classList.add('mg-on');
  document.body.dataset.mg = pos;
}
function mgHide() {
  const w = $('mgw');
  if (w) { w.hidden = true; w.innerHTML = ''; }
  document.body.classList.remove('mg-on');
  delete document.body.dataset.mg;
}
function mgDraw(ck) {
  const w = mgWidget(), step = ck.steps[ck.idx];
  w.innerHTML = `<div class="mgw-top"><span class="mgw-ic"><svg viewBox="0 0 24 24">${MGI[step] || IC.pot}</svg></span>
      <div class="mgw-tt"><b>${esc(t('st')[step] || step)}</b><small>${esc((S.mg && S.mg.Enabled === false) ? '' : ((t('mgSub') || {})[step] || ''))}</small></div>
      <div class="mgw-steps">${ck.steps.map((s, i) => `<i class="${i < ck.idx ? 'done' : (i === ck.idx ? 'cur' : '')}"></i>`).join('')}<span>${ck.idx + 1}/${ck.steps.length}</span></div></div>
    <div class="mgw-time"><i id="mgT"></i></div>
    <div class="mgw-stage" id="stage"></div>
    <div class="mgw-keys">${keysLine(step)}</div>`;
}
function mgTime(f) { const e = $('mgT'); if (e) e.style.transform = `scaleX(${clamp(1 - f, 0, 1)})`; }
function mgReady(st, step) {
  st.innerHTML = `<div class="mgready"><svg viewBox="0 0 24 24">${MGI[step] || IC.pot}</svg><b>${esc(t('ready'))}</b></div>`;
  sfx.tick();
  return sleep(850);
}
function mgScore(st, s) {
  const g = grade(s);
  const o = document.createElement('div');
  o.className = 'mgend ' + g;
  o.innerHTML = `<b>${esc(t('fx')[g])}</b><span>${Math.round(s)}<small>/100</small></span>`;
  st.appendChild(o);
  return sleep(950);
}
// chip de feedback (perfeito/bom/quase/errou) + som + brilho/tremida
function fx(st, g, txt) {
  if (!st || !st.isConnected) return;
  const b = document.createElement('div');
  b.className = 'mgfx ' + g;
  b.textContent = txt || t('fx')[g];
  st.appendChild(b);
  setTimeout(() => b.remove(), 760);
  if (sfx[g]) sfx[g]();
  const w = $('mgw');
  if (w && (g === 'p' || g === 'm')) { const c = g === 'p' ? 'pf' : 'bad'; w.classList.remove('pf', 'bad'); void w.offsetWidth; w.classList.add(c); }
}
// partículas (posição em % do palco)
function puff(st, x, y, n, kind, spread) {
  if (!st || !st.isConnected) return;
  for (let i = 0; i < n; i++) {
    const p = document.createElement('i');
    p.className = 'pt ' + (kind || '');
    p.style.left = x + '%'; p.style.top = y + '%';
    const a = rnd(0, Math.PI * 2), r = rnd(0.5, 1) * (spread || 1.6);
    p.style.setProperty('--dx', (Math.cos(a) * r).toFixed(2) + 'em');
    p.style.setProperty('--dy', (Math.sin(a) * r - (kind === 'steam' ? 1.6 : 0.4)).toFixed(2) + 'em');
    st.appendChild(p);
    setTimeout(() => p.remove(), 750);
  }
}
const svgPt = (svg, e) => { const p = svg.createSVGPoint(); p.x = e.clientX; p.y = e.clientY; return p.matrixTransform(svg.getScreenCTM().inverse()); };
const f1 = (n) => n.toFixed(1);

// d = dificuldade (1 = normal; >1 mais rápido e janelas menores)
const MG = {
  // ---------------------------------------------------------------- PONTO DO FOGO · manômetro com labaredas
  fogo(st, d) {
    return new Promise((done) => {
      const CX = 150, CY = 130, R = 104;
      const P = (h, r) => { const a = Math.PI * (1 - h / 100); return [CX + r * Math.cos(a), CY - r * Math.sin(a)]; };
      const arc = (h0, h1, r) => { const [x0, y0] = P(h0, r), [x1, y1] = P(h1, r); return `M${f1(x0)} ${f1(y0)}A${r} ${r} 0 0 1 ${f1(x1)} ${f1(y1)}`; };
      const ticks = Array.from({ length: 21 }, (_, i) => { const [a, b] = P(i * 5, R - 13), [c, e] = P(i * 5, R - (i % 2 ? 18 : 22)); return `<line x1="${f1(a)}" y1="${f1(b)}" x2="${f1(c)}" y2="${f1(e)}"/>`; }).join('');
      const [lx, ly] = P(0, R + 13), [hx, hy] = P(100, R + 13);
      st.innerHTML = `<svg class="g" viewBox="0 0 300 150">
        <path d="${arc(0, 100, R)}" class="trk"/><path d="${arc(91, 100, R)}" class="dng"/>
        <path id="fz" class="zone"/><g class="tk">${ticks}</g>
        <text x="${f1(lx)}" y="${f1(ly + 4)}" class="sub c">0</text><text x="${f1(hx)}" y="${f1(hy + 4)}" class="sub c">MAX</text>
        <g id="ff" class="flm"><path d="M0 -17C8 -10 12 -3 12 4a12 12 0 0 1-24 0c0-6 3-10 7-13 0 5 2 7 4 8 1-6 0-10 1-16z"/></g>
        <g id="fn"><line x1="${CX}" y1="${CY + 6}" x2="${CX}" y2="${CY - R + 10}" class="ndl"/></g>
        <circle cx="${CX}" cy="${CY}" r="7" class="hub"/>
        <text x="10" y="20" class="big" id="fpct">0%</text><text x="10" y="31" class="sub">${esc(t('inZone'))}</text>
      </svg><div class="mgwarn" id="fw" hidden>${esc(t('flare'))}</div>`;
      const fz = st.querySelector('#fz'), fn = st.querySelector('#fn'), ff = st.querySelector('#ff'), fp = st.querySelector('#fpct'), fw = st.querySelector('#fw');
      let heat = 15, vel = 0, time = 0, inZ = 0, burn = 0, warn = 0, wasIn = false, burnT = 0;
      let nextFlare = rnd(1.3, 2.2) / d;
      const ph = rnd(0, 6), dur = 7.5, w = clamp(26 / d, 15, 30);
      loop((dt) => {
        time += dt;
        const hold = !!GAME.keys[' '];
        vel += ((hold ? 62 * d : -46) - vel) * Math.min(1, dt * 4.2);
        if (warn > 0) {
          warn -= dt;
          if (warn <= 0) { vel += 72 * d; fw.hidden = true; ff.classList.remove('warn'); puff(st, 50, 58, 7, 'ember', 2.2); }
        } else if ((nextFlare -= dt) <= 0) {
          warn = 0.55; nextFlare = rnd(1.7, 3) / d; fw.hidden = false; ff.classList.add('warn'); sfx.warn();
        }
        heat = clamp(heat + vel * dt, 0, 100);
        if (heat <= 0 || heat >= 100) vel *= 0.4;
        const c = clamp(50 + 20 * Math.sin(time * 0.72 + ph) + 6 * Math.sin(time * 1.9 + ph * 2), w / 2 + 4, 88 - w / 2);
        const lo = c - w / 2, hi = c + w / 2, isIn = heat >= lo && heat <= hi;
        if (isIn) inZ += dt;
        if (isIn && !wasIn) sfx.tick();
        wasIn = isIn;
        if (heat >= 91) { burn += dt; burnT -= dt; if (burnT <= 0) { burnT = 0.35; puff(st, 50 + (heat - 50) * 0.55, 18, 3, 'smoke', 1.4); sfx.m(); } }
        fz.setAttribute('d', arc(lo, hi, R));
        fz.classList.toggle('on', isIn);
        fn.setAttribute('transform', `rotate(${f1(-90 + heat * 1.8)} ${CX} ${CY})`);
        ff.setAttribute('transform', `translate(${CX} ${CY - 40}) scale(${(0.6 + heat / 100 * 0.8).toFixed(2)})`);
        ff.classList.toggle('hot', heat >= 91);
        fp.textContent = Math.round(inZ / Math.max(0.2, time) * 100) + '%';
        mgTime(time / dur);
        if (time >= dur) { GAME.stop(); done(clamp(inZ / dur * 114 - burn * 28, 0, 100)); return false; }
      });
    });
  },

  // ---------------------------------------------------------------- CORTAR · marcas passando na faca, com combo
  cortar(st, d) {
    return new Promise((done) => {
      const KX = 84, n = d > 1.15 ? 8 : 7, speed = 92 * d;
      const marks = []; let x = 0;
      for (let i = 0; i < n; i++) { x += i ? rnd(30, 62) : 26; marks.push({ x, s: null }); }
      const len = x + 34, total = 300 - KX + len;
      st.innerHTML = `<svg class="g" viewBox="0 0 300 150">
        <rect x="8" y="46" width="284" height="86" rx="12" class="board"/>
        <path d="M20 62h96M150 70h130M30 118h110M170 112h104" class="grain"/>
        <g id="cv"><rect x="0" y="70" width="${len}" height="36" rx="18" class="veg"/><path d="M10 80h${len - 20}" class="vegl"/>
          ${marks.map((m, i) => `<line id="cm${i}" x1="${m.x}" y1="64" x2="${m.x}" y2="112" class="mk"/>`).join('')}</g>
        <line x1="${KX}" y1="58" x2="${KX}" y2="122" class="kl"/>
        <g id="kn"><rect x="${KX - 4}" y="8" width="8" height="18" rx="3" class="hdl"/><path d="M${KX - 6} 26h12v34l-6 7-6-7z" class="bld"/></g>
        <text x="288" y="24" class="big r" id="cc"></text><text x="288" y="35" class="sub r" id="ccl"></text>
        <text x="12" y="24" class="big" id="cn">0/${n}</text>
      </svg>`;
      const cv = st.querySelector('#cv'), kn = st.querySelector('#kn'), cc = st.querySelector('#cc'), ccl = st.querySelector('#ccl'), cn = st.querySelector('#cn');
      let travel = 0, combo = 0, best = 0, stray = 0, left = n, ended = false;
      const off = () => 300 - travel;
      const resolve = (i, s, g) => {
        marks[i].s = s; left--;
        const el = st.querySelector('#cm' + i);
        el.setAttribute('class', 'mk ' + (g === 'm' ? 'miss' : 'cut'));
        if (g === 'p' || g === 'g') { combo++; best = Math.max(best, combo); } else combo = 0;
        cc.textContent = combo >= 2 ? 'x' + combo : '';
        ccl.textContent = combo >= 2 ? t('combo') : '';
        cn.textContent = (n - left) + '/' + n;
        fx(st, g);
        if (left <= 0 && !ended) { ended = true; setTimeout(() => { GAME.stop(); done(clamp(avg(marks.map((m) => m.s)) + Math.min(9, best * 1.3) - stray * 4, 0, 100)); }, 420); }
      };
      GAME.onDown = (k) => {
        if (!SPACE(k) || ended) return;
        kn.classList.remove('chop'); void kn.getBoundingClientRect(); kn.classList.add('chop');
        sfx.chop();
        const i = marks.findIndex((m) => m.s === null);
        if (i < 0) return;
        const dist = Math.abs(off() + marks[i].x - KX);
        if (dist > 26) { stray++; combo = 0; cc.textContent = ''; ccl.textContent = ''; fx(st, 'm'); return; }
        const g = dist <= 4 ? 'p' : dist <= 9 ? 'g' : dist <= 16 ? 'o' : 'm';
        resolve(i, { p: 100, g: 80, o: 52, m: 18 }[g], g);
        if (g !== 'm') puff(st, KX / 3, 58, 5, 'chip', 1.5);
      };
      loop((dt) => {
        travel += speed * dt;
        cv.setAttribute('transform', `translate(${f1(off())} 0)`);
        marks.forEach((m, i) => { if (m.s === null && off() + m.x < KX - 18) resolve(i, 0, 'm'); });
        mgTime(travel / total);
        if (travel > total + 40 && !ended) { ended = true; GAME.stop(); done(clamp(avg(marks.map((m) => m.s || 0)) - stray * 4, 0, 100)); return false; }
      });
    });
  },

  // ---------------------------------------------------------------- MEXER · girar o mouse em círculos no ritmo certo
  mexer(st, d) {
    return new Promise((done) => {
      const PX = 96, PY = 75;
      st.innerHTML = `<svg class="g" viewBox="0 0 300 150">
        <circle cx="${PX}" cy="${PY}" r="64" class="rim"/><circle cx="${PX}" cy="${PY}" r="55" class="soup"/>
        <g id="sw"><path d="M${PX + 40} ${PY}A40 40 0 0 1 ${PX} ${PY + 40}" class="swl"/><path d="M${PX - 26} ${PY}A26 26 0 0 1 ${PX} ${PY - 26}" class="swl"/>
          <path d="M${PX} ${PY - 46}A46 46 0 0 1 ${PX + 32} ${PY - 33}" class="swl f"/><circle cx="${PX + 20}" cy="${PY + 12}" r="3" class="bit"/><circle cx="${PX - 30}" cy="${PY + 22}" r="2.4" class="bit"/><circle cx="${PX - 8}" cy="${PY - 34}" r="2.8" class="bit"/></g>
        <g id="sp"><line x1="${PX}" y1="${PY - 44}" x2="${PX + 5}" y2="${PY - 68}" class="spn"/><ellipse cx="${PX}" cy="${PY - 33}" rx="8" ry="11" class="spnh"/></g>
        <rect x="182" y="16" width="18" height="118" rx="9" class="trk2"/><rect id="sb" x="182" width="18" rx="3" class="zone2"/>
        <rect id="sf" x="187" width="8" rx="5" class="fill2"/>
        <text x="208" y="70" class="big" id="mp">0%</text><text x="208" y="81" class="sub">${esc(t('pace'))}</text>
        <text x="208" y="100" class="sub hl" id="ms"></text>
      </svg>`;
      const sw = st.querySelector('#sw'), sp = st.querySelector('#sp'), sb = st.querySelector('#sb'), sf = st.querySelector('#sf'), mp = st.querySelector('#mp'), ms = st.querySelector('#ms');
      let acc = 0, wv = 0, lastH = null, px = null, py = null, bx = 0, by = 0, ang = 0, time = 0, inB = 0, kIdx = -1, wasIn = false;
      const dur = 6.5, half = clamp(12 / d, 7.5, 14), ph = rnd(0, 6);
      GAME.listen(document, 'mousemove', (e) => {
        if (px === null) { px = e.clientX; py = e.clientY; return; }
        bx += e.clientX - px; by += e.clientY - py; px = e.clientX; py = e.clientY;
        if (Math.hypot(bx, by) < 5) return;
        const h = Math.atan2(by, bx); bx = 0; by = 0;
        if (lastH !== null) { let dd = h - lastH; while (dd > Math.PI) dd -= 2 * Math.PI; while (dd < -Math.PI) dd += 2 * Math.PI; if (Math.abs(dd) < 2.2) acc += dd; }
        lastH = h;
      });
      const ORDER = ['ArrowUp', 'ArrowRight', 'ArrowDown', 'ArrowLeft'];
      GAME.onDown = (k) => {
        const i = ORDER.indexOf(arrow(k));
        if (i < 0) return;
        if (kIdx < 0 || i === (kIdx + 1) % 4) acc += Math.PI / 2; else if (i === (kIdx + 3) % 4) acc -= Math.PI / 2;
        kIdx = i;
      };
      loop((dt) => {
        time += dt;
        const inst = acc / Math.max(dt, 0.001); acc = 0;
        wv += (inst - wv) * (1 - Math.exp(-dt / 0.32));
        ang += wv * dt;
        const spd = clamp(Math.abs(wv) / (Math.PI * 4) * 100, 0, 100); // 1 volta/s = 50%
        const c = 50 + 9 * Math.sin(time * 0.6 + ph), lo = c - half, hi = c + half, isIn = spd >= lo && spd <= hi;
        if (isIn && time > 0.4) inB += dt;
        if (isIn && !wasIn) sfx.tick();
        wasIn = isIn;
        const Y = (v) => 132 - v / 100 * 114;
        sb.setAttribute('y', f1(Y(hi))); sb.setAttribute('height', f1(Y(lo) - Y(hi)));
        sb.classList.toggle('on', isIn);
        sf.setAttribute('y', f1(Y(spd))); sf.setAttribute('height', f1(Math.max(4, 132 - Y(spd) - 2)));
        sp.setAttribute('transform', `rotate(${f1(ang * 57.3)} ${PX} ${PY})`);
        sw.setAttribute('transform', `rotate(${f1(ang * 40)} ${PX} ${PY})`);
        mp.textContent = Math.round(inB / Math.max(0.3, time) * 100) + '%';
        ms.textContent = time < 0.5 ? '' : (spd < lo ? t('faster') : spd > hi ? t('slower') : t('steady'));
        if (spd > hi + 15 && Math.random() < dt * 4) puff(st, 32 + rnd(-10, 10), 50 + rnd(-20, 20), 1, 'drop', 1.2);
        mgTime(time / dur);
        if (time >= dur) { GAME.stop(); done(clamp(inB / (dur - 1) * 100, 0, 100)); return false; }
      });
    });
  },

  // ---------------------------------------------------------------- TEMPERAR · anel que fecha + tecla da vez (ritmo)
  temperar(st, d) {
    return new Promise((done) => {
      const KEYS = [['ArrowUp', '↑'], ['ArrowRight', '→'], ['ArrowDown', '↓'], ['ArrowLeft', '←']];
      const n = d > 1.15 ? 6 : 5, beat = clamp(1.05 / d, 0.7, 1.3), TR = 22, R0 = 66;
      const seq = Array.from({ length: n }, () => KEYS[Math.floor(Math.random() * 4)]);
      const CX = 150, CY = 66;
      st.innerHTML = `<svg class="g" viewBox="0 0 300 150">
        <circle cx="${CX}" cy="${CY}" r="${R0}" class="halo"/>
        <circle cx="${CX}" cy="${CY}" r="${TR}" class="tgt"/>
        <circle cx="${CX}" cy="${CY}" id="tr" class="ring"/>
        <text x="${CX}" y="${CY + 9}" class="key" id="tk"></text>
        <g transform="translate(46 70)" id="sh" class="shk"><path d="M-12 -6h24l2 30h-28z"/><path d="M-10 -6v-8a10 10 0 0 1 20 0v8"/><path d="M-3 -16h.01M3 -16h.01M0 -20h.01"/></g>
        <text x="254" y="58" class="sub c">${esc(t('next'))}</text><text x="254" y="82" class="key sm" id="tn"></text>
        <g id="td">${seq.map((_, i) => `<circle cx="${CX - (n - 1) * 8 + i * 16}" cy="140" r="4.5" class="dot0" id="td${i}"/>`).join('')}</g>
      </svg>`;
      const tr = st.querySelector('#tr'), tk = st.querySelector('#tk'), tn = st.querySelector('#tn'), sh = st.querySelector('#sh');
      const sc = []; let cur = 0, tb = 0, gap = 0.25, ended = false;
      const show = () => { tk.textContent = seq[cur] ? seq[cur][1] : ''; tn.textContent = seq[cur + 1] ? seq[cur + 1][1] : '—'; };
      const rr = () => R0 - (R0 - TR) * (tb / beat);
      const resolve = (g, s) => {
        sc.push(s);
        st.querySelector('#td' + cur).setAttribute('class', 'dot' + g);
        fx(st, g, g === 'm' && s < 0 ? t('wrongKey') : undefined);
        if (g !== 'm') { puff(st, 50, 44, 6, 'salt', 1.8); sh.classList.remove('tap'); void sh.getBoundingClientRect(); sh.classList.add('tap'); }
        cur++; tb = 0; gap = 0.28;
        tr.setAttribute('r', 0);
        if (cur >= n) { ended = true; tk.textContent = ''; setTimeout(() => { GAME.stop(); done(clamp(avg(sc.map((x) => Math.max(0, x))), 0, 100)); }, 380); }
        else show();
      };
      GAME.onDown = (k) => {
        if (ended || gap > 0) return;
        const a = arrow(k);
        if (!KEYS.find((x) => x[0] === a)) return;
        if (a !== seq[cur][0]) { resolve('m', -1); return; }
        const e = Math.abs(rr() - TR);
        const g = e <= 3 ? 'p' : e <= 7 ? 'g' : e <= 13 ? 'o' : 'm';
        resolve(g, { p: 100, g: 80, o: 50, m: 12 }[g]);
      };
      show();
      let time = 0;
      loop((dt) => {
        time += dt;
        if (ended) return;
        if (gap > 0) { gap -= dt; tr.setAttribute('r', 0); return; }
        tb += dt;
        const r = rr();
        tr.setAttribute('r', f1(Math.max(0, r)));
        tr.classList.toggle('hot', Math.abs(r - TR) <= 7);
        if (r < TR - 14) resolve('m', 0);
        mgTime((cur + tb / (beat * 1.3)) / n);
      });
    });
  },

  // ---------------------------------------------------------------- FORNO · três pães dourando em tempos diferentes
  forno(st, d) {
    return new Promise((done) => {
      const XS = [66, 150, 234], GOLD = 0.7, z0 = 0.62, z1 = 0.78;
      const peaks = shuffle([2.3, 3.8, 5.3]).map((p) => (p + rnd(-0.3, 0.3)) / Math.sqrt(d));
      const rolls = XS.map((x, i) => ({ x, dn: 0, rate: GOLD / peaks[i], out: false, s: 0 }));
      const bw = 58;
      st.innerHTML = `<svg class="g" viewBox="0 0 300 150">
        <rect x="8" y="6" width="284" height="104" rx="12" class="oven"/><rect x="16" y="14" width="268" height="88" rx="8" class="win"/>
        <path d="M24 22l10 5 10-5 10 5 10-5 10 5 10-5 10 5 10-5 10 5 10-5 10 5 10-5 10 5 10-5 10 5 10-5 10 5 10-5 10 5 10-5 10 5 10-5 10 5 10-5 10 5" class="coil" id="oc"/>
        <line x1="20" y1="90" x2="280" y2="90" class="rack"/>
        ${rolls.map((r, i) => `<g id="rl${i}" class="roll" data-i="${i}"><g class="rb"><path d="M${r.x - 30} 89Q${r.x - 31} 60 ${r.x} 60Q${r.x + 31} 60 ${r.x + 30} 89Z" class="bun" id="rf${i}"/>
            <path d="M${r.x - 14} 70q5 -5 10 0M${r.x - 2} 68q5 -5 10 0M${r.x + 10} 70q5 -5 10 0" class="score"/></g></g>
          <rect x="${r.x - bw / 2}" y="117" width="${bw}" height="7" rx="3.5" class="trk3"/>
          <rect x="${f1(r.x - bw / 2 + bw * z0)}" y="114" width="${f1(bw * (z1 - z0))}" height="13" rx="2" class="gz"/>
          <rect x="${r.x - bw / 2}" y="118" height="5" rx="2.5" class="fill3" id="rp${i}" width="0"/>
          <g id="rk${i}"><rect x="${r.x - 8}" y="131" width="16" height="15" rx="4" class="kcap"/><text x="${r.x}" y="142" class="kt">${i + 1}</text></g>
          <text x="${r.x}" y="143" class="sub c gl" id="rg${i}"></text>`).join('')}
      </svg>`;
      const oc = st.querySelector('#oc');
      let time = 0, left = 3, ended = false;
      const tone = (dn) => { const v = dn <= GOLD ? 236 - (236 - 150) * (dn / GOLD) : 150 - (150 - 34) * clamp((dn - GOLD) / (1 - GOLD), 0, 1); const c = Math.round(v); return `rgb(${c},${c - 2},${c - 6})`; };
      const pull = (i, auto) => {
        const r = rolls[i];
        if (r.out || ended) return;
        r.out = true; left--;
        const dist = Math.abs(r.dn - GOLD);
        r.s = auto ? 5 : (dist <= 0.03 ? 100 : clamp(100 - (dist - 0.03) * 330, 0, 100));
        const g = auto ? 'm' : grade(r.s);
        st.querySelector('#rl' + i).classList.add('out');
        st.querySelector('#rk' + i).style.display = 'none';
        const gl = st.querySelector('#rg' + i); gl.textContent = auto ? t('burnt2') : t('fx')[g]; gl.classList.add(g);
        fx(st, g, auto ? t('burnt2') : undefined);
        puff(st, r.x / 3, 50, auto ? 8 : 5, auto ? 'smoke' : 'steam', 1.6);
        if (left <= 0) { ended = true; setTimeout(() => { GAME.stop(); done(avg(rolls.map((x) => x.s))); }, 450); }
      };
      GAME.onDown = (k) => { const i = ['1', '2', '3'].indexOf(k); if (i >= 0) pull(i); };
      st.querySelectorAll('.roll').forEach((g) => GAME.listen(g, 'mousedown', () => pull(Number(g.dataset.i))));
      const maxT = Math.max(...peaks) / GOLD * 1.02;
      loop((dt) => {
        time += dt;
        oc.style.opacity = (0.55 + 0.35 * Math.sin(time * 6)).toFixed(2);
        rolls.forEach((r, i) => {
          if (r.out) return;
          r.dn += r.rate * dt;
          st.querySelector('#rf' + i).style.fill = tone(r.dn);
          st.querySelector('#rl' + i).querySelector('.rb').setAttribute('transform', `translate(${r.x} 89) scale(1 ${(0.62 + 0.38 * Math.min(1, r.dn / GOLD)).toFixed(3)}) translate(${-r.x} -89)`);
          st.querySelector('#rp' + i).setAttribute('width', f1(bw * clamp(r.dn, 0, 1)));
          st.querySelector('#rl' + i).classList.toggle('ready', r.dn >= z0 && r.dn <= z1);
          if (r.dn >= 1) pull(i, true);
          if (r.dn > 0.85 && Math.random() < dt * 5) puff(st, r.x / 3, 44, 1, 'smoke', 1);
        });
        mgTime(time / maxT);
        if (ended) return false;
      });
    });
  },

  // ---------------------------------------------------------------- AGITAR · coqueteleira no ritmo, sem derramar
  agitar(st, d) {
    return new Promise((done) => {
      st.innerHTML = `<svg class="g" viewBox="0 0 300 150">
        <g id="sk"><path d="M76 52h44l-6 82H82z" class="shkb"/><path d="M80 52v-8h36v8" class="shkb"/><path d="M88 44v-14q0-6 10-6t10 6v14" class="shkb"/>
          <g class="ice" id="ic"><rect x="88" y="104" width="10" height="10" rx="2"/><rect x="100" y="110" width="9" height="9" rx="2"/><rect x="92" y="92" width="8" height="8" rx="2"/></g>
          <path d="M80 70h36" class="shkl"/></g>
        <rect x="182" y="16" width="18" height="118" rx="9" class="trk2"/><rect x="182" y="16" width="18" height="10" rx="3" class="dng2"/>
        <rect id="ab" x="182" width="18" rx="3" class="zone2"/><rect id="af" x="187" width="8" rx="5" class="fill2"/>
        <text x="208" y="70" class="big" id="ap">0%</text><text x="208" y="81" class="sub">${esc(t('froth'))}</text>
        <text x="208" y="24" class="sub">${esc(t('spill'))}</text><text x="208" y="100" class="sub hl" id="as"></text>
      </svg>`;
      const sk = st.querySelector('#sk'), ic = st.querySelector('#ic'), ab = st.querySelector('#ab'), af = st.querySelector('#af'), ap = st.querySelector('#ap'), as = st.querySelector('#as');
      let fill = 0, last = null, up = true, time = 0, inB = 0, spills = 0, cool = 0, wasIn = false;
      const dur = 5.5, lo = 52 + (d - 1) * 6, hi = 80 - (d - 1) * 4;
      const Y = (v) => 132 - v / 100 * 114;
      ab.setAttribute('y', f1(Y(hi))); ab.setAttribute('height', f1(Y(lo) - Y(hi)));
      GAME.onDown = (k) => {
        const side = UP(k) ? 'U' : DOWN(k) ? 'D' : null;
        if (!side) return;
        if (side !== last) { fill += 6.6; up = !up; sfx.tick(); } else fill -= 3;
        last = side;
        sk.setAttribute('transform', `translate(0 ${up ? -4 : 5}) rotate(${up ? -9 : 9} 98 92)`);
        ic.setAttribute('transform', `translate(${rnd(-3, 3).toFixed(1)} ${up ? -6 : 4})`);
      };
      loop((dt) => {
        time += dt; cool -= dt;
        fill = clamp(fill - (9 + fill * 0.1) * d * dt, 0, 100);
        if (fill >= 94 && cool <= 0) { spills++; cool = 0.6; fill -= 24; fx(st, 'm', t('spill')); puff(st, 32, 22, 8, 'drop', 2); }
        const isIn = fill >= lo && fill <= hi;
        if (isIn) inB += dt;
        wasIn = isIn;
        ab.classList.toggle('on', isIn);
        af.setAttribute('y', f1(Y(fill))); af.setAttribute('height', f1(Math.max(4, 132 - Y(fill) - 2)));
        ap.textContent = Math.round(inB / Math.max(0.3, time) * 100) + '%';
        as.textContent = time < 0.6 ? '' : (fill < lo ? t('faster') : fill > hi ? t('slower') : t('steady'));
        mgTime(time / dur);
        if (time >= dur) { GAME.stop(); done(clamp(inB / (dur - 1.3) * 100 - spills * 12, 0, 100)); return false; }
      });
    });
  },

  // ---------------------------------------------------------------- SERVIR · dois copos, a espuma assenta depois de soltar
  servir(st, d) {
    return new Promise((done) => {
      const GT = 44, GB = 136, H = GB - GT, CX = 128;
      const glassPath = `M${CX - 34} ${GT}L${CX - 26} ${GB}Q${CX - 25} ${GB + 4} ${CX - 20} ${GB + 4}H${CX + 20}Q${CX + 25} ${GB + 4} ${CX + 26} ${GB}L${CX + 34} ${GT}`;
      st.innerHTML = `<svg class="g" viewBox="0 0 300 150">
        <defs><clipPath id="gclip"><path d="${glassPath}Z"/></clipPath></defs>
        <g clip-path="url(#gclip)"><rect x="${CX - 40}" width="80" class="liq" id="sl"/><rect x="${CX - 40}" width="80" class="foam" id="sfm"/>
          <g id="bub"><circle cx="${CX - 10}" r="1.6" class="bb"/><circle cx="${CX + 8}" r="1.2" class="bb"/><circle cx="${CX + 16}" r="1.8" class="bb"/></g></g>
        <path d="${glassPath}" class="glass"/>
        <g id="ln"><line x1="${CX - 44}" x2="${CX + 44}" class="lne"/><path class="lna" id="lnA"/></g>
        <line id="strm" class="strm" x1="${CX + 11}" x2="${CX + 11}" y1="34" y2="34"/>
        <g id="bt"><path d="M0 -4h14v8H0z" class="btl"/><path d="M14 -5q4 -6 10 -6h30q6 0 6 6v10q0 6-6 6H24q-6 0-10-6z" class="btl"/><path d="M30 -11v22" class="btlb"/></g>
        <text x="288" y="24" class="big r" id="gn"></text><text x="288" y="35" class="sub r" id="gp"></text>
      </svg>`;
      const sl = st.querySelector('#sl'), sfm = st.querySelector('#sfm'), ln = st.querySelector('#ln'), lnA = st.querySelector('#lnA'), strm = st.querySelector('#strm'), bt = st.querySelector('#bt'), gn = st.querySelector('#gn'), gp = st.querySelector('#gp'), bub = st.querySelector('#bub');
      const Y = (v) => GB - v / 100 * H;
      const glasses = [{ line: rnd(58, 74) }, { line: rnd(66, 82) }];
      const tol = clamp(2 / d, 1.2, 2.5);
      let gi = 0, liq = 0, foam = 0, hold = 0, pouring = false, phase = 'wait', settle = 0, time = 0, gtime = 0, tilt = 0;
      const sc = [];
      const setup = () => {
        const g = glasses[gi]; liq = 0; foam = 0; hold = 0; phase = 'wait'; gtime = 0; pouring = false;
        ln.setAttribute('transform', `translate(0 ${f1(Y(g.line))})`);
        ln.querySelector('line').setAttribute('y1', 0); ln.querySelector('line').setAttribute('y2', 0);
        lnA.setAttribute('d', `M${CX + 48} -5l-6 5 6 5`);
        ln.classList.remove('hit');
        gn.textContent = tf('glassN', { n: gi + 1, t: glasses.length }); gp.textContent = '';
      };
      const finishGlass = () => {
        const g = glasses[gi];
        let s;
        if (liq + foam >= 99.5) { s = 5; fx(st, 'm', t('overflow2')); puff(st, CX / 3, 20, 8, 'drop', 2); }
        else { const e = Math.abs(liq - g.line); s = e <= tol ? 100 : clamp(100 - (e - tol) * 7.5, 0, 100); fx(st, grade(s)); if (s >= 65) ln.classList.add('hit'); }
        sc.push(s); gp.textContent = Math.round(s) + ' ' + t('score');
        phase = 'next'; settle = 0.7;
      };
      GAME.onDown = (k) => { if (SPACE(k) && phase === 'wait') { phase = 'pour'; pouring = true; } };
      GAME.onUp = (k) => { if (SPACE(k) && phase === 'pour') { pouring = false; phase = 'settle'; settle = 0.9; } };
      setup();
      loop((dt) => {
        time += dt; gtime += dt;
        if (phase === 'pour') {
          hold += dt;
          const flow = (13 + 30 * Math.min(1, hold / 0.9)) * d;
          liq += flow * dt * 0.8; foam = Math.min(16, foam + flow * dt * 0.42);
          if (liq + foam >= 100) { pouring = false; phase = 'settle'; settle = 0.01; }
        } else if (phase === 'settle') {
          const dec = foam * Math.min(1, dt * 3.2); foam -= dec; liq += dec * 0.42; settle -= dt;
          if (settle <= 0) finishGlass();
        } else if (phase === 'next') {
          settle -= dt;
          if (settle <= 0) { gi++; if (gi >= glasses.length) { GAME.stop(); done(avg(sc)); return false; } setup(); }
        } else if (phase === 'wait' && gtime > 5) { phase = 'pour'; pouring = true; }
        tilt += ((pouring ? 1 : 0) - tilt) * Math.min(1, dt * 8);
        bt.setAttribute('transform', `translate(${CX + 12} 32) rotate(${f1(30 - tilt * 72)})`);
        const top = Y(liq + foam);
        strm.setAttribute('y1', '34'); strm.setAttribute('y2', f1(pouring ? top : 34));
        strm.style.opacity = pouring ? 1 : 0;
        sl.setAttribute('y', f1(Y(liq))); sl.setAttribute('height', f1(GB + 6 - Y(liq)));
        sfm.setAttribute('y', f1(top)); sfm.setAttribute('height', f1(Y(liq) - top + 0.5));
        bub.querySelectorAll('circle').forEach((c, i) => { const v = ((time * (14 + i * 5) + i * 23) % Math.max(1, liq)); c.setAttribute('cy', f1(GB - v / 100 * H)); c.style.opacity = liq > 6 ? 0.7 : 0; });
        mgTime((gi + Math.min(1, (liq + foam) / glasses[Math.min(gi, glasses.length - 1)].line)) / glasses.length);
      });
    });
  },

  // ---------------------------------------------------------------- MONTAR · arrastar as peças para o prato
  montar(st, d) {
    return new Promise((done) => {
      const PCX = 196, PCY = 75;
      const SH = {
        carne: (x, y) => `<ellipse cx="${x}" cy="${y}" rx="17" ry="11"/><path d="M${x - 9} ${y - 2}q9 -5 18 0" class="det"/>`,
        pao: (x, y) => `<rect x="${x - 14}" y="${y - 9}" width="28" height="18" rx="6"/><path d="M${x - 8} ${y - 3}h16" class="det"/>`,
        folha: (x, y) => `<path d="M${x - 14} ${y + 6}C${x - 12} ${y - 10} ${x + 6} ${y - 12} ${x + 14} ${y - 8}C${x + 10} ${y + 6} ${x - 4} ${y + 10} ${x - 14} ${y + 6}Z"/><path d="M${x - 12} ${y + 5}L${x + 10} ${y - 6}" class="det"/>`,
        molho: (x, y) => `<circle cx="${x}" cy="${y}" r="9"/><circle cx="${x - 3}" cy="${y - 3}" r="2.4" class="det2"/>`,
      };
      const kinds = shuffle(Object.keys(SH)).slice(0, d > 1.15 ? 4 : 3);
      const slots = shuffle([[-24, -16], [22, -18], [-18, 20], [24, 18]]);
      const tg = kinds.map((k, i) => ({ k, x: PCX + slots[i][0] + rnd(-3, 3), y: PCY + slots[i][1] + rnd(-3, 3), done: false, s: 0 }));
      const home = kinds.map((_, i) => [46, 24 + i * (kinds.length > 3 ? 34 : 42) + (kinds.length > 3 ? 0 : 8)]);
      st.innerHTML = `<svg class="g" viewBox="0 0 300 150">
        <rect x="10" y="8" width="72" height="134" rx="10" class="tray"/>
        <circle cx="${PCX}" cy="${PCY}" r="66" class="plate"/><circle cx="${PCX}" cy="${PCY}" r="52" class="plate2"/>
        ${tg.map((g, i) => `<g class="tgo ${g.k}" id="tg${i}">${SH[g.k](g.x, g.y)}</g>`).join('')}
        ${tg.map((g, i) => `<g class="pc ${g.k}" id="pc${i}" data-i="${i}">${SH[g.k](0, 0)}</g>`).join('')}
        <text x="290" y="146" class="sub r" id="mt"></text>
      </svg>`;
      const svg = st.querySelector('svg');
      const pcs = tg.map((_, i) => st.querySelector('#pc' + i));
      const put = (i, x, y) => pcs[i].setAttribute('transform', `translate(${f1(x)} ${f1(y)})`);
      pcs.forEach((_, i) => put(i, home[i][0], home[i][1]));
      const lim = clamp(9.5 / d, 6, 11);
      let drag = null, time = 0, ended = false, left = tg.length;
      const finish = () => {
        if (ended) return; ended = true;
        setTimeout(() => { GAME.stop(); done(clamp(avg(tg.map((g) => g.s)) + (left <= 0 ? Math.max(0, (lim - time) / lim) * 8 : 0), 0, 100)); }, 420);
      };
      pcs.forEach((p, i) => GAME.listen(p, 'mousedown', (e) => {
        if (ended || tg[i].done) return;
        const q = svgPt(svg, e); drag = { i, ox: q.x, oy: q.y }; p.classList.add('drag'); svg.appendChild(p); sfx.pop();
      }));
      GAME.listen(document, 'mousemove', (e) => {
        if (!drag) return;
        const q = svgPt(svg, e); put(drag.i, q.x, q.y);
        const g = tg[drag.i]; st.querySelector('#tg' + drag.i).classList.toggle('near', Math.hypot(q.x - g.x, q.y - g.y) <= 26);
      });
      GAME.listen(document, 'mouseup', (e) => {
        if (!drag) return;
        const i = drag.i, g = tg[i], q = svgPt(svg, e), dist = Math.hypot(q.x - g.x, q.y - g.y);
        pcs[i].classList.remove('drag'); drag = null;
        const tgo = st.querySelector('#tg' + i); tgo.classList.remove('near');
        if (dist <= 26) {
          g.done = true; left--;
          g.s = dist <= 3 ? 100 : clamp(100 - (dist - 3) * 3.2, 25, 100);
          put(i, q.x, q.y); pcs[i].classList.add('set'); tgo.classList.add('ok');
          fx(st, grade(g.s)); puff(st, q.x / 3, q.y / 1.5, 5, 'chip', 1.3);
          if (left <= 0) finish();
        } else { put(i, home[i][0], home[i][1]); fx(st, 'm'); }
      });
      loop((dt) => {
        time += dt;
        mgTime(time / lim);
        st.querySelector('#mt').textContent = Math.max(0, lim - time).toFixed(1) + 's';
        if (time >= lim) { if (drag) { pcs[drag.i].classList.remove('drag'); put(drag.i, home[drag.i][0], home[drag.i][1]); drag = null; } finish(); return false; }
        if (ended) return false;
      });
    });
  },
};

// dificuldade: multiplicador da casa/estabelecimento × nível da receita, aliviado pelo nível do cozinheiro
function mgDiff(tm, r) {
  const lv = Number((r && r.level) || 1), chef = Number(((S.d && S.d.chef) || {}).level || 1);
  return clamp((Number(tm) || 1) * (1 + (lv - 1) * 0.05) * (1 - clamp((chef - lv) * 0.03, 0, 0.15)), 0.8, 1.6);
}

// Garden: etapa automática (sem minijogo): barra enchendo no cartãozinho, com a animação rodando no boneco
function autoStep(st, step, secs, live) {
  return new Promise((res) => {
    const sub = (t('st') || {})[step] || step;
    st.innerHTML = `<div class="mgauto"><svg viewBox="0 0 24 24">${MGI[step] || IC.pot}</svg><small>${esc(sub)}…</small><div class="bar"><i id="mgA"></i></div></div>`;
    const t0 = performance.now(), ms = Math.max(1000, secs * 1000);
    const tick = () => {
      if (!live()) return res(null);
      const f = Math.min(1, (performance.now() - t0) / ms);
      const el = document.getElementById('mgA'); if (el) el.style.width = (f * 100) + '%';
      if (f >= 1) return res(100);
      requestAnimationFrame(tick);
    };
    requestAnimationFrame(tick);
  });
}

// Garden: sem minijogo — uma barra de progresso só, no canto da tela, enquanto o boneco faz as etapas
async function renderCook() {
  const ck = K.cook;
  if (!ck || ck.running) return;
  ck.running = true;
  panel().hidden = true;
  const live = () => K.mode === 'cook' && S.view === 'kitchen' && K.cook === ck;
  const r = ck.recipe || {};
  const ms = Math.max(1500, ck.secs * 1000), steps = ck.steps || [], t0 = performance.now();
  // as etapas (animações) continuam pelo tempo; a barra é a padrão da Garden-UI
  let cur = -1, run = true;
  const stepTick = () => {
    if (!run) return;
    const f = Math.min(1, (performance.now() - t0) / ms);
    const i = Math.min(steps.length - 1, Math.floor(f * steps.length));
    if (i !== cur && steps[i]) { cur = i; post('cookStep', { step: steps[i] }); }
    if (f < 1) setTimeout(stepTick, 150);
  };
  stepTick();
  const ok = await gardenWork(r.label || t('cooking'), ms, false);
  run = false;
  if (!ok) { if (live()) { K.mode = 'book'; K.cook = null; close(); } return; }
  if (!live()) return;
  const out = await post('cookFinish', {});
  if (out && out.chef) S.d.chef = out.chef;
  K.mode = 'book'; K.cook = null;
  close();
  if (out && out.amount) { sfx.done(); doneCard(out, r); }
}

// aviso pequeno no canto da tela quando termina (some sozinho)
let doneTimer = null;
function doneCard(o, r) {
  const w = mgWidget();
  const n = o.stars || 0;
  w.className = 'mgw br ck done';
  w.hidden = false;
  w.innerHTML = `<div class="ck-row"><img src="${esc(img(o.image || r.image))}" alt=""><div class="ck-tt"><b>${o.amount}x ${esc(o.label || r.label || '')}</b>
    <small><span class="ck-st">${'★'.repeat(n)}${'☆'.repeat(3 - n)}</span>${o.xp ? ` · +${o.xp} ${esc(t('xp'))}` : ''}</small></div></div>
    ${o.levelUp ? `<div class="ck-lv">${esc(t('lvup'))} · ${esc((o.chef && o.chef.title) || '')}</div>` : ''}`;
  clearTimeout(doneTimer);
  doneTimer = setTimeout(() => { if (!S.view) mgHide(); else { w.hidden = true; w.innerHTML = ''; } }, 5000);
}

// ============================================================================
//  FORNECEDOR
// ============================================================================
const SH = { cat: null, cart: {} };
function shop() {
  const p = panel();
  const d = S.d;
  p.className = 'panel v-shop';
  p.hidden = false;
  const cats = d.cats || [];
  if (!SH.cat) SH.cat = (cats[0] || {}).id;
  const items = (d.items || []).filter((i) => i.cat === SH.cat);
  const all = d.items || [];
  let total = 0, n = 0;
  Object.entries(SH.cart).forEach(([it, q]) => { const x = all.find((i) => i.item === it); if (x) { total += x.price * q; n += q; } });
  p.innerHTML = head(d.name || t('shop'), t('shopSub'), 'store', `${d.discount ? `<span class="chip" style="background:rgba(125, 130, 139, .16);color:var(--warm2)">${esc(t('discount'))} <b>-${Math.round(d.discount * 100)}%</b></span>` : ''}<span class="chip cash">${esc(t('cash'))} <b>${fmt(d.cash)}</b> ${esc(d.money || '')}</span>`) +
    `<div class="tabs">${cats.map((c) => `<button class="tab ${SH.cat === c.id ? 'on' : ''}" data-c="${esc(c.id)}">${esc(c.label)}</button>`).join('')}</div>
    <div class="cols"><div class="col"><div class="shopgrid">${items.map((i) => {
      const q = SH.cart[i.item] || 0;
      return `<div class="si ${q ? 'inCart' : ''}"><div class="top"><img src="${esc(img(i.image))}" alt=""><b>${esc(i.label)}</b></div><div class="row sp"><span class="pr">${fmt(i.price)}${i.base !== i.price ? `<s>${fmt(i.base)}</s>` : ''}</span>
        <div class="qty"><button data-m="${esc(i.item)}">−</button><b>${q}</b><button data-p="${esc(i.item)}">+</button></div></div></div>`;
    }).join('')}</div></div>
    <div class="col"><div class="card"><h3>${ic('bag')} ${esc(t('cart'))}</h3><div class="list">${Object.entries(SH.cart).map(([it, q]) => { const x = all.find((i) => i.item === it) || {}; return `<div class="li" style="cursor:default"><span class="ico"><img src="${esc(img(x.image))}" alt=""></span><span class="nm"><b>${q}x ${esc(x.label || it)}</b><small>${fmt((x.price || 0) * q)}</small></span></div>`; }).join('') || `<div class="hint2">—</div>`}</div>
      <div class="bill"><div class="tot"><span>${esc(t('total'))}</span><span>${fmt(total)} ${esc(d.money || '')}</span></div></div>
      <div class="actions"><button class="btn cy" id="buy" ${n ? '' : 'disabled'} style="flex:1">${ic('bag')} ${esc(t('buy'))}</button><button class="btn gh" id="clr">${esc(t('clear'))}</button></div></div></div></div>`;
  bindHead(p);
  p.querySelectorAll('[data-c]').forEach((b) => b.onclick = () => { SH.cat = b.dataset.c; shop(); });
  p.querySelectorAll('[data-p]').forEach((b) => b.onclick = () => { SH.cart[b.dataset.p] = Math.min(d.max || 50, (SH.cart[b.dataset.p] || 0) + 1); shop(); });
  p.querySelectorAll('[data-m]').forEach((b) => b.onclick = () => { const k = b.dataset.m; SH.cart[k] = Math.max(0, (SH.cart[k] || 0) - 1); if (!SH.cart[k]) delete SH.cart[k]; shop(); });
  $('clr').onclick = () => { SH.cart = {}; shop(); };
  $('buy').onclick = async () => { const r = await post('buy', { cart: SH.cart }); if (r && r.items) { if (r.bought) SH.cart = {}; S.d = Object.assign(S.d, r); shop(); } };
}

// ============================================================================
//  EQUIPE
// ============================================================================
function staff() {
  const p = panel();
  const d = S.d;
  p.className = 'panel mid v-staff';
  p.hidden = false;
  p.innerHTML = head(t('staff') + ' · ' + (d.name || ''), t('staffSub'), 'user', `<span class="chip">${esc(t('owner'))} <b>${esc(d.owner || '—')}</b></span>`) +
    `<div class="cols"><div class="col"><h3>${ic('user')} ${esc(t('staff'))}</h3><div class="list">${(d.staff || []).map((s) => `<div class="li" style="cursor:default"><span class="ico">${ic('user')}</span><span class="nm"><b>${esc(s.name)}</b><small>${esc(s.cid)}</small></span><button class="btn gh red sm" data-rm="${esc(s.cid)}">${esc(t('fire'))}</button></div>`).join('') || `<div class="empty">${esc(t('noStaff'))}</div>`}</div></div>
    <div class="col"><h3>${ic('pin')} ${esc(t('nearby'))}</h3><div class="list">${(d.near || []).map((s) => `<div class="li" style="cursor:default"><span class="ico">${ic('user')}</span><span class="nm"><b>${esc(s.name)}</b><small>#${s.id}</small></span><button class="btn cy sm" data-add="${s.id}">${esc(t('hire'))}</button></div>`).join('') || `<div class="empty">${esc(t('noNear'))}</div>`}</div></div></div>`;
  bindHead(p);
  p.querySelectorAll('[data-rm]').forEach((b) => b.onclick = async () => { const r = await post('staffRemove', { cid: b.dataset.rm }); if (r && r.staff) { S.d = r; staff(); } });
  p.querySelectorAll('[data-add]').forEach((b) => b.onclick = async () => { const r = await post('staffAdd', { target: Number(b.dataset.add) }); if (r && r.staff) { S.d = r; staff(); } });
}

// ============================================================================
//  v1.1 · textos novos
// ============================================================================
Object.assign(T.pt, {
  manage: 'Meu estabelecimento', manageSub: 'Cardápio, caixa de venda e equipe', tabMenu: 'Cardápio', tabReg: 'Caixa', tabStaff: 'Equipe',
  menuItems: 'Pratos no cardápio', addDish: 'Adicionar ao cardápio', available: 'Disponível', missingDish: 'Em falta', note: 'Recado no cardápio (opcional)',
  saveMenu: 'Salvar cardápio', points: 'Onde o cardápio fica', placed: 'Colocado', notPlaced: 'Não colocado', place: 'Colocar', move: 'Mudar de lugar', remove: 'Tirar',
  pointsHint: 'Coloque o cardápio do lado de fora e/ou no balcão. Quem chegar perto segura ALT para ver.', noDishes: 'Nenhuma receita liberada para este lugar.',
  regTitle: 'Caixa de venda', regHint: 'Deixe comidas prontas à venda quando ninguém estiver no balcão. Quem chegar segura ALT e compra.', regPos: 'Posição do caixa',
  regBlip: 'Mostrar no mapa', regLots: 'À venda no caixa', regEmpty: 'Nada à venda no caixa.', yourDishes: 'Suas comidas e bebidas prontas', noDishInv: 'Você não tem comida pronta no inventário.',
  priceEach: 'Preço cada', put: 'Pôr no caixa', take: 'Tirar', balanceReg: 'Dinheiro no caixa', collect: 'Retirar', onlyOwner: 'Só o dono retira o dinheiro.',
  menuPriceTip: 'Preço do cardápio: {p}', lots: '{a}/{b} lotes',
  menuOf: 'Cardápio', atCounter: '{n} no caixa', counterBuy: 'Tem caixa de venda aqui: chegue perto e segure ALT para comprar.', comida: 'Comidas', bebida: 'Bebidas', sobremesa: 'Sobremesas',
  buyNow: 'Comprar', regShop: 'Balcão', recipesPlace: 'Receitas deste estabelecimento', recipesHint: 'Marcadas = só este lugar (e outros que também marcarem) pode fazer. Nenhuma marcada = faz todas as que não são exclusivas de outro lugar.',
  all2: 'Marcar todas', none2: 'Desmarcar',
});
Object.assign(T.en, {
  manage: 'My establishment', manageSub: 'Menu, sales counter and staff', tabMenu: 'Menu', tabReg: 'Counter', tabStaff: 'Staff',
  menuItems: 'Dishes on the menu', addDish: 'Add to menu', available: 'Available', missingDish: 'Out', note: 'Note on the menu (optional)',
  saveMenu: 'Save menu', points: 'Where the menu is', placed: 'Placed', notPlaced: 'Not placed', place: 'Place', move: 'Move', remove: 'Remove',
  pointsHint: 'Put the menu outside and/or on the counter. Anyone nearby holds ALT to read it.', noDishes: 'No recipes enabled for this place.',
  regTitle: 'Sales counter', regHint: 'Leave ready food for sale when nobody is at the counter. Customers hold ALT and buy.', regPos: 'Counter position',
  regBlip: 'Show on map', regLots: 'For sale on the counter', regEmpty: 'Nothing for sale.', yourDishes: 'Your ready food and drinks', noDishInv: 'You have no ready food in your inventory.',
  priceEach: 'Price each', put: 'Put on counter', take: 'Take', balanceReg: 'Money in the register', collect: 'Collect', onlyOwner: 'Only the owner collects the money.',
  menuPriceTip: 'Menu price: {p}', lots: '{a}/{b} lots',
  menuOf: 'Menu', atCounter: '{n} on the counter', counterBuy: 'There is a sales counter here: go near it and hold ALT to buy.', comida: 'Food', bebida: 'Drinks', sobremesa: 'Desserts',
  buyNow: 'Buy', regShop: 'Counter', recipesPlace: 'Recipes of this establishment', recipesHint: 'Checked = only this place (and others that check it) can make it. None checked = makes every recipe not exclusive to another place.',
  all2: 'Check all', none2: 'Uncheck',
});

// ============================================================================
//  GESTÃO (/equipe): cardápio · caixa · equipe
// ============================================================================
const MGS = { tab: 'cardapio', addSel: '', sel: null, amount: 1, price: '' };
const mgPost = (ev, data) => post('mg', { ev, data }).then((r) => (r ? r.r : null));
function manage() {
  const p = panel(), d = S.d;
  if (MGS.tab === 'equipe' && !d.isOwner) MGS.tab = 'cardapio';
  p.className = 'panel v-manage v-m-' + MGS.tab; p.hidden = false;
  const tabs = [['cardapio', 'book', t('tabMenu')], ['caixa', 'bag', t('tabReg')]];
  if (d.isOwner) tabs.push(['equipe', 'user', t('tabStaff')]);
  p.innerHTML = head(d.name || t('manage'), t('manageSub'), 'store') +
    `<div class="tabs">${tabs.map(([id, i, l]) => `<button class="tab ${MGS.tab === id ? 'on' : ''}" data-tab="${id}">${ic(i)}${esc(l)}</button>`).join('')}</div><div class="cols" id="mc"></div>`;
  bindHead(p);
  p.querySelectorAll('[data-tab]').forEach((b) => b.onclick = () => { MGS.tab = b.dataset.tab; manage(); });
  ({ cardapio: mgMenu, caixa: mgReg, equipe: mgStaff })[MGS.tab]($('mc'));
}
async function mgDo(ev, data) { const r = await mgPost(ev, data); if (r && r.place) { const tab = MGS.tab; S.d = r; MGS.tab = tab; } manage(); }

function mgMenu(box) {
  const d = S.d;
  box.style.gridTemplateColumns = '';
  const items = d.menu.items;
  const inMenu = new Set(items.map((i) => i.recipe));
  const rest = (d.recipes || []).filter((r) => !inMenu.has(r.id));
  box.innerHTML = `<div class="col"><div class="card"><h3>${ic('book')} ${esc(t('menuItems'))}</h3>
      ${items.map((it, i) => `<div class="mrow"><img src="${esc(img(it.image))}" alt=""><b>${esc(it.label)}</b>
        <input class="inp" type="number" min="0" step="0.01" data-mp="${i}" value="${esc(it.price)}">
        <label class="check"><input type="checkbox" data-mo="${i}" ${it.on ? 'checked' : ''}><i></i><span>${esc(t('available'))}</span></label>
        <button class="hb" data-mx="${i}">${ic('x')}</button></div>`).join('') || `<div class="hint2">—</div>`}
      <div class="row" style="gap:.5rem"><select class="inp" id="addDish" style="flex:1"><option value="">${esc(t('addDish'))}...</option>${rest.map((r) => `<option value="${esc(r.id)}">${esc(r.label)} · ${esc(t(r.cat))}</option>`).join('')}</select></div>
      ${(d.recipes || []).length ? '' : `<div class="hint2">${esc(t('noDishes'))}</div>`}
      <label class="f"><span>${esc(t('note'))}</span><input class="inp" id="mnote" maxlength="200" value="${esc(d.menu.note || '')}" spellcheck="false"></label>
      <button class="btn cy" id="msave">${ic('save')} ${esc(t('saveMenu'))}</button></div></div>
    <div class="col"><div class="card"><h3>${ic('pin')} ${esc(t('points'))}</h3><div class="hint2">${esc(t('pointsHint'))}</div>
      ${(d.slots || []).map((s) => `<div class="li ptli" style="cursor:default"><span class="ico">${ic('book')}</span><span class="nm"><b>${esc(s.label)}</b><small class="${s.placed ? 'okc' : ''}">${esc(s.placed ? t('placed') + (s.prop ? ' · ' + s.prop : '') : t('notPlaced'))}</small></span>
        <button class="btn cy sm" data-pp="${esc(s.id)}">${ic('aim')} ${esc(s.placed ? t('move') : t('place'))}</button>${s.placed ? `<button class="btn gh red sm" data-pr="${esc(s.id)}">${esc(t('remove'))}</button>` : ''}</div>`).join('')}</div></div>`;
  box.querySelectorAll('[data-mp]').forEach((el) => el.oninput = () => { items[Number(el.dataset.mp)].price = Number(el.value) || 0; });
  box.querySelectorAll('[data-mo]').forEach((el) => el.onchange = () => { items[Number(el.dataset.mo)].on = el.checked; });
  box.querySelectorAll('[data-mx]').forEach((b) => b.onclick = () => { items.splice(Number(b.dataset.mx), 1); manage(); });
  $('mnote').oninput = (e) => { d.menu.note = e.target.value; };
  $('addDish').onchange = (e) => {
    const r = (d.recipes || []).find((x) => x.id === e.target.value);
    if (r && items.length < (d.maxItems || 40)) items.push({ recipe: r.id, label: r.label, image: r.image, cat: r.cat, price: 0.5, on: true });
    manage();
  };
  $('msave').onclick = () => mgDo('menuSave', { items: items.map((i) => ({ recipe: i.recipe, price: i.price, on: i.on })), note: d.menu.note });
  box.querySelectorAll('[data-pp]').forEach((b) => b.onclick = () => { const s = d.slots.find((x) => x.id === b.dataset.pp); post('pointPlace', { kind: 'board', slot: s.id, prop: s.prop }); });
  box.querySelectorAll('[data-pr]').forEach((b) => b.onclick = () => mgDo('pointRemove', { kind: 'board', slot: b.dataset.pr }));
}

function mgReg(box) {
  const d = S.d, rg = d.register;
  box.style.gridTemplateColumns = '';
  const sel = (d.inv || []).find((i) => i.slot === MGS.sel);
  box.innerHTML = `<div class="col"><div class="card"><h3>${ic('bag')} ${esc(t('yourDishes'))}</h3><div class="list">${(d.inv || []).map((i) => `<button class="li ${MGS.sel === i.slot ? 'on' : ''}" data-slot="${i.slot}"><span class="ico"><img src="${esc(img(i.image))}" alt=""></span><span class="nm"><b>${esc(i.label)}</b><small>x${i.amount}${i.menuPrice != null ? ' · ' + esc(tf('menuPriceTip', { p: fmt(i.menuPrice) })) : ''}</small></span></button>`).join('') || `<div class="hint2">${esc(t('noDishInv'))}</div>`}</div>
      ${sel ? `<div class="card" style="background:var(--tile)"><b>${esc(sel.label)}</b>
        <div class="f"><span>${esc(t('amount') || 'Quantidade')}</span><div class="qty"><button id="ra">−</button><b id="rv">${MGS.amount}</b><button id="rp">+</button><button class="btn gh sm" id="rmax">MAX</button></div></div>
        <label class="f"><span>${esc(t('priceEach'))} (${esc(d.money)})</span><input class="inp" type="number" min="0" step="0.01" id="rpr" value="${esc(MGS.price)}"></label>
        <button class="btn cy" id="rput" ${rg.lots.length >= rg.maxLots ? 'disabled' : ''}>${ic('plus')} ${esc(t('put'))}</button></div>` : ''}</div></div>
    <div class="col"><div class="card"><h3>${ic('store')} ${esc(t('regLots'))} <span class="chip" style="margin-left:auto">${esc(tf('lots', { a: rg.lots.length, b: rg.maxLots }))}</span></h3><div class="list">${rg.lots.map((l) => `<div class="li" style="cursor:default"><span class="ico"><img src="${esc(img(l.image))}" alt=""></span><span class="nm"><b>${l.amount}x ${esc(l.label)}</b><small>${fmt(l.price)} ${esc(d.money)}</small></span><button class="btn gh sm" data-take="${l.id}">${esc(t('take'))}</button></div>`).join('') || `<div class="hint2">${esc(t('regEmpty'))}</div>`}</div></div></div>
    <div class="col"><div class="card"><h3>${ic('star')} ${esc(t('balanceReg'))}</h3><div class="bigmoney">${fmt(rg.balance)} <small>${esc(d.money)}</small></div>
        ${d.canCollect ? `<button class="btn cy" id="rcol" ${rg.balance > 0 ? '' : 'disabled'}>${esc(t('collect'))}</button>` : `<div class="hint2">${esc(t('onlyOwner'))}</div>`}</div>
      <div class="card"><h3>${ic('pin')} ${esc(t('regPos'))}</h3><div class="hint2">${esc(t('regHint'))}</div>
        <div class="hint2 ${rg.placed ? 'okc' : ''}">${esc(rg.placed ? t('placed') + (rg.prop ? ' · ' + rg.prop : '') : t('notPlaced'))}</div>
        <div class="actions"><button class="btn cy sm" id="rpl">${ic('aim')} ${esc(rg.placed ? t('move') : t('place'))}</button>${rg.placed ? `<button class="btn gh red sm" id="rrm">${esc(t('remove'))}</button>` : ''}</div>
        <label class="check"><input type="checkbox" id="rblip" ${rg.blip ? 'checked' : ''}><i></i><span>${esc(t('regBlip'))}</span></label></div></div>`;
  box.querySelectorAll('[data-slot]').forEach((b) => b.onclick = () => {
    MGS.sel = Number(b.dataset.slot);
    const it = d.inv.find((i) => i.slot === MGS.sel);
    MGS.amount = it ? it.amount : 1;
    MGS.price = it && it.menuPrice != null ? fmt(it.menuPrice) : '';
    manage();
  });
  if (sel) {
    const upd = () => { $('rv').textContent = MGS.amount; };
    $('ra').onclick = () => { MGS.amount = clamp(MGS.amount - 1, 1, sel.amount); upd(); };
    $('rp').onclick = () => { MGS.amount = clamp(MGS.amount + 1, 1, sel.amount); upd(); };
    $('rmax').onclick = () => { MGS.amount = sel.amount; upd(); };
    $('rpr').oninput = (e) => { MGS.price = e.target.value; };
    $('rput').onclick = () => { MGS.sel = null; mgDo('regStock', { slot: sel.slot, amount: MGS.amount, price: Number(MGS.price) || 0 }); };
  }
  box.querySelectorAll('[data-take]').forEach((b) => b.onclick = () => mgDo('regTake', { lot: Number(b.dataset.take) }));
  if ($('rcol')) $('rcol').onclick = () => mgDo('regCollect', {});
  $('rpl').onclick = () => post('pointPlace', { kind: 'register', prop: rg.prop });
  if ($('rrm')) $('rrm').onclick = () => mgDo('pointRemove', { kind: 'register' });
  $('rblip').onchange = (e) => mgDo('regBlip', { on: e.target.checked });
}

function mgStaff(box) {
  const d = S.d;
  box.style.gridTemplateColumns = '';
  box.innerHTML = `<div class="col"><h3>${ic('user')} ${esc(t('staff'))} <span class="chip" style="margin-left:auto">${esc(t('owner'))} <b>${esc(d.owner || '—')}</b></span></h3><div class="list">${(d.staff || []).map((s) => `<div class="li" style="cursor:default"><span class="ico">${ic('user')}</span><span class="nm"><b>${esc(s.name)}</b><small>${esc(s.cid)}</small></span><button class="btn gh red sm" data-rm="${esc(s.cid)}">${esc(t('fire'))}</button></div>`).join('') || `<div class="empty">${esc(t('noStaff'))}</div>`}</div></div>
    <div class="col"><h3>${ic('pin')} ${esc(t('nearby'))}</h3><div class="list">${(d.near || []).map((s) => `<div class="li" style="cursor:default"><span class="ico">${ic('user')}</span><span class="nm"><b>${esc(s.name)}</b><small>#${s.id}</small></span><button class="btn cy sm" data-add="${s.id}">${esc(t('hire'))}</button></div>`).join('') || `<div class="empty">${esc(t('noNear'))}</div>`}</div></div>`;
  const apply = (r) => { if (r && r.staff) { d.staff = r.staff; d.near = r.near; } manage(); };
  box.querySelectorAll('[data-rm]').forEach((b) => b.onclick = async () => apply(await post('staffRemove', { cid: b.dataset.rm })));
  box.querySelectorAll('[data-add]').forEach((b) => b.onclick = async () => apply(await post('staffAdd', { target: Number(b.dataset.add) })));
}

// ============================================================================
//  CARDÁPIO (placa) e BALCÃO (caixa de venda)
// ============================================================================
// cardápio vintage: livrinho que abre a capa sozinho e mostra a página; ao fechar, fecha a capa e some
const ORN = '<svg viewBox="0 0 120 24" class="orn"><path d="M2 12h40M78 12h40"/><path d="M42 12c6-8 12-8 18 0 6 8 12 8 18 0"/><path d="M42 12c6 8 12 8 18 0 6-8 12-8 18 0"/><circle cx="60" cy="12" r="2.2"/><circle cx="36" cy="12" r="1.3"/><circle cx="84" cy="12" r="1.3"/></svg>';
const CORNER = '<svg viewBox="0 0 60 60" class="cn"><path d="M4 56V20C4 10 10 4 20 4h36"/><path d="M10 56V24c0-8 6-14 14-14h32"/><path d="M18 18c6 0 9 3 9 9-6 0-9-3-9-9Z"/><circle cx="30" cy="30" r="1.6"/></svg>';
let MB_T = null;
function menuView() {
  const p = panel(), d = S.d;
  p.className = 'panel menuv2'; p.hidden = false;
  const groups = ['comida', 'bebida', 'sobremesa'].map((c) => [c, (d.items || []).filter((i) => i.cat === c)]).filter((g) => g[1].length);
  const money = d.money && d.money !== 'Euros' ? d.money : '$';
  const page = groups.map(([c, list]) => `<section class="mg"><h4>${esc(t(c))}</h4>${list.map((i) => `<div class="mi ${i.on ? '' : 'off'}">
        <div class="mi-l"><b>${esc(i.label)}</b>${i.desc ? `<small>${esc(i.desc)}</small>` : ''}</div>
        <span class="dots"></span><span class="pr">${i.on ? `${esc(money)} ${fmt(i.price)}` : esc(t('missingDish'))}</span></div>`).join('')}</section>`).join('')
    || `<div class="mempty">${esc(t('menu_none') || '—')}</div>`;
  p.innerHTML = `<div class="mbook" id="mbook">
      <button class="mb-x" data-a="mclose" title="${esc(t('close') || 'Fechar')}">${ic('x')}</button>
      <button class="mb-lang" data-a="lang">${S.lang.toUpperCase()}</button>
      <div class="mb-spread">
        <div class="mb-right paperbg"><div class="frame">${CORNER}${CORNER}${CORNER}${CORNER}<div class="mb-scroll">${page}</div></div></div>
        <div class="mb-cover"><div class="cv-front"><div class="cv-frame">${CORNER}${CORNER}${CORNER}${CORNER}
            <small>${esc(t('menuOf'))}</small>${ORN}<h1>${esc(d.name || '')}</h1>${ORN}<em>${esc(d.kind || '')}</em></div></div>
          <div class="cv-back paperbg"><div class="frame">${CORNER}${CORNER}${CORNER}${CORNER}
          <div class="ic-in"><small>${esc(d.kind || '')}</small>${ORN}<h2>${esc(d.name || '')}</h2><div class="rule"></div><h3>${esc(t('menuOf'))}</h3>${ORN}
          ${d.note ? `<p class="note">${esc(d.note)}</p>` : ''}<em class="since">Saint Denis · 1888</em></div></div></div></div>
      </div>
    </div>`;
  p.querySelectorAll('[data-a="lang"]').forEach((b) => b.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); $('mbook') && $('mbook').classList.add('open', 'instant'); });
  p.querySelectorAll('[data-a="mclose"]').forEach((b) => b.onclick = menuClose);
  clearTimeout(MB_T);
  MB_T = setTimeout(() => { const b = $('mbook'); if (b) b.classList.add('open'); }, 650);
}
function menuClose() {
  const b = $('mbook');
  if (!b || b.classList.contains('closing')) { close(); return; }
  clearTimeout(MB_T);
  b.classList.remove('instant'); b.classList.remove('open'); b.classList.add('closing');
  setTimeout(() => { b.classList.add('gone'); }, 900);
  setTimeout(() => close(), 1350);
}

const RG = { qty: {} };
function registerView() {
  const p = panel(), d = S.d;
  p.className = 'panel v-register'; p.hidden = false;
  p.innerHTML = head(d.name, t('regShop'), 'bag', `<span class="chip cash">${esc(t('cash'))} <b>${fmt(d.cash)}</b> ${esc(d.money || '')}</span>`) +
    `<div class="cols"><div class="col"><div class="shopgrid" style="--n:${clamp((d.lots || []).length, 1, 3)}">${(d.lots || []).map((l) => {
      const q = clamp(RG.qty[l.id] || 1, 1, l.amount);
      return `<div class="si"><div class="top"><img src="${esc(img(l.image))}" alt=""><div style="display:flex;flex-direction:column;gap:.15rem"><b>${esc(l.label)}</b><small class="hint2">${esc(tf('avail2', { n: l.amount }))}</small></div></div>
        <div class="row sp"><span class="pr">${fmt(l.price)}</span><div class="qty"><button data-m="${l.id}">−</button><b>${q}</b><button data-p="${l.id}">+</button></div></div>
        <button class="btn cy sm" data-buy="${l.id}">${ic('bag')} ${esc(t('buyNow'))} · ${fmt(l.price * q)}</button></div>`;
    }).join('') || `<div class="empty">${esc(t('regEmpty'))}</div>`}</div></div></div>`;
  bindHead(p);
  const get = (id) => (d.lots || []).find((x) => String(x.id) === String(id));
  p.querySelectorAll('[data-p]').forEach((b) => b.onclick = () => { const l = get(b.dataset.p); RG.qty[l.id] = clamp((RG.qty[l.id] || 1) + 1, 1, l.amount); registerView(); });
  p.querySelectorAll('[data-m]').forEach((b) => b.onclick = () => { const l = get(b.dataset.m); RG.qty[l.id] = clamp((RG.qty[l.id] || 1) - 1, 1, l.amount); registerView(); });
  p.querySelectorAll('[data-buy]').forEach((b) => b.onclick = async () => {
    b.disabled = true;
    const l = get(b.dataset.buy);
    const r = await post('regBuy', { lot: l.id, qty: clamp(RG.qty[l.id] || 1, 1, l.amount) });
    if (r && r.lots) { S.d = r; delete RG.qty[l.id]; }
    registerView();
  });
}
T.pt.avail2 = '{n} disponíveis'; T.en.avail2 = '{n} available';
T.pt.amount = 'Quantidade'; T.en.amount = 'Amount';
T.pt.menu_none = 'Este lugar ainda não montou o cardápio.'; T.en.menu_none = 'This place has not set up a menu yet.';

// ============================================================================
//  PAINEL ADMIN
// ============================================================================
const A = { tab: 'places', data: {}, place: null, station: null, sup: null, q: '', chefs: null, chef: null, xp: 100 };
const newPlace = () => ({ id: null, name: '', kind: 'restaurante', jobs: {}, owner: '', ownerName: '', blip: true, recipes: [] });
const newStation = () => ({ id: null, type: 'fogao', place: '', label: '', prop: '' });
const newSup = () => ({ id: null, name: '', npc: A.data.npc || '', blip: true });

function admin() {
  const p = panel();
  p.className = 'panel v-admin v-a-' + A.tab;
  p.hidden = false;
  const D = A.data;
  const tabs = [['places', 'store', (D.places || []).length], ['stations', 'fire', (D.stations || []).length], ['suppliers', 'bag', (D.suppliers || []).length], ['recipes', 'book', (D.recipes || []).length], ['chefs', 'star', (A.chefs || D.players || []).length]];
  p.innerHTML = head(t('title'), t('sub'), 'pot') + `<div class="tabs">${tabs.map(([id, i, n]) => `<button class="tab ${A.tab === id ? 'on' : ''}" data-tab="${id}">${ic(i)}${esc(t(id))}<span class="n">${n}</span></button>`).join('')}</div><div class="cols" id="ac"></div>`;
  bindHead(p);
  p.querySelectorAll('[data-tab]').forEach((b) => b.onclick = () => { A.tab = b.dataset.tab; if (A.tab === 'chefs') A.chefs = null; admin(); });
  ({ places: tabPlaces, stations: tabStations, suppliers: tabSuppliers, recipes: tabRecipes, chefs: tabChefs })[A.tab]($('ac'));
}
async function refresh(again) { const d = await adm('adminData'); if (d) A.data = d; if (again !== false) admin(); }
const placeName = (id) => ((A.data.places || []).find((p) => p.id === Number(id)) || {}).name;
const typeLabel = (id) => ((A.data.types || []).find((x) => x.id === id) || {}).label || id;
const kindLabel = (id) => ((A.data.kinds || []).find((x) => x.id === id) || {}).label || id;

function listCol(items, render, newLabel) {
  const q = A.q.toLowerCase();
  const list = items.filter((it) => !q || JSON.stringify(it).toLowerCase().includes(q));
  return `<div class="col"><div class="search">${ic('search')}<input class="inp" id="aq" placeholder="${esc(t('searchA'))}" value="${esc(A.q)}" spellcheck="false"></div>
    <button class="btn cy full" id="anew">${ic('plus')} ${esc(newLabel)}</button><div class="list">${list.map(render).join('') || `<div class="empty">${esc(t('empty'))}</div>`}</div></div>`;
}
function bindListCol(onPick, onNew) {
  const q = $('aq');
  q.oninput = () => { A.q = q.value; const pos = q.selectionStart; admin(); const n = $('aq'); n.focus(); n.setSelectionRange(pos, pos); };
  $('anew').onclick = onNew;
  document.querySelectorAll('[data-pick]').forEach((b) => b.onclick = () => onPick(Number(b.dataset.pick)));
}
function posBlock(o, kind, cfg) {
  return `<h3>${ic('pin')} ${esc(kind === 'place' ? t('blipPos') : t('position'))}</h3><div class="hint2 mono">${o.x !== undefined && o.x !== null ? `${fmt(o.x)}, ${fmt(o.y)}, ${fmt(o.z)}` : esc(t('noPos'))}</div>
    <div class="actions">${kind !== 'place' ? `<button class="btn gh sm" id="pAim">${ic('aim')} ${esc(t('placeAim'))}</button>` : ''}<button class="btn gh sm" id="pHere">${ic('pin')} ${esc(t('here'))}</button></div>`;
}
function bindPos(o, kind, cfg) {
  if ($('pAim')) $('pAim').onclick = () => post('adminPlace', { kind, cfg: cfg() });
  $('pHere').onclick = async () => { const r = await post('adminHere'); if (r && r.x !== undefined) { Object.assign(o, { x: r.x, y: r.y, z: r.z, h: r.h }); admin(); } };
}

function tabPlaces(box) {
  const D = A.data;
  box.innerHTML = listCol(D.places || [], (p) => `<button class="li ${A.place && A.place.id === p.id ? 'on' : ''}" data-pick="${p.id}"><span class="ico">${ic('store')}</span><span class="nm"><b>${esc(p.name)}</b><small>${esc(kindLabel(p.kind))} · ${Object.keys(p.staff || {}).length} ${esc(t('staffN'))}</small></span></button>`, t('newPlace')) + `<div class="col" id="af"></div>`;
  bindListCol((id) => { A.place = Object.assign(newPlace(), clone(D.places.find((x) => x.id === id))); admin(); }, () => { A.place = newPlace(); admin(); });
  const o = A.place, el = $('af');
  if (!o) { el.innerHTML = `<div class="empty">${esc(t('empty'))}</div>`; return; }
  const jobs = Object.entries(o.jobs || {});
  el.innerHTML = `<div class="card"><div class="grid2">${field(t('name'), 'name', 'maxlength="60"')}<label class="f"><span>${esc(t('kind'))}</span><select class="inp" data-b="kind">${(D.kinds || []).map((k) => `<option value="${esc(k.id)}">${esc(k.label)}</option>`).join('')}</select></label></div>
      <div class="lbl" style="font-size:.64rem;font-weight:800;letter-spacing:.08em;text-transform:uppercase;color:var(--muted)">${esc(t('jobs'))}</div>
      <div class="list">${jobs.map(([j, g], i) => `<div class="jobrow"><input class="inp" data-job="${i}" value="${esc(j)}" spellcheck="false"><input class="inp" type="number" min="0" data-grade="${i}" value="${g}"><button class="hb" data-rmjob="${esc(j)}">${ic('x')}</button></div>`).join('')}</div>
      <button class="btn gh sm" id="addJob" style="align-self:flex-start">${ic('plus')} ${esc(t('addJob'))}</button>
      <div class="grid2"><label class="f"><span>${esc(t('ownerF'))}</span><select class="inp" id="ownSel"><option value="">${esc(o.owner ? (o.ownerName || o.owner) : t('none'))}</option>${(D.players || []).map((p) => `<option value="${p.id}">${p.id} · ${esc(p.name)}</option>`).join('')}</select></label>${field(t('manual'), 'owner')}</div>
      ${toggle(t('showBlip'), 'blip')}${posBlock(o, 'place')}</div>
    <div class="card"><h3>${ic('book')} ${esc(t('recipesPlace'))} <span class="chip" style="margin-left:auto">${(o.recipes || []).length}</span></h3><div class="hint2">${esc(t('recipesHint'))}</div>
      <div class="actions"><button class="btn gh sm" id="rAll">${esc(t('all2'))}</button><button class="btn gh sm" id="rNone">${esc(t('none2'))}</button></div>
      <div class="rgrid">${(D.recipes || []).map((r) => {
        const other = (D.places || []).filter((p) => p.id !== o.id && (p.recipes || []).includes(r.id)).map((p) => p.name);
        return `<label class="rchk ${(o.recipes || []).includes(r.id) ? 'on' : ''}"><input type="checkbox" data-rc="${esc(r.id)}" ${(o.recipes || []).includes(r.id) ? 'checked' : ''}><img src="${esc(img(r.image))}" alt=""><span><b>${esc(r.label)}</b><small>${esc(typeLabel(r.station))}${other.length ? ' · ' + esc(other.join(', ')) : ''}</small></span></label>`;
      }).join('')}</div></div>
    <div class="actions sticky"><button class="btn cy" id="sv">${ic('save')} ${esc(t('save'))}</button>${o.id ? `<button class="btn gh" id="tp">${ic('tp')} ${esc(t('tp'))}</button><button class="btn gh red" id="dl">${ic('trash')} ${esc(t('del'))}</button>` : ''}</div>`;
  bindFields(el, o);
  bindPos(o, 'place');
  el.querySelectorAll('[data-rc]').forEach((c) => c.onchange = () => { o.recipes = o.recipes || []; const id = c.dataset.rc; o.recipes = o.recipes.filter((x) => x !== id); if (c.checked) o.recipes.push(id); admin(); });
  $('rAll').onclick = () => { o.recipes = (D.recipes || []).map((r) => r.id); admin(); };
  $('rNone').onclick = () => { o.recipes = []; admin(); };
  const arr = () => Object.entries(o.jobs || {});
  const rebuild = (a) => { o.jobs = {}; a.forEach(([j, g]) => { if (j) o.jobs[j] = g; }); };
  el.querySelectorAll('[data-job]').forEach((i) => i.onchange = () => { const a = arr(); a[Number(i.dataset.job)][0] = i.value.trim().toLowerCase(); rebuild(a); });
  el.querySelectorAll('[data-grade]').forEach((i) => i.onchange = () => { const a = arr(); a[Number(i.dataset.grade)][1] = Math.max(0, Math.floor(Number(i.value) || 0)); rebuild(a); });
  el.querySelectorAll('[data-rmjob]').forEach((b) => b.onclick = () => { delete o.jobs[b.dataset.rmjob]; admin(); });
  $('addJob').onclick = () => { o.jobs = o.jobs || {}; let n = 'cozinheiro', k = 1; while (o.jobs[n]) n = 'job' + (++k); o.jobs[n] = 0; admin(); };
  $('ownSel').onchange = (e) => { const pl = (D.players || []).find((x) => String(x.id) === e.target.value); if (pl) { o.owner = pl.cid || ''; o.ownerName = pl.name; admin(); } };
  $('sv').onclick = async () => { const id = await adm('adminPlaceSave', o); if (id) { await refresh(false); A.place = Object.assign(newPlace(), clone(A.data.places.find((x) => x.id === id) || o)); admin(); } };
  if (o.id) { $('tp').onclick = () => post('adminTp', o); confirmBtn($('dl'), async () => { if (await adm('adminPlaceDelete', o.id)) { A.place = null; refresh(); } }); }
}

function tabStations(box) {
  const D = A.data;
  const list = (D.stations || []).slice().sort((a, b) => String(a.placeName || 'zz').localeCompare(String(b.placeName || 'zz')));
  box.innerHTML = listCol(list, (s) => `<button class="li ${A.station && A.station.id === s.id ? 'on' : ''}" data-pick="${s.id}"><span class="ico">${ic(STATION_IC[s.type] || 'pot')}</span><span class="nm"><b>${esc(s.label || typeLabel(s.type))}</b><small>${esc(s.owner ? t('stove') + ' ' + (s.ownerName || s.owner) : (s.placeName || t('tierLbl').casa))}</small></span><span class="tierpill ${esc(s.tier)}">${esc(t('tierLbl')[s.tier] || s.tier)}</span></button>`, t('newStation')) + `<div class="col" id="af"></div>`;
  bindListCol((id) => { const s = D.stations.find((x) => x.id === id); A.station = Object.assign(newStation(), clone(s), { place: s.place || '' }); admin(); }, () => { A.station = newStation(); admin(); });
  const o = A.station, el = $('af');
  if (!o) { el.innerHTML = `<div class="empty">${esc(t('empty'))}</div>`; return; }
  const type = (D.types || []).find((x) => x.id === o.type) || { props: [] };
  el.innerHTML = `<div class="card"><div class="grid2"><label class="f"><span>${esc(t('type'))}</span><select class="inp" data-b="type">${(D.types || []).map((x) => `<option value="${esc(x.id)}">${esc(x.label)}</option>`).join('')}</select></label>
      <label class="f"><span>${esc(t('place'))}</span><select class="inp" data-b="place"><option value="">${esc(t('homeKitchen'))}</option>${(D.places || []).map((p) => `<option value="${p.id}">${esc(p.name)}</option>`).join('')}</select></label></div>
      ${field(t('label'), 'label', 'maxlength="60"')}
      <label class="f"><span>${esc(t('prop'))}</span><select class="inp" data-b="prop"><option value="">${esc(t('mapFurniture'))}</option>${(type.props || []).map((m) => `<option value="${esc(m)}">${esc(m)}</option>`).join('')}${o.prop && !(type.props || []).includes(o.prop) ? `<option value="${esc(o.prop)}">${esc(o.prop)}</option>` : ''}</select></label>
      ${posBlock(o, 'station')}
      <h3>${ic('aim')} ${esc(t('p3d'))}</h3><div class="hint2 mono">${o.prev ? `${fmt(o.prev.x)}, ${fmt(o.prev.y)}, ${fmt(o.prev.z)}` : esc(t('p3n'))}</div>
      <div class="actions"><button class="btn gh sm" id="p3m">${ic('aim')} ${esc(t('p3m'))}</button>${o.prev ? `<button class="btn gh red sm" id="p3x">${esc(t('p3x'))}</button>` : ''}</div></div>
    <div class="actions sticky"><button class="btn cy" id="sv">${ic('save')} ${esc(t('save'))}</button>${o.id ? `<button class="btn gh" id="tp">${ic('tp')} ${esc(t('tp'))}</button><button class="btn gh red" id="dl">${ic('trash')} ${esc(t('del'))}</button>` : ''}</div>`;
  bindFields(el, o, (p) => { if (p === 'type') admin(); });
  bindPos(o, 'station', () => ({ props: type.props || [], prop: o.prop }));
  $('p3m').onclick = () => post('adminPlace', { kind: 'prev3d', cfg: { titleKey: 'place_prev3d' } });
  if ($('p3x')) $('p3x').onclick = () => { o.prev = null; admin(); };
  $('sv').onclick = async () => { if (o.x === undefined || o.x === null) { toast(t('noPos'), 'error'); return; } const id = await adm('adminStationSave', o); if (id) { await refresh(false); const s = A.data.stations.find((x) => x.id === id); A.station = Object.assign(newStation(), clone(s || o), { place: (s && s.place) || '' }); admin(); } };
  if (o.id) { $('tp').onclick = () => post('adminTp', o); confirmBtn($('dl'), async () => { if (await adm('adminStationDelete', o.id)) { A.station = null; refresh(); } }); }
}

function tabSuppliers(box) {
  const D = A.data;
  box.innerHTML = listCol(D.suppliers || [], (s) => `<button class="li ${A.sup && A.sup.id === s.id ? 'on' : ''}" data-pick="${s.id}"><span class="ico">${ic('bag')}</span><span class="nm"><b>${esc(s.name || t('shop'))}</b><small>#${s.id}</small></span></button>`, t('newSupplier')) + `<div class="col" id="af"></div>`;
  bindListCol((id) => { A.sup = Object.assign(newSup(), clone(D.suppliers.find((x) => x.id === id))); admin(); }, () => { A.sup = newSup(); admin(); });
  const o = A.sup, el = $('af');
  if (!o) { el.innerHTML = `<div class="empty">${esc(t('empty'))}</div>`; return; }
  el.innerHTML = `<div class="card"><div class="grid2">${field(t('name'), 'name', 'maxlength="60"')}${field(t('npc'), 'npc', 'maxlength="60"')}</div>${toggle(t('showBlip'), 'blip')}${posBlock(o, 'supplier')}</div>
    <div class="actions sticky"><button class="btn cy" id="sv">${ic('save')} ${esc(t('save'))}</button>${o.id ? `<button class="btn gh" id="tp">${ic('tp')} ${esc(t('tp'))}</button><button class="btn gh red" id="dl">${ic('trash')} ${esc(t('del'))}</button>` : ''}</div>`;
  bindFields(el, o);
  bindPos(o, 'supplier', () => ({ npc: o.npc }));
  $('sv').onclick = async () => { if (o.x === undefined || o.x === null) { toast(t('noPos'), 'error'); return; } const id = await adm('adminSupplierSave', o); if (id) { await refresh(false); A.sup = Object.assign(newSup(), clone(A.data.suppliers.find((x) => x.id === id) || o)); admin(); } };
  if (o.id) { $('tp').onclick = () => post('adminTp', o); confirmBtn($('dl'), async () => { if (await adm('adminSupplierDelete', o.id)) { A.sup = null; refresh(); } }); }
}

function tabRecipes(box) {
  const q = A.q.toLowerCase();
  const list = (A.data.recipes || []).filter((r) => !q || JSON.stringify(r).toLowerCase().includes(q));
  box.innerHTML = `<div class="col"><div class="search">${ic('search')}<input class="inp" id="aq" placeholder="${esc(t('searchA'))}" value="${esc(A.q)}" spellcheck="false"></div>
    <div class="ings">${list.map((r) => `<div class="ing" style="align-items:flex-start"><img src="${esc(img(r.image))}" alt=""><div style="flex:1"><span><b>${esc(r.label)}</b></span><small>${esc(typeLabel(r.station))} · ${esc(t('tierLbl')[r.tier] || r.tier)} · ${esc(t('level'))} ${r.level}</small><small>${esc(r.ing.join(', '))}</small><small>${esc(r.steps.map((s) => t('st')[s] || s).join(' → '))}</small></div></div>`).join('')}</div></div>`;
  const aq = $('aq');
  aq.oninput = () => { A.q = aq.value; const pos = aq.selectionStart; admin(); const n = $('aq'); n.focus(); n.setSelectionRange(pos, pos); };
}

// cozinheiros: dar, tirar e definir XP / chefs: give, remove and set XP
function tabChefs(box) {
  if (!A.chefs) {
    box.innerHTML = `<div class="empty">${esc(t('chefsOnline'))}...</div>`;
    adm('adminChefs').then((r) => { A.chefs = Array.isArray(r) ? r : []; if (A.tab === 'chefs') admin(); });
    return;
  }
  const q = A.q.toLowerCase();
  const list = A.chefs.filter((c) => !q || JSON.stringify(c).toLowerCase().includes(q));
  const pct = (c) => c.next ? Math.max(0, Math.min(100, Math.round((c.xp - c.cur) / Math.max(1, c.next - c.cur) * 100))) : 100;
  box.innerHTML = `<div class="col"><div class="search">${ic('search')}<input class="inp" id="aq" placeholder="${esc(t('searchA'))}" value="${esc(A.q)}" spellcheck="false"></div>
    <div class="list">${list.map((c) => `<button class="li ${A.chef === c.id ? 'on' : ''}" data-chef="${c.id}"><span class="ico">${ic('star')}</span><span class="nm"><b>${c.id} · ${esc(c.name)}</b><small>${esc(t('lvShort'))} ${c.level} · ${esc(c.title || '')} · ${c.xp} XP</small><span class="xpbar"><i style="width:${pct(c)}%"></i></span></span></button>`).join('') || `<div class="empty">${esc(t('empty'))}</div>`}</div></div><div class="col" id="af"></div>`;
  const aq = $('aq');
  aq.oninput = () => { A.q = aq.value; const pos = aq.selectionStart; admin(); const n = $('aq'); n.focus(); n.setSelectionRange(pos, pos); };
  box.querySelectorAll('[data-chef]').forEach((b) => b.onclick = () => { A.chef = Number(b.dataset.chef); admin(); });
  const el = $('af'), c = A.chefs.find((x) => x.id === A.chef);
  if (!c) { el.innerHTML = `<div class="empty">${esc(t('pickChef'))}</div>`; return; }
  const lvls = Array.from({ length: c.max || 7 }, (_, i) => i + 1);
  el.innerHTML = `<div class="card">
      <div><b style="font-family:Oswald;font-size:1.15rem;letter-spacing:.04em">${esc(c.name)}</b><small style="display:block;color:var(--muted)">#${c.id} · ${esc(c.cid || '')} · ${c.made || 0} ${esc(t('dishes'))}</small></div>
      <div class="chips"><span class="chip">${esc(t('lvShort'))} <b>${c.level}</b></span><span class="chip">${esc(c.title || '')}</span><span class="chip"><b>${c.xp}</b> XP</span></div>
      <div class="bar"><i style="width:${pct(c)}%"></i></div>
      <small style="color:var(--muted)">${c.next ? `${c.next - c.xp} XP ${esc(t('xpNext'))}` : esc(t('xpMax'))}</small>
      <label class="f"><span>${esc(t('xpAmount'))}</span><input class="inp" type="number" min="0" step="10" id="xpN" value="${A.xp}"></label>
      <div class="chips">${[50, 100, 250, 500, 1000, 2500].map((n) => `<button class="chip" data-q="${n}">${n}</button>`).join('')}</div>
      <div class="actions"><button class="btn cy" id="xpAdd">${ic('plus')} ${esc(t('xpAdd'))}</button><button class="btn gh" id="xpRem">${esc(t('xpRem'))}</button><button class="btn gh" id="xpSet">${esc(t('xpSet'))}</button></div>
      <label class="f"><span>${esc(t('lvSet'))}</span><div class="chips">${lvls.map((n) => `<button class="chip" data-lv="${n}" ${n === c.level ? 'style="background:var(--accent);color:#1b1c1f"' : ''}>${n}</button>`).join('')}</div></label>
    </div>`;
  const num = () => Math.max(0, Math.floor(Number($('xpN').value) || 0));
  $('xpN').oninput = () => { A.xp = num(); };
  el.querySelectorAll('[data-q]').forEach((b) => b.onclick = () => { A.xp = Number(b.dataset.q); $('xpN').value = A.xp; });
  const send = async (amount, mode) => { const r = await adm('adminXp', { id: c.id, amount, mode }); if (Array.isArray(r)) { A.chefs = r; admin(); } };
  $('xpAdd').onclick = () => send(num(), 'add');
  $('xpRem').onclick = () => send(-num(), 'add');
  $('xpSet').onclick = () => send(num(), 'set');
  el.querySelectorAll('[data-lv]').forEach((b) => b.onclick = () => send(Number(b.dataset.lv), 'level'));
}

// ============================================================================
//  render / mensagens
// ============================================================================
function render() {
  if (S.view === 'kitchen') kitchen();
  else if (S.view === 'shop') shop();
  else if (S.view === 'staff') staff();
  else if (S.view === 'manage') manage();
  else if (S.view === 'menu') menuView();
  else if (S.view === 'register') registerView();
  else if (S.view === 'admin') admin();
}
function aimHud(m) {
  const el = $('aimhud');
  if (!m.show) { el.hidden = true; gx('aim', []); return; }
  el.hidden = false;
  el.classList.toggle('lockon', !!m.lock);
  el.querySelector('.ah-title').textContent = m.title || '';
  el.querySelector('.ah-target').textContent = m.target || '';
  el.querySelector('.ah-info').textContent = m.info || '';
  gx('aim', (m.keys || []).filter(gxIs));
  el.querySelector('.ah-keys').innerHTML = (m.keys || []).filter((x) => !gxIs(x)).map((k) => `<span><kbd>${esc(k[0])}</kbd>${esc(k[1])}</span>`).join('');
}
function hint(m) {
  const h = $('hint');
  if (!m.show) { h.hidden = true; return; }
  h.hidden = false;
  h.innerHTML = (m.title ? `<div class="ht">${esc(m.title)}</div>` : '') + (m.items || []).map((i) => `<div class="hr"><kbd>${esc(i.key)}</kbd><b>${esc(i.label)}</b></div>`).join('');
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') {
    GAME.abort(); mgHide();
    S.view = m.view; S.d = m.data || {}; S.lang = m.lang || S.lang; if (m.img) S.img = m.img;
    if (m.view === 'kitchen') { K.mode = 'book'; K.cook = null; K.result = null; K.herbs = []; K.batch = 1; }
    if (m.view === 'shop') { SH.cart = {}; SH.cat = null; }
    if (m.view === 'admin') A.data = S.d;
    if (m.view === 'manage') { MGS.tab = S.d.tab || (MGS.tab || 'cardapio'); MGS.sel = null; }
    if (m.view === 'register') RG.qty = {};
    render();
  } else if (m.action === 'close') { GAME.abort(); mgHide(); S.view = null; panel().hidden = true; }
  else if (m.action === 'toast') toast(m.msg, m.kind);
  else if (m.action === 'hint') hint(m);
  else if (m.action === 'aim') aimHud(m);
  else if (m.action === 'placed') {
    const o = m.kind === 'supplier' ? A.sup : A.station;
    if (m.kind === 'prev3d') { if (A.station) A.station.prev = { x: m.pos.x, y: m.pos.y, z: m.pos.z, h: m.pos.h }; }
    else if (o) { Object.assign(o, { x: m.pos.x, y: m.pos.y, z: m.pos.z, h: m.pos.h }); if (m.kind === 'station') o.prop = m.pos.prop || ''; }
    if (S.view === 'admin') admin();
  }
});

// ============================================================================
//  Garden · cancelar discreto
// ============================================================================
const GX_KEYS = /^(x|alt|esc|backspace|bksp|\[x\])$/i;
const GX_WORDS = /^(cancelar|cancel|voltar|back|sair|exit|parar|stop|desistir|give up|levantar|stand up|largar|drop)\b/i;
const GX_EXACT = /^(cancelar|cancel|voltar|back|parar|stop|desistir|give up|levantar|stand up)$/i;
function gxIs(k) {
  if (!k) return false;
  if (k.cancel) return true;
  const key = String((Array.isArray(k) ? k[0] : (k.key ?? k.k)) ?? '').trim();
  const lb = String((Array.isArray(k) ? k[1] : (k.label ?? k.t ?? k.text)) ?? '').trim();
  return (GX_KEYS.test(key) && GX_WORDS.test(lb)) || GX_EXACT.test(lb);
}
const GX_SET = {};
function gx(id, list) {
  let box = document.getElementById('gx-cancel');
  if (!box) {
    const st = document.createElement('style');
    st.textContent = '#gx-cancel{position:fixed;left:1.4vw;top:13.5vh;z-index:9999;display:flex;flex-direction:column;align-items:flex-start;gap:.5vh;pointer-events:none}' +
      '#gx-cancel[hidden]{display:none!important}' +
      '#gx-cancel .gx{display:inline-flex;align-items:center;gap:.6vh;height:2.4vh;padding:0 1vh 0 .3vh;border-radius:99px;background:rgba(27, 28, 30, .78);border:1px solid rgba(255, 255, 255, .1);' +
      'font:600 1.05vh/1 Inter,sans-serif;letter-spacing:.05em;text-transform:uppercase;color:#c9cdd2;text-shadow:0 1px 3px rgba(0, 0, 2, .6);white-space:nowrap;animation:gxIn .25s ease}' +
      '#gx-cancel kbd{display:inline-grid;place-items:center;min-width:1.8vh;height:1.8vh;padding:0 .45vh;border-radius:99px;background:#737881;color:#fff;font:800 .95vh/1 Inter,sans-serif;box-shadow:none;margin:0;border:0}' +
      '@keyframes gxIn{from{opacity:0;transform:translateX(-.6vh)}}';
    document.head.appendChild(st);
    box = document.createElement('div');
    box.id = 'gx-cancel';
    box.hidden = true;
    document.body.appendChild(box);
  }
  GX_SET[id] = (list || []).map((k) => (Array.isArray(k) ? { key: k[0], label: k[1] } : { key: k.key ?? k.k, label: k.label ?? k.t ?? k.text }));
  const all = [];
  Object.keys(GX_SET).forEach((n) => GX_SET[n].forEach((i) => all.push(i)));
  const e = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  box.innerHTML = all.map((i) => '<span class="gx"><kbd>' + e(i.key) + '</kbd>' + e(i.label) + '</span>').join('');
  box.hidden = !all.length;
}

// Garden: barra padrão (Garden-UI) — só a barra e o texto, acima do HUD; o boneco fica parado e a câmera livre (X cancela)
async function gardenWork(label, ms, refocus) {
  const r = await post('gardenWork', { label: String(label || ''), ms: Math.round(ms), refocus: !!refocus });
  return r === true || (r && r.ok === true);
}
