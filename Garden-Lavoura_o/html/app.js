'use strict';
/* Garden Crops · campo (fileiras, sementes, aluguel), armazém agrícola e central */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Lavoura';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const IMG = '../inventory_images/';
const IC = {
  x: '<path d="M18 6 6 18M6 6l12 12"/>', sprout: '<path d="M12 21V11"/><path d="M12 11C12 7 9 5 5 5c0 4 3 6 7 6z"/><path d="M12 13c0-3 2.5-5 6-5 0 3-2.5 5-6 5z"/>', barn: '<path d="M3 21V10l9-6 9 6v11z"/><path d="M9 21v-6h6v6M9 12h6"/>',
  coin: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7v10"/>', bag: '<path d="M6 8h12l-1 13H7z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>', key: '<circle cx="8" cy="15" r="4"/><path d="m11 12 9-9M17 6l3 3M14 9l2 2"/>',
  pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>', save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7M8 20v-6h8v6"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>',
  plus: '<path d="M12 5v14M5 12h14"/>', minus: '<path d="M5 12h14"/>', tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>', star: '<path d="m12 3 2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.5 2.9 1-6.1L3.2 9.5l6.1-.9z"/>',
  reset: '<path d="M4 4v6h6"/><path d="M20 12a8 8 0 1 0-2.3 5.7"/>', sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/>', user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
  chart: '<path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/>', drop: '<path d="M12 3s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11z"/>',
};
const PLANT = '<svg viewBox="0 0 24 30"><path d="M12 29V12"/><path d="M12 16c0-5-4-8-9-8 0 5 4 8 9 8z"/><path d="M12 13c0-4 3-7 8-7 0 4-3 7-8 7z"/></svg>';
const SEED = '<svg viewBox="0 0 24 30"><path d="M12 29v-6"/><path d="M12 25c0-2-2-3-4-3 0 2 2 3 4 3zM12 24c0-2 2-3 4-3 0 2-2 3-4 3z"/></svg>';
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.sprout}</svg>`;
const L = {
  pt: { fieldSub: 'Fileiras, sementes e aluguel', row: 'Fileira %d', public: 'Campo público', job: 'Campo de emprego', rent: 'Campo para alugar', yours: 'Alugado por você até %s', rentedBy: 'Alugado por %s até %s', free: 'Livre para alugar · %s por dia',
    rentFor: 'Alugar %d dia(s) · %s', noAccess: 'Você não pode trabalhar neste campo.', pickSeed: 'Fileira %d está lavrada. Escolha o que plantar:', need: 'precisa de %d', have: 'você tem %d', growIn: 'madura em ~%d min',
    wild: 'Mato', tilled: 'Lavrada', planted: 'Crescendo', ripe: 'Madura', rotten: 'Estragada', harvested: 'Colhida', water: 'água %d%%', fert: 'adubada', weeds: 'mato', by: 'por %s',
    hoe: 'Enxada', bucketW: 'Água', bucket: 'Balde', fertL: 'Adubo', tip: 'Trabalhe pela fileira: ALT perto dela mostra o que fazer agora.',
    storeSub: 'Sementes, ferramentas e o preço do dia', tShop: 'Comprar', tSell: 'Vender colheita', cash: 'Seu dinheiro', buy: 'Comprar', sell: 'Vender', each: 'cada', today: 'hoje', up: 'acima do normal', down: 'abaixo do normal', noHave: 'Nada para vender.',
    cTitle: 'Lavoura · Central', cSub: 'Lavouras, armazéns, preço do dia, ranking e registro', tF: 'Lavouras', tS: 'Armazéns', tP: 'Preços', tR: 'Ranking', tL: 'Registro',
    newF: 'Nova lavoura', name: 'Nome', rows: 'Fileiras', cols: 'Plantas por fileira', gap: 'Espaço (m)', mode: 'Quem trabalha', mPublic: 'Todos', mJob: 'Só jobs', mRent: 'Aluguel', jobs: 'Jobs (vírgula)', rentL: 'Aluguel por dia', blip: 'Mostrar no mapa',
    here: 'Usar minha posição', hereTip: 'Fique no canto da primeira fileira, olhando para onde as plantas vão crescer.', save: 'Salvar', sure: 'Clique de novo', resetF: 'Zerar fileiras', ripen: 'Amadurecer (teste)', evict: 'Encerrar aluguel', renter: 'Inquilino',
    newS: 'Novo armazém', label: 'Nome', model: 'Vendedor', crop: 'Cultura', growL: 'Tempo', yieldL: 'Rende', base: 'Base', todayL: 'Hoje', min: '%d min', perPlant: '%d por planta',
    player: 'Jogador', rowsL: 'Fileiras colhidas', items: 'Itens', earned: 'Vendeu', last: 'Última', when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe', saved: 'Salvo.', none: '—' },
  en: { fieldSub: 'Rows, seeds and rent', row: 'Row %d', public: 'Public field', job: 'Job field', rent: 'Field for rent', yours: 'Rented by you until %s', rentedBy: 'Rented by %s until %s', free: 'Free to rent · %s per day',
    rentFor: 'Rent %d day(s) · %s', noAccess: 'You can\'t work this field.', pickSeed: 'Row %d is hoed. Pick what to plant:', need: 'needs %d', have: 'you have %d', growIn: 'ripe in ~%d min',
    wild: 'Overgrown', tilled: 'Hoed', planted: 'Growing', ripe: 'Ripe', rotten: 'Rotten', harvested: 'Harvested', water: 'water %d%%', fert: 'fertilized', weeds: 'weeds', by: 'by %s',
    hoe: 'Hoe', bucketW: 'Water', bucket: 'Bucket', fertL: 'Fertilizer', tip: 'Work row by row: ALT next to a row shows what to do now.',
    storeSub: 'Seeds, tools and today\'s prices', tShop: 'Buy', tSell: 'Sell harvest', cash: 'Your cash', buy: 'Buy', sell: 'Sell', each: 'each', today: 'today', up: 'above normal', down: 'below normal', noHave: 'Nothing to sell.',
    cTitle: 'Crops · Central', cSub: 'Fields, stores, daily prices, ranking and log', tF: 'Fields', tS: 'Stores', tP: 'Prices', tR: 'Ranking', tL: 'Log',
    newF: 'New field', name: 'Name', rows: 'Rows', cols: 'Plants per row', gap: 'Spacing (m)', mode: 'Who works it', mPublic: 'Everyone', mJob: 'Jobs only', mRent: 'Rent', jobs: 'Jobs (comma)', rentL: 'Rent per day', blip: 'Show on map',
    here: 'Use my position', hereTip: 'Stand at the corner of the first row, facing where the plants will grow.', save: 'Save', sure: 'Click again', resetF: 'Reset rows', ripen: 'Ripen (test)', evict: 'End rent', renter: 'Tenant',
    newS: 'New store', label: 'Name', model: 'Seller', crop: 'Crop', growL: 'Time', yieldL: 'Yield', base: 'Base', todayL: 'Today', min: '%d min', perPlant: '%d per plant',
    player: 'Player', rowsL: 'Rows harvested', items: 'Items', earned: 'Sold', last: 'Last', when: 'When', who: 'Who', action: 'Action', info: 'Detail', saved: 'Saved.', none: '—' },
};
const S = { lang: 'pt', kind: null, d: null, tab: 'shop', ctab: 'f', f: null, st: null, q: {} };
const t = (k, ...a) => { let s = (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };
const dtt = (ts) => ts ? new Date(ts * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }) : '—';
const mm = (v) => `${(S.d && S.d.money) || '$'}${Number(v || 0).toFixed(2)}`;
const nm = (o) => (S.lang === 'en' ? o.en : o.pt);
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', (e) => { e.stopPropagation(); if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
const head = (icon, title, sub) => `<div class="head"><div class="sticker">${ic(icon)}</div><div class="tt"><h1>${esc(title)}</h1>${sub ? `<p>${esc(sub)}</p>` : ''}</div>
  <button class="hb" id="lg">${S.lang === 'pt' ? 'EN' : 'PT'}</button><button class="hb" id="cl">${ic('x')}</button></div>`;
function bindHead() { const c = $('#cl'); if (c) c.onclick = () => post('close'); const l = $('#lg'); if (l) l.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); }; }
const img = (it) => `<img src="${IMG}${esc(it)}.png" onerror="this.style.visibility='hidden'">`;
const stepper = (k, max) => `<div class="step"><button data-q="${esc(k)}" data-dq="-1">${ic('minus')}</button><b id="q-${esc(k)}">${Math.min(S.q[k] || 1, Math.max(1, max))}</b><button data-q="${esc(k)}" data-dq="1" data-max="${max}">${ic('plus')}</button></div>`;
function bindSteps() { $$('[data-dq]').forEach((b) => { b.onclick = () => { const k = b.dataset.q; const mx = Number($(`[data-q="${k}"][data-max]`).dataset.max) || 1; S.q[k] = Math.max(1, Math.min(mx, (S.q[k] || 1) + Number(b.dataset.dq))); $(`#q-${k}`).textContent = S.q[k]; }; }); }

/* ------------------------------------------------------------------ campo */
function soil(rd, cols) {
  const plant = rd.state === 'planted' ? (rd.pct < 35 ? SEED : PLANT) : (rd.state === 'ripe' || rd.state === 'rotten') ? PLANT : '';
  const sc = rd.state === 'planted' ? `style="transform:scaleY(${(0.45 + rd.pct / 180).toFixed(2)})"` : '';
  return `<div class="soil ${esc(rd.state)}">${rd.state === 'planted' ? `<span class="wet" style="width:${rd.water}%"></span>` : ''}${rd.weeds ? '<span class="weeds"></span>' : ''}
    ${Array.from({ length: Math.min(cols, 14) }, () => `<i>${plant.replace('<svg', `<svg ${sc}`)}</i>`).join('')}</div>`;
}
function fieldView() {
  const d = S.d; const cropOf = (id) => d.crops.find((c) => c.id === id);
  let own = d.mode === 'public' ? t('public') : d.mode === 'job' ? t('job') : t('rent');
  let ownSub = '';
  if (d.mode === 'rent') ownSub = d.mine ? t('yours', dtt(d.until)) : (d.renter && d.until > Date.now() / 1000 ? t('rentedBy', d.renter_name, dtt(d.until)) : t('free', mm(d.rent)));
  const focus = d.focus && d.rowsData[d.focus - 1];
  let body = `<div class="ftop"><div class="own"><span class="av">${ic(d.mode === 'rent' ? 'key' : 'barn')}</span><div><b>${esc(own)}</b><small>${esc(ownSub || t('tip'))}</small></div></div>
    <div class="tools">${[['lv_hoe', 'hoe', d.tools.hoe], ['lv_water', 'bucketW', d.tools.water], ['lv_bucket', 'bucket', d.tools.bucket], ['lv_fertilizer', 'fertL', d.tools.fert]].map(([it, l, n]) => `<div class="tl ${n ? '' : 'no'}">${img(it)}<b>${n}</b><small class="muted" style="font-size:.55rem">${esc(t(l))}</small></div>`).join('')}</div></div>`;
  if (d.mode === 'rent' && !d.can) {
    const busy = d.renter && !d.mine && d.until > Date.now() / 1000;
    body += busy ? '' : `<div class="rent">${(d.days || [1]).map((n) => `<button class="btn w sm" data-rent="${n}">${ic('key')}${esc(t('rentFor', n, mm(n * d.rent)))}</button>`).join('')}</div>`;
  }
  if (!d.can) body += `<p class="note">${esc(t('noAccess'))}</p>`;
  if (d.can && focus && focus.state === 'tilled') {
    body += `<div class="card"><h3>${ic('sprout')}${esc(t('pickSeed', d.focus))}</h3><div class="seeds">${d.crops.map((c) => `<button class="sd" data-sow="${c.id}" ${c.have >= d.cols ? '' : 'disabled'}>${img(c.seed)}<b>${esc(nm(c))}</b>
      <small>${esc(t('need', d.cols))} · ${esc(t('have', c.have))} · ${esc(t('growIn', c.grow))}</small></button>`).join('')}</div></div>`;
  }
  body += `<div class="plot">${d.rowsData.map((rd) => { const c = cropOf(rd.crop);
    return `<div class="rw ${d.focus === rd.row ? 'focus' : ''}"><div class="n">${esc(t('row', rd.row))}<small>${esc(c ? nm(c) : '')}</small></div>${soil(rd, d.cols)}
      <div class="st"><b>${esc(t(rd.state))}${rd.state === 'planted' ? ` · ${rd.pct}%` : ''}</b>${rd.state === 'planted' ? `<div class="bar"><i style="width:${rd.pct}%"></i></div><div class="bar w"><i style="width:${rd.water}%"></i></div>` : ''}
      <div class="chips">${rd.state === 'planted' ? `<span class="chip b">${esc(t('water', rd.water))}</span>` : ''}${rd.fert ? `<span class="chip g">${esc(t('fert'))}</span>` : ''}${rd.weeds ? `<span class="chip r">${esc(t('weeds'))}</span>` : ''}${rd.state === 'ripe' ? `<span class="chip y">${esc(t('ripe'))}</span>` : ''}</div>
      ${rd.who && (rd.state === 'planted' || rd.state === 'ripe') ? `<small>${esc(t('by', rd.who))}</small>` : ''}</div></div>`; }).join('')}</div>`;
  $('#root').innerHTML = `<div class="panel field">${head('sprout', d.name, t('fieldSub'))}<div class="body">${body}</div></div>`;
  bindHead();
  $$('[data-sow]').forEach((b) => { b.onclick = () => post('sow', { field: d.id, row: d.focus, crop: b.dataset.sow }); });
  $$('[data-rent]').forEach((b) => twoClick(b, async () => { const r = await call('lv:rent', d.id, Number(b.dataset.rent)); if (r) { const x = await call('lv:fieldInfo', d.id); if (x) { x.focus = d.focus; S.d = x; render(); } } }));
}

/* ------------------------------------------------------------------ armazém */
function storeView() {
  const d = S.d; let body = '';
  if (S.tab === 'shop') {
    body = `<div class="shop">${d.shop.map((s) => `<div class="it">${img(s.item)}<div class="nm"><b>${esc(s.label)}</b><small>${esc(t('have', s.have))}</small></div>
      <div class="act"><span class="pr">${esc(mm(s.price))}</span><div class="row">${stepper('b' + s.item, 50)}<button class="btn w sm" data-buy="${esc(s.item)}">${ic('bag')}</button></div></div></div>`).join('')}</div>`;
  } else {
    body = `<div class="shop">${d.buy.map((s) => { const diff = s.price - s.base;
      return `<div class="it ${s.have ? '' : 'muted'}">${img(s.item)}<div class="nm"><b>${esc(s.label)}</b><small>${esc(t('have', s.have))}</small></div>
      <div class="act"><span class="pr">${esc(mm(s.price))}<em class="${diff < 0 ? 'dn' : 'up'}">${Math.abs(diff) > 0.009 ? esc(t(diff < 0 ? 'down' : 'up')) : esc(t('today'))}</em></span>
        <div class="row">${stepper('s' + s.item, Math.max(1, s.have))}<button class="btn w sm" data-sell="${esc(s.item)}" ${s.have ? '' : 'disabled'}>${ic('coin')}</button></div></div></div>`; }).join('')}</div>`;
  }
  $('#root').innerHTML = `<div class="panel store">${head('barn', d.label, t('storeSub'))}<div class="row sp"><div class="tabs">${[['shop', 'bag', t('tShop')], ['sell', 'coin', t('tSell')]].map(([id, i, l]) => `<button class="tab ${S.tab === id ? 'on' : ''}" data-tab="${id}">${ic(i)}${esc(l)}</button>`).join('')}</div>
    <span class="cash">${ic('coin')}${esc(mm(d.cash))}</span></div><div class="body">${body}</div></div>`;
  bindHead(); bindSteps();
  $$('[data-tab]').forEach((b) => { b.onclick = () => { S.tab = b.dataset.tab; render(); }; });
  $$('[data-buy]').forEach((b) => { b.onclick = async () => { const k = 'b' + b.dataset.buy; const r = await call('lv:buy', b.dataset.buy, S.q[k] || 1); if (r) { S.q[k] = 1; S.d = r; render(); } }; });
  $$('[data-sell]').forEach((b) => { b.onclick = async () => { const k = 's' + b.dataset.sell; const r = await call('lv:sell', b.dataset.sell, S.q[k] || 1); if (r) { S.q[k] = 1; S.d = r; render(); } }; });
}

/* ------------------------------------------------------------------ central */
const mini = (f) => `<div class="mini" style="--c:${Math.min(f.cols, 12)}">${f.rowsData.map((rd) => Array.from({ length: Math.min(f.cols, 12) }, () => `<i class="${esc(rd.state)}"></i>`).join('')).join('')}</div>`;
function centralView() {
  const d = S.d; let body = '';
  const upd = (r) => { if (r) { S.d = r; toast(t('saved')); render(); } };
  if (S.ctab === 'f') {
    const f = S.f || { name: '', rows: 4, cols: 6, gap: 1.6, mode: 'public', jobs: 'farmer', rent: 5, blip: true };
    body = `<div class="cols2"><div class="col"><div class="card formc"><h3>${ic('sprout')}${esc(f.id ? f.name : t('newF'))}</h3>
      <label class="f">${esc(t('name'))}<input class="inp" id="fN" maxlength="60" value="${esc(f.name)}"></label>
      <div class="g3"><label class="f">${esc(t('rows'))}<input class="inp" id="fR" type="number" min="1" max="20" value="${f.rows}"></label><label class="f">${esc(t('cols'))}<input class="inp" id="fC" type="number" min="1" max="16" value="${f.cols}"></label>
        <label class="f">${esc(t('gap'))}<input class="inp" id="fG" type="number" min="0.8" max="4" step="0.1" value="${f.gap}"></label></div>
      <div class="g3"><label class="f">${esc(t('mode'))}<select class="inp" id="fM">${[['public', 'mPublic'], ['job', 'mJob'], ['rent', 'mRent']].map(([v, l]) => `<option value="${v}" ${f.mode === v ? 'selected' : ''}>${esc(t(l))}</option>`).join('')}</select></label>
        <label class="f">${esc(t('jobs'))}<input class="inp" id="fJ" maxlength="200" value="${esc(f.jobs || '')}"></label><label class="f">${esc(t('rentL'))}<input class="inp" id="fP" type="number" min="0" step="0.5" value="${f.rent}"></label></div>
      <label class="toggle ${f.blip !== false ? 'on' : ''}" id="fB"><span></span>${esc(t('blip'))}</label>
      <p class="note">${esc(t('hereTip'))}</p><div class="pt">${ic('pin')}<code>${f.x != null ? `${Number(f.x).toFixed(1)}, ${Number(f.y).toFixed(1)}, ${Number(f.z).toFixed(1)} · ${Math.round(f.h || 0)}°` : esc(t('here'))}</code></div>
      <div class="row"><button class="btn g sm" id="fH">${ic('pin')}${esc(t('here'))}</button>${f.id ? `<button class="btn o sm" id="fNew">${ic('plus')}${esc(t('newF'))}</button>` : ''}</div>
      ${f.id ? `<div class="row"><button class="btn g sm" id="fRs">${ic('reset')}${esc(t('resetF'))}</button><button class="btn g sm" id="fRp">${ic('sun')}${esc(t('ripen'))}</button>${f.renter ? `<button class="btn g sm" id="fEv">${ic('key')}${esc(t('evict'))}</button>` : ''}</div>` : ''}
      <button class="btn w" id="fS" ${f.x != null ? '' : 'disabled'}>${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.fields.map((x) => `<div class="li ${S.f && S.f.id === x.id ? 'on' : ''}" data-f="${x.id}">${mini(x)}<div class="nm"><b>${esc(x.name)}</b><small>${x.rows}×${x.cols} · ${esc(t(x.mode === 'public' ? 'mPublic' : x.mode === 'job' ? 'mJob' : 'mRent'))}${x.renter_name ? ` · ${esc(t('renter'))}: ${esc(x.renter_name)}` : ''}</small></div>
        <button class="btn g sm" data-ftp="${x.id}">${ic('tp')}</button><button class="btn g sm" data-fdel="${x.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else if (S.ctab === 's') {
    const s = S.st || { label: '', model: d.models[0], blip: true };
    body = `<div class="cols2"><div class="col"><div class="card formc"><h3>${ic('barn')}${esc(s.id ? s.label : t('newS'))}</h3>
      <label class="f">${esc(t('label'))}<input class="inp" id="sL" maxlength="60" value="${esc(s.label)}"></label>
      <label class="f">${esc(t('model'))}<select class="inp" id="sM">${d.models.map((m) => `<option ${m === s.model ? 'selected' : ''}>${esc(m)}</option>`).join('')}</select></label>
      <label class="toggle ${s.blip !== false ? 'on' : ''}" id="sB"><span></span>${esc(t('blip'))}</label>
      <div class="pt">${ic('pin')}<code>${s.x != null ? `${Number(s.x).toFixed(1)}, ${Number(s.y).toFixed(1)}, ${Number(s.z).toFixed(1)}` : esc(t('here'))}</code></div>
      <div class="row"><button class="btn g sm" id="sH">${ic('pin')}${esc(t('here'))}</button>${s.id ? `<button class="btn o sm" id="sNew">${ic('plus')}${esc(t('newS'))}</button>` : ''}</div>
      <button class="btn w" id="sS">${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.stores.map((x) => `<div class="li ${S.st && S.st.id === x.id ? 'on' : ''}" data-s="${x.id}"><span class="av">${ic('barn')}</span><div class="nm"><b>${esc(x.label)}</b><small>${esc(x.model)}</small></div>
        <button class="btn g sm" data-stp="${x.id}">${ic('tp')}</button><button class="btn g sm" data-sdel="${x.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else if (S.ctab === 'p') {
    body = `<table class="t"><thead><tr><th>${esc(t('crop'))}</th><th>${esc(t('growL'))}</th><th>${esc(t('yieldL'))}</th><th>${esc(t('base'))}</th><th>${esc(t('todayL'))}</th></tr></thead><tbody>
      ${d.prices.map((p) => `<tr><td><span class="ti">${img(p.item)}</span><b>${esc(nm(p))}</b></td><td>${esc(t('min', p.grow))}</td><td>${esc(t('perPlant', p.yield))}</td><td>${esc(mm(p.base))}</td>
        <td><b style="color:${p.today >= p.base ? 'var(--leaf)' : '#ff9a7a'}">${esc(mm(p.today))}</b></td></tr>`).join('')}</tbody></table>`;
  } else if (S.ctab === 'r') {
    body = `<table class="t"><thead><tr><th>#</th><th>${esc(t('player'))}</th><th>${esc(t('rowsL'))}</th><th>${esc(t('items'))}</th><th>${esc(t('earned'))}</th><th>${esc(t('last'))}</th></tr></thead><tbody>
      ${d.stats.map((r, i) => `<tr><td><b>${i + 1}</b></td><td><b>${esc(r.name)}</b></td><td>${r.rows}</td><td>${r.items}</td><td>${esc(mm(r.earned))}</td><td>${esc(dtt(r.last))}</td></tr>`).join('')}</tbody></table>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>
      ${d.log.map((l) => `<tr><td>${esc(dtt(l.at))}</td><td>${esc(l.who)}</td><td><span class="tag">${esc(l.action)}</span></td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table>`;
  }
  $('#root').innerHTML = `<div class="panel admin">${head('barn', t('cTitle'), t('cSub'))}
    <div class="tabs">${[['f', 'sprout', t('tF'), d.fields.length], ['s', 'barn', t('tS'), d.stores.length], ['p', 'chart', t('tP')], ['r', 'star', t('tR')], ['l', 'list', t('tL')]]
      .map(([id, i, l, n]) => `<button class="tab ${S.ctab === id ? 'on' : ''}" data-ct="${id}">${ic(i)}${esc(l)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div><div class="body">${body}</div></div>`;
  bindHead();
  $$('[data-ct]').forEach((b) => { b.onclick = () => { S.ctab = b.dataset.ct; render(); }; });
  const fcol = () => Object.assign({}, S.f || {}, { name: $('#fN').value, rows: Number($('#fR').value), cols: Number($('#fC').value), gap: Number($('#fG').value), mode: $('#fM').value, jobs: $('#fJ').value, rent: Number($('#fP').value), blip: $('#fB').classList.contains('on') });
  const fB = $('#fB'); if (fB) fB.onclick = () => fB.classList.toggle('on');
  const fH = $('#fH'); if (fH) fH.onclick = async () => { const p = await call('lv:pos'); if (p) { S.f = Object.assign(fcol(), p); render(); } };
  const fNew = $('#fNew'); if (fNew) fNew.onclick = () => { S.f = null; render(); };
  const fS = $('#fS'); if (fS) fS.onclick = async () => { const r = await call('lv:fieldSave', fcol()); if (r) { S.f = null; upd(r); } };
  const fRs = $('#fRs'); if (fRs) twoClick(fRs, async () => upd(await call('lv:fieldReset', S.f.id)));
  const fRp = $('#fRp'); if (fRp) fRp.onclick = async () => upd(await call('lv:ripen', S.f.id));
  const fEv = $('#fEv'); if (fEv) twoClick(fEv, async () => { const r = await call('lv:evict', S.f.id); if (r) { S.f = null; upd(r); } });
  $$('[data-f]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.f = Object.assign({}, d.fields.find((x) => x.id === Number(el.dataset.f))); render(); }; });
  $$('[data-fdel]').forEach((b) => twoClick(b, async () => upd(await call('lv:fieldDel', Number(b.dataset.fdel)))));
  $$('[data-ftp]').forEach((b) => { b.onclick = () => post('tp', d.fields.find((x) => x.id === Number(b.dataset.ftp))); });
  const scol = () => Object.assign({}, S.st || {}, { label: $('#sL').value, model: $('#sM').value, blip: $('#sB').classList.contains('on') });
  const sB = $('#sB'); if (sB) sB.onclick = () => sB.classList.toggle('on');
  const sH = $('#sH'); if (sH) sH.onclick = async () => { const p = await call('lv:pos'); if (p) { S.st = Object.assign(scol(), p); render(); } };
  const sNew = $('#sNew'); if (sNew) sNew.onclick = () => { S.st = null; render(); };
  const sS = $('#sS'); if (sS) sS.onclick = async () => { const r = await call('lv:storeSave', scol()); if (r) { S.st = null; upd(r); } };
  $$('[data-s]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.st = Object.assign({}, d.stores.find((x) => x.id === Number(el.dataset.s))); render(); }; });
  $$('[data-sdel]').forEach((b) => twoClick(b, async () => upd(await call('lv:storeDel', Number(b.dataset.sdel)))));
  $$('[data-stp]').forEach((b) => { b.onclick = () => post('tp', d.stores.find((x) => x.id === Number(b.dataset.stp))); });
}

function render() {
  document.body.classList.toggle('hid', !S.kind);
  if (S.kind === 'field') fieldView(); else if (S.kind === 'store') storeView(); else if (S.kind === 'central') centralView();
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') { S.kind = m.kind; S.d = m.data; S.lang = m.lang || 'pt'; S.tab = 'shop'; S.ctab = 'f'; S.f = null; S.st = null; S.q = {}; render(); }
  else if (m.action === 'close') { S.kind = null; $('#root').innerHTML = ''; render(); }
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.kind) post('close'); });
