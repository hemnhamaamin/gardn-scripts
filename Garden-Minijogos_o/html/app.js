'use strict';
/* Garden Mini-jogos · central da staff (jogos, presets, estações, registro) + ponte dos minijogos */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Minijogos';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const GI = {
  lockpick: '<path d="M4 20 14 10"/><circle cx="17" cy="7" r="4"/><path d="M8 16l2 2"/>', safe: '<rect x="3" y="4" width="18" height="16" rx="2"/><circle cx="12" cy="12" r="4"/><path d="M12 8v1M16 12h-1"/>',
  wires: '<path d="M4 6c6 0 6 12 16 12M4 12h16M4 18c6 0 6-12 16-12"/>', timing: '<rect x="3" y="9" width="18" height="6" rx="3"/><path d="M14 6v12"/>', keys: '<rect x="3" y="7" width="7" height="7" rx="1.5"/><rect x="14" y="7" width="7" height="7" rx="1.5"/><path d="M7 17h10"/>',
  mash: '<path d="M12 3v10M8 9l4 4 4-4"/><path d="M5 17h14v3H5z"/>', hold: '<path d="M8 13V5a2 2 0 0 1 4 0v6M12 11V4a2 2 0 0 1 4 0v8M16 12V8a2 2 0 0 1 4 0v6a7 7 0 0 1-7 7h-1a7 7 0 0 1-6-4l-2-4a2 2 0 0 1 3-2l1 2"/>',
  memory: '<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/>',
  circle: '<circle cx="12" cy="12" r="9"/><path d="M12 12 18 6"/><path d="M15 3.5a9 9 0 0 1 5.5 5.5"/>', balance: '<path d="M3 17h18"/><path d="M12 17 8 7h8z"/><circle cx="12" cy="5" r="1.5"/>',
};
const IC = { x: '<path d="M18 6 6 18M6 6l12 12"/>', play: '<path d="M7 4v16l13-8z"/>', save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7M8 20v-6h8v6"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>',
  pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>', tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>',
  grid: GI.memory, preset: '<path d="M4 6h10M4 12h16M4 18h7"/><circle cx="17" cy="6" r="2"/><circle cx="14" cy="18" r="2"/>', station: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><path d="M9 9h6"/>', plus: '<path d="M12 5v14M5 12h14"/>', gift: '<path d="M4 12h16v9H4zM3 8h18v4H3zM12 8v13"/>' };
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || GI[n] || IC.grid}</svg>`;
const L = {
  pt: { aTitle: 'Mini-jogos · Central', aSub: '10 minijogos, presets para outros scripts e estações no mapa', tGames: 'Jogos', tPre: 'Presets', tSt: 'Estações', tLog: 'Registro',
    gamesTip: 'Teste cada minijogo na dificuldade que quiser. Outros scripts usam: exports[\'Garden-Minijogos\']:Play(\'jogo\' ou \'preset\', opções).', diff: 'Dificuldade', test: 'Testar', time: 'Tempo (s)',
    preTip: 'Preset = um minijogo com nome, dificuldade, tempo e texto. Chame pelo nome em qualquer script.', newPre: 'Novo preset', name: 'Nome (sem espaço)', game: 'Jogo', label: 'Texto na tela (PT)', labelEn: 'Texto na tela (EN)',
    stTip: 'Estação = ponto no mapa com ALT: roda um preset e dá recompensa (dinheiro e itens com chance). Pode exigir e gastar um item.', newSt: 'Nova estação', title: 'Nome no ALT', preset: 'Preset', cooldown: 'Espera (s)',
    reward: 'Recompensa', money: 'Dinheiro', items: 'Itens (item:qtd:chance%, separados por vírgula)', need: 'Item exigido', consume: 'Gasta o item se errar', jobs: 'Só para jobs (vírgula)', here: 'Usar minha posição', alert: 'Avisar a polícia ao errar',
    save: 'Salvar', del: 'Apagar', sure: 'Clique de novo', go: 'Ir', uses: '%d usos', ok: '%d% de acerto', when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe', saved: 'Salvo.', fixed: 'config', won: 'Conseguiu', lost: 'Falhou' },
  en: { aTitle: 'Minigames · Central', aSub: '10 minigames, presets for other scripts and map stations', tGames: 'Games', tPre: 'Presets', tSt: 'Stations', tLog: 'Log',
    gamesTip: 'Test each minigame at any difficulty. Other scripts use: exports[\'Garden-Minijogos\']:Play(\'game\' or \'preset\', options).', diff: 'Difficulty', test: 'Test', time: 'Time (s)',
    preTip: 'Preset = a minigame with a name, difficulty, time and text. Call it by name from any script.', newPre: 'New preset', name: 'Name (no spaces)', game: 'Game', label: 'Screen text (PT)', labelEn: 'Screen text (EN)',
    stTip: 'Station = a map point with ALT: runs a preset and gives a reward (money and items with chance). It can require and consume an item.', newSt: 'New station', title: 'ALT name', preset: 'Preset', cooldown: 'Cooldown (s)',
    reward: 'Reward', money: 'Money', items: 'Items (item:qty:chance%, comma separated)', need: 'Required item', consume: 'Consumes the item on fail', jobs: 'Only for jobs (comma)', here: 'Use my position', alert: 'Alert the police on fail',
    save: 'Save', del: 'Delete', sure: 'Click again', go: 'Go', uses: '%d uses', ok: '%d% success', when: 'When', who: 'Who', action: 'Action', info: 'Detail', saved: 'Saved.', fixed: 'config', won: 'Success', lost: 'Failed' },
};
const S = { lang: 'pt', kind: null, d: null, tab: 'games', diff: {}, pre: null, st: null };
const t = (k, ...a) => { let s = (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };
const dtt = (ts) => ts ? new Date(ts * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR') : '—';
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', () => { if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
const gname = (id) => { const g = (S.d.games || []).find((x) => x.id === id); return g ? (S.lang === 'en' ? g.en : g.pt) : id; };
const dots = (n) => `<span class="dots">${Array.from({ length: 5 }, (_, i) => `<i class="${i < n ? 'on' : ''}"></i>`).join('')}</span>`;

function adminView() {
  const d = S.d; let body = '';
  const upd = (r) => { if (r) { S.d = r; toast(t('saved')); render(); } };
  if (S.tab === 'games') {
    body = `<p class="note">${esc(t('gamesTip'))}</p><div class="ggrid">${d.games.map((g) => { const df = S.diff[g.id] || 2; return `<div class="gc"><div class="gic">${ic(g.id)}</div><b>${esc(S.lang === 'en' ? g.en : g.pt)}</b><code>${g.id}</code>
      <div class="row sp"><span class="muted sm">${esc(t('diff'))}</span><div class="seg">${[1, 2, 3, 4, 5].map((n) => `<button class="${n === df ? 'on' : ''}" data-df="${g.id}:${n}">${n}</button>`).join('')}</div></div>
      <button class="btn w sm full" data-test="${g.id}">${ic('play')}${esc(t('test'))}</button></div>`; }).join('')}</div>`;
  } else if (S.tab === 'pre') {
    const p = S.pre || { name: '', game: 'timing', difficulty: 2, time: 20, label_pt: '', label_en: '' };
    body = `<p class="note">${esc(t('preTip'))}</p><div class="cols2"><div class="col"><div class="card formc"><h3>${esc(p.id || p.fixed ? p.name : t('newPre'))}</h3>
      <label class="f">${esc(t('name'))}<input class="inp" id="pN" value="${esc(p.name)}" maxlength="40" ${p.fixed ? 'disabled' : ''}></label>
      <label class="f">${esc(t('game'))}<select class="inp" id="pG">${d.games.map((g) => `<option value="${g.id}" ${g.id === p.game ? 'selected' : ''}>${esc(S.lang === 'en' ? g.en : g.pt)}</option>`).join('')}</select></label>
      <div class="g2"><label class="f">${esc(t('diff'))}<input class="inp" id="pD" type="number" min="1" max="5" value="${p.difficulty}"></label><label class="f">${esc(t('time'))}<input class="inp" id="pT" type="number" value="${p.time}"></label></div>
      <label class="f">${esc(t('label'))}<input class="inp" id="pL" value="${esc(p.label_pt)}" maxlength="60"></label><label class="f">${esc(t('labelEn'))}<input class="inp" id="pE" value="${esc(p.label_en)}" maxlength="60"></label>
      <div class="row"><button class="btn g sm" id="pTry">${ic('play')}${esc(t('test'))}</button>${p.name ? `<button class="btn o sm" id="pNew">${ic('plus')}${esc(t('newPre'))}</button>` : ''}</div>
      ${p.fixed ? '' : `<button class="btn w" id="pSave">${ic('save')}${esc(t('save'))}</button>`}</div></div>
      <div class="col">${d.presets.map((x) => `<div class="li ${S.pre && S.pre.name === x.name ? 'on' : ''}" data-pre="${esc(x.name)}"><span class="gic sm">${ic(x.game)}</span><div class="nm"><b>${esc(x.name)}</b><small>${esc(gname(x.game))} · ${x.time}s · ${esc(S.lang === 'en' ? x.label_en : x.label_pt)}</small></div>
        ${dots(x.difficulty)}${x.fixed ? `<span class="tag o">${esc(t('fixed'))}</span>` : `<button class="btn g sm" data-del-pre="${esc(x.name)}">${ic('trash')}</button>`}</div>`).join('')}</div></div>`;
  } else if (S.tab === 'st') {
    const s = S.st || { title: '', preset: (d.presets[0] || {}).name, cooldown: 600, money: 0, items: '', need: '', consume: true, jobs: '', alert: false };
    body = `<p class="note">${esc(t('stTip'))}</p><div class="cols2"><div class="col"><div class="card formc"><h3>${esc(s.id ? s.title : t('newSt'))}</h3>
      <label class="f">${esc(t('title'))}<input class="inp" id="sT" value="${esc(s.title)}" maxlength="50"></label>
      <div class="g2"><label class="f">${esc(t('preset'))}<select class="inp" id="sP">${d.presets.map((x) => `<option ${x.name === s.preset ? 'selected' : ''}>${esc(x.name)}</option>`).join('')}</select></label><label class="f">${esc(t('cooldown'))}<input class="inp" id="sC" type="number" value="${s.cooldown}"></label></div>
      <h3>${esc(t('reward'))}</h3><label class="f">${esc(t('money'))}<input class="inp" id="sM" type="number" step="0.01" value="${s.money}"></label>
      <label class="f">${esc(t('items'))}<input class="inp" id="sI" value="${esc(s.items)}" placeholder="gold_nugget:1:50, cent:20:100"></label>
      <div class="g2"><label class="f">${esc(t('need'))}<input class="inp" id="sN" value="${esc(s.need)}" placeholder="lockpick"></label><label class="f">${esc(t('jobs'))}<input class="inp" id="sJ" value="${esc(s.jobs)}"></label></div>
      <label class="toggle ${s.consume ? 'on' : ''}" id="sX"><span></span>${esc(t('consume'))}</label><label class="toggle ${s.alert ? 'on' : ''}" id="sA"><span></span>${esc(t('alert'))}</label>
      <div class="pt">${ic('pin')}<code>${s.x ? `${s.x.toFixed(1)}, ${s.y.toFixed(1)}, ${s.z.toFixed(1)}` : esc(t('here'))}</code></div>
      <div class="row"><button class="btn g sm" id="sHere">${ic('pin')}${esc(t('here'))}</button>${s.id ? `<button class="btn o sm" id="sNew">${ic('plus')}${esc(t('newSt'))}</button>` : ''}</div>
      <button class="btn w" id="sSave">${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.stations.map((x) => `<div class="li ${S.st && S.st.id === x.id ? 'on' : ''}" data-st="${x.id}"><span class="gic sm">${ic(((d.presets.find((p) => p.name === x.preset) || {}).game) || 'station')}</span><div class="nm"><b>${esc(x.title)}</b>
        <small>${esc(x.preset)} · ${x.money > 0 ? d.money + Number(x.money).toFixed(2) + ' · ' : ''}${esc(x.items || '')}${x.need ? ' · ' + esc(x.need) : ''}</small></div><span class="tag">${esc(t('uses', x.uses || 0))}</span><span class="tag o">${esc(t('ok', x.rate || 0))}</span>
        <button class="btn g sm" data-tp="${x.id}">${ic('tp')}</button><button class="btn g sm" data-del-st="${x.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>
      ${d.log.map((l) => `<tr><td>${esc(dtt(l.at))}</td><td>${esc(l.who)}</td><td><span class="tag ${l.action === 'won' ? 'w' : ''}">${esc(t(l.action) || l.action)}</span></td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table>`;
  }
  $('#root').innerHTML = `<div class="panel admin"><div class="head"><div class="sticker">${ic('memory')}</div><div class="tt"><h1>${esc(t('aTitle'))}</h1><p>${esc(t('aSub'))}</p></div>
    <button class="hb" id="lg">${S.lang === 'pt' ? 'EN' : 'PT'}</button><button class="hb" id="cl">${ic('x')}</button></div>
    <div class="tabs">${[['games', 'grid', t('tGames'), d.games.length], ['pre', 'preset', t('tPre'), d.presets.length], ['st', 'station', t('tSt'), d.stations.length], ['log', 'list', t('tLog')]].map(([id, i, l, n]) => `<button class="tab ${S.tab === id ? 'on' : ''}" data-tab="${id}">${ic(i)}${esc(l)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div>
    <div class="body">${body}</div></div>`;
  $('#cl').onclick = () => post('close');
  $('#lg').onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); };
  $$('[data-tab]').forEach((b) => { b.onclick = () => { S.tab = b.dataset.tab; render(); }; });
  $$('[data-df]').forEach((b) => { b.onclick = () => { const [g, n] = b.dataset.df.split(':'); S.diff[g] = Number(n); render(); }; });
  $$('[data-test]').forEach((b) => { b.onclick = () => play(b.dataset.test, { difficulty: S.diff[b.dataset.test] || 2, time: 30, label: gname(b.dataset.test) }); });
  const pcol = () => ({ name: $('#pN').value.trim(), game: $('#pG').value, difficulty: Number($('#pD').value), time: Number($('#pT').value), label_pt: $('#pL').value, label_en: $('#pE').value });
  const ps = $('#pSave'); if (ps) ps.onclick = async () => { const r = await call('mg:presetSave', pcol()); if (r) { S.pre = null; upd(r); } };
  const pt = $('#pTry'); if (pt) pt.onclick = () => { const p = pcol(); play(p.game, { difficulty: p.difficulty, time: p.time, label: S.lang === 'en' ? p.label_en : p.label_pt }); };
  const pn = $('#pNew'); if (pn) pn.onclick = () => { S.pre = null; render(); };
  $$('[data-pre]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.pre = Object.assign({}, d.presets.find((x) => x.name === el.dataset.pre)); render(); }; });
  $$('[data-del-pre]').forEach((b) => twoClick(b, async () => upd(await call('mg:presetDel', b.dataset.delPre))));
  const scol = () => Object.assign({}, S.st || {}, { title: $('#sT').value, preset: $('#sP').value, cooldown: Number($('#sC').value), money: Number($('#sM').value), items: $('#sI').value, need: $('#sN').value.trim(), jobs: $('#sJ').value, consume: $('#sX').classList.contains('on'), alert: $('#sA').classList.contains('on') });
  ['#sX', '#sA'].forEach((k) => { const el = $(k); if (el) el.onclick = () => el.classList.toggle('on'); });
  const sh = $('#sHere'); if (sh) sh.onclick = async () => { const p = await post('pos'); if (p) { S.st = Object.assign(scol(), p); render(); } };
  const ss = $('#sSave'); if (ss) ss.onclick = async () => { const r = await call('mg:stationSave', scol()); if (r) { S.st = null; upd(r); } };
  const sn = $('#sNew'); if (sn) sn.onclick = () => { S.st = null; render(); };
  $$('[data-st]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.st = Object.assign({}, d.stations.find((x) => x.id === Number(el.dataset.st))); render(); }; });
  $$('[data-del-st]').forEach((b) => twoClick(b, async () => upd(await call('mg:stationDel', Number(b.dataset.delSt)))));
  $$('[data-tp]').forEach((b) => { b.onclick = () => post('tp', d.stations.find((x) => x.id === Number(b.dataset.tp))); });
}
function render() { if (S.kind === 'admin') adminView(); }

/* ------------------------------------------------------------------ minijogos */
function play(game, p) {
  const pl = Object.assign({ difficulty: 2, time: 30, label: '', lang: S.lang }, p);
  pl.difficulty = Math.max(1, Math.min(5, Number(pl.difficulty) || 2));
  GMG.abort();
  if (S.kind) document.body.classList.add('playing');
  if (pl.id != null) post('started', { id: pl.id });
  GMG.start(game, pl, (ok) => { document.body.classList.remove('playing'); if (S.kind) toast(ok ? t('won') : t('lost')); if (pl.id != null) post('result', { ok, id: pl.id }); });
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') { S.kind = m.kind; S.d = m.data; S.lang = m.lang || 'pt'; S.tab = m.tab || 'games'; S.pre = null; S.st = null; document.body.classList.remove('hid'); render(); }
  else if (m.action === 'close') { GMG.abort(); S.kind = null; document.body.classList.add('hid'); $('#root').innerHTML = ''; }
  else if (m.action === 'play') { S.lang = m.lang || S.lang; play(m.game, Object.assign({}, m.opts || {}, { id: m.id, lang: m.lang })); }
  else if (m.action === 'stop') GMG.abort();
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && !e.repeat) { if (GMG.busy()) GMG.stop(); else if (S.kind) post('close'); } });
