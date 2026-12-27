/* Garden · arrastar painéis (padrão de todos os scripts Garden)
   Uso: inclua <script src="garden-drag.js"></script> e marque a "alça" com data-drag
   (ou deixe o script achar sozinho: .head, header, .title, .brand dentro de um painel).
   O painel inteiro é o ancestral com [data-drag-panel] ou o 1º ancestral position fixed/absolute.
   A posição fica salva por painel (localStorage) e volta ao centro com duplo clique na alça. */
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
  function apply(p) {
    if (p.dataset.dragApplied) return;
    const r = p.getBoundingClientRect(); if (!r.width && !r.height) return; // ainda escondido
    p.dataset.dragApplied = 1;
    try { const s = JSON.parse(localStorage.getItem(KEY + idOf(p)) || 'null'); if (s) setOff(p, s.x, s.y); } catch (e) {}
  }
  document.addEventListener('mousedown', (e) => {
    if (e.button !== 0) return;
    const h = e.target.closest(AUTO);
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
      const v = getOff(p);
      try { localStorage.setItem(KEY + idOf(p), JSON.stringify({ x: v[0], y: v[1] })); } catch (e) {}
    };
    document.addEventListener('mousemove', mv); document.addEventListener('mouseup', up);
    e.preventDefault();
  });
  document.addEventListener('dblclick', (e) => {
    const h = e.target.closest(AUTO); if (!h || skip(e.target)) return;
    const p = panelOf(h); if (!p) return;
    setOff(p, 0, 0); try { localStorage.removeItem(KEY + idOf(p)); } catch (err) {}
  });
  new MutationObserver((ms) => ms.forEach((m) => m.addedNodes.forEach((n) => {
    if (n.nodeType !== 1) return;
    [n, ...n.querySelectorAll('*')].forEach((el) => { const s = getComputedStyle(el).position; if ((s === 'fixed' || s === 'absolute') && el.querySelector && el.querySelector(AUTO)) apply(el); });
  }))).observe(document.documentElement, { childList: true, subtree: true });
  const st = document.createElement('style');
  st.textContent = `${AUTO}{cursor:grab}.garden-dragging,.garden-dragging *{cursor:grabbing!important;user-select:none!important}`;
  document.head.appendChild(st);
})();
