/* ============================================================================
   Garden · rolagem que não volta pro topo
   Quando a tela é redesenhada (clicou num item, chegou atualização do servidor),
   a lista continua na mesma altura em que o jogador estava.
   - Só guarda a posição que o JOGADOR escolheu (roda do mouse, barra, teclado).
   - Só devolve a posição se a lista redesenhada for a mesma (altura parecida).
     Trocou de aba ou abriu outra tela: começa do topo, como sempre.
   - Para desligar numa lista: atributo data-noscrollkeep no elemento.
   ============================================================================ */
(function () {
  'use strict';
  if (window.GARDEN_SCROLLKEEP) return;
  window.GARDEN_SCROLLKEEP = true;

  var saved = new Map();          // chave -> { el, top, h, t }
  var intentAt = 0, dragging = false, pending = false;
  var now = function () { return Date.now(); };

  function scrollable(el) {
    if (!el || el.nodeType !== 1 || el === document.body || el === document.documentElement) return false;
    if (el.hasAttribute('data-noscrollkeep')) return false;
    if (el.scrollHeight - el.clientHeight < 4) return false;
    var o = getComputedStyle(el).overflowY;
    return o === 'auto' || o === 'scroll' || o === 'overlay';
  }
  // caminho estável do elemento: id, ou tag + 1ª classe + posição entre os irmãos iguais
  function seg(el) {
    if (el.id) return '#' + el.id;
    var c = (el.getAttribute('class') || '').trim().split(/\s+/)[0] || '';
    var name = el.tagName + (c ? '.' + c : ''), i = 0, s = el;
    while ((s = s.previousElementSibling)) {
      if (!s.id && s.tagName === el.tagName && ((s.getAttribute('class') || '').trim().split(/\s+/)[0] || '') === c) i++;
    }
    return name + ':' + i;
  }
  function keyOf(el) {
    var parts = [];
    while (el && el !== document.body && el.nodeType === 1) {
      var s = seg(el); parts.unshift(s);
      if (s.charAt(0) === '#') break;
      el = el.parentElement;
    }
    return parts.join('>');
  }
  function find(key) {
    var parts = key.split('>'), cur = document.body;
    for (var p = 0; p < parts.length; p++) {
      var s = parts[p];
      if (s.charAt(0) === '#') { cur = document.getElementById(s.slice(1)); if (!cur) return null; continue; }
      var m = s.lastIndexOf(':'), name = s.slice(0, m), idx = +s.slice(m + 1), found = null, n = 0;
      var kids = cur.children;
      for (var i = 0; i < kids.length; i++) {
        var k = kids[i]; if (k.id) continue;
        var c = (k.getAttribute('class') || '').trim().split(/\s+/)[0] || '';
        if (k.tagName + (c ? '.' + c : '') === name) { if (n === idx) { found = k; break; } n++; }
      }
      if (!found) return null;
      cur = found;
    }
    return cur;
  }
  function similar(a, b) { return Math.abs(a - b) <= Math.max(160, a * 0.25); }

  function intent() { intentAt = now(); }
  window.addEventListener('wheel', intent, { capture: true, passive: true });
  window.addEventListener('touchmove', intent, { capture: true, passive: true });
  window.addEventListener('keydown', function (e) {
    if (/^(Arrow(Up|Down)|Page(Up|Down)|Home|End| |Spacebar)$/.test(e.key)) intent();
  }, true);
  // arrastar a barra de rolagem: o clique cai no próprio elemento que rola, fora da área de conteúdo
  window.addEventListener('pointerdown', function (e) {
    var t = e.target;
    if (t && t.nodeType === 1 && scrollable(t) && e.offsetX >= t.clientWidth) { dragging = true; intent(); }
  }, true);
  window.addEventListener('pointerup', function () { if (dragging) { dragging = false; intent(); } }, true);

  document.addEventListener('scroll', function (e) {
    var el = e.target;
    if (!el || el.nodeType !== 1) return;
    var user = dragging || now() - intentAt < 450;
    var key = keyOf(el), rec = saved.get(key);
    // o conteúdo encolheu e o navegador empurrou a rolagem pra cima: não foi o jogador
    if (rec && rec.el === el && el.scrollHeight < rec.h - 4 && el.scrollTop < rec.top && el.scrollTop >= el.scrollHeight - el.clientHeight - 2) return;
    if (user) {
      if (!scrollable(el) && el.scrollTop === 0) { saved.delete(key); return; }
      saved.set(key, { el: el, top: el.scrollTop, h: el.scrollHeight, t: now() });
    } else if (rec && rec.el === el && el.scrollTop === 0 && el.scrollHeight - el.clientHeight >= rec.top) {
      // o próprio script mandou a lista pro topo de propósito (o conteúdo ainda está todo lá)
      saved.delete(key);
    }
  }, true);

  var sweep = 0;
  function miss(rec, key) {
    if (!rec.miss) rec.miss = now();
    if (now() - rec.miss > 1500) { saved.delete(key); return; }
    if (!sweep) sweep = setTimeout(function () { sweep = 0; restore(); }, 1600);
  }
  function restore() {
    saved.forEach(function (rec, key) {
      if (rec.top <= 0) { saved.delete(key); return; }
      var el = rec.el;
      if (!el.isConnected) { el = find(key); if (!el) return miss(rec, key); }
      if (!el.clientHeight) { saved.delete(key); return; }           // a tela fechou: da próxima vez abre do topo
      if (!scrollable(el)) return miss(rec, key);                     // ainda carregando (ou virou outra tela)
      if (el.scrollTop >= rec.top - 2) { rec.el = el; rec.h = el.scrollHeight; rec.miss = 0; return; }
      if (now() - intentAt < 250 && el === rec.el) return;            // o jogador está rolando agora
      if (!similar(rec.h, el.scrollHeight)) return miss(rec, key);    // é outra tela
      el.scrollTop = rec.top;
      rec.el = el; rec.h = el.scrollHeight; rec.miss = 0;
    });
  }
  function hidden() {
    saved.forEach(function (rec, key) { if (rec.el.isConnected && !rec.el.clientHeight) saved.delete(key); });
  }
  function schedule() {
    if (pending) return;
    pending = true;
    restore();
    requestAnimationFrame(function () {
      restore();
      setTimeout(function () { pending = false; restore(); }, 140);
    });
  }
  function start() {
    new MutationObserver(function (list) {
      if (!saved.size) return;
      var kids = false;
      for (var i = 0; i < list.length; i++) if (list[i].type === 'childList') { kids = true; break; }
      if (kids) schedule(); else hidden();
    }).observe(document.body, { childList: true, subtree: true, attributes: true, attributeFilter: ['class', 'style', 'hidden'] });
  }
  if (document.body) start(); else document.addEventListener('DOMContentLoaded', start);
})();
