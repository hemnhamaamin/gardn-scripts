// ============================================================================
//  Garden Feira · NUI
// ============================================================================
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Market';
const DEV = typeof GetParentResourceName !== 'function';
const MOCK = window.__GFE_MOCK || {};
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const fmt = (v) => Number(v || 0).toFixed(2);
const clone = (o) => JSON.parse(JSON.stringify(o));
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const post = (n, d) => (DEV ? Promise.resolve(MOCK[n] ? MOCK[n](d || {}) : {}) : fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) })
  .then((r) => r.json()).catch(() => ({})));
const srv = (ev, data) => post('srv', { ev, data }).then((r) => (r ? r.r : null));

const IC = {
  store: '<path d="M3 9 5 4h14l2 5"/><path d="M4 9v11h16V9M9 20v-6h6v6"/>',
  tent: '<path d="M2 20 12 4l10 16z"/><path d="M12 4v16M8 20l4-6 4 6"/>',
  bag: '<path d="M5 8h14l-1 12H6z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>',
  milk: '<path d="M8 2h8M9 2v4l-3 4v12h12V10l-3-4V2"/><path d="M6 14h12"/>',
  leaf: '<path d="M5 21c0-9 6-15 15-16-1 9-7 15-15 16z"/><path d="M5 21 14 12"/>',
  fish: '<path d="M2 12s4-6 11-6c4 0 7 3 9 6-2 3-5 6-9 6-7 0-11-6-11-6z"/><path d="M2 12l-0 0M16 10h.01"/>',
  glass: '<path d="M6 3h12l-2 18H8z"/><path d="M7 8h10"/>',
  tool: '<path d="M14 7a4 4 0 0 0-5 5L3 18l3 3 6-6a4 4 0 0 0 5-5l-3 3-3-3z"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/>',
  coins: '<ellipse cx="9" cy="7" rx="6" ry="3"/><path d="M3 7v5c0 1.7 2.7 3 6 3s6-1.3 6-3V7"/><path d="M15 11c3.3 0 6 1.3 6 3v4c0 1.7-2.7 3-6 3-2 0-3.8-.5-4.9-1.2"/>',
  tag: '<path d="M3 12V3h9l9 9-9 9z"/><circle cx="7.5" cy="7.5" r="1.5"/>',
  x: '<path d="M18 6 6 18M6 6l12 12"/>', plus: '<path d="M12 5v14M5 12h14"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>',
  aim: '<circle cx="12" cy="12" r="8"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>', tp: '<path d="M5 12h14M13 6l6 6-6 6"/>',
  save: '<path d="M5 3h11l3 3v15H5z"/><path d="M8 3v5h7M8 21v-7h8v7"/>', search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>',
  pin: '<path d="M12 21s-7-6.2-7-11.5A7 7 0 0 1 19 9.5C19 14.8 12 21 12 21z"/><circle cx="12" cy="9.5" r="2.5"/>',
  food: '<path d="M3 11h18a9 9 0 0 1-18 0z"/><path d="M8 7c0-2 2-2 2-4M13 7c0-2 2-2 2-4"/>', health: '<rect x="3" y="6" width="18" height="14" rx="2"/><path d="M8 6V4h8v2M12 10v6M9 13h6"/>',
  refresh: '<path d="M21 12a9 9 0 1 1-3-6.7L21 8"/><path d="M21 3v5h-5"/>', back: '<path d="M19 12H5M11 6l-6 6 6 6"/>', box: '<path d="M3 7l9-4 9 4-9 4z"/><path d="M3 7v10l9 4 9-4V7M12 11v10"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.store}</svg>`;

const TX = {
  pt: {
    official: 'Barraca oficial', players: 'Barraca dos jogadores', cash: 'Na mão', discount: 'Desconto', cart: 'Carrinho', total: 'Total', buy: 'Comprar', clear: 'Limpar',
    left: 'Restam {n}', soldout: 'Esgotado', cheaper: 'Jogador vende por {p} em {s}', search: 'Buscar item...', searchA: 'Buscar...',
    by: 'por {s}', each: 'cada', avail: '{n} disponíveis', mine: 'Seu anúncio', noListings: 'Ninguém está vendendo nada aqui agora.', sellMine: 'Vender meus itens',
    balance: 'Para receber', collect: 'Receber', sellTitle: 'Vender no Market', sellSub: 'Escolha um item do seu inventário, defina o preço e deixe à venda',
    inv: 'Seu inventário', noInv: 'Nada que possa ser vendido.', myList: 'Meus anúncios aqui', noMine: 'Você não tem anúncios nesta barraca.',
    amount: 'Quantidade', price: 'Preço por unidade', maxP: 'Preço máximo: {p}', fixedP: 'Preço fixo do Market: {p} (um pouco abaixo da barraca oficial)', ref: 'Preço na barraca oficial: {p}', youGet: 'Você recebe', feeL: 'Taxa para anunciar', taxL: 'Taxa do Market',
    list: 'Colocar à venda', unlist: 'Retirar', expired: 'Vencido, retire', expiresIn: 'vence em {t}', pick: 'Escolha um item do inventário.', backBuy: 'Voltar às mercadorias', slots: '{a}/{b} anúncios',
    title: 'Garden Market', sub: 'Barracas, estoque do servidor e anúncios dos jogadores', stalls: 'Barracas', newStall: 'Nova barraca', name: 'Nome', kind: 'Tipo', cat: 'Categoria',
    npc: 'NPC vendedor (vazio = sem NPC)', showBlip: 'Blip no mapa', position: 'Posição', noPos: 'Sem posição ainda.', here: 'Onde estou', placeAim: 'Colocar com a mira',
    items: 'Itens à venda', item: 'Item', stock: 'Estoque', dmin: 'Mín/dia', dmax: 'Máx/dia', addItem: 'Adicionar item', preset: 'Carregar pacote', restock: 'Reabastecer agora',
    restockHint: 'Todo dia às {h}h a barraca volta a ficar cheia (o estoque que você salvar aqui). Com Mín/Máx preenchidos, o estoque vira um número sorteado entre eles.', restockOff: 'Mín/Máx por dia ficam desligados (Config.RestockHour = nil).',
    save: 'Salvar', del: 'Apagar', tp: 'Ir até', confirmDel: 'Clique de novo', empty: 'Nada cadastrado.', noItems: 'Nenhum item. Adicione ou carregue um pacote.',
    playersInfo: 'Aqui qualquer jogador coloca os próprios itens à venda (tecla G na barraca).', listingsN: '{n} anúncios de {s} vendedores', cantDel: 'Tem anúncios ativos e nenhuma outra barraca de jogadores para mandar.',
    choose: '— escolher —',
    owner: 'Dono (jogador)', ownerHint: 'Com dono, a barraca não reabastece sozinha: o dono coloca os produtos, define os preços e recebe o caixa. Sem dono, o dinheiro vai para o Tesouro.',
    ownerCid: 'Citizen ID do dono (vazio = sem dono)', nearby: 'Pessoas perto', noNearby: 'Ninguém perto.', ownerOf: 'de {n}', till: 'Caixa',
    manage: 'Sua barraca', manageSub: 'Coloque produtos, defina os preços e receba o caixa', products: 'Produtos à venda', addFromInv: 'Colocar do inventário',
    pvList: 'Ver lista', pvNav: 'Passar', pvOn: 'Mostrar prévia 3D dos itens', pvNoSpot: 'a staff ainda não marcou o local', pv3d: 'Ver em 3D', pvSub: 'Prévia do item', pvDrag: 'Arraste na tela para girar', pvRotate: 'Girar', pvInCart: 'No carrinho: {n} (+1)', pvBack: 'Voltar',
    pvSpot: 'Prévia 3D', pvSpotHint: 'Escolha com a mira onde o item aparece quando o jogador clica em 3D. Cada item precisa do modelo do prop.', pvPlace: 'Escolher com a mira', pvClear: 'Tirar', pvModel: 'Modelo do prop (3D)',
    shopTab: 'Loja', yourCart: 'Seu carrinho', management: 'Gerenciar', cartEmpty: 'Seu carrinho está vazio.', payCash: 'Pagar em dinheiro', all: 'Tudo', addBasket: 'Adicionar', itemsW: 'itens',
    shopInfo: 'Sua loja', shopName: 'Nome da loja', shopDesc: 'Descrição', shopLogo: 'Logo', withdrawAmt: 'Valor para sacar', withdraw: 'Sacar do caixa', addItemShop: 'Colocar na loja', needPrice: 'Defina um preço.',
    jobName: 'Emprego (vazio = só o dono)', jobGrade: 'Cargo mínimo', comercioHint: 'Comércio de jogador: o dono (ou quem tem o emprego) coloca os produtos do próprio inventário, escolhe preço e categoria e saca o caixa. A loja não reabastece sozinha.',
        put: 'Colocar', take: 'Retirar', removeLine: 'Tirar da barraca', haveN: 'você tem {n}', taxInfo: '{p}% de cada venda vai para o Tesouro da Prefeitura.', priceNew: 'Preço',
  },
  en: {
    official: 'Official stall', players: 'Players stall', cash: 'Cash', discount: 'Discount', cart: 'Cart', total: 'Total', buy: 'Buy', clear: 'Clear',
    left: '{n} left', soldout: 'Sold out', cheaper: 'A player sells it for {p} at {s}', search: 'Search item...', searchA: 'Search...',
    by: 'by {s}', each: 'each', avail: '{n} available', mine: 'Your listing', noListings: 'Nobody is selling anything here right now.', sellMine: 'Sell my items',
    balance: 'To collect', collect: 'Collect', sellTitle: 'Sell at the market', sellSub: 'Pick an item from your inventory, set a price and list it',
    inv: 'Your inventory', noInv: 'Nothing you can sell.', myList: 'My listings here', noMine: 'You have no listings at this stall.',
    amount: 'Amount', price: 'Price per unit', maxP: 'Maximum price: {p}', fixedP: 'Market fixed price: {p} (a little below the official stall)', ref: 'Official stall price: {p}', youGet: 'You get', feeL: 'Listing fee', taxL: 'Market tax',
    list: 'List for sale', unlist: 'Remove', expired: 'Expired, remove it', expiresIn: 'expires in {t}', pick: 'Pick an item from your inventory.', backBuy: 'Browse stall', slots: '{a}/{b} listings',
    title: 'Garden Market', sub: 'Stalls, server stock and player listings', stalls: 'Stalls', newStall: 'New stall', name: 'Name', kind: 'Type', cat: 'Category',
    npc: 'Vendor NPC (empty = none)', showBlip: 'Map blip', position: 'Position', noPos: 'No position yet.', here: 'Where I am', placeAim: 'Place with aim',
    items: 'Items for sale', item: 'Item', stock: 'Stock', dmin: 'Min/day', dmax: 'Max/day', addItem: 'Add item', preset: 'Load pack', restock: 'Restock now',
    restockHint: 'Every day at {h}h the stall fills up again (to the stock you save here). With Min/Max set, the stock becomes a random number between them.', restockOff: 'Min/Max per day are off (Config.RestockHour = nil).',
    save: 'Save', del: 'Delete', tp: 'Go to', confirmDel: 'Click again', empty: 'Nothing yet.', noItems: 'No items. Add some or load a pack.',
    playersInfo: 'Any player can list their own items here (G at the stall).', listingsN: '{n} listings from {s} sellers', cantDel: 'It has active listings and there is no other players stall to move them to.',
    choose: '— choose —',
    owner: 'Owner (player)', ownerHint: 'With an owner the stall does not restock by itself: the owner adds products, sets prices and collects the till. Without an owner, money goes to the Treasury.',
    ownerCid: 'Owner citizen ID (empty = no owner)', nearby: 'People nearby', noNearby: 'Nobody nearby.', ownerOf: 'by {n}', till: 'Till',
    manage: 'Your stall', manageSub: 'Add products, set prices and collect the till', products: 'Products for sale', addFromInv: 'Add from inventory',
    pvList: 'List view', pvNav: 'Browse', pvOn: 'Show 3D item preview', pvNoSpot: 'staff has not set the spot yet', pv3d: 'View in 3D', pvSub: 'Item preview', pvDrag: 'Drag on screen to rotate', pvRotate: 'Rotate', pvInCart: 'In cart: {n} (+1)', pvBack: 'Back',
    pvSpot: '3D preview', pvSpotHint: 'Pick with the aim where the item shows up when a player clicks 3D. Each item needs its prop model.', pvPlace: 'Pick with aim', pvClear: 'Remove', pvModel: 'Prop model (3D)',
    shopTab: 'Shop', yourCart: 'Your cart', management: 'Management', cartEmpty: 'Your cart is empty.', payCash: 'Pay with cash', all: 'All', addBasket: 'Add to basket', itemsW: 'items',
    shopInfo: 'Your shop', shopName: 'Shop name', shopDesc: 'Description', shopLogo: 'Logo', withdrawAmt: 'Amount to withdraw', withdraw: 'Withdraw', addItemShop: 'Add to shop', needPrice: 'Set a price.',
    jobName: 'Job (empty = owner only)', jobGrade: 'Minimum grade', comercioHint: 'Player shop: the owner (or whoever has the job) adds products from their own inventory, sets price and category and withdraws the till. It does not restock by itself.',
        put: 'Add', take: 'Take', removeLine: 'Remove from stall', haveN: 'you have {n}', taxInfo: '{p}% of each sale goes to the City Treasury.', priceNew: 'Price',
  },
};
const S = { view: null, d: {}, lang: 'pt', img: 'nui://rsg-inventory/html/images/' };
const t = (k) => (TX[S.lang] && TX[S.lang][k] !== undefined ? TX[S.lang][k] : TX.pt[k] ?? k);
const tf = (k, o) => String(t(k)).replace(/\{(\w+)\}/g, (_, x) => o[x]);
const img = (f) => (!f ? '' : (/^(nui|https?):/.test(f) ? f : S.img + f));
const panel = () => $('panel');
const catIcon = (id) => ({ mercearia: 'bag', laticinios: 'milk', hortifruti: 'leaf', acougue: 'fish', bar: 'glass', doceria: 'food', tabacaria: 'bag', utensilios: 'tool', vegetais: 'leaf', frutas: 'leaf', peixaria: 'fish', padaria: 'food', cafeteria: 'glass', restaurante: 'food', enlatados: 'bag', saloon: 'glass', refeicoes: 'food', pratos_finos: 'food', bebidas: 'glass', pesca: 'fish', rancho: 'tool', selaria: 'tool', petshop: 'bag', correio: 'tag', telefonia: 'tag', garimpo: 'tool', perfumaria: 'tag', sementes: 'leaf', boticario: 'tag', fotografia: 'tag', papelaria: 'tag', armarinho: 'tag' }[id] || 'store');

// cada tela tem a própria posição salva (arrastar); ao trocar de tela, limpa o que a anterior deixou
function setLayout(p, cls) {
  const key = 'feira-' + (cls.split(' ').slice(1).join('-') || 'main');
  if (p.dataset.dragPanel !== key) {
    ['dragApplied', 'dragMode', 'dragAnch', 'dragBase', 'dx', 'dy', 'uz', 'uzTf'].forEach((k) => delete p.dataset[k]);
    ['marginLeft', 'marginTop', 'left', 'right', 'top', 'bottom', 'transform', 'transformOrigin'].forEach((k) => { p.style[k] = ''; });
    p.dataset.dragPanel = key;
  }
  p.className = cls;
}
function toast(msg, kind) {
  const el = document.createElement('div');
  el.className = 'toast ' + (kind || '');
  el.textContent = msg;
  $('toasts').appendChild(el);
  setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 320); }, 4200);
}
function close() { SH.pv = null; S.view = null; panel().hidden = true; post('close'); }
function head(title, sub, icon, extra) {
  return `<div class="head"><div class="tt"><h1>${esc(title)}</h1><p>${esc(sub || '')}</p></div><span class="sticker" style="background:var(--warm);box-shadow:0 .5rem 1.2rem rgba(125, 130, 139, .35)">${ic(icon || 'store')}</span><div class="grow"></div>${extra || ''}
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
function keepFocus(id, fn) {
  const el = $(id); const pos = el ? el.selectionStart : 0; fn();
  const n = $(id); if (n) { n.focus(); try { n.setSelectionRange(pos, pos); } catch (e) { /* number */ } }
}
const cashChip = (d) => `<span class="chip cash">${esc(t('cash'))} <b>${fmt(d.cash)}</b> ${esc(d.money || '')}</span>`;

// ============================================================================
//  LOJA (mercado geral e comércio de jogador) · estilo mini comércio
// ============================================================================
const SH = { cart: {}, q: '', cat: '', tab: 'shop', pv: null, auto: false };
const has3d = (d, i) => !!(i && i.model && d.prev);
function pvStart(d, i) { SH.pv = i.idx; post('preview', { model: i.model, prev: d.prev }); stallOfficial(); }
function pvStop() { if (SH.pv == null) return; SH.pv = null; post('previewOff'); if (S.view === 'stall') stallOfficial(); }
const pvRot = (deg) => post('previewRot', { d: deg });
// itens com 3D na ordem da loja (respeita busca e categoria abertas)
function pvList() {
  const d = S.d, q = SH.q.toLowerCase();
  return (d.items || []).filter((i) => has3d(d, i) && (!q || i.label.toLowerCase().includes(q)) && (!SH.cat || (i.cat || 'outros') === SH.cat));
}
function pvStep(dir) {
  const L = pvList(); if (L.length < 2) return;
  const k = L.findIndex((i) => i.idx === SH.pv);
  const n = L[((k < 0 ? 0 : k) + dir + L.length) % L.length];
  pvStart(S.d, n);
}
function previewCard() {
  const p = panel(), d = S.d, i = (d.items || []).find((x) => x.idx === SH.pv);
  if (!i) { pvStop(); return; }
  const inC = SH.cart[i.idx] || 0, out = i.stock <= 0;
  const L = pvList(), pos = L.findIndex((x) => x.idx === i.idx) + 1;
  setLayout(p, 'panel market pv'); p.hidden = false;
  p.innerHTML = `<div class="mhead" data-drag><span class="mlogo">${ic(d.icon || catIcon(d.cat))}</span><div class="tt"><h1>${esc(d.name)}</h1><p>${esc(t('pvSub'))}</p></div></div>
    <div class="pvrow"><div><b>${esc(i.label)}</b><small>${esc(catOf(d, i.cat || 'outros').label)} · ${out ? esc(t('soldout')) : esc(tf('left', { n: i.stock }))}</small></div><span class="pvprice">${fmt(i.price)} ${esc(d.money || '')}</span></div>
    ${L.length > 1 ? `<div class="pvrot"><button class="btn gh sm" id="pvl">${ic('back')}</button><span>${pos} / ${L.length}</span><button class="btn gh sm" id="pvr" style="transform:scaleX(-1)">${ic('back')}</button></div>` : ''}
    <div class="pvbtns"><button class="btn cy sm" id="pvadd" ${out ? 'disabled' : ''}>${ic('plus')} ${esc(inC ? tf('pvInCart', { n: inC }) : t('addBasket'))}</button><button class="btn gh sm" id="pvlist">${ic('store')} ${esc(t('pvList'))}</button>${Object.keys(SH.cart).length ? `<button class="btn gh sm" id="pvcart">${ic('bag')} ${Object.values(SH.cart).reduce((a, b) => a + b, 0)}</button>` : ''}<button class="hb x" data-a="close">${ic('x')}</button></div>
    <div class="pvkeys">${L.length > 1 ? `<span><kbd>←</kbd><kbd>→</kbd> ${esc(t('pvNav'))}</span>` : ''}<span><kbd>ENTER</kbd> ${esc(t('addBasket'))}</span><span><kbd>⌫</kbd> ${esc(t('pvList'))}</span></div>`;
  bindHead(p);
  $('pvadd').onclick = () => pvAdd();
  $('pvlist').onclick = () => pvStop();
  if ($('pvcart')) $('pvcart').onclick = () => { SH.tab = 'cart'; pvStop(); };
  if ($('pvl')) $('pvl').onclick = () => pvStep(-1);
  if ($('pvr')) $('pvr').onclick = () => pvStep(1);
}
function pvAdd() {
  const d = S.d, it = (d.items || []).find((x) => x.idx === SH.pv);
  if (!it || it.stock <= 0) return;
  const k = String(it.idx); SH.cart[k] = Math.min(it.stock, d.max || 50, (SH.cart[k] || 0) + 1);
  toast(`${it.label} · ${t('cart')}: ${SH.cart[k]}`, 'success'); previewCard();
}
document.addEventListener('keydown', (e) => {
  if (SH.pv == null || S.view !== 'stall' || (e.target && e.target.tagName === 'INPUT')) return;
  const k = e.key.toLowerCase();
  if (k === 'enter') pvAdd();
  else if (k === 'arrowleft' || k === 'a') pvStep(-1);
  else if (k === 'arrowright' || k === 'd') pvStep(1);
  else if (k === 'backspace' || k === 'delete') pvStop();
});
let pvDrag = null;
document.addEventListener('mousedown', (e) => { if (SH.pv != null && !e.target.closest('.panel')) pvDrag = e.clientX; });
document.addEventListener('mouseup', () => { pvDrag = null; });
document.addEventListener('mousemove', (e) => { if (pvDrag == null) return; const dx = e.clientX - pvDrag; if (Math.abs(dx) >= 4) { pvRot(dx * 0.6); pvDrag = e.clientX; } });
const catOf = (d, id) => (d.cats || []).find((c) => c.id === id) || { id, label: id, icon: 'tag' };
function cartInfo(d) {
  let total = 0, n = 0;
  Object.entries(SH.cart).forEach(([k, q]) => { const x = (d.items || []).find((i) => String(i.idx) === k); if (x) { total += x.price * q; n += q; } });
  return { total, n };
}
function shopHead(d, extra) {
  return `<div class="mhead" data-drag><span class="mlogo">${ic(d.icon || catIcon(d.cat))}</span><div class="tt"><h1>${esc(d.name)}</h1><p>${esc(d.desc || (d.owner ? tf('ownerOf', { n: d.owner }) : t('official')))}</p></div><div class="grow"></div>
    <button class="hb" data-a="lang">${S.lang.toUpperCase()}</button><button class="hb x" data-a="close">${ic('x')}</button></div>
    <div class="mbar">${cashChip(d)}${d.discount ? `<span class="chip">${esc(t('discount'))} <b>-${Math.round(d.discount * 100)}%</b></span>` : ''}<div class="grow"></div>${extra || ''}</div>`;
}
function stallOfficial() {
  const p = panel(), d = S.d;
  // por padrão a loja abre no 3D (se tiver local marcado e itens com modelo)
  if (SH.auto) { SH.auto = false; const L = pvList(); if (L.length) return pvStart(d, L[0]); }
  if (SH.pv != null) return previewCard();
  setLayout(p, 'panel market'); p.hidden = false;
  const { total, n } = cartInfo(d);
  const tabs = `<button class="mtab ${SH.tab === 'shop' ? 'on' : ''}" data-tab="shop">${ic('store')} ${esc(t('shopTab'))}</button>
    <button class="mtab ${SH.tab === 'cart' ? 'on' : ''}" data-tab="cart">${ic('bag')} ${esc(t('yourCart'))}${n ? `<i class="n">${n}</i>` : ''}</button>
    ${pvList().length ? `<button class="mtab" data-a="to3d">${ic('box')} 3D</button>` : ''}
    ${d.canManage ? `<button class="mtab" data-a="manage">${ic('tool')} ${esc(t('management'))}</button>` : ''}`;
  let body = '';
  if (SH.tab === 'cart') {
    const lines = Object.entries(SH.cart).map(([k, q]) => { const x = (d.items || []).find((i) => String(i.idx) === k); return x ? { x, q } : null; }).filter(Boolean);
    body = `<div class="mscroll">${lines.map(({ x, q }) => `<div class="cline"><span class="cimg"><img src="${esc(img(x.image))}" alt=""></span><span class="nm"><b>${esc(x.label)}</b><small>${fmt(x.price)} ${esc(t('each'))}</small></span>
        <div class="qty"><button data-m="${x.idx}">−</button><b>${q}</b><button data-p="${x.idx}">+</button></div><span class="ctot">${fmt(x.price * q)}</span></div>`).join('') || `<div class="empty">${esc(t('cartEmpty'))}</div>`}</div>
      <div class="mfoot"><div class="tot"><span>${esc(t('total'))}</span><b>${fmt(total)} ${esc(d.money || '')}</b></div>
        <div class="actions"><button class="btn gh" id="clr" ${n ? '' : 'disabled'}>${esc(t('clear'))}</button><button class="btn cy" id="buy" ${n ? '' : 'disabled'} style="flex:1">${ic('coins')} ${esc(t('payCash'))}</button></div></div>`;
  } else {
    const q = SH.q.toLowerCase();
    const used = [...new Set((d.items || []).map((i) => i.cat || 'outros'))];
    const items = (d.items || []).filter((i) => (!q || i.label.toLowerCase().includes(q)) && (!SH.cat || (i.cat || 'outros') === SH.cat));
    body = `<div class="search">${ic('search')}<input class="inp" id="sq" placeholder="${esc(t('search'))}" value="${esc(SH.q)}" spellcheck="false"></div>
      ${used.length > 1 ? `<div class="mcats"><button class="mcat ${!SH.cat ? 'on' : ''}" data-cat="">${ic('box')}<span>${esc(t('all'))}</span></button>${used.map((c) => { const C = catOf(d, c); return `<button class="mcat ${SH.cat === c ? 'on' : ''}" data-cat="${esc(c)}">${ic(C.icon)}<span>${esc(C.label)}</span></button>`; }).join('')}</div>` : ''}
      <div class="mscroll"><div class="mgrid">${items.map((i) => {
        const inC = SH.cart[i.idx] || 0, out = i.stock <= 0;
        return `<div class="mcard ${out ? 'out' : ''} ${inC ? 'inCart' : ''}"><div class="mprice">${fmt(i.price)}${i.base !== i.price ? `<s>${fmt(i.base)}</s>` : ''}</div>
          <img src="${esc(img(i.image))}" alt="">${has3d(d, i) ? `<button class="m3d" data-pv="${i.idx}" title="${esc(t('pv3d'))}">3D</button>` : ''}<small class="mc">${esc(catOf(d, i.cat || 'outros').label)}</small><b class="mn">${esc(i.label)}</b>
          <small class="stock ${out ? 'no' : (i.stock <= 3 ? 'low' : '')}">${out ? esc(t('soldout')) : esc(tf('left', { n: i.stock }))}</small>
          ${i.cheaper ? `<div class="cheap">${ic('tag')}${esc(tf('cheaper', { p: fmt(i.cheaper.price), s: i.cheaper.stall }))}</div>` : ''}
          ${inC ? `<div class="qty full"><button data-m="${i.idx}">−</button><b>${inC}</b><button data-p="${i.idx}">+</button></div>` : `<button class="btn gh sm full" data-p="${i.idx}" ${out ? 'disabled' : ''}>${ic('plus')} ${esc(t('addBasket'))}</button>`}</div>`;
      }).join('') || `<div class="empty">${esc(t('empty'))}</div>`}</div></div>
      ${n ? `<button class="mcartbar" data-tab="cart">${ic('bag')} <span>${n} ${esc(t('itemsW'))}</span><b>${fmt(total)} ${esc(d.money || '')}</b>${ic('tp')}</button>` : ''}`;
  }
  p.innerHTML = shopHead(d) + `<div class="mtabs">${tabs}</div>` + body;
  bindHead(p);
  p.querySelectorAll('[data-tab]').forEach((b) => b.onclick = () => { SH.tab = b.dataset.tab; stallOfficial(); });
  p.querySelectorAll('[data-a="manage"]').forEach((b) => b.onclick = async () => { const r = await srv('ownerData', d.id); if (r) { S.view = 'manage'; S.d = r; MG.back = d.id; render(); } });
  p.querySelectorAll('[data-cat]').forEach((b) => b.onclick = () => { SH.cat = b.dataset.cat; stallOfficial(); });
  p.querySelectorAll('[data-a="to3d"]').forEach((b) => b.onclick = () => { const L = pvList(); if (L.length) pvStart(d, L[0]); });
  p.querySelectorAll('[data-pv]').forEach((b) => b.onclick = () => { const it = d.items.find((i) => String(i.idx) === b.dataset.pv); if (it) pvStart(d, it); });
  if ($('sq')) $('sq').oninput = (e) => keepFocus('sq', () => { SH.q = e.target.value; stallOfficial(); });
  p.querySelectorAll('[data-p]').forEach((b) => b.onclick = () => { const it = d.items.find((i) => String(i.idx) === b.dataset.p); const k = b.dataset.p; SH.cart[k] = Math.min(it.stock, d.max || 50, (SH.cart[k] || 0) + 1); if (!SH.cart[k]) delete SH.cart[k]; stallOfficial(); });
  p.querySelectorAll('[data-m]').forEach((b) => b.onclick = () => { const k = b.dataset.m; SH.cart[k] = Math.max(0, (SH.cart[k] || 0) - 1); if (!SH.cart[k]) delete SH.cart[k]; stallOfficial(); });
  if ($('clr')) $('clr').onclick = () => { SH.cart = {}; stallOfficial(); };
  if ($('buy')) $('buy').onclick = async () => { $('buy').disabled = true; const r = await srv('buy', { stall: d.id, cart: SH.cart }); if (r) { if (r.bought) { SH.cart = {}; SH.tab = 'shop'; } S.d = r; } stallOfficial(); };
}

// ============================================================================
//  BARRACA DOS JOGADORES · comprar
// ============================================================================
const PL = { q: '', qty: {} };
function stallPlayers() {
  const p = panel(), d = S.d;
  // Garden: tela compacta — cresce com a quantidade de anúncios (até 3 colunas) e rola quando passa do limite
  setLayout(p, 'panel shop players'); p.hidden = false;
  p.style.setProperty('--cols', String(Math.min(3, Math.max(1, (d.listings || []).length))));
  const q = PL.q.toLowerCase();
  const list = (d.listings || []).filter((l) => !q || l.label.toLowerCase().includes(q) || l.seller.toLowerCase().includes(q));
  p.innerHTML = head(d.name, t('players'), 'tent', `${d.balance > 0 ? `<span class="chip" style="background:rgba(125, 130, 139, .16);color:var(--warm2)">${esc(t('balance'))} <b>${fmt(d.balance)}</b></span>` : ''}${cashChip(d)}`) +
    `<div class="row" style="gap:.5rem"><div class="search" style="flex:1">${ic('search')}<input class="inp" id="pq" placeholder="${esc(t('search'))}" value="${esc(PL.q)}" spellcheck="false"></div>
      <button class="btn cy" id="toSell">${ic('tag')} ${esc(t('sellMine'))}</button></div>
    <div class="cols" style="grid-template-columns:1fr"><div class="col"><div class="shopgrid wide">${list.map((l) => {
      const qty = clamp(PL.qty[l.id] || 1, 1, l.amount);
      return `<div class="si ${l.mine ? 'mine' : ''}"><div class="top"><img src="${esc(img(l.image))}" alt=""><div><b>${esc(l.label)}</b><small class="seller">${ic('user')}${esc(l.mine ? t('mine') : tf('by', { s: l.seller }))}</small></div></div>
        <div class="row sp"><span class="pr">${fmt(l.price)} <small>${esc(t('each'))}</small></span><small class="stock">${esc(tf('avail', { n: l.amount }))}</small></div>
        ${l.mine ? '' : `<div class="row sp"><div class="qty"><button data-m="${l.id}">−</button><b>${qty}</b><button data-p="${l.id}">+</button></div>
        <button class="btn cy sm" data-buy="${l.id}">${ic('bag')} ${fmt(l.price * qty)}</button></div>`}</div>`;
    }).join('') || `<div class="empty">${esc(t('noListings'))}</div>`}</div></div></div>`;
  bindHead(p);
  $('pq').oninput = (e) => keepFocus('pq', () => { PL.q = e.target.value; stallPlayers(); });
  $('toSell').onclick = async () => { const r = await srv('sellData', d.id); if (r) { S.view = 'sell'; S.d = r; SL.sel = null; render(); } };
  const get = (id) => (d.listings || []).find((x) => String(x.id) === String(id));
  p.querySelectorAll('[data-p]').forEach((b) => b.onclick = () => { const l = get(b.dataset.p); PL.qty[l.id] = clamp((PL.qty[l.id] || 1) + 1, 1, l.amount); stallPlayers(); });
  p.querySelectorAll('[data-m]').forEach((b) => b.onclick = () => { const l = get(b.dataset.m); PL.qty[l.id] = clamp((PL.qty[l.id] || 1) - 1, 1, l.amount); stallPlayers(); });
  p.querySelectorAll('[data-buy]').forEach((b) => b.onclick = async () => {
    b.disabled = true;
    const l = get(b.dataset.buy);
    const r = await srv('buyListing', { id: l.id, qty: clamp(PL.qty[l.id] || 1, 1, l.amount) });
    if (r) { S.d = r; delete PL.qty[l.id]; }
    stallPlayers();
  });
}

// ============================================================================
//  BARRACA DOS JOGADORES · vender
// ============================================================================
const SL = { sel: null, amount: 1, price: '' };
function fmtLeft(s) {
  if (s == null) return '';
  const d = Math.floor(s / 86400), h = Math.floor((s % 86400) / 3600);
  return d > 0 ? `${d}d ${h}h` : `${h}h ${Math.floor((s % 3600) / 60)}m`;
}
function sell() {
  const p = panel(), d = S.d;
  setLayout(p, 'panel'); p.hidden = false;
  const sel = (d.inv || []).find((i) => i.slot === SL.sel);
  const n = (d.mine || []).length;
  p.innerHTML = head(t('sellTitle'), d.name, 'tag', `<span class="chip">${esc(tf('slots', { a: n, b: d.maxListings }))}</span>${cashChip(d)}`) +
    `<div class="row"><button class="btn gh sm" id="toBuy">${ic('back')} ${esc(t('backBuy'))}</button></div>
    <div class="cols" style="grid-template-columns:1fr 1fr 20rem">
      <div class="col"><h3>${ic('box')} ${esc(t('inv'))}</h3><div class="list">${(d.inv || []).map((i) => `<button class="li ${SL.sel === i.slot ? 'on' : ''}" data-slot="${i.slot}"><span class="ico"><img src="${esc(img(i.image))}" alt=""></span><span class="nm"><b>${esc(i.label)}</b><small>x${i.amount}${i.ref ? ' · ' + esc(tf('ref', { p: fmt(i.ref) })) : ''}</small></span></button>`).join('') || `<div class="empty">${esc(t('noInv'))}</div>`}</div></div>
      <div class="col" id="sf"></div>
      <div class="col">
        <div class="card"><h3>${ic('coins')} ${esc(t('balance'))}</h3><div class="bigmoney">${fmt(d.balance)} <small>${esc(d.money || '')}</small></div>
          <button class="btn cy" id="collect" ${d.balance > 0 ? '' : 'disabled'}>${ic('coins')} ${esc(t('collect'))}</button></div>
        <div class="card"><h3>${ic('tag')} ${esc(t('myList'))}</h3><div class="list">${(d.mine || []).map((l) => `<div class="li" style="cursor:default"><span class="ico"><img src="${esc(img(l.image))}" alt=""></span><span class="nm"><b>${l.amount}x ${esc(l.label)}</b><small class="${l.expired ? 'warn' : ''}">${fmt(l.price)} ${esc(t('each'))} · ${l.expired ? esc(t('expired')) : (l.left != null ? esc(tf('expiresIn', { t: fmtLeft(l.left) })) : '')}</small></span><button class="btn gh red sm" data-un="${l.id}">${esc(t('unlist'))}</button></div>`).join('') || `<div class="hint2">${esc(t('noMine'))}</div>`}</div></div>
      </div></div>`;
  bindHead(p);
  $('toBuy').onclick = async () => { const r = await srv('stall', d.id); if (r) { S.view = 'stall'; S.d = r; render(); } };
  p.querySelectorAll('[data-slot]').forEach((b) => b.onclick = () => {
    SL.sel = Number(b.dataset.slot);
    const it = d.inv.find((i) => i.slot === SL.sel);
    SL.amount = it ? it.amount : 1;
    SL.price = it && it.fixed ? fmt(it.fixed) : (it && it.ref ? fmt(Math.min(it.ref * 0.85, it.max || 1e9)) : '');
    sell();
  });
  p.querySelectorAll('[data-un]').forEach((b) => b.onclick = async () => { b.disabled = true; const r = await srv('unlist', { id: Number(b.dataset.un) }); if (r) S.d = r; sell(); });
  $('collect').onclick = async () => { $('collect').disabled = true; const r = await srv('collect', { stall: d.id }); if (r) S.d = r; sell(); };
  const f = $('sf');
  if (!sel) { f.innerHTML = `<div class="empty">${esc(t('pick'))}</div>`; return; }
  const maxA = Math.min(sel.amount, d.maxAmount || 100);
  SL.amount = clamp(SL.amount, 1, maxA);
  const calc = () => {
    const pr = Number(SL.price) || 0;
    const get = pr * SL.amount * (1 - (d.tax || 0));
    return { pr, get };
  };
  const c = calc();
  f.innerHTML = `<div class="card"><div class="hero" style="padding:.7rem"><div class="big" style="width:4rem;height:4rem"><img src="${esc(img(sel.image))}" alt=""></div><div><h2 style="font-size:1.3rem">${esc(sel.label)}</h2>${sel.ref ? `<p>${esc(tf('ref', { p: fmt(sel.ref) }))}</p>` : ''}</div></div>
    <div class="f"><span>${esc(t('amount'))}</span><div class="qty"><button id="am">−</button><b id="av">${SL.amount}</b><button id="ap">+</button><button class="btn gh sm" id="amax">MAX</button></div></div>
    <label class="f"><span>${esc(t('price'))} (${esc(d.money || '')})</span><input class="inp" id="pr" type="number" min="${d.minPrice}" max="${sel.max}" step="0.01" value="${esc(sel.fixed ? fmt(sel.fixed) : SL.price)}" ${sel.fixed ? 'disabled' : ''}></label>
    <div class="hint2" id="maxp">${esc(tf(sel.fixed ? 'fixedP' : 'maxP', { p: fmt(sel.fixed || sel.max) }))}</div>
    <div class="bill"><div><span>${esc(t('feeL'))}</span><span>${fmt(d.fee)}</span></div><div><span>${esc(t('taxL'))}</span><span>${Math.round((d.tax || 0) * 100)}%</span></div>
      <div class="tot"><span>${esc(t('youGet'))}</span><span id="get">${fmt(c.get)} ${esc(d.money || '')}</span></div></div>
    <button class="btn cy" id="go" ${c.pr >= (d.minPrice || 0.01) && c.pr <= sel.max && n < d.maxListings ? '' : 'disabled'}>${ic('tag')} ${esc(t('list'))}</button></div>`;
  const upd = () => { const k = calc(); $('get').textContent = `${fmt(k.get)} ${d.money || ''}`; $('av').textContent = SL.amount; const over = k.pr > sel.max; $('maxp').classList.toggle('warn', over); $('go').disabled = !(k.pr >= (d.minPrice || 0.01) && !over && n < d.maxListings); };
  $('am').onclick = () => { SL.amount = clamp(SL.amount - 1, 1, maxA); upd(); };
  $('ap').onclick = () => { SL.amount = clamp(SL.amount + 1, 1, maxA); upd(); };
  $('amax').onclick = () => { SL.amount = maxA; upd(); };
  $('pr').oninput = (e) => { SL.price = e.target.value; upd(); };
  $('go').onclick = async () => {
    $('go').disabled = true;
    const r = await srv('list', { stall: d.id, slot: sel.slot, amount: SL.amount, price: Number(SL.price) });
    if (r) { S.d = r; SL.sel = null; }
    sell();
  };
}

// ============================================================================
//  PAINEL /feira
// ============================================================================
const A = { data: {}, cur: null, q: '', iq: '' };
const newStall = () => ({ id: null, name: '', kind: 'oficial', cat: 'mercearia', npc: A.data.npc || '', blip: true, items: [], desc: '', icon: 'store', preview: true });
const segChips = (list, cur, attr) => `<div class="chips">${list.map((k) => `<button class="cchip ${cur === k.id ? 'on' : ''}" ${attr}="${esc(k.id)}">${k.icon ? ic(k.icon) : ''}${esc(k.label)}</button>`).join('')}</div>`;
async function refresh(again) { const d = await srv('adminData'); if (d) A.data = d; if (again !== false) admin(); }

function admin() {
  const p = panel(), D = A.data;
  setLayout(p, 'panel'); p.hidden = false;
  const q = A.q.toLowerCase();
  const list = (D.stalls || []).filter((s) => !q || (s.name || '').toLowerCase().includes(q));
  const catL = (id) => ((D.cats || []).find((c) => c.id === id) || {}).label || id;
  p.innerHTML = head(t('title'), t('sub'), 'tent') + `<div class="cols" style="grid-template-columns:20rem 1fr">
    <div class="col"><div class="search">${ic('search')}<input class="inp" id="aq" placeholder="${esc(t('searchA'))}" value="${esc(A.q)}" spellcheck="false"></div>
      <button class="btn cy full" id="anew">${ic('plus')} ${esc(t('newStall'))}</button>
      <div class="list">${list.map((s) => `<button class="li ${A.cur && A.cur.id === s.id ? 'on' : ''}" data-pick="${s.id}"><span class="ico">${ic(s.kind === 'jogadores' ? 'tent' : catIcon(s.cat))}</span><span class="nm"><b>${esc(s.name)}</b><small>${esc(s.kind === 'jogadores' ? t('players') + ' · ' + tf('listingsN', { n: s.listings, s: s.sellers }) : catL(s.cat) + ' · ' + (s.items || []).length + ' ' + t('items').toLowerCase())}</small></span></button>`).join('') || `<div class="empty">${esc(t('empty'))}</div>`}</div></div>
    <div class="col" id="af"></div></div>`;
  bindHead(p);
  $('aq').oninput = (e) => keepFocus('aq', () => { A.q = e.target.value; admin(); });
  $('anew').onclick = () => { A.cur = newStall(); admin(); };
  p.querySelectorAll('[data-pick]').forEach((b) => b.onclick = () => { A.cur = Object.assign(newStall(), clone(D.stalls.find((x) => x.id === Number(b.dataset.pick)))); A.iq = ''; admin(); });
  editor($('af'));
}

function editor(el) {
  const D = A.data, o = A.cur;
  if (!o) { el.innerHTML = `<div class="empty">${esc(t('empty'))}</div>`; return; }
  const off = o.kind === 'oficial', com = o.kind === 'comercio';
  const iq = A.iq.toLowerCase();
  const results = iq.length >= 2 ? (D.catalog || []).filter((c) => c.label.toLowerCase().includes(iq) || c.item.toLowerCase().includes(iq)).slice(0, 24) : [];
  el.innerHTML = `<div class="card"><div class="grid2">${field(t('name'), 'name', 'maxlength="60"')}
      ${field(t('npc'), 'npc', 'maxlength="60"')}</div>
      ${field(t('shopDesc'), 'desc', 'maxlength="120"')}
      <label class="f"><span>${esc(t('kind'))}</span></label>${segChips((D.kinds || []).filter((k) => !k.legacy || o.kind === k.id), o.kind, 'data-kind')}
      <label class="f"><span>${esc(t('cat'))}</span></label>${segChips((D.cats || []).map((c) => ({ id: c.id, label: c.label, icon: catIcon(c.id) })), o.cat, 'data-scat')}
      <label class="f"><span>${esc(t('shopLogo'))}</span></label><div class="logos">${(D.logos || []).map((l) => `<button class="lg ${o.icon === l ? 'on' : ''}" data-logo="${esc(l)}">${ic(l)}</button>`).join('')}</div>
      ${toggle(t('showBlip'), 'blip')}
      <h3>${ic('pin')} ${esc(t('position'))}</h3><div class="hint2 mono">${o.x != null ? `${fmt(o.x)}, ${fmt(o.y)}, ${fmt(o.z)} · ${Math.round(o.h || 0)}°` : esc(t('noPos'))}</div>
      <div class="actions"><button class="btn gh sm" id="pAim">${ic('aim')} ${esc(t('placeAim'))}</button><button class="btn gh sm" id="pHere">${ic('pin')} ${esc(t('here'))}</button></div>
      ${o.kind !== 'jogadores' ? `<h3>${ic('box')} ${esc(t('pvSpot'))}</h3><div class="hint2">${esc(t('pvSpotHint'))}</div><div class="hint2 mono">${o.prev ? `${fmt(o.prev.x)}, ${fmt(o.prev.y)}, ${fmt(o.prev.z)}` : esc(t('noPos'))}</div>
      ${toggle(t('pvOn'), 'preview')}
      <div class="actions"><button class="btn gh sm" id="pPrev">${ic('aim')} ${esc(t('pvPlace'))}</button>${o.prev ? `<button class="btn gh sm" id="pPrevX">${ic('x')} ${esc(t('pvClear'))}</button>` : ''}</div>` : ''}</div>
    ${com ? `<div class="card"><h3>${ic('user')} ${esc(t('owner'))}</h3>
      <div class="hint2">${esc(t('comercioHint'))}</div>
      <div class="grid2">${field(t('jobName'), 'jobName', 'maxlength="40"')}${field(t('jobGrade'), 'jobGrade', 'type="number" min="0" data-t="num"')}</div>
      <div class="row" style="gap:.5rem;align-items:flex-end"><div style="flex:1">${field(t('ownerCid'), 'ownerCid', 'maxlength="60"')}</div><button class="btn gh sm" id="onb">${ic('user')} ${esc(t('nearby'))}</button></div>
      ${o.ownerName ? `<div class="hint2"><b>${esc(o.ownerName)}</b>${o.till ? ` · ${esc(t('till'))}: ${fmt(o.till)} ${esc(D.money || '')}` : ''}</div>` : ''}
      <div id="onl"></div></div>` : ''}
    ${off ? `<div class="card"><h3>${ic('box')} ${esc(t('items'))}</h3>
      <div class="hint2">${esc(D.restockHour != null ? tf('restockHint', { h: D.restockHour }) : t('restockOff'))}</div>
      <div class="irow ihead"><span>${esc(t('item'))}</span><span>${esc(t('price'))}</span><span>${esc(t('stock'))}</span><span>${esc(t('dmin'))}</span><span>${esc(t('dmax'))}</span><span></span></div>
      ${(o.items || []).map((it, i) => `<div class="irow"><span class="iname"><img src="${esc(img(it.image))}" alt=""><b>${esc(it.label || it.item)}</b><button class="icat" data-icat="${i}" title="${esc(t('cat'))}">${ic(((D.itemCats || []).find((c) => c.id === (it.cat || 'outros')) || {}).icon || 'tag')}<small>${esc(((D.itemCats || []).find((c) => c.id === (it.cat || 'outros')) || {}).label || '')}</small></button><input class="inp mdl" data-b="items.${i}.model" placeholder="${esc(t('pvModel'))}" maxlength="60"><button class="hb t3" data-t3="${i}" title="${esc(t('pv3d'))}">${ic('box')}</button></span>
        <input class="inp" type="number" step="0.01" min="0" data-b="items.${i}.price" data-t="num" ${it.fixed ? 'disabled title="Preço fixo do Market"' : ''}><input class="inp" type="number" min="0" data-b="items.${i}.stock" data-t="num">
        <input class="inp" type="number" min="0" data-b="items.${i}.dmin" data-t="num"><input class="inp" type="number" min="0" data-b="items.${i}.dmax" data-t="num">
        <button class="hb" data-rm="${i}">${ic('x')}</button></div>`).join('') || `<div class="hint2">${esc(t('noItems'))}</div>`}
      <div class="row" style="gap:.5rem;flex-wrap:wrap"><div class="search" style="flex:1;min-width:14rem">${ic('plus')}<input class="inp" id="iq" placeholder="${esc(t('addItem'))}..." value="${esc(A.iq)}" spellcheck="false"></div>
        ${Object.keys(D.presets || {}).length ? `<div class="chips"><span class="muted" style="font-size:.7rem">${esc(t('preset'))}:</span>${Object.keys(D.presets || {}).map((k) => `<button class="cchip" data-preset="${esc(k)}">${ic(catIcon(k))}${esc(((D.cats || []).find((c) => c.id === k) || {}).label || k)}</button>`).join('')}</div>` : ''}
        ${o.id ? `<button class="btn gh sm" id="restock">${ic('refresh')} ${esc(t('restock'))}</button>` : ''}</div>
      ${results.length ? `<div class="results">${results.map((r) => `<button class="res" data-add="${esc(r.item)}"><img src="${esc(img(r.image))}" alt=""><span>${esc(r.label)}<small>${esc(r.item)}</small></span></button>`).join('')}</div>` : ''}
      </div>` : com ? '' : `<div class="card"><div class="hint2">${esc(t('playersInfo'))}</div>${o.id ? `<div class="hint2">${esc(tf('listingsN', { n: o.listings || 0, s: o.sellers || 0 }))}</div>` : ''}</div>`}
    <div class="actions sticky"><button class="btn cy" id="sv">${ic('save')} ${esc(t('save'))}</button>${o.id ? `<button class="btn gh" id="tp">${ic('tp')} ${esc(t('tp'))}</button><button class="btn gh red" id="dl">${ic('trash')} ${esc(t('del'))}</button>` : ''}</div>`;
  bindFields(el, o);
  el.querySelectorAll('[data-kind]').forEach((b) => b.onclick = () => { o.kind = b.dataset.kind; admin(); });
  el.querySelectorAll('[data-scat]').forEach((b) => b.onclick = () => { o.cat = b.dataset.scat; admin(); });
  el.querySelectorAll('[data-logo]').forEach((b) => b.onclick = () => { o.icon = b.dataset.logo; admin(); });
  $('pAim').onclick = () => post('adminPlace', { npc: o.npc });
  if ($('pPrev')) $('pPrev').onclick = () => post('adminPrev');
  if ($('pPrevX')) $('pPrevX').onclick = () => { o.prev = null; admin(); };
  $('pHere').onclick = async () => { const r = await post('adminHere'); if (r && r.x !== undefined) { Object.assign(o, r); admin(); } };
  if (com && $('onb')) $('onb').onclick = async () => {
    const list = await srv('adminNearby') || [];
    $('onl').innerHTML = list.length ? `<div class="list">${list.map((p, i) => `<button class="li" data-on="${i}"><span class="ico">${ic('user')}</span><span class="nm"><b>${esc(p.name)}</b><small>${esc(p.cid)}</small></span></button>`).join('')}</div>` : `<div class="hint2">${esc(t('noNearby'))}</div>`;
    $('onl').querySelectorAll('[data-on]').forEach((b) => b.onclick = () => { const p = list[Number(b.dataset.on)]; o.ownerCid = p.cid; o.ownerName = p.name; admin(); });
  };
  el.querySelectorAll('[data-t3]').forEach((b) => b.onclick = () => {
    const inp = el.querySelector(`[data-b="items.${b.dataset.t3}.model"]`);
    test3d(inp ? inp.value : '');
  });
  if (off) {
    el.querySelectorAll('[data-rm]').forEach((b) => b.onclick = () => { o.items.splice(Number(b.dataset.rm), 1); admin(); });
    $('iq').oninput = (e) => keepFocus('iq', () => { A.iq = e.target.value; admin(); });
    el.querySelectorAll('[data-add]').forEach((b) => b.onclick = () => {
      const c = D.catalog.find((x) => x.item === b.dataset.add);
      if (!o.items.find((x) => x.item === c.item)) o.items.push({ item: c.item, label: c.label, image: c.image, price: c.price ?? 0.1, fixed: !!c.fixed, stock: 10 });
      A.iq = ''; admin();
    });
    el.querySelectorAll('[data-preset]').forEach((b) => b.onclick = () => {
      const k = b.dataset.preset;
      (D.presets[k] || []).forEach((pi) => { if (!o.items.find((x) => x.item === pi.item)) o.items.push(clone(pi)); });
      if (!o.name) { o.name = b.textContent.trim(); o.cat = k; }
      admin();
    });
    el.querySelectorAll('[data-icat]').forEach((b) => b.onclick = () => {
      const it = o.items[Number(b.dataset.icat)], L = (D.itemCats || []).map((c) => c.id);
      it.cat = L[(L.indexOf(it.cat || 'outros') + 1) % L.length]; admin();
    });
    if ($('restock')) $('restock').onclick = async () => { const d = await srv('adminRestock', o.id); if (d) { A.data = d; A.cur = Object.assign(newStall(), clone(d.stalls.find((x) => x.id === o.id) || o)); admin(); } };
  }
  $('sv').onclick = async () => {
    if (o.x == null) { toast(t('noPos'), 'error'); return; }
    const id = await srv('adminSave', o);
    if (id) { await refresh(false); A.cur = Object.assign(newStall(), clone(A.data.stalls.find((x) => x.id === id) || o)); admin(); }
  };
  if (o.id) {
    $('tp').onclick = () => post('adminTp', o);
    confirmBtn($('dl'), async () => { const r = await srv('adminDelete', o.id); if (r === 'listings') { toast(t('cantDel'), 'error'); return; } if (r) { A.cur = null; refresh(); } });
  }
}

// ============================================================================
//  render / mensagens
// ============================================================================
// ============================================================================
//  COMÉRCIO · gerenciamento (dono, emprego ou staff)
// ============================================================================
const MG = { pick: null, n: 1, price: '', cat: '', info: null, wd: '', edit: null, back: null };
function manage() {
  const p = panel(), d = S.d;
  setLayout(p, 'panel market wide'); p.hidden = false;
  if (!MG.info || MG.info.id !== d.id) MG.info = { id: d.id, name: d.name, desc: d.desc || '', icon: d.icon || 'store', preview: d.preview !== false };
  const I = MG.info;
  const sel = MG.pick != null ? (d.inv || []).find((x) => x.slot === MG.pick) : null;
  const catChips = (cur, attr) => `<div class="chips">${(d.cats || []).map((c) => `<button class="cchip ${cur === c.id ? 'on' : ''}" ${attr}="${esc(c.id)}">${ic(c.icon)}${esc(c.label)}</button>`).join('')}</div>`;
  const ed = MG.edit != null ? (d.items || []).find((i) => i.idx === MG.edit) : null;
  p.innerHTML = `<div class="mhead" data-drag><span class="mlogo">${ic(I.icon)}</span><div class="tt"><h1>${esc(t('management'))}</h1><p>${esc(d.name)}</p></div><div class="grow"></div>
      ${MG.back ? `<button class="hb" id="mback">${ic('back')}</button>` : ''}<button class="hb" data-a="lang">${S.lang.toUpperCase()}</button><button class="hb x" data-a="close">${ic('x')}</button></div>
    <div class="mscroll"><div class="mgrid2">
      <div class="card"><h3>${ic('store')} ${esc(t('shopInfo'))}</h3>
        <label class="f"><span>${esc(t('shopName'))}</span><input class="inp" id="iname" maxlength="60" value="${esc(I.name)}" spellcheck="false"></label>
        <label class="f"><span>${esc(t('shopDesc'))}</span><input class="inp" id="idesc" maxlength="120" value="${esc(I.desc)}" spellcheck="false"></label>
        <label class="f"><span>${esc(t('shopLogo'))}</span></label><div class="logos">${(d.logos || []).map((l) => `<button class="lg ${I.icon === l ? 'on' : ''}" data-logo="${esc(l)}">${ic(l)}</button>`).join('')}</div>
        <label class="check"><input type="checkbox" id="ipv" ${I.preview ? 'checked' : ''}><i></i><span>${esc(t('pvOn'))}${d.hasPrev ? '' : ` <small class="muted">(${esc(t('pvNoSpot'))})</small>`}</span></label>
        <button class="btn cy" id="isave">${ic('save')} ${esc(t('save'))}</button></div>
      <div class="card"><h3>${ic('coins')} ${esc(t('till'))}</h3>
        <div class="till"><b>${fmt(d.till)}</b><span>${esc(d.money || '')}</span></div>
        <div class="hint2">${esc(tf('taxInfo', { p: Math.round((d.tax || 0) * 100) }))}</div>
        <div class="row"><input class="inp" type="number" min="0" step="0.01" id="wd" placeholder="${esc(t('withdrawAmt'))}" value="${esc(MG.wd)}"><button class="btn gh" id="wall">${esc(t('all'))}</button></div>
        <button class="btn cy" id="wgo" ${d.till > 0 ? '' : 'disabled'}>${ic('bag')} ${esc(t('withdraw'))}</button></div>
    </div>
    <div class="card"><h3>${ic('plus')} ${esc(t('addFromInv'))}</h3>
      <div class="invgrid">${(d.inv || []).map((x) => `<button class="ivs ${MG.pick === x.slot ? 'on' : ''}" data-ip="${x.slot}"><img src="${esc(img(x.image))}" alt=""><small>x${x.amount}</small><b>${esc(x.label)}</b></button>`).join('') || `<div class="hint2">${esc(t('noInv'))}</div>`}</div>
      ${sel ? `<div class="addbox"><div class="grid2"><label class="f"><span>${esc(t('amount'))} (${esc(tf('haveN', { n: sel.amount }))})</span><input class="inp" type="number" min="1" max="${sel.amount}" id="mn" value="${Math.min(MG.n, sel.amount)}"></label>
        <label class="f"><span>${esc(t('priceNew'))} (${esc(tf('maxP', { p: fmt(d.maxPrice) }))})</span><input class="inp" type="number" step="0.01" min="0.01" max="${d.maxPrice}" id="mp" value="${esc(MG.price)}" placeholder="0.00"></label></div>
        <label class="f"><span>${esc(t('cat'))}</span></label>${catChips(MG.cat, 'data-ncat')}
        <button class="btn cy" id="madd">${ic('plus')} ${esc(t('addItemShop'))}</button></div>` : ''}</div>
    <div class="card"><h3>${ic('box')} ${esc(t('products'))}</h3>
      <div class="mgrid">${(d.items || []).map((i) => `<button class="mcard ${MG.edit === i.idx ? 'inCart' : ''} ${i.stock ? '' : 'out'}" data-ed="${i.idx}"><div class="mprice">${fmt(i.price)}</div><img src="${esc(img(i.image))}" alt="">
          <small class="mc">${esc(catOf(d, i.cat || 'outros').label)}</small><b class="mn">${esc(i.label)}</b><small class="stock ${i.stock ? '' : 'no'}">${i.stock ? esc(tf('left', { n: i.stock })) : esc(t('soldout'))}</small></button>`).join('') || `<div class="hint2">${esc(t('noItems'))}</div>`}</div>
      ${ed ? `<div class="addbox"><div class="row sp"><b>${esc(ed.label)}</b><small class="muted">${esc(tf('haveN', { n: ed.have }))}</small></div>
        <div class="grid2"><label class="f"><span>${esc(t('priceNew'))}</span><input class="inp" type="number" step="0.01" min="0" max="${ed.max || d.maxPrice}" id="ep" value="${fmt(ed.price)}" ${ed.fixed ? 'disabled' : ''}><small class="hint2">${esc(tf(ed.fixed ? 'fixedP' : 'maxP', { p: fmt(ed.max || d.maxPrice) }))}</small></label>
        <label class="f"><span>${esc(t('amount'))}</span><input class="inp" type="number" min="1" id="eq" value="${MG.q || 1}"></label></div>
        <label class="f"><span>${esc(t('pvModel'))}</span><span class="row" style="gap:.4rem"><input class="inp" id="emd" maxlength="60" value="${esc(ed.model || '')}" spellcheck="false" placeholder="p_bottlejd01x" style="flex:1"><button class="hb t3" id="emd3" title="${esc(t('pv3d'))}">${ic('box')}</button></span></label>
        <label class="f"><span>${esc(t('cat'))}</span></label>${catChips(ed.cat || 'outros', 'data-ecat')}
        <div class="actions"><button class="btn cy sm" id="esave">${ic('save')} ${esc(t('save'))}</button><button class="btn gh sm" id="eput" ${ed.have ? '' : 'disabled'}>${ic('plus')} ${esc(t('put'))}</button>
          <button class="btn gh sm" id="etake" ${ed.stock ? '' : 'disabled'}>${esc(t('take'))}</button>${ed.stock ? '' : `<button class="btn gh sm red" id="erm">${ic('trash')} ${esc(t('removeLine'))}</button>`}</div></div>` : ''}</div></div>`;
  bindHead(p);
  const upd = (r) => { if (r) S.d = r; manage(); };
  if ($('mback')) $('mback').onclick = async () => { const r = await srv('stall', MG.back); if (r) { S.view = 'stall'; S.d = r; render(); } };
  $('iname').oninput = (e) => { I.name = e.target.value; };
  $('idesc').oninput = (e) => { I.desc = e.target.value; };
  p.querySelectorAll('[data-logo]').forEach((b) => b.onclick = () => { I.icon = b.dataset.logo; manage(); });
  $('ipv').onchange = (e) => { I.preview = e.target.checked; };
  if ($('emd3')) $('emd3').onclick = () => test3d($('emd').value);
  $('isave').onclick = async () => { const r = await srv('ownerInfo', { stall: d.id, name: I.name, desc: I.desc, icon: I.icon, preview: I.preview }); if (r) { MG.info = null; upd(r); } };
  $('wd').oninput = (e) => { MG.wd = e.target.value; };
  $('wall').onclick = () => { MG.wd = fmt(d.till); manage(); };
  $('wgo').onclick = async () => { const r = await srv('ownerWithdraw', { stall: d.id, amount: Number(MG.wd) || 0 }); MG.wd = ''; upd(r); };
  p.querySelectorAll('[data-ip]').forEach((b) => b.onclick = () => { MG.pick = Number(b.dataset.ip); MG.n = 1; MG.edit = null; manage(); });
  p.querySelectorAll('[data-ncat]').forEach((b) => b.onclick = () => { MG.cat = b.dataset.ncat; manage(); });
  if ($('mn')) $('mn').oninput = (e) => { MG.n = Math.max(1, Number(e.target.value) || 1); };
  if ($('mp')) $('mp').oninput = (e) => { MG.price = e.target.value; };
  if ($('madd')) $('madd').onclick = async () => {
    if (!(Number(MG.price) > 0)) { toast(t('needPrice'), 'error'); return; }
    const r = await srv('ownerPut', { stall: d.id, item: sel.item, n: MG.n, price: Number(MG.price), cat: MG.cat || 'outros' }); MG.pick = null; MG.price = ''; MG.cat = ''; upd(r);
  };
  p.querySelectorAll('[data-ed]').forEach((b) => b.onclick = () => { const k = Number(b.dataset.ed); MG.edit = MG.edit === k ? null : k; MG.pick = null; MG.q = 1; manage(); });
  if (ed) {
    let ecat = ed.cat || 'outros';
    p.querySelectorAll('[data-ecat]').forEach((b) => b.onclick = () => { ecat = b.dataset.ecat; p.querySelectorAll('[data-ecat]').forEach((x) => x.classList.toggle('on', x === b)); });
    $('eq').oninput = (e) => { MG.q = Math.max(1, Number(e.target.value) || 1); };
    $('esave').onclick = async () => upd(await srv('ownerPrice', { stall: d.id, idx: ed.idx, price: Number($('ep').value) || 0, cat: ecat, model: $('emd').value.trim() }));
    $('eput').onclick = async () => upd(await srv('ownerPut', { stall: d.id, item: ed.item, n: MG.q || 1 }));
    $('etake').onclick = async () => upd(await srv('ownerTake', { stall: d.id, idx: ed.idx, n: MG.q || 1 }));
    if ($('erm')) $('erm').onclick = async () => { MG.edit = null; upd(await srv('ownerTake', { stall: d.id, idx: ed.idx, n: 0, remove: true })); };
  }
}

function render() {
  if (S.view !== 'stall') { SH.tab = 'shop'; if (SH.pv != null) { SH.pv = null; post('previewOff'); } }
  if (S.view === 'manage') return manage();
  if (S.view === 'stall') (S.d.kind === 'jogadores' ? stallPlayers : stallOfficial)();
  else if (S.view === 'sell') sell();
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
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.view) { if (SH.pv != null) pvStop(); else close(); } });
// testar o modelo 3D: a tela some, o prop gira 6 s na frente do personagem e a tela volta igual
function test3d(model) {
  model = String(model || '').trim();
  if (!model) { toast(t('pvModel'), 'error'); return; }
  document.body.classList.add('t3d');
  post('adminTest3d', { model });
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'test3dDone') { document.body.classList.remove('t3d'); return; }
  if (m.action === 'open') {
    S.view = m.view; S.d = m.data || {}; S.lang = m.lang || S.lang; if (m.img) S.img = m.img;
    if (m.view === 'stall') { SH.cart = {}; SH.q = ''; SH.cat = ''; SH.tab = 'shop'; SH.pv = null; SH.auto = true; PL.q = ''; PL.qty = {}; }
    if (m.view === 'sell') SL.sel = null;
    if (m.view === 'admin') A.data = S.d;
    render();
  } else if (m.action === 'close') { S.view = null; panel().hidden = true; }
  else if (m.action === 'toast') toast(m.msg, m.kind);
  else if (m.action === 'hint') hint(m);
  else if (m.action === 'aim') aimHud(m);
  else if (m.action === 'prevPlaced') { if (A.cur) A.cur.prev = m.pos; if (S.view === 'admin') admin(); }
  else if (m.action === 'previewFail') { SH.pv = null; if (S.view === 'stall') stallOfficial(); }
  else if (m.action === 'placed') { if (A.cur) Object.assign(A.cur, m.pos); if (S.view === 'admin') admin(); }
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
