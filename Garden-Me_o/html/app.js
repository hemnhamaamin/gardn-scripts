// Garden-Me · NUI
const layer = document.getElementById('layer');
const L = { pt: 'Pensamentos...', en: 'Thoughts...' };
let lang = 'pt', duration = 9000;
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const nodes = new Map(); // chave do grupo (pos arredondada por pessoa) -> elemento

window.addEventListener('message', e => {
  const d = e.data || {};
  if (d.action === 'config') { lang = d.lang || 'pt'; duration = d.duration || duration; return; }
  if (d.action !== 'frame') return;
  // agrupa balões da mesma pessoa (mesma posição na tela)
  const groups = {};
  for (const b of d.list || []) {
    const k = Math.round(b.x * 200) + ':' + Math.round(b.y * 200);
    (groups[k] = groups[k] || { x: b.x, y: b.y, dist: b.d, items: [] }).items.push(b);
  }
  const seen = new Set();
  for (const [k, g] of Object.entries(groups)) {
    g.items.sort((a, z) => a.start - z.start);
    const key = g.items.map(i => i.id).join('-');
    seen.add(key);
    let el = nodes.get(key);
    if (!el) {
      el = document.createElement('div');
      el.className = 'me';
      el.innerHTML = `<div class="stack">${g.items.map(i => `<div class="bub"><b>${L[lang] || L.pt}</b><i>${esc(i.msg)}</i></div>`).join('')}</div><div class="tail"></div>`;
      layer.appendChild(el);
      nodes.set(key, el);
    }
    const scale = Math.max(0.65, Math.min(1.05, 1.15 - g.dist / 30));
    const lastLeft = Math.min(...g.items.map(i => i.left));
    el.style.left = (g.x * 100) + '%';
    el.style.top = (g.y * 100) + '%';
    el.style.transform = `translate(-50%,-100%) scale(${scale.toFixed(3)})`;
    el.style.opacity = lastLeft < 600 ? (lastLeft / 600).toFixed(2) : '1';
  }
  for (const [key, el] of nodes) if (!seen.has(key)) { el.remove(); nodes.delete(key); }
});
