// ============================================================================
//  Garden-Jogos · tela (NUI): mesa, cartas, fichas, pedras, dados, janelas e painel da staff
// ============================================================================
(() => {
const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'Garden-Jogos';
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => ({}));
const $ = (s) => document.querySelector(s);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const arr = (x) => (Array.isArray(x) ? x : (x && typeof x === 'object' ? Object.keys(x).sort((a, b) => a - b).map((k) => x[k]) : []));

let lang = 'pt';
const TX = {
  pt: {
    poker: 'Pôquer', blackjack: 'Vinte-e-um', domino: 'Dominó', dice: 'Dados do Mentiroso',
    pokerSub: "Texas Hold'em", blackjackSub: 'Contra a Casa', dominoSub: 'Duplo-seis', diceSub: 'Copos e lances',
    kick: 'Salão de jogos · Saint Denis', leave: 'Levantar', pot: 'Pote', blinds: 'Blinds', stake: 'Aposta', cash: 'Na mão', fee: 'taxa da casa',
    you: 'Você', empty: 'Lugar vago', waitNext: 'entra na próxima', ready: 'Pronto', notReady: 'Marcar pronto', readyOk: 'Pronto!',
    fold: 'Desistir', check: 'Passar', call: 'Pagar', raise: 'Aumentar', allin: 'Tudo', bet: 'Apostar', rebuy: 'Comprar fichas', minBet: 'mínimo',
    hit: 'Pedir', stand: 'Parar', double: 'Dobrar', clear: 'Tirar', deal: 'Dar as cartas',
    draw: 'Comprar', pass: 'Passar a vez', playL: 'Esquerda', playR: 'Direita', pile: 'no monte', tiles: 'pedras',
    bidBtn: 'Lançar', liar: 'Mentiroso!', of: 'de', bidOf: 'lance de', total: 'dados na mesa', onesWild: 'o 1 é curinga', yourDice: 'Seus dados (só você vê)',
    yourHand: 'Sua mão', yourTiles: 'Suas pedras', yourTurn: 'Sua vez', waitTurn: 'Vez de %s', waitPlayers: 'Esperando jogadores…', nextHand: 'Próxima mão em %ss', startIn: 'Começa em %ss',
    phase: { wait: 'Esperando a mesa encher', preflop: 'Antes do flop', flop: 'Flop', turn: 'Turn', river: 'River', show: 'Showdown', bet: 'Façam suas apostas', play: 'Rodada', dealer: 'A Casa joga', done: 'Fim da rodada', idle: 'Mesa livre', end: 'Fim da partida', reveal: 'Copos abertos' },
    house: 'A Casa', dealerTotal: 'Casa', res: { win: 'Ganhou', bj: 'Vinte-e-um!', lose: 'Perdeu', bust: 'Estourou', push: 'Empate' },
    winK: 'Vitória', winS: 'a sorte sorriu', split: 'Pote dividido', winP: '%s leva %s', truth: 'Era verdade', lie: 'Era mentira', realCount: 'Na mesa: %s × %s',
    sitT: 'Sentar à mesa', sitBtn: 'Sentar', cancel: 'Cancelar', buyIn: 'Compra de fichas', stakeSet: 'Você escolhe a aposta', stakeAccept: 'Aposta da mesa',
    seatPick: 'Escolha o lugar', running: 'Partida em andamento: você entra na próxima.', noCash: 'Você não tem dinheiro suficiente na mão.',
    rulesT: 'Regras', close: 'Fechar', cam: { mesa: 'Câmera da mesa', cima: 'De cima', ombro: 'No ombro', livre: 'Câmera do jogo' }, look: 'Segure para girar a câmera', zoomH: 'Aproximar', endL: 'Ponta esquerda', endR: 'Ponta direita', pickEnd: 'Em qual ponta?', dealerT: 'Crupiê', watching: 'Assistindo · ALT perto da mesa para parar',
    capLeft: 'A Casa ainda aceita até %s de ganho hoje', handName: 'Você tem', wonBy: 'bateu', blocked: 'fechou', abandon: 'abandono', lastDice: 'último com dados',
    adm: { title: 'Mesas de jogo', tables: 'Mesas', log: 'Registro', new: 'Nova mesa', edit: 'Editar mesa', game: 'Jogo', name: 'Nome na mesa', model: 'Modelo da mesa', existing: 'Usar a mesa que já existe no lugar',
      seats: 'Lugares', min: 'Mínimo $', max: 'Máximo $', chairs: 'Criar cadeiras', on: 'Mesa aberta', here: 'Centro aqui (onde estou)', mark: 'Marcar com a câmera livre', save: 'Salvar', del: 'Apagar', go: 'Ir', off: 'Fechar', open: 'Abrir',
      none: 'Nenhuma mesa ainda. Fique no centro da mesa e use "Centro aqui", ou marque voando com a câmera livre.', pos: 'Posição', nopos: 'Marque o centro da mesa primeiro.', portable: 'portátil', players: 'jogando', cancelEdit: 'Nova', top: 'Altura do tampo (m)', markTop: 'Marcar o tampo', topHelp: 'Já vem certo quando você mira o centro. Só mexa se as cartas ficarem flutuando ou enterradas.', s1: 'Centro da mesa', s1h: 'Mire com a garrafinha no meio do tampo e clique. Mirando numa mesa do jogo, ela gruda no centro sozinha. A roda gira a frente.', aim: 'Mirar o centro', reaim: 'Mirar de novo', topS: 'tampo', here: 'ou usar onde estou agora', s2: 'Cadeiras', s2h: 'Clique em cada cadeira da mesa (ou aperte R para achar sozinho). O jogador senta nelas, virado para o centro.', chairsAim: 'Marcar as cadeiras', rechairs: 'Editar as cadeiras', chairsN: '%s cadeiras marcadas · o jogo usa até %s', chairsBj: '%s cadeiras: 5 para jogadores + 1 do crupiê (a que a setinha da frente aponta)', noChairs: 'Nenhuma cadeira marcada: o script cria cadeiras em volta.', clearChairs: 'tirar as cadeiras marcadas', adv: 'Ajuste fino' },
  },
  en: {
    poker: 'Poker', blackjack: 'Blackjack', domino: 'Dominoes', dice: "Liar's Dice",
    pokerSub: "Texas Hold'em", blackjackSub: 'Against the House', dominoSub: 'Double-six', diceSub: 'Cups and bids',
    kick: "Card room · Saint Denis", leave: 'Stand up', pot: 'Pot', blinds: 'Blinds', stake: 'Stake', cash: 'Cash', fee: 'house fee',
    you: 'You', empty: 'Empty seat', waitNext: 'joins next hand', ready: 'Ready', notReady: 'Mark ready', readyOk: 'Ready!',
    fold: 'Fold', check: 'Check', call: 'Call', raise: 'Raise', allin: 'All-in', bet: 'Bet', rebuy: 'Buy chips', minBet: 'minimum',
    hit: 'Hit', stand: 'Stand', double: 'Double', clear: 'Clear', deal: 'Deal',
    draw: 'Draw', pass: 'Pass', playL: 'Left', playR: 'Right', pile: 'in the boneyard', tiles: 'tiles',
    bidBtn: 'Bid', liar: 'Liar!', of: 'of', bidOf: 'bid of', total: 'dice on the table', onesWild: 'ones are wild', yourDice: 'Your dice (only you see)',
    yourHand: 'Your hand', yourTiles: 'Your tiles', yourTurn: 'Your turn', waitTurn: "%s's turn", waitPlayers: 'Waiting for players…', nextHand: 'Next hand in %ss', startIn: 'Starts in %ss',
    phase: { wait: 'Waiting for players', preflop: 'Pre-flop', flop: 'Flop', turn: 'Turn', river: 'River', show: 'Showdown', bet: 'Place your bets', play: 'Round', dealer: 'House plays', done: 'Round over', idle: 'Free table', end: 'Game over', reveal: 'Cups lifted' },
    house: 'The House', dealerTotal: 'House', res: { win: 'Won', bj: 'Blackjack!', lose: 'Lost', bust: 'Bust', push: 'Push' },
    winK: 'Victory', winS: 'luck smiled', split: 'Split pot', winP: '%s takes %s', truth: 'It was true', lie: 'It was a lie', realCount: 'On the table: %s × %s',
    sitT: 'Sit at the table', sitBtn: 'Sit', cancel: 'Cancel', buyIn: 'Buy-in', stakeSet: 'You set the stake', stakeAccept: 'Table stake',
    seatPick: 'Pick a seat', running: 'Game in progress: you join the next one.', noCash: 'You do not have enough cash.',
    rulesT: 'Rules', close: 'Close', cam: { mesa: 'Table camera', cima: 'Top view', ombro: 'Shoulder', livre: 'Game camera' }, look: 'Hold to turn the camera', zoomH: 'Zoom', endL: 'Left end', endR: 'Right end', pickEnd: 'Which end?', dealerT: 'Dealer', watching: 'Watching · ALT near the table to stop',
    capLeft: 'The House still takes up to %s in winnings today', handName: 'You have', wonBy: 'domino', blocked: 'blocked', abandon: 'forfeit', lastDice: 'last with dice',
    adm: { title: 'Game tables', tables: 'Tables', log: 'Log', new: 'New table', edit: 'Edit table', game: 'Game', name: 'Table name', model: 'Table model', existing: 'Use the table already in place',
      seats: 'Seats', min: 'Minimum $', max: 'Maximum $', chairs: 'Spawn chairs', on: 'Table open', here: 'Center here (where I stand)', mark: 'Mark with free camera', save: 'Save', del: 'Delete', go: 'Go', off: 'Close', open: 'Open',
      none: 'No tables yet. Stand at the table center and use "Center here", or mark it flying with the free camera.', pos: 'Position', nopos: 'Mark the table center first.', portable: 'portable', players: 'playing', cancelEdit: 'New', top: 'Table top height (m)', markTop: 'Mark the top', topHelp: 'Set automatically when you aim the center. Only change it if cards float or sink.', s1: 'Table center', s1h: 'Aim the bottle at the middle of the table top and click. Aiming at a game table, it sticks to its center. The wheel turns the front.', aim: 'Aim the center', reaim: 'Aim again', topS: 'top', here: 'or use where I stand', s2: 'Chairs', s2h: 'Click each chair at the table (or press R to find them). Players sit on them, facing the center.', chairsAim: 'Mark the chairs', rechairs: 'Edit chairs', chairsN: '%s chairs marked · the game uses up to %s', chairsBj: '%s chairs: 5 for players + 1 for the dealer (where the front arrow points)', noChairs: 'No chairs marked: the script spawns chairs around.', clearChairs: 'clear marked chairs', adv: 'Fine tuning' },
  },
};
const t = (k) => k.split('.').reduce((o, p) => (o ? o[p] : undefined), TX[lang]) ?? k.split('.').reduce((o, p) => (o ? o[p] : undefined), TX.pt) ?? k;
const f = (s, ...a) => a.reduce((x, v) => x.replace('%s', v), s);
const money = (v) => '$' + (Number(v) || 0).toFixed(2).replace('.', lang === 'pt' ? ',' : '.');

// ------------------------------------------------------------------ ícones
const IC = {
  poker: '<svg viewBox="0 0 24 24"><rect x="4" y="3" width="11" height="15" rx="2"/><path d="M9 21h9a2 2 0 0 0 2-2V8"/><path d="M9.5 8.5c-1.5 1.2-2 2.2-1 3.2.8.8 1.8.3 2-.5.2.8 1.2 1.3 2 .5 1-1 .5-2-1-3.2l-1-.9z"/></svg>',
  blackjack: '<svg viewBox="0 0 24 24"><rect x="3" y="5" width="10" height="14" rx="2" transform="rotate(-8 8 12)"/><rect x="11" y="5" width="10" height="14" rx="2" transform="rotate(8 16 12)"/><path d="M16 10v4M14.5 12h3"/></svg>',
  domino: '<svg viewBox="0 0 24 24"><rect x="7" y="2" width="10" height="20" rx="2"/><path d="M7 12h10"/><circle cx="10" cy="6" r=".6"/><circle cx="14" cy="8" r=".6"/><circle cx="12" cy="17" r=".6"/></svg>',
  dice: '<svg viewBox="0 0 24 24"><rect x="3" y="3" width="13" height="13" rx="2.5"/><path d="M8 21h10a3 3 0 0 0 3-3V8"/><circle cx="7" cy="7" r=".7"/><circle cx="12" cy="12" r=".7"/><circle cx="9.5" cy="9.5" r=".7"/></svg>',
  cam: '<svg viewBox="0 0 24 24"><path d="M3 8a2 2 0 0 1 2-2h2l1.5-2h7L17 6h2a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><circle cx="12" cy="12.5" r="3.5"/></svg>',
  book: '<svg viewBox="0 0 24 24"><path d="M4 4h6a3 3 0 0 1 3 3v13a2 2 0 0 0-2-2H4z"/><path d="M20 4h-6a3 3 0 0 0-3 3v13a2 2 0 0 1 2-2h7z"/></svg>',
  out: '<svg viewBox="0 0 24 24"><path d="M10 4H5v16h5"/><path d="M15 8l4 4-4 4M19 12H9"/></svg>',
  target: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/><path d="M12 1v4M12 19v4M1 12h4M19 12h4"/></svg>',
  chair: '<svg viewBox="0 0 24 24"><path d="M7 3h10v8H7z"/><path d="M5 11h14v3H5z"/><path d="M7 14v7M17 14v7"/></svg>',
  sliders: '<svg viewBox="0 0 24 24"><path d="M4 6h10M18 6h2M4 12h4M12 12h8M4 18h12M20 18h0"/><circle cx="16" cy="6" r="2"/><circle cx="10" cy="12" r="2"/><circle cx="18" cy="18" r="2"/></svg>',
  pin: '<svg viewBox="0 0 24 24"><path d="M12 21s-6-5.5-6-11a6 6 0 0 1 12 0c0 5.5-6 11-6 11z"/><circle cx="12" cy="10" r="2"/></svg>',
};
const SUIT = {
  s: '<svg viewBox="0 0 24 24"><path d="M12 2C9 6 4 9 4 13a4 4 0 0 0 7 2.6V18l-2 3h6l-2-3v-2.4A4 4 0 0 0 20 13c0-4-5-7-8-11z"/></svg>',
  h: '<svg viewBox="0 0 24 24"><path d="M12 21C6 16 2 12.5 2 8.5A4.5 4.5 0 0 1 12 6a4.5 4.5 0 0 1 10 2.5C22 12.5 18 16 12 21z"/></svg>',
  d: '<svg viewBox="0 0 24 24"><path d="M12 2l7 10-7 10-7-10z"/></svg>',
  c: '<svg viewBox="0 0 24 24"><circle cx="12" cy="7" r="4"/><circle cx="7" cy="13" r="4"/><circle cx="17" cy="13" r="4"/><path d="M11 13h2v5l2 3H9l2-3z"/></svg>',
};
const RANK = { T: '10', J: 'J', Q: 'Q', K: 'K', A: 'A' };

// ------------------------------------------------------------------ peças visuais
function cardHTML(c, opt = {}) {
  if (!c || c === 'back' || c === 2) return `<div class="pcard down ${opt.cls || ''}" style="${opt.style || ''}"><div class="in"><div class="f"></div><div class="b"></div></div></div>`;
  const r = RANK[c[0]] || c[0], s = c[1];
  const red = s === 'h' || s === 'd';
  const face = 'JQK'.includes(c[0]) ? `<span class="face">${r}</span>` : SUIT[s];
  return `<div class="pcard ${opt.cls || ''}" style="${opt.style || ''}"><div class="in"><div class="f ${red ? 'red' : ''}">
    <div class="ix">${r}${SUIT[s]}</div><div class="pip">${face}</div><div class="ix r">${r}${SUIT[s]}</div></div><div class="b"></div></div></div>`;
}
const PIPS = { 0: [], 1: [5], 2: [1, 9], 3: [1, 5, 9], 4: [1, 3, 7, 9], 5: [1, 3, 5, 7, 9], 6: [1, 3, 4, 6, 7, 9] };
const pipsHTML = (n, cls = '') => { let h = ''; for (let i = 1; i <= 9; i++) h += PIPS[n].includes(i) ? `<i class="dot ${cls}"></i>` : '<i></i>'; return h; };
function tileHTML(a, b, opt = {}) {
  if (opt.back) return `<div class="tile back ${opt.cls || ''}" style="${opt.style || ''}"><div class="half"></div><div class="half"></div></div>`;
  return `<div class="tile ${opt.h ? 'h' : ''} ${opt.cls || ''}" style="${opt.style || ''}" ${opt.attr || ''}><div class="half">${pipsHTML(a)}</div><div class="half">${pipsHTML(b)}</div></div>`;
}
const dieHTML = (n, cls = '') => `<div class="die ${n === 1 ? 'one' : ''} ${cls}">${pipsHTML(n)}</div>`;
function chipsHTML(v) {
  const n = Math.max(1, Math.min(6, Math.round(Math.log2((v || 0) * 4 + 1))));
  let h = '<div class="stack">';
  for (let i = 0; i < n; i++) h += `<i class="chip c${(i % 4) + 1}" style="top:${(n - i) * -3 + 14}px"></i>`;
  return h + '</div>';
}

// ------------------------------------------------------------------ sons (sintetizados, baixinho)
let AC;
function snd(kind) {
  if (NATIVE) return;
  try {
    AC = AC || new (window.AudioContext || window.webkitAudioContext)();
    const now = AC.currentTime;
    const noise = (dur, freq, gain, q = 1) => {
      const len = Math.floor(AC.sampleRate * dur);
      const buf = AC.createBuffer(1, len, AC.sampleRate);
      const d = buf.getChannelData(0);
      for (let i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / len, 3);
      const src = AC.createBufferSource(); src.buffer = buf;
      const bp = AC.createBiquadFilter(); bp.type = 'bandpass'; bp.frequency.value = freq; bp.Q.value = q;
      const g = AC.createGain(); g.gain.value = gain;
      src.connect(bp).connect(g).connect(AC.destination); src.start(now);
    };
    const tone = (fr, dur, gain, at = 0) => {
      const o = AC.createOscillator(); o.type = 'sine'; o.frequency.value = fr;
      const g = AC.createGain(); g.gain.setValueAtTime(0, now + at); g.gain.linearRampToValueAtTime(gain, now + at + 0.02); g.gain.exponentialRampToValueAtTime(0.0001, now + at + dur);
      o.connect(g).connect(AC.destination); o.start(now + at); o.stop(now + at + dur + 0.05);
    };
    if (kind === 'card') noise(0.08, 2600, 0.09, 0.8);
    else if (kind === 'chip') { noise(0.05, 5200, 0.07, 6); setTimeout(() => noise(0.04, 4600, 0.05, 6), 60); }
    else if (kind === 'tile') noise(0.07, 1500, 0.12, 2);
    else if (kind === 'dice') { for (let i = 0; i < 5; i++) setTimeout(() => noise(0.04, 1800 + Math.random() * 900, 0.06, 3), i * 70); }
    else if (kind === 'knock') { noise(0.06, 300, 0.2, 2); setTimeout(() => noise(0.06, 300, 0.18, 2), 140); }
    else if (kind === 'win') { tone(523, 0.5, 0.04); tone(659, 0.5, 0.035, 0.12); tone(784, 0.8, 0.03, 0.24); }
    else if (kind === 'turn') tone(880, 0.25, 0.025);
  } catch (e) {}
}

// ------------------------------------------------------------------ estado
let V = null, SEAT = null, CAM = 'mesa', WATCH = false, NATIVE = false;
const CAMS = ['mesa', 'cima', 'ombro', 'livre'];
let ANC = { c: null, tags: [], dealer: null };
const seen = new Set();          // cartas/pedras que já apareceram (para animar só as novas)
let ui = { raise: null, bidQ: 1, bidF: 2, tileSel: null, stakeVal: null };
let tickT = null, lastTurn = null;

const gameName = (g) => t(g);
const setHTML = (el, h) => { if (el && el._h !== h) { el._h = h; el.innerHTML = h; } };
const myIdx = () => (SEAT ? SEAT - 1 : null);

// ------------------------------------------------------------------ cabeçalho
function renderBar() {
  const g = V.game;
  $('#gIcon').innerHTML = IC[g];
  $('#gKick').textContent = V.label || '';
  $('#gName').textContent = gameName(g);
  const pills = [];
  if (g === 'poker') pills.push(`<span class="pill"><i>${t('blinds')}</i><b>${money(V.blinds[0])} / ${money(V.blinds[1])}</b></span>`);
  if (g === 'blackjack') pills.push(`<span class="pill"><i>${t('bet')}</i><b>${money(V.min)} – ${money(V.max)}</b></span>`);
  if (g === 'domino' || g === 'dice') pills.push(`<span class="pill"><i>${t('stake')}</i><b>${money(V.stake)}</b></span>`);
  if (V.me && V.me.cash !== undefined) pills.push(`<span class="pill gold"><i>${t('cash')}</i><b>${money(V.me.cash)}</b></span>`);
  setHTML($('#gInfo'), pills.join(''));
  $('#camName').textContent = WATCH ? '' : t('cam.' + CAM);
  $('#bCam').innerHTML = IC.cam; $('#bCam').title = t('cam.' + CAM); $('#bCam').hidden = WATCH;
  $('#bRules').innerHTML = IC.book;
  $('#bLang').textContent = lang.toUpperCase();
  $('#bLeave').innerHTML = IC.out + t('leave');
  $('#bLeave').hidden = WATCH;
  $('#hint').innerHTML = WATCH ? '' : `<span><kbd>${lang === 'pt' ? 'BOTÃO DIREITO' : 'RIGHT MOUSE'}</kbd>${t('look')}</span><span><kbd>${lang === 'pt' ? 'RODINHA' : 'WHEEL'}</kbd>${t('zoomH')}</span>`;
}

// ------------------------------------------------------------------ lugares
function renderSeats() {
  const n = V.players.length;
  const SD = arr(V.seatsData);
  let h = '';
  for (let i = 0; i < n; i++) {
    const p = V.players[i], sd = SD[i];
    const turn = V.toAct === i + 1;
    const me = p && p.me;
    let sub = '', tag = '', extra = '';
    if (!p) { h += `<div class="anch up seat empty" data-seat="${i + 1}"><div class="who"><div class="av">${i + 1}</div><div><div class="nm">${t('empty')}</div></div></div><div class="stem"></div></div>`; continue; }
    if (V.game === 'poker' && sd) {
      sub = `<div class="sub">${money(sd.stack)}</div>`;
      if (sd.folded && sd.last === 'fold') tag = `<span class="tag fold">${t('fold')}</span>`;
      else if (sd.allin) tag = `<span class="tag allin">${t('allin')}</span>`;
      else if (sd.last && sd.last !== 'sb' && sd.last !== 'bb') tag = `<span class="tag">${t(sd.last)}</span>`;
      if (sd.wait) sub = `<div class="sub m">${t('waitNext')}</div>`;
      if (Array.isArray(sd.cards) && sd.cards.length) extra += `<div class="hand small">${sd.cards.map((c) => cardHTML(c, { cls: isWinCard(c) ? 'win' : '' })).join('')}</div>`;
      if (sd.bet > 0) extra += `<span class="betchips">${money(sd.bet)}</span>`;
      if (V.button === i + 1) tag += `<span class="dealer">D</span>`;
    } else if (V.game === 'blackjack' && sd) {
      const cards = arr(sd.cards);
      sub = sd.bet > 0 ? `<div class="sub">${money(sd.bet)}</div>` : `<div class="sub m">${t('bet')}…</div>`;
      if (sd.result) tag = `<span class="tag ${sd.result === 'win' || sd.result === 'bj' ? 'win' : 'fold'}">${t('res.' + sd.result)}</span>`;
      if (cards.length) extra += `<span class="total ${sd.total > 21 ? 'bust' : (sd.total === 21 && cards.length === 2 ? 'bj' : '')}">${sd.total}</span>`;
    } else if (V.game === 'domino' && sd) {
      sub = sd.inGame ? `<div class="sub m">${sd.tiles} ${t('tiles')}</div>` : `<div class="sub m">${sd.ready ? t('readyOk') : '…'}</div>`;
      if (!sd.inGame && sd.ready) tag = `<span class="tag win">${t('ready')}</span>`;
    } else if (V.game === 'dice' && sd) {
      sub = sd.inGame ? `<div class="sub m">${sd.count} ${lang === 'pt' ? 'dados' : 'dice'}</div>` : `<div class="sub m">${sd.ready ? t('readyOk') : '…'}</div>`;
      if (V.bidder === i + 1 && V.bid) tag = `<span class="tag">${V.bid.q}× ${V.bid.f}</span>`;
      if (!sd.inGame && sd.ready) tag = `<span class="tag win">${t('ready')}</span>`;
      if (V.phase === 'reveal' && V.reveal) {
        const hd = arr(V.reveal.hands)[i];
        if (hd) extra = `<div class="hand">${arr(hd).map((d) => dieHTML(d, 'sm' + ((d === V.reveal.bid.f || (V.onesWild && d === 1 && V.reveal.bid.f !== 1)) ? ' hit' : ''))).join('')}</div>`;
        if (V.reveal.loser === i + 1) tag = `<span class="tag fold">−1</span>`;
      }
    }
    const pct = turn && V.turn ? Math.max(0, Math.min(100, (V.left / V.turn) * 100)) : 0;
    h += `<div class="anch up seat ${me ? 'me' : ''} ${turn ? 'turn' : ''}" data-seat="${i + 1}">
      ${extra ? `<div class="extra">${extra}</div>` : ''}
      <div class="who">${tag}<div class="av">${turn ? `<i class="ring" style="--p:${pct}"></i>` : ''}${esc((p.name || '?')[0])}</div><div><div class="nm">${me ? t('you') : esc(p.name)}</div>${sub}${p.bot ? `<i class="npc">${lang === 'pt' ? 'Morador' : 'Local'}</i>` : ''}</div></div><div class="stem"></div></div>`;
  }
  setHTML($('#seats'), h);
  // crupiê do vinte-e-um
  const dt = $('#dealerTag');
  if (V.game === 'blackjack') {
    const d = arr(V.dealer);
    dt.hidden = false;
    setHTML(dt, `<div class="seat"><div class="who"><div class="av">${IC.blackjack}</div><div><div class="nm">${t('house')}</div><div class="sub">${d.length ? V.dealerTotal : t('phase.' + V.phase)}</div></div></div><div class="stem"></div></div>`);
  } else dt.hidden = true;
  applyAnchors();
}

// posição na tela (vem do jogo a cada quadro em que a câmera mexe)
function place(el, a) {
  if (!el) return;
  if (!a || a[3] !== 1) { el.classList.add('off'); return; }
  el.classList.remove('off');
  // nunca sai da tela: se o ponto ficar na beirada, a plaquinha encosta na borda
  const x = Math.max(0.12, Math.min(0.76, a[0])), y = Math.max(0.16, Math.min(0.78, a[1]));
  el.style.setProperty('--x', x); el.style.setProperty('--y', y); el.style.setProperty('--s', a[2]);
}
function applyAnchors() {
  place($('#plate'), ANC.c);
  document.querySelectorAll('#seats .seat[data-seat]').forEach((el) => place(el, ANC.tags[Number(el.dataset.seat) - 1]));
  place($('#dealerTag'), ANC.dealer);
}

// marca o que é novo para animar
function newKey(k) { if (seen.has(k)) return ''; seen.add(k); return 'deal'; }
function fresh(k) { if (seen.has(k)) return false; seen.add(k); return true; }

// ------------------------------------------------------------------ painel do meio (preso no centro da mesa)
function renderPlate() {
  const g = V.game;
  let h = '';
  const phase = t('phase.' + V.phase);
  if (g === 'poker') {
    const b = arr(V.board);
    let cards = '';
    for (let k = 0; k < 5; k++) cards += b[k] ? cardHTML(b[k], { cls: newKey('board' + b[k]) + (isWinCard(b[k]) ? ' win' : '') }) : '<div class="pcard slot"><div class="in"><div class="f" style="background:none;border:1px dashed rgba(255, 255, 255, .45)"></div></div></div>';
    h = `<div class="plate"><div class="phase">${phase}${V.next !== undefined && V.next !== null && V.phase === 'show' ? ' · ' + f(t('nextHand'), V.next) : ''}</div>
      <div class="board">${cards}</div><div class="pot"><small>${t('pot')}</small><b>${money(V.pot)}</b></div></div>`;
  } else if (g === 'blackjack') {
    h = `<div class="plate"><div class="phase">${phase}</div>${V.phase === 'bet' ? `<div class="k">${f(t('startIn'), V.left)}</div>` : ''}</div>`;
  } else if (g === 'domino') {
    const line = arr(V.line);
    h = `<div class="plate"><div class="phase">${phase}${V.startIn !== undefined && V.startIn !== null ? ' · ' + f(t('startIn'), V.startIn) : ''}</div>
      ${line.length ? `<div class="ends"><span>${t('endL')}</span><b>${V.L}</b><span style="opacity:.4">|</span><b>${V.R}</b><span>${t('endR')}</span></div>` : ''}
      <div class="k">${V.pile} ${t('pile')}${V.pot ? ' · ' + t('pot') + ' ' + money(V.pot) : ''}</div></div>`;
  } else if (g === 'dice') {
    let mid = '';
    if (V.phase === 'reveal' && V.reveal) {
      const r = V.reveal;
      mid = `<div class="bid">${dieHTML(r.bid.f)}<div><small>${t('bidOf')} ${esc(V.players[r.bidder - 1] ? V.players[r.bidder - 1].name : '')}</small><b>${r.bid.q} ×</b></div></div>
        <div class="reveal"><div class="verdict ${r.truth ? 'yes' : 'no'}">${r.truth ? t('truth') : t('lie')}</div><div class="phase">${f(t('realCount'), r.real, r.bid.f)}</div></div>`;
    } else if (V.bid) {
      mid = `<div class="bid">${dieHTML(V.bid.f)}<div><small>${t('bidOf')} ${esc(V.players[V.bidder - 1] ? V.players[V.bidder - 1].name : '')}</small><b>${V.bid.q} ×</b></div></div>`;
    }
    h = `<div class="plate"><div class="phase">${phase}${V.startIn !== undefined && V.startIn !== null ? ' · ' + f(t('startIn'), V.startIn) : ''}</div>${mid}
      ${V.phase === 'play' ? `<div class="k">${V.total} ${t('total')}${V.onesWild ? ' · ' + t('onesWild') : ''}</div>` : ''}${V.pot ? `<div class="pot"><small>${t('pot')}</small><b>${money(V.pot)}</b></div>` : ''}</div>`;
  }
  setHTML($('#plate'), h);
  applyAnchors();
}
function isWinCard(c) {
  if (!V.results || V.phase !== 'show') return false;
  return arr(V.results.winners).some((w) => arr(w.best).includes(c));
}

// ------------------------------------------------------------------ sua mão e jogadas
function renderDock() {
  const d = $('#dock');
  if (WATCH || !V.me) { d.hidden = true; $('#watching').hidden = !WATCH; $('#watching').textContent = t('watching'); return; }
  $('#watching').hidden = true;
  d.hidden = false;
  const g = V.game, me = V.me;
  const myTurn = V.toAct === SEAT;
  const who = V.toAct && V.players[V.toAct - 1] ? V.players[V.toAct - 1].name : '';
  const status = myTurn ? `<b>${t('yourTurn')}</b>` : (V.toAct ? f(t('waitTurn'), esc(who)) : '');
  let h = '';
  if (g === 'poker') {
    const hand = arr(me.hand);
    h += `<div class="mine"><div class="lbl">${t('yourHand')} ${status}</div><div class="hand">${hand.length ? hand.map((c) => cardHTML(c, { cls: newKey('me' + c + V.ver) + (isWinCard(c) ? ' win' : '') })).join('') : cardHTML('back') + cardHTML('back')}</div>
      ${me.handName ? `<div class="handname">${t('handName')}: ${esc(me.handName)}</div>` : ''}</div>`;
    if (me.can) {
      const c = me.can;
      if (ui.raise === null || ui.raise < c.minTo || ui.raise > c.maxTo) ui.raise = c.minTo;
      h += `<div class="sep"></div><div class="acts">
        <button class="btn red lg" data-a="fold">${t('fold')}</button>
        ${c.check ? `<button class="btn g lg" data-a="check">${t('check')}</button>` : `<button class="btn w lg" data-a="call">${t('call')} ${money(c.call)}</button>`}
      </div>
      <div class="raise"><div class="rv"><span class="lbl">${t('raise')}</span><b id="rv">${money(ui.raise)}</b></div>
        <input type="range" id="rr" min="${c.minTo}" max="${c.maxTo}" step="0.05" value="${ui.raise}">
        <div class="quick"><button data-q="0.5">½ ${t('pot')}</button><button data-q="1">${t('pot')}</button><button data-q="max">${t('allin')}</button></div></div>
      <div class="acts"><button class="btn gold lg" data-a="raise">${t('raise')}</button></div>`;
    } else if (me.canRebuy) {
      h += `<div class="sep"></div><div class="acts"><span class="wait">${V.phase === 'wait' ? t('waitPlayers') : ''}</span><button class="btn g" data-a="rebuy">${t('rebuy')} +${money(V.min)}</button></div>`;
    } else h += `<div class="sep"></div><div class="wait">${V.toAct ? f(t('waitTurn'), esc(who)) : t('phase.' + V.phase)}</div>`;
  } else if (g === 'blackjack') {
    const sd = arr(V.seatsData)[SEAT - 1] || {};
    const cards = arr(sd.cards);
    h += `<div class="mine"><div class="lbl">${t('yourHand')} ${status}</div><div class="hand">${cards.length ? cards.map((c) => cardHTML(c)).join('') : '<span class="wait">—</span>'}</div>
      ${cards.length ? `<div class="handname">${sd.total}${sd.result ? ' · ' + t('res.' + sd.result) + (sd.won ? ' ' + money(sd.won) : '') : ''}</div>` : ''}</div>`;
    if (V.phase === 'bet') {
      h += `<div class="sep"></div><div class="mine"><div class="lbl">${t('bet')} · <b>${money(sd.bet || 0)}</b></div><div class="acts">
        ${[0.5, 1, 2, 5].map((v, k) => `<button class="chipbtn c${k + 1}" data-bet="${v}">${v < 1 ? '50¢' : v}</button>`).join('')}
        <button class="btn o" data-a="clear">${t('clear')}</button><button class="btn w lg" data-a="ready" ${sd.bet > 0 ? '' : 'disabled'}>${t('deal')}</button></div>
        <div class="note">${f(t('capLeft'), money(me.capLeft))}</div></div>`;
    } else if (me.can) {
      h += `<div class="sep"></div><div class="acts"><button class="btn w lg" data-a="hit">${t('hit')}</button><button class="btn g lg" data-a="stand">${t('stand')}</button>
        <button class="btn gold lg" data-a="double" ${me.can.double ? '' : 'disabled'}>${t('double')}</button></div>`;
    } else h += `<div class="sep"></div><div class="wait">${V.toAct ? f(t('waitTurn'), esc(who)) : t('phase.' + V.phase)}</div>`;
  } else if (g === 'domino') {
    const tiles = arr(me.tiles), pl = arr(me.playable);
    h += `<div class="mine"><div class="lbl">${t('yourTiles')} ${status}</div><div class="hand" id="myTiles">${tiles.map((tl, k) => {
      const ok = myTurn && pl[k];
      return tileHTML(tl[0], tl[1], { cls: (ok ? 'play' : (myTurn ? 'dim' : '')) + (ui.tileSel === k ? ' sel' : ''), attr: `data-tile="${k}"` });
    }).join('') || `<span class="wait">${V.phase === 'end' ? '' : '—'}</span>`}</div></div>`;
    if (V.phase === 'play' && myTurn && ui.tileSel !== null && pl[ui.tileSel]) {
      const p2 = pl[ui.tileSel];
      h += `<div class="sep"></div><div class="mine"><div class="lbl">${t('pickEnd')}</div><div class="acts">
        <button class="btn w lg" data-side="L" ${p2.L ? '' : 'disabled'}>${t('endL')} · ${V.L}</button><button class="btn w lg" data-side="R" ${p2.R ? '' : 'disabled'}>${t('endR')} · ${V.R}</button></div></div>`;
    } else if (V.phase === 'play' && myTurn) {
      h += `<div class="sep"></div><div class="acts">${me.canDraw ? `<button class="btn w lg" data-a="draw">${t('draw')}</button>` : ''}${me.canPass ? `<button class="btn g lg" data-a="pass">${t('pass')}</button>` : ''}
        ${(!me.canDraw && !me.canPass) ? `<span class="wait">${lang === 'pt' ? 'Escolha uma pedra' : 'Pick a tile'}</span>` : ''}</div>`;
    } else if (V.phase !== 'play') h += readyBtn(me);
  } else if (g === 'dice') {
    const dice = arr(me.dice);
    h += `<div class="mine"><div class="lbl">${t('yourDice')} ${status}</div><div class="hand">${dice.map((n) => dieHTML(n, fresh('d' + V.ver + n) && V.phase === 'play' ? 'roll' : '')).join('') || '<span class="wait">—</span>'}</div></div>`;
    if (V.phase === 'play' && myTurn) {
      const minQ = V.bid ? V.bid.q : 1;
      if (ui.bidQ < minQ) ui.bidQ = minQ;
      if (ui.bidQ > V.total) ui.bidQ = V.total;
      const valid = (q, fc) => !V.bid || q > V.bid.q || (q === V.bid.q && fc > V.bid.f);
      if (!valid(ui.bidQ, ui.bidF)) { for (let fc = 1; fc <= 6; fc++) if (valid(ui.bidQ, fc)) { ui.bidF = fc; break; } if (!valid(ui.bidQ, ui.bidF)) ui.bidQ = Math.min(V.total, ui.bidQ + 1); }
      h += `<div class="sep"></div><div class="mine"><div class="lbl">${t('bidBtn')}</div><div class="acts"><div class="stepper"><button data-q="-1">−</button><b>${ui.bidQ}</b><button data-q="1">+</button></div>
        <span style="font-family:Oswald;font-size:1.3rem;color:var(--muted)">×</span>
        <div class="faces">${[1, 2, 3, 4, 5, 6].map((fc) => `<button data-f="${fc}" class="${ui.bidF === fc ? 'on' : ''}" ${valid(ui.bidQ, fc) ? '' : 'disabled'}>${dieHTML(fc, 'sm')}</button>`).join('')}</div></div></div>
        <div class="acts"><button class="btn w lg" data-a="bid" ${valid(ui.bidQ, ui.bidF) ? '' : 'disabled'}>${t('bidBtn')}</button><button class="btn gold lg" data-a="liar" ${V.bid ? '' : 'disabled'}>${t('liar')}</button></div>`;
    } else if (!(V.phase === 'play' || V.phase === 'reveal')) h += readyBtn(me);
  }
  d.innerHTML = h;
  const rr = $('#rr');
  if (rr) rr.oninput = () => { ui.raise = Number(rr.value); $('#rv').textContent = money(ui.raise); };
}
function readyBtn(me) {
  return `<div class="sep"></div><div class="acts"><button class="btn ${me.ready ? 'gold' : 'w'} lg" data-a="ready">${me.ready ? t('readyOk') : t('notReady')}</button>
    <span class="note">${t('stake')}: <b>${money(V.stake)}</b></span></div>`;
}

function renderFeed() {
  const log = arr(V.log);
  $('#feed').innerHTML = log.slice(0, 5).map((l) => `<div>${esc(l)}</div>`).join('');
}

function render() {
  if (!V) return;
  renderBar(); renderSeats(); renderPlate(); renderDock();
  if (V.game === 'poker') renderFeed(); else $('#feed').innerHTML = '';
  if (V.toAct === SEAT && lastTurn !== V.ver && V.toAct) { snd('turn'); }
  lastTurn = V.toAct === SEAT ? V.ver : lastTurn;
}

// contagem regressiva local entre atualizações
function startTick() {
  clearInterval(tickT);
  tickT = setInterval(() => {
    if (!V) return;
    let changed = false;
    if (V.left > 0) { V.left -= 1; changed = true; }
    if (V.next > 0) { V.next -= 1; changed = true; }
    if (V.startIn > 0) { V.startIn -= 1; changed = true; }
    if (changed) { renderSeats(); renderPlate(); }
  }, 1000);
}

// ------------------------------------------------------------------ cliques
document.addEventListener('click', (ev) => {
  const a = ev.target.closest('[data-a]');
  if (a && V) {
    const act = a.dataset.a;
    let data = {};
    if (act === 'raise') data = { to: ui.raise };
    if (act === 'rebuy') data = { amount: V.min };
    if (act === 'bid') data = { q: ui.bidQ, f: ui.bidF };
    post('act', { act, data });
    if (act === 'raise' || act === 'call' || act === 'allin') snd('chip');
    return;
  }
  const q = ev.target.closest('[data-q]');
  if (q && V) {
    if (V.game === 'poker' && V.me && V.me.can) {
      const c = V.me.can;
      ui.raise = q.dataset.q === 'max' ? c.maxTo : Math.min(c.maxTo, Math.max(c.minTo, Math.round((c.curBet + V.pot * Number(q.dataset.q)) * 20) / 20));
      if (q.dataset.q === 'max') { post('act', { act: 'allin' }); snd('chip'); return; }
    } else if (V.game === 'dice') ui.bidQ = Math.max(1, ui.bidQ + Number(q.dataset.q));
    renderDock(); return;
  }
  const fc = ev.target.closest('[data-f]');
  if (fc && V) { ui.bidF = Number(fc.dataset.f); renderDock(); return; }
  const b = ev.target.closest('[data-bet]');
  if (b && V) { post('act', { act: 'bet', data: { amount: Number(b.dataset.bet) } }); snd('chip'); return; }
  const tl = ev.target.closest('[data-tile]');
  if (tl && V && V.me && V.toAct === SEAT) {
    const k = Number(tl.dataset.tile);
    const pl = arr(V.me.playable)[k];
    if (!pl) return;
    if (!arr(V.line).length || (pl.L && !pl.R) || (pl.R && !pl.L) || (V.L === V.R)) {
      post('act', { act: 'play', data: { tile: k + 1, side: pl.L ? 'L' : 'R' } }); ui.tileSel = null; snd('tile'); return;
    }
    ui.tileSel = ui.tileSel === k ? null : k;
    renderDock(); return;
  }
  const end = ev.target.closest('[data-side]');
  if (end && ui.tileSel !== null && !end.disabled) { post('act', { act: 'play', data: { tile: ui.tileSel + 1, side: end.dataset.side } }); ui.tileSel = null; snd('tile'); }
});
$('#bLeave').onclick = () => post('leave');
$('#bCam').onclick = () => { CAM = CAMS[(CAMS.indexOf(CAM) + 1) % CAMS.length]; post('cam', { mode: CAM }); renderBar(); };
// segurar o botão direito do mouse: solta a câmera para girar e olhar em volta (soltou, volta a tela)
document.addEventListener('contextmenu', (e) => e.preventDefault());
document.addEventListener('mousedown', (e) => {
  if (e.button !== 2 || $('#game').hidden || WATCH || !$('#join').hidden || !$('#rules').hidden) return;
  $('#game').classList.add('looking');
  post('look');
});
document.addEventListener('wheel', (e) => {
  if ($('#game').hidden || WATCH || e.target.closest('.dock, .modal')) return;
  post('zoom', { d: e.deltaY > 0 ? 1 : -1 });
}, { passive: true });
$('#bRules').onclick = () => openRules(V ? V.game : 'poker', true);
$('#bLang').onclick = () => { lang = lang === 'pt' ? 'en' : 'pt'; post('lang', { lang }); render(); };
document.addEventListener('keydown', (e) => {
  if (e.key !== 'Escape') return;
  if (!$('#rules').hidden) { $('#rules').hidden = true; if ($('#game').hidden) post('close'); return; }
  if (!$('#join').hidden) { $('#join').hidden = true; post('close'); return; }
  if (!$('#adm').hidden) { $('#adm').hidden = true; post('close'); }
});

// ------------------------------------------------------------------ efeitos da mesa
function flyChips(fromSeat) {
  const fly = $('#fly');
  const el = $(`#seats .seat[data-seat="${fromSeat}"]`), to = $('#plate');
  if (!el || !to) return;
  const r = el.getBoundingClientRect(), q = to.getBoundingClientRect();
  for (let k = 0; k < 4; k++) {
    const c = document.createElement('i');
    c.className = `chip c${(k % 4) + 1} flychip`;
    c.style.left = (r.left + r.width / 2) + 'px'; c.style.top = (r.top + r.height / 2) + 'px';
    fly.appendChild(c);
    requestAnimationFrame(() => { c.style.transform = `translate(${q.left + q.width / 2 - (r.left + r.width / 2) + (k * 6 - 9)}px, ${q.top + q.height / 2 - (r.top + r.height / 2)}px)`; c.style.opacity = '0'; });
    setTimeout(() => c.remove(), 700 + k * 40);
  }
}
function banner(winners, game) {
  // vitória discreta: uma linha no meio de cima, some sozinha
  const w = arr(winners);
  const el = $('#banner');
  if (!w.length) return;
  const meWon = w.some((x) => x.seat === SEAT);
  const names = w.map((x) => esc(x.name)).join(' · ');
  const amt = w.reduce((s, x) => s + (x.amount || 0), 0);
  el.className = 'banner' + (meWon ? ' me' : '');
  el.innerHTML = `<b>${meWon ? t('winK') : (w.length > 1 ? t('split') : names)}</b><span>${f(t('winP'), meWon ? t('you') : names, money(amt))}${w[0] && w[0].hand ? ' · ' + esc(w[0].hand) : ''}</span>`;
  el.hidden = true; void el.offsetWidth; el.hidden = false;
  clearTimeout(el._t); el._t = setTimeout(() => (el.hidden = true), 4200);
  if (meWon) snd('win');
}
function fx(x) {
  if (!x || !V) return;
  if (x.k === 'deal' || x.k === 'board' || x.k === 'card' || x.k === 'reveal') snd('card');
  else if (x.k === 'chips') { snd('chip'); setTimeout(() => flyChips(x.seat), 30); }
  else if (x.k === 'tile' || x.k === 'draw') snd('tile');
  else if (x.k === 'knock') snd('knock');
  else if (x.k === 'roll' || x.k === 'shuffle') { snd(x.k === 'roll' ? 'dice' : 'card'); document.querySelectorAll('.cup').forEach((c) => { c.classList.remove('shake'); void c.offsetWidth; c.classList.add('shake'); }); }
  else if (x.k === 'liar') snd('knock');
  else if (x.k === 'win') setTimeout(() => banner(x.winners, x.game), 600);
}

// ------------------------------------------------------------------ sentar
let J = null;
function openJoin(d) {
  const info = d.info, g = d.game;
  lang = info.lang || lang;
  const names = arr(info.seats), bots = arr(info.bots);
  const n = names.length;
  const free = names.filter((x) => !x).length;
  const isStake = g === 'domino' || g === 'dice';
  const hostChooses = isStake && !info.stake;
  const min = info.min, max = info.max;
  J = { ...d, seat: null, mode: 'people', botN: Math.max(1, Math.min(info.botDefault || 3, free - 1)) };
  J.val = g === 'poker' ? Math.min(max, Math.max(min, Math.round(((min + max) / 2) * 2) / 2)) : (isStake ? (info.stake ? info.stake / 100 : min) : 0);
  const canBots = info.canBots && free >= 2;

  const draw = () => {
    // mesa vista de cima: lugares em volta, quem está sentado, onde os NPCs vão sentar
    const picked = J.seat || (names.findIndex((x) => !x) + 1);
    let npcLeft = J.mode === 'bots' ? J.botN : 0;
    let seatsH = '';
    names.forEach((nm, i) => {
      const a = (90 + (i * 360) / n) * Math.PI / 180;
      const x = 50 + 41 * Math.cos(a), y = 50 + 39 * Math.sin(a);
      let cls = '', inner = `<b>${i + 1}</b>`, cap = '';
      if (nm) { cls = 'taken'; inner = `<b>${esc(nm[0])}</b>`; cap = `${esc(nm)}${bots[i] ? ` <i>${lang === 'pt' ? 'Morador' : 'Local'}</i>` : ''}`; }
      else if (i + 1 === picked) { cls = 'pick'; inner = `<b>${t('you')[0]}</b>`; cap = t('you'); }
      else if (npcLeft > 0) { npcLeft--; cls = 'npc'; inner = '<b>M</b>'; cap = `<i>${lang === 'pt' ? 'Morador' : 'Local'}</i>`; }
      seatsH += `<button class="ms ${cls}" data-ms="${i + 1}" style="left:${x}%;top:${y}%">${inner}${cap ? `<span class="mname">${cap}</span>` : ''}</button>`;
    });
    const step = (max - min) <= 10 ? 0.5 : 1;
    let money1 = '';
    if (g === 'poker' || hostChooses) {
      money1 = `<div class="jsec"><div class="jlbl">${g === 'poker' ? t('buyIn') : t('stakeSet')}</div>
        <div class="jval"><b id="jv">${money(J.val)}</b><span>${money(min)} – ${money(max)}</span></div>
        <input type="range" id="jr" min="${min}" max="${max}" step="${step}" value="${J.val}">
        <div class="jquick"><button data-jq="${min}">${lang === 'pt' ? 'Mínimo' : 'Min'}</button><button data-jq="${Math.round(((min + max) / 2) / step) * step}">${lang === 'pt' ? 'Meio' : 'Half'}</button><button data-jq="${max}">${lang === 'pt' ? 'Máximo' : 'Max'}</button></div></div>`;
    } else if (isStake) {
      money1 = `<div class="jsec"><div class="jlbl">${t('stakeAccept')}</div><div class="jval"><b>${money(J.val)}</b><span>${lang === 'pt' ? 'definida por quem sentou primeiro' : 'set by the first to sit'}</span></div></div>`;
    } else {
      money1 = `<div class="jsec"><div class="jlbl">${t('bet')}</div><div class="jval"><b>${money(min)} – ${money(max)}</b><span>${lang === 'pt' ? 'por mão, contra a Casa' : 'per hand, against the House'}</span></div></div>`;
    }
    const rows = [];
    if (g === 'poker') rows.push([t('blinds'), `${money(info.blind || d.gcfg.blind)} / ${money((info.blind || d.gcfg.blind) * 2)}`]);
    rows.push([t('cash'), money(info.cash)]);
    rows.push([lang === 'pt' ? 'Taxa da casa' : 'House fee', lang === 'pt' ? '5% do pote' : '5% of the pot']);
    if (J.mode === 'bots') rows.push([lang === 'pt' ? 'A Casa cobre hoje' : 'House covers today', money(info.houseLeft || 0)]);
    const modeH = canBots ? `<div class="jsec"><div class="jlbl">${lang === 'pt' ? 'Com quem jogar' : 'Play with'}</div>
      <div class="seg"><button data-mode="people" class="${J.mode === 'people' ? 'on' : ''}"><b>${lang === 'pt' ? 'Pessoas' : 'People'}</b><span>${lang === 'pt' ? 'espera alguém sentar' : 'wait for players'}</span></button>
        <button data-mode="bots" class="${J.mode === 'bots' ? 'on' : ''}"><b>${lang === 'pt' ? 'Com Moradores' : 'With Locals'}</b><span>${lang === 'pt' ? 'gente da cidade completa a mesa' : 'townsfolk fill the table'}</span></button></div>
      ${J.mode === 'bots' ? `<div class="jnpc"><span>${lang === 'pt' ? 'Quantos Moradores' : 'How many Locals'}</span><div class="stepper"><button data-bn="-1">−</button><b>${J.botN}</b><button data-bn="1">+</button></div></div>
        <p class="note">${lang === 'pt' ? 'Moradores são gente de Saint Denis que jogam com você. Quem chegar depois pode sentar: um Morador levanta para dar o lugar. O que você ganha deles sai da Casa e conta no limite do dia.' : 'Locals are Saint Denis townsfolk who play with you. Others can still sit: a Local stands up to make room. What you win from them comes from the House and counts toward the daily limit.'}</p>` : ''}</div>` : '';
    $('#joinBox').innerHTML = `<div class="jh"><span class="stk">${IC[g]}</span><div><small>${t('sitT')}${info.label ? ' · ' + esc(info.label) : ''}</small><h2>${t(g)}</h2><em>${t(g + 'Sub')}</em></div><button class="tbtn jx" id="jc2">✕</button></div>
      <div class="jgrid">
        <div class="jmap"><div class="minitable"><div class="mt-in"></div>${seatsH}</div><div class="jlbl c">${t('seatPick')}</div>${info.running ? `<p class="note c">${t('running')}</p>` : ''}</div>
        <div class="jside">${modeH}${money1}<div class="jrows">${rows.map((r) => `<div><span>${r[0]}</span><b>${r[1]}</b></div>`).join('')}</div></div>
      </div>
      <div class="jf"><button class="btn o lg" id="jc">${t('cancel')}</button><button class="btn w lg jgo" id="jok">${t('sitBtn')}</button></div>`;
    const jr = $('#jr');
    if (jr) jr.oninput = () => { J.val = Number(jr.value); $('#jv').textContent = money(J.val); };
    $('#joinBox').querySelectorAll('[data-jq]').forEach((b) => b.onclick = () => { J.val = Number(b.dataset.jq); draw(); });
    $('#joinBox').querySelectorAll('.ms:not(.taken)').forEach((el) => el.onclick = () => { J.seat = Number(el.dataset.ms); draw(); });
    $('#joinBox').querySelectorAll('[data-mode]').forEach((b) => b.onclick = () => { J.mode = b.dataset.mode; draw(); });
    $('#joinBox').querySelectorAll('[data-bn]').forEach((b) => b.onclick = () => { J.botN = Math.max(1, Math.min(free - 1, J.botN + Number(b.dataset.bn))); draw(); });
    const close = () => { $('#join').hidden = true; post('close'); };
    $('#jc').onclick = close; $('#jc2').onclick = close;
    $('#jok').onclick = async () => {
      const r = await post('join', { tid: J.tid, seat: J.seat || (names.findIndex((x) => !x) + 1), buy: J.val, stake: J.val, bots: J.mode === 'bots', botCount: J.botN });
      if (r && r.ok) $('#join').hidden = true;
    };
  };
  draw();
  $('#join').hidden = false;
}
const Config_fee = () => (lang === 'pt' ? '5% de taxa da casa sobre o pote' : '5% house fee on the pot');

// ------------------------------------------------------------------ regras
const RULES = {
  pt: {
    poker: `<h3>Como joga</h3><ul><li>Cada um recebe 2 cartas fechadas. Na mesa saem 5 cartas abertas: flop (3), turn (1) e river (1).</li><li>Monte a melhor mão de 5 cartas com as suas 2 e as 5 da mesa.</li><li>A cada rodada: <b>Passar</b> (se ninguém apostou), <b>Pagar</b>, <b>Aumentar</b> ou <b>Desistir</b>. <b>Tudo</b> coloca todas as suas fichas.</li><li>Os blinds giram com o botão (D). Quem não tem fichas para cobrir uma aposta pode ir de tudo: o pote é separado (side pot).</li><li>Ao levantar, as fichas voltam para você em dinheiro.</li></ul><h3>Mãos, da melhor para a pior</h3><div class="handlist"><span>Straight flush</span><span>5 em sequência do mesmo naipe</span><span>Quadra</span><span>4 iguais</span><span>Full house</span><span>trinca + par</span><span>Flush</span><span>5 do mesmo naipe</span><span>Sequência</span><span>5 em sequência</span><span>Trinca</span><span>3 iguais</span><span>Dois pares</span><span>2 + 2</span><span>Um par</span><span>2 iguais</span><span>Carta alta</span><span>a maior carta</span></div>`,
    blackjack: `<h3>Como joga</h3><ul><li>Você joga contra <b>a Casa</b>. Aposte com as fichas e clique em <b>Dar as cartas</b>.</li><li>Chegue o mais perto de <b>21</b> sem passar. Figuras valem 10, o Ás vale 11 ou 1.</li><li><b>Pedir</b> compra uma carta, <b>Parar</b> fica com o que tem, <b>Dobrar</b> dobra a aposta e recebe só mais uma carta.</li><li>A Casa compra até 17. Ganhou: recebe o dobro. <b>Vinte-e-um</b> de saída paga 3 por 2. Empate: a aposta volta.</li><li>A Casa tem um limite de ganho por pessoa por dia.</li></ul>`,
    domino: `<h3>Como joga</h3><ul><li>28 pedras, do 0-0 ao 6-6. Cada um recebe 7.</li><li>Começa quem tem a maior dupla. Encaixe uma pedra numa das pontas com o mesmo número.</li><li>Sem jogada? <b>Compre</b> do monte. Monte vazio? <b>Passe</b> a vez.</li><li>Ganha quem bater (acabar as pedras). Se o jogo <b>fechar</b>, ganha quem tiver menos pontos na mão.</li><li>A aposta é escolhida por quem senta primeiro. Todos marcam <b>Pronto</b> e o dinheiro vai para o pote.</li></ul>`,
    dice: `<h3>Como joga</h3><ul><li>Cada um tem 5 dados escondidos no copo. Só você vê os seus.</li><li>Na sua vez, faça um <b>lance</b> maior que o anterior: "tem pelo menos <b>4 dados de 5</b> na mesa (contando os de todos)".</li><li>Ou chame o anterior de <b>Mentiroso!</b> Os copos abrem: se o lance era verdade, quem chamou perde um dado. Se era mentira, quem lançou perde.</li><li>O <b>1 é curinga</b>: conta como qualquer número (menos em lance de 1).</li><li>Sem dados, você sai. O último com dados leva o pote.</li></ul>`,
  },
  en: {
    poker: `<h3>How to play</h3><ul><li>Everyone gets 2 hole cards. The board shows 5: flop (3), turn (1) and river (1).</li><li>Make the best 5-card hand from your 2 and the 5 on the board.</li><li>Each round: <b>Check</b>, <b>Call</b>, <b>Raise</b> or <b>Fold</b>. <b>All-in</b> puts all your chips in.</li><li>Blinds move with the button (D). Short stacks can go all-in: side pots are split correctly.</li><li>When you stand, your chips are cashed out.</li></ul><h3>Hands, best to worst</h3><div class="handlist"><span>Straight flush</span><span>5 in a row, same suit</span><span>Four of a kind</span><span>4 alike</span><span>Full house</span><span>3 + 2</span><span>Flush</span><span>5 same suit</span><span>Straight</span><span>5 in a row</span><span>Three of a kind</span><span>3 alike</span><span>Two pair</span><span>2 + 2</span><span>One pair</span><span>2 alike</span><span>High card</span><span>highest card</span></div>`,
    blackjack: `<h3>How to play</h3><ul><li>You play against <b>the House</b>. Bet with the chips and click <b>Deal</b>.</li><li>Get as close to <b>21</b> as you can without going over. Faces are 10, the Ace is 11 or 1.</li><li><b>Hit</b> draws, <b>Stand</b> keeps, <b>Double</b> doubles the bet for exactly one more card.</li><li>The House draws to 17. Win: paid 1 to 1. A natural <b>Blackjack</b> pays 3 to 2. Push: your bet returns.</li><li>The House caps how much each person can win per day.</li></ul>`,
    domino: `<h3>How to play</h3><ul><li>28 tiles, 0-0 to 6-6. Everyone gets 7.</li><li>The highest double starts. Match a tile to either open end.</li><li>No move? <b>Draw</b> from the boneyard. Empty boneyard? <b>Pass</b>.</li><li>First to play all tiles wins. If the game <b>blocks</b>, the lowest pip count wins.</li><li>Whoever sits first sets the stake. Everyone marks <b>Ready</b> and the money goes to the pot.</li></ul>`,
    dice: `<h3>How to play</h3><ul><li>Everyone has 5 dice hidden under a cup. Only you see yours.</li><li>On your turn, make a higher <b>bid</b>: "there are at least <b>4 fives</b> on the table (counting everyone's dice)".</li><li>Or call the last bid a <b>Liar!</b> Cups lift: if the bid was true, the caller loses a die; if false, the bidder does.</li><li><b>Ones are wild</b> (except in a bid on ones).</li><li>Out of dice, you're out. The last one with dice takes the pot.</li></ul>`,
  },
};
function openRules(g, keepFocus) {
  $('#rulesBox').innerHTML = `<div class="jh"><span class="stk">${IC[g]}</span><div><small>${t('rulesT')}</small><h2>${t(g)}</h2><em>${t(g + 'Sub')}</em></div></div>${(RULES[lang] || RULES.pt)[g]}
    <div class="jf"><button class="btn w" id="rc">${t('close')}</button></div>`;
  $('#rules').hidden = false;
  $('#rc').onclick = () => { $('#rules').hidden = true; if ($('#game').hidden && !keepFocus) post('close'); };
}

// ------------------------------------------------------------------ painel da staff
let A = { tab: 'tables', data: null, games: [], form: null };
function admForm(tb) {
  const g = A.games.find((x) => x.id === (tb ? tb.game : 'poker')) || A.games[0];
  if (tb && tb.dealerpos) tb = { ...tb, seatpos: [...arr(tb.seatpos), tb.dealerpos] };   // a cadeira do crupiê volta para a lista ao editar
  A.form = tb ? { ...tb } : { game: g.id, label: '', model: g.model, seats: g.seats, min: g.min, max: g.max, chairs: true, enabled: true, top: '' };
}
function renderAdm() {
  const d = A.data || { tables: [], logs: [] };
  const fm = A.form;
  const tabs = `<nav><button data-tab="tables" class="${A.tab === 'tables' ? 'on' : ''}">${t('adm.tables')}</button><button data-tab="log" class="${A.tab === 'log' ? 'on' : ''}">${t('adm.log')}</button></nav>`;
  let body = '';
  if (A.tab === 'tables') {
    const list = arr(d.tables).map((tb) => `<div class="tr ${tb.enabled ? '' : 'off'}"><span class="gi">${IC[tb.game]}</span><div><b>${t(tb.game)}${tb.label ? ' · ' + esc(tb.label) : ''} <span>#${esc(tb.id)}</span></b>
      <span>${tb.seats} ${t('adm.seats').toLowerCase()} · ${money(tb.min)} – ${money(tb.max)} · ${esc(tb.model || t('adm.existing'))}${tb.temp ? ' · ' + t('adm.portable') : ''} · ${tb.players || 0} ${t('adm.players')}</span></div>
      <div class="x"><button data-go="${tb.id}">${t('adm.go')}</button>${tb.temp ? '' : `<button data-edit="${tb.id}">${t('adm.edit').split(' ')[0]}</button>`}<button data-tog="${tb.id}">${tb.enabled ? t('adm.off') : t('adm.open')}</button><button data-del="${tb.id}">${t('adm.del')}</button></div></div>`).join('');
    body = `<div class="pg"><div class="tl">${list || `<div class="empty">${t('adm.none')}</div>`}</div>
      <div class="form"><h3 style="font-family:Oswald;text-transform:uppercase;letter-spacing:.06em">${fm.id ? t('adm.edit') + ' #' + fm.id : t('adm.new')}</h3>
        <label>${t('adm.game')}<select class="inp" id="fGame">${A.games.map((g) => `<option value="${g.id}" ${fm.game === g.id ? 'selected' : ''}>${esc(g.label)}</option>`).join('')}</select></label>
        <label>${t('adm.name')}<input class="inp" id="fLabel" maxlength="60" value="${esc(fm.label)}"></label>
        <label>${t('adm.model')}<select class="inp" id="fModel">${arr(d.models).map((m) => `<option value="${esc(m)}" ${fm.model === m ? 'selected' : ''}>${m ? esc(m) : t('adm.existing')}</option>`).join('')}</select></label>
        <div class="two"><label>${t('adm.min')}<input class="inp" id="fMin" type="number" step="0.5" value="${fm.min}"></label><label>${t('adm.max')}<input class="inp" id="fMax" type="number" step="0.5" value="${fm.max}"></label></div>
        <div class="step"><b>1</b><div><h4>${t('adm.s1')}</h4><p>${t('adm.s1h')}</p></div></div>
        <button class="btn w" id="fAim">${IC.target}${fm.x !== undefined ? t('adm.reaim') : t('adm.aim')}</button>
        <div class="pos">${fm.x !== undefined ? `${t('adm.pos')}: ${(+fm.x).toFixed(2)}, ${(+fm.y).toFixed(2)}, ${(+fm.z).toFixed(2)} · ${Math.round(fm.h || 0)}° · ${t('adm.topS')} ${fm.top ? (+fm.top).toFixed(2) + ' m' : '—'}` : t('adm.nopos')}</div>
        <button class="lnk" id="fHere">${t('adm.here')}</button>
        <div class="step ${fm.x === undefined ? 'off' : ''}"><b>2</b><div><h4>${t('adm.s2')}</h4><p>${t('adm.s2h')}</p></div></div>
        <button class="btn w" id="fChairsAim" ${fm.x === undefined ? 'disabled' : ''}>${IC.chair}${arr(fm.seatpos).length ? t('adm.rechairs') : t('adm.chairsAim')}</button>
        <div class="pos ${arr(fm.seatpos).length ? 'ok' : ''}">${arr(fm.seatpos).length ? (fm.game === 'blackjack' && arr(fm.seatpos).length > 5 ? f(t('adm.chairsBj'), arr(fm.seatpos).length) : f(t('adm.chairsN'), arr(fm.seatpos).length, (A.games.find((x) => x.id === fm.game) || {}).seats || 6)) : t('adm.noChairs')}</div>
        ${arr(fm.seatpos).length ? `<button class="lnk" id="fClearChairs">${t('adm.clearChairs')}</button>` : `<div class="two"><label>${t('adm.seats')}<input class="inp" id="fSeats" type="number" min="1" max="6" value="${fm.seats}"></label><label>&nbsp;<span class="chk"><input type="checkbox" id="fChairs" ${fm.chairs !== false ? 'checked' : ''}> ${t('adm.chairs')}</span></label></div>`}
        <details class="adv"><summary>${t('adm.adv')}</summary>
          <label>${t('adm.top')}<input class="inp" id="fTop" type="number" step="0.01" min="0.3" max="1.6" placeholder="${(A.games.find((x) => x.id === fm.game) || {}).top || 0.8}" value="${fm.top ?? ''}"></label>
          <div class="note">${t('adm.topHelp')}</div>
        </details>
        <span class="chk"><input type="checkbox" id="fOn" ${fm.enabled !== false ? 'checked' : ''}> ${t('adm.on')}</span>
        <div class="two"><button class="btn o" id="fNew">${t('adm.cancelEdit')}</button><button class="btn w" id="fSave">${t('adm.save')}</button></div></div></div>`;
  } else {
    body = `<div class="pg one"><div class="logl">${arr(d.logs).map((l) => `<div><time>${new Date(l.at * 1000).toLocaleString(lang === 'pt' ? 'pt-BR' : 'en-US', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' })}</time><i>${esc(t(l.game) || l.game)}</i><span>${esc(l.text)}</span></div>`).join('') || `<div class="empty">—</div>`}</div></div>`;
  }
  if (A.tab === 'tables' && fm && fm.x !== undefined) post('adminPreview', fm); else post('adminPreview', {});
  $('#admBox').innerHTML = `<div class="ph"><span class="stk">${IC.poker}</span><div class="jh"><div><small>Garden · ${lang === 'pt' ? 'Staff' : 'Staff'}</small><h2>${t('adm.title')}</h2></div></div>${tabs}<button class="tbtn" id="aClose">✕</button></div>${body}`;
  bindAdm();
}
function readForm() {
  const fm = A.form;
  fm.game = $('#fGame').value; fm.label = $('#fLabel').value; fm.model = $('#fModel').value;
  fm.min = Number($('#fMin').value); fm.max = Number($('#fMax').value); fm.enabled = $('#fOn').checked;
  if ($('#fSeats')) fm.seats = Number($('#fSeats').value);
  if ($('#fChairs')) fm.chairs = $('#fChairs').checked;
  fm.top = $('#fTop').value === '' ? null : Number($('#fTop').value);
}
async function admReload() { A.data = await post('adminData'); renderAdm(); }
function bindAdm() {
  $('#aClose').onclick = () => { $('#adm').hidden = true; post('close'); };
  $('#admBox').querySelectorAll('[data-tab]').forEach((b) => b.onclick = () => { A.tab = b.dataset.tab; renderAdm(); });
  $('#admBox').querySelectorAll('[data-go]').forEach((b) => b.onclick = () => post('adminGo', { id: b.dataset.go }));
  $('#admBox').querySelectorAll('[data-del]').forEach((b) => b.onclick = async () => { await post('adminDel', { id: b.dataset.del }); admReload(); });
  $('#admBox').querySelectorAll('[data-tog]').forEach((b) => b.onclick = async () => { await post('adminToggle', { id: b.dataset.tog }); admReload(); });
  $('#admBox').querySelectorAll('[data-edit]').forEach((b) => b.onclick = () => { const tb = arr(A.data.tables).find((x) => String(x.id) === b.dataset.edit); admForm(tb); renderAdm(); });
  if (A.tab !== 'tables') return;
  $('#fGame').onchange = () => { const g = A.games.find((x) => x.id === $('#fGame').value); readForm(); Object.assign(A.form, { model: g.model, seats: g.seats, min: g.min, max: g.max }); renderAdm(); };
  $('#fNew').onclick = () => { admForm(null); renderAdm(); };
  $('#fHere').onclick = async () => { readForm(); const p = await post('adminHere'); Object.assign(A.form, p); renderAdm(); };
  $('#fAim').onclick = async () => {
    readForm();
    const p = await post('adminPlaceCenter', { game: A.form.game, x: A.form.x, y: A.form.y, z: A.form.z, h: A.form.h });
    if (p && p.x !== undefined) {
      const moved = A.form.x === undefined || Math.hypot(p.x - A.form.x, p.y - A.form.y) > 0.5;
      Object.assign(A.form, p);
      if (moved) A.form.seatpos = null;          // mudou de mesa: as cadeiras velhas não servem
    }
    renderAdm();
  };
  $('#fChairsAim').onclick = async () => {
    readForm();
    if (A.form.x === undefined) return;
    const r = await post('adminPlaceChairs', { game: A.form.game, x: A.form.x, y: A.form.y, z: A.form.z, h: A.form.h, seatpos: arr(A.form.seatpos) });
    if (r && r.h !== undefined) A.form.h = r.h;
    if (r && Array.isArray(r.chairs)) { A.form.seatpos = r.chairs.length ? r.chairs : null; if (r.chairs.length) { A.form.seats = r.chairs.length; A.form.chairs = false; } }
    renderAdm();
  };
  if ($('#fClearChairs')) $('#fClearChairs').onclick = () => { readForm(); A.form.seatpos = null; A.form.chairs = true; renderAdm(); };
  $('#fSave').onclick = async () => {
    readForm();
    if (A.form.x === undefined) return;
    const r = await post('adminSave', A.form);
    if (r && r.ok) { admForm(null); admReload(); }
  };
}


// ------------------------------------------------------------------ ajuste do assento (staff, sentado)
let ADJ = { admin: false, f: 0, z: 0, r: 0, orig: null };
function renderAdj() {
  const el = $('#adj');
  const row = (k, label, step, unit, dec) => `<div class="ar"><span>${label}</span><button data-adj="${k}" data-s="${-step}">−</button><b>${(ADJ[k] * (unit === 'cm' ? 100 : 1)).toFixed(dec)}${unit}</b><button data-adj="${k}" data-s="${step}">+</button></div>`;
  el.innerHTML = `<div class="ah">${lang === 'pt' ? 'Ajuste do assento' : 'Seat adjust'}<small>${lang === 'pt' ? 'vale para você e para os Moradores' : 'applies to you and the Locals'}</small></div>
    ${row('f', lang === 'pt' ? 'Frente / trás' : 'Forward / back', 0.02, 'cm', 0)}
    ${row('z', lang === 'pt' ? 'Altura' : 'Height', 0.02, 'cm', 0)}
    ${row('r', lang === 'pt' ? 'Giro' : 'Turn', 2, '°', 0)}
    <div class="ab"><button class="btn o" id="adjX">${lang === 'pt' ? 'Desfazer' : 'Undo'}</button><button class="btn g" id="adjOne">${lang === 'pt' ? 'Salvar mesa' : 'Save table'}</button><button class="btn w" id="adjAll">${lang === 'pt' ? 'Salvar em todas' : 'Save all'}</button></div>`;
  el.querySelectorAll('[data-adj]').forEach((b) => b.onclick = () => {
    const k = b.dataset.adj; ADJ[k] = Math.round((ADJ[k] + Number(b.dataset.s)) * 1000) / 1000;
    post('seatAdj', { f: ADJ.f, z: ADJ.z, r: ADJ.r }); renderAdj();
  });
  $('#adjX').onclick = () => { Object.assign(ADJ, ADJ.orig); post('seatAdj', { f: ADJ.f, z: ADJ.z, r: ADJ.r }); renderAdj(); };
  $('#adjOne').onclick = async () => { await post('seatSave', { f: ADJ.f, z: ADJ.z, r: ADJ.r }); ADJ.orig = { f: ADJ.f, z: ADJ.z, r: ADJ.r }; el.hidden = true; };
  $('#adjAll').onclick = async () => { await post('seatSave', { f: ADJ.f, z: ADJ.z, r: ADJ.r, all: true }); ADJ.orig = { f: ADJ.f, z: ADJ.z, r: ADJ.r }; el.hidden = true; };
}
$('#bAdj').innerHTML = IC.sliders;
$('#bAdj').onclick = () => { const el = $('#adj'); el.hidden = !el.hidden; if (!el.hidden) { ADJ.orig = ADJ.orig || { f: ADJ.f, z: ADJ.z, r: ADJ.r }; renderAdj(); } };
// ------------------------------------------------------------------ mensagens do jogo
window.addEventListener('message', (e) => {
  const d = e.data || {};
  if (d.lang) lang = d.lang;
  switch (d.action) {
    case 'join': openJoin(d); break;
    case 'admin_flag': ADJ.admin = !!d.admin; $('#bAdj').hidden = !d.admin; { const o = d.off || {}; ADJ.f = +o.f || 0; ADJ.z = +o.z || 0; ADJ.r = +o.r || 0; ADJ.orig = { f: ADJ.f, z: ADJ.z, r: ADJ.r }; } break;
    case 'anchor': ANC = { c: d.c, tags: d.tags || [], dealer: d.dealer }; applyAnchors(); break;
    case 'lookEnd': $('#game').classList.remove('looking'); break;
    case 'table': NATIVE = !!d.native; SEAT = d.seat; WATCH = false; CAM = d.cam || 'mesa'; seen.clear(); ui = { raise: null, bidQ: 1, bidF: 2, tileSel: null }; if (d.view) V = d.view; $('#game').hidden = false; render(); startTick(); break;
    case 'watch': SEAT = null; WATCH = true; seen.clear(); V = null; $('#game').hidden = false; $('#dock').hidden = true; setHTML($('#plate'), ''); setHTML($('#seats'), ''); break;
    case 'view': {
      const v = d.view;
      if (WATCH || (SEAT && v.seat === SEAT) || (!SEAT && !v.seat)) {
        if (V && V.toAct !== v.toAct) ui.tileSel = null;
        V = v; if (v.seat) SEAT = v.seat;
        if (!$('#game').hidden) render();
      }
      break;
    }
    case 'fx': fx(d.fx); break;
    case 'rules': openRules(d.game, false); break;
    case 'close': $('#adj').hidden = true; $('#game').hidden = true; $('#join').hidden = true; $('#rules').hidden = true; $('#adm').hidden = true; V = null; SEAT = null; WATCH = false; clearInterval(tickT); break;
    case 'admin': A.data = d.data; A.games = d.games; A.tab = 'tables'; lang = (d.data && d.data.lang) || lang; admForm(null); renderAdm(); $('#adm').hidden = false; break;
    case 'adminTables': if (!$('#adm').hidden) admReload(); break;
    case 'hide': document.body.style.visibility = 'hidden'; break;
    case 'show': document.body.style.visibility = 'visible'; break;
  }
});

// prévia fora do jogo (sem o RedM): window.__jogos.show(view)
window.__jogos = { anchor(a) { ANC = a; applyAnchors(); }, show(v, seat) { SEAT = seat; WATCH = false; V = v; $('#game').hidden = false; render(); }, banner, openJoin, openRules, openAdm(data, games) { A.data = data; A.games = games; admForm(null); renderAdm(); $('#adm').hidden = false; }, setLang(l) { lang = l; } };
})();
