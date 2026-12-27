/* Garden · volume das telas em 30% */
(function () { if (window.__gardenVol) return; window.__gardenVol = 0.3; })();
// Garden-Bueiros · painel da staff
const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'Garden-Underworld_c';
const $ = (s) => document.querySelector(s);
const post = (n, d = {}) => fetch(`https://${RES}/${n}`, { method: 'POST', body: JSON.stringify(d) }).then((r) => r.json()).catch(() => null);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
let lang = 'pt', D = null, tab = 'cima';
const TX = {
  pt: { title: 'Bueiros', tUp: 'Bueiros da cidade', tDown: 'Saídas do Submundo', tDream: 'Lugares do sonho', tLogs: 'Registro', mark: 'Marcar', aim: 'Marcar com a mira (voando)', sUp: 'bueiros', sDown: 'saídas', sDream: 'sonhos',
    hDream: 'Marcar ponto do sonho aqui', pDream: 'Quem bebe o Beba-me acorda num destes pontos (sorteado) e fica 1 minuto no sonho lúcido. Fique no lugar exato (pode ser voando).',
    hUp: 'Marcar bueiro aqui', pUp: 'Fique em cima da tampa (pode ser voando no noclip) e marque. Quem entrar por qualquer bueiro aparece numa saída sorteada lá embaixo.',
    hDown: 'Marcar saída aqui', pDown: 'Fique no ponto exato do Submundo onde a pessoa aparece ao descer. Subindo por aqui, ela sai num bueiro sorteado da cidade.',
    ph: 'Nome (opcional), ex.: Bueiro do Banco', go: 'GPS', tp: 'Ir', del: 'Remover', by: 'por', none: 'Nada marcado ainda.', noLogs: 'Nada registrado ainda.' },
  en: { title: 'Manholes', tUp: 'City manholes', tDown: 'Underworld exits', tDream: 'Dream spots', tLogs: 'Log', mark: 'Mark', aim: 'Mark with the crosshair (flying)', sUp: 'manholes', sDown: 'exits', sDream: 'dreams',
    hDream: 'Mark a dream spot here', pDream: 'Whoever drinks the Drink Me wakes at one of these spots (random) and stays 1 minute in the lucid dream. Stand on the exact spot (works flying).',
    hUp: 'Mark a manhole here', pUp: 'Stand on the lid (you can fly with noclip) and mark it. Anyone going down any manhole comes out at a random exit below.',
    hDown: 'Mark an exit here', pDown: 'Stand on the exact Underworld spot where people appear. Climbing up from here, they come out of a random city manhole.',
    ph: 'Name (optional), e.g. Bank manhole', go: 'GPS', tp: 'Go', del: 'Remove', by: 'by', none: 'Nothing marked yet.', noLogs: 'Nothing logged yet.' },
};
const t = (k) => (TX[lang] || TX.pt)[k] || k;
function when(ts) { const d = new Date(ts * 1000); return d.toLocaleDateString('pt-BR') + ' ' + d.toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' }); }
function applyLang() { document.querySelectorAll('[data-t]').forEach((e) => (e.textContent = t(e.dataset.t))); $('#bLang').textContent = lang.toUpperCase(); $('#mName').placeholder = t('ph'); }
function render() {
  if (!D) return;
  const pts = D.points || [];
  $('#markH').textContent = tab === 'cima' ? t('hUp') : tab === 'sonho' ? t('hDream') : t('hDown');
  $('#markP').textContent = tab === 'cima' ? t('pUp') : tab === 'sonho' ? t('pDream') : t('pDown');
  $('#sDream').textContent = pts.filter((p) => p.tipo === 'sonho').length;
  $('#sUp').textContent = pts.filter((p) => p.tipo === 'cima').length;
  $('#sDown').textContent = pts.filter((p) => p.tipo === 'baixo').length;
  const list = pts.filter((p) => p.tipo === tab);
  $('#list').innerHTML = list.length ? list.map((p) => `<div class="li"><span class="tag ${p.tipo}">#${p.id}</span>
      <div class="grow">${esc(p.nome || '')}<br><small>${p.x.toFixed(1)}, ${p.y.toFixed(1)}, ${p.z.toFixed(1)} · ${t('by')} ${esc(p.by || '?')}${p.at ? ' · ' + when(p.at) : ''}</small></div>
      <button class="btn g sm" data-go="${p.id}">${t('go')}</button><button class="btn g sm" data-tp="${p.id}">${t('tp')}</button><button class="btn o sm" data-del="${p.id}">${t('del')}</button></div>`).join('') : `<div class="empty">${t('none')}</div>`;
  $('#logList').innerHTML = (D.logs || []).length ? D.logs.map((l) => `<div class="li"><span class="tag">${esc(l.action)}</span><div class="grow">${esc(l.name)}<br><small>${esc(l.info)}</small></div><small>${when(l.at)}</small></div>`).join('') : `<div class="empty">${t('noLogs')}</div>`;
}
document.querySelectorAll('#tabs button').forEach((b) => b.addEventListener('click', () => {
  document.querySelectorAll('#tabs button').forEach((x) => x.classList.toggle('on', x === b));
  tab = b.dataset.tab;
  $('#pList').hidden = tab === 'logs'; $('#pLogs').hidden = tab !== 'logs';
  render();
}));
$('#bX').onclick = close;
$('#bLang').onclick = () => { lang = lang === 'pt' ? 'en' : 'pt'; post('lang', { lang }); applyLang(); render(); };
$('#bAim').onclick = () => { $('#adm').hidden = true; post('markMode', { tipo: tab, nome: $('#mName').value.trim() }); };
$('#bMark').onclick = async () => { const r = await post('mark', { tipo: tab, nome: $('#mName').value.trim() }); if (r) { D = r; $('#mName').value = ''; render(); } };
$('#list').addEventListener('click', async (e) => {
  const g = e.target.closest('[data-go]'), p = e.target.closest('[data-tp]'), d = e.target.closest('[data-del]');
  if (g) post('go', { id: +g.dataset.go });
  if (p) { $('#adm').hidden = true; post('tp', { id: +p.dataset.tp }); }
  if (d) { const r = await post('unmark', { id: +d.dataset.del }); if (r) { D = r; render(); } }
});
function close() { $('#adm').hidden = true; post('close'); }
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && !$('#adm').hidden) close(); });
window.addEventListener('message', (e) => {
  const d = e.data || {};
  if (d.action === 'lang') { lang = d.lang; applyLang(); render(); }
  else if (d.action === 'hide') $('#adm').hidden = true;
  else if (d.action === 'admin') { lang = d.lang || lang; D = d.data; applyLang(); render(); $('#adm').hidden = false; }
});
applyLang();

// ================= descida / subida (04/12) =================
const DT = {
  pt: { ey: 'Bueiros', down: 'Descendo ao Submundo', up: 'Subindo para a cidade', s1d: 'Tampa aberta', s2d: 'Descendo a escada de ferro', s3d: 'Carregando os túneis',
    s1u: 'Escada encontrada', s2u: 'Subindo a escada', s3u: 'Empurrando a tampa', load: 'carregando', ready: 'pronto', rel: 'Segure ALT para soltar da escada',
    revD: 'Submundo', revU: "Saint Denis", revDs: 'sob a cidade', revUs: 'de volta',
    tips: ['Lá embaixo é escuro: leve lanterna ou lampião.', 'Entulhos, caixotes e armários dos túneis podem ser vasculhados.', 'Os cofres centrais só abrem com gazua.', 'Para voltar, procure uma escada e segure ALT.'] },
  en: { ey: 'Manholes', down: 'Going down to the Underworld', up: 'Climbing up to town', s1d: 'Lid open', s2d: 'Climbing down the iron ladder', s3d: 'Loading the tunnels',
    s1u: 'Ladder found', s2u: 'Climbing the ladder', s3u: 'Pushing the lid', load: 'loading', ready: 'ready', rel: 'Hold ALT to let go of the ladder',
    revD: 'Underworld', revU: "Saint Denis", revDs: 'beneath the town', revUs: 'back again',
    tips: ['It is dark down there: bring a lantern.', 'Rubble, crates and lockers in the tunnels can be searched.', 'The central vaults only open with a lockpick.', 'To go back up, find a ladder and hold ALT.'] },
};
let dLang = 'pt', tipT = null, revT = null;
const dt = (k) => (DT[dLang] || DT.pt)[k];
function descent(d) {
  dLang = d.lang || lang;
  const up = d.dir === 'up';
  const el = $('#desc');
  el.className = up ? 'up' : '';
  el.hidden = false;
  const v = $('#dVid'); if (v) { v.classList.remove('on'); try { v.currentTime = 0; } catch (_) {} v.onplaying = () => v.classList.add('on'); const pr = v.play(); if (pr && pr.catch) pr.catch(() => {}); }
  $('#dEy').textContent = dt('ey');
  $('#dT').textContent = up ? dt('up') : dt('down');
  $('#dN').textContent = d.name || '';
  ['1', '2', '3'].forEach((n) => { const li = $(`#dSteps [data-s="${n}"]`); li.className = ''; li.textContent = dt('s' + n + (up ? 'u' : 'd')); });
  $('#dBar').style.width = '0%'; $('#dPct').textContent = '0%'; $('#dLoad').textContent = dt('load');
  $('#dReady').hidden = true; $('#dRT').textContent = dt('rel');
  const tips = dt('tips'); let i = Math.floor(Math.random() * tips.length);
  const tip = $('#dTip'); tip.textContent = tips[i];
  clearInterval(tipT);
  tipT = setInterval(() => { tip.classList.add('fade'); setTimeout(() => { i = (i + 1) % tips.length; tip.textContent = tips[i]; tip.classList.remove('fade'); }, 500); }, 4200);
}
function step(s) { document.querySelectorAll('#dSteps li').forEach((li) => { const n = +li.dataset.s; li.className = n < s ? 'ok' : n === s ? 'on' : ''; }); }
function progress(p) { const v = Math.round(Math.max(0, Math.min(1, p)) * 100); $('#dBar').style.width = v + '%'; $('#dPct').textContent = v + '%'; }
function ready() {
  step(4); progress(1); $('#dLoad').textContent = dt('ready'); clearInterval(tipT);
  setTimeout(() => { $('#desc').classList.add('ready'); $('#dReady').hidden = false; }, 350);
}
function reveal(d) {
  const el = $('#desc'); el.classList.add('out');
  setTimeout(() => { el.hidden = true; el.className = ''; const v = $('#dVid'); if (v) { v.pause(); v.classList.remove('on'); } }, 600);
  $('#rT').textContent = d.dir === 'up' ? dt('revU') : dt('revD');
  $('#rS').textContent = d.dir === 'up' ? dt('revUs') : dt('revDs');
  $('#rN').textContent = d.name || '';
  const r = $('#rev'); r.hidden = true; void r.offsetWidth; r.hidden = false;
  clearTimeout(revT); revT = setTimeout(() => (r.hidden = true), 5300);
}
window.addEventListener('message', (e) => {
  const d = e.data || {};
  if (d.action === 'descent') descent(d);
  else if (d.action === 'step') step(d.step);
  else if (d.action === 'progress') progress(d.pct);
  else if (d.action === 'ready') ready();
  else if (d.action === 'reveal') reveal(d);
});

// ================= clima e sons do Submundo (04/12) · /submundo_admin =================
(function () {
const post = (n, d = {}) => fetch(`https://${RES}/${n}`, { method: 'POST', body: JSON.stringify(d) }).then((r) => r.json()).catch(() => null);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
let lang = 'pt', D = null, S = null;
const $ = (s) => document.querySelector(s.replace(/#([A-Za-z])/g, '#c_$1'));
const TX = {
  pt: { title: 'Clima do Submundo', hWeather: 'Clima lá dentro', pWeather: 'Vale só para quem está dentro da caixa. Lá fora continua o clima da cidade (Garden-Clima).',
    hBlock: 'Bloquear', noRain: 'Chuva', noWind: 'Vento', noSnow: 'Neve no chão', hHour: 'Hora lá dentro', pHour: 'Arraste até o começo para usar a hora da cidade.',
    hTc: 'Filtro de cor', tcs: 'Força', hSound: 'Sons', amb: 'Som de fundo', fx: 'Barulhinhos (rato, gota, cano)', hZone: 'Caixa do Submundo',
    pZone: 'Centro = posição do ymap (origem das peças). A caixa vai de Z-3 até Z-3 + altura. "Centro aqui" usa o chão onde você está (pode ser voando).',
    w: 'Largura', l: 'Comprimento', h: 'Altura', here: 'Centro aqui', reset: 'Voltar ao padrão', save: 'Salvar para todos', city: 'da cidade', inside: 'Você está dentro', outside: 'Você está fora', tcPh: 'nenhum (digite para buscar)',
    W: { sunny: 'Sol', clouds: 'Nuvens', overcast: 'Nublado', overcastdark: 'Nublado escuro', misty: 'Névoa leve', fog: 'Neblina', highpressure: 'Seco', drizzle: 'Garoa', shower: 'Pancada', rain: 'Chuva', thunder: 'Trovoada', thunderstorm: 'Tempestade', sandstorm: 'Poeira' } },
  en: { title: 'Underworld weather', hWeather: 'Weather inside', pWeather: 'Only for players inside the box. Outside, the city weather (Garden-Clima) keeps running.',
    hBlock: 'Block', noRain: 'Rain', noWind: 'Wind', noSnow: 'Snow on ground', hHour: 'Time inside', pHour: 'Drag to the start to use the city time.',
    hTc: 'Color filter', tcs: 'Strength', hSound: 'Sounds', amb: 'Ambience', fx: 'Small noises (rat, drip, pipe)', hZone: 'Underworld box',
    pZone: 'Center = ymap position (pieces origin). The box goes from Z-3 to Z-3 + height. "Center here" uses the ground where you stand (works flying).',
    w: 'Width', l: 'Length', h: 'Height', here: 'Center here', reset: 'Back to default', save: 'Save for everyone', city: 'city time', inside: 'You are inside', outside: 'You are outside', tcPh: 'none (type to search)',
    W: { sunny: 'Sunny', clouds: 'Clouds', overcast: 'Overcast', overcastdark: 'Dark overcast', misty: 'Misty', fog: 'Fog', highpressure: 'Dry', drizzle: 'Drizzle', shower: 'Shower', rain: 'Rain', thunder: 'Thunder', thunderstorm: 'Storm', sandstorm: 'Dust' } },
};
const t = (k) => (TX[lang] || TX.pt)[k] ?? k;
const ICON = { sunny: '<circle cx="12" cy="12" r="4"/><path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.6 5.6l1.4 1.4M17 17l1.4 1.4M5.6 18.4 7 17M17 7l1.4-1.4"/>',
  cloud: '<path d="M7 18h10a4 4 0 0 0 0-8 6 6 0 0 0-11.5 2A3 3 0 0 0 7 18z"/>', rain: '<path d="M7 14h10a4 4 0 0 0 0-8 6 6 0 0 0-11.5 2A3 3 0 0 0 7 14z"/><path d="M9 17l-1 3M13 17l-1 3M17 17l-1 3"/>',
  fog: '<path d="M4 9h16M6 13h12M4 17h16"/>', bolt: '<path d="M7 14h10a4 4 0 0 0 0-8 6 6 0 0 0-11.5 2A3 3 0 0 0 7 14z"/><path d="m12 14-2 4h3l-2 4"/>' };
const ico = (w) => ICON[{ sunny: 'sunny', highpressure: 'sunny', clouds: 'cloud', overcast: 'cloud', overcastdark: 'cloud', misty: 'fog', fog: 'fog', sandstorm: 'fog', thunder: 'bolt', thunderstorm: 'bolt' }[w] || 'rain'];
function applyLang() {
  document.querySelectorAll('#c_adm [data-t]').forEach((e) => (e.textContent = t(e.dataset.t)));
  $('#bLang').textContent = lang.toUpperCase(); $('#tc').placeholder = t('tcPh');
}
function fmt(v) { const p = v * 100; return (p < 10 && p % 1 ? p.toFixed(1).replace('.', ',') : Math.round(p)) + '%'; }
// prévia ao vivo: manda para o jogo a cada mudança (só você vê; Salvar manda para todos)
let pvT = null; function pv() { clearTimeout(pvT); pvT = setTimeout(() => S && post('climaPreview', S), 60); }
// efeitos prontos (clima + filtro + força) para testar rápido
const PRE = [
  { k: 'p0', w: 'overcast', tc: '', s: 0.6 },
  { k: 'p1', w: 'misty', tc: 'int_extlight_small_fog', s: 0.6 },
  { k: 'p2', w: 'fog', tc: 'int_extlight_none_fog', s: 0.7 },
  { k: 'p3', w: 'overcastdark', tc: 'int_extlight_none_dark_fog', s: 0.8 },
  { k: 'p4', w: 'fog', tc: 'int_extlight_large_fog', s: 0.7 },
  { k: 'p5', w: 'overcastdark', tc: 'col_cave_deep', s: 0.8 },
  { k: 'p6', w: 'overcast', tc: 'mil_mine_cave_int', s: 0.7 },
  { k: 'p7', w: 'fog', tc: 'j_16_tunnel_int', s: 0.7 },
  { k: 'p8', w: 'fog', tc: 'Smuggler1FOG', s: 0.6 },
  { k: 'p9', w: 'misty', tc: 'bea_cave_artificial_ambient', s: 0.7 },
];
const PN = { pt: { hPre: 'Efeitos prontos (prévia ao vivo, só você vê)', p0: 'Limpo', p1: 'Névoa leve', p2: 'Neblina de túnel', p3: 'Breu com névoa', p4: 'Neblina forte', p5: 'Caverna funda', p6: 'Mina abandonada', p7: 'Túnel úmido', p8: 'Fumaça de contrabando', p9: 'Gruta iluminada' },
  en: { hPre: 'Ready effects (live preview, only you see it)', p0: 'Clear', p1: 'Light mist', p2: 'Tunnel fog', p3: 'Dark with fog', p4: 'Heavy fog', p5: 'Deep cave', p6: 'Old mine', p7: 'Damp tunnel', p8: 'Smuggler smoke', p9: 'Lit grotto' } };
(function () {
  const wb = $('#weathers'); if (!wb || document.getElementById('c_presets')) return;
  const h = document.createElement('div'); h.id = 'c_preH'; h.style.cssText = 'margin:2px 0 6px;opacity:.75;font-size:.85em';
  const box = document.createElement('div'); box.id = 'c_presets'; box.className = wb.className; box.style.marginBottom = '10px';
  wb.parentNode.insertBefore(h, wb); wb.parentNode.insertBefore(box, wb);
  box.addEventListener('click', (e) => { const b = e.target.closest('[data-p]'); if (!b || !S) return; const p = PRE[+b.dataset.p]; S.weather = p.w; S.tc = p.tc; S.tcs = p.s; render(); pv(); });
})();
function render() {
  if (!D) return;
  const pn = PN[lang] || PN.pt; const ph = document.getElementById('c_preH'); if (ph) ph.textContent = pn.hPre;
  const pb = document.getElementById('c_presets'); if (pb) pb.innerHTML = PRE.map((p, i) => `<button class="chip ${S.weather === p.w && (S.tc || '') === p.tc ? 'on' : ''}" data-p="${i}"><svg viewBox="0 0 24 24">${ico(p.w)}</svg>${esc(pn[p.k])}</button>`).join('');
  $('#weathers').innerHTML = D.weathers.map((w) => `<button class="chip ${S.weather === w ? 'on' : ''}" data-w="${w}"><svg viewBox="0 0 24 24">${ico(w)}</svg>${esc(t('W')[w] || w)}</button>`).join('');
  ['noRain', 'noWind', 'noSnow'].forEach((k) => ($('#' + k).checked = S[k] !== false));
  $('#hour').value = S.hour; $('#hourTxt').textContent = S.hour < 0 ? t('city') : String(S.hour).padStart(2, '0') + ':00';
  $('#tc').value = S.tc || ''; $('#tcs').value = S.tcs; $('#tcsTxt').textContent = fmt(S.tcs);
  $('#ambVol').value = S.ambVol; $('#ambTxt').textContent = fmt(S.ambVol); $('#fxVol').value = S.fxVol; $('#fxTxt').textContent = fmt(S.fxVol);
  $('#files').innerHTML = (D.sounds || []).map((f) => `<span class="${f.ok ? 'ok' : 'no'}">${esc(f.file.replace('sfx/', ''))}</span>`).join('');
  const z = S.zone; $('#zx').value = z.x.toFixed(1); $('#zy').value = z.y.toFixed(1); $('#zz').value = z.z.toFixed(1); $('#zsx').value = z.sx; $('#zsy').value = z.sy; $('#zsz').value = z.sz;
}
$('#weathers').addEventListener('click', (e) => { const b = e.target.closest('[data-w]'); if (b) { S.weather = b.dataset.w; render(); pv(); } });
['noRain', 'noWind', 'noSnow'].forEach((k) => $('#' + k).addEventListener('change', (e) => { S[k] = e.target.checked; pv(); }));
$('#hour').oninput = (e) => { S.hour = +e.target.value; $('#hourTxt').textContent = S.hour < 0 ? t('city') : String(S.hour).padStart(2, '0') + ':00'; pv(); };
$('#tc').oninput = (e) => { S.tc = e.target.value.trim(); pv(); };
$('#tcs').oninput = (e) => { S.tcs = +e.target.value; $('#tcsTxt').textContent = fmt(S.tcs); pv(); };
$('#ambVol').oninput = (e) => { S.ambVol = +e.target.value; $('#ambTxt').textContent = fmt(S.ambVol); setVol(S); };
$('#fxVol').oninput = (e) => { S.fxVol = +e.target.value; $('#fxTxt').textContent = fmt(S.fxVol); setVol(S); };
['zx', 'zy', 'zz', 'zsx', 'zsy', 'zsz'].forEach((id) => $('#' + id).addEventListener('change', (e) => { const k = { zx: 'x', zy: 'y', zz: 'z', zsx: 'sx', zsy: 'sy', zsz: 'sz' }[id]; S.zone[k] = +e.target.value; }));
$('#bHere').onclick = async () => { const r = await post('climaHere'); if (r) { S.zone.x = r.x; S.zone.y = r.y; S.zone.z = r.z; render(); } };
$('#bSave').onclick = async () => { const r = await post('climaSave', S); if (r) { D = r; S = JSON.parse(JSON.stringify(r.s)); render(); } };
$('#bReset').onclick = async () => { const r = await post('climaReset'); if (r) { D = r; S = JSON.parse(JSON.stringify(r.s)); render(); } };
$('#bX').onclick = close;
$('#bLang').onclick = () => { lang = lang === 'pt' ? 'en' : 'pt'; post('lang', { lang }); applyLang(); render(); };
function close() { $('#adm').hidden = true; post('climaClose'); }
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && !$('#adm').hidden) close(); });
fetch('data/timecycles.json').then((r) => r.json()).then((j) => { $('#tcList').innerHTML = j.map((n) => `<option value="${esc(n)}">`).join(''); }).catch(() => {});

// ================= sons do Submundo =================
// fundo em loop + barulhinhos soltos (cada um de um lado, volume variando), com fade ao entrar/sair
let AC = null, ambEl = null, ambGain = null, fxGain = null, on = false, fxT = null, SND = null, vols = { ambVol: .45, fxVol: .55 };
const master = () => window.__gardenVol || 0.3;
function ctx() {
  if (!AC) { AC = new (window.AudioContext || window.webkitAudioContext)(); ambGain = AC.createGain(); fxGain = AC.createGain(); ambGain.gain.value = 0; ambGain.connect(AC.destination); fxGain.connect(AC.destination); }
  if (AC.state === 'suspended') AC.resume().catch(() => {});
  return AC;
}
function setVol(s) {
  if (s) vols = { ambVol: s.ambVol ?? vols.ambVol, fxVol: s.fxVol ?? vols.fxVol };
  if (!AC) return;
  if (on) ambGain.gain.setTargetAtTime(vols.ambVol * master(), AC.currentTime, 0.4);
  fxGain.gain.value = vols.fxVol * master();
}
function shot() {
  clearTimeout(fxT);
  if (!on || !SND) return;
  const list = SND.oneShots || [];
  if (list.length) {
    const a = new Audio(list[Math.floor(Math.random() * list.length)]);
    a.onerror = () => {};
    try {
      const src = ctx().createMediaElementSource(a), pan = AC.createStereoPanner(), g = AC.createGain();
      pan.pan.value = Math.random() * 1.6 - 0.8; g.gain.value = 0.55 + Math.random() * 0.45;
      src.connect(g).connect(pan).connect(fxGain); a.play().catch(() => {});
    } catch (e) {}
  }
  const [mn, mx] = SND.every || [8, 25];
  fxT = setTimeout(shot, (mn + Math.random() * (mx - mn)) * 1000);
}
function amb(d) {
  SND = d.sounds || SND; if (d.s) vols = d.s;
  const fade = (SND && SND.fade) || 2.5;
  if (d.on) {
    on = true; ctx();
    if (!ambEl && SND && SND.ambient) {
      ambEl = new Audio(SND.ambient); ambEl.loop = true; ambEl.onerror = () => {};
      try { AC.createMediaElementSource(ambEl).connect(ambGain); } catch (e) {}
    }
    if (ambEl) ambEl.play().catch(() => {});
    ambGain.gain.cancelScheduledValues(AC.currentTime);
    ambGain.gain.setTargetAtTime(vols.ambVol * master(), AC.currentTime, fade / 3);
    fxGain.gain.value = vols.fxVol * master();
    clearTimeout(fxT); fxT = setTimeout(shot, 3000 + Math.random() * 4000);
  } else {
    on = false; clearTimeout(fxT);
    if (AC) { ambGain.gain.cancelScheduledValues(AC.currentTime); ambGain.gain.setTargetAtTime(0, AC.currentTime, fade / 3); }
    setTimeout(() => { if (!on && ambEl) ambEl.pause(); }, fade * 1000 + 200);
  }
}

window.addEventListener('message', (e) => {
  const d = e.data || {};
  if (d.action === 'clima') {
    lang = d.lang || lang; D = d.data; S = JSON.parse(JSON.stringify(D.s));
    const w = $('#where'); w.textContent = d.inside ? t('inside') : t('outside'); w.className = 'pill' + (d.inside ? ' in' : '');
    applyLang(); render(); $('#adm').hidden = false;
  } else if (d.action === 'lang') { lang = d.lang; applyLang(); render(); }
  else if (d.action === 'amb') amb(d);
  else if (d.action === 'vol') setVol(d.s);
});
applyLang();
})();

// ================= Beba-me: sono e sonho lúcido (04/12) =================
(function () {
  const TXD = {
    pt: { s1: 'Os olhos pesam...', s2: 'um sono profundo te puxa para baixo', k: 'Sonho lúcido', field: 'Além do vidro', end: 'acordando...' },
    en: { s1: 'Your eyes grow heavy...', s2: 'a deep sleep pulls you under', k: 'Lucid dream', field: 'Beyond the glass', end: 'waking up...' },
  };
  let tmr = null, total = 60, left = 60;
  const g = (id) => document.getElementById(id);
  const tt = (k, l) => (TXD[l] || TXD.pt)[k];
  function fmt(s) { s = Math.max(0, Math.ceil(s)); return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0'); }
  window.addEventListener('message', (e) => {
    const d = e.data || {};
    if (d.action !== 'dream') return;
    const l = d.lang || 'pt';
    if (d.step === 'sleep') {
      g('slT').textContent = tt('s1', l); g('slS').textContent = tt('s2', l);
      const s = g('sleep'); s.hidden = true; void s.offsetWidth; s.hidden = false;
      setTimeout(() => (s.hidden = true), 5200);
    } else if (d.step === 'start') {
      total = left = d.secs || 60;
      g('drK').textContent = tt('k', l); g('drN').textContent = tt('field', l);
      g('drT').textContent = fmt(left); g('drBar').style.width = '100%';
      const el = g('dream'); el.classList.remove('out', 'end'); el.hidden = false;
      clearInterval(tmr);
      const t0 = Date.now();
      tmr = setInterval(() => {
        left = total - (Date.now() - t0) / 1000;
        g('drT').textContent = fmt(left);
        g('drBar').style.width = Math.max(0, left / total * 100) + '%';
        el.classList.toggle('last', left <= 10);
        if (left <= 0) clearInterval(tmr);
      }, 200);
    } else if (d.step === 'end') {
      clearInterval(tmr); g('drT').textContent = tt('end', l); g('dream').classList.add('end');
    } else if (d.step === 'off') {
      clearInterval(tmr); const el = g('dream'); el.classList.add('out'); setTimeout(() => (el.hidden = true), 600);
    }
  });
})();
