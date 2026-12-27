// Garden Curral · minigames pequenos no canto, barra de tarefa e cartão da colmeia
const $ = (s) => document.querySelector(s);
const post = (n, d) => fetch(`https://${GetParentResourceName()}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).catch(() => {});
let game = null;           // { key(e,down), tick(dt), stop() }
let raf = null;

function end(win, score) {
  if (!game) return;
  game = null; cancelAnimationFrame(raf);
  $('#mgPlay').innerHTML += '';
  setTimeout(() => { $('#mg').hidden = true; }, 450);
  post('mgDone', { win, score: Math.max(0, Math.min(1, score || 0)) });
}
function loop(total, onTick) {
  const t0 = performance.now(); let last = t0;
  const step = (now) => {
    if (!game) return;
    const dt = (now - last) / 1000; last = now;
    const left = total - (now - t0) / 1000;
    $('#mgTime').style.width = Math.max(0, left / total * 100) + '%';
    if (onTick) onTick(dt);
    if (left <= 0) { game && game.timeout ? game.timeout() : end(false, 0); return; }
    raf = requestAnimationFrame(step);
  };
  raf = requestAnimationFrame(step);
}
const KEYS = [['W', '↑', 'w', 'arrowup'], ['A', '←', 'a', 'arrowleft'], ['S', '↓', 's', 'arrowdown'], ['D', '→', 'd', 'arrowright']];

// 1) Dar comida: sequência de teclas / feed: key sequence
function feed(cfg) {
  const n = cfg.keys || 4, total = cfg.time || 5;
  const seq = Array.from({ length: n }, () => KEYS[Math.floor(Math.random() * 4)]);
  let i = 0, errors = 0;
  const draw = () => { $('#mgPlay').innerHTML = seq.map((k, j) => `<span class="k ${j < i ? 'ok' : j === i ? 'on' : ''}">${k[1]}</span>`).join(''); };
  draw(); $('#mgInfo').textContent = `${i} / ${n}`;
  let t0 = performance.now();
  game = {
    key(e, down) {
      if (!down) return;
      const k = e.key.toLowerCase();
      if (!KEYS.some((x) => x[2] === k || x[3] === k)) return;
      if (seq[i][2] === k || seq[i][3] === k) { i++; draw(); $('#mgInfo').textContent = `${i} / ${n}`; if (i >= n) end(true, 1 - errors * 0.25 - (performance.now() - t0) / 1000 / total * 0.3); }
      else { errors++; const el = $('#mgPlay').children[i]; el.classList.add('bad'); setTimeout(() => el.classList.remove('bad'), 200); if (errors >= 3) end(false, 0); }
    }
  };
  loop(total);
}

// 2) Ordenhar: ← → quando acender / milk: left/right when lit
function milk(cfg) {
  const pulls = cfg.pulls || 10, win = cfg.window || 0.9;
  let hits = 0, miss = 0, want = null, timer = 0, gap = 0.35;
  $('#mgPlay').innerHTML = `<div class="teats"><div class="teat" id="tL">← A</div><div class="drops"><i id="drops" style="height:0"></i></div><div class="teat" id="tR">D →</div></div>`;
  const set = () => { $('#tL').className = 'teat' + (want === 'L' ? ' on' : ''); $('#tR').className = 'teat' + (want === 'R' ? ' on' : ''); };
  const info = () => { $('#mgInfo').textContent = `${hits} / ${pulls}`; $('#drops').style.height = (hits / pulls * 100) + '%'; };
  const flash = (side) => { const el = side === 'L' ? $('#tL') : $('#tR'); el.className = 'teat miss'; };
  const press = (side) => {
    if (!want) return;
    if (side === want) { hits++; info(); want = null; set(); gap = Math.max(0.15, 0.35 - hits * 0.015); if (hits >= pulls) end(true, hits / (hits + miss)); }
    else { miss++; flash(side); want = null; gap = 0.5; if (miss >= 4) end(false, 0); }
  };
  info();
  game = {
    key(e, down) { if (!down) return; const k = e.key.toLowerCase(); if (k === 'a' || k === 'arrowleft') press('L'); if (k === 'd' || k === 'arrowright') press('R'); },
  };
  loop(pulls * 1.6 + 4, (dt) => {
    if (want) { timer -= dt; if (timer <= 0) { miss++; flash(want); want = null; gap = 0.5; if (miss >= 4) end(false, 0); } }
    else { gap -= dt; if (gap <= 0) { want = Math.random() < 0.5 ? 'L' : 'R'; timer = Math.max(0.45, win - hits * 0.03); set(); } }
  });
}

// 3) Recolher ovos: segurar e soltar na faixa sem quebrar / eggs: hold and release in the band
function eggs(cfg) {
  const total = cfg.eggs || 3; let n = 0, ok = 0, val = 0, holding = false, zone = [0, 0];
  const newZone = () => { const s = 45 + Math.random() * 30; zone = [s, s + 14 - n * 2]; };
  newZone();
  $('#mgPlay').innerHTML = `<div class="eggwrap"><div class="grip"><div class="z" id="gz"></div><div class="f" id="gf"></div></div><div class="eggs">${Array.from({ length: total }, (_, i) => `<span class="egg" id="e${i}"></span>`).join('')}</div></div>`;
  const draw = () => { $('#gz').style.left = zone[0] + '%'; $('#gz').style.width = (zone[1] - zone[0]) + '%'; $('#gf').style.width = val + '%'; };
  const next = (good) => {
    $('#e' + n).className = 'egg ' + (good ? 'ok' : 'bad'); if (good) ok++; n++; val = 0; holding = false;
    $('#mgInfo').textContent = `${ok} / ${total}`;
    if (n >= total) return end(ok > 0, ok / total);
    newZone(); draw();
  };
  draw(); $('#mgInfo').textContent = `0 / ${total}`;
  game = {
    key(e, down) {
      if (e.code !== 'Space') return;
      if (down && !holding) { holding = true; }
      else if (!down && holding) { if (val >= zone[0] && val <= zone[1]) next(true); else if (val > 4) next(false); else { holding = false; val = 0; draw(); } }
    },
    timeout() { while (n < total) next(false); },
  };
  loop(total * 4 + 3, (dt) => {
    if (holding) { val += dt * (55 + n * 12); if (val >= 100) { val = 100; draw(); next(false); } else draw(); }
  });
}

const GAMES = { feed, milk, eggs };
window.addEventListener('keydown', (e) => {
  if (!game) return;
  if (e.key === 'x' || e.key === 'X' || e.key === 'Escape') return end(false, 0);
  if (e.code === 'Space') e.preventDefault();
  if (!e.repeat) game.key(e, true);
});
window.addEventListener('keyup', (e) => { if (game) game.key(e, false); });

let barT = null, cardT = null;
window.addEventListener('message', ({ data: m }) => {
  if (!m || !m.action) return;
  if (m.action === 'mg') {
    $('#mgTitle').textContent = m.title || ''; $('#mgHint').textContent = m.hint || ''; $('#mgCancel').textContent = m.cancel || '';
    $('#mgInfo').textContent = ''; $('#mg').hidden = false;
    (GAMES[m.kind] || feed)(m.cfg || {});
  }
  if (m.action === 'bar') {
    clearInterval(barT);
    if (!m.show) { $('#bar').hidden = true; return; }
    $('#barLabel').textContent = m.label || ''; $('#barHint').textContent = m.hint || ''; $('#bar').hidden = false;
    const t0 = Date.now(), ms = m.ms || 5000;
    barT = setInterval(() => { const p = Math.min(1, (Date.now() - t0) / ms); $('#barFill').style.width = '100%'; $('#barFill').style.transform = `scaleX(${p})`; if (p >= 1) clearInterval(barT); }, 50);
  }
  if (m.action === 'barp') {   // barra controlada pelo jogo (seguir o animal)
    clearInterval(barT);
    if (!m.show) { $('#bar').hidden = true; return; }
    $('#barLabel').textContent = m.label || ''; $('#barHint').textContent = m.hint || ''; $('#bar').hidden = false;
    $('#barFill').style.width = '100%'; $('#barFill').style.transform = `scaleX(${Math.max(0, Math.min(1, m.pct || 0))})`;
    $('#bar').classList.toggle('far', !!m.far);
  }
  if (m.action === 'acard') {
    if (!m.show) { $('#acard').hidden = true; return; }
    const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
    $('#acard').innerHTML = `<div class="ah"><b>${esc(m.title)}</b><small>${esc(m.pen || '')}</small></div>
      <div class="needs">${(m.needs || []).filter(Boolean).map(([l, ok]) => `<span class="nd ${ok ? 'ok' : 'no'}"><i></i>${esc(l)}</span>`).join('')}</div>
      <p class="st ${m.ready ? 'ready' : ''}">${esc(m.status || '')}</p>`;
    $('#acard').hidden = false;
  }
  if (m.action === 'card') {
    const d = m.data || {}, en = d.lang === 'en';
    const L = en ? ['Flowers nearby', 'Honey', 'Per hour'] : ['Flores por perto', 'Mel', 'Por hora'];
    $('#card').innerHTML = `<b>${d.title || ''}</b>
      <div class="stat"><span>${L[0]}</span><span>${d.flowers ?? 0}</span><span>${L[1]}</span><span>${(d.honey || 0).toFixed(1)} / ${d.max || 10}</span><span>${L[2]}</span><span>+${(d.rate || 0).toFixed(2)}</span></div>
      <div class="track"><i style="width:${Math.min(100, (d.honey || 0) / (d.max || 10) * 100)}%"></i></div>${d.tip ? `<p>${d.tip}</p>` : ''}`;
    $('#card').hidden = false; clearTimeout(cardT); cardT = setTimeout(() => { $('#card').hidden = true; }, 8000);
  }
});
