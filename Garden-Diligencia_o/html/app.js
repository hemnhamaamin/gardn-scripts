'use strict';
/* Garden Stagecoach · agente da estação e central */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Diligencia';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const IC = {
  x: '<path d="M18 6 6 18M6 6l12 12"/>', coach: '<path d="M4 6h13l2 5v5H4z"/><path d="M4 11h15M9 6v5M14 6v5"/><circle cx="7" cy="18" r="2"/><circle cx="16" cy="18" r="2"/>', pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>', users: '<circle cx="9" cy="8" r="3"/><circle cx="17" cy="9" r="2.5"/><path d="M3 20a6 6 0 0 1 12 0M14 20a4 4 0 0 1 7 0"/>', lock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
  road: '<path d="M8 3 4 21M16 3l4 18M12 4v3M12 11v3M12 18v2"/>', star: '<path d="m12 3 2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1-4.4-4.3 6.1-.9z"/>', user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
  save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7M8 20v-6h8v6"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>', plus: '<path d="M12 5v14M5 12h14"/>', minus: '<path d="M5 12h14"/>', tp: '<path d="M5 12h14M13 6l6 6-6 6"/>',
  list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>', flag: '<path d="M5 21V4h11l-2 4 2 4H5"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.coach}</svg>`;
const L = {
  pt: { sub: 'Escolha o destino e a diligência', rank: 'Nível %d', xp: '%d / %d de experiência', xpMax: 'Nível máximo', stats: '%d viagens · %d passageiros · %s km · %s', dests: 'Destinos', coaches: 'Diligência', seats: 'até %d passageiros', locked: 'Nível %d',
    km: '%s km', min: '%d min', est: '~%s', start: 'Partir para %s', pick: 'Escolha um destino', onRun: 'Você já está numa viagem para %s', left: '%s restantes', cool: 'Próxima viagem em %s', job: 'Só alguns empregos podem dirigir a diligência.',
    rules: '+%d% por passageiro · pontual ×%s · estado da diligência conta', top: 'Melhores cocheiros', none: 'Nenhuma outra estação longe o suficiente.', ticket: 'Bilhete',
    cTitle: 'Diligência · Central', cSub: 'Estações, cocheiros, viagens e registro', tS: 'Estações', tD: 'Cocheiros', tR: 'Na estrada', tL: 'Registro', newS: 'Nova estação', label: 'Nome', model: 'Agente', blip: 'Mostrar no mapa',
    agent: 'Lugar do agente', coachSpot: 'Lugar da diligência', here: 'Usar minha posição', hereTip: 'Fique onde o agente vai ficar. Depois vá até onde a diligência deve aparecer.', save: 'Salvar', sure: 'Clique de novo', saved: 'Salvo.',
    driver: 'Cocheiro', runs: 'Viagens', pax: 'Passageiros', failed: 'Perdidas', earned: 'Ganhou', last: 'Último', route: 'Rota', noRun: 'Ninguém na estrada agora.', when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe' },
  en: { sub: 'Pick the destination and the coach', rank: 'Rank %d', xp: '%d / %d XP', xpMax: 'Max rank', stats: '%d runs · %d passengers · %s km · %s', dests: 'Destinations', coaches: 'Coach', seats: 'up to %d passengers', locked: 'Rank %d',
    km: '%s km', min: '%d min', est: '~%s', start: 'Depart for %s', pick: 'Pick a destination', onRun: "You're already on a run to %s", left: '%s left', cool: 'Next run in %s', job: 'Only some jobs can drive the stagecoach.',
    rules: '+%d% per passenger · on time ×%s · coach condition counts', top: 'Top drivers', none: 'No other station far enough.', ticket: 'Ticket',
    cTitle: 'Stagecoach · Central', cSub: 'Stations, drivers, runs and log', tS: 'Stations', tD: 'Drivers', tR: 'On the road', tL: 'Log', newS: 'New station', label: 'Name', model: 'Agent', blip: 'Show on map',
    agent: 'Agent spot', coachSpot: 'Coach spot', here: 'Use my position', hereTip: 'Stand where the agent will be. Then walk to where the coach should appear.', save: 'Save', sure: 'Click again', saved: 'Saved.',
    driver: 'Driver', runs: 'Runs', pax: 'Passengers', failed: 'Lost', earned: 'Earned', last: 'Last', route: 'Route', noRun: 'Nobody on the road right now.', when: 'When', who: 'Who', action: 'Action', info: 'Detail' },
};
const S = { lang: 'pt', kind: null, d: null, dest: null, coach: null, ctab: 's', s: null };
const t = (k, ...a) => { let s = (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };
const dtt = (ts) => ts ? new Date(ts * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }) : '—';
const mm = (v) => `${(S.d && S.d.money) || '$'}${Number(v || 0).toFixed(2)}`;
const nm = (o) => (S.lang === 'en' ? o.en : o.pt);
const dur = (s) => { s = Math.max(0, Math.floor(s || 0)); return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`; };
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', (e) => { e.stopPropagation(); if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
const head = (icon, title, sub) => `<div class="head"><div class="sticker">${ic(icon)}</div><div class="tt"><h1>${esc(title)}</h1>${sub ? `<p>${esc(sub)}</p>` : ''}</div>
  <button class="hb" id="lg">${S.lang === 'pt' ? 'EN' : 'PT'}</button><button class="hb" id="cl">${ic('x')}</button></div>`;
function bindHead() { const c = $('#cl'); if (c) c.onclick = () => post('close'); const l = $('#lg'); if (l) l.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); }; }

function agentView() {
  const d = S.d; const me = d.me;
  const pct = me.to ? Math.round((me.xp - me.from) / (me.to - me.from) * 100) : 100;
  if (!S.coach || !d.coaches.find((c) => c.id === S.coach && me.rank >= c.rank)) S.coach = (d.coaches.filter((c) => me.rank >= c.rank).pop() || d.coaches[0]).id;
  const coach = d.coaches.find((c) => c.id === S.coach);
  if (S.dest && !d.dests.find((x) => x.id === S.dest)) S.dest = null;
  const dest = d.dests.find((x) => x.id === S.dest);
  const est = (x) => x.base * (1 + coach.seats * 0.75 * d.perPassenger);
  const blocked = d.run || d.cool > 0 || !d.canDrive;
  const body = `<div class="top"><div class="rank"><div class="rn"><small>${esc(t('rank', '')).trim()}</small><b>${me.rank}</b></div><div class="rx"><b>${esc(me.name)}</b><div class="xpb"><i style="width:${pct}%"></i></div>
      <small>${esc(me.to ? t('xp', me.xp, me.to) : t('xpMax'))} · ${esc(t('stats', me.runs, me.passengers, me.km, mm(me.earned)))}</small></div></div></div>
    ${d.run ? `<div class="run">${ic('road')}<b>${esc(t('onRun', d.run.to))}</b><span>${esc(t('left', dur(d.run.left)))}</span></div>` : d.cool > 0 ? `<div class="run">${ic('clock')}<b>${esc(t('cool', dur(d.cool)))}</b></div>` : !d.canDrive ? `<div class="run">${ic('lock')}<b>${esc(t('job'))}</b></div>` : ''}
    <div class="dg"><div class="card"><h3>${ic('flag')}${esc(t('dests'))}</h3><div class="dests">${d.dests.length ? d.dests.map((x) => `<button class="dst ${S.dest === x.id ? 'on' : ''}" data-dest="${x.id}">${ic('pin')}<div><b>${esc(x.label)}</b>
        <small>${esc(t('km', x.km))} · ${esc(t('min', x.minutes))}</small></div><em>${esc(t('est', mm(est(x))))}</em></button>`).join('') : `<p class="empty">${esc(t('none'))}</p>`}</div></div>
      <div class="col"><div class="card"><h3>${ic('coach')}${esc(t('coaches'))}</h3><div class="coaches">${d.coaches.map((c) => { const lk = me.rank < c.rank; return `<button class="cc ${S.coach === c.id ? 'on' : ''} ${lk ? 'lk' : ''}" data-coach="${c.id}" ${lk ? 'disabled' : ''}>${ic(lk ? 'lock' : 'coach')}<b>${esc(nm(c))}</b><small>${esc(lk ? t('locked', c.rank) : t('seats', c.seats))}</small></button>`; }).join('')}</div>
        <p class="note">${esc(t('rules', Math.round(d.perPassenger * 100), d.onTime))}</p></div>
      <div class="ticket ${dest ? '' : 'empty'}"><img src="img/ticket.png"><div><small>${esc(t('ticket'))} · ${esc(d.station.label)}</small><b>${esc(dest ? dest.label : t('pick'))}</b>
        ${dest ? `<span>${ic('road')} ${esc(t('km', dest.km))} · ${ic('clock')} ${esc(t('min', dest.minutes))} · ${ic('users')} ${coach.seats}</span>` : ''}</div>
        <button class="btn w" id="go" ${dest && !blocked ? '' : 'disabled'}>${ic('coach')}${esc(dest ? t('start', dest.label) : t('pick'))}</button></div>
      <div class="card"><h3>${ic('star')}${esc(t('top'))}</h3>${d.top.map((x, i) => `<div class="tp"><span>${i + 1}</span><b>${esc(x.name)}</b><small>${esc(t('rank', x.rank))} · ${x.runs}</small><em>${esc(mm(x.earned))}</em></div>`).join('')}</div></div></div>`;
  $('#root').innerHTML = `<div class="panel stage">${head('coach', d.station.label, t('sub'))}<div class="body">${body}</div></div>`;
  bindHead();
  $$('[data-dest]').forEach((b) => { b.onclick = () => { S.dest = Number(b.dataset.dest); render(); }; });
  $$('[data-coach]').forEach((b) => { b.onclick = () => { S.coach = b.dataset.coach; render(); }; });
  const go = $('#go'); if (go) go.onclick = () => post('start', { station: d.station.id, dest: S.dest, coach: S.coach });
}

function centralView() {
  const d = S.d; let body = '';
  const upd = (r) => { if (r) { S.d = r; toast(t('saved')); render(); } };
  const coord = (x, y, z, h) => (x != null ? `${Number(x).toFixed(1)}, ${Number(y).toFixed(1)}, ${Number(z).toFixed(1)}${h != null ? ` · ${Math.round(h)}°` : ''}` : '—');
  if (S.ctab === 's') {
    const s = S.s || { label: '', model: d.models[0], blip: true };
    body = `<div class="cols2"><div class="col"><div class="card formc"><h3>${ic('coach')}${esc(s.id ? s.label : t('newS'))}</h3>
      <label class="f">${esc(t('label'))}<input class="inp" id="sL" maxlength="60" value="${esc(s.label)}"></label>
      <label class="f">${esc(t('model'))}<select class="inp" id="sM">${d.models.map((m) => `<option ${m === s.model ? 'selected' : ''}>${esc(m)}</option>`).join('')}</select></label>
      <label class="toggle ${s.blip !== false ? 'on' : ''}" id="sB"><span></span>${esc(t('blip'))}</label><p class="note">${esc(t('hereTip'))}</p>
      <div class="spot"><span>${ic('user')}</span><div><b>${esc(t('agent'))}</b><code>${esc(coord(s.x, s.y, s.z, s.h))}</code></div><button class="btn g sm" id="sH">${ic('pin')}${esc(t('here'))}</button></div>
      <div class="spot"><span>${ic('coach')}</span><div><b>${esc(t('coachSpot'))}</b><code>${esc(coord(s.cx, s.cy, s.cz, s.ch))}</code></div><button class="btn g sm" id="sC">${ic('pin')}${esc(t('here'))}</button></div>
      <div class="row">${s.id ? `<button class="btn o sm" id="sNew">${ic('plus')}${esc(t('newS'))}</button>` : ''}</div>
      <button class="btn w" id="sS" ${s.x != null ? '' : 'disabled'}>${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.stations.map((x) => `<div class="li ${S.s && S.s.id === x.id ? 'on' : ''}" data-s="${x.id}"><span class="av">${ic('coach')}</span><div class="nm"><b>${esc(x.label)}</b><small>${esc(x.model)} · ${esc(coord(x.x, x.y, x.z))}</small></div>
        <button class="btn g sm" data-stp="${x.id}">${ic('tp')}</button><button class="btn g sm" data-sdel="${x.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else if (S.ctab === 'd') {
    body = `<table class="t"><thead><tr><th>#</th><th>${esc(t('driver'))}</th><th>${esc(t('rank', '')).trim()}</th><th>${esc(t('runs'))}</th><th>${esc(t('pax'))}</th><th>km</th><th>${esc(t('failed'))}</th><th>${esc(t('earned'))}</th><th>${esc(t('last'))}</th><th></th></tr></thead><tbody>
      ${d.drivers.map((x, i) => `<tr><td><b>${i + 1}</b></td><td><b>${esc(x.name)}</b></td><td><b>${x.rank}</b> <small class="muted">${x.xp}</small></td><td>${x.runs}</td><td>${x.passengers}</td><td>${Number(x.km).toFixed(1)}</td><td>${x.failed}</td><td>${esc(mm(x.earned))}</td><td>${esc(dtt(x.last))}</td>
        <td><div class="row"><button class="btn g sm" data-xp="${esc(x.cid)}" data-v="-50">${ic('minus')}</button><button class="btn g sm" data-xp="${esc(x.cid)}" data-v="50">${ic('plus')}</button></div></td></tr>`).join('')}</tbody></table>`;
  } else if (S.ctab === 'r') {
    body = d.runs.length ? `<table class="t"><thead><tr><th>${esc(t('driver'))}</th><th>${esc(t('route'))}</th><th>km</th><th>${esc(t('pax'))}</th><th>⏱</th></tr></thead><tbody>
      ${d.runs.map((r) => `<tr><td><b>${esc(r.who)}</b></td><td>${esc(r.from)} → ${esc(r.to)}</td><td>${r.km}</td><td>${r.passengers}</td><td>${esc(dur(r.left))}</td></tr>`).join('')}</tbody></table>` : `<p class="empty">${esc(t('noRun'))}</p>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>
      ${d.log.map((l) => `<tr><td>${esc(dtt(l.at))}</td><td>${esc(l.who)}</td><td><span class="tag">${esc(l.action)}</span></td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table>`;
  }
  $('#root').innerHTML = `<div class="panel admin">${head('coach', t('cTitle'), t('cSub'))}
    <div class="tabs">${[['s', 'coach', t('tS'), d.stations.length], ['d', 'user', t('tD'), d.drivers.length], ['r', 'road', t('tR'), d.runs.length], ['l', 'list', t('tL')]]
      .map(([id, i, l, n]) => `<button class="tab ${S.ctab === id ? 'on' : ''}" data-ct="${id}">${ic(i)}${esc(l)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div><div class="body">${body}</div></div>`;
  bindHead();
  $$('[data-ct]').forEach((b) => { b.onclick = () => { S.ctab = b.dataset.ct; render(); }; });
  const scol = () => Object.assign({}, S.s || {}, { label: $('#sL').value, model: $('#sM').value, blip: $('#sB').classList.contains('on') });
  const sB = $('#sB'); if (sB) sB.onclick = () => sB.classList.toggle('on');
  const sH = $('#sH'); if (sH) sH.onclick = async () => { const p = await call('dil:pos'); if (p) { S.s = Object.assign(scol(), p); render(); } };
  const sC = $('#sC'); if (sC) sC.onclick = async () => { const p = await call('dil:pos'); if (p) { S.s = Object.assign(scol(), { cx: p.x, cy: p.y, cz: p.z, ch: p.h }); render(); } };
  const sNew = $('#sNew'); if (sNew) sNew.onclick = () => { S.s = null; render(); };
  const sS = $('#sS'); if (sS) sS.onclick = async () => { const r = await call('dil:save', scol()); if (r) { S.s = null; upd(r); } };
  $$('[data-s]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.s = Object.assign({}, d.stations.find((x) => x.id === Number(el.dataset.s))); render(); }; });
  $$('[data-sdel]').forEach((b) => twoClick(b, async () => upd(await call('dil:del', Number(b.dataset.sdel)))));
  $$('[data-stp]').forEach((b) => { b.onclick = () => post('tp', d.stations.find((x) => x.id === Number(b.dataset.stp))); });
  $$('[data-xp]').forEach((b) => { b.onclick = async () => upd(await call('dil:xp', b.dataset.xp, Number(b.dataset.v))); });
}

function render() {
  document.body.classList.toggle('hid', !S.kind);
  if (S.kind === 'agent') agentView(); else if (S.kind === 'central') centralView();
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') { S.kind = m.kind; S.d = m.data; S.lang = m.lang || 'pt'; S.ctab = 's'; S.s = null; S.dest = null; render(); }
  else if (m.action === 'close') { S.kind = null; $('#root').innerHTML = ''; render(); }
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.kind) post('close'); });
