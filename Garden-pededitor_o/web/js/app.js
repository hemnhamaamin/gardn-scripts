/* ==========================================================================
   Garden Studios - Ped Editor (NUI)
   ========================================================================== */
(function () {
  'use strict';

  const DATA = window.GPE_DATA;
  // Guia de tecidos (web/data/tecidos.js) / fabric guide
  const FAB = window.GPE_FABRIC || { tecidos: [], estampas: [], combos: [] };
  // materiais que os NPCs do jogo usam (gerado pela ponte do CodeX) / materials the game NPCs use
  const MATDB = (window.GPE_MATDB && window.GPE_MATDB.rows) || [];
  const NAMES2 = window.GPE_NAMES2 || { codex: [], plain: [] };
  // paletas tiradas do jogo que não estavam na lista / palettes from the game that were missing
  (function () {
    const have = new Set(DATA.palettes.map((p) => (parseInt(p.hash, 16) >>> 0)));
    Object.entries(window.GPE_PALS || {}).forEach(([n, h]) => {
      const v = parseInt(h, 16) >>> 0;
      if (!have.has(v)) { DATA.palettes.push({ hash: h, name: n }); have.add(v); }
      else { const p = DATA.palettes.find((x) => (parseInt(x.hash, 16) >>> 0) === v); if (p && !p.name) p.name = n; }
    });
  })();
  // O campo <material> do metaped é o asset "_m": ele junta as texturas _ma e _mb da peça.
  // Mandar "_ma" ou "_mb" no material dá um hash que não existe (material errado / misturado).
  // The metaped <material> field is the "_m" asset (it pairs the _ma and _mb textures).
  const MAT_NAMES = (function () {
    const set = new Set();
    (DATA.materials || []).forEach((n) => { const m = String(n).match(/^(.*)_m[ab]$/i); if (m) set.add(m[1] + '_m'); });
    return Array.from(set).sort();
  })();
  const I18N = window.GPE_I18N;
  const $ = (id) => document.getElementById(id);
  const $$ = (sel, root) => Array.from((root || document).querySelectorAll(sel));
  const IN_GAME = typeof window.GetParentResourceName === 'function';
  let RES = IN_GAME ? window.GetParentResourceName() : 'Garden-pededitor';

  const STAR = '<svg viewBox="0 0 24 24"><path d="M12 3.5l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.9l-5.2 2.7 1-5.8L3.5 9.7l5.9-.9z"/></svg>';
  const ICON = {
    rename: '<svg viewBox="0 0 24 24"><path d="M4 7V5h12v2"/><path d="M10 5v14"/><path d="M7.5 19h5"/><path d="M15 15l4-4 2 2-4 4h-2z"/></svg>',
    edit: '<svg viewBox="0 0 24 24"><path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/></svg>',
    eye: '<svg viewBox="0 0 24 24"><path d="M2.5 12c1-2.6 4.5-7 9.5-7s8.5 4.4 9.5 7c-1 2.6-4.5 7-9.5 7s-8.5-4.4-9.5-7z"/><circle cx="12" cy="12" r="3"/></svg>',
    trash: '<svg viewBox="0 0 24 24"><path d="M4 7h16M10 11v6M14 11v6M5 7l1 12a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2l1-12M9 7V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v3"/></svg>',
    load: '<svg viewBox="0 0 24 24"><path d="M12 4v11m0 0l-4-4m4 4l4-4"/><path d="M4 17v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2"/></svg>'
  };

  // ------------------------------------------------------------------------
  // Utilities
  // ------------------------------------------------------------------------
  function joaat(str) {
    str = String(str).toLowerCase();
    let h = 0;
    for (let i = 0; i < str.length; i++) {
      h = (h + str.charCodeAt(i)) >>> 0;
      h = (h + (h << 10)) >>> 0;
      h = (h ^ (h >>> 6)) >>> 0;
    }
    h = (h + (h << 3)) >>> 0;
    h = (h ^ (h >>> 11)) >>> 0;
    h = (h + (h << 15)) >>> 0;
    return h >>> 0;
  }
  const hex8 = (n) => '0x' + (n >>> 0).toString(16).toUpperCase().padStart(8, '0');

  // Returns the u32 hash of any value: name, 0xHASH, name_0xHASH (Codex) or decimal
  function toHash(v) {
    if (v === null || v === undefined) return 0;
    v = String(v).trim();
    if (!v) return 0;
    let m = v.match(/_0x([0-9a-f]+)$/i);
    if (m) return parseInt(m[1], 16) >>> 0;
    m = v.match(/^0x([0-9a-f]+)$/i);
    if (m) return parseInt(m[1], 16) >>> 0;
    if (/^-?\d+$/.test(v)) return Number(v) >>> 0;
    return joaat(v);
  }
  const isRawHash = (v) => /^0x[0-9a-f]+$/i.test(v) || /_0x[0-9a-f]+$/i.test(v) || /^-?\d+$/.test(v);

  const store = {
    get(k, d) { try { const v = localStorage.getItem(k); return v === null ? d : JSON.parse(v); } catch (e) { return d; } },
    set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) { /* storage unavailable */ } }
  };

  function debounce(fn, ms) { let t; return function () { const a = arguments; clearTimeout(t); t = setTimeout(() => fn.apply(null, a), ms); }; }
  function throttle(fn, ms) {
    let last = 0, timer = null, lastArgs;
    return function () {
      lastArgs = arguments;
      const now = Date.now();
      if (now - last >= ms) { last = now; fn.apply(null, lastArgs); }
      else if (!timer) { timer = setTimeout(() => { timer = null; last = Date.now(); fn.apply(null, lastArgs); }, ms - (now - last)); }
    };
  }
  const clone = (o) => JSON.parse(JSON.stringify(o));
  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

  let lang = 'pt';
  function t(key, vars) {
    let s = (I18N[lang] && I18N[lang][key]) || I18N.pt[key] || key;
    if (vars) for (const k in vars) s = s.replace('{' + k + '}', vars[k]);
    return s;
  }

  // Notification cards (bottom-right stack, max 3)
  function toast(msg, err) {
    const box = $('toasts');
    const el = document.createElement('div');
    el.className = 'toast ' + (err ? 'err' : 'ok');
    el.innerHTML = '<b></b><span></span>';
    el.firstChild.textContent = t(err ? 'toast_err' : 'toast_ok');
    el.lastChild.textContent = msg;
    box.appendChild(el);
    while (box.children.length > 3) box.firstChild.remove();
    setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 320); }, err ? 3600 : 2400);
  }

  // Range sliders show a cyan fill up to the thumb
  function paintRange(r) {
    const min = +r.min || 0, max = +r.max || 100, v = +r.value;
    r.style.setProperty('--fill', ((v - min) / (max - min || 1) * 100) + '%');
  }
  function paintRanges() { document.querySelectorAll('input[type=range]').forEach(paintRange); }
  document.addEventListener('input', (e) => { if (e.target.type === 'range') paintRange(e.target); }, true);

  function copyText(text) {
    const ta = document.createElement('textarea');
    ta.value = text; ta.style.position = 'fixed'; ta.style.opacity = '0';
    document.body.appendChild(ta); ta.select();
    try { document.execCommand('copy'); } catch (e) { /* ignore */ }
    ta.remove();
    toast(t('t_copied'));
  }

  // NUI bridge. Outside the game it answers with a fake success so the page can be previewed in a browser.
  let pending = 0;
  function post(name, data) {
    if (!IN_GAME) return Promise.resolve(mockReply(name, data || {}));
    pending++; document.body.classList.add('busy');
    return fetch('https://' + RES + '/' + name, {
      method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(data || {})
    }).then((r) => r.json()).catch((e) => ({ ok: false, err: String(e) }))
      .finally(() => { pending--; if (pending <= 0) { pending = 0; document.body.classList.remove('busy'); } });
  }
  function mockReply(name, data) {
    if (name === 'setPed' || name === 'rebuild') {
      const model = data.model || 'mp_male';
      const p = DATA.peds.find((x) => x[0].toLowerCase() === String(model).toLowerCase());
      const r = { ok: true, model: hex8(toHash(model)), outfits: p ? p[1] : 1, metaType: 0, isMp: /^mp_(male|female)$/i.test(model) };
      if (name === 'rebuild' && typeof window.__mockRebuild === 'function') Object.assign(r, window.__mockRebuild(data));
      return r;
    }
    if (name === 'db' && data.op === 'catalog_state') return { ok: true, can: true, pieces: 3, models: 2, done: ['a_m_m_valtownfolk_01', 'cs_dutch'] };
    if (name === 'db') {
      const op = data.op, d = data.data || {};
      const names = store.get('mock_db_names', {}), looks = store.get('mock_db_looks', []);
      if (op === 'names_get') return { ok: true, names, storage: 'preview' };
      if (op === 'names_set') { const k = d.kind + ':' + hex8(toHash(d.hash)); if (d.name) names[k] = d.name; else delete names[k]; store.set('mock_db_names', names); return { ok: true, key: k, name: d.name }; }
      if (op === 'looks_list') return { ok: true, looks: looks.map((x) => Object.assign({}, x, { mine: true })), storage: 'preview' };
      if (op === 'looks_save') { const i = looks.findIndex((x) => x.name.toLowerCase() === d.name.toLowerCase()); const e = { id: i >= 0 ? looks[i].id : Date.now(), name: d.name, look: d.look, shared: !!d.shared, author: 'Você', date: new Date().toLocaleDateString() }; if (i >= 0) looks[i] = e; else looks.unshift(e); store.set('mock_db_looks', looks); return { ok: true }; }
      if (op === 'looks_delete') { store.set('mock_db_looks', looks.filter((x) => x.id !== d.id)); return { ok: true }; }
      if (op === 'codex_get') return { ok: true, list: Object.entries(store.get('mock_db_codex', {})) };
      if (op === 'codex_add') { const c = store.get('mock_db_codex', {}); (d.list || []).forEach((x) => { c[x[0]] = x[1]; }); store.set('mock_db_codex', c); return { ok: true, n: (d.list || []).length }; }
      return { ok: false, err: 'unknown_op' };
    }
    if (name === 'wearTags') {
      const r = { ok: true, categories: (data.tags || []).map((x) => x.category || hex8(joaat('cat_' + x.drawable))) };
      if (typeof window.__mockWear === 'function') Object.assign(r, window.__mockWear(data));
      return r;
    }
    if (name === 'readPed') return { ok: true, model: hex8(joaat('mp_male')), outfits: 138, metaType: 0, isMp: true, tags: [{ drawable: hex8(joaat(DATA.drawables[100])), albedo: hex8(joaat(DATA.albedos[100])), normal: '0x00000000', material: '0x00000000', palette: '0xAA65D8A3', tint0: 12, tint1: 40, tint2: 90 }], shop: [] };
    if (name === 'shopLayers') return { ok: true, layers: [{ drawable: hex8(joaat(DATA.drawables[500])), albedo: hex8(joaat(DATA.albedos[500])), normal: '0x00000000', material: '0x00000000', palette: '', tint0: 0, tint1: 0, tint2: 0 }] };
    if (name === 'npcClothes') return { ok: true, outfits: 12, tags: [
      { drawable: hex8(joaat('hat_mr1_00' + ((data.outfit || 0) % 4))), albedo: hex8(joaat(DATA.albedos[3000 + (data.outfit || 0) % 4])), normal: '0x00000000', material: '0x00000000', palette: '0xAA65D8A3', tint0: 10, tint1: 60, tint2: 120, category: hex8(joaat('hats')) },
      { drawable: hex8(joaat('coat_mr1_015')), albedo: hex8(joaat(DATA.albedos[3100])), normal: '0x00000000', material: '0x00000000', palette: '', tint0: 0, tint1: 0, tint2: 0, category: hex8(joaat('coats')) },
      { drawable: hex8(joaat('uppertorso_mr1_066')), albedo: hex8(joaat(DATA.albedos[3200])), normal: '0x00000000', material: '0x00000000', palette: '', tint0: 0, tint1: 0, tint2: 0, category: hex8(joaat('bodies_upper')) }] };
    if (name === 'scanModel') {
      const k = (data.model || '').length, D = joaat('hat_mr1_001');
      return new Promise((res) => setTimeout(() => res({ ok: true, n: 2, model: String(data.model).toLowerCase(), rows: [
        [joaat('hats'), 1, D, joaat(DATA.albedos[3000 + (k % 30)]), joaat(DATA.normals[3000 + (k % 30)]), 0, 0xAA65D8A3, k * 7 % 255, k * 13 % 255, k * 29 % 255, 0],
        [joaat('coats'), 1, joaat('coat_mr1_015'), joaat(DATA.albedos[3100 + (k % 9)]), 0, 0, 0, 0, 0, 0, 1]] }), 15));
    }
    if (name === 'catalog') { setTimeout(() => onCatalog({ models: ['a_m_m_valtownfolk_01', 'cs_dutch'], pieces: [
      [joaat('hats'), 1, joaat('hat_mr1_001'), joaat(DATA.albedos[3000]), 0, 0, 0xAA65D8A3, 10, 60, 120, 1, 3],
      [joaat('hats'), 1, joaat('hat_mr1_002'), joaat(DATA.albedos[3001]), 0, 0, 0, 0, 0, 0, 2, 0],
      [joaat('coats'), 1, joaat('coat_mr1_015'), joaat(DATA.albedos[3100]), 0, 0, 0, 0, 0, 0, 1, 5]] }), 200); return { ok: true }; }
    if (name === 'restoreOriginal') return { ok: true, model: hex8(joaat('mp_female')), outfits: 120, metaType: 1, isMp: true, original: { model: hex8(joaat('mp_female')), outfit: 0, undressed: true, tags: [], shop: [], face: {} } };
    return { ok: true, applied: (data.tags || []).length, failed: 0 };
  }

  // ------------------------------------------------------------------------
  // Hash dictionary (hash -> readable name), built on first use
  // ------------------------------------------------------------------------
  let DICT = null;
  function dict() {
    if (DICT) return DICT;
    DICT = new Map();
    const add = (n) => { if (n) DICT.set(joaat(n), n); };
    DATA.drawables.forEach(add); DATA.albedos.forEach(add); DATA.normals.forEach(add); DATA.materials.forEach(add);
    MAT_NAMES.forEach(add);
    // nomes do guia: "prefixo_0xHASH" (Codex) entra pelo hash, nome comum pelo joaat
    const addAny = (n) => { if (!n) return; if (/_0x[0-9a-f]{8}$/i.test(n)) DICT.set(toHash(n), n); else add(n); };
    FAB.tecidos.forEach((f) => addAny(f.material));
    FAB.estampas.forEach((f) => addAny(f.albedo));
    FAB.combos.forEach((f) => { addAny(f.material); addAny(f.palette); });
    // nomes do jogo tirados dos ymts: o export sai igual ao Codex sem colar XML
    NAMES2.plain.forEach(add);
    NAMES2.codex.forEach((n) => { const h = toHash(n); if (!DICT.has(h)) DICT.set(h, n); });
    DATA.peds.forEach((p) => add(p[0]));
    DATA.palettes.forEach((p) => { if (p.name) DICT.set(parseInt(p.hash, 16) >>> 0, p.name); });
    DATA.shop.forEach((s) => { if (s[1]) DICT.set(parseInt(s[0], 16) >>> 0, s[1]); });
    return DICT;
  }
  const nameOf = (v) => { const h = toHash(v); return h ? (dict().get(h) || null) : null; };
  // Friendly value: known name if possible, otherwise the original text
  // --- nomes do Codex (prefixo_0xHASH): o editor aprende com o XML colado e guarda para a equipe ---
  const CODEX = new Map((store.get('gpe_codex', []) || []).map((x) => [x[0] >>> 0, x[1]]));
  const codexOf = (v) => { const h = toHash(v); return h ? (CODEX.get(h) || null) : null; };
  function saveCodexLocal() { try { store.set('gpe_codex', Array.from(CODEX.entries()).slice(-30000)); } catch (e) { /* cheio */ } }
  function learnCodex(text, silent) {
    const re = /\b([A-Za-z0-9]+)_0x([0-9A-Fa-f]{8})\b/g; let m; const fresh = [];
    while ((m = re.exec(String(text || '')))) {
      const h = parseInt(m[2], 16) >>> 0;
      if (CODEX.get(h) !== m[0]) { CODEX.set(h, m[0]); fresh.push([hex8(h), m[0]]); }
    }
    if (fresh.length) {
      saveCodexLocal();
      for (let i = 0; i < fresh.length; i += 500) db('codex_add', { list: fresh.slice(i, i + 500) });
      if (!silent) toast(t('t_codex_learned', { n: fresh.length }));
      if (typeof renderExport === 'function') renderExport();
    }
    const c = $('codexCount'); if (c) c.textContent = t('codex_count', { n: CODEX.size });
    return fresh.length;
  }
  function loadCodex() {
    db('codex_get').then((r) => {
      if (!r || !r.ok || !Array.isArray(r.list)) return;
      r.list.forEach((x) => { const h = parseInt(String(x[0]).replace(/^0x/i, ''), 16) >>> 0; if (h && x[1]) CODEX.set(h, x[1]); });
      saveCodexLocal();
      const c = $('codexCount'); if (c) c.textContent = t('codex_count', { n: CODEX.size });
    });
  }
  const pretty = (v) => (v ? (nameOf(v) || codexOf(v) || String(v)) : '');

  // component category hash -> readable name
  const CAT_PT = { hats: 'Chapéu', hair: 'Cabelo', heads: 'Cabeça', eyes: 'Olhos', teeth: 'Dentes', eyebrows: 'Sobrancelhas', beards_complete: 'Barba', beards_mustache: 'Bigode', beards_chin: 'Cavanhaque', beards_chops: 'Costeletas',
    bodies_upper: 'Braços e peito', bodies_lower: 'Corpo (baixo)', shirts_full: 'Camisa', vests: 'Colete', coats: 'Casaco', coats_closed: 'Casaco fechado', coats_heavy: 'Sobretudo', ponchos: 'Poncho', cloaks: 'Capa',
    neckwear: 'Lenço', neckties: 'Gravata', gloves: 'Luvas', gauntlets: 'Braçadeira', pants: 'Calça', skirts: 'Saia', dresses: 'Vestido', chaps: 'Perneira', boots: 'Botas', spats: 'Polaina', boot_accessories: 'Acessório de bota',
    belts: 'Cinto', belt_buckles: 'Fivela', gunbelts: 'Coldre (cinto)', holsters_left: 'Coldre', suspenders: 'Suspensório', masks: 'Máscara', masks_large: 'Máscara grande', eyewear: 'Óculos', accessories: 'Acessório',
    jewelry_rings_left: 'Anel (esq.)', jewelry_rings_right: 'Anel (dir.)', jewelry_bracelets: 'Pulseira', satchels: 'Bolsa', loadouts: 'Equipamento', badges: 'Distintivo', armor: 'Armadura', aprons: 'Avental', hair_accessories: 'Enfeite de cabelo',
    // categorias que apareciam como "desconhecido" / categories that showed up as "unknown"
    ammo_pistols: 'Munição (pistola)', ammo_rifles: 'Munição (rifle)', gunbelt_accs: 'Acessório do coldre', holsters_right: 'Coldre (dir.)', holsters_crossdraw: 'Coldre cruzado', holsters_knife: 'Bainha de faca',
    talisman_belt: 'Talismã (cinto)', talisman_holster: 'Talismã (coldre)', talisman_satchel: 'Talismã (bolsa)', talisman_wrist: 'Talismã (pulso)', hair_bonnet: 'Touca de cabelo', ankle_bindings: 'Amarra de tornozelo',
    wrist_bindings: 'Amarra de pulso', jewelry_necklaces: 'Colar', earrings: 'Brinco', hat_accessories: 'Enfeite de chapéu', corsets: 'Espartilho', petticoats: 'Anágua', stockings: 'Meia', sleeves: 'Manga',
    collars: 'Gola', cuffs: 'Punho', sashes: 'Faixa', shawls: 'Xale', veils: 'Véu', capes: 'Capa curta', jackets: 'Jaqueta', overalls: 'Macacão', underwear: 'Roupa de baixo', undershirts: 'Camiseta de baixo',
    spurs: 'Espora', sheaths: 'Bainha', bandoliers: 'Bandoleira', eyelashes: 'Cílios', overlays: 'Camada', outfits: 'Roupa inteira', feet: 'Pés', hands: 'Mãos', legs: 'Pernas',
    horse_accessories: 'Cavalo · acessório', horse_bedrolls: 'Cavalo · saco de dormir', horse_blankets: 'Cavalo · manta', horse_bridles: 'Cavalo · rédea', horse_manes: 'Cavalo · crina', horse_mustache: 'Cavalo · bigode',
    horse_saddlebags: 'Cavalo · alforje', horse_saddles: 'Cavalo · sela', horse_shoes: 'Cavalo · ferradura', horse_tails: 'Cavalo · cauda', saddle_horns: 'Sela · cabeça', saddle_lanterns: 'Sela · lampião', saddle_stirrups: 'Sela · estribo' };
  const CAT_BY_HASH = new Map();
  DATA.shopCats.concat(Object.keys(CAT_PT)).forEach((c) => { if (c) CAT_BY_HASH.set(joaat(c), c.toLowerCase()); });
  // categoria sem nome no jogo: descobre pelo nome do drawable (ex.: ..._boots_000 -> Botas)
  // unnamed category: worked out from the drawable name (e.g. ..._boots_000 -> boots)
  const CAT_WORDS = [
    [/nude_upper|bodies?_upper|_torso|_upperbody/, 'bodies_upper'], [/nude_lower|bodies?_lower|_lowerbody/, 'bodies_lower'],
    [/neckerchief|neckwear|bandana|scarf/, 'neckwear'], [/necktie|bowtie|_tie_|cravat/, 'neckties'], [/necklace|pendant|choker/, 'jewelry_necklaces'],
    [/earring/, 'earrings'], [/bracelet/, 'jewelry_bracelets'], [/ring_|_ring$|_rings?_/, 'jewelry_rings_right'],
    [/eyebrow/, 'eyebrows'], [/eyelash/, 'eyelashes'], [/_eyes?_|_eyes?$/, 'eyes'], [/teeth|_tooth/, 'teeth'],
    [/mustache|moustache/, 'beards_mustache'], [/beard|_chops/, 'beards_complete'], [/bonnet/, 'hair_bonnet'], [/hair_acc|hairpin|ribbon/, 'hair_accessories'], [/_hair_|_hair$/, 'hair'],
    [/helmet|_hats?_|_hats?$|_cap_|_hood_|_hood$/, 'hats'], [/_heads?_|_heads?$/, 'heads'], [/mask/, 'masks'], [/glasses|spectacle|eyewear|monocle/, 'eyewear'],
    [/cloak|_cape_|_cape$/, 'cloaks'], [/poncho/, 'ponchos'], [/shawl/, 'shawls'], [/coat_heavy|overcoat|duster/, 'coats_heavy'], [/coat|jacket|_frock|blazer/, 'coats'],
    [/vest|waistcoat/, 'vests'], [/corset/, 'corsets'], [/shirt|blouse|_top_|_top$/, 'shirts_full'], [/dress|gown/, 'dresses'], [/petticoat/, 'petticoats'], [/skirt/, 'skirts'],
    [/overall/, 'overalls'], [/pants|trouser|breech/, 'pants'], [/chaps/, 'chaps'], [/stocking|_socks?_/, 'stockings'], [/spats|gaiter/, 'spats'], [/spur/, 'boot_accessories'], [/boot|shoe/, 'boots'],
    [/glove|mitt/, 'gloves'], [/gauntlet|bracer|_cuffs?_/, 'gauntlets'], [/buckle/, 'belt_buckles'], [/gunbelt/, 'gunbelts'], [/holster/, 'holsters_left'], [/sheath|scabbard/, 'holsters_knife'],
    [/belt/, 'belts'], [/suspender|brace_/, 'suspenders'], [/satchel|_bag_|_bag$|purse|pouch/, 'satchels'], [/badge/, 'badges'], [/apron/, 'aprons'], [/armou?r/, 'armor'],
    [/bandolier|loadout|ammo/, 'loadouts'], [/sash/, 'sashes'], [/veil/, 'veils'], [/collar/, 'collars'], [/sleeve/, 'sleeves'], [/_hands?_|_hands?$/, 'hands'], [/_feet_|_feet$|_foot_/, 'feet'], [/_legs?_|_legs?$/, 'legs']
  ];
  const CAT_GUESS = new Map();
  function guessCat(drawable) {
    const n = String(pretty(drawable) || '').toLowerCase();
    if (!n || isRawHash(n)) return null;
    for (const w of CAT_WORDS) if (w[0].test(n)) return w[1];
    return null;
  }
  function noteCat(cat, drawable) {
    const h = toHash(cat) >>> 0;
    if (!h || CAT_BY_HASH.has(h) || CAT_GUESS.has(h)) return;
    const k = guessCat(drawable); if (k) CAT_GUESS.set(h, k);
  }
  function catName(hashOrName, drawable) {
    if (drawable) noteCat(hashOrName, drawable);
    const key = typeof hashOrName === 'string' && !isRawHash(hashOrName) ? hashOrName.toLowerCase()
      : (CAT_BY_HASH.get(toHash(hashOrName) >>> 0) || CAT_GUESS.get(toHash(hashOrName) >>> 0));
    if (!key) return t('unknown');
    return (lang === 'pt' && CAT_PT[key]) || key.replace(/_/g, ' ');
  }

  const SHOP_BY_HASH = new Map();
  DATA.shop.forEach((s, i) => SHOP_BY_HASH.set(parseInt(s[0], 16) >>> 0, i));
  const PAL_BY_HASH = new Map();
  DATA.palettes.forEach((p) => PAL_BY_HASH.set(parseInt(p.hash, 16) >>> 0, p));

  // ------------------------------------------------------------------------
  // Virtual list: renders only visible rows, so 20k items stay smooth
  // ------------------------------------------------------------------------
  function VList(el, renderRow, onClick) {
    this.el = el; this.renderRow = renderRow; this.onClick = onClick; this.items = [];
    this.rowH = 0; this.spacer = document.createElement('div'); this.spacer.className = 'spacer';
    el.innerHTML = ''; el.appendChild(this.spacer);
    this.pool = []; this.raf = 0;
    el.addEventListener('scroll', () => this.schedule());
    el.addEventListener('click', (e) => {
      const row = e.target.closest('.vrow'); if (!row) return;
      const item = this.items[+row.dataset.i]; if (item === undefined) return;
      this.onClick(item, e, +row.dataset.i);
    });
  }
  VList.prototype.measure = function () {
    this.rowH = parseFloat(getComputedStyle(document.documentElement).fontSize) * 2.6;
  };
  VList.prototype.set = function (items, keepScroll) {
    this.items = items; this.measure();
    if (!keepScroll) this.el.scrollTop = 0;
    this.spacer.style.height = (items.length * this.rowH) + 'px';
    let empty = this.el.querySelector('.empty');
    if (!items.length) {
      if (!empty) { empty = document.createElement('div'); empty.className = 'empty'; this.el.appendChild(empty); }
      empty.textContent = t('no_results');
    } else if (empty) empty.remove();
    this.render();
  };
  VList.prototype.schedule = function () {
    if (this.raf) return;
    this.raf = requestAnimationFrame(() => { this.raf = 0; this.render(); });
  };
  VList.prototype.render = function () {
    const h = this.el.clientHeight || 300, top = this.el.scrollTop;
    const start = Math.max(0, Math.floor(top / this.rowH) - 4);
    const end = Math.min(this.items.length, Math.ceil((top + h) / this.rowH) + 4);
    const need = end - start;
    while (this.pool.length < need) {
      const r = document.createElement('div'); r.className = 'vrow'; this.el.appendChild(r); this.pool.push(r);
    }
    for (let i = 0; i < this.pool.length; i++) {
      const r = this.pool[i];
      if (i < need) {
        const idx = start + i;
        r.style.display = '';
        r.style.top = (idx * this.rowH) + 'px';
        r.dataset.i = idx;
        r.className = 'vrow';
        this.renderRow(r, this.items[idx], idx);
      } else r.style.display = 'none';
    }
  };
  VList.prototype.refresh = function () { this.render(); };

  // ------------------------------------------------------------------------
  // State
  // ------------------------------------------------------------------------
  const emptyLook = (model, outfit) => ({ model: model || '', outfit: outfit || 0, undressed: false, undressMode: '', tags: [], shop: [], facial: null, loco: null, mood: 0, playerMood: null, skin: null, bodyType: '', weight: null, face: {}, scale: 1, decals: [], wet: 0, clean: -1 });
  // Shop items are stored as { hash, category, palette, tint0..2 }; old looks stored plain hashes
  function shopObj(x) {
    if (x && typeof x === 'object') return x;
    const i = SHOP_BY_HASH.get(toHash(x));
    return { hash: String(x), category: i !== undefined ? DATA.shopCats[DATA.shop[i][2]] : '', palette: '', tint0: 0, tint1: 0, tint2: 0 };
  }
  function normalizeLook(l) {
    l = Object.assign(emptyLook(), l || {});
    l.tags = Array.isArray(l.tags) ? l.tags : [];
    l.shop = (Array.isArray(l.shop) ? l.shop : []).map(shopObj);
    // o banco devolve tabela vazia como [] (lista): rosto/pele/expressão precisam voltar como objeto
    const isObj = (v) => v && typeof v === 'object' && !Array.isArray(v);
    l.face = isObj(l.face) ? l.face : {};
    if (!isObj(l.skin)) l.skin = null;
    if (!isObj(l.facial)) l.facial = null;
    l.outfit = +l.outfit || 0;
    l.scale = +l.scale || 1;
    return l;
  }
  const shopName = (x) => { const o = shopObj(x); const i = SHOP_BY_HASH.get(toHash(o.hash)); return i !== undefined && DATA.shop[i][1] ? DATA.shop[i][1] : o.hash; };

  // --- names the team gave to pieces (saved on the server / database) ---
  let NAMES = {};
  const nameKey = (kind, hash) => kind + ':' + hex8(toHash(hash));
  const customName = (kind, hash) => (hash ? NAMES[nameKey(kind, hash)] || '' : '');
  const pieceTitle = (tag) => customName('piece', tag.drawable) || pretty(tag.drawable);
  const shopTitle = (x) => { const o = shopObj(x); return customName('shop', o.hash) || shopName(o); };
  function db(op, data) {
    return post('db', { op, data: data || {} }).then((r) => {
      if (r && r.err === 'guest') toast(document.documentElement.lang === 'en' ? 'Guests cannot rename pieces for the team.' : 'Convidado não pode renomear peças para a equipe.', true);
      return r || { ok: false };
    });
  }
  let look = emptyLook();
  let pedInfo = { model: '', outfits: 0, metaType: 4, isMp: false };
  const history = [], future = [];
  const MAX_HISTORY = 60;

  function snapshot() { history.push(JSON.stringify(look)); if (history.length > MAX_HISTORY) history.shift(); future.length = 0; updateUndo(); }
  function updateUndo() { $('qUndo').disabled = !history.length; $('qRedo').disabled = !future.length; }

  function onPedInfo(res) {
    if (!res || !res.ok) return;
    if (res.model) pedInfo.model = res.model;
    if (typeof res.outfits === 'number') pedInfo.outfits = res.outfits;
    if (typeof res.metaType === 'number') pedInfo.metaType = res.metaType;
    if (typeof res.isMp === 'boolean') pedInfo.isMp = res.isMp;
    if (typeof res.male === 'boolean') pedInfo.male = res.male;   // 05/12: sexo do ped (estampas por sexo)
    renderPedHeader();
    fabMark();
  }

  function rebuild(msg, opts) {
    // look salvo: o jogo tem mais tempo para carregar as peças antes de desistir e voltar ao anterior
    const payload = opts && opts.saved ? Object.assign({}, look, { fromSaved: true }) : look;
    return post('rebuild', payload).then((res) => {
      res = res || {};
      if (res.err === 'ped_invisible' && res.lastGood) {
        // the change made the ped disappear: the game already went back to the last look that worked
        look = normalizeLook(clone(res.lastGood));
        onPedInfo(Object.assign({}, res, { ok: true }));
        editingIndex = null; updateMetaMode(); renderLook(); syncBodyUi();
        toast(t('t_ped_kept'), true);
        return res;
      }
      if (!res.ok) { toast(t('t_err', { e: res.err || '?' }), true); return res; }
      onPedInfo(res);
      if (Array.isArray(res.bad) && res.bad.length) {
        res.bad.forEach((i) => { const tg = look.tags[i]; if (tg) { tg.hidden = true; tg.bad = true; } });
        renderLook();
        toast(t('t_bad_pieces', { n: res.bad.length }), true);
      } else if (msg) toast(msg);
      return res;
    });
  }

  // Piece-by-piece change: take off the `remove` categories and put on `tags`, without rebuilding the
  // whole ped (a full rebuild re-dresses the ped from its preset and makes it blink). The game tells
  // which category each piece went to, so it can be hidden or replaced on its own later.
  // If the ped does not come back ready, the full rebuild (with its safety net) takes over.
  function wearTags(tags, remove, msg) {
    tags = (tags || []).filter(Boolean);
    return post('wearTags', { tags, remove: remove || [], look }).then((res) => {
      res = res || {};
      if (Array.isArray(res.categories)) res.categories.forEach((c, i) => { if (c && tags[i] && !tags[i].category) tags[i].category = c; });
      if (!res.ok) return rebuild(msg);
      if (msg) toast(msg);
      // o jogo mostra só uma peça por categoria vestida separada: avisa quando a nova cobriu outra
      const clash = tags.some((tg) => tg.category && look.tags.some((o) => o !== tg && !o.hidden && o.category === tg.category && toHash(o.drawable) !== toHash(tg.drawable)));
      if (clash && tags.length === 1) toast(t('t_same_cat'), true);
      return res;
    });
  }
  // Takes one piece off the ped and nothing else: the game reads what the ped is wearing, takes the
  // piece off and puts back everything that shared its category. No full rebuild (that re-dressed the
  // ped from its preset and could make the whole ped vanish).
  function takeOff(tg, msg) {
    if (!tg || !toHash(tg.drawable)) { if (msg) toast(msg); return Promise.resolve({ ok: true }); }
    return post('takeOffTag', { drawable: tg.drawable, category: tg.category || '', look }).then((res) => {
      res = res || {};
      if (!res.ok) { toast(t('t_ped_kept'), true); return res; }
      if (msg) toast(msg);
      return res;
    });
  }

  // ------------------------------------------------------------------------
  // Language
  // ------------------------------------------------------------------------
  function applyLang() {
    $$('[data-t]').forEach((el) => { el.textContent = t(el.dataset.t); });
    $$('[data-ph]').forEach((el) => { el.placeholder = t(el.dataset.ph); });
    $$('[data-t-title]').forEach((el) => { el.title = t(el.dataset.tTitle); });
    $$('#langSeg button').forEach((b) => b.classList.toggle('active', b.dataset.l === lang));
    buildPedCats(); buildShopCats(); buildBody(); buildScene(); buildKeys(); buildEmoteCats(); renderPalettes(); buildExpr();
    renderPedHeader(); renderLook(); renderSaved(); updateMetaMode();
    if (fab && fab.ready) renderFab();
    filterPeds(true); filterShop(true); filterFaces(true); if (animType !== 'dict') filterAnims(true);
    paintRanges();
  }

  // ------------------------------------------------------------------------
  // Window: drag, resize, minimize, hide
  // ------------------------------------------------------------------------
  const win = $('win');
  (function windowSetup() {
    const saved = store.get('gpe_win', null);
    if (saved) {
      win.style.left = saved.x + 'px'; win.style.top = saved.y + 'px';
      if (saved.w) win.style.width = saved.w + 'px';
      if (saved.h) win.style.height = saved.h + 'px';
    }
    const save = () => { const r = win.getBoundingClientRect(); store.set('gpe_win', { x: r.left, y: r.top, w: r.width, h: win.classList.contains('min') ? null : r.height }); };
    const keepInside = () => {
      const r = win.getBoundingClientRect();
      const x = Math.min(Math.max(0, r.left), window.innerWidth - 120);
      const y = Math.min(Math.max(0, r.top), window.innerHeight - 60);
      win.style.left = x + 'px'; win.style.top = y + 'px';
    };

    let drag = null;
    $('winHead').addEventListener('mousedown', (e) => {
      if (e.button !== 0 || e.target.closest('button')) return;
      const r = win.getBoundingClientRect();
      drag = { dx: e.clientX - r.left, dy: e.clientY - r.top };
      e.preventDefault();
    });
    let rs = null;
    $('grip').addEventListener('mousedown', (e) => {
      const r = win.getBoundingClientRect();
      rs = { x: e.clientX, y: e.clientY, w: r.width, h: r.height }; e.preventDefault();
    });
    window.addEventListener('mousemove', (e) => {
      if (drag) { win.style.left = (e.clientX - drag.dx) + 'px'; win.style.top = (e.clientY - drag.dy) + 'px'; }
      if (rs) {
        win.style.width = Math.max(300, rs.w + e.clientX - rs.x) + 'px';
        win.style.height = Math.max(250, Math.min(window.innerHeight - 10, rs.h + e.clientY - rs.y)) + 'px';
        refreshLists();
      }
    });
    window.addEventListener('mouseup', () => { if (drag || rs) { drag = null; rs = null; keepInside(); save(); } });
    window.addEventListener('resize', () => { keepInside(); refreshLists(); });

    $('btnMin').addEventListener('click', () => { win.classList.toggle('min'); save(); });
    $('btnClose').addEventListener('click', closeEditor);
    $('btnHide').addEventListener('click', () => setHidden(true));
    $('qShot').addEventListener('click', () => setHidden(true));
  })();

  let uiHidden = false, bannerTimer;
  function setHidden(v) {
    uiHidden = v;
    win.hidden = v;
    $('dock').hidden = v; $('rail').hidden = v;
    $('camPanel').hidden = v || !camPanelOn;
    if (fab && fab.ready) { $('fab').hidden = v || !fab.open; if (fab.open) $('rail').hidden = true; }
    closeAc();
    clearTimeout(bannerTimer);
    $('hiddenBanner').hidden = !v;
    if (v) bannerTimer = setTimeout(() => { $('hiddenBanner').hidden = true; }, 2500);
  }

  // Tooltips
  const tipBox = document.createElement('div'); tipBox.className = 'tipbox'; tipBox.hidden = true; document.body.appendChild(tipBox);
  document.addEventListener('mouseover', (e) => {
    const el = e.target.closest('[data-tip]');
    if (!el) { tipBox.hidden = true; return; }
    tipBox.textContent = t(el.dataset.tip); tipBox.hidden = false;
    const r = el.getBoundingClientRect();
    tipBox.style.left = Math.min(window.innerWidth - tipBox.offsetWidth - 8, r.left) + 'px';
    tipBox.style.top = (r.bottom + tipBox.offsetHeight + 12 > window.innerHeight ? r.top - tipBox.offsetHeight - 8 : r.bottom + 6) + 'px';
  });

  // Tabs
  $('tabs').addEventListener('click', (e) => {
    const b = e.target.closest('button[data-tab]'); if (!b) return;
    showTab(b.dataset.tab);
  });
  function showTab(name) {
    $$('#tabs button').forEach((x) => x.classList.toggle('active', x.dataset.tab === name));
    $$('.page').forEach((p) => p.classList.toggle('active', p.dataset.page === name));
    closeAc();
    store.set('gpe_tab', name);
    requestAnimationFrame(paintRanges);
    refreshLists();
  }
  function refreshLists() { requestAnimationFrame(() => { pedList.set(pedList.items, true); shopList.set(shopList.items, true); if (typeof animList !== 'undefined') animList.set(animList.items, true); if (typeof faceList !== 'undefined') faceList.set(faceList.items, true); }); }

  // Mouse wheel scrolls chip rows sideways
  document.addEventListener('wheel', (e) => {
    const row = e.target.closest('.chips:not(.wrap), .tabs');
    if (row && Math.abs(e.deltaY) > Math.abs(e.deltaX)) { row.scrollLeft += e.deltaY; e.preventDefault(); }
  }, { passive: false });

  // Shared segmented control helper
  function seg(el, attr, onChange) {
    el.addEventListener('click', (e) => {
      const b = e.target.closest('button'); if (!b) return;
      $$('button', el).forEach((x) => x.classList.toggle('active', x === b));
      onChange(b.dataset[attr]);
    });
  }

  // ------------------------------------------------------------------------
  // PEDS
  // ------------------------------------------------------------------------
  const PED_CATS = ['all', 'fav', 'server', 'mp', 'story', 'men', 'women', 'gangs', 'service', 'unique', 'events', 'animals', 'horses', 'other'];
  function pedCat(n) {
    n = n.toLowerCase();
    if (/^mp_/.test(n)) return 'mp';
    if (/^a_c_horse/.test(n)) return 'horses';
    if (/^a_c_/.test(n)) return 'animals';
    if (/^(cs_|player_)/.test(n)) return 'story';
    if (/^a_m_/.test(n)) return 'men';
    if (/^a_f_/.test(n)) return 'women';
    if (/^g_/.test(n)) return 'gangs';
    if (/^s_/.test(n)) return 'service';
    if (/^u_/.test(n)) return 'unique';
    if (/^re_/.test(n)) return 'events';
    return 'other';
  }
  function pedGender(n) {
    n = n.toLowerCase();
    if (/(^|_)f(_|$)|female|_fs\d|_women/.test(n)) return 'f';
    if (/(^|_)m(_|$)|male|_men|^player_/.test(n)) return 'm';
    return '';
  }
  let PEDS = DATA.peds.map((p) => ({ name: p[0], outfits: p[1], cat: pedCat(p[0]), g: pedGender(p[0]), low: p[0].toLowerCase(), hash: joaat(p[0]) }));
  let pedFavs = new Set(store.get('gpe_fav_peds', []));
  let pedFilter = { cat: 'all', g: 'all', q: '' };

  function buildPedCats() {
    const counts = {}; PEDS.forEach((p) => { counts[p.cat] = (counts[p.cat] || 0) + 1; });
    counts.all = PEDS.length; counts.fav = pedFavs.size;
    $('pedCats').innerHTML = PED_CATS.filter((c) => counts[c] || c === 'fav')
      .map((c) => `<button class="chip${c === 'fav' ? ' fav' : ''}${pedFilter.cat === c ? ' active' : ''}" data-c="${c}">${esc(c === 'all' ? t('all') : t('cat_' + c))}<span class="n">${counts[c] || 0}</span></button>`).join('');
  }
  $('pedCats').addEventListener('click', (e) => {
    const b = e.target.closest('.chip'); if (!b) return;
    pedFilter.cat = b.dataset.c;
    $$('.chip', $('pedCats')).forEach((x) => x.classList.toggle('active', x === b));
    filterPeds();
  });
  seg($('pedGender'), 'g', (g) => { pedFilter.g = g; filterPeds(); });
  $('pedSearch').addEventListener('input', debounce(() => { pedFilter.q = $('pedSearch').value.trim().toLowerCase(); filterPeds(); }, 80));

  const pedList = new VList($('pedList'), (row, p) => {
    const cur = (toHash(pedInfo.model) === p.hash);
    if (cur) row.classList.add('cur');
    row.innerHTML = `<button class="star${pedFavs.has(p.name) ? ' on' : ''}" data-fav="1">${STAR}</button><span class="nm">${esc(p.name)}</span><span class="badge">${p.outfits}</span>`;
  }, (p, e) => {
    if (e.target.closest('[data-fav]')) {
      if (pedFavs.has(p.name)) pedFavs.delete(p.name); else pedFavs.add(p.name);
      store.set('gpe_fav_peds', Array.from(pedFavs));
      buildPedCats(); if (pedFilter.cat === 'fav') filterPeds(true); else pedList.refresh();
      return;
    }
    setPed(p.name, 0);
  });

  function filterPeds(keep) {
    const q = pedFilter.q.split(/\s+/).filter(Boolean);
    const list = PEDS.filter((p) => {
      if (pedFilter.cat === 'fav') { if (!pedFavs.has(p.name)) return false; }
      else if (pedFilter.cat !== 'all' && p.cat !== pedFilter.cat) return false;
      if (pedFilter.g !== 'all' && p.g !== pedFilter.g) return false;
      for (const w of q) if (p.low.indexOf(w) === -1) return false;
      return true;
    });
    $('pedCount').textContent = list.length;
    pedList.set(list, keep);
  }

  function addCustomPeds(list) {
    if (!Array.isArray(list) || !list.length) return;
    const have = new Set(PEDS.map((p) => p.low));
    const extra = list.filter((n) => typeof n === 'string' && n.trim() && !have.has(n.trim().toLowerCase()))
      .map((n) => ({ name: n.trim(), outfits: 0, cat: 'server', g: pedGender(n), low: n.trim().toLowerCase(), hash: joaat(n.trim()) }));
    PEDS = extra.concat(PEDS.map((p) => (list.some((n) => String(n).toLowerCase() === p.low) ? Object.assign(p, { cat: 'server' }) : p)));
  }
  function setPed(model, outfit, undressAfter) {
    model = String(model || '').trim(); if (!model) return;
    $('pedCode').value = model;
    post('setPed', { model, outfit: outfit || 0 }).then((res) => {
      if (!res.ok) { toast(t('t_ped_err'), true); return; }
      snapshot();
      look = emptyLook(model, outfit || 0);
      selectShop(null);
      if (undressAfter) { look.undressed = true; look.undressMode = 'body'; post('undress', { mode: 'body' }); }
      onPedInfo(res);
      renderLook(); syncBodyUi();
      pedList.refresh();
      toast(t('t_ped_ok'));
    });
  }
  $('baseMale').addEventListener('click', () => setPed('mp_male', 0, true));
  $('baseFemale').addEventListener('click', () => setPed('mp_female', 0, true));
  $('pedApply').addEventListener('click', () => setPed($('pedCode').value, +$('outNum').value || 0));
  $('pedCode').addEventListener('keydown', (e) => { if (e.key === 'Enter') setPed($('pedCode').value, +$('outNum').value || 0); });

  function pedDisplayName() {
    return look.model ? pretty(look.model) : (nameOf(pedInfo.model) || pedInfo.model || '—');
  }
  function renderPedHeader() {
    const name = pedDisplayName();
    $('curPed').textContent = name;
    $('pedLabel').textContent = name + ' · ' + t('outfit') + ' ' + look.outfit + (look.undressed ? ' · ' + t(look.undressMode === 'all' ? 'undressed_all' : 'undressed') : '');
    const max = Math.max(0, (pedInfo.outfits || 0) - 1);
    $('outMax').textContent = '/ ' + max;
    $('outNum').max = max;
    $('outNum').value = look.outfit || 0;
    $('lookBase').textContent = name + ' · ' + t('outfit') + ' ' + look.outfit + (look.undressed ? ' · ' + t(look.undressMode === 'all' ? 'undressed_all' : 'undressed') : '');
  }

  function setOutfit(n) {
    const max = Math.max(0, (pedInfo.outfits || 1) - 1);
    if (n < 0) n = max; if (n > max) n = 0;
    snapshot();
    look.outfit = n; look.undressed = false;
    renderPedHeader();
    if (look.tags.length || look.shop.length) rebuild();
    else post('setOutfit', { outfit: n }).then(onPedInfo);
  }
  $('outPrev').addEventListener('click', () => setOutfit((look.outfit || 0) - 1));
  $('outNext').addEventListener('click', () => setOutfit((look.outfit || 0) + 1));
  $('outNum').addEventListener('change', () => setOutfit(parseInt($('outNum').value, 10) || 0));

  // ------------------------------------------------------------------------
  // CLOTHES (shop items)
  // ------------------------------------------------------------------------
  const SHOP = DATA.shop.map((s) => ({ hash: '0x' + s[0], name: s[1], cat: DATA.shopCats[s[2]], type: s[3], mp: s[4], low: (s[1] + ' ' + s[0]).toLowerCase() }));
  let shopFavs = new Set(store.get('gpe_fav_shop', []));
  let shopFilter = { type: 'auto', cat: 'all', q: '', named: false };
  const SHOP_ORDER = ['hats', 'hair', 'beards_complete', 'heads', 'eyes', 'teeth', 'shirts_full', 'vests', 'coats', 'coats_closed', 'ponchos', 'cloaks', 'neckwear', 'neckties', 'gloves', 'pants', 'skirts', 'chaps', 'boots', 'spats', 'boot_accessories', 'belts', 'belt_buckles', 'gunbelts', 'holsters_left', 'suspenders', 'masks', 'eyewear', 'accessories', 'jewelry_rings_left', 'jewelry_rings_right', 'jewelry_bracelets', 'horse_saddles', 'horse_blankets', 'horse_manes', 'horse_tails', 'horse_bedrolls', 'horse_saddlebags', 'horse_accessories'];
  const catLabel = (c) => catName(c);
  function shopType() {
    if (shopFilter.type !== 'auto') return +shopFilter.type;
    if (pedInfo.metaType === 1) return 1;
    if (pedInfo.metaType === 3) return 2;
    return 0;
  }
  function buildShopCats() {
    const ty = shopType(); const counts = {};
    let total = 0;
    SHOP.forEach((s) => { if (s.type === ty) { counts[s.cat] = (counts[s.cat] || 0) + 1; total++; } });
    // categorias em ordem alfabética (pelo nome traduzido) / categories in alphabetical order (translated name)
    const cats = Object.keys(counts).sort((a, b) => String(catLabel(a)).localeCompare(String(catLabel(b)), undefined, { sensitivity: 'base' }));
    if (shopFilter.cat !== 'all' && shopFilter.cat !== 'fav' && !counts[shopFilter.cat]) shopFilter.cat = 'all';
    $('shopCats').innerHTML =
      `<button class="chip${shopFilter.cat === 'all' ? ' active' : ''}" data-c="all">${esc(t('all'))}<span class="n">${total}</span></button>` +
      `<button class="chip fav${shopFilter.cat === 'fav' ? ' active' : ''}" data-c="fav">${esc(t('cat_fav'))}<span class="n">${shopFavs.size}</span></button>` +
      cats.map((c) => `<button class="chip${shopFilter.cat === c ? ' active' : ''}" data-c="${esc(c)}">${esc(catLabel(c))}<span class="n">${counts[c]}</span></button>`).join('');
    $('shopRemoveCat').disabled = (shopFilter.cat === 'all' || shopFilter.cat === 'fav');
  }
  $('shopCats').addEventListener('click', (e) => {
    const b = e.target.closest('.chip'); if (!b) return;
    shopFilter.cat = b.dataset.c;
    $$('.chip', $('shopCats')).forEach((x) => x.classList.toggle('active', x === b));
    $('shopRemoveCat').disabled = (shopFilter.cat === 'all' || shopFilter.cat === 'fav');
    filterShop();
  });
  seg($('shopType'), 's', (s) => { shopFilter.type = s; buildShopCats(); filterShop(); });
  $('shopSearch').addEventListener('input', debounce(() => { shopFilter.q = $('shopSearch').value.trim().toLowerCase(); filterShop(); }, 80));
  $('shopNamed').addEventListener('change', () => { shopFilter.named = $('shopNamed').checked; filterShop(); });

  const shopList = new VList($('shopList'), (row, s) => {
    if (look.shop.some((o) => toHash(o.hash) === toHash(s.hash))) row.classList.add('cur');
    const cn = customName('shop', s.hash);
    const label = cn ? esc(cn) : s.name ? esc(s.name) : `<em>${esc(t('no_name'))}</em> ${s.hash}`;
    row.innerHTML = `<button class="star${shopFavs.has(s.hash) ? ' on' : ''}" data-fav="1">${STAR}</button><span class="nm">${label}</span><span class="badge">${esc(catLabel(s.cat))}</span>`;
  }, (s, e) => {
    if (e.target.closest('[data-fav]')) {
      if (shopFavs.has(s.hash)) shopFavs.delete(s.hash); else shopFavs.add(s.hash);
      store.set('gpe_fav_shop', Array.from(shopFavs));
      buildShopCats(); if (shopFilter.cat === 'fav') filterShop(true); else shopList.refresh();
      return;
    }
    applyShop(s);
  });

  // --- view: list or arrows (carousel) ---
  let shopView = 'list', carIndex = 0;
  seg($('shopView'), 'v', (v) => {
    shopView = v;
    $('shopList').hidden = v !== 'list'; $('shopCar').hidden = v !== 'car';
    if (v === 'car') renderCar(); else shopList.set(shopList.items, true);
  });
  function renderCar() {
    const items = shopList.items;
    if (carIndex >= items.length) carIndex = 0;
    const s = items[carIndex];
    $('carCat').textContent = s ? catLabel(s.cat) : '—';
    $('carName').textContent = s ? (customName('shop', s.hash) || s.name || t('no_name') + ' · ' + s.hash) : t('no_results');
    $('carIdx').textContent = items.length ? (carIndex + 1) + ' / ' + items.length : '0 / 0';
  }
  function carStep(d) {
    const items = shopList.items; if (!items.length) return;
    carIndex = (carIndex + d + items.length) % items.length;
    renderCar(); applyShop(items[carIndex], true);
  }
  $('carPrev').addEventListener('click', () => carStep(-1));
  $('carNext').addEventListener('click', () => carStep(1));

  let wardSrc = 'shop';
  seg($('wardSrc'), 'w', (w) => {
    wardSrc = w;
    $('wardShop').hidden = w !== 'shop'; $('wardNpc').hidden = w !== 'npc'; $('wardCat').hidden = w !== 'cat'; if (w === 'cat') catOpen();
    $('shopSel').hidden = w !== 'shop' || !shopSel;
    if (w === 'shop') refreshLists();
  });

  function filterShop(keep) {
    const ty = shopType();
    const q = shopFilter.q.split(/\s+/).filter(Boolean);
    const list = SHOP.filter((s) => {
      if (s.type !== ty) return false;
      if (shopFilter.cat === 'fav') { if (!shopFavs.has(s.hash)) return false; }
      else if (shopFilter.cat !== 'all' && s.cat !== shopFilter.cat) return false;
      if (shopFilter.named && !s.name) return false;
      for (const w of q) if (s.low.indexOf(w) === -1) return false;
      return true;
    });
    $('shopCount').textContent = list.length;
    shopList.set(list, keep);
    if (!keep) carIndex = 0;
    if (shopView === 'car') renderCar();
  }

  function applyShop(s, quiet) {
    snapshot();
    // one item per category: replace the previous item of the same category
    look.shop = look.shop.filter((o) => o.category !== s.cat);
    const obj = { hash: s.hash, category: s.cat, palette: '', tint0: 0, tint1: 0, tint2: 0 };
    look.shop.push(obj);
    post('applyShop', { hash: s.hash, category: s.cat }).then((res) => {
      if (!res.ok) { toast(t('t_err', { e: res.err || '?' }), true); return; }
      if (!quiet) toast(t('t_shop_ok'));
      renderLook(); shopList.refresh();
      selectShop(obj);
    });
  }
  $('shopRemoveCat').addEventListener('click', () => {
    const cat = shopFilter.cat; if (cat === 'all' || cat === 'fav') return;
    snapshot();
    look.shop = look.shop.filter((o) => o.category !== cat);
    if (shopSel && shopSel.category === cat) selectShop(null);
    post('removeShopCategory', { category: cat }).then(() => { toast(t('t_cat_removed')); renderLook(); shopList.refresh(); });
  });

  // --- selected shop piece: palette / tints / sewing ---
  let shopSel = null, shopSnap = null;
  $('shopPal').innerHTML = '<option value="">—</option>' + DATA.palettes.map((p) => `<option value="${p.hash}">${esc(p.name || p.hash)}</option>`).join('');
  function selectShop(o) {
    shopSel = o || null;
    $('shopSel').hidden = !shopSel || (typeof wardSrc !== 'undefined' && wardSrc !== 'shop');
    if (!shopSel) return;
    $('shopSelName').textContent = shopTitle(shopSel) + (shopSel.category ? '  ·  ' + catLabel(shopSel.category) : '');
    $('shopPal').value = shopSel.palette ? hex8(toHash(shopSel.palette)) : '';
    $$('#shopTints .tint').forEach((row) => { const v = shopSel['tint' + row.dataset.i] || 0; $$('input', row).forEach((i) => { i.value = v; }); });
    paintRanges();
  }
  const sendShopTint = throttle((o) => post('shopTint', o), 60);
  function shopTintChanged() {
    if (!shopSel) return;
    if (!shopSnap) shopSnap = JSON.stringify(look);
    if (!shopSel.palette) { shopSel.palette = '0xAA65D8A3'; $('shopPal').value = shopSel.palette; }
    sendShopTint(shopSel); renderLook();
  }
  const endShopEdit = () => { if (shopSnap) { history.push(shopSnap); if (history.length > MAX_HISTORY) history.shift(); future.length = 0; shopSnap = null; updateUndo(); } };
  $('shopPal').addEventListener('change', () => { if (!shopSel) return; if (!shopSnap) shopSnap = JSON.stringify(look); shopSel.palette = $('shopPal').value; shopTintChanged(); endShopEdit(); });
  $$('#shopTints .tint').forEach((row) => {
    $$('input', row).forEach((inp) => {
      inp.addEventListener('input', () => {
        if (!shopSel) return;
        const v = Math.max(0, Math.min(255, parseInt(inp.value, 10) || 0));
        $$('input', row).forEach((x) => { if (x !== inp) x.value = v; if (x.type === 'range') paintRange(x); });
        shopSel['tint' + row.dataset.i] = v; shopTintChanged();
      });
      inp.addEventListener('change', endShopEdit);
    });
  });
  $('shopSelClose').addEventListener('click', () => selectShop(null));

  // Reads the drawable/albedo/normal/material behind a shop item (Lua removes the item and sees what disappeared)
  function layerToTag(layer, o) {
    const tinted = o && o.palette;
    return { drawable: pretty(layer.drawable), albedo: pretty(layer.albedo), normal: toHash(layer.normal) ? pretty(layer.normal) : '', material: toHash(layer.material) ? pretty(layer.material) : '',
      palette: tinted ? pretty(o.palette) : (toHash(layer.palette) ? pretty(layer.palette) : ''), tint0: tinted ? o.tint0 : (layer.tint0 || 0), tint1: tinted ? o.tint1 : (layer.tint1 || 0), tint2: tinted ? o.tint2 : (layer.tint2 || 0),
      category: layer.category || '' };
  }
  function shopLayers(o) {
    if (o.layers && o.layers.length) return Promise.resolve(o.layers.map((l) => layerToTag(l, o)));
    return post('shopLayers', o).then((res) => {
      if (!res.ok || !res.layers || !res.layers.length) return null;
      o.layers = res.layers;
      return res.layers.map((l) => layerToTag(l, o));
    });
  }
  $('shopSew').addEventListener('click', () => {
    if (!shopSel) return;
    shopLayers(shopSel).then((tags) => {
      if (!tags) { toast(t('t_sew_fail'), true); return; }
      editingIndex = null; updateMetaMode(); loadTag(tags[0]); showTab('meta'); toast(t('t_sew'));
    });
  });
  $('shopCopy').addEventListener('click', () => {
    if (!shopSel) return;
    shopLayers(shopSel).then((tags) => { if (!tags) { toast(t('t_sew_fail'), true); return; } copyText(tags.map(itemXml).join('\n')); });
  });

  // ------------------------------------------------------------------------
  // METATAG editor
  // ------------------------------------------------------------------------
  const FIELDS = ['drawable', 'albedo', 'normal', 'material', 'palette'];
  const LISTS = {
    drawable: DATA.drawables, albedo: DATA.albedos.concat(FAB.estampas.map((f) => f.albedo).filter((a) => DATA.albedos.indexOf(a) === -1)), normal: DATA.normals,
    material: Array.from(new Set(FAB.tecidos.map((f) => f.material).concat(MATDB.map((r) => r[0]), MAT_NAMES))),
    palette: DATA.palettes.map((p) => p.name || p.hash)
  };
  const LOWER = {};
  const lower = (k) => LOWER[k] || (LOWER[k] = LISTS[k].map((s) => s.toLowerCase()));
  const fieldInput = (k) => $$('.mfield[data-k="' + k + '"] input')[0];
  const fieldHint = (k) => $$('.mfield[data-k="' + k + '"] small')[0];
  // nome "_ma"/"_mb" no material vira o asset "_m" certo / "_ma"/"_mb" in material becomes the right "_m" asset
  function fixMat(v) {
    const s = String(v || '').trim();
    const m = s.match(/^(.*_c\d+_\d+)_m[ab]$/i) || s.match(/^(.*)_m[ab]$/i);
    if (!m || isRawHash(s)) return s;
    return m[1] + '_m';
  }
  let editingIndex = null;
  let activeTint = 0;
  let previewDirty = false;

  function currentTag() {
    const tag = {};
    FIELDS.forEach((k) => { tag[k] = fieldInput(k).value.trim(); });
    tag.material = fixMat(tag.material);
    $$('#metaTints .tint').forEach((row) => { tag['tint' + row.dataset.i] = +$$('input[type=number]', row)[0].value || 0; });
    // texturas de NPC precisam do NPC doador carregado / NPC textures need their donor NPC loaded
    const src = npcSourceFor(tag.drawable, tag.albedo);
    if (src) { tag.srcModel = src.model; tag.srcOutfit = src.outfit; tag.src = src.model + ' #' + src.outfit; }
    return tag;
  }
  function loadTag(tag) {
    FIELDS.forEach((k) => { fieldInput(k).value = tag[k] ? (k === 'material' ? fixMat(pretty(tag[k])) : pretty(tag[k])) : ''; updateHint(k); });
    [0, 1, 2].forEach((i) => setTint(i, tag['tint' + i] || 0, true));
    renderPalStrip();
    renderVars();
    if (typeof fabMark === 'function') fabMark();
  }
  function updateMetaMode() {
    $('metaMode').textContent = editingIndex === null ? t('new_piece') : t('editing_piece') + ' #' + (editingIndex + 1);
    renderPieceSel();
  }
  // selector of the pieces already on the ped, so any of them can be edited
  function renderPieceSel() {
    const sel = $('pieceSel');
    sel.innerHTML = `<option value="-1">＋ ${esc(t('new_piece'))}</option>` + look.tags.map((tg, i) =>
      `<option value="${i}">#${i + 1}  ${esc((tg.category ? catName(tg.category, tg.drawable) + ' · ' : '') + pieceTitle(tg))}</option>`).join('');
    sel.value = editingIndex === null ? '-1' : String(editingIndex);
    if (typeof fabPieces === 'function') fabPieces();
  }
  function editPiece(i) {
    commitEditing();
    if (i < 0 || !look.tags[i]) { editingIndex = null; loadTag({}); }
    else { editingIndex = i; loadTag(look.tags[i]); }
    updateMetaMode(); renderLook();
  }
  // live edits of an existing piece are kept when switching to another piece
  function commitEditing() {
    if (editingIndex === null || !look.tags[editingIndex] || !previewDirty) return;
    const old = look.tags[editingIndex];
    look.tags[editingIndex] = Object.assign({}, old, currentTag(), { hidden: false });
    previewDirty = false;
  }
  $('pieceSel').addEventListener('change', () => editPiece(+$('pieceSel').value));
  $('pieceP').addEventListener('click', () => { const n = look.tags.length; if (!n) return; const cur = editingIndex === null ? 0 : editingIndex; editPiece((cur - 1 + n) % n); });
  $('pieceN').addEventListener('click', () => { const n = look.tags.length; if (!n) return; const cur = editingIndex === null ? -1 : editingIndex; editPiece((cur + 1) % n); });

  function updateHint(k) {
    if (typeof texPrevSoon === 'function') texPrevSoon();
    const v = fieldInput(k).value.trim(); const el = fieldHint(k);
    el.classList.remove('warn');
    if (!v) { el.textContent = ''; return; }
    if (isRawHash(v)) {
      const n = nameOf(v);
      if (n) el.textContent = '= ' + n; else { el.textContent = hex8(toHash(v)) + ' · ' + t('unknown'); el.classList.add('warn'); }
    } else el.textContent = hex8(toHash(v));
  }

  // --- smart texture matching ---
  function startsWithList(k, prefix, limit) {
    const lw = lower(k), out = [];
    for (let i = 0; i < lw.length && out.length < (limit || 60); i++) if (lw[i].startsWith(prefix)) out.push(LISTS[k][i]);
    return out;
  }
  function suggestAlbedos(drawable) {
    let d = pretty(drawable).toLowerCase(); if (!d || isRawHash(d)) return [];
    let res = startsWithList('albedo', d + '_');
    let parts = d.split('_');
    while (!res.length && parts.length > 2) { parts.pop(); res = startsWithList('albedo', parts.join('_') + '_'); }
    return res;
  }
  function suggestFromAlbedo(albedo, k, sufs) {
    const a = pretty(albedo).toLowerCase(); if (!a.endsWith('_ab')) return [];
    const base = a.slice(0, -3), lw = lower(k), out = [];
    const tryAdd = (name) => { const i = lw.indexOf(name); if (i !== -1 && out.indexOf(LISTS[k][i]) === -1) out.push(LISTS[k][i]); };
    sufs.forEach((s) => tryAdd(base + s));
    const m = base.match(/^(.*_c\d+)_(\d+)$/);
    if (m) sufs.forEach((s) => tryAdd(m[1] + '_000' + s));
    const pre = base.replace(/_c\d+_\d+$/, '');
    startsWithList(k, pre + '_', 40).forEach((n) => { if (out.indexOf(n) === -1) out.push(n); });
    return out;
  }
  // --- texturas que os NPCs usam (catálogo da Loja NPC) / textures NPCs use (NPC shop catalog) ---
  let TEXV = 0, TEXI = { v: -1, byD: new Map() };
  function texIndex() {
    if (TEXI.v === TEXV) return TEXI;
    TEXI = { v: TEXV, byD: new Map() };
    const P = (typeof cshop !== 'undefined' && cshop.data && cshop.data.pieces) || [];
    P.forEach((r) => { const d = r[2] >>> 0; let a = TEXI.byD.get(d); if (!a) TEXI.byD.set(d, a = []); a.push(r); });
    return TEXI;
  }
  function npcVariants(drawable) {
    const v = String(drawable || '').trim(); if (!v) return [];
    const d = toHash(v) >>> 0; if (!d) return [];
    return texIndex().byD.get(d) || [];
  }
  // texturas do guia que moram em um ped do servidor (ex.: cs_gloria) / guide textures that live in a server ped
  const FAB_SRC = new Map();
  FAB.estampas.forEach((f) => { if (f.src) FAB_SRC.set(toHash(f.albedo) >>> 0, { model: f.src, outfit: f.outfit || 0 }); });
  function npcSourceFor(drawable, albedo) {
    const a = toHash(String(albedo || '').trim()) >>> 0; if (!a) return null;
    if (FAB_SRC.has(a)) return FAB_SRC.get(a);
    const r = npcVariants(drawable).find((x) => (x[3] >>> 0) === a);
    if (!r || typeof cshop === 'undefined') return null;
    const model = cshop.data.models[r[10] - 1];
    return model ? { model, outfit: r[11] || 0 } : null;
  }
  const palLabel = (h) => { const p = PAL_BY_HASH.get(h >>> 0); return p ? (p.name || p.hash) : hex8(h); };
  function npcSugg(k) {
    const col = { albedo: 3, normal: 4, material: 5, palette: 6 }[k]; if (col === undefined) return [];
    const rows = npcVariants(fieldInput('drawable').value); if (!rows.length) return [];
    const a = toHash(fieldInput('albedo').value.trim()) >>> 0;
    const score = new Map();
    rows.forEach((r) => {
      const v = r[col] >>> 0; if (!v) return;
      const bonus = (k === 'normal' || k === 'material') && a && (r[3] >>> 0) === a ? 1000 : 1;
      score.set(v, (score.get(v) || 0) + bonus);
    });
    return [...score.entries()].sort((x, y) => y[1] - x[1]).map(([v]) => (k === 'palette' ? palLabel(v) : pretty(hex8(v))));
  }
  function suggestionsFor(k) {
    let base = [];
    if (k === 'albedo') base = suggestAlbedos(fieldInput('drawable').value);
    if (k === 'normal') base = suggestFromAlbedo(fieldInput('albedo').value, 'normal', ['_nm']);
    if (k === 'material') base = suggestFromAlbedo(fieldInput('albedo').value, 'material', ['_m']);
    const out = npcSugg(k);
    base.forEach((v) => { if (out.indexOf(v) === -1) out.push(v); });
    return out;
  }
  function autoFillFrom(k) {
    if (!$('autoFill').checked) return;
    if (k === 'drawable' && !fieldInput('albedo').value.trim()) {
      const a = suggestAlbedos(fieldInput('drawable').value)[0];
      if (a) { fieldInput('albedo').value = a; updateHint('albedo'); k = 'albedo'; }
    }
    if (k === 'albedo') {
      const n = suggestFromAlbedo(fieldInput('albedo').value, 'normal', ['_nm'])[0];
      const m = suggestFromAlbedo(fieldInput('albedo').value, 'material', ['_m'])[0];
      if (n) { fieldInput('normal').value = n; updateHint('normal'); }
      if (m) { fieldInput('material').value = m; updateHint('material'); }
    }
  }

  // --- autocomplete dropdown ---
  const ac = { el: $('ac'), key: null, items: [], sel: -1, gen: 0 };
  const acList = new VList($('acList'), (row, it, i) => {
    if (it.sug) row.classList.add('sug');
    if (i === ac.sel) row.classList.add('sel');
    let th = '';
    if (ac.key === 'albedo' || ac.key === 'normal') { const e = txFind(it.v); if (e) th = `<i class="acth" style="${txStyle(e, ac.key === 'albedo' ? 'ac' : null)}"></i>`; }
    else if (ac.key === 'material') { const e = txMat(it.v)[0]; if (e) th = `<i class="acth" style="${txStyle(e)}"></i>`; }
    row.innerHTML = `${th}<span class="nm">${esc(it.v)}</span>${it.npc ? '<span class="src">NPC</span>' : ''}`;
  }, (it) => pickAc(it.v));

  // typed = filtra pelo que foi digitado; aberto pelo foco/seta = mostra todas as sugestões
  // typed = filter by what was typed; opened by focus/arrow = show every suggestion
  function openAc(k, typed) {
    const input = fieldInput(k);
    const q = typed ? input.value.trim().toLowerCase().split(/\s+/).filter(Boolean) : [];
    const sugg = suggestionsFor(k);
    const fromNpc = new Set(npcSugg(k));
    const seen = new Set();
    const items = [];
    sugg.forEach((v) => { const lv = v.toLowerCase(); if (q.every((w) => lv.indexOf(w) !== -1)) { items.push({ v, sug: true, npc: fromNpc.has(v) }); seen.add(v); } });
    const lw = lower(k), src = LISTS[k];
    if (q.length || !items.length) {
      for (let i = 0; i < lw.length && items.length < 600; i++) {
        let ok = true; for (const w of q) if (lw[i].indexOf(w) === -1) { ok = false; break; }
        if (ok && !seen.has(src[i])) items.push({ v: src[i] });
      }
    }
    ac.key = k; ac.items = items; ac.sel = -1;
    if (!items.length) { closeAc(); return; }
    const r = input.getBoundingClientRect();
    const rowH = parseFloat(getComputedStyle(document.documentElement).fontSize) * 2.6;
    const h = Math.min(items.length * rowH + 2, rowH * 8);
    const below = window.innerHeight - r.bottom - 8;
    ac.el.style.left = r.left + 'px';
    ac.el.style.width = Math.max(r.width, 280) + 'px';
    ac.el.style.height = h + 'px';
    ac.el.style.top = (below >= h ? r.bottom + 4 : r.top - h - 4) + 'px';
    ac.el.hidden = false;
    acList.set(items);
  }
  function closeAc() { ac.el.hidden = true; ac.key = null; ac.gen++; }
  function pickAc(v) {
    const k = ac.key; if (!k) return;
    fieldInput(k).value = v; updateHint(k); closeAc();
    autoFillFrom(k);
    if (k === 'palette') renderPalStrip();
    if (k === 'drawable' || k === 'albedo') renderVars();
    livePreview();
  }

  FIELDS.forEach((k) => {
    const input = fieldInput(k);
    const run = debounce((gen) => { updateHint(k); if (gen === ac.gen && document.activeElement === input) openAc(k, true); if (k === 'palette') renderPalStrip(); if (k === 'drawable' || k === 'albedo') renderVars(); }, 70);
    const ddb = $$('.mfield[data-k="' + k + '"] .ddb')[0];
    if (ddb) {
      ddb.addEventListener('mousedown', (e) => e.preventDefault());
      ddb.addEventListener('click', () => { if (ac.key === k && !ac.el.hidden) { closeAc(); return; } input.focus(); openAc(k); });
    }
    input.addEventListener('input', () => run(++ac.gen));
    input.addEventListener('focus', () => openAc(k));
    input.addEventListener('blur', () => setTimeout(() => { if (ac.key === k && !ac.el.matches(':hover')) closeAc(); }, 150));
    input.addEventListener('keydown', (e) => {
      if (ac.el.hidden || ac.key !== k) { if (e.key === 'Enter') applyMeta(); return; }
      if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
        e.preventDefault();
        ac.sel = Math.max(0, Math.min(ac.items.length - 1, ac.sel + (e.key === 'ArrowDown' ? 1 : -1)));
        const rowH = acList.rowH, el = acList.el;
        if (ac.sel * rowH < el.scrollTop) el.scrollTop = ac.sel * rowH;
        if ((ac.sel + 1) * rowH > el.scrollTop + el.clientHeight) el.scrollTop = (ac.sel + 1) * rowH - el.clientHeight;
        acList.refresh();
      } else if (e.key === 'Enter') {
        e.preventDefault();
        if (ac.sel >= 0) pickAc(ac.items[ac.sel].v); else { closeAc(); autoFillFrom(k); livePreview(); }
      } else if (e.key === 'Escape') { e.stopPropagation(); closeAc(); }
    });
  });

  // --- tints & palette ---
  function setTint(i, v, silent) {
    v = Math.max(0, Math.min(255, parseInt(v, 10) || 0));
    const row = $$('#metaTints .tint[data-i="' + i + '"]')[0];
    $$('input', row).forEach((inp) => { inp.value = v; if (inp.type === 'range') paintRange(inp); });
    if (!silent) {
      // tints do nothing without a palette: fill the generic one the first time a tint is touched
      if (!fieldInput('palette').value.trim()) {
        fieldInput('palette').value = 'metaped_tint_generic'; updateHint('palette'); renderPalStrip();
        toast(t('t_pal_auto'));
      }
      renderPalMarker(); livePreview();
    }
  }
  $$('#metaTints .tint').forEach((row) => {
    const i = +row.dataset.i;
    $$('input', row).forEach((inp) => inp.addEventListener('input', () => setTint(i, inp.value)));
    $$('.tpick', row)[0].addEventListener('click', () => {
      activeTint = i;
      $$('#metaTints .tpick').forEach((b) => b.classList.toggle('active', b === $$('.tpick', row)[0]));
      renderPalMarker();
    });
  });
  function currentPalette() { return PAL_BY_HASH.get(toHash(fieldInput('palette').value)) || null; }
  function renderPalStrip() {
    const p = currentPalette(), el = $('palStrip');
    if (!p || !p.colors) { el.innerHTML = ''; return; }
    el.innerHTML = p.colors.map((c, i) => `<i style="background:#${c}" data-i="${i}"></i>`).join('') + '<span class="mk"></span>';
    renderPalMarker();
  }
  function renderPalMarker() {
    const p = currentPalette(), mk = $$('#palStrip .mk')[0]; if (!p || !p.colors || !mk) return;
    const v = +$$('#metaTints .tint[data-i="' + activeTint + '"] input[type=number]')[0].value || 0;
    mk.style.left = (Math.min(v, p.colors.length - 1) / p.colors.length * 100) + '%';
  }
  $('palStrip').addEventListener('click', (e) => { const c = e.target.closest('i'); if (c) setTint(activeTint, +c.dataset.i); });

  const sendPreview = throttle((tag) => { post('previewTag', tag); }, 70);
  let lastDonor = '';
  function livePreview() {
    if (!$('livePreview').checked) return;
    const tag = currentTag(); if (!tag.drawable) return;
    previewDirty = true;
    const dk = tag.srcModel ? tag.srcModel + '#' + tag.srcOutfit : '';
    if (dk && dk !== lastDonor) {
      lastDonor = dk;
      post('donor', { model: tag.srcModel, outfit: tag.srcOutfit }).then(() => sendPreview(currentTag()));
      return;
    }
    sendPreview(tag);
  }

  // --- variações dos NPCs (mesmo drawable) / NPC variations (same drawable) ---
  let varList = [];
  const shortTex = (v) => { const s = pretty(v); return s.length > 46 ? '…' + s.slice(-45) : s; };
  const renderVars = debounce(() => {
    const box = $('varList'); if (!box || typeof cshop === 'undefined') return;
    const d = fieldInput('drawable').value.trim();
    varList = [];
    if (!cshop.data || !(cshop.data.pieces || []).length) {
      $('varInfo').textContent = '';
      box.innerHTML = `<div class="empty">${esc(cshop.loading ? t('t_busy') : t('vars_nocat'))}</div>`;
      ensureCatalog();
      return;
    }
    if (!d) { $('varInfo').textContent = ''; box.innerHTML = `<div class="empty">${esc(t('vars_pick'))}</div>`; return; }
    const seen = new Set();
    npcVariants(d).forEach((r) => {
      const key = [r[3], r[4], r[5], r[6], r[7], r[8], r[9]].join(':');
      if (!seen.has(key)) { seen.add(key); varList.push(r); }
    });
    $('varInfo').textContent = varList.length ? t('vars_count', { n: varList.length }) : '';
    if (!varList.length) { box.innerHTML = `<div class="empty">${esc(t('vars_none'))}</div>`; return; }
    const cur = currentTag();
    box.innerHTML = varList.slice(0, 160).map((r, i) => {
      const tg = rowTag(r);
      const on = toHash(tg.albedo) === toHash(cur.albedo) && (toHash(tg.palette) >>> 0) === (toHash(cur.palette || '') >>> 0) && tg.tint0 === cur.tint0 && tg.tint1 === cur.tint1 && tg.tint2 === cur.tint2;
      return `<button class="var${on ? ' on' : ''}" data-vi="${i}" title="${esc(pretty(tg.albedo))}"><div class="row gap tight">${txFind(tg.albedo) ? `<i class="vth" style="${txStyle(txFind(tg.albedo), 'ac')}"></i>` : ''}<div class="swatches">${swatches(tg)}</div></div><span class="nm">${esc(shortTex(tg.albedo))}</span><small>${esc(tg.srcModel)} · #${tg.srcOutfit}${tg.palette ? ' · ' + esc(tg.palette) : ''}</small></button>`;
    }).join('');
  }, 120);
  $('varList').addEventListener('click', (e) => {
    const b = e.target.closest('[data-vi]'); if (!b) return;
    const r = varList[+b.dataset.vi]; if (!r) return;
    const tg = rowTag(r);
    ['albedo', 'normal', 'material', 'palette'].forEach((k) => { fieldInput(k).value = tg[k] || ''; updateHint(k); });
    [0, 1, 2].forEach((i) => setTint(i, tg['tint' + i] || 0, true));
    renderPalStrip(); renderPalMarker();
    $$('#varList .var').forEach((x) => x.classList.toggle('on', x === b));
    const was = $('livePreview').checked;
    if (!was) { $('livePreview').checked = true; livePreview(); $('livePreview').checked = false; } else livePreview();
  });

  function applyMeta() {
    const tag = currentTag();
    if (!tag.drawable) { toast(t('t_need_drawable'), true); return; }
    snapshot();
    previewDirty = false;
    if (editingIndex !== null && look.tags[editingIndex]) {
      const old = look.tags[editingIndex];
      const moved = toHash(old.drawable) !== toHash(tag.drawable);
      const nt = Object.assign({}, old, tag, { hidden: false });
      if (moved) delete nt.category; // a different drawable may live in another category
      delete nt.bad;
      look.tags[editingIndex] = nt;
      renderLook();
      wearTags([nt], moved && old.category && !old.hidden ? [old.category] : [], t('t_updated')).then(() => { renderLook(); updateMetaMode(); });
    } else {
      look.tags.push(tag);
      editingIndex = look.tags.length - 1;
      renderLook();
      wearTags([tag], [], t('t_applied')).then(() => { renderLook(); updateMetaMode(); });
    }
  }
  $('metaApply').addEventListener('click', applyMeta);
  $('metaClear').addEventListener('click', () => {
    const was = editingIndex !== null ? look.tags[editingIndex] : null;
    editingIndex = null; updateMetaMode();
    loadTag({}); renderLook();
    if (previewDirty) {
      previewDirty = false;
      // put the real piece back over the preview; a preview of a new piece needs the full rebuild
      if (was && !was.hidden && toHash(was.drawable)) wearTags([was], []); else rebuild();
    }
  });
  $('metaCopy').addEventListener('click', () => { const tag = currentTag(); if (tag.drawable) copyText(itemXml(tag)); });

  // --- Codex XML list ---
  function parseItems(text) {
    const out = [];
    const read = (block, tag) => { const m = block.match(new RegExp('<' + tag + '>([^<]*)</' + tag + '>', 'i')); return m ? m[1].trim() : ''; };
    const attr = (block, tag) => { const m = block.match(new RegExp('<' + tag + '\\s+value="([^"]*)"', 'i')); return m ? m[1] : ''; };
    const blocks = text.match(/<Item>[\s\S]*?<\/Item>/gi) || [];
    blocks.forEach((b) => {
      const tag = { drawable: read(b, 'drawable'), albedo: read(b, 'albedo'), normal: read(b, 'normal'), material: fixMat(read(b, 'material')), palette: read(b, 'palette'),
        tint0: parseInt(attr(b, 'tint0'), 10) || 0, tint1: parseInt(attr(b, 'tint1'), 10) || 0, tint2: parseInt(attr(b, 'tint2'), 10) || 0 };
      if (tag.drawable) out.push(tag);
    });
    return out;
  }
  $('xmlInput').addEventListener('input', debounce(() => {
    learnCodex($('xmlInput').value, true);
    const n = parseItems($('xmlInput').value).length;
    $('xmlInfo').textContent = $('xmlInput').value.trim() ? t('xml_found', { n }) : '';
  }, 150));
  $('xmlApply').addEventListener('click', () => {
    const items = parseItems($('xmlInput').value).slice(0, 200);
    if (!items.length) { toast(t('t_xml_empty'), true); return; }
    snapshot();
    commitEditing();
    const first = look.tags.length;
    items.forEach((i) => look.tags.push(i));
    wearTags(items, [], t('t_list', { n: items.length })).then(() => { editingIndex = first; loadTag(look.tags[first]); updateMetaMode(); renderLook(); });
  });
  $('xmlEdit').addEventListener('click', () => {
    const it = parseItems($('xmlInput').value)[0];
    if (!it) { toast(t('t_no_item'), true); return; }
    commitEditing();
    editingIndex = null; updateMetaMode(); loadTag(it); livePreview();
    $('metaMode').scrollIntoView({ behavior: 'smooth', block: 'start' });
  });
  $('xmlClear').addEventListener('click', () => { $('xmlInput').value = ''; $('xmlInfo').textContent = ''; });

  // --- ensinar nomes do Codex (cole qualquer arquivo do Codex: o editor guarda os nomes prefixo_0xHASH) ---
  $('codexLearn').addEventListener('click', () => {
    const n = learnCodex($('codexIn').value, true);
    toast(n ? t('t_codex_learned', { n }) : t('t_codex_none'), !n);
    $('codexIn').value = '';
  });

  // --- aplicar direto (Roupas): <Item>, código GPE1 ou nome/hash do drawable ---
  function quickApply() {
    const v = $('quickIn').value.trim(); if (!v) return;
    learnCodex(v, true);
    if (/<Item>/i.test(v)) { $('xmlInput').value = v; $('xmlApply').click(); }
    else if (/^GPE1:/i.test(v)) { $('importCode').value = v; $('importBtn').click(); }
    else {
      commitEditing(); editingIndex = null; updateMetaMode();
      loadTag({ drawable: v.split(/\s+/)[0] });
      autoFillFrom('drawable');
      setTimeout(applyMeta, 60);
    }
    $('quickIn').value = '';
  }
  $('quickGo').addEventListener('click', quickApply);
  $('quickIn').addEventListener('keydown', (e) => { e.stopPropagation(); if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); quickApply(); } });

  // --- biblioteca de materiais (Metatag): da equipe, do config e os usados no look / NPC ---
  let CFG_MATS = [];
  function matChip(h, label, kind) {
    return `<button class="chip mat" data-m="${esc(hex8(h))}" data-k="${kind}" title="${esc(pretty(hex8(h)))}">${esc(label)}${kind === 'team' ? '<span class="x" data-del="1">×</span>' : ''}</button>`;
  }
  function renderMats() {
    const team = Object.keys(NAMES).filter((k) => k.indexOf('mat:') === 0).map((k) => [toHash(k.slice(4)), NAMES[k]]);
    const cfg = (CFG_MATS || []).map((m) => [toHash(m.material || m.hash || m[0]), (m.label && (m.label[lang] || m.label.pt || m.label.en)) || m.name || m[1] || '?']).filter((x) => x[0]);
    $('matTeam').innerHTML = cfg.map((x) => matChip(x[0], x[1], 'cfg')).join('') + team.map((x) => matChip(x[0], x[1], 'team')).join('') || `<span class="hint">${esc(t('mat_none'))}</span>`;
    const seen = new Map();
    const add = (tg) => { const h = toHash(tg.material); if (h && !seen.has(h)) seen.set(h, (tg.category ? catName(tg.category, tg.drawable) + ' · ' : '') + pieceTitle(tg)); };
    look.tags.forEach(add);
    (typeof npc !== 'undefined' && npc ? npc.pieces : []).forEach((pc) => add(pc.tag));
    $('matLook').innerHTML = Array.from(seen.entries()).slice(0, 60).map((x) => matChip(x[0], x[1], 'look')).join('') || `<span class="hint">${esc(t('mat_none'))}</span>`;
  }
  function useMat(h) {
    const f = fieldInput('material'); if (!f) return;
    f.value = pretty(hex8(h)); updateHint('material');
    if (!fieldInput('drawable').value.trim()) { toast(t('t_mat_need'), true); return; }
    applyMeta(); toast(t('t_mat_applied'));
  }
  ['matTeam', 'matLook'].forEach((id) => $(id).addEventListener('click', (e) => {
    const b = e.target.closest('.chip.mat'); if (!b) return;
    if (e.target.closest('[data-del]')) { setName('mat', b.dataset.m, '', ''); return; }
    useMat(toHash(b.dataset.m));
  }));
  $('matSave').addEventListener('click', () => {
    const m = fieldInput('material').value.trim(), nm = $('matName').value.trim();
    if (!toHash(m) || !nm) { toast(t('t_mat_need_name'), true); return; }
    setName('mat', m, '', nm); $('matName').value = '';
  });
  $('matCard').addEventListener('toggle', () => { if ($('matCard').open) renderMats(); });

  // --- tradutor de hash / hash translator ---
  // Aceita nome, 0xHASH, HASH sem 0x, decimal (com sinal), nome_0xHASH do Codex e até linhas de XML coladas.
  // Diz o que o código é (drawable, albedo, material, paleta, ped, roupa da loja, categoria) e o nome certo.
  let HKIND = null;
  function hashKinds() {
    if (HKIND) return HKIND;
    HKIND = new Map();
    const put = (h, k) => { h = h >>> 0; if (!h) return; const a = HKIND.get(h); if (!a) HKIND.set(h, [k]); else if (a.indexOf(k) === -1) a.push(k); };
    DATA.drawables.forEach((n) => put(joaat(n), 'drawable'));
    DATA.albedos.forEach((n) => put(joaat(n), 'albedo'));
    DATA.normals.forEach((n) => put(joaat(n), 'normal'));
    MAT_NAMES.forEach((n) => put(joaat(n), 'material'));
    DATA.materials.forEach((n) => put(joaat(n), 'mattex'));
    DATA.peds.forEach((p) => put(joaat(p[0]), 'ped'));
    DATA.palettes.forEach((p) => put(parseInt(p.hash, 16), 'palette'));
    DATA.shop.forEach((x) => put(parseInt(x[0], 16), 'shop'));
    CAT_BY_HASH.forEach((v, h) => put(h, 'cat'));
    MATDB.forEach((r) => put(toHash(r[0]), 'material'));
    FAB.estampas.forEach((f) => put(toHash(f.albedo), 'albedo'));
    FAB.tecidos.forEach((f) => put(toHash(f.material), 'material'));
    return HKIND;
  }
  const HSKIP = new Set(['item', 'items', 'drawable', 'albedo', 'normal', 'material', 'palette', 'tint0', 'tint1', 'tint2', 'value', 'probability', 'name', 'itemtype', 'true', 'false', 'null']);
  function hashToken(v) {
    v = String(v).trim();
    if (/^[0-9a-f]{8}$/i.test(v) && /[a-f]/i.test(v)) return parseInt(v, 16) >>> 0; // hash sem 0x (como na loja)
    return toHash(v);
  }
  function hashRow(v) {
    const h = hashToken(v);
    if (!h) return '';
    const name = dict().get(h) || codexOf(hex8(h)) || null;
    const kinds = hashKinds().get(h) || [];
    const isCodex = name && /_0x[0-9a-f]{8}$/i.test(name);
    const fabT = FAB.tecidos.find((f) => (toHash(f.material) >>> 0) === h);
    const fabE = FAB.estampas.find((f) => (toHash(f.albedo) >>> 0) === h);
    const db = MATDB.find((r) => (toHash(r[0]) >>> 0) === h);
    const signed = h > 0x7FFFFFFF ? h - 0x100000000 : h;
    const typed = !isRawHash(v) && !/^[0-9a-f]{8}$/i.test(v);
    let main;
    if (name && !isCodex) main = `<b>${esc(name.toLowerCase())}</b>`;
    else if (isCodex) main = `<b>${esc(name)}</b> <em>${esc(t('hk_noname'))}</em>`;
    else if (typed) main = `<b>${esc(v.toLowerCase())}</b>${kinds.length ? '' : ' <em>' + esc(t('hk_typed')) + '</em>'}`;
    else main = `<em class="warn">${esc(t('hk_none'))}</em>`;
    const badges = kinds.map((k) => `<span class="hk">${esc(t('hk_' + k))}</span>`).join('');
    const extra = [];
    if (fabT) extra.push(t('hk_fabric', { n: (fabT.name[lang] || fabT.name.pt) }));
    if (fabE) extra.push(t('hk_print', { n: (fabE.name[lang] || fabE.name.pt) }));
    if (db) extra.push(t('hk_used', { t: t('fab_t_' + db[3]), n: db[1], p: db[2] }));
    const copyName = name || (typed ? v.toLowerCase() : hex8(h));
    return `<div class="hrow"><div class="hl">${esc(v)} → ${main} ${badges}<button class="hcopy" data-c="${esc(copyName)}" title="${esc(t('copy'))}">⧉</button></div>` +
      `<div class="hs">${hex8(h)} · ${h} · ${signed}${extra.length ? ' · ' + esc(extra.join(' · ')) : ''}</div></div>`;
  }
  $('hashIn').addEventListener('input', debounce(() => {
    const txt = $('hashIn').value;
    const toks = (txt.match(/[A-Za-z0-9_]+_0x[0-9A-Fa-f]{8}|0x[0-9A-Fa-f]{1,8}|-?\d{4,}|[A-Za-z0-9_]{3,}/g) || [])
      .filter((x) => !HSKIP.has(x.toLowerCase()));
    const seen = new Set(), list = [];
    toks.forEach((x) => { const k = x.toLowerCase(); if (!seen.has(k)) { seen.add(k); list.push(x); } });
    $('hashOut').innerHTML = list.slice(0, 60).map(hashRow).join('');
  }, 150));
  $('hashIn').addEventListener('keydown', (e) => e.stopPropagation());
  $('hashOut').addEventListener('click', (e) => { const b = e.target.closest('.hcopy'); if (b) copyText(b.dataset.c); });

  // ------------------------------------------------------------------------
  // LOOK page
  // ------------------------------------------------------------------------
  function swatches(tag) {
    const p = PAL_BY_HASH.get(toHash(tag.palette));
    return [0, 1, 2].map((i) => {
      const v = tag['tint' + i] || 0;
      const c = p && p.colors ? '#' + p.colors[Math.min(v, p.colors.length - 1)] : 'hsl(' + (v * 1.4) + ',30%,' + (30 + v / 8) + '%)';
      return `<i style="background:${c}" title="tint${i}: ${v}"></i>`;
    }).join('');
  }
  function renderLook() {
    const box = $('lookItems');
    renderPieceSel();
    if (typeof buildExpr === 'function' && $('moodSel').options.length) buildExpr();
    if (!look.tags.length && !look.shop.length) { box.innerHTML = `<div class="empty">${esc(t('no_items'))}</div>`; renderExport(); renderPedHeader(); return; }
    let html = '';
    look.tags.forEach((tag, i) => {
      html += `<div class="item${tag.hidden ? ' off' : ''}${editingIndex === i ? ' editing' : ''}" data-i="${i}">
        <div class="swatches">${swatches(tag)}</div>
        <div class="info"><b>${tag.category ? '<span class="cat">' + esc(catName(tag.category, tag.drawable)) + '</span>' : ''}<span class="ttl">${esc(pieceTitle(tag))}</span></b><span>${tag.bad ? '<em class="bad">' + esc(t('bad_piece')) + '</em> · ' : ''}${esc((tag.src ? tag.src + ' · ' : '') + (pretty(tag.albedo) || '—'))}</span></div>
        <div class="acts">
          <button class="ibtn sm" data-a="rename" data-tip="tip_rename">${ICON.rename}</button>
          <button class="ibtn sm" data-a="edit" data-tip="tip_edit">${ICON.edit}</button>
          <button class="ibtn sm" data-a="toggle" data-tip="tip_toggle">${ICON.eye}</button>
          <button class="ibtn sm danger" data-a="del" data-tip="tip_remove">${ICON.trash}</button>
        </div></div>`;
    });
    look.shop.forEach((o, i) => {
      html += `<div class="item" data-s="${i}">
        ${o.palette ? '<div class="swatches">' + swatches(o) + '</div>' : ''}
        <div class="info"><b><span class="ttl">${esc(shopTitle(o))}</span></b><span>${esc(t('shop_item'))}${o.category ? ' · ' + esc(catLabel(o.category)) : ''}</span></div>
        <div class="acts">
          <button class="ibtn sm" data-a="srename" data-tip="tip_rename">${ICON.rename}</button>
          <button class="ibtn sm" data-a="sedit" data-tip="tip_edit">${ICON.edit}</button>
          <button class="ibtn sm danger" data-a="sdel" data-tip="tip_remove">${ICON.trash}</button>
        </div></div>`;
    });
    box.innerHTML = html;
    renderExport(); renderPedHeader();
  }
  $('lookItems').addEventListener('click', (e) => {
    const b = e.target.closest('button[data-a]'); if (!b) return;
    const item = b.closest('.item');
    const a = b.dataset.a;
    if (a === 'sedit') { selectShop(look.shop[+item.dataset.s]); showTab('clothes'); return; }
    if (a === 'rename') { const tg = look.tags[+item.dataset.i]; startRename(item, 'piece', tg.drawable, tg.category, pieceTitle(tg)); return; }
    if (a === 'srename') { const o = look.shop[+item.dataset.s]; startRename(item, 'shop', o.hash, o.category, shopTitle(o)); return; }
    if (a === 'edit') {
      editPiece(+item.dataset.i); showTab('meta');
      return;
    }
    snapshot();
    if (a === 'toggle') {
      const tg = look.tags[+item.dataset.i]; tg.hidden = !tg.hidden; if (!tg.hidden) delete tg.bad;
      renderLook();
      (tg.hidden ? takeOff(tg) : wearTags([tg], [])).then((r) => { if (r && r.ok === false && tg.hidden) tg.hidden = false; renderLook(); });
      return;
    }
    if (a === 'del') {
      const i = +item.dataset.i; const tg = look.tags.splice(i, 1)[0];
      if (editingIndex === i) { editingIndex = null; updateMetaMode(); } else if (editingIndex !== null && editingIndex > i) editingIndex--;
      renderLook();
      (tg && !tg.hidden ? takeOff(tg, t('t_removed')) : Promise.resolve(toast(t('t_removed')))).then((r) => { if (r && r.ok === false && tg) look.tags.splice(i, 0, tg); renderLook(); });
      return;
    }
    if (a === 'sdel') { const o = look.shop.splice(+item.dataset.s, 1)[0]; if (o === shopSel) selectShop(null); }
    renderLook();
    rebuild(t('t_removed'));
  });

  $('lookRead').addEventListener('click', () => {
    post('readPed').then((res) => {
      if (!res.ok) { toast(t('t_err', { e: res.err || '?' }), true); return; }
      snapshot();
      onPedInfo(res);
      look.model = nameOf(res.model) || res.model;
      look.undressed = true;
      look.shop = [];
      look.tags = (res.tags || []).map((tg) => ({
        drawable: pretty(tg.drawable), albedo: pretty(tg.albedo),
        normal: toHash(tg.normal) ? pretty(tg.normal) : '', material: toHash(tg.material) ? pretty(tg.material) : '',
        palette: toHash(tg.palette) ? pretty(tg.palette) : '', tint0: tg.tint0 || 0, tint1: tg.tint1 || 0, tint2: tg.tint2 || 0
      }));
      renderLook();
      toast(t('t_read', { n: look.tags.length }));
    });
  });

  // --- hash sem nome -> nome no formato do Codex que gera o MESMO hash (o Codex hasheia o texto) ---
  // --- unnamed hash -> Codex-style name that hashes back to the SAME value (Codex hashes the text) ---
  function jcsStep(h, c) { h = (h + c) >>> 0; h = (h + (h << 10)) >>> 0; return (h ^ (h >>> 6)) >>> 0; }
  function joaatCS(s) {
    let h = 0;
    for (let i = 0; i < s.length; i++) h = jcsStep(h, s.charCodeAt(i));
    h = (h + (h << 3)) >>> 0; h = (h ^ (h >>> 11)) >>> 0; return (h + (h << 15)) >>> 0;
  }
  function jcsUnstep(h, c) {
    let x = h;
    for (let k = 0; k < 6; k++) x = (h ^ (x >>> 6)) >>> 0;
    return (Math.imul(x, 0xC00FFC01) - c) >>> 0;
  }
  const NICK = new Map();
  let NICK_F = null;
  const NICK_A = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
  function codexNick(H) {
    H = H >>> 0;
    if (!H) return '';
    if (NICK.has(H)) return NICK.get(H);
    const suf = '_0x' + H.toString(16).toUpperCase().padStart(8, '0');
    let T = Math.imul(H, 0x3FFF8001) >>> 0;
    T = (T ^ (T >>> 11) ^ (T >>> 22)) >>> 0;
    T = Math.imul(T, 0x38E38E39) >>> 0;
    for (let i = suf.length - 1; i >= 0; i--) T = jcsUnstep(T, suf.charCodeAt(i));
    if (!NICK_F) {
      NICK_F = new Map();
      for (let a = 0; a < 52; a++) {
        const ha = jcsStep(0, NICK_A.charCodeAt(a));
        for (let b = 0; b < 52; b++) {
          const hb = jcsStep(ha, NICK_A.charCodeAt(b));
          for (let c = 0; c < 52; c++) {
            const hc = jcsStep(hb, NICK_A.charCodeAt(c));
            if (!NICK_F.has(hc)) NICK_F.set(hc, NICK_A[a] + NICK_A[b] + NICK_A[c]);
          }
        }
      }
    }
    for (let g = 0; g < 52; g++) {
      const hg = jcsUnstep(T, NICK_A.charCodeAt(g));
      for (let f = 0; f < 52; f++) {
        const hf = jcsUnstep(hg, NICK_A.charCodeAt(f));
        for (let e = 0; e < 52; e++) {
          const he = jcsUnstep(hf, NICK_A.charCodeAt(e));
          for (let d = 0; d < 52; d++) {
            const hd = jcsUnstep(he, NICK_A.charCodeAt(d));
            const pre = NICK_F.get(hd);
            if (pre) {
              const s = pre + NICK_A[d] + NICK_A[e] + NICK_A[f] + NICK_A[g] + suf;
              if (joaatCS(s) === H) { NICK.set(H, s); return s; }
            }
          }
        }
      }
    }
    return hex8(H);
  }

  // --- export ---
  let expFmt = 'xml';
  // XML igual ao Codex: recuo do Codex, nomes em minúsculo, hash sem nome no formato do Codex quando o editor já aprendeu
  let xmlIndent = store.get('gpe_xml_indent', 4);
  let xmlUnknown = 0;
  function xmlVal(x) {
    if (!x) return '';
    const s0 = String(x).trim();
    if (!s0) return '';
    const h = toHash(s0);
    if (!h) return '';
    const s = String(pretty(s0)).trim();
    // nome do Codex (prefixo_0xHASH): so vale se o texto gerar o mesmo hash / Codex name only if the text hashes back
    if (/_0x[0-9a-f]{8}$/i.test(s)) return joaatCS(s) === h ? s : codexNick(h);
    // hash puro: o Codex hashearia o texto "0x..." e geraria outra peca -> nome do Codex certo
    // raw hash: Codex would hash the text "0x..." into another item -> proper Codex name
    if (/^0x[0-9a-f]+$/i.test(s) || /^-?\d+$/.test(s)) { xmlUnknown++; return codexNick(h); }
    const low = s.toLowerCase();
    return joaat(low) === h ? low : codexNick(h);
  }
  function itemXml(tag, ind) {
    const b = ' '.repeat(ind == null ? xmlIndent : ind), c = b + '  ';
    const el = (n, x) => { const v = xmlVal(x); return v ? `${c}<${n}>${esc(v)}</${n}>` : `${c}<${n} />`; };
    return [b + '<Item>', el('drawable', tag.drawable), el('albedo', tag.albedo), el('normal', tag.normal), el('material', tag.material), el('palette', tag.palette),
      `${c}<tint0 value="${tag.tint0 || 0}" />`, `${c}<tint1 value="${tag.tint1 || 0}" />`, `${c}<tint2 value="${tag.tint2 || 0}" />`, `${c}<probability value="255" />`, b + '</Item>'].join('\n');
  }
  function lookCode(l) { return 'GPE1:' + btoa(unescape(encodeURIComponent(JSON.stringify(l)))); }
  function parseCode(code) {
    code = String(code || '').trim();
    if (code.indexOf('GPE1:') !== 0) return null;
    try {
      const l = JSON.parse(decodeURIComponent(escape(atob(code.slice(5)))));
      if (!l || !Array.isArray(l.tags)) return null;
      return normalizeLook(l);
    } catch (e) { return null; }
  }
  function renderExport() {
    let out = '';
    const tags = look.tags.filter((x) => !x.hidden);
    xmlUnknown = 0;
    if (expFmt === 'xml') {
      out = tags.map((tg) => {
        let x = itemXml(tg);
        const f = look.hatFit;
        if (f && toHash(f.drawable) === toHash(tg.drawable)) {
          x += `\n<!-- GPE hatfit: bone=${f.bone} pos=${f.x},${f.y},${f.z} rot=${f.rx},${f.ry},${f.rz} (chapéu ajustado no editor: refazer no Blender com estes números) -->`;
        }
        return x;
      }).join('\n');
      if (look.shop.length) out += (out ? '\n' : '') + '<!-- shop items: ' + look.shop.map(shopName).join(', ') + ' -->';
    } else if (expFmt === 'code') out = lookCode(look);
    else if (expFmt === 'json') out = JSON.stringify(look, null, 2);
    else if (expFmt === 'lua') {
      const q = (s) => '"' + String(s || '').replace(/"/g, '\\"') + '"';
      out = 'local look = {\n  model = ' + q(pretty(look.model)) + ',\n  outfit = ' + (look.outfit || 0) + ',\n  undressed = ' + !!look.undressed + ',\n  tags = {\n' +
        tags.map((x) => '    { drawable = ' + q(pretty(x.drawable)) + ', albedo = ' + q(pretty(x.albedo)) + ', normal = ' + q(pretty(x.normal)) + ', material = ' + q(pretty(x.material)) +
          ', palette = ' + q(pretty(x.palette)) + ', tint0 = ' + (x.tint0 || 0) + ', tint1 = ' + (x.tint1 || 0) + ', tint2 = ' + (x.tint2 || 0) + ' },').join('\n') +
        '\n  },\n  shop = {\n' + look.shop.map((o) => '    { hash = ' + q(shopName(o)) + ', category = ' + q(o.category) + ', palette = ' + q(pretty(o.palette)) + ', tint0 = ' + (o.tint0 || 0) + ', tint1 = ' + (o.tint1 || 0) + ', tint2 = ' + (o.tint2 || 0) + ' },').join('\n') + '\n  },\n' +
        '  face = { ' + Object.keys(look.face).filter((k) => look.face[k]).map((k) => '[' + hex8(+k) + '] = ' + (+look.face[k]).toFixed(3)).join(', ') + ' },\n}';
    } else if (expFmt === 'face') {
      const keys = Object.keys(look.face).filter((k) => Math.abs(look.face[k]) > 0.0005);
      out = keys.length ? keys.map((k) => { const f = FACE_BY_ID[k]; return hex8(+k) + '  ' + (+look.face[k]).toFixed(3) + (f ? '   -- ' + f : ''); }).join('\n') : '';
    }
    $('expOut').value = out;
    const w = $('expWarn');
    if (w) { w.textContent = expFmt === 'xml' && xmlUnknown ? t('exp_unknown', { n: xmlUnknown }) : ''; w.classList.toggle('warn', expFmt === 'xml' && xmlUnknown > 0); }
    const xi = $('xmlIndentRow'); if (xi) xi.hidden = expFmt !== 'xml';
    renderBodyExport();
  }
  seg($('expFmt'), 'f', (f) => { expFmt = f; renderExport(); });
  $$('#xmlIndent button').forEach((b) => b.classList.toggle('active', +b.dataset.i === xmlIndent));
  $('xmlIndent').addEventListener('click', (e) => {
    const b = e.target.closest('button'); if (!b) return;
    xmlIndent = +b.dataset.i; store.set('gpe_xml_indent', xmlIndent);
    $$('#xmlIndent button').forEach((x) => x.classList.toggle('active', x === b)); renderExport();
  });
  $('expCopy').addEventListener('click', () => copyText($('expOut').value));

  // --- renaming pieces (the name is saved on the server, for the whole team) ---
  function refreshNames() {
    SHOP.forEach((x) => { if (x.baseLow === undefined) x.baseLow = x.low; const cn = customName('shop', x.hash); x.low = x.baseLow + (cn ? ' ' + cn.toLowerCase() : ''); });
    renderLook(); renderPieceSel();
    if (typeof renderNpc === 'function' && npc) renderNpc();
    shopList.refresh(); if (shopView === 'car') renderCar();
    if (shopSel) selectShop(shopSel);
    if ($('matCard') && $('matCard').open) renderMats();
  }
  function setName(kind, hash, category, name) {
    const k = nameKey(kind, hash);
    if (name) NAMES[k] = name; else delete NAMES[k];
    refreshNames();
    db('names_set', { kind, hash: hex8(toHash(hash)), name, category: category ? hex8(toHash(category)) : '' })
      .then((r) => { if (r.err !== 'guest') toast(!r.ok ? t('t_name_err') : name ? t('t_name_saved') : t('t_name_cleared'), !r.ok); });
  }
  function startRename(itemEl, kind, hash, category, current) {
    const ttl = itemEl && itemEl.querySelector('.ttl');
    if (!ttl || !toHash(hash) || itemEl.querySelector('input.rn')) return;
    const inp = document.createElement('input');
    inp.className = 'rn'; inp.type = 'text'; inp.maxLength = 80; inp.spellcheck = false;
    inp.value = customName(kind, hash); inp.placeholder = current;
    ttl.replaceWith(inp); inp.focus(); inp.select();
    let done = false;
    const finish = (save) => {
      if (done) return; done = true;
      const v = inp.value.trim();
      if (inp.isConnected) inp.replaceWith(ttl);
      if (save && v !== customName(kind, hash)) setName(kind, hash, category, v); else refreshNames();
    };
    inp.addEventListener('keydown', (e) => { e.stopPropagation(); if (e.key === 'Enter') finish(true); else if (e.key === 'Escape') finish(false); });
    inp.addEventListener('keyup', (e) => e.stopPropagation());
    inp.addEventListener('click', (e) => e.stopPropagation());
    inp.addEventListener('blur', () => finish(true));
  }
  function loadNames() { db('names_get').then((r) => { if (r.ok && r.names) { NAMES = r.names; refreshNames(); } }); }
  $('shopSelRename').addEventListener('click', () => { if (shopSel) startRename($('shopSel'), 'shop', shopSel.hash, shopSel.category, shopTitle(shopSel)); });

  // --- saved looks (on the server / database; shared looks are visible to the whole team) ---
  let saved = [];
  let savedOnServer = false;
  const localLooks = () => store.get('gpe_looks', []).map((x, i) => ({ id: 'local' + i, name: x.name, look: x.look, date: x.date, mine: true, local: true }));
  function renderSaved() {
    const box = $('savedList');
    if (!saved.length) { box.innerHTML = `<div class="empty">${esc(t('no_saved'))}</div>`; return; }
    box.innerHTML = saved.map((s, i) => {
      const l = s.look || { tags: [], shop: [] };
      const who = s.mine ? '' : ' · ' + esc(s.author || '?');
      return `<div class="item" data-i="${i}">
      <div class="info"><b>${esc(s.name)}${s.shared ? ' <span class="cat">' + esc(t('team')) + '</span>' : ''}</b><span>${esc(pretty(l.model))} · ${(l.tags || []).length + (l.shop || []).length}${who} · ${esc(s.date || '')}</span></div>
      <div class="acts">
        <button class="ibtn sm" data-a="load" data-tip="load">${ICON.load}</button>
        <button class="ibtn sm" data-a="copy" data-tip="copy">${ICON.edit}</button>
        ${s.mine ? `<button class="ibtn sm danger" data-a="del" data-tip="delete">${ICON.trash}</button>` : ''}
      </div></div>`;
    }).join('');
  }
  function loadLooks() {
    db('looks_list').then((r) => {
      if (!r.ok || !Array.isArray(r.looks)) { savedOnServer = false; saved = localLooks(); renderSaved(); return; }
      savedOnServer = true;
      saved = r.looks.filter((x) => x && x.look);
      renderSaved();
      migrateLocalLooks();
    });
  }
  // looks saved before the database existed are sent to it once
  let migrating = false;
  function migrateLocalLooks() {
    const old = store.get('gpe_looks', []);
    if (migrating || !old.length || store.get('gpe_looks_migrated', false)) return;
    migrating = true;
    let i = 0;
    const next = () => {
      if (i >= old.length) { store.set('gpe_looks_migrated', true); migrating = false; loadLooks(); return; }
      const x = old[i++];
      db('looks_save', { name: x.name, look: x.look, shared: false }).then(() => setTimeout(next, 300));
    };
    next();
  }
  $('saveLook').addEventListener('click', () => {
    const name = $('saveName').value.trim();
    if (!name) { toast(t('t_name_needed'), true); return; }
    const shared = $('saveShared').checked;
    if (!savedOnServer) {
      const list = store.get('gpe_looks', []);
      const entry = { name, look: clone(look), date: new Date().toLocaleDateString() };
      const at = list.findIndex((s) => s.name.toLowerCase() === name.toLowerCase());
      if (at !== -1) list[at] = entry; else list.unshift(entry);
      store.set('gpe_looks', list); saved = localLooks(); renderSaved(); toast(t('t_saved'));
      return;
    }
    db('looks_save', { name, look: clone(look), shared }).then((r) => {
      if (!r.ok) { toast(t('t_err', { e: r.err || '?' }), true); return; }
      toast(t('t_saved')); loadLooks();
    });
  });
  $('savedList').addEventListener('click', (e) => {
    const b = e.target.closest('button[data-a]'); if (!b) return;
    const i = +b.closest('.item').dataset.i, s = saved[i]; if (!s) return;
    if (b.dataset.a === 'load') { snapshot(); look = normalizeLook(clone(s.look)); selectShop(null); editingIndex = null; updateMetaMode(); renderLook(); syncBodyUi(); renderPedHeader(); rebuild(t('t_loaded'), { saved: true }); }
    if (b.dataset.a === 'copy') copyText(lookCode(s.look));
    if (b.dataset.a === 'del' && s.mine) {
      if (s.local) {
        const list = store.get('gpe_looks', []); list.splice(+String(s.id).slice(5), 1); store.set('gpe_looks', list);
        saved = localLooks(); renderSaved(); toast(t('t_deleted')); return;
      }
      db('looks_delete', { id: s.id }).then((r) => { if (r.ok) { toast(t('t_deleted')); loadLooks(); } else toast(t('t_err', { e: r.err || '?' }), true); });
    }
  });
  $('importBtn').addEventListener('click', () => {
    const l = parseCode($('importCode').value);
    if (!l) { toast(t('t_bad_code'), true); return; }
    snapshot(); look = l; $('importCode').value = ''; renderLook(); syncBodyUi(); rebuild(t('t_imported'));
  });

  // ------------------------------------------------------------------------
  // BODY
  // ------------------------------------------------------------------------
  const BODY_TYPES = [['MPCREATOR_NEUTRAL', 'body_neutral'], ['MPCREATOR_SKINNY', 'body_skinny'], ['MPCREATOR_SKINNY_MUSCULAR', 'body_skinny_m'], ['MPCREATOR_HEAVY', 'body_heavy'], ['MPCREATOR_HEAVY_MUSCULAR', 'body_heavy_m']];
  const WEIGHTS = [-2045421226, -1745814259, -325933489, -1065791927, -844699484, -1273449080, 927185840, 149872391, 399015098, -644349862, 1745919061, 1004225511, 1278600348, 502499352, -2093198664, -1837436619, 1736416063, 2040610690, -1173634986, -867801909, 1960266524];
  const FACE = {
    head: [['Head Width', 0x84D6], ['Face Width', 41396], ['Face Depth', 12281], ['Forehead Size', 13059], ['Neck Width', 36277], ['Neck Depth', 60890]],
    eyesandbrows: [['Brows Height', 0x3303], ['Brows Width', 0x2FF9], ['Brows Depth', 0x4AD1], ['Eyes Depth', 0xEE44], ['Eyes Angle', 0xD266], ['Eyes Distance', 0xA54E], ['Eyes Height', 0xDDFB], ['Eyelid Height', 0x8B2B], ['Eyelid Width', 0x1B6B], ['Eyelid Left', 52902], ['Eyelid Right', 22421]],
    ears: [['Ears Width', 0xC04F], ['Ears Angle', 0xB6CE], ['Ears Height', 0x2844], ['Ears Depth', 0xED30]],
    cheek: [['Cheekbone Height', 0x6A0B], ['Cheekbone Width', 0xABCF], ['Cheekbone Depth', 0x358D]],
    jaw: [['Jaw Height', 0x8D0A], ['Jaw Width', 0xEBAE], ['Jaw Depth', 0x1DF6]],
    chin: [['Chin Height', 0x3C0F], ['Chin Width', 0xC3B2], ['Chin Depth', 0xE323]],
    nose: [['Nose Width', 0x6E7F], ['Nose Size', 0x3471], ['Nose Height', 0x03F5], ['Nose Angle', 0x34B1], ['Nose Curvature', 0xF156], ['Nose Distance', 0x561E]],
    mouthandlips: [['Mouth Width', 0xF065], ['Mouth Depth', 0xAA69], ['Mouth X', 0x7AC3], ['Mouth Y', 0x410D], ['Upper Lip Height', 0x1A00], ['Upper Lip Width', 0x91C1], ['Upper Lip Depth', 0xC375], ['Lower Lip Height', 0xBB4D], ['Lower Lip Width', 0xB0B0], ['Lower Lip Depth', 0x5D16]],
    upperbody: [['Arms Size', 46032], ['Upper Shoulders', 50039], ['Back Shoulders', 7010], ['Back Muscles', 18046], ['Chest Size', 27779], ['Waist Width', 50460], ['Hips Size', 49787]],
    lowerbody: [['Thighs Size', 64834], ['Calves Size', 42067]]
  };
  // --- skin tone (mp_male / mp_female) ---
  const SKIN_COLORS = ['#e9c6a8', '#8e5b3c', '#b27b52', '#d8ad80', '#a86b45', '#5a3926'];
  const HEADS = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 18, 21, 22, 25, 28];
  function curSkin() { return look.skin || { tone: 1, head: 1, body: 1 }; }
  function renderSkin() {
    const sk = curSkin();
    $('skinTones').innerHTML = SKIN_COLORS.map((c, i) => `<button style="background:${c}" data-tone="${i + 1}" class="${look.skin && sk.tone === i + 1 ? 'active' : ''}" title="${esc(t('skin_tone'))} ${i + 1}"></button>`).join('');
    $('headVal').textContent = (HEADS.indexOf(sk.head) + 1) + ' / ' + HEADS.length;
    $('sbodyVal').textContent = sk.body + ' / 5';
  }
  function setSkin(change) {
    if (!pedInfo.isMp) { toast(t('t_mp_only'), true); return; }
    snapshot();
    look.skin = Object.assign({}, curSkin(), change);
    renderSkin();
    post('skin', look.skin).then((r) => { if (!r.ok) toast(t('t_mp_only'), true); renderExport(); });
  }
  $('skinTones').addEventListener('click', (e) => { const b = e.target.closest('button'); if (b) setSkin({ tone: +b.dataset.tone }); });
  function stepHead(d) { const i = HEADS.indexOf(curSkin().head); setSkin({ head: HEADS[(Math.max(0, i) + d + HEADS.length) % HEADS.length] }); }
  $('headPrev').addEventListener('click', () => stepHead(-1));
  $('headNext').addEventListener('click', () => stepHead(1));
  $('sbodyPrev').addEventListener('click', () => setSkin({ body: ((curSkin().body - 2 + 5) % 5) + 1 }));
  $('sbodyNext').addEventListener('click', () => setSkin({ body: (curSkin().body % 5) + 1 }));

  const FACE_BY_ID = {};
  Object.keys(FACE).forEach((g) => FACE[g].forEach((f) => { FACE_BY_ID[f[1]] = f[0]; }));
  let bodySnap = null;
  const beginEdit = () => { if (!bodySnap) bodySnap = JSON.stringify(look); };
  const endEdit = () => { if (bodySnap) { history.push(bodySnap); if (history.length > MAX_HISTORY) history.shift(); future.length = 0; bodySnap = null; updateUndo(); renderExport(); } };

  function buildBody() {
    renderSkin();
    $('bodyTypes').innerHTML = BODY_TYPES.map((b) => `<button class="chip${look.bodyType === b[0] ? ' active' : ''}" data-b="${b[0]}">${esc(t(b[1]))}</button>`).join('');
    $('faceGroups').innerHTML = Object.keys(FACE).map((g) => `<details class="fgroup"><summary>${esc(t('g_' + g))}</summary><div class="card">` +
      FACE[g].map((f) => `<div class="frow"><span>${esc(f[0])}</span><input type="range" min="-100" max="100" value="${Math.round((look.face[f[1]] || 0) * 100)}" data-f="${f[1]}"><span>${(look.face[f[1]] || 0).toFixed(2)}</span></div>`).join('') +
      '</div></details>').join('');
  }
  function syncBodyUi() {
    renderSkin();
    $$('.chip', $('bodyTypes')).forEach((c) => c.classList.toggle('active', c.dataset.b === look.bodyType));
    const wi = look.weight === null ? 10 : Math.max(0, WEIGHTS.indexOf(look.weight));
    $('weight').value = wi; $('weightVal').textContent = wi;
    $('scale').value = Math.round((look.scale || 1) * 100); $('scaleVal').textContent = (look.scale || 1).toFixed(2);
    $$('#faceGroups input[type=range]').forEach((r) => { const v = look.face[r.dataset.f] || 0; r.value = Math.round(v * 100); r.nextElementSibling.textContent = v.toFixed(2); });
    paintRanges();
  }
  $('bodyTypes').addEventListener('click', (e) => {
    const b = e.target.closest('.chip'); if (!b) return;
    snapshot(); look.bodyType = b.dataset.b; syncBodyUi();
    post('body', { bodyType: look.bodyType }); renderExport();
  });
  const sendWeight = throttle((w) => post('body', { weight: w }), 120);
  $('weight').addEventListener('pointerdown', beginEdit);
  $('weight').addEventListener('input', () => { beginEdit(); const i = +$('weight').value; $('weightVal').textContent = i; look.weight = WEIGHTS[i]; sendWeight(look.weight); });
  $('weight').addEventListener('change', endEdit);
  const sendScale = throttle((s) => post('scale', { scale: s }), 60);
  $('scale').addEventListener('pointerdown', beginEdit);
  $('scale').addEventListener('input', () => { beginEdit(); look.scale = +$('scale').value / 100; $('scaleVal').textContent = look.scale.toFixed(2); sendScale(look.scale); });
  $('scale').addEventListener('change', endEdit);
  const sendFace = throttle((index, value) => post('faceFeature', { index, value }), 50);
  $('faceGroups').addEventListener('pointerdown', (e) => { if (e.target.matches('input[type=range]')) beginEdit(); });
  $('faceGroups').addEventListener('input', (e) => {
    const r = e.target; if (!r.matches('input[type=range]')) return;
    beginEdit();
    const v = +r.value / 100; look.face[r.dataset.f] = v; r.nextElementSibling.textContent = v.toFixed(2);
    sendFace(+r.dataset.f, v);
  });
  $('faceGroups').addEventListener('change', endEdit);
  $('faceReset').addEventListener('click', () => {
    snapshot();
    const zero = {}; Object.keys(look.face).forEach((k) => { zero[k] = 0; });
    look.face = {}; syncBodyUi();
    post('body', { face: zero }); renderExport();
  });

  // --- modeling code (export / paste on another ped) ---
  var bodyFmt = 'xml', bodyReady = false;
  var hex4 = (n) => '0x' + (n >>> 0).toString(16).toUpperCase().padStart(4, '0');
  function bodyKeys() { return Object.keys(look.face).filter((k) => Math.abs(look.face[k]) > 0.0005).sort((a, b) => a - b); }
  function renderBodyExport() {
    const box = $('bodyExpOut'); if (!box || !bodyReady) return;
    const keys = bodyKeys();
    const wi = look.weight === null || look.weight === undefined ? -1 : WEIGHTS.indexOf(look.weight);
    const sc = look.scale && Math.abs(look.scale - 1) > 0.001 ? look.scale : null;
    const bt = look.bodyType || '';
    const sk = look.skin || null;
    const ped = pretty(look.model) || pretty(pedInfo.model) || '';
    const count = keys.length + (bt ? 1 : 0) + (wi >= 0 ? 1 : 0) + (sc ? 1 : 0) + (sk ? 1 : 0);
    let out = '';
    if (count) {
      if (bodyFmt === 'xml') {
        // Same layout as the ped outfit in CodeX (<expressions> inside the outfit <Item>)
        const nv = (v) => String(+(+v).toFixed(3));
        const L = [];
        if (keys.length) {
          L.push('   <expressions itemType="MetaPedExpression">');
          keys.forEach((k) => { L.push('    <Item>', '     <id value="' + (+k) + '" />', '     <value value="' + nv(look.face[k]) + '" />', '    </Item>'); });
          L.push('   </expressions>');
        } else L.push('   <expressions itemType="MetaPedExpression" />');
        out = L.join('\n');
      } else if (bodyFmt === 'lua') {
        const L = ['-- Garden Ped Editor · ' + (ped || 'ped'), 'local ped = PlayerPedId()'];
        if (bt) L.push('Citizen.InvokeNative(0x1902C4CFCC5BE57C, ped, `' + bt + '`) -- body type');
        if (wi >= 0) L.push('Citizen.InvokeNative(0x1902C4CFCC5BE57C, ped, ' + look.weight + ') -- weight ' + wi);
        keys.forEach((k) => { const n = FACE_BY_ID[k]; L.push('Citizen.InvokeNative(0x5653AB26C82938CF, ped, ' + hex4(+k) + ', ' + (+look.face[k]).toFixed(3) + ')' + (n ? ' -- ' + n : '')); });
        L.push('Citizen.InvokeNative(0xCC8CA3E88256E58F, ped, false, true, true, true, false) -- update ped');
        if (sc) L.push('Citizen.InvokeNative(0x25ACFC650B65C538, ped, ' + sc.toFixed(2) + ') -- scale');
        if (sk) L.push('-- skin: tone ' + sk.tone + ', head ' + sk.head + ', body ' + sk.body + ' (mp_male / mp_female)');
        out = L.join('\n');
      } else {
        const L = [];
        if (bt) L.push('bodyType  ' + bt);
        if (wi >= 0) L.push('weight  ' + wi);
        if (sc) L.push('scale  ' + sc.toFixed(2));
        if (sk) L.push('skin  ' + sk.tone + ' ' + sk.head + ' ' + sk.body);
        keys.forEach((k) => { const n = FACE_BY_ID[k]; L.push(hex4(+k) + '  ' + (+look.face[k]).toFixed(3) + (n ? '   -- ' + n : '')); });
        out = L.join('\n');
      }
    }
    box.value = out;
    let info = count ? t('body_exp_info', { n: count }) : t('body_exp_empty');
    if (bodyFmt === 'xml' && sc) info += ' · ' + t('body_exp_scale', { v: String(+sc.toFixed(2)) });
    $('bodyExpInfo').textContent = info;
  }
  function parseBody(text) {
    const r = { face: {}, n: 0 };
    const num = (x) => { x = String(x).trim(); const v = /^0x/i.test(x) ? parseInt(x, 16) : parseInt(x, 10); return isNaN(v) ? null : v; };
    const put = (id, v) => { id = num(id); v = parseFloat(v); if (id === null || isNaN(v)) return; r.face[id] = Math.max(-2, Math.min(2, v)); r.n++; };
    let m;
    const itemRe = /<expression>\s*([^<\s]+)\s*<\/expression>[\s\S]*?<value\s+value="([^"]+)"/gi;
    while ((m = itemRe.exec(text))) put(m[1], m[2]);
    const codexRe = /<id\s+value="([^"]+)"\s*\/>\s*<value\s+value="([^"]+)"/gi;
    while ((m = codexRe.exec(text))) put(m[1], m[2]);
    if ((m = /<bodyType>\s*([^<\s]+)\s*<\/bodyType>/i.exec(text)) || (m = /^\s*bodyType\s+(\S+)/im.exec(text)) || (m = /0x1902C4CFCC5BE57C\s*,\s*\w+\s*,\s*`([^`]+)`/i.exec(text))) { r.bodyType = m[1]; r.n++; }
    if ((m = /<weight\s+value="(\d+)"/i.exec(text)) || (m = /^\s*weight\s+(\d+)/im.exec(text)) || (m = /--\s*weight\s+(\d+)/i.exec(text))) { const i = +m[1]; if (i >= 0 && i < WEIGHTS.length) { r.weight = WEIGHTS[i]; r.n++; } }
    if ((m = /<scale\s+value="([\d.]+)"/i.exec(text)) || (m = /^\s*scale\s+([\d.]+)/im.exec(text)) || (m = /0x25ACFC650B65C538\s*,\s*\w+\s*,\s*([\d.]+)/i.exec(text))) { r.scale = Math.max(0.5, Math.min(1.5, parseFloat(m[1]))); r.n++; }
    if (!Object.keys(r.face).length) {
      text.split(/\r?\n/).forEach((line) => {
        let x;
        if ((x = /0x5653AB26C82938CF\s*,\s*\w+\s*,\s*(0x[0-9a-f]+|\d+)\s*,\s*(-?[\d.]+)/i.exec(line))) put(x[1], x[2]);
        else if ((x = /^\s*\[?(0x[0-9a-f]{1,8}|\d{1,5})\]?\s*(?:=|,|\s)\s*(-?\d*\.?\d+)/i.exec(line))) put(x[1], x[2]);
      });
    }
    return r;
  }
  bodyReady = true;
  seg($('bodyExpFmt'), 'f', (f) => { bodyFmt = f; renderBodyExport(); });
  $('bodyExpCopy').addEventListener('click', () => { if ($('bodyExpOut').value) copyText($('bodyExpOut').value); });
  $('bodyImpBtn').addEventListener('click', () => {
    const r = parseBody($('bodyImpIn').value || '');
    if (!r.n) { toast(t('t_body_imp_err'), true); return; }
    snapshot();
    const payload = { face: {} };
    Object.keys(look.face).forEach((k) => { payload.face[k] = 0; });
    if (Object.keys(r.face).length) { look.face = r.face; Object.assign(payload.face, r.face); } else delete payload.face;
    if (r.bodyType) { look.bodyType = r.bodyType; payload.bodyType = r.bodyType; }
    if (r.weight !== undefined) { look.weight = r.weight; payload.weight = r.weight; }
    if (r.scale) { look.scale = r.scale; payload.scale = r.scale; }
    syncBodyUi();
    post('body', payload).then(() => { renderExport(); toast(t('t_body_imp', { n: r.n })); });
  });

  // ------------------------------------------------------------------------
  // NPC WARDROBE (clothes read live from any ped)
  // ------------------------------------------------------------------------
  let npc = { model: '', outfit: 0, max: 0, pieces: [], cat: 'all', view: store.get('gpe_npc_view', 'list'), lib: null, idx: {} };
  function fillPedDatalist() {
    if ($('pedDatalist').children.length) return;
    $('pedDatalist').innerHTML = PEDS.filter((p) => p.cat !== 'animals' && p.cat !== 'horses').map((p) => `<option value="${esc(p.name)}">`).join('');
  }
  function npcMaxFor(name) { const p = PEDS.find((x) => x.low === String(name).toLowerCase()); return p ? p.outfits : 0; }
  function renderNpc() {
    $('npcMax').textContent = '/ ' + Math.max(0, npc.max - 1);
    $('npcOutfit').value = npc.outfit;
    const cats = {};
    npc.pieces.forEach((pc) => { const c = pc.catKey; cats[c] = (cats[c] || 0) + 1; });
    const npcLbl = (c) => String((npc.pieces.find((p) => p.catKey === c) || {}).catLabel || c);
    const keys = Object.keys(cats).sort((a, b) => npcLbl(a).localeCompare(npcLbl(b), undefined, { sensitivity: 'base' }));
    if (npc.cat !== 'all' && !cats[npc.cat]) npc.cat = 'all';
    $('npcCats').innerHTML = npc.pieces.length ? `<button class="chip${npc.cat === 'all' ? ' active' : ''}" data-c="all">${esc(t('all'))}<span class="n">${npc.pieces.length}</span></button>` +
      keys.map((c) => `<button class="chip${npc.cat === c ? ' active' : ''}" data-c="${esc(c)}">${esc(npc.pieces.find((p) => p.catKey === c).catLabel)}<span class="n">${cats[c]}</span></button>`).join('') : '';
    const list = npc.pieces.filter((pc) => npc.cat === 'all' || pc.catKey === npc.cat);
    $$('#npcView button').forEach((b) => b.classList.toggle('active', b.dataset.v === npc.view));
    $('npcItems').hidden = npc.view === 'car'; $('npcCar').hidden = npc.view !== 'car'; $('npcCats').hidden = npc.view === 'car';
    if (npc.view === 'car') { renderNpcCar(); return; }
    $('npcItems').innerHTML = !npc.pieces.length ? `<div class="empty">${esc(t('no_npc'))}</div>` : list.map((pc) => {
      const on = look.tags.some((tg) => toHash(tg.drawable) === toHash(pc.tag.drawable) && toHash(tg.albedo) === toHash(pc.tag.albedo));
      return `<div class="item clickable${on ? ' on' : ''}" data-i="${pc.i}">
        <div class="swatches">${swatches(pc.tag)}</div>
        <div class="info"><b><span class="cat">${esc(pc.catLabel)}</span><span class="ttl">${esc(pieceTitle(pc.tag))}</span></b><span>${esc(pretty(pc.tag.albedo) || '—')}</span></div>
        <div class="acts"><button class="ibtn sm" data-a="rename" data-tip="tip_rename">${ICON.rename}</button><button class="ibtn sm" data-a="sew" data-tip="sew">${ICON.edit}</button></div></div>`;
    }).join('');
  }
  // ---- setas por categoria: ‹ peça › (usa todas as peças lidas do NPC; "Ler todos os outfits" junta tudo) ----
  function npcLib() {
    const src = npc.lib && npc.lib.model === npc.model ? npc.lib.pieces : npc.pieces;
    const by = {};
    src.forEach((pc) => { (by[pc.catKey] = by[pc.catKey] || { label: pc.catLabel, list: [] }).list.push(pc); });
    return by;
  }
  function wornIndex(list) {
    return list.findIndex((pc) => look.tags.some((tg) => toHash(tg.drawable) === toHash(pc.tag.drawable) && toHash(tg.albedo) === toHash(pc.tag.albedo)));
  }
  function renderNpcCar() {
    const by = npcLib(); const keys = Object.keys(by).sort((a, b) => String(by[a].label || a).localeCompare(String(by[b].label || b), undefined, { sensitivity: 'base' }));
    if (!keys.length) { $('npcCar').innerHTML = `<div class="empty">${esc(t('no_npc'))}</div>`; return; }
    $('npcCar').innerHTML = keys.map((k) => {
      const g = by[k]; const cur = wornIndex(g.list);
      const pc = cur >= 0 ? g.list[cur] : null;
      return `<div class="carrow" data-k="${esc(k)}">
        <button class="ibtn sm" data-d="-1"><svg viewBox="0 0 24 24"><path d="M15 6l-6 6 6 6"/></svg></button>
        <div class="carrow-b"><span class="car-cat">${esc(g.label)}</span><b>${esc(pc ? pieceTitle(pc.tag) : t('npc_none'))}</b><span class="car-idx">${cur >= 0 ? cur + 1 : 0} / ${g.list.length}</span></div>
        <button class="ibtn sm" data-d="1"><svg viewBox="0 0 24 24"><path d="M9 6l6 6-6 6"/></svg></button>
        <button class="ibtn sm" data-off="1" title="${esc(t('npc_take_off'))}">${ICON.trash}</button></div>`;
    }).join('');
  }
  $('npcCar').addEventListener('click', (e) => {
    const row = e.target.closest('.carrow'); if (!row) return;
    const g = npcLib()[row.dataset.k]; if (!g) return;
    if (e.target.closest('[data-off]')) {
      const tg = look.tags.find((x) => g.list.some((pc) => toHash(pc.tag.drawable) === toHash(x.drawable)));
      if (!tg) return;
      snapshot(); look.tags = look.tags.filter((x) => x !== tg); renderLook();
      takeOff(tg, t('t_removed')).then(() => renderNpc());
      return;
    }
    const b = e.target.closest('[data-d]'); if (!b) return;
    const n = g.list.length; const cur = wornIndex(g.list);
    const next = cur < 0 ? (+b.dataset.d > 0 ? 0 : n - 1) : (cur + (+b.dataset.d) + n) % n;
    wearNpcPiece(g.list[next]);
  });
  $('npcView').addEventListener('click', (e) => { const b = e.target.closest('button'); if (!b) return; npc.view = b.dataset.v; store.set('gpe_npc_view', npc.view); renderNpc(); });
  // lê todos os outfits do NPC e junta as peças (sem repetir) para navegar com as setas
  let scanning = false;
  $('npcScan').addEventListener('click', async () => {
    const model = $('npcModel').value.trim(); if (!model || scanning) return;
    scanning = true; $('npcScan').disabled = true;
    const max = Math.max(1, Math.min(npcMaxFor(model) || npc.max || 1, 80));
    const seen = new Set(); const all = [];
    for (let o = 0; o < max; o++) {
      $('npcInfo').textContent = t('t_npc_scan', { i: o + 1, n: max });
      const r = await post('npcClothes', { model, outfit: o });
      (r && r.ok ? r.tags || [] : []).forEach((tg) => {
        const k = [toHash(tg.drawable), toHash(tg.albedo), toHash(tg.normal), toHash(tg.material), toHash(tg.palette)].join(':');
        if (seen.has(k)) return; seen.add(k);
        const tag = { drawable: pretty(tg.drawable), albedo: pretty(tg.albedo), normal: toHash(tg.normal) ? pretty(tg.normal) : '', material: toHash(tg.material) ? pretty(tg.material) : '',
          palette: toHash(tg.palette) ? pretty(tg.palette) : '', tint0: tg.tint0 || 0, tint1: tg.tint1 || 0, tint2: tg.tint2 || 0, category: tg.category || '', src: model + ' #' + o, srcModel: model, srcOutfit: o };
        all.push({ i: all.length, tag, catKey: CAT_BY_HASH.get(toHash(tg.category)) || (tg.category || '?'), catLabel: catName(tg.category, tg.drawable) });
      });
    }
    npc.model = model; npc.lib = { model, pieces: all }; npc.view = 'car'; store.set('gpe_npc_view', 'car');
    scanning = false; $('npcScan').disabled = false;
    $('npcInfo').textContent = t('t_scan_done', { n: all.length, o: max });
    renderNpc();
  });
  function loadNpc() {
    const model = $('npcModel').value.trim(); if (!model) return;
    npc.model = model; npc.outfit = Math.max(0, parseInt($('npcOutfit').value, 10) || 0);
    $('npcInfo').textContent = t('t_busy');
    post('npcClothes', { model, outfit: npc.outfit }).then((r) => {
      if (!r.ok) { $('npcInfo').textContent = ''; toast(t('t_npc_err'), true); return; }
      npc.max = r.outfits || npcMaxFor(model);
      npc.pieces = (r.tags || []).map((tg, i) => {
        const tag = { drawable: pretty(tg.drawable), albedo: pretty(tg.albedo), normal: toHash(tg.normal) ? pretty(tg.normal) : '', material: toHash(tg.material) ? pretty(tg.material) : '',
          palette: toHash(tg.palette) ? pretty(tg.palette) : '', tint0: tg.tint0 || 0, tint1: tg.tint1 || 0, tint2: tg.tint2 || 0, category: tg.category || '', src: model + ' #' + npc.outfit, srcModel: model, srcOutfit: npc.outfit };
        const key = CAT_BY_HASH.get(toHash(tg.category)) || (tg.category || '?');
        return { i, tag, catKey: key, catLabel: catName(tg.category, tg.drawable) };
      });
      $('npcInfo').textContent = t('t_npc_loaded', { n: npc.pieces.length, ped: model });
      renderNpc();
    });
  }
  function wearNpcPiece(pc) {
    snapshot(); commitEditing();
    const tag = clone(pc.tag);
    // one piece per category: the new one replaces the old
    look.tags = look.tags.filter((tg) => !(tag.category && tg.category && toHash(tg.category) === toHash(tag.category)));
    look.tags.push(tag);
    editingIndex = null;
    renderLook();
    wearTags([tag], [], t('t_applied')).then(() => { renderLook(); renderNpc(); updateMetaMode(); });
  }
  $('npcLoad').addEventListener('click', loadNpc);
  $('npcModel').addEventListener('change', () => { npc.max = npcMaxFor($('npcModel').value); npc.outfit = 0; $('npcOutfit').value = 0; $('npcMax').textContent = '/ ' + Math.max(0, npc.max - 1); });
  $('npcModel').addEventListener('keydown', (e) => { if (e.key === 'Enter') loadNpc(); });
  function npcStep(d) {
    const max = Math.max(1, npc.max || npcMaxFor($('npcModel').value) || 1);
    const cur = parseInt($('npcOutfit').value, 10) || 0;
    $('npcOutfit').value = (cur + d + max) % max; loadNpc();
  }
  $('npcPrev').addEventListener('click', () => npcStep(-1));
  $('npcNext').addEventListener('click', () => npcStep(1));
  $('npcOutfit').addEventListener('change', loadNpc);
  $('npcCats').addEventListener('click', (e) => { const b = e.target.closest('.chip'); if (!b) return; npc.cat = b.dataset.c; renderNpc(); });
  $('npcItems').addEventListener('click', (e) => {
    const it = e.target.closest('.item'); if (!it) return;
    const pc = npc.pieces[+it.dataset.i]; if (!pc) return;
    if (e.target.closest('[data-a="rename"]')) { startRename(it, 'piece', pc.tag.drawable, pc.tag.category, pieceTitle(pc.tag)); return; }
    if (e.target.closest('[data-a="sew"]')) { commitEditing(); editingIndex = null; updateMetaMode(); loadTag(pc.tag); showTab('meta'); toast(t('t_sew')); return; }
    wearNpcPiece(pc);
  });
  $('npcApplyAll').addEventListener('click', () => {
    if (!npc.pieces.length) return;
    snapshot(); commitEditing();
    const cats = new Set(npc.pieces.map((pc) => toHash(pc.tag.category)));
    look.tags = look.tags.filter((tg) => !(tg.category && cats.has(toHash(tg.category))));
    const added = npc.pieces.map((pc) => clone(pc.tag));
    added.forEach((tg) => look.tags.push(tg));
    editingIndex = null;
    renderLook();
    wearTags(added, [], t('t_list', { n: npc.pieces.length })).then(() => { renderLook(); renderNpc(); updateMetaMode(); });
  });

  // ------------------------------------------------------------------------
  // LOJA NPC: todas as roupas de todos os NPCs, por categoria, com setas (como loja de roupa)
  // NPC SHOP: every NPC piece by category, browsed with arrows like a clothing store
  // ------------------------------------------------------------------------
  const CAT_ORDER = ['hats', 'hair', 'hair_accessories', 'eyewear', 'masks', 'masks_large', 'neckwear', 'neckties', 'bodies_upper', 'shirts_full', 'vests', 'coats', 'coats_closed', 'coats_heavy', 'ponchos', 'cloaks',
    'suspenders', 'gloves', 'gauntlets', 'jewelry_rings_left', 'jewelry_rings_right', 'jewelry_bracelets', 'belts', 'belt_buckles', 'gunbelts', 'holsters_left', 'pants', 'skirts', 'dresses', 'chaps',
    'boots', 'spats', 'boot_accessories', 'satchels', 'loadouts', 'badges', 'armor', 'aprons', 'accessories', 'eyebrows', 'beards_complete', 'beards_mustache', 'beards_chin', 'beards_chops'];
  const cshop = { data: null, loading: false, g: store.get('gpe_cat_g', 'auto'), cat: store.get('gpe_cat_cat', ''), q: '', idx: store.get('gpe_cat_idx', {}), by: null, gen: { running: false, done: new Set(), body: new Set(), can: false } };
  // estado do catálogo: NPCs lidos (roupas) e lidos com braços e peito
  // catalog state: NPCs read (clothes) and read with arms and chest
  function catStateRead(r) {
    (r.done || []).forEach((m) => cshop.gen.done.add(String(m).toLowerCase()));
    (r.body || []).forEach((m) => cshop.gen.body.add(String(m).toLowerCase()));
  }
  function cshopGender() {
    if (cshop.g !== 'auto') return cshop.g;
    const p = PEDS.find((x) => x.hash === toHash(pedInfo.model));
    if (p && p.g) return p.g;
    if (typeof pedInfo.male === 'boolean') return pedInfo.male ? 'm' : 'f';   // 05/12: ped custom: o jogo diz o sexo
    return toHash(pedInfo.model) === joaat('mp_female') ? 'f' : 'm';
  }
  function cshopBuild() {
    cshop.by = {};
    if (!cshop.data) return;
    const g = cshopGender() === 'f' ? 0 : 1;
    const q = cshop.q.toLowerCase();
    const models = cshop.data.models || [];
    (cshop.data.pieces || []).forEach((r, i) => {
      if (r[1] !== g) return;
      if (q && !String(models[r[10] - 1] || '').toLowerCase().includes(q)) return;
      const key = CAT_BY_HASH.get(r[0] >>> 0) || hex8(r[0]);
      if (!CAT_BY_HASH.has(r[0] >>> 0)) noteCat(r[0], hex8(r[2]));
      (cshop.by[key] = cshop.by[key] || []).push(i);
    });
  }
  function cshopKeys() {
    const keys = Object.keys(cshop.by || {});
    return keys.sort((a, b) => String(catLabel(a)).localeCompare(String(catLabel(b)), undefined, { sensitivity: 'base' }));
  }
  function cshopTag(i) { return rowTag(cshop.data.pieces[i]); }
  function rowTag(r) {
    const model = cshop.data.models[r[10] - 1] || '';
    const h = (v) => (v >>> 0) ? pretty(hex8(v)) : '';
    return { drawable: pretty(hex8(r[2])), albedo: pretty(hex8(r[3])), normal: h(r[4]), material: h(r[5]), palette: h(r[6]), tint0: r[7] || 0, tint1: r[8] || 0, tint2: r[9] || 0,
      category: hex8(r[0]), src: model + ' #' + r[11], srcModel: model, srcOutfit: r[11] };
  }
  function renderCshop() {
    $$('#catGender button').forEach((b) => b.classList.toggle('active', b.dataset.g === cshop.g));
    const gen = cshop.gen;
    const total = PEDS.filter((p) => p.cat !== 'animals' && p.cat !== 'horses' && p.cat !== 'mp').length;
    const n = cshop.data ? (cshop.data.pieces || []).length : 0;
    $('catGenInfo').textContent = t('cat_gen_info', { n, d: gen.body.size, t: total });
    $('catGenBar').style.width = Math.round((gen.body.size / Math.max(1, total)) * 100) + '%';
    $('catGenGo').hidden = gen.running || !gen.can; $('catGenStop').hidden = !gen.running; $('catGenReset').hidden = gen.running || !gen.can || !gen.done.size;
    $('catGenGo').textContent = gen.done.size ? t('cat_gen_continue') : t('cat_gen_go');
    $('catGen').classList.toggle('compact', gen.body.size >= total && !gen.running);
    const gg = cshopGender();
    $$('#catAll button').forEach((b) => b.classList.toggle('ghost', (b.id === 'catAllM' ? 'm' : 'f') !== gg));
    if (gen.running && gen.g) {
      const tt = gen.total || 1;
      $('catAllInfo').textContent = t('cat_all_wait', { d: Math.min(tt, gen.count || 0), t: tt });
    } else if (gen.done.size > gen.body.size) $('catAllInfo').textContent = t('cat_body_hint');
    else $('catAllInfo').textContent = n ? t('cat_all_ready', { n: cshopCount() }) : '';
    if (!cshop.data || !n) {
      $('catCats').innerHTML = '';
      $('catBox').innerHTML = `<div class="empty">${esc(cshop.loading ? t('t_busy') : t('cat_empty'))}</div>`;
      return;
    }
    const keys = cshopKeys();
    if (!keys.includes(cshop.cat)) cshop.cat = keys[0] || '';
    $('catCats').innerHTML = keys.map((k) => `<button class="chip${k === cshop.cat ? ' active' : ''}" data-c="${esc(k)}">${esc(catName(k))}<span class="n">${cshop.by[k].length}</span></button>`).join('');
    const list = cshop.by[cshop.cat] || [];
    if (!list.length) { $('catBox').innerHTML = `<div class="empty">${esc(t('cat_none'))}</div>`; return; }
    const cur = Math.min(Math.max(0, cshop.idx[cshop.cat + ':' + cshopGender()] || 0), list.length - 1);
    const tag = cshopTag(list[cur]);
    const worn = look.tags.some((tg) => toHash(tg.drawable) === toHash(tag.drawable) && toHash(tg.albedo) === toHash(tag.albedo));
    $('catBox').innerHTML = `<div class="cshop${worn ? ' worn' : ''}">
        <button class="cs-arrow" data-d="-1"><svg viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg></button>
        <div class="cs-mid"><span class="cs-cat">${esc(catName(cshop.cat))}</span><b class="cs-name">${esc(pieceTitle(tag))}</b>
          <div class="swatches">${swatches(tag)}</div><span class="cs-src">${esc(tag.srcModel)} · #${tag.srcOutfit}</span><span class="cs-idx">${cur + 1} / ${list.length}</span></div>
        <button class="cs-arrow" data-d="1"><svg viewBox="0 0 24 24"><path d="M9 5l7 7-7 7"/></svg></button></div>
      <div class="row tight">
        <button class="btn primary sm" data-cs="wear">${esc(worn ? t('cat_worn') : t('cat_wear'))}</button>
        <button class="btn ghost sm" data-cs="off">${esc(t('npc_take_off'))}</button>
        <button class="btn ghost sm" data-cs="rand">${esc(t('cat_random'))}</button>
        <button class="btn ghost sm" data-cs="sew">${esc(t('sew'))}</button></div>
      <div class="hint">${esc(t('cat_keys'))}</div>`;
  }
  let cshopTimer = null;
  function cshopMove(d, now) {
    const list = cshop.by[cshop.cat] || []; if (!list.length) return;
    const k = cshop.cat + ':' + cshopGender();
    const cur = cshop.idx[k] || 0;
    cshop.idx[k] = d === 'rand' ? Math.floor(Math.random() * list.length) : (cur + d + list.length) % list.length;
    store.set('gpe_cat_idx', cshop.idx);
    renderCshop();
    // vestir quando parar de apertar (não enfileira 20 trocas) / wear once the arrows settle
    clearTimeout(cshopTimer);
    cshopTimer = setTimeout(cshopWear, now ? 0 : 280);
  }
  function cshopWear() {
    const list = cshop.by[cshop.cat] || []; if (!list.length) return;
    const cur = cshop.idx[cshop.cat + ':' + cshopGender()] || 0;
    wearNpcPiece({ tag: cshopTag(list[cur]) });
    setTimeout(renderCshop, 50);
  }
  function catOpen() {
    renderCshop();
    db('catalog_state').then((r) => {
      if (r && r.ok) { cshop.gen.can = !!r.can; catStateRead(r); }
      renderCshop();
      if (!cshop.data && !cshop.loading && r && r.pieces > 0) { cshop.loading = true; renderCshop(); post('catalog'); }
    });
  }
  function onCatalog(data) {
    cshop.loading = false;
    cshop.data = data && Array.isArray(data.pieces) ? data : { models: [], pieces: [] };
    cshop.keys = null; TEXV++;
    cshopBuild(); renderCshop(); renderVars();
  }
  // pede o catálogo ao servidor uma vez (para as sugestões de textura) / asks the server once
  let catAsked = false;
  function ensureCatalog() {
    if (catAsked || cshop.data || cshop.loading) return;
    catAsked = true;
    db('catalog_state').then((r) => {
      if (r && r.ok) { cshop.gen.can = !!r.can; catStateRead(r); }
      if (!cshop.data && !cshop.loading && r && r.pieces > 0) { cshop.loading = true; renderVars(); post('catalog'); }
    });
  }
  // peças novas de um NPC que acabou de ser lido / new pieces from an NPC that was just read
  let cshopLiveT = 0;
  function cshopAppend(model, rows) {
    if (!cshop.data) cshop.data = { models: [], pieces: [] };
    const P = cshop.data.pieces, M = cshop.data.models;
    if (!cshop.keys) { cshop.keys = new Set(); P.forEach((x) => cshop.keys.add([x[1], x[2], x[3], x[6], x[7], x[8], x[9]].join(':'))); }
    const m = String(model || '').toLowerCase();
    let mi = M.indexOf(m) + 1;
    if (!mi) { M.push(m); mi = M.length; }
    (rows || []).forEach((r) => {
      if (!Array.isArray(r) || r.length < 11 || !r[0] || !r[2]) return;
      const key = [r[1], r[2], r[3], r[6], r[7], r[8], r[9]].join(':');
      if (cshop.keys.has(key)) return;
      cshop.keys.add(key);
      P.push([r[0], r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9], mi, r[10]]);
    });
    TEXV++;
    if (!cshopLiveT) cshopLiveT = setTimeout(() => { cshopLiveT = 0; cshopBuild(); renderCshop(); }, 1200);
  }
  // NPCs que faltam ler para um sexo / NPCs still to read for a gender
  function genTodo(g) {
    // peds do servidor (custom) também entram: os cabelos e roupas custom deles aparecem na Loja NPC
    return PEDS.filter((p) => p.cat !== 'animals' && p.cat !== 'horses' && p.cat !== 'mp' && !(cshop.gen.done.has(p.low) && cshop.gen.body.has(p.low))
      && (g === 'm' ? p.g !== 'f' : g === 'f' ? p.g !== 'm' : true));
  }
  function catLoadAll(g) {
    cshop.g = g; store.set('gpe_cat_g', g);
    cshopBuild(); renderCshop();
    const go = () => {
      if (genTodo(g).length && cshop.gen.can && !cshop.gen.running) catGenerate(g);
      else if (!cshop.data && !cshop.loading) { cshop.loading = true; renderCshop(); post('catalog'); }
      else if (!genTodo(g).length) toast(t('cat_all_ready', { n: cshopCount() }));
    };
    if (catAsked || cshop.gen.can) go();
    else { catAsked = true; db('catalog_state').then((r) => { if (r && r.ok) { cshop.gen.can = !!r.can; catStateRead(r); } go(); }); }
  }
  const cshopCount = () => Object.values(cshop.by || {}).reduce((a, l) => a + l.length, 0);
  $('catAllM').addEventListener('click', () => catLoadAll('m'));
  $('catAllF').addEventListener('click', () => catLoadAll('f'));
  $('catBox').addEventListener('click', (e) => {
    const a = e.target.closest('[data-d]'); if (a) { cshopMove(+a.dataset.d); return; }
    const b = e.target.closest('[data-cs]'); if (!b) return;
    const list = cshop.by[cshop.cat] || []; const cur = cshop.idx[cshop.cat + ':' + cshopGender()] || 0;
    if (b.dataset.cs === 'wear') cshopWear();
    if (b.dataset.cs === 'rand') cshopMove('rand');
    if (b.dataset.cs === 'off') {
      const cat = toHash(cshop.data.pieces[list[cur]][0]);
      const tg = look.tags.find((x) => toHash(x.category) === cat);
      if (!tg) return;
      snapshot(); look.tags = look.tags.filter((x) => x !== tg); renderLook();
      takeOff(tg, t('t_removed')).then(renderCshop);
    }
    if (b.dataset.cs === 'sew') { commitEditing(); editingIndex = null; updateMetaMode(); loadTag(cshopTag(list[cur])); showTab('meta'); toast(t('t_sew')); }
  });
  $('catCats').addEventListener('click', (e) => { const b = e.target.closest('.chip'); if (!b) return; cshop.cat = b.dataset.c; store.set('gpe_cat_cat', cshop.cat); renderCshop(); });
  seg($('catGender'), 'g', (g) => { cshop.g = g; store.set('gpe_cat_g', g); cshopBuild(); renderCshop(); });
  $('catSearch').addEventListener('input', debounce(() => { cshop.q = $('catSearch').value.trim(); cshopBuild(); renderCshop(); }, 250));
  document.addEventListener('keydown', (e) => {
    if ($('wardCat').hidden || win.hidden || !cshop.by) return;
    const tag = (e.target && e.target.tagName) || '';
    if (tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT') return;
    if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') { e.preventDefault(); cshopMove(e.key === 'ArrowLeft' ? -1 : 1); }
    if (e.key === 'ArrowUp' || e.key === 'ArrowDown') {
      e.preventDefault();
      const keys = cshopKeys(); if (!keys.length) return;
      const i = keys.indexOf(cshop.cat); cshop.cat = keys[(i + (e.key === 'ArrowUp' ? -1 : 1) + keys.length) % keys.length];
      store.set('gpe_cat_cat', cshop.cat); renderCshop();
    }
  });
  // geração do catálogo (3 NPCs por vez) / catalog generation (3 NPCs at a time)
  async function catGenerate(g) {
    const gen = cshop.gen; if (gen.running) return;
    gen.running = true; gen.g = (g === 'm' || g === 'f') ? g : ''; renderCshop();
    const todo = genTodo(gen.g);
    gen.total = todo.length; gen.count = 0;
    let i = 0;
    const worker = async () => {
      while (gen.running && i < todo.length) {
        const p = todo[i++];
        const r = await post('scanModel', { model: p.name, outfits: p.cat === 'server' && !p.outfits ? 0 : Math.max(1, p.outfits), bodyOnly: gen.done.has(p.low) });
        gen.done.add(p.low); gen.body.add(p.low); gen.count++;
        if (r && r.ok) { gen.added = (gen.added || 0) + (r.n || 0); if (Array.isArray(r.rows)) cshopAppend(r.model || p.name, r.rows); }
        if (gen.done.size % 3 === 0) renderCshop();
      }
    };
    await worker();   // um modelo por vez: não manda vários pacotes juntos pela rede
    gen.running = false;
    toast(t('cat_gen_saved'));
    cshop.loading = true; renderCshop();
    setTimeout(() => post('catalog'), 2500);
  }
  $('catGenGo').addEventListener('click', () => catGenerate(''));
  $('catGenStop').addEventListener('click', () => { cshop.gen.running = false; renderCshop(); });
  $('catGenReset').addEventListener('click', () => {
    if (!confirmTwice($('catGenReset'))) return;
    db('catalog_reset').then((r) => { if (r && r.ok) { cshop.gen.done.clear(); cshop.gen.body.clear(); cshop.data = null; cshop.by = {}; renderCshop(); } });
  });
  function confirmTwice(btn) {
    if (btn.dataset.sure === '1') { btn.dataset.sure = ''; btn.textContent = t('cat_gen_reset'); return true; }
    btn.dataset.sure = '1'; btn.textContent = t('sure'); setTimeout(() => { btn.dataset.sure = ''; btn.textContent = t('cat_gen_reset'); }, 3000);
    return false;
  }

  // manequim: ped na sua frente para editar / mannequin: a ped in front of you to edit
  let mannequinOn = false;
  $('qMannequin').addEventListener('click', () => {
    const want = !mannequinOn;
    post('mannequin', { on: want }).then((r) => {
      r = r || {};
      if (!r.ok) { toast(t('t_err', { e: r.err || '?' }), true); return; }
      mannequinOn = !!r.mannequin;
      $('qMannequin').classList.toggle('on', mannequinOn);
      onPedInfo(r);
      toast(t(mannequinOn ? 't_mannequin_on' : 't_mannequin_off'));
    });
  });

  // resgatar o ped (nunca deixar invisível) / rescue the ped (never leave it invisible)
  $('qRescue').addEventListener('click', () => {
    post('rescue').then((r) => {
      r = r || {};
      if (r.ok) { onPedInfo(r); toast(t(r.reset ? 't_rescued_reset' : 't_rescued')); }
      else toast(t('t_err', { e: r.err || '?' }), true);
    });
  });

  // copy only the skin (head + body meshes) from the loaded NPC
  $('npcSkin').addEventListener('click', () => {
    const skinCats = new Set(['heads', 'bodies_upper', 'bodies_lower'].map(joaat));
    const pieces = npc.pieces.filter((pc) => skinCats.has(toHash(pc.tag.category)));
    if (!pieces.length) { toast(t('t_no_skin'), true); return; }
    snapshot(); commitEditing();
    look.tags = look.tags.filter((tg) => !(tg.category && skinCats.has(toHash(tg.category))));
    const added = pieces.map((pc) => clone(pc.tag));
    added.forEach((tg) => look.tags.push(tg));
    editingIndex = null;
    renderLook();
    wearTags(added, [], t('t_list', { n: pieces.length })).then(() => { renderLook(); renderNpc(); updateMetaMode(); });
  });

  // free expression (any MetaPedExpression id)
  function exprIdVal() { const v = $('exprId').value.trim(); if (!v) return null; const n = /^0x/i.test(v) ? parseInt(v, 16) : parseInt(v, 10); return isNaN(n) ? null : n; }
  $('exprId').addEventListener('input', () => { const id = exprIdVal(); const v = id !== null ? (look.face[id] || 0) : 0; $('exprVal').value = Math.round(v * 100); paintRange($('exprVal')); $('exprValTxt').textContent = v.toFixed(2); });
  $('exprVal').addEventListener('pointerdown', beginEdit);
  $('exprVal').addEventListener('input', () => {
    const id = exprIdVal(); if (id === null) return;
    beginEdit();
    const v = +$('exprVal').value / 100; look.face[id] = v; $('exprValTxt').textContent = v.toFixed(2);
    sendFace(id, v);
  });
  $('exprVal').addEventListener('change', endEdit);

  // ------------------------------------------------------------------------
  // EXPRESSIONS (facial idle, facial mood, walk style, player mood)
  // ------------------------------------------------------------------------
  const FX = window.GPE_FACE || { facial: [], moods: [], locos: [] };
  const WHO_PT = { gen_male: 'Genérico masc.', gen_male_agro: 'Masc. agressivo', gen_male_timid: 'Masc. tímido', gen_female: 'Genérico fem.', gen_female_agro: 'Fem. agressiva', gen_female_timid: 'Fem. tímida',
    p_m_zero: 'Arthur', john_marston: 'John', dutch: 'Dutch', micah_bell: 'Micah', charles_smith: 'Charles', bill_williamson: 'Bill', hosea: 'Hosea', abigail_roberts: 'Abigail', uncle: 'Uncle', mp_male: 'MP masc.', javier: 'Javier', mrs_adler: 'Sadie' };
  const VAR_PT = { base: 'base', normal: 'normal', angry: 'bravo', happy: 'feliz', drunk: 'bêbado', injured: 'ferido', scared: 'assustado', sleeping: 'dormindo', nervous: 'nervoso', exertion: 'esforço', aiming: 'mirando', seductive: 'sedutor', underfire: 'sob fogo', brave: 'corajoso', curious: 'curioso', bitchy: 'arrogante', sad: 'triste', timid: 'tímido', cocky: 'convencido', smug: 'presunçoso', disgust: 'nojo', defuse: 'acalmando', shocked: 'chocado', talking: 'falando', cold: 'frio' };
  const FACES = FX.facial.map((f, i) => ({ i, who: f[0], v: f[1], anim: f[2], dict: f[3], low: (f[0] + ' ' + f[1] + ' ' + f[2]).toLowerCase() }));
  const PMOODS = [['pm_default', 0], ['pm_down', 1], ['pm_annoyed', 2], ['pm_drunk', 3], ['pm_upbeat', 4], ['pm_colter', 5], ['pm_beaver', 6], ['pm_prisoner', 7]];
  let faceFilter = { who: 'all', v: 'all', q: '' };
  const whoLabel = (w) => (lang === 'pt' && WHO_PT[w]) || w.replace(/_/g, ' ');
  const varLabel = (v) => (lang === 'pt' && VAR_PT[v]) || v.replace(/_/g, ' ');
  function buildExpr() {
    const whos = {}; FACES.forEach((f) => { whos[f.who] = (whos[f.who] || 0) + 1; });
    const order = Object.keys(whos).sort((a, b) => whos[b] - whos[a]);
    $('faceWho').innerHTML = `<button class="chip${faceFilter.who === 'all' ? ' active' : ''}" data-w="all">${esc(t('all'))}</button>` +
      order.map((w) => `<button class="chip${faceFilter.who === w ? ' active' : ''}" data-w="${w}">${esc(whoLabel(w))}<span class="n">${whos[w]}</span></button>`).join('');
    buildFaceVars();
    $('moodSel').innerHTML = `<option value="0">— ${esc(t('none'))} —</option>` + FX.moods.map((m) => `<option value="${m[1]}">${esc(m[0].replace(/^Mood/, '').replace(/([a-z])([A-Z])/g, '$1 $2'))}</option>`).join('');
    $('moodSel').value = String(look.mood || 0);
    $('locoChips').innerHTML = `<button class="chip${!look.loco ? ' active' : ''}" data-l="">${esc(t('w_clear'))}</button>` +
      FX.locos.map((l) => `<button class="chip${look.loco === l ? ' active' : ''}" data-l="${l}">${esc(l.replace(/_/g, ' '))}</button>`).join('');
    $('pmoodChips').innerHTML = PMOODS.map((m) => `<button class="chip${look.playerMood === m[1] ? ' active' : ''}" data-m="${m[1]}">${esc(t(m[0]))}</button>`).join('');
    $('facialCur').textContent = look.facial && look.facial.dict ? whoLabel(look.facial.dict.split('@')[1]) + ' · ' + look.facial.anim : '—';
    renderDmg();
  }
  // --- sujeira, sangue e marcas / dirt, blood and marks (APPLY_PED_DAMAGE_PACK) ---
  const DECALS = window.GPE_DECALS || [];
  const DMG = [
    ['dm_blood_face', ['PD_Blood_face_left', 'PD_Blood_face_right']], ['dm_blood_chest', ['PD_Blood_throat_chest']], ['dm_blood_spray', ['PD_Blood_Spray_FRONT_V1']],
    ['dm_blood_hands', ['PD_Dead_John_bloody_hands']], ['dm_blood_arms', ['PD_Blood_Soak_Left_Arm_Murder_for_Hire_Bump', 'PD_Blood_Soak_Right_Arm_Murder_for_Hire_Bump']],
    ['dm_animal', ['PD_Animal_attack_left_body']], ['dm_slash', ['PD_ODR6_Duster_Slash_Belly']], ['dm_throat', ['PD_Ped_Throat_slash']],
    ['dm_bruise', ['PD_Right_bruise_eye_A']], ['dm_beaten', ['PD_Mud2_Arthur_Bust_Nose_Lip_L']], ['dm_healed', ['PD_5_Day_Healed_A']],
    ['dm_mud_front', ['PD_Mud_Front_NoFade']], ['dm_mud_back', ['PD_Mud_Back_NoFade']],
    ['dm_mud_all', ['PD_Mud_Front_NoFade', 'PD_Mud_Back_NoFade', 'PD_Mud_Arm_L_NoFade', 'PD_Mud_Arm_R_NoFade', 'PD_Mud_Feet_NoFade', 'PD_Mud_Face_NoFade']],
    ['dm_mud_hands', ['PD_Mud_Hands']], ['dm_mud_face', ['PD_Mud_Face_NoFade']], ['dm_mud_blood', ['PD_Mud_Blood_Splatter_Body']],
    ['dm_face_dirt', ['PD_Face_Dirt']], ['dm_dusty', ['CC_DUSTY_full_Body_A']], ['dm_oil', ['PD_Oil_Soak_Body']], ['dm_muck', ['PD_Outhouse_Muck_Body_Face']],
    ['dm_vomit', ['PD_Vomit']], ['dm_snow', ['PD_Winter_2_Arthur_snow_shoulder']],
  ];
  const isBlood = (d) => /blood|bruise|animal|slash|throat|healed|bloody|melee|knuckle|cut_|bitten|wound|victim/i.test(d);
  let dmgQ = '';
  function renderDmg() {
    if (!$('dmgChips')) return;
    const cur = new Set(look.decals || []);
    $('dmgChips').innerHTML = DMG.map(([k, list], i) => `<button class="chip${list.every((d) => cur.has(d)) ? ' active' : ''}" data-dp="${i}">${esc(t(k))}</button>`).join('');
    const q = dmgQ.toLowerCase().split(/\s+/).filter(Boolean);
    const found = DECALS.filter((d) => q.every((w) => d.toLowerCase().indexOf(w) !== -1));
    $('dmgAllCount').textContent = found.length;
    $('dmgList').innerHTML = found.slice(0, 90).map((d) => `<button class="chip${cur.has(d) ? ' active' : ''}" data-dd="${esc(d)}">${esc(d.replace(/^PD_/, ''))}</button>`).join('');
    $('dmgCount').textContent = cur.size ? t('dmg_n', { n: cur.size }) : '';
    const w = +look.wet || 0; $('dmgWet').value = w; $('dmgWetVal').textContent = w + '%';
    $$('#dmgClean button').forEach((b) => b.classList.toggle('active', +b.dataset.c === (look.clean === undefined || look.clean === null ? -1 : +look.clean)));
  }
  function setDecals(list, extra) { setExpr(Object.assign({ decals: Array.from(new Set(list)) }, extra || {})); }
  $('dmgChips').addEventListener('click', (e) => {
    const b = e.target.closest('[data-dp]'); if (!b) return;
    const pack = DMG[+b.dataset.dp][1], cur = look.decals || [];
    const on = pack.every((d) => cur.includes(d));
    setDecals(on ? cur.filter((d) => !pack.includes(d)) : cur.concat(pack));
  });
  $('dmgList').addEventListener('click', (e) => {
    const b = e.target.closest('[data-dd]'); if (!b) return;
    const d = b.dataset.dd, cur = look.decals || [];
    setDecals(cur.includes(d) ? cur.filter((x) => x !== d) : cur.concat([d]));
  });
  $('dmgSearch').addEventListener('input', debounce(() => { dmgQ = $('dmgSearch').value.trim(); renderDmg(); }, 80));
  $('dmgWet').addEventListener('input', () => { $('dmgWetVal').textContent = $('dmgWet').value + '%'; });
  $('dmgWet').addEventListener('change', () => setExpr({ wet: +$('dmgWet').value }));
  $$('#dmgClean button').forEach((b) => b.addEventListener('click', () => setExpr({ clean: +b.dataset.c })));
  $('dmgClrBlood').addEventListener('click', () => setDecals((look.decals || []).filter((d) => !isBlood(d)), { dmgClear: 'blood' }));
  $('dmgClrDirt').addEventListener('click', () => setDecals((look.decals || []).filter((d) => isBlood(d)), { dmgClear: 'dirt' }));
  $('dmgClrAll').addEventListener('click', () => setExpr({ decals: [], wet: 0, clean: -1, dmgClear: 'all' }));
  function buildFaceVars() {
    const vars = {}; FACES.forEach((f) => { if (faceFilter.who === 'all' || f.who === faceFilter.who) vars[f.v] = (vars[f.v] || 0) + 1; });
    if (faceFilter.v !== 'all' && !vars[faceFilter.v]) faceFilter.v = 'all';
    $('faceVar').innerHTML = `<button class="chip${faceFilter.v === 'all' ? ' active' : ''}" data-v="all">${esc(t('all'))}</button>` +
      Object.keys(vars).sort().map((v) => `<button class="chip${faceFilter.v === v ? ' active' : ''}" data-v="${v}">${esc(varLabel(v))}<span class="n">${vars[v]}</span></button>`).join('');
  }
  const faceList = new VList($('faceList'), (row, f) => {
    if (look.facial && look.facial.dict === f.dict && look.facial.anim === f.anim) row.classList.add('cur');
    row.innerHTML = `<span class="nm">${esc(f.anim)}</span><span class="badge">${esc(whoLabel(f.who))} · ${esc(varLabel(f.v))}</span>`;
  }, (f) => setExpr({ facial: { dict: f.dict, anim: f.anim } }));
  function filterFaces(keep) {
    const q = faceFilter.q.split(/\s+/).filter(Boolean);
    const list = FACES.filter((f) => (faceFilter.who === 'all' || f.who === faceFilter.who) && (faceFilter.v === 'all' || f.v === faceFilter.v) && q.every((w) => f.low.indexOf(w) !== -1));
    $('faceCount').textContent = list.length;
    faceList.set(list, keep);
  }
  function setExpr(change) {
    snapshot();
    Object.assign(look, change);
    delete look.dmgClear;
    post('expression', change).then((r) => {
      if (!r.ok) { toast(t('t_anim_err'), true); return; }
      buildExpr(); faceList.refresh(); renderExport();
    });
  }
  $('faceWho').addEventListener('click', (e) => { const b = e.target.closest('.chip'); if (!b) return; faceFilter.who = b.dataset.w; buildExpr(); filterFaces(); });
  $('faceVar').addEventListener('click', (e) => { const b = e.target.closest('.chip'); if (!b) return; faceFilter.v = b.dataset.v; buildFaceVars(); filterFaces(); });
  $('faceSearch').addEventListener('input', debounce(() => { faceFilter.q = $('faceSearch').value.trim().toLowerCase(); filterFaces(); }, 80));
  $('facialClear').addEventListener('click', () => setExpr({ facial: {} }));
  $('moodSel').addEventListener('change', () => setExpr({ mood: +$('moodSel').value }));
  $('locoChips').addEventListener('click', (e) => { const b = e.target.closest('.chip'); if (b) setExpr({ loco: b.dataset.l }); });
  $('locoApply').addEventListener('click', () => { const v = $('locoFree').value.trim(); if (v) setExpr({ loco: v }); });
  $('pmoodChips').addEventListener('click', (e) => { const b = e.target.closest('.chip'); if (b) setExpr({ playerMood: +b.dataset.m }); });

  // ------------------------------------------------------------------------
  // ANIMATIONS
  // ------------------------------------------------------------------------
  const ANIM = window.GPE_ANIM || { emotes: [], scenarios: [] };
  const EMOTES = ANIM.emotes.map((e) => ({ name: e[0], cat: e[1], low: e[0].toLowerCase(), label: e[0].replace(/^KIT_EMOTE_[A-Z]+_/, '').replace(/_\d+$/, '').replace(/_/g, ' ').toLowerCase() }));
  const SCEN = ANIM.scenarios.map((n) => ({ name: n, low: n.toLowerCase(), label: n }));
  let animType = 'emote', emoteCat = -1;
  function buildEmoteCats() {
    const cats = [-1, 1, 5, 3, 2, 0];
    $('emoteCats').innerHTML = cats.map((c) => `<button class="chip${emoteCat === c ? ' active' : ''}" data-c="${c}">${esc(c === -1 ? t('all') : t('em_' + c))}</button>`).join('');
    $('emoteCats').hidden = animType !== 'emote';
  }
  const animList = new VList($('animList'), (row, a) => {
    row.innerHTML = `<span class="nm">${esc(a.label)}</span>${a.cat !== undefined ? '<span class="badge">' + esc(t('em_' + a.cat)) + '</span>' : ''}`;
  }, (a) => {
    const data = animType === 'emote' ? { type: 'emote', name: a.name, category: a.cat } : { type: 'scenario', name: a.name };
    armsOn = false; $('qArms').classList.remove('on');
    post('anim', data).then((r) => { if (!r.ok) toast(t('t_anim_err'), true); });
  });
  function filterAnims(keep) {
    const q = $('animSearch').value.trim().toLowerCase().split(/\s+/).filter(Boolean);
    const src = animType === 'emote' ? EMOTES : SCEN;
    const list = src.filter((a) => (animType !== 'emote' || emoteCat === -1 || a.cat === emoteCat) && q.every((w) => a.low.indexOf(w) !== -1));
    $('animCount').textContent = list.length;
    animList.set(list, keep);
  }
  seg($('animType'), 'a', (a) => {
    animType = a;
    $('animListBox').hidden = a === 'dict'; $('animList').hidden = a === 'dict'; $('animDictBox').hidden = a !== 'dict';
    buildEmoteCats(); if (a !== 'dict') filterAnims();
  });
  $('emoteCats').addEventListener('click', (e) => { const b = e.target.closest('.chip'); if (!b) return; emoteCat = +b.dataset.c; buildEmoteCats(); filterAnims(); });
  $('animSearch').addEventListener('input', debounce(() => filterAnims(), 80));
  $('animPlay').addEventListener('click', () => {
    armsOn = false; $('qArms').classList.remove('on');
    post('anim', { type: 'dict', dict: $('animDict').value.trim(), name: $('animName').value.trim(), loop: $('animLoop').checked })
      .then((r) => { if (!r.ok) toast(t('t_anim_err'), true); });
  });
  $('animStop').addEventListener('click', () => post('anim', { stop: true }));

  // ------------------------------------------------------------------------
  // PALETTES
  // ------------------------------------------------------------------------
  const pixTip = document.createElement('div'); pixTip.className = 'pixtip'; pixTip.hidden = true; document.body.appendChild(pixTip);
  function renderPalettes() {
    $('palList').innerHTML = DATA.palettes.map((p, i) => `<div class="palrow" data-i="${i}">
      <div class="row between"><b>${esc(p.name || t('unknown'))}</b><code data-copy="${p.hash}">${p.hash}</code></div>
      ${p.colors ? '<div class="palstrip">' + p.colors.map((c, j) => `<i style="background:#${c}" data-j="${j}"></i>`).join('') + '</div>' : `<div class="nopreview">${esc(t('no_preview'))}</div>`}
    </div>`).join('');
  }
  // Optional previews: web/img/palettes/0xHASH.png (256x1)
  function loadPaletteImages() {
    DATA.palettes.forEach((p) => {
      if (p.colors) return;
      const img = new Image();
      img.onload = () => {
        try {
          const c = document.createElement('canvas'); c.width = img.naturalWidth; c.height = 1;
          const ctx = c.getContext('2d'); ctx.drawImage(img, 0, 0);
          const d = ctx.getImageData(0, 0, c.width, 1).data; const cols = [];
          for (let x = 0; x < c.width; x++) cols.push(((1 << 24) + (d[x * 4] << 16) + (d[x * 4 + 1] << 8) + d[x * 4 + 2]).toString(16).slice(1));
          p.colors = cols; renderPalettes();
        } catch (e) { /* ignore */ }
      };
      img.src = 'img/palettes/' + p.hash.toUpperCase().replace('0X', '0x') + '.png';
    });
  }
  $('palList').addEventListener('mousemove', (e) => {
    const c = e.target.closest('.palstrip i');
    if (!c) { pixTip.hidden = true; return; }
    pixTip.textContent = '#' + c.dataset.j;
    pixTip.hidden = false; pixTip.style.left = (e.clientX + 12) + 'px'; pixTip.style.top = (e.clientY + 14) + 'px';
  });
  $('palList').addEventListener('mouseleave', () => { pixTip.hidden = true; });
  $('palList').addEventListener('click', (e) => {
    const code = e.target.closest('[data-copy]'); if (code) { copyText(code.dataset.copy); return; }
    const c = e.target.closest('.palstrip i'); if (!c) return;
    const p = DATA.palettes[+c.closest('.palrow').dataset.i];
    fieldInput('palette').value = p.name || p.hash; updateHint('palette'); renderPalStrip();
    setTint(activeTint, +c.dataset.j);
    toast(t('t_pal_use', { n: c.dataset.j, t: activeTint }));
  });

  // ------------------------------------------------------------------------
  // SCENE
  // ------------------------------------------------------------------------
  const CAM_PRESETS = { face: [0.60, 1.25, 0, 45], torso: [0.25, 2.0, 0, 48], full: [0.0, 3.4, 0, 50], legs: [-0.45, 2.2, 0, 48], feet: [-0.8, 1.7, 0, 48], back: [0.0, 3.4, 180, 50] };
  const WEATHERS = ['SUNNY', 'CLOUDS', 'OVERCAST', 'OVERCASTDARK', 'MISTY', 'FOG', 'DRIZZLE', 'RAIN', 'SHOWER', 'THUNDERSTORM', 'SNOWLIGHT', 'SNOW', 'BLIZZARD', 'SANDSTORM', 'HIGHPRESSURE'];
  let weather = '';
  let heading = 0;
  const orbit = { height: 0.0, dist: 3.4, angle: 0, fov: 50 };
  function buildScene() {
    $('camPresets').innerHTML = Object.keys(CAM_PRESETS).map((p) => `<button class="chip" data-p="${p}">${esc(t('cam_' + p))}</button>`).join('');
    $('weathers').innerHTML = `<button class="chip${weather === '' ? ' active' : ''}" data-w="">${esc(t('w_clear'))}</button>` +
      WEATHERS.map((w) => `<button class="chip${weather === w ? ' active' : ''}" data-w="${w}">${w.toLowerCase()}</button>`).join('');
    syncOrbitUi();
  }
  function syncOrbitUi() {
    $('camH').value = Math.round(orbit.height * 100); $('camHVal').textContent = orbit.height.toFixed(2);
    $('camD').value = Math.round(orbit.dist * 100); $('camDVal').textContent = orbit.dist.toFixed(1) + 'm';
    $('camR').value = orbit.angle; $('camRVal').textContent = orbit.angle + '°';
    $('fov').value = Math.round(orbit.fov); $('fovVal').textContent = Math.round(orbit.fov);
    ['camH', 'camD', 'camR', 'fov'].forEach((id) => paintRange($(id)));
    if (typeof paintZoom === 'function') paintZoom();
  }
  const sendOrbit = throttle(() => post('camera', { orbit: orbit }), 30);
  $('camPresets').addEventListener('click', (e) => {
    const b = e.target.closest('.chip'); if (!b) return;
    const p = CAM_PRESETS[b.dataset.p];
    orbit.height = p[0]; orbit.dist = p[1]; orbit.angle = p[2]; orbit.fov = p[3];
    $$('.chip', $('camPresets')).forEach((x) => x.classList.toggle('active', x === b));
    syncOrbitUi(); sendOrbit();
  });
  [['camH', 'height', 100], ['camD', 'dist', 100], ['camR', 'angle', 1], ['fov', 'fov', 1]].forEach((c) => {
    $(c[0]).addEventListener('input', () => { orbit[c[1]] = +$(c[0]).value / c[2]; syncOrbitUi(); sendOrbit(); });
  });
  function setFovUi(f) { orbit.fov = f; syncOrbitUi(); }
  // zoom rail (top-right): 14 ticks, more lit = more zoom (lower FOV)
  const TICKS = 14;
  $('zoomTicks').innerHTML = '<i></i>'.repeat(TICKS);
  function paintZoom() {
    const z = (110 - orbit.fov) / (110 - 12);
    $$('#zoomTicks i').forEach((el, i) => el.classList.toggle('on', (TICKS - i) / TICKS <= z + 0.001));
  }
  function zoomBy(d) { post('camera', { zoom: d }).then((r) => { if (r && r.fov) setFovUi(r.fov); else { orbit.fov = Math.max(12, Math.min(110, orbit.fov + d)); syncOrbitUi(); } }); }
  $('zoomIn').addEventListener('click', () => zoomBy(-5));
  $('zoomOut').addEventListener('click', () => zoomBy(5));
  $('zoomTicks').addEventListener('click', (e) => {
    const r = $('zoomTicks').getBoundingClientRect();
    const z = 1 - (e.clientY - r.top) / r.height;
    orbit.fov = Math.round(110 - z * (110 - 12)); syncOrbitUi(); post('camera', { fov: orbit.fov });
  });
  $('camFast').addEventListener('change', () => post('camera', { fast: $('camFast').checked }));
  $('camFree').addEventListener('change', () => setCam($('camFree').checked));
  $('camClose').addEventListener('click', () => setCamPanel(false));
  (function camPanelDrag() {
    const panel = $('camPanel'); let d = null;
    const pos = store.get('gpe_campanel', null);
    if (pos) { panel.style.left = pos.x + 'px'; panel.style.top = pos.y + 'px'; panel.style.right = 'auto'; }
    $('camHead').addEventListener('mousedown', (e) => {
      if (e.button !== 0 || e.target.closest('button')) return;
      const r = panel.getBoundingClientRect(); d = { dx: e.clientX - r.left, dy: e.clientY - r.top }; e.preventDefault();
    });
    window.addEventListener('mousemove', (e) => {
      if (!d) return;
      panel.style.right = 'auto';
      panel.style.left = Math.min(window.innerWidth - 80, Math.max(0, e.clientX - d.dx)) + 'px';
      panel.style.top = Math.min(window.innerHeight - 40, Math.max(0, e.clientY - d.dy)) + 'px';
    });
    window.addEventListener('mouseup', () => { if (d) { d = null; const r = panel.getBoundingClientRect(); store.set('gpe_campanel', { x: r.left, y: r.top }); } });
  })();

  const sendHeading = throttle((h) => post('pose', { heading: h }), 40);
  function setHeading(h) { heading = ((h % 360) + 360) % 360; $('heading').value = heading; paintRange($('heading')); $('headingVal').textContent = heading + '°'; sendHeading(heading); }
  $('heading').addEventListener('input', () => setHeading(+$('heading').value));
  $$('[data-h]').forEach((b) => b.addEventListener('click', () => setHeading(+b.dataset.h)));

  const sendHour = throttle((h) => post('world', { hour: h, minute: 0 }), 150);
  $('hour').addEventListener('input', () => { const h = +$('hour').value; $('hourVal').textContent = String(h).padStart(2, '0') + ':00'; sendHour(h); });
  $('weathers').addEventListener('click', (e) => {
    const b = e.target.closest('.chip'); if (!b) return;
    weather = b.dataset.w;
    $$('.chip', $('weathers')).forEach((x) => x.classList.toggle('active', x === b));
    post('world', { weather });
  });
  $('worldReset').addEventListener('click', () => { weather = ''; buildScene(); post('world', { reset: true }); });

  seg($('langSeg'), 'l', (l) => { lang = l; store.set('gpe_lang', l); applyLang(); });

  function buildKeys() {
    const rows = [['W A S D', t('k_move')], ['E / Q', t('k_updown')], ['Shift / Ctrl', t('k_fastslow')], ['← ↑ → ↓', t('k_rotate')], ['Mouse', t('k_mouse')]];
    $('camKeys').innerHTML = rows.map((r) => `<kbd>${r[0]}</kbd><span>${esc(r[1])}</span>`).join('');
    $('keysHelp').innerHTML = rows.concat([['H', t('k_hide')], ['Ctrl+Z / Ctrl+Y', t('k_undo')], ['Esc', t('k_close')]]).map((r) => `<kbd>${r[0]}</kbd><span>${esc(r[1])}</span>`).join('');
  }

  // ------------------------------------------------------------------------
  // Quick actions
  // ------------------------------------------------------------------------
  let camOn = false, armsOn = false, camPanelOn = false;
  // free camera (WASD / arrows)
  function setCam(v) {
    camOn = v;
    $('camFree').checked = v;
    heldKeys.clear();
    post('camera', { control: v });
  }
  function setCamPanel(v) {
    camPanelOn = v;
    $('qCam').classList.toggle('on', v);
    $('camPanel').hidden = !v || uiHidden;
    if (!v && camOn) setCam(false);
  }
  $('qCam').addEventListener('click', () => setCamPanel(!camPanelOn));
  $('qArms').addEventListener('click', () => { armsOn = !armsOn; $('qArms').classList.toggle('on', armsOn); post('pose', { arms: armsOn }); });
  // mode: '' or 'body' = only the clothes come off (any ped), 'head' = only the head stays
  function doUndress(mode) {
    snapshot(); look.undressed = true; look.undressMode = mode || ''; renderPedHeader();
    (look.tags.length || look.shop.length ? rebuild() : post('undress', { mode: mode || null })).then(() => toast(t('t_undress')));
  }
  $('qUndress').addEventListener('click', () => doUndress(''));
  $('undressBody').addEventListener('click', () => doUndress('body'));
  $('undressHead').addEventListener('click', () => doUndress('head'));
  $('qRandom').addEventListener('click', () => {
    post('randomOutfit').then((r) => {
      onPedInfo(r);
      if (typeof r.outfit === 'number') { snapshot(); look.outfit = r.outfit; look.undressed = false; renderPedHeader(); }
      toast(t('t_random'));
    });
  });
  $('qUndo').addEventListener('click', undo);
  $('qRedo').addEventListener('click', redo);
  $('qClean').addEventListener('click', () => post('clean').then(() => toast(t('t_cleaned'))));
  function applyOriginal(res) {
    if (!res.ok) { toast(t('t_err', { e: res.err || '?' }), true); return false; }
    onPedInfo(res);
    if (res.original) {
      const o = normalizeLook(clone(res.original));
      o.model = nameOf(o.model) || o.model;
      o.tags = o.tags.map((tg) => ({ drawable: pretty(tg.drawable), albedo: pretty(tg.albedo), normal: toHash(tg.normal) ? pretty(tg.normal) : '', material: toHash(tg.material) ? pretty(tg.material) : '', palette: toHash(tg.palette) ? pretty(tg.palette) : '', tint0: tg.tint0 || 0, tint1: tg.tint1 || 0, tint2: tg.tint2 || 0 }));
      look = o;
    }
    editingIndex = null; updateMetaMode(); selectShop(null);
    renderLook(); syncBodyUi(); pedList.refresh();
    return true;
  }
  function restoreOriginal() { snapshot(); post('restoreOriginal').then((r) => { if (applyOriginal(r)) toast(t('t_restored')); }); }
  // Empty ped: takes everything off (clothes, head and body) to build the ped from scratch
  function emptyPed() {
    snapshot();
    look.undressed = true; look.undressMode = 'all'; look.tags = []; look.shop = [];
    editingIndex = null; updateMetaMode(); selectShop(null); renderLook(); renderPedHeader();
    post('undress', { mode: 'all' }).then(() => toast(t('t_empty_ped')));
  }
  $('qRestore').addEventListener('click', emptyPed);
  $('restoreBtn').addEventListener('click', restoreOriginal);
  $('setOriginalBtn').addEventListener('click', () => post('setOriginal').then((r) => { if (r.ok) toast(t('t_original_set')); }));
  $('uiScale').value = store.get('gpe_ui', 100);
  function applyUiScale() { const v = +$('uiScale').value; $('uiScaleVal').textContent = v + '%'; document.documentElement.style.setProperty('--ui', v / 100); refreshLists(); }
  $('uiScale').addEventListener('input', applyUiScale);
  $('uiScale').addEventListener('change', () => store.set('gpe_ui', +$('uiScale').value));
  applyUiScale();

  $('qWalk').addEventListener('click', () => {
    setCam(false); closeAc();
    win.hidden = true; $('dock').hidden = true; $('rail').hidden = true; $('walkBanner').hidden = false;
    post('walk');
  });

  let historyBusy = false;
  function undo() {
    if (historyBusy) return;
    if (!history.length) { toast(t('t_nothing_undo')); return; }
    const prev = look;
    future.push(JSON.stringify(look));
    look = normalizeLook(JSON.parse(history.pop())); selectShop(null);
    afterHistory(prev);
  }
  function redo() {
    if (historyBusy) return;
    if (!future.length) { toast(t('t_nothing_redo')); return; }
    const prev = look;
    history.push(JSON.stringify(look));
    look = normalizeLook(JSON.parse(future.pop())); selectShop(null);
    afterHistory(prev);
  }
  function afterHistory(prev) {
    editingIndex = null; updateMetaMode(); updateUndo();
    renderLook(); syncBodyUi(); buildExpr();
    historyBusy = true;
    applyDiff(prev, look).then(() => { historyBusy = false; renderLook(); renderExport(); }, () => { historyBusy = false; });
  }
  // Desfazer/refazer peça por peça: tira só o que saiu e veste só o que entrou (sem reconstruir o ped,
  // que piscava e podia sumir). Troca de modelo, outfit ou loja ainda reconstrói.
  function applyDiff(a, b) {
    const same = (x, y) => JSON.stringify(x || null) === JSON.stringify(y || null);
    if (!a || toHash(a.model) !== toHash(b.model) || (+a.outfit || 0) !== (+b.outfit || 0) || !!a.undressed !== !!b.undressed || !same(a.shop, b.shop)) return rebuild();
    const key = (tg) => [toHash(tg.drawable), toHash(tg.albedo), toHash(tg.normal), toHash(tg.material), toHash(tg.palette), tg.tint0 | 0, tg.tint1 | 0, tg.tint2 | 0].join(':');
    const vis = (l) => (l.tags || []).filter((tg) => !tg.hidden && toHash(tg.drawable));
    const ak = new Set(vis(a).map(key)), bk = new Set(vis(b).map(key));
    const removed = vis(a).filter((tg) => !bk.has(key(tg)));
    const added = vis(b).filter((tg) => !ak.has(key(tg)));
    let p = Promise.resolve();
    removed.forEach((tg) => { p = p.then(() => takeOff(tg)); });
    if (added.length) p = p.then(() => wearTags(added.map(clone), []));
    return p.then(() => {
      const body = {};
      if (a.bodyType !== b.bodyType && b.bodyType) body.bodyType = b.bodyType;
      if (a.weight !== b.weight && b.weight != null) body.weight = b.weight;
      if (!same(a.face, b.face)) { const f = {}; Object.keys(Object.assign({}, a.face, b.face)).forEach((k) => { if ((a.face[k] || 0) !== (b.face[k] || 0)) f[k] = b.face[k] || 0; }); body.face = f; }
      if ((a.scale || 1) !== (b.scale || 1)) body.scale = b.scale || 1;
      const jobs = [];
      if (Object.keys(body).length) jobs.push(post('body', body));
      if (!same(a.skin, b.skin) && b.skin) jobs.push(post('skin', b.skin));
      return Promise.all(jobs);
    });
  }

  // ------------------------------------------------------------------------
  // Camera keyboard + mouse
  // ------------------------------------------------------------------------
  const KEYMAP = { w: 'W', a: 'A', s: 'S', d: 'D', ' ': 'Space', shift: 'Shift', control: 'Ctrl', q: 'Q', e: 'E', arrowup: 'UpArrow', arrowdown: 'DownArrow', arrowleft: 'LeftArrow', arrowright: 'RightArrow' };
  // câmera solta (igual ao Spawner): estas teclas sempre mexem a câmera; as setas só com "Câmera livre"
  // loose camera (like the Spawner): these keys always move the camera; arrows only with "Free camera"
  const LOOSE = new Set(['w', 'a', 's', 'd', ' ', 'shift', 'control', 'q', 'e']);
  const heldKeys = new Set();
  const isVisible = (el) => !!(el.offsetWidth || el.offsetHeight);
  const typing = (e) => /^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName) && e.target.type !== 'range' && e.target.type !== 'checkbox';

  document.addEventListener('keydown', (e) => {
    if (!isOpen) return;
    const k = e.key.toLowerCase();
    if (e.key === 'Escape') {
      if (!ac.el.hidden) { closeAc(); return; }
      if (uiHidden) { setHidden(false); return; }
      closeEditor(); return;
    }
    if (typing(e)) return;
    if ((e.ctrlKey || e.metaKey) && k === 'z') { e.preventDefault(); undo(); return; }
    if ((e.ctrlKey || e.metaKey) && k === 'y') { e.preventDefault(); redo(); return; }
    if (k === 'h') { setHidden(!uiHidden); return; }
    if (uiHidden && !camOn && !LOOSE.has(k)) { setHidden(false); return; }
    if (!camOn && !$('shopCar').hidden && isVisible($('shopCar')) && (k === 'arrowleft' || k === 'arrowright')) { e.preventDefault(); carStep(k === 'arrowleft' ? -1 : 1); return; }
    if (KEYMAP[k] && (camOn || LOOSE.has(k)) && (k === 'control' || !e.ctrlKey)) {
      e.preventDefault();
      if (!heldKeys.has(k)) { heldKeys.add(k); post('camera', { key: KEYMAP[k], down: true }); }
    }
  });
  document.addEventListener('keyup', (e) => {
    const k = e.key.toLowerCase();
    if (heldKeys.has(k)) { heldKeys.delete(k); post('camera', { key: KEYMAP[k], down: false }); }
  });
  window.addEventListener('blur', () => { if (heldKeys.size) { heldKeys.clear(); post('camera', { releaseKeys: true }); } });

  // drag on the empty screen (outside the window) rotates the camera, wheel zooms
  let mdrag = null, acc = { dx: 0, dy: 0 };
  const flushDrag = throttle(() => { if (acc.dx || acc.dy) { post('camera', { dx: acc.dx, dy: acc.dy }); acc.dx = 0; acc.dy = 0; } }, 16);
  const outside = (el) => !el.closest('.win, .ac, .campanel, .toasts, .dock, .zoom');
  document.addEventListener('mousedown', (e) => {
    if (!isOpen) return;
    if (uiHidden && !camOn) { setHidden(false); return; }
    if (!outside(e.target)) return;
    closeAc();
    mdrag = { x: e.clientX, y: e.clientY };
  });
  window.addEventListener('mousemove', (e) => {
    if (!mdrag) return;
    acc.dx += e.clientX - mdrag.x; acc.dy += e.clientY - mdrag.y;
    mdrag.x = e.clientX; mdrag.y = e.clientY;
    flushDrag();
  });
  window.addEventListener('mouseup', () => { mdrag = null; });
  document.addEventListener('wheel', (e) => {
    if (!isOpen || !outside(e.target)) return;
    post('camera', { zoom: e.deltaY > 0 ? 2 : -2 }).then((r) => { if (r && r.fov) setFovUi(r.fov); });
  }, { passive: true });
  document.addEventListener('contextmenu', (e) => e.preventDefault());

  // ------------------------------------------------------------------------
  // Open / close (messages from Lua)
  // ------------------------------------------------------------------------
  let isOpen = false;
  function openEditor(msg) {
    isOpen = true;
    if (msg && msg.resource) RES = msg.resource;
    if (msg && msg.customPeds) addCustomPeds(msg.customPeds);
    const savedLang = store.get('gpe_lang', null);
    lang = savedLang || (msg && msg.language) || lang;
    if (!I18N[lang]) lang = 'pt';
    if (msg && msg.ped) {
      onPedInfo(Object.assign({ ok: true }, msg.ped));
      if (!look.model || toHash(look.model) !== toHash(msg.ped.model)) look = emptyLook(nameOf(msg.ped.model) || msg.ped.model, 0);
    }
    win.hidden = false; setHidden(false);
    $('dock').hidden = false; $('rail').hidden = false;
    $('walkBanner').hidden = true;
    applyLang();
    fabSetOpen(store.get('gpe_fab', false));
    loadNames(); loadLooks(); loadCodex();
    if (msg && Array.isArray(msg.materials)) CFG_MATS = msg.materials;
    if (!openEditor.palLoaded) { openEditor.palLoaded = true; loadPaletteImages(); }
    fillPedDatalist();
    showTab(store.get('gpe_tab', 'peds'));
    updateUndo();
  }
  function closeEditor() {
    if (!isOpen) return;
    isOpen = false;
    setCam(false); setCamPanel(false); closeAc();
    win.hidden = true; $('dock').hidden = true; $('rail').hidden = true; $('camPanel').hidden = true; $('fab').hidden = true; $('notes').hidden = true; $('walkBanner').hidden = true; $('hiddenBanner').hidden = true;
    post('close');
  }




  // ------------------------------------------------------------------------
  // PRÉVIAS DE TEXTURA (Deluxe) / TEXTURE PREVIEWS
  // Miniaturas tiradas do jogo, em folhas no site (aulas.gardenstudios.org/texturas/peds).
  // A cor no jogo é pintada aqui com a paleta e os tints (paletas locais em img/palettes/full_0xHASH.png).
  // ------------------------------------------------------------------------
  var TXP = { url: 'https://aulas.gardenstudios.org/texturas/peds/', idx: null, img: {}, pal: {}, on: true };
  function txIndex() {
    if (TXP.idx) return TXP.idx;
    TXP.idx = new Map();
    const D = window.GPE_PEDTEX; if (!D) return TXP.idx;
    TXP.grid = D.grid; TXP.tile = D.tile;
    Object.keys(D.kinds).forEach((k) => D.kinds[k].forEach((n, i) => TXP.idx.set(joaat(n) >>> 0, { k, i, n })));
    return TXP.idx;
  }
  // nome/hash -> { k, i, n } da miniatura / thumb lookup
  function txFind(v) { if (!v) return null; return txIndex().get(toHash(v) >>> 0) || null; }
  // material "_m" -> texturas _ma e _mb / "_m" material -> its _ma and _mb textures
  function txMat(v) {
    const n = String(pretty(v) || '').toLowerCase();
    const b = n.replace(/_m$/, '');
    if (b === n) return [null, null];
    return [txFind(b + '_ma'), txFind(b + '_mb')];
  }
  function txStyle(e, kind) {
    if (!e || !TXP.on) return '';
    const k = kind || e.k, G = TXP.grid, PER = G * G, s = Math.floor(e.i / PER), j = e.i % PER;
    const pc = (v) => (v * 100 / (G - 1)).toFixed(3) + '%';
    return `background-image:url('${TXP.url}${k}_${String(s).padStart(3, '0')}.webp');background-size:${G * 100}% ${G * 100}%;background-position:${pc(j % G)} ${pc(Math.floor(j / G))}`;
  }
  // carrega a folha com CORS para ler os pixels / loads the sheet with CORS to read pixels
  function txSheet(k, s) {
    const key = k + s;
    if (!TXP.img[key]) TXP.img[key] = new Promise((res) => {
      const im = new Image(); im.crossOrigin = 'anonymous';
      im.onload = () => res(im); im.onerror = () => res(null);
      im.src = TXP.url + k + '_' + String(s).padStart(3, '0') + '.webp';
    });
    return TXP.img[key];
  }
  async function txPixels(e, kind) {
    if (!e) return null;
    const k = kind || e.k, PER = TXP.grid * TXP.grid, T = TXP.tile;
    const im = await txSheet(k, Math.floor(e.i / PER)); if (!im) return null;
    const j = e.i % PER, c = document.createElement('canvas'); c.width = T; c.height = T;
    const x = c.getContext('2d'); x.drawImage(im, (j % TXP.grid) * T, Math.floor(j / TXP.grid) * T, T, T, 0, 0, T, T);
    try { return x.getImageData(0, 0, T, T); } catch (err) { return null; } // sem CORS ainda
  }
  function txPalette(h) {
    h = '0x' + (h >>> 0).toString(16).toUpperCase().padStart(8, '0');
    if (!TXP.pal[h]) TXP.pal[h] = new Promise((res) => {
      const im = new Image();
      im.onload = () => { try { const c = document.createElement('canvas'); c.width = im.naturalWidth; c.height = im.naturalHeight; const x = c.getContext('2d'); x.drawImage(im, 0, 0); res({ w: c.width, h: c.height, d: x.getImageData(0, 0, c.width, c.height).data }); } catch (e) { res(null); } };
      im.onerror = () => res(null);
      im.src = 'img/palettes/full_' + h + '.png';
    });
    return TXP.pal[h];
  }
  // pinta a máscara do albedo com a paleta: tint0 = canal verde, tint1 = vermelho, tint2 = azul
  // paints the albedo mask: tint0 = green channel, tint1 = red, tint2 = blue
  function txIsMask(d) {
    let n = 0, m = 0;
    for (let i = 0; i < d.length; i += 16) { const r = d[i], g = d[i + 1], b = d[i + 2], mx = Math.max(r, g, b), mn = Math.min(r, g, b); n++; if (mx > 20 && (mx - mn) / mx > 0.55) m++; }
    return m / n > 0.35;
  }
  function txRecolor(img, pal, t) {
    const d = img.data, out = new ImageData(img.width, img.height), o = out.data;
    const ch = [1, 0, 2];
    for (let p = 0; p < d.length; p += 4) {
      let r = 0, g = 0, b = 0, ws = 1e-6;
      for (let c = 0; c < 3; c++) {
        const v = d[p + ch[c]] / 255; if (v <= 0) continue;
        const w = v * v, row = Math.min(t[c] | 0, pal.h - 1), col = Math.min(63, (v * 55) | 0), q = (row * pal.w + col) * 4;
        r += pal.d[q] * w; g += pal.d[q + 1] * w; b += pal.d[q + 2] * w; ws += w;
      }
      o[p] = r / ws; o[p + 1] = g / ws; o[p + 2] = b / ws; o[p + 3] = 255;
    }
    return out;
  }
  // bolinha 3D: albedo + relevo do normal + brilho do material / 3D ball: albedo + normal relief + material shine
  function txBall(cv, alb, nrm, ma) {
    const S = cv.width, x2 = cv.getContext('2d'), out = x2.createImageData(S, S), o = out.data, T = alb.width;
    const L = [-0.5, 0.6, 0.65], Ln = Math.hypot(...L); L[0] /= Ln; L[1] /= Ln; L[2] /= Ln;
    const H = [L[0], L[1], L[2] + 1], Hn = Math.hypot(...H); H[0] /= Hn; H[1] /= Hn; H[2] /= Hn;
    for (let py = 0; py < S; py++) for (let px = 0; px < S; px++) {
      const X = px / (S - 1) * 2 - 1, Y = py / (S - 1) * 2 - 1, r2 = X * X + Y * Y, q = (py * S + px) * 4;
      if (r2 > 1) { o[q + 3] = 0; continue; }
      const Z = Math.sqrt(1 - r2);
      const u = Math.floor(((Math.atan2(X, Z) / Math.PI + 1) / 2 * 2 % 1) * (T - 1)), v = Math.floor((Y + 1) / 2 * (T - 1)), t = (v * T + u) * 4;
      let nx = X, ny = -Y, nz = Z;
      if (nrm) { nx += (nrm.data[t] / 127.5 - 1) * 0.5; ny += (nrm.data[t + 1] / 127.5 - 1) * 0.5; const nn = Math.hypot(nx, ny, nz); nx /= nn; ny /= nn; nz /= nn; }
      const rough = ma ? ma.data[t + 1] / 255 : 0.7;
      const dif = Math.max(0, nx * L[0] + ny * L[1] + nz * L[2]);
      const sp = Math.pow(Math.max(0, nx * H[0] + ny * H[1] + nz * H[2]), 8 + 40 * (1 - rough)) * 0.55 * (1 - rough) * 255;
      for (let c = 0; c < 3; c++) o[q + c] = Math.min(255, alb.data[t + c] * (0.2 + 0.85 * dif) + sp);
      o[q + 3] = 255;
    }
    x2.putImageData(out, 0, 0);
  }
  // card de prévia na Metatag / preview card in Metatag
  let txGen = 0;
  async function texPrevRender() {
    const box = $('texPrev'); if (!box) return;
    const tag = { albedo: fieldInput('albedo').value.trim(), normal: fieldInput('normal').value.trim(), material: fieldInput('material').value.trim(), palette: fieldInput('palette').value.trim() };
    const tints = [0, 1, 2].map((i) => +$$('#metaTints .tint')[i].querySelector('input[type=number]').value || 0);
    const a = txFind(tag.albedo), n = txFind(tag.normal), mm = txMat(tag.material);
    if (!a && !n && !mm[0]) { box.hidden = true; return; }
    box.hidden = false;
    const tiles = [['ac', a, t('tp_game')], ['ab', a, t('tp_albedo')], ['nm', n, t('tp_normal')], ['ma', mm[0], t('tp_ma')], ['mb', mm[1], t('tp_mb')]];
    box.querySelector('.tp-tiles').innerHTML = tiles.map(([k, e, l]) => `<div class="tp${e ? '' : ' off'}" data-k="${k}"><i ${k === 'ac' ? 'data-live="1"' : ''} style="${e ? txStyle(e, k === 'ac' ? 'ac' : null) : ''}"></i><span>${esc(l)}</span></div>`).join('');
    const gen = ++txGen;
    const [A, N, M] = await Promise.all([txPixels(a, 'ab'), txPixels(n), txPixels(mm[0])]);
    if (gen !== txGen) return;
    let col = A;
    const ph = toHash(tag.palette) >>> 0;
    if (A && ph && txIsMask(A.data)) { const pal = await txPalette(ph); if (gen !== txGen) return; if (pal) col = txRecolor(A, pal, tints); }
    const live = box.querySelector('[data-live]');
    if (col && live) { const c = document.createElement('canvas'); c.width = col.width; c.height = col.height; c.getContext('2d').putImageData(col, 0, 0); live.style.cssText = `background-image:url(${c.toDataURL()});background-size:cover`; }
    const ball = box.querySelector('canvas');
    if (col) { ball.hidden = false; txBall(ball, col, N, M); } else ball.hidden = true;
    box.querySelector('.tp-note').textContent = A ? '' : t('tp_cors');
  }
  var texPrevSoon = debounce(texPrevRender, 160);
  $('metaTints').addEventListener('input', () => texPrevSoon());
  $('metaTints').addEventListener('click', () => texPrevSoon());

  // ------------------------------------------------------------------------
  // GUIA DE TECIDOS (aba lateral) / FABRIC GUIDE (side drawer)
  // Tecido = <material> · Estampa = <albedo> · Combinação = material + paleta + tints
  // ------------------------------------------------------------------------
  var fab = { open: false, tab: 'tec', kind: '', q: '', ready: false, type: '', lim: 60 }; // var: outras funções checam antes da criação
  const L = (o) => (o && (o[lang] || o.pt || o.en)) || '';
  const dots = (n) => '●'.repeat(n) + '○'.repeat(3 - n);
  function fabPieces() {
    if (!fab || !fab.ready) return;
    const sel = $('fabPiece');
    sel.innerHTML = `<option value="-1">＋ ${esc(t('fab_new'))}</option>` + look.tags.map((tg, i) =>
      `<option value="${i}">#${i + 1}  ${esc((tg.category ? catName(tg.category, tg.drawable) + ' · ' : '') + pieceTitle(tg))}</option>`).join('');
    sel.value = editingIndex === null ? '-1' : String(editingIndex);
  }
  function fabMatch(f) {
    const q = fab.q; if (!q) return true;
    const hay = [L(f.name), L(f.desc), L(f.use), f.material, f.albedo, f.palette, f.kind].join(' ').toLowerCase();
    return q.split(/\s+/).every((w) => hay.indexOf(w) !== -1);
  }
  function fabCur(k) { const v = fieldInput(k) ? fieldInput(k).value.trim() : ''; return v ? toHash(k === 'material' ? fixMat(v) : v) >>> 0 : 0; }
  function fabCard(f, kind, i) {
    const img = f.img ? `style="background-image:url('img/${esc(f.img)}')"` : (f.albedo && txFind(f.albedo) ? `style="${txStyle(txFind(f.albedo), f.kind === 'aceita_cor' ? 'ab' : 'ac')}"` : '');
    let on = false, code = '';
    if (kind === 'tec' || kind === 'team') { code = f.material; on = fabCur('material') === (toHash(f.material) >>> 0); }
    else if (kind === 'est') { code = f.albedo; on = fabCur('albedo') === (toHash(f.albedo) >>> 0); }
    else { code = f.material + ' + ' + f.palette + ' · ' + f.tints.join('/'); on = fabCur('material') === (toHash(f.material) >>> 0) && fabCur('palette') === (toHash(f.palette) >>> 0); }
    const meters = kind === 'tec' ? `<div class="meters"><span>${esc(t('fab_shine'))} <i>${dots(f.shine)}</i></span><span>${esc(t('fab_metal'))} <i>${dots(f.metal)}</i></span><span>${esc(t('fab_rough'))} <i>${dots(f.rough)}</i></span></div>` : '';
    const use = f.use ? `<span class="use">${esc(t('fab_use'))}: ${esc(L(f.use))}</span>` : '';
    return `<button class="fcard${on ? ' on' : ''}" data-fk="${kind}" data-fi="${i}">
      <div class="sw${img ? '' : ' blank'}" ${img}>${on ? '<em>' + esc(t('fab_on')) + '</em>' : ''}</div>
      <div class="fx"><b>${esc(L(f.name) || f.label || '?')}</b>${f.desc ? '<p>' + esc(L(f.desc)) + '</p>' : ''}${meters}${use}<code data-copy="${esc(code)}" title="${esc(t('fab_copy'))}">${esc(code)}</code></div></button>`;
  }
  // biblioteca do jogo: r = [material, usos, peds, tipo, dica, palavras, paleta, t0, t1, t2, drawable, albedo, normal, ped]
  const GTYPES = ['tecido', 'couro', 'metal', 'chapeu', 'corpo', 'cabelo', 'olhos', 'outros'];
  const GIMG = { tecido: 'algodao', couro: 't_couro', metal: 'metalico', chapeu: 't_chapeu', corpo: 't_pele', cabelo: 't_cabelo', olhos: 't_olhos', outros: 't_outros',
    renda: 't_renda', linho: 't_linho', gala: 'cetim', pena: 't_pena', palha: 't_chapeu', pelo: 't_cabelo' };
  const gLabel = (k) => t('fab_t_' + k);
  let GLOW = null;
  function gMatch(r, i) {
    if (fab.type && fab.type !== r[3] && r[4].split(',').indexOf(fab.type) === -1) return false;
    if (!fab.q) return true;
    if (!GLOW) GLOW = MATDB.map((x) => (x[0] + ' ' + x[3] + ' ' + gLabel(x[3]) + ' ' + x[4] + ' ' + x[5] + ' ' + x[6] + ' ' + x[10] + ' ' + x[13]).toLowerCase());
    const h = GLOW[i];
    return fab.q.split(/\s+/).every((w) => h.indexOf(w) !== -1);
  }
  function gCard(r, i) {
    const hint = r[4] ? r[4].split(',')[0] : '';
    const img = 'tecidos/' + (GIMG[hint] || GIMG[r[3]] || 't_outros') + '.webp';
    const real = txFind(r[11]);
    const on = fabCur('material') === (toHash(r[0]) >>> 0);
    const title = (hint ? gLabel(hint) + ' · ' : '') + gLabel(r[3]) + (r[5] ? ' · ' + r[5] : '');
    return `<div class="fcard${on ? ' on' : ''}" data-fk="jogo" data-fi="${i}" role="button">
      <div class="sw" style="${real ? txStyle(real, 'ac') : "background-image:url('img/" + img + "')"}">${on ? '<em>' + esc(t('fab_on')) + '</em>' : ''}</div>
      <div class="fx"><b>${esc(title)}</b><p>${esc(t('fab_g_used', { n: r[1], p: r[2] }))}</p>
      <span class="use">${esc(t('fab_g_sample'))}: ${esc(pretty(r[13]))} · ${esc(pretty(r[10]))}</span>
      <span class="use">${esc(r[6])} · ${r[7]}/${r[8]}/${r[9]}</span>
      <code data-copy="${esc(r[0])}" title="${esc(t('fab_copy'))}">${esc(r[0])}</code>
      <div class="acts"><span data-act="mat">${esc(t('fab_g_apply'))}</span><span data-act="pal">${esc(t('fab_g_withpal'))}</span><span data-act="sample">${esc(t('fab_g_piece'))}</span></div></div></div>`;
  }
  function fabTeam() {
    return Object.keys(NAMES).filter((k) => k.indexOf('mat:') === 0).map((k) => ({ material: pretty(hex8(toHash(k.slice(4)))), label: NAMES[k] }));
  }
  function renderFab() {
    if (!fab || !fab.ready || !fab.open) return;
    $$('#fabTabs button').forEach((b) => b.classList.toggle('on', b.dataset.ft === fab.tab));
    const box = $('fabBody'), guide = fab.tab === 'guia';
    $('fabSearchRow').hidden = guide; $('fabKeepRow').hidden = fab.tab !== 'est';
    $('fabKinds').hidden = fab.tab !== 'est' && fab.tab !== 'jogo';
    let html = '', n = 0;
    if (guide) {
      const gi = (ic, k) => `<div class="gi"><i>${ic}</i><span>${esc(t(k))}</span></div>`;
      html = `<div class="fab-guide"><p class="fab-note">${esc(t('fab_g_intro'))}</p>${gi('3D', 'fab_g_drawable')}${gi('AB', 'fab_g_albedo')}${gi('NM', 'fab_g_normal')}${gi('M', 'fab_g_material')}${gi('PAL', 'fab_g_palette')}${gi('±', 'fab_g_pals')}${gi('Au', 'fab_g_metal')}${gi('0x', 'fab_g_unknown')}${gi('?', 'fab_g_cat')}${gi('DB', 'fab_g_db')}</div>`;
    } else if (fab.tab === 'tec') {
      const list = FAB.tecidos.map((f, i) => [f, i]).filter((x) => fabMatch(x[0]));
      html = list.map((x) => fabCard(x[0], 'tec', x[1])).join(''); n = list.length;
      const team = fabTeam().map((f, i) => [f, i]).filter((x) => !fab.q || (x[0].label + ' ' + x[0].material).toLowerCase().indexOf(fab.q) !== -1);
      if (team.length) { html += `<div class="fab-sec">${esc(t('fab_team'))}</div>` + team.map((x) => fabCard(x[0], 'team', x[1])).join(''); n += team.length; }
    } else if (fab.tab === 'est') {
      // 05/12: só as estampas do sexo do ped (f / m) e as que servem nos dois (u)
      const sx = typeof pedInfo.male === 'boolean' ? (pedInfo.male ? 'm' : 'f') : '';
      const okSex = (f) => !sx || !f.sex || f.sex === 'u' || f.sex === sx;
      const kinds = Array.from(new Set(FAB.estampas.filter(okSex).map((f) => f.kind).filter(Boolean)));
      $('fabKinds').innerHTML = `<button data-kind="" class="${fab.kind ? '' : 'on'}">${esc(t('fab_all'))}</button>` + kinds.map((k) => `<button data-kind="${esc(k)}" class="${fab.kind === k ? 'on' : ''}">${esc(t('fab_kind_' + k) || k)}</button>`).join('');
      const list = FAB.estampas.map((f, i) => [f, i]).filter((x) => okSex(x[0]) && (!fab.kind || x[0].kind === fab.kind) && fabMatch(x[0]));
      html = `<p class="fab-note">${esc(t('fab_est_note'))}</p>` + list.map((x) => fabCard(x[0], 'est', x[1])).join(''); n = list.length;
    } else if (fab.tab === 'jogo') {
      const cnt = {}; MATDB.forEach((r) => { cnt[r[3]] = (cnt[r[3]] || 0) + 1; r[4].split(',').forEach((h) => { if (h) cnt[h] = (cnt[h] || 0) + 1; }); });
      const keys = GTYPES.concat(['gala', 'linho', 'renda', 'pena', 'pelo']).filter((k) => cnt[k]);
      $('fabKinds').innerHTML = `<button data-type="" class="${fab.type ? '' : 'on'}">${esc(t('fab_all'))}<span class="n">${MATDB.length}</span></button>` +
        keys.map((k) => `<button data-type="${k}" class="${fab.type === k ? 'on' : ''}">${esc(gLabel(k))}<span class="n">${cnt[k]}</span></button>`).join('');
      const list = []; MATDB.forEach((r, i) => { if (gMatch(r, i)) list.push(i); });
      html = `<p class="fab-note">${esc(t('fab_g_note'))}</p>` + list.slice(0, fab.lim).map((i) => gCard(MATDB[i], i)).join('') +
        (list.length > fab.lim ? `<button class="fab-more" id="fabMore">${esc(t('fab_g_more', { n: list.length - fab.lim }))}</button>` : '');
      n = list.length;
    } else {
      const list = FAB.combos.map((f, i) => [f, i]).filter((x) => fabMatch(x[0]));
      html = list.map((x) => fabCard(x[0], 'combo', x[1])).join(''); n = list.length;
      // cores prontas do jogo (assets_tints.ymt) / game colour presets
      const cores = (FAB.cores || []).map((c, i) => [c, i]).filter((x) => !fab.q || x[0].join(' ').toLowerCase().indexOf(fab.q) !== -1);
      if (cores.length) {
        html += `<div class="fab-sec">${esc(t('fab_cores'))}</div><p class="fab-note">${esc(t('fab_cores_note'))}</p><div class="fab-cores">` +
          cores.map(([c, i]) => `<button class="fcor" data-ci="${i}" title="${esc(c[0] + ' · ' + c.slice(1).join(' / '))}"><span class="swatches">${swatches({ palette: c[0], tint0: c[1], tint1: c[2], tint2: c[3] })}</span><small>${esc(String(pretty(c[0]) || c[0]).replace('metaped_tint_', ''))}</small></button>`).join('') + '</div>';
        n += cores.length;
      }
    }
    box.innerHTML = html || `<div class="empty">${esc(t('no_results'))}</div>`;
    $('fabCount').textContent = guide ? '' : t('fab_cnt', { n });
  }
  function fabMark() { if (fab && fab.open) renderFab(); }
  function fabSetOpen(v) {
    fab.open = v; store.set('gpe_fab', v);
    $('fab').hidden = !v || uiHidden || !isOpen;
    $('rail').hidden = v || uiHidden || !isOpen;
    $('btnFab').classList.toggle('on', v);
    document.body.classList.toggle('fab-open', v);
    if (v) { fabPieces(); renderFab(); }
  }
  function fabPick(kind, i) {
    let f, msgKey;
    if (kind === 'tec') f = FAB.tecidos[i]; else if (kind === 'team') f = fabTeam()[i]; else if (kind === 'est') f = FAB.estampas[i];
    else if (kind === 'cor') { const c = (FAB.cores || [])[i]; if (!c) return; f = { name: { pt: c[0] + ' ' + c.slice(1).join('/') }, palette: c[0], tints: c.slice(1), cor: true }; }
    else f = FAB.combos[i];
    if (!f) return;
    const set = (k, v) => { fieldInput(k).value = v; updateHint(k); };
    if (kind === 'tec' || kind === 'team') { set('material', f.material); msgKey = 't_fab_mat'; }
    else if (kind === 'est') {
      set('albedo', f.albedo); msgKey = 't_fab_est';
      if (f.material) set('material', f.material);   // estampa que pede um material próprio (ex.: renda que aceita cor) / print that needs its own material
      if (f.kind === 'aceita_cor') {
        // estampa que aceita cor: precisa de paleta / colourable print: needs a palette
        if (!fieldInput('palette').value.trim()) { set('palette', 'metaped_tint_generic'); [20, 60, 100].forEach((v, x) => setTint(x, v, true)); }
      } else if (!$('fabKeepPal').checked) { set('palette', ''); [0, 1, 2].forEach((x) => setTint(x, 0, true)); }
    } else {
      if (f.material) set('material', f.material);
      set('palette', f.palette);
      (f.tints || []).forEach((v, x) => setTint(x, v, true)); msgKey = 't_fab_combo';
    }
    renderPalStrip(); if (typeof renderPalMarker === 'function') renderPalMarker();
    const name = L(f.name) || f.label || '';
    if (!fieldInput('drawable').value.trim()) { toast(t('t_fab_set', { n: name })); renderFab(); return; }
    if ($('fabLive').checked) { applyMeta(); toast(t(msgKey, { n: name })); }
    else { livePreview(); toast(t('t_fab_set', { n: name })); }
    renderFab();
  }
  function gPick(i, act) {
    const r = MATDB[i]; if (!r) return;
    const set = (k, v) => { fieldInput(k).value = v; updateHint(k); };
    const title = gLabel(r[3]) + (r[5] ? ' · ' + r[5] : '');
    if (act === 'sample') {
      // peça de exemplo: veste a peça original do NPC (com doador) como peça nova
      commitEditing(); editingIndex = null; updateMetaMode();
      loadTag({ drawable: r[10], albedo: r[11], normal: r[12], material: r[0], palette: r[6], tint0: r[7], tint1: r[8], tint2: r[9] });
      const tag = currentTag(); tag.srcModel = r[13]; tag.srcOutfit = 0; tag.src = r[13] + ' #0';
      snapshot(); look.tags.push(tag); editingIndex = look.tags.length - 1; renderLook();
      wearTags([tag], [], t('t_fab_mat', { n: title })).then(() => { renderLook(); updateMetaMode(); renderFab(); });
      return;
    }
    set('material', r[0]);
    if (act === 'pal') { set('palette', r[6]); [r[7], r[8], r[9]].forEach((v, x) => setTint(x, v, true)); renderPalStrip(); if (typeof renderPalMarker === 'function') renderPalMarker(); }
    if (!fieldInput('drawable').value.trim()) { toast(t('t_fab_set', { n: title })); renderFab(); return; }
    if ($('fabLive').checked) { applyMeta(); toast(t('t_fab_mat', { n: title })); } else { livePreview(); toast(t('t_fab_set', { n: title })); }
    renderFab();
  }
  $('btnFab').addEventListener('click', () => fabSetOpen(!fab.open));
  $('fabClose').addEventListener('click', () => fabSetOpen(false));
  $('fabTabs').addEventListener('click', (e) => { const b = e.target.closest('[data-ft]'); if (!b) return; fab.tab = b.dataset.ft; store.set('gpe_fab_tab', fab.tab); renderFab(); });
  $('fabKinds').addEventListener('click', (e) => {
    const b = e.target.closest('[data-kind],[data-type]'); if (!b) return;
    if (b.dataset.type !== undefined) { fab.type = b.dataset.type; fab.lim = 60; } else fab.kind = b.dataset.kind;
    renderFab(); $('fabBody').scrollTop = 0;
  });
  $('fabSearch').addEventListener('input', debounce(() => { fab.q = $('fabSearch').value.trim().toLowerCase(); fab.lim = 60; renderFab(); }, 150));
  $('fabSearch').addEventListener('keydown', (e) => e.stopPropagation());
  $('fabPiece').addEventListener('change', () => { editPiece(+$('fabPiece').value); renderFab(); });
  $('fabBody').addEventListener('click', (e) => {
    const c = e.target.closest('[data-copy]');
    if (c) { e.stopPropagation(); copyText(c.dataset.copy); return; }
    if (e.target.closest('#fabMore')) { const st = $('fabBody').scrollTop; fab.lim += 60; renderFab(); $('fabBody').scrollTop = st; return; }
    const cb = e.target.closest('.fcor'); if (cb) { fabPick('cor', +cb.dataset.ci); return; }
    const b = e.target.closest('.fcard'); if (!b) return;
    const act = e.target.closest('[data-act]');
    if (b.dataset.fk === 'jogo') { gPick(+b.dataset.fi, act ? act.dataset.act : 'mat'); return; }
    fabPick(b.dataset.fk, +b.dataset.fi);
  });
  fab.tab = store.get('gpe_fab_tab', 'tec');
  fab.ready = true;

  // ------------------------------------------------------------------------
  // AJUSTE DE CHAPÉU / HAT FITTING
  // Chapéu-objeto preso no osso da cabeça; números salvos para refazer o chapéu do outfit no Blender.
  // ------------------------------------------------------------------------
  const HAT_MODELS = ['p_hatbowler01x', 'p_hattophat01x', 'p_sadiehat01x', 'p_flamboyanthat_01x', 'p_hat02x', 'p_hat03x', 'p_hat_036', 'p_hatconfed02x',
    'p_valsheriff_hat', 'p_cs_hat01x', 'p_cs_arthurhat01x', 'p_cs_marstonhat01x', 'p_cs_dutchhattux', 'p_cs_charleshat01x', 'p_cs_hoseahat', 'p_cs_seanhat01x01',
    'p_cs_unclehat01x', 'p_cs_beggarhat01x', 'p_cs_nblpolicehat01x', 'p_dis_hat_mr1_051', 'mp001_p_gunvoutd3_hat01x', 's_featherhat01x', 's_hat_miner01x',
    's_hat_scarecrow01x', 's_hat_viking01x', 's_hattophatgold01xtemp', 's_exotichat01x', 's_exotichat02x', 's_exotichat03x', 's_exotichat04x', 's_exotichat05x', 's_exotichat06x'];
  $('hatModels').innerHTML = HAT_MODELS.map((m) => `<option value="${m}"></option>`).join('');
  const HAT_AX = [['x', 'hatX', 100], ['y', 'hatY', 100], ['z', 'hatZ', 100], ['rx', 'hatRX', 1], ['ry', 'hatRY', 1], ['rz', 'hatRZ', 1]];
  const hat = { model: '', bone: 'PH_Hat_loc', x: 0, y: 0, z: 0, rx: 0, ry: 0, rz: 0, on: false, list: {}, src: null };
  const HATS_CAT = joaat('hats') >>> 0;
  // nome da prévia de um chapéu de metaped: gpe_hat_<hash> (convertido pelo Claude e posto no stream do editor)
  const hatPreviewName = (drawable) => 'gpe_hat_' + hex8(toHash(drawable)).slice(2).toLowerCase();
  function hatTagOfPed() { return (look.tags || []).find((tg) => !tg.hidden && (toHash(tg.category) >>> 0) === HATS_CAT) || null; }
  function hatSrcShow() {
    const s = hat.src;
    $('hatSrc').hidden = !s && !hat.shop;
    if (s) $('hatSrc').textContent = t('hat_src', { n: pieceTitle(s), d: hex8(toHash(s.drawable)) });
    else if (hat.shop) $('hatSrc').textContent = t('hat_src', { n: shopTitle(hat.shop), d: hex8(toHash(hat.shop.hash)) });
  }
  // posição em metros por dentro, mostrada em cm / stored in meters, shown in cm
  function hatShow() {
    HAT_AX.forEach(([k, id, mul]) => {
      const v = Math.round(hat[k] * mul * 100) / 100;
      $(id).value = Math.round(v); $(id + 'N').value = v;
    });
    $$('#hatBone button').forEach((b) => b.classList.toggle('active', b.dataset.b === hat.bone));
  }
  function hatData() { return { model: hat.model, bone: hat.bone, x: hat.x, y: hat.y, z: hat.z, rx: hat.rx, ry: hat.ry, rz: hat.rz, hide: hat.src || undefined }; }
  function hatSpawnNow() {
    return post('hatSpawn', hatData()).then((r) => {
      if (r && r.ok) { hat.on = true; return true; }
      if (r && r.err === 'no_preview') toast(t('t_hat_nopreview', { d: hat.src ? hex8(toHash(hat.src.drawable)) : '?' }), true);
      else toast(t('t_err', { e: (r && r.err) || '?' }), true);
      hat.on = false; return false;
    });
  }
  // chapéu de loja do look / shop hat in the look
  function hatShopOfPed() {
    return (look.shop || []).map(shopObj).find((o) => { const c = String(o.category || '').toLowerCase(); return c === 'hats' || (toHash(o.category) >>> 0) === HATS_CAT; }) || null;
  }
  // Usar o chapéu do ped: tira o chapéu de verdade da cabeça (loja, Loja NPC, Roupas de NPC ou metatag) e prende o objeto
  // Use the ped hat: takes the real hat off the head (any source) and attaches its object
  $('hatFromPed').addEventListener('click', () => {
    const tg = hatTagOfPed(), sh = tg ? null : hatShopOfPed();
    hat.src = tg ? { drawable: tg.drawable, albedo: tg.albedo, normal: tg.normal, material: tg.material, palette: tg.palette, tint0: tg.tint0 || 0, tint1: tg.tint1 || 0, tint2: tg.tint2 || 0, category: tg.category } : null;
    hat.shop = sh ? { hash: sh.hash, category: sh.category, palette: sh.palette, tint0: sh.tint0 || 0, tint1: sh.tint1 || 0, tint2: sh.tint2 || 0 } : null;
    const key = tg ? toHash(tg.drawable) : (sh ? toHash(sh.hash) : 0);
    const fit = key && look.hatFit && (toHash(look.hatFit.drawable) === key || toHash(look.hatFit.shop) === key) ? look.hatFit : null;
    if (fit) { ['bone', 'x', 'y', 'z', 'rx', 'ry', 'rz'].forEach((k) => { if (fit[k] !== undefined) hat[k] = k === 'bone' ? fit[k] : +fit[k] || 0; }); hatShow(); }
    hat.model = ''; $('hatModel').value = '';
    hatSrcShow();
    post('hatSpawn', Object.assign(hatData(), { fromPed: true, shop: hat.shop || undefined })).then((r) => {
      if (r && r.ok) { hat.on = true; toast(t('t_hat_on')); return; }
      hat.on = false; toast(t('t_hat_noped'), true);
    });
  });
  const hatMove = throttle(() => { if (hat.on) post('hatMove', hatData()); }, 40);
  HAT_AX.forEach(([k, id, mul]) => {
    $(id).addEventListener('input', () => { hat[k] = (+$(id).value || 0) / mul; $(id + 'N').value = +$(id).value; hatMove(); });
    $(id + 'N').addEventListener('input', () => { const v = parseFloat($(id + 'N').value); if (isNaN(v)) return; hat[k] = v / mul; $(id).value = Math.round(v); hatMove(); });
    // roda do mouse no número = passo fino / mouse wheel on the number = fine step
    $(id + 'N').addEventListener('wheel', (e) => {
      e.preventDefault();
      const st = +(($$('#hatStep button.active')[0] || {}).dataset || {}).s || 1;
      const v = Math.round(((parseFloat($(id + 'N').value) || 0) + (e.deltaY < 0 ? st : -st)) * 100) / 100;
      hat[k] = v / mul; $(id + 'N').value = v; $(id).value = Math.round(v); hatMove();
    }, { passive: false });
  });
  seg($('hatStep'), 's', () => {});
  // planos do chapéu (frente, lado, cima): arrastar o ponto move em 2 eixos / hat planes: drag the dot to move 2 axes
  const HP_RANGE = 0.3; // metros do centro até a borda / metres from centre to edge
  function hatPadsShow() {
    $$('#hatPads .hpad').forEach((pd) => {
      const a = pd.dataset.a, b = pd.dataset.b, i = pd.querySelector('i');
      const fx = Math.max(-1, Math.min(1, hat[a] / HP_RANGE)), fy = Math.max(-1, Math.min(1, hat[b] / HP_RANGE));
      i.style.left = (50 + fx * 50) + '%'; i.style.top = (50 - fy * 50) + '%';
    });
  }
  $$('#hatPads .hpad').forEach((pd) => {
    const box = pd.querySelector('.hp'); let drag = null;
    const move = (e) => {
      const r = box.getBoundingClientRect(), fine = e.shiftKey ? 0.2 : 1;
      if (!drag) return;
      const dx = (e.clientX - drag.x) / r.width * 2 * HP_RANGE * fine, dy = (e.clientY - drag.y) / r.height * 2 * HP_RANGE * fine;
      hat[pd.dataset.a] = Math.max(-3, Math.min(3, drag.a + dx)); hat[pd.dataset.b] = Math.max(-3, Math.min(3, drag.b - dy));
      hatShow(); hatPadsShow(); hatMove();
    };
    box.addEventListener('mousedown', (e) => { drag = { x: e.clientX, y: e.clientY, a: hat[pd.dataset.a], b: hat[pd.dataset.b] }; e.preventDefault(); });
    window.addEventListener('mousemove', move);
    window.addEventListener('mouseup', () => { drag = null; });
    box.addEventListener('dblclick', () => { hat[pd.dataset.a] = 0; hat[pd.dataset.b] = 0; hatShow(); hatPadsShow(); hatMove(); });
  });
  HAT_AX.forEach(([k, id]) => { $(id).addEventListener('input', hatPadsShow); $(id + 'N').addEventListener('input', hatPadsShow); });
  setTimeout(hatPadsShow, 0);

  // ANOTAÇÕES (janela solta, salva no navegador do jogo) / NOTES (floating window, saved locally)
  (function notesSetup() {
    const box = $('notes'), ta = $('notesTxt');
    const st = store.get('gpe_notes', { txt: '', x: null, y: null, on: false });
    ta.value = st.txt || '';
    if (st.x !== null) { box.style.left = st.x + 'px'; box.style.top = st.y + 'px'; box.style.right = 'auto'; }
    const save = () => { const r = box.getBoundingClientRect(); store.set('gpe_notes', { txt: ta.value, x: r.left, y: r.top, on: !box.hidden }); };
    ta.addEventListener('input', debounce(save, 300));
    ta.addEventListener('keydown', (e) => e.stopPropagation());
    $('qNotes').addEventListener('click', () => { box.hidden = !box.hidden; $('qNotes').classList.toggle('on', !box.hidden); save(); if (!box.hidden) ta.focus(); });
    $('notesClose').addEventListener('click', () => { box.hidden = true; $('qNotes').classList.remove('on'); save(); });
    $('notesCopy').addEventListener('click', () => copyText(ta.value));
    let dr = null;
    $('notesHead').addEventListener('mousedown', (e) => { if (e.target.closest('button')) return; const r = box.getBoundingClientRect(); dr = { dx: e.clientX - r.left, dy: e.clientY - r.top }; e.preventDefault(); });
    window.addEventListener('mousemove', (e) => { if (!dr) return; box.style.left = (e.clientX - dr.dx) + 'px'; box.style.top = (e.clientY - dr.dy) + 'px'; box.style.right = 'auto'; });
    window.addEventListener('mouseup', () => { if (dr) { dr = null; save(); } });
    notesSetup.show = (v) => { box.hidden = !v || !store.get('gpe_notes', {}).on; };
  })();
  seg($('hatBone'), 'b', (b) => { hat.bone = b; hatMove(); });
  $('hatSpawn').addEventListener('click', () => {
    const m = $('hatModel').value.trim(); if (!m) { toast(t('t_hat_need'), true); return; }
    if (hat.src && m !== hatPreviewName(hat.src.drawable)) { hat.src = null; }
    hat.shop = null; hatSrcShow();
    hat.model = m;
    hatSpawnNow().then((ok) => { if (ok) toast(t('t_hat_on')); });
  });
  $('hatClear').addEventListener('click', () => { hat.on = false; post('hatClear'); });
  // guarda o ajuste no look (vai junto no código / JSON / XML do outfit) / stores the fit in the look
  function hatFitToLook() {
    if (!hat.src && !hat.shop) return;
    look.hatFit = hat.src ? { drawable: hex8(toHash(hat.src.drawable)), bone: hat.bone, x: hat.x, y: hat.y, z: hat.z, rx: hat.rx, ry: hat.ry, rz: hat.rz }
      : { shop: hex8(toHash(hat.shop.hash)), bone: hat.bone, x: hat.x, y: hat.y, z: hat.z, rx: hat.rx, ry: hat.ry, rz: hat.rz };
    if (typeof renderExport === 'function') try { renderExport(); } catch (e) { /* aba fechada */ }
  }
  $('hatReset').addEventListener('click', () => { ['x', 'y', 'z', 'rx', 'ry', 'rz'].forEach((k) => { hat[k] = 0; }); hatShow(); hatMove(); });
  function hatText(name, h) {
    const src = h.src || hat.src;
    return `${name}\nmodelo: ${h.model}${src ? '\nchapeu do ped (drawable): ' + hex8(toHash(src.drawable)) + ' · albedo ' + pretty(src.albedo) : ''}\nosso: ${h.bone}\nposicao (m): ${h.x} ${h.y} ${h.z}\nangulo (graus): ${h.rx} ${h.ry} ${h.rz}${h.ped || (pedInfo && pedInfo.model) ? '\nped: ' + (h.ped || pedInfo.model) : ''}`;
  }
  function hatRender() {
    const names = Object.keys(hat.list).sort((a, b) => a.localeCompare(b, undefined, { sensitivity: 'base' }));
    $('hatList').innerHTML = !names.length ? `<div class="empty">${esc(t('hat_none'))}</div>` : names.map((n) => {
      const h = hat.list[n];
      return `<div class="item" data-n="${esc(n)}"><div class="info"><b><span class="ttl">${esc(n)}</span></b><span>${esc(h.model)} · ${esc(h.bone)}</span></div>
        <div class="acts"><button class="btn ghost sm" data-a="load">${esc(t('hat_load'))}</button><button class="ibtn sm" data-a="del" data-tip="tip_remove">${ICON.trash || '×'}</button></div></div>`;
    }).join('');
  }
  function hatLoadList() { db('hats_get').then((r) => { if (r && r.ok) { hat.list = r.hats || {}; hatRender(); } }); }
  $('hatList').addEventListener('click', (e) => {
    const b = e.target.closest('button[data-a]'); if (!b) return;
    const n = b.closest('.item').dataset.n; const h = hat.list[n]; if (!h) return;
    if (b.dataset.a === 'load') {
      Object.assign(hat, { model: h.model, bone: h.bone, x: +h.x || 0, y: +h.y || 0, z: +h.z || 0, rx: +h.rx || 0, ry: +h.ry || 0, rz: +h.rz || 0, src: h.src || null });
      $('hatModel').value = h.model; $('hatName').value = n; hatShow(); hatSrcShow();
      hatSpawnNow(); hatFitToLook();
    } else if (b.dataset.a === 'del') {
      db('hats_del', { name: n }).then((r) => { if (r && r.ok) { hat.list = r.hats || {}; hatRender(); } });
    }
  });
  $('hatSave').addEventListener('click', () => {
    const name = $('hatName').value.trim(); if (!name) { toast(t('t_hat_name'), true); return; }
    if (!hat.model) hat.model = $('hatModel').value.trim();
    const d = Object.assign({ name, ped: (pedInfo && pedInfo.model) || '' }, hatData()); d.src = hat.src || null; delete d.hide;
    db('hats_set', d).then((r) => {
      if (r && r.ok) { hat.list = r.hats || {}; hatRender(); hatFitToLook(); toast(t(hat.src ? 't_hat_saved_look' : 't_hat_saved')); } else toast(t('t_err', { e: (r && r.err) || '?' }), true);
    });
  });
  $('hatCopy').addEventListener('click', () => { copyText(hatText($('hatName').value.trim() || 'chapeu', hatData())); });
  hatShow(); hatLoadList();

  window.addEventListener('message', (e) => {
    const m = e.data || {};
    if (m.action === 'open') openEditor(m);
    else if (m.action === 'close') { isOpen = false; win.hidden = true; $('dock').hidden = true; $('rail').hidden = true; $('camPanel').hidden = true; $('walkBanner').hidden = true; }
    else if (m.action === 'name' && m.key) { if (m.name) NAMES[m.key] = m.name; else delete NAMES[m.key]; refreshNames(); }
    else if (m.action === 'catalog') onCatalog(m.data);
    else if (m.action === 'rescued') { if (m.info) onPedInfo(m.info); toast(t('t_rescued_auto'), true); }
    else if (m.action === 'walkEnd') { win.hidden = false; $('dock').hidden = false; $('rail').hidden = false; $('walkBanner').hidden = true; }
  });

  // Browser preview (outside the game)
  if (!IN_GAME) {
    document.body.style.background = 'linear-gradient(160deg,#6d7f8f,#3b4a3a 60%,#2a2f24)';
    openEditor({ language: 'pt', ped: { model: hex8(joaat('mp_male')), outfits: 138, metaType: 0, isMp: true } });
  }
})();
