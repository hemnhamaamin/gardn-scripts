// Garden-Memoria · NUI (etiquetas, legenda, ficha e caderno)
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Memoria';
const post = (n, d = {}) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d) }).then(r => r.json()).catch(() => ({}));
const $ = s => document.querySelector(s);
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

const T = {
  pt: {
    big: 'Memória', bigsub: 'o que a cidade lembra', close: 'Fechar', search: 'Procurar nome, família, lugar...',
    t_people: 'Pessoas', t_fams: 'Famílias', t_rum: 'Boatos',
    f_all: 'Todos', f_grudge: 'Rancor', f_friend: 'Amigos', f_known: 'Conhecidos', f_dead: 'Mortos',
    sumL: n => n === 1 ? '1 pessoa lembra de você' : `${n} pessoas lembram de você`,
    sumP: (g, f) => `${g} com rancor · ${f} com afeição`,
    stranger: 'Desconhecido', strangerSub: 'Ele sabe quem você é. Você não sabe quem ele é.',
    age: a => `${a} anos`, born: (d, m, y) => `Nascido em ${d} de ${MONTHS.pt[m - 1]} de ${y}`, bornF: (d, m, y) => `Nascida em ${d} de ${MONTHS.pt[m - 1]} de ${y}`,
    died: 'Morto', diedF: 'Morta', nem: r => `Nêmesis · nível ${r}`, nemTag: 'Nêmesis',
    rel_nem: 'Nêmesis', rel_grudge: 'Rancor', rel_friend: 'Amigo', rel_friendF: 'Amiga', rel_known: 'Conhecido', rel_knownF: 'Conhecida', rel_stranger: '',
    af: 'Afeição', gr: 'Rancor', famH: s => `Família ${s}`, famNone: 'Sem parentes conhecidos.', memH: 'O que lembra de você', memNone: 'Nada ainda.',
    outskirts: 'Arredores', alive: 'vivo', aliveF: 'viva', members: n => n === 1 ? '1 pessoa' : `${n} pessoas`,
    youKnow: n => n === 1 ? 'você conhece 1' : `você conhece ${n}`, aboutYou: 'Sobre você',
    nemOn: 'Nêmesis ligados', nemOff: 'Nêmesis desligados',
    empty: 'Ninguém lembra de você ainda. Segure ALT perto de alguém e cumprimente.', emptyF: 'Nenhuma família conhecida ainda.', emptyR: 'A cidade está quieta.',
    ago: s => s < 60 ? 'agora' : s < 3600 ? `há ${Math.floor(s / 60)} min` : s < 86400 ? `há ${Math.floor(s / 3600)} h` : `há ${Math.floor(s / 86400)} d`,
    helpH: 'Como a cidade lembra',
    help: [
      'Todo NPC comum tem nome, família, ofício e temperamento. Perto dele, segure ALT e cumprimente para saber quem é.',
      'Tudo vira memória: gorjeta e conversa aproximam; provocar, ferir, amarrar, assaltar e matar criam rancor.',
      'Matou alguém? A família inteira passa a te odiar. E quem viu, lembra.',
      'Rancor alto vira nêmesis: um dia ele volta para cobrar. Cada temperamento cobra de um jeito.',
      'Se ele vencer ou você fugir, ele volta mais forte. Rendido, você decide se poupa a vida dele.',
      'Os boatos correm pela cidade, sem citar o seu nome.',
    ],
    ev: {
      met: 'Vocês se conheceram', greet: 'Você cumprimentou', talk: 'Vocês conversaram', tip: 'Você deu uma gorjeta', insult: 'Você provocou',
      threat: 'Você apontou uma arma', hurt: 'Você feriu', hogtie: 'Você amarrou com a corda', rob: 'Você assaltou',
      witness: e => `Viu você matar ${e.a}`, family: (e, sx) => `Você matou ${e.a}, ${rel('pt', e.b, e.s)} ${sx ? 'dela' : 'dele'}`,
      mercy: 'Você poupou a vida', paid: 'Você pagou o que foi cobrado', won: 'Venceu você', fled: 'Você fugiu', killed: 'Você matou',
    },
    rum: {
      kill: (n, r) => `Mataram ${n} ${r}.`, family: (n, r, x) => `A família ${x} está de luto ${r}.`, mercy: (n, r) => `Um forasteiro poupou a vida de ${n} ${r}.`,
      beat: (n, r) => `${n} derrotou um forasteiro ${r}.`, fled: (n, r) => `Dizem que um forasteiro fugiu de ${n} ${r}.`, rob: (n, r) => `Assaltaram ${n} ${r}.`,
      hogtie: (n, r) => `Amarraram ${n} em plena rua ${r}.`, paid: (n, r) => `${n} cobrou uma dívida ${r}.`,
    },
    inR: r => r ? `em ${r}` : 'nos arredores',
    rel: { spouse: ['marido', 'esposa'], sibling: ['irmão', 'irmã'], parent: ['pai', 'mãe'], child: ['filho', 'filha'], grand: ['avô', 'avó'], grandchild: ['neto', 'neta'], inlaw: ['cunhado', 'cunhada'], kin: ['parente', 'parente'] },
    temper: {
      esquentado: ['Esquentado', 'Esquentada', 'Briga por qualquer coisa. Se vier cobrar, vem no braço.'],
      orgulhoso: ['Orgulhoso', 'Orgulhosa', 'Não engole desfeita. Cobra em duelo, na frente de todos.'],
      frio: ['Frio', 'Fria', 'Não esquece e não avisa. Espera de longe, com o rifle.'],
      covarde: ['Covarde', 'Covarde', 'Foge de briga sozinho. Volta com a família.'],
      ganancioso: ['Ganancioso', 'Gananciosa', 'Tudo tem preço. Gosta de gorjeta e cobra as dívidas.'],
      leal: ['Leal', 'Leal', 'A família vem primeiro. Mexeu com um, mexeu com todos.'],
      andarilho: ['Andarilho', 'Andarilha', 'Ninguém o prende. Esquece mais rápido, mas é imprevisível.'],
    },
    trade: {
      ferreiro: ['Ferreiro', 'Ferreira'], lavrador: ['Lavrador', 'Lavradora'], pescador: ['Pescador', 'Pescadora'], carpinteiro: ['Carpinteiro', 'Carpinteira'],
      costureiro: ['Costureiro', 'Costureira'], padeiro: ['Padeiro', 'Padeira'], cocheiro: ['Cocheiro', 'Cocheira'], cacador: ['Caçador', 'Caçadora'],
      mineiro: ['Mineiro', 'Mineira'], vaqueiro: ['Vaqueiro', 'Vaqueira'], comerciante: ['Comerciante', 'Comerciante'], professor: ['Professor', 'Professora'],
      lavadeiro: ['Lavadeiro', 'Lavadeira'], boticario: ['Boticário', 'Boticária'], jornaleiro: ['Jornaleiro', 'Jornaleira'], estivador: ['Estivador', 'Estivadora'],
      garcom: ['Garçom', 'Garçonete'], musico: ['Músico', 'Musicista'], barbeiro: ['Barbeiro', 'Barbeira'], sapateiro: ['Sapateiro', 'Sapateira'],
      tropeiro: ['Tropeiro', 'Tropeira'], pedreiro: ['Pedreiro', 'Pedreira'], alfaiate: ['Alfaiate', 'Alfaiate'], tintureiro: ['Tintureiro', 'Tintureira'],
      relojoeiro: ['Relojoeiro', 'Relojoeira'], leiteiro: ['Leiteiro', 'Leiteira'], acougueiro: ['Açougueiro', 'Açougueira'], vidraceiro: ['Vidraceiro', 'Vidraceira'],
      tipografo: ['Tipógrafo', 'Tipógrafa'], telegrafista: ['Telegrafista', 'Telegrafista'],
    },
  },
  en: {
    big: 'Memory', bigsub: 'what the town remembers', close: 'Close', search: 'Search name, family, place...',
    t_people: 'People', t_fams: 'Families', t_rum: 'Rumors',
    f_all: 'All', f_grudge: 'Grudge', f_friend: 'Friends', f_known: 'Known', f_dead: 'Dead',
    sumL: n => n === 1 ? '1 person remembers you' : `${n} people remember you`,
    sumP: (g, f) => `${g} hold a grudge · ${f} like you`,
    stranger: 'Stranger', strangerSub: "They know who you are. You don't know who they are.",
    age: a => `${a} years old`, born: (d, m, y) => `Born ${MONTHS.en[m - 1]} ${d}, ${y}`, bornF: (d, m, y) => `Born ${MONTHS.en[m - 1]} ${d}, ${y}`,
    died: 'Dead', diedF: 'Dead', nem: r => `Nemesis · rank ${r}`, nemTag: 'Nemesis',
    rel_nem: 'Nemesis', rel_grudge: 'Grudge', rel_friend: 'Friend', rel_friendF: 'Friend', rel_known: 'Acquaintance', rel_knownF: 'Acquaintance', rel_stranger: '',
    af: 'Affection', gr: 'Grudge', famH: s => `The ${s} family`, famNone: 'No known relatives.', memH: 'What they remember of you', memNone: 'Nothing yet.',
    outskirts: 'Outskirts', alive: 'alive', aliveF: 'alive', members: n => n === 1 ? '1 person' : `${n} people`,
    youKnow: n => `you know ${n}`, aboutYou: 'About you',
    nemOn: 'Nemeses on', nemOff: 'Nemeses off',
    empty: 'Nobody remembers you yet. Hold ALT near someone and greet them.', emptyF: 'No known families yet.', emptyR: 'The town is quiet.',
    ago: s => s < 60 ? 'now' : s < 3600 ? `${Math.floor(s / 60)} min ago` : s < 86400 ? `${Math.floor(s / 3600)} h ago` : `${Math.floor(s / 86400)} d ago`,
    helpH: 'How the town remembers',
    help: [
      'Every common NPC has a name, family, trade and temper. Near them, hold ALT and greet them to learn who they are.',
      'Everything becomes memory: tips and talks bring you closer; antagonizing, hurting, hogtying, robbing and killing build grudges.',
      'Killed someone? The whole family will hate you. And whoever saw it remembers.',
      'A strong grudge becomes a nemesis: one day they come back to collect. Each temper collects in its own way.',
      'If they win or you run, they come back stronger. Once they surrender, you decide whether to spare them.',
      'Rumors spread through town, without your name.',
    ],
    ev: {
      met: 'You met', greet: 'You greeted them', talk: 'You talked', tip: 'You gave a tip', insult: 'You antagonized them',
      threat: 'You pointed a gun', hurt: 'You hurt them', hogtie: 'You hogtied them', rob: 'You robbed them',
      witness: e => `Saw you kill ${e.a}`, family: (e, sx) => `You killed ${e.a}, ${sx ? 'her' : 'his'} ${rel('en', e.b, e.s)}`,
      mercy: 'You spared their life', paid: 'You paid what they demanded', won: 'Beat you', fled: 'You ran away', killed: 'You killed them',
    },
    rum: {
      kill: (n, r) => `${n} was killed ${r}.`, family: (n, r, x) => `The ${x} family is in mourning ${r}.`, mercy: (n, r) => `A stranger spared ${n} ${r}.`,
      beat: (n, r) => `${n} beat a stranger ${r}.`, fled: (n, r) => `They say a stranger ran from ${n} ${r}.`, rob: (n, r) => `${n} was robbed ${r}.`,
      hogtie: (n, r) => `${n} was hogtied in the street ${r}.`, paid: (n, r) => `${n} collected a debt ${r}.`,
    },
    inR: r => r ? `in ${r}` : 'in the outskirts',
    rel: { spouse: ['husband', 'wife'], sibling: ['brother', 'sister'], parent: ['father', 'mother'], child: ['son', 'daughter'], grand: ['grandfather', 'grandmother'], grandchild: ['grandson', 'granddaughter'], inlaw: ['brother-in-law', 'sister-in-law'], kin: ['relative', 'relative'] },
    temper: {
      esquentado: ['Hothead', 'Hothead', 'Fights over anything. When they come to collect, it is with fists.'],
      orgulhoso: ['Proud', 'Proud', 'Never swallows an insult. Collects in a duel, in front of everyone.'],
      frio: ['Cold', 'Cold', 'Never forgets and never warns. Waits from afar, with a rifle.'],
      covarde: ['Coward', 'Coward', 'Runs from a fight alone. Comes back with the family.'],
      ganancioso: ['Greedy', 'Greedy', 'Everything has a price. Likes tips and collects debts.'],
      leal: ['Loyal', 'Loyal', 'Family first. Cross one, cross them all.'],
      andarilho: ['Drifter', 'Drifter', 'Nobody holds them. Forgets faster, but is unpredictable.'],
    },
    trade: {
      ferreiro: 'Blacksmith', lavrador: 'Farmer', pescador: 'Fisher', carpinteiro: 'Carpenter', costureiro: 'Seamster', padeiro: 'Baker', cocheiro: 'Coachman', cacador: 'Hunter',
      mineiro: 'Miner', vaqueiro: 'Cowhand', comerciante: 'Merchant', professor: 'Teacher', lavadeiro: 'Launderer', boticario: 'Apothecary', jornaleiro: 'Newsie', estivador: 'Docker',
      garcom: 'Waiter', musico: 'Musician', barbeiro: 'Barber', sapateiro: 'Cobbler', tropeiro: 'Drover', pedreiro: 'Mason', alfaiate: 'Tailor', tintureiro: 'Dyer',
      relojoeiro: 'Watchmaker', leiteiro: 'Milkman', acougueiro: 'Butcher', vidraceiro: 'Glazier', tipografo: 'Typesetter', telegrafista: 'Telegraphist',
    },
  },
};
const MONTHS = {
  pt: ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'],
  en: ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
};
let L = 'pt', GMIN = 40;
const t = (k, ...a) => { const v = (T[L] || T.pt)[k] ?? T.pt[k]; return typeof v === 'function' ? v(...a) : (v ?? k); };
function rel(lang, kind, sx) { const r = (T[lang] || T.pt).rel; return (r[kind] || r.kin)[sx === 1 ? 1 : 0]; }
function temperName(k, sx) { const v = (T[L].temper || {})[k]; return v ? v[sx === 1 ? 1 : 0] : ''; }
function temperDesc(k) { const v = (T[L].temper || {})[k]; return v ? v[2] : ''; }
function tradeName(k, sx) { const v = (T[L].trade || {})[k]; if (!v) return ''; return Array.isArray(v) ? v[sx === 1 ? 1 : 0] : v; }
const fem = (sx, a, b) => sx === 1 ? t(b) : t(a);
const nowS = () => Math.floor(Date.now() / 1000);

function applyI18n() {
  document.querySelectorAll('[data-t]').forEach(el => { el.textContent = t(el.dataset.t); });
  document.querySelectorAll('[data-ph]').forEach(el => { el.placeholder = t(el.dataset.ph); });
  document.querySelectorAll('.lang button').forEach(b => b.classList.toggle('on', b.dataset.l === L));
}

// ============================================================== etiquetas
const tagsEl = $('#tags');
function renderTags(list) {
  let h = '';
  for (const g of list || []) {
    const x = (g.x * 100).toFixed(2), y = (g.y * 100).toFixed(2);
    let label = '';
    if (g.r === 'nem') label = g.rk > 0 ? t('nem', g.rk) : t('nemTag');
    else if (g.r === 'grudge') label = t('rel_grudge');
    else if (g.r === 'friend') label = g.sx === 1 ? t('rel_friendF') : t('rel_friend');
    const name = g.k ? `${g.f} ${g.l}` : t('stranger');
    const subl = g.k ? [t('age', g.a), tradeName(g.j, g.sx)].filter(Boolean).join(' · ') : '';
    h += `<div class="tag r-${g.r}${g.k && g.r !== 'nem' ? ' known' : ''}" style="left:${x}%;top:${y}%;transform:translate(-50%,-100%) scale(${g.s.toFixed(2)})">${label ? `<i>${esc(label)}</i>` : ''}<b>${esc(name)}</b>${subl ? `<span>${esc(subl)}</span>` : ''}</div>`;
  }
  tagsEl.innerHTML = h;
}

// ============================================================== legenda
let subTimer = null;
function showSub(d) {
  const el = $('#sub');
  $('#subWho').textContent = d.who || '';
  $('#subWho').classList.toggle('hidden', !d.who);
  $('#subText').textContent = d.text || '';
  el.classList.toggle('narr', !d.who);
  el.classList.remove('hidden', 'fade');
  clearTimeout(subTimer);
  subTimer = setTimeout(() => { el.classList.add('fade'); subTimer = setTimeout(() => el.classList.add('hidden'), 450); }, d.ms || Math.max(3500, (d.text || '').length * 70));
}

// ============================================================== ficha
function evText(e, sx) { const f = T[L].ev[e.k]; if (!f) return e.k; return typeof f === 'function' ? f(e, sx) : f; }
const BAD = { insult: 1, threat: 1, hurt: 1, hogtie: 1, rob: 1, witness: 1, family: 1, won: 1, fled: 1, killed: 1 };
function ficha(d) {
  if (!d) return `<div class="fic"><div class="empty">${esc(t('memNone'))}</div></div>`;
  const b = d.b || {};
  const known = !!b.k;
  const sx = d.s;
  const dead = d.al === false;
  const reg = d.r || t('outskirts');
  if (!known) {
    return `<div class="fic"><div class="hd"><i>${esc(reg)}</i><h2>${esc(t('stranger'))}</h2><p>${esc(t('strangerSub'))}</p></div>
      ${meters(b)}<div><h4>${esc(t('memH'))}</h4>${timeline(b.ev, sx)}</div></div>`;
  }
  const born = sx === 1 ? t('bornF', d.bd, d.bm, d.by) : t('born', d.bd, d.bm, d.by);
  const chips = [tradeName(d.j, sx), temperName(d.t, sx), reg].filter(Boolean).map(c => `<span>${esc(c)}</span>`).join('');
  const fam = (d.fam || []).map(m => {
    const nm = m.k ? `${m.f} ${m.l}` : `${m.f} ${m.l}`;
    return `<div class="m ${m.al ? '' : 'dead'}"><b>${esc(nm)}</b><small>${esc(rel(L, m.rel, m.s))} · ${esc(t('age', m.a))}</small></div>`;
  }).join('');
  return `<div class="fic">
    <div class="hd"><i>${esc(t('famH', d.fm))}</i><h2>${esc(d.f + ' ' + d.l)}</h2><p>${esc(born)} · ${esc(t('age', d.a))}</p>
      ${d.rk > 0 ? `<span class="nem">${esc(t('nem', d.rk))}</span>` : ''}${dead ? `<span class="dead">${esc(sx === 1 ? t('diedF') : t('died'))}</span>` : ''}</div>
    <div class="chips">${chips}</div><p class="tdesc">${esc(temperDesc(d.t))}</p>
    ${meters(b)}
    <div><h4>${esc(t('famH', d.fm))}</h4>${fam ? `<div class="fam">${fam}</div>` : `<div class="empty">${esc(t('famNone'))}</div>`}</div>
    <div style="display:flex;flex-direction:column;min-height:0;flex:1"><h4>${esc(t('memH'))}</h4>${timeline(b.ev, sx)}</div>
  </div>`;
}
function meters(b) {
  const af = Math.max(0, b.af || 0), gr = Math.max(0, b.gr || 0);
  return `<div class="meters"><div class="meter"><div><span>${esc(t('af'))}</span><b>${af}</b></div><s><u style="width:${af}%"></u></s></div>
    <div class="meter"><div><span>${esc(t('gr'))}</span><b>${gr}</b></div><s><u style="width:${gr}%"></u></s></div></div>`;
}
function timeline(ev, sx) {
  if (!ev || !ev.length) return `<div class="empty">${esc(t('memNone'))}</div>`;
  return `<div class="tl">${ev.slice(0, 10).map(e => `<div class="e ${BAD[e.k] ? 'bad' : ''}"><span>${esc(evText(e, sx))}</span><time>${esc(t('ago', nowS() - (e.t || nowS())))}</time></div>`).join('')}</div>`;
}

// ============================================================== caderno
let D = null, tab = 'people', filt = 'all', sel = null, q = '';
function relOf(b) {
  if (b.n && b.n.al === false) return 'dead';
  if (b.gr >= GMIN) return 'grudge';
  if (b.af >= 40) return 'friend';
  return b.k ? 'known' : 'stranger';
}
function summary() {
  const bs = D.bonds || [];
  $('#sumL').textContent = t('sumL', bs.length);
  $('#sumP').textContent = t('sumP', bs.filter(b => b.gr >= GMIN).length, bs.filter(b => b.af >= 40).length);
  $('#nemst').textContent = D.admin ? (D.nem ? t('nemOn') : t('nemOff')) : '';
}
function renderTabs() {
  const tabs = [['people', (D.bonds || []).length], ['fams', (D.fams || []).length], ['rum', (D.rumors || []).length]];
  $('#tabs').innerHTML = tabs.map(([k, n]) => `<button class="${tab === k ? 'on' : ''}" data-tab="${k}">${esc(t('t_' + k))}<small>${n}</small></button>`).join('');
  $('#fchips').innerHTML = tab === 'people' ? ['all', 'grudge', 'friend', 'known', 'dead'].map(f => `<button class="${filt === f ? 'on' : ''}" data-f="${f}">${esc(t('f_' + f))}</button>`).join('') : '';
  $('.search').classList.toggle('hidden', tab === 'rum');
}
function matches(s) { return !q || s.toLowerCase().includes(q); }
function renderList() {
  const el = $('#list');
  if (tab === 'people') {
    let bs = (D.bonds || []).slice();
    bs = bs.filter(b => {
      const r = relOf(b);
      if (filt === 'grudge' && r !== 'grudge') return false;
      if (filt === 'friend' && r !== 'friend') return false;
      if (filt === 'known' && !b.k) return false;
      if (filt === 'dead' && r !== 'dead') return false;
      const n = b.n || {};
      return matches(b.k ? `${n.f} ${n.l} ${n.fm} ${n.r}` : `${t('stranger')} ${n.r}`);
    });
    bs.sort((a, b) => (b.gr + Math.abs(b.af)) - (a.gr + Math.abs(a.af)) || (b.last || 0) - (a.last || 0));
    if (!bs.length) { el.innerHTML = `<div class="empty">${esc(t('empty'))}</div>`; return; }
    el.innerHTML = bs.map(b => {
      const n = b.n || {}, r = relOf(b);
      const nm = b.k ? `${n.f} ${n.l}` : t('stranger');
      const ini = b.k ? (n.f || '?')[0] + (n.l || '?')[0] : '?';
      const line = b.k ? [t('age', n.a), tradeName(n.j, n.s), n.r || t('outskirts')].join(' · ') : (n.r || t('outskirts'));
      let tag = '';
      if (n.rk > 0 && r !== 'dead') tag = `<em class="inv">${esc(t('nem', n.rk))}</em>`;
      else if (r === 'grudge') tag = `<em class="inv">${esc(t('rel_grudge'))}</em>`;
      else if (r === 'friend') tag = `<em>${esc(n.s === 1 ? t('rel_friendF') : t('rel_friend'))}</em>`;
      else if (r === 'dead') tag = `<em>${esc(n.s === 1 ? t('diedF') : t('died'))}</em>`;
      return `<button class="row ${r === 'dead' ? 'dead' : ''} ${sel === b.i ? 'on' : ''}" data-id="${b.i}"><span class="av">${esc(ini)}</span>
        <span class="tx"><b>${esc(nm)}</b><span>${esc(line)}</span></span><span class="st">${tag}<time>${esc(t('ago', nowS() - (b.last || nowS())))}</time></span></button>`;
    }).join('');
  } else if (tab === 'fams') {
    const fs = (D.fams || []).filter(f => matches(`${f.sn} ${f.r}`));
    if (!fs.length) { el.innerHTML = `<div class="empty">${esc(t('emptyF'))}</div>`; return; }
    el.innerHTML = fs.map(f => {
      const kn = f.m.filter(m => m.k).length;
      const gr = f.m.some(m => m.gr >= GMIN);
      return `<button class="row ${sel === 'f' + f.id ? 'on' : ''}" data-fam="${f.id}"><span class="av">${esc((f.sn || '?')[0])}</span>
        <span class="tx"><b>${esc(t('famH', f.sn))}</b><span>${esc([t('members', f.m.length), t('youKnow', kn), f.r || t('outskirts')].join(' · '))}</span></span>
        <span class="st">${gr ? `<em class="inv">${esc(t('rel_grudge'))}</em>` : ''}</span></button>`;
    }).join('');
  } else {
    const rs = D.rumors || [];
    if (!rs.length) { el.innerHTML = `<div class="empty">${esc(t('emptyR'))}</div>`; return; }
    el.innerHTML = rs.map(r => {
      const f = T[L].rum[r.k];
      const txt = f ? f(r.nm, t('inR', r.r), r.x) : r.k;
      return `<div class="rum"><p>${esc(txt)}</p><div><span>${esc(r.r || t('outskirts'))} · ${esc(t('ago', nowS() - r.at))}</span>${r.me ? `<b>${esc(t('aboutYou'))}</b>` : ''}</div></div>`;
    }).join('');
  }
}
function renderHelp() {
  $('#detail').innerHTML = `<div class="fic help"><div class="hd"><i>Garden</i><h2>${esc(t('helpH'))}</h2></div><ul>${T[L].help.map(h => `<li>${esc(h)}</li>`).join('')}</ul></div>`;
}
async function selectPerson(id) {
  sel = id;
  renderList();
  const d = await post('info', { id });
  if (sel !== id) return;
  $('#detail').innerHTML = d && d.i ? ficha(d) : '';
}
function selectFamily(id) {
  sel = 'f' + id;
  renderList();
  const f = (D.fams || []).find(x => x.id === id);
  if (!f) return;
  const mem = f.m.map(m => {
    const r = m.gr >= GMIN ? t('rel_grudge') : (m.af >= 40 ? (m.s === 1 ? t('rel_friendF') : t('rel_friend')) : '');
    return `<div class="m ${m.al ? '' : 'dead'}"><b>${esc(m.k ? `${m.f} ${f.sn}` : t('stranger'))}</b><small>${esc([t('age', m.a), r].filter(Boolean).join(' · '))}</small></div>`;
  }).join('');
  $('#detail').innerHTML = `<div class="fic"><div class="hd"><i>${esc(f.r || t('outskirts'))}</i><h2>${esc(t('famH', f.sn))}</h2><p>${esc(t('members', f.m.length))}</p></div><div class="fam">${mem}</div></div>`;
}
function renderPanel() {
  applyI18n();
  summary();
  renderTabs();
  renderList();
  if (sel === null) renderHelp();
}

document.addEventListener('click', e => {
  const tb = e.target.closest('[data-tab]'); if (tb) { tab = tb.dataset.tab; sel = null; renderPanel(); return; }
  const fc = e.target.closest('[data-f]'); if (fc) { filt = fc.dataset.f; renderTabs(); renderList(); return; }
  const rw = e.target.closest('[data-id]'); if (rw) { selectPerson(Number(rw.dataset.id)); return; }
  const fm = e.target.closest('[data-fam]'); if (fm) { selectFamily(Number(fm.dataset.fam)); return; }
  const lg = e.target.closest('.lang button'); if (lg) { L = lg.dataset.l; post('lang', { lang: L }); sel = null; renderPanel(); }
});
$('#q').addEventListener('input', e => { q = e.target.value.trim().toLowerCase(); renderList(); });
document.addEventListener('keydown', e => { if (e.key === 'Escape' && !$('#panel').classList.contains('hidden')) post('close'); });

// ============================================================== mensagens do jogo
window.addEventListener('message', ({ data: d }) => {
  if (!d || !d.action) return;
  switch (d.action) {
    case 'init': L = d.lang || L; GMIN = d.gmin || GMIN; applyI18n(); break;
    case 'tags': renderTags(d.list); break;
    case 'sub': showSub(d); break;
    case 'card':
      if (d.hide) { $('#card').classList.add('hidden'); break; }
      $('#card').innerHTML = ficha(d.info);
      $('#card').classList.remove('hidden');
      break;
    case 'open':
      L = d.lang || L; D = d.data || {}; GMIN = D.gmin || GMIN; tab = 'people'; filt = 'all'; sel = null; q = ''; $('#q').value = '';
      tagsEl.innerHTML = ''; $('#card').classList.add('hidden');
      $('#panel').classList.remove('hidden');
      renderPanel();
      break;
    case 'close': $('#panel').classList.add('hidden'); break;
  }
});
