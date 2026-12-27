'use strict';
/* Garden Bounty · quadro de cartazes e central */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Recompensa';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const IIMG = '../inventory_images/';
const IC = {
  x: '<path d="M18 6 6 18M6 6l12 12"/>', star: '<path d="m12 3 2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1-4.4-4.3 6.1-.9z"/>', pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>',
  skull: '<path d="M12 3a8 8 0 0 0-8 8c0 3 1.5 5 3 6v3h10v-3c1.5-1 3-3 3-6a8 8 0 0 0-8-8z"/><circle cx="9" cy="11" r="1.5"/><circle cx="15" cy="11" r="1.5"/>', rope: '<circle cx="12" cy="9" r="5"/><path d="M12 14v7M9 21h6"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>', badge: '<path d="M12 2l3 3h4v4l3 3-3 3v4h-4l-3 3-3-3H5v-4l-3-3 3-3V5h4z"/>', users: '<circle cx="9" cy="8" r="3"/><circle cx="17" cy="9" r="2.5"/><path d="M3 20a6 6 0 0 1 12 0M14 20a4 4 0 0 1 7 0"/>',
  coin: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7v10"/>', board: '<rect x="3" y="4" width="18" height="13" rx="1"/><path d="M7 21l2-4M17 21l-2-4M7 8h4M7 12h6"/>', save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7M8 20v-6h8v6"/>',
  trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>', plus: '<path d="M12 5v14M5 12h14"/>', tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>',
  reset: '<path d="M4 4v6h6"/><path d="M20 12a8 8 0 1 0-2.3 5.7"/>', camp: '<path d="M12 3 2 21h20z"/>', flag: '<path d="M5 21V4h11l-2 4 2 4H5"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.board}</svg>`;
const L = {
  pt: { sub: 'Cartazes de procurados', wanted: 'Procurado', alive: 'Vivo', dead: 'Morto', reward: 'Recompensa', gang: 'Bando: %d', area: 'Região: %s', take: 'Aceitar', lic: 'Licença de caçador', licP: 'Para aceitar cartazes você precisa da licença.', licB: 'Comprar · %s',
    active: 'Contrato atual', left: '%s restantes', stHunt: 'Caçando', stProof: 'Prova na mão: entregue aqui', giveup: 'Desistir', you: 'Seus números', aliveN: 'vivos', deadN: 'mortos', failN: 'perdidos', earned: 'ganhos',
    top: 'Melhores caçadores', cool: 'Próximo contrato em %s', tip: 'Amarre o procurado e traga vivo: paga mais. Morto, recolha a prova no corpo.', sure: 'Clique de novo', saved: 'Salvo.', busy: 'Termine o contrato atual primeiro.',
    cTitle: 'Recompensa · Central', cSub: 'Quadros, esconderijos, caçadores e contratos', tB: 'Quadros', tH: 'Esconderijos', tU: 'Caçadores', tA: 'Em andamento', tL: 'Registro', newB: 'Novo quadro', newH: 'Novo esconderijo',
    label: 'Nome', blip: 'Mostrar no mapa', on: 'Ativo', here: 'Usar minha posição', save: 'Salvar', refresh: 'Trocar todos os cartazes', getLic: 'Pegar licença', hunter: 'Caçador', target: 'Procurado', level: 'Nível', state: 'Situação',
    when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe', none: 'Ninguém caçando agora.', last: 'Último' },
  en: { sub: 'Wanted posters', wanted: 'Wanted', alive: 'Alive', dead: 'Dead', reward: 'Reward', gang: 'Gang: %d', area: 'Area: %s', take: 'Take it', lic: 'Bounty hunter license', licP: 'You need the license to take posters.', licB: 'Buy · %s',
    active: 'Current contract', left: '%s left', stHunt: 'Hunting', stProof: 'Proof in hand: hand it in here', giveup: 'Give up', you: 'Your numbers', aliveN: 'alive', deadN: 'dead', failN: 'lost', earned: 'earned',
    top: 'Top hunters', cool: 'Next contract in %s', tip: 'Hogtie the target and bring them alive: pays more. Dead, collect the proof from the body.', sure: 'Click again', saved: 'Saved.', busy: 'Finish the current contract first.',
    cTitle: 'Bounty · Central', cSub: 'Boards, hideouts, hunters and contracts', tB: 'Boards', tH: 'Hideouts', tU: 'Hunters', tA: 'In progress', tL: 'Log', newB: 'New board', newH: 'New hideout',
    label: 'Name', blip: 'Show on map', on: 'Active', here: 'Use my position', save: 'Save', refresh: 'Replace all posters', getLic: 'Get license', hunter: 'Hunter', target: 'Target', level: 'Level', state: 'Status',
    when: 'When', who: 'Who', action: 'Action', info: 'Detail', none: 'Nobody hunting right now.', last: 'Last' },
};
const S = { lang: 'pt', kind: null, d: null, ctab: 'b', b: null, h: null };
const t = (k, ...a) => { let s = (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };
const dtt = (ts) => ts ? new Date(ts * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }) : '—';
const mm = (v) => `${(S.d && S.d.money) || '$'}${Number(v || 0).toFixed(2)}`;
const nm = (o) => (S.lang === 'en' ? o.en : o.pt);
const dur = (s) => { s = Math.max(0, Math.floor(s || 0)); const m = Math.floor(s / 60); const x = s % 60; return `${m}:${String(x).padStart(2, '0')}`; };
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', (e) => { e.stopPropagation(); if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
const head = (icon, title, sub) => `<div class="head"><div class="sticker">${ic(icon)}</div><div class="tt"><h1>${esc(title)}</h1>${sub ? `<p>${esc(sub)}</p>` : ''}</div>
  <button class="hb" id="lg">${S.lang === 'pt' ? 'EN' : 'PT'}</button><button class="hb" id="cl">${ic('x')}</button></div>`;
function bindHead() { const c = $('#cl'); if (c) c.onclick = () => post('close'); const l = $('#lg'); if (l) l.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); }; }
const stars = (n) => Array.from({ length: 3 }, (_, i) => `<i class="${i < n ? 'on' : ''}">${ic('star')}</i>`).join('');
let timer = null;

function boardView() {
  const d = S.d;
  const tilt = [-2.2, 1.6, -0.8, 2.4, -1.4, 1];
  const posters = d.posters.map((p, i) => `<div class="poster" style="--r:${tilt[i % tilt.length]}deg"><span class="nail"></span><small class="wl">${esc(t('wanted'))}</small>
      <div class="face">${ic('skull')}</div><h3>${esc(p.name)}</h3><p class="crime">${esc(nm(p.crime))}</p><div class="stars">${stars(p.level)}</div>
      <div class="rw"><div><small>${esc(t('alive'))}</small><b>${esc(mm(p.alive))}</b></div><div class="dd"><small>${esc(t('dead'))}</small><b>${esc(mm(p.dead))}</b></div></div>
      <p class="meta">${ic('pin')}${esc(t('area', p.area))} · ${ic('users')}${p.gang}</p>
      <button class="btn w sm" data-take="${p.id}" ${!d.license || d.active || d.cool > 0 ? 'disabled' : ''}>${esc(t('take'))}</button></div>`).join('');
  let side = '';
  if (!d.license) side += `<div class="card lic"><img src="${IIMG}rec_license.png"><b>${esc(t('lic'))}</b><p class="note">${esc(t('licP'))}</p><button class="btn w" id="lic">${ic('badge')}${esc(t('licB', mm(d.licensePrice)))}</button></div>`;
  if (d.active) {
    const a = d.active;
    side += `<div class="card act ${a.state}"><h3>${ic('flag')}${esc(t('active'))}</h3><div class="aname"><img src="${IIMG}rec_poster.png"><div><b>${esc(a.name)}</b><small>${esc(nm(a.crime))} · ${esc(t('area', a.area))}</small></div></div>
      <div class="clock">${ic('clock')}<b id="aleft">${esc(dur(a.left))}</b><span>${esc(a.state === 'proof' ? t('stProof') : t('stHunt'))}</span></div>
      <button class="btn o sm" id="gu">${esc(t('giveup'))}</button></div>`;
  } else if (d.cool > 0) side += `<div class="card"><p class="note">${ic('clock')} ${esc(t('cool', dur(d.cool)))}</p></div>`;
  side += `<div class="card"><h3>${ic('badge')}${esc(t('you'))}</h3><div class="nums"><div><b>${d.me.alive}</b><small>${esc(t('aliveN'))}</small></div><div><b>${d.me.dead}</b><small>${esc(t('deadN'))}</small></div>
      <div><b>${d.me.failed}</b><small>${esc(t('failN'))}</small></div><div><b>${esc(mm(d.me.earned))}</b><small>${esc(t('earned'))}</small></div></div></div>
    <div class="card"><h3>${ic('star')}${esc(t('top'))}</h3>${d.top.map((x, i) => `<div class="tp"><span>${i + 1}</span><b>${esc(x.name)}</b><small>${x.alive} / ${x.dead}</small><em>${esc(mm(x.earned))}</em></div>`).join('')}</div>
    <p class="note">${esc(t('tip'))}</p>`;
  $('#root').innerHTML = `<div class="panel bounty">${head('board', d.board.label, t('sub'))}<div class="bb"><div class="cork">${posters}</div><div class="side">${side}</div></div></div>`;
  bindHead();
  const upd = (r) => { if (r) { S.d = r; render(); } };
  const lb = $('#lic'); if (lb) lb.onclick = async () => upd(await call('rec:license', d.board.id));
  $$('[data-take]').forEach((b) => { b.onclick = async () => upd(await call('rec:accept', d.board.id, Number(b.dataset.take))); });
  const gu = $('#gu'); if (gu) twoClick(gu, async () => { await call('rec:giveup'); upd(await call('rec:board', d.board.id)); });
  clearInterval(timer);
  if (d.active) timer = setInterval(() => { d.active.left = Math.max(0, d.active.left - 1); const el = $('#aleft'); if (el) el.textContent = dur(d.active.left); else clearInterval(timer); }, 1000);
}

function centralView() {
  const d = S.d; let body = '';
  const upd = (r) => { if (r) { S.d = r; toast(t('saved')); render(); } };
  const coord = (x, y, z) => (x != null ? `${Number(x).toFixed(1)}, ${Number(y).toFixed(1)}, ${Number(z).toFixed(1)}` : '—');
  const form = (k, o, title, icon, extra) => `<div class="card formc"><h3>${ic(icon)}${esc(o.id ? o.label : title)}</h3>
      <label class="f">${esc(t('label'))}<input class="inp" id="${k}L" maxlength="60" value="${esc(o.label || '')}"></label>${extra}
      <div class="spot"><span>${ic('pin')}</span><div><b>${esc(t('here'))}</b><code>${esc(coord(o.x, o.y, o.z))}</code></div><button class="btn g sm" id="${k}H">${ic('pin')}${esc(t('here'))}</button></div>
      <div class="row">${o.id ? `<button class="btn o sm" id="${k}New">${ic('plus')}${esc(title)}</button>` : ''}</div>
      <button class="btn w" id="${k}S" ${o.x != null ? '' : 'disabled'}>${ic('save')}${esc(t('save'))}</button></div>`;
  if (S.ctab === 'b') {
    const b = S.b || { label: '', blip: true };
    body = `<div class="cols2"><div class="col">${form('b', b, t('newB'), 'board', `<label class="toggle ${b.blip !== false ? 'on' : ''}" id="bB"><span></span>${esc(t('blip'))}</label>`)}
      <button class="btn g sm" id="rf">${ic('reset')}${esc(t('refresh'))}</button><button class="btn g sm" id="gl">${ic('badge')}${esc(t('getLic'))}</button></div>
      <div class="col">${d.boards.map((x) => `<div class="li ${S.b && S.b.id === x.id ? 'on' : ''}" data-b="${x.id}"><span class="av">${ic('board')}</span><div class="nm"><b>${esc(x.label)}</b><small>${esc(coord(x.x, x.y, x.z))}</small></div>
        <button class="btn g sm" data-btp="${x.id}">${ic('tp')}</button><button class="btn g sm" data-bdel="${x.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else if (S.ctab === 'h') {
    const h = S.h || { label: '', on: true };
    body = `<div class="cols2"><div class="col">${form('h', h, t('newH'), 'camp', `<label class="toggle ${h.on !== false ? 'on' : ''}" id="hO"><span></span>${esc(t('on'))}</label>`)}</div>
      <div class="col">${d.hideouts.map((x) => `<div class="li ${S.h && S.h.id === x.id ? 'on' : ''} ${x.on ? '' : 'muted'}" data-h="${x.id}"><span class="av">${ic('camp')}</span><div class="nm"><b>${esc(x.label)}</b><small>${esc(coord(x.x, x.y, x.z))}</small></div>
        <button class="btn g sm" data-htp="${x.id}">${ic('tp')}</button><button class="btn g sm" data-hdel="${x.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else if (S.ctab === 'u') {
    body = `<table class="t"><thead><tr><th>#</th><th>${esc(t('hunter'))}</th><th>${esc(t('lic'))}</th><th>${esc(t('alive'))}</th><th>${esc(t('dead'))}</th><th>${esc(t('failN'))}</th><th>${esc(t('earned'))}</th><th>${esc(t('last'))}</th></tr></thead><tbody>
      ${d.hunters.map((h, i) => `<tr><td><b>${i + 1}</b></td><td><b>${esc(h.name)}</b></td><td>${h.license ? '<span class="tag w">✓</span>' : '—'}</td><td>${h.alive}</td><td>${h.dead}</td><td>${h.failed}</td><td>${esc(mm(h.earned))}</td><td>${esc(dtt(h.last))}</td></tr>`).join('')}</tbody></table>`;
  } else if (S.ctab === 'a') {
    body = d.active.length ? `<table class="t"><thead><tr><th>${esc(t('hunter'))}</th><th>${esc(t('target'))}</th><th>${esc(t('level'))}</th><th>${esc(t('area', '')).replace(/[:\s]+$/, '')}</th><th>${esc(t('state'))}</th><th>⏱</th><th></th></tr></thead><tbody>
      ${d.active.map((a, i) => `<tr><td><b>${esc(a.who)}</b></td><td>${esc(a.name)}</td><td><div class="stars sm">${stars(a.level)}</div></td><td>${esc(a.area)}</td><td><span class="tag ${a.state === 'proof' ? 'w' : ''}">${esc(a.state === 'proof' ? t('dead') : t('stHunt'))}</span></td><td>${esc(dur(a.left))}</td><td><button class="btn g sm" data-atp="${i}">${ic('tp')}</button></td></tr>`).join('')}</tbody></table>` : `<p class="empty">${esc(t('none'))}</p>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>
      ${d.log.map((l) => `<tr><td>${esc(dtt(l.at))}</td><td>${esc(l.who)}</td><td><span class="tag">${esc(l.action)}</span></td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table>`;
  }
  $('#root').innerHTML = `<div class="panel admin">${head('board', t('cTitle'), t('cSub'))}
    <div class="tabs">${[['b', 'board', t('tB'), d.boards.length], ['h', 'camp', t('tH'), d.hideouts.length], ['u', 'badge', t('tU'), d.hunters.length], ['a', 'flag', t('tA'), d.active.length], ['l', 'list', t('tL')]]
      .map(([id, i, l, n]) => `<button class="tab ${S.ctab === id ? 'on' : ''}" data-ct="${id}">${ic(i)}${esc(l)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div><div class="body">${body}</div></div>`;
  bindHead();
  $$('[data-ct]').forEach((b) => { b.onclick = () => { S.ctab = b.dataset.ct; render(); }; });
  const bcol = () => Object.assign({}, S.b || {}, { label: $('#bL').value, blip: $('#bB').classList.contains('on') });
  const bB = $('#bB'); if (bB) bB.onclick = () => bB.classList.toggle('on');
  const bH = $('#bH'); if (bH) bH.onclick = async () => { const p = await call('rec:pos'); if (p) { S.b = Object.assign(bcol(), p); render(); } };
  const bNew = $('#bNew'); if (bNew) bNew.onclick = () => { S.b = null; render(); };
  const bS = $('#bS'); if (bS) bS.onclick = async () => { const r = await call('rec:boardSave', bcol()); if (r) { S.b = null; upd(r); } };
  $$('[data-b]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.b = Object.assign({}, d.boards.find((x) => x.id === Number(el.dataset.b))); render(); }; });
  $$('[data-bdel]').forEach((b) => twoClick(b, async () => upd(await call('rec:boardDel', Number(b.dataset.bdel)))));
  $$('[data-btp]').forEach((b) => { b.onclick = () => post('tp', d.boards.find((x) => x.id === Number(b.dataset.btp))); });
  const hcol = () => Object.assign({}, S.h || {}, { label: $('#hL').value, on: $('#hO').classList.contains('on') });
  const hO = $('#hO'); if (hO) hO.onclick = () => hO.classList.toggle('on');
  const hH = $('#hH'); if (hH) hH.onclick = async () => { const p = await call('rec:pos'); if (p) { S.h = Object.assign(hcol(), { x: p.x, y: p.y, z: p.z }); render(); } };
  const hNew = $('#hNew'); if (hNew) hNew.onclick = () => { S.h = null; render(); };
  const hS = $('#hS'); if (hS) hS.onclick = async () => { const r = await call('rec:hideSave', hcol()); if (r) { S.h = null; upd(r); } };
  $$('[data-h]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.h = Object.assign({}, d.hideouts.find((x) => x.id === Number(el.dataset.h))); render(); }; });
  $$('[data-hdel]').forEach((b) => twoClick(b, async () => upd(await call('rec:hideDel', Number(b.dataset.hdel)))));
  $$('[data-htp]').forEach((b) => { b.onclick = () => post('tp', d.hideouts.find((x) => x.id === Number(b.dataset.htp))); });
  $$('[data-atp]').forEach((b) => { b.onclick = () => post('tp', d.active[Number(b.dataset.atp)]); });
  const rf = $('#rf'); if (rf) twoClick(rf, async () => upd(await call('rec:refresh')));
  const gl = $('#gl'); if (gl) gl.onclick = async () => { await call('rec:giveLicense'); toast(t('saved')); };
}

function render() {
  document.body.classList.toggle('hid', !S.kind);
  if (S.kind === 'board') boardView(); else if (S.kind === 'central') centralView();
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') { S.kind = m.kind; S.d = m.data; S.lang = m.lang || 'pt'; S.ctab = 'b'; S.b = null; S.h = null; render(); }
  else if (m.action === 'close') { S.kind = null; clearInterval(timer); $('#root').innerHTML = ''; render(); }
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.kind) post('close'); });
