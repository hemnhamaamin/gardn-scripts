'use strict';
/* Garden Tesouro · mapa do tesouro (pergaminho + bússola), bússola na tela, baú, loja de mapas e central */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Tesouro';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const IMG = '../inventory_images/';
const IC = {
  x: '<path d="M18 6 6 18M6 6l12 12"/>', map: '<path d="M9 4 3 6v14l6-2 6 2 6-2V4l-6 2z"/><path d="M9 4v14M15 6v14"/>', chest: '<path d="M3 10h18v10H3z"/><path d="M3 10a9 5 0 0 1 18 0"/><path d="M11 13h2v3h-2z"/>',
  shovel: '<path d="M14 4l6 6M17 7l-8 8"/><path d="M9 15l-4 4 1 1 4-4"/><path d="M10 14c-2-2-5-1-6 1s1 4 3 4 3-2 3-5z"/>', compass: '<circle cx="12" cy="12" r="9"/><path d="m15.5 8.5-2 5-5 2 2-5z"/>',
  trophy: '<path d="M8 4h8v5a4 4 0 0 1-8 0z"/><path d="M12 13v4M8 21h8M5 5H3v2a3 3 0 0 0 3 3M19 5h2v2a3 3 0 0 1-3 3"/>', pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>',
  list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>', tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>', save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7M8 20v-6h8v6"/>',
  plus: '<path d="M12 5v14M5 12h14"/>', reset: '<path d="M4 4v6h6"/><path d="M20 12a8 8 0 1 0-2.3 5.7"/>', user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>', coin: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7v10"/>',
  gift: '<path d="M4 12h16v9H4zM3 8h18v4H3zM12 8v13"/>', hand: '<path d="M8 13V5a2 2 0 0 1 4 0v6M12 11V4a2 2 0 0 1 4 0v8M16 12V8a2 2 0 0 1 4 0v6a7 7 0 0 1-7 7h-1a7 7 0 0 1-6-4l-2-4a2 2 0 0 1 3-2l1 2"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.map}</svg>`;
const L = {
  pt: { mapT: 'Mapa do tesouro', follow: 'Guardar e seguir', band: { hot: 'Quente · cave por aqui', warm: 'Morno', cold: 'Frio', freezing: 'Gelado', far: 'Muito longe' }, region: 'Região', since: 'Aberto em %s',
    chestT: 'Baú do tesouro', takeAll: 'Pegar tudo', empty: 'O baú estava vazio... só terra.', shopT: 'Mapas e pás', shopSub: 'Cada mapa leva a um tesouro diferente', avail: '%d tesouros à espera', none: 'Nenhum disponível agora', buy: 'Comprar', have: 'você tem %d', cash: 'Seu dinheiro',
    cTitle: 'Tesouros · Central', cSub: 'Tesouros, caçadas, ranking, vendedores e registro', tT: 'Tesouros', tH: 'Caçadas', tR: 'Ranking', tP: 'Vendedores', tL: 'Registro', newT: 'Novo tesouro', name: 'Nome', tier: 'Nível', model: 'Baú',
    area: 'Região (aparece no mapa)', clue: 'Enigma (PT)', clueEn: 'Enigma (EN)', spots: 'Pontos possíveis (sorteia um a cada volta)', addSpot: 'Adicionar minha posição', loot: 'Saque (item:qtd:chance%, vírgula)', mmin: 'Dinheiro mín.', mmax: 'Dinheiro máx.',
    respawn: 'Volta em (min)', enabled: 'Ativo', save: 'Salvar', sure: 'Clique de novo', found: '%d achados', ready: 'Pronto', cool: 'volta em %s', reset: 'Liberar já', hunts: 'Seguindo mapa agora', noHunts: 'Ninguém está caçando agora.',
    give: 'Dar mapa', pid: 'ID do jogador', cancel: 'Cancelar', who: 'Quem', when: 'Quando', action: 'Ação', info: 'Detalhe', hunter: 'Caçador', finds: 'Achados', legend: 'Lendários', money: 'Dinheiro', last: 'Último',
    placesTip: 'Vendedor de mapas: ALT para comprar mapas de cada nível e pás.', label: 'Nome', here: 'Usar minha posição', newP: 'Novo vendedor', saved: 'Salvo.', spotsN: '%d pontos', hudT: 'Tesouro' },
  en: { mapT: 'Treasure map', follow: 'Put away and follow', band: { hot: 'Hot · dig around here', warm: 'Warm', cold: 'Cold', freezing: 'Freezing', far: 'Very far' }, region: 'Region', since: 'Opened %s',
    chestT: 'Treasure chest', takeAll: 'Take all', empty: 'The chest was empty... just dirt.', shopT: 'Maps & shovels', shopSub: 'Every map leads to a different treasure', avail: '%d treasures waiting', none: 'None available now', buy: 'Buy', have: 'you have %d', cash: 'Your cash',
    cTitle: 'Treasure · Central', cSub: 'Treasures, hunts, ranking, dealers and log', tT: 'Treasures', tH: 'Hunts', tR: 'Ranking', tP: 'Dealers', tL: 'Log', newT: 'New treasure', name: 'Name', tier: 'Tier', model: 'Chest',
    area: 'Region (shown on the map)', clue: 'Riddle (PT)', clueEn: 'Riddle (EN)', spots: 'Possible spots (one is drawn each respawn)', addSpot: 'Add my position', loot: 'Loot (item:qty:chance%, comma)', mmin: 'Money min.', mmax: 'Money max.',
    respawn: 'Respawn (min)', enabled: 'Enabled', save: 'Save', sure: 'Click again', found: '%d found', ready: 'Ready', cool: 'back in %s', reset: 'Free now', hunts: 'Following a map now', noHunts: 'Nobody is hunting right now.',
    give: 'Give map', pid: 'Player ID', cancel: 'Cancel', who: 'Who', when: 'When', action: 'Action', info: 'Detail', hunter: 'Hunter', finds: 'Finds', legend: 'Legendary', money: 'Money', last: 'Last',
    placesTip: 'Map dealer: ALT to buy maps of each tier and shovels.', label: 'Name', here: 'Use my position', newP: 'New dealer', saved: 'Saved.', spotsN: '%d spots', hudT: 'Treasure' },
};
const S = { lang: 'pt', kind: null, d: null, tab: 't', t: null, pl: null, heading: 0, comp: null };
const t = (k, ...a) => { let s = (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };
const dtt = (ts) => ts ? new Date(ts * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }) : '—';
const mm = (v) => `${(S.d && (typeof S.d.money === 'string' ? S.d.money : S.d.moneyLabel)) || '$'}${Number(v || 0).toFixed(2)}`;
const tname = (id) => { const x = ((S.d && S.d.tiers) || []).find((y) => y.id === id); return x ? (S.lang === 'en' ? x.en : x.pt) : id; };
const hm = (s) => { s = Math.max(0, Math.floor(s)); const h = Math.floor(s / 3600); const m = Math.floor((s % 3600) / 60); return h ? `${h}h ${m}m` : `${m}m`; };
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', (e) => { e.stopPropagation(); if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
const head = (icon, title, sub) => `<div class="head"><div class="sticker">${ic(icon)}</div><div class="tt"><h1>${esc(title)}</h1>${sub ? `<p>${esc(sub)}</p>` : ''}</div>
  <button class="hb" id="lg">${S.lang === 'pt' ? 'EN' : 'PT'}</button><button class="hb" id="cl">${ic('x')}</button></div>`;
function bindHead() { const c = $('#cl'); if (c) c.onclick = () => post('close'); const l = $('#lg'); if (l) l.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); }; }
const BANDS = ['far', 'freezing', 'cold', 'warm', 'hot'];
const rose = (id) => `<svg class="rose" viewBox="0 0 200 200"><circle cx="100" cy="100" r="92" class="r1"/><circle cx="100" cy="100" r="74" class="r2"/>
  ${Array.from({ length: 32 }, (_, i) => { const a = i * 11.25 * Math.PI / 180; const l = i % 8 === 0 ? 16 : i % 4 === 0 ? 10 : 5; return `<line x1="${100 + 92 * Math.sin(a)}" y1="${100 - 92 * Math.cos(a)}" x2="${100 + (92 - l) * Math.sin(a)}" y2="${100 - (92 - l) * Math.cos(a)}"/>`; }).join('')}
  <g class="card" id="${id}-card"><text x="100" y="40">N</text><text x="166" y="106">E</text><text x="100" y="172">S</text><text x="34" y="106">W</text></g>
  <g class="needle" id="${id}-needle"><path d="M100 30 L110 100 L100 92 L90 100 Z" class="nN"/><path d="M100 170 L110 100 L100 108 L90 100 Z" class="nS"/><circle cx="100" cy="100" r="6"/></g></svg>`;

/* ------------------------------------------------------------------ mapa */
function mapView() {
  const d = S.d; const b = (S.comp && S.comp.band) || 'far';
  $('#root').innerHTML = `<div class="parch"><button class="pclose" id="cl">${ic('x')}</button>
    <div class="ptop"><span class="seal ${esc(d.tier)}">${ic('map')}</span><div><small>${esc(t('mapT'))} · ${esc(S.lang === 'en' ? d.tierEn : d.tierPt)}</small><h2>${esc(d.name)}</h2></div></div>
    <div class="pbody"><div class="pleft"><p class="clue">${esc(d.clue)}</p>${d.area ? `<div class="area">${ic('pin')}<b>${esc(t('region'))}</b> ${esc(d.area)}</div>` : ''}
      <svg class="trail" viewBox="0 0 300 90"><path d="M10 70 C 60 20, 100 85, 150 45 S 240 15, 270 40"/><g class="xm"><path d="M262 30 l16 16 M278 30 l-16 16"/></g></svg></div>
      <div class="pright">${rose('mp')}<div class="therm">${BANDS.map((x) => `<i class="${BANDS.indexOf(x) <= BANDS.indexOf(b) ? 'on' : ''} ${x}"></i>`).join('')}</div><b class="bandt" id="bandt">${esc(t('band')[b])}</b></div></div>
    <div class="pfoot"><small>${esc(t('since', dtt(d.since)))}</small><button class="btn ink" id="go">${ic('compass')}${esc(t('follow'))}</button></div></div>`;
  $('#cl').onclick = () => post('close'); $('#go').onclick = () => post('close');
  spin('mp');
}
function spin(id) {
  const n = $(`#${id}-needle`); const c = $(`#${id}-card`); if (!n || !S.comp) return;
  c.setAttribute('transform', `rotate(${-S.heading} 100 100)`);
  n.setAttribute('transform', `rotate(${(S.comp.bearing || 0) - S.heading} 100 100)`);
}
let mapTimer = null;
function mapLoop(on) {
  clearInterval(mapTimer); mapTimer = null;
  if (!on) return;
  const tick = async () => { const h = await post('heading'); if (h) S.heading = h.h; const c = await call('gt:compass'); if (c) { const changed = !S.comp || S.comp.band !== c.band; S.comp = c; if (changed && S.kind === 'map') render(); } spin('mp'); };
  tick(); mapTimer = setInterval(tick, 900);
}

/* ------------------------------------------------------------------ bússola na tela */
function hud(m) {
  const el = $('#hud');
  if (!m.on) { el.innerHTML = ''; return; }
  if (m.lang) S.lang = m.lang;
  if (!$('#hud .chud')) el.innerHTML = `<div class="chud">${rose('hd')}<div><small>${esc(t('hudT'))}</small><b id="hb"></b></div></div>`;
  S.comp = { bearing: m.bearing, band: m.band }; S.heading = m.heading; spin('hd');
  const hb = $('#hb'); if (hb) { hb.textContent = t('band')[m.band] || ''; hb.className = m.band; }
}

/* ------------------------------------------------------------------ baú */
function chestView() {
  const d = S.d; const items = d.items || [];
  $('#root').innerHTML = `<div class="panel chestp">${head('chest', t('chestT'), d.name)}
    <div class="lid ${esc(d.tier)}"><svg viewBox="0 0 240 150"><defs><radialGradient id="gl" cx="50%" cy="60%" r="50%"><stop offset="0" stop-color="#ffe7a1" stop-opacity=".95"/><stop offset="1" stop-color="#ffb43a" stop-opacity="0"/></radialGradient></defs>
      <ellipse cx="120" cy="78" rx="95" ry="46" fill="url(#gl)" class="glow"/>
      <g class="top"><path d="M40 76 L58 18 H182 L200 76 Z" class="wood in"/><path d="M58 18 H182" class="band"/><path d="M74 76 L84 18 M166 76 L156 18" class="band"/></g>
      <path d="M36 78 H204 V136 a6 6 0 0 1 -6 6 H42 a6 6 0 0 1 -6 -6 Z" class="wood"/><path d="M36 78 H204" class="band"/><path d="M36 104 H204" class="band thin"/>
      <path d="M74 78 V142 M166 78 V142" class="band"/><rect x="108" y="92" width="24" height="26" rx="3" class="lock"/>
      <g class="coins"><circle cx="96" cy="74" r="7"/><circle cx="112" cy="70" r="7"/><circle cx="128" cy="72" r="7"/><circle cx="144" cy="75" r="7"/><circle cx="120" cy="64" r="7"/></g></svg></div>
    <div class="loot">${items.map((it, i) => `<div class="card2" style="animation-delay:${0.25 + i * 0.18}s"><div class="im"><img src="${IMG}${esc(it.item)}.png" onerror="this.style.visibility='hidden'"></div><b>${esc(it.label)}</b><small>x${it.n}</small></div>`).join('')}
      ${d.money > 0 ? `<div class="card2 gold" style="animation-delay:${0.25 + items.length * 0.18}s"><div class="im">${ic('coin')}</div><b>${esc(mm(d.money))}</b><small>${esc(t('money'))}</small></div>` : ''}
      ${!items.length && !(d.money > 0) ? `<p class="note">${esc(t('empty'))}</p>` : ''}</div>
    <button class="btn w big" id="take">${ic('hand')}${esc(t('takeAll'))}</button></div>`;
  bindHead();
  $('#take').onclick = async () => { $('#take').disabled = true; await post('loot'); post('close'); };
}

/* ------------------------------------------------------------------ loja */
function shopView() {
  const d = S.d;
  $('#root').innerHTML = `<div class="panel mid">${head('map', t('shopT'), t('shopSub'))}<div class="row sp"><span class="tag o">${ic('coin')}${esc(t('cash'))} · ${esc(mm(d.cash))}</span></div>
    <div class="maps">${d.items.map((i) => `<div class="mc ${esc(i.tier || 'tool')}"><span class="seal ${esc(i.tier || '')}">${ic(i.tier ? 'map' : 'shovel')}</span><b>${esc(S.lang === 'en' ? i.en : i.pt)}</b>
      <small>${i.tier ? esc(i.avail ? t('avail', i.avail) : t('none')) : esc(t('have', i.have))}</small><button class="btn ${i.tier ? 'w' : 'g'} sm" data-buy="${esc(i.name)}" ${i.tier && !i.avail ? 'disabled' : ''}>${esc(t('buy'))} · ${esc(mm(i.price))}</button></div>`).join('')}</div></div>`;
  bindHead();
  $$('[data-buy]').forEach((b) => { b.onclick = async () => { const r = await call('gt:buy', b.dataset.buy); if (r) { S.d = r; render(); } }; });
}

/* ------------------------------------------------------------------ central */
function centralView() {
  const d = S.d; let body = '';
  const upd = (r) => { if (r) { S.d = r; toast(t('saved')); render(); } };
  if (S.tab === 't') {
    const x = S.t || { name: '', tier: 'common', model: '', area: '', clue_pt: '', clue_en: '', spots: [], loot: '', money_min: 0, money_max: 0, respawn: 60, enabled: true };
    body = `<div class="cols2"><div class="col"><div class="card formc"><h3>${esc(x.id ? x.name : t('newT'))}</h3>
      <label class="f">${esc(t('name'))}<input class="inp" id="tN" value="${esc(x.name)}" maxlength="60"></label>
      <div class="g2"><label class="f">${esc(t('tier'))}<select class="inp" id="tT">${d.tiers.map((y) => `<option value="${y.id}" ${y.id === x.tier ? 'selected' : ''}>${esc(S.lang === 'en' ? y.en : y.pt)}</option>`).join('')}</select></label>
        <label class="f">${esc(t('model'))}<select class="inp" id="tM"><option value="">—</option>${d.models.map((m) => `<option ${m === x.model ? 'selected' : ''}>${esc(m)}</option>`).join('')}</select></label></div>
      <label class="f">${esc(t('area'))}<input class="inp" id="tA" value="${esc(x.area)}" maxlength="80"></label>
      <label class="f">${esc(t('clue'))}<textarea class="inp" id="tC" rows="2" maxlength="400">${esc(x.clue_pt)}</textarea></label>
      <label class="f">${esc(t('clueEn'))}<textarea class="inp" id="tE" rows="2" maxlength="400">${esc(x.clue_en)}</textarea></label>
      <label class="f">${esc(t('loot'))}<input class="inp" id="tL" value="${esc(x.loot)}" placeholder="gold_bar:1:30, gold_nugget:4:100"></label>
      <div class="g3"><label class="f">${esc(t('mmin'))}<input class="inp" id="tMi" type="number" value="${x.money_min}"></label><label class="f">${esc(t('mmax'))}<input class="inp" id="tMa" type="number" value="${x.money_max}"></label><label class="f">${esc(t('respawn'))}<input class="inp" id="tR" type="number" value="${x.respawn}"></label></div>
      <h3>${ic('pin')}${esc(t('spots'))}</h3><div class="spots">${(x.spots || []).map((s, i) => `<div class="sp"><code>${i + 1}. ${Number(s.x).toFixed(1)}, ${Number(s.y).toFixed(1)}, ${Number(s.z).toFixed(1)}</code><button class="btn g sm" data-stp="${i}">${ic('tp')}</button><button class="btn g sm" data-sdel="${i}">${ic('trash')}</button></div>`).join('')}</div>
      <div class="row"><button class="btn g sm" id="tH">${ic('plus')}${esc(t('addSpot'))}</button><label class="toggle ${x.enabled !== false ? 'on' : ''}" id="tO"><span></span>${esc(t('enabled'))}</label>${x.id ? `<button class="btn o sm" id="tNew">${ic('plus')}${esc(t('newT'))}</button>` : ''}</div>
      <button class="btn w" id="tS">${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.treasures.map((y) => `<div class="li ${S.t && S.t.id === y.id ? 'on' : ''}" data-t="${y.id}"><span class="seal sm ${esc(y.tier)}">${ic('map')}</span><div class="nm"><b>${esc(y.name)}</b><small>${esc(tname(y.tier))} · ${esc(y.area || '—')} · ${esc(t('spotsN', (y.spots || []).length))}</small></div>
        <span class="tag">${esc(t('found', y.found || 0))}</span>${y.cool > 0 ? `<span class="tag o">${esc(t('cool', hm(y.cool)))}</span><button class="btn g sm" data-reset="${y.id}">${ic('reset')}</button>` : `<span class="tag w">${esc(t('ready'))}</span>`}
        <button class="btn g sm" data-tdel="${y.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else if (S.tab === 'h') {
    body = `<div class="card give"><h3>${ic('gift')}${esc(t('give'))}</h3><div class="row"><input class="inp" id="gP" type="number" placeholder="${esc(t('pid'))}" style="width:9rem">
      ${d.tiers.map((y) => `<button class="btn g sm" data-give="${y.id}"><span class="seal xs ${y.id}"></span>${esc(S.lang === 'en' ? y.en : y.pt)}</button>`).join('')}</div></div>
      <h3>${ic('compass')}${esc(t('hunts'))}<span class="n">${d.hunts.length}</span></h3>${d.hunts.length ? d.hunts.map((h) => `<div class="li"><span class="av">${ic('user')}</span><div class="nm"><b>${esc(h.name)}</b><small>${esc(h.treasure)} · ${esc(dtt(h.at))}</small></div><span class="seal sm ${esc(h.tier)}">${ic('map')}</span><button class="btn g sm" data-hc="${esc(h.cid)}">${esc(t('cancel'))}</button></div>`).join('') : `<div class="empty">${esc(t('noHunts'))}</div>`}`;
  } else if (S.tab === 'r') {
    body = `<table class="t"><thead><tr><th>#</th><th>${esc(t('hunter'))}</th><th>${esc(t('finds'))}</th><th>${esc(t('legend'))}</th><th>${esc(t('money'))}</th><th>${esc(t('last'))}</th></tr></thead><tbody>
      ${d.ranking.map((r, i) => `<tr class="${i < 3 ? 'top' : ''}"><td><b>${i + 1}</b></td><td><b>${esc(r.name)}</b></td><td>${r.finds}</td><td>${r.legendary}</td><td>${esc(mm(r.money))}</td><td>${esc(dtt(r.last))}</td></tr>`).join('')}</tbody></table>`;
  } else if (S.tab === 'p') {
    const p = S.pl || { label: '' };
    body = `<p class="note">${esc(t('placesTip'))}</p><div class="cols2"><div class="col"><div class="card formc"><h3>${esc(p.id ? p.label : t('newP'))}</h3>
      <label class="f">${esc(t('label'))}<input class="inp" id="pL" value="${esc(p.label)}" maxlength="60"></label>
      <div class="pt">${ic('pin')}<code>${p.x != null ? `${Number(p.x).toFixed(1)}, ${Number(p.y).toFixed(1)}, ${Number(p.z).toFixed(1)}` : esc(t('here'))}</code></div>
      <div class="row"><button class="btn g sm" id="pH">${ic('pin')}${esc(t('here'))}</button>${p.id ? `<button class="btn o sm" id="pN">${ic('plus')}${esc(t('newP'))}</button>` : ''}</div><button class="btn w" id="pS">${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.places.map((x) => `<div class="li ${S.pl && S.pl.id === x.id ? 'on' : ''}" data-pl="${x.id}"><span class="av">${ic('map')}</span><div class="nm"><b>${esc(x.label)}</b><small>${Number(x.x).toFixed(1)}, ${Number(x.y).toFixed(1)}, ${Number(x.z).toFixed(1)}</small></div>
        <button class="btn g sm" data-ptp="${x.id}">${ic('tp')}</button><button class="btn g sm" data-pdel="${x.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>
      ${d.log.map((l) => `<tr><td>${esc(dtt(l.at))}</td><td>${esc(l.who)}</td><td><span class="tag ${l.action === 'found' ? 'w' : ''}">${esc(l.action)}</span></td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table>`;
  }
  $('#root').innerHTML = `<div class="panel admin">${head('chest', t('cTitle'), t('cSub'))}
    <div class="tabs">${[['t', 'chest', t('tT'), d.treasures.length], ['h', 'compass', t('tH'), d.hunts.length], ['r', 'trophy', t('tR')], ['p', 'pin', t('tP'), d.places.length], ['l', 'list', t('tL')]]
      .map(([id, i, l, n]) => `<button class="tab ${S.tab === id ? 'on' : ''}" data-tab="${id}">${ic(i)}${esc(l)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div><div class="body">${body}</div></div>`;
  bindHead();
  $$('[data-tab]').forEach((b) => { b.onclick = () => { S.tab = b.dataset.tab; render(); }; });
  const tcol = () => Object.assign({}, S.t || { spots: [] }, { name: $('#tN').value, tier: $('#tT').value, model: $('#tM').value, area: $('#tA').value, clue_pt: $('#tC').value, clue_en: $('#tE').value, loot: $('#tL').value,
    money_min: Number($('#tMi').value), money_max: Number($('#tMa').value), respawn: Number($('#tR').value), enabled: $('#tO').classList.contains('on') });
  const tH = $('#tH'); if (tH) tH.onclick = async () => { const p = await call('gt:pos'); if (p) { const x = tcol(); x.spots = (x.spots || []).concat([p]); S.t = x; render(); } };
  const tO = $('#tO'); if (tO) tO.onclick = () => tO.classList.toggle('on');
  const tS = $('#tS'); if (tS) tS.onclick = async () => { const r = await call('gt:save', tcol()); if (r) { S.t = null; upd(r); } };
  const tNew = $('#tNew'); if (tNew) tNew.onclick = () => { S.t = null; render(); };
  $$('[data-sdel]').forEach((b) => { b.onclick = () => { const x = tcol(); x.spots.splice(Number(b.dataset.sdel), 1); S.t = x; render(); }; });
  $$('[data-stp]').forEach((b) => { b.onclick = () => post('tp', (S.t.spots || [])[Number(b.dataset.stp)]); });
  $$('[data-t]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.t = JSON.parse(JSON.stringify(d.treasures.find((x) => x.id === Number(el.dataset.t)))); render(); }; });
  $$('[data-reset]').forEach((b) => { b.onclick = async (e) => { e.stopPropagation(); upd(await call('gt:reset', Number(b.dataset.reset))); }; });
  $$('[data-tdel]').forEach((b) => twoClick(b, async () => upd(await call('gt:del', Number(b.dataset.tdel)))));
  $$('[data-give]').forEach((b) => { b.onclick = async () => { const id = Number($('#gP').value); if (!id) return; upd(await call('gt:give', id, b.dataset.give)); }; });
  $$('[data-hc]').forEach((b) => twoClick(b, async () => upd(await call('gt:cancelHunt', b.dataset.hc))));
  const pcol = () => Object.assign({}, S.pl || {}, { label: $('#pL').value });
  const pH = $('#pH'); if (pH) pH.onclick = async () => { const p = await call('gt:pos'); if (p) { S.pl = Object.assign(pcol(), p); render(); } };
  const pN = $('#pN'); if (pN) pN.onclick = () => { S.pl = null; render(); };
  const pS = $('#pS'); if (pS) pS.onclick = async () => { const r = await call('gt:placeSave', pcol()); if (r) { S.pl = null; upd(r); } };
  $$('[data-pl]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.pl = Object.assign({}, d.places.find((x) => x.id === Number(el.dataset.pl))); render(); }; });
  $$('[data-pdel]').forEach((b) => twoClick(b, async () => upd(await call('gt:placeDel', Number(b.dataset.pdel)))));
  $$('[data-ptp]').forEach((b) => { b.onclick = () => post('tp', d.places.find((x) => x.id === Number(b.dataset.ptp))); });
}

function render() {
  document.body.classList.toggle('hid', !S.kind);
  if (S.kind === 'map') mapView(); else if (S.kind === 'chest') chestView(); else if (S.kind === 'shop') shopView(); else if (S.kind === 'central') centralView();
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') { S.kind = m.kind; S.d = m.data; S.lang = m.lang || 'pt'; S.tab = 't'; S.t = null; S.pl = null; if (m.kind === 'map') { S.comp = m.comp || S.comp; mapLoop(true); } else mapLoop(false); render(); }
  else if (m.action === 'close') { S.kind = null; mapLoop(false); $('#root').innerHTML = ''; render(); }
  else if (m.action === 'hud') hud(m);
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.kind) post('close'); });
