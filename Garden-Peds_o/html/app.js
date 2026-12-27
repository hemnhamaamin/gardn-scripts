// Garden-Peds · painel
const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'Garden-Peds';
const $ = (s) => document.querySelector(s);
const post = (n, d = {}) => fetch(`https://${RES}/${n}`, { method: 'POST', body: JSON.stringify(d) }).then((r) => r.json()).catch(() => null);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
let lang = 'pt', D = null, days = 30, busy = false;
const TX = {
  pt: { title: 'Peds', tActive: 'Ativos', tNew: 'Novo ped', tHist: 'Histórico', tLogs: 'Registro', sAct: 'peds ativos', sWarn: 'vencem em breve', sPerm: 'permanentes', search: 'Buscar nome, ped ou citizenid',
    who: 'Personagem', orCid: 'ou citizenid (personagem fora da cidade)', model: 'Modelo do ped', outfit: 'Outfit', time: 'Tempo', custom: 'outro prazo (dias)', note: 'Anotação (venda, valor, combinado)',
    grant: 'Colocar ped', pick: '— escolha quem está na cidade —', perm: 'Permanente', d: 'dias', h: 'h', m: 'min', left: 'restam', expires: 'vence', since: 'desde', by: 'por',
    renew: 'Renovar', outfitB: 'Outfit', remove: 'Remover', noteB: 'Anotar', noAct: 'Nenhum ped ativo.', noHist: 'Nada no histórico.', noLogs: 'Nada registrado ainda.',
    online: 'na cidade', offline: 'fora', sumPerm: 'Ped permanente', sumDays: 'Vence em {d} dias ({date})', confirmRm: 'Remover o ped de {n}? Ele volta ao boneco de antes.',
    renewT: 'Renovar ped', outfitT: 'Trocar outfit', noteT: 'Anotação', ok: 'Confirmar', cancel: 'Cancelar', vencido: 'vencido', removido: 'removido', trocado: 'trocado', warnSoon: 'vence em breve · avisando a cada 24 h' },
  en: { title: 'Peds', tActive: 'Active', tNew: 'New ped', tHist: 'History', tLogs: 'Log', sAct: 'active peds', sWarn: 'expiring soon', sPerm: 'permanent', search: 'Search name, ped or citizenid',
    who: 'Character', orCid: 'or citizenid (character offline)', model: 'Ped model', outfit: 'Outfit', time: 'Time', custom: 'other (days)', note: 'Note (sale, price, deal)',
    grant: 'Set ped', pick: '— pick someone in town —', perm: 'Permanent', d: 'days', h: 'h', m: 'min', left: 'left', expires: 'expires', since: 'since', by: 'by',
    renew: 'Renew', outfitB: 'Outfit', remove: 'Remove', noteB: 'Note', noAct: 'No active peds.', noHist: 'History is empty.', noLogs: 'Nothing logged yet.',
    online: 'in town', offline: 'away', sumPerm: 'Permanent ped', sumDays: 'Expires in {d} days ({date})', confirmRm: 'Remove the ped from {n}? They go back to their previous look.',
    renewT: 'Renew ped', outfitT: 'Change outfit', noteT: 'Note', ok: 'Confirm', cancel: 'Cancel', vencido: 'expired', removido: 'removed', trocado: 'replaced', warnSoon: 'expiring soon · warning every 24 h' },
};
const t = (k) => (TX[lang] || TX.pt)[k] || k;
const dt = (ts) => { if (!ts) return '—'; const d = new Date(ts * 1000); return d.toLocaleDateString('pt-BR') + ' ' + d.toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' }); };
const now = () => Math.floor(Date.now() / 1000);
function leftTxt(exp) {
  if (!exp) return t('perm');
  const s = exp - now(); if (s <= 0) return '0 ' + t('m');
  if (s >= 86400) return Math.floor(s / 86400) + ' ' + t('d');
  if (s >= 3600) return Math.floor(s / 3600) + ' ' + t('h');
  return Math.max(1, Math.floor(s / 60)) + ' ' + t('m');
}
const ICON = '<svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><path d="M4 21c0-4.4 3.6-8 8-8s8 3.6 8 8"/></svg>';
function applyLang() {
  document.querySelectorAll('[data-t]').forEach((e) => (e.textContent = t(e.dataset.t)));
  $('#q').placeholder = t('search'); $('#bLang').textContent = lang.toUpperCase();
}
function toast(msg, bad) { const e = $('#toast'); e.textContent = msg; e.className = bad ? 'bad' : ''; e.hidden = false; clearTimeout(toast.t); toast.t = setTimeout(() => (e.hidden = true), 3500); }

function renderActive() {
  const q = $('#q').value.trim().toLowerCase();
  const warnLim = now() + (D.warnDays || 3) * 86400;
  const list = D.active.filter((r) => !q || [r.name, r.model, r.cid, r.note].join(' ').toLowerCase().includes(q));
  $('#sAct').textContent = D.active.length;
  $('#sWarn').textContent = D.active.filter((r) => r.exp && r.exp <= warnLim).length;
  $('#sPerm').textContent = D.active.filter((r) => !r.exp).length;
  $('#actList').innerHTML = list.length ? list.map((r) => {
    const warn = r.exp && r.exp <= warnLim;
    const total = r.exp ? Math.max(1, r.exp - r.start) : 1;
    const pct = r.exp ? Math.max(0, Math.min(100, ((r.exp - now()) / total) * 100)) : 100;
    return `<div class="pd ${warn ? 'warn' : ''}"><div class="av">${ICON}<span class="dot ${r.online ? 'on' : ''}" title="${r.online ? t('online') : t('offline')}"></span></div>
      <div><h4>${esc(r.name)}</h4><div class="sub"><code>${esc(r.model)}</code> · ${t('outfit')} ${r.outfit} · ${esc(r.cid)}${r.note ? ' · ' + esc(r.note) : ''}</div>
        <div class="meta">${t('since')} ${dt(r.start)} · ${t('by')} ${esc(r.by || '?')}${r.exp ? ' · ' + t('expires') + ' ' + dt(r.exp) : ''}${warn ? ' · ' + t('warnSoon') : ''}</div>
        <div class="bar"><i style="width:${pct}%"></i></div></div>
      <div><div class="left">${leftTxt(r.exp)}${r.exp ? `<small>${t('left')}</small>` : ''}</div>
        <div class="acts"><button class="btn w sm" data-renew="${r.id}">${t('renew')}</button><button class="btn g sm" data-outfit="${r.id}">${t('outfitB')}</button>
        <button class="btn g sm" data-note="${r.id}">${t('noteB')}</button><button class="btn r sm" data-rm="${r.id}">${t('remove')}</button></div></div></div>`;
  }).join('') : `<div class="empty">${t('noAct')}</div>`;
}
function renderNew() {
  $('#nWho').innerHTML = `<option value="">${t('pick')}</option>` + D.players.map((p) => `<option value="${p.id}">#${p.id} · ${esc(p.name)}</option>`).join('');
  $('#pedList').innerHTML = D.peds.map((p) => `<option value="${esc(p.model)}">`).join('');
  $('#nDays').innerHTML = D.durations.map((d) => `<button class="chip ${d === days ? 'on' : ''}" data-d="${d}">${d === 0 ? t('perm') : d + ' ' + t('d')}</button>`).join('');
  sum();
}
function curDays() { const c = parseInt($('#nCustom').value, 10); return c > 0 ? c : days; }
function sum() { const d = curDays(); $('#nSum').textContent = d === 0 ? t('sumPerm') : t('sumDays').replace('{d}', d).replace('{date}', dt(now() + d * 86400)); }
function renderHist() {
  $('#histList').innerHTML = D.hist.length ? D.hist.map((r) => `<div class="li"><span class="tag ${r.status}">${t(r.status) || r.status}</span>
    <div class="grow"><b>${esc(r.name)}</b> · <code>${esc(r.model)}</code> · ${r.days ? r.days + ' ' + t('d') : t('perm')}<br><small>${dt(r.start)} → ${dt(r.ended)} · ${t('by')} ${esc(r.by || '?')}${r.note ? ' · ' + esc(r.note) : ''}</small></div></div>`).join('') : `<div class="empty">${t('noHist')}</div>`;
  $('#logList').innerHTML = (D.logs || []).length ? D.logs.map((l) => `<div class="li"><span class="tag">${esc(l.action)}</span><div class="grow">${esc(l.name)}<br><small>${esc(l.info)}</small></div><small>${dt(l.at)}</small></div>`).join('') : `<div class="empty">${t('noLogs')}</div>`;
}
function render() { renderActive(); renderNew(); renderHist(); }
function set(r) { if (r && r.data) D = r.data; if (r && r.msg) toast(r.msg, !r.ok); render(); }

// pergunta numa janelinha
function ask(title, html, onOk) {
  const p = document.createElement('div'); p.className = 'pop';
  p.innerHTML = `<div class="box"><h3>${esc(title)}</h3>${html}<div class="row end"><button class="btn o sm" data-c>${t('cancel')}</button><button class="btn w sm" data-k>${t('ok')}</button></div></div>`;
  document.body.appendChild(p);
  p.querySelector('[data-c]').onclick = () => p.remove();
  p.querySelector('[data-k]').onclick = async () => { await onOk(p); p.remove(); };
  return p;
}
$('#actList').addEventListener('click', (e) => {
  const b = e.target.closest('button'); if (!b || busy) return;
  const id = +(b.dataset.renew || b.dataset.outfit || b.dataset.rm || b.dataset.note);
  const r = D.active.find((x) => x.id === id); if (!r) return;
  if (b.dataset.renew) {
    let sel = 30;
    const p = ask(t('renewT') + ' · ' + r.name, `<div class="chips">${D.durations.map((d) => `<button class="chip ${d === sel ? 'on' : ''}" data-d="${d}">${d === 0 ? t('perm') : '+' + d + ' ' + t('d')}</button>`).join('')}</div>`,
      async () => { busy = true; set(await post('renew', { id, days: sel })); busy = false; });
    p.querySelectorAll('.chip').forEach((c) => (c.onclick = () => { sel = +c.dataset.d; p.querySelectorAll('.chip').forEach((x) => x.classList.toggle('on', x === c)); }));
  } else if (b.dataset.outfit) {
    ask(t('outfitT') + ' · ' + r.name, `<input class="inp" type="number" min="0" value="${r.outfit}" id="pOut">`, async (p) => { busy = true; set(await post('outfit', { id, outfit: +p.querySelector('#pOut').value })); busy = false; });
  } else if (b.dataset.note) {
    ask(t('noteT') + ' · ' + r.name, `<input class="inp" maxlength="250" value="${esc(r.note || '')}" id="pNote">`, async (p) => { busy = true; set(await post('note', { id, note: p.querySelector('#pNote').value })); busy = false; });
  } else if (b.dataset.rm) {
    ask(t('remove'), `<p class="muted" style="font-size:.85rem">${esc(t('confirmRm').replace('{n}', r.name))}</p>`, async () => { busy = true; set(await post('remove', { id })); busy = false; });
  }
});
$('#nDays').addEventListener('click', (e) => { const c = e.target.closest('[data-d]'); if (!c) return; days = +c.dataset.d; $('#nCustom').value = ''; renderNew(); });
$('#nCustom').addEventListener('input', sum);
$('#bGrant').onclick = async () => {
  if (busy) return;
  const target = $('#nCid').value.trim() || $('#nWho').value;
  const model = $('#nModel').value.trim();
  if (!target || !model) { toast(t('who') + ' + ' + t('model'), true); return; }
  busy = true; $('#bGrant').disabled = true;
  const r = await post('grant', { target, model, days: curDays(), outfit: +$('#nOutfit').value || 0, note: $('#nNote').value.trim() });
  busy = false; $('#bGrant').disabled = false;
  set(r);
  if (r && r.ok) { $('#nModel').value = ''; $('#nNote').value = ''; $('#nCid').value = ''; document.querySelector('[data-tab=active]').click(); }
};
$('#q').addEventListener('input', renderActive);
document.querySelectorAll('#tabs button').forEach((b) => b.addEventListener('click', () => {
  document.querySelectorAll('#tabs button').forEach((x) => x.classList.toggle('on', x === b));
  ({ active: '#pActive', new: '#pNew', hist: '#pHist', logs: '#pLogs' }) && ['active', 'new', 'hist', 'logs'].forEach((k) => ($('#p' + k[0].toUpperCase() + k.slice(1)).hidden = k !== b.dataset.tab));
}));
$('#bX').onclick = () => { $('#app').hidden = true; post('close'); };
$('#bLang').onclick = () => { lang = lang === 'pt' ? 'en' : 'pt'; post('lang', { lang }); applyLang(); if (D) render(); };
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && !$('#app').hidden && !document.querySelector('.pop')) { $('#app').hidden = true; post('close'); } });
setInterval(() => { if (D && !$('#app').hidden) renderActive(); }, 30000);
window.addEventListener('message', (e) => {
  const d = e.data || {};
  if (d.action === 'open') { D = d.data; lang = D.lang || lang; applyLang(); render(); $('#app').hidden = false; }
});
applyLang();
