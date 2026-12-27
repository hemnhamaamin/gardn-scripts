// ============================================================================
//  Garden Rádio · rádio de mesa VINTAGE (tela + botãozinho do canto + fitas cassete)
//  Usa o que já existe no app.js: S, AU, post, esc, ic, close, clamp, nowSrv, $
// ============================================================================
const VT = {
  pt: { freq: 'FREQ', freqT: 'Frequência', freqOpen: 'Aberta', freqHint: 'Só escuta a transmissão feita nesta frequência. Aberta = transmissão normal.', freqSet: 'Sintonizar', mode: 'Modo', vol: 'Volume', radio: 'Rádio', tape: 'Fita', live: 'NO AR', official: 'COMUNICADO', program: 'Programação da semana',
    nothing: 'Ninguém no ar', noSig: 'Sem sinal', weak: 'sinal fraco', noTape: 'Sem fita', insert: 'Clique para colocar uma fita',
    off: 'Desligada', paused: 'Pausada', stopped: 'Parada', empty: 'Fita vazia', pick: 'Escolha a fita', none: 'Você não tem nenhuma fita.',
    stop: 'Parar', eject: 'Ejetar fita', rew: 'Voltar música', play: 'Tocar', ff: 'Passar música', pause: 'Pausar', power: 'Ligar / desligar',
    liveTape: 'Transmissão no ar: gire para R', keys: 'roda do mouse no volume · %s ou ESC fecha', back: 'Voltar', track: 'faixa',
    range: 'RAIO', rangeT: 'Alcance do som', rangeHint: 'Até onde as pessoas escutam esta rádio. O círculo no chão mostra o alcance enquanto você ajusta.', rangeOk: 'Salvar', locked: 'Só o dono mexe nesta rádio', lockedOf: 'Rádio de %s · só o dono mexe' },
  en: { freq: 'FREQ', freqT: 'Frequency', freqOpen: 'Open', freqHint: 'Only plays broadcasts made on this frequency. Open = regular broadcast.', freqSet: 'Tune', mode: 'Mode', vol: 'Volume', radio: 'Radio', tape: 'Tape', live: 'ON AIR', official: 'ANNOUNCEMENT', program: 'Weekly program',
    nothing: 'Nobody on the air', noSig: 'No signal', weak: 'weak signal', noTape: 'No tape', insert: 'Click to put a tape in',
    off: 'Off', paused: 'Paused', stopped: 'Stopped', empty: 'Empty tape', pick: 'Choose a tape', none: 'You have no tapes.',
    stop: 'Stop', eject: 'Eject tape', rew: 'Previous song', play: 'Play', ff: 'Next song', pause: 'Pause', power: 'Turn on / off',
    liveTape: 'Broadcast on the air: turn to R', keys: 'mouse wheel on volume · %s or ESC closes', back: 'Back', track: 'track',
    range: 'RANGE', rangeT: 'Sound range', rangeHint: 'How far people hear this radio. The circle on the ground shows the range while you adjust it.', rangeOk: 'Save', locked: 'Only the owner can use this radio', lockedOf: '%s\'s radio · only the owner can use it' },
};
const vt = (k, a) => { const s = (VT[S.lang] || VT.pt)[k] ?? k; return a !== undefined ? s.replace('%s', a) : s; };
const VI = {
  stop: '<rect x="6" y="6" width="12" height="12" rx="1.5"/>',
  eject: '<path d="M12 5l7 8H5z"/><rect x="5" y="16" width="14" height="3" rx="1"/>',
  rew: '<path d="M11 6v12L3 12zM21 6v12l-8-6z"/>',
  play: '<path d="M7 5v14l12-7z"/>',
  ff: '<path d="M3 6v12l8-6zM13 6v12l8-6z"/>',
  pause: '<rect x="6" y="5" width="4" height="14" rx="1"/><rect x="14" y="5" width="4" height="14" rx="1"/>',
  radio: '<rect x="3" y="8" width="18" height="12" rx="2"/><circle cx="8.5" cy="14" r="3"/><path d="M14 12h4M14 15h4M7 8l9-5"/>',
  tape: '<rect x="2.5" y="6" width="19" height="12" rx="2"/><circle cx="8" cy="12" r="2"/><circle cx="16" cy="12" r="2"/><path d="M8 14h8M6 18l2-3h8l2 3"/>',
};
const vic = (n, fill) => `<svg viewBox="0 0 24 24" class="${fill ? 'fill' : ''}">${VI[n]}</svg>`;

// ---------------------------------------------------------------- FITAS: som
const TP = { a: new Audio(), durs: {}, cur: '', tape: 0, trk: 0, t0: 0, master: 0.6 };
TP.a.preload = 'auto';
const tapeList = () => { const t = (AU.station || {}).tapes; return Array.isArray(t) ? t : Object.values(t || {}); };
const tapeOf = (i) => tapeList()[(i || 0) - 1] || null;
const tracksOf = (i) => { const tp = tapeOf(i); const tr = tp && tp.tracks; return Array.isArray(tr) ? tr : Object.values(tr || {}); };
const tapeUrl = (i, tr) => `audio/fitas/${encodeURIComponent(tapeOf(i).folder)}/${encodeURIComponent(tr.file)}?v=${(AU.station || {}).ver || 1}`;
function loadDurs(i) {
  tracksOf(i).forEach((tr) => {
    const u = tapeUrl(i, tr);
    if (TP.durs[u] !== undefined) return;
    TP.durs[u] = 0;
    const a = new Audio(); a.preload = 'metadata';
    a.onloadedmetadata = () => { TP.durs[u] = a.duration || 0; if (AU.mode === 'tape') tapeUpdate(); };
    a.src = u;
  });
}
// onde a fita está agora (cada rádio tem a sua faixa e o seu começo)
function tapePos(i, trk, t0, paused, poff) {
  const tr = tracksOf(i), n = tr.length;
  if (!n) return null;
  const durs = tr.map((x) => TP.durs[tapeUrl(i, x)] || 0);
  let k = ((trk || 0) % n + n) % n;
  if (paused) return { i: k, off: poff || 0, dur: durs[k] };
  let el = Math.max(0, nowSrv() - (t0 || 0));
  if (durs.every((d) => d > 0)) el %= durs.reduce((a, b) => a + b, 0);
  let g = 0;
  while (durs[k] && el >= durs[k] && g++ < 500) { el -= durs[k]; k = (k + 1) % n; }
  return { i: k, off: el, dur: durs[k] };
}
function tapeUpdate() {
  const want = AU.mode === 'tape' && AU.level > 0.01 && tracksOf(TP.tape).length;
  if (!want) { if (!TP.a.paused) TP.a.pause(); return; }
  loadDurs(TP.tape);
  const p = tapePos(TP.tape, TP.trk, TP.t0, false, 0);
  if (!p) return;
  const url = tapeUrl(TP.tape, tracksOf(TP.tape)[p.i]);
  if (TP.cur !== url) {
    TP.cur = url;
    // continua de onde a fita está (não volta para o começo da faixa)
    audLoad(TP.a, url, () => { const q = tapePos(TP.tape, TP.trk, TP.t0, false, 0); return q && tapeUrl(TP.tape, tracksOf(TP.tape)[q.i]) === url ? q.off : 0; }, () => TP.cur === url);
    // já deixa a próxima faixa baixada
    const tr = tracksOf(TP.tape); if (tr.length > 1) audBlob(tapeUrl(TP.tape, tr[(p.i + 1) % tr.length])).catch(() => { });
  } else {
    if (Math.abs(TP.a.currentTime - p.off) > 2.5 && TP.a.readyState >= 1 && !TP.a.seeking) { try { TP.a.currentTime = p.off; } catch (e) { } }
    if (TP.a.paused && TP.a.readyState >= 1) TP.a.play().catch(() => { });
  }
  TP.a.volume = clamp(AU.level * TP.master, 0, 1);
}
TP.a.addEventListener('ended', () => { TP.cur = ''; tapeUpdate(); });
setInterval(() => { if (AU.mode === 'tape') tapeUpdate(); }, 1500);
window.tapeRadio = (m) => {
  if (!m.tape) { TP.master = m.tmaster ?? TP.master; if (!TP.a.paused) TP.a.pause(); return; } // longe do rádio: só pausa, sem perder a faixa
  if (m.tape !== TP.tape || m.trk !== TP.trk || m.t0 !== TP.t0) TP.cur = '';
  TP.tape = m.tape || 0; TP.trk = m.trk || 0; TP.t0 = m.t0 || 0; TP.master = m.tmaster ?? TP.master;
  tapeUpdate();
};
window.tapeStation = () => { TP.durs = {}; TP.cur = ''; tapeUpdate(); };

// ---------------------------------------------------------------- botãozinho do canto
window.radioChip = (m) => {
  const el = $('radiochip');
  if (!m.show) { el.hidden = true; return; }
  el.hidden = false;
  el.classList.toggle('on', !!m.open);
  el.innerHTML = `<span class="rc-ico">${vic('radio')}</span><span class="rc-t"><b>${esc(m.title || '')}</b><small>${esc(m.sub || '')}</small></span><kbd>${esc(m.key || 'G')}</kbd>`;
};

// ---------------------------------------------------------------- tela
const RV = { drag: null, volT: null, pick: null };
function nowLine(d) {
  if (!d.on) return { a: vt('off'), b: '' };
  if (d.mode === 'radio') {
    if (d.signal <= 0) return { a: vt('noSig'), b: '' };
    if (d.live) return { a: `${d.live.kind === 'oficial' ? vt('official') : vt('live')} · ${d.live.title || d.station || ''}`, b: d.live.name || '' };
    return { a: d.program ? vt('program') : vt('nothing'), b: (d.station || '') + (d.weak ? ` · ${vt('weak')}` : '') };
  }
  if (!d.tape) return { a: vt('noTape'), b: '' };
  const tr = tracksOf(d.tape);
  if (!tr.length) return { a: vt('empty'), b: '' };
  const p = tapePos(d.tape, d.trk, d.t0, d.paused, d.poff);
  const name = (tr[p.i] || {}).label || '';
  const st = d.paused ? (p.off > 0 || p.i > 0 ? vt('paused') : vt('stopped')) : '';
  return { a: name, b: `${vt('track')} ${p.i + 1}/${tr.length} · ${mmss(p.off)}${p.dur ? ' / ' + mmss(p.dur) : ''}${st ? ' · ' + st : ''}` };
}
function needle(d) {
  if (!d.on) return 3;
  if (d.mode === 'radio') return 47;
  const tr = tracksOf(d.tape);
  if (!d.tape || !tr.length) return 8;
  const p = tapePos(d.tape, d.trk, d.t0, d.paused, d.poff);
  return 8 + (tr.length > 1 ? p.i / (tr.length - 1) : 0.5) * 84;
}
window.radioView = () => {
  const d = S.d || {}, root = $('radiop');
  root.hidden = false;
  if (d.tape) loadDurs(d.tape);
  const tp = tapeOf(d.tape), isTape = d.mode === 'tape', canT = d.on && isTape && d.tape && tracksOf(d.tape).length;
  const playing = canT && !d.paused;
  const nl = nowLine(d);
  const scaleTop = [550, 700, 900, 1200, 1600], scaleBot = [600, 800, 1100, 1400];
  const ticks = Array.from({ length: 49 }, (_, i) => `<i class="${i % 4 === 0 ? 'big' : ''}"></i>`).join('');
  const volA = -135 + (d.vol ?? 70) * 2.7;
  root.className = 'radiop' + (d.on ? '' : ' off') + (playing ? ' spin' : '');
  root.innerHTML = `
  <div class="vr-grille" data-drag>
    <div class="vr-mesh"></div>
    <div class="vr-badge">${esc(vt('radio'))}</div>
    <div class="vr-st">${esc(d.station || '')}</div>
    <div class="vr-top no-drag"><button class="vr-mini" data-v="lang">${S.lang.toUpperCase()}</button><button class="vr-mini" data-v="close">${ic('x')}</button></div>
    ${d.live && d.on ? `<div class="vr-onair ${isTape ? 'warn' : ''}"><i></i>${esc(isTape ? vt('liveTape') : (d.live.kind === 'oficial' ? vt('official') : vt('live')))}</div>` : ''}
  </div>
  <div class="vr-rule"></div>
  <div class="vr-mid">
    <div class="vr-kcol">
      <span class="vr-cap">${esc(vt('mode'))}</span>
      <div class="vr-kwrap">
        <span class="vr-side l ${!isTape ? 'on' : ''}">R</span>
        <button class="vr-knob" data-v="mode" title="${esc(vt('radio'))} / ${esc(vt('tape'))}"><span class="vr-kn" style="transform:rotate(${isTape ? 40 : -40}deg)"><i></i></span></button>
        <span class="vr-side r ${isTape ? 'on' : ''}">F</span>
      </div>
      <small class="vr-kl">${esc(isTape ? vt('tape') : vt('radio'))}</small>
      <button class="vr-mini vr-freq ${d.freq > 0 ? 'on' : ''}" data-v="freq" ${!d.on ? 'disabled' : ''}>${esc(vt('freq'))} ${d.freq > 0 ? Number(d.freq).toFixed(1) : esc(vt('freqOpen'))}</button>
      <button class="vr-mini vr-freq" data-v="range">${esc(vt('range'))} ${Math.round(d.range || 14)} m</button>
    </div>
    <div class="vr-center">
      <div class="vr-dial">
        <div class="vr-nums">${scaleTop.map((n) => `<span>${n}</span>`).join('')}</div>
        <div class="vr-ticks">${ticks}<b class="vr-needle" style="left:${needle(d)}%"></b></div>
        <div class="vr-nums b">${scaleBot.map((n) => `<span>${n}</span>`).join('')}</div>
      </div>
      <div class="vr-lcd"><div class="vr-lcd-a"><span>${esc(nl.a)}</span></div><small id="vrNowB">${esc(nl.b)}</small></div>
      <div class="vr-deck">
        <button class="vr-slot ${d.tape ? 'has' : ''}" data-v="slot" ${!d.on ? 'disabled' : ''}>
          ${d.tape && tp ? `<span class="vr-reel"></span><span class="vr-label${tp.legend ? ' legend' : ''}">${esc(L(tp.label))}</span><span class="vr-reel"></span>` : `<span class="vr-label empty">${esc(vt('noTape'))}</span>`}
        </button>
        <button class="vr-led ${d.on ? 'on' : ''} ${d.live && d.on ? 'blink' : ''}" data-v="power" title="${esc(vt('power'))}"></button>
      </div>
    </div>
    <div class="vr-kcol">
      <span class="vr-cap">${esc(vt('vol'))}</span>
      <div class="vr-kwrap">
        <span class="vr-side l">−</span>
        <div class="vr-knob vol" id="vrVol" title="${esc(vt('vol'))}"><span class="vr-kn" style="transform:rotate(${volA}deg)"><i></i></span></div>
        <span class="vr-side r">+</span>
      </div>
      <small class="vr-kl" id="vrVolN">${d.vol ?? 70}%</small>
    </div>
  </div>
  <div class="vr-keys">
    ${[['stop', 'stop'], ['eject', 'eject'], ['rew', 'rew'], ['play', 'play'], ['ff', 'ff'], ['pause', 'pause']].map(([k, i]) =>
      `<button class="vr-key ${(k === 'play' && playing) || (k === 'pause' && canT && d.paused) ? 'down' : ''}" data-v="${k}" title="${esc(vt(k))}" ${(k === 'eject' ? !(d.on && d.tape) : !canT) ? 'disabled' : ''}>${vic(i, true)}</button>`).join('')}
  </div>
  <div class="vr-foot">${d.can === false ? esc(d.oname ? vt('lockedOf', d.oname) : vt('locked')) : esc(vt('keys', d.key || 'G'))}</div>
  ${RV.pick ? pickHtml() : ''}
  ${RV.freq ? `<div class="vr-pick"><div class="vr-pick-c"><h4>${esc(vt('freqT'))}</h4><p class="vr-fh">${esc(vt('freqHint'))}</p>
      <input class="vr-fin" id="vrFreq" type="number" step="0.1" min="${d.fmin || 88}" max="${d.fmax || 108}" value="${d.freq > 0 ? Number(d.freq).toFixed(1) : ''}" placeholder="${(d.fmin || 88).toFixed(1)} - ${(d.fmax || 108).toFixed(1)}">
      <button class="vr-mini wide" data-v="freqok">${esc(vt('freqSet'))}</button><button class="vr-mini wide" data-v="freqopen">${esc(vt('freqOpen'))}</button><button class="vr-mini wide" data-v="freqx">${esc(vt('back'))}</button></div></div>` : ''}
  ${RV.range ? `<div class="vr-pick"><div class="vr-pick-c"><h4>${esc(vt('rangeT'))}</h4><p class="vr-fh">${esc(vt('rangeHint'))}</p>
      <div class="vr-rng"><input id="vrRange" type="range" min="${Math.round(d.rmin || 6)}" max="${Math.round(d.rmax || 30)}" step="1" value="${Math.round(RV.range.v)}"><b id="vrRangeN">${Math.round(RV.range.v)} m</b></div>
      <button class="vr-mini wide" data-v="rangeok">${esc(vt('rangeOk'))}</button><button class="vr-mini wide" data-v="rangex">${esc(vt('back'))}</button></div></div>` : ''}`;
  bindRadio(root, d);
};
function pickHtml() {
  const list = RV.pick.list || [];
  return `<div class="vr-pick"><div class="vr-pick-c"><h4>${vic('tape')} ${esc(vt('pick'))}</h4>
    ${list.length ? list.map((x) => { const tp = tapeOf(x.i) || {}; return `<button class="vr-tp${tp.legend ? ' legend' : ''}" data-tp="${x.i}"><span class="vr-cas">${vic('tape')}</span><b>${esc(L(tp.label))}</b><small>${tracksOf(x.i).length} ♪ · x${x.n}</small></button>`; }).join('') : `<p>${esc(vt('none'))}</p>`}
    <button class="vr-mini wide" data-v="pickx">${esc(vt('back'))}</button></div></div>`;
}
const rset = async (d) => { const r = await post('radioSet', d); if (r && r.data) { S.d = r.data; radioView(); } };
function bindRadio(root, d) {
  const on = (sel, fn) => root.querySelectorAll(sel).forEach((b) => b.onclick = fn);
  on('[data-v="close"]', close);
  on('[data-v="lang"]', () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); radioView(); });
  // 07/12 · rádio dos outros: só olha, não mexe em nada
  if (d.can === false) {
    root.classList.add('locked');
    root.querySelectorAll('[data-v]').forEach((b) => { if (b.dataset.v !== 'close' && b.dataset.v !== 'lang') { b.disabled = true; b.onclick = null; } });
    return;
  }
  // 07/12 · raio do som: o círculo no chão acompanha a barrinha
  on('[data-v="range"]', () => { RV.range = { v: d.range || 14 }; radioView(); post('radioRangeShow', { r: RV.range.v }); });
  on('[data-v="rangex"]', () => { RV.range = null; post('radioRangeShow', {}); radioView(); });
  on('[data-v="rangeok"]', () => { const v = RV.range ? RV.range.v : d.range; RV.range = null; post('radioRangeShow', {}); rset({ range: v }); });
  const rg = document.getElementById('vrRange');
  if (rg) rg.oninput = () => { RV.range.v = Number(rg.value); const n = document.getElementById('vrRangeN'); if (n) n.textContent = rg.value + ' m'; post('radioRangeShow', { r: RV.range.v }); };
  on('[data-v="power"]', () => { if (!d.on && window.radioSmp) window.radioSmp('radio_ligar', 0.8); rset({ on: !d.on }); });
  on('[data-v="mode"]', () => d.on && rset({ mode: d.mode === 'tape' ? 'radio' : 'tape' }));
  on('[data-v="freq"]', () => { if (!d.on) return; RV.freq = true; radioView(); const i = document.getElementById('vrFreq'); if (i) i.focus(); });
  on('[data-v="freqx"]', () => { RV.freq = false; radioView(); });
  on('[data-v="freqopen"]', () => { RV.freq = false; rset({ freq: 0 }); });
  on('[data-v="freqok"]', () => { const v = Number((document.getElementById('vrFreq') || {}).value); RV.freq = false; rset({ freq: v > 0 ? v : 0 }); });
  on('[data-v="slot"]', async () => {
    if (!d.on) return;
    if (d.tape) return;                      // com fita: use o botão ejetar
    RV.pick = { list: await post('radioTapes') || [] }; radioView();
  });
  on('[data-v="pickx"]', () => { RV.pick = null; radioView(); });
  root.querySelectorAll('[data-tp]').forEach((b) => b.onclick = async () => {
    RV.pick = null;
    const r = await post('radioInsert', { i: Number(b.dataset.tp) });
    if (r && r.data) S.d = r.data;
    radioView();
  });
  const cur = () => tapePos(d.tape, d.trk, d.t0, d.paused, d.poff) || { i: 0, off: 0 };
  on('[data-v="eject"]', async () => { const r = await post('radioEject'); if (r && r.data) { S.d = r.data; radioView(); } });
  on('[data-v="stop"]', () => rset({ stop: true }));
  on('[data-v="play"]', () => { if (d.paused) rset({ play: true }); });
  on('[data-v="pause"]', () => { if (d.paused) { rset({ play: true }); return; } const p = cur(); rset({ pause: true, at: p.i, off: p.off }); });
  on('[data-v="ff"]', () => rset({ track: cur().i + 1 }));
  on('[data-v="rew"]', () => { const p = cur(); rset({ track: p.off > 4 && !d.paused ? p.i : p.i - 1 }); });
  // volume: roda do mouse ou arrastar para cima/baixo
  const k = $('vrVol');
  const setVol = (v) => {
    v = clamp(Math.round(v), 0, 100);
    S.d.vol = v;
    k.querySelector('.vr-kn').style.transform = `rotate(${-135 + v * 2.7}deg)`;
    $('vrVolN').textContent = v + '%';
    clearTimeout(RV.volT); RV.volT = setTimeout(() => post('radioSet', { vol: v }), 250);
  };
  if (k) {
    k.onwheel = (e) => { e.preventDefault(); if (d.on) setVol((S.d.vol ?? 70) + (e.deltaY < 0 ? 5 : -5)); };
    k.onmousedown = (e) => { if (!d.on) return; e.preventDefault(); RV.drag = { y: e.clientY, v: S.d.vol ?? 70, set: setVol }; };
  }
}
window.addEventListener('mousemove', (e) => { if (RV.drag) RV.drag.set(RV.drag.v + (RV.drag.y - e.clientY) * 0.6); });
window.addEventListener('mouseup', () => { RV.drag = null; });
// relógio da fita na tela
setInterval(() => {
  if (S.view !== 'radio' || !S.d || $('radiop').hidden) return;
  const nl = nowLine(S.d), b = $('vrNowB');
  if (b && b.textContent !== nl.b) b.textContent = nl.b;
  const a = document.querySelector('.vr-lcd-a span'); if (a && a.textContent !== nl.a) a.textContent = nl.a;
  const n = document.querySelector('.vr-needle'); if (n) n.style.left = needle(S.d) + '%';
}, 500);
