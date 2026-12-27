// ============================================================================
//  Garden-Espetaculos · telas
//  Mini painéis (bilheteria, cartaz, bomboniere, O Ponto), ingresso animado,
//  porta que rasga o ingresso, faixa da sessão, câmera e o painel central da staff.
// ============================================================================
const RES = (() => { try { return GetParentResourceName(); } catch (e) { return 'Garden-Espetaculos'; } })();
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const post = (name, data = {}) => fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data) })
  .then((r) => r.json()).catch(() => ({}));

// ---------------------------------------------------------------- textos / texts
const I18N = {
  pt: {
    booth: 'Bilheteria', films: 'Filmes', shows: 'Espetáculos', board: 'Cartaz', snacks: 'Bomboniere', ponto: 'O Ponto', programme: 'Programação',
    onNow: 'Ao vivo', startsIn: 'Começa em', freeStage: 'Palco livre', freeScreen: 'Tela apagada',
    freeTx: 'O primeiro ingresso abre a sessão. Ela começa {m} min depois.', buy: 'Comprar', bought: 'Comprado',
    inProg: 'Na programação', running: 'Em cena', queued: 'Na fila', next: 'A seguir', after: 'Depois', min: 'min', acts: 'números',
    yourSeat: 'Seu lugar', haveTicket: 'Você já tem ingresso: fila {s}', wallet: 'Na carteira', cash: 'Dinheiro', bank: 'Banco',
    askSpecial: 'Algum pedido especial?', specialPh: 'Fale baixinho com o bilheteiro...', ask: 'Pedir',
    rule: 'Uma sessão por vez. Comprou com o palco ocupado? Sua sessão entra na fila e começa depois do intervalo de {i} s.',
    boardKick: 'Cronograma da casa', boardFoot: 'Entrada só com ingresso, entregue na porta. Ingressos na bilheteria.',
    nowShowing: 'Em cena agora', comingUp: 'Programação de hoje', onBill: 'Em cartaz', noneYet: 'Nada marcado ainda. A próxima compra abre a sessão.',
    approx: 'por volta de daqui a {m} min', soonStart: 'começa em {t}', liveFor: 'em cena há {t}', ticketsSold: '{n} ingressos',
    st_wait: 'Aguardando', st_live: 'Ao vivo', st_queue: 'Na fila', st_done: 'Encerrado',
    seat: 'Fila', admit: 'Entrada única', when: 'Quando', buyer: 'Portador', duration: 'Duração', serial: 'Série', keepsake: 'Lembrança', torn: 'Rasgado na porta', unused: 'Não utilizado', boughtBy: 'Comprado por', paste: 'Colar no caderno', pasting: 'Colando...', admitted: 'Admitido',
    esc: 'ESC para fechar', live: 'ao vivo', camKey: 'câmera', zoom: 'aproximar', exit: 'sair', look: 'olhar',
    whisper: 'Ninguém viu você aqui. Aposte antes da cortina abrir.', bets: 'Apostas abertas', noBets: 'Nenhum número de risco marcado na programação. Volte quando houver.',
    yes: 'Dá certo', no: 'Dá errado', stake: 'Aposta', pays: 'paga {v}', placeBet: 'Apostar', ledger: 'Seu caderninho', owed: 'O Ponto te deve', collect: 'Receber',
    b_open: 'Aberta', b_won: 'A receber', b_paid: 'Pago', b_lost: 'Perdeu', noLedger: 'Nenhuma aposta ainda.',
    staffT: 'Teatro e Cinema', a_now: 'Agora', a_points: 'Pontos', a_bill: 'Cartaz', a_snacks: 'Bomboniere', a_set: 'Ajustes', a_ill: 'Por trás', a_sales: 'Vendas',
    startNow: 'Começar já', endNow: 'Encerrar', cancel: 'Cancelar e devolver', open3: 'Abrir sessão', idle: 'Livre', noSession: 'Nenhuma sessão agora.', inside: '{n} lá dentro',
    newPoint: 'Novo ponto', kindL: 'Tipo', modeL: 'Como fica', m_npc: 'Atendente', m_ponto: 'Só o lugar', markHere: 'Marcar aqui onde estou',
    pointsOf: 'Pontos cadastrados', noPoints: 'Nenhum ponto nesta casa ainda. Vá até o lugar e marque.', move: 'Mover para cá', goTo: 'Ir', del: 'Apagar', sure: 'Certeza?',
    target: 'Destino lá dentro', setTarget: 'Marcar destino aqui', noTarget: 'sem destino: marque o lugar lá dentro', blip: 'Blip', radius: 'Raio', hidden: 'oculto',
    doorHelp: 'Porta: marque do lado de fora (onde o porteiro fica). Depois entre e use "Marcar destino aqui" no lugar onde a pessoa aparece. Tranque a porta de verdade com o sistema de chaves.',
    s_delay: 'Espera para começar', s_delayH: 'Entre o primeiro ingresso e o show', s_inter: 'Intervalo entre sessões', s_interH: 'Depois de uma sessão, até a próxima da fila',
    s_queue: 'Sessões na fila', s_queueH: 'Quantas podem esperar em cada casa', s_late: 'Entrada atrasada', s_lateH: 'Vender e deixar entrar com a sessão rolando',
    s_ann: 'Anunciar sessões', s_annH: 'Avisa quem está perto quando abre sessão nova', s_sets: 'Cenários do palco', s_setsH: 'Liga o cenário de cada número no teatro',
    resetAll: 'Voltar tudo ao padrão', base: 'padrão {p}', on: 'Em cartaz', off: 'Fora de cartaz',
    il_on: 'Submundo ligado', il_onH: 'O Ponto, a poltrona marcada e as senhas da bilheteria', il_code: 'Senha do {v}', il_codeH: 'Dita no pedido especial da bilheteria',
    il_win: 'Chance do número dar certo', il_max: 'Aposta máxima', il_alertB: 'Chance de alerta por aposta', il_alertD: 'Chance de alerta na poltrona',
    il_box: '<b>O Ponto</b> fica no teatro e só aparece para quem tem a Ficha de Latão. Aceita apostas nos números de risco (fogo, serpente, força) antes da cortina abrir; o final é sorteado no início e o palco mostra esse final para todos. <b>A poltrona marcada</b> fica no cinema: só abre com o filme rodando e com o Cartão Perfurado; é um esconderijo compartilhado. Os dois itens saem da bilheteria quando a pessoa diz a senha no pedido especial.',
    il_in: 'Apostado (7 dias)', il_out: 'Pago (7 dias)', il_house: 'Lucro do Ponto', lastBets: 'Últimas apostas',
    day: 'Últimas 24 h', week: 'Últimos 7 dias', tickets: 'ingressos', lastSales: 'Últimas vendas', who: 'Quem', what: 'O quê', total: 'Total', none: 'Nada ainda.',
    kind_bilheteria: 'Bilheteria', kind_cartaz: 'Cartaz', kind_bomboniere: 'Bomboniere', kind_porta: 'Porta', kind_saida: 'Saída', kind_plateia: 'Plateia', kind_ponto: 'O Ponto', kind_poltrona: 'Poltrona marcada',
  },
  en: {
    booth: 'Box office', films: 'Films', shows: 'Shows', board: 'Billboard', snacks: 'Concessions', ponto: 'The Bookie', programme: 'Programme',
    onNow: 'Live', startsIn: 'Starts in', freeStage: 'Empty stage', freeScreen: 'Screen dark',
    freeTx: 'The first ticket opens the show. It starts {m} min later.', buy: 'Buy', bought: 'Bought',
    inProg: 'On the programme', running: 'On stage', queued: 'Queued', next: 'Up next', after: 'Later', min: 'min', acts: 'acts',
    yourSeat: 'Your seat', haveTicket: 'You already have a ticket: row {s}', wallet: 'In your wallet', cash: 'Cash', bank: 'Bank',
    askSpecial: 'Any special request?', specialPh: 'Whisper to the clerk...', ask: 'Ask',
    rule: 'One show at a time. Bought while the stage is busy? Your show joins the queue and starts after a {i} s break.',
    boardKick: 'House schedule', boardFoot: 'Entry by ticket only, handed in at the door. Tickets at the box office.',
    nowShowing: 'On now', comingUp: 'Today\'s programme', onBill: 'On the bill', noneYet: 'Nothing scheduled yet. The next purchase opens a show.',
    approx: 'in about {m} min', soonStart: 'starts in {t}', liveFor: 'on for {t}', ticketsSold: '{n} tickets',
    st_wait: 'Waiting', st_live: 'Live', st_queue: 'Queued', st_done: 'Over',
    seat: 'Row', admit: 'Admit one', when: 'When', buyer: 'Holder', duration: 'Length', serial: 'Serial', keepsake: 'Keepsake', torn: 'Torn at the door', unused: 'Never used', boughtBy: 'Bought by', paste: 'Paste in the notebook', pasting: 'Pasting...', admitted: 'Admitted',
    esc: 'ESC to close', live: 'live', camKey: 'camera', zoom: 'zoom', exit: 'leave', look: 'look',
    whisper: 'Nobody saw you here. Bet before the curtain rises.', bets: 'Open bets', noBets: 'No risky act on the programme. Come back when there is one.',
    yes: 'It works', no: 'It fails', stake: 'Stake', pays: 'pays {v}', placeBet: 'Place bet', ledger: 'Your little book', owed: 'The bookie owes you', collect: 'Collect',
    b_open: 'Open', b_won: 'To collect', b_paid: 'Paid', b_lost: 'Lost', noLedger: 'No bets yet.',
    staffT: 'Theatre & Cinema', a_now: 'Now', a_points: 'Points', a_bill: 'Bill', a_snacks: 'Concessions', a_set: 'Settings', a_ill: 'Behind', a_sales: 'Sales',
    startNow: 'Start now', endNow: 'End', cancel: 'Cancel & refund', open3: 'Open show', idle: 'Free', noSession: 'No show right now.', inside: '{n} inside',
    newPoint: 'New point', kindL: 'Type', modeL: 'Style', m_npc: 'Attendant', m_ponto: 'Spot only', markHere: 'Set here where I stand',
    pointsOf: 'Registered points', noPoints: 'No points in this house yet. Walk there and set one.', move: 'Move here', goTo: 'Go', del: 'Delete', sure: 'Sure?',
    target: 'Inside spot', setTarget: 'Set inside spot here', noTarget: 'no inside spot: set where people appear', blip: 'Blip', radius: 'Radius', hidden: 'hidden',
    doorHelp: 'Door: set it outside (where the doorman stands). Then go in and use "Set inside spot here" where people appear. Lock the real door with the keys system.',
    s_delay: 'Wait before start', s_delayH: 'Between the first ticket and the show', s_inter: 'Break between shows', s_interH: 'After a show, until the next one queued',
    s_queue: 'Queued shows', s_queueH: 'How many can wait in each house', s_late: 'Late entry', s_lateH: 'Sell and let people in while a show runs',
    s_ann: 'Announce shows', s_annH: 'Tells nearby players when a show opens', s_sets: 'Stage scenery', s_setsH: 'Turns on each act\'s scenery in the theatre',
    resetAll: 'Reset everything', base: 'default {p}', on: 'On the bill', off: 'Off the bill',
    il_on: 'Underworld on', il_onH: 'The bookie, the marked seat and the box office codewords', il_code: '{v} codeword', il_codeH: 'Said in the box office special request',
    il_win: 'Chance the act works', il_max: 'Max bet', il_alertB: 'Alert chance per bet', il_alertD: 'Alert chance at the seat',
    il_box: '<b>The bookie</b> stands in the theatre and only shows up for those holding the Brass Token. He takes bets on the risky acts (fire, serpent, strength) before the curtain; the ending is rolled at the start and the stage plays that ending for everyone. <b>The marked seat</b> is in the cinema: it only opens while a film runs and with the Punched Card; it is a shared hiding place. Both items come from the box office when someone says the codeword in the special request.',
    il_in: 'Staked (7 days)', il_out: 'Paid (7 days)', il_house: 'Bookie profit', lastBets: 'Latest bets',
    day: 'Last 24 h', week: 'Last 7 days', tickets: 'tickets', lastSales: 'Latest sales', who: 'Who', what: 'What', total: 'Total', none: 'Nothing yet.',
    kind_bilheteria: 'Box office', kind_cartaz: 'Billboard', kind_bomboniere: 'Concessions', kind_porta: 'Door', kind_saida: 'Exit', kind_plateia: 'Audience', kind_ponto: 'The Bookie', kind_poltrona: 'Marked seat',
  },
};
const S = { lang: 'pt', cat: null, mini: null, method: 'cash', qty: {}, special: false, bet: {}, admin: null, aTab: 'now', aVenue: 'teatro', nk: 'bilheteria', nmode: 'npc', bvenue: null, offset: 0, busy: false, open: null, ticket: null, sure: null };
const t = (k, v = {}) => (I18N[S.lang][k] ?? I18N.pt[k] ?? k).replace(/\{(\w+)\}/g, (_, x) => v[x] ?? '');
const L = (o) => (o && typeof o === 'object') ? (o[S.lang] ?? o.pt ?? o.en ?? '') : (o ?? '');
const fmt = (v) => `${S.cat?.money || '$'}${S.lang === 'pt' ? Number(v || 0).toFixed(2).replace('.', ',') : Number(v || 0).toFixed(2)}`;
const nowS = () => Math.floor(Date.now() / 1000) + S.offset;
const sync = (n) => { if (n) S.offset = n - Math.floor(Date.now() / 1000); };
const mmss = (s) => { s = Math.max(0, Math.floor(s)); return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`; };
const mins = (s) => Math.max(1, Math.round((s || 0) / 60));

// ---------------------------------------------------------------- ícones / icons
const IC = {
  masks: '<svg viewBox="0 0 24 24"><path d="M2 4.5c3 1.4 6.6 1.4 9.6 0v5.3c0 3-2.1 5.4-4.8 5.4S2 12.8 2 9.8Z"/><path d="M5 8.3h.01M8.6 8.3h.01M5.2 11.4c.9.8 2.3.8 3.2 0"/><path d="M12.4 9.4c3 1.4 6.6 1.4 9.6 0v5.3c0 3-2.1 5.4-4.8 5.4s-4.8-2.4-4.8-5.4"/><path d="M15.4 13.2h.01M19 13.2h.01M15.4 17.2c.9-.8 2.3-.8 3.2 0"/></svg>',
  film: '<svg viewBox="0 0 24 24"><rect x="3" y="3" width="18" height="18" rx="2"/><path d="M7 3v18M17 3v18M3 7.5h4M3 12h18M3 16.5h4M17 7.5h4M17 16.5h4"/></svg>',
  ticket: '<svg viewBox="0 0 24 24"><path d="M3 8a2 2 0 0 0 0 4v0a2 2 0 0 1 0 4v1a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-1a2 2 0 0 1 0-4 2 2 0 0 1 0-4V7a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2Z"/><path d="M14 5v2M14 11v2M14 17v2"/></svg>',
  popcorn: '<svg viewBox="0 0 24 24"><path d="m6 9 1.8 12h8.4L18 9"/><path d="M6 9a2.5 2.5 0 0 1 1.3-4.6A3 3 0 0 1 12 3a3 3 0 0 1 4.7 1.4A2.5 2.5 0 0 1 18 9Z"/><path d="M10 9l.6 12M14 9l-.6 12"/></svg>',
  board: '<svg viewBox="0 0 24 24"><rect x="4" y="3" width="16" height="13" rx="1.5"/><path d="M8 7h8M8 10h8M8 13h5M9 16l-2 5M15 16l2 5"/></svg>',
  curtain: '<svg viewBox="0 0 64 48"><path d="M2 3h60"/><path d="M4 3c0 14 2 30 9 42h6C13 33 12 17 13 3M51 3c1 14 0 30-6 42h6c7-12 9-28 9-42"/><path d="M13 3c3 9 7 13 12 14M51 3c-3 9-7 13-12 14"/></svg>',
  dice: '<svg viewBox="0 0 24 24"><rect x="3" y="3" width="18" height="18" rx="3"/><path d="M8 8h.01M16 8h.01M12 12h.01M8 16h.01M16 16h.01"/></svg>',
  door: '<svg viewBox="0 0 24 24"><path d="M5 21V4a1 1 0 0 1 1-1h12a1 1 0 0 1 1 1v17M3 21h18"/><path d="M15 12h.01"/></svg>',
  exit: '<svg viewBox="0 0 24 24"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9"/></svg>',
  chair: '<svg viewBox="0 0 24 24"><path d="M6 19v2M18 19v2M5 11V6a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v5"/><path d="M3 13a2 2 0 0 1 4 0v2h10v-2a2 2 0 0 1 4 0v4H3Z"/></svg>',
  ring: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="4"/></svg>',
  clock: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>',
  play: '<svg viewBox="0 0 24 24"><path d="M7 5v14l12-7Z"/></svg>',
  stop: '<svg viewBox="0 0 24 24"><rect x="6" y="6" width="12" height="12" rx="1.5"/></svg>',
  x: '<svg viewBox="0 0 24 24"><path d="M18 6 6 18M6 6l12 12"/></svg>',
  pin: '<svg viewBox="0 0 24 24"><path d="M12 21s7-6.2 7-11.5A7 7 0 0 0 5 9.5C5 14.8 12 21 12 21Z"/><circle cx="12" cy="9.5" r="2.5"/></svg>',
  go: '<svg viewBox="0 0 24 24"><path d="M5 12h14M13 6l6 6-6 6"/></svg>',
  move: '<svg viewBox="0 0 24 24"><path d="M5 9 2 12l3 3M9 5l3-3 3 3M15 19l-3 3-3-3M19 9l3 3-3 3M2 12h20M12 2v20"/></svg>',
  trash: '<svg viewBox="0 0 24 24"><path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15"/></svg>',
  chart: '<svg viewBox="0 0 24 24"><path d="M3 3v18h18"/><path d="M7 15l4-4 3 3 5-6"/></svg>',
  sliders: '<svg viewBox="0 0 24 24"><path d="M4 21v-7M4 10V3M12 21v-9M12 8V3M20 21v-5M20 12V3M1 14h6M9 8h6M17 16h6"/></svg>',
  eye: '<svg viewBox="0 0 24 24"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/></svg>',
};
const KIC = { bilheteria: IC.ticket, cartaz: IC.board, bomboniere: IC.popcorn, porta: IC.door, saida: IC.exit, plateia: IC.ring, ponto: IC.dice, poltrona: IC.chair };
const venueIcon = (v) => (S.cat?.venues?.[v]?.kind === 'cinema' ? IC.film : IC.masks);
const showOf = (venue, id) => (S.cat?.shows?.[venue] || []).find((s) => s.id === id) || { id, title: id };
const itemOf = (name) => S.cat?.items?.[name] || { label: name };
const vLabel = (v) => L(S.cat?.venues?.[v]?.label) || v;

// ---------------------------------------------------------------- idioma e fechar / language and close
const VIEWS = ['mini', 'ticket', 'admin'];
function setLang(l, tell = true) {
  S.lang = l === 'en' ? 'en' : 'pt';
  $$('.lang button').forEach((b) => b.classList.toggle('on', b.dataset.lang === S.lang));
  if (tell) post('lang', { lang: S.lang });
  if (S.open === 'mini') renderMini(); if (S.open === 'admin') renderAdmin(); if (S.open === 'ticket') renderTicket();
}
document.addEventListener('click', (e) => {
  const lb = e.target.closest('.lang button'); if (lb) return setLang(lb.dataset.lang);
  if (e.target.closest('[data-close]')) return closeAll();
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && S.open) closeAll(); });
function closeAll() { VIEWS.forEach((id) => { $('#' + id).hidden = true; }); S.open = null; S.special = false; post('close'); }
function show(id) { VIEWS.forEach((x) => { $('#' + x).hidden = x !== id; }); S.open = id; }

// ================================================================= MINI PAINÉIS
function nowStrip(venue, cur, delay) {
  const kind = S.cat?.venues?.[venue]?.kind;
  if (!cur) return `<div class="now ${kind} empty">${IC.curtain}<div class="txt"><strong>${esc(kind === 'cinema' ? t('freeScreen') : t('freeStage'))}</strong><div class="sub">${esc(t('freeTx', { m: mins(delay) }))}</div></div></div>`;
  const s = showOf(venue, cur.show), n = nowS();
  const live = cur.state === 'live';
  return `<div class="now ${kind}"><div class="txt">${live ? `<span class="badge live"><i></i>${esc(t('onNow'))}</span>` : `<span class="badge wait"><i></i>${esc(t('startsIn'))}</span>`}
    <strong>${esc(L(s.title))}</strong><div class="sub">${esc(t('ticketsSold', { n: cur.sold || 0 }))} · ${mins(cur.dur)} ${esc(t('min'))}</div></div>
    <div class="big">${live ? `<span data-up="${cur.liveAt}">${mmss(n - cur.liveAt)}</span>` : `<span data-down="${cur.at}">${mmss(cur.at - n)}</span>`}<small>${live ? esc(t('live')) : esc(t('min'))}</small></div></div>`;
}

// --- bilheteria / box office
function miniBooth(d) {
  const v = d.v, venue = d.venue;
  const mine = (d.tickets || []).find((x) => v.cur && x.session === v.cur.id);
  const list = (v.shows || []).map((x) => ({ ...showOf(venue, x.id), ...x })).sort((a, b) => (b.featured ? 1 : 0) - (a.featured ? 1 : 0));
  const rows = list.map((s) => {
    const prog = s.prog === 'cur' ? (v.cur?.state === 'live' ? t('running') : t('inProg')) : s.prog === 'queue' ? t('queued') : '';
    const late = s.prog === 'cur' && v.cur?.state === 'live' && !d.opts?.lateEntry;
    return `<div class="srow ${s.featured ? 'feat' : ''} ${s.on ? '' : 'off'}"><div class="nm"><strong>${esc(L(s.title))}${prog ? `<span class="pill">${esc(prog)}</span>` : ''}</strong>
      <span><em>${esc(L(s.tag))}</em> · ${mins(s.dur)} ${esc(t('min'))}${s.acts > 1 ? ` · ${s.acts} ${esc(t('acts'))}` : ''}</span></div>
      <span class="pr">${fmt(s.price)}</span><button class="btn" data-buy="${esc(s.id)}" ${s.on && !late ? '' : 'disabled'}>${IC.ticket}${esc(t('buy'))}</button></div>`;
  }).join('');
  const special = d.opts?.illegal ? `<div class="special">${S.special
    ? `<div class="box"><input id="sp-word" maxlength="60" placeholder="${esc(t('specialPh'))}"><button class="btn ghost" data-special>${esc(t('ask'))}</button></div>`
    : `<button class="ask" data-ask>${esc(t('askSpecial'))}</button>`}</div>` : '';
  return {
    body: `${nowStrip(venue, v.cur, d.opts?.delay)}${mine ? `<p class="hint">${IC.ticket.replace('<svg', '<svg style="width:.9rem;height:.9rem;vertical-align:-.15rem"')} ${esc(t('haveTicket', { s: mine.seat }))}</p>` : ''}
      <h3>${esc(t(S.cat?.venues?.[venue]?.kind === 'cinema' ? 'films' : 'shows'))}</h3><div class="rows">${rows}</div>
      <p class="hint">${esc(t('rule', { i: d.opts?.intermission ?? 60 }))}</p>${special}`,
    foot: footWallet(d),
  };
}
function footWallet(d) {
  return `<div class="wallet"><small>${esc(t('wallet'))}</small><b>${fmt(d.cash)}</b></div>
    ${d.bank ? `<div class="seg">${[['cash', t('cash')], ['bank', t('bank')]].map(([k, l]) => `<button data-m="${k}" class="${S.method === k ? 'on' : ''}">${esc(l)}</button>`).join('')}</div>` : ''}`;
}

// --- cartaz (cronograma) / billboard schedule
function boardOf(venue, v, opts) {
  const n = nowS(), inter = opts?.intermission ?? 60;
  const items = [];
  let tEnd = null;
  if (v.cur) {
    const s = showOf(venue, v.cur.show);
    if (v.cur.state === 'live') { items.push(`<li class="live"><small>${esc(t('nowShowing'))}</small><strong>${esc(L(s.title))}</strong><span>${esc(t('liveFor', { t: '' }))}<b data-up="${v.cur.liveAt}">${mmss(n - v.cur.liveAt)}</b> / ${mmss(v.cur.dur)}</span></li>`); tEnd = v.cur.liveAt + v.cur.dur; }
    else { items.push(`<li class="wait"><small>${esc(t('next'))}</small><strong>${esc(L(s.title))}</strong><span>${esc(t('soonStart', { t: '' }))}<b data-down="${v.cur.at}">${mmss(v.cur.at - n)}</b> · ${esc(t('ticketsSold', { n: v.cur.sold || 0 }))}</span></li>`); tEnd = v.cur.at + v.cur.dur; }
  }
  (v.queue || []).forEach((q) => {
    const s = showOf(venue, q.show);
    const start = (tEnd || n) + inter;
    items.push(`<li><small>${esc(t('after'))}</small><strong>${esc(L(s.title))}</strong><span>${esc(t('approx', { m: Math.max(1, Math.round((start - n) / 60)) }))} · ${esc(t('ticketsSold', { n: q.sold || 0 }))}</span></li>`);
    tEnd = start + (q.dur || 240);
  });
  const bill = (v.shows || []).map((x) => { const s = showOf(venue, x.id); return `<li class="${x.on ? '' : 'off'}"><strong>${esc(L(s.title))}</strong><span class="dots"></span><em>${fmt(x.price)}</em></li>`; }).join('');
  return `<div class="board"><div class="bh"><small>${esc(t('boardKick'))}</small><h2>${esc(vLabel(venue))}</h2><p>${esc(L(S.cat?.venues?.[venue]?.sub))} · Saint Denis · 1888</p></div>
    <h4>${esc(t('comingUp'))}</h4><ul class="tl">${items.join('') || `<li class="empty">${esc(t('noneYet'))}</li>`}</ul>
    <h4>${esc(t('onBill'))}</h4><ul class="bill">${bill}</ul><p class="foot">${esc(t('boardFoot'))}</p></div>`;
}
function miniBoard(d) {
  const venues = Object.keys(d.all || {});
  if (!S.bvenue || !d.all[S.bvenue]) S.bvenue = d.venue && d.all[d.venue] ? d.venue : venues[0];
  const tabs = `<nav class="tabs">${venues.map((v) => `<button data-bv="${v}" class="${S.bvenue === v ? 'on' : ''}">${venueIcon(v)}${esc(vLabel(v))}</button>`).join('')}</nav>`;
  return { body: tabs + boardOf(S.bvenue, d.all[S.bvenue], d.opts), foot: '' };
}

// --- bomboniere / concessions
function miniSnacks(d) {
  return {
    body: `<div class="snacks">${(d.snacks || []).map((s) => {
      const it = itemOf(s.item), q = S.qty[s.item] || 1;
      return `<div class="snack"><div class="pic">${IC.popcorn}<img src="nui://rsg-inventory/html/images/${esc(it.image || s.image)}" onerror="this.remove()"></div>
        <strong>${esc(L(it.label))}</strong>
        <div class="row"><b>${fmt(s.price * q)}</b><div class="qty"><button data-q="${s.item}" data-d="-1">−</button><em>${q}</em><button data-q="${s.item}" data-d="1">+</button></div></div>
        <button class="btn" data-snack="${s.item}">${esc(t('buy'))}</button></div>`;
    }).join('')}</div>`,
    foot: footWallet(d),
  };
}

// --- O Ponto / the bookie
function miniPonto(d) {
  const o = d.odds || {};
  const bets = (d.open || []).map((b) => {
    const st = S.bet[b.id] || { pick: 'win', amount: Math.min(o.max || 60, Math.max(o.min || 1, 5)) };
    S.bet[b.id] = st;
    const odds = st.pick === 'win' ? o.win : o.fail;
    const s = showOf('teatro', b.show);
    return `<div class="bet"><small>${esc(L(s.title))} · ${b.state === 'wait' ? `${esc(t('startsIn'))} <span data-down="${b.at}">${mmss(b.at - nowS())}</span>` : esc(t('queued'))}</small>
      <div class="q">${esc(L(b.q))}</div><div class="meta">${esc(t('ticketsSold', { n: b.sold || 0 }))}</div>
      <div class="picks"><button class="pick ${st.pick === 'win' ? 'on' : ''}" data-pick="win" data-s="${b.id}"><b>${esc(t('yes'))}</b><span>${Number(o.win).toFixed(1)}x</span></button>
      <button class="pick ${st.pick === 'fail' ? 'on' : ''}" data-pick="fail" data-s="${b.id}"><b>${esc(t('no'))}</b><span>${Number(o.fail).toFixed(1)}x</span></button></div>
      <div class="stake"><small>${esc(t('stake'))}</small><input type="range" min="${o.min || 1}" max="${o.max || 60}" step="1" value="${st.amount}" data-amt="${b.id}"><b data-amtv="${b.id}">${fmt(st.amount)}</b>
      <span class="win" data-winv="${b.id}">${esc(t('pays', { v: fmt(st.amount * odds) }))}</span></div>
      <div class="acts"><button class="btn" data-bet="${b.id}">${IC.dice}${esc(t('placeBet'))}</button></div></div>`;
  }).join('');
  const lg = (d.bets || []).map((b) => `<tr><td>${esc(L(showOf('teatro', b.showid).title))}</td><td>${esc(b.pick === 'win' ? t('yes') : t('no'))}</td><td class="r">${fmt(b.amount)}</td>
    <td class="r"><span class="st ${b.state}">${esc(t('b_' + b.state))}</span></td></tr>`).join('');
  return {
    body: `<p class="whisper">${esc(t('whisper'))}</p>
      ${Number(d.owed) > 0 ? `<div class="owed"><div><small>${esc(t('owed'))}</small><b>${fmt(d.owed)}</b></div><button class="btn" data-claim>${esc(t('collect'))}</button></div>` : ''}
      <h3>${esc(t('bets'))}</h3>${bets || `<p class="hint">${esc(t('noBets'))}</p>`}
      <h3>${esc(t('ledger'))}</h3>${lg ? `<table class="ledger">${lg}</table>` : `<p class="hint">${esc(t('noLedger'))}</p>`}`,
    foot: `<div class="wallet"><small>${esc(t('wallet'))}</small><b>${fmt(d.cash)}</b></div>`,
  };
}

function renderMini() {
  const d = S.mini; if (!d) return;
  const venue = d.venue;
  const map = { bilheteria: [miniBooth, t('booth'), venueIcon(venue)], cartaz: [miniBoard, t('board'), IC.board], bomboniere: [miniSnacks, t('snacks'), IC.popcorn], ponto: [miniPonto, '', IC.dice] };
  const m = map[d.kind] || map.cartaz;
  const el = $('#mini');
  el.className = `panel mini grid ${d.kind}`;
  $('#m-ico').innerHTML = m[2];
  $('#m-kicker').textContent = d.kind === 'ponto' ? (S.lang === 'en' ? 'Behind the curtain' : 'Por trás da cortina') : d.kind === 'cartaz' && !venue ? t('programme') : `${m[1]} · Saint Denis`;
  $('#m-title').textContent = d.kind === 'ponto' ? t('ponto') : d.kind === 'cartaz' ? (venue ? t('board') : t('programme')) : vLabel(venue);
  const r = m[0](d);
  $('#m-body').innerHTML = r.body;
  $('#m-foot').innerHTML = r.foot || '';
}
async function refreshMini() { const d = await post('refreshMini'); if (d && d.kind) { S.mini = d; sync(d.now); renderMini(); } }
function printTicket(tk) {
  const pr = $('#printer');
  const s = showOf(tk.venue, tk.show);
  const [row, num] = String(tk.seat || '-').split('-');
  pr.innerHTML = `<div class="mt"><div class="a"><small>${esc(vLabel(tk.venue))} · ${esc(t('admit'))}</small><b>${esc(L(s.title))}</b><span>${esc(tk.buyer || '')}</span></div>
    <div class="s"><div><small>${esc(t('seat'))}</small><b>${esc(row)}${num ? '·' + esc(num) : ''}</b></div></div></div>`;
  pr.classList.remove('on'); void pr.offsetWidth; pr.classList.add('on');
  clearTimeout(S.prT); S.prT = setTimeout(() => pr.classList.remove('on'), 4200);
}
$('#mini').addEventListener('click', async (e) => {
  const m = e.target.closest('[data-m]'); if (m) { S.method = m.dataset.m; return renderMini(); }
  const q = e.target.closest('[data-q]'); if (q) { const k = q.dataset.q; S.qty[k] = Math.max(1, Math.min(10, (S.qty[k] || 1) + Number(q.dataset.d))); return renderMini(); }
  const bv = e.target.closest('[data-bv]'); if (bv) { S.bvenue = bv.dataset.bv; return renderMini(); }
  if (e.target.closest('[data-ask]')) { S.special = true; renderMini(); setTimeout(() => $('#sp-word')?.focus(), 30); return; }
  const pk = e.target.closest('[data-pick]'); if (pk) { S.bet[pk.dataset.s].pick = pk.dataset.pick; return renderMini(); }
  if (S.busy) return;
  const b = e.target.closest('[data-buy]');
  if (b && !b.disabled) {
    S.busy = true; b.disabled = true;
    const r = await post('buy', { show: b.dataset.buy, method: S.method });
    S.busy = false;
    if (r && r.v) { S.mini.v = r.v; S.mini.tickets = r.tickets; S.mini.cash = r.cash; sync(r.now); }
    renderMini();
    if (r && r.ok && r.ticket) printTicket(r.ticket);
    return;
  }
  if (e.target.closest('[data-special]')) {
    const w = $('#sp-word')?.value || '';
    S.busy = true;
    const r = await post('special', { word: w, method: S.method });
    S.busy = false; S.special = false;
    if (r && r.ok) await refreshMini(); else renderMini();
    return;
  }
  const sn = e.target.closest('[data-snack]');
  if (sn) {
    S.busy = true; sn.disabled = true;
    const r = await post('snack', { item: sn.dataset.snack, qty: S.qty[sn.dataset.snack] || 1, method: S.method });
    S.busy = false;
    if (r && r.cash !== undefined) S.mini.cash = r.cash;
    return renderMini();
  }
  const bt = e.target.closest('[data-bet]');
  if (bt) {
    const st = S.bet[bt.dataset.bet];
    S.busy = true; bt.disabled = true;
    await post('bet', { session: bt.dataset.bet, pick: st.pick, amount: st.amount });
    S.busy = false;
    return refreshMini();
  }
  if (e.target.closest('[data-claim]')) { S.busy = true; await post('betClaim'); S.busy = false; return refreshMini(); }
});
$('#mini').addEventListener('input', (e) => {
  const a = e.target.closest('[data-amt]'); if (!a) return;
  const id = a.dataset.amt, st = S.bet[id]; st.amount = Number(a.value);
  const o = S.mini.odds || {};
  $(`[data-amtv="${id}"]`).textContent = fmt(st.amount);
  $(`[data-winv="${id}"]`).textContent = t('pays', { v: fmt(st.amount * (st.pick === 'win' ? o.win : o.fail)) });
});
$('#mini').addEventListener('keydown', (e) => { if (e.key === 'Enter' && e.target.id === 'sp-word') $('[data-special]')?.click(); });

// relógios / clocks
setInterval(() => {
  const n = nowS();
  $$('[data-down]').forEach((el) => { el.textContent = mmss(Number(el.dataset.down) - n); });
  $$('[data-up]').forEach((el) => { el.textContent = mmss(n - Number(el.dataset.up)); });
  if (S.open === 'mini' && S.mini && !S.refreshing) {
    const cur = S.mini.v?.cur;
    if (cur && cur.state === 'wait' && cur.at - n <= 0) { S.refreshing = true; refreshMini().finally(() => { S.refreshing = false; }); }
  }
  tickChip();
}, 1000);

// ================================================================= INGRESSO / TICKET
function ticketHTML(d, mode) {
  const venue = d.venue, s = showOf(venue, d.show), v = S.cat?.venues?.[venue] || {};
  const stub = d.kind === 'stub' || d.kind === 'torn';   // papel que fica com a pessoa / paper the player keeps
  const [row, num] = String(d.seat || '-').split('-');
  let status = '', when = '';
  if (stub) { when = esc(d.date || '') + (d.hour ? ' · ' + esc(d.hour) : ''); }
  else if (d.state === 'live') { status = `<span class="status live">● ${esc(t('st_live'))}</span>`; when = esc(t('onNow')); }
  else if (d.state === 'wait') { status = `<span class="status">${esc(t('st_wait'))}</span>`; when = `<span data-down="${d.at}">${mmss((d.at || 0) - nowS())}</span>`; }
  else { status = `<span class="status">${esc(t('st_queue'))}</span>`; when = esc(t('queued')); }
  const stamp = mode === 'tear' ? `<span class="stamp">${esc(t('admitted'))}</span>` : stub ? `<span class="stamp">${esc(d.torn ? t('torn') : d.kind === 'stub' && d.serial ? t('unused') : t('keepsake'))}</span>` : '';
  const person = stub ? (d.torn ? (d.holder || d.buyer) : d.buyer) : d.buyer;
  const personL = stub && !d.torn ? t('boughtBy') : t('buyer');
  return `<div class="tk ${stub ? 'stub' : ''}" id="tk"><div class="main"><div class="shine"></div><div class="wm">1888</div>
      <small>${esc(L(v.label) || d.place || '')} · ${esc(t('admit'))}</small>${status}
      <h2>${esc(L(s.title) || d.title || '')}</h2><div class="who">${esc(L(s.who) || L(v.sub))}</div>
      <div class="row"><div><small>${esc(t('when'))}</small><b>${when}</b></div>${person ? `<div><small>${esc(personL)}</small><b>${esc(person)}</b></div>` : ''}
      ${stub ? `<div><small>${esc(t('seat'))}</small><b>${esc(d.seat || '-')}</b></div><div><small>${esc(t('serial'))}</small><b>${esc(d.serial || '-')}</b></div>`
        : `<div><small>${esc(t('duration'))}</small><b>${mins(d.dur || s.dur)} ${esc(t('min'))}</b></div>`}</div>
      ${stub ? '' : '<div class="seal"><span>Garden<br>1888</span></div>'}${stamp}</div>
    <div class="side"><div class="holes"><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i></div><small>${esc(t('seat'))}</small><b>${esc(row || '-')}</b><span class="n">${esc(num || '')}</span>
      <em>${esc(t('serial'))} ${esc(d.serial || '0000')}</em><div class="barcode"></div></div></div>`;
}
function renderTicket() {
  const d = S.ticket; if (!d) return;
  $('#t-stage').innerHTML = ticketHTML(d, 'view')
    + (d.paste && d.slot && (d.kind === 'torn' || d.kind === 'stub') ? `<button class="pastebtn" data-paste>${esc(t('paste'))}</button>` : '');
  $('#t-hint').textContent = t('esc');
}
// inclina com o mouse / tilt with the mouse
$('#ticket').addEventListener('mousemove', (e) => {
  const tk = $('#tk'); if (!tk) return;
  const r = tk.getBoundingClientRect();
  const x = (e.clientX - (r.left + r.width / 2)) / r.width, y = (e.clientY - (r.top + r.height / 2)) / r.height;
  tk.style.animation = 'none';
  tk.style.transform = `rotateY(${x * 14}deg) rotateX(${-y * 12}deg)`;
});
$('#ticket').addEventListener('mouseleave', () => { const tk = $('#tk'); if (tk) tk.style.transform = ''; });
$('#ticket').addEventListener('click', (e) => {
  if (e.target.id === 'ticket') return closeAll();
  const b = e.target.closest('[data-paste]');
  if (b && !b.disabled && S.ticket) {
    b.disabled = true; b.textContent = t('pasting');
    post('paste', { slot: S.ticket.slot }).then((ok) => { if (ok) closeAll(); else { b.disabled = false; b.textContent = t('paste'); } });
  }
});
function renderTear(d) {
  const w = $('#tear');
  if (!d) { w.classList.add('out'); setTimeout(() => { w.hidden = true; w.classList.remove('out'); }, 450); return; }
  w.classList.remove('out');
  $('#tear-stage').innerHTML = ticketHTML({ ...d, kind: 'ticket' }, 'tear');
  w.hidden = false;
  setTimeout(() => { w.classList.add('out'); setTimeout(() => { w.hidden = true; w.classList.remove('out'); }, 450); }, 2250);
}

// ================================================================= FAIXA E CÂMERA / CHIP AND CAMERA
let CHIP = null;
function renderChip() {
  const c = CHIP, el = $('#chip');
  if (!c) { el.hidden = true; return; }
  el.hidden = false;
  const tm = c.state === 'live' ? `<span class="tm live"><i></i>${esc(t('live'))}</span>` : `<span class="tm" data-left>${mmss(c.left)}</span>`;
  el.innerHTML = `<span class="ic">${c.kind === 'cinema' ? IC.film : IC.masks}</span><div class="tx"><small>${esc(c.place)}</small><strong>${esc(c.title)}</strong></div>${tm}
    ${c.watching ? `<span class="key"><kbd>ALT</kbd>${esc(t('camKey'))}</span>` : ''}`;
}
function tickChip() {
  if (!CHIP || CHIP.state !== 'wait') return;
  CHIP.left = Math.max(0, (CHIP.left || 0) - 1);
  const el = $('#chip [data-left]'); if (el) el.textContent = mmss(CHIP.left);
}
function renderOverlay(o) {
  const el = $('#overlay');
  if (!o) { el.hidden = true; el.className = 'overlay'; el.innerHTML = ''; return; }
  el.hidden = false; el.className = `overlay ${o.kind}`;
  el.innerHTML = `<div class="tip"><span><kbd>⇕</kbd>${esc(t('zoom'))}</span>${o.kind === 'stage' ? `<span><kbd>⇔</kbd>${esc(t('look'))}</span>` : ''}<span><kbd>X</kbd>${esc(t('exit'))}</span></div>`;
}

// ================================================================= PAINEL DA STAFF / STAFF PANEL
function aCall(act, data) { return post('adminAct', { act, data }).then((d) => { if (d && d.venues) { S.admin = d; sync(d.now); renderAdmin(); } }); }
function stateLabel(cur) { if (!cur) return [t('idle'), '']; return cur.state === 'live' ? [t('st_live'), 'live'] : cur.state === 'wait' ? [t('st_wait'), 'wait'] : [t('st_queue'), '']; }
function venueSwitch() {
  return `<div class="seg" style="margin-bottom:.7rem;width:max-content">${Object.keys(S.admin.venues).map((v) => `<button data-av="${v}" class="${S.aVenue === v ? 'on' : ''}">${esc(vLabel(v))}</button>`).join('')}</div>`;
}
function aNow(d) {
  return `<div class="vgrid">${Object.keys(d.venues).map((venue) => {
    const V = d.venues[venue], cur = V.cur, [sl, sc] = stateLabel(cur);
    const s = cur ? showOf(venue, cur.show) : null;
    const opts = (V.shows || []).map((x) => `<option value="${esc(x.id)}">${esc(L(showOf(venue, x.id).title))}</option>`).join('');
    const oc = V.outcome ? Object.entries(V.outcome).map(([a, w]) => `${a}: ${w ? '✓' : '✗'}`).join(' · ') : '';
    const now = cur ? `<div class="nowa"><b>${esc(L(s.title))}</b><span>${cur.state === 'live' ? `${esc(t('onNow'))} · <span data-up="${cur.liveAt}">${mmss(nowS() - cur.liveAt)}</span> / ${mmss(cur.dur)}` : `${esc(t('startsIn'))} <span data-down="${cur.at}">${mmss(cur.at - nowS())}</span>`} · ${cur.sold || 0} ${esc(t('tickets'))} · ${esc(t('inside', { n: V.inside || 0 }))}</span>
      ${oc ? `<span style="display:block;margin-top:.2rem;color:#e0a24a">${esc(oc)}</span>` : ''}</div>
      <div class="acts">${cur.state === 'wait' ? `<button class="btn" data-a="startNow" data-v="${venue}">${IC.play}${esc(t('startNow'))}</button>` : ''}
      ${cur.state === 'live' ? `<button class="btn ghost" data-a="endNow" data-v="${venue}">${IC.stop}${esc(t('endNow'))}</button>` : ''}
      <button class="btn ghost danger" data-a="cancel" data-v="${venue}" data-id="${cur.id}">${IC.x}${esc(t('cancel'))}</button></div>`
      : `<div class="nowa"><span>${esc(t('noSession'))}</span></div>`;
    const q = (V.queue || []).map((x, i) => `<div class="rowi"><div class="nm"><strong>${i + 2}. ${esc(L(showOf(venue, x.show).title))}</strong><span>${x.sold || 0} ${esc(t('tickets'))} · ${esc(x.by || '')}</span></div>
      <button class="btn ghost danger sq" data-a="cancel" data-v="${venue}" data-id="${x.id}">${IC.x}</button></div>`).join('');
    return `<div class="card"><div class="ch"><span class="sticker">${venueIcon(venue)}</span><strong>${esc(vLabel(venue))}</strong><span class="badge ${sc}">${sc ? '<i></i>' : ''}${esc(sl)}</span></div>${now}
      <h3>${esc(t('programme'))}</h3><div class="rlist">${q || `<div class="hint">${esc(t('noneYet'))}</div>`}</div>
      <div class="open"><select data-sel="${venue}">${opts}</select><button class="btn" data-a="schedule" data-v="${venue}">${IC.clock}${esc(t('open3'))}</button>
      ${cur ? '' : `<button class="btn ghost sq" data-a="startNow" data-v="${venue}" data-pick="1">${IC.play}</button>`}</div></div>`;
  }).join('')}</div>`;
}
function aPoints(d) {
  const venue = S.aVenue;
  const kinds = Object.entries(S.cat?.points || {}).filter(([, p]) => !p.venue || p.venue === venue).sort((a, b) => a[1].order - b[1].order);
  if (!kinds.find(([k]) => k === S.nk)) S.nk = kinds[0][0];
  const cur = S.cat.points[S.nk] || {};
  const builder = `<div class="builder"><small>${esc(t('newPoint'))} · ${esc(vLabel(venue))}</small>
    <div class="kinds" style="margin-top:.5rem">${kinds.map(([k, p]) => `<button class="kind ${S.nk === k ? 'on' : ''} ${p.illegal ? 'ill' : ''}" data-nk="${k}">${KIC[k] ? KIC[k].replace('<svg', '<svg style="width:.85rem;height:.85rem"') : ''}${esc(t('kind_' + k))}${p.illegal ? '<i class="dot"></i>' : ''}</button>`).join('')}</div>
    <div class="bot">${cur.npc ? `<div class="seg"><button data-nm="npc" class="${S.nmode === 'npc' ? 'on' : ''}">${esc(t('m_npc'))}</button><button data-nm="ponto" class="${S.nmode === 'ponto' ? 'on' : ''}">${esc(t('m_ponto'))}</button></div>` : '<span></span>'}
    <button class="btn" data-padd>${IC.pin}${esc(t('markHere'))}</button></div>
    ${S.nk === 'porta' ? `<p class="hint">${esc(t('doorHelp'))}</p>` : ''}</div>`;
  const pts = (d.points || []).filter((p) => p.venue === venue).sort((a, b) => (S.cat.points[a.kind]?.order || 9) - (S.cat.points[b.kind]?.order || 9) || a.id - b.id);
  const rows = pts.map((p) => {
    const pk = S.cat.points[p.kind] || {};
    const c = `${Number(p.x).toFixed(1)}, ${Number(p.y).toFixed(1)}, ${Number(p.z).toFixed(1)}`;
    const extra = p.kind === 'porta' ? (p.tx != null ? ` · ${esc(t('target'))}: ${Number(p.tx).toFixed(1)}, ${Number(p.ty).toFixed(1)}, ${Number(p.tz).toFixed(1)}` : ` · <span class="warn">${esc(t('noTarget'))}</span>`) : '';
    return `<div class="rowi"><span class="id ${pk.illegal ? 'ill' : ''}">${p.id}</span>
      <div class="nm"><strong>${esc(t('kind_' + p.kind))}${pk.illegal ? `<span class="pill">${esc(t('hidden'))}</span>` : ''}${p.mode === 'npc' ? `<span class="pill">${esc(t('m_npc'))}</span>` : ''}</strong><span>${c}${extra}</span></div>
      <div class="tools">
        ${p.kind === 'plateia' ? `<div class="range"><input type="range" min="4" max="40" step="1" value="${p.r || 12}" data-prad="${p.id}"><b>${Math.round(p.r || 12)} m</b></div>` : ''}
        ${p.kind === 'porta' ? `<button class="btn ghost" data-pa="pointTarget" data-id="${p.id}">${IC.door}${esc(t('setTarget'))}</button>` : ''}
        ${pk.npc ? `<button class="btn ghost sq" title="${esc(t('modeL'))}" data-pa="pointMode" data-id="${p.id}">${IC.eye}</button>` : ''}
        ${!pk.illegal && p.kind !== 'plateia' ? `<span class="toggle ${p.blip ? 'on' : ''}" title="${esc(t('blip'))}" data-pa="pointBlip" data-id="${p.id}"><i></i></span>` : ''}
        <button class="btn ghost sq" title="${esc(t('move'))}" data-pa="pointMove" data-id="${p.id}">${IC.move}</button>
        <button class="btn ghost sq" title="${esc(t('goTo'))}" data-goto="${p.x},${p.y},${p.z}">${IC.go}</button>
        ${p.kind === 'porta' && p.tx != null ? `<button class="btn ghost sq" title="${esc(t('target'))}" data-goto="${p.tx},${p.ty},${p.tz}">${IC.door}</button>` : ''}
        <button class="btn ghost danger ${S.sure === p.id ? '' : 'sq'}" data-pdel="${p.id}">${IC.trash}${S.sure === p.id ? esc(t('sure')) : ''}</button></div></div>`;
  }).join('');
  return venueSwitch() + builder + `<h3>${esc(t('pointsOf'))}</h3><div class="rlist">${rows || `<p class="hint">${esc(t('noPoints'))}</p>`}</div>`;
}
function aBill(d) {
  const V = d.venues[S.aVenue];
  return venueSwitch() + `<div class="rlist">${(V.shows || []).map((x) => { const s = showOf(S.aVenue, x.id); return `<div class="rowi ${x.on ? '' : 'off'}">
    <span class="toggle ${x.on ? 'on' : ''}" data-a="toggle" data-v="${S.aVenue}" data-show="${x.id}"><i></i></span>
    <div class="nm"><strong>${esc(L(s.title))}</strong><span>${esc(x.on ? t('on') : t('off'))} · ${mins(x.dur)} ${esc(t('min'))} · ${esc(t('base', { p: fmt(x.base) }))}</span></div>
    <label class="money"><span>${esc(S.cat?.money || '$')}</span><input type="number" step="0.10" min="0" value="${Number(x.price).toFixed(2)}" data-price="${x.id}"></label></div>`; }).join('')}</div>`;
}
function aSnacks(d) {
  return `<div class="rlist">${(d.snacks || []).map((x) => { const it = itemOf(x.item); return `<div class="rowi"><div class="nm"><strong>${esc(L(it.label))}</strong><span>${esc(x.item)} · ${esc(t('base', { p: fmt(x.base) }))}</span></div>
    <label class="money"><span>${esc(S.cat?.money || '$')}</span><input type="number" step="0.10" min="0" value="${Number(x.price).toFixed(2)}" data-sprice="${x.item}"></label></div>`; }).join('')}</div>`;
}
const rng = (k, min, max, step, val, unit, lb, h, show) => `<div class="field"><div class="lb"><strong>${esc(lb)}</strong><span>${esc(h || '')}</span></div>
  <div class="range"><input type="range" min="${min}" max="${max}" step="${step}" value="${val}" data-set="${k}" data-unit="${unit}" ${show ? `data-show="${show}"` : ''}><b>${show === 'pct' ? Math.round(val * 100) + '%' : val + unit}</b></div></div>`;
const tog = (s, k, lb, h) => `<div class="field"><div class="lb"><strong>${esc(lb)}</strong><span>${esc(h)}</span></div><span class="toggle ${s[k] ? 'on' : ''}" data-tog="${k}"><i></i></span></div>`;
function aSet(d) {
  const s = d.set;
  return `<div class="rlist">${rng('delay', 30, 900, 10, s.delay, ' s', t('s_delay'), t('s_delayH'))}${rng('intermission', 10, 600, 10, s.intermission, ' s', t('s_inter'), t('s_interH'))}
    ${rng('maxQueue', 0, 10, 1, s.maxQueue, '', t('s_queue'), t('s_queueH'))}${tog(s, 'lateEntry', t('s_late'), t('s_lateH'))}${tog(s, 'announce', t('s_ann'), t('s_annH'))}${tog(s, 'stageSets', t('s_sets'), t('s_setsH'))}</div>
    <div class="acts" style="margin-top:.8rem"><button class="btn ghost danger" data-a="resetAll">${esc(t('resetAll'))}</button></div>`;
}
function aIll(d) {
  const s = d.set, bs = d.betSum || {};
  const inn = Number(bs.inn || 0), out = Number(bs.outt || 0);
  const code = (k, v) => `<div class="field"><div class="lb"><strong>${esc(t('il_code', { v: vLabel(v) }))}</strong><span>${esc(t('il_codeH'))}</span></div><input type="text" maxlength="60" value="${esc(s[k] || '')}" data-code="${k}"></div>`;
  const bets = (d.bets || []).map((b) => `<tr><td>${esc(b.name)}</td><td><b>${esc(L(showOf('teatro', b.showid).title))}</b></td><td>${esc(b.pick === 'win' ? t('yes') : t('no'))}</td><td class="r">${fmt(b.amount)}</td><td class="r">${esc(t('b_' + b.state))}</td></tr>`).join('');
  return `<div class="redbox">${t('il_box')}</div>
    <div class="kpis">${`<div class="kpi red"><small>${esc(t('il_in'))}</small><b>${fmt(inn)}</b></div><div class="kpi"><small>${esc(t('il_out'))}</small><b>${fmt(out)}</b></div><div class="kpi inv"><small>${esc(t('il_house'))}</small><b>${fmt(inn - out)}</b></div><div class="kpi"><small>${esc(t('il_win'))}</small><b>${Math.round((s.winChance || 0) * 100)}%</b></div>`}</div>
    <div class="rlist">${tog(s, 'illegal', t('il_on'), t('il_onH'))}${code('codeTeatro', 'teatro')}${code('codeCinema', 'cinema')}
    ${rng('winChance', 0.1, 0.9, 0.01, s.winChance, '', t('il_win'), '', 'pct')}${rng('betMax', 5, 300, 5, s.betMax, ' $', t('il_max'), '')}
    ${rng('alertBet', 0, 0.5, 0.01, s.alertBet, '', t('il_alertB'), '', 'pct')}${rng('alertDrop', 0, 0.5, 0.01, s.alertDrop, '', t('il_alertD'), '', 'pct')}</div>
    <h3>${esc(t('lastBets'))}</h3>${bets ? `<table class="sales">${bets}</table>` : `<p class="hint">${esc(t('none'))}</p>`}`;
}
function aSales(d) {
  const sl = d.sales || {}, day = sl.day || [], week = sl.week || [];
  const sum = (arr, venue, f) => arr.filter((r) => !venue || r.venue === venue).reduce((a, r) => a + Number(r[f] || 0), 0);
  const isTicket = (r) => !(S.cat?.items?.[r.item]);
  const kp = (lb, v, inv) => `<div class="kpi ${inv ? 'inv' : ''}"><small>${esc(lb)}</small><b>${v}</b></div>`;
  const name = (r) => (S.cat?.items?.[r.item] ? L(S.cat.items[r.item].label) : L(showOf(r.venue, r.item).title));
  return `<div class="kpis">${kp(t('day'), fmt(sum(day, null, 't')), true)}${kp(`${t('day')} · ${t('tickets')}`, sum(day.filter(isTicket), null, 'q'))}
    ${kp(`${vLabel('teatro')} · ${t('week')}`, fmt(sum(week, 'teatro', 't')))}${kp(`${vLabel('cinema')} · ${t('week')}`, fmt(sum(week, 'cinema', 't')))}</div>
    <h3>${esc(t('day'))}</h3>${day.length ? `<table class="sales"><tr><th>${esc(t('what'))}</th><th class="r">Qtd</th><th class="r">${esc(t('total'))}</th></tr>
      ${day.map((r) => `<tr><td><b>${esc(name(r))}</b></td><td class="r">${r.q}</td><td class="r">${fmt(r.t)}</td></tr>`).join('')}</table>` : `<p class="hint">${esc(t('none'))}</p>`}
    <h3>${esc(t('lastSales'))}</h3>${(sl.last || []).length ? `<table class="sales"><tr><th>${esc(t('who'))}</th><th>${esc(t('what'))}</th><th class="r">Qtd</th><th class="r">${esc(t('total'))}</th></tr>
      ${sl.last.map((r) => `<tr><td>${esc(r.name)}</td><td><b>${esc(name(r))}</b></td><td class="r">${r.qty}</td><td class="r">${fmt(r.total)}</td></tr>`).join('')}</table>` : `<p class="hint">${esc(t('none'))}</p>`}`;
}
function renderAdmin() {
  const d = S.admin; if (!d) return;
  $('#a-title').textContent = t('staffT');
  const tabs = [['now', t('a_now'), IC.play], ['points', t('a_points'), IC.pin], ['bill', t('a_bill'), IC.masks], ['snacks', t('a_snacks'), IC.popcorn], ['set', t('a_set'), IC.sliders], ['ill', t('a_ill'), IC.dice], ['sales', t('a_sales'), IC.chart]];
  $('#a-tabs').innerHTML = tabs.map(([k, l, i]) => `<button data-at="${k}" class="${S.aTab === k ? 'on' : ''}">${i}${esc(l)}</button>`).join('');
  const f = { now: aNow, points: aPoints, bill: aBill, snacks: aSnacks, set: aSet, ill: aIll, sales: aSales }[S.aTab] || aNow;
  $('#a-body').innerHTML = f(d);
}
$('#admin').addEventListener('click', (e) => {
  const at = e.target.closest('[data-at]'); if (at) { S.aTab = at.dataset.at; S.sure = null; return renderAdmin(); }
  const av = e.target.closest('[data-av]'); if (av) { S.aVenue = av.dataset.av; S.sure = null; return renderAdmin(); }
  const nk = e.target.closest('[data-nk]'); if (nk) { S.nk = nk.dataset.nk; return renderAdmin(); }
  const nm = e.target.closest('[data-nm]'); if (nm) { S.nmode = nm.dataset.nm; return renderAdmin(); }
  if (e.target.closest('[data-padd]')) return aCall('pointAdd', { venue: S.aVenue, kind: S.nk, mode: S.cat.points[S.nk]?.npc ? S.nmode : 'ponto' });
  const pa = e.target.closest('[data-pa]'); if (pa) return aCall(pa.dataset.pa, { id: Number(pa.dataset.id) });
  const pd = e.target.closest('[data-pdel]');
  if (pd) { const id = Number(pd.dataset.pdel); if (S.sure === id) { S.sure = null; return aCall('pointDel', { id }); } S.sure = id; return renderAdmin(); }
  const go = e.target.closest('[data-goto]'); if (go) { const [x, y, z] = go.dataset.goto.split(','); post('adminGoto', { x, y, z }); S.open = null; $('#admin').hidden = true; return; }
  const tg = e.target.closest('[data-tog]'); if (tg) return aCall('set', { key: tg.dataset.tog, value: !tg.classList.contains('on') });
  const a = e.target.closest('[data-a]');
  if (a) {
    const venue = a.dataset.v, data = { venue, id: a.dataset.id, show: a.dataset.show };
    if (a.dataset.a === 'schedule' || a.dataset.pick) data.show = $(`[data-sel="${venue}"]`)?.value;
    return aCall(a.dataset.a, data);
  }
});
$('#admin').addEventListener('change', (e) => {
  const p = e.target.closest('[data-price]'); if (p) return aCall('price', { venue: S.aVenue, show: p.dataset.price, value: Number(p.value) });
  const sp = e.target.closest('[data-sprice]'); if (sp) return aCall('snackPrice', { item: sp.dataset.sprice, value: Number(sp.value) });
  const r = e.target.closest('[data-prad]'); if (r) return aCall('pointRadius', { id: Number(r.dataset.prad), value: Number(r.value) });
  const st = e.target.closest('[data-set]'); if (st) return aCall('set', { key: st.dataset.set, value: Number(st.value) });
  const cd = e.target.closest('[data-code]'); if (cd) return aCall('set', { key: cd.dataset.code, value: cd.value });
});
$('#admin').addEventListener('input', (e) => {
  const r = e.target.closest('input[type=range]'); if (!r) return;
  const b = r.parentElement.querySelector('b'); if (!b) return;
  b.textContent = r.dataset.show === 'pct' ? `${Math.round(Number(r.value) * 100)}%` : r.dataset.prad ? `${r.value} m` : `${r.value}${r.dataset.unit ?? ''}`;
});

// ================================================================= MENSAGENS / MESSAGES
window.addEventListener('message', ({ data: m }) => {
  if (!m || !m.action) return;
  if (m.lang && m.lang !== S.lang) setLang(m.lang, false);
  const d = m.data;
  switch (m.action) {
    case 'catalog': S.cat = d; break;
    case 'mini': S.mini = d; S.special = false; S.bvenue = null; sync(d.now); $('#printer').classList.remove('on'); show('mini'); renderMini(); break;
    case 'ticket': S.ticket = d; sync(d.now); show('ticket'); renderTicket(); break;
    case 'tear': renderTear(d || null); break;
    case 'admin': S.admin = d.d; sync(d.d.now); show('admin'); renderAdmin(); break;
    case 'chip': CHIP = d || null; renderChip(); break;
    case 'overlay': renderOverlay(d); break;
  }
});
setLang('pt', false);
// marcar com prévia: some a tela enquanto a câmera livre está aberta / hide while placing
window.addEventListener('message', (e) => { const m = e.data || {}; if (m.action === 'gardenPlace') document.body.style.visibility = m.data ? 'hidden' : ''; });
