const box = document.getElementById('box');
const inp = document.getElementById('inp');
const sug = document.getElementById('sug');
const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'Garden-Comando';
let TEXT = { placeholder: 'Digite um comando', hint: 'Só comandos. Comece com /' };
let MAX = 6, HMAX = 20, list = [], shown = [], sel = -1, hist = [], hpos = -1;

const post = (n, d = {}) => fetch(`https://${RES}/${n}`, { method: 'POST', body: JSON.stringify(d) }).catch(() => {});

function render() {
  const q = inp.value.trim().split(' ')[0].replace(/^\//, '').toLowerCase();
  sug.innerHTML = '';
  shown = [];
  if (q && !inp.value.includes(' ')) {
    shown = list.filter((c) => c.name.slice(1).toLowerCase().startsWith(q)).sort((a, b) => a.name.localeCompare(b.name)).slice(0, MAX);
  }
  if (sel >= shown.length) sel = shown.length - 1;
  shown.forEach((c, i) => {
    const d = document.createElement('div');
    d.className = 's' + (i === sel ? ' on' : '');
    const b = document.createElement('b'); b.textContent = c.name;
    d.appendChild(b);
    if (c.help) { const s = document.createElement('span'); s.textContent = c.help; d.appendChild(s); }
    sug.appendChild(d);
  });
}

function close(send) {
  const v = inp.value;
  box.hidden = true;
  if (send && v.trim()) {
    hist.unshift(v.trim()); hist = hist.slice(0, HMAX);
    post('submit', { message: v.trim() });
  } else post('close');
  inp.value = ''; sel = -1; hpos = -1; render();
}

window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.type === 'config') { TEXT = m.text || TEXT; MAX = m.max || MAX; HMAX = m.history || HMAX; inp.placeholder = TEXT.placeholder; }
  if (m.type === 'suggestions') { list = m.list || []; render(); }
  if (m.type === 'close') { box.hidden = true; inp.value = ''; sel = -1; hpos = -1; render(); }
  if (m.type === 'open') { box.hidden = false; inp.value = ''; sel = -1; hpos = -1; render(); setTimeout(() => inp.focus(), 10); }
});

inp.addEventListener('input', () => { sel = -1; render(); });
inp.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') { e.preventDefault(); close(false); }
  else if ((e.key === 't' || e.key === 'T') && inp.value === '') { e.preventDefault(); close(false); }
  else if (e.key === 'Enter') {
    e.preventDefault();
    if (sel >= 0 && shown[sel]) { inp.value = shown[sel].name + ' '; sel = -1; render(); return; }
    close(true);
  }
  else if (e.key === 'Tab') {
    e.preventDefault();
    if (shown.length) { const c = shown[Math.max(sel, 0)]; inp.value = c.name + ' '; sel = -1; render(); }
  }
  else if (e.key === 'ArrowDown') {
    e.preventDefault();
    if (shown.length) { sel = (sel + 1) % shown.length; render(); }
    else if (hpos > 0) { hpos--; inp.value = hist[hpos]; }
    else if (hpos === 0) { hpos = -1; inp.value = ''; }
  }
  else if (e.key === 'ArrowUp') {
    e.preventDefault();
    if (shown.length && sel > 0) { sel--; render(); }
    else if (shown.length && sel === 0) { sel = -1; render(); }
    else if (hist.length && hpos < hist.length - 1) { hpos++; inp.value = hist[hpos]; render(); }
  }
});

window.addEventListener('load', () => post('loaded'));

// o cursor nunca sai da caixinha: clicou fora ou perdeu o foco, volta pra digitar
inp.addEventListener('blur', () => { if (!box.hidden) setTimeout(() => inp.focus(), 0); });
document.addEventListener('mousedown', (e) => { if (!box.hidden) { e.preventDefault(); inp.focus(); } });
