'use strict';
/* ==========================================================================
   Garden Imobiliária · telas
   Painel central da staff (admin) + mini painéis de jogador: revista do catálogo,
   menu da casa, mesa do corretor, contrato e escritura.
   ========================================================================== */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Imobiliaria';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const fmt = (v) => Number(v || 0).toFixed(2);
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const day = (ts) => ts ? new Date(ts * 1000).toLocaleDateString('pt-BR') : '—';
const dt = (ts) => ts ? new Date(ts * 1000).toLocaleString('pt-BR') : '—';

const IC = {
  house: '<path d="M3 11 12 4l9 7"/><path d="M5 10v10h14V10"/><path d="M10 20v-6h4v6"/>',
  key: '<circle cx="8" cy="15" r="4"/><path d="m11 12 9-9M17 6l3 3M14 9l2 2"/>',
  map: '<path d="m3 6 6-2 6 2 6-2v14l-6 2-6-2-6 2z"/><path d="M9 4v14M15 6v14"/>',
  pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>',
  x: '<path d="M18 6 6 18M6 6l12 12"/>', check: '<path d="M20 6 9 17l-5-5"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>',
  aim: '<circle cx="12" cy="12" r="8"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>', user: '<circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/>',
  tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', lock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
  unlock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 7.5-2"/>', box: '<path d="M21 8 12 3 3 8v8l9 5 9-5z"/><path d="m3 8 9 5 9-5M12 13v8"/>',
  coat: '<path d="M8 3 4 7l2 3v11h12V10l2-3-4-4"/><path d="M8 3c1 2 3 3 4 3s3-1 4-3"/>', ticket: '<path d="M3 8a2 2 0 0 0 0 4v4h18v-4a2 2 0 0 0 0-4V4H3z"/><path d="M13 4v16"/>',
  shield: '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>', cog: '<circle cx="12" cy="12" r="3"/><path d="M19 12a7 7 0 0 0-.1-1.2l2-1.6-2-3.4-2.4 1a7 7 0 0 0-2-1.2L14 3h-4l-.5 2.6a7 7 0 0 0-2 1.2l-2.4-1-2 3.4 2 1.6A7 7 0 0 0 5 12c0 .4 0 .8.1 1.2l-2 1.6 2 3.4 2.4-1a7 7 0 0 0 2 1.2L10 21h4l.5-2.6a7 7 0 0 0 2-1.2l2.4 1 2-3.4-2-1.6c.1-.4.1-.8.1-1.2z"/>',
  list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>', door: '<path d="M5 21V4a1 1 0 0 1 1-1h12a1 1 0 0 1 1 1v17"/><path d="M3 21h18M14 12h.01"/>',
  sync: '<path d="M21 12a9 9 0 0 1-15 6.7L3 16M3 12a9 9 0 0 1 15-6.7L21 8"/><path d="M21 3v5h-5M3 21v-5h5"/>', brief: '<rect x="3" y="7" width="18" height="13" rx="2"/><path d="M8 7V5a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.house}</svg>`;

const L = {
  pt: {
    close: 'Fechar', save: 'Salvar', del: 'Apagar', sure: 'Clique de novo', here: 'Aqui', aim: 'Mira', tp: 'Ir', clear: 'Limpar', none: '—', yes: 'Sim', no: 'Não', days: 'dias',
    // revista
    magTitle: "Imóveis de Saint Denis", magSub: 'Catálogo da Imobiliária · edição semanal', all: 'Todas', sale: 'À venda', sold: 'Vendidas', vip: 'VIP', mine: 'Minhas',
    buyNow: 'Comprar', rentNow: 'Alugar', payWith: 'Pagar com', youHave: 'Na mão', s_directBuy: 'Compra direta pelo catálogo (dinheiro do jogo)', mapSale: 'Mapa: à venda', mapSold: 'Mapa: vendidas', gps: 'Marcar no mapa', buySite: 'Comprar no site', renew: 'Renovar escritura', redeem: 'Resgatar', codePh: 'Garden-XXXX-XXXX',
    redeemTip: 'Comprou pelo site? Digite aqui o código que a staff te enviou.', stSale: 'À VENDA', stSold: 'VENDIDA', stVip: 'EXCLUSIVO VIP', stRes: 'RESERVADA', stCust: 'CUSTÓDIA', stMine: 'SUA',
    pickT: 'Escolha o interior', pickTip: 'Este endereço pode ter o interior que você quiser. O preço é o do interior escolhido.', pickNone: 'Nenhum interior à venda no momento.', pickLater: 'A escolher', intPick: 'Escolhido na compra (o comprador escolhe)', saleT: 'Oferecer na compra', intPrice: 'Preço de venda', intRent: 'Aluguel / semana', intSaleTip: 'Ligado: aparece como opção para quem compra um endereço sem interior fixo, com este preço e esta classe.', codeInt: 'Interior (casa sem interior fixo)',
    facade: 'Endereço de fachada', interior: 'Interior', rooms: 'Cômodos', cls: 'Classe', rent: 'Aluguel / semana', price: 'Valor', vipAsk: 'Exclusivo VIP · tratar na imobiliária', until: 'Escritura válida até',
    empty: 'Nenhuma casa nesta seção.', choose: 'Escolha uma casa na lista.', extras: 'Extras', kitchen: 'Cozinha', wardrobe: 'Guarda-roupa de looks', wardrobeFull: 'Guarda-roupa geral', stashUp: 'Baú ampliado',
    // casa
    houseMenu: 'Minha casa', owner: 'Dono', residents: 'Moradores', addRes: 'Adicionar quem está perto', noNear: 'Ninguém por perto.', keys: 'Chaves', copyKey: 'Fazer cópia', changeLock: 'Trocar fechadura',
    stash: 'Baú', lock: 'Trancada', unlock: 'Destrancada', transfer: 'Transferir casa', transferTip: 'Passa a casa para quem está do seu lado (taxa da imobiliária).', payRent: 'Pagar aluguel', rentUntil: 'Aluguel pago até',
    deedUntil: 'Escritura até', noDeadline: 'sem prazo', openWardrobe: 'Trocar de roupa', expires: 'vence em %s dia(s)',
    // corretor
    broker: 'Mesa do corretor', onDuty: 'Em serviço', offDuty: 'Fora de serviço', duty: 'Bater o ponto', forSale: 'Casas à venda', propose: 'Propor ao cliente', mode: 'Tipo', buy: 'Compra', rentM: 'Aluguel',
    client: 'Cliente', send: 'Enviar proposta', commission: 'Comissão', salary: 'Salário', every: 'a cada %s min', brokerTip: 'Na porta da casa: segure ALT → Visita guiada (leva os clientes do lado para dentro).',
    // contrato
    contract: 'Contrato de Compra', contractR: 'Contrato de Aluguel', contractSub: "Cartório de Registro de Saint Denis", buyer: 'Comprador', brokerN: 'Corretor', valueL: 'Valor', pay: 'Pagamento',
    cash: 'Dinheiro', bank: 'Banco', sign: 'Assinar e pagar', refuse: 'Recusar', clause: 'O comprador declara ter visitado o imóvel e aceita o valor acima. As chaves e a escritura são entregues na assinatura.',
    clauseR: 'O inquilino paga o aluguel semanal no menu da casa. Atraso além da tolerância devolve o imóvel à imobiliária.',
    deed: 'Escritura', deedSub: 'Registro de propriedade',
    // admin
    admin: 'Imobiliária · Central', tHouses: 'Casas', tInts: 'Interiores', tCodes: 'Códigos VIP', tBrokers: 'Corretores', tEvict: 'Despejos', tLog: 'Registro', tCfg: 'Configurações',
    newHouse: 'Nova casa', newInt: 'Novo interior', code: 'Código', name: 'Nome', address: 'Endereço / bairro', status: 'Situação', interiorSel: 'Interior (vazio = só fachada)', stashW: 'Baú kg (0 = padrão)', stashS: 'Espaços (0 = padrão)',
    desc: 'Descrição (o site tem prioridade)', buyUrl: 'Link de compra (opcional)', door: 'Porta de fora', listed: 'No catálogo', blip: 'Ponto no mapa', vipF: 'VIP', stashPos: 'Baú desta casa (opcional)', bulk: 'Editar várias', bulkBack: 'Voltar', bulkTip: 'Marque as casas e mude só o que precisar. Campo em branco não muda nada.', keep: '— não mudar —', yes: 'Sim', no: 'Não', all: 'Todas', apply: 'Aplicar nas marcadas', none: 'Nenhuma', kitchenF: 'Cozinha', wardrobeF: 'Guarda-roupa de looks', wardrobeFullF: 'Guarda-roupa geral', listedF: 'No catálogo', blipF: 'Ponto no mapa', stashUpF: 'Ampliações do baú',
    ownerBox: 'Dono e prazo', setOwner: 'Dar para', addDays: '+ dias', noOwner: 'Sem dono', evict: 'Despejar', makeCode: 'Gerar código VIP', note: 'Observação (Pix, nome...)',
    entry: 'Entrada (onde nasce)', exit: 'Porta de saída', stashInt: 'Baú padrão', wardrobeInt: 'Guarda-roupa padrão', radius: 'Raio da área (m)', category: 'Categoria', notes: 'Notas', test: 'Testar', used: 'casas usam',
    back: 'Voltar ao mundo (/imvvoltar)', codesTip: 'Depois do pagamento: gere o código da casa e mande para o jogador. Ele resgata no Catálogo. O mesmo código renova a escritura de quem já é dono.',
    codeHouse: 'Casa', codeDays: 'Dias', made: 'Gerado', usedBy: 'Usado por', open: 'Abrir', returned: 'Devolvido', markDone: 'Marcar devolvido', stashCart: 'Baú no cartório',
    when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe', siteOk: 'Site ligado', siteOff: 'Site não configurado (server.cfg)', syncNow: 'Enviar ao site', since: 'desde',
    cfgKeys: 'Chaves e moradores', cfgVip: 'VIP e despejo', cfgRent: 'Aluguel', cfgBroker: 'Corretor', cfgStash: 'Baú', cfgSite: 'Site',
    s_keyCopy: 'Preço da cópia', s_keyLock: 'Preço da fechadura', s_maxResidents: 'Máx. moradores', s_knockSeconds: 'Bater: espera (s)', s_vipDays: 'Dias por código', s_vipWarnDays: 'Avisar X dias antes',
    s_vipWarnEvery: 'Aviso a cada (h)', s_vipGrace: 'Folga após vencer (h)', s_rentWarnDays: 'Avisar X dias antes', s_rentGraceDays: 'Tolerância (dias)', s_salary: 'Salário', s_salaryEvery: 'A cada (min)',
    s_afk: 'Parado sem receber (min)', s_commission: 'Comissão (0.08 = 8%)', s_visitMinutes: 'Visita (min)', s_visitRadius: 'Raio da visita (m)', s_payFromTreasury: 'Pagar pelo caixa da imobiliária (Garden-Banco)',
    s_resaleFee: 'Taxa de transferência', s_buyUrl: 'Link da loja (padrão)', s_upWeight: 'Ampliação: kg', s_upSlots: 'Ampliação: espaços', s_upMax: 'Máx. ampliações', s_duty: 'Ponto do corretor',
  },
  en: {
    close: 'Close', save: 'Save', del: 'Delete', sure: 'Click again', here: 'Here', aim: 'Aim', tp: 'Go', clear: 'Clear', none: '—', yes: 'Yes', no: 'No', days: 'days',
    magTitle: "Saint Denis Properties", magSub: 'Realty catalog · weekly edition', all: 'All', sale: 'For sale', sold: 'Sold', vip: 'VIP', mine: 'Mine',
    buyNow: 'Buy', rentNow: 'Rent', payWith: 'Pay with', youHave: 'In hand', s_directBuy: 'Direct purchase from the catalog (in-game money)', mapSale: 'Map: for sale', mapSold: 'Map: sold', gps: 'Mark on map', buySite: 'Buy on the website', renew: 'Renew deed', redeem: 'Redeem', codePh: 'Garden-XXXX-XXXX',
    redeemTip: 'Bought on the website? Type the code the staff sent you.', stSale: 'FOR SALE', stSold: 'SOLD', stVip: 'VIP EXCLUSIVE', stRes: 'RESERVED', stCust: 'CUSTODY', stMine: 'YOURS',
    pickT: 'Choose the interior', pickTip: 'This address can have any interior you like. The price is the chosen interior price.', pickNone: 'No interior for sale right now.', pickLater: 'To be chosen', intPick: 'Chosen at purchase (buyer picks)', saleT: 'Offer at purchase', intPrice: 'Sale price', intRent: 'Rent / week', intSaleTip: 'On: shows up as an option for whoever buys an address without a fixed interior, with this price and class.', codeInt: 'Interior (house without fixed interior)',
    facade: 'Facade address', interior: 'Interior', rooms: 'Rooms', cls: 'Class', rent: 'Rent / week', price: 'Price', vipAsk: 'VIP exclusive · ask the realty', until: 'Deed valid until',
    empty: 'No houses in this section.', choose: 'Pick a house from the list.', extras: 'Extras', kitchen: 'Kitchen', wardrobe: 'Looks wardrobe', wardrobeFull: 'Full wardrobe', stashUp: 'Bigger chest',
    houseMenu: 'My house', owner: 'Owner', residents: 'Residents', addRes: 'Add someone nearby', noNear: 'Nobody nearby.', keys: 'Keys', copyKey: 'Copy key', changeLock: 'Change lock',
    stash: 'Chest', lock: 'Locked', unlock: 'Unlocked', transfer: 'Transfer house', transferTip: 'Gives the house to the person next to you (realty fee).', payRent: 'Pay rent', rentUntil: 'Rent paid until',
    deedUntil: 'Deed until', noDeadline: 'no deadline', openWardrobe: 'Change clothes', expires: 'expires in %s day(s)',
    broker: 'Broker desk', onDuty: 'On duty', offDuty: 'Off duty', duty: 'Clock in/out', forSale: 'Houses for sale', propose: 'Offer to client', mode: 'Type', buy: 'Purchase', rentM: 'Rent',
    client: 'Client', send: 'Send offer', commission: 'Commission', salary: 'Salary', every: 'every %s min', brokerTip: 'At the door: hold ALT → Guided visit (takes the clients next to you inside).',
    contract: 'Purchase Contract', contractR: 'Lease Contract', contractSub: "Saint Denis Registry Office", buyer: 'Buyer', brokerN: 'Broker', valueL: 'Amount', pay: 'Payment',
    cash: 'Cash', bank: 'Bank', sign: 'Sign and pay', refuse: 'Refuse', clause: 'The buyer declares having visited the property and accepts the amount above. Keys and deed are handed over on signing.',
    clauseR: 'The tenant pays the weekly rent in the house menu. Being late beyond the grace period returns the property to the realty.',
    deed: 'Deed', deedSub: 'Property record',
    admin: 'Realty · Central', tHouses: 'Houses', tInts: 'Interiors', tCodes: 'VIP codes', tBrokers: 'Brokers', tEvict: 'Evictions', tLog: 'Log', tCfg: 'Settings',
    newHouse: 'New house', newInt: 'New interior', code: 'Code', name: 'Name', address: 'Address / district', status: 'Status', interiorSel: 'Interior (empty = facade only)', stashW: 'Chest kg (0 = default)', stashS: 'Slots (0 = default)',
    desc: 'Description (website wins)', buyUrl: 'Buy link (optional)', door: 'Outside door', listed: 'In catalog', blip: 'Map point', vipF: 'VIP', stashPos: 'This house chest (optional)', bulk: 'Edit many', bulkBack: 'Back', bulkTip: 'Tick the houses and change only what you need. Empty fields change nothing.', keep: '— keep —', yes: 'Yes', no: 'No', all: 'All', apply: 'Apply to ticked', none: 'None', kitchenF: 'Kitchen', wardrobeF: 'Looks wardrobe', wardrobeFullF: 'Full wardrobe', listedF: 'In catalog', blipF: 'Map point', stashUpF: 'Chest upgrades',
    ownerBox: 'Owner and deadline', setOwner: 'Give to', addDays: '+ days', noOwner: 'No owner', evict: 'Evict', makeCode: 'Generate VIP code', note: 'Note (payment, name...)',
    entry: 'Entry (spawn)', exit: 'Exit door', stashInt: 'Default chest', wardrobeInt: 'Default wardrobe', radius: 'Area radius (m)', category: 'Category', notes: 'Notes', test: 'Test', used: 'houses use it',
    back: 'Back to the world (/imvvoltar)', codesTip: 'After payment: generate the house code and send it to the player. They redeem it in the Catalog. The same code renews the deed of the current owner.',
    codeHouse: 'House', codeDays: 'Days', made: 'Made', usedBy: 'Used by', open: 'Open', returned: 'Returned', markDone: 'Mark returned', stashCart: 'Registry chest',
    when: 'When', who: 'Who', action: 'Action', info: 'Detail', siteOk: 'Website on', siteOff: 'Website not set (server.cfg)', syncNow: 'Send to website', since: 'since',
    cfgKeys: 'Keys and residents', cfgVip: 'VIP and eviction', cfgRent: 'Rent', cfgBroker: 'Broker', cfgStash: 'Chest', cfgSite: 'Website',
    s_keyCopy: 'Key copy price', s_keyLock: 'Lock price', s_maxResidents: 'Max residents', s_knockSeconds: 'Knock wait (s)', s_vipDays: 'Days per code', s_vipWarnDays: 'Warn X days before',
    s_vipWarnEvery: 'Warn every (h)', s_vipGrace: 'Grace after expiry (h)', s_rentWarnDays: 'Warn X days before', s_rentGraceDays: 'Grace (days)', s_salary: 'Salary', s_salaryEvery: 'Every (min)',
    s_afk: 'Idle without pay (min)', s_commission: 'Commission (0.08 = 8%)', s_visitMinutes: 'Visit (min)', s_visitRadius: 'Visit radius (m)', s_payFromTreasury: 'Pay from the realty account (Garden-Banco)',
    s_resaleFee: 'Transfer fee', s_buyUrl: 'Shop link (default)', s_upWeight: 'Upgrade: kg', s_upSlots: 'Upgrade: slots', s_upMax: 'Max upgrades', s_duty: 'Broker point',
  },
};
const S = { panel: null, d: null, lang: 'pt', money: '$', classes: {}, tab: 'houses', sel: null, f: 'all', edit: null };
const t = (k, ...a) => { let s = (L[S.lang] || L.pt)[k] ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace('%s', v); }); return s; };
const cls = (c) => { const x = S.classes[c]; return x ? (x[S.lang] || x.pt) : (c || ''); };
const root = () => $('#root');
function toast(msg) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = msg; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3500); }
function head(title, sub, icon) {
  return `<div class="head" data-drag><span class="sticker">${ic(icon)}</span><div class="tt"><h1>${esc(title)}</h1><p>${esc(sub || '')}</p></div>
    <button class="hb" data-a="lang">${S.lang.toUpperCase()}</button><button class="hb" data-a="close">${ic('x')}</button></div>`;
}
function bindHead(r) {
  $$('[data-a="close"]', r).forEach((b) => b.onclick = close);
  $$('[data-a="lang"]', r).forEach((b) => b.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); });
}
function sure(btn, fn) { if (!btn.dataset.sure) { btn.dataset.sure = 1; btn.lastChild.textContent = t('sure'); return; } fn(); }
function close() { S.panel = null; root().innerHTML = ''; post('close'); }
document.addEventListener('keyup', (e) => { if (e.key === 'Escape' && S.panel) close(); });
const stTag = (h) => h.mine ? t('stMine') : h.status === 'vip' ? t('stVip') : (h.sold || h.status === 'vendida') ? t('stSold') : h.status === 'reservada' ? t('stRes') : h.status === 'custodia' ? t('stCust') : t('stSale');
const pos = (p) => p ? `<code>${(+p.x).toFixed(1)}, ${(+p.y).toFixed(1)}, ${(+p.z).toFixed(1)}</code>` : `<code>${t('none')}</code>`;

/* ======================================================================== folheto do catálogo */
function catalog() {
  const d = S.d, list = (d.houses || []).filter((h) => S.f === 'all' ? true : S.f === 'sale' ? (!h.sold && h.status !== 'vip') : S.f === 'sold' ? h.sold : S.f === 'vip' ? h.vip || h.status === 'vip' : h.mine);
  if (S.sel !== 'cover' && !list.some((h) => h.id === S.sel)) S.sel = 'cover';
  const h = list.find((x) => x.id === S.sel);
  const fb = (k) => `<button class="${S.f === k ? 'on' : ''}" data-f="${k}">${esc(t(k))}</button>`;
  const redeem = `<div class="redeem"><input id="code" placeholder="${esc(t('codePh'))}"><button class="btn w sm" id="rd">${ic('ticket')}${esc(t('redeem'))}</button></div>`;
  let page;
  if (!h) {
    page = `<div class="cover"><img src="img/garden-g.webp" alt=""><h2>${esc(t('magTitle'))}</h2><p>${esc(t('magSub'))}</p><p>${esc(t('redeemTip'))}</p>${redeem}
      ${list.length ? '' : `<p>${esc(t('empty'))}</p>`}</div>`;
  } else {
    const photos = (h.photos && h.photos.length ? h.photos : (h.cover ? [h.cover] : []));
    const cur = S.photo && photos.includes(S.photo) ? S.photo : (h.cover || photos[0] || '');
    const isVip = h.vip || h.status === 'vip';
    const ex = h.extras || {};
    // endereço sem interior fixo: o comprador escolhe o interior (o preço vem dele)
    const ints = d.interiors || [];
    const pick = h.pick && !h.sold;
    if (pick && !ints.some((i) => i.id === S.int)) S.int = ints.length ? ints[0].id : null;
    const pi = pick ? ints.find((i) => i.id === S.int) : null;
    const hp = pick ? (pi ? pi.price : 0) : h.price, hr = pick ? (pi ? pi.rent : 0) : h.rent;
    const pickBox = pick ? `<h3 style="margin:.2rem 0 0">${esc(t('pickT'))}</h3><div class="note">${esc(t('pickTip'))}</div>
      ${ints.length ? `<div style="display:flex;flex-direction:column;gap:.35rem">${ints.map((i) => `<div class="li${i.id === S.int ? ' on' : ''}" data-int="${i.id}"><span class="nm"><b>${esc(i.name)}</b><small>${esc(i.class)} · ${esc(cls(i.class))}${i.rooms ? ` · ${i.rooms} ${esc(t('rooms').toLowerCase())}` : ''}${i.rent ? ` · ${esc(t('rent'))}: ${fmt(i.rent)}` : ''}</small></span><span class="tag${i.id === S.int ? ' w' : ''}">${i.price ? fmt(i.price) : '—'}</span></div>`).join('')}</div>` : `<div class="note">${esc(t('pickNone'))}</div>`}` : '';
    page = `<div class="hero" style="background-image:url('${esc(cur)}')"><span class="tag ${h.sold && !h.mine ? '' : 'w'}">${esc(stTag(h))}</span></div>
      ${photos.length > 1 ? `<div class="thumbs">${photos.map((p) => `<i data-ph="${esc(p)}" class="${p === cur ? 'on' : ''}" style="background-image:url('${esc(p)}')"></i>`).join('')}</div>` : ''}
      <h2>${esc(h.name)}</h2><div class="addr">${esc(h.address || '')} · ${esc(h.code)}</div>
      <div class="facts"><div><b>${esc(t('cls'))}</b>${esc(pi ? pi.class : h.class)} · ${esc(cls(pi ? pi.class : h.class))}</div><div><b>${esc(t('interior'))}</b>${esc(h.facade ? t('facade') : (pick ? (pi ? pi.name : t('pickLater')) : (h.interior || '')))}</div>
        ${h.rooms ? `<div><b>${esc(t('rooms'))}</b>${h.rooms}</div>` : ''}
        ${(ex.kitchen || ex.wardrobe || ex.stashUp) ? `<div><b>${esc(t('extras'))}</b>${[ex.kitchen && t('kitchen'), ex.wardrobe && t('wardrobe'), ex.wardrobeFull && t('wardrobeFull'), ex.stashUp && t('stashUp')].filter(Boolean).join(' · ')}</div>` : ''}</div>
      ${h.desc ? `<div class="desc">${esc(h.desc)}</div>` : ''}
      ${pickBox}
      <div class="price">${esc(isVip && !h.sold ? t('vipAsk') : (hp ? `${fmt(hp)} ${S.money}` : ''))}${hr ? `<small class="muted" style="font:600 .74rem Inter"> · ${esc(t('rent'))}: ${fmt(hr)}</small>` : ''}</div>
      ${h.mine && h.until_ ? `<div class="note">${esc(t('until'))} ${day(h.until_)}</div>` : ''}
      ${d.directBuy && !h.sold && !isVip && h.status === 'venda' && (hp > 0 || hr > 0) ? `<div class="card" style="gap:.45rem">
        <div class="row sp"><span class="note">${esc(t('payWith'))}</span><div class="row"><button class="btn sm ${S.method !== 'bank' ? 'w' : 'g'}" data-pm="cash">${esc(t('cash'))}${d.cash !== undefined ? ` · ${fmt(d.cash)}` : ''}</button>${d.bank ? `<button class="btn sm ${S.method === 'bank' ? 'w' : 'g'}" data-pm="bank">${esc(t('bank'))}</button>` : ''}</div></div>
        <div class="row">${hp > 0 ? `<button class="btn w" data-buy="compra" style="flex:1">${ic('house')}<span>${esc(t('buyNow'))} · ${fmt(hp)}</span></button>` : ''}
          ${hr > 0 ? `<button class="btn g" data-buy="aluguel" style="flex:1">${ic('key')}<span>${esc(t('rentNow'))} · ${fmt(hr)}</span></button>` : ''}</div></div>` : ''}
      <div class="row"><button class="btn g sm" data-gps="${h.id}">${ic('pin')}${esc(t('gps'))}</button>
        ${(!h.sold || h.mine) && h.buyUrl ? `<button class="btn ${isVip || h.mine ? 'w' : 'o'} sm" data-url="${esc(h.buyUrl)}">${ic('ticket')}${esc(h.mine ? t('renew') : t('buySite'))}</button>` : ''}</div>
      ${(!h.sold || h.mine) ? redeem : ''}`;
  }
  root().innerHTML = `<div class="panel leaf" data-drag-panel="imv-leaf">${head(t('magTitle'), t('magSub'), 'house')}
    <div class="fil">${fb('all')}${fb('sale')}${fb('sold')}${fb('vip')}${fb('mine')}<span class="sep"></span>
      <button class="${d.blips && d.blips.sale ? 'on' : ''}" data-bl="sale">${ic('map')}${esc(t('mapSale'))}</button><button class="${d.blips && d.blips.sold ? 'on' : ''}" data-bl="sold">${ic('map')}${esc(t('mapSold'))}</button></div>
    <div class="lv"><div class="idx"><div class="ix${S.sel === 'cover' ? ' on' : ''}" data-h="cover"><div class="th" style="background:#ffffff url(img/garden-g.webp) center/60% no-repeat"></div><div style="min-width:0"><b>${esc(t('all'))}</b><small>${list.length}</small></div></div>
      ${list.map((x) => `<div class="ix${x.id === S.sel ? ' on' : ''}" data-h="${x.id}"><div class="th" style="background-image:url('${esc(x.cover || '')}')"></div><div style="min-width:0"><b>${esc(x.name)}</b><small>${esc(stTag(x))}</small></div></div>`).join('')}</div>
      <div class="pg">${page}</div></div></div>`;
  bindHead(root());
  $$('[data-f]').forEach((b) => b.onclick = () => { S.f = b.dataset.f; S.sel = 'cover'; catalog(); });
  $$('[data-h]').forEach((b) => b.onclick = () => { S.sel = b.dataset.h === 'cover' ? 'cover' : +b.dataset.h; S.photo = null; catalog(); });
  $$('[data-ph]').forEach((b) => b.onclick = () => { S.photo = b.dataset.ph; catalog(); });
  $$('[data-gps]').forEach((b) => b.onclick = () => { post('gps', { id: +b.dataset.gps }); toast(t('gps')); });
  $$('[data-url]').forEach((b) => b.onclick = () => { const u = b.dataset.url; try { window.invokeNative('openUrl', u); } catch (e) { toast(u); } });
  $$('[data-pm]').forEach((b) => b.onclick = () => { S.method = b.dataset.pm; catalog(); });
  $$('[data-int]').forEach((b) => b.onclick = () => { S.int = +b.dataset.int; catalog(); });
  $$('[data-buy]').forEach((b) => b.onclick = () => sure(b, async () => {
    const ok = await call('imv:buy', h.id, b.dataset.buy, S.method === 'bank' ? 'bank' : 'cash', h.pick ? S.int : null);
    if (ok) { const x = await call('imv:catalog'); if (x) { x.blips = d.blips; S.d = x; S.f = 'mine'; S.sel = h.id; catalog(); } }
  }));
  $$('[data-bl]').forEach((b) => b.onclick = async () => { const k = b.dataset.bl; d.blips = d.blips || {}; d.blips[k] = !d.blips[k]; const r = await post('blips', d.blips); if (r) d.blips = r; catalog(); });
  const rd = $('#rd');
  if (rd) rd.onclick = async () => { const v = $('#code').value.trim(); if (!v) return; const r = await post('redeem', { code: v }); if (r) { const x = await call('imv:catalog'); if (x) { x.blips = d.blips; S.d = x; S.f = 'mine'; catalog(); } } };
}

/* ======================================================================== escritura e contrato (documento no padrão Garden) */
function deed() {
  const d = S.d;
  root().innerHTML = `<div class="panel doc" data-drag-panel="imv-deed">${head(t('deed'), t('deedSub'), 'ticket')}
    <div class="docbody"><div class="sheet"><pre>${esc(d.text || '')}</pre></div>
      <div class="sheet"><div class="ln"><b>${esc(t('code'))}</b><span>${esc(d.serial || '')}</span></div><div class="ln"><b>${esc(t('owner'))}</b><span>${esc(d.owner || '')}</span></div></div>
      <div class="stampc">${S.lang === 'en' ? 'LAND<br>REGISTRY<br>OFFICE' : 'CARTÓRIO<br>DE<br>REGISTROS'}</div></div></div>`;
  bindHead(root());
}
function contract() {
  const d = S.d;
  S.method = S.method || 'cash';
  const rent = d.mode === 'aluguel';
  root().innerHTML = `<div class="panel doc" data-drag-panel="imv-contract">${head(rent ? t('contractR') : t('contract'), t('contractSub'), 'ticket')}
    <div class="docbody"><div class="sheet">
      <div class="ln"><b>${esc(t('name'))}</b><span>${esc(d.name)}</span></div><div class="ln"><b>${esc(t('address'))}</b><span>${esc(d.address || '')}</span></div>
      <div class="ln"><b>${esc(t('cls'))}</b><span>${esc(d.class)} · ${esc(cls(d.class))}</span></div><div class="ln"><b>${esc(t('interior'))}</b><span>${esc(d.interior || t('facade'))}</span></div>
      <div class="ln"><b>${esc(t('code'))}</b><span>${esc(d.code)}</span></div><div class="ln"><b>${esc(t('valueL'))}</b><span><b style="font:700 1rem Oswald;color:#ffffff;letter-spacing:.04em">${fmt(d.price)} ${esc(d.money)}</b>${rent ? ' / sem.' : ''}</span></div></div>
      <div class="clause">${esc(rent ? t('clauseR') : t('clause'))}</div>
      <div class="row sp"><span class="note">${esc(t('pay'))}</span><div class="row"><button class="btn sm ${S.method === 'cash' ? 'w' : 'g'}" data-m="cash">${esc(t('cash'))}</button>${d.bank ? `<button class="btn sm ${S.method === 'bank' ? 'w' : 'g'}" data-m="bank">${esc(t('bank'))}</button>` : ''}</div></div>
      <div class="sig"><div><div class="nm">${esc(d.broker)}</div><small>${esc(t('brokerN'))}</small></div><div><div class="nm" id="sg"></div><small>${esc(t('buyer'))} · ${esc(d.buyer)}</small></div></div>
      <div class="row"><button class="btn o" id="no" style="flex:1">${ic('x')}${esc(t('refuse'))}</button><button class="btn w" id="ok" style="flex:1.4">${ic('check')}${esc(t('sign'))}</button></div>
      <div class="note" style="text-align:center">${esc(d.date)}</div></div></div>`;
  bindHead(root());
  $$('[data-a="close"]').forEach((b) => b.onclick = () => { post('sign', { accept: false }); });
  $$('[data-m]').forEach((b) => b.onclick = () => { S.method = b.dataset.m; contract(); });
  $('#no').onclick = () => post('sign', { accept: false });
  $('#ok').onclick = () => { $('#sg').textContent = d.buyer; setTimeout(() => post('sign', { accept: true, method: S.method }), 500); };
}

/* ======================================================================== menu da casa (mini) */
function houseP() {
  const d = S.d;
  const left = d.until_ ? Math.ceil((d.until_ - d.now) / 86400) : 0;
  const ex = d.extras || {};
  root().innerHTML = `<div class="panel mini" data-drag-panel="imv-house">${head(d.name || t('houseMenu'), `${d.code} · ${d.address || ''}`, 'house')}
    <div class="body">
      <div class="card"><div class="row sp"><span class="tag w">${esc(d.class)} · ${esc(cls(d.class))}</span><span class="tag">${esc(d.interior || t('facade'))}</span></div>
        <div class="pt">${ic('user')}${esc(t('owner'))}: <b>${esc(d.owner || '')}</b></div>
        ${d.vip || d.until_ ? `<div class="pt">${ic('ticket')}${esc(t('deedUntil'))}: <b>${d.until_ ? day(d.until_) : t('noDeadline')}</b>${d.until_ ? ` · ${t('expires', Math.max(0, left))}` : ''}</div>` : ''}
        ${d.rent ? `<div class="pt">${ic('ticket')}${esc(t('rentUntil'))}: <b>${day(d.rentUntil)}</b> · ${fmt(d.rent)} ${S.money}</div>` : ''}
        <div class="pt">${ic('box')}${esc(t('stash'))}: <b>${Math.floor(d.stashW / 1000)} kg · ${d.stashS}</b>${ex.stashUp ? ` · ${ex.stashUp}/${d.upMax}` : ''}</div>
        <div class="row">${ex.kitchen ? `<span class="tag">${esc(t('kitchen'))}</span>` : ''}${ex.wardrobe ? `<span class="tag">${esc(t('wardrobe'))}</span>` : ''}${ex.wardrobeFull ? `<span class="tag">${esc(t('wardrobeFull'))}</span>` : ''}</div>
        <div class="row">${d.rent ? `<button class="btn w sm" id="rent">${ic('ticket')}${esc(t('payRent'))}</button>` : ''}
          ${(d.vip || d.until_) && d.buyUrl ? `<button class="btn g sm" data-url="${esc(d.buyUrl)}">${ic('ticket')}${esc(t('renew'))}</button>` : ''}
          ${ex.wardrobeFull ? `<button class="btn g sm" id="wrf">${ic('coat')}${esc(t('wardrobeFull'))}</button>` : ''}${(ex.wardrobe || ex.wardrobeFull) ? `<button class="btn g sm" id="wr">${ic('coat')}${esc(t('wardrobe'))}</button>` : ''}</div></div>
      ${d.isOwner ? `<h3>${esc(t('keys'))}</h3><div class="row"><button class="btn g sm" id="kc">${ic('key')}${esc(t('copyKey'))} · ${fmt(d.keyCopy)}</button><button class="btn g sm" id="kl">${ic('lock')}${esc(t('changeLock'))} · ${fmt(d.keyLock)}</button></div>
      <h3>${esc(t('residents'))} · ${(d.residents || []).length}/${d.maxResidents}</h3>
      <div class="col" style="overflow:visible">${(d.residents || []).map((r) => `<div class="li"><span class="nm"><b>${esc(r.name)}</b></span><button class="btn o sm red" data-rd="${esc(r.cid)}">${ic('trash')}</button></div>`).join('') || `<div class="note">—</div>`}</div>
      <button class="btn o sm" id="ra">${ic('user')}${esc(t('addRes'))}</button><div id="near"></div>
      <h3>${esc(t('transfer'))}</h3><div class="note">${esc(t('transferTip'))}</div><button class="btn o sm" id="tr">${ic('tp')}${esc(t('transfer'))}</button><div id="neart"></div>` : ''}
    </div></div>`;
  bindHead(root());
  const set = (r) => { if (r) { S.d = r; houseP(); } };
  const on = (id, fn) => { const b = $('#' + id); if (b) b.onclick = fn; };
  on('rent', async () => set(await call('imv:payRent', d.id)));
  on('wr', () => post('wardrobe', { id: d.id, kind: 'looks' }));
  on('wrf', () => post('wardrobe', { id: d.id, kind: 'full' }));
  on('kc', async () => set(await call('imv:keyCopy', d.id)));
  on('kl', (e) => sure(e.currentTarget, async () => set(await call('imv:changeLock', d.id))));
  $$('[data-rd]').forEach((b) => b.onclick = async () => set(await call('imv:resident', d.id, 'del', b.dataset.rd)));
  $$('[data-url]').forEach((b) => b.onclick = () => { try { window.invokeNative('openUrl', b.dataset.url); } catch (e) { toast(b.dataset.url); } });
  const near = async (box, fn) => {
    const list = await post('nearby', { radius: 5 }) || [];
    $(box).innerHTML = list.length ? list.map((p) => `<div class="li" data-p="${p.src}"><span class="nm"><b>${esc(p.name)}</b><small>#${p.src}</small></span>${ic('check')}</div>`).join('') : `<div class="note">${esc(t('noNear'))}</div>`;
    $$(box + ' [data-p]').forEach((b) => b.onclick = () => fn(+b.dataset.p, b));
  };
  on('ra', () => near('#near', async (p) => set(await call('imv:resident', d.id, 'add', p))));
  on('tr', () => near('#neart', (p, b) => sure(b, async () => { const r = await call('imv:transfer', d.id, p); if (r) close(); })));
}

/* ======================================================================== mesa do corretor (mini) */
function brokerP() {
  const d = S.d;
  const h = (d.houses || []).find((x) => x.id === S.sel);
  S.mode = S.mode || 'compra';
  if (h && h.pick && !(d.interiors || []).some((i) => i.id === S.int)) S.int = (d.interiors || [])[0] ? d.interiors[0].id : null;
  const bi = h && h.pick ? (d.interiors || []).find((i) => i.id === S.int) : null;
  root().innerHTML = `<div class="panel mid" data-drag-panel="imv-broker">${head(t('broker'), d.on ? `${t('onDuty')} · ${t('since')} ${dt(d.since)}` : t('offDuty'), 'brief')}
    <div class="row"><button class="btn ${d.on ? 'g' : 'w'} sm" id="duty">${ic('check')}${esc(t('duty'))}</button><span class="tag">${esc(t('commission'))} ${Math.round(d.commission * 100)}%</span>
      <span class="tag">${esc(t('salary'))} ${fmt(d.salary)} · ${esc(t('every', d.every))}</span></div>
    <div class="note">${esc(t('brokerTip'))}</div>
    <div class="cols" style="grid-template-columns:1fr 1fr"><div class="col"><h3>${esc(t('forSale'))}</h3>
      ${(d.houses || []).map((x) => `<div class="li${x.id === S.sel ? ' on' : ''}" data-h="${x.id}"><span class="nm"><b>${esc(x.name)}</b><small>${esc(x.code)} · ${esc(x.address || '')}</small></span><span class="tag">${x.vip ? 'VIP' : x.pick ? esc(t('pickLater')) : fmt(x.price)}</span></div>`).join('') || `<div class="empty">${esc(t('empty'))}</div>`}</div>
      <div class="col">${h ? `<h3>${esc(h.name)}</h3><div class="card"><div class="pt">${esc(t('cls'))}: <b>${esc(bi ? bi.class : h.class)} · ${esc(cls(bi ? bi.class : h.class))}</b></div><div class="pt">${esc(t('interior'))}: <b>${esc(h.pick ? (bi ? bi.name : t('pickLater')) : (h.interior || t('facade')))}</b></div>
        <div class="pt">${esc(t('price'))}: <b>${fmt(bi ? bi.price : h.price)}</b>${(bi ? bi.rent : h.rent) ? ` · ${esc(t('rent'))}: <b>${fmt(bi ? bi.rent : h.rent)}</b>` : ''}</div>
        <button class="btn g sm" data-gps="${h.id}">${ic('pin')}${esc(t('gps'))}</button></div>
        ${h.pick ? `<h3>${esc(t('pickT'))}</h3><div class="row" style="flex-wrap:wrap">${(d.interiors || []).map((i) => `<button class="btn sm ${i.id === S.int ? 'w' : 'g'}" data-bint="${i.id}">${esc(i.name)} · ${fmt(i.price)}</button>`).join('') || `<span class="note">${esc(t('pickNone'))}</span>`}</div>` : ''}
        <h3>${esc(t('propose'))}</h3><div class="row"><button class="btn sm ${S.mode === 'compra' ? 'w' : 'g'}" data-mo="compra">${esc(t('buy'))}</button>${(bi ? bi.rent : h.rent) ? `<button class="btn sm ${S.mode === 'aluguel' ? 'w' : 'g'}" data-mo="aluguel">${esc(t('rentM'))}</button>` : ''}</div>
        <button class="btn o sm" id="cl">${ic('user')}${esc(t('client'))}</button><div id="near"></div>` : `<div class="empty">${esc(t('choose'))}</div>`}</div></div></div>`;
  bindHead(root());
  $('#duty').onclick = async () => { const r = await call('imv:duty'); if (r) { const x = await call('imv:brokerInfo'); if (x) { S.d = x; brokerP(); } } };
  $$('[data-h]').forEach((b) => b.onclick = () => { S.sel = +b.dataset.h; brokerP(); });
  $$('[data-mo]').forEach((b) => b.onclick = () => { S.mode = b.dataset.mo; brokerP(); });
  $$('[data-bint]').forEach((b) => b.onclick = () => { S.int = +b.dataset.bint; brokerP(); });
  $$('[data-gps]').forEach((b) => b.onclick = () => { post('gps', { id: +b.dataset.gps }); toast(t('gps')); });
  const cl = $('#cl');
  if (cl) cl.onclick = async () => {
    const list = await post('nearby', { radius: 6 }) || [];
    $('#near').innerHTML = list.length ? list.map((p) => `<div class="li" data-p="${p.src}"><span class="nm"><b>${esc(p.name)}</b><small>#${p.src}</small></span><button class="btn w sm">${esc(t('send'))}</button></div>`).join('') : `<div class="note">${esc(t('noNear'))}</div>`;
    $$('#near [data-p]').forEach((b) => b.onclick = async () => { const r = await call('imv:offer', { house: h.id, target: +b.dataset.p, mode: S.mode, interior: h.pick ? S.int : null }); if (r) close(); });
  };
}

/* ======================================================================== painel central da staff */
const STATUS = ['venda', 'vendida', 'reservada', 'vip', 'custodia'];
function adminP() {
  const d = S.d;
  const tabs = [['houses', 'house', 'tHouses', (d.houses || []).length], ['ints', 'door', 'tInts', (d.interiors || []).length], ['codes', 'ticket', 'tCodes', (d.codes || []).filter((c) => !c.used_at).length],
    ['brokers', 'brief', 'tBrokers', (d.brokers || []).length], ['evict', 'box', 'tEvict', (d.evicted || []).filter((e) => !e.returned).length], ['log', 'list', 'tLog'], ['cfg', 'cog', 'tCfg']];
  root().innerHTML = `<div class="panel admin" data-drag-panel="imv-admin">${head(t('admin'), d.api || d.sync ? t('siteOk') : t('siteOff'), 'shield')}
    <div class="row sp"><div class="tabs">${tabs.map(([k, i, l, n]) => `<button class="tab${S.tab === k ? ' on' : ''}" data-t="${k}">${ic(i)}${esc(t(l))}${n ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div>
      <div class="row"><button class="btn g sm" id="sync">${ic('sync')}${esc(t('syncNow'))}</button><button class="btn g sm" id="back">${ic('tp')}${esc(t('back'))}</button></div></div>
    <div class="body" id="ab"></div></div>`;
  bindHead(root());
  $$('[data-t]').forEach((b) => b.onclick = () => { S.tab = b.dataset.t; S.edit = null; adminP(); });
  $('#sync').onclick = async () => setA(await call('imv:adminSync'));
  $('#back').onclick = () => call('imv:adminBack');
  ({ houses: aHouses, ints: aInts, codes: aCodes, brokers: aBrokers, evict: aEvict, log: aLog, cfg: aCfg }[S.tab] || aHouses)($('#ab'));
}
function setA(r) { if (r) { S.d = r; if (S.d.newCode) S.lastCode = S.d.newCode; adminP(); } }
const val = (id) => { const e = $('#' + id); return e ? e.value : ''; };
const posRow = (label, key, obj) => `<div class="li" style="cursor:default"><span class="nm"><b>${esc(label)}</b><small>${pos(obj[key])}</small></span>
  <button class="btn g sm" data-here="${key}">${ic('user')}${esc(t('here'))}</button><button class="btn g sm" data-aim="${key}">${ic('aim')}${esc(t('aim'))}</button>
  ${obj[key] ? `<button class="btn g sm" data-go="${key}">${ic('tp')}</button><button class="btn o sm" data-clr="${key}">${ic('x')}</button>` : ''}</div>`;
function bindPos(obj, rerender) {
  $$('[data-here]').forEach((b) => b.onclick = async () => { obj[b.dataset.here] = await post('here'); rerender(); });
  $$('[data-aim]').forEach((b) => b.onclick = async () => { const r = await post('aim', { title: b.closest('.li').querySelector('b').textContent }); if (r) obj[b.dataset.aim] = r; rerender(); });
  $$('[data-go]').forEach((b) => b.onclick = () => post('tp', obj[b.dataset.go]));
  $$('[data-clr]').forEach((b) => b.onclick = () => { obj[b.dataset.clr] = false; rerender(); });
}

function aHouses(el) {
  const d = S.d;
  if (S.edit && S.edit.id && !d.houses.some((h) => h.id === S.edit.id)) S.edit = null;
  const e = S.edit;
  if (S.bulk) return aBulk(el);
  el.innerHTML = `<div class="cols"><div class="col"><div class="row"><button class="btn w sm" id="nh">${ic('house')}${esc(t('newHouse'))}</button><button class="btn g sm" id="nb">${ic('check')}${esc(t('bulk'))}</button></div>
    ${d.houses.map((h) => `<div class="li${e && e.id === h.id ? ' on' : ''}" data-e="${h.id}"><span class="nm"><b>${esc(h.code)} · ${esc(h.name)}</b><small>${esc(h.address || '')} · ${esc(h.interior || (h.pick ? t('pickLater') : t('facade')))}${h.chavesBlip ? ' · blip #' + h.chavesBlip : ''}</small></span>
      <span class="tag${h.sold ? '' : ' w'}">${esc(h.sold ? (h.ownerName || t('stSold')) : h.status)}</span></div>`).join('') || `<div class="empty">—</div>`}</div>
    <div class="col">${e ? houseForm(e) : `<div class="empty">${esc(t('choose'))}</div>`}</div></div>`;
  $('#nb').onclick = () => { S.bulk = { ids: [] }; S.edit = null; adminP(); };
  $('#nh').onclick = () => { S.edit = { status: 'venda', class: 'B', price: 0, rent: 0, listed: true, blip: true, extras: {}, door: null }; adminP(); };
  $$('[data-e]').forEach((b) => b.onclick = () => { S.edit = JSON.parse(JSON.stringify(d.houses.find((h) => h.id === +b.dataset.e))); adminP(); });
  if (!e) return;
  const rer = () => { readHouse(e); adminP(); };
  bindPos(e, rer);
  $$('[data-tg]').forEach((b) => b.onclick = () => { const k = b.dataset.tg; if (k.startsWith('x.')) { e.extras = e.extras || {}; e.extras[k.slice(2)] = !e.extras[k.slice(2)]; } else e[k] = !e[k]; rer(); });
  $('#hs').onclick = async () => { readHouse(e); if (!e.door) return toast(t('door')); const r = await call('imv:adminHouse', e); if (r) { const id = e.id; setA(r); S.edit = JSON.parse(JSON.stringify((S.d.houses || []).find((h) => h.id === id) || S.d.houses[S.d.houses.length - 1])); adminP(); } };
  const del = $('#hd'); if (del) del.onclick = () => sure(del, async () => { S.edit = null; setA(await call('imv:adminHouseDel', e.id)); });
  const on = (id, fn) => { const b = $('#' + id); if (b) b.onclick = fn; };
  on('ev', (x) => sure(x.currentTarget, async () => { setA(await call('imv:adminEvict', e.id)); S.edit = JSON.parse(JSON.stringify(S.d.houses.find((h) => h.id === e.id))); adminP(); }));
  on('ad', async () => { setA(await call('imv:adminUntil', e.id, +val('adays') || 0)); S.edit = JSON.parse(JSON.stringify(S.d.houses.find((h) => h.id === e.id))); adminP(); });
  on('gc', async () => { setA(await call('imv:adminCode', e.id, +val('cdays') || S.d.settings.vipDays, val('cnote'), val('cint') ? +val('cint') : 0)); S.tab = 'houses'; adminP(); });
  on('so', async () => {
    const list = await post('nearby', { radius: 8 }) || [];
    $('#sol').innerHTML = list.length ? list.map((p) => `<div class="li" data-p="${p.src}"><span class="nm"><b>${esc(p.name)}</b><small>#${p.src}</small></span>${ic('check')}</div>`).join('') : `<div class="note">${esc(t('noNear'))}</div>`;
    $$('#sol [data-p]').forEach((b) => b.onclick = async () => { setA(await call('imv:adminOwner', e.id, +b.dataset.p, +val('odays') || 0)); S.edit = JSON.parse(JSON.stringify(S.d.houses.find((h) => h.id === e.id))); adminP(); });
  });
}
function aBulk(el) {
  const d = S.d, b = S.bulk;
  const yn = (id, label) => `<label class="f">${esc(label)}<select class="inp" id="${id}"><option value="">${esc(t('keep'))}</option><option value="1">${esc(t('yes'))}</option><option value="0">${esc(t('no'))}</option></select></label>`;
  el.innerHTML = `<div class="cols"><div class="col"><div class="row"><button class="btn g sm" id="bx">${ic('x')}${esc(t('bulkBack'))}</button><button class="btn o sm" id="ba">${esc(t('all'))}</button><button class="btn o sm" id="bn">${esc(t('none'))}</button></div>
    ${d.houses.map((h) => `<label class="li${b.ids.includes(h.id) ? ' on' : ''}" data-bk="${h.id}"><span class="nm"><b>${esc(h.code)} · ${esc(h.name)}</b><small>${esc(h.interior || (h.pick ? t('pickLater') : t('facade')))} · ${esc(h.class)} · ${fmt(h.price || 0)}</small></span><span class="tag${b.ids.includes(h.id) ? ' w' : ''}">${b.ids.includes(h.id) ? '✓' : ''}</span></label>`).join('')}</div>
    <div class="col"><h3>${esc(t('bulk'))} · ${b.ids.length}</h3><div class="note">${esc(t('bulkTip'))}</div>
      <div class="g3"><label class="f">${esc(t('interiorSel'))}<select class="inp" id="bint"><option value="">${esc(t('keep'))}</option><option value="pick">${esc(t('intPick'))}</option><option value="none">${esc(t('facade'))}</option>${(d.interiors || []).map((i) => `<option value="${i.id}">${esc(i.name)} · ${i.rooms || 0} ${esc(t('rooms').toLowerCase())}</option>`).join('')}</select></label>
        <label class="f">${esc(t('cls'))}<select class="inp" id="bcls"><option value="">${esc(t('keep'))}</option>${Object.keys(S.classes).map((c) => `<option value="${c}">${c} · ${esc(cls(c))}</option>`).join('')}</select></label>
        <label class="f">${esc(t('status'))}<select class="inp" id="bst"><option value="">${esc(t('keep'))}</option>${STATUS.map((s) => `<option>${s}</option>`).join('')}</select></label></div>
      <div class="g3"><label class="f">${esc(t('price'))}<input class="inp" id="bprice" type="number" step="0.01" placeholder="${esc(t('keep'))}"></label><label class="f">${esc(t('rent'))}<input class="inp" id="brent" type="number" step="0.01" placeholder="${esc(t('keep'))}"></label>${yn('bvip', t('vipF'))}</div>
      <div class="g3">${yn('bkit', t('kitchenF'))}${yn('bwr', t('wardrobeF'))}${yn('bwrf', t('wardrobeFullF'))}</div>
      <div class="g3">${yn('blist', t('listedF'))}${yn('bblip', t('blipF'))}<label class="f">${esc(t('stashUpF'))}<input class="inp" id="bup" type="number" min="0" placeholder="${esc(t('keep'))}"></label></div>
      <div class="g2"><label class="f">${esc(t('stashW'))}<input class="inp" id="bsw" type="number" placeholder="${esc(t('keep'))}"></label><label class="f">${esc(t('stashS'))}<input class="inp" id="bss" type="number" placeholder="${esc(t('keep'))}"></label></div>
      <div class="row"><button class="btn w" id="bgo">${ic('check')}${esc(t('apply'))}</button></div></div></div>`;
  $$('[data-bk]').forEach((x) => x.onclick = (ev) => { ev.preventDefault(); const id = +x.dataset.bk; b.ids = b.ids.includes(id) ? b.ids.filter((i) => i !== id) : b.ids.concat(id); adminP(); });
  $('#bx').onclick = () => { S.bulk = null; adminP(); };
  $('#ba').onclick = () => { b.ids = d.houses.map((h) => h.id); adminP(); };
  $('#bn').onclick = () => { b.ids = []; adminP(); };
  $('#bgo').onclick = async () => {
    if (!b.ids.length) return toast(t('none'));
    const f = {}, v = (id) => { const x = $('#' + id); return x ? x.value : ''; };
    const bool = (id, k) => { if (v(id) !== '') f[k] = v(id) === '1'; };
    const n = (id, k, mul) => { if (v(id) !== '') f[k] = (+v(id) || 0) * (mul || 1); };
    if (v('bint') !== '') f.interiorId = v('bint') === 'none' ? 'facade' : v('bint') === 'pick' ? '' : +v('bint');
    if (v('bcls')) f.class = v('bcls');
    if (v('bst')) f.status = v('bst');
    n('bprice', 'price'); n('brent', 'rent'); n('bup', 'stashUp'); n('bsw', 'stashW', 1000); n('bss', 'stashS');
    bool('bvip', 'vip'); bool('bkit', 'kitchen'); bool('bwr', 'wardrobe'); bool('bwrf', 'wardrobeFull'); bool('blist', 'listed'); bool('bblip', 'blip');
    if (!Object.keys(f).length) return toast(t('keep'));
    setA(await call('imv:adminBulk', b.ids, f));
  };
}
function readHouse(e) {
  const g = (id) => { const x = $('#' + id); return x ? x.value : undefined; };
  if (g('hcode') === undefined) return;
  Object.assign(e, { code: g('hcode'), name: g('hname'), address: g('haddr'), class: g('hcls'), status: g('hst'), price: +g('hprice') || 0, rent: +g('hrent') || 0,
    interiorId: g('hint') === 'facade' ? 'facade' : (g('hint') ? +g('hint') : ''), stashW: (+g('hsw') || 0) * 1000, stashS: +g('hss') || 0, desc: g('hdesc'), buyUrl: g('hurl') });
  e.extras = e.extras || {}; e.extras.stashUp = +g('hup') || 0;
}
function houseForm(e) {
  const d = S.d, ex = e.extras || {};
  const tg = (k, label, on) => `<label class="toggle${on ? ' on' : ''}" data-tg="${k}"><span></span>${esc(label)}</label>`;
  const left = e.until_ ? Math.ceil((e.until_ - d.now) / 86400) : 0;
  return `<h3>${esc(e.id ? `${e.code} · ${e.name}` : t('newHouse'))}</h3>
    <div class="g3"><label class="f">${esc(t('code'))}<input class="inp" id="hcode" value="${esc(e.code || '')}" placeholder="IMV-SD-001"></label><label class="f" style="grid-column:span 2">${esc(t('name'))}<input class="inp" id="hname" value="${esc(e.name || '')}"></label></div>
    <div class="g3"><label class="f" style="grid-column:span 2">${esc(t('address'))}<input class="inp" id="haddr" value="${esc(e.address || '')}"></label>
      <label class="f">${esc(t('cls'))}<select class="inp" id="hcls">${Object.keys(S.classes).map((c) => `<option value="${c}"${e.class === c ? ' selected' : ''}>${c} · ${esc(cls(c))}</option>`).join('')}</select></label></div>
    <div class="g4"><label class="f">${esc(t('status'))}<select class="inp" id="hst">${STATUS.map((s) => `<option${e.status === s ? ' selected' : ''}>${s}</option>`).join('')}</select></label>
      <label class="f">${esc(t('price'))}<input class="inp" id="hprice" type="number" step="0.01" value="${e.price || 0}"></label><label class="f">${esc(t('rent'))}<input class="inp" id="hrent" type="number" step="0.01" value="${e.rent || 0}"></label>
      <label class="f">${esc(t('interiorSel'))}<select class="inp" id="hint"><option value=""${!e.interiorId ? ' selected' : ''}>${esc(t('intPick'))}</option><option value="facade"${e.interiorId === 'facade' ? ' selected' : ''}>${esc(t('facade'))}</option>${(d.interiors || []).map((i) => `<option value="${i.id}"${e.interiorId === i.id ? ' selected' : ''}>${esc(i.name)}</option>`).join('')}</select></label></div>
    <div class="row">${tg('vip', t('vipF'), e.vip)}${tg('listed', t('listed'), e.listed !== false)}${tg('blip', t('blip'), e.blip !== false)}${tg('x.kitchen', t('kitchen'), ex.kitchen)}${tg('x.wardrobe', t('wardrobe'), ex.wardrobe)}${tg('x.wardrobeFull', t('wardrobeFull'), ex.wardrobeFull)}</div>
    <div class="g3"><label class="f">${esc(t('stashW'))}<input class="inp" id="hsw" type="number" value="${Math.round((e.stashW || 0) / 1000)}"></label><label class="f">${esc(t('stashS'))}<input class="inp" id="hss" type="number" value="${e.stashS || 0}"></label>
      <label class="f">${esc(t('stashUp'))}<input class="inp" id="hup" type="number" min="0" value="${ex.stashUp || 0}"></label></div>
    ${posRow(t('door'), 'door', e)}
    <label class="f">${esc(t('desc'))}<textarea class="inp" id="hdesc" rows="3">${esc(e.desc || '')}</textarea></label>
    <label class="f">${esc(t('buyUrl'))}<input class="inp" id="hurl" value="${esc(e.buyUrl || '')}" placeholder="${esc(d.settings.buyUrl || '')}"></label>
    <div class="row"><button class="btn w" id="hs">${ic('check')}${esc(t('save'))}</button>${e.id ? `<button class="btn o red" id="hd">${ic('trash')}<span>${esc(t('del'))}</span></button>` : ''}</div>
    ${e.id ? `<h3>${esc(t('ownerBox'))}</h3><div class="card">
      <div class="pt">${ic('user')}${esc(t('owner'))}: <b>${esc(e.ownerName || t('noOwner'))}</b>${e.until_ ? ` · ${esc(t('deedUntil'))} <b>${day(e.until_)}</b> (${left}d)` : ''}${e.rented ? ` · ${esc(t('rentUntil'))} <b>${day(e.rentUntil)}</b>` : ''}</div>
      ${(e.residents || []).length ? `<div class="note">${esc(t('residents'))}: ${e.residents.map((r) => esc(r.name)).join(', ')}</div>` : ''}
      <div class="row"><input class="inp" id="odays" type="number" placeholder="${esc(t('days'))} (0 = ${esc(t('noDeadline'))})" style="width:10rem"><button class="btn g sm" id="so">${ic('user')}${esc(t('setOwner'))}…</button>
        ${e.owner ? `<input class="inp" id="adays" type="number" placeholder="${esc(t('days'))}" style="width:6rem"><button class="btn g sm" id="ad">${esc(t('addDays'))}</button><button class="btn o sm red" id="ev">${ic('x')}<span>${esc(t('evict'))}</span></button>` : ''}</div>
      <div id="sol"></div></div>
      <h3>${esc(t('makeCode'))}</h3><div class="row">${!e.interiorId ? `<select class="inp" id="cint" style="width:14rem" title="${esc(t('codeInt'))}">${(d.interiors || []).filter((i) => i.sale).map((i) => `<option value="${i.id}">${esc(i.name)} · ${fmt(i.price)}</option>`).join('')}</select>` : ''}<input class="inp" id="cdays" type="number" value="${d.settings.vipDays}" style="width:6rem"><input class="inp" id="cnote" placeholder="${esc(t('note'))}" style="flex:1;width:auto"><button class="btn w sm" id="gc">${ic('ticket')}${esc(t('makeCode'))}</button></div>
      ${S.lastCode ? `<div class="codebox">${esc(S.lastCode)}</div>` : ''}` : ''}`;
}

function aInts(el) {
  const d = S.d;
  const e = S.edit;
  el.innerHTML = `<div class="cols"><div class="col"><button class="btn w sm" id="ni">${ic('door')}${esc(t('newInt'))}</button>
    ${(d.interiors || []).map((i) => `<div class="li${e && e.id === i.id ? ' on' : ''}" data-e="${i.id}"><span class="nm"><b>${esc(i.name)}</b><small>${esc(i.category || '')} · ${i.rooms || 0} ${esc(t('rooms').toLowerCase())} · ${i.used} ${esc(t('used'))}</small></span></div>`).join('') || `<div class="empty">—</div>`}</div>
    <div class="col">${e ? `<h3>${esc(e.name || t('newInt'))}</h3>
      <div class="g3"><label class="f" style="grid-column:span 2">${esc(t('name'))}<input class="inp" id="iname" value="${esc(e.name || '')}" placeholder="Braithwaite Manor"></label><label class="f">${esc(t('category'))}<input class="inp" id="icat" value="${esc(e.category || '')}" placeholder="Mansão"></label></div>
      <div class="g2"><label class="f">${esc(t('rooms'))}<input class="inp" id="irooms" type="number" value="${e.rooms || 1}"></label><label class="f">${esc(t('radius'))}<input class="inp" id="irad" type="number" value="${e.radius || 120}"></label></div>
      <div class="card" style="gap:.45rem"><label class="toggle${e.sale ? ' on' : ''}" id="isale"><span></span>${esc(t('saleT'))}</label><div class="note">${esc(t('intSaleTip'))}</div>
        <div class="g3"><label class="f">${esc(t('cls'))}<select class="inp" id="icls">${Object.keys(S.classes).map((c) => `<option value="${c}"${(e.class || 'B') === c ? ' selected' : ''}>${c} · ${esc(cls(c))}</option>`).join('')}</select></label>
          <label class="f">${esc(t('intPrice'))}<input class="inp" id="iprice" type="number" step="0.01" value="${e.price || 0}"></label><label class="f">${esc(t('intRent'))}<input class="inp" id="irent" type="number" step="0.01" value="${e.rent || 0}"></label></div></div>
      ${posRow(t('entry'), 'entry', e)}${posRow(t('exit'), 'exit', e)}${posRow(t('stashInt'), 'stash', e)}${posRow(t('wardrobeInt'), 'wardrobe', e)}
      <label class="f">${esc(t('notes'))}<textarea class="inp" id="inotes" rows="3">${esc(e.notes || '')}</textarea></label>
      <div class="row"><button class="btn w" id="is">${ic('check')}${esc(t('save'))}</button>${e.id ? `<button class="btn g" id="it">${ic('tp')}${esc(t('test'))}</button><button class="btn o red" id="idel">${ic('trash')}<span>${esc(t('del'))}</span></button>` : ''}</div>`
      : `<div class="empty">${esc(t('choose'))}</div>`}</div></div>`;
  $('#ni').onclick = () => { S.edit = { rooms: 1, radius: 120 }; adminP(); };
  $$('[data-e]').forEach((b) => b.onclick = () => { S.edit = JSON.parse(JSON.stringify(d.interiors.find((i) => i.id === +b.dataset.e))); adminP(); });
  if (!e) return;
  const read = () => { if (!$('#iname')) return; Object.assign(e, { name: val('iname'), category: val('icat'), rooms: +val('irooms') || 1, radius: +val('irad') || 120, notes: val('inotes'),
    class: val('icls') || 'B', price: +val('iprice') || 0, rent: +val('irent') || 0 }); };
  const sb = $('#isale'); if (sb) sb.onclick = () => { read(); e.sale = !e.sale; adminP(); };
  bindPos(e, () => { read(); adminP(); });
  $('#is').onclick = async () => { read(); const r = await call('imv:adminInterior', e); if (r) { setA(r); S.edit = JSON.parse(JSON.stringify(e.id ? S.d.interiors.find((i) => i.id === e.id) : S.d.interiors[S.d.interiors.length - 1])); adminP(); } };
  const it = $('#it'); if (it) it.onclick = () => post('adminTest', { id: e.id });
  const del = $('#idel'); if (del) del.onclick = () => sure(del, async () => { S.edit = null; setA(await call('imv:adminInteriorDel', e.id)); });
}
function aCodes(el) {
  const d = S.d;
  const hname = (id) => { const h = d.houses.find((x) => x.id === id); return h ? `${h.code} · ${h.name}` : `#${id}`; };
  el.innerHTML = `<div class="note">${esc(t('codesTip'))}</div>
    <div class="row"><select class="inp" id="ch" style="width:22rem">${d.houses.map((h) => `<option value="${h.id}">${esc(h.code)} · ${esc(h.name)}${h.sold ? ' · ' + esc(h.ownerName || '') : ''}</option>`).join('')}</select>
      <select class="inp" id="ci" style="width:16rem" title="${esc(t('codeInt'))}"><option value="">${esc(t('codeInt'))}: —</option>${(d.interiors || []).filter((i) => i.sale).map((i) => `<option value="${i.id}">${esc(i.name)} · ${fmt(i.price)}</option>`).join('')}</select>
      <input class="inp" id="cd" type="number" value="${d.settings.vipDays}" style="width:6rem"><input class="inp" id="cn" placeholder="${esc(t('note'))}" style="flex:1;width:auto"><button class="btn w sm" id="cg">${ic('ticket')}${esc(t('makeCode'))}</button></div>
    ${S.lastCode ? `<div class="codebox">${esc(S.lastCode)}</div>` : ''}
    <table class="t"><tr><th>${esc(t('code'))}</th><th>${esc(t('codeHouse'))}</th><th>${esc(t('codeDays'))}</th><th>${esc(t('made'))}</th><th>${esc(t('usedBy'))}</th><th>${esc(t('note'))}</th><th></th></tr>
    ${(d.codes || []).map((c) => `<tr><td><b style="user-select:text">${esc(c.code)}</b></td><td>${esc(hname(c.house))}</td><td>${c.days}</td><td>${esc(c.made_by)}<br><small class="muted">${dt(c.made_at)}</small></td>
      <td>${c.used_at ? `${esc(c.used_by)}<br><small class="muted">${dt(c.used_at)}</small>` : '—'}</td><td>${esc(c.note || '')}</td><td>${c.used_at ? '' : `<button class="btn o sm red" data-cdel="${esc(c.code)}">${ic('trash')}</button>`}</td></tr>`).join('')}</table>`;
  $('#cg').onclick = async () => setA(await call('imv:adminCode', +val('ch'), +val('cd') || d.settings.vipDays, val('cn'), val('ci') ? +val('ci') : 0));
  $$('[data-cdel]').forEach((b) => b.onclick = async () => setA(await call('imv:adminCodeDel', b.dataset.cdel)));
}
function aBrokers(el) {
  const d = S.d;
  el.innerHTML = (d.brokers || []).map((b) => `<div class="li" style="cursor:default"><span class="nm"><b>${esc(b.name)}</b><small>#${b.src} · ${esc(t('since'))} ${dt(b.since)}</small></span><span class="tag w">${esc(t('onDuty'))}</span></div>`).join('') || `<div class="empty">${esc(t('offDuty'))}</div>`;
}
function aEvict(el) {
  const d = S.d;
  el.innerHTML = `<table class="t"><tr><th>${esc(t('when'))}</th><th>${esc(t('codeHouse'))}</th><th>${esc(t('who'))}</th><th>${esc(t('stashCart'))}</th><th></th></tr>
    ${(d.evicted || []).map((e) => { const h = d.houses.find((x) => x.id === e.house); return `<tr><td>${dt(e.at)}</td><td>${esc(h ? h.code + ' · ' + h.name : '#' + e.house)}</td><td>${esc(e.name)}<br><small class="muted">${esc(e.cid)}</small></td><td><code>${esc(e.stash)}</code></td>
      <td><div class="row"><button class="btn g sm" data-op="${e.id}">${ic('box')}${esc(t('open'))}</button>${e.returned ? `<span class="tag">${esc(t('returned'))}</span>` : `<button class="btn o sm" data-ok="${e.id}">${ic('check')}${esc(t('markDone'))}</button>`}</div></td></tr>`; }).join('')}</table>`;
  $$('[data-op]').forEach((b) => b.onclick = async () => { await call('imv:adminEvicted', +b.dataset.op); close(); });
  $$('[data-ok]').forEach((b) => b.onclick = async () => setA(await call('imv:adminEvictedDone', +b.dataset.ok)));
}
function aLog(el) {
  el.innerHTML = `<table class="t"><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr>
    ${(S.d.log || []).map((l) => `<tr><td>${dt(l.at)}</td><td>${esc(l.who)}</td><td><b>${esc(l.action)}</b></td><td>${esc(l.info || '')}</td></tr>`).join('')}</table>`;
}
function aCfg(el) {
  const s = S.d.settings;
  const n = (k, step) => `<label class="f">${esc(t('s_' + k))}<input class="inp" data-s="${k}" type="number" step="${step || 1}" value="${s[k]}"></label>`;
  el.innerHTML = `<h3>${esc(t('cfgKeys'))}</h3><div class="g4">${n('keyCopy', .01)}${n('keyLock', .01)}${n('maxResidents')}${n('knockSeconds')}</div>
    <h3>${esc(t('cfgVip'))}</h3><div class="g4">${n('vipDays')}${n('vipWarnDays')}${n('vipWarnEvery')}${n('vipGrace')}</div>
    <h3>${esc(t('cfgRent'))}</h3><div class="g4">${n('rentWarnDays')}${n('rentGraceDays')}${n('resaleFee', .01)}</div>
    <h3>${esc(t('cfgBroker'))}</h3><div class="g4">${n('salary', .01)}${n('salaryEvery')}${n('afk')}${n('commission', .01)}${n('visitMinutes')}${n('visitRadius', .5)}</div>
    <label class="toggle${s.payFromTreasury ? ' on' : ''}" data-tgs="payFromTreasury"><span></span>${esc(t('s_payFromTreasury'))}</label>
    <label class="toggle${s.directBuy ? ' on' : ''}" data-tgs="directBuy"><span></span>${esc(t('s_directBuy'))}</label>
    <div class="li" style="cursor:default"><span class="nm"><b>${esc(t('s_duty'))}</b><small>${pos({ x: s.dutyX, y: s.dutyY, z: s.dutyZ })}</small></span><button class="btn g sm" id="dh">${ic('user')}${esc(t('here'))}</button></div>
    <h3>${esc(t('cfgStash'))}</h3><div class="g4">${n('upWeight')}${n('upSlots')}${n('upMax')}</div>
    <h3>${esc(t('cfgSite'))}</h3><label class="f">${esc(t('s_buyUrl'))}<input class="inp" data-s="buyUrl" value="${esc(s.buyUrl || '')}"></label>
    <div class="row"><button class="btn w" id="cs">${ic('check')}${esc(t('save'))}</button></div>`;
  const out = {};
  $$('[data-tgs]').forEach((b) => b.onclick = () => { const k = b.dataset.tgs; s[k] = !s[k]; out[k] = s[k]; b.classList.toggle('on', s[k]); });
  $('#dh').onclick = async () => { const p = await post('here'); if (p) { Object.assign(out, { dutyX: p.x, dutyY: p.y, dutyZ: p.z }); Object.assign(s, out); aCfg(el); } };
  $('#cs').onclick = async () => { $$('[data-s]').forEach((i) => { out[i.dataset.s] = i.type === 'number' ? +i.value : i.value; }); setA(await call('imv:adminSettings', out)); };
}

/* ======================================================================== geral */
function render() {
  if (S.panel === 'catalog') catalog();
  else if (S.panel === 'deed') deed();
  else if (S.panel === 'contract') contract();
  else if (S.panel === 'house') houseP();
  else if (S.panel === 'broker') brokerP();
  else if (S.panel === 'admin') adminP();
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') {
    S.panel = m.panel; S.d = m.data || {}; S.lang = m.lang || S.lang; S.money = m.money || S.money; S.classes = m.classes || S.classes;
    S.sel = m.panel === 'catalog' ? 'cover' : null; S.edit = null; S.photo = null; S.method = null;
    document.body.classList.remove('hid');
    render();
  } else if (m.action === 'close') { S.panel = null; root().innerHTML = ''; }
  else if (m.action === 'hide') document.body.classList.add('hid');
  else if (m.action === 'show') document.body.classList.remove('hid');
  else if (m.action === 'toast') toast(m.msg);
});
