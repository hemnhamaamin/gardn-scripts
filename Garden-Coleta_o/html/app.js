'use strict';
/* Garden Coleta · central da staff: drops da caça, tipos de árvore, árvores marcadas, configurações, registro */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Coleta';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const dt = (ts) => ts ? new Date(ts * 1000).toLocaleString('pt-BR') : '—';
const IC = {
  deer: '<path d="M7 3v4l3 2M17 3v4l-3 2M8 9h8l1 5-5 7-5-7z"/>', tree: '<path d="M12 2 5 12h4l-3 5h12l-3-5h4z"/><path d="M12 17v5"/>',
  pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>', cog: '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2"/>',
  list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>', x: '<path d="M18 6 6 18M6 6l12 12"/>', plus: '<path d="M12 5v14M5 12h14"/>',
  save: '<path d="M5 3h11l3 3v15H5z"/><path d="M8 3v5h8M8 21v-7h8v7"/>', aim: '<circle cx="12" cy="12" r="8"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/>', tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>', undo: '<path d="M9 14 4 9l5-5"/><path d="M4 9h11a5 5 0 0 1 0 10h-3"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.tree}</svg>`;
const L = {
  pt: { title: 'Coleta · Central', sub: 'Caça (esfolar dá insumos) e lenhador', tHunt: 'Caça', tWood: 'Árvores', tTrees: 'Marcadas', tModels: 'Modelos', modelsTip: 'Catalogue os MODELOS de árvore. Toda árvore desse modelo no mapa passa a dar madeira: a pessoa encosta, segura ALT e corta. Cada árvore descansa depois de cortada.', aimModel: 'Catalogar com a mira', modelName: 'Nome do modelo (ex.: p_tree_cypress_01)', addModel: 'Adicionar', noModels: 'Nenhum modelo catalogado.', fixed: 'config', cooldown: 'Descanso de cada árvore (min)', search: 'Buscar item...', noItem: 'Nenhum item encontrado.', tSet: 'Configurações', tLog: 'Registro',
    huntTip: 'O jogador esfola do jeito normal do jogo. Em vez da pele, ganha estes itens. A qualidade do bicho (estrelas) multiplica a quantidade.', models: 'Modelos',
    item: 'Item', min: 'Mín', max: 'Máx', chance: 'Chance %', add: 'Adicionar item', save: 'Salvar', reset: 'Voltar ao padrão', woodTip: 'O que cada tipo de árvore dá ao cortar (com machadinha ou facão).',
    newTree: 'Nova árvore', kind: 'Tipo', label: 'Nome', blip: 'Blip no mapa', aim: 'Marcar com a mira (várias)', here: 'Na minha posição', keep: 'Salvar (mesmo lugar)', go: 'Ir', del: 'Apagar', sure: 'Clique de novo',
    treesTip: 'Marque as árvores onde dá para cortar. Cada uma tem cortes que voltam com o tempo. Árvore nova com a mira: a câmera voa livre (WASD e mouse), cada clique marca uma, botão direito desfaz a última e G salva todas.', pick: 'Escolha na lista.', charges: 'Cortes',
    maxPerHour: 'Esfolas por hora (trava)', seconds: 'Tempo cortando (s)', chargesN: 'Cortes por árvore', regen: 'Volta 1 corte a cada (min)', when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe', saved: 'Salvo.' },
  en: { title: 'Gathering · Central', sub: 'Hunting (skinning gives supplies) and woodcutting', tHunt: 'Hunting', tWood: 'Trees', tTrees: 'Marked', tModels: 'Models', modelsTip: 'Catalogue tree MODELS. Every tree of that model on the map gives wood: the player walks up, holds ALT and chops. Each tree rests after being chopped.', aimModel: 'Catalogue with aim', modelName: 'Model name (e.g. p_tree_cypress_01)', addModel: 'Add', noModels: 'No models catalogued.', fixed: 'config', cooldown: 'Rest of each tree (min)', search: 'Search item...', noItem: 'No item found.', tSet: 'Settings', tLog: 'Log',
    huntTip: 'Players skin the normal game way. Instead of the pelt, they get these items. Animal quality (stars) multiplies the amount.', models: 'Models',
    item: 'Item', min: 'Min', max: 'Max', chance: 'Chance %', add: 'Add item', save: 'Save', reset: 'Back to default', woodTip: 'What each tree type gives when chopped (hatchet or machete).',
    newTree: 'New tree', kind: 'Type', label: 'Name', blip: 'Map blip', aim: 'Mark with aim (many)', here: 'At my position', keep: 'Save (same place)', go: 'Go', del: 'Delete', sure: 'Click again',
    treesTip: 'Mark the trees that can be chopped. Each has cuts that come back over time. New tree with aim: the camera flies free (WASD and mouse), each click marks one, right click undoes the last, G saves them all.', pick: 'Pick from the list.', charges: 'Cuts',
    maxPerHour: 'Skins per hour (limit)', seconds: 'Chopping time (s)', chargesN: 'Cuts per tree', regen: 'One cut back every (min)', when: 'When', who: 'Who', action: 'Action', info: 'Detail', saved: 'Saved.' },
};
const S = { lang: 'pt', d: null, tab: 'hunt', sel: null, tree: null };
const t = (k) => (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k;
const lbl = (o) => (o && typeof o === 'object') ? (o[S.lang] || o.pt || o.en || '') : (o || '');
const clone = (o) => JSON.parse(JSON.stringify(o ?? null));
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', () => { if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
const on = (id, f, ev = 'click') => { const el = document.getElementById(id); if (el) el.addEventListener(ev, f); };
const itemLabel = (id) => (S.d.items.find((i) => i.id === id) || {}).label || id;
const setD = (d) => { if (d) { S.d = d; render(); toast(t('saved')); } };

function render() {
  const d = S.d; if (!d) return;
  document.body.classList.remove('hid');
  const tabs = [['hunt', 'tHunt', 'deer'], ['wood', 'tWood', 'tree'], ['models', 'tModels', 'aim'], ['trees', 'tTrees', 'pin'], ['set', 'tSet', 'cog'], ['log', 'tLog', 'list']];
  $('#root').innerHTML = `<div class="panel admin" data-drag-panel="col-admin"><div class="head" data-drag><span class="sticker">${ic('tree')}</span><div class="tt"><h1>${esc(t('title'))}</h1><p>${esc(t('sub'))}</p></div>
    <button class="hb" id="lng">${S.lang.toUpperCase()}</button><button class="hb" id="xx">${ic('x')}</button></div>
    <div class="tabs">${tabs.map(([k, l, i]) => `<button class="tab ${S.tab === k ? 'on' : ''}" data-t="${k}">${ic(i)}${esc(t(l))}</button>`).join('')}</div><div class="cols" id="ab"></div></div>`;
  on('lng', () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); });
  on('xx', () => post('close'));
  $$('[data-t]').forEach((b) => b.onclick = () => { S.tab = b.dataset.t; S.sel = null; render(); });
  ({ hunt: () => dropsTab('hunt'), wood: () => dropsTab('wood'), models: modelsTab, trees: treesTab, set: setTab, log: logTab })[S.tab]();
}
function dropsTab(kind) {
  const list = kind === 'hunt' ? S.d.hunt : S.d.wood, ab = $('#ab');
  const cur = list.find((g) => g.id === S.sel) || list[0]; S.sel = cur && cur.id;
  if (!S.edit || S.edit.id !== cur.id || S.edit.kind !== kind) S.edit = { id: cur.id, kind, drops: clone(cur.drops) };
  const E = S.edit;
  ab.innerHTML = `<div class="col">${list.map((g) => `<div class="li ${g.id === cur.id ? 'on' : ''}" data-g="${g.id}"><span class="img" style="display:grid;place-items:center">${ic(kind === 'hunt' ? 'deer' : 'tree')}</span><div class="nm"><b>${esc(lbl(g.label))}</b><small>${g.drops.map((x) => esc(itemLabel(x.item))).join(', ') || '—'}</small></div></div>`).join('')}</div>
    <div class="col"><p class="note">${esc(t(kind === 'hunt' ? 'huntTip' : 'woodTip'))}</p><h3>${esc(lbl(cur.label))}</h3>
      ${kind === 'hunt' ? `<div class="models">${(cur.models || []).map((m) => `<code>${esc(m)}</code>`).join('')}</div>` : ''}
      <div class="drow dhead"><span>${esc(t('item'))}</span><span>${esc(t('min'))}</span><span>${esc(t('max'))}</span><span>${esc(t('chance'))}</span><span></span></div>
      ${E.drops.map((x, i) => `<div class="drow"><div class="ipk"><input class="inp" data-f="item" data-i="${i}" value="${esc(x.item)}" title="${esc(itemLabel(x.item))}" placeholder="${esc(t('search'))}" autocomplete="off" spellcheck="false"><div class="ipk-l" hidden></div></div><input class="inp" type="number" min="1" data-f="min" data-i="${i}" value="${x.min}"><input class="inp" type="number" min="1" data-f="max" data-i="${i}" value="${x.max}"><input class="inp" type="number" min="1" max="100" data-f="chance" data-i="${i}" value="${x.chance}"><button class="btn g sm" data-rm="${i}">${ic('x')}</button></div>`).join('')}
      <div class="row"><button class="btn g sm" id="add">${ic('plus')}${esc(t('add'))}</button><span style="flex:1"></span><button class="btn o sm" id="rst">${ic('undo')}${esc(t('reset'))}</button><button class="btn w" id="sv">${ic('save')}${esc(t('save'))}</button></div></div>`;
  $$('[data-g]', ab).forEach((el) => el.onclick = () => { S.sel = el.dataset.g; S.edit = null; render(); });
  $$('[data-f]', ab).forEach((el) => el.onchange = () => { const r = E.drops[Number(el.dataset.i)]; r[el.dataset.f] = el.dataset.f === 'item' ? el.value.trim() : Number(el.value); });
  // lista de itens do servidor: abre ao clicar no campo e filtra enquanto digita (nome ou código)
  $$('.ipk', ab).forEach((box) => {
    const inp = $('input', box), lst = $('.ipk-l', box);
    const show = (all) => {
      const q = all ? '' : inp.value.trim().toLowerCase();
      const found = (S.d.items || []).filter((i) => !q || i.id.toLowerCase().includes(q) || String(i.label).toLowerCase().includes(q)).slice(0, 80);
      lst.innerHTML = found.map((i) => `<button data-v="${esc(i.id)}"><img src="nui://rsg-inventory/html/images/${esc(i.image || (i.id + '.png'))}" onerror="this.style.visibility='hidden'"><span><b>${esc(i.label)}</b><small>${esc(i.id)}</small></span></button>`).join('') || `<p>${esc(t('noItem'))}</p>`;
      lst.hidden = false;
      $$('button', lst).forEach((b) => b.onmousedown = (ev) => { ev.preventDefault(); inp.value = b.dataset.v; E.drops[Number(inp.dataset.i)].item = b.dataset.v; inp.title = itemLabel(b.dataset.v); lst.hidden = true; });
    };
    inp.onfocus = () => show(true);
    inp.oninput = () => { E.drops[Number(inp.dataset.i)].item = inp.value.trim(); show(false); };
    inp.onblur = () => setTimeout(() => { lst.hidden = true; }, 120);
  });
  $$('[data-rm]', ab).forEach((el) => el.onclick = () => { E.drops.splice(Number(el.dataset.rm), 1); render(); });
  on('add', () => { E.drops.push({ item: '', min: 1, max: 1, chance: 100 }); render(); });
  on('sv', async () => { const r = await call('col:adminDrops', kind, E.id, E.drops); S.edit = null; setD(r); });
  const rb = $('#rst'); if (rb) twoClick(rb, async () => { const r = await call('col:adminReset', kind, E.id); S.edit = null; setD(r); });
}
function modelsTab() {
  const d = S.d, ab = $('#ab');
  const list = d.models || [];
  const typ = S.mtype || (d.wood[0] || {}).id;
  ab.innerHTML = `<div class="col">${list.map((m) => `<div class="li" style="cursor:default"><span class="img" style="display:grid;place-items:center">${ic('tree')}</span><div class="nm"><b>${esc(m.name || m.hash)}</b><small>${esc(lbl((d.wood.find((w) => w.id === m.type) || {}).label))} · ${esc(m.hash)}</small></div>${m.fixed ? `<span class="chg">${esc(t('fixed'))}</span>` : `<button class="btn o red sm" data-md="${esc(m.hash)}">${ic('trash')}</button>`}</div>`).join('') || `<p class="note">${esc(t('noModels'))}</p>`}</div>
  <div class="col"><p class="note">${esc(t('modelsTip'))}</p>
    <label class="f">${esc(t('kind'))}<select class="inp" id="mk">${d.wood.map((w) => `<option value="${w.id}" ${typ === w.id ? 'selected' : ''}>${esc(lbl(w.label))}</option>`).join('')}</select></label>
    <div class="row"><button class="btn w" id="ma">${ic('aim')}${esc(t('aimModel'))}</button></div>
    <label class="f">${esc(t('modelName'))}<input class="inp" id="mn" maxlength="60" spellcheck="false"></label>
    <div class="row"><button class="btn g" id="mad">${ic('plus')}${esc(t('addModel'))}</button></div></div>`;
  on('mk', () => { S.mtype = $('#mk').value; }, 'change');
  on('ma', () => post('aimModel', { type: $('#mk').value }));
  on('mad', async () => { const v = $('#mn').value.trim(); if (v) setD(await call('col:adminModel', { model: v, type: $('#mk').value })); });
  $$('[data-md]', ab).forEach((b) => twoClick(b, async () => setD(await call('col:adminModelDel', b.dataset.md))));
}
function treesTab() {
  const d = S.d, ab = $('#ab');
  const p = S.tree || { type: (d.wood[0] || {}).id, label: '', blip: false };
  ab.innerHTML = `<div class="col"><button class="btn w full" id="nt">${ic('plus')}${esc(t('newTree'))}</button>
    ${d.trees.map((x) => `<div class="li ${S.tree && S.tree.id === x.id ? 'on' : ''}" data-p="${x.id}"><span class="img" style="display:grid;place-items:center">${ic('tree')}</span><div class="nm"><b>${esc(x.label)}</b><small>#${x.id} · ${esc(lbl((d.wood.find((w) => w.id === x.type) || {}).label))}</small></div><span class="chg">${Array.from({ length: d.num.charges }, (_, i) => `<i class="${i < (x.charges || 0) ? 'on' : ''}"></i>`).join('')}</span></div>`).join('')}</div>
  <div class="col"><p class="note">${esc(t('treesTip'))}</p>
    <div class="g2"><label class="f">${esc(t('kind'))}<select class="inp" id="tk">${d.wood.map((w) => `<option value="${w.id}" ${p.type === w.id ? 'selected' : ''}>${esc(lbl(w.label))}</option>`).join('')}</select></label>
      <label class="f">${esc(t('label'))}<input class="inp" id="tl" maxlength="40" value="${esc(p.label || '')}"></label></div>
    <label class="toggle ${p.blip ? 'on' : ''}" id="tb"><span></span>${esc(t('blip'))}</label>
    ${p.x ? `<p class="pt">${ic('pin')}<code>${Number(p.x).toFixed(2)}, ${Number(p.y).toFixed(2)}, ${Number(p.z).toFixed(2)}</code></p>` : ''}
    <div class="row"><button class="btn w" id="ta">${ic('aim')}${esc(t('aim'))}</button><button class="btn g" id="th">${ic('user')}${esc(t('here'))}</button></div>
    ${p.id ? `<div class="row"><button class="btn g" id="tkp">${ic('save')}${esc(t('keep'))}</button><button class="btn g" id="ttp">${ic('tp')}${esc(t('go'))}</button><button class="btn o red" id="tdl">${ic('trash')}${esc(t('del'))}</button></div>` : ''}</div>`;
  const wname = (id) => lbl((d.wood.find((w) => w.id === id) || {}).label);
  const form = () => ({ id: p.id, type: $('#tk').value, label: $('#tl').value.trim(), tname: wname($('#tk').value), blip: $('#tb').classList.contains('on'), x: p.x, y: p.y, z: p.z });
  /* o nome acompanha o tipo (Bétula, Carvalho...): só fica o que a staff digitou de propósito */
  const tk = $('#tk'), tl = $('#tl'), wnames = d.wood.map((w) => lbl(w.label));
  const autoName = () => { const v = tl.value.trim(); if (!v || wnames.includes(v) || /^[a-z0-9]+(_[a-z0-9]+)+$/.test(v)) tl.value = wname(tk.value); };
  if (!p.id) autoName();
  tk.onchange = autoName;
  on('nt', () => { S.tree = null; render(); });
  $$('[data-p]', ab).forEach((el) => el.onclick = () => { S.tree = clone(d.trees.find((x) => x.id === Number(el.dataset.p))); render(); });
  on('tb', () => $('#tb').classList.toggle('on'));
  on('ta', () => post('place', { point: form() }));
  on('th', () => post('place', { point: form(), here: true }));
  on('tkp', async () => setD(await call('col:adminTree', form())));
  on('ttp', () => post('tp', { x: p.x, y: p.y, z: p.z }));
  const del = $('#tdl'); if (del) twoClick(del, async () => { S.tree = null; setD(await call('col:adminTreeDel', p.id)); });
}
function setTab() {
  const ab = $('#ab'), n = S.d.num;
  ab.style.gridTemplateColumns = '1fr';
  const f = (k, l) => `<label class="f">${esc(t(l))}<input class="inp" type="number" data-n="${k}" value="${n[k]}"></label>`;
  ab.innerHTML = `<div class="col"><div class="g4">${f('maxPerHour', 'maxPerHour')}${f('seconds', 'seconds')}${f('charges', 'chargesN')}${f('regen', 'regen')}${f('cooldown', 'cooldown')}</div><div class="row"><button class="btn w" id="sv">${ic('save')}${esc(t('save'))}</button></div></div>`;
  on('sv', async () => { const o = {}; $$('[data-n]', ab).forEach((i) => { o[i.dataset.n] = Number(i.value); }); setD(await call('col:adminNum', o)); });
}
function logTab() {
  const ab = $('#ab'); ab.style.gridTemplateColumns = '1fr';
  ab.innerHTML = `<div class="col"><table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>${(S.d.logs || []).map((l) => `<tr><td>${esc(dt(l.at))}</td><td>${esc(l.who)}</td><td>${esc(l.action)}</td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table></div>`;
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') {
    S.d = m.data; S.lang = m.lang || S.lang; if (m.data && m.data.tab) S.tab = m.data.tab; S.edit = null;
    $('#itemlist').innerHTML = (S.d.items || []).map((i) => `<option value="${esc(i.id)}">${esc(i.label)}</option>`).join('');
    render();
  } else if (m.action === 'close') { $('#root').innerHTML = ''; document.body.classList.add('hid'); }
  else if (m.action === 'hprompt') { // aviso do bicho morto (no lugar do aviso do jogo)
    const hp = $('#hp');
    if (!m.rows && !m.name) { hp.hidden = true; return; }
    hp.innerHTML = (m.rows || []).map((r) => `<div class="hp-row"><span class="hp-l">${esc(r.label)}</span><span class="hp-k${r.hold ? ' hold' : ''}" style="--p:${r.hold ? (m.prog || 0) : 0}%">${esc(r.key)}</span></div>`).join('')
      + `<div class="hp-sep"></div><div class="hp-row name"><span class="hp-l">${esc(m.name || '')}</span><span class="hp-k">${esc(m.nameKey || 'Q')}</span></div>`;
    hp.hidden = false;
  }
});
window.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.d && !document.body.classList.contains('hid')) post('close'); });
