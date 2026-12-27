/* Garden Brand · deixa o dono do servidor trocar nome, títulos, cores e logo da interface
   pelo config.lua (Config.Brand). Funciona em qualquer NUI: lê o config uma vez e reescreve
   as cores das folhas de estilo, os textos e as imagens do logo, inclusive o que aparecer depois. */
(function () {
  'use strict';
  var RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : '';
  var ORIG = new WeakMap(), AORIG = new WeakMap();
  var B = null, colorMap = {}, accent = null, textRules = [], nameRules = [], logo = null, busy = false;
  var NAME_SCOPE = 'h1,h2,h3,h4,h5,h6,button,label,th,legend,header,.head,.header,[class*="title"],[class*="brand"],[class*="logo"],[class*="tag"],.tt';

  // ------------------------------------------------------------------ cores
  function hex2rgb(h) {
    h = String(h || '').trim().replace('#', '');
    if (h.length === 3 || h.length === 4) h = h.split('').map(function (c) { return c + c; }).join('');
    if (!/^[0-9a-f]{6,8}$/i.test(h)) return null;
    return [parseInt(h.substr(0, 2), 16), parseInt(h.substr(2, 2), 16), parseInt(h.substr(4, 2), 16)];
  }
  function rgb2hsl(r, g, b) {
    r /= 255; g /= 255; b /= 255;
    var mx = Math.max(r, g, b), mn = Math.min(r, g, b), h = 0, s = 0, l = (mx + mn) / 2, d = mx - mn;
    if (d) { s = l > .5 ? d / (2 - mx - mn) : d / (mx + mn);
      h = mx === r ? (g - b) / d + (g < b ? 6 : 0) : mx === g ? (b - r) / d + 2 : (r - g) / d + 4; h /= 6; }
    return [h * 360, s, l];
  }
  function hsl2rgb(h, s, l) {
    h = ((h % 360) + 360) % 360 / 360;
    if (!s) return [l * 255, l * 255, l * 255].map(Math.round);
    var q = l < .5 ? l * (1 + s) : l + s - l * s, p = 2 * l - q;
    var f = function (t) { t = (t + 1) % 1; return t < 1 / 6 ? p + (q - p) * 6 * t : t < .5 ? q : t < 2 / 3 ? p + (q - p) * (2 / 3 - t) * 6 : p; };
    return [f(h + 1 / 3), f(h), f(h - 1 / 3)].map(function (v) { return Math.round(v * 255); });
  }
  var BASE_ACCENT = rgb2hsl(43, 181, 216);           // #2bb5d8, o azul Garden
  function near(a, b) { var d = Math.abs(a - b) % 360; return Math.min(d, 360 - d); }
  function mapRgb(r, g, b) {
    var k = (r << 16 | g << 8 | b).toString(16).padStart(6, '0');
    if (colorMap[k]) return colorMap[k];
    if (accent) {
      var hsl = rgb2hsl(r, g, b);
      if (hsl[1] > .28 && near(hsl[0], BASE_ACCENT[0]) < 22) {          // tons da família do azul Garden
        var nh = accent[0] + (hsl[0] - BASE_ACCENT[0]);
        var ns = Math.max(0, Math.min(1, hsl[1] * (accent[1] / BASE_ACCENT[1])));
        var nl = Math.max(0, Math.min(1, hsl[2] + (accent[2] - BASE_ACCENT[2])));
        return hsl2rgb(nh, ns, nl);
      }
    }
    return null;
  }
  var RX = /#([0-9a-f]{8}|[0-9a-f]{6}|[0-9a-f]{3,4})\b|rgba?\(\s*(\d+)[\s,]+(\d+)[\s,]+(\d+)\s*(?:[,/]\s*([\d.]+%?))?\s*\)/gi;
  function recolor(v) {
    if (!v || v.indexOf('#') < 0 && v.indexOf('rgb') < 0) return v;
    return v.replace(RX, function (m, hx, r, g, b, a) {
      var c, al = null;
      if (hx) { c = hex2rgb(hx); if (hx.length === 8) al = parseInt(hx.substr(6, 2), 16) / 255; else if (hx.length === 4) al = parseInt(hx[3] + hx[3], 16) / 255; }
      else { c = [+r, +g, +b]; if (a != null) al = a; }
      if (!c) return m;
      var n = mapRgb(c[0], c[1], c[2]);
      if (!n) return m;
      return al == null ? 'rgb(' + n.join(',') + ')' : 'rgba(' + n.join(',') + ',' + al + ')';
    });
  }
  function walkRules(rules) {
    for (var i = 0; i < rules.length; i++) {
      var r = rules[i];
      if (r.cssRules && r.cssRules.length) walkRules(r.cssRules);
      if (!r.style) continue;
      var o = ORIG.get(r.style);
      if (!o) { o = {}; for (var q = 0; q < r.style.length; q++) o[r.style[q]] = r.style.getPropertyValue(r.style[q]); ORIG.set(r.style, o); }
      for (var j = 0; j < r.style.length; j++) {
        var p = r.style[j], v = o[p] != null ? o[p] : r.style.getPropertyValue(p);
        if (logo !== null && /url\(/i.test(v) && LOGO_RX.test(v)) { r.style.setProperty(p, logo ? 'url("' + logo + '")' : 'none', r.style.getPropertyPriority(p)); continue; }
        var nv = recolor(v);
        if (nv !== r.style.getPropertyValue(p)) r.style.setProperty(p, nv, r.style.getPropertyPriority(p));
      }
    }
  }
  function sheets() {
    for (var i = 0; i < document.styleSheets.length; i++) {
      var s = document.styleSheets[i];
      if (s.__gvb || (s.ownerNode && s.ownerNode.id === 'gv-style')) continue;
      try { walkRules(s.cssRules); s.__gvb = 1; } catch (e) { /* folha de outro domínio */ }
    }
  }

  // ------------------------------------------------------------------ textos e logo
  var LOGO_RX = /garden[-_]?g\b|g-white|garden[-_]?logo|logo[-_]?garden/i;
  function txt(s, withName) {
    if (!s) return s;
    var o = s, i;
    for (i = 0; i < textRules.length; i++) s = s.replace(textRules[i][0], textRules[i][1]);
    if (withName) for (i = 0; i < nameRules.length; i++) s = s.replace(nameRules[i][0], nameRules[i][1]);
    return s === o ? o : s.replace(/ {2,}/g, ' ');
  }
  // o nome da marca só troca em títulos, botões e rótulos (nunca no nome de um jogador)
  function scoped(el) { try { return !!(el && el.closest && el.closest(NAME_SCOPE)); } catch (e) { return false; } }
  var ATTRS = ['placeholder', 'title', 'aria-label', 'alt'];
  function node(n) {
    if (n.nodeType === 3) { if (n.parentNode && n.parentNode.closest && n.parentNode.closest('[id^="gv-"]')) return; var v = n.nodeValue, nv = txt(v, scoped(n.parentNode)); if (nv !== v) n.nodeValue = nv; return; }
    if (n.nodeType !== 1) return;
    if (n.id && /^gv-/.test(n.id)) return;
    var tag = n.tagName;
    if (tag === 'SCRIPT' || tag === 'STYLE') return;
    if (tag === 'INPUT' || tag === 'TEXTAREA') { /* não mexe no que o jogador digita */ }
    for (var a = 0; a < ATTRS.length; a++) { var at = n.getAttribute && n.getAttribute(ATTRS[a]); if (at) { var na = txt(at, true); if (na !== at) n.setAttribute(ATTRS[a], na); } }
    var ao = AORIG.get(n); if (!ao) { ao = {}; AORIG.set(n, ao); }
    ['style', 'fill', 'stroke', 'stop-color', 'color'].forEach(function (k) {
      var c = n.getAttribute && n.getAttribute(k); if (!c) return;
      if (ao[k] == null || (ao[k + '_'] !== c)) ao[k] = c;            // mudou por fora: vira o novo original
      var nc = recolor(ao[k]); ao[k + '_'] = nc; if (nc !== c) n.setAttribute(k, nc);
    });
    if (logo !== null && tag === 'IMG' && LOGO_RX.test(n.getAttribute('src') || '')) { if (logo) n.src = logo; else n.style.display = 'none'; }
    for (var c = n.firstChild; c; c = c.nextSibling) node(c);
  }
  function all() { if (busy) return; busy = true; try { sheets(); node(document.body); document.title = txt(document.title, true); } finally { busy = false; } }

  // ------------------------------------------------------------------ config
  function esc(s) { return String(s).replace(/[.*+?^${}()|[\]\\]/g, '\\$&'); }
  function apply(cfg) {
    B = cfg || {};
    var C = B.Colors || {};
    colorMap = {}; textRules = []; nameRules = []; accent = null; logo = null;
    var DEF = { Success: '3fbf7f', SuccessLight: '7fe0a8', Danger: 'ff5a6a', DangerLight: 'ff9aa4', Warning: 'f2b34a', Background: '18191b', Panel: '1b1c1f', Border: '2a2c30', Muted: 'c9cdd2' };
    Object.keys(DEF).forEach(function (k) { var t = hex2rgb(C[k]); if (t && C[k].replace('#', '').toLowerCase() !== DEF[k]) colorMap[DEF[k]] = t; });
    Object.keys(C.Replace || {}).forEach(function (f) { var a = hex2rgb(f), t = hex2rgb(C.Replace[f]); if (a && t) colorMap[(a[0] << 16 | a[1] << 8 | a[2]).toString(16).padStart(6, '0')] = t; });
    var ac = hex2rgb(C.Accent);
    if (ac && String(C.Accent).replace('#', '').toLowerCase() !== '2bb5d8') accent = rgb2hsl(ac[0], ac[1], ac[2]);
    var T = B.Titles || {};
    Object.keys(T).sort(function (a, b) { return b.length - a.length; }).forEach(function (k) { if (k) textRules.push([new RegExp(esc(k), 'g'), String(T[k])]); });
    if (typeof B.Name === 'string' && B.Name !== 'Garden') {
      nameRules.push([/\bGARDEN\b\s*/g, B.Name ? B.Name.toUpperCase() + ' ' : '']);
      nameRules.push([/\bGarden\b\s*/g, B.Name ? B.Name + ' ' : '']);
    }
    if (B.Logo === false || B.Logo === '') logo = (B.Logo === false) ? '' : null; else if (typeof B.Logo === 'string') logo = B.Logo;
    for (var i = 0; i < document.styleSheets.length; i++) try { document.styleSheets[i].__gvb = 0; } catch (e) {}
    document.documentElement.classList.add('gvb-on');
    all();
  }
  var mo = new MutationObserver(function (list) {
    if (!B || busy) return;
    busy = true;
    try {
      sheets();
      list.forEach(function (m) {
        if (m.type === 'characterData') node(m.target);
        else if (m.type === 'attributes') node(m.target);
        else m.addedNodes.forEach(node);
      });
    } finally { busy = false; }
  });
  function start() {
    mo.observe(document.documentElement, { childList: true, subtree: true, characterData: true, attributes: true, attributeFilter: ['style', 'src', 'placeholder', 'title', 'fill', 'stroke'] });
    if (window.__gvBrand) return apply(window.__gvBrand);
    if (!RES) return;
    fetch('https://' + RES + '/gvBrand', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' })
      .then(function (r) { return r.json(); }).then(function (d) { if (d && typeof d === 'object') apply(d); }).catch(function () {});
  }
  window.addEventListener('message', function (e) { var m = e.data || {}; if (m.action === 'gvBrand' || m.gvBrand) apply(m.brand || m.gvBrand); });
  window.GardenBrand = { apply: apply };
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start); else start();
})();
