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
/* ==========================================================================
   Garden Moedas · tela (álbum, saquinho, abertura de lote e recado secreto)
   ========================================================================== */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Moedas';
const post = (cb, data) => fetch(`https://${RES}/${cb}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data || {}) }).catch(() => {});
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const IMG = (id) => `img/moedas/${id}.webp`;

const I18N = {
  pt: {
    title: 'Álbum de Moedas', subtitle: "Numismática de Saint Denis · 1888", close: 'Fechar',
    common: 'Comum', rare: 'Rara', legendary: 'Lendária', rares: 'Raras', legendaries: 'Lendárias',
    paste: 'Colocar', paste_album: 'Colocar no álbum', keep: 'Guardar', ok: 'Fechar', next: 'Próxima',
    hint: 'Moedas com + estão com você: clique para colocar.', hint_none: 'Abra lotes de moedas para completar o álbum.',
    hint_noalbum: 'Você precisa do álbum na bolsa para colocar.', hint_done: 'Álbum completo. Que coleção!',
    pack_kicker: "Antiquário de Saint Denis", pack_title: 'Lote de Moedas',
    new: 'Moeda nova para o seu álbum', dup: 'Repetida · guarde no saquinho ou troque', preview: 'Teste da animação (não entrega a moeda)',
    in_bag: 'com você', pasted: 'No álbum', missing: 'Falta', page_of: (a, b) => `${a}/${b}`,
    case_title: 'Saquinho de Moedas', case_sub: 'Couro com cordão para as repetidas',
    case_putall: 'Guardar as da bolsa', case_take: 'Tirar 1', case_put: 'Guardar', case_in: 'no saquinho', case_bag: 'na bolsa',
    case_empty: 'Saquinho vazio. Guarde aqui as moedas repetidas para liberar a bolsa.', case_hint: 'O álbum puxa as moedas daqui. Dá para dar, trocar e mandar moedas pelo Correio.',
    sec_title: 'Recado em Segredo', sec_sub: 'Passe a moeda de mão em mão', sec_whisper: 'Sussurro (opcional)',
    sec_hint: 'A moeda vai para quem estiver mais perto. Só essa pessoa vê a moeda e o recado.', sec_send: 'Passar em segredo', sec_album: 'Ver no álbum',
    sg_kicker: 'Alguém colocou uma moeda na sua mão', yes: 'Sim', no: 'Não',
  },
  en: {
    title: 'Coin Album', subtitle: "Saint Denis Numismatics · 1888", close: 'Close',
    common: 'Common', rare: 'Rare', legendary: 'Legendary', rares: 'Rares', legendaries: 'Legendaries',
    paste: 'Place', paste_album: 'Place in album', keep: 'Keep', ok: 'Close', next: 'Next',
    hint: 'Coins with + are with you: click to place.', hint_none: 'Open coin lots to complete the album.',
    hint_noalbum: 'You need the album in your bag to place coins.', hint_done: 'Album complete. What a collection!',
    pack_kicker: "Saint Denis Antiques", pack_title: 'Coin Lot',
    new: 'New coin for your album', dup: 'Duplicate · keep it in the pouch or trade', preview: 'Animation test (coin not given)',
    in_bag: 'with you', pasted: 'In album', missing: 'Missing', page_of: (a, b) => `${a}/${b}`,
    case_title: 'Coin Pouch', case_sub: 'Drawstring leather for duplicates',
    case_putall: 'Store the ones in my bag', case_take: 'Take 1', case_put: 'Store', case_in: 'in pouch', case_bag: 'in bag',
    case_empty: 'Empty pouch. Keep your duplicate coins here to free your bag.', case_hint: 'The album takes coins from here. Coins can be given, traded and sent by Post.',
    sec_title: 'Secret Message', sec_sub: 'Slip the coin hand to hand', sec_whisper: 'Whisper (optional)',
    sec_hint: 'The coin goes to the closest person. Only they see the coin and the message.', sec_send: 'Slip in secret', sec_album: 'See in album',
    sg_kicker: 'Someone slipped a coin into your hand', yes: 'Yes', no: 'No',
  },
};
const RMARK = { comum: '●', raro: '◆', lendario: '★' };
const ROMAN = ['I', 'II', 'III', 'IV'];

let S = { lang: 'pt', static: null, pasted: new Set(), bag: {}, hasAlbum: true, needAlbum: true };
const t = (k, ...a) => { const v = (I18N[S.lang] || I18N.pt)[k]; return typeof v === 'function' ? v(...a) : (v ?? k); };
const L = (o) => (o && typeof o === 'object') ? (o[S.lang] || o.pt || o.en || '') : (o || '');
const stamp = (id) => S.static.stamps.find((s) => s.id === id);
const rarLabel = (r) => L((S.static.rarity.find((x) => x.id === r) || {}).label) || r;
const rot = (id) => { let h = 0; for (const c of id) h = (h * 31 + c.charCodeAt(0)) | 0; return ((Math.abs(h) % 7) - 3) * 0.9; }; // giro fixo por selo
const sound = (s) => post('sound', { s });

function applyI18n() {
  $$('[data-i18n]').forEach((el) => { el.textContent = t(el.dataset.i18n); });
  $$('.lang .ib').forEach((b) => b.classList.toggle('on', b.dataset.l === S.lang));
  $('#close').title = t('close');
}
function take(data) {
  if (data.lang) S.lang = data.lang;
  if (data.static) S.static = data.static;
  if (data.pasted) S.pasted = new Set(data.pasted);
  if (data.bag) S.bag = data.bag;
  if (data.hasAlbum !== undefined) S.hasAlbum = data.hasAlbum;
  if (data.needAlbum !== undefined) S.needAlbum = data.needAlbum;
}

/* ---------------------------------------------------------------- álbum */
function renderAlbum(focus, just) {
  const st = S.static; if (!st) return;
  applyI18n();
  const total = st.stamps.length;
  $('#cnt').textContent = S.pasted.size; $('#cnt-t').textContent = total;
  const canPaste = !S.needAlbum || S.hasAlbum;
  let anyAvail = false;
  $$('.book .page').forEach((pg, pi) => {
    const page = pi + 1;
    const list = st.stamps.filter((s) => s.page === page);
    $('.pn', pg).textContent = ROMAN[pi] || page;
    $('.pt', pg).textContent = L(st.pages[pi]);
    const have = list.filter((s) => S.pasted.has(s.id)).length;
    const pp = $('.pp', pg); pp.textContent = t('page_of', have, list.length); pp.classList.toggle('full', have === list.length);
    const grid = $('.grid', pg); grid.innerHTML = '';
    let last = null, n = st.stamps.indexOf(list[0]);
    list.forEach((s) => {
      if (last && s.rarity !== last) { const sep = document.createElement('div'); sep.className = 'sep'; sep.textContent = (RMARK[s.rarity] || '') + ' ' + t(s.rarity === 'raro' ? 'rares' : 'legendaries'); grid.appendChild(sep); }
      last = s.rarity; n++;
      const el = document.createElement('div');
      el.className = `slot ${s.rarity}`; el.dataset.id = s.id;
      el.style.setProperty('--r', rot(s.id) + 'deg');
      const inBag = S.bag[s.id] || 0, isP = S.pasted.has(s.id);
      el.innerHTML = `<div class="hole"><span class="no">${String(n).padStart(2, '0')}</span><span class="nm">${L(s.name)}</span></div><span class="rm">${RMARK[s.rarity] || ''}</span>`;
      if (isP) {
        el.classList.add('pasted');
        el.insertAdjacentHTML('beforeend', `<img class="st" src="${IMG(s.id)}">`);
        if (inBag > 0) el.insertAdjacentHTML('beforeend', `<span class="dup">+${inBag}</span>`);
      } else if (inBag > 0) {
        anyAvail = true;
        el.classList.add('avail'); if (!canPaste) el.classList.add('locked');
        el.insertAdjacentHTML('beforeend', `<img class="st" src="${IMG(s.id)}"><span class="add"><svg><use href="#i-plus"/></svg>${t('paste')}</span>`);
        if (inBag > 1) el.insertAdjacentHTML('beforeend', `<span class="dup">${inBag}</span>`);
        el.addEventListener('click', () => { if (!canPaste) return; sound('paste'); post('paste', { id: s.id }); });
      }
      if (focus === s.id) el.classList.add('focus');
      if (just === s.id) el.classList.add('just');
      el.addEventListener('mouseenter', (e) => tipShow(e, s, isP, inBag));
      el.addEventListener('mousemove', tipMove);
      el.addEventListener('mouseleave', tipHide);
      grid.appendChild(el);
    });
  });
  $('.legend').innerHTML = st.rarity.map((r) => `<span><i>${RMARK[r.id] || ''}</i>${L(r.label)} <em>${r.chance}%</em></span>`).join('');
  $('#hint').textContent = S.pasted.size >= total ? t('hint_done') : anyAvail ? (canPaste ? t('hint') : t('hint_noalbum')) : t('hint_none');
}
function tipShow(e, s, isP, inBag) {
  const tip = $('#tip');
  const st = isP ? t('pasted') : t('missing');
  tip.innerHTML = `<b>${L(s.name)}</b><small>${RMARK[s.rarity] || ''} ${rarLabel(s.rarity)} · ${st}${inBag ? ` · ${inBag} ${t('in_bag')}` : ''}</small>`;
  tip.classList.remove('hidden'); tipMove(e);
}
// etiqueta colada no mouse e sempre dentro da tela (fica no <body>, fora da janela que aumenta/diminui)
function tipMove(e) {
  const tip = $('#tip');
  if (tip.parentElement !== document.body) document.body.appendChild(tip);
  tip.style.transform = 'none';
  const w = tip.offsetWidth, h = tip.offsetHeight, pad = 8;
  let x = e.clientX + 14, y = e.clientY - h - 10;
  if (x + w > window.innerWidth - pad) x = e.clientX - w - 14;
  if (y < pad) y = e.clientY + 18;
  if (y + h > window.innerHeight - pad) y = window.innerHeight - h - pad;
  tip.style.left = Math.max(pad, x) + 'px'; tip.style.top = Math.max(pad, y) + 'px';
}
function tipHide() { $('#tip').classList.add('hidden'); }

function openAlbum(data) {
  take(data);
  $('#reveal').classList.add('hidden');
  const a = $('#album'); a.classList.remove('hidden', 'out');
  renderAlbum(data.focus, data.justPasted);
}
function closeAll() {
  tipHide();
  const a = $('#album');
  if (!a.classList.contains('hidden')) { a.classList.add('out'); setTimeout(() => a.classList.add('hidden'), 200); }
  $('#reveal').classList.add('hidden');
  $('#case').classList.add('hidden');
  $('#secret').classList.add('hidden');
  clearTimeout(R.timer);
  post('close');
}

/* ---------------------------------------------------------------- estojo */
let C = { case: {}, bag: {}, cap: 300 };
function renderCase() {
  applyI18n();
  const st = S.static; if (!st) return;
  const total = Object.values(C.case).reduce((a, b) => a + b, 0);
  $('#cs-n').textContent = total; $('#cs-cap').textContent = C.cap;
  $('#cs-fill').style.width = Math.min(100, (total / Math.max(1, C.cap)) * 100) + '%';
  const list = st.stamps.filter((s) => (C.case[s.id] || 0) > 0 || (C.bag[s.id] || 0) > 0);
  const g = $('#cs-grid');
  g.innerHTML = list.length ? list.map((s) => {
    const inC = C.case[s.id] || 0, inB = C.bag[s.id] || 0;
    return `<div class="cs-it ${s.rarity}${inC ? '' : ' out'}" data-id="${s.id}" style="--r:${rot(s.id)}deg">
      <div class="cs-img"><img src="${IMG(s.id)}">${inC ? `<span class="cs-n">${inC}</span>` : ''}</div>
      <b>${L(s.name)}</b><small>${RMARK[s.rarity] || ''} ${[inC ? `${inC} ${t('case_in')}` : '', inB ? `${inB} ${t('case_bag')}` : ''].filter(Boolean).join(' · ')}</small>
      <div class="cs-acts">${inC ? `<button class="btn mini" data-op="take">${t('case_take')}</button>` : ''}${inB ? `<button class="btn mini primary" data-op="put">${t('case_put')}</button>` : ''}</div></div>`;
  }).join('') : `<p class="cs-empty">${t('case_empty')}</p>`;
  g.querySelectorAll('[data-op]').forEach((b) => b.onclick = () => { sound('paste'); post('caseOp', { op: b.dataset.op, id: b.closest('.cs-it').dataset.id }); });
  const loose = Object.values(C.bag).reduce((a, b) => a + b, 0);
  const pa = $('#cs-putall'); pa.textContent = `${t('case_putall')}${loose ? ` (${loose})` : ''}`; pa.disabled = !loose;
  $('#cs-hint').textContent = t('case_hint');
  tipHide();
}
function openCase(data) {
  take(data);
  C = { case: data.case || {}, bag: data.bag || {}, cap: data.cap || 300 };
  $('#reveal').classList.add('hidden'); $('#album').classList.add('hidden');
  $('#case').classList.remove('hidden', 'out');
  renderCase();
}
$('#cs-putall').addEventListener('click', () => { sound('paste'); post('caseOp', { op: 'putall' }); });
$('.cs-close').addEventListener('click', () => closeAll());

/* ---------------------------------------------------------------- abrir pacote */
const R = { queue: [], idx: 0, data: null, timer: null, preview: false };
const wait = (ms) => new Promise((r) => { R.timer = setTimeout(r, ms); });

function weightedPick() {
  const rr = S.static.rarity; const tot = rr.reduce((a, r) => a + r.chance, 0);
  let x = Math.random() * tot, rar = rr[0].id;
  for (const r of rr) { x -= r.chance; if (x <= 0) { rar = r.id; break; } }
  const pool = S.static.stamps.filter((s) => s.rarity === rar);
  return pool[Math.floor(Math.random() * pool.length)];
}

async function openReveal(data) {
  take(data);
  applyI18n();
  R.queue = data.got || []; R.idx = 0; R.data = data; R.preview = !!data.preview;
  $('#album').classList.add('hidden');
  $('#reveal').classList.remove('hidden');
  const pack = $('#pack');
  pack.className = 'pack'; pack.classList.remove('hidden');
  $('#reel').classList.add('hidden'); $('#win').classList.add('hidden');
  await wait(550);
  pack.classList.add('shake'); sound('tick');
  await wait(900);
  pack.classList.add('torn'); sound('reveal');
  await wait(450);
  pack.classList.add('hidden');
  spin(R.queue[R.idx]);
}

// som de arquivo (html/sfx/*.ogg · sons livres CC0, créditos em html/sfx/CREDITOS-sons.txt)
function sfxFile(name, vol = 0.6) { try { const a = new Audio(`sfx/${name}.ogg`); a.volume = Math.min(1, vol * 0.4); a.play().catch(() => {}); return a; } catch (e) { return null; } }
async function spin(id) {
  const s = stamp(id); if (!s) return;
  $('#win').classList.add('hidden');
  const reel = $('#reel'), strip = $('#strip');
  reel.classList.remove('hidden');
  const N = 34, TARGET = 28, W = 132; // largura do item + espaço
  const items = [];
  for (let i = 0; i < N; i++) items.push(i === TARGET ? s : weightedPick());
  strip.innerHTML = items.map((x) => `<div class="it ${x.rarity}"><img src="${IMG(x.id)}"></div>`).join('');
  strip.style.transition = 'none'; strip.style.transform = 'translateX(0)';
  void strip.offsetWidth;
  const jitter = (Math.random() - 0.5) * 70;
  const dist = TARGET * W + jitter;
  const dur = 4200;
  strip.style.transition = `transform ${dur}ms cubic-bezier(.12, .72, .14, 1)`;
  strip.style.transform = `translateX(${-dist}px)`;
  sfxFile('roleta_girar', 0.55);   // girando
  // tique a cada selo que passa pela marca
  const t0 = performance.now(); let lastIdx = -1;
  const tick = () => {
    const m = new DOMMatrix(getComputedStyle(strip).transform);
    const idx = Math.floor((-m.m41 + 60) / W);
    if (idx !== lastIdx) { lastIdx = idx; if (performance.now() - t0 < dur - 150) sound('tick'); }
    if (performance.now() - t0 < dur) requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
  await wait(dur + 120);
  // ajusta para o centro exato e mostra
  strip.style.transition = 'transform .35s ease-out'; strip.style.transform = `translateX(${-TARGET * W}px)`;
  await wait(420);
  reel.classList.add('hidden');
  showWin(s);
}

function showWin(s) {
  const w = $('#win');
  w.className = `win ${s.rarity}`;
  $('#win-img').src = IMG(s.id);
  $('#win-rar').textContent = `${RMARK[s.rarity] || ''} ${rarLabel(s.rarity)}`;
  $('#win-name').textContent = L(s.name);
  const already = S.pasted.has(s.id);
  $('#win-sub').textContent = R.preview ? t('preview') : already ? t('dup') : t('new');
  // faíscas
  const sp = $('#sparks'); sp.innerHTML = '';
  const n = s.rarity === 'lendario' ? 34 : s.rarity === 'raro' ? 18 : 8;
  for (let i = 0; i < n; i++) {
    const a = Math.random() * Math.PI * 2, d = 90 + Math.random() * (s.rarity === 'lendario' ? 200 : 120);
    const el = document.createElement('i');
    el.style.setProperty('--x', Math.cos(a) * d + 'px'); el.style.setProperty('--y', Math.sin(a) * d + 'px');
    el.style.animationDelay = (Math.random() * 0.25) + 's';
    sp.appendChild(el);
  }
  if (s.rarity === 'lendario') { const f = $('#flash'); f.classList.remove('on'); void f.offsetWidth; f.classList.add('on'); }
  sound(s.rarity === 'comum' ? 'reveal' : 'rare');
  const more = R.idx < R.queue.length - 1;
  const bp = $('#b-paste'), bk = $('#b-keep');
  bp.classList.toggle('hidden', R.preview || already);
  bp.textContent = t('paste_album');
  bk.textContent = more ? t('next') : (R.preview ? t('ok') : t('keep'));
  bp.onclick = () => { sound('paste'); post('paste', { id: s.id }); };
  bk.onclick = () => { if (more) { R.idx++; spin(R.queue[R.idx]); } else closeAll(); };
  w.classList.remove('hidden');
}

/* ---------------------------------------------------------------- recado secreto */
let SEC = null;
function openSecret(data) {
  take(data);
  applyI18n();
  SEC = data;
  $('#album').classList.add('hidden'); $('#case').classList.add('hidden'); $('#reveal').classList.add('hidden');
  $('#sec-img').src = IMG(data.id);
  const ta = $('#sec-text'); ta.value = ''; ta.maxLength = data.max || 90;
  $('#sec-send').textContent = t('sec_send'); $('#sec-album').textContent = t('sec_album');
  $('#secret').classList.remove('hidden');
  setTimeout(() => ta.focus(), 50);
}
$('#sec-send').addEventListener('click', () => { if (!SEC) return; sound('paste'); post('secretSend', { id: SEC.id, text: $('#sec-text').value }); $('#secret').classList.add('hidden'); SEC = null; });
$('#sec-album').addEventListener('click', () => { $('#secret').classList.add('hidden'); post('secretAlbum'); });
$('.sec-close').addEventListener('click', () => closeAll());
let sgTimer = null;
function secretGot(data) {
  take(data);
  applyI18n();
  const g = $('#sgot');
  $('#sg-img').src = IMG(data.id);
  $('#sg-word').textContent = data.id === 'sim' ? t('yes') : data.id === 'nao' ? t('no') : L((stamp(data.id) || {}).name);
  $('#sg-text').textContent = data.text ? `“${data.text}”` : '';
  $('#sg-text').classList.toggle('hidden', !data.text);
  g.classList.remove('hidden', 'out'); g.style.animation = 'none'; void g.offsetWidth; g.style.animation = '';
  clearTimeout(sgTimer);
  sgTimer = setTimeout(() => { g.classList.add('out'); setTimeout(() => g.classList.add('hidden'), 600); }, (data.secs || 9) * 1000);
}

/* ---------------------------------------------------------------- mensagens */
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'album') openAlbum(m.data || {});
  else if (m.action === 'reveal') openReveal(m.data || {});
  else if (m.action === 'case') openCase(m.data || {});
  else if (m.action === 'secret') openSecret(m.data || {});
  else if (m.action === 'secretGot') secretGot(m.data || {});
  else if (m.action === 'close') closeAll();
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' || (e.key === 'Backspace' && !(e.target && e.target.tagName === 'TEXTAREA'))) closeAll(); });
$('#close').addEventListener('click', closeAll);
$$('.lang .ib').forEach((b) => b.addEventListener('click', () => {
  S.lang = b.dataset.l; post('lang', { lang: S.lang });
  if (!$('#album').classList.contains('hidden')) renderAlbum();
  if (!$('#case').classList.contains('hidden')) renderCase();
}));
