'use strict';
/* Garden Mercado Noturno · senha na portinhola, mercado (mercadorias + receptador), boatos do informante e central */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-MercadoNoturno';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const IMG = '../inventory_images/';
const IC = {
  x: '<path d="M18 6 6 18M6 6l12 12"/>', lantern: '<path d="M9 3h6M10 3v2M14 3v2"/><path d="M8 7h8l-1 11H9z"/><path d="M7 7h10M7 18h10"/><path d="M12 10c-1 1.2-1 2.6 0 3.6 1-1 1-2.4 0-3.6z"/>',
  moon: '<path d="M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5z"/>', coin: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7v10"/>', lock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
  bag: '<path d="M6 8h12l-1 13H7z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>', hand: '<path d="M8 13V5a2 2 0 0 1 4 0v6M12 11V4a2 2 0 0 1 4 0v8M16 12V8a2 2 0 0 1 4 0v6a7 7 0 0 1-7 7h-1a7 7 0 0 1-6-4l-2-4a2 2 0 0 1 3-2l1 2"/>',
  ear: '<path d="M7 9a5 5 0 0 1 10 0c0 3-3 4-3 7a3 3 0 0 1-6 0"/><path d="M10 9a2 2 0 0 1 4 0"/>', pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>',
  list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>', tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>', save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7M8 20v-6h8v6"/>',
  plus: '<path d="M12 5v14M5 12h14"/>', minus: '<path d="M5 12h14"/>', reset: '<path d="M4 4v6h6"/><path d="M20 12a8 8 0 1 0-2.3 5.7"/>', user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
  star: '<path d="m12 3 2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.5 2.9 1-6.1L3.2 9.5l6.1-.9z"/>', key: '<circle cx="8" cy="15" r="4"/><path d="m11 12 9-9M17 6l3 3M14 9l2 2"/>', down: '<path d="M12 5v14M6 13l6 6 6-6"/>', up: '<path d="M12 19V5M6 11l6-6 6 6"/>',
  eye: '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>', map: '<path d="M9 4 3 6v14l6-2 6 2 6-2V4l-6 2z"/><path d="M9 4v14M15 6v14"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.lantern}</svg>`;
const L = {
  pt: { passT: 'Uma portinhola se abre', passQ: 'Qual é a palavra?', passPh: 'Sussurre a senha', passGo: 'Sussurrar', tries: '%d tentativas', wrong: 'A portinhola bate na sua cara.',
    goods: 'Mercadorias', fence: 'Receptador', closes: 'Fecha às %sh', cash: 'Seu dinheiro', rep: 'Reputação', pts: '%d pontos', next: 'faltam %d para %s', max: 'Você é da casa',
    left: 'restam %d de %d', soldout: 'Esgotado', needs: 'Precisa ser: %s', buy: 'Comprar', sell: 'Vender', have: 'você tem %d', each: 'cada', cheap: 'mais barato hoje', pricey: 'mais caro hoje',
    fenceTip: 'O receptador compra sem perguntas. Mas a lei às vezes fica sabendo.', noFence: 'Este receptador não compra nada hoje.', noGoods: 'Nada à venda esta noite.',
    rumorT: 'O informante', rumorSub: 'Ele sabe onde o mercado vai estar esta noite', buyRumor: 'Pagar pelo boato', closedR: 'Volte depois das %sh. De dia ninguém sabe de nada.', noMk: 'Nenhum mercado aberto.',
    tonight: 'Esta noite', say: 'Na portinhola, diga:', noPass: 'Não pedem senha.', mark: 'Marcar no mapa', burn: 'Queime este papel depois de ler.',
    cTitle: 'Mercado Noturno · Central', cSub: 'Mercados, esta noite, informantes, reputação e registro', tM: 'Mercados', tN: 'Esta noite', tI: 'Informantes', tR: 'Reputação', tL: 'Registro',
    newM: 'Novo mercado', name: 'Nome', model: 'Vendedor', password: 'Senha (vazio = sem senha)', mode: 'Abertura', auto: 'Só à noite', open: 'Sempre aberto', closed: 'Fechado', enabled: 'Ativo',
    spots: 'Lugares possíveis (sorteia um por noite)', addSpot: 'Adicionar minha posição', spotPh: 'Nome do lugar (aparece no boato)', stock: 'Estoque (item:preço:qtd:nível, vírgula)', fenceL: 'Receptador compra (item:preço, vírgula)',
    lvHelp: 'Níveis', save: 'Salvar', sure: 'Clique de novo', reroll: 'Nova noite', isOpen: 'Aberto agora', isClosed: 'Fechado', sold: '%d de %d vendidos', visits: '%d visitas', where: 'Onde', clock: 'Hora do jogo: %sh · abre %sh, fecha %sh',
    item: 'Item', price: 'Preço', base: 'Base', lvl: 'Nível', stockL: 'Estoque', newI: 'Novo informante', label: 'Nome', here: 'Usar minha posição', infTip: 'Informante: ALT para comprar um boato com o lugar do mercado e a senha.',
    who: 'Quem', when: 'Quando', action: 'Ação', info: 'Detalhe', player: 'Jogador', points: 'Pontos', spent: 'Gastou', earned: 'Recebeu', last: 'Última', setPts: 'Definir', saved: 'Salvo.', none: '—' },
  en: { passT: 'A peephole slides open', passQ: 'What is the word?', passPh: 'Whisper the password', passGo: 'Whisper', tries: '%d tries', wrong: 'The peephole slams shut.',
    goods: 'Goods', fence: 'Fence', closes: 'Closes at %sh', cash: 'Your cash', rep: 'Reputation', pts: '%d points', next: '%d more to %s', max: 'You are an insider',
    left: '%d of %d left', soldout: 'Sold out', needs: 'Requires: %s', buy: 'Buy', sell: 'Sell', have: 'you have %d', each: 'each', cheap: 'cheaper tonight', pricey: 'pricier tonight',
    fenceTip: 'The fence buys with no questions. But sometimes the law hears about it.', noFence: 'This fence is not buying today.', noGoods: 'Nothing for sale tonight.',
    rumorT: 'The informant', rumorSub: 'He knows where the market will be tonight', buyRumor: 'Pay for the rumor', closedR: 'Come back after %sh. Nobody knows a thing by day.', noMk: 'No market open.',
    tonight: 'Tonight', say: 'At the peephole, say:', noPass: 'No password needed.', mark: 'Mark on the map', burn: 'Burn this paper after reading.',
    cTitle: 'Night Market · Central', cSub: 'Markets, tonight, informants, reputation and log', tM: 'Markets', tN: 'Tonight', tI: 'Informants', tR: 'Reputation', tL: 'Log',
    newM: 'New market', name: 'Name', model: 'Vendor', password: 'Password (empty = none)', mode: 'Opening', auto: 'Night only', open: 'Always open', closed: 'Closed', enabled: 'Enabled',
    spots: 'Possible spots (one is drawn each night)', addSpot: 'Add my position', spotPh: 'Spot name (shown in the rumor)', stock: 'Stock (item:price:qty:level, comma)', fenceL: 'Fence buys (item:price, comma)',
    lvHelp: 'Levels', save: 'Save', sure: 'Click again', reroll: 'New night', isOpen: 'Open now', isClosed: 'Closed', sold: '%d of %d sold', visits: '%d visits', where: 'Where', clock: 'Game time: %sh · opens %sh, closes %sh',
    item: 'Item', price: 'Price', base: 'Base', lvl: 'Level', stockL: 'Stock', newI: 'New informant', label: 'Name', here: 'Use my position', infTip: 'Informant: ALT to buy a rumor with the market spot and password.',
    who: 'Who', when: 'When', action: 'Action', info: 'Detail', player: 'Player', points: 'Points', spent: 'Spent', earned: 'Earned', last: 'Last', setPts: 'Set', saved: 'Saved.', none: '—' },
};
const S = { lang: 'pt', kind: null, d: null, tab: 'g', ctab: 'm', m: null, inf: null, q: {}, rumor: null, hour: 22 };
const t = (k, ...a) => { let s = (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };
const dtt = (ts) => ts ? new Date(ts * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }) : '—';
const mm = (v) => `${(S.d && S.d.money) || '$'}${Number(v || 0).toFixed(2)}`;
const lvName = (i) => { const l = ((S.d && S.d.levels) || [])[i - 1]; return l ? (S.lang === 'en' ? l.en : l.pt) : String(i); };
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', (e) => { e.stopPropagation(); if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
const head = (icon, title, sub) => `<div class="head"><div class="sticker">${ic(icon)}</div><div class="tt"><h1>${esc(title)}</h1>${sub ? `<p>${esc(sub)}</p>` : ''}</div>
  <button class="hb" id="lg">${S.lang === 'pt' ? 'EN' : 'PT'}</button><button class="hb" id="cl">${ic('x')}</button></div>`;
function bindHead() { const c = $('#cl'); if (c) c.onclick = () => post('close'); const l = $('#lg'); if (l) l.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); }; }
const img = (it) => `<img src="${IMG}${esc(it)}.png" onerror="this.style.visibility='hidden'">`;
const stepper = (k, max) => `<div class="step"><button data-q="${esc(k)}" data-dq="-1">${ic('minus')}</button><b id="q-${esc(k)}">${Math.min(S.q[k] || 1, Math.max(1, max))}</b><button data-q="${esc(k)}" data-dq="1" data-max="${max}">${ic('plus')}</button></div>`;
function bindSteps() {
  $$('[data-dq]').forEach((b) => { b.onclick = () => { const k = b.dataset.q; const mx = Number(b.dataset.max || $(`[data-q="${k}"][data-max]`).dataset.max) || 1; S.q[k] = Math.max(1, Math.min(mx, (S.q[k] || 1) + Number(b.dataset.dq))); $(`#q-${k}`).textContent = S.q[k]; }; });
}

/* ------------------------------------------------------------------ portinhola (senha) */
function passView() {
  const d = S.d;
  $('#root').innerHTML = `<div class="door"><button class="dclose" id="cl">${ic('x')}</button>
    <div class="slot"><svg viewBox="0 0 300 90"><rect x="6" y="6" width="288" height="78" rx="6" class="hole"/><g class="eyes"><ellipse cx="118" cy="46" rx="16" ry="9"/><ellipse cx="182" cy="46" rx="16" ry="9"/><circle cx="121" cy="46" r="5" class="iris"/><circle cx="185" cy="46" r="5" class="iris"/></g>
      <path d="M6 6h288" class="lidb"/></svg></div>
    <small>${esc(d.name)} · ${esc(t('passT'))}</small><h2>${esc(t('passQ'))}</h2>
    <input class="whisper" id="pw" maxlength="40" placeholder="${esc(t('passPh'))}" autocomplete="off" spellcheck="false">
    <div class="dots">${Array.from({ length: 3 }, (_, i) => `<i class="${i < d.tries ? 'on' : ''}"></i>`).join('')}<span>${esc(t('tries', d.tries))}</span></div>
    <button class="btn w big" id="go">${ic('ear')}${esc(t('passGo'))}</button></div>`;
  $('#cl').onclick = () => post('close');
  const go = async () => {
    const v = $('#pw').value.trim(); if (!v) return;
    const r = await call('gm:password', d.id, v);
    if (r && r.ok) { $('.door').classList.add('ok'); setTimeout(() => { S.kind = 'market'; S.d = r.market; S.tab = 'g'; render(); }, 650); }
    else { $('.door').classList.remove('shake'); void $('.door').offsetWidth; $('.door').classList.add('shake'); d.tries = r ? r.left : 0; if (d.tries <= 0) { setTimeout(() => post('close'), 900); } else render(); }
  };
  $('#go').onclick = go; $('#pw').addEventListener('keydown', (e) => { if (e.key === 'Enter') go(); }); setTimeout(() => $('#pw') && $('#pw').focus(), 50);
}

/* ------------------------------------------------------------------ mercado */
function repCard(r) {
  const nx = r.next; const pct = nx ? Math.max(4, Math.min(100, ((r.points - r.from) / (nx - r.from)) * 100)) : 100;
  return `<div class="rep"><div class="stars">${(S.d.levels || []).map((_, i) => `<span class="${i < r.level ? 'on' : ''}">${ic('star')}</span>`).join('')}</div>
    <div class="rt"><small>${esc(t('rep'))}</small><b>${esc(lvName(r.level))}</b></div><div class="bar"><i style="width:${pct}%"></i></div>
    <small class="rn">${esc(nx ? t('next', nx - r.points, lvName(r.level + 1)) : t('max'))}</small></div>`;
}
function marketView() {
  const d = S.d; let body = '';
  if (S.tab === 'g') {
    body = d.stock.length ? `<div class="goods">${d.stock.map((s) => {
      const out = s.left <= 0; const diff = s.price - s.base;
      return `<div class="gd ${s.locked ? 'lk' : ''} ${out ? 'out' : ''}"><div class="glow"></div><div class="im">${img(s.item)}</div><b>${esc(s.label)}</b>
        <div class="pr"><span>${esc(mm(s.price))}</span>${Math.abs(diff) > 0.009 ? `<em class="${diff < 0 ? 'dn' : 'upc'}">${ic(diff < 0 ? 'down' : 'up')}${esc(t(diff < 0 ? 'cheap' : 'pricey'))}</em>` : ''}</div>
        <div class="pips">${Array.from({ length: Math.min(s.qty, 12) }, (_, i) => `<i class="${i < s.left ? 'on' : ''}"></i>`).join('')}</div><small>${esc(out ? t('soldout') : t('left', s.left, s.qty))}</small>
        ${s.locked ? `<div class="lock">${ic('lock')}<span>${esc(t('needs', lvName(s.level)))}</span></div>` : `<div class="act">${stepper('b' + s.i, s.left)}<button class="btn w sm" data-buy="${s.i}" ${out ? 'disabled' : ''}>${ic('bag')}${esc(t('buy'))}</button></div>`}</div>`;
    }).join('')}</div>` : `<div class="empty">${esc(t('noGoods'))}</div>`;
  } else {
    body = `<p class="note">${esc(t('fenceTip'))}</p>` + (d.fence.length ? `<div class="fl">${d.fence.map((f) => `<div class="fr ${f.have ? '' : 'dim'}"><div class="im">${img(f.item)}</div>
      <div class="nm"><b>${esc(f.label)}</b><small>${esc(t('have', f.have))}</small></div><span class="fp">${esc(mm(f.price))}<small>${esc(t('each'))}</small></span>
      ${stepper('s' + f.item, Math.max(1, f.have))}<button class="btn w sm" data-sell="${esc(f.item)}" ${f.have ? '' : 'disabled'}>${ic('coin')}${esc(t('sell'))}</button></div>`).join('')}</div>` : `<div class="empty">${esc(t('noFence'))}</div>`);
  }
  $('#root').innerHTML = `<div class="panel market">${head('lantern', d.name, t('closes', d.close))}
    <div class="mtop">${repCard(d.rep)}<div class="cash">${ic('coin')}<div><small>${esc(t('cash'))}</small><b>${esc(mm(d.cash))}</b></div></div></div>
    <div class="tabs">${[['g', 'bag', t('goods'), d.stock.length], ['f', 'hand', t('fence'), d.fence.length]].map(([id, i, l, n]) => `<button class="tab ${S.tab === id ? 'on' : ''}" data-tab="${id}">${ic(i)}${esc(l)}<span class="n">${n}</span></button>`).join('')}</div>
    <div class="body">${body}</div></div>`;
  bindHead(); bindSteps();
  $$('[data-tab]').forEach((b) => { b.onclick = () => { S.tab = b.dataset.tab; render(); }; });
  $$('[data-buy]').forEach((b) => { b.onclick = async () => { const k = 'b' + b.dataset.buy; const r = await call('gm:buy', d.id, Number(b.dataset.buy), S.q[k] || 1); if (r) { S.q[k] = 1; S.d = r; render(); } }; });
  $$('[data-sell]').forEach((b) => { b.onclick = async () => { const k = 's' + b.dataset.sell; const r = await call('gm:sell', d.id, b.dataset.sell, S.q[k] || 1); if (r) { S.q[k] = 1; S.d = r; render(); } }; });
}

/* ------------------------------------------------------------------ informante */
function rumorView() {
  const d = S.d; const r = S.rumor;
  let inner;
  if (r) {
    inner = `<div class="note2 rv"><small>${esc(t('tonight'))}</small><h2>${esc(r.name)}</h2><p class="hand">${esc(r.place || '...')}</p>
      ${r.password ? `<small>${esc(t('say'))}</small><div class="pw">“${esc(r.password)}”</div>` : `<small>${esc(t('noPass'))}</small>`}<em>${esc(t('burn'))}</em></div>
      <button class="btn w big" id="wp">${ic('map')}${esc(t('mark'))}</button>`;
  } else if (!d.open) {
    inner = `<div class="note2"><p class="hand">${esc(t('closedR', d.opens))}</p></div>`;
  } else {
    const open = d.markets.filter((m) => m.open);
    inner = open.length ? `<div class="rl">${open.map((m) => `<button class="ru" data-ru="${m.id}">${ic('ear')}<b>${esc(m.name)}</b><span>${esc(t('buyRumor'))} · ${esc(mm(d.price))}</span></button>`).join('')}</div>`
      : `<div class="note2"><p class="hand">${esc(t('noMk'))}</p></div>`;
  }
  $('#root').innerHTML = `<div class="panel mini inf">${head('ear', t('rumorT'), t('rumorSub'))}${inner}</div>`;
  bindHead();
  $$('[data-ru]').forEach((b) => { b.onclick = async () => { const x = await call('gm:rumor', Number(b.dataset.ru)); if (x) { S.rumor = x; render(); } }; });
  const wp = $('#wp'); if (wp) wp.onclick = () => { post('waypoint', r); post('close'); };
}

/* ------------------------------------------------------------------ central */
function centralView() {
  const d = S.d; let body = '';
  const upd = (r) => { if (r) { S.d = r; toast(t('saved')); render(); } };
  if (S.ctab === 'm') {
    const x = S.m || { name: '', model: d.models[0], password: '', mode: 'auto', enabled: true, spots: [], stock: d.defStock, fence: d.defFence };
    body = `<div class="cols2"><div class="col"><div class="card formc"><h3>${esc(x.id ? x.name : t('newM'))}</h3>
      <label class="f">${esc(t('name'))}<input class="inp" id="mN" value="${esc(x.name)}" maxlength="60"></label>
      <div class="g2"><label class="f">${esc(t('model'))}<select class="inp" id="mM">${d.models.map((m) => `<option ${m === x.model ? 'selected' : ''}>${esc(m)}</option>`).join('')}</select></label>
        <label class="f">${esc(t('mode'))}<select class="inp" id="mO">${['auto', 'open', 'closed'].map((m) => `<option value="${m}" ${m === x.mode ? 'selected' : ''}>${esc(t(m))}</option>`).join('')}</select></label></div>
      <label class="f">${esc(t('password'))}<input class="inp" id="mP" value="${esc(x.password)}" maxlength="40"></label>
      <h3>${ic('pin')}${esc(t('spots'))}</h3><div class="spots">${(x.spots || []).map((s, i) => `<div class="sp"><input class="inp sl" data-sl="${i}" value="${esc(s.label || '')}" placeholder="${esc(t('spotPh'))}"><code>${Number(s.x).toFixed(1)}, ${Number(s.y).toFixed(1)}</code>
        <button class="btn g sm" data-stp="${i}">${ic('tp')}</button><button class="btn g sm" data-sdel="${i}">${ic('trash')}</button></div>`).join('')}</div>
      <div class="row"><button class="btn g sm" id="mH">${ic('plus')}${esc(t('addSpot'))}</button><label class="toggle ${x.enabled !== false ? 'on' : ''}" id="mE"><span></span>${esc(t('enabled'))}</label>${x.id ? `<button class="btn o sm" id="mNew">${ic('plus')}${esc(t('newM'))}</button>` : ''}</div>
      <label class="f">${esc(t('stock'))}<textarea class="inp" id="mS" rows="4" maxlength="800">${esc(x.stock)}</textarea></label>
      <div class="lvh">${esc(t('lvHelp'))}: ${d.levels.map((l, i) => `<span><b>${i + 1}</b> ${esc(S.lang === 'en' ? l.en : l.pt)} · ${l.at}</span>`).join('')}</div>
      <label class="f">${esc(t('fenceL'))}<textarea class="inp" id="mF" rows="2" maxlength="800">${esc(x.fence)}</textarea></label>
      <button class="btn w" id="mSave">${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.markets.map((y) => `<div class="li mk ${S.m && S.m.id === y.id ? 'on' : ''}" data-m="${y.id}"><span class="lamp ${y.open ? 'on' : ''}">${ic('lantern')}</span>
        <div class="nm"><b>${esc(y.name)}</b><small>${esc(((y.spots || [])[y.night_spot - 1] || {}).label || t('none'))} · ${esc(t('sold', y.sold, y.total))} · ${esc(t('visits', y.visits || 0))}</small></div>
        <span class="tag ${y.open ? 'w' : 'o'}">${esc(y.open ? t('isOpen') : t('isClosed'))}</span><span class="tag">${esc(t(y.mode))}</span>
        <button class="btn g sm" data-rr="${y.id}" title="${esc(t('reroll'))}">${ic('reset')}</button><button class="btn g sm" data-mdel="${y.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else if (S.ctab === 'n') {
    body = `<p class="note">${esc(t('clock', d.hour ?? '?', d.opens, d.closes))}</p>` + d.markets.map((y) => {
      const s = (y.spots || [])[y.night_spot - 1];
      return `<div class="card nt"><div class="row sp"><h4><span class="lamp ${y.open ? 'on' : ''}">${ic('lantern')}</span>${esc(y.name)}</h4>
        <div class="row">${['auto', 'open', 'closed'].map((m) => `<button class="btn sm ${y.mode === m ? 'w' : 'g'}" data-mode="${y.id}" data-v="${m}">${esc(t(m))}</button>`).join('')}<button class="btn g sm" data-rr="${y.id}">${ic('reset')}${esc(t('reroll'))}</button>
        ${s ? `<button class="btn g sm" data-ntp="${y.id}">${ic('tp')}</button>` : ''}</div></div>
        <div class="row"><span class="tag">${ic('pin')}${esc((s && s.label) || t('none'))}</span>${y.password ? `<span class="tag o">${ic('key')}${esc(y.password)}</span>` : ''}<span class="tag o">${esc(t('sold', y.sold, y.total))}</span></div>
        <table class="t"><thead><tr><th>${esc(t('item'))}</th><th>${esc(t('price'))}</th><th>${esc(t('base'))}</th><th>${esc(t('stockL'))}</th><th>${esc(t('lvl'))}</th></tr></thead><tbody>
        ${(y.night || []).map((g) => `<tr><td><span class="ti">${img(g.item)}</span>${esc(g.item)}</td><td><b>${esc(mm(g.price))}</b></td><td>${esc(mm(g.base))}</td><td>${g.left}/${g.qty}</td><td>${esc(lvName(g.level))}</td></tr>`).join('')}</tbody></table></div>`;
    }).join('');
  } else if (S.ctab === 'i') {
    const p = S.inf || { label: '', model: d.imodels[0] };
    body = `<p class="note">${esc(t('infTip'))}</p><div class="cols2"><div class="col"><div class="card formc"><h3>${esc(p.id ? p.label : t('newI'))}</h3>
      <label class="f">${esc(t('label'))}<input class="inp" id="iL" value="${esc(p.label)}" maxlength="60"></label>
      <label class="f">${esc(t('model'))}<select class="inp" id="iM">${d.imodels.map((m) => `<option ${m === p.model ? 'selected' : ''}>${esc(m)}</option>`).join('')}</select></label>
      <div class="pt">${ic('pin')}<code>${p.x != null ? `${Number(p.x).toFixed(1)}, ${Number(p.y).toFixed(1)}, ${Number(p.z).toFixed(1)}` : esc(t('here'))}</code></div>
      <div class="row"><button class="btn g sm" id="iH">${ic('pin')}${esc(t('here'))}</button>${p.id ? `<button class="btn o sm" id="iN">${ic('plus')}${esc(t('newI'))}</button>` : ''}</div><button class="btn w" id="iS">${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.informants.map((x) => `<div class="li ${S.inf && S.inf.id === x.id ? 'on' : ''}" data-inf="${x.id}"><span class="av">${ic('ear')}</span><div class="nm"><b>${esc(x.label)}</b><small>${esc(x.model)} · ${Number(x.x).toFixed(1)}, ${Number(x.y).toFixed(1)}</small></div>
        <button class="btn g sm" data-itp="${x.id}">${ic('tp')}</button><button class="btn g sm" data-idel="${x.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else if (S.ctab === 'r') {
    body = `<table class="t"><thead><tr><th>#</th><th>${esc(t('player'))}</th><th>${esc(t('rep'))}</th><th>${esc(t('points'))}</th><th>${esc(t('spent'))}</th><th>${esc(t('earned'))}</th><th>${esc(t('last'))}</th><th></th></tr></thead><tbody>
      ${d.rep.map((r, i) => { let lv = 1; d.levels.forEach((l, k) => { if (r.points >= l.at) lv = k + 1; }); return `<tr class="${i < 3 ? 'top' : ''}"><td><b>${i + 1}</b></td><td><b>${esc(r.name)}</b></td><td><span class="tag ${lv >= d.levels.length ? 'w' : ''}">${esc(lvName(lv))}</span></td>
        <td><input class="inp xs" data-pts="${esc(r.cid)}" type="number" value="${r.points}"></td><td>${esc(mm(r.spent))}</td><td>${esc(mm(r.earned))}</td><td>${esc(dtt(r.last))}</td><td><button class="btn g sm" data-setp="${esc(r.cid)}">${esc(t('setPts'))}</button></td></tr>`; }).join('')}</tbody></table>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>
      ${d.log.map((l) => `<tr><td>${esc(dtt(l.at))}</td><td>${esc(l.who)}</td><td><span class="tag ${l.action === 'alert' ? 'w' : ''}">${esc(l.action)}</span></td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table>`;
  }
  $('#root').innerHTML = `<div class="panel admin">${head('lantern', t('cTitle'), t('cSub'))}
    <div class="tabs">${[['m', 'lantern', t('tM'), d.markets.length], ['n', 'moon', t('tN'), d.markets.filter((m) => m.open).length], ['i', 'ear', t('tI'), d.informants.length], ['r', 'star', t('tR')], ['l', 'list', t('tL')]]
      .map(([id, i, l, n]) => `<button class="tab ${S.ctab === id ? 'on' : ''}" data-ct="${id}">${ic(i)}${esc(l)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div><div class="body">${body}</div></div>`;
  bindHead();
  $$('[data-ct]').forEach((b) => { b.onclick = () => { S.ctab = b.dataset.ct; render(); }; });
  const mcol = () => { const x = Object.assign({}, S.m || { spots: [] }, { name: $('#mN').value, model: $('#mM').value, mode: $('#mO').value, password: $('#mP').value, stock: $('#mS').value, fence: $('#mF').value, enabled: $('#mE').classList.contains('on') });
    x.spots = (x.spots || []).map((s, i) => Object.assign({}, s, { label: ($(`[data-sl="${i}"]`) || {}).value ?? s.label })); return x; };
  const mH = $('#mH'); if (mH) mH.onclick = async () => { const p = await call('gm:pos'); if (p) { const x = mcol(); x.spots = x.spots.concat([Object.assign({ label: '' }, p)]); S.m = x; render(); } };
  const mE = $('#mE'); if (mE) mE.onclick = () => mE.classList.toggle('on');
  const mSave = $('#mSave'); if (mSave) mSave.onclick = async () => { const r = await call('gm:save', mcol()); if (r) { S.m = null; upd(r); } };
  const mNew = $('#mNew'); if (mNew) mNew.onclick = () => { S.m = null; render(); };
  $$('[data-sdel]').forEach((b) => { b.onclick = () => { const x = mcol(); x.spots.splice(Number(b.dataset.sdel), 1); S.m = x; render(); }; });
  $$('[data-stp]').forEach((b) => { b.onclick = () => post('tp', (mcol().spots || [])[Number(b.dataset.stp)]); });
  $$('[data-m]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.m = JSON.parse(JSON.stringify(d.markets.find((x) => x.id === Number(el.dataset.m)))); render(); }; });
  $$('[data-rr]').forEach((b) => { b.onclick = async (e) => { e.stopPropagation(); upd(await call('gm:reroll', Number(b.dataset.rr))); }; });
  $$('[data-mdel]').forEach((b) => twoClick(b, async () => upd(await call('gm:del', Number(b.dataset.mdel)))));
  $$('[data-mode]').forEach((b) => { b.onclick = async () => upd(await call('gm:mode', Number(b.dataset.mode), b.dataset.v)); });
  $$('[data-ntp]').forEach((b) => { b.onclick = () => { const y = d.markets.find((x) => x.id === Number(b.dataset.ntp)); post('tp', y.spots[y.night_spot - 1]); }; });
  const icol = () => Object.assign({}, S.inf || {}, { label: $('#iL').value, model: $('#iM').value });
  const iH = $('#iH'); if (iH) iH.onclick = async () => { const p = await call('gm:pos'); if (p) { S.inf = Object.assign(icol(), p); render(); } };
  const iN = $('#iN'); if (iN) iN.onclick = () => { S.inf = null; render(); };
  const iS = $('#iS'); if (iS) iS.onclick = async () => { const r = await call('gm:infSave', icol()); if (r) { S.inf = null; upd(r); } };
  $$('[data-inf]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.inf = Object.assign({}, d.informants.find((x) => x.id === Number(el.dataset.inf))); render(); }; });
  $$('[data-idel]').forEach((b) => twoClick(b, async () => upd(await call('gm:infDel', Number(b.dataset.idel)))));
  $$('[data-itp]').forEach((b) => { b.onclick = () => post('tp', d.informants.find((x) => x.id === Number(b.dataset.itp))); });
  $$('[data-setp]').forEach((b) => { b.onclick = async () => upd(await call('gm:repSet', b.dataset.setp, Number($(`[data-pts="${b.dataset.setp}"]`).value))); });
}

function render() {
  document.body.classList.toggle('hid', !S.kind);
  if (S.kind === 'pass') passView(); else if (S.kind === 'market') marketView(); else if (S.kind === 'rumor') rumorView(); else if (S.kind === 'central') centralView();
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') { S.kind = m.kind; S.d = m.data; S.lang = m.lang || 'pt'; S.tab = 'g'; S.ctab = 'm'; S.m = null; S.inf = null; S.rumor = null; S.q = {}; render(); }
  else if (m.action === 'close') { S.kind = null; $('#root').innerHTML = ''; render(); }
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.kind) post('close'); });
