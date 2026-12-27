/* Garden · volume das telas em 30% (28/11): todo som desta página passa por um volume geral de 0.3 */
(function () {
  if (window.__gardenVol) return; var V = window.__gardenVol = 0.3;
  try {
    var oc = AudioNode.prototype.connect, M = new WeakMap();
    AudioNode.prototype.connect = function (dest) {
      if (typeof AudioDestinationNode !== 'undefined' && dest instanceof AudioDestinationNode) {
        var m = M.get(dest.context); if (!m) { m = dest.context.createGain(); m.gain.value = V; oc.call(m, dest); M.set(dest.context, m); }
        var a = Array.prototype.slice.call(arguments); a[0] = m; return oc.apply(this, a);
      }
      return oc.apply(this, arguments);
    };
  } catch (e) {}
  try {
    var d = Object.getOwnPropertyDescriptor(HTMLMediaElement.prototype, 'volume');
    Object.defineProperty(HTMLMediaElement.prototype, 'volume', { configurable: true, get: function () { return d.get.call(this); },
      set: function (v) { this.__gardenv = 1; d.set.call(this, Math.max(0, Math.min(1, v * V))); } });
    var op = HTMLMediaElement.prototype.play;
    HTMLMediaElement.prototype.play = function () { if (!this.__gardenv) { this.__gardenv = 1; d.set.call(this, V); } return op.apply(this, arguments); };
  } catch (e) {}
})();
// Garden · sons da tela (html/sfx/*.ogg) / UI sounds
// post = toca quando o callback da tela dá certo · msg = toca quando chega a mensagem do jogo
(() => {
  const R = {"msg": [{"action": "open", "sfx": "feira_abrir", "key": "view", "vals": ["stall"]}], "post": [{"cb": "srv", "sfx": "feira_comprar", "key": "ev", "vals": ["buy", "buyListing"]}]};
  const VOL = 0.6;
  const GAIN = 0.4;   // sons discretos (21/11): tudo a 40% / subtle UI sounds
  const play = (n, v) => { try { const a = new Audio(`sfx/${n}.ogg`); a.volume = Math.max(0, Math.min(1, (v ?? VOL) * GAIN)); a.play().catch(() => {}); } catch (e) { /* sem áudio / no audio */ } };
  window.gardenSfx = play;
  const bad = (r) => !r || (typeof r === 'object' && (r.ok === false || r.error || r.err));
  const okRes = (j) => { if (bad(j)) return false; if (typeof j === 'object' && 'r' in j && bad(j.r)) return false; return true; };
  const of = window.fetch.bind(window);
  window.fetch = (url, opt) => {
    const p = of(url, opt);
    try {
      const n = String(url).split('/').pop();
      let b = {}; try { b = JSON.parse((opt && opt.body) || '{}') || {}; } catch (e) { b = {}; }
      const rule = (R.post || []).find((x) => x.cb === n && (!x.key || x.vals.includes(b[x.key])));
      if (rule) p.then((r) => r.clone().json()).then((j) => { if (okRes(j)) play(rule.sfx); }).catch(() => {});
    } catch (e) { /* nada */ }
    return p;
  };
  window.addEventListener('message', (e) => {
    const d = e.data || {};
    if (d.action === 'gardensfx') { play(d.name, d.volume); return; }
    (R.msg || []).forEach((x) => { if (d.action === x.action && (!x.key || x.vals.includes(d[x.key]))) play(x.sfx); });
  });
})();
