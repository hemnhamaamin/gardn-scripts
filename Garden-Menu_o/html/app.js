// ============================================================================
//  Garden Menu · NUI (menu de pausa no padrão Garden)
// ============================================================================
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Menu';
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => ({}));
const S = { lang: 'pt', d: {}, cfg: {}, cur: 0, ed: null, confirm: false, tick: null };
const L = (o) => (o && typeof o === 'object') ? (o[S.lang] || o.pt || o.en || '') : (o || '');
const money = (v) => '$' + Number(v || 0).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const pad = (n) => String(n).padStart(2, '0');

const IC = {
  play: '<path d="M7 4v16l13-8z"/>', map: '<path d="M9 4 3 6v14l6-2 6 2 6-2V4l-6 2-6-2Z"/><path d="M9 4v14M15 6v14"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.4 3.6-8 8-8s8 3.6 8 8"/>', news: '<path d="M4 5h13v14H6a2 2 0 0 1-2-2z"/><path d="M17 9h3v8a2 2 0 0 1-2 2M8 9h5M8 13h5"/>',
  keys: '<rect x="2" y="6" width="20" height="12" rx="2"/><path d="M6 10h.01M10 10h.01M14 10h.01M18 10h.01M7 14h10"/>', rules: '<path d="M12 3 4 6v6c0 5 3.4 8 8 9 4.6-1 8-4 8-9V6z"/><path d="m9 12 2 2 4-4"/>',
  link: '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>',
  gear: '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M4.2 4.2l2.1 2.1M17.7 17.7l2.1 2.1M2 12h3M19 12h3M4.2 19.8l2.1-2.1M17.7 6.3l2.1-2.1"/>',
  quit: '<path d="M14 4h5v16h-5M10 12h9M7 8l-4 4 4 4"/>', arrow: '<path d="M5 12h14M13 6l6 6-6 6"/>', clock: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
  sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4 12H2M22 12h-2M5 5l1.5 1.5M17.5 17.5 19 19M5 19l1.5-1.5M17.5 6.5 19 5"/>',
  users: '<circle cx="9" cy="8" r="3.5"/><path d="M2 20c0-3.9 3.1-7 7-7s7 3.1 7 7"/><path d="M16 4.5a3.5 3.5 0 0 1 0 7M18 13.5c2.4.8 4 3 4 5.5"/>',
  id: '<rect x="3" y="5" width="18" height="14" rx="2"/><circle cx="9" cy="11" r="2.5"/><path d="M5 17c.5-2 2-3 4-3s3.5 1 4 3M15 10h3M15 14h3"/>',
  cash: '<rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/><path d="M6 12h.01M18 12h.01"/>', bank: '<path d="M3 10 12 4l9 6M5 10v8M9 10v8M15 10v8M19 10v8M3 20h18"/>',
  gold: '<path d="M3 17 6 9h12l3 8z"/><path d="M8 9l1.5-4h5L16 9M3 17h18"/>', blood: '<path d="M12 3s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11Z"/>',
  job: '<rect x="3" y="7" width="18" height="13" rx="2"/><path d="M9 7V5h6v2M3 13h18"/>', star: '<path d="m12 3 2.8 5.7 6.2.9-4.5 4.4 1 6.2L12 17.3 6.5 20.2l1-6.2L3 9.6l6.2-.9z"/>',
  plus: '<path d="M12 5v14M5 12h14"/>', edit: '<path d="M4 20h4L19 9l-4-4L4 16z"/>', trash: '<path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/>', x: '<path d="M6 6l12 12M18 6 6 18"/>',
  check: '<path d="M5 12l4 4 10-10"/>', copy: '<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>',
  discord: '<path d="M8 8c2.5-1 5.5-1 8 0M7.5 16.5c3 1.3 6 1.3 9 0"/><path d="M5 17c-1-3-1-7 1-10 1.5-.7 3-1.1 4.2-1.2M19 17c1-3 1-7-1-10-1.5-.7-3-1.1-4.2-1.2"/><circle cx="9.5" cy="12.5" r="1"/><circle cx="14.5" cy="12.5" r="1"/>',
  store: '<path d="M4 9h16l-1 11H5z"/><path d="M8 9V7a4 4 0 0 1 8 0v2"/>', globe: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.5 3 2.5 15 0 18M12 3c-2.5 3-2.5 15 0 18"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.star}</svg>`;
const MI = { resume: 'play', map: 'map', player: 'user', news: 'news', keys: 'keys', rules: 'rules', links: 'link', settings: 'gear', quit: 'quit' };
const TAGC = { novo: 'cy', ajuste: 'ok', evento: 'gold', aviso: 'warn' };

const T = {
  pt: {
    resume: 'Continuar', resumeS: 'Voltar para a cidade', map: 'Mapa', mapS: 'O mapa do jogo', player: 'Jogador', playerS: 'Seu personagem e carteira',
    news: 'Novidades', newsS: 'O que mudou na cidade', keys: 'Teclas', keysS: 'Atalhos do servidor', rules: 'Regras', rulesS: 'Como a gente joga aqui',
    links: 'Links', linksS: 'Discord, loja e site', settings: 'Configurações', settingsS: 'Vídeo, áudio e controles', quit: 'Sair da cidade', quitS: 'Desconectar do servidor',
    hello: 'Olá, %s', home: 'Pausa', homeS: 'A cidade continua viva enquanto você está aqui.', online: 'online', id: 'ID', session: 'Nesta sessão', gameTime: 'Hora na cidade',
    cash: 'Dinheiro', bank: 'Banco', gold: 'Bufunfas', blood: 'Dinheiro sujo', job: 'Emprego', gang: 'Bando', onduty: 'em serviço', offduty: 'fora de serviço',
    latest: 'Últimas novidades', noNews: 'Nada de novo por enquanto.', more: 'Ver todas', newPost: 'Nova', edit: 'Editar', del: 'Apagar', delQ: 'Apagar?', save: 'Salvar', cancel: 'Cancelar',
    title: 'Título', text: 'Texto', by: 'por %s', tags: { novo: 'Novo', ajuste: 'Ajuste', evento: 'Evento', aviso: 'Aviso' },
    open: 'Abrir', mapTxt: 'Abre o mapa do jogo. Feche com ESC para voltar.', settingsTxt: 'Abre as configurações do jogo: vídeo, áudio, controles e legenda.',
    quitT: 'Sair da cidade?', quitTxt: 'Seu personagem fica salvo onde está. Até a próxima, forasteiro!', quitYes: 'Sair agora', copy: 'Clique para copiar', copied: 'Copiado: %s',
    nav: 'Navegar', select: 'Selecionar', back: 'Continuar', original: 'Menu original do jogo',
  },
  en: {
    resume: 'Resume', resumeS: 'Back to town', map: 'Map', mapS: 'The game map', player: 'Player', playerS: 'Your character and wallet',
    news: 'News', newsS: 'What changed in town', keys: 'Keys', keysS: 'Server shortcuts', rules: 'Rules', rulesS: 'How we play here',
    links: 'Links', linksS: 'Discord, store and website', settings: 'Settings', settingsS: 'Video, audio and controls', quit: 'Leave town', quitS: 'Disconnect from the server',
    hello: 'Hello, %s', home: 'Paused', homeS: 'Town keeps living while you are here.', online: 'online', id: 'ID', session: 'This session', gameTime: 'Town time',
    cash: 'Money', bank: 'Bank', gold: 'Bufunfas', blood: 'Blood money', job: 'Job', gang: 'Gang', onduty: 'on duty', offduty: 'off duty',
    latest: 'Latest news', noNews: 'Nothing new for now.', more: 'See all', newPost: 'New', edit: 'Edit', del: 'Delete', delQ: 'Delete?', save: 'Save', cancel: 'Cancel',
    title: 'Title', text: 'Text', by: 'by %s', tags: { novo: 'New', ajuste: 'Fix', evento: 'Event', aviso: 'Notice' },
    open: 'Open', mapTxt: 'Opens the game map. Close it with ESC to come back.', settingsTxt: 'Opens the game settings: video, audio, controls and subtitles.',
    quitT: 'Leave town?', quitTxt: 'Your character is saved where it stands. See you next time, stranger!', quitYes: 'Leave now', copy: 'Click to copy', copied: 'Copied: %s',
    nav: 'Navigate', select: 'Select', back: 'Resume', original: 'Original game menu',
  },
};
const t = (k, ...a) => { let s = (T[S.lang] || T.pt)[k] ?? k; a.forEach((v) => { s = String(s).replace('%s', v); }); return s; };
const MONTHS = { pt: ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'], en: ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'] };
const dur = (s) => { s = Math.max(0, Math.floor(s)); const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60); return h ? `${h}h ${pad(m)}min` : `${m} min`; };

function toast(msg) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = msg; $('toasts').appendChild(el); setTimeout(() => el.remove(), 2600); }
function copy(txt) { const ta = document.createElement('textarea'); ta.value = txt; document.body.appendChild(ta); ta.select(); try { document.execCommand('copy'); } catch (e) { } ta.remove(); toast(t('copied', txt)); }

// ---------------------------------------------------------------------------- estrutura
const items = () => (S.cfg.menu || []).filter((m) => T.pt[m.id] !== undefined);
function renderTop() {
  $('sname').textContent = L(S.cfg.name); $('stag').textContent = L(S.cfg.tagline);
  const d = S.d;
  $('chips').innerHTML = `<span class="chip">${ic('sun')}${esc(t('gameTime'))} <b>${pad(d.hour || 0)}:${pad(d.minute || 0)}</b></span>
    <span class="chip">${ic('users')}<b>${d.online || 1}</b>/${d.max || 48} ${esc(t('online'))}</span>
    <span class="chip">${ic('id')}${esc(t('id'))} <b>${d.id || 0}</b></span>
    <span class="chip">${ic('clock')}${esc(t('session'))} <b id="sess">${dur(d.session || 0)}</b></span>
    <button class="hb" id="lang">${S.lang.toUpperCase()}</button>`;
  $('lang').onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); renderAll(); };
}
function renderSide() {
  const list = items();
  $('side').innerHTML = list.map((m, i) => `${m.id === 'settings' || m.id === 'quit' ? (list[i - 1] && list[i - 1].id !== 'settings' ? '<div class="sep"></div>' : '') : ''}
    <button class="mi${i === S.cur ? ' on' : ''}${m.id === 'quit' ? ' quit' : ''}" data-i="${i}" style="animation-delay:${i * 35}ms"><span class="ti">${ic(MI[m.id])}</span>
    <span><b>${esc(t(m.id))}</b><small>${esc(t(m.id + 'S'))}</small></span><span class="go">${ic('arrow')}</span></button>`).join('');
  $('side').querySelectorAll('.mi').forEach((b) => {
    b.onmouseenter = () => { const i = Number(b.dataset.i); if (i !== S.cur) { S.cur = i; S.confirm = false; markSide(); renderStage(); } };
    b.onclick = () => { S.cur = Number(b.dataset.i); activate(); };
  });
}
function markSide() { $('side').querySelectorAll('.mi').forEach((b) => b.classList.toggle('on', Number(b.dataset.i) === S.cur)); }
function renderFoot() {
  $('foot').innerHTML = `<span><kbd>↑</kbd><kbd>↓</kbd>${esc(t('nav'))}</span><span><kbd>ENTER</kbd>${esc(t('select'))}</span><span><kbd>ESC</kbd>${esc(t('back'))}</span>
    <button class="orig" id="orig"><span><kbd>SHIFT</kbd>+<kbd>ESC</kbd>${esc(t('original'))}</span></button>`;
  $('orig').onclick = () => post('action', { id: 'original' });
}
function renderAll() { renderTop(); renderSide(); renderStage(); renderFoot(); }

// ---------------------------------------------------------------------------- palco
const H2 = (k, sub) => `<div class="h2"><h2>${esc(k)}</h2><p>${esc(sub || '')}</p></div>`;
function playerCard() {
  const d = S.d, ini = (d.name || '?').split(' ').map((w) => w[0]).slice(0, 2).join('').toUpperCase();
  return `<div class="pcard"><span class="av">${esc(ini)}</span><div><h2>${esc(d.name || '')}</h2><div class="tags">
      ${d.job ? `<span class="tag cy">${ic('job')}${esc(d.job)}${d.grade ? ' · ' + esc(d.grade) : ''}</span>` : ''}
      ${d.job ? `<span class="tag ${d.onduty ? 'ok' : ''}">${esc(t(d.onduty ? 'onduty' : 'offduty'))}</span>` : ''}
      ${d.gang ? `<span class="tag red">${esc(t('gang'))} · ${esc(d.gang)}</span>` : ''}</div></div>
    <div class="idbox"><small>${esc(t('id'))}</small><b>${d.id || 0}</b>${d.cid ? `<span>${esc(d.cid)}</span>` : ''}</div></div>`;
}
function wallet() {
  const d = S.d, cards = [['cash', d.cash, money(d.cash)], ['bank', d.bank, money(d.bank)]];
  if (d.gold !== undefined && d.gold !== null) cards.push(['gold', d.gold, Number(d.gold).toLocaleString()]);
  if (d.blood) cards.push(['blood', d.blood, money(d.blood)]);
  return `<div class="grid g${cards.length}">${cards.map(([k, , v]) => `<div class="stat ${k}"><small>${ic(k)}${esc(t(k))}</small><b>${esc(v)}</b></div>`).join('')}</div>`;
}
function newsItem(n, admin) {
  const dt = new Date((n.at || 0) * 1000);
  return `<div class="nw"><div class="nd"><b>${pad(dt.getDate())}</b><small>${MONTHS[S.lang][dt.getMonth()] || ''}</small></div>
    <div><h4><span class="tag ${TAGC[n.tag] || 'cy'}">${esc((T[S.lang].tags || {})[n.tag] || n.tag)}</span>${esc(n.title)}</h4><p>${esc(n.text)}</p>${n.author ? `<div class="by">${esc(t('by', n.author))}</div>` : ''}</div>
    ${admin ? `<div class="acts"><button class="ib" data-ne="${n.id}" title="${esc(t('edit'))}">${ic('edit')}</button><button class="ib red" data-nd="${n.id}" title="${esc(t('del'))}">${ic('trash')}</button></div>` : '<span></span>'}</div>`;
}
function renderStage() {
  const m = items()[S.cur] || {}, el = $('stage'), d = S.d;
  if (m.id === 'resume' || !m.id) {
    el.innerHTML = H2(t('hello', (d.name || '').split(' ')[0] || ''), t('homeS')) + playerCard() + wallet() +
      `<div class="card"><h3>${ic('news')}${esc(t('latest'))}</h3><div class="news">${(d.news || []).slice(0, 2).map((n) => newsItem(n, false)).join('') || `<p class="muted sm">${esc(t('noNews'))}</p>`}</div></div>`;
  } else if (m.id === 'player') {
    el.innerHTML = H2(t('player'), t('playerS')) + playerCard() + wallet() +
      `<div class="grid g3"><div class="stat"><small>${ic('sun')}${esc(t('gameTime'))}</small><b>${pad(d.hour || 0)}:${pad(d.minute || 0)}</b></div>
       <div class="stat"><small>${ic('clock')}${esc(t('session'))}</small><b>${dur(d.session || 0)}</b></div>
       <div class="stat"><small>${ic('users')}${esc(t('online'))}</small><b>${d.online || 1}<span class="muted" style="font-size:1rem"> / ${d.max || 48}</span></b></div></div>`;
  } else if (m.id === 'news') {
    const ed = S.ed;
    el.innerHTML = `<div class="row">${H2(t('news'), t('newsS'))}<span class="grow"></span>${d.admin && !ed ? `<button class="btn cy" id="nNew">${ic('plus')}${esc(t('newPost'))}</button>` : ''}</div>
      ${ed ? `<div class="card ed"><h3>${ic('edit')}${esc(ed.id ? t('edit') : t('newPost'))}</h3>
        <div class="seg" id="nTag">${Object.keys(TAGC).map((k) => `<button data-tg="${k}" class="${ed.tag === k ? 'on' : ''}">${esc(T[S.lang].tags[k])}</button>`).join('')}</div>
        <input class="inp" id="nTitle" maxlength="90" placeholder="${esc(t('title'))}" value="${esc(ed.title || '')}">
        <textarea class="inp" id="nText" maxlength="600" placeholder="${esc(t('text'))}">${esc(ed.text || '')}</textarea>
        <div class="row"><span class="grow"></span><button class="btn" id="nCancel">${esc(t('cancel'))}</button><button class="btn cy" id="nSave">${ic('check')}${esc(t('save'))}</button></div></div>` : ''}
      <div class="news">${(d.news || []).map((n) => newsItem(n, d.admin)).join('') || `<div class="card"><p class="muted">${esc(t('noNews'))}</p></div>`}</div>`;
    if ($('nNew')) $('nNew').onclick = () => { S.ed = { tag: 'novo', title: '', text: '' }; renderStage(); setTimeout(() => $('nTitle') && $('nTitle').focus(), 30); };
    el.querySelectorAll('[data-ne]').forEach((b) => b.onclick = () => { const n = d.news.find((x) => x.id === Number(b.dataset.ne)); if (n) { S.ed = Object.assign({}, n); renderStage(); } });
    el.querySelectorAll('[data-nd]').forEach((b) => b.onclick = async () => {
      if (!b.dataset.armed) { b.dataset.armed = 1; b.innerHTML = ic('check'); b.title = t('delQ'); setTimeout(() => { if (b.isConnected) { delete b.dataset.armed; b.innerHTML = ic('trash'); } }, 2500); return; }
      const r = await post('newsDel', { id: Number(b.dataset.nd) }); if (Array.isArray(r)) { d.news = r; renderStage(); }
    });
    el.querySelectorAll('[data-tg]').forEach((b) => b.onclick = () => { S.ed.title = $('nTitle').value; S.ed.text = $('nText').value; S.ed.tag = b.dataset.tg; renderStage(); });
    if ($('nCancel')) $('nCancel').onclick = () => { S.ed = null; renderStage(); };
    if ($('nSave')) $('nSave').onclick = async () => {
      const r = await post('newsSave', { id: S.ed.id, tag: S.ed.tag, title: $('nTitle').value, text: $('nText').value });
      if (Array.isArray(r)) { d.news = r; S.ed = null; renderStage(); }
    };
  } else if (m.id === 'keys') {
    el.innerHTML = H2(t('keys'), t('keysS')) + `<div class="kgrid">${(S.cfg.keys || []).map((c) => `<div class="card"><h3>${ic('keys')}${esc(L(c.cat))}</h3><div class="kl">
      ${(c.list || []).map((k) => `<div class="kr"><kbd>${esc(k.key)}</kbd><span>${esc(L(k.label))}</span></div>`).join('')}</div></div>`).join('')}</div>`;
  } else if (m.id === 'rules') {
    el.innerHTML = H2(t('rules'), t('rulesS')) + `<div class="rules">${(S.cfg.rules || []).map((r) => `<div class="rl"><div><b>${esc(L(r.title))}</b><p>${esc(L(r.text))}</p></div></div>`).join('')}</div>`;
  } else if (m.id === 'links') {
    el.innerHTML = H2(t('links'), t('linksS')) + `<div class="news">${(S.cfg.links || []).map((l, i) => `<button class="lk" data-l="${i}"><span class="ti">${ic(l.icon || 'link')}</span>
      <span><b>${esc(L(l.label))}</b><small>${esc(L(l.text))}</small><code>${esc(l.url)}</code></span><span class="cp">${ic('copy')}${esc(t('copy'))}</span></button>`).join('')}</div>`;
    el.querySelectorAll('[data-l]').forEach((b) => b.onclick = () => copy(S.cfg.links[Number(b.dataset.l)].url));
  } else if (m.id === 'map' || m.id === 'settings') {
    el.innerHTML = H2(t(m.id), t(m.id + 'S')) + `<div class="hero"><span class="hico">${ic(MI[m.id])}</span><div><h2>${esc(t(m.id))}</h2><p>${esc(t(m.id + 'Txt'))}</p>
      <button class="btn cy big" id="go">${ic('arrow')}${esc(t('open'))}</button></div></div>`;
    $('go').onclick = activate;
  } else if (m.id === 'quit') {
    el.innerHTML = H2(t('quit'), t('quitS')) + `<div class="hero danger"><span class="hico">${ic("quit")}</span><div><h2>${esc(t('quitT'))}</h2><p>${esc(t('quitTxt'))}</p>
      <div class="row"><button class="btn red big" id="qYes">${ic('quit')}${esc(t('quitYes'))}</button><button class="btn big" id="qNo">${esc(t('cancel'))}</button></div></div></div>`;
    $('qYes').onclick = () => post('action', { id: 'quit' });
    $('qNo').onclick = () => { S.cur = 0; markSide(); renderStage(); };
  }
}

// ---------------------------------------------------------------------------- ações
function activate() {
  const m = items()[S.cur]; if (!m) return;
  if (m.id === 'resume') return close();
  if (m.native) return post('action', { id: m.id, native: m.native });
  if (m.id === 'quit') { if (S.confirm) return post('action', { id: 'quit' }); S.confirm = true; }
  markSide(); renderStage();
}
function close() {
  if ($('app').hidden) return;
  $('app').classList.add('out');
  clearInterval(S.tick);
  setTimeout(() => { $('app').hidden = true; $('app').classList.remove('out'); }, 240);
  post('close');
}

window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') {
    S.lang = m.lang || S.lang; S.d = m.data || {}; S.cfg = m.cfg || {}; S.cur = 0; S.ed = null; S.confirm = false;
    $('app').classList.remove('out'); $('app').hidden = false;
    renderAll();
    clearInterval(S.tick);
    S.tick = setInterval(() => { S.d.session = (S.d.session || 0) + 1; const s = $('sess'); if (s) s.textContent = dur(S.d.session); }, 1000);
  } else if (m.action === 'close') {
    clearInterval(S.tick); $('app').hidden = true;
  }
});
window.addEventListener('keydown', (e) => {
  if ($('app').hidden) return;
  const typing = ['INPUT', 'TEXTAREA'].includes((document.activeElement || {}).tagName);
  if (e.key === 'Escape') { e.preventDefault(); if (S.ed) { S.ed = null; renderStage(); return; } close(); return; }
  if (typing) return;
  const n = items().length;
  if (e.key === 'ArrowDown' || e.key === 's') { S.cur = (S.cur + 1) % n; S.confirm = false; markSide(); renderStage(); }
  else if (e.key === 'ArrowUp' || e.key === 'w') { S.cur = (S.cur - 1 + n) % n; S.confirm = false; markSide(); renderStage(); }
  else if (e.key === 'Enter') activate();
});
