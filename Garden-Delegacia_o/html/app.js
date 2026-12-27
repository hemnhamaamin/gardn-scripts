'use strict';
/* Garden Delegacia · central da polícia, formulários de prisão e multa, revista, balcão, cartazes e relógio da cela */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Delegacia';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const IC = {
  x: '<path d="M18 6 6 18M6 6l12 12"/>', star: '<path d="M12 2.5l2.6 6.1 6.6.6-5 4.4 1.5 6.5L12 16.8 6.3 20.1l1.5-6.5-5-4.4 6.6-.6z"/><circle cx="12" cy="12" r="2.2"/>',
  file: '<path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5M9 13h7M9 17h5"/>', poster: '<rect x="5" y="3" width="14" height="18" rx="1"/><circle cx="12" cy="10" r="3"/><path d="M8 17h8"/>',
  bars: '<path d="M4 4h16v16H4zM9 4v16M14 4v16M19 4v16"/>', coin: '<circle cx="12" cy="12" r="8.5"/><path d="M14.5 9.2c-.5-.8-1.4-1.2-2.5-1.2-1.6 0-2.6.8-2.6 1.9 0 2.7 5.4 1.4 5.4 4.2 0 1.2-1.1 2-2.8 2-1.2 0-2.2-.5-2.8-1.3M12 6.5v11"/>',
  pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>', list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>',
  search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/>', save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7M8 20v-6h8v6"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>',
  plus: '<path d="M12 5v14M5 12h14"/>', minus: '<path d="M5 12h14"/>', tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', check: '<path d="m5 12 5 5L20 7"/>',
  lock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>', unlock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 7.5-2"/>',
  cuffs: '<circle cx="7" cy="14" r="4"/><circle cx="17" cy="14" r="4"/><path d="M10.5 12h3M7 10V7M17 10V7"/>', pen: '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="m13 7 4 4"/>',
  bag: '<path d="M5 8h14l-1 13H6z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>', clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>', hand: '<path d="M8 13V5a2 2 0 0 1 4 0v6M12 11V4a2 2 0 0 1 4 0v8M16 12V8a2 2 0 0 1 4 0v6a7 7 0 0 1-7 7h-1a7 7 0 0 1-6-4l-2-4a2 2 0 0 1 3-2l1 2"/>',
  door: '<path d="M5 21V3h11v18M16 21h3M12 12h.01"/>', broom: '<path d="M14 3 9 12M6 13l6 2-3 6-5-2z"/>', desk: '<path d="M3 9h18M5 9v11M19 9v11M3 5h18v4H3z"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.star}</svg>`;
const L = {
  pt: { cTitle: 'Delegacia · Central', cSub: 'Fichas, procurados, presos, multas e locais', tPeople: 'Fichas', tWanted: 'Procurados', tJail: 'Presos', tFines: 'Multas', tPlaces: 'Locais', tLog: 'Registro',
    sJailed: 'Presos agora', sWanted: 'Procurados', sArrests: 'Prisões (7 dias)', sOwed: 'Multas em aberto',
    find: 'Buscar por nome', arrests: 'Prisões', fines: 'Multas', notes: 'Anotações', addNote: 'Escreva uma anotação para a ficha...', write: 'Anotar', online: 'na cidade', offline: 'fora da cidade',
    pickOne: 'Escolha uma ficha na lista.', noRec: 'Ficha limpa.', officer: 'Agente', minutes: '%d min', owed: '%s em aberto', markWanted: 'Marcar como procurado', isWanted: 'Procurado',
    inJail: 'Preso agora · %s', wantedTip: 'Cartazes aparecem nos balcões da delegacia. A recompensa é só informativa: quem paga é a lei ou outro script.', newW: 'Novo cartaz', name: 'Nome', reason: 'Motivo', bounty: 'Recompensa', alive: 'Só vivo',
    deadOr: 'Vivo ou morto', aliveOnly: 'Vivo', wantedH: 'Procurado', reward: 'Recompensa', save: 'Salvar', del: 'Apagar', sure: 'Clique de novo', edit: 'Editar',
    jailTip: 'A pena corre enquanto o preso está na cidade. Cada trabalho na prisão tira alguns segundos.', left: 'restam %s', release: 'Soltar', cell: 'Cela', noJail: 'Ninguém preso.',
    paid: 'Paga', open: 'Em aberto', markPaid: 'Marcar paga', when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe', amount: 'Valor', status: 'Situação',
    placesTip: 'Cela: onde o preso fica. Saída: onde é solto. Trabalho: ALT reduz a pena. Balcão: cidadão paga multas e vê cartazes.', kind: 'Tipo', label: 'Nome', chore: 'Trabalho', here: 'Usar minha posição',
    k_cell: 'Cela', k_release: 'Saída', k_chore: 'Trabalho', k_desk: 'Balcão', newP: 'Novo local', chiefOnly: 'Só o chefe mexe nos locais.',
    jTitle: 'Prender', fTitle: 'Multar', charges: 'Acusações', total: 'Total', time: 'Tempo (min)', fine: 'Multa', extra: 'Observação (opcional)', clearW: 'Tirar dos procurados', go: 'Prender', goF: 'Aplicar multa',
    prior: '%d prisões anteriores', cuffedB: 'Algemado', notCuffed: 'Sem algemas', anyCell: 'Qualquer cela', sTitle: 'Revista', take: 'Confiscar', takeAll: 'Tudo', cash: 'Dinheiro', native: 'Abrir inventário', empty: 'Bolsos vazios.',
    myFines: 'Suas multas', pay: 'Pagar', noFines: 'Nenhuma multa em aberto. Bom cidadão.', board: 'Cartazes', noWanted: 'Nenhum procurado no momento.',
    jailed: 'Preso', jailLeft: 'Tempo restante', saved: 'Salvo.', act_cuff: 'Algemou', act_uncuff: 'Soltou algemas', act_jail: 'Prisão', act_fine: 'Multa', act_search: 'Revista',
    act_confiscate: 'Confisco', act_note: 'Anotação', act_wanted: 'Cartaz', act_wanted_del: 'Cartaz removido', act_release: 'Soltura', act_time: 'Pena ajustada', act_fine_pay: 'Multa paga', act_fine_paid: 'Multa baixada', act_place: 'Local' },
  en: { cTitle: 'Sheriff · Central', cSub: 'Records, wanted, inmates, fines and places', tPeople: 'Records', tWanted: 'Wanted', tJail: 'Inmates', tFines: 'Fines', tPlaces: 'Places', tLog: 'Log',
    sJailed: 'Jailed now', sWanted: 'Wanted', sArrests: 'Arrests (7 days)', sOwed: 'Unpaid fines',
    find: 'Search by name', arrests: 'Arrests', fines: 'Fines', notes: 'Notes', addNote: 'Write a note for the record...', write: 'Add note', online: 'in town', offline: 'away',
    pickOne: 'Pick a record from the list.', noRec: 'Clean record.', officer: 'Officer', minutes: '%d min', owed: '%s unpaid', markWanted: 'Mark as wanted', isWanted: 'Wanted',
    inJail: 'Jailed now · %s', wantedTip: 'Posters show at the sheriff desks. The reward is informative: the law or another script pays it.', newW: 'New poster', name: 'Name', reason: 'Reason', bounty: 'Reward', alive: 'Alive only',
    deadOr: 'Dead or alive', aliveOnly: 'Alive', wantedH: 'Wanted', reward: 'Reward', save: 'Save', del: 'Delete', sure: 'Click again', edit: 'Edit',
    jailTip: 'Time runs while the inmate is in town. Each prison chore takes a few seconds off.', left: '%s left', release: 'Release', cell: 'Cell', noJail: 'Nobody in jail.',
    paid: 'Paid', open: 'Unpaid', markPaid: 'Mark paid', when: 'When', who: 'Who', action: 'Action', info: 'Detail', amount: 'Amount', status: 'Status',
    placesTip: 'Cell: where inmates stay. Release: where they walk out. Chore: ALT takes time off. Desk: citizens pay fines and see posters.', kind: 'Kind', label: 'Name', chore: 'Chore', here: 'Use my position',
    k_cell: 'Cell', k_release: 'Release', k_chore: 'Chore', k_desk: 'Desk', newP: 'New place', chiefOnly: 'Only the chief edits places.',
    jTitle: 'Jail', fTitle: 'Fine', charges: 'Charges', total: 'Total', time: 'Time (min)', fine: 'Fine', extra: 'Note (optional)', clearW: 'Remove from wanted', go: 'Jail', goF: 'Issue fine',
    prior: '%d prior arrests', cuffedB: 'Cuffed', notCuffed: 'Not cuffed', anyCell: 'Any cell', sTitle: 'Search', take: 'Confiscate', takeAll: 'All', cash: 'Cash', native: 'Open inventory', empty: 'Empty pockets.',
    myFines: 'Your fines', pay: 'Pay', noFines: 'No unpaid fines. Good citizen.', board: 'Posters', noWanted: 'Nobody wanted right now.',
    jailed: 'Jailed', jailLeft: 'Time left', saved: 'Saved.', act_cuff: 'Cuffed', act_uncuff: 'Uncuffed', act_jail: 'Arrest', act_fine: 'Fine', act_search: 'Search',
    act_confiscate: 'Confiscated', act_note: 'Note', act_wanted: 'Poster', act_wanted_del: 'Poster removed', act_release: 'Release', act_time: 'Time changed', act_fine_pay: 'Fine paid', act_fine_paid: 'Fine cleared', act_place: 'Place' },
};
const S = { lang: 'pt', kind: null, d: null, x: null, tab: 'people', q: '', rec: null, w: null, pl: null, sel: [], mins: null, fineV: null };
const t = (k, ...a) => { let s = (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };
const dtt = (ts) => ts ? new Date(ts * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR', { day: '2-digit', month: '2-digit', year: 'numeric', hour: '2-digit', minute: '2-digit' }) : '—';
const dday = (ts) => ts ? new Date(ts * 1000).toLocaleDateString(S.lang === 'en' ? 'en-US' : 'pt-BR') : '—';
const mm = (v) => `${(S.d && S.d.money) || '$'}${Number(v || 0).toFixed(2)}`;
const clock = (s) => { s = Math.max(0, Math.floor(s)); const m = Math.floor(s / 60); return `${m}:${String(s % 60).padStart(2, '0')}`; };
const cname = (c) => (S.lang === 'en' ? c.en : c.pt);
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', (e) => { e.stopPropagation(); if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
const head = (icon, title, sub) => `<div class="head"><div class="sticker">${ic(icon)}</div><div class="tt"><h1>${esc(title)}</h1>${sub ? `<p>${esc(sub)}</p>` : ''}</div>
  <button class="hb" id="lg">${S.lang === 'pt' ? 'EN' : 'PT'}</button><button class="hb" id="cl">${ic('x')}</button></div>`;
function bindHead() {
  $('#cl').onclick = () => post('close');
  $('#lg').onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); };
}
const poster = (w, edit) => `<div class="poster ${edit ? 'ed' : ''}" data-w="${w.id}"><div class="ph">${esc(t('wantedH'))}</div><div class="pr">${esc(w.alive ? t('aliveOnly') : t('deadOr'))}</div>
  <div class="pf"><svg viewBox="0 0 60 70"><path d="M30 8c-9 0-14 7-14 15 0 6 3 11 6 13-9 3-16 10-17 26h50c-1-16-8-23-17-26 3-2 6-7 6-13 0-8-5-15-14-15z"/></svg></div>
  <div class="pn">${esc(w.name)}</div><div class="pw">${esc(w.reason || '—')}</div><div class="pb"><small>${esc(t('reward'))}</small>${esc(mm(w.bounty))}</div><div class="pd">${esc(dday(w.at))}</div>
  ${edit ? `<div class="pa"><button class="btn g sm" data-w-edit="${w.id}">${ic('pen')}</button><button class="btn g sm" data-w-del="${w.id}">${ic('trash')}</button></div>` : ''}</div>`;

/* ------------------------------------------------------------------ central */
function centralView() {
  const d = S.d; let body = '';
  const upd = (r) => { if (r) { S.d = r; toast(t('saved')); render(); } };
  if (S.tab === 'people') {
    const q = S.q.toLowerCase();
    const list = d.people.filter((p) => !q || String(p.name).toLowerCase().includes(q));
    const r = S.rec;
    let det = `<div class="empty big">${ic('file')}<span>${esc(t('pickOne'))}</span></div>`;
    if (r) {
      const owed = (r.fines || []).filter((f) => !f.paid).reduce((a, f) => a + Number(f.amount), 0);
      det = `<div class="dossier"><div class="dh"><div><small>${esc(t('tPeople'))} · ${esc(r.cid)}</small><h2>${esc(r.name)}</h2>
        <div class="row">${r.online ? `<span class="tag w">${esc(t('online'))}</span>` : `<span class="tag o">${esc(t('offline'))}</span>`}${r.wanted ? `<span class="tag red">${esc(t('isWanted'))} · ${esc(mm(r.wanted.bounty))}</span>` : ''}
        ${r.jail ? `<span class="tag red">${esc(t('inJail', clock(r.jail.seconds)))}</span>` : ''}${owed > 0 ? `<span class="tag o">${esc(t('owed', mm(owed)))}</span>` : ''}</div></div>
        <div class="stamp">${(r.arrests || []).length}<small>${esc(t('arrests'))}</small></div></div>
        <div class="ds"><h4>${esc(t('arrests'))}</h4>${(r.arrests || []).length ? r.arrests.map((a) => `<div class="dl"><b>${esc(dday(a.at))}</b><span>${esc(a.reason)}</span><em>${esc(t('minutes', a.minutes))} · ${esc(a.officer)}</em></div>`).join('') : `<p class="muted">${esc(t('noRec'))}</p>`}</div>
        <div class="ds"><h4>${esc(t('fines'))}</h4>${(r.fines || []).length ? r.fines.map((f) => `<div class="dl"><b>${esc(dday(f.at))}</b><span>${esc(f.reason)}</span><em>${esc(mm(f.amount))} · ${esc(f.paid ? t('paid') : t('open'))}</em></div>`).join('') : `<p class="muted">—</p>`}</div>
        <div class="ds"><h4>${esc(t('notes'))}</h4>${(r.notes || []).map((n) => `<div class="dn"><p>${esc(n.text)}</p><em>${esc(n.officer)} · ${esc(dtt(n.at))}</em>${d.chief ? `<button class="x" data-ndel="${n.id}">${ic('x')}</button>` : ''}</div>`).join('')}
          <textarea class="inp paperin" id="nT" rows="2" placeholder="${esc(t('addNote'))}" maxlength="500"></textarea>
          <div class="row"><button class="btn ink sm" id="nS">${ic('pen')}${esc(t('write'))}</button>${r.wanted ? '' : `<button class="btn o2 sm" id="mW">${ic('poster')}${esc(t('markWanted'))}</button>`}</div></div></div>`;
    }
    body = `<div class="cols"><div class="col"><label class="srch">${ic('search')}<input class="inp" id="q" value="${esc(S.q)}" placeholder="${esc(t('find'))}"></label>
      ${list.map((p) => `<div class="li ${r && r.cid === p.cid ? 'on' : ''}" data-cid="${esc(p.cid)}"><span class="av">${esc(String(p.name).trim().charAt(0).toUpperCase())}</span><div class="nm"><b>${esc(p.name)}</b><small>${esc(dday(p.seen))}</small></div>
        ${p.arrests > 0 ? `<span class="tag">${p.arrests} ${esc(t('arrests').toLowerCase())}</span>` : ''}${Number(p.owed) > 0 ? `<span class="tag o">${esc(mm(p.owed))}</span>` : ''}</div>`).join('')}</div>
      <div class="col">${det}</div></div>`;
  } else if (S.tab === 'wanted') {
    const w = S.w || { name: '', reason: '', bounty: 50, alive: false, cid: '' };
    body = `<p class="note">${esc(t('wantedTip'))}</p><div class="cols"><div class="col"><div class="card formc"><h3>${esc(w.id ? w.name : t('newW'))}</h3>
      <label class="f">${esc(t('name'))}<input class="inp" id="wN" value="${esc(w.name)}" maxlength="80"></label>
      <label class="f">${esc(t('reason'))}<input class="inp" id="wR" value="${esc(w.reason)}" maxlength="255"></label>
      <label class="f">${esc(t('bounty'))}<input class="inp" id="wB" type="number" step="1" value="${w.bounty}"></label>
      <label class="toggle ${w.alive ? 'on' : ''}" id="wA"><span></span>${esc(t('alive'))}</label>
      <div class="row">${w.id ? `<button class="btn o sm" id="wNew">${ic('plus')}${esc(t('newW'))}</button>` : ''}</div>
      <button class="btn w" id="wS">${ic('save')}${esc(t('save'))}</button></div>
      <div class="prev">${poster(Object.assign({ id: 0, at: Date.now() / 1000 }, w), false)}</div></div>
      <div class="col"><div class="posters">${d.wanted.length ? d.wanted.map((x) => poster(x, true)).join('') : `<div class="empty">${esc(t('noWanted'))}</div>`}</div></div></div>`;
  } else if (S.tab === 'jail') {
    body = `<p class="note">${esc(t('jailTip'))}</p>${d.inmates.length ? d.inmates.map((j) => { const pct = j.total > 0 ? Math.max(0, Math.min(100, 100 * j.seconds / j.total)) : 0;
      return `<div class="inm"><span class="av big">${ic('bars')}</span><div class="nm"><b>${esc(j.name)}</b><small>${esc(j.reason)}</small>
        <div class="bar"><i style="width:${pct}%"></i></div></div><div class="cl"><b>${esc(clock(j.seconds))}</b><small>${esc(t('cell'))} · ${esc(j.cell)}</small></div>
        <span class="tag ${j.online ? 'w' : 'o'}">${esc(j.online ? t('online') : t('offline'))}</span>
        <button class="btn g sm" data-time="${esc(j.cid)}:-5">${ic('minus')}5</button><button class="btn g sm" data-time="${esc(j.cid)}:5">${ic('plus')}5</button>
        ${d.chief ? `<button class="btn w sm" data-rel="${esc(j.cid)}">${ic('door')}${esc(t('release'))}</button>` : ''}</div>`; }).join('') : `<div class="empty big">${ic('bars')}<span>${esc(t('noJail'))}</span></div>`}`;
  } else if (S.tab === 'fines') {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('name'))}</th><th>${esc(t('reason'))}</th><th>${esc(t('officer'))}</th><th>${esc(t('amount'))}</th><th>${esc(t('status'))}</th><th></th></tr></thead><tbody>
      ${d.fines.map((f) => `<tr><td>${esc(dtt(f.at))}</td><td><b>${esc(f.name)}</b></td><td>${esc(f.reason)}</td><td>${esc(f.officer)}</td><td><b>${esc(mm(f.amount))}</b></td>
        <td><span class="tag ${f.paid ? 'w' : 'o'}">${esc(f.paid ? t('paid') : t('open'))}</span></td><td class="ra">${f.paid ? '' : `<button class="btn g sm" data-fpaid="${f.id}">${ic('check')}</button>`}${d.chief ? `<button class="btn g sm" data-fdel="${f.id}">${ic('trash')}</button>` : ''}</td></tr>`).join('')}</tbody></table>`;
  } else if (S.tab === 'places') {
    const p = S.pl || { kind: 'cell', label: '', chore: (d.chores[0] || {}).id };
    const kinds = ['cell', 'release', 'chore', 'desk'];
    const kic = { cell: 'bars', release: 'door', chore: 'broom', desk: 'desk' };
    body = `<p class="note">${esc(t('placesTip'))}</p>${d.chief ? '' : `<p class="note warn">${esc(t('chiefOnly'))}</p>`}<div class="cols"><div class="col"><div class="card formc"><h3>${esc(p.id ? p.label : t('newP'))}</h3>
      <div class="seg wide">${kinds.map((k) => `<button class="${p.kind === k ? 'on' : ''}" data-kind="${k}">${ic(kic[k])}${esc(t('k_' + k))}</button>`).join('')}</div>
      <label class="f">${esc(t('label'))}<input class="inp" id="pL" value="${esc(p.label)}" maxlength="60"></label>
      ${p.kind === 'chore' ? `<label class="f">${esc(t('chore'))}<select class="inp" id="pC">${d.chores.map((c) => `<option value="${c.id}" ${c.id === p.chore ? 'selected' : ''}>${esc(cname(c))}</option>`).join('')}</select></label>` : ''}
      <div class="pt">${ic('pin')}<code>${p.x != null ? `${Number(p.x).toFixed(1)}, ${Number(p.y).toFixed(1)}, ${Number(p.z).toFixed(1)}` : esc(t('here'))}</code></div>
      <div class="row"><button class="btn g sm" id="pH">${ic('pin')}${esc(t('here'))}</button>${p.id ? `<button class="btn o sm" id="pN">${ic('plus')}${esc(t('newP'))}</button>` : ''}</div>
      <button class="btn w" id="pS" ${d.chief ? '' : 'disabled'}>${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${kinds.map((k) => { const ls = d.places.filter((x) => x.kind === k); if (!ls.length) return ''; return `<h3>${ic(kic[k])}${esc(t('k_' + k))}<span class="n">${ls.length}</span></h3>${ls.map((x) => `<div class="li ${S.pl && S.pl.id === x.id ? 'on' : ''}" data-pl="${x.id}"><span class="av">${ic(kic[k])}</span><div class="nm"><b>${esc(x.label)}</b><small>${x.kind === 'chore' ? esc(cname(d.chores.find((c) => c.id === x.chore) || { pt: x.chore, en: x.chore })) + ' · ' : ''}${Number(x.x).toFixed(1)}, ${Number(x.y).toFixed(1)}, ${Number(x.z).toFixed(1)}</small></div>
        <button class="btn g sm" data-tp="${x.id}">${ic('tp')}</button>${d.chief ? `<button class="btn g sm" data-pdel="${x.id}">${ic('trash')}</button>` : ''}</div>`).join('')}`; }).join('')}</div></div>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>
      ${d.log.map((l) => `<tr><td>${esc(dtt(l.at))}</td><td>${esc(l.who)}</td><td><span class="tag ${l.action === 'jail' ? 'w' : ''}">${esc(t('act_' + l.action))}</span></td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table>`;
  }
  const st = d.stats || {};
  $('#root').innerHTML = `<div class="panel admin">${head('star', t('cTitle'), t('cSub'))}
    <div class="stats"><div class="st"><b>${st.jailed || 0}</b><small>${esc(t('sJailed'))}</small></div><div class="st"><b>${st.wanted || 0}</b><small>${esc(t('sWanted'))}</small></div>
      <div class="st"><b>${st.arrests || 0}</b><small>${esc(t('sArrests'))}</small></div><div class="st"><b>${esc(mm(st.owed))}</b><small>${esc(t('sOwed'))}</small></div></div>
    <div class="tabs">${[['people', 'file', t('tPeople'), d.people.length], ['wanted', 'poster', t('tWanted'), d.wanted.length], ['jail', 'bars', t('tJail'), d.inmates.length], ['fines', 'coin', t('tFines')], ['places', 'pin', t('tPlaces'), d.places.length], ['log', 'list', t('tLog')]]
      .map(([id, i, l, n]) => `<button class="tab ${S.tab === id ? 'on' : ''}" data-tab="${id}">${ic(i)}${esc(l)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div>
    <div class="body">${body}</div></div>`;
  bindHead();
  $$('[data-tab]').forEach((b) => { b.onclick = () => { S.tab = b.dataset.tab; render(); }; });
  const q = $('#q'); if (q) { q.oninput = () => { S.q = q.value; const pos = q.selectionStart; render(); const q2 = $('#q'); q2.focus(); q2.setSelectionRange(pos, pos); }; }
  $$('[data-cid]').forEach((el) => { el.onclick = async () => { const r = await call('gd:record', el.dataset.cid); if (r) { S.rec = r; render(); } }; });
  const nS = $('#nS'); if (nS) nS.onclick = async () => { const v = $('#nT').value.trim(); if (!v) return; const r = await call('gd:note', S.rec.cid, v); if (r) { S.rec = r; render(); } };
  $$('[data-ndel]').forEach((b) => twoClick(b, async () => { const r = await call('gd:noteDel', S.rec.cid, Number(b.dataset.ndel)); if (r) { S.rec = r; render(); } }));
  const mW = $('#mW'); if (mW) mW.onclick = () => { S.w = { name: S.rec.name, cid: S.rec.cid, reason: ((S.rec.arrests || [])[0] || {}).reason || '', bounty: 50, alive: false }; S.tab = 'wanted'; render(); };
  const wcol = () => Object.assign({}, S.w || {}, { name: $('#wN').value, reason: $('#wR').value, bounty: Number($('#wB').value), alive: $('#wA').classList.contains('on') });
  const wA = $('#wA'); if (wA) wA.onclick = () => { wA.classList.toggle('on'); S.w = wcol(); render(); };
  ['#wN', '#wR', '#wB'].forEach((k) => { const el = $(k); if (el) el.onchange = () => { S.w = wcol(); render(); }; });
  const wS = $('#wS'); if (wS) wS.onclick = async () => { const r = await call('gd:wantedSave', wcol()); if (r) { S.w = null; upd(r); } };
  const wNew = $('#wNew'); if (wNew) wNew.onclick = () => { S.w = null; render(); };
  $$('[data-w-edit]').forEach((b) => { b.onclick = () => { S.w = Object.assign({}, d.wanted.find((x) => x.id === Number(b.dataset.wEdit))); render(); }; });
  $$('[data-w-del]').forEach((b) => twoClick(b, async () => upd(await call('gd:wantedDel', Number(b.dataset.wDel)))));
  $$('[data-time]').forEach((b) => { b.onclick = async () => { const [c, n] = b.dataset.time.split(':'); upd(await call('gd:addTime', c, Number(n))); }; });
  $$('[data-rel]').forEach((b) => twoClick(b, async () => upd(await call('gd:release', b.dataset.rel))));
  $$('[data-fpaid]').forEach((b) => twoClick(b, async () => upd(await call('gd:finePaid', Number(b.dataset.fpaid)))));
  $$('[data-fdel]').forEach((b) => twoClick(b, async () => upd(await call('gd:fineDel', Number(b.dataset.fdel)))));
  const pcol = () => Object.assign({}, S.pl || {}, { kind: (S.pl && S.pl.kind) || 'cell', label: $('#pL').value, chore: $('#pC') ? $('#pC').value : ((S.pl && S.pl.chore) || '') });
  $$('[data-kind]').forEach((b) => { b.onclick = () => { S.pl = Object.assign(pcol(), { kind: b.dataset.kind }); render(); }; });
  const pH = $('#pH'); if (pH) pH.onclick = async () => { const p = await post('pos'); if (p) { S.pl = Object.assign(pcol(), p); render(); } };
  const pN = $('#pN'); if (pN) pN.onclick = () => { S.pl = null; render(); };
  const pS = $('#pS'); if (pS) pS.onclick = async () => { const r = await call('gd:placeSave', pcol()); if (r) { S.pl = null; upd(r); } };
  $$('[data-pl]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.pl = Object.assign({}, d.places.find((x) => x.id === Number(el.dataset.pl))); render(); }; });
  $$('[data-pdel]').forEach((b) => twoClick(b, async () => upd(await call('gd:placeDel', Number(b.dataset.pdel)))));
  $$('[data-tp]').forEach((b) => { b.onclick = () => post('tp', d.places.find((x) => x.id === Number(b.dataset.tp))); });
}

/* ------------------------------------------------------------------ prender / multar */
function formView() {
  const d = S.d; const jail = S.kind === 'jail';
  const picked = d.charges.filter((c) => S.sel.includes(c.id));
  const sumM = picked.reduce((a, c) => a + c.min, 0); const sumF = picked.reduce((a, c) => a + c.fine, 0);
  const mins = S.mins != null ? S.mins : Math.min(d.maxMin, sumM || 5); const fine = S.fineV != null ? S.fineV : Math.min(d.maxFine, sumF);
  $('#root').innerHTML = `<div class="panel mid">${head(jail ? 'bars' : 'coin', jail ? t('jTitle') : t('fTitle'), d.name)}
    <div class="row"><span class="tag ${d.cuffed ? 'w' : 'o'}">${ic('cuffs')}${esc(d.cuffed ? t('cuffedB') : t('notCuffed'))}</span><span class="tag o">${esc(t('prior', d.prior || 0))}</span></div>
    <h3>${esc(t('charges'))}</h3><div class="charges">${d.charges.map((c) => `<button class="chg ${S.sel.includes(c.id) ? 'on' : ''}" data-ch="${c.id}"><b>${esc(cname(c))}</b><small>${jail ? `${c.min} min · ` : ''}${esc(mm(c.fine))}</small></button>`).join('')}</div>
    <div class="totals">${jail ? `<label class="f">${esc(t('time'))}<input class="inp big" id="fM" type="number" min="1" max="${d.maxMin}" value="${mins}"></label>` : ''}
      <label class="f">${esc(jail ? t('fine') : t('amount'))}<input class="inp big" id="fF" type="number" min="0" max="${d.maxFine}" step="0.5" value="${fine}"></label>
      ${jail ? `<label class="f">${esc(t('cell'))}<select class="inp big" id="fC"><option value="">${esc(t('anyCell'))}</option>${d.cells.map((c) => `<option value="${c.id}">${esc(c.label)}</option>`).join('')}</select></label>` : ''}</div>
    <label class="f">${esc(t('extra'))}<textarea class="inp" id="fR" rows="2" maxlength="200"></textarea></label>
    ${jail ? `<label class="toggle on" id="fW"><span></span>${esc(t('clearW'))}</label>` : ''}
    <button class="btn w big" id="fGo" ${jail && d.needCuff && !d.cuffed ? 'disabled' : ''}>${ic(jail ? 'lock' : 'coin')}${esc(jail ? t('go') : t('goF'))}</button></div>`;
  bindHead();
  $$('[data-ch]').forEach((b) => { b.onclick = () => { const id = b.dataset.ch; S.sel = S.sel.includes(id) ? S.sel.filter((x) => x !== id) : S.sel.concat(id); S.mins = null; S.fineV = null; render(); }; });
  const fM = $('#fM'); if (fM) fM.oninput = () => { S.mins = Number(fM.value); };
  const fF = $('#fF'); fF.oninput = () => { S.fineV = Number(fF.value); };
  const fW = $('#fW'); if (fW) fW.onclick = () => fW.classList.toggle('on');
  $('#fGo').onclick = async () => {
    const payload = { charges: S.sel, reason: $('#fR').value };
    let r;
    if (jail) r = await call('gd:jail', S.x.target, Object.assign(payload, { minutes: Number($('#fM').value), fine: Number($('#fF').value), cell: $('#fC').value ? Number($('#fC').value) : null, clearWanted: $('#fW').classList.contains('on') }));
    else r = await call('gd:fine', S.x.target, Object.assign(payload, { amount: Number($('#fF').value) }));
    if (r) post('close');
  };
}

/* ------------------------------------------------------------------ revista */
function searchView() {
  const d = S.d;
  $('#root').innerHTML = `<div class="panel mid">${head('hand', t('sTitle'), d.name)}
    <div class="row sp"><span class="tag o">${ic('coin')}${esc(t('cash'))} · ${esc(mm(d.cash))}</span>${d.native ? `<button class="btn g sm" id="nat">${ic('bag')}${esc(t('native'))}</button>` : ''}</div>
    <div class="items">${d.items.length ? d.items.map((it) => `<div class="it"><div class="im"><img src="${esc(d.img + it.name + '.png')}" onerror="this.style.visibility='hidden'"><span class="q">${it.amount}</span></div>
      <b>${esc(it.label)}</b><div class="row"><button class="btn g sm" data-take="${esc(it.name)}:1">${esc(t('take'))} 1</button>${it.amount > 1 ? `<button class="btn g sm" data-take="${esc(it.name)}:${it.amount}">${esc(t('takeAll'))}</button>` : ''}</div></div>`).join('') : `<div class="empty">${esc(t('empty'))}</div>`}</div></div>`;
  bindHead();
  const n = $('#nat'); if (n) n.onclick = () => { post('native', { target: S.x.target }); post('close'); };
  $$('[data-take]').forEach((b) => { b.onclick = async () => { const [nm, q] = b.dataset.take.split(':'); const r = await call('gd:confiscate', S.x.target, nm, Number(q)); if (r) { S.d = r; render(); } }; });
}

/* ------------------------------------------------------------------ balcão do cidadão */
function finesView() {
  const d = S.d; const tot = d.fines.reduce((a, f) => a + Number(f.amount), 0);
  $('#root').innerHTML = `<div class="panel mini">${head('coin', t('myFines'), d.name)}
    ${d.fines.length ? `<div class="col">${d.fines.map((f) => `<div class="li"><span class="av">${ic('coin')}</span><div class="nm"><b>${esc(f.reason)}</b><small>${esc(dday(f.at))} · ${esc(f.officer)}</small></div>
      <b class="amt">${esc(mm(f.amount))}</b><button class="btn w sm" data-pay="${f.id}">${esc(t('pay'))}</button></div>`).join('')}</div>
      <div class="row sp tot"><span>${esc(t('total'))}</span><b>${esc(mm(tot))}</b></div>` : `<div class="empty big">${ic('check')}<span>${esc(t('noFines'))}</span></div>`}</div>`;
  bindHead();
  $$('[data-pay]').forEach((b) => { b.onclick = async () => { const r = await call('gd:payFine', Number(b.dataset.pay)); if (r) { S.d = r; render(); } }; });
}
function boardView() {
  const d = S.d;
  $('#root').innerHTML = `<div class="panel board">${head('poster', t('board'), t('tWanted'))}
    <div class="posters wall">${d.wanted.length ? d.wanted.map((x) => poster(x, false)).join('') : `<div class="empty big">${ic('poster')}<span>${esc(t('noWanted'))}</span></div>`}</div></div>`;
  bindHead();
}

function render() {
  document.body.classList.toggle('hid', !S.kind);
  if (S.kind === 'central') centralView();
  else if (S.kind === 'jail' || S.kind === 'fine') formView();
  else if (S.kind === 'search') searchView();
  else if (S.kind === 'fines') finesView();
  else if (S.kind === 'board') boardView();
}

/* ------------------------------------------------------------------ relógio da cela e progresso */
let hudTimer = null; const H = { s: 0, total: 0, reason: '' };
function drawHud() {
  const pct = H.total > 0 ? Math.max(0, Math.min(100, 100 * H.s / H.total)) : 0;
  $('#hud').innerHTML = `<div class="jhud"><span class="ji">${ic('bars')}</span><div class="jt"><small>${esc(t('jailed'))} · ${esc(H.reason)}</small><b>${esc(clock(H.s))}</b><div class="bar"><i style="width:${pct}%"></i></div></div></div>`;
}
function hud(m) {
  if (!m.on) { clearInterval(hudTimer); hudTimer = null; $('#hud').innerHTML = ''; return; }
  if (m.lang) S.lang = m.lang;
  H.s = m.seconds; H.total = m.total || H.total; H.reason = m.reason || H.reason;
  drawHud();
  if (!hudTimer) hudTimer = setInterval(() => { H.s = Math.max(0, H.s - 1); drawHud(); }, 1000);
}
function progress(m) {
  $('#prog').innerHTML = `<div class="prog"><b>${esc(m.label)}</b><div class="bar"><i style="animation-duration:${m.ms}ms"></i></div></div>`;
  setTimeout(() => { $('#prog').innerHTML = ''; }, m.ms + 200);
}

window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') {
    $('#prog').innerHTML = '';
    S.kind = m.kind; S.d = m.data; S.x = m.extra || {}; S.lang = m.lang || 'pt'; S.sel = []; S.mins = null; S.fineV = null;
    if (m.kind === 'central') { S.tab = 'people'; S.rec = null; S.w = null; S.pl = null; S.q = (m.extra && m.extra.name) || '';
      if (S.q) { const p = (S.d.people || []).find((x) => x.name === S.q); if (p) call('gd:record', p.cid).then((r) => { if (r) { S.rec = r; render(); } }); } }
    render();
  } else if (m.action === 'close') { S.kind = null; $('#root').innerHTML = ''; render(); }
  else if (m.action === 'jailhud') hud(m);
  else if (m.action === 'progress') progress(m);
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.kind) post('close'); });
