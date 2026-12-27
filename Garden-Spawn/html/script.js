/* ==========================================================================
   Garden Studios · Spawn (NUI)
   ========================================================================== */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Spawn';
const $ = (s) => document.querySelector(s);

const I18N = {
  pt: { title: 'Destino', subtitle: "Escolha a cidade onde a sua história começa. Clique num ponto para ver de cima.", k_nav: 'navegar', k_go: 'começar aqui', map: 'Mapa', go: 'Começar aqui', going: 'Chegando...', cities: 'pontos',
        tips: ['Segure ALT para interagir com pessoas e objetos', 'Aperte I para abrir a bolsa', 'Use /armas para guardar as armas', 'Aperte H para chamar o seu cavalo'] },
  en: { title: 'Destination', subtitle: "Choose the town where your story begins. Click a spot to see it from above.", k_nav: 'navigate', k_go: 'start here', map: 'Map', go: 'Start here', going: 'Arriving...', cities: 'spots',
        tips: ['Hold ALT to interact with people and objects', 'Press I to open your bag', 'Use /weapons to holster your weapons', 'Press H to call your horse'] },
};

const S = { lang: 'pt', locs: [], idx: 0, busy: false };
const t = (k) => (I18N[S.lang] || I18N.pt)[k];
const tr = (v) => (v && typeof v === 'object' && !Array.isArray(v)) ? (v[S.lang] || v.pt || v.en || '') : (v || '');

function post(name, data = {}) {
  return fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(data) }).catch(() => {});
}

function applyLang() {
  document.documentElement.lang = S.lang;
  document.querySelectorAll('[data-t]').forEach((el) => { el.textContent = t(el.dataset.t); });
  $('#b-lang').textContent = S.lang.toUpperCase();
  const tips = t('tips');
  $('#tip').textContent = tips[Math.floor(Math.random() * tips.length)];
  renderList();
  renderMap();
  renderCard(false);
}

function renderList() {
  const box = $('#cities'); box.innerHTML = '';
  S.locs.forEach((l, i) => {
    const b = document.createElement('button');
    b.className = 'city' + (i === S.idx ? ' on' : '');
    b.style.animationDelay = `${Math.min(i, 10) * 35}ms`;
    b.innerHTML = '<span class="ico"></span><span class="meta"><b></b><small></small></span><span class="num"></span>';
    b.querySelector('.ico').textContent = (l.label || '?').charAt(0);
    b.querySelector('b').textContent = l.label;
    b.querySelector('small').textContent = tr(l.region);
    b.querySelector('.num').textContent = String(i + 1).padStart(2, '0');
    b.onclick = () => select(i);
    b.ondblclick = () => { select(i); go(); };
    box.append(b);
  });
}

/* pontinhos no mapa a partir das coordenadas do jogo */
function renderMap() {
  const mm = $('#mm'); mm.innerHTML = '';
  if (!S.locs.length) return;
  const xs = S.locs.map((l) => l.x), ys = S.locs.map((l) => l.y);
  const minX = Math.min(...xs), maxX = Math.max(...xs), minY = Math.min(...ys), maxY = Math.max(...ys);
  const pad = 0.09;
  S.locs.forEach((l, i) => {
    const px = pad + (1 - 2 * pad) * ((l.x - minX) / ((maxX - minX) || 1));
    const py = pad + (1 - 2 * pad) * (1 - (l.y - minY) / ((maxY - minY) || 1));
    const d = document.createElement('button');
    d.className = 'dot' + (i === S.idx ? ' on' : '') + (px > 0.6 ? ' left' : '');
    d.style.left = `${px * 100}%`; d.style.top = `${py * 100}%`;
    d.innerHTML = '<i></i><span></span>';
    d.querySelector('span').textContent = l.label;
    d.onclick = () => select(i);
    mm.append(d);
  });
  $('#mm-count').textContent = `${S.locs.length} ${t('cities')}`;
}

function renderCard(anim = true) {
  const l = S.locs[S.idx];
  if (!l) return;
  const card = $('#card');
  if (anim) { card.classList.remove('swap'); void card.offsetWidth; card.classList.add('swap'); }
  $('#c-region').textContent = tr(l.region);
  $('#c-name').textContent = l.label;
  $('#c-desc').textContent = tr(l.desc);
  const tags = $('#c-tags'); tags.innerHTML = '';
  const list = (l.tags && (l.tags[S.lang] || l.tags.pt)) || [];
  list.forEach((x) => { const s = document.createElement('span'); s.textContent = x; tags.append(s); });
}

function select(i) {
  if (S.busy || i === S.idx || !S.locs[i]) return;
  S.idx = i;
  document.querySelectorAll('.city').forEach((el, n) => el.classList.toggle('on', n === i));
  document.querySelectorAll('.dot').forEach((el, n) => el.classList.toggle('on', n === i));
  const on = document.querySelectorAll('.city')[i];
  if (on) on.scrollIntoView({ block: 'nearest', behavior: 'smooth' });
  renderCard(true);
  post('preview', { id: S.locs[i].id });
}

function go() {
  if (S.busy || !S.locs[S.idx]) return;
  S.busy = true;
  $('#b-go span').textContent = t('going');
  post('spawnSelected', { locationId: S.locs[S.idx].id, locationLabel: S.locs[S.idx].label });
}

function open(d) {
  S.locs = Array.isArray(d.locations) ? d.locations : [];
  S.idx = 0; S.busy = false;
  try { const l = localStorage.getItem('gspawn_lang'); S.lang = (l && I18N[l]) ? l : (d.lang || 'pt'); } catch { S.lang = d.lang || 'pt'; }
  $('#app').classList.remove('hidden');
  applyLang();
}

window.addEventListener('message', (e) => {
  const d = e.data || {};
  if (d.type === 'OPEN_SPAWN_MENU') open(d);
  else if (d.type === 'CLOSE_MENU') $('#app').classList.add('hidden');
});

document.addEventListener('keydown', (e) => {
  if ($('#app').classList.contains('hidden')) return;
  const n = S.locs.length;
  if (!n) return;
  if (['ArrowDown', 'ArrowRight', 's', 'd'].includes(e.key)) select((S.idx + 1) % n);
  else if (['ArrowUp', 'ArrowLeft', 'w', 'a'].includes(e.key)) select((S.idx - 1 + n) % n);
  else if (e.key === 'Enter') go();
});

$('#b-go').onclick = go;
$('#b-lang').onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; try { localStorage.setItem('gspawn_lang', S.lang); } catch { /* ignore */ } applyLang(); };
