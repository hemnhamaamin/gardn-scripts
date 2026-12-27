// Garden-Fishing · NUI
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Fishing';
const post = (n, d = {}) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d) }).then(r => r.json()).catch(() => ({}));
const $ = s => document.querySelector(s);
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const FB = 'data:image/svg+xml;utf8,' + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><text x="20" y="27" font-size="22" text-anchor="middle">🐟</text></svg>');
window.gfFb = el => { el.onerror = null; el.src = FB; };

const T = {
  pt: { big: 'Pesca', totalBuy: 'Total', c_rod: 'Varas', c_bait: 'Iscas naturais', c_lure: 'Iscas artificiais', bigsub: 'peixaria', vsub: 'Varas, iscas e compra de peixe.', close: 'Fechar', all: 'Tudo', fish_n: n => `${n} peixe(s)`, unit: 'cada', qtyL: 'Quantidade', pick: 'Escolha um item pra ver os detalhes.', pickFish: 'Escolha um peixe pra vender ou venda tudo de uma vez.', sellOne: 'Vender este', perKg: 'kg', sizes: 'Tamanho', title: 'Loja de Pesca', money: 'Dinheiro', buy: 'Comprar', sell: 'Vender', rod: 'Varas', bait: 'Iscas naturais', lure: 'Iscas artificiais',
        buyBtn: 'Comprar', sellBtn: 'Vender', sellAll: 'Vender tudo', total: 'Total dos peixes', weight: 'Peso', none: 'Você não tem peixes pra vender.',
        buy_ok: (a, n) => `Você comprou ${a}x ${n}`, sell_ok: (c, t) => `Você vendeu ${c} peixe(s) por $${t.toFixed(2)}`,
        no_money: 'Dinheiro insuficiente', inv_full: 'Sem espaço no inventário', nothing: 'Nada pra vender', too_far: 'Você está longe da loja', err: 'Não deu certo',
        fishing: 'Pesca', tension: 'Puxando a linha', st_nobait: 'Sem isca na vara', st_ready: 'Pronto pra pescar', st_wait: 'Esperando o peixe morder…',
        st_fight: 'Peixe fisgado! Puxando a linha…', st_struggle: 'Ele está brigando, solte a linha!', bait: 'Isca',
        k_usebait: 'Escolher a isca', k_pick: 'Trocar a isca', pick_title: 'Iscas', pick_cur: 'Na vara', pick_none: 'Sem isca na vara', pick_empty: 'Você não tem iscas. Compre na loja de pesca.', pick_tip: 'Clique pra pôr na vara · a antiga volta pra bolsa', pick_close: 'fechar', pick_have: 'na bolsa', bait_same: 'Essa isca já está na vara.', bait_busy: 'Peixe fisgado! Troque a isca depois.', k_prepare: 'Preparar a vara', k_cast: 'Arremessar', k_lure: 'Recolher a isca', k_reset: 'Recomeçar arremesso',
        k_reel: 'Puxar o peixe', k_rod: 'Levantar a vara', k_steer: 'Guiar pro lado', k_keep: 'Guardar o peixe', k_release: 'Soltar o peixe',
        line_snap: 'A linha arrebentou! O peixe fugiu.', released: 'Você soltou o peixe.', catch_fail: 'Não deu pra guardar esse peixe.',
        already: 'Você já está pescando.', need_rod: 'Equipe a vara de pescar primeiro.', bait_on: b => `Isca colocada: ${b}`, caught: (n, kg, s) => `Você pescou ${n} ${s} (${kg} kg)`, line_broke: 'A linha arrebentou! O peixe escapou.', bait_kept: 'A isca continua na vara.', bait_gone: 'A isca acabou.' },
  en: { big: 'Fishing', totalBuy: 'Total', c_rod: 'Rods', c_bait: 'Natural bait', c_lure: 'Lures', bigsub: 'tackle & fish', vsub: 'Rods, bait and fish buyer.', close: 'Close', all: 'All', fish_n: n => `${n} fish`, unit: 'each', qtyL: 'Quantity', pick: 'Pick an item to see the details.', pickFish: 'Pick a fish to sell or sell them all at once.', sellOne: 'Sell this one', perKg: 'kg', sizes: 'Size', title: 'Fishing Shop', money: 'Money', buy: 'Buy', sell: 'Sell', rod: 'Rods', bait: 'Natural bait', lure: 'Lures',
        buyBtn: 'Buy', sellBtn: 'Sell', sellAll: 'Sell all', total: 'Fish total', weight: 'Weight', none: 'You have no fish to sell.',
        buy_ok: (a, n) => `You bought ${a}x ${n}`, sell_ok: (c, t) => `You sold ${c} fish for $${t.toFixed(2)}`,
        no_money: 'Not enough money', inv_full: 'No room in your inventory', nothing: 'Nothing to sell', too_far: 'You are too far from the shop', err: 'Something went wrong',
        fishing: 'Fishing', tension: 'Reeling in', st_nobait: 'No bait on the rod', st_ready: 'Ready to fish', st_wait: 'Waiting for a bite…',
        st_fight: 'Fish on! Reeling in…', st_struggle: "It's fighting, ease off!", bait: 'Bait',
        k_usebait: 'Pick a bait', k_pick: 'Swap bait', pick_title: 'Bait', pick_cur: 'On the hook', pick_none: 'No bait on the hook', pick_empty: 'You have no bait. Buy some at the fishing shop.', pick_tip: 'Click to put it on the hook · the old one goes back to your bag', pick_close: 'close', pick_have: 'in your bag', bait_same: 'That bait is already on the hook.', bait_busy: 'Fish on! Swap the bait later.', k_prepare: 'Ready the rod', k_cast: 'Cast', k_lure: 'Reel the lure', k_reset: 'Reset cast',
        k_reel: 'Reel in', k_rod: 'Raise the rod', k_steer: 'Steer sideways', k_keep: 'Keep the fish', k_release: 'Release the fish',
        line_snap: 'The line snapped! The fish got away.', released: 'You released the fish.', catch_fail: "Couldn't keep that fish.",
        already: 'You are already fishing.', need_rod: 'Equip the fishing rod first.', bait_on: b => `Bait on: ${b}`, caught: (n, kg, s) => `You caught a ${n} ${s} (${kg} kg)`, line_broke: 'The line snapped! The fish got away.', bait_kept: 'The bait is still on the hook.', bait_gone: 'The bait is used up.' },
};

let S = { lang: 'pt', shop: [], sell: [], money: 0, img: '', fishNames: {}, baitNames: {}, tab: 'buy', cat: 'all', sel: null, qty: 1, mode: 'loja' };
try { const l = localStorage.getItem('gfish_lang'); if (l) S.lang = l; } catch (e) {}
const t = k => (T[S.lang] || T.pt)[k];
const nm = o => (o && (o[S.lang] || o.pt)) || '';
const money = n => '$' + Number(n || 0).toFixed(2);
const img = f => `<img src="${esc(S.img + f)}" onerror="gfFb(this)">`;
const IC = {
  cart: '<svg viewBox="0 0 24 24"><circle cx="9" cy="20" r="1.4"/><circle cx="18" cy="20" r="1.4"/><path d="M2.5 3.5h2.6l2.2 11.2a1.6 1.6 0 0 0 1.6 1.3h8.6a1.6 1.6 0 0 0 1.6-1.2l1.5-6.8H6"/></svg>',
  coin: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8.5"/><path d="M14.8 9.2c-.5-.9-1.6-1.4-2.8-1.4-1.6 0-2.8.8-2.8 2.1 0 2.9 5.8 1.5 5.8 4.3 0 1.3-1.2 2.1-2.9 2.1-1.3 0-2.4-.5-2.9-1.5M12 6.5v1.3M12 16.6v1.2"/></svg>',
  fish: '<svg viewBox="0 0 24 24"><path d="M6.5 12c.94-3.46 4.94-6 8.5-6 3.56 0 6.06 2.54 7 6-.94 3.47-3.44 6-7 6s-7.56-2.53-8.5-6Z"/><path d="M18 12v.5M7 10.67C7 8 5.58 5.97 2.73 5.5c-1 1.5-1 5 .23 6.5-1.24 1.5-1.24 5-.23 6.5C5.58 18.03 7 16 7 13.33"/></svg>',
};
const stars = n => '★'.repeat(n || 1) + '☆'.repeat(Math.max(0, 3 - (n || 1)));

function i18n() {
  document.querySelectorAll('#shop [data-t], #admin [data-t]').forEach(el => { const v = el.closest('#admin') ? at(el.dataset.t) : t(el.dataset.t); if (typeof v === 'string') el.textContent = v; });
  document.querySelectorAll('.lang button').forEach(b => b.classList.toggle('on', b.dataset.l === S.lang));
  document.documentElement.lang = S.lang;
}
function toast(msg, kind) {
  const el = document.createElement('div'); el.className = 'toast ' + (kind || ''); el.textContent = msg;
  $('#toasts').appendChild(el); setTimeout(() => el.remove(), 2800);
}
function resMsg(r) {
  if (r.ok && r.code === 'buy_ok') { const s = S.shop.find(x => x.item === r.item); return t('buy_ok')(r.amount, s ? nm(s.name) : r.item); }
  if (r.ok && r.code === 'sell_ok') return t('sell_ok')(r.count, r.total);
  return t(r.code) || t('err');
}
const fishTotal = () => S.sell.reduce((a, f) => a + f.price * f.amount, 0);
const fishCount = () => S.sell.reduce((a, f) => a + (f.amount || 1), 0);

function renderShop() {
  i18n();
  $('#money').textContent = money(S.money);
  const tabs = [];
  if (S.mode !== 'peixe') tabs.push(['buy', IC.cart, t('buy'), S.shop.length]);
  tabs.push(['sell', IC.coin, t('sell'), fishCount()]);
  $('#stabs').innerHTML = tabs.map(([id, ic, lb, n]) => `<button class="${S.tab === id ? 'on' : ''}" data-tab="${id}">${ic}${esc(lb)}<small>${n}</small></button>`).join('');
  $('#lim2').innerHTML = S.tab === 'sell' ? `${esc(t('total'))} <b>${money(fishTotal())}</b>` : '';
  const grid = $('#grid'), keep = grid.scrollTop;
  if (S.tab === 'buy') {
    const cats = ['all', ...['rod', 'bait', 'lure'].filter(c => S.shop.some(s => s.cat === c))];
    $('#fchips').innerHTML = cats.map(c => `<button class="${S.cat === c ? 'on' : ''}" data-cat="${c}">${esc(c === 'all' ? t('all') : t('c_' + c))}</button>`).join('');
    $('#fchips').hidden = false;
    const items = S.shop.filter(s => S.cat === 'all' || s.cat === S.cat);
    grid.innerHTML = items.length ? items.map(s => `<button class="card ${S.sel === s.item ? 'on' : ''}" data-sel="${esc(s.item)}">
        <i class="ct">${esc(t('c_' + s.cat) || '')}</i>${img(s.image)}<span>${esc(nm(s.name))}</span><small class="pr">${money(s.price)}</small></button>`).join('')
      : `<div class="cards-empty">—</div>`;
  } else {
    $('#fchips').hidden = true;
    grid.innerHTML = S.sell.length ? S.sell.map(f => `<button class="card ${String(S.sel) === String(f.slot) ? 'on' : ''}" data-sel="${esc(f.slot)}">
        <i class="ct">${stars(f.stars)}</i>${f.amount > 1 ? `<i class="fn">×${f.amount}</i>` : ''}${img(f.image)}<span>${esc(nm(S.fishNames[f.item]) || f.item)}</span><small class="pr">${Number(f.weight).toFixed(2)} kg · ${money(f.price * f.amount)}</small></button>`).join('')
      : `<div class="cards-empty">${esc(t('none'))}</div>`;
  }
  grid.scrollTop = keep;
  renderDetail();
}
function renderDetail() {
  const D = $('#detail');
  if (S.tab === 'buy') {
    const s = S.shop.find(x => x.item === S.sel);
    if (!s) { D.innerHTML = `<small class="k">${esc(t('title'))}</small><p class="d">${esc(t('pick'))}</p>`; return; }
    const isRod = s.cat === 'rod'; if (isRod) S.qty = 1;
    const tot = s.price * S.qty, poor = (S.money || 0) < tot;
    D.innerHTML = `<small class="k">${esc(t('c_' + s.cat))}</small><h2>${esc(nm(s.name))}</h2>
      <div class="bigimg">${img(s.image)}</div>
      <div class="row"><span class="chip">${money(s.price)} ${esc(t('unit'))}</span></div>
      ${isRod ? '' : `<small class="k">${esc(t('qtyL'))}</small><div class="qty"><button data-q="-1">−</button><div>${S.qty}</div><button data-q="1">+</button></div>`}
      <div class="tot"><span>${esc(t('totalBuy'))}</span><b>${money(tot)}</b></div>
      ${poor ? `<p class="d bad">${esc(t('no_money'))}</p>` : ''}
      <button class="go" data-buy ${poor ? 'disabled' : ''}>${IC.cart}${esc(t('buyBtn'))}</button>`;
  } else {
    const total = fishTotal();
    const f = S.sell.find(x => String(x.slot) === String(S.sel));
    const one = f ? `<small class="k">${esc(t('sell'))}</small><h2>${esc(nm(S.fishNames[f.item]) || f.item)}</h2>
      <div class="bigimg">${img(f.image)}</div>
      <div class="row"><span class="chip">${stars(f.stars)}</span><span class="chip">${esc(t('weight'))} ${Number(f.weight).toFixed(2)} kg</span>${f.amount > 1 ? `<span class="chip">×${f.amount}</span>` : ''}</div>
      <div class="tot"><span>${esc(t('sellBtn'))}</span><b>${money(f.price * f.amount)}</b></div>
      <button class="go" data-sell="${esc(f.slot)}">${IC.coin}${esc(t('sellOne'))}</button>`
      : `<small class="k">${esc(t('sell'))}</small><p class="d">${esc(S.sell.length ? t('pickFish') : t('none'))}</p>`;
    D.innerHTML = one + (S.sell.length ? `<div class="sep"></div><div class="tot"><span>${esc(t('total'))} · ${esc(t('fish_n')(fishCount()))}</span><b>${money(total)}</b></div>
      <button class="go g" data-sell="all">${IC.fish}${esc(t('sellAll'))}</button>` : '');
  }
}

document.addEventListener('click', async e => {
  if ($('#shop').classList.contains('hidden')) return;
  const tb = e.target.closest('[data-tab]'); if (tb) { S.tab = tb.dataset.tab; S.sel = null; S.qty = 1; renderShop(); return; }
  const c = e.target.closest('[data-cat]'); if (c) { S.cat = c.dataset.cat; renderShop(); return; }
  const sl = e.target.closest('[data-sel]'); if (sl) { S.sel = sl.dataset.sel; S.qty = 1; renderShop(); return; }
  const q = e.target.closest('[data-q]'); if (q) { S.qty = Math.max(1, Math.min(50, S.qty + Number(q.dataset.q))); renderDetail(); return; }
  const l = e.target.closest('#shop .lang button');
  if (l) { S.lang = l.dataset.l; try { localStorage.setItem('gfish_lang', S.lang); } catch (er) {} post('setLang', { lang: S.lang }); renderShop(); return; }
  if (e.target.closest('[data-buy]')) {
    const r = await post('buy', { item: S.sel, amount: S.qty });
    if (r.money !== undefined) S.money = r.money;
    toast(resMsg(r), r.ok ? 'good' : 'bad'); renderShop(); return;
  }
  const s = e.target.closest('[data-sell]');
  if (s) {
    const r = await post('sell', { slot: s.dataset.sell });
    if (r.money !== undefined) S.money = r.money;
    if (r.sell) S.sell = r.sell;
    if (!S.sell.find(x => String(x.slot) === String(S.sel))) S.sel = null;
    toast(resMsg(r), r.ok ? 'good' : 'bad'); renderShop(); return;
  }
});
document.addEventListener('click', e => {
  const b = e.target.closest('[data-bait]'); if (b) { post('baitPick', { item: b.dataset.bait }); return; }
  if (e.target.closest('#bpclose')) post('baitClose');
});
document.addEventListener('keydown', e => {
  if (!$('#baitpick').classList.contains('hidden') && (e.key === 'Escape' || e.key.toUpperCase() === (S.baitKey || 'U'))) { post('baitClose'); return; }
  if (e.key !== 'Escape') return;
  if (!$('#admin').classList.contains('hidden')) { post('adminClose'); return; }
  if (!$('#shop').classList.contains('hidden')) post('close');
});

/* ---------------- PAINEL CENTRAL /pesca_mestre ---------------- */
const AT = {
  pt: { a_title: 'Pesca · Central', a_sub: 'Lojas, peixarias, peixes e iscas', a_points: 'Lojas', a_fish: 'Peixes', a_shop: 'Preços da loja', a_baits: 'Iscas',
        newHere: 'Cadastrar aqui onde estou', name: 'Nome', namePh: 'Ex.: Peixaria do Porto', mode: 'Tipo', m_loja: 'Loja completa (vende e compra)', m_peixe: 'Peixaria (só compra peixe)',
        npc: 'NPC', blip: 'Ícone no mapa', save: 'Salvar aqui', tp: 'Ir', moveHere: 'Mover pra cá', del: 'Apagar', delSure: 'Clique de novo', cfg: 'config.lua',
        none: 'Nenhuma loja cadastrada ainda. Vá até o balcão e cadastre aqui.', saved: 'Salvo.', deleted: 'Apagado.', perKg: 'por kg', stars: 'estrelas', range: 'Paga de', to: 'até',
        attracts: 'Atrai', cfgNote: 'Preços e peixes ficam no config.lua.', on: 'sim', off: 'não', list: 'Cadastradas' },
  en: { a_title: 'Fishing · Central', a_sub: 'Shops, fish buyers, fish and bait', a_points: 'Shops', a_fish: 'Fish', a_shop: 'Shop prices', a_baits: 'Bait',
        newHere: 'Register here where I stand', name: 'Name', namePh: 'E.g.: Harbor Fish Market', mode: 'Type', m_loja: 'Full shop (sells and buys)', m_peixe: 'Fish buyer (only buys fish)',
        npc: 'NPC', blip: 'Map icon', save: 'Save here', tp: 'Go', moveHere: 'Move here', del: 'Delete', delSure: 'Click again', cfg: 'config.lua',
        none: 'No shops yet. Walk to the counter and register it here.', saved: 'Saved.', deleted: 'Deleted.', perKg: 'per kg', stars: 'stars', range: 'Pays', to: 'to',
        attracts: 'Attracts', cfgNote: 'Prices and fish live in config.lua.', on: 'yes', off: 'no', list: 'Registered' },
};
const at = k => (AT[S.lang] || AT.pt)[k] ?? t(k);
const A = { d: {}, tab: 'points', del: null, ped: true, blip: true };
const atoast = toast;
const AIC = {
  points: '<svg viewBox="0 0 24 24"><path d="M12 21s-6.5-5.6-6.5-11A6.5 6.5 0 0 1 18.5 10c0 5.4-6.5 11-6.5 11Z"/><circle cx="12" cy="10" r="2.3"/></svg>',
  fish: IC.fish, shop: IC.cart,
  baits: '<svg viewBox="0 0 24 24"><path d="M12 3v9a4 4 0 1 1-4-4"/><circle cx="12" cy="3" r="1"/></svg>',
};
function renderAdmin() {
  i18n();
  const d = A.d, P = $('#apane');
  const counts = { points: (d.vendors || []).length, fish: (d.fish || []).length, shop: (d.shop || []).length, baits: (d.baits || []).length };
  $('#aside').innerHTML = ['points', 'fish', 'shop', 'baits'].map(k => `<button class="atab ${A.tab === k ? 'on' : ''}" data-atab="${k}">${AIC[k]}<span>${esc(at('a_' + k))}</span><small>${counts[k]}</small></button>`).join('');
  const sw = (id, on, lb) => `<button class="swl" data-sw="${id}"><i class="sw ${on ? 'on' : ''}"></i>${esc(lb)}</button>`;
  if (A.tab === 'points') {
    const v = (d.vendors || []);
    P.innerHTML = `
      <h3>${esc(at('newHere'))}</h3>
      <div class="form">
        <div class="g2"><label class="f">${esc(at('name'))}<input class="inp" id="aName" maxlength="60" placeholder="${esc(at('namePh'))}"></label>
        <label class="f">${esc(at('mode'))}<select class="inp" id="aMode"><option value="loja">${esc(at('m_loja'))}</option><option value="peixe">${esc(at('m_peixe'))}</option></select></label></div>
        <div class="row">${sw('ped', A.ped, at('npc'))}${sw('blip', A.blip, at('blip'))}<span style="flex:1"></span><button class="btn w" id="aAdd">${esc(at('save'))}</button></div>
      </div>
      <h3>${esc(at('list'))} · ${v.length}</h3>
      <div class="alist">${v.length ? v.map(x => `
        <div class="it">
          <span class="ico">${AIC[x.mode === 'peixe' ? 'fish' : 'shop']}</span>
          <div class="nm"><b>${esc(x.label || '—')}</b><small>${esc(at(x.mode === 'peixe' ? 'm_peixe' : 'm_loja'))} · ${Number(x.x).toFixed(1)}, ${Number(x.y).toFixed(1)}, ${Number(x.z).toFixed(1)}</small></div>
          ${x.id ? `
          <button class="chip ${x.ped ? 'ok' : ''}" data-edit="${x.id}" data-k="ped">${esc(at('npc'))}</button>
          <button class="chip ${x.blip ? 'ok' : ''}" data-edit="${x.id}" data-k="blip">${esc(at('blip'))}</button>
          <button class="chip" data-edit="${x.id}" data-k="mode">${esc(at('mode'))}</button>
          <button class="chip" data-edit="${x.id}" data-k="here">${esc(at('moveHere'))}</button>
          <button class="chip" data-tp="${x.id}">${esc(at('tp'))}</button>
          <button class="chip bad" data-del="${x.id}">${esc(A.del === x.id ? at('delSure') : at('del'))}</button>` : `<span class="chip">${esc(at('cfg'))}</span>`}
        </div>`).join('') : `<div class="cards-empty">${esc(at('none'))}</div>`}</div>`;
  } else if (A.tab === 'fish') {
    P.innerHTML = `<h3>${esc(at('cfgNote'))} · $${Number(d.perKg || 0).toFixed(2)} ${esc(at('perKg'))}</h3><div class="alist">${(d.fish || []).map(f => `
      <div class="it">${img(f.image)}<div class="nm"><b>${esc(nm(f.name) || f.item)}</b><small>${f.kg[0]}–${f.kg[1]} kg · base $${Number(f.base).toFixed(2)}</small></div>
        <span class="pr">${money(f.min)} – ${money(f.max)}</span></div>`).join('')}</div>`;
  } else if (A.tab === 'shop') {
    P.innerHTML = `<h3>${esc(at('cfgNote'))}</h3><div class="alist">${(d.shop || []).map(s => `
      <div class="it">${img(s.image)}<div class="nm"><b>${esc(nm(s.name) || s.item)}</b><small>${esc(t('c_' + s.cat) || s.cat)}</small></div><span class="pr">${money(s.price)}</span></div>`).join('')}</div>`;
  } else {
    const fishName = it => { const f = (d.fish || []).find(x => x.item === it); return f ? nm(f.name) : it; };
    P.innerHTML = `<h3>${esc(at('a_baits'))}</h3><div class="alist">${(d.baits || []).map(b => `
      <div class="it">${img(b.image || b.item + '.png')}<div class="nm"><b>${esc(nm(b.name) || b.item)}</b><small>${esc(at('attracts'))}: ${esc(b.attracts.map(fishName).join(', ') || '—')}</small></div></div>`).join('')}</div>`;
  }
}
document.addEventListener('click', async e => {
  if ($('#admin').classList.contains('hidden')) return;
  const tb = e.target.closest('.atab'); if (tb) { A.tab = tb.dataset.atab; A.del = null; renderAdmin(); return; }
  const swb = e.target.closest('[data-sw]'); if (swb) { A[swb.dataset.sw] = !A[swb.dataset.sw]; swb.querySelector('.sw').classList.toggle('on', A[swb.dataset.sw]); return; }
  const l = e.target.closest('#admin .lang button'); if (l) { S.lang = l.dataset.l; try { localStorage.setItem('gfish_lang', S.lang); } catch (er) {} renderAdmin(); return; }
  if (e.target.closest('#aclose')) { post('adminClose'); return; }
  if (e.target.closest('#aAdd')) {
    const r = await post('adminAdd', { label: $('#aName').value.trim(), mode: $('#aMode').value, ped: A.ped, blip: A.blip });
    if (r && r.vendors) { A.d = r; atoast(at('saved'), 'good'); renderAdmin(); } else atoast(t('err'), 'bad');
    return;
  }
  const ed = e.target.closest('[data-edit]');
  if (ed) {
    const id = Number(ed.dataset.edit), k = ed.dataset.k, v = (A.d.vendors || []).find(x => x.id === id) || {};
    const body = { id };
    if (k === 'ped') body.ped = !v.ped; else if (k === 'blip') body.blip = !v.blip; else if (k === 'mode') body.mode = v.mode === 'peixe' ? 'loja' : 'peixe'; else body.here = true;
    const r = await post('adminEdit', body);
    if (r && r.vendors) { A.d = r; atoast(at('saved'), 'good'); renderAdmin(); }
    return;
  }
  const tp = e.target.closest('[data-tp]'); if (tp) { post('adminTp', { id: Number(tp.dataset.tp) }); return; }
  const dl = e.target.closest('[data-del]');
  if (dl) {
    const id = Number(dl.dataset.del);
    if (A.del !== id) { A.del = id; renderAdmin(); return; }
    A.del = null;
    const r = await post('adminDel', { id });
    if (r && r.vendors) { A.d = r; atoast(at('deleted'), 'good'); renderAdmin(); }
  }
});

/* ---------------- HUD da pescaria + avisos ---------------- */
const ROWS = {
  nobait: [['U', 'k_usebait']],
  ready: [['RMB', 'k_prepare'], ['LMB', 'k_cast'], ['U', 'k_pick']],
  wait: [['CTRL', 'k_lure'], ['SHIFT', 'k_reset'], ['U', 'k_pick']],
  fight: [],
  caught: [['LMB', 'k_keep'], ['RMB', 'k_release']],
};
let FH = { state: 'off', bait: null, data: null };
function renderHud() {
  const el = $('#fishhud');
  if (FH.state === 'off') { el.classList.add('hidden'); return; }
  const d = FH.data || {};
  const danger = false;
  el.className = 'fishhud ' + (FH.state === 'fight' ? (danger ? 'danger' : 'fight') : FH.state === 'caught' ? 'caught' : '');
  $('#fh-t').textContent = t('fishing');
  let sub = t('st_' + FH.state);
  const stars = d.stars ? '★'.repeat(d.stars) + '☆'.repeat(3 - d.stars) : '';
  if (FH.state === 'fight' && stars) sub = `${t('st_fight')} ${stars}`;
  if (FH.state === 'caught') sub = `${nm(S.fishNames[d.item]) || d.item} ${stars} · ${Number(d.kg || 0).toFixed(2)} kg`;
  $('#fh-s').textContent = sub;
  const b = $('#fh-b');
  b.classList.toggle('hidden', !FH.bait || FH.state === 'nobait');
  b.textContent = FH.bait ? `${t('bait')}: ${nm(S.baitNames[FH.bait]) || FH.bait}` : '';
  const ten = $('#fh-ten');
  ten.classList.toggle('hidden', FH.state !== 'fight');
  if (FH.state === 'fight') {
    const p = Math.max(0, Math.min(1, d.progress || 0));
    $('#fh-tv').textContent = (d.left || 0) + 's';
    $('#fh-bar').style.transform = `scaleX(${p})`;
  }
  const rows = (ROWS[FH.state] || []).map(([k, l]) => `<div class="fh-row"><span class="fh-key">${esc(k === 'U' ? (S.baitKey || 'U') : (S.lang === 'en' && k === 'ESPAÇO' ? 'SPACE' : k))}</span><span>${esc(t(l))}</span></div>`).join('');
  if ($('#fh-rows').dataset.k !== FH.state + S.lang) { $('#fh-rows').innerHTML = rows; $('#fh-rows').dataset.k = FH.state + S.lang; }
  el.classList.remove('hidden');
}
function gToast(code, kind, args) {
  args = args || [];
  let msg = t(code), icon = '';
  if (code === 'caught') { const n = +args[2] || 1; msg = t('caught')(nm(S.fishNames[args[0]]) || args[0], Number(args[1]).toFixed(2), '★'.repeat(n) + '☆'.repeat(3 - n)); icon = (S.imgs || {})[args[0]] || args[0] + '.png'; }
  else if (code === 'bait_on') { msg = t('bait_on')(nm(S.baitNames[args[0]]) || args[0]); icon = (S.imgs || {})[args[0]] || args[0] + '.png'; }
  if (typeof msg !== 'string') msg = String(code);
  const el = document.createElement('div');
  el.className = 'gt ' + (kind || '');
  el.innerHTML = (icon && S.img ? `<img src="${esc(S.img + icon)}" onerror="this.remove()">` : '') + `<span>${esc(msg)}</span>`;
  $('#gtoasts').appendChild(el);
  setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 350); }, 4200);
}

window.addEventListener('message', e => {
  const d = e.data || {};
  if (d.action === 'names') {
    S.fishNames = d.fish || S.fishNames; S.baitNames = d.baits || {}; S.img = d.imagePath || S.img; S.baitKey = d.baitKey || S.baitKey; S.imgs = d.imgs || S.imgs || {};
    try { if (!localStorage.getItem('gfish_lang')) S.lang = d.lang || S.lang; } catch (er) { S.lang = d.lang || S.lang; }
    return;
  }
  if (d.action === 'fishhud') { FH = { state: d.show ? d.state : 'off', bait: d.bait, data: d.data }; renderHud(); return; }
  if (d.action === 'toast') { gToast(d.code, d.kind, d.args); return; }
  if (d.action === 'bobber') {
    const bb = $('#bobber');
    if (!d.show) { bb.classList.add('hidden'); return; }
    bb.style.left = (d.x * 100) + '%'; bb.style.top = (d.y * 100) + '%';
    bb.classList.toggle('hooked', !!d.hooked); bb.classList.remove('hidden');
    return;
  }
  if (d.action === 'prompt') {
    const p = $('#prompt');
    if (!d.show) { p.classList.add('hidden'); return; }
    $('#pk').textContent = d.key || 'ALT'; $('#pt').textContent = d.text; $('#ps').textContent = d.sub || '';
    p.style.left = (d.x * 100) + '%'; p.style.top = (d.y * 100) + '%';
    p.classList.remove('hidden');
  } else if (d.action === 'open') {
    try { if (!localStorage.getItem('gfish_lang')) S.lang = d.lang || 'pt'; } catch (er) { S.lang = d.lang || 'pt'; }
    Object.assign(S, { shop: d.shop || [], sell: d.sell || [], money: d.money || 0, img: d.imagePath || '', fishNames: d.fishNames || {}, tab: d.mode === 'peixe' ? 'sell' : 'buy', mode: d.mode || 'loja', sel: null, qty: 1, cat: 'all' });
    $('#vendor').textContent = d.vendor || '';
    post('setLang', { lang: S.lang });
    renderShop();
    $('#shop').classList.remove('hidden');
  } else if (d.action === 'close') {
    $('#shop').classList.add('hidden');
  } else if (d.action === 'admin') {
    try { if (!localStorage.getItem('gfish_lang')) S.lang = d.lang || 'pt'; } catch (er) { S.lang = d.lang || 'pt'; }
    S.img = d.imagePath || S.img; A.d = d.data || {}; A.tab = A.tab || 'points';
    $('#admin').classList.remove('hidden'); renderAdmin();
  } else if (d.action === 'baitpick') {
    const bp = $('#baitpick');
    if (!d.show) { bp.classList.add('hidden'); $('#fishhud').classList.remove('under'); return; }
    document.querySelectorAll('#baitpick [data-t]').forEach(el => el.textContent = t(el.dataset.t));
    const curImg = (d.list || []).find(b => b.item === d.cur);
    $('#bp-cur').innerHTML = d.cur
      ? `${img(curImg ? curImg.image : ((S.imgs || {})[d.cur] || d.cur + '.png'))}<div class="ot"><small>${esc(t('pick_cur'))}</small><b>${esc(nm(S.baitNames[d.cur]) || d.cur)}</b></div>`
      : `<div class="ot"><small>${esc(t('pick_cur'))}</small><b>${esc(t('pick_none'))}</b></div>`;
    const list = d.list || [];
    $('#bp-list').innerHTML = list.length ? list.map(b => `<button class="opt${b.item === d.cur ? ' on' : ''}" data-bait="${esc(b.item)}">${img(b.image).replace('<img', '<img class="oimg"')}<div class="ot"><b>${esc(nm(S.baitNames[b.item]) || b.item)}</b><small>${b.n} ${esc(t('pick_have'))}</small></div><span class="qty-pill">×${b.n}</span></button>`).join('') : `<div class="bp-empty">${esc(t('pick_empty'))}</div>`;
    $('#bp-key').textContent = S.baitKey || 'U';
    bp.classList.remove('hidden');
    $('#fishhud').classList.add('under');
  } else if (d.action === 'adminClose') {
    $('#admin').classList.add('hidden');
  }
});
i18n();
