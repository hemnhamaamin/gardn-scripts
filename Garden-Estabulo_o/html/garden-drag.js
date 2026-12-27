/* Garden · arrastar painéis (padrão de todos os scripts Garden)
   Uso: inclua <script src="garden-drag.js"></script> e marque a "alça" com data-drag
   (ou deixe o script achar sozinho: .head, header, .title, .brand dentro de um painel).
   O painel inteiro é o ancestral com [data-drag-panel] ou o 1º ancestral position fixed/absolute.
   ESTÁBULO (23/11/2026): a posição NÃO fica salva. Toda vez que uma tela abre (ou troca de tela) ela volta
   ao lugar padrão; a pessoa pode arrastar à vontade enquanto a tela estiver aberta. Duplo clique na alça também volta.
   TAMANHO: puxe o cantinho de baixo à direita (ou Ctrl + roda do mouse em cima do painel) para
   aumentar/diminuir (75% a 160%). Fica salvo por painel; o duplo clique na alça volta ao normal. */
(() => {
  const AUTO = '[data-drag], .panel > .head, .panel > header, .head, header.head, .brandrow, .topbar .brand';
  const KEY = 'garden-drag:' + location.pathname + ':';
  const skip = (t) => t.closest('button, input, select, textarea, a, [contenteditable], .no-drag');
  const panelOf = (h) => h.closest('[data-drag-panel]') || (() => {
    let el = h.parentElement;
    while (el && el !== document.body) { const p = getComputedStyle(el).position; if (p === 'fixed' || p === 'absolute') return el; el = el.parentElement; }
    return null;
  })();
  const idOf = (p) => p.id || p.dataset.dragPanel || p.className.toString().split(' ')[0] || 'p';
  // usa margin (funciona em qualquer versão do navegador do jogo e não briga com transform);
  // em painéis presos nos dois lados (top+bottom / left+right) ou só pela direita/baixo, a margin
  // encolhe ou não move — aí desloca as âncoras (left/right/top/bottom) mantendo o tamanho.
  const modeOf = (p) => {
    if (p.dataset.dragMode) return p.dataset.dragMode;
    const c = getComputedStyle(p), r0 = p.getBoundingClientRect(), ml = p.style.marginLeft, mt = p.style.marginTop;
    if (!r0.width && !r0.height) { p.dataset.dragAnch = '0,0,0,0'; return 'mm'; } // escondido: decide depois
    if (c.position === 'static' || c.position === 'relative') { // painel no fluxo (ex.: centralizado por grid/flex): desloca com position relative
      if (c.position === 'static') p.style.position = 'relative';
      p.dataset.dragAnch = [parseFloat(c.left) || 0, 0, parseFloat(c.top) || 0, 0].join(',');
      return (p.dataset.dragMode = 'rr');
    }
    p.style.marginLeft = ((parseFloat(c.marginLeft) || 0) + 4) + 'px'; p.style.marginTop = ((parseFloat(c.marginTop) || 0) + 4) + 'px';
    const r1 = p.getBoundingClientRect(); p.style.marginLeft = ml; p.style.marginTop = mt;
    const ok = (d, s) => Math.abs(d - 4) < 1 && Math.abs(s) < 1;
    const c2 = getComputedStyle(p);
    p.dataset.dragAnch = [c2.left, c2.right, c2.top, c2.bottom].map((v) => parseFloat(v) || 0).join(',');
    return (p.dataset.dragMode = (ok(r1.left - r0.left, r1.width - r0.width) ? 'm' : 'a') + (ok(r1.top - r0.top, r1.height - r0.height) ? 'm' : 'a'));
  };
  const base = (p) => { if (!p.dataset.dragBase) { const c = getComputedStyle(p); p.dataset.dragBase = (parseFloat(c.marginLeft) || 0) + ',' + (parseFloat(c.marginTop) || 0); } return p.dataset.dragBase.split(',').map(Number); };
  const getOff = (p) => [parseFloat(p.dataset.dx) || 0, parseFloat(p.dataset.dy) || 0];
  const setOff = (p, x, y) => {
    const m = modeOf(p), b = base(p), a = p.dataset.dragAnch.split(',').map(Number);
    p.dataset.dx = x; p.dataset.dy = y;
    if (m === 'rr') { p.style.left = (a[0] + x) + 'px'; p.style.top = (a[2] + y) + 'px'; return; }
    if (m[0] === 'm') p.style.marginLeft = (b[0] + x) + 'px'; else { p.style.left = (a[0] + x) + 'px'; p.style.right = (a[1] - x) + 'px'; }
    if (m[1] === 'm') p.style.marginTop = (b[1] + y) + 'px'; else { p.style.top = (a[2] + y) + 'px'; p.style.bottom = (a[3] - y) + 'px'; }
  };
  // ---------------------------------------------------------------- tamanho (escala)
  const ZKEY = 'garden-zoom:' + location.pathname + ':';
  const ZMIN = 0.75, ZMAX = 1.6;
  const getZ = (p) => parseFloat(p.dataset.uz) || 1;
  const setZ = (p, z, save) => {
    z = Math.round(Math.min(ZMAX, Math.max(ZMIN, z)) * 100) / 100;
    if (p.dataset.uzTf === undefined) { const t = getComputedStyle(p).transform; p.dataset.uzTf = t && t !== 'none' ? t : ''; }
    p.dataset.uz = z;
    if (Math.abs(z - 1) < 0.001) { p.style.transform = ''; p.style.transformOrigin = ''; }
    else { p.style.transformOrigin = 'center center'; p.style.transform = (p.dataset.uzTf ? p.dataset.uzTf + ' ' : '') + 'scale(' + z + ')'; }
    if (save) try { if (Math.abs(z - 1) < 0.001) localStorage.removeItem(ZKEY + idOf(p)); else localStorage.setItem(ZKEY + idOf(p), String(z)); } catch (e) {}
  };
  const grip = (p) => {
    if (p.dataset.noZoom !== undefined) return;
    for (const c of p.children) if (c.classList && c.classList.contains('garden-grip')) return;
    const r = p.getBoundingClientRect();
    if (r.width > innerWidth * 0.9 && r.height > innerHeight * 0.9) return; // tela inteira: só Ctrl + roda
    if (getComputedStyle(p).position === 'static') p.style.position = 'relative';
    const g = document.createElement('div'); g.className = 'garden-grip no-drag'; g.title = '↔'; p.appendChild(g);
  };
  function apply(p) {
    if (p.dataset.dragApplied) { grip(p); return; }
    const r = p.getBoundingClientRect(); if (!r.width && !r.height) return; // ainda escondido
    p.dataset.dragApplied = 1;
    try { localStorage.removeItem(KEY + idOf(p)); } catch (e) {}   // posição não fica salva: abre sempre no lugar padrão
    try { const z = parseFloat(localStorage.getItem(ZKEY + idOf(p))); if (z) setZ(p, z); } catch (e) {}
    grip(p);
  }
  // volta ao lugar padrão: tira tudo que o arrasto deixou no painel e esquece as medidas antigas
  // (o mesmo painel serve para várias telas: sem isso, a tela seguinte abria onde a anterior foi largada)
  const resetPanel = (p) => {
    ['marginLeft', 'marginTop', 'left', 'right', 'top', 'bottom', 'transform', 'transformOrigin'].forEach((k) => { p.style[k] = ''; });
    ['dx', 'dy', 'dragMode', 'dragAnch', 'dragBase', 'dragApplied', 'uz', 'uzTf'].forEach((k) => { delete p.dataset[k]; });
  };
  new MutationObserver((ms) => {
    if (document.body.classList.contains('garden-dragging')) return;
    const done = new Set();
    ms.forEach((m) => {
      const p = m.target;
      if (!p.dataset || !p.dataset.dragApplied || done.has(p)) return;
      const abriu = m.attributeName === 'hidden' && m.oldValue !== null && !p.hidden;          // estava escondida e apareceu
      const trocou = m.attributeName === 'class' && (m.oldValue || '') !== p.className;          // mudou de tela
      if (abriu || trocou) { done.add(p); resetPanel(p); }
    });
  }).observe(document.documentElement, { subtree: true, attributes: true, attributeOldValue: true, attributeFilter: ['hidden', 'class'] });
  // o painel troca o innerHTML a cada render: põe o cantinho de volta
  let gripT = 0;
  const scan = () => {
    gripT = 0;
    try {
      const seen = new Set();
      document.querySelectorAll(AUTO + ', [data-drag-panel]').forEach((h) => {
        const p = h.matches('[data-drag-panel]') ? h : panelOf(h);
        if (p && p !== document.body && !seen.has(p)) { seen.add(p); apply(p); }
      });
    } catch (e) {}
  };
  new MutationObserver(() => { if (!gripT) gripT = setTimeout(scan, 120); })
    .observe(document.documentElement, { childList: true, subtree: true, attributes: true, attributeFilter: ['hidden'] });
  document.addEventListener('mousedown', (e) => {
    const g = e.target.closest('.garden-grip'); if (!g || e.button !== 0) return;
    const p = g.parentElement, z0 = getZ(p), r = p.getBoundingClientRect(), sx = e.clientX, sy = e.clientY;
    const size = (r.width + r.height) / z0;
    document.body.classList.add('garden-dragging');
    const mv = (ev) => setZ(p, z0 + ((ev.clientX - sx) + (ev.clientY - sy)) / size * 1.2);
    const up = () => { document.removeEventListener('mousemove', mv); document.removeEventListener('mouseup', up); document.body.classList.remove('garden-dragging'); setZ(p, getZ(p), true); };
    document.addEventListener('mousemove', mv); document.addEventListener('mouseup', up);
    e.preventDefault(); e.stopPropagation();
  }, true);
  document.addEventListener('wheel', (e) => {
    if (!e.ctrlKey) return;
    let p = null;
    for (let el = e.target; el && el !== document.body; el = el.parentElement) if (el.dataset && el.dataset.dragApplied) { p = el; break; }
    if (!p) return;
    e.preventDefault();
    setZ(p, getZ(p) + (e.deltaY < 0 ? 0.05 : -0.05), true);
  }, { passive: false });
  document.addEventListener('mousedown', (e) => {
    if (e.button !== 0) return;
    const h = e.target.closest(AUTO + ', [data-drag-panel] [data-drag]');
    if (!h || skip(e.target)) return;
    const p = panelOf(h);
    if (!p) return;
    apply(p);
    const cur = getOff(p);
    const sx = e.clientX - cur[0], sy = e.clientY - cur[1];
    document.body.classList.add('garden-dragging');
    const mv = (ev) => {
      let x = ev.clientX - sx, y = ev.clientY - sy;
      setOff(p, x, y);
      const r2 = p.getBoundingClientRect();
      if (r2.left < -r2.width + 80) x += (-r2.width + 80 - r2.left);
      if (r2.top < 0) y -= r2.top;
      if (r2.left > innerWidth - 80) x -= (r2.left - innerWidth + 80);
      if (r2.top > innerHeight - 40) y -= (r2.top - innerHeight + 40);
      setOff(p, x, y);
    };
    const up = () => {
      document.removeEventListener('mousemove', mv); document.removeEventListener('mouseup', up);
      document.body.classList.remove('garden-dragging');
    };
    document.addEventListener('mousemove', mv); document.addEventListener('mouseup', up);
    e.preventDefault();
  });
  document.addEventListener('dblclick', (e) => {
    const h = e.target.closest(AUTO); if (!h || skip(e.target)) return;
    const p = panelOf(h); if (!p) return;
    setOff(p, 0, 0); try { localStorage.removeItem(KEY + idOf(p)); } catch (err) {}
    setZ(p, 1, true);
  });
  new MutationObserver((ms) => ms.forEach((m) => m.addedNodes.forEach((n) => {
    if (n.nodeType !== 1) return;
    [n, ...n.querySelectorAll('*')].forEach((el) => { const s = getComputedStyle(el).position; if ((s === 'fixed' || s === 'absolute') && el.querySelector && el.querySelector(AUTO)) apply(el); });
  }))).observe(document.documentElement, { childList: true, subtree: true });
  const st = document.createElement('style');
  st.textContent = `${AUTO}{cursor:grab}.garden-dragging,.garden-dragging *{cursor:grabbing!important;user-select:none!important}
.garden-grip{position:absolute;right:3px;bottom:3px;width:14px;height:14px;cursor:nwse-resize;z-index:50;opacity:.35;transition:opacity .15s;
background:linear-gradient(135deg,transparent 0 45%,currentColor 45% 52%,transparent 52% 64%,currentColor 64% 71%,transparent 71% 83%,currentColor 83% 90%,transparent 90%);color:#d6d6d1}
.garden-grip:hover{opacity:.9}.garden-dragging .garden-grip{opacity:.9}`;
  document.head.appendChild(st);
})();
