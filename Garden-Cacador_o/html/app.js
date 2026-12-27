'use strict';
/* Garden Trader · negócio do comerciante (licença, estoques, insumos, suprimentos, viagens) e central */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Cacador';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const IMG = '../inventory_images/';
const ITEMS_IMG = 'nui://rsg-inventory/html/images/';
const IC = {
  x: '<path d="M18 6 6 18M6 6l12 12"/>', paw: '<circle cx="6" cy="10" r="2"/><circle cx="10" cy="6" r="2"/><circle cx="14" cy="6" r="2"/><circle cx="18" cy="10" r="2"/><path d="M12 12c-3 0-5 3-5 5.5 0 1.5 1.2 2.5 2.7 2.5 1 0 1.6-.5 2.3-.5s1.3.5 2.3.5c1.5 0 2.7-1 2.7-2.5C17 15 15 12 12 12z"/>',
  wagon: '<path d="M3 8h13v7H3z"/><path d="M16 10h3l2 3v2h-5"/><circle cx="7" cy="18" r="2"/><circle cx="17" cy="18" r="2"/>', box: '<path d="M3 7l9-4 9 4-9 4z"/><path d="M3 7v10l9 4 9-4V7M12 11v10"/>',
  hide: '<path d="M6 3c2 1 4 1 6 0 2 1 4 1 6 0 0 3 2 4 3 5-1 2-1 4 0 6-1 1-3 2-3 5-2-1-4-1-6 0-2-1-4-1-6 0 0-3-2-4-3-5 1-2 1-4 0-6 1-1 3-2 3-5z"/>', barrel: '<ellipse cx="12" cy="5" rx="7" ry="2"/><path d="M5 5v14c0 1.1 3.1 2 7 2s7-.9 7-2V5M5 12c0 1.1 3.1 2 7 2s7-.9 7-2"/>',
  coin: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7v10"/>', bag: '<path d="M6 8h12l-1 13H7z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>', badge: '<path d="M12 2l3 3h4v4l3 3-3 3v4h-4l-3 3-3-3H5v-4l-3-3 3-3V5h4z"/><path d="m9 12 2 2 4-4"/>',
  pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>', save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7M8 20v-6h8v6"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>',
  plus: '<path d="M12 5v14M5 12h14"/>', minus: '<path d="M5 12h14"/>', tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>', lock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
  road: '<path d="M8 3 4 21M16 3l4 18M12 4v3M12 11v3M12 18v2"/>', user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>', clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>', flag: '<path d="M5 21V4h11l-2 4 2 4H5"/>',
  fill: '<path d="M12 3v12M7 10l5 5 5-5"/><path d="M5 21h14"/>', reset: '<path d="M4 4v6h6"/><path d="M20 12a8 8 0 1 0-2.3 5.7"/>', gun: '<path d="M3 9h14l2-2h2v4h-3l-2 2h-3l-1 5H8l1-5H3z"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.box}</svg>`;
const L = {
  pt: { bizSub: 'Materiais, suprimentos, mercadorias e viagens', licT: 'Licença de comerciante', licP: 'Tire a licença e monte o seu negócio de peles e carnes neste posto.', lic1: 'Traga carcaças no ombro e insumos de caça: viram materiais.',
    lic2: 'Compre suprimentos: o posto produz mercadorias sozinho, minuto a minuto.', lic3: 'Saia com a carroça para vender. Longe paga mais, mas tem bandido na estrada.', licBuy: 'Tirar a licença · %s', licJob: 'Só alguns empregos podem tirar essa licença.',
    rank: 'Nível %d', xp: '%d / %d de experiência', xpMax: 'Nível máximo', mats: 'Materiais', sups: 'Suprimentos', goods: 'Mercadorias', worth: 'vale %s', prodOn: 'Produzindo %d mercadorias por minuto.', prodOff: 'Parado: falta %s.', prodFull: 'Estoque de mercadorias cheio. Hora de vender!',
    mNeed: 'material', sNeed: 'suprimento', hand: 'Entregar insumos', handTip: 'Carcaça no ombro: segure ALT perto do açougueiro.', per: '+%d materiais cada', have: 'você tem %d', give: 'Entregar', none: 'Nenhum insumo aceito no momento.',
    buyS: 'Comprar suprimentos', unit: '%s por unidade', total: 'Total %s', buy: 'Comprar', sell: 'Vender mercadorias', locked: 'Nível %d', cap: 'leva %d', local: 'Entrega local', distant: 'Entrega longe', estimate: '~%s',
    minG: 'Mínimo de %d mercadorias para sair.', bonus: '+%d%%', onRun: 'Viagem em andamento', runTo: 'Levando %d mercadorias para %s', until: 'até %s', ledger: 'Últimos negócios', cash: 'Seu dinheiro', stats: '%d viagens · %d vendidas · %s ganhos',
    cTitle: 'Caçador · Central', cSub: 'Postos, pontos de entrega, comerciantes e registro', tP: 'Postos', tD: 'Entregas', tC: 'Comerciantes', tL: 'Registro', newP: 'Novo posto', label: 'Nome', model: 'Açougueiro', blip: 'Mostrar no mapa',
    npc: 'Lugar do açougueiro', wagonSpot: 'Lugar da carroça', here: 'Usar minha posição', hereTip: 'Fique onde o açougueiro vai ficar, olhando para a frente. Depois vá até onde a carroça deve aparecer.', save: 'Salvar', sure: 'Clique de novo',
    newD: 'Novo ponto de entrega', on: 'Ativo', nearest: 'mais perto: %s · %s', kLocal: 'local', kDist: 'longe', kMid: 'meio (não usado)', active: 'Em viagem agora', player: 'Comerciante', lic: 'Licença', rankL: 'Nível', stock: 'M / S / G', runs: 'Viagens', sold: 'Vendidas', earned: 'Ganhou', last: 'Último',
    aLic: 'Licença', aFill: 'Encher estoques', aGoods: 'Encher mercadorias', aReset: 'Zerar', yes: 'sim', no: 'não', when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe', saved: 'Salvo.', noRun: 'Ninguém em viagem.' },
  en: { bizSub: 'Materials, supplies, goods and runs', licT: 'Trader license', licP: 'Get the license and run your own pelts and meat business at this post.', lic1: 'Bring carcasses on your shoulder and hunting goods: they become materials.',
    lic2: 'Buy supplies: the post produces goods on its own, minute by minute.', lic3: 'Take the wagon out to sell. Distant runs pay more, but bandits roam the road.', licBuy: 'Get the license · %s', licJob: 'Only some jobs can get this license.',
    rank: 'Rank %d', xp: '%d / %d XP', xpMax: 'Max rank', mats: 'Materials', sups: 'Supplies', goods: 'Goods', worth: 'worth %s', prodOn: 'Producing %d goods per minute.', prodOff: 'Stopped: out of %s.', prodFull: 'Goods stock is full. Time to sell!',
    mNeed: 'materials', sNeed: 'supplies', hand: 'Hand in goods', handTip: 'Carcass on your shoulder: hold ALT next to the butcher.', per: '+%d materials each', have: 'you have %d', give: 'Hand in', none: 'No hunting goods accepted right now.',
    buyS: 'Buy supplies', unit: '%s per unit', total: 'Total %s', buy: 'Buy', sell: 'Sell goods', locked: 'Rank %d', cap: 'carries %d', local: 'Local run', distant: 'Distant run', estimate: '~%s',
    minG: 'At least %d goods to head out.', bonus: '+%d%%', onRun: 'Run in progress', runTo: 'Taking %d goods to %s', until: 'until %s', ledger: 'Recent business', cash: 'Your cash', stats: '%d runs · %d sold · %s earned',
    cTitle: 'Trader · Central', cSub: 'Posts, drop-off points, traders and log', tP: 'Posts', tD: 'Drop-offs', tC: 'Traders', tL: 'Log', newP: 'New post', label: 'Name', model: 'Butcher', blip: 'Show on map',
    npc: 'Butcher spot', wagonSpot: 'Wagon spot', here: 'Use my position', hereTip: 'Stand where the butcher will be, facing forward. Then walk to where the wagon should appear.', save: 'Save', sure: 'Click again',
    newD: 'New drop-off point', on: 'Active', nearest: 'nearest: %s · %s', kLocal: 'local', kDist: 'distant', kMid: 'middle (unused)', active: 'On the road now', player: 'Trader', lic: 'License', rankL: 'Rank', stock: 'M / S / G', runs: 'Runs', sold: 'Sold', earned: 'Earned', last: 'Last',
    aLic: 'License', aFill: 'Fill stocks', aGoods: 'Fill goods', aReset: 'Reset', yes: 'yes', no: 'no', when: 'When', who: 'Who', action: 'Action', info: 'Detail', saved: 'Saved.', noRun: 'Nobody on the road.' },
};
const S = { lang: 'pt', kind: null, d: null, ctab: 'p', p: null, pt: null, q: {}, wagon: null };
const t = (k, ...a) => { let s = (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };
const dtt = (ts) => ts ? new Date(ts * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }) : '—';
const hm = (ts) => ts ? new Date(ts * 1000).toLocaleTimeString(S.lang === 'en' ? 'en-US' : 'pt-BR', { hour: '2-digit', minute: '2-digit' }) : '—';
const mm = (v) => `${(S.d && S.d.money) || '$'}${Number(v || 0).toFixed(2)}`;
const nm = (o) => (S.lang === 'en' ? o.en : o.pt);
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', (e) => { e.stopPropagation(); if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
const head = (icon, title, sub) => `<div class="head"><div class="sticker">${ic(icon)}</div><div class="tt"><h1>${esc(title)}</h1>${sub ? `<p>${esc(sub)}</p>` : ''}</div>
  <button class="hb" id="lg">${S.lang === 'pt' ? 'EN' : 'PT'}</button><button class="hb" id="cl">${ic('x')}</button></div>`;
function bindHead() { const c = $('#cl'); if (c) c.onclick = () => post('close'); const l = $('#lg'); if (l) l.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); }; }
const img = (it) => `<img src="${IMG}${esc(it)}.png" onerror="if(!this.dataset.r){this.dataset.r=1;this.src='${ITEMS_IMG}${esc(it)}.png'}else{this.style.visibility='hidden'}">`;
const stepper = (k, max) => `<div class="step"><button data-q="${esc(k)}" data-dq="-1">${ic('minus')}</button><b id="q-${esc(k)}">${Math.min(S.q[k] || 1, Math.max(1, max))}</b><button data-q="${esc(k)}" data-dq="1" data-max="${max}">${ic('plus')}</button></div>`;
function bindSteps(onChange) { $$('[data-dq]').forEach((b) => { b.onclick = () => { const k = b.dataset.q; const mx = Number($(`[data-q="${k}"][data-max]`).dataset.max) || 1; S.q[k] = Math.max(1, Math.min(mx, (S.q[k] || 1) + Number(b.dataset.dq) * (b.dataset.dq && window.event && window.event.shiftKey ? 10 : 1))); $(`#q-${k}`).textContent = S.q[k]; if (onChange) onChange(k); }; }); }
const gauge = (icon, label, v, max, extra, cls) => `<div class="gauge ${cls || ''}"><div class="gh">${ic(icon)}<b>${esc(label)}</b><span>${v}<small>/${max}</small></span></div>
  <div class="gb"><i style="width:${Math.max(0, Math.min(100, v / max * 100))}%"></i>${Array.from({ length: 9 }, (_, i) => `<em style="left:${(i + 1) * 10}%"></em>`).join('')}</div>${extra ? `<small class="gx">${extra}</small>` : ''}</div>`;

/* ------------------------------------------------------------------ negócio */
function bizView() {
  const d = S.d; let body = '';
  if (!d.license) {
    body = `<div class="lic"><div class="seal">${ic('badge')}</div><h2>${esc(t('licT'))}</h2><p>${esc(t('licP'))}</p>
      <ol>${['lic1', 'lic2', 'lic3'].map((k, i) => `<li><span>${ic(['paw', 'barrel', 'wagon'][i])}</span>${esc(t(k))}</li>`).join('')}</ol>
      ${d.canLicense ? `<button class="btn w big" id="lic">${ic('badge')}${esc(t('licBuy', mm(d.licensePrice)))}</button>` : `<p class="note">${esc(t('licJob'))}</p>`}</div>`;
    $('#root').innerHTML = `<div class="panel biz small">${head('paw', d.post ? d.post.label : t('licT'), t('bizSub'))}<div class="body">${body}</div></div>`;
    bindHead();
    const lb = $('#lic'); if (lb) lb.onclick = async () => { const r = await call('tr:license'); if (r) { S.d = r; render(); } };
    return;
  }
  const r = d.rank; const pct = r.to ? Math.round((r.xp - r.from) / (r.to - r.from) * 100) : 100;
  let prod;
  if (d.goods >= d.max.g) prod = t('prodFull'); else if (d.materials < 1 || d.supplies < 1) prod = t('prodOff', d.materials < 1 ? t('mNeed') : t('sNeed')); else prod = t('prodOn', d.prod);
  const sRoom = Math.max(1, d.max.s - d.supplies);
  const sq = Math.min(S.q.sup || Math.min(25, sRoom), sRoom); S.q.sup = sq;
  const wagons = d.wagons; if (!S.wagon || !wagons.find((x) => x.id === S.wagon && r.rank >= x.rank)) S.wagon = (wagons.filter((x) => r.rank >= x.rank).pop() || wagons[0]).id;
  const wg = wagons.find((x) => x.id === S.wagon); const units = Math.min(d.goods, wg.cap);
  body = `<div class="top"><div class="rank"><div class="rn"><small>${esc(t('rank', '')).trim()}</small><b>${r.rank}</b></div><div class="rx"><b>${esc(d.name)}</b><div class="xpb"><i style="width:${pct}%"></i></div>
      <small>${esc(r.to ? t('xp', r.xp, r.to) : t('xpMax'))} · ${esc(t('stats', d.runs, d.sold, mm(d.earned)))}</small></div></div>
    <span class="cash">${ic('coin')}${esc(mm(d.cash))}</span></div>
    <div class="gauges">${gauge('hide', t('mats'), d.materials, d.max.m)}${gauge('barrel', t('sups'), d.supplies, d.max.s)}${gauge('box', t('goods'), d.goods, d.max.g, esc(t('worth', mm(d.goods * d.value))), 'g')}</div>
    <p class="prod ${d.goods >= d.max.g ? 'full' : (d.materials < 1 || d.supplies < 1) ? 'off' : ''}">${ic('clock')}${esc(prod)}</p>
    <div class="cols3"><div class="card"><h3>${ic('paw')}${esc(t('hand'))}</h3><p class="note">${esc(t('handTip'))}</p>
      ${d.items.length ? d.items.map((it) => `<div class="it ${it.have ? '' : 'muted'}">${img(it.item)}<div class="nm"><b>${esc(it.label)}</b><small>${esc(t('per', it.per))} · ${esc(t('have', it.have))}</small></div>
        ${stepper('i' + it.item, Math.max(1, it.have))}<button class="btn w sm" data-give="${esc(it.item)}" ${it.have ? '' : 'disabled'}>${esc(t('give'))}</button></div>`).join('') : `<p class="empty">${esc(t('none'))}</p>`}</div>
      <div class="card"><h3>${ic('barrel')}${esc(t('buyS'))}</h3><div class="supbox"><div class="barrels">${Array.from({ length: 10 }, (_, i) => `<i class="${i < Math.round(d.supplies / d.max.s * 10) ? 'on' : ''}">${ic('barrel')}</i>`).join('')}</div>
        <small class="muted">${esc(t('unit', mm(d.supplyPrice)))}</small><div class="row sp">${stepper('sup', sRoom)}<b class="tot" id="stot">${esc(t('total', mm(sq * d.supplyPrice)))}</b></div>
        <button class="btn w" id="bs" ${d.supplies >= d.max.s ? 'disabled' : ''}>${ic('bag')}${esc(t('buy'))}</button></div></div>
      <div class="card"><h3>${ic('wagon')}${esc(t('sell'))}</h3>
      ${d.run ? `<div class="run">${ic('road')}<div><b>${esc(t('onRun'))}</b><small>${esc(t('runTo', d.run.units, d.run.label))} · ${esc(t('until', hm(d.run.ends)))}</small></div></div>` : `
        <div class="wagons">${wagons.map((x) => { const lock = r.rank < x.rank; return `<button class="wg ${S.wagon === x.id ? 'on' : ''} ${lock ? 'lk' : ''}" data-w="${x.id}" ${lock ? 'disabled' : ''}>${ic(lock ? 'lock' : 'wagon')}<b>${esc(nm(x))}</b><small>${esc(lock ? t('locked', x.rank) : t('cap', x.cap))}</small></button>`; }).join('')}</div>
        <div class="runs"><button class="rb" data-run="local" ${d.goods < d.minGoods ? 'disabled' : ''}>${ic('pin')}<b>${esc(t('local'))}</b><span>${esc(t('estimate', mm(units * d.value)))}</span></button>
        <button class="rb far" data-run="distant" ${d.goods < d.minGoods ? 'disabled' : ''}>${ic('flag')}<b>${esc(t('distant'))}</b><span>${esc(t('estimate', mm(units * d.value * d.bonus)))}<em>${esc(t('bonus', Math.round((d.bonus - 1) * 100)))}</em></span></button></div>
        ${d.goods < d.minGoods ? `<p class="note">${esc(t('minG', d.minGoods))}</p>` : ''}`}
      ${d.log && d.log.length ? `<h3 style="margin-top:.4rem">${ic('list')}${esc(t('ledger'))}</h3><div class="ledger">${d.log.slice(0, 6).map((l) => `<div><span class="tag">${esc(l.action)}</span><small>${esc(l.info)}</small><em>${esc(dtt(l.at))}</em></div>`).join('')}</div>` : ''}</div></div>`;
  $('#root').innerHTML = `<div class="panel biz">${head('paw', d.post ? d.post.label : t('licT'), t('bizSub'))}<div class="body">${body}</div></div>`;
  bindHead(); bindSteps((k) => { if (k === 'sup') $('#stot').textContent = t('total', mm((S.q.sup || 1) * d.supplyPrice)); });
  $$('[data-give]').forEach((b) => { b.onclick = async () => { const k = 'i' + b.dataset.give; const r2 = await call('tr:items', b.dataset.give, S.q[k] || 1); if (r2) { S.q[k] = 1; S.d = r2; render(); } }; });
  const bs = $('#bs'); if (bs) bs.onclick = async () => { const r2 = await call('tr:supplies', S.q.sup || 1); if (r2) { S.q.sup = null; S.d = r2; render(); } };
  $$('[data-w]').forEach((b) => { b.onclick = () => { S.wagon = b.dataset.w; render(); }; });
  $$('[data-run]').forEach((b) => { b.onclick = () => post('run', { kind: b.dataset.run, wagon: S.wagon }); });
}

/* ------------------------------------------------------------------ central */
const dist2 = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);
function centralView() {
  const d = S.d; let body = '';
  const upd = (r) => { if (r) { S.d = r; toast(t('saved')); render(); } };
  const coord = (x, y, z, h) => (x != null ? `${Number(x).toFixed(1)}, ${Number(y).toFixed(1)}, ${Number(z).toFixed(1)}${h != null ? ` · ${Math.round(h)}°` : ''}` : t('here'));
  if (S.ctab === 'p') {
    const p = S.p || { label: '', model: d.models[0], blip: true };
    body = `<div class="cols2"><div class="col"><div class="card formc"><h3>${ic('paw')}${esc(p.id ? p.label : t('newP'))}</h3>
      <label class="f">${esc(t('label'))}<input class="inp" id="pL" maxlength="60" value="${esc(p.label)}"></label>
      <label class="f">${esc(t('model'))}<select class="inp" id="pM">${d.models.map((m) => `<option ${m === p.model ? 'selected' : ''}>${esc(m)}</option>`).join('')}</select></label>
      <label class="toggle ${p.blip !== false ? 'on' : ''}" id="pB"><span></span>${esc(t('blip'))}</label><p class="note">${esc(t('hereTip'))}</p>
      <div class="spot"><span>${ic('user')}</span><div><b>${esc(t('npc'))}</b><code>${esc(coord(p.x, p.y, p.z, p.h))}</code></div><button class="btn g sm" id="pH">${ic('pin')}${esc(t('here'))}</button></div>
      <div class="spot"><span>${ic('wagon')}</span><div><b>${esc(t('wagonSpot'))}</b><code>${esc(coord(p.wx, p.wy, p.wz, p.wh))}</code></div><button class="btn g sm" id="pW">${ic('pin')}${esc(t('here'))}</button></div>
      <div class="row">${p.id ? `<button class="btn o sm" id="pNew">${ic('plus')}${esc(t('newP'))}</button>` : ''}</div>
      <button class="btn w" id="pS" ${p.x != null ? '' : 'disabled'}>${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.posts.map((x) => `<div class="li ${S.p && S.p.id === x.id ? 'on' : ''}" data-p="${x.id}"><span class="av">${ic('paw')}</span><div class="nm"><b>${esc(x.label)}</b><small>${esc(x.model)} · ${esc(coord(x.x, x.y, x.z))}</small></div>
        <button class="btn g sm" data-ptp="${x.id}">${ic('tp')}</button><button class="btn g sm" data-pdel="${x.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else if (S.ctab === 'd') {
    const p = S.pt || { label: '', on: true };
    const near = (pt) => { let best = null; d.posts.forEach((po) => { const k = dist2(pt, po); if (!best || k < best.k) best = { k, po }; }); return best; };
    const kind = (k) => (k <= d.localMax ? ['l', t('kLocal')] : k >= d.distantMin ? ['d', t('kDist')] : ['m', t('kMid')]);
    body = `<div class="cols2"><div class="col"><div class="card formc"><h3>${ic('flag')}${esc(p.id ? p.label : t('newD'))}</h3>
      <label class="f">${esc(t('label'))}<input class="inp" id="dL" maxlength="60" value="${esc(p.label)}"></label>
      <label class="toggle ${p.on !== false ? 'on' : ''}" id="dO"><span></span>${esc(t('on'))}</label>
      <div class="spot"><span>${ic('flag')}</span><div><b>${esc(t('label'))}</b><code>${esc(coord(p.x, p.y, p.z))}</code></div><button class="btn g sm" id="dH">${ic('pin')}${esc(t('here'))}</button></div>
      <div class="row">${p.id ? `<button class="btn o sm" id="dNew">${ic('plus')}${esc(t('newD'))}</button>` : ''}</div>
      <button class="btn w" id="dS" ${p.x != null ? '' : 'disabled'}>${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.points.map((x) => { const n = near(x); const k = n ? kind(n.k) : null;
        return `<div class="li ${S.pt && S.pt.id === x.id ? 'on' : ''} ${x.on ? '' : 'muted'}" data-d="${x.id}"><span class="av">${ic('flag')}</span><div class="nm"><b>${esc(x.label)}</b><small>${n ? esc(t('nearest', n.po.label, `${Math.round(n.k)} m`)) : esc(coord(x.x, x.y, x.z))}</small></div>
        ${k ? `<span class="tag k${k[0]}">${esc(k[1])}</span>` : ''}<button class="btn g sm" data-dtp="${x.id}">${ic('tp')}</button><button class="btn g sm" data-ddel="${x.id}">${ic('trash')}</button></div>`; }).join('')}</div></div>`;
  } else if (S.ctab === 'c') {
    body = `<div class="card"><h3>${ic('road')}${esc(t('active'))}</h3>${d.active.length ? `<div class="actv">${d.active.map((a) => `<div>${ic('wagon')}<b>${esc(a.who)}</b><small>${esc(t('runTo', a.units, a.label))} · ${esc(a.kind === 'distant' ? t('kDist') : t('kLocal'))} · ${esc(t('until', hm(a.ends)))}</small></div>`).join('')}</div>` : `<p class="note">${esc(t('noRun'))}</p>`}</div>
      <table class="t"><thead><tr><th>#</th><th>${esc(t('player'))}</th><th>${esc(t('lic'))}</th><th>${esc(t('rankL'))}</th><th>${esc(t('stock'))}</th><th>${esc(t('runs'))}</th><th>${esc(t('sold'))}</th><th>${esc(t('earned'))}</th><th>${esc(t('last'))}</th><th></th></tr></thead><tbody>
      ${d.players.map((p, i) => `<tr><td><b>${i + 1}</b></td><td><b>${esc(p.name)}</b></td><td><span class="tag ${p.license ? 'w' : 'o'}">${esc(p.license ? t('yes') : t('no'))}</span></td><td><b>${p.rank}</b> <small class="muted">${p.xp}</small></td>
        <td>${p.materials} / ${p.supplies} / ${p.goods}</td><td>${p.runs}</td><td>${p.sold}</td><td>${esc(mm(p.earned))}</td><td>${esc(dtt(p.last))}</td>
        <td><div class="row"><button class="btn g sm" data-pl="${esc(p.cid)}" data-what="license">${ic('badge')}</button><button class="btn g sm" data-pl="${esc(p.cid)}" data-what="fill">${ic('fill')}</button><button class="btn g sm" data-pl="${esc(p.cid)}" data-what="goods">${ic('box')}</button><button class="btn g sm" data-plr="${esc(p.cid)}">${ic('reset')}</button></div></td></tr>`).join('')}</tbody></table>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>
      ${d.log.map((l) => `<tr><td>${esc(dtt(l.at))}</td><td>${esc(l.who)}</td><td><span class="tag">${esc(l.action)}</span></td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table>`;
  }
  $('#root').innerHTML = `<div class="panel admin">${head('paw', t('cTitle'), t('cSub'))}
    <div class="tabs">${[['p', 'paw', t('tP'), d.posts.length], ['d', 'flag', t('tD'), d.points.length], ['c', 'user', t('tC'), d.players.length], ['l', 'list', t('tL')]]
      .map(([id, i, l, n]) => `<button class="tab ${S.ctab === id ? 'on' : ''}" data-ct="${id}">${ic(i)}${esc(l)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div><div class="body">${body}</div></div>`;
  bindHead();
  $$('[data-ct]').forEach((b) => { b.onclick = () => { S.ctab = b.dataset.ct; render(); }; });
  // postos
  const pcol = () => Object.assign({}, S.p || {}, { label: $('#pL').value, model: $('#pM').value, blip: $('#pB').classList.contains('on') });
  const pB = $('#pB'); if (pB) pB.onclick = () => pB.classList.toggle('on');
  const pH = $('#pH'); if (pH) pH.onclick = async () => { const p = await call('tr:pos'); if (p) { S.p = Object.assign(pcol(), p); render(); } };
  const pW = $('#pW'); if (pW) pW.onclick = async () => { const p = await call('tr:pos'); if (p) { S.p = Object.assign(pcol(), { wx: p.x, wy: p.y, wz: p.z, wh: p.h }); render(); } };
  const pNew = $('#pNew'); if (pNew) pNew.onclick = () => { S.p = null; render(); };
  const pS = $('#pS'); if (pS) pS.onclick = async () => { const r = await call('tr:postSave', pcol()); if (r) { S.p = null; upd(r); } };
  $$('[data-p]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.p = Object.assign({}, d.posts.find((x) => x.id === Number(el.dataset.p))); render(); }; });
  $$('[data-pdel]').forEach((b) => twoClick(b, async () => upd(await call('tr:postDel', Number(b.dataset.pdel)))));
  $$('[data-ptp]').forEach((b) => { b.onclick = () => post('tp', d.posts.find((x) => x.id === Number(b.dataset.ptp))); });
  // pontos
  const dcol = () => Object.assign({}, S.pt || {}, { label: $('#dL').value, on: $('#dO').classList.contains('on') });
  const dO = $('#dO'); if (dO) dO.onclick = () => dO.classList.toggle('on');
  const dH = $('#dH'); if (dH) dH.onclick = async () => { const p = await call('tr:pos'); if (p) { S.pt = Object.assign(dcol(), { x: p.x, y: p.y, z: p.z }); render(); } };
  const dNew = $('#dNew'); if (dNew) dNew.onclick = () => { S.pt = null; render(); };
  const dS = $('#dS'); if (dS) dS.onclick = async () => { const r = await call('tr:pointSave', dcol()); if (r) { S.pt = null; upd(r); } };
  $$('[data-d]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.pt = Object.assign({}, d.points.find((x) => x.id === Number(el.dataset.d))); render(); }; });
  $$('[data-ddel]').forEach((b) => twoClick(b, async () => upd(await call('tr:pointDel', Number(b.dataset.ddel)))));
  $$('[data-dtp]').forEach((b) => { b.onclick = () => post('tp', d.points.find((x) => x.id === Number(b.dataset.dtp))); });
  // comerciantes
  $$('[data-pl]').forEach((b) => { b.onclick = async () => upd(await call('tr:playerSet', b.dataset.pl, b.dataset.what)); });
  $$('[data-plr]').forEach((b) => twoClick(b, async () => upd(await call('tr:playerSet', b.dataset.plr, 'reset'))));
}

function render() {
  document.body.classList.toggle('hid', !S.kind);
  if (S.kind === 'biz') bizView(); else if (S.kind === 'central') centralView();
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') { S.kind = m.kind; S.d = m.data; S.lang = m.lang || 'pt'; S.ctab = 'p'; S.p = null; S.pt = null; S.q = {}; render(); }
  else if (m.action === 'close') { S.kind = null; $('#root').innerHTML = ''; render(); }
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.kind) post('close'); });
