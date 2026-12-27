// ============================================================================
//  Garden Ilegal · NUI
// ============================================================================
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Ilegal';
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const fmt = (v) => Number(v || 0).toFixed(2);
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) })
  .then((r) => r.json()).catch(() => ({}));
const S = { view: null, d: null, lang: 'pt', tab: null, sub: null, ed: null, cat: 'all' };
const L = (o) => (o && typeof o === 'object') ? (o[S.lang] || o.pt || o.en || '') : (o || '');
const img = (f) => (f && f.startsWith('nui://') ? f : ((S.d && S.d.img) || 'nui://rsg-inventory/html/images/') + (f || ''));
const mmss = (s) => { s = Math.max(0, Math.floor(s || 0)); return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`; };

const IC = {
  mask: '<path d="M3 9c3-2 6-2 9 0 3-2 6-2 9 0 0 5-3 8-6 8-1.5 0-2.3-1-3-2-.7 1-1.5 2-3 2-3 0-6-3-6-8Z"/><circle cx="8" cy="11" r="1.2"/><circle cx="16" cy="11" r="1.2"/>',
  eye: '<path d="M2 12s3.6-6 10-6 10 6 10 6-3.6 6-10 6S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/>',
  lens: '<circle cx="10" cy="10" r="6"/><path d="m20 20-5.5-5.5"/>',
  coin: '<circle cx="12" cy="12" r="8"/><path d="M12 8v8M9.5 10c0-1 1-1.6 2.5-1.6s2.5.6 2.5 1.6-1 1.4-2.5 1.8-2.5.8-2.5 1.8 1 1.6 2.5 1.6 2.5-.6 2.5-1.6"/>',
  lock: '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/><circle cx="12" cy="15.5" r="1.2"/>',
  hand: '<path d="M8 13V5.5a1.5 1.5 0 0 1 3 0V12m0-1V4.5a1.5 1.5 0 0 1 3 0V12m0-1V6.5a1.5 1.5 0 0 1 3 0V15a6 6 0 0 1-6 6h-1a6 6 0 0 1-5.2-3L3.5 14a1.5 1.5 0 0 1 2.6-1.5L8 15"/>',
  pkg: '<path d="M3 7.5 12 3l9 4.5v9L12 21l-9-4.5z"/><path d="M3 7.5 12 12l9-4.5M12 12v9"/>',
  users: '<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20c0-3.6 2.9-6.5 6.5-6.5s6.5 2.9 6.5 6.5M16 4.5a3.5 3.5 0 0 1 0 7M18 13.7c2.1.8 3.5 3 3.5 5.3"/>',
  star: '<path d="m12 3 2.8 5.7 6.2.9-4.5 4.4 1 6.2L12 17.3 6.5 20.2l1-6.2L3 9.6l6.2-.9z"/>',
  x: '<path d="M6 6l12 12M18 6 6 18"/>', check: '<path d="M5 12l4 4 10-10"/>',
  trash: '<path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/>', aim: '<circle cx="12" cy="12" r="7"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>',
  tp: '<path d="M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21Z"/><circle cx="12" cy="9.5" r="2.5"/>',
  up: '<path d="m6 15 6-6 6 6"/>', down: '<path d="m6 9 6 6 6-6"/>', crown: '<path d="m3 8 4.5 4L12 5l4.5 7L21 8l-2 11H5z"/>',
  signal: '<path d="M12 12h.01M8.5 15.5a5 5 0 0 1 0-7M15.5 8.5a5 5 0 0 1 0 7M5.6 18.4a9 9 0 0 1 0-12.8M18.4 5.6a9 9 0 0 1 0 12.8"/>',
  door: '<path d="M6 21V4h9l3 2v15M3 21h18M12 12h.01"/>', list: '<path d="M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01"/>',
  fire: '<path d="M12 21c4 0 7-2.8 7-7 0-4-3-6-4-10-2 2-3 4-3 6-1-1-2-2-2-4-3 2-5 5-5 8 0 4.2 3 7 7 7Z"/>', plus: '<path d="M12 5v14M5 12h14"/>',
  refresh: '<path d="M20 12a8 8 0 1 1-2.3-5.6M20 4v4h-4"/>', scroll: '<path d="M7 4h11a2 2 0 0 1 2 2v2h-4M7 4a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h9a2 2 0 0 0 2-2V8M7 4a2 2 0 0 1 2 2v12M11 9h5M11 13h5"/>',
  edit: '<path d="M4 20h4L19 9l-4-4L4 16zM14 6l4 4"/>', skull: '<path d="M12 3a8 8 0 0 0-8 8c0 2.6 1.3 4.6 3 5.6V20h10v-3.4c1.7-1 3-3 3-5.6a8 8 0 0 0-8-8Z"/><circle cx="9" cy="11" r="1.5"/><circle cx="15" cy="11" r="1.5"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.mask}</svg>`;
const KIND = { furto: { ic: 'hand', c: '#797f89' }, cofre: { ic: 'lock', c: '#80858e' }, espionagem: { ic: 'eye', c: '#7c818a' }, contrabando: { ic: 'pkg', c: '#7f848d' } };
const RLAB = { pt: { comum: 'Comum', lendario: 'Lendário', raro: 'Raro' }, en: { comum: 'Common', lendario: 'Legendary', raro: 'Rare' } };
const RCOL = { comum: '#c1bfbb', lendario: '#797f89', raro: '#80858e' };

const T = {
  pt: {
    contracts: 'Contratos', markMap: 'Marcar no mapa', marked: 'Marcado no mapa (GPS ligado).', group: 'Grupo', rep: 'Reputação', accept: 'Aceitar', abandon: 'Desistir', active: 'Em andamento', noActive: 'Nenhum contrato agora. Escolha um ao lado.',
    offers: 'O que tenho pra você', newIn: 'Novos trabalhos em', deliver: 'Entregar', toDeliver: 'Para entregar', expired: 'vencido', pays: 'paga', repPts: 'rep',
    stageGo: 'Vá até o local marcado', stageDeliver: 'Traga ao Informante', left: 'restam', noOffers: 'Volte mais tarde, ninguém precisa de nada agora.',
    level: 'Nível', next: 'Próximo nível em', max: 'Topo do submundo', furtos: 'Furtos', cofres: 'Cofres', contratos: 'Contratos', falhas: 'Falhas',
    createGroup: 'Criar um grupo', gname: 'Nome do grupo', gtag: 'Sigla', gtype: 'Tipo', gcolor: 'Cor', create: 'Criar por', inviteFrom: 'Convite de', accept2: 'Entrar', decline: 'Recusar',
    members: 'Membros', invite: 'Convidar quem está perto', nearbyNone: 'Ninguém perto de você.', refresh: 'Atualizar', signal: 'Sinal no mapa', leave: 'Sair do grupo', leaveQ: 'Sair? Clique de novo',
    kick: 'Remover', promote: 'Subir', demote: 'Descer', makeLeader: 'Passar a liderança', edit: 'Editar', motto: 'Lema', save: 'Salvar', online: 'online', offline: 'offline',
    noGroupHere: 'Você não está em um grupo. Fale com o Informante para criar um, ou aceite um convite.', myGroup: 'Meu grupo', groupLv: 'Nível do grupo',
    sell: 'Vender', buy: 'Comprar', rumors: 'Boatos', sellAll: 'Tudo', hot: 'em alta', hotToday: 'Hoje ele paga mais por:', have: 'tem', stock: 'estoque', needLv: 'nível',
    nothingSell: 'Nada que interesse a ele na sua bolsa.', nothingBuy: 'Ele não tem nada pra vender hoje.', unlimited: '∞',
    caseTitle: 'Caderno de investigação', caseSub: 'Pistas do mesmo suspeito se juntam sozinhas. Quanto mais pistas, mais o perfil aparece.', suspect: 'Suspeito', clues: 'pistas', crimes: 'crimes',
    initials: 'Iniciais', gname2: 'Grupo', fullname: 'Nome', missing: 'faltam %d pistas', identified: 'Identificado', loose: 'Pistas sem perfil (o suspeito cobria o rosto)',
    noClues: 'Nenhuma pista ainda. Com a lupa e o caderno na bolsa, as pistas que você recolher ficam coladas aqui.', glue: 'Colar pistas soltas', obsT: 'Anotações da luneta (compare com as pistas)', obsOne: 'Pessoa observada', glued: 'Pistas coladas no caderno.', detach: 'Destacar (vira item para entregar como prova)', inBag: 'solta na bolsa', burn: 'Queimar a pista', traits: 'O que se sabe',
    pickT: 'Mãos leves', lockT: 'Arrombando', pickHelp: 'ESPAÇO quando o ponteiro estiver no verde · um erro e a pessoa percebe', lockHelp: 'ESPAÇO quando a agulha passar no verde · erros podem quebrar a gazua',
    got: 'Conseguiu!', fail: 'Deu errado!', points: 'Pontos', items: 'Itens', groups: 'Grupos', scenes: 'Cenas', newPt: 'Novo', label: 'Nome', region: 'Região / cidade',
    mode: 'Tipo', mNpc: 'NPC', mProp: 'Objeto', mPonto: 'Só ponto', npc: 'NPC (modelo)', prop: 'Objeto (modelo)', blip: 'Blip', lvl: 'Nível', today: 'atende hoje',
    newItem: 'Novo item', iname: 'Nome do item (código)', ilabel: 'Nome na tela', idesc: 'Descrição', iimage: 'Imagem (arquivo do rsg-inventory)', iweight: 'Peso',
    icat: 'Categoria', ibuy: 'Loja (preço, 0 = não vende)', istock: 'Estoque (-1 = sem fim)', isell: 'Receptador paga', ilevel: 'Reputação mínima', iuniq: 'Único (com dados)', iuse: 'Usável',
    giveMe: 'Pegar 1', pv3dMark: 'Marcar local 3D', pv3dOff: 'Tirar', pv3dOn: 'Mostrar 3D', pv3dNone: 'Prévia 3D: local ainda não marcado', pv3dAt: 'Prévia 3D em', model3d: 'Modelo 3D (prop)', model3dTip: 'Nome do prop que aparece na prévia 3D da loja. Sem modelo, o item fica só na lista.', test3d: 'Testar', remove: 'Tirar de venda', del: 'Apagar', all: 'Todos', ferramenta: 'Ferramentas', saque: 'Saque', prova: 'Provas', insumo: 'Insumos', culprit: 'Culpado', cluesLeft: 'pistas no chão',
    adminTitle: 'Ilegal · Cadastro', adminSub: 'Informante, receptador, laboratório, cofres e locais de contrato', localHint: 'Locais de contrato: onde nascem alvos de furto, espionagem e entregas de contrabando.',
    deliverTo: 'Entregar em', secret: 'Um segredo', report: 'Relatório', clue: 'Pista', crime: 'Crime', found: 'Achado em', profile: 'Perfil', close: 'Fechar', cash: 'em dinheiro',
  },
  en: {
    contracts: 'Contracts', markMap: 'Mark on map', marked: 'Marked on the map (GPS on).', group: 'Group', rep: 'Reputation', accept: 'Accept', abandon: 'Give up', active: 'In progress', noActive: 'No contract now. Pick one on the side.',
    offers: 'What I have for you', newIn: 'New jobs in', deliver: 'Deliver', toDeliver: 'To deliver', expired: 'expired', pays: 'pays', repPts: 'rep',
    stageGo: 'Go to the marked area', stageDeliver: 'Bring it to the Informant', left: 'left', noOffers: 'Come back later, nobody needs anything now.',
    level: 'Level', next: 'Next level at', max: 'Top of the underworld', furtos: 'Thefts', cofres: 'Strongboxes', contratos: 'Contracts', falhas: 'Fails',
    createGroup: 'Create a group', gname: 'Group name', gtag: 'Tag', gtype: 'Type', gcolor: 'Color', create: 'Create for', inviteFrom: 'Invite from', accept2: 'Join', decline: 'Decline',
    members: 'Members', invite: 'Invite who is nearby', nearbyNone: 'Nobody near you.', refresh: 'Refresh', signal: 'Map signal', leave: 'Leave group', leaveQ: 'Leave? Click again',
    kick: 'Remove', promote: 'Promote', demote: 'Demote', makeLeader: 'Hand over leadership', edit: 'Edit', motto: 'Motto', save: 'Save', online: 'online', offline: 'offline',
    noGroupHere: 'You are not in a group. Talk to the Informant to create one, or accept an invite.', myGroup: 'My group', groupLv: 'Group level',
    sell: 'Sell', buy: 'Buy', rumors: 'Rumors', sellAll: 'All', hot: 'hot', hotToday: 'Today he pays more for:', have: 'have', stock: 'stock', needLv: 'level',
    nothingSell: 'Nothing in your bag he cares about.', nothingBuy: 'He has nothing to sell today.', unlimited: '∞',
    caseTitle: 'Case notebook', caseSub: 'Clues from the same suspect group up on their own. The more clues, the more the profile shows.', suspect: 'Suspect', clues: 'clues', crimes: 'crimes',
    initials: 'Initials', gname2: 'Group', fullname: 'Name', missing: '%d more clues', identified: 'Identified', loose: 'Clues with no profile (the suspect covered the face)',
    noClues: 'No clues yet. With the lens and the notebook in your bag, the clues you collect get pasted here.', glue: 'Paste loose clues', obsT: 'Spyglass notes (compare with the clues)', obsOne: 'Person observed', glued: 'Clues pasted in the notebook.', detach: 'Detach (becomes an item to hand in as evidence)', inBag: 'loose in the bag', burn: 'Burn the clue', traits: 'What is known',
    pickT: 'Light fingers', lockT: 'Cracking', pickHelp: 'SPACE when the needle is in the green · one miss and they notice', lockHelp: 'SPACE when the needle crosses the green · misses can break the lockpick',
    got: 'Got it!', fail: 'It went wrong!', points: 'Points', items: 'Items', groups: 'Groups', scenes: 'Scenes', newPt: 'New', label: 'Name', region: 'Region / town',
    mode: 'Type', mNpc: 'NPC', mProp: 'Object', mPonto: 'Point only', npc: 'NPC (model)', prop: 'Object (model)', blip: 'Blip', lvl: 'Level', today: 'open today',
    newItem: 'New item', iname: 'Item name (code)', ilabel: 'Display name', idesc: 'Description', iimage: 'Image (rsg-inventory file)', iweight: 'Weight',
    icat: 'Category', ibuy: 'Shop (price, 0 = not sold)', istock: 'Stock (-1 = endless)', isell: 'Fence pays', ilevel: 'Min. reputation', iuniq: 'Unique (with data)', iuse: 'Usable',
    giveMe: 'Take 1', pv3dMark: 'Mark 3D spot', pv3dOff: 'Remove', pv3dOn: 'Show 3D', pv3dNone: '3D preview: spot not marked yet', pv3dAt: '3D preview at', model3d: '3D model (prop)', model3dTip: 'Prop name shown in the shop 3D preview. With no model the item stays on the list only.', test3d: 'Test', remove: 'Remove from sale', del: 'Delete', all: 'All', ferramenta: 'Tools', saque: 'Loot', prova: 'Evidence', insumo: 'Supplies', culprit: 'Culprit', cluesLeft: 'clues on the ground',
    adminTitle: 'Illegal · Setup', adminSub: 'Informant, fence, strongboxes and contract spots', localHint: 'Contract spots: where theft and spying targets spawn and smuggling drops happen.',
    deliverTo: 'Deliver to', secret: 'A secret', report: 'Report', clue: 'Clue', crime: 'Crime', found: 'Found at', profile: 'Profile', close: 'Close', cash: 'in cash',
  },
};
const t = (k, ...a) => { let s = (T[S.lang] || T.pt)[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };

function toast(msg, kind) {
  const el = document.createElement('div');
  el.className = 'toast ' + (kind || '');
  el.textContent = msg;
  $('toasts').appendChild(el);
  setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 320); }, 4200);
}
function head(title, sub, icon, extra, dark) {
  return `<div class="head"><span class="sticker${dark ? ' dark' : ''}">${ic(icon)}</span><div class="tt"><h1>${esc(title)}</h1><p>${esc(sub || '')}</p></div>${extra || ''}
    <button class="hb" data-a="lang">${S.lang.toUpperCase()}</button><button class="hb x" data-a="close">${ic('x')}</button></div>`;
}
function bindHead(root) {
  root.querySelectorAll('[data-a="close"]').forEach((b) => b.onclick = close);
  root.querySelectorAll('[data-a="lang"]').forEach((b) => b.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); });
}
function tabs(list, cur) {
  return `<div class="tabs">${list.map(([k, i, n]) => `<button class="tab${cur === k ? ' on' : ''}" data-t="${k}">${ic(i)}${esc(t(k))}${n ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div>`;
}
function bindTabs(root, fn) { root.querySelectorAll('[data-t]').forEach((b) => b.onclick = () => { S.tab = b.dataset.t; fn(); }); }
function stepper(id, v, max) { return `<span class="stepper" data-st="${id}" data-max="${max || 99}"><button data-d="-1">−</button><input value="${v || 1}" readonly><button data-d="1">+</button></span>`; }
function bindSteppers(root) {
  root.querySelectorAll('[data-st]').forEach((st) => st.querySelectorAll('button').forEach((b) => b.onclick = () => {
    const i = st.querySelector('input'); i.value = Math.max(1, Math.min(Number(st.dataset.max), Number(i.value) + Number(b.dataset.d)));
  }));
}
const stv = (root, id) => Number((root.querySelector(`[data-st="${id}"] input`) || {}).value || 1);

// ---------------------------------------------------------------------------- Informante
function contactView() {
  const d = S.d, root = $('panel');
  root.className = 'panel'; root.hidden = false;
  S.tab = S.tab || 'contracts';
  const nd = (d.deliver || []).length;
  root.innerHTML = head(d.point.label, d.point.region, 'mask', `<span class="chip rep">${ic('star')} <b>${esc(d.rep.label)}</b></span><span class="chip cash">${ic('coin')} <b>${fmt(d.cash)}</b></span>`, true) +
    tabs([['contracts', 'scroll', nd], ['group', 'users'], ['rep', 'star']], S.tab) + `<div class="body" id="tb"></div>`;
  bindHead(root); bindTabs(root, contactView);
  const tb = $('tb');
  if (S.tab === 'group') groupBody(tb, d.group || {}, true);
  else if (S.tab === 'rep') repBody(tb);
  else contractsBody(tb);
}
function kindHead(k, title) { const K = KIND[k] || KIND.furto; return `<div class="k"><span style="--kc:${K.c};background:${K.c}">${ic(K.ic)}</span><b>${esc(title)}</b></div>`; }
function contractsBody(tb) {
  const d = S.d, a = d.active;
  tb.className = 'cols'; tb.style.display = 'grid';
  const act = a ? `<div class="offer active" style="--kc:${(KIND[a.kind] || {}).c}">${kindHead(a.kind, a.title)}<p>${esc(a.desc)}</p>
      <div class="row sp"><span class="tag ${a.stage === 'deliver' ? 'ok' : 'cy'}">${esc(a.stage === 'deliver' ? t('stageDeliver') : t('stageGo'))}</span><span class="timer">${mmss(a.left)}</span></div>
      <div class="pay"><b>${fmt(a.pay)}</b><span class="tag">+${a.rep} ${esc(t('repPts'))}</span></div>
      <div class="row"><button class="btn cy sm" id="markc" style="flex:1">${ic('tp')}${esc(t('markMap'))}</button><button class="btn gh red sm" id="aband">${ic('x')}${esc(t('abandon'))}</button></div></div>` : `<div class="card"><div class="empty">${esc(t('noActive'))}</div></div>`;
  const dl = (d.deliver || []).length ? `<h3>${esc(t('toDeliver'))}</h3><div class="list">${d.deliver.map((x) => `<div class="li${x.valid ? '' : ' off'}"><span class="ico"><img src="${esc(img(x.image))}"></span>
      <div class="nm"><b>${esc(x.label)}</b><small>${esc(x.title)}${x.valid ? ' · ' + fmt(x.pay) : ' · ' + t('expired')}</small></div><div class="acts"><button class="btn cy sm" data-dl="${x.slot}">${ic('check')}${esc(t('deliver'))}</button></div></div>`).join('')}</div>` : '';
  tb.innerHTML = `<div class="col"><h3>${esc(t('active'))}</h3>${act}${dl}</div>
    <div class="col"><div class="row sp"><h3 style="flex:1">${esc(t('offers'))}</h3><span class="tag">${esc(t('newIn'))} ${mmss(d.refreshIn)}</span></div>
    <div class="offers">${(d.offers || []).map((o) => `<div class="offer" style="--kc:${(KIND[o.kind] || {}).c}">${kindHead(o.kind, o.title)}<p>${esc(o.desc)}</p>
      <div class="pay"><span><b>${fmt(o.pay)}</b> <span class="tag">+${o.rep} ${esc(t('repPts'))}</span></span><button class="btn cy sm" data-acc="${o.key}" ${a ? 'disabled' : ''}>${ic('check')}${esc(t('accept'))}</button></div></div>`).join('') || `<div class="empty">${esc(t('noOffers'))}</div>`}</div></div>`;
  tb.querySelectorAll('[data-acc]').forEach((b) => b.onclick = async () => { b.disabled = true; const r = await post('accept', { key: Number(b.dataset.acc) }); if (r && r.data) { S.d = r.data; contactView(); } });
  tb.querySelectorAll('[data-dl]').forEach((b) => b.onclick = async () => { const r = await post('deliver', { slot: Number(b.dataset.dl) }); if (r && r.data) { S.d = r.data; contactView(); } });
  const mk = $('markc'); if (mk) mk.onclick = () => { post('markContract'); toast(t('marked'), 'success'); };
  const ab = $('aband'); if (ab) ab.onclick = async () => { const r = await post('abandon'); if (r && r.data && r.data.point) { S.d = r.data; contactView(); } };
}
function repBody(tb) {
  const r = S.d.rep;
  tb.className = 'body'; tb.style.display = '';
  const pct = r.next ? Math.min(100, ((r.xp - r.prev) / (r.next - r.prev)) * 100) : 100;
  tb.innerHTML = `<div class="card"><div class="row sp"><b style="font-family:Oswald;font-size:1.5rem;text-transform:uppercase">${esc(r.label)}</b><span class="tag cy">${esc(t('level'))} ${r.level}</span></div>
      <div class="bar"><i style="width:${pct}%"></i></div><small class="muted">${r.next ? `${r.xp} / ${r.next} · ${esc(t('next'))} ${r.next}` : esc(t('max'))}</small></div>
    <div class="stats"><div class="stat"><b>${r.furtos}</b><small>${esc(t('furtos'))}</small></div><div class="stat"><b>${r.cofres}</b><small>${esc(t('cofres'))}</small></div>
      <div class="stat"><b>${r.contratos}</b><small>${esc(t('contratos'))}</small></div><div class="stat"><b>${r.falhas}</b><small>${esc(t('falhas'))}</small></div></div>
    <div class="ladder">${(r.levels || []).map((l, i) => `<div class="rung${i + 1 === r.level ? ' on' : ''}${i + 1 > r.level ? ' lock' : ''}"><span class="n">${i + 1}</span><div style="flex:1"><b>${esc(l.label)}</b></div><span class="tag">${l.xp} xp</span></div>`).join('')}</div>`;
}

// ---------------------------------------------------------------------------- grupo
const GCOLORS = ['#787e88', '#666b74', '#80858e', '#797f89', '#797f89', '#e5e3df', '#5f636b', '#727780'];
async function groupAct(name, data) {
  const r = await post(name, data);
  if (r && ('group' in r)) {
    if (S.view === 'contact') { S.d.group = r.group; if (r.cash !== undefined) S.d.cash = r.cash; contactView(); }
    else { S.d = r; groupView(); }
  }
  return r;
}
function groupBody(tb, gd, canCreate) {
  tb.className = 'body'; tb.style.display = '';
  const g = gd.group, inv = gd.invite;
  let h = '';
  if (inv && !g) h += `<div class="card active"><div class="row sp"><div><small class="muted">${esc(t('inviteFrom'))} ${esc(inv.from)}</small><b style="display:block;font-family:Oswald;font-size:1.4rem;text-transform:uppercase">${esc(inv.name)}</b><span class="tag">${esc(inv.type)}</span></div>
    <div class="row"><button class="btn cy" data-ans="1">${ic('check')}${esc(t('accept2'))}</button><button class="btn gh" data-ans="0">${esc(t('decline'))}</button></div></div></div>`;
  if (!g) {
    if (canCreate) {
      const types = S.d.groupTypes || {};
      S.gc = S.gc || { type: Object.keys(types)[0] || 'quadrilha', color: GCOLORS[0] };
      h += `<div class="card"><h3>${esc(t('createGroup'))}</h3><div class="grid2"><label class="f">${esc(t('gname'))}<input class="inp" id="gName" maxlength="36"></label><label class="f">${esc(t('gtag'))}<input class="inp" id="gTag" maxlength="5"></label></div>
        <label class="f">${esc(t('gtype'))}<div class="seg">${Object.keys(types).map((k) => `<button data-gt="${k}" class="${S.gc.type === k ? 'on' : ''}">${ic(types[k].icon === 'lens' ? 'lens' : types[k].icon === 'eye' ? 'eye' : 'mask')}${esc(L(types[k].label))}</button>`).join('')}</div></label>
        <label class="f">${esc(t('gcolor'))}<div class="swatches">${GCOLORS.map((c) => `<button class="sw${S.gc.color === c ? ' on' : ''}" data-gc="${c}" style="background:${c}"></button>`).join('')}</div></label>
        <button class="btn cy full" id="gCreate">${ic('plus')}${esc(t('create'))} ${fmt(S.d.createPrice)}</button></div>`;
    } else h += `<div class="card"><div class="empty">${esc(t('noGroupHere'))}</div></div>`;
    tb.innerHTML = h;
    tb.querySelectorAll('[data-gt]').forEach((b) => b.onclick = () => { S.gc.type = b.dataset.gt; tb.querySelectorAll('[data-gt]').forEach((x) => x.classList.toggle('on', x === b)); });
    tb.querySelectorAll('[data-gc]').forEach((b) => b.onclick = () => { S.gc.color = b.dataset.gc; tb.querySelectorAll('[data-gc]').forEach((x) => x.classList.toggle('on', x === b)); });
    const c = $('gCreate'); if (c) c.onclick = () => { const name = $('gName').value.trim(); if (name.length < 3) return; groupAct('groupCreate', { name, tag: $('gTag').value, type: S.gc.type, color: S.gc.color }); };
    tb.querySelectorAll('[data-ans]').forEach((b) => b.onclick = () => groupAct('groupAnswer', { yes: b.dataset.ans === '1' }));
    return;
  }
  const pct = g.next ? Math.min(100, ((g.xp - g.prev) / (g.next - g.prev)) * 100) : 100;
  const me = g.myRank;
  h += `<div class="gcard" style="--gc:${esc(g.color)}"><span class="gbadge">${esc(g.tag || g.name.slice(0, 2).toUpperCase())}</span><div style="flex:1;min-width:0"><h2>${esc(g.name)}</h2>
      <div class="row wrap" style="margin-top:.35rem"><span class="tag">${esc(g.typeLabel)}</span><span class="tag cy">${esc(t('groupLv'))} ${g.level} · ${esc(g.levelLabel)}</span><span class="tag">${g.members.length}/${g.max}</span></div>
      ${g.motto ? `<p>“${esc(g.motto)}”</p>` : ''}<div class="bar" style="margin-top:.5rem"><i style="width:${pct}%"></i></div></div>
      <div class="row" style="flex-direction:column;align-items:stretch"><button class="btn cy sm" id="gSig">${ic('signal')}${esc(t('signal'))}</button><button class="btn gh red sm" id="gLeave">${ic('door')}${esc(t('leave'))}</button></div></div>
    <div class="cols" style="grid-template-columns:1fr 20rem"><div class="col"><h3>${esc(t('members'))}</h3><div class="list">${g.members.map((m) => `<div class="li"><span class="dot${m.online ? ' on' : ''}"></span>
      <div class="nm"><b>${esc(m.name)}${m.me ? ' ★' : ''}</b><small>${esc(m.rankLabel)} · ${esc(t('level'))} ${m.level} · ${m.contratos} ${esc(t('contratos').toLowerCase())}</small></div>
      <div class="acts">${!m.me && me === 2 ? `${m.rank === 0 ? `<button class="btn gh sm" data-gm="${esc(m.cid)}" data-act="up" title="${esc(t('promote'))}">${ic('up')}</button>` : ''}${m.rank === 1 ? `<button class="btn gh sm" data-gm="${esc(m.cid)}" data-act="down" title="${esc(t('demote'))}">${ic('down')}</button><button class="btn gh sm" data-gm="${esc(m.cid)}" data-act="lead" title="${esc(t('makeLeader'))}">${ic('crown')}</button>` : ''}` : ''}
      ${!m.me && me > m.rank ? `<button class="btn gh red sm" data-gm="${esc(m.cid)}" data-act="kick" title="${esc(t('kick'))}">${ic('x')}</button>` : ''}</div></div>`).join('')}</div></div>
    <div class="col">${me >= 1 ? `<h3>${esc(t('invite'))}</h3><div class="list" id="near"><div class="empty">…</div></div><button class="btn gh sm" id="nRef">${ic('refresh')}${esc(t('refresh'))}</button>` : ''}
      ${me === 2 ? `<h3>${esc(t('edit'))}</h3><label class="f">${esc(t('motto'))}<input class="inp" id="gMotto" maxlength="120" value="${esc(g.motto || '')}"></label>
      <label class="f">${esc(t('gtag'))}<input class="inp" id="gTag2" maxlength="5" value="${esc(g.tag || '')}"></label>
      <div class="swatches">${GCOLORS.map((c) => `<button class="sw${g.color === c ? ' on' : ''}" data-gc2="${c}" style="background:${c}"></button>`).join('')}</div>
      <button class="btn cy sm" id="gSave">${ic('check')}${esc(t('save'))}</button>` : ''}</div></div>`;
  tb.innerHTML = h;
  tb.querySelectorAll('[data-gm]').forEach((b) => b.onclick = () => groupAct('groupMember', { cid: b.dataset.gm, action: b.dataset.act }));
  $('gSig').onclick = () => { post('groupSignal'); toast(t('signal'), 'success'); };
  let armed = false;
  $('gLeave').onclick = () => { if (!armed) { armed = true; $('gLeave').innerHTML = ic('door') + esc(t('leaveQ')); setTimeout(() => { armed = false; }, 2500); return; } groupAct('groupLeave'); };
  let col = g.color;
  tb.querySelectorAll('[data-gc2]').forEach((b) => b.onclick = () => { col = b.dataset.gc2; tb.querySelectorAll('[data-gc2]').forEach((x) => x.classList.toggle('on', x === b)); });
  const sv = $('gSave'); if (sv) sv.onclick = () => groupAct('groupEdit', { motto: $('gMotto').value, tag: $('gTag2').value, color: col });
  const loadNear = async () => {
    const box = $('near'); if (!box) return;
    const l = await post('nearby');
    box.innerHTML = (Array.isArray(l) && l.length) ? l.map((p) => `<div class="li${p.grouped ? ' off' : ''}"><div class="nm"><b>${esc(p.name)}</b><small>ID ${p.id}</small></div>${p.grouped ? '' : `<button class="btn cy sm" data-inv="${p.id}">${ic('plus')}</button>`}</div>`).join('') : `<div class="empty">${esc(t('nearbyNone'))}</div>`;
    box.querySelectorAll('[data-inv]').forEach((b) => b.onclick = async () => { b.disabled = true; await post('groupInvite', { id: Number(b.dataset.inv) }); });
  };
  const nr = $('nRef'); if (nr) { nr.onclick = loadNear; loadNear(); }
}
function groupView() {
  const root = $('panel');
  root.className = 'panel slim'; root.hidden = false; root.style.width = '60rem';
  const g = S.d.group || {};
  root.innerHTML = head(t('myGroup'), g.group ? g.group.name : '', 'users', '', true) + `<div class="body" id="tb"></div>`;
  bindHead(root);
  groupBody($('tb'), g, false);
}

// ---------------------------------------------------------------------------- receptador
function fenceView() {
  const d = S.d, root = $('panel');
  root.className = 'panel'; root.hidden = false; root.style.width = '';
  S.tab = S.tab || 'sell';
  root.innerHTML = head(d.point.label, d.point.region, 'coin', `<span class="chip rep">${ic('star')} <b>${esc(d.levelLabel)}</b></span><span class="chip cash">${ic('coin')} <b>${fmt(d.cash)}</b></span>`, true) +
    tabs([['sell', 'coin', (d.sell || []).length], ['buy', 'lock'], ['rumors', 'scroll']], S.tab) + `<div class="body" id="tb"></div>`;
  bindHead(root); bindTabs(root, fenceView);
  const tb = $('tb');
  if (S.tab === 'buy') {
    tb.innerHTML = `<div class="list">${(d.shop || []).map((x, i) => `<div class="li${x.locked ? ' off' : ''}"><span class="ico"><img src="${esc(img(x.image))}"></span>
      <div class="nm"><b>${esc(x.label)}</b><small>${esc(x.desc || '')}</small><div class="row" style="margin-top:.3rem"><span class="tag">${esc(t('have'))} ${x.have}</span><span class="tag">${esc(t('stock'))} ${x.stock < 0 ? t('unlimited') : x.stock}</span>${x.locked ? `<span class="tag red">${ic('lock')} ${esc(t('needLv'))} ${x.level}</span>` : ''}</div></div>
      <b style="font-family:Oswald;font-size:1.3rem">${fmt(x.price)}</b><div class="acts">${stepper('b' + i, 1, 10)}<button class="btn cy sm" data-buy="${i}" ${x.locked ? 'disabled' : ''}>${esc(t('buy'))}</button></div></div>`).join('') || `<div class="empty">${esc(t('nothingBuy'))}</div>`}</div>`;
    bindSteppers(tb);
    tb.querySelectorAll('[data-buy]').forEach((b) => b.onclick = async () => { const x = d.shop[Number(b.dataset.buy)]; const r = await post('buy', { item: x.item, n: stv(tb, 'b' + b.dataset.buy) }); if (r && r.data) { S.d = r.data; fenceView(); } });
  } else if (S.tab === 'rumors') {
    tb.innerHTML = `<div class="grid2">${(d.rumors || []).map((r, i) => `<div class="rumor" style="--r:${(i % 2 ? 1 : -1) * (0.6 + i * 0.3)}deg">${esc(r)}</div>`).join('')}</div>`;
  } else {
    tb.innerHTML = `${(d.hot || []).length ? `<div class="hotline">${ic('fire')} ${esc(t('hotToday'))} ${d.hot.map((h) => `<span class="tag warn">${esc(h)}</span>`).join('')}</div>` : ''}
      <div class="list">${(d.sell || []).map((x, i) => `<div class="li"><span class="ico"><img src="${esc(img(x.image))}"></span>
      <div class="nm"><b>${esc(x.label)}</b><div class="row" style="margin-top:.3rem">${x.rarity ? `<span class="rar" style="background:${RCOL[x.rarity] || '#93979f'}">${esc((RLAB[S.lang] || RLAB.pt)[x.rarity] || x.rarity)}</span>` : ''}${x.hot ? `<span class="tag warn">${ic('fire')} ${esc(t('hot'))}</span>` : ''}<span class="tag">${esc(t('have'))} ${x.have}</span></div></div>
      <b style="font-family:Oswald;font-size:1.3rem;color:#838891">${fmt(x.price)}</b><div class="acts">${stepper('s' + i, 1, x.have)}<button class="btn cy sm" data-sell="${i}">${esc(t('sell'))}</button><button class="btn gh sm" data-sall="${i}">${esc(t('sellAll'))}</button></div></div>`).join('') || `<div class="empty">${esc(t('nothingSell'))}</div>`}</div>`;
    bindSteppers(tb);
    const sell = async (i, n) => { const x = d.sell[i]; const r = await post('sell', { item: x.item, n }); if (r && r.data) { S.d = r.data; fenceView(); } };
    tb.querySelectorAll('[data-sell]').forEach((b) => b.onclick = () => sell(Number(b.dataset.sell), stv(tb, 's' + b.dataset.sell)));
    tb.querySelectorAll('[data-sall]').forEach((b) => b.onclick = () => sell(Number(b.dataset.sall), d.sell[Number(b.dataset.sall)].have));
  }
}

// ---------------------------------------------------------------------------- caderno
function caseView() {
  const d = S.d, root = $('panel');
  root.className = 'panel case'; root.hidden = false; root.style.width = '';
  const rv = d.reveal || { initials: 3, group: 4, name: 5 };
  const field = (lbl, val, need, n) => `<dt>${esc(lbl)}</dt>${val ? `<dd>${esc(val)}</dd>` : `<dd class="lock">${esc(t('missing', Math.max(1, need - n)))}</dd>`}`;
  const clueRow = (c) => `<div class="clue">${ic(c.nb ? 'scroll' : 'pkg')}<b>${esc(c.trait)}</b><span>${esc(c.region || '')} · ${esc(c.at || '')}${c.nb ? '' : ' · ' + esc(t('inBag'))}</span>
    ${c.nb ? `<button data-det="${c.idx}" title="${esc(t('detach'))}">${ic('up')}</button>` : ''}<button data-burn="${c.nb ? 'n' + c.idx : c.slot}" title="${esc(t('burn'))}">${ic('fire')}</button></div>`;
  const glue = d.hasNb && d.looseItems > 0 ? `<button class="btn cy sm" id="glue">${ic('scroll')}${esc(t('glue'))} (${d.looseItems})</button>` : '';
  const pages = d.hasNb ? `<span class="chip rep">${ic('scroll')} <b>${d.pasted}/${d.max}</b></span>` : '';
  root.innerHTML = head(t('caseTitle'), t('caseSub'), 'lens', glue + pages, true) + `<div class="casewall">${(d.profiles || []).length ? `<div class="dossiers">${d.profiles.map((p, i) => `<div class="dossier" style="--r:${(i % 2 ? 1 : -1) * 0.8}deg">
      ${p.name ? `<span class="stamp">${esc(t('identified'))}</span>` : ''}<h4>${esc(t('suspect'))} #${esc(p.code)} <small>${p.count} ${esc(t('clues'))} · ${p.crimes} ${esc(t('crimes'))}</small></h4>
      <dl class="reveal">${field(t('initials'), p.initials, rv.initials, p.count)}${field(t('gname2'), p.group, rv.group, p.count)}${field(t('fullname'), p.name, rv.name, p.count)}</dl>
      <div class="traits"><h5>${esc(t('traits'))}</h5>${p.traits.map((x) => `<span>${esc(x)}</span>`).join('')}</div>
      <div>${p.clues.map(clueRow).join('')}</div></div>`).join('')}</div>` : ''}
    ${(d.obs || []).length ? `<h5>${esc(t('obsT'))}</h5><div class="dossiers">${d.obs.map((o, i) => `<div class="dossier obs" style="--r:${(i % 2 ? 1 : -1) * 0.6}deg"><h4>${esc(o.title || t('obsOne'))} <small>${esc(o.at || '')} · ${esc(o.where || '')}</small></h4><div class="traits">${(o.lines || []).map((l) => `<span>${esc(l)}</span>`).join('')}</div></div>`).join('')}</div>` : ''}
    ${(d.loose || []).length ? `<h5>${esc(t('loose'))}</h5><div class="dossier" style="--r:-.4deg">${d.loose.map(clueRow).join('')}</div>` : ''}
    ${!(d.profiles || []).length && !(d.loose || []).length && !(d.obs || []).length ? `<div class="empty">${esc(t('noClues'))}</div>` : ''}</div>`;
  bindHead(root);
  root.querySelectorAll('[data-burn]').forEach((b) => b.onclick = async () => { const v = b.dataset.burn; const r = await post('clueBurn', v[0] === 'n' ? { nb: true, idx: Number(v.slice(1)) } : { slot: Number(v) }); if (r && r.profiles) { S.d = r; caseView(); } });
  root.querySelectorAll('[data-det]').forEach((b) => b.onclick = async () => { const r = await post('clueDetach', { idx: Number(b.dataset.det) }); if (r && r.profiles) { S.d = r; caseView(); } });
  const gl = $('glue'); if (gl) gl.onclick = async () => { const r = await post('clueGlue'); if (r && r.profiles) { S.d = r; caseView(); toast(t('glued'), 'success'); } };
}

// ---------------------------------------------------------------------------- ler itens
function readView() {
  const d = S.d, i = d.info || {}, root = $('reader');
  $('panel').hidden = true; root.hidden = false;
  let paper = '';
  if (d.name === 'gil_pista') paper = `<div class="paper"><span class="meta">${esc(t('clue'))} · ${esc(i.at || '')}</span><h2>${esc(i.trait || '?')}</h2>
      <div class="meta">${esc(t('found'))}: ${esc(i.region || '?')} · ${esc(t('crime'))}: ${esc(i.crime || '?')}</div><div class="meta">${esc(t('profile'))}: ${i.profile ? '#' + esc(i.profile) : '—'}</div></div>`;
  else if (d.name === 'gil_relatorio') paper = `<div class="paper"><span class="meta">${esc(t('report'))}</span><div class="txt">${esc(i.text || '')}</div></div>`;
  else if (d.name === 'gil_carta_segredo') paper = `<div class="paper"><span class="meta">${esc(t('secret'))}</span><div class="txt">${esc(i.text || '...')}</div></div>`;
  else if (d.name === 'gil_pacote') paper = `<div class="paper"><span class="meta">${esc(t('deliverTo'))}</span><h2>${esc(i.dest || '?')}</h2></div>`;
  else paper = `<div class="paper"><h2>${S.lang === 'en' ? 'Bank vault key' : 'Chave do cofre do banco'}</h2><div class="txt">${S.lang === 'en' ? 'Heavy brass, a stamped number and the bank crest. Whoever lost this must be desperate.' : 'Latão pesado, um número gravado e o brasão do banco. Quem perdeu isso deve estar desesperado.'}</div></div>`;
  root.innerHTML = `<div class="rwrap">${paper}<button class="btn" id="rClose">${ic('x')}${esc(t('close'))}</button></div>`;
  $('rClose').onclick = close;
}

// ---------------------------------------------------------------------------- admin
function adminView() {
  const d = S.d, root = $('panel');
  root.className = 'panel'; root.hidden = false; root.style.width = '';
  S.tab = S.tab || 'points';
  root.innerHTML = head(t('adminTitle'), t('adminSub'), 'mask', '', true) + tabs([['points', 'tp'], ['items', 'pkg'], ['groups', 'users'], ['scenes', 'lens']], S.tab) + `<div class="body" id="tb"></div>`;
  bindHead(root); bindTabs(root, adminView);
  const tb = $('tb');
  ({ points: adminPoints, items: adminItems, groups: adminGroups, scenes: adminScenes }[S.tab] || adminPoints)(tb);
}
async function adminRefresh() { const r = await post('adminRefresh'); if (r && r.points) { S.d = r; adminView(); } }
function adminPoints(tb) {
  const d = S.d, types = d.types || {};
  tb.innerHTML = `<div class="row wrap">${Object.keys(types).map((k) => `<button class="btn cy sm" data-new="${k}">${ic('aim')}${esc(t('newPt'))}: ${esc(L(types[k].label))}</button>`).join('')}</div>
    <small class="muted">${esc(t('localHint'))}</small>
    <div class="list">${(d.points || []).map((p) => `<div class="pt" data-row="${p.id}"><b>${esc(L((types[p.type] || {}).label))} #${p.id}${p.type === 'receptador' && d.fence === p.id ? ` <span class="tag ok">${esc(t('today'))}</span>` : ''}</b>
      <input class="inp" data-f="label" value="${esc(p.label || '')}" placeholder="${esc(t('label'))}"><input class="inp" data-f="region" value="${esc(p.region || '')}" placeholder="${esc(t('region'))}">
      <select class="inp" data-f="mode">${[['', '—'], ['npc', t('mNpc')], ['prop', t('mProp')], ['ponto', t('mPonto')]].map(([v, l]) => `<option value="${v}"${(p.mode || '') === v ? ' selected' : ''}>${esc(l)}</option>`).join('')}</select>
      <input class="inp" data-f="model" value="${esc(p.prop || p.npc || '')}" placeholder="${esc(t('npc'))} / ${esc(t('prop'))}">
      <div class="row">${p.type === 'cofre' ? `<select class="inp" data-f="level" style="width:4.5rem">${[1, 2, 3].map((n) => `<option${p.level === n ? ' selected' : ''}>${n}</option>`).join('')}</select>` : ''}
      <label class="toggle${p.blip ? ' on' : ''}" data-f="blip" title="${esc(t('blip'))}"><span></span></label>
      <button class="btn gh sm" data-save="${p.id}">${ic('check')}</button><button class="btn gh sm" data-move="${p.id}">${ic('aim')}</button><button class="btn gh sm" data-tp="${p.id}">${ic('tp')}</button><button class="btn gh red sm" data-del="${p.id}">${ic('trash')}</button></div>
      ${p.type === 'receptador' ? `<div class="row wrap" style="grid-column:1/-1;align-items:center;gap:.5rem"><small class="muted">${p.prev ? `${esc(t('pv3dAt'))} <code>${Number(p.prev.x).toFixed(1)}, ${Number(p.prev.y).toFixed(1)}, ${Number(p.prev.z).toFixed(1)}</code>` : esc(t('pv3dNone'))}</small>
        <button class="btn cy sm" data-p3m="${p.id}">${ic('aim')}${esc(t('pv3dMark'))}</button>${p.prev ? `<label class="toggle${p.prevOn !== false ? ' on' : ''}" data-p3o="${p.id}"><span></span>${esc(t('pv3dOn'))}</label><button class="btn gh red sm" data-p3x="${p.id}">${ic('trash')}${esc(t('pv3dOff'))}</button>` : ''}</div>` : ''}</div>`).join('') || `<div class="empty">—</div>`}</div>`;
  const find = (id) => d.points.find((p) => String(p.id) === String(id));
  const rowData = (id) => {
    const r = tb.querySelector(`[data-row="${id}"]`), p = find(id);
    const mode = r.querySelector('[data-f="mode"]').value, model = r.querySelector('[data-f="model"]').value;
    return { id: p.id, type: p.type, label: r.querySelector('[data-f="label"]').value, region: r.querySelector('[data-f="region"]').value, mode,
      npc: mode === 'npc' || (!mode && p.type !== 'cofre') ? model : '', prop: mode === 'prop' || (!mode && p.type === 'cofre') ? model : '',
      level: Number((r.querySelector('[data-f="level"]') || {}).value || 1), blip: r.querySelector('[data-f="blip"]').classList.contains('on') };
  };
  tb.querySelectorAll('[data-f="blip"]').forEach((b) => b.onclick = (e) => { e.preventDefault(); b.classList.toggle('on'); });
  tb.querySelectorAll('[data-new]').forEach((b) => b.onclick = () => post('adminPlace', { type: b.dataset.new, label: '', region: '', blip: false }));
  tb.querySelectorAll('[data-save]').forEach((b) => b.onclick = async () => { const r = await post('adminSave', rowData(b.dataset.save)); if (r && r.points) { S.d = r; adminView(); toast('✓', 'success'); } });
  tb.querySelectorAll('[data-move]').forEach((b) => b.onclick = () => post('adminPlace', rowData(b.dataset.move)));
  tb.querySelectorAll('[data-tp]').forEach((b) => b.onclick = () => { const p = find(b.dataset.tp); post('adminTp', { x: p.x, y: p.y, z: p.z }); });
  tb.querySelectorAll('[data-del]').forEach((b) => b.onclick = async () => { const r = await post('adminDelete', { id: Number(b.dataset.del) }); if (r && r.points) { S.d = r; adminView(); } });
  // prévia 3D da loja do receptador
  tb.querySelectorAll('[data-p3m]').forEach((b) => b.onclick = () => post('place3d', { id: Number(b.dataset.p3m) }));
  tb.querySelectorAll('[data-p3x]').forEach((b) => b.onclick = async () => { const r = await post('prev3dOff', { id: Number(b.dataset.p3x) }); if (r && r.points) { S.d = r; adminView(); } });
  tb.querySelectorAll('[data-p3o]').forEach((b) => b.onclick = async (e) => { e.preventDefault(); const r = await post('prev3dOn', { id: Number(b.dataset.p3o), on: !b.classList.contains('on') }); if (r && r.points) { S.d = r; adminView(); } });
}
function adminItems(tb) {
  const d = S.d;
  const list = (d.items || []).filter((x) => S.cat === 'all' || x.cat === S.cat);
  const ed = S.ed || { name: '', label: '', descr: '', image: '', weight: 50, cat: 'saque', buy: 0, stock: -1, sell: 1, level: 1, uniq: 0, useable: 0, isNew: true };
  tb.className = 'cols'; tb.style.display = 'grid';
  tb.innerHTML = `<div class="col"><div class="seg">${['all', 'ferramenta', 'saque', 'insumo', 'prova'].map((c) => `<button data-cat="${c}" class="${S.cat === c ? 'on' : ''}">${esc(t(c))}</button>`).join('')}</div>
      <button class="btn cy sm" id="iNew">${ic('plus')}${esc(t('newItem'))}</button>
      <div class="list">${list.map((x) => `<div class="itrow${ed.name === x.name ? ' on' : ''}" data-it="${esc(x.name)}"><img src="${esc(img(x.image))}"><div><b style="font-size:.84rem">${esc(x.label)}</b><small class="muted" style="display:block;font-size:.66rem">${esc(x.name)}</small></div>
      <div style="text-align:right">${x.buy > 0 ? `<span class="tag cy">${fmt(x.buy)}</span>` : ''}${x.sell > 0 ? ` <span class="tag ok">${fmt(x.sell)}</span>` : ''}</div></div>`).join('')}</div></div>
    <div class="col"><div class="card"><div class="row"><img src="${esc(img(ed.image || 'generic_note_small.png'))}" style="width:3.4rem;height:3.4rem;object-fit:contain;background:var(--ink);border-radius:.8rem"><b style="font-family:Oswald;font-size:1.4rem;text-transform:uppercase">${esc(ed.label || t('newItem'))}</b></div>
      <div class="grid2"><label class="f">${esc(t('iname'))}<input class="inp" id="fName" value="${esc(ed.name)}" ${ed.isNew ? '' : 'readonly'}></label><label class="f">${esc(t('ilabel'))}<input class="inp" id="fLabel" value="${esc(ed.label)}"></label></div>
      <label class="f">${esc(t('idesc'))}<textarea class="inp" id="fDesc" rows="2">${esc(ed.descr || '')}</textarea></label>
      <div class="grid2"><label class="f">${esc(t('iimage'))}<input class="inp" id="fImg" value="${esc(ed.image || '')}"></label><label class="f">${esc(t('iweight'))}<input class="inp" id="fW" type="number" value="${ed.weight}"></label></div>
      <label class="f">${esc(t('icat'))}<div class="seg">${['ferramenta', 'saque', 'insumo', 'prova'].map((c) => `<button data-fc="${c}" class="${ed.cat === c ? 'on' : ''}">${esc(t(c))}</button>`).join('')}</div></label>
      <div class="grid3"><label class="f">${esc(t('ibuy'))}<input class="inp" id="fBuy" type="number" step="0.01" value="${ed.buy}"></label><label class="f">${esc(t('istock'))}<input class="inp" id="fStock" type="number" value="${ed.stock}"></label><label class="f">${esc(t('isell'))}<input class="inp" id="fSell" type="number" step="0.01" value="${ed.sell}"></label></div>
      <div class="row sp"><label class="f">${esc(t('ilevel'))}<input class="inp" id="fLv" type="number" min="1" max="${d.levels || 5}" value="${ed.level}" style="width:6rem"></label>
        <label class="toggle${ed.uniq ? ' on' : ''}" id="fUniq"><span></span>${esc(t('iuniq'))}</label><label class="toggle${ed.useable ? ' on' : ''}" id="fUse"><span></span>${esc(t('iuse'))}</label></div>
      <label class="f">${esc(t('model3d'))}<div class="row" style="flex-wrap:nowrap"><input class="inp" id="fM3" value="${esc(ed.model3d || '')}" placeholder="p_bottlejd01x" spellcheck="false"><button class="btn gh sm" id="fM3t">${ic('eye')}${esc(t('test3d'))}</button></div></label>
      <small class="muted">${esc(t('model3dTip'))}</small>
      <div class="row"><button class="btn cy" id="fSave">${ic('check')}${esc(t('save'))}</button>${ed.isNew ? '' : `<button class="btn gh" id="fGive">${ic('plus')}${esc(t('giveMe'))}</button><button class="btn gh red" id="fDel">${ic('trash')}${esc(ed.custom ? t('del') : t('remove'))}</button>`}</div></div></div>`;
  tb.querySelectorAll('[data-cat]').forEach((b) => b.onclick = () => { S.cat = b.dataset.cat; adminView(); });
  tb.querySelectorAll('[data-it]').forEach((b) => b.onclick = () => { const x = d.items.find((i) => i.name === b.dataset.it); S.ed = Object.assign({}, x, { isNew: false }); adminView(); });
  $('iNew').onclick = () => { S.ed = null; adminView(); };
  let cat = ed.cat;
  tb.querySelectorAll('[data-fc]').forEach((b) => b.onclick = () => { cat = b.dataset.fc; tb.querySelectorAll('[data-fc]').forEach((x) => x.classList.toggle('on', x === b)); });
  ['fUniq', 'fUse'].forEach((id) => { $(id).onclick = (e) => { e.preventDefault(); $(id).classList.toggle('on'); }; });
  $('fSave').onclick = async () => {
    const data = { name: $('fName').value, label: $('fLabel').value, descr: $('fDesc').value, image: $('fImg').value, weight: $('fW').value, cat, buy: $('fBuy').value,
      stock: $('fStock').value, sell: $('fSell').value, level: $('fLv').value, uniq: $('fUniq').classList.contains('on'), useable: $('fUse').classList.contains('on'), model3d: $('fM3').value.trim() };
    const r = await post('adminItem', data);
    if (r && r.items) { S.d = r; const x = r.items.find((i) => i.name === data.name.toLowerCase().replace(/[^\w]/g, '')); S.ed = x ? Object.assign({}, x, { isNew: false }) : null; adminView(); toast('✓', 'success'); }
  };
  $('fM3t').onclick = () => { const m = $('fM3').value.trim(); if (!m) return; const sp = (d.points || []).find((x) => x.prev); post('test3d', { model: m, at: sp ? sp.prev : null }); };
  const g = $('fGive'); if (g) g.onclick = () => post('adminGive', { item: ed.name, n: 1 });
  const dl = $('fDel'); if (dl) dl.onclick = async () => { const r = await post('adminItemDelete', { name: ed.name }); if (r && r.items) { S.d = r; S.ed = null; adminView(); } };
}
function adminGroups(tb) {
  tb.innerHTML = `<div class="list">${(S.d.groups || []).map((g) => `<div class="li"><span class="ico">${ic('users')}</span><div class="nm"><b>${esc(g.name)} ${g.tag ? `<span class="tag">${esc(g.tag)}</span>` : ''}</b><small>${esc(g.type)} · ${g.n} · ${g.xp} xp</small></div>
    <div class="acts"><button class="btn gh red sm" data-gdel="${g.id}">${ic('trash')}</button></div></div>`).join('') || `<div class="empty">—</div>`}</div>`;
  tb.querySelectorAll('[data-gdel]').forEach((b) => b.onclick = async () => { const r = await post('adminGroupDelete', { id: Number(b.dataset.gdel) }); if (r && r.points) { S.d = r; adminView(); } });
}
function adminScenes(tb) {
  tb.innerHTML = `<div class="list">${(S.d.scenes || []).map((s) => `<div class="li"><span class="ico">${ic('lens')}</span><div class="nm"><b>${esc(s.kind)} · ${esc(s.region || '?')}</b><small>${esc(t('culprit'))}: ${esc(s.name || '?')} · ${s.clues.length} ${esc(t('cluesLeft'))} · ${mmss(s.left)}</small></div>
    <div class="acts"><button class="btn gh sm" data-stp="${s.id}">${ic('tp')}</button></div></div>`).join('') || `<div class="empty">—</div>`}</div>`;
  tb.querySelectorAll('[data-stp]').forEach((b) => b.onclick = () => { const s = S.d.scenes.find((x) => String(x.id) === b.dataset.stp); post('adminTp', { x: s.x, y: s.y, z: s.z }); });
}

// ---------------------------------------------------------------------------- minijogos
const MG = { on: false };
function mgOpen(kind, d) {
  Object.assign(MG, { on: true, kind, d, hits: 0, need: kind === 'pick' ? d.hits : d.pins, pos: 0, dir: 1, ang: 0, lives: d.lives || 1, last: performance.now(), done: false, t0: performance.now() });
  newZone();
  const el = $('mg'); el.className = 'mg'; el.hidden = false;
  el.innerHTML = `<div class="mh">${ic(kind === 'pick' ? 'hand' : 'lock')}<b>${esc(t(kind === 'pick' ? 'pickT' : 'lockT'))}</b><div class="hits">${Array.from({ length: MG.need }, () => '<i></i>').join('')}</div>${kind === 'lock' ? `<div class="lives" id="lv"></div>` : ''}</div>
    ${kind === 'pick' ? `<div class="track"><div class="zone" id="zn"></div><div class="needle" id="nd"></div></div>`
      : `<div class="dial"><svg viewBox="0 0 200 200"><circle cx="100" cy="100" r="84" fill="none" stroke="#2a2c30" stroke-width="16"/><path id="arc" fill="none" stroke="#797f89" stroke-width="16" stroke-linecap="round"/><line id="ndl" x1="100" y1="100" x2="100" y2="22" stroke="#fff" stroke-width="4" stroke-linecap="round"/><circle cx="100" cy="100" r="9" fill="#fff"/></svg><div class="dmsg" id="dmsg"></div></div>`}
    <small>${esc(t(kind === 'pick' ? 'pickHelp' : 'lockHelp'))}</small>`;
  drawLives();
  requestAnimationFrame(mgLoop);
}
// fica mais difícil a cada acerto: faixa menor e ponteiro mais rápido
const mgc = () => Object.assign({ SpeedUp: 0.22, Shrink: 0.8, Flip: 25, FlipFrom: 2, Jitter: true, TimeLimit: 14, LockTime: 30 }, MG.d.mg || {});
// fase atual (0 = primeiro acerto). A inversão e a oscilação só entram depois e vão crescendo
const flipRate = (c) => (MG.hits >= (c.FlipFrom || 2)) ? (c.Flip / 100) * (1 + (MG.hits - (c.FlipFrom || 2)) * 0.5) : 0;
const jitter = (c, now, p) => (c.Jitter && MG.hits >= 1) ? (1 - 0.12 * MG.hits) + 0.24 * MG.hits * Math.abs(Math.sin(now / p)) : 1;
function newZone() {
  const c = mgc();
  const z0 = MG.d.zone * Math.pow(c.Shrink, MG.hits || 0);
  if (MG.kind === 'pick') {
    const z = Math.max(0.035, z0);
    // longe do ponteiro, para não acertar de graça
    let s = 0.05 + Math.random() * (0.9 - z);
    if (Math.abs(s + z / 2 - MG.pos) < 0.25) s = (s + 0.5) % (0.9 - z);
    MG.zs = s; MG.ze = s + z;
  } else {
    const z = Math.max(0.035, z0) * 360;
    MG.za = (MG.ang + 90 + Math.random() * 180) % 360; MG.zb = MG.za + z; MG.dir = -MG.dir || 1;
  }
  MG.spd = MG.d.speed * (1 + c.SpeedUp * (MG.hits || 0));
}
function drawLives() { const lv = $('lv'); if (lv) lv.innerHTML = '♥'.repeat(Math.max(0, MG.lives)); }
function arcPath(a, b) {
  const p = (deg) => { const r = (deg - 90) * Math.PI / 180; return [100 + 84 * Math.cos(r), 100 + 84 * Math.sin(r)]; };
  const [x1, y1] = p(a), [x2, y2] = p(b);
  return `M${x1} ${y1} A84 84 0 ${b - a > 180 ? 1 : 0} 1 ${x2} ${y2}`;
}
function mgLoop(now) {
  if (!MG.on) return;
  const dt = (now - MG.last) / 1000; MG.last = now;
  if (MG.kind === 'pick') {
    const c = mgc();
    if (Math.random() < flipRate(c) * dt) MG.dir = -MG.dir;
    const jit = jitter(c, now, 370);
    MG.pos += MG.dir * dt * 0.8 * (MG.spd || MG.d.speed) * jit;
    if (MG.pos >= 1) { MG.pos = 1; MG.dir = -1; } if (MG.pos <= 0) { MG.pos = 0; MG.dir = 1; }
    const zn = $('zn'), nd = $('nd');
    if (zn) { zn.style.left = (MG.zs * 100) + '%'; zn.style.width = ((MG.ze - MG.zs) * 100) + '%'; }
    if (nd) nd.style.left = (MG.pos * 100) + '%';
    if (now - MG.t0 > mgc().TimeLimit * 1000 && !MG.done) return mgFinish(false);
  } else {
    // 04/12: a roda não inverte sozinha nem oscila (ficava rodando e desrodando). Só troca de lado a cada pino acertado.
    MG.ang = (MG.ang + MG.dir * dt * 160 * (MG.spd || MG.d.speed) + 360) % 360;
    if (now - MG.t0 > mgc().LockTime * 1000 && !MG.done) return mgFinish(false);
    const arc = $('arc'), nd = $('ndl');
    if (arc) { arc.setAttribute('d', arcPath(MG.za, MG.zb)); const on = inZone(); arc.setAttribute('stroke', on ? '#ffffff' : '#676c75'); arc.setAttribute('stroke-width', on ? '20' : '16'); }
    if (nd) nd.setAttribute('transform', `rotate(${MG.ang} 100 100)`);
  }
  requestAnimationFrame(mgLoop);
}
function inZone() {
  if (MG.kind === 'pick') return MG.pos >= MG.zs && MG.pos <= MG.ze;
  // 04/12: folga de 7° de cada lado (a ponta arredondada do arco e a grossura da agulha aparecem fora da faixa exata)
  const TOL = 7, a = MG.ang, s = ((MG.za - TOL) % 360 + 360) % 360, e = s + (MG.zb - MG.za) + TOL * 2;
  return (a >= s && a <= e) || (a + 360 >= s && a + 360 <= e);
}
function flash(ok) {
  const el = $('mg'); el.classList.remove('flash-ok', 'flash-bad'); void el.offsetWidth; el.classList.add(ok ? 'flash-ok' : 'flash-bad');
  // 04/12: aviso claro de acerto/erro (o painel é preto e branco, então vai escrito + som do jogo)
  const m = $('dmsg');
  if (m) { m.textContent = ok ? `${MG.hits}/${MG.need}` : (S.lang === 'en' ? 'MISS' : 'ERROU'); m.className = 'dmsg ' + (ok ? 'ok' : 'bad'); clearTimeout(MG.mt); MG.mt = setTimeout(() => { m.className = 'dmsg'; }, 650); }
  post('mgSfx', { ok });
}
async function mgPress() {
  if (!MG.on || MG.done || MG.busy) return;
  if (inZone()) {
    MG.hits++;
    $('mg').querySelectorAll('.hits i').forEach((i, n) => i.classList.toggle('on', n < MG.hits));
    flash(true);
    if (MG.hits >= MG.need) return mgFinish(true);
    newZone();
  } else {
    flash(false);
    if (MG.kind === 'pick') return mgFinish(false);
    MG.busy = true;
    const r = await post('mgMiss');
    MG.busy = false;
    MG.lives = r && r.lives !== undefined ? r.lives : MG.lives - 1;
    drawLives();
    if ((r && r.broke) || MG.lives <= 0) return mgFinish(false);
  }
}
function mgFinish(ok) {
  if (MG.done) return;
  MG.done = true; MG.on = false;
  const el = $('mg');
  el.className = 'mg res ' + (ok ? 'flash-ok' : 'flash-bad');
  el.innerHTML = `${ic(ok ? 'check' : 'x')}<b>${esc(t(ok ? 'got' : 'fail'))}</b>`;
  post('mgEnd', { ok });
  setTimeout(() => { el.hidden = true; }, 900);
}
document.addEventListener('keydown', (e) => {
  if (MG.on && (e.code === 'Space' || e.key === ' ')) { e.preventDefault(); mgPress(); return; }
  if (MG.on && e.key === 'Escape') { mgFinish(false); return; }
  if (e.key === 'Escape' && S.view && !MG.on) close();
});
document.addEventListener('mousedown', (e) => { if (MG.on && e.button === 0) mgPress(); });

// ---------------------------------------------------------------------------- HUDs
function jobHud(m) {
  const el = $('job');
  if (!m.show || !m.data) { el.hidden = true; return; }
  if (m.lang) S.lang = m.lang;
  const c = m.data, K = KIND[c.kind] || KIND.furto;
  el.hidden = false;
  el.innerHTML = `<div class="jh"><span style="background:${K.c}">${ic(K.ic)}</span><b>${esc(c.title)}</b><em>${mmss(c.left)}</em></div>
    <p>${esc(c.stage === 'deliver' ? t('stageDeliver') : (c.target ? c.target.desc + ' · ' : '') + (c.place ? c.place.region : ''))}</p>
    <div class="jf"><span>${esc(c.stage === 'deliver' ? t('stageDeliver') : t('stageGo'))}${c.dist !== undefined && c.dist !== null ? ' · ' + c.dist + ' m' : ''}</span><b>${fmt(c.pay)}</b></div>`;
}
let lootTimer = null;
function lootShow(d) {
  const el = $('loot');
  const items = (d.items || []).map((x, i) => `<div class="lootc ${esc(x.rarity)}" style="--rc:${esc(x.color || RCOL[x.rarity] || '#93979f')};animation-delay:${i * 0.12}s"><img src="${esc((d.img || '') + x.image)}"><div><b>${esc(x.label)}</b><small>${esc(x.rlabel || x.rarity)}</small></div></div>`);
  if (d.cash > 0) items.push(`<div class="lootc" style="--rc:#838891"><img src="${esc((d.img || '') + 'money_coinpurse.png')}"><div><b>+ ${fmt(d.cash)} ${esc(d.money || '')}</b><small>${esc(t('cash'))}</small></div></div>`);
  if (!items.length) return;
  el.innerHTML = items.join('');
  el.hidden = false;
  clearTimeout(lootTimer);
  lootTimer = setTimeout(() => { el.hidden = true; }, 5500);
}
function spyHud(m) {
  const el = $('spy');
  if (!m.show) { el.hidden = true; return; }
  el.hidden = false;
  el.classList.toggle('lock', !!m.lock);
  $('spy-t').textContent = S.lang === 'en' ? 'Spyglass' : 'Luneta';
  $('spy-d').textContent = m.dist !== undefined ? m.dist + ' m' : '';
  $('spy-job').hidden = !m.job;
  $('spy-p').style.width = Math.min(100, (m.prog || 0) * 100) + '%';
  $('spy-n').style.width = Math.min(100, (m.near || 0) * 100) + '%';
  $('spy-r').style.width = Math.min(100, (m.read || 0) * 100) + '%';
  $('spy-i').textContent = m.info || '';
  const o = $('spy-o');
  if (m.obs && m.obs.length) { o.hidden = false; o.innerHTML = `<b>${esc(S.lang === 'en' ? 'What you can see' : 'O que dá pra ver')}</b>${m.obs.map((l) => `<span>${esc(l)}</span>`).join('')}<small>${esc(S.lang === 'en' ? 'Left click: note it in the notebook' : 'Clique esquerdo: anotar no caderno')}</small>`; }
  else o.hidden = true;
}
function aimHud(m) {
  const el = $('aimhud');
  if (!m.show) { el.hidden = true; return; }
  el.hidden = false;
  el.classList.toggle('lock', !!m.lock);
  el.querySelector('.ah-title').textContent = m.title || '';
  el.querySelector('.ah-target').textContent = m.target || '';
  el.querySelector('.ah-info').textContent = m.info || '';
  el.querySelector('.ah-keys').innerHTML = (m.keys || []).map(([k, v]) => `<span><kbd>${esc(k)}</kbd>${esc(v)}</span>`).join('');
}

// ---------------------------------------------------------------------------- geral
function render() {
  if (S.view === 'contact') contactView();
  else if (S.view === 'fence') fenceView();
  else if (S.view === 'group') groupView();
  else if (S.view === 'case') caseView();
  else if (S.view === 'read') readView();
  else if (S.view === 'admin') adminView();
}
function close() {
  S.view = null;
  $('panel').hidden = true; $('reader').hidden = true; $('panel').style.width = '';
  post('close');
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') {
    if (m.lang) S.lang = m.lang;
    if (m.view === 'pick' || m.view === 'lock') { S.view = null; mgOpen(m.view, m.data || {}); return; }
    S.view = m.view; S.d = m.data || {}; S.tab = null; S.ed = null;
    render();
  } else if (m.action === 'data') { if (m.data) { S.d = Object.assign(S.d || {}, m.data); render(); } }
  else if (m.action === 'close') { S.view = null; $('panel').hidden = true; $('reader').hidden = true; if (MG.on) { MG.on = false; $('mg').hidden = true; } }
  else if (m.action === 'mgAbort') { if (MG.on) mgFinish(false); }
  else if (m.action === 'bomb') bomb(m);
  else if (m.action === 'tab') { if (S.view === 'admin') { S.tab = m.tab; adminView(); } }
  else if (m.action === 'toast') toast(m.msg, m.kind);
  else if (m.action === 'hint') { const h = $('hint'); if (!m.show) h.hidden = true; else { h.hidden = false; $('hint-k').textContent = m.key || 'ALT'; $('hint-t').textContent = m.text || ''; } }
  else if (m.action === 'aim') aimHud(m);
  else if (m.action === 'job') jobHud(m);
  else if (m.action === 'loot') { if (m.lang) S.lang = m.lang; lootShow(m.data || {}); }
  else if (m.action === 'spy') spyHud(m);
});

// ---------------------------------------------------------------------------- 04/12 · dinamite acesa (caixa-forte)
const BOMB = { el: null, end: 0, total: 0, safe: 15, raf: 0, last: -1, lang: 'pt' };
function bomb(m) {
  const B = BOMB, en = () => B.lang === 'en';
  if (m.op === 'start') {
    B.lang = m.lang || S.lang || 'pt'; B.total = m.ms; B.end = performance.now() + m.ms; B.safe = m.safe || 15; B.last = -1;
    if (B.el) B.el.remove();
    const el = document.createElement('div'); el.className = 'bomb'; B.el = el;
    el.innerHTML = `<div class="bk"><i></i>${en() ? 'Dynamite lit' : 'Dinamite acesa'}<i></i></div>
      <div class="bring"><svg viewBox="0 0 120 120"><circle class="bt" cx="60" cy="60" r="54"/><circle class="bp" id="bP" cx="60" cy="60" r="54"/></svg>
        <div class="bnum"><b id="bN">${Math.ceil(m.ms / 1000)}</b><small>${en() ? 'seconds' : 'segundos'}</small></div></div>
      <div class="bmsg" id="bM">${en() ? 'Get away from the door' : 'Afaste-se da porta'}</div>
      <div class="bbar"><i id="bB"></i><span style="left:100%"></span></div>
      <div class="bd"><b id="bD">0 m</b><span>${en() ? 'safe at' : 'seguro a partir de'} ${Math.round(B.safe)} m</span></div>`;
    document.body.appendChild(el);
    cancelAnimationFrame(B.raf);
    const C = 2 * Math.PI * 54;
    const tick = (now) => {
      if (!B.el) return;
      const left = Math.max(0, B.end - now);
      const p = $('bP'); if (p) { p.style.strokeDasharray = C; p.style.strokeDashoffset = C * (1 - left / B.total); }
      const sec = Math.ceil(left / 1000);
      if (sec !== B.last) { B.last = sec; const n = $('bN'); if (n) { n.textContent = sec; n.classList.remove('pulse'); void n.offsetWidth; n.classList.add('pulse'); } if (sec <= 3) B.el.classList.add('hot'); }
      if (left > 0) B.raf = requestAnimationFrame(tick);
    };
    B.raf = requestAnimationFrame(tick);
  } else if (m.op === 'dist' && B.el) {
    const d = Math.max(0, m.d || 0), ok = d >= B.safe;
    const bar = $('bB'); if (bar) bar.style.width = Math.min(100, d / B.safe * 100) + '%';
    const t = $('bD'); if (t) t.textContent = Math.floor(d) + ' m';
    B.el.classList.toggle('safe', ok);
    const msg = $('bM'); if (msg) msg.textContent = ok ? (en() ? 'Safe distance' : 'Distância segura') : (en() ? 'Get away from the door' : 'Afaste-se da porta');
  } else if (m.op === 'end' && B.el) {
    const el = B.el; B.el = null; cancelAnimationFrame(B.raf);
    el.classList.add('out'); setTimeout(() => el.remove(), 450);
  }
}
