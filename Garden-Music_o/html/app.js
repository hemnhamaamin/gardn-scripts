'use strict';
/* Garden Music · fonógrafo (disco, corda, volume), central da staff e motor de som por distância */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Music';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const IC = {
  disc: '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="2.5"/>', horn: '<path d="M4 10h3l9-6v16l-9-6H4z"/><path d="M19 9a4 4 0 0 1 0 6"/>',
  play: '<path d="M7 4v16l13-8z"/>', stop: '<rect x="6" y="6" width="12" height="12" rx="1"/>', key: '<circle cx="8" cy="12" r="4"/><path d="M12 12h9M18 12v3M21 12v2"/>',
  vol: '<path d="M4 9v6h4l5 4V5L8 9z"/><path d="M16 9a4 4 0 0 1 0 6M19 6a8 8 0 0 1 0 12"/>', ring: '<circle cx="12" cy="12" r="3"/><circle cx="12" cy="12" r="7"/><circle cx="12" cy="12" r="10.5"/>',
  x: '<path d="M18 6 6 18M6 6l12 12"/>', lib: '<path d="M4 4h4v16H4zM10 4h4v16h-4z"/><path d="m16 5 4-1 3 15-4 1z"/>', list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>',
  cog: '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2"/>', pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>',
  trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>', tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7M8 20v-6h8v6"/>',
  plus: '<path d="M12 5v14M5 12h14"/>', link: '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>',
  search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.disc}</svg>`;
const L = {
  pt: { phono: 'Fonógrafo', sub: 'Escolha um disco e dê corda', now: 'Tocando agora', idle: 'Sem disco tocando', play: 'Tocar', stop: 'Parar', wind: 'Corda', windTip: 'Dê corda no fonógrafo (segure ALT perto dele). No fim da corda o disco desacelera e para.',
    noWind: 'sem corda', minLeft: '%s min', volume: 'Volume', range: 'Alcance', shelf: 'Discos', all: 'Todos', search: 'Procurar disco', custom: 'Link próprio (https .mp3/.ogg)', playLink: 'Tocar link',
    onlyOwner: 'Só o dono escolhe o disco deste fonógrafo.', plays: '%d vezes', by: 'de %s', fixed: 'fixo', empty: 'Nenhum disco na biblioteca ainda.',
    aTitle: 'Music · Central', aSub: 'Biblioteca de discos, fonógrafos no mapa e ajustes', tLib: 'Biblioteca', tPhonos: 'Fonógrafos', tSet: 'Ajustes', tLog: 'Registro',
    libTip: 'Arquivos em html/music/ (ex.: music/valsa.mp3) ou link https direto. Use só músicas que você pode usar.', newTrack: 'Novo disco', title: 'Título', artist: 'Artista', genre: 'Gênero', file: 'Arquivo ou link',
    save: 'Salvar', del: 'Apagar', sure: 'Clique de novo', phTip: 'Todos os fonógrafos colocados. Os fixos (saloon, teatro) qualquer pessoa usa.', placeFixed: 'Colocar fonógrafo fixo', label: 'Nome do lugar', owner: 'Dono', playing: 'tocando',
    setTip: 'Valem na hora para todos.', sRange: 'Alcance padrão (m)', sMaxRange: 'Alcance máximo (m)', sWindOn: 'Precisa dar corda', sWindMin: 'Minutos por corda', sWindMax: 'Corda máxima (min)', sMinigame: 'Minijogo da corda',
    sCustom: 'Permitir link próprio', sMaxPer: 'Fonógrafos por personagem', when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe', saved: 'Salvo.' },
  en: { phono: 'Phonograph', sub: 'Pick a record and wind it up', now: 'Now playing', idle: 'No record playing', play: 'Play', stop: 'Stop', wind: 'Spring', windTip: 'Wind up the phonograph (hold ALT near it). When the spring runs out the record slows down and stops.',
    noWind: 'no spring', minLeft: '%s min', volume: 'Volume', range: 'Range', shelf: 'Records', all: 'All', search: 'Search records', custom: 'Your own link (https .mp3/.ogg)', playLink: 'Play link',
    onlyOwner: 'Only the owner picks the record on this phonograph.', plays: '%d plays', by: 'by %s', fixed: 'fixed', empty: 'No records in the library yet.',
    aTitle: 'Music · Central', aSub: 'Record library, phonographs on the map and settings', tLib: 'Library', tPhonos: 'Phonographs', tSet: 'Settings', tLog: 'Log',
    libTip: 'Files in html/music/ (e.g. music/waltz.mp3) or a direct https link. Only use music you have the rights to.', newTrack: 'New record', title: 'Title', artist: 'Artist', genre: 'Genre', file: 'File or link',
    save: 'Save', del: 'Delete', sure: 'Click again', phTip: 'Every placed phonograph. Fixed ones (saloon, theater) anyone can use.', placeFixed: 'Place a fixed phonograph', label: 'Place name', owner: 'Owner', playing: 'playing',
    setTip: 'Apply right away for everyone.', sRange: 'Default range (m)', sMaxRange: 'Max range (m)', sWindOn: 'Needs winding', sWindMin: 'Minutes per wind', sWindMax: 'Max spring (min)', sMinigame: 'Winding minigame',
    sCustom: 'Allow own links', sMaxPer: 'Phonographs per character', when: 'When', who: 'Who', action: 'Action', info: 'Detail', saved: 'Saved.' },
};
const S = { lang: 'pt', kind: null, d: null, tab: null, genre: null, q: '', track: null, openedAt: 0 };
const t = (k, ...a) => { let s = (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };
const dtt = (ts) => ts ? new Date(ts * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR') : '—';
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', () => { if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
function head(icon, title, sub) {
  return `<div class="head"><div class="sticker">${ic(icon)}</div><div class="tt"><h1>${esc(title)}</h1><p>${esc(sub)}</p></div>
    <button class="hb" id="lg">${S.lang === 'pt' ? 'EN' : 'PT'}</button><button class="hb" id="cl">${ic('x')}</button></div>`;
}
function tabs(list) { return `<div class="tabs">${list.map(([id, icon, lbl, n]) => `<button class="tab ${S.tab === id ? 'on' : ''}" data-tab="${id}">${ic(icon)}${esc(lbl)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div>`; }
function wire() {
  $('#cl').onclick = () => post('close');
  $('#lg').onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); };
  $$('[data-tab]').forEach((b) => { b.onclick = () => { S.tab = b.dataset.tab; render(); }; });
}
const tog = (id, on, lbl) => `<label class="toggle ${on ? 'on' : ''}" data-tog="${id}"><span></span>${esc(lbl)}</label>`;
const hue = (s) => { let h = 0; for (const c of String(s)) h = (h * 31 + c.charCodeAt(0)) % 360; return h; };
const sleeve = (tr) => `<div class="sleeve" style="--h:${hue(tr.genre || tr.title)}"><div class="vin"><i></i></div><span>${esc((tr.genre || 'Record').slice(0, 10))}</span></div>`;

/* ------------------------------------------------------------------ fonógrafo do jogador */
function phonoView() {
  const d = S.d; const p = d.phono; const playing = !!p.url;
  const windMin = p.wind != null ? Math.max(0, (p.wind - (Date.now() - S.openedAt) / 1000) / 60) : null;
  const windPct = windMin != null ? Math.min(100, Math.round(100 * windMin / Math.max(1, d.set.windMax))) : 0;
  const genres = [...new Set(d.tracks.map((x) => x.genre).filter(Boolean))];
  const list = d.tracks.filter((x) => (!S.genre || x.genre === S.genre) && (!S.q || (x.title + ' ' + x.artist).toLowerCase().includes(S.q.toLowerCase())));
  $('#root').innerHTML = `<div class="panel phono">${head('horn', p.label || t('phono'), t('sub'))}
    <div class="pcols"><div class="col deck">
      <div class="turn ${playing ? 'spin' : ''}"><div class="plate"><div class="rec ${p.title ? '' : 'idle'}" style="--h:${hue(p.title || 'x')}"><div class="lab"><b>${esc(p.title || '')}</b><small>${esc(p.artist || '')}</small></div></div></div><i class="arm ${playing ? 'on' : ''}"></i></div>
      <div class="np"><small>${esc(playing ? t('now') : t('idle'))}</small><b>${esc(p.title || '—')}</b>${p.artist ? `<span>${esc(t('by', p.artist))}</span>` : ''}</div>
      ${d.set.windOn ? `<div class="spring"><div class="row sp"><span class="lbl">${ic('key')}${esc(t('wind'))}</span><b>${windMin != null && windMin > 0 ? esc(t('minLeft', windMin.toFixed(1))) : esc(t('noWind'))}</b></div>
        <div class="coils">${Array.from({ length: 12 }, (_, i) => `<i class="${i < Math.round(windPct / 100 * 12) ? 'on' : ''}"></i>`).join('')}</div><p class="note">${esc(t('windTip'))}</p></div>` : ''}
      ${d.mine ? `<label class="f"><span class="fl">${ic('vol')} ${esc(t('volume'))} · <span id="vV">${Math.round(p.volume * 100)}%</span></span><input type="range" id="vol" min="0" max="100" value="${Math.round(p.volume * 100)}"></label>
        <label class="f"><span class="fl">${ic('ring')} ${esc(t('range'))} · <span id="rV">${Math.round(p.range)} m</span></span><input type="range" id="rng" min="4" max="${d.set.maxRange}" value="${Math.round(p.range)}"></label>
        <button class="btn g full" id="stop" ${playing ? '' : 'disabled'}>${ic('stop')}${esc(t('stop'))}</button>` : `<p class="note">${esc(t('onlyOwner'))}</p>`}
    </div><div class="col">
      <div class="row"><div class="srch">${ic('search')}<input class="inp" id="q" placeholder="${esc(t('search'))}" value="${esc(S.q)}"></div></div>
      <div class="chips"><button class="chip ${!S.genre ? 'on' : ''}" data-g="">${esc(t('all'))}</button>${genres.map((g) => `<button class="chip ${S.genre === g ? 'on' : ''}" data-g="${esc(g)}">${esc(g)}</button>`).join('')}</div>
      ${list.length ? `<div class="shelf">${list.map((x) => `<div class="tr ${p.title === x.title && playing ? 'on' : ''}">${sleeve(x)}<div class="nm"><b>${esc(x.title)}</b><small>${esc(x.artist || '')}${x.genre ? ' · ' + esc(x.genre) : ''}</small></div>
        ${d.mine ? `<button class="btn w sm" data-play="${x.id}">${ic('play')}${esc(t('play'))}</button>` : ''}</div>`).join('')}</div>` : `<div class="empty">${esc(t('empty'))}</div>`}
      ${d.custom && d.mine ? `<div class="row"><input class="inp" id="url" placeholder="${esc(t('custom'))}" style="flex:1"><button class="btn g" id="playUrl">${ic('link')}${esc(t('playLink'))}</button></div>` : ''}
    </div></div></div>`;
  wire();
  const id = p.id; const upd = (r) => { if (r) { S.d = r; S.openedAt = Date.now(); render(); } };
  $$('[data-play]').forEach((b) => { b.onclick = async () => upd(await call('gm:play', id, Number(b.dataset.play))); });
  $$('[data-g]').forEach((b) => { b.onclick = () => { S.genre = b.dataset.g || null; render(); }; });
  const q = $('#q'); if (q) q.oninput = () => { S.q = q.value; const pos = q.selectionStart; render(); const n = $('#q'); n.focus(); n.setSelectionRange(pos, pos); };
  const st = $('#stop'); if (st) st.onclick = async () => upd(await call('gm:stop', id));
  const pu = $('#playUrl'); if (pu) pu.onclick = async () => upd(await call('gm:play', id, null, $('#url').value.trim()));
  let tm; const tune = () => { clearTimeout(tm); tm = setTimeout(async () => { const r = await call('gm:tune', id, Number($('#vol').value) / 100, Number($('#rng').value)); if (r) S.d = r; }, 350); };
  const v = $('#vol'); if (v) v.oninput = () => { $('#vV').textContent = v.value + '%'; tune(); };
  const r = $('#rng'); if (r) r.oninput = () => { $('#rV').textContent = r.value + ' m'; tune(); };
}

/* ------------------------------------------------------------------ central da staff */
function adminView() {
  const d = S.d; let body = '';
  const upd = (r) => { if (r) { S.d = r; toast(t('saved')); render(); } };
  if (S.tab === 'lib') {
    const tr = S.track || { title: '', artist: '', genre: d.genres[0] || '', file: 'music/' };
    body = `<p class="note">${esc(t('libTip'))}</p><div class="cols2"><div class="col"><div class="card formc"><h3>${esc(tr.id ? tr.title : t('newTrack'))}</h3>
      <label class="f">${esc(t('title'))}<input class="inp" id="tT" value="${esc(tr.title)}" maxlength="80"></label>
      <label class="f">${esc(t('artist'))}<input class="inp" id="tA" value="${esc(tr.artist)}" maxlength="80"></label>
      <label class="f">${esc(t('genre'))}<select class="inp" id="tG">${d.genres.map((g) => `<option ${g === tr.genre ? 'selected' : ''}>${esc(g)}</option>`).join('')}</select></label>
      <label class="f">${esc(t('file'))}<input class="inp" id="tF" value="${esc(tr.file)}" maxlength="255"></label>
      <div class="row">${tr.id ? `<button class="btn o sm" id="tNew">${ic('plus')}${esc(t('newTrack'))}</button>` : ''}</div>
      <button class="btn w" id="tSave">${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.tracks.length ? d.tracks.map((x) => `<div class="li ${S.track && S.track.id === x.id ? 'on' : ''}" data-tr="${x.id}">${sleeve(x)}<div class="nm"><b>${esc(x.title)}</b><small>${esc(x.artist)} · ${esc(x.file)}</small></div>
        <span class="tag">${esc(t('plays', x.plays || 0))}</span><button class="btn g sm" data-del-tr="${x.id}">${ic('trash')}</button></div>`).join('') : `<div class="empty">${esc(t('empty'))}</div>`}</div></div>`;
  } else if (S.tab === 'phonos') {
    body = `<p class="note">${esc(t('phTip'))}</p><div class="row"><input class="inp" id="fxL" placeholder="${esc(t('label'))}" style="max-width:18rem"><button class="btn w" id="fx">${ic('pin')}${esc(t('placeFixed'))}</button></div>
      <table class="t"><thead><tr><th>#</th><th>${esc(t('label'))}</th><th>${esc(t('owner'))}</th><th>${esc(t('now'))}</th><th></th></tr></thead><tbody>
      ${d.phonos.map((p) => `<tr><td>${p.id}</td><td><b>${esc(p.label || t('phono'))}</b> ${p.fixed ? `<span class="tag w">${esc(t('fixed'))}</span>` : ''}<br><small class="muted">${p.x.toFixed(0)}, ${p.y.toFixed(0)}</small></td><td>${esc(p.owner || '—')}</td>
        <td>${p.playing ? `<span class="tag o">${esc(t('playing'))}</span> ${esc(p.title || '')}` : '—'}</td>
        <td class="acts"><button class="btn g sm" data-tp="${p.id}">${ic('tp')}</button><button class="btn g sm" data-stop="${p.id}" ${p.playing ? '' : 'disabled'}>${ic('stop')}</button><button class="btn g sm" data-del-ph="${p.id}">${ic('trash')}</button></td></tr>`).join('')}</tbody></table>`;
  } else if (S.tab === 'set') {
    const s = d.set;
    body = `<p class="note">${esc(t('setTip'))}</p><div class="card formc">${tog('windOn', s.windOn, t('sWindOn'))}${tog('minigame', s.minigame, t('sMinigame'))}${tog('customUrl', s.customUrl, t('sCustom'))}
      <div class="g3"><label class="f">${esc(t('sRange'))}<input class="inp" id="s_range" type="number" value="${s.range}"></label><label class="f">${esc(t('sMaxRange'))}<input class="inp" id="s_maxRange" type="number" value="${s.maxRange}"></label>
      <label class="f">${esc(t('sMaxPer'))}<input class="inp" id="s_maxPer" type="number" value="${s.maxPer}"></label><label class="f">${esc(t('sWindMin'))}<input class="inp" id="s_windMin" type="number" value="${s.windMin}"></label>
      <label class="f">${esc(t('sWindMax'))}<input class="inp" id="s_windMax" type="number" value="${s.windMax}"></label></div>
      <button class="btn w" id="sSave" style="align-self:flex-start">${ic('save')}${esc(t('save'))}</button></div>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>
      ${d.log.map((l) => `<tr><td>${esc(dtt(l.at))}</td><td>${esc(l.who)}</td><td><span class="tag">${esc(l.action)}</span></td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table>`;
  }
  $('#root').innerHTML = `<div class="panel admin">${head('disc', t('aTitle'), t('aSub'))}
    ${tabs([['lib', 'lib', t('tLib'), d.tracks.length], ['phonos', 'horn', t('tPhonos'), d.phonos.length], ['set', 'cog', t('tSet')], ['log', 'list', t('tLog')]])}
    <div class="body">${body}</div></div>`;
  wire();
  const col = () => ({ title: $('#tT').value, artist: $('#tA').value, genre: $('#tG').value, file: $('#tF').value.trim() });
  const ts = $('#tSave'); if (ts) ts.onclick = async () => { const r = await call('gm:trackSave', Object.assign({}, S.track || {}, col())); if (r) { S.track = null; upd(r); } };
  const tn = $('#tNew'); if (tn) tn.onclick = () => { S.track = null; render(); };
  $$('[data-tr]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.track = Object.assign({}, d.tracks.find((x) => x.id === Number(el.dataset.tr))); render(); }; });
  $$('[data-del-tr]').forEach((b) => twoClick(b, async () => upd(await call('gm:trackDel', Number(b.dataset.delTr)))));
  const fx = $('#fx'); if (fx) fx.onclick = () => post('placeFixed', { label: $('#fxL').value.trim() });
  $$('[data-tp]').forEach((b) => { b.onclick = () => post('tp', d.phonos.find((p) => p.id === Number(b.dataset.tp))); });
  $$('[data-stop]').forEach((b) => { b.onclick = async () => upd(await call('gm:phonoStop', Number(b.dataset.stop))); });
  $$('[data-del-ph]').forEach((b) => twoClick(b, async () => upd(await call('gm:phonoDel', Number(b.dataset.delPh)))));
  $$('[data-tog]').forEach((el) => { el.onclick = () => { S.d.set[el.dataset.tog] = !S.d.set[el.dataset.tog]; el.classList.toggle('on'); }; });
  const ss = $('#sSave'); if (ss) ss.onclick = async () => { ['range', 'maxRange', 'maxPer', 'windMin', 'windMax'].forEach((k) => { S.d.set[k] = Number($('#s_' + k).value); }); upd(await call('gm:setSave', S.d.set)); };
}

function render() { if (S.kind === 'phono') phonoView(); else if (S.kind === 'admin') adminView(); }

/* ------------------------------------------------------------------ motor de som */
const AU = {};
function audio(list) {
  const keep = {};
  (list || []).forEach((s) => {
    keep[s.id] = true;
    let a = AU[s.id];
    if (!a || a.dataset.url !== s.url) {
      if (a) { a.pause(); a.src = ''; }
      a = new Audio(); a.dataset.url = s.url; a.preload = 'auto'; a.loop = false;
      a.src = /^https?:/.test(s.url) ? s.url : s.url; AU[s.id] = a;
      a.addEventListener('loadedmetadata', () => { try { a.currentTime = Math.min(s.pos, Math.max(0, (a.duration || 1e9) - 0.5)); } catch (e) {} a.play().catch(() => {}); });
    } else if (a.readyState >= 1) {
      const target = a.duration ? Math.min(s.pos, a.duration) : s.pos;
      if (!a.ended && Math.abs(a.currentTime - target) > 2.5 && target < (a.duration || 1e9)) { try { a.currentTime = target; } catch (e) {} }
      if (a.paused && !a.ended) a.play().catch(() => {});
    }
    a.volume = Math.max(0, Math.min(1, s.vol));
    a.playbackRate = s.rate || 1; a.preservesPitch = false; a.mozPreservesPitch = false; a.webkitPreservesPitch = false;
  });
  Object.keys(AU).forEach((id) => { if (!keep[id]) { AU[id].pause(); AU[id].src = ''; delete AU[id]; } });
}

window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') {
    S.kind = m.kind; S.d = m.data; S.lang = m.lang || 'pt'; S.track = null; S.genre = null; S.q = ''; S.openedAt = Date.now();
    S.tab = m.kind === 'admin' ? 'lib' : null;
    document.body.classList.remove('hid'); render();
  } else if (m.action === 'close') { S.kind = null; document.body.classList.add('hid'); $('#root').innerHTML = ''; }
  else if (m.action === 'phono' && S.kind === 'phono' && S.d && S.d.phono.id === m.phono.id) { S.d.phono = m.phono; S.openedAt = Date.now(); render(); }
  else if (m.action === 'audio') audio(m.list);
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.kind) post('close'); });
