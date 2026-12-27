/* Garden-Roda · roda de armas (visual da roda das Poses) */
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Roda';
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).catch(() => {});
const ICON = {
  hand: '<svg viewBox="0 0 24 24"><path d="M18 11V6a2 2 0 0 0-4 0v5"/><path d="M14 10V4a2 2 0 0 0-4 0v6"/><path d="M10 10.5V6a2 2 0 0 0-4 0v8"/><path d="M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.86-5.99-2.34l-3.6-3.6a2 2 0 0 1 2.83-2.82L7 15"/></svg>',
  holster: '<svg viewBox="0 0 24 24"><rect x="3" y="7" width="18" height="13" rx="2"/><path d="M8 7V5a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/><path d="M3 13h18"/></svg>',
};
const S = { open: false, slots: [], hov: -1, T: {}, inv: 'rsg-inventory', key: 'TAB', tab: 'weapons', weapons: [], things: [], unarmed: false, ammoKey: 'R' };

function build(m) {
  S.T = m.text || {}; S.inv = m.inv || 'rsg-inventory'; S.key = m.key || 'TAB'; S.ammoKey = m.ammoKey || 'R';
  S.weapons = m.items || []; S.things = m.things || []; S.unarmed = !!m.unarmed;
  S.tab = (m.tab === 'items' && S.things.length) ? 'items' : 'weapons';
  render();
  $('wheel').hidden = false; S.open = true;
}
function setTab(t) {
  if (t === S.tab) return;
  S.tab = t; post('tab', { tab: t }); render();
}
function render() {
  if (S.tab === 'items') {
    S.slots = S.things.map((v) => ({ id: v.id, label: v.label, sub: 'x' + (v.amount || 1), image: v.image, amount: v.amount }));
  } else {
    S.slots = [{ id: 'hands', label: S.T.hands, sub: S.T.handsSub || '', sym: 'hand', active: S.unarmed }]
      .concat(S.weapons.map((v) => ({ id: v.id, label: v.label, sub: v.sub, image: v.image, active: v.active, bag: v.kind === 'satchel', ammo: v.ammo || null })))
      .concat([{ id: 'holster', label: S.T.holster, sub: S.T.holsterSub, sym: 'holster' }]);
  }
  const n = Math.max(S.slots.length, 1), R = 12.2, C = 16.5;
  const el = $('wheel');
  const tabs = `<div class="tabs"><button class="tb${S.tab === 'weapons' ? ' on' : ''}" data-tab="weapons"><kbd>Q</kbd>${esc(S.T.tabWeapons || 'Armas')}</button><button class="tb${S.tab === 'items' ? ' on' : ''}" data-tab="items">${esc(S.T.tabItems || 'Itens')}<kbd>E</kbd></button></div>`;
  el.innerHTML = tabs + `<div class="wh"><div class="ring"></div>${S.slots.map((s, i) => {
    const a = (i / n) * Math.PI * 2 - Math.PI / 2;
    const x = C + Math.cos(a) * R, y = C + Math.sin(a) * R;
    const ico = s.sym ? `<span class="ico sym">${ICON[s.sym]}</span>`
      : `<span class="ico"><img src="nui://${esc(S.inv)}/html/images/${esc(s.image)}" onerror="this.style.visibility='hidden'"></span>`;
    const tag = s.bag ? `<span class="tag">${esc(S.T.satchel || '')}</span>` : (s.amount ? `<span class="tag amt">x${esc(s.amount)}</span>` : '');
    return `<div class="sl8${s.active ? ' active' : ''}${s.bag ? ' bag' : ''}" data-w="${i}" style="left:${x}rem;top:${y}rem"><small>${i + 1}</small>${tag}${ico}<b>${esc(s.label)}</b></div>`;
  }).join('')}<div class="center" id="wc"></div></div><div class="ammo" id="ammo"></div>`;
  el.querySelectorAll('[data-w]').forEach((d) => {
    d.onmouseenter = () => hover(Number(d.dataset.w));
    d.onclick = () => pick(Number(d.dataset.w));
  });
  el.querySelectorAll('[data-tab]').forEach((b) => { b.onclick = () => setTab(b.dataset.tab); });
  S.hov = -1; centerIdle(); renderAmmo();
}
// 29/11: munições da arma (a que está com o mouse em cima; sem nada, a da mão) · R troca
function ammoSlot() {
  if (S.tab !== 'weapons') return null;
  const s = S.slots[S.hov];
  if (s && s.ammo) return s;
  if (S.hov >= 0) return null;
  return S.slots.find((x) => x.active && x.ammo) || null;
}
function renderAmmo() {
  const el = $('ammo'); if (!el) return;
  const s = ammoSlot();
  if (!s) { el.innerHTML = ''; el.hidden = true; return; }
  el.hidden = false;
  el.innerHTML = `<span class="ah"><kbd>${esc(S.ammoKey)}</kbd>${esc(S.T.ammo || 'Munição')} · ${esc(s.label)}</span>` +
    s.ammo.map((a) => `<button class="am${a.cur ? ' on' : ''}" data-am="${esc(a.id)}">${esc(a.label)}<i>${esc(a.n)}</i></button>`).join('');
  el.querySelectorAll('[data-am]').forEach((b) => { b.onclick = (e) => { e.stopPropagation(); setAmmo(s, b.dataset.am); }; });
}
function setAmmo(s, id) {
  if (!s || !s.ammo) return;
  s.ammo.forEach((a) => { a.cur = a.id === id; });
  post('ammo', { id: s.id, ammo: id });
  renderAmmo();
}
function cycleAmmo() {
  const s = ammoSlot(); if (!s) return;
  const i = s.ammo.findIndex((a) => a.cur);
  setAmmo(s, s.ammo[(i + 1) % s.ammo.length].id);
}
function centerIdle() {
  const c = $('wc'); if (!c) return;
  const items = S.tab === 'items';
  const none = items ? !S.slots.length : S.slots.length <= 2;
  const title = none ? (items ? S.T.emptyItems : S.T.empty) : (items ? S.T.items : S.T.title);
  c.innerHTML = `<h2>${esc(title || '')}</h2><small>${esc(S.T.help || '')}</small><kbd>${esc(S.key)}</kbd>`;
}
function hover(i) {
  S.hov = i;
  document.querySelectorAll('.sl8').forEach((d) => d.classList.toggle('hov', Number(d.dataset.w) === i));
  const s = S.slots[i]; const c = $('wc');
  if (c && s) c.innerHTML = `<h2>${esc(s.label)}</h2><small>${esc(s.sub || '')}</small>` + (s.ammo ? `<kbd>${esc(S.ammoKey)} · ${esc(S.T.ammoKey || '')}</kbd>` : '');
  renderAmmo();
}
function pick(i) {
  const s = S.slots[i];
  hide();
  post('pick', { id: s ? s.id : null });
}
function hide() { S.open = false; $('wheel').hidden = true; }

window.addEventListener('message', ({ data: m }) => {
  if (!m) return;
  if (m.action === 'open') build(m);
  else if (m.action === 'release') { if (!S.open) return; if (S.hov >= 0) pick(S.hov); else { hide(); post('tap'); } }
  else if (m.action === 'close') hide();
});
document.addEventListener('mousemove', (e) => {
  if (!S.open) return;
  if (e.target.closest && e.target.closest('#ammo')) return;   // em cima da faixa de munição: não troca a arma
  const dx = e.clientX - innerWidth / 2, dy = e.clientY - innerHeight / 2;
  if (Math.hypot(dx, dy) < 70) { if (S.hov >= 0) { S.hov = -1; document.querySelectorAll('.sl8').forEach((d) => d.classList.remove('hov')); centerIdle(); renderAmmo(); } return; }
  const n = S.slots.length; if (!n) return;
  let a = Math.atan2(dy, dx) + Math.PI / 2; if (a < 0) a += Math.PI * 2;
  const i = Math.round(a / (Math.PI * 2 / n)) % n;
  if (i !== S.hov) hover(i);
});
document.addEventListener('keyup', (e) => { if (S.open && e.key === 'Escape') { hide(); post('close'); } });
document.addEventListener('keydown', (e) => {
  if (!S.open) return;
  const k = e.key.toLowerCase();
  if (k === 'q') setTab('weapons');
  if (k === 'e') setTab('items');
  if (k === (S.ammoKey || 'R').toLowerCase()) cycleAmmo();
});
document.addEventListener('keydown', (e) => { if (S.open && e.key === 'Tab') e.preventDefault(); });
document.addEventListener('contextmenu', (e) => { if (S.open) { e.preventDefault(); hide(); post('close'); } });
let wheelLock = 0;
document.addEventListener('wheel', (e) => {
  if (!S.open) return;
  e.preventDefault();
  if (Date.now() < wheelLock) return; wheelLock = Date.now() + 250;
  setTab(S.tab === 'weapons' ? 'items' : 'weapons');
}, { passive: false });
