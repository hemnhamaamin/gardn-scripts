'use strict';
/* Garden Gazette · banca, jornal (leitura), redação e central */
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Gazeta';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => null);
const call = (name, ...args) => post('cb', { name, args });
const IC = {
  x: '<path d="M18 6 6 18M6 6l12 12"/>', news: '<path d="M4 5h13v14H6a2 2 0 0 1-2-2z"/><path d="M17 9h3v8a2 2 0 0 1-2 2"/><path d="M7 8h7M7 11h7M7 14h4"/>',
  pen: '<path d="M4 20l4-1 11-11-3-3L5 16z"/><path d="M14 6l3 3"/>', list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>', ad: '<path d="M4 4h16v12H8l-4 4z"/><path d="M8 8h8M8 11h5"/>',
  print: '<path d="M7 9V3h10v6"/><rect x="3" y="9" width="18" height="8" rx="2"/><path d="M7 14h10v7H7z"/>', coin: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7v10"/>', star: '<path d="m12 3 2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.5 2.9 1-6.1L3.2 9.5l6.1-.9z"/>',
  check: '<path d="M5 12l5 5 9-10"/>', trash: '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/>', save: '<path d="M5 4h11l3 3v13H5z"/><path d="M8 4v5h7M8 20v-6h8v6"/>', plus: '<path d="M12 5v14M5 12h14"/>',
  eye: '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>', pin: '<path d="M12 21s7-6.5 7-12a7 7 0 0 0-14 0c0 5.5 7 12 7 12z"/><circle cx="12" cy="9" r="2.5"/>',
  tp: '<path d="M5 12h14M13 6l6 6-6 6"/>', l: '<path d="M15 6l-6 6 6 6"/>', r: '<path d="M9 6l6 6-6 6"/>', bolt: '<path d="M13 2 4 14h7l-1 8 9-12h-7z"/>', gear: '<circle cx="12" cy="12" r="3"/><path d="M19 12a7 7 0 0 0-.1-1.2l2-1.6-2-3.4-2.4 1a7 7 0 0 0-2-1.2L14 3h-4l-.5 2.6a7 7 0 0 0-2 1.2l-2.4-1-2 3.4 2 1.6a7 7 0 0 0 0 2.4l-2 1.6 2 3.4 2.4-1a7 7 0 0 0 2 1.2L10 21h4l.5-2.6a7 7 0 0 0 2-1.2l2.4 1 2-3.4-2-1.6c.1-.4.1-.8.1-1.2z"/>',
  archive: '<rect x="3" y="4" width="18" height="4" rx="1"/><path d="M5 8v12h14V8M10 12h4"/>', bag: '<path d="M6 8h12l-1 13H7z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.news}</svg>`;
const L = {
  pt: { standT: 'Banca de jornal', standSub: 'Jornal do dia, classificados e edições antigas', today: 'Edição de hoje', no: 'nº', copies: '%d exemplares', soldout: 'Esgotado', buy: 'Comprar por %s', none: 'Ainda não saiu nenhuma edição.',
    cash: 'Seu dinheiro: %s', adT: 'Publicar um classificado', adTip: 'Seu anúncio sai na próxima edição, depois que a redação aprovar. Custa %s.', adPh: 'Ex.: Vendo cavalo manso, bom de carroça. Procurar Mabel no armazém.', send: 'Enviar anúncio',
    backT: 'Edições antigas', tBuy: 'Jornal', tAd: 'Classificado', tBack: 'Arquivo', page: 'Página %d de %d', prev: 'Anterior', next: 'Próxima', front: 'Primeira página', classi: 'Classificados', by: 'Por %s', edition: 'Edição nº %d',
    price: 'Preço %s', noArt: 'Esta edição saiu sem matérias.',
    nTitle: 'Redação', nSub: 'Matérias, edição, classificados, gráfica e caixa', tArt: 'Matérias', tEd: 'Montar edição', tAds: 'Classificados', tPrint: 'Gráfica e caixa', tArch: 'Arquivo',
    newArt: 'Nova matéria', titleL: 'Título', subL: 'Linha fina (subtítulo)', catL: 'Editoria', bodyL: 'Texto', imgL: 'Foto (link https, opcional)', save: 'Salvar', del: 'Apagar', sure: 'Clique de novo',
    draft: 'Rascunho', published: 'Publicada', preview: 'Prévia', words: '%d palavras',
    edTip: 'Clique na estrela para escolher a manchete e marque as outras matérias (até %d). Os classificados aprovados entram sozinhos.', edTitle: 'Título da edição (vazio = título da manchete)', headL: 'Manchete',
    breaking: 'EXTRA! Avisar a cidade toda', publish: 'Publicar edição', pick: 'Escolha a manchete.', noDraft: 'Nenhuma matéria pronta. Escreva na aba Matérias.', onlyEditor: 'Só o editor publica.', willHave: '%d matérias · %d classificados',
    pending: 'Pendente', approved: 'Aprovado', approve: 'Aprovar', reject: 'Recusar', undo: 'Desfazer', noAds: 'Nenhum classificado esperando.', paid: 'pagou %s',
    fund: 'Caixa do jornal', printL: 'Imprimir exemplares', qty: 'Quantidade', cost: 'Custo: %s', printBtn: 'Imprimir', withdraw: 'Sacar do caixa', value: 'Valor', printTip: 'Cada exemplar custa %s do caixa. As vendas nas bancas voltam para o caixa.',
    edL: 'Edição', stock: 'Em estoque', printed: 'Impressos', sold: 'Vendidos', editorL: 'Editor', date: 'Data', read: 'Ler',
    cTitle: 'Gazette · Central', cSub: 'Jornal, bancas, edições e registro', tPaper: 'Jornal', tStands: 'Bancas', tEds: 'Edições', tLog: 'Registro',
    nameL: 'Nome do jornal', mottoL: 'Lema', priceL: 'Preço do jornal', adPriceL: 'Preço do classificado', printCostL: 'Custo por exemplar', fundL: 'Caixa',
    newStand: 'Nova banca', labelL: 'Nome', modelL: 'Jornaleiro', blipL: 'Mostrar no mapa', here: 'Usar minha posição', standTip: 'Banca: ALT no jornaleiro para comprar o jornal, publicar classificado ou ver edições antigas.',
    soldN: '%d vendidos', setCopies: 'Definir', when: 'Quando', who: 'Quem', action: 'Ação', info: 'Detalhe', saved: 'Salvo.' },
  en: { standT: 'Newsstand', standSub: 'Today\'s paper, classifieds and back issues', today: 'Today\'s edition', no: 'no.', copies: '%d copies', soldout: 'Sold out', buy: 'Buy for %s', none: 'No edition has been published yet.',
    cash: 'Your cash: %s', adT: 'Post a classified', adTip: 'Your ad runs in the next edition once the newsroom approves it. It costs %s.', adPh: 'E.g.: Selling a calm horse, good with wagons. Ask for Mabel at the general store.', send: 'Send ad',
    backT: 'Back issues', tBuy: 'Paper', tAd: 'Classified', tBack: 'Archive', page: 'Page %d of %d', prev: 'Previous', next: 'Next', front: 'Front page', classi: 'Classifieds', by: 'By %s', edition: 'Edition no. %d',
    price: 'Price %s', noArt: 'This edition ran without articles.',
    nTitle: 'Newsroom', nSub: 'Articles, edition, classifieds, press and fund', tArt: 'Articles', tEd: 'Build edition', tAds: 'Classifieds', tPrint: 'Press & fund', tArch: 'Archive',
    newArt: 'New article', titleL: 'Headline', subL: 'Standfirst (subtitle)', catL: 'Section', bodyL: 'Text', imgL: 'Photo (https link, optional)', save: 'Save', del: 'Delete', sure: 'Click again',
    draft: 'Draft', published: 'Published', preview: 'Preview', words: '%d words',
    edTip: 'Click the star to pick the headline and tick the other articles (up to %d). Approved classifieds are added automatically.', edTitle: 'Edition title (empty = headline title)', headL: 'Headline',
    breaking: 'EXTRA! Alert the whole town', publish: 'Publish edition', pick: 'Pick the headline.', noDraft: 'No articles ready. Write one in the Articles tab.', onlyEditor: 'Only the editor publishes.', willHave: '%d articles · %d classifieds',
    pending: 'Pending', approved: 'Approved', approve: 'Approve', reject: 'Reject', undo: 'Undo', noAds: 'No classifieds waiting.', paid: 'paid %s',
    fund: 'Newspaper fund', printL: 'Print copies', qty: 'Quantity', cost: 'Cost: %s', printBtn: 'Print', withdraw: 'Withdraw from fund', value: 'Amount', printTip: 'Each copy costs %s from the fund. Stand sales go back to the fund.',
    edL: 'Edition', stock: 'In stock', printed: 'Printed', sold: 'Sold', editorL: 'Editor', date: 'Date', read: 'Read',
    cTitle: 'Gazette · Central', cSub: 'Paper, stands, editions and log', tPaper: 'Paper', tStands: 'Stands', tEds: 'Editions', tLog: 'Log',
    nameL: 'Newspaper name', mottoL: 'Motto', priceL: 'Paper price', adPriceL: 'Classified price', printCostL: 'Cost per copy', fundL: 'Fund',
    newStand: 'New stand', labelL: 'Name', modelL: 'Newsboy', blipL: 'Show on map', here: 'Use my position', standTip: 'Stand: ALT on the newsboy to buy the paper, post a classified or browse back issues.',
    soldN: '%d sold', setCopies: 'Set', when: 'When', who: 'Who', action: 'Action', info: 'Detail', saved: 'Saved.' },
};
const S = { lang: 'pt', kind: null, d: null, tab: 'buy', ntab: 'a', ctab: 'p', art: null, ed: { head: null, list: [], title: '', breaking: false }, page: 0, st: null, adText: '' };
const t = (k, ...a) => { let s = (L[S.lang] && L[S.lang][k]) ?? L.pt[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };
const dtt = (ts) => ts ? new Date(ts * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR', { day: '2-digit', month: '2-digit', year: 'numeric', hour: '2-digit', minute: '2-digit' }) : '—';
const day = (ts) => ts ? new Date(ts * 1000).toLocaleDateString(S.lang === 'en' ? 'en-US' : 'pt-BR', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' }) : '';
const mm = (v) => `${(S.d && S.d.money) || '$'}${Number(v || 0).toFixed(2)}`;
const catName = (cats, id) => { const c = (cats || []).find((x) => x.id === id); return c ? (S.lang === 'en' ? c.en : c.pt) : (id || ''); };
const words = (s) => String(s || '').trim().split(/\s+/).filter(Boolean).length;
function toast(m) { const el = document.createElement('div'); el.className = 'toast'; el.textContent = m; $('#toasts').appendChild(el); setTimeout(() => el.remove(), 3000); }
function twoClick(b, f) { b.addEventListener('click', (e) => { e.stopPropagation(); if (b.dataset.armed) return f(); b.dataset.armed = 1; const o = b.innerHTML; b.innerHTML = esc(t('sure')); setTimeout(() => { if (b.isConnected) { b.innerHTML = o; delete b.dataset.armed; } }, 2500); }); }
const head = (icon, title, sub) => `<div class="head"><div class="sticker">${ic(icon)}</div><div class="tt"><h1>${esc(title)}</h1>${sub ? `<p>${esc(sub)}</p>` : ''}</div>
  <button class="hb" id="lg">${S.lang === 'pt' ? 'EN' : 'PT'}</button><button class="hb" id="cl">${ic('x')}</button></div>`;
function bindHead() { const c = $('#cl'); if (c) c.onclick = () => post('close'); const l = $('#lg'); if (l) l.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); }; }
const photo = (u) => u ? `<div class="photo"><img src="${esc(u)}" onerror="this.parentNode.remove()"></div>` : '';

/* ------------------------------------------------------------------ o jornal */
function paperPages(p) {
  const pages = [];
  const arts = p.articles || [];
  pages.push({ kind: 'front', arts: arts.slice(0, 3) });
  for (let i = 3; i < arts.length; i += 3) pages.push({ kind: 'in', arts: arts.slice(i, i + 3) });
  if ((p.ads || []).length) pages.push({ kind: 'ads' });
  return pages;
}
const artBlock = (a, cats) => `<div class="art"><span class="kicker">${esc(catName(cats, a.cat))}</span><h4>${esc(a.title)}</h4>${a.sub ? `<h3>${esc(a.sub)}</h3>` : ''}${photo(a.img)}
  <div class="by">${esc(t('by', a.author || '—'))}</div><div class="txt">${esc(a.body)}</div></div>`;
function paperView(flip) {
  const p = S.d; const pages = paperPages(p); S.page = Math.max(0, Math.min(S.page, pages.length - 1)); const pg = pages[S.page];
  let body = '';
  if (pg.kind === 'front') {
    const h = p.head;
    body = h ? `<div class="headline ${h.img ? '' : 'noimg'}"><div><span class="kicker">${esc(catName(p.cats, h.cat))}</span><h2>${esc(h.title)}</h2>${h.sub ? `<h3>${esc(h.sub)}</h3>` : ''}
        <div class="by">${esc(t('by', h.author || '—'))}</div><div class="txt drop ${h.img ? '' : 'twocol'}">${esc(h.body)}</div></div>${photo(h.img)}</div>` : `<div class="empty news">${esc(t('noArt'))}</div>`;
    if (pg.arts.length) body += `<div class="grid">${pg.arts.map((a) => artBlock(a, p.cats)).join('')}</div>`;
  } else if (pg.kind === 'in') {
    body = `<div class="grid">${pg.arts.map((a) => artBlock(a, p.cats)).join('')}</div>`;
  } else {
    body = `<div class="classi"><h4>${esc(t('classi'))}</h4><div class="list">${(p.ads || []).map((a) => `<div class="c">${esc(a.text)}<small>${esc(a.who)}</small></div>`).join('')}</div></div>`;
  }
  $('#root').innerHTML = `<div class="paper-wrap"><div class="paper-box"><button class="pclose" id="cl">${ic('x')}</button><div class="paper ${flip ? 'flip' : ''}">
    <div class="mast"><div class="top"><span>${esc(t('edition', p.number))}</span><span>${esc(day(p.at))}</span><span>${esc(t('price', mm(p.price)))}</span></div>
      <h1>${esc(p.name)}</h1>${p.motto ? `<div class="motto">${esc(p.motto)}</div>` : ''}<div class="rule"></div></div>
    <div class="pg">${body}</div>
    <div class="pnav"><button id="pp" ${S.page === 0 ? 'disabled' : ''}>${ic('l')}${esc(t('prev'))}</button><span>${esc(pg.kind === 'front' ? t('front') : t('page', S.page + 1, pages.length))}</span>
      <div class="dots">${pages.map((_, i) => `<i class="${i === S.page ? 'on' : ''}"></i>`).join('')}</div><button id="pn" ${S.page >= pages.length - 1 ? 'disabled' : ''}>${esc(t('next'))}${ic('r')}</button></div></div></div></div>`;
  $('#cl').onclick = () => { if (S.back) { const b = S.back; S.back = null; S.kind = b.kind; S.d = b.d; render(); } else post('close'); };
  $('#pp').onclick = () => { S.page--; paperView(true); };
  $('#pn').onclick = () => { S.page++; paperView(true); };
}
function openPaper(p) { S.back = { kind: S.kind, d: S.d }; S.kind = 'paper'; S.d = p; S.page = 0; render(); }

/* ------------------------------------------------------------------ banca */
function standView() {
  const d = S.d; let body = '';
  if (S.tab === 'buy') {
    const e = d.latest;
    body = e ? `<div class="bnr"><div class="mini"><div class="mh">${esc(d.name)}</div><div class="hl">${esc(e.title)}</div><i></i><i class="s"></i><i></i><i></i><i class="s"></i><i></i></div>
      <div><small class="kicker">${esc(t('today'))}</small><h2>${esc(d.name)}</h2><p>${esc(d.motto || '')}</p>
        <div class="meta"><span>${esc(t('no'))} ${e.number}</span><span>${esc(day(e.at))}</span><span>${esc(e.copies > 0 ? t('copies', e.copies) : t('soldout'))}</span></div>
        <div class="buy"><button class="btn w big" data-buy="${e.number}" ${e.copies > 0 ? '' : 'disabled'}>${ic('bag')}${esc(t('buy', mm(d.price)))}</button></div></div></div>
      <p class="note">${esc(t('cash', mm(d.cash)))}</p>` : `<div class="empty">${esc(t('none'))}</div>`;
  } else if (S.tab === 'ad') {
    body = `<div class="card adform"><h3>${ic('ad')}${esc(t('adT'))}</h3><p class="note">${esc(t('adTip', mm(d.adPrice)))}</p>
      <textarea class="inp" id="adx" maxlength="220" placeholder="${esc(t('adPh'))}">${esc(S.adText)}</textarea><div class="cnt" id="adn">${S.adText.length}/220</div>
      <button class="btn w" id="adgo">${ic('ad')}${esc(t('send'))} · ${esc(mm(d.adPrice))}</button></div>`;
  } else {
    body = d.back.length ? `<div class="back">${d.back.map((b) => `<div class="bk"><b>${esc(t('no'))} ${b.number}</b><span>${esc(b.title)}</span><small>${esc(dtt(b.at))} · ${esc(b.copies > 0 ? t('copies', b.copies) : t('soldout'))}</small>
      <button class="btn w sm" data-buy="${b.number}" ${b.copies > 0 ? '' : 'disabled'}>${ic('bag')}${esc(mm(d.price))}</button></div>`).join('')}</div>` : `<div class="empty">${esc(t('none'))}</div>`;
  }
  $('#root').innerHTML = `<div class="panel stand">${head('news', d.stand || t('standT'), t('standSub'))}
    <div class="tabs">${[['buy', 'news', t('tBuy')], ['ad', 'ad', t('tAd')], ['back', 'archive', t('tBack')]].map(([id, i, l]) => `<button class="tab ${S.tab === id ? 'on' : ''}" data-tab="${id}">${ic(i)}${esc(l)}</button>`).join('')}</div>
    <div class="body">${body}</div></div>`;
  bindHead();
  $$('[data-tab]').forEach((b) => { b.onclick = () => { S.tab = b.dataset.tab; render(); }; });
  $$('[data-buy]').forEach((b) => { b.onclick = async () => { b.disabled = true; const r = await call('gz:buy', Number(b.dataset.buy)); if (r) post('close'); else b.disabled = false; }; });
  const ax = $('#adx'); if (ax) { ax.oninput = () => { S.adText = ax.value; $('#adn').textContent = `${ax.value.length}/220`; }; setTimeout(() => ax.focus(), 50); }
  const ag = $('#adgo'); if (ag) ag.onclick = async () => { ag.disabled = true; const r = await call('gz:ad', S.adText); if (r) { S.adText = ''; post('close'); } else ag.disabled = false; };
}

/* ------------------------------------------------------------------ redação */
function newsroomView() {
  const d = S.d; let body = '';
  const drafts = d.articles.filter((a) => a.status !== 'published');
  if (S.ntab === 'a') {
    const a = S.art || { title: '', sub: '', cat: d.cats[0].id, body: '', img: '' };
    const lock = a.status === 'published';
    body = `<div class="cols2"><div class="col"><div class="card formc"><h3>${ic('pen')}${esc(a.id ? `#${a.id}` : t('newArt'))}</h3>
      <label class="f">${esc(t('titleL'))}<input class="inp" id="aT" maxlength="120" value="${esc(a.title)}" ${lock ? 'disabled' : ''}></label>
      <label class="f">${esc(t('subL'))}<input class="inp" id="aS" maxlength="200" value="${esc(a.sub)}" ${lock ? 'disabled' : ''}></label>
      <div class="g2"><label class="f">${esc(t('catL'))}<select class="inp" id="aC" ${lock ? 'disabled' : ''}>${d.cats.map((c) => `<option value="${c.id}" ${c.id === a.cat ? 'selected' : ''}>${esc(S.lang === 'en' ? c.en : c.pt)}</option>`).join('')}</select></label>
        <label class="f">${esc(t('imgL'))}<input class="inp" id="aI" maxlength="300" value="${esc(a.img)}" ${lock ? 'disabled' : ''}></label></div>
      <label class="f"><span>${esc(t('bodyL'))} · <i id="aW">${esc(t('words', words(a.body)))}</i></span><textarea class="inp" id="aB" rows="12" maxlength="6000" ${lock ? 'disabled' : ''}>${esc(a.body)}</textarea></label>
      <div class="row">${lock ? '' : `<button class="btn w" id="aSave">${ic('save')}${esc(t('save'))}</button>`}<button class="btn g" id="aPrev">${ic('eye')}${esc(t('preview'))}</button>
        ${a.id ? `<button class="btn o" id="aNew">${ic('plus')}${esc(t('newArt'))}</button>` : ''}${a.id && !lock ? `<button class="btn g" id="aDel">${ic('trash')}${esc(t('del'))}</button>` : ''}</div></div>
      <div id="prv"></div></div>
      <div class="col">${d.articles.map((x) => `<div class="li ${S.art && S.art.id === x.id ? 'on' : ''}" data-a="${x.id}"><span class="av">${ic(x.status === 'published' ? 'news' : 'pen')}</span>
        <div class="nm"><b>${esc(x.title)}</b><small>${esc(catName(d.cats, x.cat))} · ${esc(x.author)} · ${esc(dtt(x.at))}</small></div>
        <span class="tag ${x.status === 'published' ? 'w' : 'o'}">${esc(x.status === 'published' ? `${t('published')} ${t('no')} ${x.edition}` : t('draft'))}</span></div>`).join('')}</div></div>`;
  } else if (S.ntab === 'e') {
    const ads = d.ads.filter((a) => a.status === 'approved').length;
    body = `<p class="note">${esc(t('edTip', d.maxArticles))}</p>${drafts.length ? `<div class="cols3"><div class="col">${drafts.map((x) => {
      const isHead = S.ed.head === x.id; const sel = S.ed.list.includes(x.id);
      return `<div class="li ${isHead ? 'head' : ''} ${sel ? 'sel' : ''}" data-pick="${x.id}"><span class="star" data-head="${x.id}">${ic('star')}</span><span class="ck">${ic('check')}</span>
        <div class="nm"><b>${esc(x.title)}</b><small>${esc(catName(d.cats, x.cat))} · ${esc(x.author)} · ${esc(t('words', words(x.body)))}</small></div>${isHead ? `<span class="tag w">${esc(t('headL'))}</span>` : ''}</div>`;
    }).join('')}</div>
      <div class="col"><div class="card formc"><h3>${ic('news')}${esc(t('publish'))}</h3><label class="f">${esc(t('edTitle'))}<input class="inp" id="eT" maxlength="120" value="${esc(S.ed.title)}"></label>
        <label class="toggle ${S.ed.breaking ? 'on' : ''}" id="eX"><span></span>${esc(t('breaking'))}</label>
        <p class="note">${esc(t('willHave', S.ed.list.length + (S.ed.head ? 1 : 0), ads))}</p>
        ${d.editor ? `<button class="btn w big" id="ePub" ${S.ed.head ? '' : 'disabled'}>${ic('news')}${esc(t('publish'))}</button>` : `<p class="note">${esc(t('onlyEditor'))}</p>`}</div></div></div>` : `<div class="empty">${esc(t('noDraft'))}</div>`}`;
  } else if (S.ntab === 'c') {
    body = d.ads.length ? d.ads.map((a) => `<div class="ad ${a.status}"><div>${esc(a.text)}</div><small>${esc(a.who)} · ${esc(dtt(a.at))} · ${esc(t('paid', mm(a.paid)))} · ${esc(t(a.status))}</small>
      ${d.editor ? `<div class="row">${a.status === 'pending' ? `<button class="btn w sm" data-ad="${a.id}" data-st="approved">${ic('check')}${esc(t('approve'))}</button><button class="btn g sm" data-ad="${a.id}" data-st="rejected">${ic('x')}${esc(t('reject'))}</button>`
        : `<button class="btn g sm" data-ad="${a.id}" data-st="pending">${esc(t('undo'))}</button>`}</div>` : ''}</div>`).join('') : `<div class="empty">${esc(t('noAds'))}</div>`;
  } else if (S.ntab === 'p') {
    const last = d.editions[0];
    body = `<div class="kpis"><div class="kpi w"><small>${esc(t('fund'))}</small><b>${esc(mm(d.fund))}</b></div><div class="kpi"><small>${esc(t('edL'))}</small><b>${last ? `${t('no')} ${last.number}` : '—'}</b></div>
      <div class="kpi"><small>${esc(t('stock'))}</small><b>${last ? last.copies : 0}</b></div><div class="kpi"><small>${esc(t('sold'))}</small><b>${last ? last.sold : 0}</b></div></div>
      <div class="cols3"><div class="card formc"><h3>${ic('print')}${esc(t('printL'))}</h3><p class="note">${esc(t('printTip', mm(d.printCost)))}</p>
        <div class="g2"><label class="f">${esc(t('edL'))}<select class="inp" id="pE">${d.editions.map((e) => `<option value="${e.number}">${esc(t('no'))} ${e.number} · ${esc(e.title)}</option>`).join('')}</select></label>
        <label class="f">${esc(t('qty'))}<input class="inp" id="pQ" type="number" min="1" max="${d.maxPrint}" value="20"></label></div>
        <p class="note" id="pC">${esc(t('cost', mm(20 * d.printCost)))}</p>${d.editor ? `<button class="btn w" id="pGo" ${d.editions.length ? '' : 'disabled'}>${ic('print')}${esc(t('printBtn'))}</button>` : `<p class="note">${esc(t('onlyEditor'))}</p>`}</div>
      <div class="card formc"><h3>${ic('coin')}${esc(t('withdraw'))}</h3><label class="f">${esc(t('value'))}<input class="inp" id="wV" type="number" min="0" step="0.01" value="0"></label>
        ${d.editor ? `<button class="btn g" id="wGo">${ic('coin')}${esc(t('withdraw'))}</button>` : `<p class="note">${esc(t('onlyEditor'))}</p>`}</div></div>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('edL'))}</th><th>${esc(t('titleL'))}</th><th>${esc(t('editorL'))}</th><th>${esc(t('date'))}</th><th>${esc(t('printed'))}</th><th>${esc(t('sold'))}</th><th>${esc(t('stock'))}</th><th></th></tr></thead><tbody>
      ${d.editions.map((e) => `<tr><td><b>${e.number}</b></td><td>${esc(e.title)}</td><td>${esc(e.editor)}</td><td>${esc(dtt(e.at))}</td><td>${e.printed}</td><td>${e.sold}</td><td>${e.copies}</td><td><button class="btn g sm" data-read="${e.number}">${ic('eye')}${esc(t('read'))}</button></td></tr>`).join('')}</tbody></table>`;
  }
  const pend = d.ads.filter((a) => a.status === 'pending').length;
  $('#root').innerHTML = `<div class="panel admin">${head('pen', `${d.name} · ${t('nTitle')}`, t('nSub'))}
    <div class="tabs">${[['a', 'pen', t('tArt'), drafts.length], ['e', 'news', t('tEd')], ['c', 'ad', t('tAds'), pend], ['p', 'print', t('tPrint')], ['h', 'archive', t('tArch'), d.editions.length]]
      .map(([id, i, l, n]) => `<button class="tab ${S.ntab === id ? 'on' : ''}" data-nt="${id}">${ic(i)}${esc(l)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div><div class="body">${body}</div></div>`;
  bindHead();
  const upd = (r) => { if (r) { S.d = r; render(); } };
  $$('[data-nt]').forEach((b) => { b.onclick = () => { S.ntab = b.dataset.nt; render(); }; });
  const acol = () => Object.assign({}, S.art || {}, { title: $('#aT').value, sub: $('#aS').value, cat: $('#aC').value, img: $('#aI').value.trim(), body: $('#aB').value });
  const aB = $('#aB'); if (aB) aB.oninput = () => { $('#aW').textContent = t('words', words(aB.value)); };
  const aSave = $('#aSave'); if (aSave) aSave.onclick = async () => { const x = acol(); if (!x.title.trim()) return; const r = await call('gz:article', x); if (r) { S.art = null; upd(r); } };
  const aPrev = $('#aPrev'); if (aPrev) aPrev.onclick = () => { const x = acol(); $('#prv').innerHTML = `<div class="prev"><span class="kicker">${esc(catName(d.cats, x.cat))}</span><h4>${esc(x.title)}</h4>${x.sub ? `<h3>${esc(x.sub)}</h3>` : ''}${photo(x.img)}<div class="txt">${esc(x.body)}</div></div>`; };
  const aNew = $('#aNew'); if (aNew) aNew.onclick = () => { S.art = null; render(); };
  const aDel = $('#aDel'); if (aDel) twoClick(aDel, async () => { const r = await call('gz:articleDel', S.art.id); S.art = null; upd(r); });
  $$('[data-a]').forEach((el) => { el.onclick = () => { S.art = Object.assign({}, d.articles.find((x) => x.id === Number(el.dataset.a))); render(); }; });
  $$('[data-head]').forEach((el) => { el.onclick = (e) => { e.stopPropagation(); const id = Number(el.dataset.head); S.ed.head = S.ed.head === id ? null : id; S.ed.list = S.ed.list.filter((x) => x !== id); render(); }; });
  $$('[data-pick]').forEach((el) => { el.onclick = () => { const id = Number(el.dataset.pick); if (id === S.ed.head) return; const i = S.ed.list.indexOf(id); if (i >= 0) S.ed.list.splice(i, 1); else if (S.ed.list.length < d.maxArticles) S.ed.list.push(id); render(); }; });
  const eT = $('#eT'); if (eT) eT.oninput = () => { S.ed.title = eT.value; };
  const eX = $('#eX'); if (eX) eX.onclick = () => { S.ed.breaking = !S.ed.breaking; eX.classList.toggle('on', S.ed.breaking); };
  const ePub = $('#ePub'); if (ePub) twoClick(ePub, async () => { const r = await call('gz:publish', { head: S.ed.head, articles: S.ed.list, title: S.ed.title, breaking: S.ed.breaking }); if (r) { S.ed = { head: null, list: [], title: '', breaking: false }; S.ntab = 'p'; upd(r); } });
  $$('[data-ad]').forEach((b) => { b.onclick = async () => upd(await call('gz:adSet', Number(b.dataset.ad), b.dataset.st)); });
  const pQ = $('#pQ'); if (pQ) pQ.oninput = () => { $('#pC').textContent = t('cost', mm((Number(pQ.value) || 0) * d.printCost)); };
  const pGo = $('#pGo'); if (pGo) pGo.onclick = async () => upd(await call('gz:print', Number($('#pE').value), Number($('#pQ').value)));
  const wGo = $('#wGo'); if (wGo) twoClick(wGo, async () => upd(await call('gz:withdraw', Number($('#wV').value))));
  $$('[data-read]').forEach((b) => { b.onclick = async () => { const p = await call('gz:preview', Number(b.dataset.read)); if (p) openPaper(p); }; });
}

/* ------------------------------------------------------------------ central */
function centralView() {
  const d = S.d; let body = '';
  const upd = (r) => { if (r) { S.d = r; toast(t('saved')); render(); } };
  if (S.ctab === 'p') {
    body = `<div class="cols3"><div class="card formc"><h3>${ic('news')}${esc(t('tPaper'))}</h3>
      <label class="f">${esc(t('nameL'))}<input class="inp" id="sN" maxlength="60" value="${esc(d.name)}"></label>
      <label class="f">${esc(t('mottoL'))}<input class="inp" id="sM" maxlength="100" value="${esc(d.motto || '')}"></label>
      <div class="g3"><label class="f">${esc(t('priceL'))}<input class="inp" id="sP" type="number" step="0.01" min="0" value="${d.price}"></label><label class="f">${esc(t('adPriceL'))}<input class="inp" id="sA" type="number" step="0.01" min="0" value="${d.adPrice}"></label>
        <label class="f">${esc(t('printCostL'))}<input class="inp" id="sC" type="number" step="0.01" min="0" value="${d.printCost}"></label></div>
      <label class="f">${esc(t('fundL'))}<input class="inp" id="sF" type="number" step="0.01" min="0" value="${Number(d.fund).toFixed(2)}"></label>
      <button class="btn w" id="sSave">${ic('save')}${esc(t('save'))}</button></div>
      <div class="kpis" style="grid-template-columns:1fr 1fr;align-content:start"><div class="kpi w"><small>${esc(t('fund'))}</small><b>${esc(mm(d.fund))}</b></div><div class="kpi"><small>${esc(t('tEds'))}</small><b>${d.editions.length}</b></div>
        <div class="kpi"><small>${esc(t('tStands'))}</small><b>${d.stands.length}</b></div><div class="kpi"><small>${esc(t('sold'))}</small><b>${d.editions.reduce((s, e) => s + e.sold, 0)}</b></div></div></div>`;
  } else if (S.ctab === 's') {
    const s = S.st || { label: '', model: d.models[0], blip: true };
    body = `<p class="note">${esc(t('standTip'))}</p><div class="cols2"><div class="col"><div class="card formc"><h3>${esc(s.id ? s.label : t('newStand'))}</h3>
      <label class="f">${esc(t('labelL'))}<input class="inp" id="bL" maxlength="60" value="${esc(s.label)}"></label>
      <label class="f">${esc(t('modelL'))}<select class="inp" id="bM">${d.models.map((m) => `<option ${m === s.model ? 'selected' : ''}>${esc(m)}</option>`).join('')}</select></label>
      <label class="toggle ${s.blip !== false ? 'on' : ''}" id="bB"><span></span>${esc(t('blipL'))}</label>
      <div class="pt">${ic('pin')}<code>${s.x != null ? `${Number(s.x).toFixed(1)}, ${Number(s.y).toFixed(1)}, ${Number(s.z).toFixed(1)}` : esc(t('here'))}</code></div>
      <div class="row"><button class="btn g sm" id="bH">${ic('pin')}${esc(t('here'))}</button>${s.id ? `<button class="btn o sm" id="bN">${ic('plus')}${esc(t('newStand'))}</button>` : ''}</div>
      <button class="btn w" id="bS">${ic('save')}${esc(t('save'))}</button></div></div>
      <div class="col">${d.stands.map((x) => `<div class="li ${S.st && S.st.id === x.id ? 'on' : ''}" data-st="${x.id}"><span class="av">${ic('news')}</span><div class="nm"><b>${esc(x.label)}</b><small>${esc(x.model)} · ${esc(t('soldN', x.sold || 0))}</small></div>
        <button class="btn g sm" data-stp="${x.id}">${ic('tp')}</button><button class="btn g sm" data-sdel="${x.id}">${ic('trash')}</button></div>`).join('')}</div></div>`;
  } else if (S.ctab === 'e') {
    body = `<table class="t"><thead><tr><th>${esc(t('edL'))}</th><th>${esc(t('titleL'))}</th><th>${esc(t('editorL'))}</th><th>${esc(t('date'))}</th><th>${esc(t('printed'))}</th><th>${esc(t('sold'))}</th><th>${esc(t('stock'))}</th><th></th></tr></thead><tbody>
      ${d.editions.map((e) => `<tr><td><b>${e.number}</b></td><td>${esc(e.title)}</td><td>${esc(e.editor)}</td><td>${esc(dtt(e.at))}</td><td>${e.printed}</td><td>${e.sold}</td>
        <td><input class="inp xs" data-cp="${e.number}" type="number" min="0" value="${e.copies}"></td><td class="row"><button class="btn g sm" data-setc="${e.number}">${esc(t('setCopies'))}</button>
        <button class="btn g sm" data-read="${e.number}">${ic('eye')}</button><button class="btn g sm" data-edel="${e.number}">${ic('trash')}</button></td></tr>`).join('')}</tbody></table>`;
  } else {
    body = `<table class="t"><thead><tr><th>${esc(t('when'))}</th><th>${esc(t('who'))}</th><th>${esc(t('action'))}</th><th>${esc(t('info'))}</th></tr></thead><tbody>
      ${d.log.map((l) => `<tr><td>${esc(dtt(l.at))}</td><td>${esc(l.who)}</td><td><span class="tag">${esc(l.action)}</span></td><td>${esc(l.info)}</td></tr>`).join('')}</tbody></table>`;
  }
  $('#root').innerHTML = `<div class="panel admin">${head('gear', t('cTitle'), t('cSub'))}
    <div class="tabs">${[['p', 'news', t('tPaper')], ['s', 'pin', t('tStands'), d.stands.length], ['e', 'archive', t('tEds'), d.editions.length], ['l', 'list', t('tLog')]]
      .map(([id, i, l, n]) => `<button class="tab ${S.ctab === id ? 'on' : ''}" data-ct="${id}">${ic(i)}${esc(l)}${n != null ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div><div class="body">${body}</div></div>`;
  bindHead();
  $$('[data-ct]').forEach((b) => { b.onclick = () => { S.ctab = b.dataset.ct; render(); }; });
  const sSave = $('#sSave'); if (sSave) sSave.onclick = async () => upd(await call('gz:settings', { name: $('#sN').value, motto: $('#sM').value, price: Number($('#sP').value), adPrice: Number($('#sA').value), printCost: Number($('#sC').value), fund: Number($('#sF').value) }));
  const scol = () => Object.assign({}, S.st || {}, { label: $('#bL').value, model: $('#bM').value, blip: $('#bB').classList.contains('on') });
  const bB = $('#bB'); if (bB) bB.onclick = () => bB.classList.toggle('on');
  const bH = $('#bH'); if (bH) bH.onclick = async () => { const p = await call('gz:pos'); if (p) { S.st = Object.assign(scol(), p); render(); } };
  const bN = $('#bN'); if (bN) bN.onclick = () => { S.st = null; render(); };
  const bS = $('#bS'); if (bS) bS.onclick = async () => { const r = await call('gz:standSave', scol()); if (r) { S.st = null; upd(r); } };
  $$('[data-st]').forEach((el) => { el.onclick = (e) => { if (e.target.closest('button')) return; S.st = Object.assign({}, d.stands.find((x) => x.id === Number(el.dataset.st))); render(); }; });
  $$('[data-sdel]').forEach((b) => twoClick(b, async () => upd(await call('gz:standDel', Number(b.dataset.sdel)))));
  $$('[data-stp]').forEach((b) => { b.onclick = () => post('tp', d.stands.find((x) => x.id === Number(b.dataset.stp))); });
  $$('[data-setc]').forEach((b) => { b.onclick = async () => upd(await call('gz:edSet', Number(b.dataset.setc), Number($(`[data-cp="${b.dataset.setc}"]`).value))); });
  $$('[data-edel]').forEach((b) => twoClick(b, async () => upd(await call('gz:edDel', Number(b.dataset.edel)))));
  $$('[data-read]').forEach((b) => { b.onclick = async () => { const p = await call('gz:read', Number(b.dataset.read)); if (p) openPaper(p); }; });
}

/* ------------------------------------------------------------------ EXTRA! */
function breaking(b) {
  const el = $('#extra');
  el.innerHTML = `<div class="xtra"><span class="x">EXTRA!</span><div><small>${esc(b.name)} · ${esc(t('edition', b.number))}</small><b>${esc(b.title)}</b></div></div>`;
  setTimeout(() => { const x = $('.xtra', el); if (x) x.classList.add('out'); }, 9000);
  setTimeout(() => { el.innerHTML = ''; }, 9800);
}

function render() {
  document.body.classList.toggle('hid', !S.kind);
  if (S.kind === 'stand') standView(); else if (S.kind === 'paper') paperView(); else if (S.kind === 'newsroom') newsroomView(); else if (S.kind === 'central') centralView();
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') {
    S.kind = m.kind; S.d = m.data; S.lang = m.lang || 'pt'; S.back = null; S.page = 0; S.art = null; S.st = null;
    if (m.kind === 'stand') S.tab = m.extra || 'buy';
    if (m.kind === 'newsroom') S.ntab = 'a';
    if (m.kind === 'central') S.ctab = 'p';
    render();
  } else if (m.action === 'close') { S.kind = null; S.back = null; $('#root').innerHTML = ''; render(); }
  else if (m.action === 'breaking') { S.lang = m.lang || S.lang; breaking(m.data); }
});
document.addEventListener('keydown', (e) => {
  if (!S.kind) return;
  if (e.key === 'Escape') { if (S.kind === 'paper' && S.back) { const b = S.back; S.back = null; S.kind = b.kind; S.d = b.d; render(); } else post('close'); }
  if (S.kind === 'paper' && !/input|textarea/i.test((e.target || {}).tagName || '')) { if (e.key === 'ArrowRight') { const n = $('#pn'); if (n && !n.disabled) n.click(); } if (e.key === 'ArrowLeft') { const p = $('#pp'); if (p && !p.disabled) p.click(); } }
});
