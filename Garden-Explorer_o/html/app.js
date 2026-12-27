'use strict';
/* Garden Explorer · diário do explorador (jogador) e central da staff */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Explorer';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const IC = {
  compass: '<circle cx="12" cy="12" r="9"/><path d="m15.5 8.5-2 5-5 2 2-5z"/>', map: '<path d="M9 4 3 6v14l6-2 6 2 6-2V4l-6 2z"/><path d="M9 4v14M15 6v14"/>',
  flag: '<path d="M5 21V4h11l-2 4 2 4H5"/>', town: '<path d="M3 21h18M5 21V10l4-3 4 3v11M13 21V6l3-2 3 2v15"/><path d="M8 13h2M16 9h1M16 13h1"/>',
  star: '<path d="M12 3l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.4 6.8 19.1l1-5.8L3.5 9.2l5.9-.9z"/>', trophy: '<path d="M8 4h8v5a4 4 0 0 1-8 0z"/><path d="M8 6H4v2a4 4 0 0 0 4 4M16 6h4v2a4 4 0 0 1-4 4M12 13v4M8 21h8M9 17h6"/>',
  pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>', eye: '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/>', cog: '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2"/>',
  list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>', x: '<path d="M18 6 6 18M6 6l12 12"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>',
  tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', check: '<path d="M20 6 9 17l-5-5"/>', lock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
  gift: '<path d="M4 12h16v9H4zM3 8h18v4H3zM12 8v13"/><path d="M12 8c-2-4-6-4-6-1s4 1 6 1c2 0 6 2 6-1s-4-3-6 1"/>', refresh: '<path d="M20 11a8 8 0 1 0-2 6"/><path d="M20 4v7h-7"/>',
  plus: '<path d="M12 5v14M5 12h14"/>', save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7M8 20v-6h8v6"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.compass}</svg>`;
const L = {
  pt: { jTitle: 'Diário do Explorador', jSub: 'Tudo que você já descobriu no mapa', tOver: 'Resumo', tRegions: 'Regiões', tDisc: 'Descobertas', tRank: 'Ranking',
    explored: 'km² explorados', cells: 'Quadrados', regions: 'Regiões', towns: 'Cidades', finds: 'Descobertas', pos: 'Posição', nextRank: 'próximo título em %s km²', maxRank: 'título máximo',
    titles: 'Títulos de explorador', titlesS: 'Títulos', overTip: 'O mapa começa apagado. Ande por aí: cada lugar novo fica salvo no seu diário e no seu mapa.',
    regTip: 'Regiões e cidades do mapa. Basta pisar nelas uma vez.', firstAt: 'primeira vez: %s', unknown: 'ainda não visitada', townsH: 'Cidades', regionsH: 'Regiões',
    discTip: 'Lugares especiais espalhados pelo mapa. Chegue perto para descobrir. Alguns dão recompensa.', hidden: '???', reward: 'Recompensa', noDisc: 'Nenhuma descoberta cadastrada ainda.',
    rankTip: 'Quem mais explorou o mapa.', explorer: 'Explorador', area: 'Área', you: 'você', noRank: 'Ninguém explorou ainda.',
    aTitle: 'Explorer · Central', aSub: 'Névoa, áreas visíveis, descobertas e exploradores', tAreas: 'Áreas', tMarks: 'Descobertas', tPeople: 'Exploradores', tSet: 'Ajustes', tLog: 'Registro',
    areasTip: 'Áreas sempre visíveis para todos (cidade inicial, pontos de encontro). As do config aparecem marcadas.', newArea: 'Nova área', name: 'Nome', radius: 'Raio (m)', here: 'Usar minha posição',
    save: 'Salvar', del: 'Apagar', sure: 'Clique de novo', go: 'Ir', fixed: 'config', pos: 'Posição',
    marksTip: 'Pontos de descoberta: quem chega perto pela primeira vez ganha a descoberta e a recompensa.', newMark: 'Nova descoberta', hint: 'Dica (aparece no diário)', money: 'Dinheiro', item: 'Item', itemN: 'Qtd', foundBy: '%d acharam',
    peopleTip: 'Progresso de cada personagem. Apagar zera o mapa e o diário da pessoa.', reset: 'Zerar', online: 'online',
    setTip: 'Valem na hora para todo mundo, sem reiniciar.', enabled: 'Névoa no mapa ligada', explore: 'Andar revela o mapa', manual: 'Rastro manual (só se o jogo não revelar sozinho)', trail: 'Raio do rastro (m)', unknownHint: 'Mostrar a dica das descobertas não achadas',
    myView: 'Só para você', peek: 'Espiar o mapa inteiro', reapply: 'Reaplicar névoa',
    when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe', saved: 'Salvo.', found: 'Descoberta', newRegion: 'Nova região' },
  en: { jTitle: 'Explorer Journal', jSub: 'Everything you have discovered on the map', tOver: 'Overview', tRegions: 'Regions', tDisc: 'Discoveries', tRank: 'Ranking',
    explored: 'km² explored', cells: 'Cells', regions: 'Regions', towns: 'Towns', finds: 'Discoveries', pos: 'Position', nextRank: 'next title at %s km²', maxRank: 'top title',
    titles: 'Explorer titles', titlesS: 'Titles', overTip: 'The map starts dark. Go out there: every new place is saved in your journal and on your map.',
    regTip: 'Map regions and towns. Step on them once.', firstAt: 'first visit: %s', unknown: 'not visited yet', townsH: 'Towns', regionsH: 'Regions',
    discTip: 'Special places around the map. Get close to discover them. Some give a reward.', hidden: '???', reward: 'Reward', noDisc: 'No discoveries set up yet.',
    rankTip: 'Who has explored the most.', explorer: 'Explorer', area: 'Area', you: 'you', noRank: 'Nobody has explored yet.',
    aTitle: 'Explorer · Central', aSub: 'Fog, visible areas, discoveries and explorers', tAreas: 'Areas', tMarks: 'Discoveries', tPeople: 'Explorers', tSet: 'Settings', tLog: 'Log',
    areasTip: 'Areas always visible to everyone (starting town, meeting points). Config areas are tagged.', newArea: 'New area', name: 'Name', radius: 'Radius (m)', here: 'Use my position',
    save: 'Save', del: 'Delete', sure: 'Click again', go: 'Go', fixed: 'config', pos: 'Position',
    marksTip: 'Discovery points: whoever gets close first time gets the discovery and the reward.', newMark: 'New discovery', hint: 'Hint (shown in the journal)', money: 'Money', item: 'Item', itemN: 'Qty', foundBy: '%d found',
    peopleTip: 'Progress of each character. Reset clears their map and journal.', reset: 'Reset', online: 'online',
    setTip: 'Apply right away for everyone, no restart.', enabled: 'Map fog on', explore: 'Walking reveals the map', manual: 'Manual trail (only if the game does not reveal by itself)', trail: 'Trail radius (m)', unknownHint: 'Show hints of undiscovered places',
    myView: 'Only for you', peek: 'Peek the whole map', reapply: 'Reapply fog',
    when: 'When', who: 'Who', action: 'Action', info: 'Detail', saved: 'Saved.', found: 'Discovered', newRegion: 'New region' },
};
const S = { lang: 'pt', kind: null, d: null, tab: null, loc: {}, area: null, mark: null };
const t = (k, ...a) => { let s = (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };
const money = (v) => `${(S.d && S.d.money) || '$'}${Number(v || 0).toFixed(2)}`;
const dt = (ts) => ts ? new Date(ts * 1000).toLocaleDateString(S.lang === 'en' ? 'en-US' : 'pt-BR') : '—';
const dtt = (ts) => ts ? new Date(ts * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR') : '—';
const km = (v) => Number(v || 0).toFixed(v >= 10 ? 1 : 2);
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', () => { if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
function head(icon, title, sub) {
  return `<div class="head"><div class="sticker">${ic(icon)}</div><div class="tt"><h1>${esc(title)}</h1><p>${esc(sub)}</p></div>
    <button class="hb" id="lg">${S.lang === 'pt' ? 'EN' : 'PT'}</button><button class="hb" id="cl">${ic('x')}</button></div>`;
}
function tabs(list) { return `<div class="tabs">${list.map(([id, icon, lbl, n]) => `<button class="tab ${S.tab === id ? 'on' : ''}" data-tab="${id}">${ic(icon)}${esc(lbl)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div>`; }
function wire() {
  $('#cl').onclick = () => post('close');
  $('#lg').onclick = async () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; await post('lang', { lang: S.lang }); if (S.kind === 'journal') { const r = await call('exp:journal'); if (r) S.d = r; } render(); };
  $$('[data-tab]').forEach((b) => { b.onclick = () => { S.tab = b.dataset.tab; render(); }; });
}
const tog = (id, on, lbl) => `<label class="toggle ${on ? 'on' : ''}" data-tog="${id}"><span></span>${esc(lbl)}</label>`;

/* ------------------------------------------------------------------ diário do jogador */
function journalView() {
  const d = S.d; const me = d.me;
  const nDist = d.districts.length; const nTown = d.towns.length; const nMark = d.marks.length;
  let body = '';
  if (S.tab === 'over') {
    const pct = me.nextKm ? Math.max(0, Math.min(100, Math.round(100 * (me.km - me.baseKm) / Math.max(0.01, me.nextKm - me.baseKm)))) : 100;
    body = `<div class="hero"><div class="formc">
        <div class="lvl"><div class="badge">${me.rank}</div><div class="info"><b>${esc(me.rankLabel)}</b><div class="bar"><i style="width:${pct}%"></i></div>
          <small class="muted">${esc(me.nextKm ? t('nextRank', me.nextKm) : t('maxRank'))}</small></div></div>
        <div class="stats s3"><div class="stat"><b>${me.districts}/${nDist}</b><small>${esc(t('regions'))}</small></div><div class="stat"><b>${me.towns}/${nTown}</b><small>${esc(t('towns'))}</small></div>
          <div class="stat"><b>${me.finds}/${nMark}</b><small>${esc(t('finds'))}</small></div></div>
        <div class="stats s3"><div class="stat"><b>${me.total}</b><small>${esc(t('cells'))}</small></div><div class="stat"><b>${me.pos ? '#' + me.pos : '—'}</b><small>${esc(t('pos'))}</small></div>
          <div class="stat"><b>${me.rank}/${d.ranks.length}</b><small>${esc(t('titlesS'))}</small></div></div>
        <p class="note">${esc(t('overTip'))}</p></div>
      <div class="compass"><svg class="ring" viewBox="0 0 100 100"><circle cx="50" cy="50" r="46"/><circle cx="50" cy="50" r="34"/><path d="M50 2v10M50 88v10M2 50h10M88 50h10"/></svg><i class="needle"></i>
        <div class="pct"><div><b>${km(me.km)}</b><small>${esc(t('explored'))}</small></div></div></div></div>
      <h3>${esc(t('titles'))}</h3><div class="ladder">${d.ranks.map((r, i) => `<span class="${me.rank >= i + 1 ? 'on' : ''}">${esc(r.label)} · ${r.km} km²</span>`).join('')}</div>
      <h3>${esc(t('tDisc'))}</h3><div class="rgrid">${d.marks.filter((m) => m.at).slice(-4).reverse().map(discCard).join('') || `<div class="empty">${esc(t('noDisc'))}</div>`}</div>`;
  } else if (S.tab === 'regions') {
    const reg = (r, icon) => `<div class="reg ${r.at ? '' : 'off'}"><div class="dot">${ic(r.at ? icon : 'lock')}</div><div class="nm"><b>${esc(r.label)}</b><small>${esc(r.at ? t('firstAt', dt(r.at)) : t('unknown'))}</small></div></div>`;
    body = `<p class="note">${esc(t('regTip'))}</p><h3>${esc(t('townsH'))} · ${me.towns}/${nTown}</h3><div class="rgrid">${d.towns.map((r) => reg(r, 'town')).join('')}</div>
      <h3>${esc(t('regionsH'))} · ${me.districts}/${nDist}</h3><div class="rgrid">${d.districts.map((r) => reg(r, 'map')).join('')}</div>`;
  } else if (S.tab === 'disc') {
    body = `<p class="note">${esc(t('discTip'))}</p>${nMark ? `<div class="rgrid">${d.marks.map(discCard).join('')}</div>` : `<div class="empty">${esc(t('noDisc'))}</div>`}`;
  } else {
    body = `<p class="note">${esc(t('rankTip'))}</p>${d.top.length ? `<div class="formc">${d.top.map((r, i) => `<div class="rk ${i + 1 === me.pos ? 'me' : ''}"><span class="pos">${i + 1}</span>
      <div><b>${esc(r.name)}</b>${i + 1 === me.pos ? ` <span class="tag w">${esc(t('you'))}</span>` : ''}<br><small>${esc((d.ranks[r.rank - 1] || {}).label || '')}</small></div>
      <small>${km(r.km)} km²</small><small>${r.finds} ${ic('star')}</small><div class="bar"><i style="width:${Math.round(100 * r.total / Math.max(1, d.top[0].total))}%"></i></div></div>`).join('')}</div>`
      : `<div class="empty">${esc(t('noRank'))}</div>`}`;
  }
  $('#root').innerHTML = `<div class="panel journal">${head('compass', t('jTitle'), me.name + ' · ' + t('jSub'))}
    ${tabs([['over', 'compass', t('tOver')], ['regions', 'map', t('tRegions'), `${me.districts + me.towns}`], ['disc', 'star', t('tDisc'), `${me.finds}/${nMark}`], ['rank', 'trophy', t('tRank')]])}
    <div class="body">${body}</div></div>`;
  wire();
}
function discCard(m) {
  const reward = (m.money > 0 || m.item) ? `<small>${ic('gift')} ${esc(t('reward'))}: ${m.money > 0 ? money(m.money) : ''}${m.money > 0 && m.item ? ' · ' : ''}${m.item ? `${m.item_n}x ${esc(m.item)}` : ''}</small>` : '';
  return `<div class="disc ${m.at ? '' : 'off'}"><div class="seal">${ic(m.at ? 'star' : 'lock')}</div><div class="nm"><b>${esc(m.at ? m.name : t('hidden'))}</b>
    ${m.hint ? `<p>“${esc(m.hint)}”</p>` : ''}<small>${m.at ? esc(t('firstAt', dt(m.at))) : ''}</small>${reward}</div></div>`;
}

/* ------------------------------------------------------------------ central da staff */
function adminView() {
  const d = S.d; let body = '';
  const upd = (r) => { if (r) { S.d = r; toast(t('saved')); render(); } };
  if (S.tab === 'areas') {
    const a = S.area || { name: '', radius: 300 };
    body = `<p class="note">${esc(t('areasTip'))}</p><div class="cols2"><div class="col"><div class="card formc"><h3>${esc(a.id ? a.name : t('newArea'))}</h3>
      <label class="f">${esc(t('name'))}<input class="inp" id="aN" value="${esc(a.name)}" maxlength="60"></label>
      <label class="f">${esc(t('radius'))}<input class="inp" id="aR" type="number" value="${a.radius}"></label>
      <div class="pt">${ic('pin')}<code id="aP">${a.x ? `${a.x.toFixed(1)}, ${a.y.toFixed(1)}, ${a.z.toFixed(1)}` : esc(t('here'))}</code></div>
      <div class="row"><button class="btn g sm" id="aHere">${ic('pin')}${esc(t('here'))}</button>${a.id ? `<button class="btn o sm" id="aNew">${ic('plus')}${esc(t('newArea'))}</button>` : ''}</div>
      <button class="btn w" id="aSave">${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.areas.map((x, i) => `<div class="li ${S.area && S.area.id === x.id && x.id ? 'on' : ''}" ${x.id ? `data-area="${x.id}"` : ''}><span class="dot">${ic('eye')}</span><div class="nm"><b>${esc(x.name)}</b><small>${Math.round(x.radius)} m · ${x.x.toFixed(0)}, ${x.y.toFixed(0)}</small></div>
        ${x.fixed ? `<span class="tag o">${esc(t('fixed'))}</span>` : `<button class="btn g sm" data-del-area="${x.id}">${ic('trash')}</button>`}<button class="btn g sm" data-tp="${i}">${ic('tp')}</button></div>`).join('')}</div></div>`;
  } else if (S.tab === 'marks') {
    const m = S.mark || { name: '', hint: '', radius: 25, money: 0, item: '', item_n: 0 };
    body = `<p class="note">${esc(t('marksTip'))}</p><div class="cols2"><div class="col"><div class="card formc"><h3>${esc(m.id ? m.name : t('newMark'))}</h3>
      <label class="f">${esc(t('name'))}<input class="inp" id="mN" value="${esc(m.name)}" maxlength="60"></label>
      <label class="f">${esc(t('hint'))}<textarea class="inp" id="mH" rows="2" maxlength="160">${esc(m.hint)}</textarea></label>
      <div class="g2"><label class="f">${esc(t('radius'))}<input class="inp" id="mR" type="number" value="${m.radius}"></label><label class="f">${esc(t('money'))}<input class="inp" id="mM" type="number" step="0.01" value="${m.money}"></label></div>
      <div class="g2"><label class="f">${esc(t('item'))}<input class="inp" id="mI" value="${esc(m.item)}" maxlength="60"></label><label class="f">${esc(t('itemN'))}<input class="inp" id="mQ" type="number" value="${m.item_n}"></label></div>
      <div class="pt">${ic('pin')}<code id="mP">${m.x ? `${m.x.toFixed(1)}, ${m.y.toFixed(1)}, ${m.z.toFixed(1)}` : esc(t('here'))}</code></div>
      <div class="row"><button class="btn g sm" id="mHere">${ic('pin')}${esc(t('here'))}</button>${m.id ? `<button class="btn o sm" id="mNew">${ic('plus')}${esc(t('newMark'))}</button>` : ''}</div>
      <button class="btn w" id="mSave">${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.marks.length ? d.marks.map((x) => `<div class="li ${S.mark && S.mark.id === x.id ? 'on' : ''}" data-mark="${x.id}"><span class="dot">${ic('star')}</span><div class="nm"><b>${esc(x.name)}</b>
        <small>${Math.round(x.radius)} m${x.money > 0 ? ' · ' + money(x.money) : ''}${x.item ? ` · ${x.item_n}x ${esc(x.item)}` : ''}</small></div><span class="tag">${esc(t('foundBy', x.count || 0))}</span>
        <button class="btn g sm" data-del-mark="${x.id}">${ic('trash')}</button><button class="btn g sm" data-tpm="${x.id}">${ic('tp')}</button></div>`).join('') : `<div class="empty">${esc(t('noDisc'))}</div>`}</div></div>`;
  } else if (S.tab === 'people') {
    body = `<p class="note">${esc(t('peopleTip'))}</p><table class="t"><thead><tr><th>${esc(t('explorer'))}</th><th>${esc(t('area'))}</th><th>${esc(t('regions'))}</th><th>${esc(t('finds'))}</th><th></th></tr></thead><tbody>
      ${d.players.map((p) => `<tr><td><b>${esc(p.name)}</b> ${p.src ? `<span class="tag w">${esc(t('online'))}</span>` : ''}<br><small class="muted">${esc(p.cid)}</small></td><td>${km(p.km)} km² · ${p.total}</td><td>${p.districts}/${d.districts}</td><td>${p.finds}</td>
        <td><button class="btn g sm" data-reset="${esc(p.cid)}">${ic('refresh')}${esc(t('reset'))}</button></td></tr>`).join('')}</tbody></table>`;
  } else if (S.tab === 'set') {
    const s = d.settings;
    body = `<p class="note">${esc(t('setTip'))}</p><div class="card formc">${tog('enabled', s.enabled, t('enabled'))}${tog('explore', s.explore, t('explore'))}${tog('manualTrail', s.manualTrail, t('manual'))}${tog('unknownHint', s.unknownHint, t('unknownHint'))}
      <label class="f" style="max-width:14rem">${esc(t('trail'))}<input class="inp" id="sTrail" type="number" value="${s.trailRadius}"></label><button class="btn w" id="sSave" style="align-self:flex-start">${ic('save')}${esc(t('save'))}</button></div>
      <h3>${esc(t('myView'))}</h3><div class="row"><button class="btn g" id="peek">${ic('eye')}${esc(t('peek'))}</button><button class="btn g" id="reapply">${ic('refresh')}${esc(t('reapply'))}</button></div>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>
      ${d.log.map((l) => `<tr><td>${esc(dtt(l.at))}</td><td>${esc(l.who)}</td><td><span class="tag">${esc(l.action)}</span></td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table>`;
  }
  $('#root').innerHTML = `<div class="panel admin">${head('map', t('aTitle'), t('aSub'))}
    ${tabs([['areas', 'eye', t('tAreas'), d.areas.length], ['marks', 'star', t('tMarks'), d.marks.length], ['people', 'user', t('tPeople'), d.players.length], ['set', 'cog', t('tSet')], ['log', 'list', t('tLog')]])}
    <div class="body">${body}</div></div>`;
  wire();
  // áreas
  const here = async (key, el) => { const p = await post('pos'); if (p) { S[key] = Object.assign(S[key] || {}, collect(key), p); render(); } };
  const aH = $('#aHere'); if (aH) aH.onclick = () => here('area');
  const aNw = $('#aNew'); if (aNw) aNw.onclick = () => { S.area = null; render(); };
  const aS = $('#aSave'); if (aS) aS.onclick = async () => { const a = Object.assign({}, S.area || {}, collect('area')); const r = await call('exp:areaSave', a); if (r) { S.area = null; upd(r); } };
  $$('[data-area]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.area = Object.assign({}, d.areas.find((x) => x.id === Number(el.dataset.area))); render(); }; });
  $$('[data-del-area]').forEach((b) => twoClick(b, async () => upd(await call('exp:areaDel', Number(b.dataset.delArea)))));
  $$('[data-tp]').forEach((b) => { b.onclick = () => { const a = d.areas[Number(b.dataset.tp)]; post('tp', a); }; });
  // descobertas
  const mH = $('#mHere'); if (mH) mH.onclick = () => here('mark');
  const mNw = $('#mNew'); if (mNw) mNw.onclick = () => { S.mark = null; render(); };
  const mS = $('#mSave'); if (mS) mS.onclick = async () => { const m = Object.assign({}, S.mark || {}, collect('mark')); const r = await call('exp:markSave', m); if (r) { S.mark = null; upd(r); } };
  $$('[data-mark]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.mark = Object.assign({}, d.marks.find((x) => x.id === Number(el.dataset.mark))); render(); }; });
  $$('[data-del-mark]').forEach((b) => twoClick(b, async () => upd(await call('exp:markDel', Number(b.dataset.delMark)))));
  $$('[data-tpm]').forEach((b) => { b.onclick = () => post('tp', d.marks.find((x) => x.id === Number(b.dataset.tpm))); });
  // exploradores
  $$('[data-reset]').forEach((b) => twoClick(b, async () => upd(await call('exp:resetPlayer', b.dataset.reset))));
  // ajustes
  $$('[data-tog]').forEach((el) => { el.onclick = () => { S.d.settings[el.dataset.tog] = !S.d.settings[el.dataset.tog]; el.classList.toggle('on'); }; });
  const sS = $('#sSave'); if (sS) sS.onclick = async () => { S.d.settings.trailRadius = Number($('#sTrail').value) || 120; upd(await call('exp:setSave', S.d.settings)); };
  const pk = $('#peek'); if (pk) pk.onclick = () => post('peek');
  const ra = $('#reapply'); if (ra) ra.onclick = () => post('reapply');
}
function collect(key) {
  if (key === 'area') { const n = $('#aN'); return n ? { name: n.value, radius: Number($('#aR').value) || 300 } : {}; }
  const n = $('#mN'); return n ? { name: n.value, hint: $('#mH').value, radius: Number($('#mR').value) || 25, money: Number($('#mM').value) || 0, item: $('#mI').value.trim(), item_n: Number($('#mQ').value) || 0 } : {};
}

function render() { if (S.kind === 'journal') journalView(); else if (S.kind === 'admin') adminView(); }
function banner(name, lang) {
  const el = document.createElement('div'); el.className = 'found-banner';
  el.innerHTML = `<div class="seal">${ic('star')}</div><div><small>${esc((L[lang] || L.pt).found)}</small><b>${esc(name)}</b></div>`;
  document.body.appendChild(el); setTimeout(() => el.remove(), 5400);
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') {
    S.kind = m.kind; S.d = m.data; S.lang = m.lang || 'pt'; S.loc = m.local_ || {}; S.area = null; S.mark = null;
    S.tab = m.kind === 'journal' ? 'over' : 'areas';
    document.body.classList.remove('hid'); render();
  } else if (m.action === 'close') { S.kind = null; document.body.classList.add('hid'); $('#root').innerHTML = ''; }
  else if (m.action === 'discover') banner(m.name, m.lang);
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.kind) post('close'); });
