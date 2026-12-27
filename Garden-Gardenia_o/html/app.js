// ============================================================================
//  Madame Gardenia · NUI
// ============================================================================
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Gardenia';
const $ = (id) => document.getElementById(id);
const fmt = (v) => Number(v || 0).toFixed(2);
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (name, data) => fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data || {}) }).catch(() => {});

const T = {
  pt: {
    lead: 'Ervas, flores e frutos do campo. A carroça muda de lugar, mas o preço é justo.',
    here: 'Hoje em', tabSell: 'Vender para ela', tabBuy: 'Comprar dela',
    quoteSell: 'Toda flor tem seu preço, querida.', quoteBuy: 'Coisas raras para quem sabe procurar.',
    owned: 'Só o que tenho', pickSell: 'Escolha o que vai vender.', pickBuy: 'Escolha o que vai levar.',
    have: 'Você tem', unitSell: 'Ela paga', unitBuy: 'Preço', total: 'Total',
    sell: 'Vender', buy: 'Comprar', sellAll: 'Vender tudo que ela compra', esc: 'fechar', empty: 'Nada por aqui.',
    all: 'Todos', cats: { herb: 'Ervas e raízes', flower: 'Flores', orchid: 'Orquídeas', berry: 'Frutos e cogumelos', naturalist: 'Naturalista', perfume: 'Perfumaria' },
  },
  en: {
    lead: 'Wild herbs, flowers and berries. The wagon moves around, but the price is fair.',
    here: 'Today at', tabSell: 'Sell to her', tabBuy: 'Buy from her',
    quoteSell: 'Every flower has its price, darling.', quoteBuy: 'Rare things for those who know where to look.',
    owned: 'Only what I have', pickSell: 'Pick what you will sell.', pickBuy: 'Pick what you will take.',
    have: 'You have', unitSell: 'She pays', unitBuy: 'Price', total: 'Total',
    sell: 'Sell', buy: 'Buy', sellAll: 'Sell everything she buys', esc: 'close', empty: 'Nothing here.',
    all: 'All', cats: { herb: 'Herbs & roots', flower: 'Flowers', orchid: 'Orchids', berry: 'Berries & mushrooms', naturalist: 'Naturalist', perfume: 'Perfumery' },
  },
};

const S = { lang: 'pt', tab: 'sell', buys: [], sells: [], cash: 0, cat: 'all', only: false, sel: null, qty: 1, max: 100, money: '$' };
const t = () => T[S.lang] || T.pt;
const list = () => (S.tab === 'sell' ? S.buys : S.sells);
const cur = () => list().find((i) => i.item === S.sel);
const limit = (it) => S.tab === 'sell' ? Math.min(it.owned, S.max) : Math.min(S.max, it.price > 0 ? Math.floor(S.cash / it.price + 1e-6) : S.max);

function applyLang() {
  $('b-lang').textContent = S.lang.toUpperCase();
  $('t-lead').textContent = t().lead;
  $('t-here').textContent = t().here;
  $('t-tab-sell').textContent = t().tabSell;
  $('t-tab-buy').textContent = t().tabBuy;
  $('t-owned').textContent = t().owned;
  $('t-have').textContent = t().have;
  $('t-total').textContent = t().total;
  $('t-sellall').textContent = t().sellAll;
  $('t-esc').textContent = t().esc;
  render();
}

function renderTabs() {
  document.querySelectorAll('.tab').forEach((b) => b.classList.toggle('active', b.dataset.tab === S.tab));
  $('n-sell').textContent = S.buys.filter((i) => i.owned > 0).length;
  $('n-buy').textContent = S.sells.length;
  $('t-quote').textContent = S.tab === 'sell' ? t().quoteSell : t().quoteBuy;
  const cats = [...new Set(list().map((i) => i.cat))];
  if (S.cat !== 'all' && !cats.includes(S.cat)) S.cat = 'all';
  $('chips').innerHTML = [`<button data-cat="all" class="${S.cat === 'all' ? 'on' : ''}">${esc(t().all)}</button>`]
    .concat(cats.map((c) => `<button data-cat="${esc(c)}" class="${S.cat === c ? 'on' : ''}">${esc(t().cats[c] || c)}</button>`)).join('');
  $('chips').querySelectorAll('button').forEach((b) => b.onclick = () => { S.cat = b.dataset.cat; render(); });
  $('btn-sell-all').hidden = S.tab !== 'sell';
}

function renderGrid() {
  const items = list().filter((i) => (S.cat === 'all' || i.cat === S.cat) && (!S.only || i.owned > 0));
  const g = $('grid');
  if (!items.length) { g.innerHTML = `<div class="empty-list">${esc(t().empty)}</div>`; }
  else g.innerHTML = items.map((i) => `<button class="it${S.sel === i.item ? ' sel' : ''}${S.tab === 'sell' && i.owned <= 0 ? ' none' : ''}" data-i="${esc(i.item)}">
      <span class="ow${i.owned > 0 ? ' has' : ''}">x${i.owned}</span>
      <img src="${esc(i.image)}" onerror="this.style.visibility='hidden'">
      <span class="nm">${esc(i.label)}</span><span class="pr">${fmt(i.price)}</span></button>`).join('');
  g.querySelectorAll('.it').forEach((b) => b.onclick = () => select(b.dataset.i));
  const all = S.buys.reduce((s, i) => s + Math.min(i.owned, S.max) * i.price, 0);
  $('all-total').textContent = `${fmt(all)} ${S.money}`;
  $('btn-sell-all').disabled = all <= 0;
}

function renderDetail() {
  const it = cur();
  $('card-empty').hidden = !!it;
  $('card').hidden = !it;
  $('t-pick').textContent = S.tab === 'sell' ? t().pickSell : t().pickBuy;
  if (!it) return;
  const max = limit(it);
  if (S.qty > max) S.qty = max;
  $('d-img').src = it.image;
  $('d-cat').textContent = t().cats[it.cat] || it.cat;
  $('d-name').textContent = it.label;
  $('d-desc').textContent = S.tab === 'buy' ? (it.desc || '') : '';
  $('d-owned').textContent = it.owned;
  $('t-unit').textContent = S.tab === 'sell' ? t().unitSell : t().unitBuy;
  $('d-price').textContent = `${fmt(it.price)} ${S.money}`;
  $('q-input').value = S.qty;
  $('q-range').max = Math.max(max, 1);
  $('q-range').value = S.qty;
  $('q-range').disabled = max <= 0;
  $('d-total').textContent = `${fmt(S.qty * it.price)} ${S.money}`;
  const btn = $('btn-go');
  btn.textContent = S.tab === 'sell' ? t().sell : t().buy;
  btn.className = 'btn' + (S.tab === 'buy' ? ' buy' : '');
  btn.disabled = S.qty <= 0;
}

function render() { renderTabs(); renderGrid(); renderDetail(); }

function select(item) {
  S.sel = item;
  const it = cur();
  S.qty = it && limit(it) > 0 ? 1 : 0;
  render();
}
function setQty(v) {
  const it = cur();
  if (!it) return;
  S.qty = Math.max(0, Math.min(limit(it), Math.floor(Number(v) || 0)));
  renderDetail();
}

$('q-minus').onclick = () => setQty(S.qty - 1);
$('q-plus').onclick = () => setQty(S.qty + 1);
$('q-input').oninput = (e) => setQty(e.target.value);
$('q-range').oninput = (e) => setQty(e.target.value);
$('btn-max').onclick = () => { const it = cur(); if (it) setQty(limit(it)); };
$('btn-go').onclick = () => {
  const it = cur();
  if (!it || S.qty <= 0) return;
  if (S.tab === 'sell') post('sell', { sales: [{ item: it.item, amount: S.qty }] });
  else post('buy', { item: it.item, amount: S.qty });
};
$('btn-sell-all').onclick = () => {
  const sales = S.buys.filter((i) => i.owned > 0).map((i) => ({ item: i.item, amount: Math.min(i.owned, S.max) }));
  if (sales.length) post('sell', { sales });
};
document.querySelectorAll('.tab').forEach((b) => b.onclick = () => { S.tab = b.dataset.tab; S.sel = null; S.cat = 'all'; render(); });
$('only-owned').onchange = (e) => { S.only = e.target.checked; renderGrid(); };
$('b-lang').onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); applyLang(); };

function close() { $('shop').classList.add('hidden'); post('close'); }
$('b-close').onclick = close;
document.addEventListener('keyup', (e) => { if (e.key === 'Escape' && !$('shop').classList.contains('hidden')) close(); });

function toast(kind, text) {
  const el = document.createElement('div');
  el.className = 'toast ' + (kind || '');
  el.textContent = text;
  $('toasts').appendChild(el);
  setTimeout(() => el.classList.add('out'), 3600);
  setTimeout(() => el.remove(), 3950);
}

function load(d) {
  S.buys = d.buys || [];
  S.sells = d.sells || [];
  S.cash = Number(d.cash || 0);
  S.max = d.maxPerTrade || 100;
  S.money = d.moneyLabel || '$';
  $('cash').textContent = fmt(S.cash);
  $('money-label').textContent = S.money;
  $('location').textContent = d.location || '—';
  if (S.sel && !cur()) S.sel = null;
  render();
}

window.addEventListener('message', (e) => {
  const d = e.data || {};
  if (d.action === 'open') {
    S.lang = T[d.lang] ? d.lang : 'pt';
    S.sel = null; S.tab = 'sell'; S.cat = 'all';
    $('shop').classList.remove('hidden');
    load(d);
    applyLang();
  } else if (d.action === 'refresh') {
    load(d);
  } else if (d.action === 'toast') {
    toast(d.kind, d.text);
  }
});
