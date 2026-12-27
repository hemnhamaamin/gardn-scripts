/* ==========================================================================
   Garden Studios · Vitrine de Mapas (NUI)
   ========================================================================== */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Vitrine';
const $ = (s, el = document) => el.querySelector(s);
const $$ = (s, el = document) => [...el.querySelectorAll(s)];

const I18N = {
  pt: {
    title: 'Mapas', subtitle: 'Garden Studios · escolha um mapa e vá até ele', search: 'Buscar mapa...',
    go_back: 'Voltar para onde eu estava', new_map: 'Novo mapa', edit_map: 'Editar mapa', all: 'Todos',
    empty_title: 'Nenhum mapa por aqui', empty_sub: 'Os mapas cadastrados aparecem nesta vitrine.',
    empty_admin: 'Clique em "Novo mapa" para cadastrar o primeiro.', empty_search: 'Nada encontrado com essa busca.',
    all_maps: 'Todos os mapas', hidden: 'Oculto', teleports: 'Teleportes', edit: 'Editar', teleport: 'Ir',
    no_tps: 'Este mapa ainda não tem teleportes.', points: 'pontos', point: 'ponto',
    f_name: 'Nome do mapa', f_tag: 'Categoria', f_tag_ph: 'Ex.: Interior, Casa, Cidade', f_sort: 'Ordem',
    f_image: 'Link da imagem (Discord)', prev_none: 'Cole o link para ver a prévia', prev_bad: 'Não consegui carregar essa imagem. Confira o link.',
    f_desc: 'Descrição', f_link: 'Link da loja (opcional)', f_visible: 'Visível para os jogadores',
    b_on: 'Mostrar blip no mapa do jogo', b_sprite: 'Ícone do blip', b_color: 'Cor', b_nopos: 'Sem posição', b_fromtp: 'Usar 1º teleporte',
    b_need_tp: 'Cadastre um teleporte primeiro.', b_need_pos: 'Escolha a posição do blip.', b_set: 'Posição do blip definida.',
    delete: 'Apagar mapa', save: 'Salvar', save_first: 'Salve o mapa primeiro para cadastrar os teleportes.',
    tp_label: 'Nome do ponto', tp_label_ph: 'Ex.: Entrada, Salão, Telhado', use_here: 'Usar minha posição',
    manual: 'Digitar coordenadas', paste: 'Colar vector', add: 'Adicionar', cancel: 'Cancelar', confirm: 'Confirmar',
    del_map_t: 'Apagar mapa?', del_map_p: 'O mapa "{0}" e todos os teleportes dele serão apagados.',
    del_tp_t: 'Apagar teleporte?', del_tp_p: 'O ponto "{0}" será removido deste mapa.',
    tp_test: 'Testar teleporte', tp_move: 'Mover para minha posição', tp_rename: 'Salvar nome', tp_del: 'Apagar',
    bad_xyz: 'Preencha X, Y e Z.', paste_fail: 'Não encontrei um vector na área de transferência.',
    link_copied: 'Link copiado! Cole no navegador.', need_name: 'Dê um nome ao mapa.', bad_url: 'O link precisa começar com https://',
    ok: 'Pronto', err: 'Ops',
  },
  en: {
    title: 'Maps', subtitle: 'Garden Studios · pick a map and travel there', search: 'Search map...',
    go_back: 'Back to where I was', new_map: 'New map', edit_map: 'Edit map', all: 'All',
    empty_title: 'No maps here yet', empty_sub: 'Registered maps show up in this showcase.',
    empty_admin: 'Click "New map" to register the first one.', empty_search: 'Nothing found for this search.',
    all_maps: 'All maps', hidden: 'Hidden', teleports: 'Teleports', edit: 'Edit', teleport: 'Go',
    no_tps: 'This map has no teleports yet.', points: 'points', point: 'point',
    f_name: 'Map name', f_tag: 'Category', f_tag_ph: 'E.g.: Interior, House, Town', f_sort: 'Order',
    f_image: 'Image link (Discord)', prev_none: 'Paste the link to preview', prev_bad: 'Could not load this image. Check the link.',
    f_desc: 'Description', f_link: 'Store link (optional)', f_visible: 'Visible to players',
    b_on: 'Show blip on the game map', b_sprite: 'Blip icon', b_color: 'Color', b_nopos: 'No position', b_fromtp: 'Use 1st teleport',
    b_need_tp: 'Add a teleport first.', b_need_pos: 'Pick the blip position.', b_set: 'Blip position set.',
    delete: 'Delete map', save: 'Save', save_first: 'Save the map first to add teleports.',
    tp_label: 'Point name', tp_label_ph: 'E.g.: Entrance, Hall, Rooftop', use_here: 'Use my position',
    manual: 'Type coordinates', paste: 'Paste vector', add: 'Add', cancel: 'Cancel', confirm: 'Confirm',
    del_map_t: 'Delete map?', del_map_p: 'The map "{0}" and all its teleports will be deleted.',
    del_tp_t: 'Delete teleport?', del_tp_p: 'The point "{0}" will be removed from this map.',
    tp_test: 'Test teleport', tp_move: 'Move to my position', tp_rename: 'Save name', tp_del: 'Delete',
    bad_xyz: 'Fill X, Y and Z.', paste_fail: 'No vector found in the clipboard.',
    link_copied: 'Link copied! Paste it in your browser.', need_name: 'Give the map a name.', bad_url: 'The link must start with https://',
    ok: 'Done', err: 'Oops',
  },
};

const S = {
  lang: 'pt', maps: [], canEdit: false, canReturn: false, tag: '', q: '',
  view: 'grid', current: null, editing: null, from: 'grid',
  store: { label: 'Loja', url: '' }, blipCfg: { sprites: [], colors: [], sprite: '', color: '' },
  blip: { x: null, y: null, z: null, here: false, fromTp: false },
};

const t = (k, ...a) => {
  let s = (I18N[S.lang] && I18N[S.lang][k]) || I18N.pt[k] || k;
  a.forEach((v, i) => { s = s.replace(`{${i}}`, v); });
  return s;
};

const ICON = {
  pin: '<svg viewBox="0 0 24 24"><circle cx="12" cy="10" r="3"/><path d="M12 21s-7-6.2-7-11a7 7 0 0 1 14 0c0 4.8-7 11-7 11z"/></svg>',
  go: '<svg viewBox="0 0 24 24"><path d="M5 12h14M13 6l6 6-6 6"/></svg>',
  eye: '<svg viewBox="0 0 24 24"><path d="M3 3l18 18M10.6 10.6a2 2 0 0 0 2.8 2.8M9.9 5.1A9.8 9.8 0 0 1 12 5c6 0 9.5 7 9.5 7a17 17 0 0 1-3 3.8M6.1 6.1A17 17 0 0 0 2.5 12S6 19 12 19a9.6 9.6 0 0 0 4.4-1"/></svg>',
  play: '<svg viewBox="0 0 24 24"><path d="M5 12h14M13 6l6 6-6 6"/></svg>',
  here: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3"/></svg>',
  save: '<svg viewBox="0 0 24 24"><path d="M20 6 9 17l-5-5"/></svg>',
  del: '<svg viewBox="0 0 24 24"><path d="M3 6h18M8 6V4h8v2M6 6l1 14h10l1-14"/></svg>',
  map: '<svg viewBox="0 0 24 24"><path d="M9 4 3 6v14l6-2 6 2 6-2V4l-6 2-6-2z"/></svg>',
};

/* ---------------- util ---------------- */
async function post(name, data = {}) {
  try {
    const r = await fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(data) });
    const txt = await r.text();
    try { return JSON.parse(txt); } catch { return txt; }
  } catch { return null; }
}

function toast(ok, msg, title, kind) {
  const el = document.createElement('div');
  el.className = 'toast' + (ok ? '' : ' err') + (kind === 'inform' ? ' info' : '');
  const b = document.createElement('b'); b.textContent = title || (ok ? t('ok') : t('err'));
  const s = document.createElement('span'); s.textContent = msg || '';
  el.append(b, s);
  $('#toasts').append(el);
  setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 320); }, 3400);
}

function confirmBox(title, text) {
  return new Promise(res => {
    $('#m-title').textContent = title; $('#m-text').textContent = text;
    $('#modal').hidden = false;
    const done = v => { $('#modal').hidden = true; $('#m-yes').onclick = $('#m-no').onclick = null; res(v); };
    $('#m-yes').onclick = () => done(true);
    $('#m-no').onclick = () => done(false);
  });
}

const okUrl = u => /^https?:\/\/[^\s"'<>]+$/i.test(u || '');
const fmt = n => (Math.round(Number(n) * 100) / 100).toFixed(2);

/* imagem com plano B (sem link ou link quebrado) */
function setImg(img, url) {
  const box = img.parentElement;
  const old = box.querySelector('.noimg'); if (old) old.remove();
  img.hidden = false;
  const fail = () => {
    img.hidden = true;
    if (box.querySelector('.noimg')) return;
    const ph = document.createElement('div'); ph.className = 'noimg';
    const logo = document.createElement('img'); logo.src = 'img/g-white.png'; logo.alt = '';
    ph.append(logo); box.prepend(ph);
  };
  if (!okUrl(url)) { img.removeAttribute('src'); fail(); return; }
  img.onerror = fail;
  img.referrerPolicy = 'no-referrer';
  img.src = url;
}

/* ---------------- idioma ---------------- */
function applyLang() {
  document.documentElement.lang = S.lang;
  $$('[data-t]').forEach(el => { el.textContent = t(el.dataset.t); });
  $$('[data-ph]').forEach(el => { el.placeholder = t(el.dataset.ph); });
  $('#b-lang').textContent = S.lang.toUpperCase();
  render();
}

/* ---------------- views ---------------- */
function show(view) {
  S.view = view;
  $('#v-grid').hidden = view !== 'grid';
  $('#v-detail').hidden = view !== 'detail';
  $('#v-edit').hidden = view !== 'edit';
  $('#tags').hidden = view !== 'grid';
  $('.search').style.visibility = view === 'grid' ? '' : 'hidden';
}

function render() {
  $('#b-new').hidden = !S.canEdit;
  $('#b-back').hidden = !S.canReturn;
  renderTags();
  renderGrid();
  if (S.view === 'detail') {
    const m = S.maps.find(x => x.id === S.current);
    if (m) renderDetail(m); else show('grid');
  }
  if (S.view === 'edit' && S.editing) {
    const m = S.maps.find(x => x.id === S.editing);
    if (m) {
      renderTpList(m);
      if (m.blip && (S.blip.here || S.blip.fromTp)) setBlipPos(m.blip.x, m.blip.y, m.blip.z);
    }
  }
}

function renderTags() {
  const box = $('#tags'); box.innerHTML = '';
  const tags = [...new Set(S.maps.map(m => (m.tag || '').trim()).filter(Boolean))];
  if (tags.length < 2) { S.tag = ''; return; }
  if (S.tag && !tags.includes(S.tag)) S.tag = '';
  [['', t('all')], ...tags.map(x => [x, x])].forEach(([v, label]) => {
    const b = document.createElement('button');
    b.className = 'chip' + (S.tag === v ? ' on' : '');
    b.textContent = label;
    b.onclick = () => { S.tag = v; renderTags(); renderGrid(); };
    box.append(b);
  });
}

function filtered() {
  const q = S.q.trim().toLowerCase();
  return S.maps.filter(m => (!S.tag || (m.tag || '').trim() === S.tag) &&
    (!q || (m.name || '').toLowerCase().includes(q) || (m.description || '').toLowerCase().includes(q) || (m.tag || '').toLowerCase().includes(q)));
}

function renderGrid() {
  const grid = $('#grid'); grid.innerHTML = '';
  const list = filtered();
  list.forEach((m, i) => {
    const c = document.createElement('button');
    c.className = 'card'; c.style.animationDelay = `${Math.min(i, 12) * 30}ms`;
    c.innerHTML = `<div class="media"><img alt=""><span class="tag"></span>${m.visible ? '' : `<span class="badge">${ICON.eye}<i></i></span>`}<span class="count">${ICON.pin}<i></i></span></div><div class="body"><h4></h4><p></p></div>`;
    setImg($('img', c), m.image);
    $('.tag', c).textContent = m.tag || '';
    if (!m.visible) $('.badge i', c).textContent = t('hidden');
    const n = (m.tps || []).length;
    $('.count i', c).textContent = `${n} ${n === 1 ? t('point') : t('points')}`;
    $('h4', c).textContent = m.name;
    $('p', c).textContent = m.description || '';
    c.onclick = () => openDetail(m.id);
    grid.append(c);
  });
  const empty = list.length === 0;
  $('#empty').hidden = !empty;
  if (empty) $('#empty-sub').textContent = S.maps.length ? t('empty_search') : (S.canEdit ? t('empty_admin') : t('empty_sub'));
}

function openDetail(id) {
  const m = S.maps.find(x => x.id === id);
  if (!m) return;
  S.current = id;
  renderDetail(m);
  show('detail');
  $('#v-detail').scrollTop = 0;
}

function renderDetail(m) {
  setImg($('#d-img'), m.image);
  $('#d-tag').textContent = m.tag || '';
  $('#d-hidden').hidden = m.visible;
  $('#d-name').textContent = m.name;
  $('#d-desc').textContent = m.description || '';
  const box = $('#d-tps'); box.innerHTML = '';
  (m.tps || []).forEach(tp => {
    const b = document.createElement('button');
    b.className = 'tp';
    b.innerHTML = `<span class="pin">${ICON.pin}</span><b></b><span class="go">${ICON.go}<i></i></span>`;
    $('b', b).textContent = tp.label;
    $('.go i', b).textContent = t('teleport');
    b.onclick = () => post('teleport', { mapId: m.id, tpId: tp.id });
    box.append(b);
  });
  if (!(m.tps || []).length) { const p = document.createElement('p'); p.className = 'none'; p.textContent = t('no_tps'); box.append(p); }
  const link = okUrl(m.link) ? m.link : '';
  $('#d-link').hidden = !link;
  $('#d-link-t').textContent = S.store.label || 'Loja';
  $('#d-link').onclick = () => openLink(link);
  $('#d-edit').hidden = !S.canEdit;
  $('#d-edit').onclick = () => openEditor(m.id);
}

function openLink(url) {
  if (!url) return;
  try { if (window.invokeNative) { window.invokeNative('openUrl', url); } } catch { /* sem suporte */ }
  const ta = document.createElement('textarea');
  ta.value = url; document.body.append(ta); ta.select();
  try { document.execCommand('copy'); } catch { /* ignore */ }
  ta.remove();
  toast(true, t('link_copied'));
}

/* ---------------- editor ---------------- */
function fillBlipOptions() {
  const dl = $('#b-sprites'); dl.innerHTML = '';
  (S.blipCfg.sprites || []).forEach(s => { const o = document.createElement('option'); o.value = s; dl.append(o); });
  const sel = $('#b-color'); sel.innerHTML = '';
  (S.blipCfg.colors || []).forEach(([label, v]) => { const o = document.createElement('option'); o.value = v; o.textContent = label; sel.append(o); });
}

function setBlipPos(x, y, z, flag) {
  S.blip = { x, y, z, here: flag === 'here', fromTp: flag === 'tp' };
  const el = $('#b-xy');
  if (x == null) { el.textContent = t('b_nopos'); el.classList.remove('ok'); return; }
  el.textContent = flag === 'here' ? `● ${t('use_here')}` : `X ${fmt(x)}  Y ${fmt(y)}`;
  el.classList.add('ok');
}

function openEditor(id) {
  const m = id ? S.maps.find(x => x.id === id) : null;
  S.from = S.view;
  S.editing = m ? m.id : null;
  $('#e-head').textContent = m ? t('edit_map') : t('new_map');
  $('#f-name').value = m ? m.name : '';
  $('#f-tag').value = m ? (m.tag || '') : '';
  $('#f-sort').value = m ? (m.sort || 0) : S.maps.length;
  $('#f-image').value = m ? (m.image || '') : '';
  $('#f-desc').value = m ? (m.description || '') : '';
  $('#f-link').value = m ? (m.link || '') : '';
  $('#f-visible').checked = m ? !!m.visible : true;
  $('#e-del').hidden = !m;
  fillBlipOptions();
  const b = m && m.blip;
  $('#b-on').checked = !!b;
  $('#b-body').hidden = !b;
  $('#b-sprite').value = b ? b.sprite : (S.blipCfg.sprite || '');
  $('#b-color').value = b ? (b.color || '') : (S.blipCfg.color || '');
  if (b) setBlipPos(b.x, b.y, b.z); else setBlipPos(null);
  updatePreview();
  $('#e-tps-lock').hidden = !!m;
  $('#e-tps-box').hidden = !m;
  $('#t-label').value = '';
  if (m) renderTpList(m);
  show('edit');
  $('#v-edit').scrollTop = 0;
}

let prevTimer;
function updatePreview() {
  const url = $('#f-image').value.trim();
  const box = $('.preview'); const img = $('#f-prev'); const msg = $('#f-prev-msg');
  box.classList.remove('ok', 'bad');
  if (!url) { img.removeAttribute('src'); img.hidden = true; msg.textContent = t('prev_none'); return; }
  if (!okUrl(url)) { img.hidden = true; box.classList.add('bad'); msg.textContent = t('bad_url'); return; }
  img.hidden = false;
  img.onload = () => box.classList.add('ok');
  img.onerror = () => { img.hidden = true; box.classList.add('bad'); msg.textContent = t('prev_bad'); };
  img.referrerPolicy = 'no-referrer';
  img.src = url;
}

async function saveMap(e) {
  if (e) e.preventDefault();
  const d = {
    id: S.editing || undefined,
    name: $('#f-name').value.trim(),
    tag: $('#f-tag').value.trim(),
    sort: Number($('#f-sort').value) || 0,
    image: $('#f-image').value.trim(),
    description: $('#f-desc').value,
    link: $('#f-link').value.trim(),
    visible: $('#f-visible').checked,
  };
  if (!d.name) return toast(false, t('need_name'));
  if ((d.image && !okUrl(d.image)) || (d.link && !okUrl(d.link))) return toast(false, t('bad_url'));
  if ($('#b-on').checked) {
    if (S.blip.x == null && !S.blip.here && !S.blip.fromTp) return toast(false, t('b_need_pos'));
    d.blip = { enabled: true, sprite: $('#b-sprite').value.trim(), color: $('#b-color').value, x: S.blip.x, y: S.blip.y, z: S.blip.z, here: S.blip.here, fromTp: S.blip.fromTp };
  }
  const r = await post('saveMap', d);
  if (!r || !r.ok) return toast(false, r && r.msg);
  toast(true, r.msg);
  const wasNew = !S.editing;
  S.editing = r.id;
  if (wasNew) {
    $('#e-head').textContent = t('edit_map');
    $('#e-del').hidden = false;
    $('#e-tps-lock').hidden = true;
    $('#e-tps-box').hidden = false;
    $('#t-list').innerHTML = '';
  }
}

async function deleteMap() {
  const m = S.maps.find(x => x.id === S.editing);
  if (!m || !(await confirmBox(t('del_map_t'), t('del_map_p', m.name)))) return;
  const r = await post('deleteMap', { id: m.id });
  toast(!!(r && r.ok), r && r.msg);
  if (r && r.ok) { S.editing = null; S.current = null; show('grid'); }
}

function renderTpList(m) {
  const box = $('#t-list'); box.innerHTML = '';
  (m.tps || []).forEach((tp, i) => {
    const row = document.createElement('div');
    row.className = 'tp-row';
    row.innerHTML = `<span class="num"></span><div class="meta"><input maxlength="60"><small></small></div>
      <button class="icon" data-a="rename">${ICON.save}</button>
      <button class="icon" data-a="move">${ICON.here}</button>
      <button class="icon" data-a="test">${ICON.play}</button>
      <button class="icon del" data-a="del">${ICON.del}</button>`;
    $('.num', row).textContent = i + 1;
    $('input', row).value = tp.label;
    $('small', row).textContent = tp.x != null ? `${fmt(tp.x)}, ${fmt(tp.y)}, ${fmt(tp.z)} · ${fmt(tp.h || 0)}` : '';
    $('[data-a=rename]', row).title = t('tp_rename');
    $('[data-a=move]', row).title = t('tp_move');
    $('[data-a=test]', row).title = t('tp_test');
    $('[data-a=del]', row).title = t('tp_del');
    const label = () => $('input', row).value.trim();
    $('input', row).onkeydown = e => { if (e.key === 'Enter') $('[data-a=rename]', row).click(); };
    $('[data-a=rename]', row).onclick = async () => {
      const r = await post('saveTp', { mapId: m.id, id: tp.id, label: label(), keepPos: true, sort: i });
      toast(!!(r && r.ok), r && r.msg);
    };
    $('[data-a=move]', row).onclick = async () => {
      const r = await post('saveTp', { mapId: m.id, id: tp.id, label: label(), here: true, sort: i });
      toast(!!(r && r.ok), r && r.msg);
    };
    $('[data-a=test]', row).onclick = () => post('teleport', { mapId: m.id, tpId: tp.id });
    $('[data-a=del]', row).onclick = async () => {
      if (!(await confirmBox(t('del_tp_t'), t('del_tp_p', tp.label)))) return;
      const r = await post('deleteTp', { mapId: m.id, tpId: tp.id });
      toast(!!(r && r.ok), r && r.msg);
    };
    box.append(row);
  });
}

async function addTp(manual) {
  if (!S.editing) return toast(false, t('save_first'));
  const m = S.maps.find(x => x.id === S.editing);
  const d = { mapId: S.editing, label: $('#t-label').value.trim(), sort: m ? (m.tps || []).length : 0 };
  if (manual) {
    const x = $('#t-x').value, y = $('#t-y').value, z = $('#t-z').value;
    if (x === '' || y === '' || z === '') return toast(false, t('bad_xyz'));
    Object.assign(d, { x: Number(x), y: Number(y), z: Number(z), h: Number($('#t-h').value) || 0 });
  } else d.here = true;
  const r = await post('saveTp', d);
  toast(!!(r && r.ok), r && r.msg);
  if (r && r.ok) { $('#t-label').value = ''; ['#t-x', '#t-y', '#t-z', '#t-h'].forEach(s => { $(s).value = ''; }); }
}

async function pasteVector() {
  let txt = '';
  try { txt = await navigator.clipboard.readText(); } catch { /* sem permissão */ }
  const nums = (txt.match(/-?\d+(?:\.\d+)?/g) || []).map(Number);
  if (nums.length < 3) return toast(false, t('paste_fail'));
  $('#t-x').value = nums[0]; $('#t-y').value = nums[1]; $('#t-z').value = nums[2];
  if (nums.length > 3) $('#t-h').value = nums[3];
}

/* ---------------- abrir / fechar ---------------- */
function openUI(d) {
  if (d.lang && !localStorage.getItem('gvit_lang')) S.lang = d.lang;
  if (d.store) S.store = d.store;
  if (d.blips) S.blipCfg = d.blips;
  $('#app').classList.remove('hidden');
  S.q = ''; $('#q').value = '';
  show('grid');
  applyLang();
}

function closeUI() {
  $('#app').classList.add('hidden');
  $('#modal').hidden = true;
}

function requestClose() { post('close'); closeUI(); }

window.addEventListener('message', e => {
  const d = e.data || {};
  if (d.action === 'open') openUI(d);
  else if (d.action === 'close') closeUI();
  else if (d.action === 'toast') toast(d.kind !== 'error', d.msg, d.title, d.kind);
  else if (d.action === 'data') {
    S.maps = Array.isArray(d.maps) ? d.maps : [];
    S.canEdit = !!d.canEdit;
    S.canReturn = !!d.canReturn;
    if (S.view === 'edit' && !S.canEdit) show('grid');
    render();
  }
});

document.addEventListener('keydown', e => {
  if (e.key !== 'Escape' || $('#app').classList.contains('hidden')) return;
  if (!$('#modal').hidden) { $('#m-no').click(); return; }
  if (S.view === 'edit') { $('[data-goto=back]').click(); return; }
  if (S.view === 'detail') { show('grid'); return; }
  requestClose();
});

/* ---------------- eventos ---------------- */
try { const l = localStorage.getItem('gvit_lang'); if (l && I18N[l]) S.lang = l; } catch { /* ignore */ }

$$('[data-close]').forEach(el => { el.onclick = requestClose; });
$('#b-lang').onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; try { localStorage.setItem('gvit_lang', S.lang); } catch { /* ignore */ } applyLang(); };
$('#q').oninput = e => { S.q = e.target.value; renderGrid(); };
$('#b-new').onclick = () => openEditor(null);
$('#b-back').onclick = () => post('goBack');
$$('[data-goto]').forEach(el => {
  el.onclick = () => {
    if (el.dataset.goto === 'back') {
      if (S.editing && S.maps.find(x => x.id === S.editing)) openDetail(S.editing); else show('grid');
    } else show(el.dataset.goto);
  };
});
$('#e-form').onsubmit = saveMap;
$('#e-del').onclick = deleteMap;
$('#f-image').oninput = () => { clearTimeout(prevTimer); prevTimer = setTimeout(updatePreview, 350); };
$('#t-here').onclick = () => addTp(false);
$('#t-add').onclick = () => addTp(true);
$('#t-paste').onclick = pasteVector;
$('#t-label').onkeydown = e => { if (e.key === 'Enter') { e.preventDefault(); addTp(false); } };
$('#b-on').onchange = e => { $('#b-body').hidden = !e.target.checked; };
$('#b-here').onclick = () => { setBlipPos(0, 0, 0, 'here'); S.blip.x = null; toast(true, t('b_set')); };
$('#b-tp').onclick = () => {
  const m = S.maps.find(x => x.id === S.editing);
  const tp = m && m.tps && m.tps[0];
  if (!tp) return toast(false, t('b_need_tp'));
  setBlipPos(tp.x, tp.y, tp.z, 'tp');
  toast(true, t('b_set'));
};
