'use strict';
/* Garden Mini-jogos · motor dos 10 minijogos (cada um: start(area, p, end)) */
(() => {
  const TX = {
    pt: { left: 'restam', time: 'tempo', ok: 'Conseguiu!', fail: 'Falhou', picks: 'gazuas', tries: 'tentativas', hits: 'acertos', press: 'aperte', hold: 'segure', release: 'solte na faixa',
      kLock: 'Mouse: mova a gazua · segure D ou clique: girar', kSafe: 'A / D: girar o disco · ESPAÇO: marcar o número', kWires: 'Clique nos fios na ordem do esquema', kTiming: 'ESPAÇO na faixa',
      kKeys: 'Digite a sequência', kMash: 'Aperte ESPAÇO rápido', kHold: 'Segure ESPAÇO e solte na faixa', kMemory: 'Repita a sequência', kCircle: 'ESPAÇO quando a agulha passar no arco', kBalance: 'A / D: mantenha a agulha no centro',
      order: 'Ordem', round: 'rodada', number: 'número', space: 'ESPAÇO', watch: 'Observe...', go: 'Sua vez!' },
    en: { left: 'left', time: 'time', ok: 'Success!', fail: 'Failed', picks: 'picks', tries: 'tries', hits: 'hits', press: 'press', hold: 'hold', release: 'release in the zone',
      kLock: 'Mouse: move the pick · hold D or click: turn', kSafe: 'A / D: turn the dial · SPACE: lock the number', kWires: 'Click the wires in the schematic order', kTiming: 'SPACE in the zone',
      kKeys: 'Type the sequence', kMash: 'Press SPACE fast', kHold: 'Hold SPACE and release in the zone', kMemory: 'Repeat the sequence', kCircle: 'SPACE when the needle crosses the arc', kBalance: 'A / D: keep the needle centered',
      order: 'Order', round: 'round', number: 'number', space: 'SPACE', watch: 'Watch...', go: 'Your turn!' },
  };
  const R = (a, b) => a + Math.random() * (b - a);
  const RI = (a, b) => Math.floor(R(a, b + 1));
  const el = (h) => { const d = document.createElement('div'); d.innerHTML = h.trim(); return d.firstChild; };
  let keyH = null, upH = null, raf = null, timers = [];
  const on = (fd, fu) => { keyH = fd; upH = fu || null; };
  let offs = [];
  const listen = (t, ev, f) => { t.addEventListener(ev, f); offs.push(() => t.removeEventListener(ev, f)); };
  const clearAll = () => { keyH = null; upH = null; held.clear(); offs.forEach((f) => f()); offs = []; if (raf) cancelAnimationFrame(raf); raf = null; timers.forEach(clearTimeout); timers = []; };
  // tecla lida pelo código físico (funciona com Caps Lock e em qualquer teclado)
  const keyOf = (e) => { const c = e.code || ''; if (c === 'Space' || e.key === ' ') return ' '; if (/^Key[A-Z]$/.test(c)) return c.slice(3).toLowerCase(); return String(e.key || '').toLowerCase(); };
  const held = new Set();
  const letGo = () => { const h = Array.from(held); held.clear(); if (upH) h.forEach((k) => upH(k)); };
  // enquanto há jogo na tela, a tecla é só dele: não clica em botão com foco, não rola a página
  document.addEventListener('keydown', (e) => { if (!cur) return; const k = keyOf(e); if (k === 'escape') return; e.preventDefault(); e.stopPropagation(); if (e.repeat || held.has(k)) return; held.add(k); if (keyH) keyH(k, e); }, true);
  document.addEventListener('keyup', (e) => { if (!cur) return; const k = keyOf(e); if (k === 'escape') return; e.preventDefault(); e.stopPropagation(); held.delete(k); if (upH) upH(k, e); }, true);
  window.addEventListener('blur', letGo);
  let cur = null;
  const loop = (f) => { let last = performance.now(); const step = (t) => { const dt = Math.min(0.05, (t - last) / 1000); last = t; if (f(dt) !== false) raf = requestAnimationFrame(step); }; raf = requestAnimationFrame(step); };

  const G = {};
  /* 1 · gazua */
  G.lockpick = (a, p, end, T) => {
    const d = p.difficulty; const sweet = RI(15, 165); const width = 25 - d * 3; let picks = Math.max(1, 4 - Math.floor(d / 2)); let ang = 90, turn = 0, dur = 1, turning = false;
    a.innerHTML = `<div class="lp"><svg viewBox="0 0 200 162"><path d="M20 110a80 80 0 0 1 160 0" class="lp-arc"/><g class="lp-cyl"><circle cx="100" cy="110" r="46" class="lp-c"/><rect x="96" y="70" width="8" height="30" rx="3" class="lp-key"/></g><line x1="100" y1="110" x2="100" y2="30" class="lp-pick"/></svg>
      <div class="mg-stat"><span>${T.picks}: <b id="pk">${picks}</b></span><div class="mg-meter"><i id="du"></i></div></div></div>`;
    const pick = a.querySelector('.lp-pick'), cyl = a.querySelector('.lp-cyl'), svg = a.querySelector('svg');
    listen(window, 'mousedown', () => { turning = true; }); listen(window, 'mouseup', () => { turning = false; });
    listen(window, 'mousemove', (e) => { if (turning) return; const r = svg.getBoundingClientRect(); const x = (e.clientX - r.left) / r.width * 200 - 100, y = 110 - (e.clientY - r.top) / r.height * 162; ang = Math.max(5, Math.min(175, Math.atan2(y, x) * 180 / Math.PI)); });
    on((k) => { if (k === 'd' || k === 'arrowright') turning = true; }, (k) => { if (k === 'd' || k === 'arrowright') turning = false; });
    a.__ctl = { auto: () => { ang = sweet; turning = true; } };
    loop((dt) => {
      const off = Math.abs(ang - sweet); const max = off <= width / 2 ? 1 : Math.max(0, 1 - (off - width / 2) / 40);
      if (turning) { turn = Math.min(max, turn + dt * 1.2); if (turn >= max && max < 1) { dur -= dt * (0.8 + d * 0.15); pick.classList.add('shake'); } } else { turn = Math.max(0, turn - dt * 2); pick.classList.remove('shake'); }
      pick.setAttribute('transform', `rotate(${90 - ang + turn * 0} 100 110)`); cyl.setAttribute('transform', `rotate(${turn * 90} 100 110)`); pick.setAttribute('transform', `rotate(${-(ang - 90) + turn * 90} 100 110)`);
      a.querySelector('#du').style.width = `${Math.max(0, dur) * 100}%`;
      if (turn >= 0.99 && max >= 1) { end(true); return false; }
      if (dur <= 0) { picks -= 1; a.querySelector('#pk').textContent = picks; dur = 1; turn = 0; turning = false; if (picks <= 0) { end(false); return false; } }
      return true;
    });
  };
  /* 2 · cofre */
  G.safe = (a, p, end, T) => {
    const d = p.difficulty; const n = 2 + Math.floor(d / 2); let since = 0; const code = Array.from({ length: n }, () => RI(0, 99)); let val = RI(0, 99), idx = 0, tries = 3, dir = 0, acc = 0;
    a.innerHTML = `<div class="sf"><div class="sf-dial"><div class="sf-ring" id="ring">${Array.from({ length: 20 }, (_, i) => `<i style="transform:rotate(${i * 18}deg)"><b>${i * 5}</b></i>`).join('')}</div><div class="sf-knob"><span id="sv">00</span></div><div class="sf-mark"></div></div>
      <div class="mg-stat"><div class="sf-code">${code.map((_, i) => `<span id="c${i}">··</span>`).join('')}</div><span>${T.tries}: <b id="tr">${tries}</b></span></div></div>`;
    const ring = a.querySelector('#ring'), sv = a.querySelector('#sv'), knob = a.querySelector('.sf-knob');
    const draw = () => { ring.style.transform = `rotate(${-val * 3.6}deg)`; sv.textContent = String(val).padStart(2, '0'); if (idx >= n) return; const df = Math.abs(val - code[idx]); const near = Math.min(df, 100 - df); knob.style.setProperty('--g', near === 0 ? 1 : near <= 8 - d ? (9 - d - near) / (9 - d) * .45 : 0); };
    const turnTo = (s) => { dir = s; since = 0; acc = 0; val = (val + s + 100) % 100; draw(); };
    on((k) => { if (k === 'a' || k === 'arrowleft') turnTo(-1); if (k === 'd' || k === 'arrowright') turnTo(1);
      if (k === ' ') { if (val === code[idx]) { a.querySelector('#c' + idx).textContent = String(val).padStart(2, '0'); a.querySelector('#c' + idx).classList.add('ok'); idx += 1; if (idx >= n) { end(true); return; } draw(); } else { tries -= 1; a.querySelector('#tr').textContent = tries; knob.classList.add('bad'); timers.push(setTimeout(() => knob.classList.remove('bad'), 300)); if (tries <= 0) end(false); } } },
    (k) => { if ((dir < 0 && (k === 'a' || k === 'arrowleft')) || (dir > 0 && (k === 'd' || k === 'arrowright'))) dir = 0; });
    a.__ctl = { auto: () => { val = code[idx]; draw(); if (keyH) keyH(' '); } };
    loop((dt) => { if (dir) { since += dt; if (since > 0.22) acc += dt * (since > 1 ? 30 : 16); while (acc >= 1) { acc -= 1; val = (val + dir + 100) % 100; } draw(); } return true; }); draw();
  };
  /* 3 · fios */
  G.wires = (a, p, end, T) => {
    const d = p.difficulty; const COL = ['#e2463c', '#2bb5d8', '#f2c14a', '#5cc76a', '#ffffff', '#b06ad8', '#ff8a3d', '#8d9299']; const n = Math.min(8, 4 + d);
    const cols = COL.slice(0, n).sort(() => Math.random() - 0.5); const order = cols.slice().sort(() => Math.random() - 0.5).slice(0, 2 + Math.ceil(d / 2)); let i = 0;
    a.innerHTML = `<div class="wr"><div class="wr-sch"><small>${T.order}</small>${order.map((c, k) => `<span style="--c:${c}">${k + 1}</span>`).join('')}</div>
      <div class="wr-box">${cols.map((c) => `<button class="wr-w" data-c="${c}" style="--c:${c}"><i></i></button>`).join('')}</div></div>`;
    a.querySelectorAll('.wr-w').forEach((b) => { b.onclick = () => { if (b.classList.contains('cut')) return; b.classList.add('cut'); if (b.dataset.c === order[i]) { i += 1; if (i >= order.length) end(true); } else { b.classList.add('bad'); end(false); } }; });
    a.__ctl = { auto: () => { const b = a.querySelector(`.wr-w[data-c="${order[i]}"]`); if (b) b.click(); } };
  };
  /* 4 · barra de tempo */
  G.timing = (a, p, end, T) => {
    const d = p.difficulty; const need = 2 + d, miss0 = Math.max(1, 3 - Math.floor(d / 2)); let hits = 0, miss = miss0, x = 0, v = 0.5 + d * 0.09, zone = 0, zw = 0.22 - d * 0.024;
    const nz = () => { zone = R(0.1, 0.9 - zw); };
    a.innerHTML = `<div class="tm"><div class="tm-bar"><div class="tm-z" id="z"></div><div class="tm-n" id="n"></div></div><div class="mg-stat"><span>${T.hits}: <b id="h">0/${need}</b></span><span>${T.tries}: <b id="m">${miss}</b></span></div></div>`;
    const z = a.querySelector('#z'), nn = a.querySelector('#n'); nz();
    const hit = () => { if (x >= zone && x <= zone + zw) { hits += 1; a.querySelector('#h').textContent = `${hits}/${need}`; z.classList.add('ok'); timers.push(setTimeout(() => z.classList.remove('ok'), 180)); if (hits >= need) return end(true); nz(); } else { miss -= 1; a.querySelector('#m').textContent = miss; nn.classList.add('bad'); timers.push(setTimeout(() => nn.classList.remove('bad'), 200)); if (miss <= 0) end(false); } };
    on((k) => { if (k === ' ') hit(); });
    a.__ctl = { auto: () => { if (x >= zone + zw * 0.2 && x <= zone + zw * 0.8) hit(); } };
    loop((dt) => { x += v * dt; if (x > 1) { x = 1; v = -v; } if (x < 0) { x = 0; v = -v; } z.style.left = zone * 100 + '%'; z.style.width = zw * 100 + '%'; nn.style.left = x * 100 + '%'; return true; });
  };
  /* 5 · sequência de teclas */
  G.keys = (a, p, end) => {
    const d = p.difficulty; const K = ['W', 'A', 'S', 'D', 'Q', 'E']; const seq = Array.from({ length: 4 + d }, () => K[RI(0, d >= 3 ? 5 : 3)]); let i = 0;
    a.innerHTML = `<div class="ks">${seq.map((k, j) => `<kbd id="k${j}">${k}</kbd>`).join('')}</div>`;
    a.querySelector('#k0').classList.add('cur');
    const press = (k) => { const e = a.querySelector('#k' + i); if (k.toUpperCase() === seq[i]) { e.classList.remove('cur'); e.classList.add('ok'); i += 1; if (i >= seq.length) return end(true); a.querySelector('#k' + i).classList.add('cur'); } else if (K.includes(k.toUpperCase())) { e.classList.add('bad'); end(false); } };
    on((k) => press(k)); a.__ctl = { auto: () => press(seq[i].toLowerCase()) };
  };
  /* 6 · força */
  G.mash = (a, p, end, T) => {
    const d = p.difficulty; let v = 0.15; const dec = 0.12 + d * 0.05;
    a.innerHTML = `<div class="ms"><div class="ms-bar"><i id="f"></i></div><kbd class="big">${T.space}</kbd></div>`;
    const f = a.querySelector('#f'), kb = a.querySelector('kbd');
    const tap = () => { v = Math.min(1, v + 0.075); kb.classList.add('dn'); timers.push(setTimeout(() => kb.classList.remove('dn'), 70)); if (v >= 1) end(true); };
    on((k) => { if (k === ' ') tap(); }); a.__ctl = { auto: tap };
    loop((dt) => { v = Math.max(0, v - dec * dt); f.style.width = v * 100 + '%'; return true; });
  };
  /* 7 · segurar e soltar */
  G.hold = (a, p, end, T) => {
    const d = p.difficulty; const rounds = 2 + Math.ceil(d / 2); let r = 0, v = 0, holding = false, zw = 0.19 - d * 0.018, zone = R(0.45, 0.85 - zw), speed = 0.4 + d * 0.06, tries = d <= 2 ? 3 : d <= 4 ? 2 : 1;
    a.innerHTML = `<div class="hd"><div class="hd-bar"><div class="tm-z" id="z"></div><i id="f"></i></div><div class="mg-stat"><span>${T.round}: <b id="r">1/${rounds}</b></span><span>${T.tries}: <b id="m">${tries}</b></span></div></div>`;
    const z = a.querySelector('#z'), f = a.querySelector('#f');
    const miss = () => { holding = false; v = 0; tries -= 1; a.querySelector('#m').textContent = Math.max(0, tries); f.parentElement.classList.add('bad'); timers.push(setTimeout(() => f.parentElement.classList.remove('bad'), 250)); if (tries <= 0) end(false); return tries > 0; };
    const release = () => { if (!holding) return; holding = false; if (v >= zone && v <= zone + zw) { r += 1; a.querySelector('#r').textContent = `${Math.min(rounds, r + 1)}/${rounds}`; if (r >= rounds) return end(true); v = 0; zone = R(0.4, 0.9 - zw); } else miss(); };
    on((k) => { if (k === ' ') holding = true; }, (k) => { if (k === ' ') release(); });
    a.__ctl = { auto: () => { if (!holding) holding = true; else if (v >= zone + zw * 0.3) release(); } };
    loop((dt) => { if (holding) { v += speed * dt; if (v >= 1 && !miss()) return false; } z.style.left = zone * 100 + '%'; z.style.width = zw * 100 + '%'; f.style.width = v * 100 + '%'; return true; });
  };
  /* 8 · memória */
  G.memory = (a, p, end, T) => {
    const d = p.difficulty; const len = 3 + d; const seq = Array.from({ length: len }, () => RI(0, 8)); let i = 0, show = true;
    const SYM = ['M12 3l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.4 6.8 19.1l1-5.8L3.5 9.2l5.9-.9z', 'M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z', 'M4 12h16M12 4v16', 'M5 5h14v14H5z', 'M12 3 3 20h18z', 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z', 'M3 12c3-6 15-6 18 0-3 6-15 6-18 0z', 'M6 4l12 16M18 4 6 20', 'M12 2v20M2 12h20M5 5l14 14M19 5 5 19'];
    a.innerHTML = `<div class="mm-w" id="mw">${T.watch}</div><div class="mm">${Array.from({ length: 9 }, (_, k) => `<button class="mm-t" data-k="${k}"><svg viewBox="0 0 24 24"><path d="${SYM[k]}"/></svg></button>`).join('')}</div>`;
    const tiles = a.querySelectorAll('.mm-t');
    seq.forEach((k, j) => { timers.push(setTimeout(() => { tiles[k].classList.add('lit'); timers.push(setTimeout(() => tiles[k].classList.remove('lit'), 380 - d * 30)); }, 500 + j * (650 - d * 60))); });
    timers.push(setTimeout(() => { show = false; a.querySelector('.mm').classList.add('go'); a.querySelector('#mw').textContent = T.go; a.querySelector('#mw').classList.add('on'); }, 500 + len * (650 - d * 60)));
    const press = (k) => { if (show) return; tiles[k].classList.add('lit'); timers.push(setTimeout(() => tiles[k].classList.remove('lit'), 150)); if (k === seq[i]) { i += 1; if (i >= len) end(true); } else { tiles[k].classList.add('bad'); end(false); } };
    tiles.forEach((t) => { t.onclick = () => press(Number(t.dataset.k)); });
    a.__ctl = { auto: () => press(seq[i]) };
  };
  /* 9 · círculo */
  G.circle = (a, p, end, T) => {
    const d = p.difficulty; const rounds = 2 + d; let r = 0, ang = 0, speed = 130 + d * 22, arc = 0, aw = 54 - d * 6, tries = Math.max(1, 3 - Math.floor(d / 2));
    const na = () => { arc = (((ang % 360) + R(110, 280)) % 360 + 360) % 360; };
    a.innerHTML = `<div class="cc"><svg viewBox="0 0 120 120"><circle cx="60" cy="60" r="48" class="cc-r"/><path id="arc" class="cc-a"/><line x1="60" y1="60" x2="60" y2="14" id="nd" class="cc-n"/><circle cx="60" cy="60" r="5" class="cc-h"/></svg><div class="mg-stat"><span>${T.round}: <b id="r">1/${rounds}</b></span><span>${T.tries}: <b id="m">${tries}</b></span></div></div>`;
    const arcP = a.querySelector('#arc'), nd = a.querySelector('#nd');
    const drawArc = () => { const s = (arc - 90) * Math.PI / 180, e = (arc + aw - 90) * Math.PI / 180; arcP.setAttribute('d', `M${60 + 48 * Math.cos(s)} ${60 + 48 * Math.sin(s)} A48 48 0 0 1 ${60 + 48 * Math.cos(e)} ${60 + 48 * Math.sin(e)}`); };
    na(); drawArc();
    const hit = () => { const x = (((ang - arc) % 360) + 360) % 360; if (x <= aw) { r += 1; a.querySelector('#r').textContent = `${Math.min(rounds, r + 1)}/${rounds}`; if (r >= rounds) return end(true); na(); drawArc(); speed *= 1.04; } else { tries -= 1; a.querySelector('#m').textContent = tries; nd.classList.add('bad'); timers.push(setTimeout(() => nd.classList.remove('bad'), 250)); if (tries <= 0) end(false); } };
    on((k) => { if (k === ' ') hit(); });
    a.__ctl = { auto: () => { const x = (((ang - arc) % 360) + 360) % 360; if (x >= aw * 0.2 && x <= aw * 0.8) hit(); } };
    loop((dt) => { ang += speed * dt; nd.setAttribute('transform', `rotate(${ang} 60 60)`); return true; });
  };
  /* 10 · equilíbrio */
  G.balance = (a, p, end) => {
    const d = p.difficulty; let x = 0, v = 0, push = 0, prog = 0, bad = 0, wind = 0, wt = 0, auto = false; const pull = 0.5 + d * 0.22, gust = 0.35 + d * 0.13, need = 5 + d;
    a.innerHTML = `<div class="bl"><div class="bl-track"><div class="bl-safe"></div><div class="bl-n" id="n"></div></div><div class="ms-bar"><i id="f"></i></div><div class="bl-warn"><i id="w"></i></div></div>`;
    const n = a.querySelector('#n'), f = a.querySelector('#f'), w = a.querySelector('#w');
    on((k) => { if (k === 'a' || k === 'arrowleft') push = -1; if (k === 'd' || k === 'arrowright') push = 1; }, (k) => { if ((push < 0 && (k === 'a' || k === 'arrowleft')) || (push > 0 && (k === 'd' || k === 'arrowright'))) push = 0; });
    a.__ctl = { auto: () => { auto = true; } };
    loop((dt) => {
      wt -= dt; if (wt <= 0) { wt = R(0.5, 1.1); wind = (Math.random() < 0.5 ? -1 : 1) * R(0.5, 1) * gust; }   // rajada: empurra para um lado e troca
      const p_ = auto ? Math.max(-1, Math.min(1, -(x * 5 + v * 3))) : push;
      v += (x * pull + wind + p_ * (1.7 + d * 0.12)) * dt; v *= Math.exp(-1.6 * dt); x += v * dt; if (Math.abs(x) > 1) { x = Math.sign(x); v = 0; }
      const inside = Math.abs(x) < 0.28; prog = Math.min(1, Math.max(0, prog + (inside ? 1 / need : -0.05) * dt)); bad = inside ? Math.max(0, bad - dt) : bad + dt;
      n.style.left = (50 + x * 48) + '%'; f.style.width = prog * 100 + '%'; w.style.width = Math.min(100, bad / 2.5 * 100) + '%';
      if (prog >= 1) { end(true); return false; } if (bad >= 2.5) { end(false); return false; } return true;
    });
  };

  /* ------------------------------------------------------------------ moldura comum */
  const KEYS = { lockpick: 'kLock', safe: 'kSafe', wires: 'kWires', timing: 'kTiming', keys: 'kKeys', mash: 'kMash', hold: 'kHold', memory: 'kMemory', circle: 'kCircle', balance: 'kBalance' };
  window.GMG = {
    list: Object.keys(G),
    start(game, p, done) {
      this.abort();
      if (!G[game]) game = 'timing';
      if (document.activeElement && document.activeElement !== document.body) document.activeElement.blur(); // o botão "Testar" não pode ficar com o foco
      const T = TX[p.lang] || TX.pt; const time = Math.max(3, Number(p.time) || 30); const dif = Math.max(1, Math.min(5, Math.floor(Number(p.difficulty)) || 2)); p.difficulty = dif;
      const box = el(`<div class="mg-card"><div class="mg-head"><span class="mg-t">${String(p.label || '').replace(/</g, '&lt;')}</span><span class="mg-d">${'<i></i>'.repeat(dif)}${'<i class="o"></i>'.repeat(5 - dif)}</span></div>
        <div class="mg-area"></div><div class="mg-time"><i></i></div><div class="mg-k">${T[KEYS[game]] || ''}</div></div>`);
      const wrap = document.getElementById('mgwrap'); wrap.innerHTML = ''; wrap.appendChild(box);
      const area = box.querySelector('.mg-area'); const tb = box.querySelector('.mg-time i'); const t0 = performance.now();
      // cada partida é um objeto próprio: a que terminou nunca mexe na próxima
      const run = { over: false, sent: false, area };
      run.close = (ok) => { if (run.sent) return; run.sent = true; clearTimeout(run.t); box.remove(); if (cur === run) { clearAll(); cur = null; } done(ok); };
      run.fin = (ok) => { if (run.over) return; run.over = true; clearAll(); box.classList.add(ok ? 'win' : 'lose'); box.insertAdjacentHTML('beforeend', `<div class="mg-res">${ok ? T.ok : T.fail}</div>`); run.t = setTimeout(() => run.close(ok), 900); };
      cur = run;
      const tick = () => { if (run.over) return; const left = 1 - (performance.now() - t0) / 1000 / time; tb.style.width = Math.max(0, left) * 100 + '%'; if (left <= 0) run.fin(false); else timers.push(setTimeout(tick, 100)); };
      try { G[game](area, p, run.fin, T); tick(); } catch (e) { console.error('[Garden-Minijogos]', game, e); run.close(false); }
    },
    abort() { if (cur) cur.close(false); },          // fecha na hora e avisa quem chamou
    stop() { if (cur && !cur.over) cur.fin(false); }, // desistiu (ESC): mostra "Falhou" e fecha
    auto() { if (cur && !cur.over && cur.area.__ctl) cur.area.__ctl.auto(); },
    active() { return !!cur && !cur.over; },
    busy() { return !!cur; },
  };
})();
