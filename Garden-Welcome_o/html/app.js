// ============================================================================
//  Garden Welcome · NUI
// ============================================================================
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Welcome';
const $ = (id) => document.getElementById(id);
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) })
  .then(r => r.json()).catch(() => ({}));

const ICON = {
  compass: '<circle cx="12" cy="12" r="10"/><path d="m16.2 7.8-2.1 6.3-6.3 2.1 2.1-6.3z"/>',
  book: '<path d="M4 19.5V5a2 2 0 0 1 2-2h14v16H6.5A2.5 2.5 0 0 0 4 21.5v-2z"/><path d="M8 7h8M8 11h6"/>',
  leaf: '<path d="M11 20A7 7 0 0 1 9.8 6.1C15.5 5 17 4.5 19 2c1 2 2 4.2 2 8 0 5.5-4.8 10-10 10Z"/><path d="M2 21c0-3 1.9-5.4 5.2-6.1C9.5 14.4 12 13 13 12"/>',
  flask: '<path d="M9 3h6M10 3v6.5L4.6 18.2A2 2 0 0 0 6.3 21h11.4a2 2 0 0 0 1.7-2.8L14 9.5V3"/><path d="M7.5 15h9"/>',
  fish: '<path d="M6.5 12c3-5 9.5-6 14-0-4.5 6-11 5-14 0Z"/><path d="M6.5 12 2 8.5v7z"/><circle cx="16" cy="11" r=".6" fill="currentColor"/>',
  map: '<path d="m9 4-6 2.5v14L9 18l6 2.5 6-2.5v-14L15 6.5z"/><path d="M9 4v14M15 6.5v14"/>',
  shield: '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="m9 12 2 2 4-4"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/>',
  box: '<path d="M21 8 12 3 3 8v8l9 5 9-5z"/><path d="m3 8 9 5 9-5M12 13v8"/>',
  hammer: '<path d="m15 12-8.5 8.5a2.1 2.1 0 0 1-3-3L12 9"/><path d="M17.6 15 22 10.6 13.4 2l-4.4 4.4z"/>',
  ship: '<path d="M2 18c2 2 4 2 6 0 2 2 4 2 6 0 2 2 4 2 6 0"/><path d="M4 15 3 11h18l-2 4M12 11V3l6 6h-6"/>',
  star: '<path d="m12 2 3.1 6.3 6.9 1-5 4.9 1.2 6.8L12 17.8 5.8 21l1.2-6.8-5-4.9 6.9-1z"/>',
  key: '<circle cx="7.5" cy="15.5" r="4.5"/><path d="m10.7 12.3 9.8-9.8M17 6l3 3M14.5 8.5l2 2"/>',
  heart: '<path d="M19 14c1.5-1.5 3-3.2 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.8 0-3 .5-4.5 2-1.5-1.5-2.7-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4 3 5.5l7 7z"/>',
  bolt: '<path d="M13 2 3 14h9l-1 8 10-12h-9z"/>',
  eye: '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
  camera: '<path d="M14.5 4h-5L7 7H4a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-3z"/><circle cx="12" cy="13" r="3.5"/>',
  scissors: '<circle cx="6" cy="6" r="3"/><circle cx="6" cy="18" r="3"/><path d="M20 4 8.1 15.9M14.5 14.5 20 20M8.1 8.1 12 12"/>',
  feather: '<path d="M20.2 12.2a6 6 0 0 0-8.5-8.5L5 10.5V19h8.5z"/><path d="M16 8 2 22M17.5 15H9"/>',
  chat: '<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>',
  check: '<path d="M20 6 9 17l-5-5"/>',
  lock: '<rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
  gift: '<rect x="3" y="8" width="18" height="4" rx="1"/><path d="M12 8v13M19 12v7a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-7"/><path d="M7.5 8a2.5 2.5 0 0 1 0-5C11 3 12 8 12 8s1-5 4.5-5a2.5 2.5 0 0 1 0 5"/>',
  arrow: '<path d="M5 12h14M13 6l6 6-6 6"/>',
  bulb: '<path d="M9 18h6M10 22h4M12 2a7 7 0 0 0-4 12.7V16h8v-1.3A7 7 0 0 0 12 2z"/>',
  page: '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6M8 13h8M8 17h5"/>',
  flag: '<path d="M4 22V4M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1"/>',
};
const ico = (n) => `<svg viewBox="0 0 24 24">${ICON[n] || ICON.star}</svg>`;

const T = {
  pt: {
    sub_hi: (n) => `Bem-vindo(a) à Garden Studios${n ? `, <b>${n}</b>` : ''}`,
    guide_title: 'Folheto Garden', guide_sub: 'Leia de novo os guias que você já recebeu',
    prog: (a, b) => `${a} de ${b}`,
    kit: 'Kit', guide: 'Folheto', locked: 'Bloqueado', next: 'Agora', done: 'Concluído',
    intro_h: 'Bem-vindo(a) à <em>Garden</em>',
    intro_p: 'Antes de sair pelo mundo, vamos te entregar tudo o que você precisa. Resgate cada kit na ordem, leia o guia rápido e confirme para seguir para o próximo.',
    start: 'Começar',
    in_kit: 'Itens deste kit', in_guide: 'Você vai receber',
    claim: 'Resgatar', claim_guide: 'Receber folheto',
    claim_foot: 'Os itens vão direto para o seu inventário.',
    claim_foot_g: 'Este guia vira uma página do Folheto Garden no seu inventário.',
    got: 'Recebido', about: 'Para que serve', how: 'Como usar', keys: 'Teclas e comandos', confirm: 'Confirmar',
    confirm_foot: 'Leu tudo? Confirme para liberar o próximo.',
    final_h: 'Tudo <em>pronto!</em>',
    final_p: 'Você recebeu todos os kits e guias. Quando quiser reler, use o Folheto Garden no inventário ou digite /guia.',
    finish: 'Concluir', finish_foot: 'Bom jogo! O mundo é seu.',
    err_space: 'Sem espaço ou peso no inventário.', err_items: 'Os itens deste kit não foram encontrados. Avise a equipe.', err_order: 'Resgate as etapas na ordem.', err: 'Não deu certo, tente de novo.',
    t_err: 'Garden Welcome', t_ok: 'Resgatado',
    empty_guide: 'Nenhum guia ainda.', close_foot: 'ESC fecha o folheto',
  },
  en: {
    sub_hi: (n) => `Welcome to Garden Studios${n ? `, <b>${n}</b>` : ''}`,
    guide_title: 'Garden Leaflet', guide_sub: 'Read again the guides you already received',
    prog: (a, b) => `${a} of ${b}`,
    kit: 'Kit', guide: 'Leaflet', locked: 'Locked', next: 'Now', done: 'Done',
    intro_h: 'Welcome to <em>Garden</em>',
    intro_p: "Before heading out into the world, we'll hand you everything you need. Claim each kit in order, read the quick guide and confirm to move on to the next one.",
    start: 'Start',
    in_kit: 'Items in this kit', in_guide: "You'll receive",
    claim: 'Claim', claim_guide: 'Get leaflet',
    claim_foot: 'The items go straight to your inventory.',
    claim_foot_g: 'This guide becomes a page of the Garden Leaflet in your inventory.',
    got: 'Received', about: 'What it is for', how: 'How to use', keys: 'Keys and commands', confirm: 'Confirm',
    confirm_foot: 'Read it all? Confirm to unlock the next one.',
    final_h: 'All <em>set!</em>',
    final_p: 'You received every kit and guide. To read them again, use the Garden Leaflet in your inventory or type /guia.',
    finish: 'Finish', finish_foot: 'Have fun! The world is yours.',
    err_space: 'Not enough inventory space or weight.', err_items: 'This kit items were not found. Tell the team.', err_order: 'Claim the steps in order.', err: 'Something went wrong, try again.',
    t_err: 'Garden Welcome', t_ok: 'Claimed',
    empty_guide: 'No guides yet.', close_foot: 'ESC closes the leaflet',
  },
};

const S = { mode: null, d: null, lang: 'pt', view: 'intro', cur: 0, sel: 0, busy: false };
const t = (k, ...a) => { const v = (T[S.lang] || T.pt)[k]; return typeof v === 'function' ? v(...a) : v; };
const L = (o) => (o && typeof o === 'object') ? (o[S.lang] || o.pt || o.en || '') : (o || '');
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

function toast(title, msg, type) {
  const el = document.createElement('div');
  el.className = 'toast ' + (type || '');
  el.innerHTML = `<b>${esc(title)}</b><span>${esc(msg)}</span>`;
  $('toasts').appendChild(el);
  setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 350); }, 3500);
}

const steps = () => (S.mode === 'guide' ? S.d.pages : S.d.steps) || [];
const doneCount = () => steps().filter(s => s.done).length;
const firstOpen = () => { const i = steps().findIndex(s => !s.done); return i < 0 ? steps().length : i; };

// ---------------------------------------------------------------- render
function renderHead() {
  $('b-lang').textContent = S.lang.toUpperCase();
  const g = S.mode === 'guide';
  $('b-close').hidden = !g;
  $('h-title').textContent = g ? t('guide_title') : 'Garden Welcome';
  $('h-sub').innerHTML = g ? esc(t('guide_sub')) : t('sub_hi', esc(S.d.name || ''));
  $('prog').hidden = g;
  if (!g) {
    const n = steps().length, a = doneCount();
    $('prog-b').style.width = (n ? a / n * 100 : 0) + '%';
    $('prog-t').textContent = t('prog', a, n);
  }
}

function renderSteps() {
  const g = S.mode === 'guide';
  const open = firstOpen();
  $('steps').innerHTML = steps().map((s, i) => {
    let cls = 'st', mk = '', small = s.type === 'kit' ? t('kit') : t('guide');
    if (g) { cls += ' click' + (i === S.sel ? ' sel' : ''); }
    else if (s.done) { cls += ' ok'; mk = ico('check'); small = t('done'); }
    else if (i === open && S.view !== 'intro') { cls += ' cur'; mk = ico('arrow'); small = t('next'); }
    else { cls += ' lock'; mk = ico('lock'); }
    return `<button class="${cls}" data-i="${i}"><span class="ic">${ico(s.icon)}</span><span class="tx"><b>${esc(L(s.title))}</b><small>${esc(small)}</small></span><span class="mk">${mk}</span></button>`;
  }).join('');
  if (g) $('steps').querySelectorAll('.st').forEach(b => b.onclick = () => { S.sel = +b.dataset.i; render(); });
  const on = $('steps').querySelector('.st.cur, .st.sel');
  if (on) on.scrollIntoView({ block: 'nearest' });
}

const itemsHTML = (items, got, sm) => `<div class="items${got ? ' got' : ''}${sm ? ' sm' : ''}">${(items || []).map(it =>
  `<div class="it"><img src="${esc((S.d.img || '') + it.image)}" onerror="this.style.visibility='hidden'"><span>${esc(it.label)}</span>${it.amount > 1 ? `<i>x${it.amount}</i>` : ''}</div>`).join('')}</div>`;

const headHTML = (s, tag) => `<div class="v-head"><span class="big">${ico(s.icon)}</span><div><div class="tag">${esc(tag)}</div><h2>${esc(L(s.title))}</h2><p>${esc(L(s.desc))}</p></div></div>`;

function cardHTML(s, withItems) {
  const c = s.card || {};
  let h = headHTML(s, s.type === 'kit' ? t('kit') : t('guide'));
  if (withItems && s.items && s.items.length) h += `<h3>${esc(t('got'))}</h3>` + itemsHTML(s.items, true, true);
  if (c.about) h += `<h3>${esc(t('about'))}</h3><p class="about">${esc(L(c.about))}</p>`;
  if (c.how && c.how.length) h += `<h3>${esc(t('how'))}</h3><div class="how">${c.how.map((x, i) =>
    `<div><i>${i + 1}</i><span>${ico(x.icon)}</span><p>${esc(L(x.text))}</p></div>`).join('')}</div>`;
  if (c.keys && c.keys.length) h += `<h3>${esc(t('keys'))}</h3><div class="keys">${c.keys.map(k =>
    `<div><kbd>${esc(L(k.key))}</kbd><span>${esc(L(k.text))}</span></div>`).join('')}</div>`;
  if (c.tip) h += `<div class="tip">${ico('bulb')}<p>${esc(L(c.tip))}</p></div>`;
  return h;
}

function renderView() {
  const v = $('view');
  if (S.mode === 'guide') {
    const s = steps()[S.sel];
    v.innerHTML = s ? `<div class="v-scroll">${cardHTML(s, false)}</div><div class="v-foot"><p>${esc(t('close_foot'))}</p></div>`
      : `<div class="hero"><p>${esc(t('empty_guide'))}</p></div>`;
    return;
  }
  if (S.view === 'intro') {
    const chips = steps().map(s => `<span>${ico(s.icon)}${esc(L(s.title))}</span>`).join('');
    v.innerHTML = `<div class="hero"><span class="logo"><img src="img/g-white.png"></span><h2>${t('intro_h')}</h2><p>${esc(t('intro_p'))}</p><div class="chips">${chips}</div>
      <button class="btn cy" id="b-go">${esc(t('start'))}${ico('arrow')}</button></div>`;
    $('b-go').onclick = () => { S.view = 'kit'; S.cur = firstOpen(); render(); };
    return;
  }
  if (S.view === 'final') {
    v.innerHTML = `<div class="hero"><span class="logo"><img src="img/g-white.png"></span><h2>${t('final_h')}</h2><p>${esc(t('final_p'))}</p></div>
      <div class="v-foot"><p>${esc(t('finish_foot'))}</p><button class="btn cy" id="b-fin">${ico('flag')}${esc(t('finish'))}</button></div>`;
    $('b-fin').onclick = finish;
    return;
  }
  const s = steps()[S.cur];
  if (!s) { S.view = 'final'; return renderView(); }
  if (S.view === 'kit') {
    const g = s.type === 'guide';
    const ab = s.card && s.card.about ? `<h3>${esc(t('about'))}</h3><p class="about">${esc(L(s.card.about))}</p>` : '';
    v.innerHTML = `<div class="v-scroll">${headHTML(s, g ? t('guide') : t('kit'))}${ab}<h3>${esc(g ? t('in_guide') : t('in_kit'))}</h3>${itemsHTML(s.items)}</div>
      <div class="v-foot"><p>${esc(g ? t('claim_foot_g') : t('claim_foot'))}</p><button class="btn" id="b-claim">${ico(g ? 'page' : 'gift')}${esc(g ? t('claim_guide') : t('claim'))}</button></div>`;
    $('b-claim').onclick = claim;
  } else {
    v.innerHTML = `<div class="v-scroll">${cardHTML(s, true)}</div>
      <div class="v-foot"><p>${esc(t('confirm_foot'))}</p><button class="btn cy" id="b-ok">${ico('check')}${esc(t('confirm'))}</button></div>`;
    $('b-ok').onclick = confirmStep;
  }
}

function render() { renderHead(); renderSteps(); renderView(); }

// ---------------------------------------------------------------- ações
async function claim() {
  if (S.busy) return;
  const s = steps()[S.cur];
  S.busy = true; $('b-claim').disabled = true;
  const r = await post('claim', { id: s.id });
  S.busy = false;
  if (!r || !r.ok) {
    toast(t('t_err'), t(r && r.err === 'space' ? 'err_space' : r && r.err === 'items' ? 'err_items' : r && r.err === 'order' ? 'err_order' : 'err'), 'error');
    const b = $('b-claim'); if (b) b.disabled = false;
    return;
  }
  s.claimed = true;
  S.view = 'card';
  render();
}

async function confirmStep() {
  if (S.busy) return;
  const s = steps()[S.cur];
  S.busy = true; $('b-ok').disabled = true;
  const r = await post('confirm', { id: s.id });
  S.busy = false;
  if (!r || !r.ok) { toast(t('t_err'), t('err'), 'error'); const b = $('b-ok'); if (b) b.disabled = false; return; }
  s.done = true; s.claimed = false;
  S.cur = firstOpen();
  S.view = S.cur >= steps().length ? 'final' : 'kit';
  render();
}

async function finish() {
  if (S.busy) return;
  S.busy = true; $('b-fin').disabled = true;
  const r = await post('finish');
  S.busy = false;
  if (!r || !r.ok) { toast(t('t_err'), t('err'), 'error'); const b = $('b-fin'); if (b) b.disabled = false; return; }
  hide();
}

function hide() { $('app').classList.add('hidden'); S.mode = null; }

$('b-lang').onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); };
$('b-close').onclick = () => { if (S.mode === 'guide') { hide(); post('guideClose'); } };
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' && S.mode === 'guide') { hide(); post('guideClose'); }
});

window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') {
    S.mode = 'welcome'; S.d = m.data; S.lang = m.data.lang || 'pt'; S.busy = false;
    const st = steps();
    const ci = st.findIndex(s => s.claimed && !s.done);
    if (ci >= 0) { S.cur = ci; S.view = 'card'; }
    else if (doneCount() === 0) { S.view = 'intro'; S.cur = 0; }
    else { S.cur = firstOpen(); S.view = S.cur >= st.length ? 'final' : 'kit'; }
    $('app').classList.remove('hidden');
    render();
  } else if (m.action === 'guide') {
    S.mode = 'guide'; S.d = m.data; S.lang = m.data.lang || 'pt'; S.sel = 0;
    $('app').classList.remove('hidden');
    render();
  } else if (m.action === 'guideClose') {
    if (S.mode === 'guide') hide();
  }
});
