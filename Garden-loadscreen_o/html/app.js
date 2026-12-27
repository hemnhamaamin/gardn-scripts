/* ==========================================================================
   Garden Studios · Loadscreen 4 · linha do tempo
   Roda como tela de carregamento e também como prévia dentro do jogo (/loadscreen).
   ========================================================================== */
const C = window.GARDEN_LOADSCREEN || {};
const $ = (s) => document.querySelector(s);
const LANG = C.language === 'en' ? 'en' : 'pt';
const L = (v) => (v && typeof v === 'object' && !Array.isArray(v) ? (v[LANG] ?? v.pt ?? '') : (v ?? ''));
document.documentElement.lang = LANG === 'pt' ? 'pt-BR' : 'en';

// tela de carregamento de verdade x prévia aberta pelo comando
const IS_LOADSCREEN = !!window.nuiHandoverData;
const IS_UI_PAGE = !IS_LOADSCREEN && typeof window.GetParentResourceName === 'function';
const RES = IS_UI_PAGE ? window.GetParentResourceName() : 'Garden-Loadscreen';
if (IS_UI_PAGE) document.body.classList.add('preview-off');

const ICONS = {
  discord: '<svg viewBox="0 0 24 24"><path d="M19.6 5.3A17 17 0 0 0 15.4 4l-.5 1.1a15.6 15.6 0 0 0-5.8 0L8.6 4a17 17 0 0 0-4.2 1.3C1.7 9.3 1 13.2 1.3 17a17 17 0 0 0 5.2 2.6l1.1-1.8a11 11 0 0 1-1.7-.8l.4-.3a12.2 12.2 0 0 0 11.4 0l.4.3-1.7.8 1.1 1.8a17 17 0 0 0 5.2-2.6c.4-4.4-.7-8.3-3.1-11.7ZM8.5 14.7c-1 0-1.9-1-1.9-2.1s.8-2.1 1.9-2.1 1.9 1 1.9 2.1-.8 2.1-1.9 2.1Zm7 0c-1 0-1.9-1-1.9-2.1s.8-2.1 1.9-2.1 1.9 1 1.9 2.1-.8 2.1-1.9 2.1Z"/></svg>',
  site: '<svg viewBox="0 0 24 24"><path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm6.9 6h-3a15.7 15.7 0 0 0-1.4-3.6A8 8 0 0 1 18.9 8ZM12 4c.8 1.2 1.5 2.5 1.9 4h-3.8c.4-1.5 1.1-2.8 1.9-4ZM4.3 14a8.2 8.2 0 0 1 0-4h3.4a16.5 16.5 0 0 0 0 4Zm.8 2h3a15.7 15.7 0 0 0 1.4 3.6A8 8 0 0 1 5.1 16Zm3-8h-3a8 8 0 0 1 4.4-3.6A15.7 15.7 0 0 0 8.1 8ZM12 20c-.8-1.2-1.5-2.5-1.9-4h3.8c-.4 1.5-1.1 2.8-1.9 4Zm2.3-6H9.7a14.7 14.7 0 0 1 0-4h4.6a14.7 14.7 0 0 1 0 4Zm.2 5.6A15.7 15.7 0 0 0 15.9 16h3a8 8 0 0 1-4.4 3.6Zm1.8-5.6a16.5 16.5 0 0 0 0-4h3.4a8.2 8.2 0 0 1 0 4Z"/></svg>',
  store: '<svg viewBox="0 0 24 24"><path d="M4 4h16l-1 5a3 3 0 0 1-5.5 1A3 3 0 0 1 12 11a3 3 0 0 1-1.5-1A3 3 0 0 1 5 9Zm1 8.5a4.4 4.4 0 0 0 2.5.4 4.6 4.6 0 0 0 2-.8 4.5 4.5 0 0 0 5 0 4.6 4.6 0 0 0 4.5.4V20H5Zm5 2.5v5h4v-5Z"/></svg>',
};
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const openUrl = (url) => { if (!url) return; try { if (window.invokeNative) return window.invokeNative('openUrl', url); } catch (_) {} window.open(url, '_blank'); };

// ---------------- textos ----------------
const LG = C.logo || {};
$('#lcaps').textContent = LG.caps || 'Garden';
if (!document.querySelector('#lscript svg')) $('#lscript').textContent = LG.script || 'Studios';
$('#lsince').textContent = LG.since || 'since';
$('#year').textContent = C.year || '1888';
$('#tag').innerHTML = [].concat(L(C.tagline) || []).map(esc).join('<br>');
$('#about').textContent = L(C.about);
$('#links').innerHTML = (C.buttons || []).map((b, i) => `<a data-i="${i}" title="${esc(L(b))}">${ICONS[b.icon] || ICONS.site}</a>`).join('');
$('#links').addEventListener('click', (e) => { const a = e.target.closest('a'); if (a) openUrl((C.buttons[a.dataset.i] || {}).url); });

// tamanho de cada traço do nome (para a animação de escrever)
document.querySelectorAll('#lscript path').forEach((p) => { try { p.style.setProperty('--len', Math.ceil(p.getTotalLength())); } catch (_) {} });

// ---------------- fundo: vídeo + granulação ----------------
const video = $('#video');
const startVideo = () => {
  if (!(C.videoUrl || C.video) || video.dataset.on) return;
  video.dataset.on = 1;
  video.style.filter = 'grayscale(1)' + ((C.videoBlur || 0) > 0 ? ' blur(' + C.videoBlur + 'px)' : '') + ' brightness(' + (C.videoDim != null ? C.videoDim : .62) + ') contrast(1.08)';
  video.addEventListener('canplay', () => video.classList.add('on'), { once: true });
  video.src = C.videoUrl || C.video; video.play().catch(() => {});
  if (C.videoUrl && C.video) video.addEventListener('error', () => { if (!video.dataset.fb) { video.dataset.fb = 1; video.src = C.video; video.play().catch(() => {}); } });
};
(function grain() {
  const cv = $('#grain'), ctx = cv.getContext('2d'); cv.width = 640; cv.height = 360;
  const img = ctx.createImageData(cv.width, cv.height);
  let last = 0;
  (function loop(t) {
    if (t - last > 70) {
      last = t;
      for (let i = 0; i < img.data.length; i += 4) { const v = Math.random() * 255; img.data[i] = img.data[i + 1] = img.data[i + 2] = v; img.data[i + 3] = 255; }
      ctx.putImageData(img, 0, 0);
    }
    requestAnimationFrame(loop);
  })(0);
})();

// ---------------- música (sem botão de desligar) ----------------
const audio = $('#audio');
const M = C.music || {};
const MSRC = M.url || M.file;
// a cópia escondida do jogo (prévia /loadscreen) só carrega a música quando a prévia abre
const loadMusic = () => { if (MSRC && !audio.dataset.src) { audio.dataset.src = 1; audio.src = MSRC; } };
if (MSRC) {
  if (!IS_UI_PAGE) loadMusic();
  audio.loop = true; audio.volume = Math.max(0, Math.min(1, M.volume ?? 0.35));
  // se a da internet falhar, cai para o arquivo do script
  if (M.url && M.file) audio.addEventListener('error', () => { if (!audio.dataset.fb) { audio.dataset.fb = 1; audio.src = M.file; audio.play().catch(() => {}); } });
}
// volume escolhido pelo jogador (fica guardado neste computador)
const VKEY = 'garden_ls_vol';
const VICON = {
  on: '<svg viewBox="0 0 24 24"><path d="M3 9v6h4l5 5V4L7 9H3zm13.5 3A4.5 4.5 0 0 0 14 8v8a4.5 4.5 0 0 0 2.5-4zM14 3.2v2.1a7 7 0 0 1 0 13.4v2.1a9 9 0 0 0 0-17.6z"/></svg>',
  low: '<svg viewBox="0 0 24 24"><path d="M5 9v6h4l5 5V4L9 9H5zm13.5 3A4.5 4.5 0 0 0 16 8v8a4.5 4.5 0 0 0 2.5-4z"/></svg>',
  off: '<svg viewBox="0 0 24 24"><path d="M3 9v6h4l5 5V4L7 9H3zm18.4 3l2.1-2.1-1.4-1.4-2.1 2.1-2.1-2.1-1.4 1.4 2.1 2.1-2.1 2.1 1.4 1.4 2.1-2.1 2.1 2.1 1.4-1.4z"/></svg>',
};
let vol = Math.max(0, Math.min(1, M.volume ?? 0.35)), volBefore = vol;
try { const sv = localStorage.getItem(VKEY); if (sv !== null && !isNaN(+sv)) vol = Math.max(0, Math.min(1, +sv)); } catch (_) {}
const volr = $('#volr'), volb = $('#volb');
const setVol = (v, save = true) => {
  vol = Math.max(0, Math.min(1, v));
  audio.volume = vol;
  if (volr) { volr.value = Math.round(vol * 100); volr.style.setProperty('--v', Math.round(vol * 100) + '%'); }
  if (volb) volb.innerHTML = vol <= 0 ? VICON.off : vol < 0.5 ? VICON.low : VICON.on;
  if (save) { try { localStorage.setItem(VKEY, String(vol)); } catch (_) {} }
};
if (volr) volr.addEventListener('input', () => setVol(volr.value / 100));
if (volb) volb.addEventListener('click', () => { if (vol > 0) { volBefore = vol; setVol(0); } else setVol(volBefore > 0 ? volBefore : 0.35); });
if (!MSRC) { const vb = $('#vol'); if (vb) vb.style.display = 'none'; }
setVol(vol, false);
const playMusic = () => { if (MSRC && audio.paused) { loadMusic(); audio.play().catch(() => {}); } };
if (!IS_UI_PAGE) {
  // toca assim que a tela abre; se o jogo/navegador segurar, tenta de novo até conseguir (e no primeiro clique/tecla)
  playMusic();
  audio.addEventListener('canplay', playMusic);
  const retry = setInterval(() => { if (!audio.paused) clearInterval(retry); else playMusic(); }, 400);
  ['pointerdown', 'keydown', 'mousemove', 'wheel'].forEach((ev) => window.addEventListener(ev, playMusic, { passive: true }));
  // a música carrega primeiro; o vídeo de fundo (pesado) só começa depois, para a música não demorar
  let vidGo = false;
  const goVideo = () => { if (!vidGo) { vidGo = true; startVideo(); } };
  audio.addEventListener('playing', goVideo, { once: true });
  setTimeout(goVideo, 3000);
}
// a tela vai fechar: a música some devagar (o jogo avisa pelo SendLoadingScreenMessage)
function fadeOutMusic(ms = 1200) {
  const v0 = audio.volume, t0 = performance.now();
  (function step(t) {
    const k = Math.min((t - t0) / ms, 1);
    audio.volume = v0 * (1 - k);
    if (k < 1) requestAnimationFrame(step); else { audio.pause(); audio.volume = vol; }
  })(t0);
  // some a página inteira (inclusive o fundo preto) para não cobrir a seleção de personagem
  const de = document.documentElement;
  de.style.transition = `opacity ${ms}ms ease`;
  de.style.opacity = '0';
  setTimeout(() => { de.style.background = 'transparent'; document.body.style.background = 'transparent'; de.style.visibility = 'hidden'; try { video.pause(); } catch (_) {} }, ms + 50);
}

// ---------------- fotos puxadas pela linha ----------------
let photos = (C.photos || []).map((p) => ({ img: p.img, title: L(p.title), text: L(p.text) }));
const box = $('#photos'), ticks = document.querySelector('.ticks'), node = document.querySelector('.node');
let cards = [];
// número do arquivo sorteado (ex.: Arquivo nº 178, depois nº 096), sem repetir
const usedNums = new Set();
const randNum = () => { let n; do { n = 1 + Math.floor(Math.random() * 999); } while (usedNums.has(n) && usedNums.size < 900); usedNums.add(n); return String(n).padStart(3, '0'); };
const shuffleNum = (t) => String(t || '').replace(/((?:n[ºo°]\.?|no\.)\s*)\d+/i, (_, a) => a + randNum());
// selo sorteado colado numa ponta da foto (em cima ou embaixo), torto como se tivesse sido colado à mão
const STAMPS = (C.stamps || []).slice();
let lastStamp = '';
function placeStamp(el) {
  const st = el.querySelector('.stamp');
  if (!st) return;
  st.classList.remove('stick');
  if (!STAMPS.length) { st.style.display = 'none'; return; }
  let s; do { s = STAMPS[Math.floor(Math.random() * STAMPS.length)]; } while (STAMPS.length > 1 && s === lastStamp);
  lastStamp = s;
  st.src = s;
  const top = Math.random() < 0.5, left = Math.random() < 0.5;
  st.style.top = top ? '-4vh' : 'auto';
  st.style.bottom = top ? 'auto' : '-4.5vh';
  st.style.left = left ? '-3.5vh' : 'auto';
  st.style.right = left ? 'auto' : '-3.5vh';
  st.style.setProperty('--rot', (Math.random() * 24 - 12).toFixed(1) + 'deg');
  st.style.setProperty('--ox', left ? '100%' : '0%');   // descola/cola a partir do lado de dentro da foto
  st.style.setProperty('--oy', top ? '100%' : '0%');
}
function build() {
  usedNums.clear();
  let list = photos.map((p) => ({ ...p, title: shuffleNum(p.title) }));
  while (list.length && list.length < 3) list = list.concat(photos.map((p) => ({ ...p, title: shuffleNum(p.title) })));   // o carretel precisa de pelo menos 3
  box.innerHTML = '';
  cards = list.map((p) => {
    const el = document.createElement('div');
    el.className = 'card';
    el.innerHTML = `<div class="frame"><img src="${esc(p.img)}" alt=""></div><img class="stamp" alt=""><div class="cap">${p.title ? `<h3>${esc(p.title)}</h3>` : ''}<p>${esc(p.text)}</p></div>`;
    el._t = p.title;
    placeStamp(el);
    box.appendChild(el);
    return el;
  });
}
build();
// lista da galeria (fotos dos moradores escolhidas pelo dono); se não responder, fica com as fotos da config
if (C.photosUrl) {
  const ctl = new AbortController(); setTimeout(() => ctl.abort(), 5000);
  fetch(C.photosUrl, { signal: ctl.signal, cache: 'no-store' }).then((r) => r.json()).then((d) => {
    const items = (d && d.itens || []).filter((x) => x && x.url);
    if (!items.length) return;
    photos = items.map((x) => ({ img: x.url, title: L(x.title) || '', text: L(x.text) || '' }));
    // espera as imagens carregarem antes de trocar, para não aparecer quadro vazio
    Promise.all(photos.map((p) => new Promise((ok) => { const i = new Image(); i.onload = i.onerror = ok; i.src = p.img; }))).then(() => { pos = 0; build(); });
  }).catch(() => {});
}

// motor: "pos" anda 1 inteiro por foto; parado = rasteja bem devagar, depois é puxado até a próxima
const HOLD = Math.max(2500, C.photoHoldMs || 6500), PULL = 2600;
let pos = 0, phase = 'hold', t0 = performance.now(), from = 0;
const ease = (x) => (x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2);
function layout() {
  const vw = innerWidth / 100, vh = innerHeight / 100;
  const S = 50 * vw;                         // distância entre fotos na linha
  const stop = 36 * vw;                      // centro da foto parada
  const w = 44 * vh;
  const n = cards.length;
  cards.forEach((el, k) => {
    let d = k - pos;
    d = ((d % n) + n) % n; if (d > n - 1.5) d -= n;   // vizinha da esquerda continua saindo
    el.style.transform = `translate3d(${(stop - w / 2 + d * S).toFixed(1)}px,0,0)`;
    el.style.visibility = d < -1.2 || d > 1.6 ? 'hidden' : 'visible';
    // quando a foto volta pelo carretel, ganha outro número
    if (d > 1.3 && !el._fresh) { const h = el.querySelector('h3'); if (h) { usedNums.delete(parseInt((h.textContent.match(/\d+$/) || [])[0], 10)); h.textContent = shuffleNum(el._t); } placeStamp(el); el._fresh = true; }
    // o selo é colado quando a foto para
    if (Math.abs(d) < 0.03 && !el._stuck) { const st = el.querySelector('.stamp'); if (st) { void st.offsetWidth; st.classList.add('stick'); } el._stuck = true; }
    if (Math.abs(d) > 0.6) el._stuck = false;
    if (d < 0.5) el._fresh = false;
    const cap = el.lastElementChild;                    // legenda só da foto parada
    if (cap) cap.style.opacity = Math.max(0, 1 - Math.abs(d) * 3).toFixed(3);
  });
  const travel = pos * S;
  ticks.style.backgroundPosition = `${(-travel).toFixed(1)}px 0, ${(-travel).toFixed(1)}px .3vh`;
  const yr = $('#logo').getBoundingClientRect();
  node.style.left = `${(yr.left + yr.width / 2 - 0.8 * vh).toFixed(1)}px`;
}
function tick(now) {
  const dt = now - t0;
  if (phase === 'hold') {
    pos = from + Math.min(dt / HOLD, 1) * 0.04;           // quase parada, só respira
    if (dt >= HOLD) { phase = 'pull'; t0 = now; from = pos; }
  } else {
    const target = Math.round(from) + 1;
    pos = from + (target - from) * ease(Math.min(dt / PULL, 1));
    if (dt >= PULL) { pos = target; from = pos; phase = 'hold'; t0 = now; }
  }
  layout();
  requestAnimationFrame(tick);
}
requestAnimationFrame(tick);

// ---------------- progresso do carregamento ----------------
let target = 0, shown = 0;
const setTarget = (v) => { target = Math.max(target, Math.min(1, v)); };
const loadTxt = LANG === 'pt' ? "Carregando Saint Denis" : "Loading Saint Denis";
setInterval(() => {
  if (target < 0.92) target += 0.002;                    // anda sozinho devagar enquanto o jogo não avisa
  shown += (target - shown) * 0.06;
  // a faquinha puxa a linha: na frente dela não tem linha
  const tr = document.querySelector('#load .track'), kn = $('#knife');
  const kw = kn.offsetWidth || 0, tw = tr.offsetWidth || 1;
  const x = shown * (tw - kw);
  kn.style.left = x.toFixed(1) + 'px';
  $('#bar').style.width = ((x + kw * 0.3) / tw * 100).toFixed(2) + '%';   // a linha só existe atrás da faca
  $('#loadtxt').textContent = `${loadTxt} · ${Math.round(shown * 100)}%`;
}, 60);

// ---------------- mensagens do jogo ----------------
const H = {
  loadProgress(d) { setTarget(d.loadFraction || 0); },
  startDataFileEntries() { setTarget(0.1); },
  performMapLoadFunction() { setTarget(0.75); },
  startInitFunctionOrder() { setTarget(0.85); },
};
window.addEventListener('message', (e) => {
  const d = e.data || {};
  if (d.action === 'garden:fadeOut') { fadeOutMusic(d.ms || 1200); return; }
  if (d.action === 'garden:preview') {
    document.body.classList.toggle('preview-off', !d.show);
    document.body.classList.toggle('preview', !!d.show);
    if (d.show) { const de = document.documentElement; de.style.opacity = '1'; de.style.visibility = ''; de.style.background = ''; target = 0; shown = 0; startVideo(); try { video.currentTime = 0; video.play().catch(() => {}); } catch (_) {} playMusic(); }
    else { audio.pause(); try { video.pause(); } catch (_) {} }
    return;
  }
  const f = H[d.eventName]; if (f) f(d);
});
const closePreview = () => { if (IS_UI_PAGE) fetch(`https://${RES}/close`, { method: 'POST', body: '{}' }).catch(() => {}); };
window.addEventListener('keydown', (e) => { if (e.key === 'Escape' && document.body.classList.contains('preview')) closePreview(); });
$('#close').addEventListener('click', closePreview);


// ---------------- interferência de TV (de vez em quando) ----------------
(function glitch() {
  const bg = $('#bg'), v = $('#video');
  const [a, b] = C.glitchEvery || [5, 11];
  const next = () => setTimeout(() => {
    if (v && v.classList.contains('on')) {
      v.classList.remove('glitch'); void v.offsetWidth; v.classList.add('glitch'); bg.classList.add('noise');
      setTimeout(() => bg.classList.remove('noise'), 320);
    }
    next();
  }, (a + Math.random() * (b - a)) * 1000);
  next();
})();

// ---------------- mapa de curvas de nível ----------------
// Círculos girando no ponto da linha do tempo; um anel que cresce vai revelando o mapa
// (curvas de nível com a data 1888) e depois outro anel apaga. A cada volta, um mapa novo.
(function topo() {
  const T = C.topo || {};
  if (T.on === false) return;
  const cv = $('#topo'); if (!cv) return;
  const ctx = cv.getContext('2d');
  const off = document.createElement('canvas'), oc = off.getContext('2d');
  let W = 0, H = 0, dpr = 1;
  const size = () => {
    dpr = Math.min(window.devicePixelRatio || 1, 1.5);
    W = cv.width = Math.round(innerWidth * dpr); H = cv.height = Math.round(innerHeight * dpr);
    off.width = W; off.height = H;
  };
  // ruído suave (value noise com várias camadas)
  const makeNoise = (seed) => {
    const P = new Uint8Array(512); let s = seed >>> 0;
    const rnd = () => (s = (s * 1664525 + 1013904223) >>> 0) / 4294967296;
    const perm = [...Array(256).keys()].sort(() => rnd() - .5);
    for (let i = 0; i < 512; i++) P[i] = perm[i & 255];
    const val = (x, y) => P[(P[x & 255] + y) & 255] / 255;
    const sm = (t) => t * t * (3 - 2 * t);
    const n2 = (x, y) => {
      const xi = Math.floor(x), yi = Math.floor(y), xf = x - xi, yf = y - yi, u = sm(xf), w = sm(yf);
      const a = val(xi, yi), b = val(xi + 1, yi), c = val(xi, yi + 1), d = val(xi + 1, yi + 1);
      return a + (b - a) * u + (c - a) * w + (a - b - c + d) * u * w;
    };
    return (x, y) => n2(x, y) * .72 + n2(x * 2.1 + 7, y * 2.1 + 3) * .22 + n2(x * 4.3 + 1, y * 4.3 + 9) * .06;
  };
  // desenha o mapa inteiro no canvas escondido (marching squares)
  const build = (seed) => {
    const f = makeNoise(seed);
    const cell = Math.round(14 * dpr), cols = Math.ceil(W / cell) + 1, rows = Math.ceil(H / cell) + 1;
    const sc = 0.0027 / dpr, g = new Float32Array(cols * rows);
    for (let j = 0; j < rows; j++) for (let i = 0; i < cols; i++) g[j * cols + i] = f(i * cell * sc, j * cell * sc);
    oc.clearRect(0, 0, W, H);
    oc.strokeStyle = 'rgba(236,232,222,1)'; oc.lineCap = 'round'; oc.lineJoin = 'round';
    const levels = 12, labels = [];
    for (let L = 1; L < levels; L++) {
      const lv = L / levels, major = L % 4 === 0;
      oc.lineWidth = (major ? 1.6 : 1) * dpr; oc.globalAlpha = major ? .95 : .6;
      oc.beginPath();
      for (let j = 0; j < rows - 1; j++) for (let i = 0; i < cols - 1; i++) {
        const a = g[j * cols + i], b = g[j * cols + i + 1], c = g[(j + 1) * cols + i + 1], d = g[(j + 1) * cols + i];
        const k = (a > lv ? 8 : 0) | (b > lv ? 4 : 0) | (c > lv ? 2 : 0) | (d > lv ? 1 : 0);
        if (k === 0 || k === 15) continue;
        const x = i * cell, y = j * cell, t = (p, q) => (lv - p) / (q - p);
        const top = [x + cell * t(a, b), y], right = [x + cell, y + cell * t(b, c)], bot = [x + cell * t(d, c), y + cell], left = [x, y + cell * t(a, d)];
        const segs = { 1: [left, bot], 2: [bot, right], 3: [left, right], 4: [top, right], 5: [left, top, bot, right], 6: [top, bot], 7: [left, top],
          8: [left, top], 9: [top, bot], 10: [left, bot, top, right], 11: [top, right], 12: [left, right], 13: [bot, right], 14: [left, bot] }[k];
        for (let s2 = 0; s2 < segs.length; s2 += 2) { oc.moveTo(segs[s2][0], segs[s2][1]); oc.lineTo(segs[s2 + 1][0], segs[s2 + 1][1]); }
        if (major && labels.length < 22 && ((i * 7 + j * 13 + L) % 97 === 0)) labels.push({ x: (top[0] + bot[0]) / 2, y: (left[1] + right[1]) / 2, ang: Math.atan2(right[1] - left[1], right[0] - left[0]) });
      }
      oc.stroke();
    }
    // a data 1888 nas curvas grossas, como as cotas de um mapa
    oc.globalAlpha = 1; oc.font = `${Math.round(13 * dpr)}px Outfit, sans-serif`; oc.textAlign = 'center'; oc.textBaseline = 'middle';
    for (const l of labels) {
      oc.save(); oc.translate(l.x, l.y); oc.rotate(Math.abs(l.ang) > Math.PI / 2 ? l.ang + Math.PI : l.ang);
      oc.globalCompositeOperation = 'destination-out'; oc.fillRect(-20 * dpr, -8 * dpr, 40 * dpr, 16 * dpr);
      oc.globalCompositeOperation = 'source-over'; oc.fillStyle = 'rgba(236,232,222,.95)'; oc.fillText(T.label || '1888', 0, 0);
      oc.restore();
    }
    // marquinhas de cruz, igual mapa topográfico
    oc.globalAlpha = .7; oc.lineWidth = 1 * dpr;
    for (let n = 0; n < 6; n++) { const x = (0.1 + 0.8 * ((seed * (n + 3)) % 97) / 97) * W, y = (0.1 + 0.8 * ((seed * (n + 7)) % 89) / 89) * H;
      oc.beginPath(); oc.moveTo(x - 9 * dpr, y); oc.lineTo(x + 9 * dpr, y); oc.moveTo(x, y - 9 * dpr); oc.lineTo(x, y + 9 * dpr); oc.stroke(); }
    oc.globalAlpha = 1;
  };
  const center = () => {
    const n = document.querySelector('.node');
    if (n) { const r = n.getBoundingClientRect(); if (r.width) return [(r.left + r.width / 2) * dpr, (r.top + r.height / 2) * dpr]; }
    return [W * .7, H * .5];
  };
  const DRAW = (T.draw || 16) * 1000, HOLD = (T.hold || 5) * 1000, ERASE = (T.erase || 11) * 1000, CYCLE = DRAW + HOLD + ERASE;
  let seed = 1888 + Math.floor(Math.random() * 9000), cyc = -1, t0 = performance.now();
  size(); build(seed);
  addEventListener('resize', () => { size(); build(seed); });
  const ease = (x) => (x < .5 ? 2 * x * x : 1 - Math.pow(-2 * x + 2, 2) / 2);
  (function loop(now) {
    const el = now - t0, c = Math.floor(el / CYCLE), ph = el % CYCLE;
    if (c !== cyc) { if (cyc >= 0) { seed += 7919; build(seed); } cyc = c; }
    const [cx, cy] = center(), maxR = Math.hypot(Math.max(cx, W - cx), Math.max(cy, H - cy));
    const rIn = ph < DRAW + HOLD ? 0 : ease((ph - DRAW - HOLD) / ERASE) * maxR;
    const rOut = ph < DRAW ? ease(ph / DRAW) * maxR : maxR;
    ctx.clearRect(0, 0, W, H);
    // mapa: só o anel entre o que já apagou e o que já desenhou
    if (rOut > rIn + 1) {
      ctx.save(); ctx.globalAlpha = T.opacity ?? .32;
      ctx.beginPath(); ctx.arc(cx, cy, rOut, 0, Math.PI * 2); if (rIn > 0) ctx.arc(cx, cy, rIn, 0, Math.PI * 2, true); ctx.clip('evenodd');
      ctx.drawImage(off, 0, 0); ctx.restore();
    }
    // círculos girando no ponto da linha
    const rot = now / 1000;
    ctx.save(); ctx.translate(cx, cy); ctx.strokeStyle = 'rgba(236,232,222,.55)';
    [[38, .42, [2, 6]], [64, -.26, [18, 9]], [96, .16, [1, 9]], [136, -.1, [46, 16, 5, 16]], [182, .06, [120, 40]]].forEach(([r, sp, dash], i) => {
      ctx.save(); ctx.rotate(rot * sp * Math.PI); ctx.setLineDash(dash.map((d) => d * dpr)); ctx.lineWidth = (i === 1 || i === 3 ? 1.6 : 1.1) * dpr;
      ctx.globalAlpha = .85 - i * .13; ctx.shadowColor = 'rgba(236,232,222,.6)'; ctx.shadowBlur = 8 * dpr;
      ctx.beginPath(); ctx.arc(0, 0, r * dpr, 0, Math.PI * 2); ctx.stroke(); ctx.restore();
    });
    // marcas de bússola no anel do meio, girando
    ctx.save(); ctx.rotate(-rot * .12 * Math.PI); ctx.setLineDash([]); ctx.lineWidth = 1 * dpr; ctx.globalAlpha = .6;
    for (let k = 0; k < 48; k++) { const a = k / 48 * Math.PI * 2, r1 = 112 * dpr, r2 = (k % 4 === 0 ? 124 : 117) * dpr;
      ctx.beginPath(); ctx.moveTo(Math.cos(a) * r1, Math.sin(a) * r1); ctx.lineTo(Math.cos(a) * r2, Math.sin(a) * r2); ctx.stroke(); }
    ctx.restore();
    // anel de frente, que vai abrindo o mapa (e o que apaga)
    ctx.setLineDash([]);
    [[rOut, ph < DRAW], [rIn, rIn > 0 && ph < CYCLE - 400]].forEach(([r, on]) => {
      if (!on || r < 4) return;
      ctx.globalAlpha = .28; ctx.lineWidth = 1.2 * dpr; ctx.beginPath(); ctx.arc(0, 0, r, 0, Math.PI * 2); ctx.stroke();
      ctx.save(); ctx.rotate(rot * .6); ctx.globalAlpha = .55; ctx.lineWidth = 2 * dpr; ctx.beginPath(); ctx.arc(0, 0, r, 0, Math.PI * .35); ctx.stroke(); ctx.restore();
    });
    ctx.restore();
    requestAnimationFrame(loop);
  })(performance.now());
})();
