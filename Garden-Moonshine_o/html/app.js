// ============================================================================
//  Garden Moonshine · NUI
// ============================================================================
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Moonshine';
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const fmt = (v) => Number(v || 0).toFixed(2);
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) })
  .then((r) => r.json()).catch(() => ({}));

const IC = {
  jug: '<path d="M9 3h6M10 3v3l-3 3v11a1 1 0 0 0 1 1h8a1 1 0 0 0 1-1V9l-3-3V3"/><path d="M7 13h10"/>',
  flame: '<path d="M12 22c4 0 7-3 7-7 0-4-3-6-4-10-2 2-3 4-3 6-1-1-2-2-2-4-2 2-5 5-5 8 0 4 3 7 7 7z"/>',
  box: '<path d="M21 8 12 3 3 8v8l9 5 9-5z"/><path d="m3 8 9 5 9-5M12 13v8"/>',
  cart: '<path d="M3 17h13l3-8H6"/><circle cx="8" cy="20" r="1.6"/><circle cx="16" cy="20" r="1.6"/><path d="M3 4h2l1 5"/>',
  glass: '<path d="M6 3h12l-2 17H8z"/><path d="M7 8h10"/>',
  star: '<path d="m12 2 3.1 6.3 6.9 1-5 4.9 1.2 6.8L12 17.8 5.8 21l1.2-6.8-5-4.9 6.9-1z"/>',
  home: '<path d="M3 11 12 3l9 8"/><path d="M5 10v10h14V10"/><path d="M10 20v-6h4v6"/>',
  book: '<path d="M4 19.5V5a2 2 0 0 1 2-2h14v16H6.5A2.5 2.5 0 0 0 4 21.5v-2z"/>',
  users: '<circle cx="9" cy="8" r="3.5"/><path d="M2 21v-1a6 6 0 0 1 12 0v1"/><path d="M16 4a3.5 3.5 0 0 1 0 7M22 21v-1a6 6 0 0 0-4-5.6"/>',
  x: '<path d="M18 6 6 18M6 6l12 12"/>',
  pin: '<path d="M12 22s7-6.2 7-12a7 7 0 0 0-14 0c0 5.8 7 12 7 12z"/><circle cx="12" cy="10" r="2.5"/>',
  check: '<path d="M20 6 9 17l-5-5"/>',
  lock: '<rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
  trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>',
  aim: '<circle cx="12" cy="12" r="8"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>',
  tp: '<path d="M5 12h14M13 6l6 6-6 6"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || ''}</svg>`;
const jug = (c) => `<svg class="jug" viewBox="0 0 24 30"><path d="M8 2h8v3l3 4v17a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V9l3-4z" fill="${esc(c || '#d9d2b8')}" fill-opacity=".85" stroke="#fff" stroke-opacity=".35" stroke-width="1"/><path d="M7 15h10" stroke="#fff" stroke-opacity=".45" stroke-width="1.2"/><rect x="9" y="0.5" width="6" height="2.5" rx="1" fill="#8a6a44"/></svg>`;

const T = {
  pt: {
    ledger: 'Livro do Destilador', level: 'Nível', still: 'Alambique', stock: 'Estoque', deliv: 'Entregas', bar: 'Bar', upgrades: 'Melhorias', shack: 'Cabana',
    owner: 'Dono', quality: 'Qualidade', time: 'Tempo', yield: 'Garrafas', running: 'Destilando', ready: 'Lote pronto!', collect: 'Recolher para o estoque',
    pick: 'Escolha a receita', needs: 'Precisa', mash: 'Mosto', bottles: 'Garrafas vazias', light: 'Acender o fogo', locked: 'Nível', perBottle: 'por garrafa',
    inStock: 'No estoque', inBag: 'Na bolsa', take: 'Pegar', store: 'Guardar', empty: 'Nada aqui.', capacity: 'Capacidade',
    sellStock: 'Vender o estoque', dsc: 'Carregue a carroça com o moonshine e leve até o comprador. Batidas quebram garrafas e a lei pode aparecer no caminho.',
    load: 'Carregar carroça', est: 'Estimado', cooldown: 'Próxima entrega em', min: 'min', delivering: 'Você já está numa entrega.',
    noBar: 'Compre a melhoria Bar Clandestino para abrir o bar do porão.', barOpen: 'Bar aberto ao público', barCash: 'Caixa do bar', collectCash: 'Recolher',
    toBar: 'Levar para o bar', barStock: 'No bar', shot: 'Dose', bottle: 'Garrafa', save: 'Salvar', back: 'Voltar ao estoque', band: 'A banda vende sozinha enquanto o bar estiver aberto.',
    buy: 'Comprar', owned: 'Comprado', req: 'Precisa', theme: 'Decoração', partners: 'Sócios', addPartner: 'Adicionar (ID)', remove: 'Remover', add: 'Adicionar',
    fireT: 'Fogo do alambique', fireP: 'Segure ESPAÇO para atiçar o fogo e mantenha a temperatura na faixa verde.', inZone: 'Na faixa', left: 'Restante',
    mashT: 'Barril de mosto', mashP: 'Aperte ESPAÇO quando o marcador passar pela faixa para mexer no ponto certo.', prepare: 'Preparar mosto', makes: 'Rende',
    supplyT: 'Suprimentos', barT: 'Bar Clandestino', dose: 'Dose', bottleBuy: 'Garrafa', closedBar: 'Nada no balcão agora.',
    buyShack: 'Comprar esta cabana', buyShackP: 'Uma cabana com porão secreto para destilar, guardar o estoque e abrir um bar clandestino.', price: 'Preço',
    book: 'Receitas de Moonshine', base: 'Mosto (base de todas)', wallet: 'Carteira',
    del: 'Entrega', inWagon: 'Suba na carroça', toBuyer: 'até o comprador', value: 'Valor',
    adm: 'Moonshine · Cadastro', bottlesShort: 'garrafas', cooking: 'destilando', admHint: 'Escolha uma cabana à esquerda para cadastrar os pontos com a mira (entrada, saída, alambique, barril, livro, suprimentos, bar, carroça). Use "Importar cabanas do jogo" para criar as 5 cabanas nativas já com entrada e saída.', import: 'Importar cabanas do jogo', newShack: 'Nova cabana', name: 'Nome', preset: 'Interior', none: 'Nenhum (ponto livre)',
    points: 'Pontos', place: 'Mira', move: 'Mover', tp: 'Ir', del2: 'Apagar', blip: 'Blip', prop: 'Prop', label: 'Nome no mapa', buyers: 'Compradores',
    addBuyer: 'Novo comprador com a mira', finish: 'Terminar lote', clearOwner: 'Tirar dono', delShack: 'Apagar cabana', missing: 'não cadastrado',
    giveXp: 'Dar XP (ID, quantidade)', saveShack: 'Salvar', sprite: 'Ícone do blip',
    types: { entrance: 'Entrada', exit: 'Saída (porão)', still: 'Alambique', mash: 'Barril de mosto', ledger: 'Livro', supply: 'Suprimentos', bar: 'Balcão do bar', wagon: 'Carroça', buyer: 'Comprador' },
  },
  en: {
    ledger: "Distiller's Ledger", level: 'Level', still: 'Still', stock: 'Stock', deliv: 'Deliveries', bar: 'Bar', upgrades: 'Upgrades', shack: 'Shack',
    owner: 'Owner', quality: 'Quality', time: 'Time', yield: 'Bottles', running: 'Distilling', ready: 'Batch ready!', collect: 'Collect into stock',
    pick: 'Pick a recipe', needs: 'Needs', mash: 'Mash', bottles: 'Empty bottles', light: 'Light the fire', locked: 'Level', perBottle: 'per bottle',
    inStock: 'In stock', inBag: 'In your bag', take: 'Take', store: 'Store', empty: 'Nothing here.', capacity: 'Capacity',
    sellStock: 'Sell the stock', dsc: 'Load the wagon with moonshine and drive it to the buyer. Crashes break bottles and the law may show up on the way.',
    load: 'Load wagon', est: 'Estimated', cooldown: 'Next delivery in', min: 'min', delivering: 'You are already on a delivery.',
    noBar: 'Buy the Speakeasy Bar upgrade to open the cellar bar.', barOpen: 'Bar open to the public', barCash: 'Bar till', collectCash: 'Collect',
    toBar: 'Move to bar', barStock: 'At the bar', shot: 'Shot', bottle: 'Bottle', save: 'Save', back: 'Back to stock', band: 'The band sells on its own while the bar is open.',
    buy: 'Buy', owned: 'Owned', req: 'Requires', theme: 'Decoration', partners: 'Partners', addPartner: 'Add (ID)', remove: 'Remove', add: 'Add',
    fireT: 'Still fire', fireP: 'Hold SPACE to stoke the fire and keep the temperature in the green band.', inZone: 'In the band', left: 'Left',
    mashT: 'Mash barrel', mashP: 'Press SPACE when the marker crosses the band to stir at the right time.', prepare: 'Prepare mash', makes: 'Makes',
    supplyT: 'Supplies', barT: 'Speakeasy', dose: 'Shot', bottleBuy: 'Bottle', closedBar: 'Nothing at the counter now.',
    buyShack: 'Buy this shack', buyShackP: 'A shack with a secret cellar to distill, keep your stock and open a speakeasy.', price: 'Price',
    book: 'Moonshine Recipes', base: 'Mash (base of all)', wallet: 'Wallet',
    del: 'Delivery', inWagon: 'Get on the wagon', toBuyer: 'to the buyer', value: 'Value',
    adm: 'Moonshine · Setup', bottlesShort: 'bottles', cooking: 'cooking', admHint: 'Pick a shack on the left to place its points with the aim (entrance, exit, still, mash barrel, ledger, supplies, bar, wagon). Use "Import game shacks" to create the 5 native shacks with entrance and exit.', import: 'Import game shacks', newShack: 'New shack', name: 'Name', preset: 'Interior', none: 'None (free point)',
    points: 'Points', place: 'Aim', move: 'Move', tp: 'Go', del2: 'Delete', blip: 'Blip', prop: 'Prop', label: 'Map name', buyers: 'Buyers',
    addBuyer: 'New buyer with the aim', finish: 'Finish batch', clearOwner: 'Remove owner', delShack: 'Delete shack', missing: 'not set',
    giveXp: 'Give XP (ID, amount)', saveShack: 'Save', sprite: 'Blip icon',
    types: { entrance: 'Entrance', exit: 'Exit (cellar)', still: 'Still', mash: 'Mash barrel', ledger: 'Ledger', supply: 'Supplies', bar: 'Bar counter', wagon: 'Wagon', buyer: 'Buyer' },
  },
};
const S = { view: null, d: null, lang: 'pt', tab: 'still', sel: null, admSel: null, game: null };
const t = (k) => (T[S.lang] || T.pt)[k] ?? k;
const L = (o) => (o && typeof o === 'object') ? (o[S.lang] || o.pt || o.en || '') : (o || '');
const img = (f) => (S.d && S.d.img || 'nui://rsg-inventory/html/images/') + f;
const qlab = (q) => L([{ pt: 'Comum', en: 'Standard' }, { pt: 'Forte', en: 'Strong' }, { pt: 'Potente', en: 'Potent' }][(q || 1) - 1]);
const mmss = (s) => `${Math.floor(s / 60)}:${String(Math.floor(s % 60)).padStart(2, '0')}`;

function toast(msg, kind) {
  const el = document.createElement('div');
  el.className = 'toast ' + (kind || '');
  el.textContent = msg;
  $('toasts').appendChild(el);
  setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 320); }, 3800);
}

function header(title, sub, icon) {
  const d = S.d || {};
  const lvl = d.level ? `<span class="chip lvl">${esc(t('level'))} <b>${d.level}</b>${d.need ? `<span class="xpbar" style="width:3.5rem"><i style="width:${Math.min(100, (d.xp / d.need) * 100)}%"></i></span>` : ''}</span>` : '';
  const cash = d.cash != null ? `<span class="chip cash">${esc(t('wallet'))} <b>${fmt(d.cash)}</b></span>` : '';
  return `<div class="head"><span class="sticker">${ic(icon || 'jug')}</span><div class="tt"><h1>${esc(title)}</h1><p>${esc(sub || '')}</p></div>
    <button class="hb" data-a="lang">${S.lang.toUpperCase()}</button><button class="hb x" data-a="close">${ic('x')}</button></div>
    ${lvl || cash ? `<div class="chips">${lvl}${cash}</div>` : ''}`;
}
function bindCommon(root) {
  root.querySelectorAll('[data-a="close"]').forEach((b) => b.onclick = close);
  root.querySelectorAll('[data-a="lang"]').forEach((b) => b.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); });
}
function stepper(id, max, val) {
  return `<span class="step" data-step="${esc(id)}"><button data-s="-">−</button><input type="number" min="1" max="${max}" value="${val || 1}"><button data-s="+">+</button></span>`;
}
function bindSteppers(root) {
  root.querySelectorAll('.step').forEach((s) => {
    const inp = s.querySelector('input');
    const max = Number(inp.max) || 999;
    s.querySelectorAll('button').forEach((b) => b.onclick = () => { inp.value = Math.max(1, Math.min(max, (Number(inp.value) || 1) + (b.dataset.s === '+' ? 1 : -1))); });
  });
}
const stepVal = (root, id) => { const s = root.querySelector(`.step[data-step="${CSS.escape(id)}"] input`); return s ? Math.max(1, Math.floor(Number(s.value) || 1)) : 1; };

async function act(name, payload, tab) {
  const r = await post(name, payload);
  if (r && r.data) { S.d = r.data; if (tab) S.tab = tab; }
  render();
  return r;
}

// ============================================================================ livro do destilador
const TABS = [['still', 'flame'], ['stock', 'box'], ['deliv', 'cart'], ['bar', 'glass'], ['upgrades', 'star'], ['shack', 'home']];

function ledger() {
  const d = S.d;
  const root = $('panel');
  root.className = 'panel';
  root.innerHTML = header(d.name, `${t('owner')}: ${d.owner || '—'}`, 'jug') +
    `<div class="tabs">${TABS.map(([k, i]) => `<button class="tab${S.tab === k ? ' on' : ''}" data-t="${k}">${ic(i)}${esc(t(k))}</button>`).join('')}</div><div class="body" id="lbody"></div>`;
  bindCommon(root);
  root.querySelectorAll('.tab').forEach((b) => b.onclick = () => { S.tab = b.dataset.t; render(); });
  const body = $('lbody');
  ({ still: tabStill, stock: tabStock, deliv: tabDeliv, bar: tabBar, upgrades: tabUpgrades, shack: tabShack }[S.tab] || tabStill)(body, d);
  bindSteppers(body);
}

function needRow(image, label, need, have) {
  const ok = have >= need;
  return `<div class="need ${ok ? 'ok' : 'bad'}"><img src="${esc(img(image))}" onerror="this.style.visibility='hidden'"><span>${esc(label)}</span><b>${have}/${need}</b></div>`;
}

function tabStill(body, d) {
  const kv = `<div class="kv"><div><small>${t('quality')}</small><b>${esc(L(d.quality))}</b></div><div><small>${t('time')}</small><b>${d.minutes} ${t('min')}</b></div><div><small>${t('yield')}</small><b>${d.yield}</b></div></div>`;
  const b = d.batch;
  if (b) {
    const done = b.left <= 0;
    body.innerHTML = kv + `<div class="card"><div class="row">${jug(GR(b.recipe).color)}<div style="flex:1"><b style="font-family:Oswald;font-size:1.2rem;text-transform:uppercase">${esc(L(b.label))}</b><div class="muted" style="font-size:.74rem">${qlab(b.q)} · ${b.yield} ${t('yield').toLowerCase()}</div></div></div>
      <div class="row sp"><span class="muted" style="font-size:.76rem">${done ? esc(t('ready')) : esc(t('running'))}</span><b id="bleft" style="font-family:Oswald">${done ? '✓' : mmss(b.left)}</b></div>
      <div class="prog"><i id="bprog" style="width:${Math.min(100, (1 - b.left / b.total) * 100)}%"></i></div>
      <button class="btn cy full" data-a="collect" ${done ? '' : 'disabled'}>${ic('box')}${esc(t('collect'))}</button></div>`;
    body.querySelector('[data-a="collect"]').onclick = () => act('collect', {}, 'still');
    return;
  }
  const rs = d.recipes || [];
  if (!S.sel || !rs.find((r) => r.id === S.sel && r.unlocked)) S.sel = (rs.find((r) => r.unlocked) || {}).id;
  const r = rs.find((x) => x.id === S.sel);
  let needs = '';
  if (r) {
    needs = needRow('weapon_moonshinejug.png', t('mash'), 1, d.mash) + needRow('generic_bottle.png', t('bottles'), d.yield, d.bottles) +
      r.ingredients.map((i) => needRow(i.image, i.label, i.amount, i.have)).join('');
  }
  const canGo = r && d.mash >= 1 && d.bottles >= d.yield && r.ingredients.every((i) => i.have >= i.amount);
  body.innerHTML = kv + `<h3>${esc(t('pick'))}</h3><div class="recipes">${rs.map((x) => `<button class="rc${x.id === S.sel ? ' sel' : ''}${x.unlocked ? '' : ' lock'}" data-r="${x.id}">${jug(x.color)}<div><b>${esc(L(x.label))}</b><small>${fmt(x.value)} ${t('perBottle')}</small></div>${x.unlocked ? '' : `<span class="lv">${t('locked')} ${x.level}</span>`}</button>`).join('')}</div>
    ${r ? `<h3>${esc(t('needs'))}</h3><div class="needs">${needs}</div><button class="btn fire full" data-a="light" ${canGo ? '' : 'disabled'}>${ic('flame')}${esc(t('light'))}</button>` : ''}`;
  body.querySelectorAll('.rc').forEach((b) => b.onclick = () => { const x = rs.find((y) => y.id === b.dataset.r); if (x && x.unlocked) { S.sel = x.id; render(); } });
  const lb = body.querySelector('[data-a="light"]');
  if (lb) lb.onclick = () => fireGame(d.fireSec || 16).then((score) => act('startBatch', { recipe: S.sel, score }, 'still'));
}
const GR = (id) => ((S.d && S.d.recipes) || []).find((r) => r.id === id) || {};

function tabStock(body, d) {
  const cap = `<div class="cap">${t('capacity')} <div class="prog cy"><i style="width:${Math.min(100, d.stockCount / d.stockMax * 100)}%"></i></div><b>${d.stockCount}/${d.stockMax}</b></div>`;
  const st = (d.stock || []).map((s) => `<div class="li">${jug(s.color).replace('class="jug"', 'class="jug" style="width:1.5rem;height:1.9rem"')}<div class="nm"><b>${esc(L(s.label))}</b><small><span class="q q${s.q}">${qlab(s.q)}</span> · ${fmt(s.value)}</small></div><span class="amt">${s.amount}</span>${stepper('t' + s.key, s.amount)}<button class="btn sm gh" data-take="${esc(s.key)}">${t('take')}</button></div>`).join('');
  const bag = (d.bag || []).map((s) => `<div class="li">${jug(s.color).replace('class="jug"', 'class="jug" style="width:1.5rem;height:1.9rem"')}<div class="nm"><b>${esc(L(s.label))}</b><small><span class="q q${s.q}">${qlab(s.q)}</span></small></div><span class="amt">${s.amount}</span>${stepper('p' + s.item, s.amount)}<button class="btn sm" data-put="${esc(s.item)}">${t('store')}</button></div>`).join('');
  body.innerHTML = cap + `<h3>${t('inStock')}</h3><div class="list">${st || `<div class="empty">${t('empty')}</div>`}</div><h3>${t('inBag')}</h3><div class="list">${bag || `<div class="empty">${t('empty')}</div>`}</div>`;
  body.querySelectorAll('[data-take]').forEach((b) => b.onclick = () => act('stockTake', { key: b.dataset.take, n: stepVal(body, 't' + b.dataset.take) }, 'stock'));
  body.querySelectorAll('[data-put]').forEach((b) => b.onclick = () => act('stockPut', { item: b.dataset.put, n: stepVal(body, 'p' + b.dataset.put) }, 'stock'));
}

function tabDeliv(body, d) {
  const vals = [];
  (d.stock || []).forEach((s) => { for (let i = 0; i < s.amount; i++) vals.push(s.value); });
  vals.sort((a, b) => b - a);
  const est = (n, bonus) => vals.slice(0, n).reduce((a, b) => a + b, 0) * bonus;
  if (!S.size) S.size = (d.sizes[0] || {}).id;
  body.innerHTML = `<div class="card"><b style="font-family:Oswald;font-size:1.1rem;text-transform:uppercase">${t('sellStock')}</b><p class="muted" style="font-size:.76rem;line-height:1.45">${t('dsc')}</p>
    <div class="cap">${t('inStock')} <div class="prog cy"><i style="width:${Math.min(100, d.stockCount / d.stockMax * 100)}%"></i></div><b>${d.stockCount}</b></div></div>
    <div class="sizes">${d.sizes.map((s) => `<button class="sz${S.size === s.id ? ' sel' : ''}${d.stockCount < s.bottles ? ' no' : ''}" data-s="${s.id}"><b>${esc(L(s.label))}</b><small>${s.bottles} ${t('yield').toLowerCase()} · ${s.minutes} ${t('min')}</small><small>×${s.bonus.toFixed(2)}</small><em>${d.stockCount >= s.bottles ? fmt(est(s.bottles, s.bonus)) : '—'}</em></button>`).join('')}</div>
    ${d.cooldown > 0 ? `<div class="empty">${t('cooldown')} ${Math.ceil(d.cooldown / 60)} ${t('min')}</div>` : ''}
    ${d.delivering ? `<div class="empty">${t('delivering')}</div>` : ''}
    <button class="btn cy full" data-a="go" ${(() => { const s = d.sizes.find((x) => x.id === S.size); return s && d.stockCount >= s.bottles && d.cooldown <= 0 && !d.delivering ? '' : 'disabled'; })()}>${ic('cart')}${t('load')}</button>`;
  body.querySelectorAll('.sz').forEach((b) => b.onclick = () => { S.size = b.dataset.s; render(); });
  body.querySelector('[data-a="go"]').onclick = () => post('deliveryStart', { size: S.size });
}

function tabBar(body, d) {
  if (!d.bar) { body.innerHTML = `<div class="empty">${ic('lock')}<br>${t('noBar')}</div>`; return; }
  const bs = (d.barStock || []).map((s) => `<div class="li">${jug(s.color).replace('class="jug"', 'class="jug" style="width:1.5rem;height:1.9rem"')}<div class="nm"><b>${esc(L(s.label))}</b><small><span class="q q${s.q}">${qlab(s.q)}</span> · ${s.amount}x</small></div>
      <label class="f" style="width:4rem">${t('shot')}<input class="inp" data-shot="${esc(s.key)}" value="${fmt(s.shot)}"></label><label class="f" style="width:4.4rem">${t('bottle')}<input class="inp" data-bot="${esc(s.key)}" value="${fmt(s.bottle)}"></label>
      <button class="btn sm gh" data-price="${esc(s.key)}">${t('save')}</button><button class="btn sm gh" data-back="${esc(s.key)}" title="${t('back')}">−1</button></div>`).join('');
  const st = (d.stock || []).map((s) => `<div class="li">${jug(s.color).replace('class="jug"', 'class="jug" style="width:1.5rem;height:1.9rem"')}<div class="nm"><b>${esc(L(s.label))}</b><small><span class="q q${s.q}">${qlab(s.q)}</span></small></div><span class="amt">${s.amount}</span>${stepper('b' + s.key, s.amount)}<button class="btn sm" data-tobar="${esc(s.key)}">${t('toBar')}</button></div>`).join('');
  body.innerHTML = `<div class="card"><div class="row sp"><span class="toggle${d.barOpen ? ' on' : ''}" data-a="toggle"><span></span>${t('barOpen')}</span>
      <div class="row"><span class="chip cash">${t('barCash')} <b>${fmt(d.barCash)}</b></span><button class="btn sm" data-a="cash" ${d.barCash > 0 && d.isOwner ? '' : 'disabled'}>${t('collectCash')}</button></div></div>
      ${d.band ? `<small class="muted">♪ ${t('band')}</small>` : ''}</div>
    <h3>${t('barStock')}</h3><div class="list">${bs || `<div class="empty">${t('empty')}</div>`}</div>
    <h3>${t('inStock')}</h3><div class="list">${st || `<div class="empty">${t('empty')}</div>`}</div>`;
  body.querySelector('[data-a="toggle"]').onclick = () => act('barToggle', {}, 'bar');
  body.querySelector('[data-a="cash"]').onclick = () => act('barCollect', {}, 'bar');
  body.querySelectorAll('[data-price]').forEach((b) => b.onclick = () => {
    const k = b.dataset.price;
    act('barPrice', { key: k, shot: body.querySelector(`[data-shot="${CSS.escape(k)}"]`).value, bottle: body.querySelector(`[data-bot="${CSS.escape(k)}"]`).value }, 'bar');
  });
  body.querySelectorAll('[data-back]').forEach((b) => b.onclick = () => act('barMove', { key: b.dataset.back, n: 1, toBar: false }, 'bar'));
  body.querySelectorAll('[data-tobar]').forEach((b) => b.onclick = () => act('barMove', { key: b.dataset.tobar, n: stepVal(body, 'b' + b.dataset.tobar), toBar: true }, 'bar'));
}

function tabUpgrades(body, d) {
  body.innerHTML = `<div class="list">${(d.upgrades || []).map((u) => `<div class="up${u.owned ? ' own' : ''}"><span class="ic">${ic(u.owned ? 'check' : (u.locked ? 'lock' : 'star'))}</span>
      <div class="nm"><b>${esc(L(u.label))}</b><small>${esc(L(u.desc))}${u.needs ? ` · ${t('req')}: ${esc(L(u.needs))}` : ''} · ${t('level')} ${u.level}</small></div>
      ${u.owned ? `<span class="chip">${t('owned')}</span>` : `<button class="btn sm cy" data-up="${u.id}" ${u.locked || d.level < u.level || !d.isOwner ? 'disabled' : ''}>${fmt(u.price)}</button>`}</div>`).join('')}</div>`;
  body.querySelectorAll('[data-up]').forEach((b) => b.onclick = () => act('upgrade', { id: b.dataset.up }, 'upgrades'));
}

function tabShack(body, d) {
  body.innerHTML = `<h3>${t('theme')}</h3><div class="themes">${(d.themes || []).map((th) => `<button class="th${d.theme === th.id ? ' on' : ''}" data-th="${th.id}" ${d.isOwner ? '' : 'disabled'}>${esc(L(th.label))}</button>`).join('')}</div>
    <small class="muted">${t('price')}: ${fmt(d.themePrice)}</small>
    <h3>${t('partners')} (${(d.partners || []).length}/${d.maxPartners})</h3>
    <div class="list">${(d.partners || []).map((p) => `<div class="li"><span class="ic">${ic('users')}</span><div class="nm"><b>${esc(p.name)}</b></div>${d.isOwner ? `<button class="btn sm gh red" data-rm="${esc(p.cid)}">${t('remove')}</button>` : ''}</div>`).join('') || `<div class="empty">${t('empty')}</div>`}</div>
    ${d.isOwner ? `<div class="row"><input class="inp" id="pid" placeholder="${t('addPartner')}"><button class="btn sm cy" data-a="padd">${t('add')}</button></div>` : ''}`;
  body.querySelectorAll('[data-th]').forEach((b) => b.onclick = () => act('theme', { id: b.dataset.th }, 'shack'));
  body.querySelectorAll('[data-rm]').forEach((b) => b.onclick = () => act('partnerRemove', { cid: b.dataset.rm }, 'shack'));
  const pa = body.querySelector('[data-a="padd"]');
  if (pa) pa.onclick = () => act('partnerAdd', { target: $('pid').value }, 'shack');
}

// ============================================================================ mosto
function mash() {
  const d = S.d;
  const root = $('panel');
  root.className = 'panel';
  const ings = d.mashIngredients || [];
  const can = ings.every((i) => i.have >= i.amount);
  root.innerHTML = header(t('mashT'), d.name, 'jug') + `<div class="body"><div class="card"><div class="row sp"><span class="muted" style="font-size:.78rem">${t('makes')}</span><b style="font-family:Oswald">1× ${t('mash')} (+1 ★)</b></div>
    <div class="needs">${ings.map((i) => needRow(i.image, i.label, i.amount, i.have)).join('')}</div>
    <div class="row sp"><span class="muted" style="font-size:.76rem">${t('mash')}</span><b>${d.mash}</b></div></div>
    <button class="btn cy full" data-a="go" ${can ? '' : 'disabled'}>${ic('jug')}${t('prepare')}</button></div>`;
  bindCommon(root);
  root.querySelector('[data-a="go"]').onclick = () => mashGame(d.mashSec || 14).then((score) => post('craftMash', { score }).then((r) => { if (r && r.data) S.d = r.data; render(); }));
}

// ============================================================================ minigames
function fireGame(seconds) {
  return new Promise((resolve) => {
    $('panel').hidden = true;
    const g = $('game');
    g.hidden = false;
    g.innerHTML = `<h2>${ic('flame')}${t('fireT')}</h2><p>${t('fireP')}</p><div class="therm"><div class="zone" id="fz"></div><div class="needle" id="fn"></div></div>
      <div class="gstats"><span>${t('inZone')} <b id="fs">0%</b></span><span>${t('left')} <b id="fl">${seconds}s</b></span></div>`;
    let temp = 25, zone = 58, heat = false, inT = 0, last = performance.now(), start = last, drift = 0;
    const kd = (e) => { if (e.code === 'Space') { heat = true; e.preventDefault(); } };
    const ku = (e) => { if (e.code === 'Space') heat = false; };
    document.addEventListener('keydown', kd); document.addEventListener('keyup', ku);
    g.onmousedown = () => heat = true; g.onmouseup = () => heat = false;
    const step = (now) => {
      const dt = Math.min(0.05, (now - last) / 1000); last = now;
      temp += (heat ? 34 : -22) * dt + (Math.random() - 0.5) * 6 * dt;
      temp = Math.max(0, Math.min(100, temp));
      drift += dt; zone = 58 + Math.sin(drift * 0.6) * 12;
      const lo = zone - 8, hi = zone + 8;
      const el = (now - start) / 1000;
      if (el > 1.2 && temp >= lo && temp <= hi) inT += dt;
      $('fz').style.left = lo + '%'; $('fz').style.width = (hi - lo) + '%';
      $('fn').style.left = temp + '%';
      const score = Math.min(1, inT / Math.max(1, seconds - 1.2));
      $('fs').textContent = Math.round(score * 100) + '%';
      $('fl').textContent = Math.max(0, Math.ceil(seconds - el)) + 's';
      if (el >= seconds) {
        document.removeEventListener('keydown', kd); document.removeEventListener('keyup', ku);
        g.hidden = true; $('panel').hidden = false;
        return resolve(score);
      }
      requestAnimationFrame(step);
    };
    requestAnimationFrame(step);
  });
}

function mashGame() {
  return new Promise((resolve) => {
    $('panel').hidden = true;
    const g = $('game');
    g.hidden = false;
    const tries = 6;
    g.innerHTML = `<h2>${ic('jug')}${t('mashT')}</h2><p>${t('mashP')}</p><div class="rhythm"><div class="zone"></div><div class="needle" id="mn"></div></div>
      <div class="hits">${'<i></i>'.repeat(tries)}</div>`;
    let pos = 0, dir = 1, speed = 70, hits = 0, n = 0, last = performance.now(), done = false;
    const dots = g.querySelectorAll('.hits i');
    const press = (e) => {
      if (e && e.code && e.code !== 'Space') return;
      if (e) e.preventDefault();
      if (done) return;
      const ok = pos >= 42 && pos <= 58;
      dots[n].className = ok ? 'ok' : 'bad';
      if (ok) hits++;
      n++; speed += 14;
      if (n >= tries) { done = true; finish(); }
    };
    const finish = () => {
      document.removeEventListener('keydown', press);
      setTimeout(() => { g.hidden = true; $('panel').hidden = false; resolve(hits / tries); }, 500);
    };
    document.addEventListener('keydown', press);
    g.onmousedown = () => press();
    const step = (now) => {
      if (done) return;
      const dt = (now - last) / 1000; last = now;
      pos += dir * speed * dt;
      if (pos > 100) { pos = 100; dir = -1; } if (pos < 0) { pos = 0; dir = 1; }
      $('mn').style.left = pos + '%';
      requestAnimationFrame(step);
    };
    requestAnimationFrame(step);
  });
}

// ============================================================================ suprimentos, bar, compra, livro
function supply() {
  const d = S.d;
  const root = $('panel');
  root.className = 'panel';
  root.innerHTML = header(t('supplyT'), '', 'box') + `<div class="body"><div class="list">${(d.items || []).map((i) => `<div class="li"><img src="${esc(img(i.image))}" onerror="this.style.visibility='hidden'"><div class="nm"><b>${esc(i.label)}</b><small>${fmt(i.price)} ${esc(d.money || '')} · x${i.owned}</small></div>${stepper('s' + i.item, 100)}<button class="btn sm cy" data-buy="${esc(i.item)}">${t('buy')}</button></div>`).join('')}</div></div>`;
  bindCommon(root);
  bindSteppers(root);
  root.querySelectorAll('[data-buy]').forEach((b) => b.onclick = () => act('supplyBuy', { item: b.dataset.buy, n: stepVal(root, 's' + b.dataset.buy) }));
}

function barMenu() {
  const d = S.d;
  const root = $('panel');
  root.className = 'panel';
  root.innerHTML = header(t('barT'), d.name, 'glass') + `<div class="body"><div class="list">${(d.items || []).map((i) => `<div class="li">${jug(i.color).replace('class="jug"', 'class="jug" style="width:1.6rem;height:2rem"')}<div class="nm"><b>${esc(L(i.label))}</b><small><span class="q q${i.q}">${qlab(i.q)}</span> · ${i.amount}x</small></div>
      <button class="btn sm cy" data-shot="${esc(i.key)}">${t('dose')} ${fmt(i.shot)}</button><button class="btn sm" data-bot="${esc(i.key)}">${t('bottleBuy')} ${fmt(i.bottle)}</button></div>`).join('') || `<div class="empty">${t('closedBar')}</div>`}</div></div>`;
  bindCommon(root);
  root.querySelectorAll('[data-shot]').forEach((b) => b.onclick = () => act('barBuy', { key: b.dataset.shot, mode: 'shot' }));
  root.querySelectorAll('[data-bot]').forEach((b) => b.onclick = () => act('barBuy', { key: b.dataset.bot, mode: 'bottle' }));
}

function buyShack() {
  const d = S.d;
  const root = $('panel');
  root.className = 'panel';
  root.innerHTML = header(d.name, t('buyShack'), 'home') + `<div class="body"><div class="card"><p style="font-size:.84rem;line-height:1.5;color:var(--soft)">${t('buyShackP')}</p>
    <div class="row sp"><span class="muted">${t('price')}</span><b style="font-family:Oswald;font-size:1.5rem;color:var(--accent2)">${fmt(d.price)}</b></div></div>
    <button class="btn cy full" data-a="buy">${ic('home')}${t('buy')}</button></div>`;
  bindCommon(root);
  root.querySelector('[data-a="buy"]').onclick = () => post('buyShack', { id: d.id });
}

function book() {
  const d = S.d;
  const root = $('panel');
  root.className = 'panel';
  root.innerHTML = header(t('book'), '', 'book') + `<div class="body"><h3>${t('base')}</h3><div class="needs">${(d.mashIngredients || []).map((i) => needRow(i.image, i.label, i.amount, i.have)).join('')}</div>
    ${(d.recipes || []).map((r) => `<div class="card"><div class="row">${jug(r.color)}<div style="flex:1"><b style="font-family:Oswald;font-size:1.05rem;text-transform:uppercase">${esc(L(r.label))}</b><div class="muted" style="font-size:.72rem">${t('level')} ${r.level} · ${fmt(r.value)} ${t('perBottle')}</div></div>${r.unlocked ? ic('check') : ic('lock')}</div>
      ${r.ingredients.length ? `<div class="needs">${r.ingredients.map((i) => needRow(i.image, i.label, i.amount, i.have)).join('')}</div>` : ''}</div>`).join('')}</div>`;
  bindCommon(root);
}

// ============================================================================ admin
const PT_ORDER = ['entrance', 'exit', 'still', 'mash', 'ledger', 'supply', 'bar', 'wagon'];
function admin() {
  const d = S.d;
  const root = $('panel');
  root.className = 'panel wide';
  if (S.admSel == null && d.focus) S.admSel = d.focus;
  const shacks = d.shacks || [];
  const sel = shacks.find((s) => s.id === S.admSel);
  const left = `<button class="btn sm cy full" data-a="import">${t('import')}</button><button class="btn sm gh full" data-a="new">+ ${t('newShack')}</button>
    ${shacks.map((s) => `<button class="sk${S.admSel === s.id ? ' on' : ''}" data-sk="${s.id}"><b>#${s.id} ${esc(s.name)}</b><small>${esc(s.owner || '—')} · ${s.stock} ${esc(t('bottlesShort'))}${s.batch ? ' · ' + esc(t('cooking')) : ''}</small></button>`).join('')}
    <button class="sk${S.admSel === 'buyers' ? ' on' : ''}" data-sk="buyers"><b>${t('buyers')}</b><small>${(d.buyers || []).length}</small></button>`;
  let right = `<div class="empty">${t('admHint')}</div>`;
  if (S.admSel === 'buyers') {
    right = `<h3>${t('buyers')}</h3><button class="btn sm cy" data-place-buyer>${ic('aim')}${t('addBuyer')}</button>
      <div class="pts">${(d.buyers || []).map((p) => ptRow(p)).join('') || `<div class="empty">${t('empty')}</div>`}</div>`;
  } else if (S.admSel === 'new' || sel) {
    const s = sel || { name: '', price: 750, preset: '' };
    right = `<h3>${sel ? '#' + sel.id : t('newShack')}</h3><div class="grid2">
        <label class="f">${t('name')}<input class="inp" id="a-name" value="${esc(s.name)}"></label>
        <label class="f">${t('price')}<input class="inp" id="a-price" type="number" value="${s.price}"></label>
        <label class="f">${t('preset')}<select class="inp" id="a-preset"><option value="">${t('none')}</option>${(d.presets || []).map((p) => `<option value="${p.id}"${s.preset === p.id ? ' selected' : ''}>${esc(p.label)}</option>`).join('')}</select></label>
        <div class="row" style="align-items:flex-end;gap:.35rem"><button class="btn sm cy" data-a="save">${t('saveShack')}</button>${sel ? `<button class="btn sm gh" data-a="finish">${t('finish')}</button><button class="btn sm gh" data-a="clear">${t('clearOwner')}</button><button class="btn sm gh red" data-a="del">${ic('trash')}</button>` : ''}</div></div>
      ${sel ? `<h3>${t('points')}</h3><div class="pts">${PT_ORDER.map((ty) => { const p = (sel.points || []).find((x) => x.type === ty); return p ? ptRow(p) : `<div class="pt miss"><b>${esc(t('types')[ty])}</b><span class="muted">${t('missing')}</span><div class="acts"><button class="btn sm cy" data-place="${ty}">${ic('aim')}${t('place')}</button></div></div>`; }).join('')}</div>` : ''}`;
  }
  root.innerHTML = header(t('adm'), '', 'jug') + `<div class="adm"><div class="adm-l">${left}</div><div class="adm-r">${right}</div></div>
    <div class="row"><input class="inp" id="xp-id" placeholder="ID" style="width:5rem"><input class="inp" id="xp-n" placeholder="XP" style="width:6rem"><button class="btn sm gh" data-a="xp">${t('giveXp')}</button></div>`;
  bindCommon(root);
  const refresh = async () => { const r = await post('adminRefresh', { focus: typeof S.admSel === 'number' ? S.admSel : null }); if (r && r.shacks) { S.d = r; render(); } };
  root.querySelectorAll('[data-sk]').forEach((b) => b.onclick = () => { S.admSel = b.dataset.sk === 'buyers' ? 'buyers' : Number(b.dataset.sk); render(); });
  root.querySelector('[data-a="import"]').onclick = async () => { await post('adminImport'); refresh(); };
  root.querySelector('[data-a="new"]').onclick = () => { S.admSel = 'new'; render(); };
  root.querySelector('[data-a="xp"]').onclick = () => post('adminXp', { target: $('xp-id').value, amount: $('xp-n').value });
  const sv = root.querySelector('[data-a="save"]');
  if (sv) sv.onclick = async () => { await post('adminShack', { id: sel ? sel.id : null, name: $('a-name').value, price: $('a-price').value, preset: $('a-preset').value }); if (!sel) S.admSel = null; refresh(); };
  const fn = root.querySelector('[data-a="finish"]'); if (fn) fn.onclick = async () => { await post('adminFinish', { id: sel.id }); refresh(); };
  const cl = root.querySelector('[data-a="clear"]'); if (cl) cl.onclick = async () => { await post('adminShack', { id: sel.id, name: sel.name, price: sel.price, preset: sel.preset, clearOwner: true }); refresh(); };
  const dl = root.querySelector('[data-a="del"]'); if (dl) dl.onclick = async () => { await post('adminDeleteShack', { id: sel.id }); S.admSel = null; refresh(); };
  root.querySelectorAll('[data-place]').forEach((b) => b.onclick = () => post('adminPlace', { shack: sel.id, type: b.dataset.place, prop: (d.props || {})[b.dataset.place] || '', label: sel.name, blip: b.dataset.place === 'entrance', title: t('types')[b.dataset.place] }));
  const pb = root.querySelector('[data-place-buyer]'); if (pb) pb.onclick = () => post('adminPlace', { shack: 0, type: 'buyer', prop: '', label: t('types').buyer, blip: false, title: t('types').buyer });
  root.querySelectorAll('[data-move]').forEach((b) => b.onclick = () => { const p = findPt(b.dataset.move); if (p) post('adminPlace', { id: p.id, shack: p.shack, type: p.type, prop: p.prop, label: p.label, blip: p.blip, sprite: p.sprite, title: t('types')[p.type] }); });
  root.querySelectorAll('[data-tp]').forEach((b) => b.onclick = () => { const p = findPt(b.dataset.tp); if (p) post('adminTp', { x: p.x, y: p.y, z: p.z }); });
  root.querySelectorAll('[data-delpt]').forEach((b) => b.onclick = async () => { await post('adminDeletePoint', { id: Number(b.dataset.delpt) }); refresh(); });
  root.querySelectorAll('[data-meta]').forEach((b) => b.onclick = async () => {
    const id = b.dataset.meta;
    const row = b.closest('.pt');
    await post('adminPointMeta', { id: Number(id), label: row.querySelector('[data-lbl]').value, blip: row.querySelector('[data-blip]').checked, sprite: row.querySelector('[data-spr]').value, prop: row.querySelector('[data-prop]').value });
    refresh();
  });
}
function findPt(id) {
  id = Number(id);
  for (const s of (S.d.shacks || [])) for (const p of (s.points || [])) if (p.id === id) return p;
  return (S.d.buyers || []).find((p) => p.id === id);
}
function ptRow(p) {
  return `<div class="pt pt2"><div class="pt-top"><b>${esc(t('types')[p.type] || p.type)}</b><span class="muted">${Number(p.x || 0).toFixed(1)}, ${Number(p.y || 0).toFixed(1)}, ${Number(p.z || 0).toFixed(1)}</span>
    <div class="acts"><button class="btn sm gh" data-meta="${p.id}" title="${t('save')}">${ic('check')}</button><button class="btn sm gh" data-move="${p.id}" title="${t('move')}">${ic('aim')}</button><button class="btn sm gh" data-tp="${p.id}" title="${t('tp')}">${ic('tp')}</button><button class="btn sm gh red" data-delpt="${p.id}">${ic('trash')}</button></div></div>
    <div class="pt-in">
      <label class="f">${t('label')}<input class="inp" data-lbl value="${esc(p.label || '')}"></label>
      <label class="f">${t('prop')}<input class="inp" data-prop value="${esc(p.prop || '')}"></label>
      <label class="f">${t('sprite')}<input class="inp" data-spr value="${esc(p.sprite || '')}"></label>
      <label class="toggle${p.blip ? ' on' : ''}" style="font-size:.7rem"><input type="checkbox" data-blip ${p.blip ? 'checked' : ''} hidden onchange="this.parentNode.classList.toggle('on', this.checked)"><span></span>${t('blip')}</label></div></div>`;
}

// ============================================================================ roteamento
function render() {
  const p = $('panel');
  if (!S.view) { p.hidden = true; return; }
  p.hidden = false;
  ({ ledger, mash, supply, bar: barMenu, buy: buyShack, book, admin }[S.view] || (() => {}))();
}
function close() { S.view = null; $('panel').hidden = true; $('game').hidden = true; post('close'); }
document.addEventListener('keyup', (e) => { if (e.key === 'Escape' && S.view && $('game').hidden) close(); });

// contagem do lote
setInterval(() => {
  if (S.view !== 'ledger' || !S.d || !S.d.batch || S.tab !== 'still') return;
  const b = S.d.batch;
  if (b.left > 0) {
    b.left = Math.max(0, b.left - 1);
    const el = $('bleft'), pr = $('bprog');
    if (el) el.textContent = b.left > 0 ? mmss(b.left) : '✓';
    if (pr) pr.style.width = Math.min(100, (1 - b.left / b.total) * 100) + '%';
    if (b.left === 0) render();
  }
}, 1000);

// entrega (HUD)
function deliveryHud(m) {
  const el = $('delivery');
  if (!m.show) { el.hidden = true; return; }
  el.hidden = false;
  el.innerHTML = `<h4>${ic('cart')}${t('del')}</h4><div class="prog"><i style="width:${m.left / m.total * 100}%"></i></div>
    <div class="gstats"><span>${t('yield')} <b>${m.left}/${m.total}</b></span><span>${t('time')} <b>${mmss(m.time)}</b></span></div>
    <div class="gstats"><span>${m.inWagon ? `${m.dist} m ${t('toBuyer')}` : t('inWagon')}</span><span>${t('value')} <b>${fmt(m.value)}</b></span></div>`;
}

// mira
function aimHud(m) {
  const el = $('aimhud');
  if (!m.show) { el.hidden = true; gx('aim', []); return; }
  el.hidden = false;
  el.classList.toggle('lock', !!m.lock);
  el.querySelector('.ah-title').textContent = m.title || '';
  el.querySelector('.ah-target').textContent = m.target || '';
  el.querySelector('.ah-info').textContent = m.info || '';
  gx('aim', (m.keys || []).filter(gxIs));
  el.querySelector('.ah-keys').innerHTML = (m.keys || []).filter((x) => !gxIs(x)).map(([k, v]) => `<span><kbd>${esc(k)}</kbd>${esc(v)}</span>`).join('');
}

window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') {
    S.view = m.view; S.d = m.data || {}; S.lang = m.lang || S.lang;
    if (m.view === 'ledger') S.tab = (m.data && m.data.tab) || 'still';
    if (m.view === 'admin') S.admSel = null;
    $('game').hidden = true;
    render();
  } else if (m.action === 'close') { S.view = null; $('panel').hidden = true; $('game').hidden = true; }
  else if (m.action === 'toast') toast(m.msg, m.kind);
  else if (m.action === 'prompt') {
    if (!m.text) { $('prompt').hidden = true; return; }
    $('prompt').hidden = false; $('prompt-k').textContent = m.key || 'E'; $('prompt-t').textContent = m.text; $('prompt-s').textContent = m.sub || '';
  }
  else if (m.action === 'delivery') deliveryHud(m);
  else if (m.action === 'aim') aimHud(m);
});

// ============================================================================
//  Garden · cancelar discreto
//  O "X cancelar / voltar / parar" sai das caixas grandes e vira um botãozinho
//  no canto superior esquerdo, logo abaixo da hora, da voz e da temperatura.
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
      '#gx-cancel .gx{display:inline-flex;align-items:center;gap:.6vh;height:2.4vh;padding:0 1vh 0 .3vh;border-radius:99px;background:rgba(27,28,31,.78);border:1px solid rgba(255,255,255,.1);' +
      'font:600 1.05vh/1 Inter,sans-serif;letter-spacing:.05em;text-transform:uppercase;color:#c9cdd2;text-shadow:0 1px 3px rgba(0,0,0,.6);white-space:nowrap;animation:gxIn .25s ease}' +
      '#gx-cancel kbd{display:inline-grid;place-items:center;min-width:1.8vh;height:1.8vh;padding:0 .45vh;border-radius:99px;background:#ff5a6a;color:#fff;font:800 .95vh/1 Inter,sans-serif;box-shadow:none;margin:0;border:0}' +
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
