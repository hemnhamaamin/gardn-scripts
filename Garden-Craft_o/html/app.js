/* Garden-Craft · tela (bancada, pasta de receitas e Central) */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Craft';
const post = (n, d = {}) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d) }).then((r) => r.json()).catch(() => 0);
const call = (name, ...args) => post('cb', { name, args });
const $ = (s, r = document) => r.querySelector(s); const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const esc = (v) => String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const root = () => $('#root');
const arr = (v) => Array.isArray(v) ? v : (v && typeof v === 'object' ? Object.values(v) : []);
const S = { lang: 'pt', view: null, d: null };

const L = {
  pt: { craft: 'Fabricação', req: 'Itens necessários', tool: 'Ferramenta', time: 'Tempo', unlocked: 'Liberada', locked: 'Bloqueada', copy: 'Cópia', go: 'Fabricar', needBp: 'Precisa do blueprint',
    lvl: 'Experiência', close: 'Fechar', all: 'Tudo', none: 'Nenhuma receita nesta bancada.', sec: 's',
    folder: 'Pasta de Receitas', owner: 'Pertence a', inFolder: 'Na pasta', loose: 'Soltos na bolsa', store: 'Guardar', take: 'Tirar', copyBtn: 'Copiar', orig: 'Original',
    copyHint: 'Copiar pede Pena e Tinta + Papel de Receita na bolsa. A cópia vence junto com o original.', notMine: 'Não é sua',
    central: 'Fabricação · Central', centralSub: 'Bancadas, receitas, blueprints e registro de cada ofício', recipes: 'Receitas', benches: 'Bancadas', log: 'Registro',
    scriptTab: 'As receitas desta aba vêm do script %s. Aqui você cuida dos blueprints e vê o registro; o resto continua no painel do próprio script.', offline: 'Script desligado',
    needs: 'Pede blueprint', minStars: 'Maestria mínima para fazer', bpPrice: 'Preço no Cartório (0 = usa o padrão)',
    shopH: 'Cartório', shopOn: 'À venda no Cartório', hours: 'Horário de venda (hora do jogo)', hFrom: 'De', hTo: 'Até', always: 'Sempre', sjobs: 'Só para os jobs (nome:cargo, um por linha; vazio = geral)',
    shopCat: 'Blueprints', shopPlaces: 'Locais', shopNote: 'Escolha um blueprint pra pôr à venda, dar preço, horário e jobs. Os locais do cartório ficam na aba Locais.',
    onSale: 'à venda', offSale: 'fora da venda', general: 'geral',
    sh_title: 'Cartório', sh_em: 'blueprints', sh_bp: 'Blueprints', sh_mine: 'Meus blueprints', sh_goods: 'Papelaria',
    sh_bpSub: 'Receitas da cidade. O blueprint libera a receita; a maestria vem de fabricar.', sh_mineSub: 'Renove a tinta antes de apagar ou faça uma cópia.', sh_goodsSub: 'Pasta de receitas, papel e pena.',
    sh_cash: 'Seu dinheiro', sh_hour: 'Hora', sh_need: 'Pede maestria', sh_buy: 'Comprar', sh_renew: 'Renovar', sh_copy: 'Fazer cópia', sh_have: 'Você já tem',
    sh_closed: 'Só vende %s', sh_soldout: 'Esgotado', sh_only: 'Só para: %s', sh_all: 'Todos', sh_trade: 'Só ofício', sh_nBp: '%s blueprints', sh_pickCat: 'Escolha uma categoria pra ver os blueprints dela. Todos podem ver; só o ofício certo compra.', sh_noneBp: 'Nenhum blueprint à venda agora.', sh_noneMine: 'Você não tem blueprint na bolsa nem na pasta.',
    sh_orig: 'Original', sh_copyTag: 'Cópia', sh_days: '%s d', sh_copyHint: 'A cópia vence junto com o original. Precisa de 1 Papel de Receita (você tem %s).', sh_renewHint: 'Renovar faz a tinta durar %s dias de novo. Cópia não renova.',
    sh_copyNo: 'Esta receita não pode ser copiada.', sh_total: 'Total', sh_cantAfford: 'Dinheiro insuficiente', edShort: 'edição', edition: 'Edição (0 = sem limite)', canCopy: 'Pode copiar', give: 'Dar blueprint', m3d: 'Modelo 3D do item (o mesmo da Feira/Antiquário)', m3t: 'Testar', m3n: 'Esta receita não diz qual item faz.', target: 'ID (vazio = você)', qty: 'Qtd', sold: 'entregues',
    newRecipe: 'Nova receita', edit: 'Editar', del: 'Apagar', save: 'Salvar', name: 'Nome', desc: 'Descrição', cat: 'Categoria', out: 'Item que sai', outN: 'Quantidade',
    ing: 'Ingredientes', addIng: 'Adicionar ingrediente', anim: 'Animação', prop: 'Prévia 3D (modelo)', image: 'Imagem (opcional)', qual: 'Sai com qualidade', search: 'Buscar item...',
    newBench: 'Nova bancada', jobs: 'Jobs (nome:cargo, um por linha; vazio = todos)', propBench: 'Objeto (vazio = usa o móvel do mapa)', camBench: 'Câmera de cena', here: 'Salvar aqui (minha posição)', p3d: 'Prévia 3D (onde o item gira e a câmera olha)', p3m: 'Marcar com a mira', p3x: 'Tirar', p3n: 'Sem local: usa a frente da bancada',
    go2: 'Ir', when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe', pick: 'Escolha uma receita ou crie uma nova.', m3tab: 'Modelos 3D', m3all: 'Todos', m3yes: 'Com 3D', m3no: 'Sem 3D', m3hint: 'O modelo vale em todo lugar: Feira, Antiquário, Cozinha, mercados e bancadas.', m3pick: 'Escolha um item.', view: 'Vitrine: faça esta receita na estação do script', vitrine: 'Abas de outros scripts: a bancada é só vitrine (mostra em 3D, não fabrica).', pickB: 'Escolha uma bancada ou crie uma nova.', benchRecipes: 'Receitas desta bancada', folderAll: 'Pasta com todos os blueprints da aba' },
  en: { craft: 'Crafting', req: 'Required items', tool: 'Tool', time: 'Time', unlocked: 'Unlocked', locked: 'Locked', copy: 'Copy', go: 'Craft', needBp: 'Needs the blueprint',
    lvl: 'Experience', close: 'Close', all: 'All', none: 'No recipes at this bench.', sec: 's',
    folder: 'Recipe Folder', owner: 'Belongs to', inFolder: 'In the folder', loose: 'Loose in the bag', store: 'Store', take: 'Take', copyBtn: 'Copy', orig: 'Original',
    copyHint: 'Copying needs Quill & Ink + Recipe Paper. The copy expires together with the original.', notMine: 'Not yours',
    central: 'Crafting · Central', centralSub: 'Benches, recipes, blueprints and log for each trade', recipes: 'Recipes', benches: 'Benches', log: 'Log',
    scriptTab: 'Recipes in this tab come from %s. Here you manage blueprints and see the log; everything else stays in that script\'s panel.', offline: 'Script off',
    needs: 'Needs blueprint', minStars: 'Minimum mastery to craft', bpPrice: 'Price at the Registry (0 = default)',
    shopH: 'Registry', shopOn: 'For sale at the Registry', hours: 'Sale hours (game time)', hFrom: 'From', hTo: 'To', always: 'Always', sjobs: 'Only for jobs (name:grade, one per line; empty = everyone)',
    shopCat: 'Blueprints', shopPlaces: 'Places', shopNote: 'Pick a blueprint to put on sale, set price, hours and jobs. Registry places are in the Places tab.',
    onSale: 'on sale', offSale: 'not on sale', general: 'everyone',
    sh_title: 'Registry', sh_em: 'blueprints', sh_bp: 'Blueprints', sh_mine: 'My blueprints', sh_goods: 'Stationery',
    sh_bpSub: 'The city recipes. The blueprint unlocks the recipe; mastery comes from crafting.', sh_mineSub: 'Renew the ink before it fades or make a copy.', sh_goodsSub: 'Recipe folder, paper and quill.',
    sh_cash: 'Your money', sh_hour: 'Hour', sh_need: 'Needs mastery', sh_buy: 'Buy', sh_renew: 'Renew', sh_copy: 'Make a copy', sh_have: 'You already have it',
    sh_closed: 'Only sold %s', sh_soldout: 'Sold out', sh_only: 'Only for: %s', sh_all: 'All', sh_trade: 'Trade only', sh_nBp: '%s blueprints', sh_pickCat: 'Pick a category to see its blueprints. Everyone can look; only the right trade can buy.', sh_noneBp: 'No blueprints on sale for you right now.', sh_noneMine: 'You have no blueprint in your bag or folder.',
    sh_orig: 'Original', sh_copyTag: 'Copy', sh_days: '%s d', sh_copyHint: 'The copy expires with the original. Needs 1 Recipe Paper (you have %s).', sh_renewHint: 'Renewing makes the ink last %s days again. Copies cannot be renewed.',
    sh_copyNo: 'This recipe cannot be copied.', sh_total: 'Total', sh_cantAfford: 'Not enough money', edShort: 'edition', edition: 'Edition (0 = unlimited)', canCopy: 'Can copy', give: 'Give blueprint', m3d: 'Item 3D model (same as Market/Antique shop)', m3t: 'Test', m3n: 'This recipe does not say which item it makes.', target: 'ID (empty = you)', qty: 'Qty', sold: 'given',
    newRecipe: 'New recipe', edit: 'Edit', del: 'Delete', save: 'Save', name: 'Name', desc: 'Description', cat: 'Category', out: 'Output item', outN: 'Amount',
    ing: 'Ingredients', addIng: 'Add ingredient', anim: 'Animation', prop: '3D preview (model)', image: 'Image (optional)', qual: 'Comes out with quality', search: 'Search item...',
    newBench: 'New bench', jobs: 'Jobs (name:grade, one per line; empty = everyone)', propBench: 'Object (empty = uses the map furniture)', camBench: 'Scene camera', here: 'Save here (my position)', p3d: '3D preview (where the item spins and the camera looks)', p3m: 'Mark with aim', p3x: 'Remove', p3n: 'No spot: uses the front of the bench',
    go2: 'Go', when: 'When', who: 'Who', action: 'Action', info: 'Detail', pick: 'Pick a recipe or create a new one.', m3tab: '3D models', m3all: 'All', m3yes: 'With 3D', m3no: 'No 3D', m3hint: 'The model works everywhere: Market, Antique shop, Kitchen, stores and benches.', m3pick: 'Pick an item.', view: 'Showcase: make this recipe at the script station', vitrine: 'Tabs from other scripts: the bench is a showcase only (shows in 3D, does not craft).', pickB: 'Pick a bench or create a new one.', benchRecipes: 'Recipes at this bench', folderAll: 'Folder with every blueprint in this tab' },
};
const t = (k, ...a) => { let s = (L[S.lang] || L.pt)[k] ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace('%s', v); }); return s; };
const IC = {
  back: '<path d="M15 5l-7 7 7 7"/>',
  x: '<path d="M6 6l12 12M18 6L6 18"/>', lock: '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>', clock: '<circle cx="12" cy="12" r="8"/><path d="M12 8v4l3 2"/>',
  box: '<path d="M4 8l8-4 8 4v8l-8 4-8-4z"/><path d="M4 8l8 4 8-4M12 12v8"/>', pot: '<path d="M5 10h14v6a4 4 0 0 1-4 4H9a4 4 0 0 1-4-4z"/><path d="M3 10h18M9 6c0-1 1-2 1-3M14 6c0-1 1-2 1-3"/>',
  needle: '<path d="M18 4L6 16l-2 4 4-2L20 6z"/><circle cx="17" cy="7" r="1"/>', flask: '<path d="M9 3h6M10 3v6l-5 9a2 2 0 0 0 2 3h10a2 2 0 0 0 2-3l-5-9V3"/>',
  flower: '<circle cx="12" cy="9" r="3"/><path d="M12 12v9M12 6a3 3 0 1 1 3 3M12 6a3 3 0 1 0-3 3"/>', cross: '<path d="M10 4h4v6h6v4h-6v6h-4v-6H4v-4h6z"/>',
  badge: '<path d="M12 3l7 3v5c0 5-3 8-7 10-4-2-7-5-7-10V6z"/>', anvil: '<path d="M4 8h12a4 4 0 0 1-4 4H9l1 4h4v4H6v-4h4l-1-4H6a2 2 0 0 1-2-2z"/>',
  folder: '<path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>', plus: '<path d="M12 5v14M5 12h14"/>', trash: '<path d="M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13"/>',
  stamp: '<path d="M9 4h6l-1 7h-4z"/><path d="M5 14h14v3H5zM7 20h10"/>', coin: '<circle cx="12" cy="12" r="8"/><path d="M12 7v10M9.5 9.5c.5-1 1.5-1.5 2.5-1.5 1.4 0 2.5.8 2.5 2s-1 1.7-2.5 2-2.5.8-2.5 2 1.1 2 2.5 2c1 0 2-.5 2.5-1.5"/>',
  book: '<path d="M4 5a2 2 0 0 1 2-2h13v16H6a2 2 0 0 0-2 2z"/><path d="M4 19a2 2 0 0 1 2-2h13"/>', copy: '<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2"/>', refresh: '<path d="M20 11a8 8 0 1 0-2.3 5.7M20 5v6h-6"/>',
  pin: '<path d="M12 21s-6-6-6-11a6 6 0 0 1 12 0c0 5-6 11-6 11z"/><circle cx="12" cy="10" r="2"/>', cube: '<path d="M12 3l8 4.5v9L12 21l-8-4.5v-9z"/><path d="M12 12l8-4.5M12 12v9M12 12L4 7.5"/>', hammer: '<path d="M14 4l6 6-3 3-6-6zM11 7L4 20l3 0 8-10"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.box}</svg>`;
function toast(m) { const e = document.createElement('div'); e.className = 'toast'; e.textContent = m; $('#toasts').appendChild(e); setTimeout(() => e.remove(), 3200); }
function close() { document.body.classList.add('hid'); root().innerHTML = ''; S.view = null; post('close'); }
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.view) { e.preventDefault(); close(); } });
function langBtn() { return `<button class="hb" id="lng">${S.lang === 'pt' ? 'PT' : 'EN'}</button>`; }
function bindLang(re) { const b = $('#lng'); if (b) b.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); re(); }; }

/* ============================================================== bancada */
const B = { cat: 'all', sel: null, qty: 1 };
function benchRender() {
  const d = S.d; const recs = arr(d.recipes);
  const cats = [...new Set(recs.map((r) => r.cat).filter(Boolean))];
  const list = recs.filter((r) => B.cat === 'all' || r.cat === B.cat);
  if (B.sel == null || !recs.find((r) => String(r.id) === String(B.sel))) B.sel = list[0] ? list[0].id : null;
  const r = recs.find((x) => String(x.id) === String(B.sel));
  const lack = r && r.view ? true : r ? arr(r.ing).some((i) => i.have < i.n * B.qty) || (r.tool && !r.tool.have) : true;
  root().innerHTML = `<div class="bench">
    <div class="bl">
      <div class="big"><h1>${esc(t('craft'))}</h1><em>${esc(d.tab)}</em></div>
      <div class="cat"><b>${esc(d.label)}</b><p>${d.mastery ? `${esc(d.mastery.txt)} · ${esc(d.mastery.sub)}` : `${esc(t('lvl'))} · ${'▮'.repeat(d.lvl || 0)}${'▯'.repeat(Math.max(0, 10 - (d.lvl || 0)))}`}</p></div>
      <div class="bwrap">
        <div class="cats"><button class="${B.cat === 'all' ? 'on' : ''}" data-c="all">${ic(d.icon)}</button>${cats.map((c) => `<button class="${B.cat === c ? 'on' : ''}" data-c="${esc(c)}" title="${esc(c)}">${esc(c.slice(0, 3).toUpperCase())}</button>`).join('')}</div>
        <div class="grid">${list.length ? list.map((x) => `<button class="card ${String(x.id) === String(B.sel) ? 'on' : ''} ${x.locked ? 'lock' : ''}" data-r="${x.id}">
          ${x.locked ? `<span class="lk">${ic('lock')}</span>` : ''}<img src="${esc(x.out.image)}" onerror="this.style.visibility='hidden'"><span>${esc(x.label)}</span></button>`).join('') : `<div class="empty">${esc(t('none'))}</div>`}</div>
      </div>
      <div class="foot"><button id="bx">ESC · ${esc(t('close'))}</button>${langBtn()}</div>
    </div>
    <div></div>
    ${r ? `<div class="br">
      <small class="k">${esc(d.label)}</small><h2>${esc(r.label)}</h2>${r.desc ? `<p class="d">${esc(r.desc)}</p>` : ''}
      ${r.view ? `<div class="ri"><img src="${esc(r.out.image)}" onerror="this.style.visibility='hidden'"><div><b>${esc(r.out.label)}</b><small>${esc(t('view'))}</small></div></div>` : `<div class="row">${r.cat ? `<span class="chip">${esc(r.cat)}</span>` : ''}<span class="chip">${ic('clock')}${r.time}${t('sec')}</span>
        <span class="chip ${r.locked ? 'bad' : 'ok'}">${r.locked ? ic('lock') + esc(t('locked')) : esc(r.copy ? t('copy') : t('unlocked'))}</span>${r.locked ? '' : `<span class="chip">${esc(r.starTxt || '')}</span>`}</div>
      <h3>${esc(t('req'))}</h3>
      <div class="req">${arr(r.ing).map((i) => `<div class="ri ${i.have < i.n * B.qty ? 'bad' : ''}"><img src="${esc(i.image)}" onerror="this.style.visibility='hidden'"><div><b>${esc(i.label)}</b><small>${i.have} / ${i.n * B.qty}</small></div></div>`).join('')}
        ${r.tool ? `<div class="ri ${r.tool.have ? '' : 'bad'}"><div><b>${esc(t('tool'))}: ${esc(r.tool.label)}</b><small>${r.tool.have ? '✓' : '—'}</small></div></div>` : ''}</div>
      <div class="ri"><img src="${esc(r.out.image)}" onerror="this.style.visibility='hidden'"><div><b>${esc(r.out.label)}</b><small>× ${r.out.n * B.qty}</small></div></div>
      <div class="qty"><button id="qm">−</button><div>${B.qty}x</div><button id="qp">+</button></div>
      <button class="go" id="go" ${r.locked || lack ? 'disabled' : ''}>${r.locked ? ic('lock') + esc(t('needBp')) : esc(t('go'))}</button>`}
    </div>` : '<div></div>'}
  </div>`;
  $$('[data-c]').forEach((b) => b.onclick = () => { B.cat = b.dataset.c; B.sel = null; benchRender(); });
  $$('[data-r]').forEach((b) => b.onclick = () => { B.sel = b.dataset.r; B.qty = 1; benchRender(); });
  if ($('#qm')) $('#qm').onclick = () => { B.qty = Math.max(1, B.qty - 1); benchRender(); };
  if ($('#qp')) $('#qp').onclick = () => { B.qty = Math.min(d.max || 10, B.qty + 1); benchRender(); };
  if ($('#go')) $('#go').onclick = async () => { $('#go').disabled = true; const ok = await post('craft', { id: B.sel, qty: B.qty }); if (!ok) $('#go').disabled = false; };
  $('#bx').onclick = close; bindLang(benchRender);
  if (r && r.prop !== B.prop) { B.prop = r.prop; post('preview', { prop: r.prop || '' }); }
}

/* ============================================================== pasta */
function folderRender() {
  const d = S.d; const list = arr(d.list); const loose = arr(d.loose);
  root().innerHTML = `<div class="panel mid">
    <div class="head"><span class="sticker">${ic('folder')}</span><div class="tt"><h1>${esc(t('folder'))}</h1><p>${list.length}/${d.max}</p></div>${langBtn()}<button class="hb" id="fx">${ic('x')}</button></div>
    <div class="tag"><span class="hole"></span><div style="flex:1"><small>${esc(t('owner'))}</small><b>${esc(d.owner || '?')}</b></div><small>${esc(d.serial)}</small>${d.mine ? '' : `<span class="chip bad">${esc(t('notMine'))}</span>`}</div>
    <h3>${esc(t('inFolder'))}</h3>
    <div class="list">${list.length ? list.map((e) => `<div class="it"><div class="nm"><b>${esc(e.name)}</b><small>${esc(e.tab)} · ${esc(e.copy ? t('copy') : t('orig'))}${e.ed ? ' · ' + esc(e.ed) : ''}${e.life ? ' · ' + esc(e.life) : ''}</small></div>
      ${!e.copy && !e.nocopy ? `<button class="btn g sm" data-cp="${e.i}" ${d.pen && d.paper ? '' : 'disabled'}>${esc(t('copyBtn'))}</button>` : ''}<button class="btn w sm" data-tk="${e.i}">${esc(t('take'))}</button></div>`).join('') : '<div class="empty">—</div>'}
      <h3 style="margin-top:.5rem">${esc(t('loose'))}</h3>
      ${loose.length ? loose.map((e) => `<div class="it"><div class="nm"><b>${esc(e.name)}</b><small>${esc(e.copy ? t('copy') : t('orig'))}${e.ed ? ' · ' + esc(e.ed) : ''}${e.life ? ' · ' + esc(e.life) : ''}</small></div><button class="btn w sm" data-pt="${e.slot}">${esc(t('store'))}</button></div>`).join('') : '<div class="empty">—</div>'}
    </div>
    <p class="note">${esc(t('copyHint'))}</p>
  </div>`;
  const upd = (r) => { if (r && r.serial) { S.d = r; folderRender(); } };
  $$('[data-pt]').forEach((b) => b.onclick = async () => upd(await post('folderPut', { slot: Number(b.dataset.pt) })));
  $$('[data-tk]').forEach((b) => b.onclick = async () => upd(await post('folderTake', { i: Number(b.dataset.tk) })));
  $$('[data-cp]').forEach((b) => b.onclick = async () => { await post('folderCopy', { i: Number(b.dataset.cp) }); });
  $('#fx').onclick = close; bindLang(folderRender);
}

/* ============================================================== Central */
const A = { tab: null, sub: 'recipes', d: null, rec: null, bench: null };
const M3 = { q: '', f: 'all', p: 1, sel: null, data: null, withM: null };
async function m3Load() { const r = await call('gardenc:aM3d', { q: M3.q, f: M3.f, p: M3.p }); if (r && r.items) { M3.data = r; M3.withM = r.withM; } }
async function loadTab(id) { if (id === '_m3d') { A.tab = '_m3d'; A.d = { tab: '_m3d', kind: 'models' }; await m3Load(); centralRender(); return; } A.tab = id; A.rec = null; A.bench = null; A.editing = false; const r = await call('gardenc:aTab', id); if (r) { A.d = r; if (r.kind === 'script' && A.sub === 'benches') A.sub = 'recipes'; } centralRender(); }
function dt(ts) { if (!ts) return ''; const d = new Date(ts * 1000); return d.toLocaleDateString('pt-BR') + ' ' + d.toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' }); }
function centralRender() {
  const H = S.d; const tabs = arr(H.tabs); const d = A.d;
  root().innerHTML = `<div class="panel adm">
    <div class="head"><span class="sticker">${ic('hammer')}</span><div class="tt"><h1>${esc(t('central'))}</h1><p>${esc(t('centralSub'))}</p></div>${langBtn()}<button class="hb" id="cx">${ic('x')}</button></div>
    <div class="main">
      <div class="side"><button class="${A.tab === '_m3d' ? 'on' : ''}" data-t="_m3d">${ic('cube')}<span>${esc(t('m3tab'))}</span><small>${M3.withM == null ? '' : M3.withM}</small></button>${tabs.map((x) => `<button class="${x.id === A.tab ? 'on' : ''} ${x.running ? '' : 'off'}" data-t="${x.id}">${ic(x.icon)}<span>${esc(x.label)}</span><small>${x.n}</small></button>`).join('')}</div>
      <div class="pane" id="pane">${d ? '' : `<div class="empty">${esc(t('pick'))}</div>`}</div>
    </div></div>`;
  $$('[data-t]').forEach((b) => b.onclick = () => loadTab(b.dataset.t));
  $('#cx').onclick = close; bindLang(centralRender);
  if (d) paneRender();
}
function modelsPane() {
  const p = $('#pane'); const D = M3.data || { items: [], page: 1, pages: 1, total: 0 };
  const it = arr(D.items).find((x) => x.name === M3.sel);
  p.innerHTML = `<div class="row"><input class="inp" id="m3q" placeholder="${esc(t('search'))}" value="${esc(M3.q)}" style="flex:1">
      ${['all', 'yes', 'no'].map((k) => `<button class="btn ${M3.f === k ? 'w' : 'g'} sm" data-f="${k}">${esc(t('m3' + k))}</button>`).join('')}</div>
    <p class="note">${esc(t('m3hint'))} · ${D.total}</p>
    <div class="split" id="split"><div class="list">${arr(D.items).map((x) => `<div class="it ${x.name === M3.sel ? 'sel' : ''}" data-mi="${esc(x.name)}" style="cursor:pointer"><img src="${esc(x.image)}" onerror="this.style.visibility='hidden'"><div class="nm"><b>${esc(x.label)}</b><small>${esc(x.name)}${x.m3d ? ' · ' + esc(x.m3d) : ''}</small></div>${x.m3d ? ic('cube') : ''}</div>`).join('') || '<div class="empty">—</div>'}
      <div class="row" style="justify-content:space-between"><button class="btn g sm" id="m3pv" ${D.page <= 1 ? 'disabled' : ''}>‹</button><small>${D.page} / ${D.pages}</small><button class="btn g sm" id="m3nx" ${D.page >= D.pages ? 'disabled' : ''}>›</button></div></div>
    <div class="form">${it ? `<div class="row"><img src="${esc(it.image)}" style="width:3rem;height:3rem;object-fit:contain" onerror="this.style.visibility='hidden'"><div><b style="font:700 1.2rem Oswald;text-transform:uppercase">${esc(it.label)}</b><p class="note">${esc(it.name)}</p></div></div>
      <label class="f">${esc(t('m3d'))}<input class="inp" id="m3" value="${esc(it.m3d || '')}" placeholder="p_..."></label>
      <div class="row"><button class="btn g sm" id="m3s">${esc(t('save'))}</button><button class="btn w sm" id="m3t">${esc(t('m3t'))}</button></div>` : `<div class="empty">${esc(t('m3pick'))}</div>`}</div></div>`;
  let tm; $('#m3q').oninput = (e) => { clearTimeout(tm); tm = setTimeout(async () => { M3.q = e.target.value; M3.p = 1; await m3Load(); modelsPane(); const n = $('#m3q'); n.focus(); n.setSelectionRange(n.value.length, n.value.length); }, 350); };
  $$('[data-f]', p).forEach((b) => b.onclick = async () => { M3.f = b.dataset.f; M3.p = 1; await m3Load(); modelsPane(); });
  $$('[data-mi]', p).forEach((el) => el.onclick = () => { M3.sel = el.dataset.mi; modelsPane(); });
  $('#m3pv').onclick = async () => { M3.p = Math.max(1, D.page - 1); await m3Load(); modelsPane(); };
  $('#m3nx').onclick = async () => { M3.p = D.page + 1; await m3Load(); modelsPane(); };
  if (it) {
    $('#m3s').onclick = async () => { const r = await call('gardenc:aModel3d', { tab: '_m3d', item: it.name, model: $('#m3').value.trim() }); if (r) { toast('✓'); await m3Load(); modelsPane(); } };
    $('#m3t').onclick = () => { const m = $('#m3').value.trim(); if (m) post('test3d', { model: m, tab: '_m3d', rec: it.name }); };
  }
}
function paneRender() {
  const d = A.d; const p = $('#pane');
  if (d.kind === 'models') return modelsPane();
  const shop = d.kind === 'shop';
  if (shop && A.sub === 'recipes') A.sub = 'catalog';
  if (!shop && A.sub === 'catalog') A.sub = 'recipes';
  const subs = shop ? [['catalog', t('shopCat')], ['benches', t('shopPlaces')], ['log', t('log')]] : [['recipes', t('recipes')], ['benches', t('benches')], ['log', t('log')]];
  p.innerHTML = `<div class="subs">${subs.map(([k, l]) => `<button class="${A.sub === k ? 'on' : ''}" data-s="${k}">${esc(l)}</button>`).join('')}</div>
    ${d.kind === 'script' ? `<div class="warn">${esc(t('scriptTab', d.res))}${d.running ? '' : ' · ' + esc(t('offline'))}</div>` : ''}
    ${shop ? `<p class="note">${esc(t('shopNote'))}</p>` : `<div class="row"><input class="inp" id="fat" placeholder="${esc(t('target'))}" style="width:12rem"><button class="btn g sm" id="fa">${ic('folder')}${esc(t('folderAll'))}</button></div>`}
    <div class="split" id="split"></div>`;
  $$('[data-s]', p).forEach((b) => b.onclick = () => { A.sub = b.dataset.s; paneRender(); });
  if ($('#fa')) $('#fa').onclick = async () => setTab(await call('gardenc:aBpFolder', { tab: d.tab, target: $('#fat').value.trim() || null }));
  if (A.sub === 'recipes') recipesPane(); else if (A.sub === 'catalog') catalogPane(); else if (A.sub === 'benches') benchesPane(); else logPane();
}
const setTab = (r) => { if (r && r.tab) { A.d = r; paneRender(); toast('✓'); } };
function recipesPane() {
  const d = A.d; const sp = $('#split'); const recs = arr(d.recipes);
  const r = recs.find((x) => String(x.id) === String(A.rec));
  sp.innerHTML = `<div class="list">${d.kind === 'bench' ? `<button class="btn w sm" id="nr">${ic('plus')}${esc(t('newRecipe'))}</button>` : ''}
    ${recs.length ? recs.map((x) => `<div class="it ${String(x.id) === String(A.rec) ? 'sel' : ''}" data-rc="${esc(x.id)}" style="cursor:pointer">${x.image ? `<img src="${esc(x.image)}" onerror="this.style.visibility='hidden'">` : ''}
      <div class="nm"><b>${esc(x.label)}</b><small>${x.bp ? esc(t('needs')) : '—'}${x.ed ? ` · ${x.sold}/${x.ed} ${esc(t('sold'))}` : ''}</small></div></div>`).join('') : '<div class="empty">—</div>'}</div>
    <div class="form" id="rf"></div>`;
  $$('[data-rc]', sp).forEach((el) => el.onclick = () => { A.rec = el.dataset.rc; A.editing = false; recipesPane(); });
  if ($('#nr')) $('#nr').onclick = () => { A.rec = 'new'; A.editing = false; recipesPane(); };
  const f = $('#rf');
  if (A.rec === 'new' || (r && d.kind === 'bench' && A.editing)) return recipeForm(f, A.rec === 'new' ? null : r);
  if (!r) { f.innerHTML = `<div class="empty">${esc(t('pick'))}</div>`; return; }
  f.innerHTML = `<div class="row">${r.image ? `<img src="${esc(r.image)}" style="width:3rem;height:3rem;object-fit:contain">` : ''}<div><b style="font:700 1.2rem Oswald;text-transform:uppercase">${esc(r.label)}</b><p class="note">${esc(r.desc || '')}</p></div></div>
    <h3>Blueprint</h3>
    <div class="row" style="justify-content:space-between"><span>${esc(t('needs'))}</span><button class="sw ${r.bp ? 'on' : ''}" id="sbp"></button></div>
    <div class="row" style="justify-content:space-between"><span>${esc(t('canCopy'))}</span><button class="sw ${r.nocopy ? '' : 'on'}" id="snc"></button></div>
    <label class="f">${esc(t('edition'))}<div class="row"><input class="inp" id="sed" type="number" min="0" value="${r.ed || 0}" style="flex:1"><button class="btn g sm" id="sedb">${esc(t('save'))}</button></div></label>
    ${r.ed ? `<p class="note">${r.sold}/${r.ed} ${esc(t('sold'))}</p>` : ''}
    <label class="f">${esc(t('minStars'))}<div class="row"><select class="inp" id="sms" style="flex:1">${[1, 2, 3].map((n) => `<option value="${n}" ${Number(r.minStars || 1) === n ? 'selected' : ''}>${'★'.repeat(n)}${'☆'.repeat(3 - n)}</option>`).join('')}</select></div></label>
    <label class="f">${esc(t('bpPrice'))}<div class="row"><input class="inp" id="spr" type="number" min="0" step="0.5" value="${r.price || 0}" style="flex:1"><button class="btn g sm" id="sprb">${esc(t('save'))}</button></div></label>
    ${r.bp ? shopFields(r) : ''}
    <h3>${esc(t('m3d'))}</h3>
    ${r.item ? `<div class="row"><input class="inp" id="m3" value="${esc(r.m3d || '')}" placeholder="p_..." style="flex:1"><button class="btn g sm" id="m3s">${esc(t('save'))}</button><button class="btn w sm" id="m3t">${esc(t('m3t'))}</button></div><p class="note">${esc(r.item)}</p>` : `<p class="note">${esc(t('m3n'))}</p>`}
    <h3>${esc(t('give'))}</h3>
    <div class="g3"><input class="inp" id="gt" placeholder="${esc(t('target'))}"><input class="inp" id="gn" type="number" min="1" value="1"><button class="btn w sm" id="gb">${esc(t('give'))}</button></div>
    ${d.kind === 'bench' ? `<div class="row" style="margin-top:auto"><button class="btn g sm" id="re">${esc(t('edit'))}</button><button class="btn o sm" id="rd">${ic('trash')}${esc(t('del'))}</button></div>` : ''}`;
  const set = async (o) => setTab(await call('gardenc:aBpSet', Object.assign({ tab: d.tab, id: r.id }, o)));
  $('#sbp').onclick = () => set({ bp: !r.bp });
  $('#snc').onclick = () => set({ nocopy: !r.nocopy });
  $('#sedb').onclick = () => set({ ed: Number($('#sed').value) || 0 });
  $('#sms').onchange = () => set({ minStars: Number($('#sms').value) || 1 });
  $('#sprb').onclick = () => set({ price: Number($('#spr').value) || 0 });
  if ($('#ssh')) bindShopFields(r, set);
  $('#gb').onclick = async () => setTab(await call('gardenc:aBpGive', { tab: d.tab, id: r.id, target: $('#gt').value.trim() || null, n: Number($('#gn').value) || 1 }));
  if ($('#m3s')) $('#m3s').onclick = async () => setTab(await call('gardenc:aModel3d', { tab: d.tab, item: r.item, model: $('#m3').value.trim() }));
  if ($('#m3t')) $('#m3t').onclick = () => { const m = $('#m3').value.trim(); if (m) post('test3d', { model: m, tab: d.tab, rec: r.id }); };
  if ($('#re')) $('#re').onclick = () => { A.editing = true; recipesPane(); };
  if ($('#rd')) $('#rd').onclick = async () => { A.rec = null; setTab(await call('gardenc:aRecipeDel', r.id)); };
}
// campos do Cartório de um blueprint (usado no detalhe da receita e na aba Cartório)
function shopFields(r) {
  const h = arr(r.hours); const jobs = Object.entries(r.sjobs || {}).map(([k, v]) => `${k}:${v}`).join('\n');
  const opt = (sel, from, to) => `<option value="">${esc(t('always'))}</option>` + Array.from({ length: to - from + 1 }, (_, i) => i + from).map((n) => `<option value="${n}" ${sel === n ? 'selected' : ''}>${String(n).padStart(2, '0')}h</option>`).join('');
  return `<h3>${esc(t('shopH'))}</h3>
    <div class="row" style="justify-content:space-between"><span>${esc(t('shopOn'))}</span><button class="sw ${r.shop ? 'on' : ''}" id="ssh"></button></div>
    <label class="f">${esc(t('hours'))}<div class="g3"><select class="inp" id="shf">${opt(h.length ? Number(h[0]) : null, 0, 23)}</select><select class="inp" id="sht">${opt(h.length ? Number(h[1]) : null, 1, 24)}</select><button class="btn g sm" id="shs">${esc(t('save'))}</button></div></label>
    <label class="f">${esc(t('sjobs'))}<textarea class="inp" id="sjb" rows="2">${esc(jobs)}</textarea></label><button class="btn g sm" id="sjs">${esc(t('save'))}</button>`;
}
function bindShopFields(r, set) {
  $('#ssh').onclick = () => set({ shop: !r.shop });
  $('#shs').onclick = () => { const a = $('#shf').value, b = $('#sht').value; set({ hours: a === '' || b === '' ? false : [Number(a), Number(b)] }); };
  $('#sjs').onclick = () => set({ sjobs: $('#sjb').value.split('\n').map((l) => l.trim()).filter(Boolean).map((l) => { const [n, g] = l.split(':'); return [n.trim(), Number(g) || 0]; }) });
}
function catalogPane() {
  const d = A.d; const sp = $('#split'); const recs = arr(d.catalog);
  const r = recs.find((x) => x.key === A.rec);
  sp.innerHTML = `<div class="list">${recs.length ? recs.map((x) => `<div class="it ${x.key === A.rec ? 'sel' : ''}" data-ck="${esc(x.key)}" style="cursor:pointer">${x.image ? `<img src="${esc(x.image)}" onerror="this.style.visibility='hidden'">` : ''}
      <div class="nm"><b>${esc(x.label)}</b><small>${esc(x.tabLabel)} · ${x.shop ? esc(t('onSale')) : esc(t('offSale'))}${x.price ? ' · $' + Number(x.price).toFixed(2) : ''}${x.hours ? ' · ' + String(x.hours[0]).padStart(2, '0') + 'h-' + String(x.hours[1] % 24).padStart(2, '0') + 'h' : ''}${x.sjobs ? ' · ' + Object.keys(x.sjobs).join(', ') : x.shop ? ' · ' + esc(t('general')) : ''}</small></div>
      ${x.shop ? `<span class="chip ok">${ic('stamp')}</span>` : ''}</div>`).join('') : '<div class="empty">—</div>'}</div>
    <div class="form" id="rf"></div>`;
  $$('[data-ck]', sp).forEach((el) => el.onclick = () => { A.rec = el.dataset.ck; catalogPane(); });
  const f = $('#rf');
  if (!r) { f.innerHTML = `<div class="empty">${esc(t('pick'))}</div>`; return; }
  f.innerHTML = `<div class="row">${r.image ? `<img src="${esc(r.image)}" style="width:3rem;height:3rem;object-fit:contain">` : ''}<div><b style="font:700 1.2rem Oswald;text-transform:uppercase">${esc(r.label)}</b><p class="note">${esc(r.tabLabel)}</p></div></div>
    ${shopFields(r)}
    <label class="f">${esc(t('bpPrice'))}<div class="row"><input class="inp" id="cpr" type="number" min="0" step="0.5" value="${r.price || 0}" style="flex:1"><button class="btn g sm" id="cprb">${esc(t('save'))}</button></div></label>
    <label class="f">${esc(t('minStars'))}<select class="inp" id="cms">${[1, 2, 3].map((n) => `<option value="${n}" ${Number(r.minStars || 1) === n ? 'selected' : ''}>${'★'.repeat(n)}${'☆'.repeat(3 - n)}</option>`).join('')}</select></label>
    <label class="f">${esc(t('edition'))}<div class="row"><input class="inp" id="ced" type="number" min="0" value="${r.ed || 0}" style="flex:1"><button class="btn g sm" id="cedb">${esc(t('save'))}</button></div></label>`;
  const set = async (o) => { const res = await call('gardenc:aBpSet', Object.assign({ tab: r.tab, id: r.id, back: 'shop' }, o)); if (res && res.tab) { A.d = res; catalogPane(); toast('✓'); } };
  bindShopFields(r, set);
  $('#cprb').onclick = () => set({ price: Number($('#cpr').value) || 0 });
  $('#cms').onchange = () => set({ minStars: Number($('#cms').value) || 1 });
  $('#cedb').onclick = () => set({ ed: Number($('#ced').value) || 0 });
}
function itemPicker(el, onPick) {
  let tm; el.addEventListener('input', () => { clearTimeout(tm); tm = setTimeout(async () => {
    const res = arr(await call('gardenc:aItems', el.value)); let dd = el.parentElement.querySelector('.dd'); if (dd) dd.remove();
    if (!res.length) return; dd = document.createElement('div'); dd.className = 'dd';
    dd.innerHTML = res.map((x) => `<button data-n="${esc(x.name)}"><img src="${esc(x.image)}" onerror="this.style.visibility='hidden'">${esc(x.label)} <small class="muted">${esc(x.name)}</small></button>`).join('');
    el.parentElement.appendChild(dd); $$('button', dd).forEach((b) => b.onclick = () => { el.value = b.dataset.n; dd.remove(); if (onPick) onPick(b.dataset.n); });
  }, 300); });
}
function recipeForm(f, r) {
  const raw = (r && r.raw) || {}; const ing = arr(raw.ing).map((i) => [i[0], i[1]]); const anims = arr(A.d.anims);
  const draw = () => {
    f.innerHTML = `<h3>${esc(r ? t('edit') : t('newRecipe'))}</h3>
      <label class="f">${esc(t('name'))}<input class="inp" id="fl" value="${esc(raw.label || '')}"></label>
      <label class="f">${esc(t('desc'))}<textarea class="inp" id="fd" rows="2">${esc(raw.desc || '')}</textarea></label>
      <div class="g2"><label class="f">${esc(t('cat'))}<input class="inp" id="fc" value="${esc(raw.cat || '')}" placeholder="bebida · comida · remedio · roupa · arma · municao..."></label></div>
      <div class="g2"><label class="f drop">${esc(t('out'))}<input class="inp" id="fo" placeholder="${esc(t('search'))}" value="${esc((raw.out || {}).item || '')}"></label></div>
      <h3>${esc(t('ing'))}</h3>
      ${ing.map((i, k) => `<div class="ingr"><div class="drop"><input class="inp" data-ig="${k}" value="${esc(i[0])}" placeholder="${esc(t('search'))}"></div><input class="inp" data-in="${k}" type="number" value="${i[1]}"><button class="hb" data-ix="${k}">${ic('x')}</button></div>`).join('')}
      <button class="btn g sm" id="fai">${ic('plus')}${esc(t('addIng'))}</button>
      <div class="g2"><label class="f drop">${esc(t('tool'))}<input class="inp" id="ftl" value="${esc(raw.tool || '')}" placeholder="${esc(t('search'))}"></label>
        <label class="f">${esc(t('anim'))}<select class="inp" id="fan"><option value="">—</option>${anims.map((a) => `<option ${raw.anim === a ? 'selected' : ''}>${esc(a)}</option>`).join('')}</select></label></div>
      <div class="g2"><label class="f">${esc(t('prop'))}<input class="inp" id="fp" value="${esc(raw.prop || '')}"></label><label class="f">${esc(t('image'))}<input class="inp" id="fi" value="${esc(raw.image || '')}"></label></div>
      <div class="row" style="justify-content:space-between"><span>${esc(t('needs'))}</span><button class="sw ${raw.bp === false ? '' : 'on'}" id="fbp"></button></div>
      <button class="btn w full" id="fs">${esc(t('save'))}</button>`;
    const keep = () => { raw.label = $('#fl').value; raw.desc = $('#fd').value; raw.cat = $('#fc').value; raw.out = { item: $('#fo').value.trim(), n: 1 };
      raw.tool = $('#ftl').value.trim(); raw.anim = $('#fan').value; raw.prop = $('#fp').value.trim(); raw.image = $('#fi').value.trim();
      $$('[data-ig]', f).forEach((el) => { ing[Number(el.dataset.ig)][0] = el.value.trim(); }); $$('[data-in]', f).forEach((el) => { ing[Number(el.dataset.in)][1] = Number(el.value) || 1; }); };
    itemPicker($('#fo')); itemPicker($('#ftl')); $$('[data-ig]', f).forEach((el) => itemPicker(el));
    $('#fai').onclick = () => { keep(); ing.push(['', 1]); draw(); };
    $$('[data-ix]', f).forEach((b) => b.onclick = () => { keep(); ing.splice(Number(b.dataset.ix), 1); draw(); });
    $('#fbp').onclick = (e) => { e.target.classList.toggle('on'); raw.bp = e.target.classList.contains('on'); };
    $('#fs').onclick = async () => { keep(); A.editing = false;
      const res = await call('gardenc:aRecipeSave', { id: r ? r.id : null, tab: A.d.tab, label: raw.label, desc: raw.desc, cat: raw.cat, time: raw.time, out: raw.out.item,
        ing: ing.filter((i) => i[0]), tool: raw.tool || null, anim: raw.anim, prop: raw.prop, image: raw.image, bp: raw.bp !== false });
      if (res && res.tab) { A.rec = null; setTab(res); } };
  };
  draw();
}
function benchesPane() {
  const d = A.d; const sp = $('#split'); const list = arr(d.benches);
  const b = list.find((x) => String(x.id) === String(A.bench));
  sp.innerHTML = `<div class="list"><button class="btn w sm" id="nb">${ic('plus')}${esc(t('newBench'))}</button>
    ${list.length ? list.map((x) => `<div class="it ${String(x.id) === String(A.bench) ? 'sel' : ''}" data-bc="${x.id}" style="cursor:pointer"><div class="nm"><b>${esc(x.label)}</b><small>#${x.id}${d.kind === 'shop' ? '' : ` · ${arr(x.recipes).length} ${esc(t('recipes'))}`}</small></div><button class="btn g sm" data-go="${x.id}">${ic('pin')}${esc(t('go2'))}</button></div>`).join('') : '<div class="empty">—</div>'}</div>
    <div class="form" id="bf"></div>`;
  $$('[data-bc]', sp).forEach((el) => el.onclick = (e) => { if (e.target.closest('[data-go]')) return; A.bench = el.dataset.bc; benchesPane(); });
  $$('[data-go]', sp).forEach((el) => el.onclick = () => call('gardenc:aBenchGo', Number(el.dataset.go)));
  $('#nb').onclick = () => { A.bench = 'new'; benchesPane(); };
  const f = $('#bf');
  if (!b && A.bench !== 'new') { f.innerHTML = `<div class="empty">${esc(t('pickB'))}</div>`; return; }
  const raw = b || { label: '', jobs: {}, recipes: [], cam: true };
  const jobs = Object.entries(raw.jobs || {}).map(([k, v]) => `${k}:${v}`).join('\n');
  const sel = new Set(arr(raw.recipes).map(String));
  f.innerHTML = `<h3>${esc(b ? `#${b.id}` : t('newBench'))}</h3>${d.kind !== 'bench' ? `<p class="note">${esc(t('vitrine'))}</p>` : ''}
    <label class="f">${esc(t('name'))}<input class="inp" id="bl" value="${esc(raw.label || '')}"></label>
    <label class="f">${esc(t('jobs'))}<textarea class="inp" id="bj" rows="3">${esc(jobs)}</textarea></label>
    <label class="f">${esc(t('propBench'))}<input class="inp" id="bp" value="${esc(raw.prop || '')}"></label>
    <div class="row" style="justify-content:space-between${d.kind === 'shop' ? ';display:none' : ''}"><span>${esc(t('camBench'))}</span><button class="sw ${raw.cam === false || d.kind === 'shop' ? '' : 'on'}" id="bcm"></button></div>
    ${b && d.kind !== 'shop' ? `<h3>${esc(t('p3d'))}</h3><div class="row" style="justify-content:space-between"><small>${raw.prev ? `${Number(raw.prev.x).toFixed(2)}, ${Number(raw.prev.y).toFixed(2)}, ${Number(raw.prev.z).toFixed(2)}` : esc(t('p3n'))}</small>
      <span class="row"><button class="btn g sm" id="p3m">${ic('pin')}${esc(t('p3m'))}</button>${raw.prev ? `<button class="btn o sm" id="p3x">${ic('trash')}${esc(t('p3x'))}</button>` : ''}</span></div>` : ''}
    ${d.kind === 'shop' ? '' : `<h3>${esc(t('benchRecipes'))}</h3>`}
    ${arr(d.recipes).map((x) => `<div class="row" style="justify-content:space-between"><span>${esc(x.label)}</span><button class="sw ${sel.has(String(x.id)) ? 'on' : ''}" data-br="${x.id}"></button></div>`).join('') || '<div class="empty">—</div>'}
    <div class="row" style="margin-top:auto">${b ? `<button class="btn g sm" id="bs">${esc(t('save'))}</button>` : ''}<button class="btn w sm" id="bh">${ic('pin')}${esc(t('here'))}</button>${b ? `<button class="btn o sm" id="bd">${ic('trash')}${esc(t('del'))}</button>` : ''}</div>`;
  $('#bcm').onclick = (e) => e.target.classList.toggle('on');
  $$('[data-br]', f).forEach((el) => el.onclick = () => el.classList.toggle('on'));
  const payload = (here) => ({ id: b ? b.id : null, tab: d.tab, here, label: $('#bl').value, prop: $('#bp').value.trim(), cam: $('#bcm').classList.contains('on'),
    jobs: $('#bj').value.split('\n').map((l) => l.trim()).filter(Boolean).map((l) => { const [n, g] = l.split(':'); return [n.trim(), Number(g) || 0]; }),
    recipes: $$('[data-br].on', f).map((el) => (d.kind === 'bench' ? Number(el.dataset.br) : el.dataset.br)) });
  if ($('#bs')) $('#bs').onclick = async () => setTab(await call('gardenc:aBenchSave', payload(false)));
  $('#bh').onclick = async () => { const r = await call('gardenc:aBenchSave', payload(true)); if (r && r.tab) { A.bench = null; setTab(r); } };
  if ($('#bd')) $('#bd').onclick = async () => { A.bench = null; setTab(await call('gardenc:aBenchDel', b.id)); };
  if ($('#p3m')) $('#p3m').onclick = () => post('place3d', { id: b.id });
  if ($('#p3x')) $('#p3x').onclick = async () => setTab(await call('gardenc:aBenchPrev', b.id, false));
}
function logPane() {
  const sp = $('#split'); sp.style.gridTemplateColumns = '1fr';
  sp.innerHTML = `<div class="list"><table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead>
    <tbody>${arr(A.d.logs).map((l) => `<tr><td>${esc(dt(l.at))}</td><td>${esc(l.who)}</td><td>${esc(l.action)}</td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table></div>`;
}

/* ============================================================== cartório (tela do jogador) */
const SH = { tab: 'bp', sel: null, qty: 1, cat: null };
const stars = (n) => '★'.repeat(n) + '☆'.repeat(Math.max(0, 3 - n));
const money = (n) => '$' + (Math.round((Number(n) || 0) * 100) / 100).toFixed(2);
const refId = (r) => r.slot != null ? 's' + r.slot : 'f' + r.serial + ':' + r.i;
function shopList() { const d = S.d; if (SH.tab === 'mine') return arr(d.mine); if (SH.tab === 'goods') return arr(d.goods); return SH.cat ? arr(d.list).filter((x) => x.tab === SH.cat) : []; }
const shopId = (x) => SH.tab === 'bp' ? x.key : SH.tab === 'mine' ? refId(x.ref) : x.item;
// categorias do Cartório: primeiro só as categorias; abriu uma, aparecem os blueprints dela
function shopCats() {
  const all = arr(S.d.list); const seen = {}; const cats = [];
  all.forEach((x) => {
    if (!seen[x.tab]) { seen[x.tab] = { id: x.tab, label: x.tabLabel, icon: x.icon, n: 0, buy: 0, ill: false, hours: x.hours }; cats.push(seen[x.tab]); }
    const c = seen[x.tab]; c.n++; if (x.canBuy !== false) c.buy++; if (x.illegal) c.ill = true;
  });
  return cats;
}
function shopRender() {
  const d = S.d; const items = shopList();
  const catView = SH.tab === 'bp' && !SH.cat;
  if (!items.find((x) => shopId(x) === SH.sel)) { SH.sel = catView ? null : (items[0] ? shopId(items[0]) : null); SH.qty = 1; }
  const it = items.find((x) => shopId(x) === SH.sel);
  const sub = { bp: t('sh_bpSub'), mine: t('sh_mineSub'), goods: t('sh_goodsSub') }[SH.tab];
  const empty = SH.tab === 'mine' ? t('sh_noneMine') : SH.tab === 'bp' ? t('sh_noneBp') : '—';
  const card = (x) => {
    if (SH.tab === 'bp') return `<button class="card${x.illegal ? ' ill' : ''} ${shopId(x) === SH.sel ? 'on' : ''} ${x.owned || !x.open || x.soldOut || x.canBuy === false ? 'lock' : ''}" data-sh="${esc(shopId(x))}">
      <i class="ct">${stars(x.minStars || 1)}</i>${x.owned ? `<i class="fn">${esc(t('sh_have'))}</i>` : !x.open ? (x.hours ? `<i class="fn bad">${esc(x.hours)}</i>` : '') : x.soldOut ? `<i class="fn bad">${esc(t('sh_soldout'))}</i>` : x.canBuy === false ? `<i class="fn">${esc(t('sh_trade'))}</i>` : ''}
      ${x.image ? `<img src="${esc(x.image)}" onerror="this.style.visibility='hidden'">` : ''}<span>${esc(x.label)}</span><small class="pr">${money(x.price)}</small></button>`;
    if (SH.tab === 'mine') return `<button class="card ${shopId(x) === SH.sel ? 'on' : ''}" data-sh="${esc(shopId(x))}">
      <i class="ct">${esc(x.copy ? t('sh_copyTag') : t('sh_orig'))}</i><i class="fn ${x.days <= 2 ? 'bad' : ''}">${esc(t('sh_days', x.days))}</i>
      ${x.image ? `<img src="${esc(x.image)}" onerror="this.style.visibility='hidden'">` : ''}<span>${esc(x.label)}</span><small class="pr">${esc(x.tabLabel)}</small></button>`;
    return `<button class="card ${shopId(x) === SH.sel ? 'on' : ''}" data-sh="${esc(shopId(x))}"><img src="${esc(x.image)}" onerror="this.style.visibility='hidden'"><span>${esc(x.label)}</span><small class="pr">${money(x.price)}</small></button>`;
  };
  let right = `<div class="br"><small class="k">${esc(t('sh_title'))}</small><p class="d">${esc(catView ? t('sh_pickCat') : t('pick'))}</p></div>`;
  if (it && SH.tab === 'bp') {
    const why = it.owned ? t('sh_have') : !it.open ? t('sh_closed', it.hours || '') : it.soldOut ? t('sh_soldout') : it.canBuy === false ? t('sh_only', it.jobs || '') : (d.cash || 0) < it.price ? t('sh_cantAfford') : null;
    right = `<div class="br"><small class="k">${esc(it.tabLabel)}</small><h2>${esc(it.label)}</h2>
      <div class="row"><span class="chip">${esc(t('sh_need'))} ${stars(it.minStars || 1)}</span>${it.hours ? `<span class="chip">${ic('clock')}${esc(it.hours)}</span>` : ''}${it.ed ? `<span class="chip">${esc(t('edShort'))} ${esc(it.ed)}</span>` : ''}</div>
      ${it.jobs ? `<p class="d">${esc(t('sh_only', it.jobs))}</p>` : ''}
      <p class="d">${esc(t('sh_renewHint', d.days || 7))}</p>
      <div class="tot"><span>${esc(t('sh_total'))}</span><b>${money(it.price)}</b></div>
      <button class="go" data-do="buy" ${why ? 'disabled' : ''}>${ic('stamp')} ${esc(why || t('sh_buy'))}</button></div>`;
  } else if (it && SH.tab === 'mine') {
    right = `<div class="br"><small class="k">${esc(it.tabLabel)}</small><h2>${esc(it.label)}</h2>
      <div class="row"><span class="chip">${esc(it.copy ? t('sh_copyTag') : t('sh_orig'))}</span><span class="chip ${it.days <= 2 ? 'bad' : ''}">${ic('clock')}${esc(it.life || '')}</span></div>
      ${it.renew != null ? `<p class="d">${esc(t('sh_renewHint', d.days || 7))}</p>` : ''}
      ${it.copyPrice != null ? `<p class="d">${esc(t('sh_copyHint', d.paper || 0))}</p>` : (!it.copy ? `<p class="d">${esc(t('sh_copyNo'))}</p>` : '')}
      <div class="acts2">
        <button class="go" data-do="renew" ${it.renew == null || (d.cash || 0) < it.renew ? 'disabled' : ''}>${ic('refresh')} ${esc(t('sh_renew'))}${it.renew != null ? ' ' + money(it.renew) : ''}</button>
        <button class="go g" data-do="copy" ${it.copyPrice == null || (d.cash || 0) < it.copyPrice || (d.copyPaper && !(d.paper > 0)) ? 'disabled' : ''}>${ic('copy')} ${esc(t('sh_copy'))}${it.copyPrice != null ? ' ' + money(it.copyPrice) : ''}</button>
      </div></div>`;
  } else if (it) {
    right = `<div class="br"><small class="k">${esc(t('sh_goods'))}</small><h2>${esc(it.label)}</h2>
      <div class="ri"><img src="${esc(it.image)}" onerror="this.style.visibility='hidden'"><div><b>${money(it.price)}</b><small>${esc(t('qty'))}</small></div></div>
      <div class="qty"><button data-q="-1">−</button><div>${SH.qty}</div><button data-q="1">+</button></div>
      <div class="tot"><span>${esc(t('sh_total'))}</span><b>${money(it.price * SH.qty)}</b></div>
      <button class="go" data-do="good" ${(d.cash || 0) < it.price * SH.qty ? 'disabled' : ''}>${ic('coin')} ${esc(t('sh_buy'))}</button></div>`;
  }
  root().innerHTML = `<div class="bench">
    <div class="bl">
      <div class="big"><h1>${esc(t('sh_title'))}</h1><em>${esc(t('sh_em'))}</em></div>
      <div class="cat"><b>${esc(d.label)}</b><p>${esc(sub)}</p></div>
      <div class="tabs">
        <button data-st="bp" class="${SH.tab === 'bp' ? 'on' : ''}">${ic('stamp')} ${esc(t('sh_bp'))} <small>${arr(d.list).length}</small></button>
        <button data-st="mine" class="${SH.tab === 'mine' ? 'on' : ''}">${ic('book')} ${esc(t('sh_mine'))} <small>${arr(d.mine).length}</small></button>
        <button data-st="goods" class="${SH.tab === 'goods' ? 'on' : ''}">${ic('folder')} ${esc(t('sh_goods'))}</button>
      </div>
      <div class="limit"><span>${esc(t('sh_cash'))} <b>${money(d.cash)}</b></span><span>${esc(t('sh_hour'))} <b>${String(d.hour ?? '--').padStart(2, '0')}h</b></span></div>
      ${SH.tab === 'bp' && SH.cat ? (() => { const c = shopCats().find((x) => x.id === SH.cat) || { label: SH.cat, n: 0 }; return `<div class="cathead"><button class="cback" data-cat="">${ic('back')}</button><span class="cico">${ic(c.icon || 'box')}</span><div><b>${esc(c.label)}</b><small>${esc(t('sh_nBp', c.n))}</small></div></div>`; })() : ''}
      <div class="bwrap"><div class="grid">${catView
        ? (shopCats().length ? shopCats().map((c) => `<button class="ccard${c.ill ? ' ill' : ''}" data-cat="${esc(c.id)}"><span class="cico">${ic(c.icon || 'box')}</span><b>${esc(c.label)}</b><small>${esc(t('sh_nBp', c.n))}</small>${c.buy === 0 && !c.ill ? `<i class="ctag">${esc(t('sh_trade'))}</i>` : ''}</button>`).join('') : `<div class="cards-empty">${esc(empty)}</div>`)
        : (items.length ? items.map(card).join('') : `<div class="cards-empty">${esc(empty)}</div>`)}</div></div>
      <div class="foot"><button id="bx">ESC · ${esc(t('close'))}</button>${langBtn()}</div>
    </div>
    <div></div>
    ${right}
  </div>`;
  $$('[data-st]').forEach((b) => b.onclick = () => { SH.tab = b.dataset.st; SH.sel = null; SH.qty = 1; if (SH.tab === 'bp') SH.cat = null; shopRender(); });
  $$('[data-sh]').forEach((b) => b.onclick = () => { SH.sel = b.dataset.sh; SH.qty = 1; shopRender(); });
  $$('[data-cat]').forEach((b) => b.onclick = () => { SH.cat = b.dataset.cat || null; SH.sel = null; shopRender(); });
  $$('[data-q]').forEach((b) => b.onclick = () => { SH.qty = Math.max(1, Math.min(20, SH.qty + Number(b.dataset.q))); shopRender(); });
  $('#bx').onclick = close; bindLang(shopRender);
  const act = async (name, body) => { const r = await post(name, body); if (r && r.shop) S.d = r; shopRender(); };
  $$('[data-do]').forEach((b) => b.onclick = () => {
    b.disabled = true;
    if (b.dataset.do === 'buy') act('shopBuy', { key: it.key });
    else if (b.dataset.do === 'renew') act('shopRenew', { ref: it.ref });
    else if (b.dataset.do === 'copy') act('shopCopy', { ref: it.ref });
    else if (b.dataset.do === 'good') act('shopGood', { item: it.item, qty: SH.qty });
  });
}

/* ============================================================== mensagens */
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.lang) S.lang = m.lang;
  if (m.action === 'close') { document.body.classList.add('hid'); root().innerHTML = ''; S.view = null; return; }
  if (m.action === 'bench') { S.view = 'bench'; S.d = m.data; B.cat = 'all'; B.sel = null; B.qty = 1; B.prop = undefined; document.body.classList.remove('hid'); benchRender(); }
  else if (m.action === 'shop') { S.view = 'shop'; if (!S.d || !S.d.shop) SH.cat = null; S.d = m.data; SH.sel = null; SH.qty = 1; document.body.classList.remove('hid'); shopRender(); }
  else if (m.action === 'folder') { S.view = 'folder'; S.d = m.data; document.body.classList.remove('hid'); folderRender(); }
  else if (m.action === 'central') { S.view = 'central'; S.d = m.data; A.d = null; A.tab = null;
    if (m.go && m.go.m3d) { A.tab = '_m3d'; A.d = { tab: '_m3d', kind: 'models' }; M3.sel = m.go.item || null; document.body.classList.remove('hid'); m3Load().then(centralRender); return; }
    if (m.go && m.go.tab) { A.d = m.go.tab; A.tab = m.go.tab.tab; A.sub = m.go.sub || 'benches'; A.bench = m.go.bench != null ? String(m.go.bench) : null; A.rec = m.go.rec != null ? m.go.rec : null; A.editing = false; }
    document.body.classList.remove('hid'); centralRender(); }
});
