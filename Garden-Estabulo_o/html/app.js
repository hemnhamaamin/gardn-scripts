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
// ============================================================================
//  Garden Estábulo · NUI (estábulo, meus cavalos, carroças, treinador,
//  domador, cadastro, minijogos e HUDs)
// ============================================================================
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Estabulo';
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) })
  .then((r) => r.json()).catch(() => ({}));
const S = { view: null, d: null, lang: 'pt', tab: null, sel: null, q: '', filt: 'all', pv: false, img: 'nui://rsg-inventory/html/images/', gold: 0, ed: null, msel: null };
const L = (o) => (o && typeof o === 'object') ? (o[S.lang] || o.pt || o.en || '') : (o || '');
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const money = (v) => '$' + Number(v || 0).toFixed(2);
const num = (v) => Number(v || 0).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR');
const GOLDIMG = 'nui://rsg-inventory/html/images/provision_goldbar_small.png';
const goldi = () => `<img class="goldi" src="${GOLDIMG}" alt="">`;
const when = (at) => { try { return new Date(at * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }); } catch (e) { return ''; } };
const mins = (s) => `${Math.ceil((s || 0) / 60)} min`;
const dur = (s) => { s = Math.max(0, Math.floor(s || 0)); const d = Math.floor(s / 86400), h = Math.floor((s % 86400) / 3600), m = Math.floor((s % 3600) / 60); return d > 0 ? `${d}d ${h}h` : (h > 0 ? `${h}h ${m}min` : `${Math.max(1, m)} min`); };

const IC = {
  horse: '<path d="M4 20c1-4 2-6 4-7l-1-4 3 1 2-4 2 3c3 1 5 3 6 6l-2 1-2-2-1 3 1 3"/><path d="M8 13c2 1 4 1 6 0"/>',
  wagon: '<path d="M3 9h13l2 5H3z"/><circle cx="6.5" cy="17" r="2.5"/><circle cx="15.5" cy="17" r="2.5"/><path d="M18 11h3M5 9l2-4h6l2 4"/>',
  trophy: '<path d="M8 4h8v5a4 4 0 0 1-8 0V4ZM8 6H5a3 3 0 0 0 3 4M16 6h3a3 3 0 0 1-3 4M12 13v4M8 21h8M9 17h6"/>',
  lasso: '<ellipse cx="13" cy="8" rx="7" ry="4"/><path d="M8 11c-2 2-3 5-2 9M6 20l2-1"/>', pin: '<path d="M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21Z"/><circle cx="12" cy="9.5" r="2.5"/>',
  x: '<path d="M6 6l12 12M18 6 6 18"/>', check: '<path d="M5 12l4 4 10-10"/>', plus: '<path d="M12 5v14M5 12h14"/>',
  trash: '<path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/>', aim: '<circle cx="12" cy="12" r="7"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>',
  tp: '<path d="M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21Z"/><circle cx="12" cy="9.5" r="2.5"/>', save: '<path d="M5 3h11l3 3v15H5z"/><path d="M8 3v5h7M8 21v-7h8v7"/>',
  search: '<circle cx="11" cy="11" r="6.5"/><path d="m20 20-4.2-4.2"/>', crown: '<path d="M3 8l4.5 4L12 5l4.5 7L21 8l-2 11H5z"/>', star: '<path d="m12 3 2.8 5.7 6.2.9-4.5 4.4 1 6.2L12 17.3 6.5 20.2l1-6.2L3 9.6l6.2-.9z"/>',
  speed: '<path d="M13 3 5 14h6l-1 7 8-11h-6z"/>', accel: '<path d="M4 17a8 8 0 1 1 16 0"/><path d="m12 17 4-6"/>', stamina: '<path d="M3 12h4l2-5 4 10 2-5h6"/>',
  health: '<path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10Z"/>', handling: '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="2"/><path d="M12 4v6M5 15l5-2M19 15l-5-2"/>',
  shoe: '<path d="M6 4c-2 3-3 6-2 10 1 4 4 6 8 6s7-2 8-6c1-4 0-7-2-10h-3c2 3 2 6 1.5 8.5-.5 2-2.3 3.5-4.5 3.5S8 18.5 7.5 16C7 14 7 10 9 4z"/><path d="M5.5 8h2M16.5 8h2M5 12h2M17 12h2"/>',
  brush: '<path d="M4 15h16v3a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2zM6 15V9h12v6M8 9V5M12 9V5M16 9V5"/>', bag: '<path d="M5 8h14l-1 12H6L5 8Z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>',
  clock: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>', user: '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.4 3.6-8 8-8s8 3.6 8 8"/>',
  list: '<path d="M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01"/>', map: '<path d="M9 4 3 6v14l6-2 6 2 6-2V4l-6 2-6-2Z"/><path d="M9 4v14M15 6v14"/>',
  refresh: '<path d="M20 12a8 8 0 1 1-2.3-5.6M20 4v4h-4"/>', rl: '<path d="M4 12a8 8 0 1 0 2.3-5.6M4 4v4h4"/>', rr: '<path d="M20 12a8 8 0 1 1-2.3-5.6M20 4v4h-4"/>',
  back: '<path d="M10 7 5 12l5 5M5 12h14"/>', eye: '<path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/>',
  gold: '<path d="M3 17 6 9h12l3 8z"/><path d="M8 9l1.5-4h5L16 9M3 17h18"/>', heart: '<path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10Z"/>',
  gear: '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M4.2 4.2l2.1 2.1M17.7 17.7l2.1 2.1M2 12h3M19 12h3M4.2 19.8l2.1-2.1M17.7 6.3l2.1-2.1"/>',
  edit: '<path d="M4 20h4L19 9l-4-4L4 16z"/>', flag: '<path d="M5 21V4M5 4h11l-2 4 2 4H5"/>', route: '<circle cx="6" cy="19" r="2"/><circle cx="18" cy="5" r="2"/><path d="M8 19h7a3.5 3.5 0 0 0 0-7H9a3.5 3.5 0 0 1 0-7h7"/>',
  male: '<circle cx="10" cy="14" r="5"/><path d="M14 10l6-6M15 4h5v5"/>', female: '<circle cx="12" cy="9" r="5"/><path d="M12 14v7M9 18h6"/>', box: '<path d="M3 7l9-4 9 4v10l-9 4-9-4z"/><path d="M3 7l9 4 9-4M12 11v10"/>',
  bolt: '<path d="M13 3 5 14h6l-1 7 8-11h-6z"/>',
  saddle: '<path d="M4 10c3 0 5-3 8-3s4 2 8 2c0 4-2 7-6 7H9c-3 0-5-2-5-6Z"/><path d="M7 7c0-2 1-3 2-3M12 16v4M10 20h4"/>',
  blanket: '<path d="M4 6h16v10l-3-2-3 2-2-2-2 2-3-2-3 2z"/><path d="M4 10h16"/>',
  stirrup: '<path d="M12 3v5M8 8h8l2 9H6z"/><path d="M6 17h12"/>',
  horn: '<path d="M9 20h6M12 20v-8M8 12h8c0-4-2-7-4-8-2 1-4 4-4 8Z"/>',
  bedroll: '<rect x="3" y="8" width="18" height="8" rx="4"/><path d="M8 8v8M16 8v8"/>',
  mane: '<path d="M6 20c0-6 2-12 8-16 0 4 2 6 4 7-3 0-4 2-4 5"/><path d="M9 14c2-1 3-3 3-5"/>',
  tail: '<path d="M8 3c0 6 2 9 5 11s3 5 1 7c4-1 6-5 4-9s-6-5-7-9"/>',
  mask: '<path d="M4 9c0-2 4-4 8-4s8 2 8 4-2 7-8 7-8-5-8-7Z"/><circle cx="9" cy="10" r="1.5"/><circle cx="15" cy="10" r="1.5"/>', ticket: '<path d="M4 8a2 2 0 0 0 0 4v4h16v-4a2 2 0 0 1 0-4V4H4z"/>', hammer: '<path d="M14 6l4 4M4 20l9-9M12 4l6 6-3 3-6-6z"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.horse}</svg>`;
const STAT_IC = { speed: 'speed', accel: 'accel', stamina: 'stamina', health: 'health', handling: 'handling' };
const STATS = ['speed', 'accel', 'stamina', 'health', 'handling'];
const TIC = { estabulo: 'horse', treinador: 'trophy', domador: 'lasso', zona: 'pin' };

// raridades (o servidor manda as do config; isto é o padrão)
const RAR0 = [
  { id: 'comum', label: { pt: 'Comum', en: 'Common' }, color: '#9ca1a8' }, { id: 'incomum', label: { pt: 'Incomum', en: 'Uncommon' }, color: '#7e838c' },
  { id: 'raro', label: { pt: 'Raro', en: 'Rare' }, color: '#787e88' }, { id: 'epico', label: { pt: 'Épico', en: 'Epic' }, color: '#757a83' },
  { id: 'lendario', label: { pt: 'Lendário', en: 'Legendary' }, color: '#80858e' }];
const rars = () => (S.d && S.d.rarity) || RAR0;
const rar = (id) => rars().find((r) => r.id === id) || rars()[0];
const rcv = (c) => `--rc:${c};--rca:${c}38;--rcb:${c}4d;--rcs:${c}99`;

const T = {
  pt: {
    close: 'Fechar', save: 'Salvar', del: 'Apagar', delQ: 'Apagar? Clique de novo', go: 'Ir até', all: 'Todos', vip: 'VIP', search: 'Buscar...',
    speed: 'Velocidade', accel: 'Aceleração', stamina: 'Fôlego', health: 'Vida', handling: 'Manejo',
    stableT: 'Estábulo', stableS: 'Compre, cuide e escolha seu companheiro de estrada', horses: 'Cavalos', wagons: 'Carroças', mine: 'Meus cavalos', mywagons: 'Minhas carroças',
    buyCash: 'Comprar', buyGold: 'Comprar', onlyGold: 'Só por Bufunfas', vipOnly: 'Exclusivo VIP', stock: 'Estoque', seasonUntil: 'até %sh', seasonTxt: 'Cavalo sazonal: aparece e some sozinho. Hoje:', pvHint: 'Botão direito e arrastar: girar a câmera · Roda do mouse: aproximar', outStock: 'Esgotado', infinite: 'à vontade',
    preview: 'Ver no curral', backCat: 'Voltar ao catálogo', prevH: 'Anterior', nextH: 'Próximo', rotL: 'Girar', limitH: 'Você já tem o máximo de cavalos (%s).', limitW: 'Você já tem o máximo de carroças (%s).',
    nameIt: 'Dê um nome', gender: 'Sexo', male: 'Macho', female: 'Fêmea', confirm: 'Confirmar', cancel: 'Cancelar', payWith: 'Pagar com', cash: 'Dinheiro', goldN: 'Bufunfas',
    noCat: 'Nada à venda aqui ainda.', noHorses: 'Você ainda não tem cavalos. Escolha um no catálogo!', noWagons: 'Você ainda não tem carroças.',
    main: 'Principal', setMain: 'Tornar principal', callHere: 'Chamar aqui', sell: 'Vender', sellQ: 'Vender? Clique de novo', rename: 'Trocar nome', vipH: 'VIP',
    training: 'Treino', shoes: 'Ferraduras', bond: 'Laço', noShoes: 'Sem ferraduras', km: 'km', level: 'nível', hurt: 'Ferido', hurtTxt: 'Este cavalo está ferido.',
    treat: 'Tratar', autoIn: 'Ou espere %s e ele se recupera sozinho.', base: 'cadastro', bonus: 'treino/ferradura/laço', over: 'acima do limite',
    takeOut: 'Retirar', outNow: 'Está fora', wagonSlots: '%s espaços · %s kg', saddlebag: 'Alforje', card: 'Ficha do cavalo',
    trainerT: 'Treinador', trainerS: 'Pista, ferraduras e tudo para o seu cavalo', train: 'Treino', shop: 'Loja', noHorseHere: 'Traga o seu cavalo principal até aqui (montado ou do lado).',
    trainLv: 'Nível de treino', startTrain: 'Começar treino', points: 'pontos', time: 'tempo', price: 'preço', rest: 'Descansando', ready: 'Pronto',
    maxed: 'Treino completo!', noCourse: 'A pista ainda não foi montada pelo treinador.', trainHow: 'Monte no cavalo e passe por todos os pontos da pista antes do tempo acabar. Cada treino concluído sobe 1 nível.',
    shoeNow: 'Ferradura atual', shoeIt: 'Ferrar', durab: 'dura ~%s km', jobNote: 'Você é ferrador: segure ALT perto do cavalo de outra pessoa → Oferecer ferragem. Compre os jogos de ferradura na Loja.',
    buy: 'Comprar', have: 'você tem',
    tamerT: 'Domador', tamerS: 'Lace, dome e traga os selvagens para o curral', clockIn: 'Bater o ponto', clockOut: 'Encerrar turno', onShift: 'Em serviço', offShift: 'Fora de serviço',
    earned: 'Ganhou', delivered: 'Entregues', zones: 'Zonas', payTable: 'Pagamento por raridade', how: 'Como funciona', noZones: 'Nenhuma zona cadastrada.', jobNo: 'Este emprego é só para domadores.',
    how1: 'Bata o ponto e use o Mapa dos cavalos (na bolsa) para ver as zonas.', how2: 'Chegue na zona, lace um cavalo e monte nele.', how3: 'Segure firme: A / D para manter o equilíbrio até a barra encher.',
    how4: 'Leve o domado até aqui. Segure ALT: entregar (recebe) ou ficar com ele (taxa).', keepFee: 'Ficar com um domado', tamedNow: 'Domados com você',
    keepT: 'Ficar com ele', keepS: 'Ele vira seu cavalo e vai para o estábulo.', fee: 'Taxa de registro',
    offerT: 'Oferecer ferragem', offerS: 'Escolha a ferradura e quanto vai cobrar', yourPrice: 'Seu preço', youGet: 'Você recebe %s (%s%)', send: 'Enviar proposta', noKit: 'sem o jogo na bolsa',
    offerIn: 'Proposta de ferragem', offerTxt: '%s quer ferrar %s com %s.', accept: 'Aceitar e pagar', decline: 'Recusar',
    adminT: 'Estábulo · Cadastro', adminS: 'Estábulos, treinador, domador, zonas e o catálogo', ptsT: 'Pontos', catT: 'Catálogo', hT: 'Cavalos dos jogadores', logT: 'Registro',
    newPt: 'Novo ponto', pick: 'Escolha um ponto ao lado ou crie um novo.', type: 'Tipo', label: 'Nome', npcM: 'Modelo do NPC (vazio = padrão)', blip: 'Mostrar no mapa', radius: 'Raio da zona (m)',
    aimPlace: 'Posicionar com a mira', aimMove: 'Mover com a mira', pvSpot: 'Vitrine do curral', wSpot: 'Vaga da carroça', set: 'definida', notSet: 'não definida',
    course: 'Pista de treino', recNew: 'Gravar pista nova', recMore: 'Continuar gravando', limitS: 'Tempo da pista (s · 0 = automático)', newHint: 'Preencha e clique em "Posicionar com a mira": aponte o lugar e clique esquerdo.',
    h_estabulo: 'Cavalariço: vende cavalos e carroças. Defina a vitrine (onde o cavalo aparece para ver) e a vaga da carroça.',
    h_treinador: 'Treinador: pista de treino (grave os pontos cavalgando) e ferraduras.', h_domador: 'Curral do domador: bater o ponto e entregar os domados.',
    h_zona: 'Zona onde aparecem cavalos selvagens para quem está de domador.', zCount: 'Cavalos ao mesmo tempo', zWild: 'Cavalos desta zona', zChance: 'Chance',
    zHint: 'Escolha quais cavalos nascem aqui, a raridade (quanto paga) e a chance de cada um. Lista vazia = usa a lista do tipo de área. O tipo de área muda a dificuldade da doma e o nível de domador exigido.', zEmpty: 'Vazia: usa a lista do tipo de área (em cinza).', zAdd: 'Adicionar cavalo', newItem: 'Novo', seed: 'Importar catálogo padrão', kind: 'Tipo',
    model: 'Modelo do jogo', custom: 'ou digite o modelo', breed: 'Raça', rarityL: 'Raridade', priceL: 'Preço ($ · 0 = não vende por dinheiro)', goldL: 'Preço em Bufunfas (0 = não vende por Bufunfas)',
    vipL: 'Só VIP (só por Bufunfas)', enabled: 'À venda', stockL: 'Estoque (-1 = infinito)', sortL: 'Ordem', descr: 'Descrição', slots: 'Espaços do baú', weight: 'Peso (g)',
    seeModel: 'Ver modelo', total: 'Total dos atributos', pickItem: 'Escolha um item ao lado ou crie um novo.', giveT: 'Dar cavalo ou carroça', player: 'Jogador', item: 'Item', give: 'Dar',
    heal: 'Curar', setTrain: 'Treino', owner: 'Dono', noLogs: 'Nada registrado ainda.', saved: 'Salvo.', hideN: 'escondido',
    shoeT: 'Ferragem', shoeH: 'Aperte ESPAÇO (ou clique) quando a agulha estiver no verde. No meio = perfeito.', quality: 'Qualidade', hoof: ['DE', 'DD', 'TE', 'TD'],
    tameT: 'Doma', tameH: 'A / D para ficar na faixa verde. Encheu a barra = domado. Bateu na ponta = perde uma bolinha (acabou = cai). Cuidado com o coice (!).', calm: 'Calma',
    age: 'Idade', ageOf: '%s de %s dias', lifeLeft: 'faltam %s', noLife: 'Não envelhece', foal: 'Potro', foalTxt: 'Ainda é potro: fica adulto em %s.',
    preg: 'Prenha', pregTxt: 'Prenha: o potro nasce em %s.', line: 'Linhagem', father: 'Pai', mother: 'Mãe', gen: 'Geração', foalsN: 'Potros', origin: 'origem',
    mapNeed: 'Compre para ver as zonas no mapa (e usar o GPS).', mapHave: 'Use na bolsa para mostrar ou esconder as zonas (em serviço).',
    itT: 'Itens', itGarden: 'Itens do Estábulo', itTamer: 'Domador', itCare: 'Cuidados e comida', soldAt: 'Vendido no %s', atTrainer: 'treinador', atTamer: 'curral do domador',
    notSold: 'Não é vendido aqui', missing: 'não existe no rsg-core', takeIt: 'Pegar', itHint: 'Todos os itens que o estábulo usa: para que servem e onde comprar. "Pegar" coloca na sua bolsa para testar.',
    free: 'Cruzamento liberado', freeOn: 'Liberar cruzamento', freeOff: 'Bloquear cruzamento', freeTxt: 'Liberado pelo admin: cruza fora da idade, sem laço e sem descanso. Os dois liberados = qualquer pessoa cruza (sem emprego).',
    customize: 'Customizar', tackT: 'Customizar', none: 'Nenhuma', original: 'Original', free0: 'grátis', owned: 'Comprado', cart: 'A pagar',
    cartEmpty: 'Nada novo. Peças que este cavalo já tem trocam de graça.', totalL: 'Total', payFor: 'Pagar %s e salvar', needSaddle: 'Compre uma sela primeiro.',
    noSaddleWarn: 'Sem sela o cavalo não pode ser montado.', noSaddleT: 'Sem sela', tackHint: 'Clique para provar no cavalo. Só paga o que ainda não comprou para ele.',
    tjob: 'Domador', tbreed: 'Cruzamento', tLevel: 'Nível de domador', xpTo: '%s xp para o nível %s', maxLv: 'Nível máximo!', keepNeed: 'Ficar com um domado: nível %s',
    tamedN: 'Domados', bredN: 'Potros', lvlNeed: 'nível %s', tierL: 'Tipo de área', locked: 'bloqueada',
    brS: 'Escolha um macho e uma fêmea seus e leve ao curral', stallion: 'Macho', mare: 'Fêmea', pickM: 'Escolha o macho', pickF: 'Escolha a égua', brGo: 'Levar ao curral',
    brNeedJob: 'Só quem tem o emprego de domador (setado) pode cruzar.', brNeedLv: 'Precisa ser domador nível %s para cruzar.', brCost: 'Custo', brChance: 'Chance',
    brChanceTxt: '%s% + até %s% pelo minijogo', brPredict: 'O potro pode nascer com', brUp: '%s% de chance de nascer %s', inbred: 'Parentes próximos: o potro nasce mais fraco.',
    brGest: 'Prenhez', brGrow: 'Cresce em', brSlots: 'Vagas', brRules: 'Como funciona', brNone: 'Você precisa de um macho e uma fêmea adultos.', ok: 'pronto', genN: 'geração %s',
    brRule1: 'Macho e fêmea seus, adultos (na idade fértil) e com laço %s ou mais.', brRule2: 'No curral você conduz o casal no ritmo: quanto melhor, maior a chance e melhor o potro.',
    brRule3: 'A égua fica prenha por %s. O potro nasce sozinho no seu estábulo.', brRule4: 'O potro cresce por %s antes de poder ser montado. Cada cavalo tem até %s potros na vida.',
    bgT: 'Conduzir o casal', bgH: 'Aperte ESPAÇO quando o anel encostar no coração.', bgDone: 'Sintonia', tameStr: 'Força',
    ageSet: 'Idade (dias)', birthNow: 'Nascer / crescer agora',
    trainHud: 'Pista de treino', lvUp: 'Treino concluído', lvTxt: '%s chegou ao nível %s',
  },
  en: {
    close: 'Close', save: 'Save', del: 'Delete', delQ: 'Delete? Click again', go: 'Go to', all: 'All', vip: 'VIP', search: 'Search...',
    speed: 'Speed', accel: 'Acceleration', stamina: 'Stamina', health: 'Health', handling: 'Handling',
    stableT: 'Stable', stableS: 'Buy, care for and pick your road companion', horses: 'Horses', wagons: 'Wagons', mine: 'My horses', mywagons: 'My wagons',
    buyCash: 'Buy', buyGold: 'Buy', onlyGold: 'Bufunfas only', vipOnly: 'VIP exclusive', stock: 'Stock', seasonUntil: 'until %sh', seasonTxt: 'Seasonal horse: it comes and goes on its own. Today:', pvHint: 'Right click and drag: orbit the camera · Mouse wheel: zoom', outStock: 'Sold out', infinite: 'plenty',
    preview: 'See in the corral', backCat: 'Back to catalog', prevH: 'Previous', nextH: 'Next', rotL: 'Turn', limitH: 'You already have the max horses (%s).', limitW: 'You already have the max wagons (%s).',
    nameIt: 'Give it a name', gender: 'Sex', male: 'Stallion', female: 'Mare', confirm: 'Confirm', cancel: 'Cancel', payWith: 'Pay with', cash: 'Money', goldN: 'Bufunfas',
    noCat: 'Nothing for sale here yet.', noHorses: 'You have no horses yet. Pick one from the catalog!', noWagons: 'You have no wagons yet.',
    main: 'Main', setMain: 'Make main', callHere: 'Bring it here', sell: 'Sell', sellQ: 'Sell? Click again', rename: 'Rename', vipH: 'VIP',
    training: 'Training', shoes: 'Horseshoes', bond: 'Bond', noShoes: 'No horseshoes', km: 'km', level: 'level', hurt: 'Injured', hurtTxt: 'This horse is injured.',
    treat: 'Treat', autoIn: 'Or wait %s and it recovers on its own.', base: 'base', bonus: 'training/shoes/bond', over: 'above the limit',
    takeOut: 'Take out', outNow: 'Out now', wagonSlots: '%s slots · %s kg', saddlebag: 'Saddlebag', card: 'Horse card',
    trainerT: 'Trainer', trainerS: 'Course, horseshoes and everything for your horse', train: 'Training', shop: 'Shop', noHorseHere: 'Bring your main horse here (riding it or next to you).',
    trainLv: 'Training level', startTrain: 'Start training', points: 'points', time: 'time', price: 'price', rest: 'Resting', ready: 'Ready',
    maxed: 'Fully trained!', noCourse: 'The trainer has not set up the course yet.', trainHow: 'Ride your horse through every point of the course before time runs out. Each finished run is +1 level.',
    shoeNow: 'Current shoes', shoeIt: 'Shoe it', durab: 'lasts ~%s km', jobNote: 'You are a farrier: hold ALT next to someone else\'s horse → Offer horseshoeing. Buy shoe sets in the Shop.',
    buy: 'Buy', have: 'you have',
    tamerT: 'Horse tamer', tamerS: 'Rope, break and bring wild horses to the corral', clockIn: 'Clock in', clockOut: 'End shift', onShift: 'On duty', offShift: 'Off duty',
    earned: 'Earned', delivered: 'Delivered', zones: 'Zones', payTable: 'Pay by rarity', how: 'How it works', noZones: 'No zone set yet.', jobNo: 'This job is only for horse tamers.',
    how1: 'Clock in and use the Horse map (in your bag) to see the zones.', how2: 'Reach a zone, rope a horse and get on it.', how3: 'Hold on: A / D to keep balance until the bar fills.',
    how4: 'Bring the tamed horse here. Hold ALT: deliver (get paid) or keep it (fee).', keepFee: 'Keep a tamed horse', tamedNow: 'Tamed with you',
    keepT: 'Keep it', keepS: 'It becomes your horse and goes to the stable.', fee: 'Registration fee',
    offerT: 'Offer horseshoeing', offerS: 'Pick the shoes and how much you charge', yourPrice: 'Your price', youGet: 'You get %s (%s%)', send: 'Send offer', noKit: 'no set in your bag',
    offerIn: 'Horseshoeing offer', offerTxt: '%s wants to shoe %s with %s.', accept: 'Accept and pay', decline: 'Decline',
    adminT: 'Stable · Setup', adminS: 'Stables, trainer, tamer, zones and the catalog', ptsT: 'Points', catT: 'Catalog', hT: 'Player horses', logT: 'Log',
    newPt: 'New point', pick: 'Pick a point on the side or create a new one.', type: 'Type', label: 'Name', npcM: 'NPC model (empty = default)', blip: 'Show on map', radius: 'Zone radius (m)',
    aimPlace: 'Place with aim', aimMove: 'Move with aim', pvSpot: 'Corral showcase', wSpot: 'Wagon spot', set: 'set', notSet: 'not set',
    course: 'Training course', recNew: 'Record new course', recMore: 'Keep recording', limitS: 'Course time (s · 0 = automatic)', newHint: 'Fill it in and click "Place with aim": point at the spot and left click.',
    h_estabulo: 'Stablehand: sells horses and wagons. Set the showcase (where the horse appears to look at) and the wagon spot.',
    h_treinador: 'Trainer: training course (record the points riding) and horseshoes.', h_domador: 'Tamer corral: clock in and deliver tamed horses.',
    h_zona: 'Zone where wild horses show up for on-duty tamers.', zCount: 'Horses at once', zWild: 'Horses in this zone', zChance: 'Chance',
    zHint: 'Pick which horses spawn here, their rarity (how much it pays) and the chance of each. Empty list = uses the area type list. The area type sets the taming difficulty and the tamer level needed.', zEmpty: 'Empty: uses the area type list (in grey).', zAdd: 'Add horse', newItem: 'New', seed: 'Import default catalog', kind: 'Type',
    model: 'Game model', custom: 'or type the model', breed: 'Breed', rarityL: 'Rarity', priceL: 'Price ($ · 0 = not sold for money)', goldL: 'Bufunfas price (0 = not sold for Bufunfas)',
    vipL: 'VIP only (Bufunfas only)', enabled: 'For sale', stockL: 'Stock (-1 = infinite)', sortL: 'Order', descr: 'Description', slots: 'Chest slots', weight: 'Weight (g)',
    seeModel: 'See model', total: 'Stats total', pickItem: 'Pick an item on the side or create a new one.', giveT: 'Give a horse or wagon', player: 'Player', item: 'Item', give: 'Give',
    heal: 'Heal', setTrain: 'Training', owner: 'Owner', noLogs: 'Nothing logged yet.', saved: 'Saved.', hideN: 'hidden',
    shoeT: 'Shoeing', shoeH: 'Press SPACE (or click) when the needle is in the green. Middle = perfect.', quality: 'Quality', hoof: ['FL', 'FR', 'HL', 'HR'],
    tameT: 'Breaking', tameH: 'A / D to stay in the green. Bar full = tamed. Hitting the edge costs a dot (none left = you fall). Watch out for the buck (!).', calm: 'Calm',
    age: 'Age', ageOf: '%s of %s days', lifeLeft: '%s left', noLife: 'Does not age', foal: 'Foal', foalTxt: 'Still a foal: grown in %s.',
    preg: 'Pregnant', pregTxt: 'Pregnant: the foal is born in %s.', line: 'Bloodline', father: 'Sire', mother: 'Dam', gen: 'Generation', foalsN: 'Foals', origin: 'origin',
    mapNeed: 'Buy it to see the zones on the map (and use GPS).', mapHave: 'Use it from your bag to show or hide the zones (on duty).',
    itT: 'Items', itGarden: 'Stable items', itTamer: 'Tamer', itCare: 'Care and food', soldAt: 'Sold at the %s', atTrainer: 'trainer', atTamer: 'tamer corral',
    notSold: 'Not sold here', missing: 'not in rsg-core', takeIt: 'Take', itHint: 'Every item the stable uses: what it does and where to buy it. "Take" puts it in your bag for testing.',
    free: 'Breeding unlocked', freeOn: 'Unlock breeding', freeOff: 'Lock breeding', freeTxt: 'Unlocked by an admin: breeds outside the age, with no bond and no rest. Both unlocked = anyone can breed them (no job).',
    customize: 'Customize', tackT: 'Customize', none: 'None', original: 'Original', free0: 'free', owned: 'Owned', cart: 'To pay',
    cartEmpty: 'Nothing new. Pieces this horse already has swap for free.', totalL: 'Total', payFor: 'Pay %s and save', needSaddle: 'Buy a saddle first.',
    noSaddleWarn: 'Without a saddle the horse cannot be ridden.', noSaddleT: 'No saddle', tackHint: 'Click to try it on the horse. You only pay for what it does not have yet.',
    tjob: 'Tamer', tbreed: 'Breeding', tLevel: 'Tamer level', xpTo: '%s xp to level %s', maxLv: 'Max level!', keepNeed: 'Keep a tamed horse: level %s',
    tamedN: 'Tamed', bredN: 'Foals', lvlNeed: 'level %s', tierL: 'Area type', locked: 'locked',
    brS: 'Pick a stallion and a mare of yours and bring them to the corral', stallion: 'Stallion', mare: 'Mare', pickM: 'Pick the stallion', pickF: 'Pick the mare', brGo: 'Bring to the corral',
    brNeedJob: 'Only people with the horse tamer job (set) can breed.', brNeedLv: 'You need to be a level %s tamer to breed.', brCost: 'Cost', brChance: 'Chance',
    brChanceTxt: '%s% + up to %s% from the minigame', brPredict: 'The foal can be born with', brUp: '%s% chance of being born %s', inbred: 'Close relatives: the foal is born weaker.',
    brGest: 'Pregnancy', brGrow: 'Grows in', brSlots: 'Spots', brRules: 'How it works', brNone: 'You need an adult stallion and an adult mare.', ok: 'ready', genN: 'generation %s',
    brRule1: 'A stallion and a mare of yours, adults (breeding age) and with bond %s or more.', brRule2: 'At the corral you lead the pair to the rhythm: the better, the higher the chance and the better the foal.',
    brRule3: 'The mare stays pregnant for %s. The foal is born on its own at your stable.', brRule4: 'The foal grows for %s before it can be ridden. Each horse has up to %s foals in its life.',
    bgT: 'Lead the pair', bgH: 'Press SPACE when the ring touches the heart.', bgDone: 'Harmony', tameStr: 'Strength',
    ageSet: 'Age (days)', birthNow: 'Birth / grow now',
    trainHud: 'Training course', lvUp: 'Training done', lvTxt: '%s reached level %s',
  },
};
const t = (k, ...a) => { let s = (T[S.lang] || T.pt)[k] ?? k; a.forEach((v) => { s = String(s).replace(/%s/, v); }); return s; };

// ---------------------------------------------------------------------------- desenho do cavalo na cor da pelagem
let SVGN = 0;
const BODY = 'M44 46C60 40 84 41 110 39C121 37 127 25 136 16C143 9 150 7 156 10L160 3L163 11C169 17 179 29 185 39C188 44 186 50 180 50C173 50 166 47 160 45C154 43 150 47 146 53C141 60 137 66 135 73C134 81 135 87 133 93L137 113C138 121 137 128 139 134L131 134C129 128 129 120 127 113L124 99C112 101 92 101 75 99C71 107 73 118 75 127C76 131 77 133 73 134L66 134C66 127 64 118 61 109C57 101 51 97 47 91C43 85 41 74 41 63C41 56 42 50 44 46Z';
const FARLEGS = 'M121 98L119 114C118 122 119 128 117 133L111 133C112 127 113 120 114 112L114 99ZM88 100C86 108 87 118 88 126C88 130 89 132 85 133L79 133C80 126 80 117 80 109Z';
const MANE = 'M136 16C143 9 150 7 156 10C152 14 149 20 146 27C142 34 138 40 132 44C127 46 122 45 118 43C126 37 131 26 136 16Z';
const TAIL = 'M44 47C36 52 31 62 29 74C27 86 24 96 18 104C26 102 32 94 36 84C38 77 40 70 42 63Z';
const HOOVES = 'M131 130h8v5h-8zM66 130h9v5h-9z';
function patternDefs(id, p, c1, c2) {
  if (p === 'dapple') return `<pattern id="p${id}" width="14" height="14" patternUnits="userSpaceOnUse"><circle cx="4" cy="4" r="3.4" fill="#fff" opacity=".22"/><circle cx="11" cy="10" r="2.6" fill="#fff" opacity=".18"/></pattern>`;
  if (p === 'spots') return `<pattern id="p${id}" width="18" height="16" patternUnits="userSpaceOnUse"><circle cx="5" cy="5" r="2.6" fill="${c2}" opacity=".85"/><circle cx="13" cy="12" r="2" fill="${c2}" opacity=".8"/><circle cx="15" cy="3" r="1.3" fill="${c2}" opacity=".7"/></pattern>`;
  if (p === 'roan') return `<pattern id="p${id}" width="6" height="6" patternUnits="userSpaceOnUse"><circle cx="1.5" cy="1.5" r=".9" fill="#fff" opacity=".35"/><circle cx="4.5" cy="4.2" r=".8" fill="#fff" opacity=".28"/></pattern>`;
  if (p === 'brindle') return `<pattern id="p${id}" width="10" height="10" patternUnits="userSpaceOnUse" patternTransform="rotate(70)"><rect width="3" height="10" fill="${c2}" opacity=".45"/></pattern>`;
  return '';
}
const ICONS = { horse: 'animal_horse.png', wagon: 'generic_coach.png' };
function horseSVG(model, cls) { return `<img class="hico horse ${cls || ''}" src="${S.img}${(S.icons || ICONS).horse}" alt="">`; }
function wagonSVG(cls) { return `<img class="hico wagon ${cls || ''}" src="${S.img}${(S.icons || ICONS).wagon}" alt="">`; }
const artOf = (kind, model, cls) => kind === 'wagon' ? wagonSVG(cls) : horseSVG(model, cls);
const breedOf = (model) => { const h = HORSE_BY_MODEL[model]; if (!h) return ''; const b = BREEDS[h[1]] || BREEDS.other; return `${b[S.lang === 'en' ? 1 : 0]} · ${S.lang === 'en' ? h[3] : h[2]}`; };

// barras de atributo: branco = cadastro · ciano = bônus · dourado = acima de 10
function segs(base, eff, max) {
  max = max || 12;
  let h = '';
  for (let i = 0; i < max; i++) {
    let c = i < base ? 'on' : (i < eff ? 'bo' : '');
    if (i >= 10) c += ' over';
    h += `<i class="${c}"></i>`;
  }
  return `<div class="segs" style="--n:${max}">${h}</div>`;
}
function statBlock(stats, eff, max, legend) {
  eff = eff || stats;
  return `<div class="stats">${STATS.map((k) => `<div class="st"><span>${ic(STAT_IC[k])}${esc(t(k))}</span>${segs(stats[k] || 0, eff[k] || stats[k] || 0, max)}<b>${eff[k] || stats[k] || 0}</b></div>`).join('')}
    ${legend ? `<div class="legend"><span><i style="background:#fff"></i>${esc(t('base'))}</span><span><i style="background:var(--accent)"></i>${esc(t('bonus'))}</span><span><i style="background:var(--gold)"></i>${esc(t('over'))}</span></div>` : ''}</div>`;
}
const pips = (n, max, big) => `<span class="pips${big ? ' big' : ''}">${Array.from({ length: max }, (_, i) => `<i class="${i < n ? 'on' : ''}"></i>`).join('')}</span>`;

// ---------------------------------------------------------------------------- base
function toast(msg, kind) {
  const el = document.createElement('div');
  el.className = 'toast ' + (kind || '');
  el.textContent = msg;
  $('toasts').appendChild(el);
  setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 320); }, 4200);
}
function head(title, sub, icon, extra) {
  return `<div class="head"><span class="sticker">${ic(icon)}</span><div class="tt"><h1>${esc(title)}</h1><p>${esc(sub || '')}</p></div>${extra || ''}
    <button class="hb" data-a="lang">${S.lang.toUpperCase()}</button><button class="hb x" data-a="close">${ic('x')}</button></div>`;
}
function bindHead(root) {
  root.querySelectorAll('[data-a="close"]').forEach((b) => b.onclick = close);
  root.querySelectorAll('[data-a="lang"]').forEach((b) => b.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); });
}
function tabs(list, cur) {
  return `<div class="tabs">${list.map(([k, i, n]) => `<button class="tab${cur === k ? ' on' : ''}" data-t="${k}">${ic(i)}${esc(t(k))}${n ? `<span class="n">${n}</span>` : ''}</button>`).join('')}</div>`;
}
function bindTabs(root, fn) { root.querySelectorAll('[data-t]').forEach((b) => b.onclick = () => { S.tab = b.dataset.t; S.sel = null; S.ed = null; fn(); }); }
const tog = (k, on, lbl) => `<label class="toggle${on ? ' on' : ''}" data-tog="${k}"><span></span>${esc(lbl)}</label>`;
function confirmBtn(b, fn, lbl) {
  if (!b) return;
  const orig = b.innerHTML;
  b.onclick = () => {
    if (b.dataset.armed) { fn(); return; }
    b.dataset.armed = '1'; b.innerHTML = `${ic('trash')} ${esc(lbl || t('delQ'))}`; b.classList.add('solid');
    setTimeout(() => { if (b.isConnected) { delete b.dataset.armed; b.innerHTML = orig; b.classList.remove('solid'); } }, 2600);
  };
}
const chipCash = (v) => `<span class="chip cash">$ <b>${Number(v || 0).toFixed(2)}</b></span>`;
const chipGold = (v) => `<span class="chip gold">${goldi()}<b id="goldchip">${num(v)}</b></span>`;
function modal(html, bind) {
  const m = $('modal');
  m.innerHTML = `<div class="mcard">${html}</div>`;
  m.hidden = false;
  m.onclick = (e) => { if (e.target === m) closeModal(); };
  if (bind) bind(m);
}
function closeModal() { $('modal').hidden = true; $('modal').innerHTML = ''; }

// ---------------------------------------------------------------------------- ESTÁBULO
function stableView() {
  if (S.tk) { tackView(); return; }
  if (S.wc) { wcView(); return; }
  const d = S.d, root = $('panel');
  S.tab = S.tab || 'horses';
  root.className = 'panel stable' + (S.pv ? ' side' : '');
  root.hidden = false;
  const nh = (d.horses || []).length, nw = (d.wagons || []).length;
  root.innerHTML = head(d.point && d.point.label ? d.point.label : t('stableT'), t('stableS'), 'horse', chipCash(d.cash) + (d.goldOn ? chipGold(S.gold || d.gold) : '')) +
    tabs([['horses', 'horse'], ['wagons', 'wagon'], ['mine', 'heart', nh], ['mywagons', 'box', nw]], S.tab) + `<div class="shop" id="sb"></div>`;
  bindHead(root); bindTabs(root, () => { if (S.pv) { S.pv = false; post('previewEnd'); } stableView(); });
  const sb = $('sb');
  if (S.tab === 'mine') mineTab(sb);
  else if (S.tab === 'mywagons') myWagonsTab(sb);
  else shopTab(sb, S.tab === 'wagons' ? 'wagon' : 'horse');
}

function shopTab(sb, kind) {
  const d = S.d;
  const all = (d.catalog || []).filter((c) => c.kind === kind);
  const q = S.q.toLowerCase();
  const list = all.filter((c) => (S.filt === 'all' || (S.filt === 'vip' ? c.vip : c.rarity === S.filt)) &&
    (!q || (c.label + ' ' + c.model + ' ' + (c.breed || '') + ' ' + breedOf(c.model)).toLowerCase().includes(q)));
  if (!S.sel || !all.find((c) => c.id === S.sel)) S.sel = (list[0] || all[0] || {}).id;
  sb.innerHTML = `<div class="shop-l">
      <div class="filters"><button class="fchip${S.filt === 'all' ? ' on' : ''}" data-f="all">${esc(t('all'))}</button>
        ${rars().filter((r) => all.some((c) => c.rarity === r.id)).map((r) => `<button class="fchip${S.filt === r.id ? ' on' : ''}" data-f="${r.id}" style="--c:${r.color}"><i></i>${esc(L(r.label))}</button>`).join('')}
        <button class="fchip vipf${S.filt === 'vip' ? ' on' : ''}" data-f="vip">${ic('crown')}${esc(t('vip'))}</button>
        <span class="grow"></span><div class="search">${ic('search')}<input class="inp" id="q" placeholder="${esc(t('search'))}" value="${esc(S.q)}"></div></div>
      <div class="hgrid">${list.map((c) => card(c)).join('') || `<div class="empty">${esc(t('noCat'))}</div>`}</div>
    </div><div class="detail" id="det"></div>`;
  sb.querySelectorAll('[data-f]').forEach((b) => b.onclick = () => { S.filt = b.dataset.f; stableView(); });
  const qi = $('q'); qi.oninput = () => { S.q = qi.value; const pos = qi.selectionStart; stableView(); const n = $('q'); n.focus(); n.setSelectionRange(pos, pos); };
  sb.querySelectorAll('[data-c]').forEach((b) => b.onclick = () => { S.sel = Number(b.dataset.c); if (S.pv) { const c = all.find((x) => x.id === S.sel); if (c) post('preview', { model: c.model, kind: c.kind }); } stableView(); });
  detail($('det'), all.find((c) => c.id === S.sel));
}
function card(c) {
  const r = rar(c.rarity);
  const out = c.stock === 0;
  const avg = STATS.reduce((a, k) => a + (c.stats[k] || 0), 0);
  return `<button class="hcard${S.sel === c.id ? ' sel' : ''}${c.vip ? ' vip' : ''}${out ? ' out' : ''}" data-c="${c.id}" style="${rcv(r.color)}">
    ${c.vip ? `<span class="crown tag vip">${ic('crown')}VIP</span>` : ''}
    <div class="hc-art">${artOf(c.kind, c.model)}</div>
    <div class="hc-top"><span class="hc-r">${esc(L(r.label))}</span>${c.season ? `<span class="hc-r">${ic('clock')}${c.season.untilH != null && c.season.untilH < 24 ? esc(t('seasonUntil', c.season.untilH)) : ''}</span>` : ''}</div>
    <b class="nm">${esc(c.label)}</b><small>${esc(c.kind === 'horse' ? (c.breed || breedOf(c.model)) : (WAGON_BY_MODEL[c.model] ? WAGON_BY_MODEL[c.model][S.lang === 'en' ? 2 : 1] : c.model))}</small>
    ${c.kind === 'horse' ? `<div class="hc-mini">${STATS.map((k) => `<span><i style="width:${(c.stats[k] || 0) * 10}%"></i></span>`).join('')}</div>` : ''}
    <div class="hc-price">${c.price > 0 && !c.vip ? `<span class="c">${money(c.price)}</span>` : ''}${c.gold > 0 && S.d.goldOn !== false ? `<span class="g">${goldi()}${num(c.gold)}</span>` : ''}
      ${out ? `<span class="tag red">${esc(t('outStock'))}</span>` : ''}</div></button>`;
}
function detail(el, c) {
  if (!c) { el.innerHTML = `<div class="empty big">${ic('horse')}<p>${esc(t('noCat'))}</p></div>`; return; }
  const d = S.d, r = rar(c.rarity), horse = c.kind === 'horse';
  const mine = horse ? (d.horses || []).length : (d.wagons || []).length;
  const max = horse ? d.maxH : d.maxW;
  const full = mine >= max;
  const out = c.stock === 0;
  const canCash = !c.vip && c.price > 0, canGold = c.gold > 0 && d.goldOn;
  const gold = S.gold || d.gold || 0;
  // ver no curral: ir passando pelos cavalos (ou carroças) do filtro escolhido, sem voltar ao catálogo
  let pool = (d.catalog || []).filter((x) => x.kind === c.kind && (S.filt === 'all' || (S.filt === 'vip' ? x.vip : x.rarity === S.filt)));
  if (!pool.some((x) => x.id === c.id)) pool = (d.catalog || []).filter((x) => x.kind === c.kind);
  const idx = pool.findIndex((x) => x.id === c.id);
  const pvStep = (k) => { const n = pool[(idx + k + pool.length) % pool.length]; if (!n) return; S.sel = n.id; post('preview', { model: n.model, kind: n.kind }); stableView(); };
  el.innerHTML = `${S.pv && pool.length > 1 ? `<div class="pvnav"><button class="btn gh" id="pvPrev">‹ ${esc(t('prevH'))}</button><span>${idx + 1} / ${pool.length}</span><button class="btn gh" id="pvNext">${esc(t('nextH'))} ›</button></div>` : ''}
    <div class="stage${horse ? '' : ' wag'}" style="${rcv(r.color)}">${artOf(c.kind, c.model)}
      <span class="ribbon">${esc(L(r.label))}</span>${c.vip ? `<span class="vipr tag vip">${ic('crown')}${esc(t('vipOnly'))}</span>` : ''}
      <span class="stock">${esc(t('stock'))}: ${c.stock < 0 ? esc(t('infinite')) : c.stock}</span></div>
    <div class="d-name"><h2>${esc(c.label)}</h2><p>${esc(horse ? (c.breed || breedOf(c.model)) : t('wagonSlots', c.slots, Math.round(c.weight / 1000)))}</p></div>
    ${c.descr ? `<p class="descr">${esc(c.descr)}</p>` : ''}
    ${c.season ? `<p class="descr">${esc(t('seasonTxt'))} ${esc([c.season.period ? L(c.season.period) : '', c.season.weather ? L(c.season.weather) : ''].filter(Boolean).join(' · '))}</p>` : ''}
    ${horse ? statBlock(c.stats, c.stats, d.maxRank || 12) : ''}
    ${full ? `<div class="dead">${ic('x')}${esc(t(horse ? 'limitH' : 'limitW', max))}</div>` : ''}
    <div class="buyrow${canCash && canGold ? '' : ' one'}">
      ${canCash ? `<button class="btn cy" data-buy="cash" ${full || out || d.cash < c.price ? 'disabled' : ''}>${ic('bag')}${esc(t('buyCash'))} ${money(c.price)}</button>` : ''}
      ${canGold ? `<button class="btn gold" data-buy="gold" ${full || out || gold < c.gold ? 'disabled' : ''}>${goldi()}${esc(t('buyGold'))} ${num(c.gold)}</button>` : ''}
      ${!canCash && !canGold ? `<button class="btn" disabled>${esc(t('onlyGold'))}</button>` : ''}
    </div>
    <div class="pvrow">${S.pv ? `<button class="btn gh" data-rot="-25">${ic('rl')}</button><button class="btn gh" id="pvBack">${ic('back')}${esc(t('backCat'))}</button><button class="btn gh" data-rot="25">${ic('rr')}</button>`
      : `<button class="btn gh" id="pvGo">${ic('eye')}${esc(t('preview'))}</button>`}</div>
    ${S.pv ? `<p class="pvhint">${esc(t('pvHint'))}</p>` : ''}`;
  el.querySelectorAll('[data-buy]').forEach((b) => b.onclick = () => buyModal(c, b.dataset.buy));
  if ($('pvGo')) $('pvGo').onclick = () => { S.pv = true; post('preview', { model: c.model, kind: c.kind }); stableView(); };
  if ($('pvBack')) $('pvBack').onclick = () => { S.pv = false; post('previewEnd'); stableView(); };
  if (S.pv) { const pn = $('panel'); if (pn) pn.scrollTop = 0; el.scrollTop = 0; }   // ver no curral: sempre mostra o topo (categoria, nome e atributos)
  if ($('pvPrev')) $('pvPrev').onclick = () => pvStep(-1);
  if ($('pvNext')) $('pvNext').onclick = () => pvStep(1);
  el.querySelectorAll('[data-rot]').forEach((b) => b.onclick = () => post('previewRot', { d: Number(b.dataset.rot) }));
}
function buyModal(c, pay) {
  const horse = c.kind === 'horse';
  let gender = 'male';
  modal(`<h2>${esc(c.label)}</h2><p>${esc(t('payWith'))}: <b>${pay === 'gold' ? `${num(c.gold)} ${esc(t('goldN'))}` : money(c.price)}</b></p>
    <label class="f">${esc(t('nameIt'))}<input class="inp" id="bn" maxlength="24" value="${esc(c.label)}"></label>
    ${horse ? `<label class="f">${esc(t('gender'))}<div class="seg" id="bg"><button data-g="male" class="on">${ic('male')}${esc(t('male'))}</button><button data-g="female">${ic('female')}${esc(t('female'))}</button></div></label>` : ''}
    <div class="actions"><button class="btn gh" id="bc">${esc(t('cancel'))}</button><span class="grow"></span><button class="btn ${pay === 'gold' ? 'gold' : 'cy'}" id="bok">${ic('check')}${esc(t('confirm'))}</button></div>`, (m) => {
    m.querySelectorAll('[data-g]').forEach((b) => b.onclick = () => { gender = b.dataset.g; m.querySelectorAll('[data-g]').forEach((x) => x.classList.toggle('on', x === b)); });
    $('bc').onclick = closeModal;
    $('bn').focus(); $('bn').select();
    $('bok').onclick = async () => {
      $('bok').disabled = true;
      const r = await post('buy', { cat: c.id, name: $('bn').value, gender, pay });
      closeModal();
      if (r && r.catalog) { S.d = r; if (S.pv) { S.pv = false; post('previewEnd'); } S.tab = horse ? 'mine' : 'mywagons'; S.sel = null; sfx('win'); stableView(); }
    };
  });
}

function mineTab(sb) {
  const d = S.d, list = d.horses || [];
  if (!S.sel || !list.find((h) => h.id === S.sel)) S.sel = (list[0] || {}).id;
  sb.style.gridTemplateColumns = '';
  sb.innerHTML = `<div class="shop-l"><div class="mylist">${list.map((h) => {
      const r = rar(h.rarity);
      return `<button class="mh${S.sel === h.id ? ' sel' : ''}" data-h="${h.id}" style="${rcv(r.color)}"><span class="art">${horseSVG(h.model)}</span>
        <span><b>${esc(h.name)}</b><small>${esc(breedOf(h.model) || h.model)}</small><small>${esc(t('training'))} ${pips(h.train, h.trainMax)}</small>${ageMini(h)}</span>
        <span class="tags">${h.active ? `<span class="tag cy">${ic('star')}${esc(t('main'))}</span>` : ''}${h.vip ? `<span class="tag vip">${ic('crown')}VIP</span>` : ''}${h.dead ? `<span class="tag red">${esc(t('hurt'))}</span>` : ''}${h.hasSaddle === false ? `<span class="tag warn">${ic('saddle')}${esc(t('noSaddleT'))}</span>` : ''}${lifeTags(h)}</span></button>`;
    }).join('') || `<div class="empty big">${ic('horse')}<p>${esc(t('noHorses'))}</p></div>`}</div></div><div class="detail" id="det"></div>`;
  sb.querySelectorAll('[data-h]').forEach((b) => b.onclick = () => { S.sel = Number(b.dataset.h); stableView(); });
  horseDetail($('det'), list.find((h) => h.id === S.sel), true);
}
// idade · potro · prenhez · linhagem
const lifeTags = (h) => { const a = h.age || {}; return (h.breedFree || h.free ? `<span class="tag gold">${ic('heart')}${esc(t('free'))}</span>` : '') + (a.foal ? `<span class="tag ok">${ic('heart')}${esc(t('foal'))}</span>` : '') + (a.preg ? `<span class="tag pink">${ic('heart')}${esc(t('preg'))}</span>` : ''); };
function ageMini(h) {
  const a = h.age; if (!a || !a.on) return '';
  return `<small class="agem"><i class="lbar stg-${a.stage}"><i style="width:${a.pct}%"></i></i>${Math.floor(a.days)}/${a.max} ${S.lang === 'en' ? 'd' : 'd'} · ${esc(L(a.stageLabel))}</small>`;
}
function lifeBlock(h) {
  const a = h.age || {}, ln = h.line || {};
  const age = a.on ? `<div class="lf"><small>${ic('clock')}${esc(t('age'))} · <em class="stg-${a.stage}">${esc(L(a.stageLabel))}</em></small><b>${esc(t('ageOf', Math.floor(a.days), a.max))}</b>
      <i class="lbar stg-${a.stage}"><i style="width:${a.pct}%"></i></i><span class="sm muted">${esc(t('lifeLeft', dur(a.left)))}</span></div>`
    : `<div class="lf"><small>${ic('clock')}${esc(t('age'))}</small><b>${esc(t('noLife'))}</b></div>`;
  const line = `<div class="lf"><small>${ic('route')}${esc(t('line'))} · ${esc(t('genN', ln.gen || 1))}</small>
      <span class="ln">${ic('male')}<b>${esc(ln.father || '—')}</b></span><span class="ln">${ic('female')}<b>${esc(ln.mother || '—')}</b></span>
      <span class="sm muted">${esc(t('foalsN'))}: ${ln.foals || 0}/${ln.maxFoals || 3}</span></div>`;
  let banner = '';
  if (a.foal) banner += `<div class="note ok">${ic('heart')}<span>${esc(t('foalTxt', dur(a.growLeft)))}</span></div>`;
  if (a.preg) banner += `<div class="note pink">${ic('heart')}<span>${esc(t('pregTxt', dur(a.pregLeft)))}</span><i class="lbar"><i style="width:${clamp(100 - a.pregLeft / (a.pregMin * 60) * 100, 0, 100)}%"></i></i></div>`;
  return `${banner}<div class="life">${age}${line}</div>`;
}
function horseDetail(el, h, atStable) {
  if (!h) { el.innerHTML = `<div class="empty big">${ic('heart')}<p>${esc(t('noHorses'))}</p></div>`; return; }
  const d = S.d || {}, r = rar(h.rarity);
  const bondPct = h.bondNext ? clamp(((h.xp - (h.bondCur || 0)) / (h.bondNext - (h.bondCur || 0))) * 100, 0, 100) : 100;
  el.innerHTML = `<div class="stage" style="${rcv(r.color)}">${horseSVG(h.model)}<span class="ribbon">${esc(L(r.label))}</span>
      ${h.vip ? `<span class="vipr tag vip">${ic('crown')}VIP</span>` : ''}<span class="stock">${ic(h.gender === 'female' ? 'female' : 'male')}</span></div>
    <div class="d-name"><h2>${esc(h.name)}</h2><p>${esc(breedOf(h.model) || h.model)}</p></div>
    ${h.dead ? `<div class="dead">${ic('heart')}<div class="grow"><b>${esc(t('hurtTxt'))}</b><br>${h.deadLeft ? esc(t('autoIn', mins(h.deadLeft))) : ''}</div>
      ${atStable ? `<button class="btn red solid sm" id="hRev">${esc(t('treat'))} ${money(d.reviveFee)}</button>` : ''}</div>` : ''}
    ${lifeBlock(h)}
    ${statBlock(h.stats, h.eff, d.maxRank || 12, true)}
    <div class="kv">
      <div><small>${esc(t('training'))}</small>${pips(h.train, h.trainMax)}<span class="sm muted">${h.trainCool > 0 ? esc(t('rest')) + ' · ' + mins(h.trainCool) : esc(t('ready'))}</span></div>
      <div><small>${esc(t('shoes'))}</small><b>${h.shoes ? esc(L(h.shoeLabel)) : esc(t('noShoes'))}</b>${h.shoes ? `<div class="mbar${h.shoeKm / h.shoeMax < .25 ? ' warn' : ''}"><i style="width:${clamp(h.shoeKm / h.shoeMax * 100, 0, 100)}%"></i></div><span class="sm muted">${h.shoeKm} ${esc(t('km'))}</span>` : ''}</div>
      <div><small>${esc(t('bond'))} · ${esc(t('level'))} ${h.bond}</small><b>${h.bond}/4</b><div class="mbar gold"><i style="width:${bondPct}%"></i></div></div>
    </div>
    ${h.hasSaddle === false ? `<div class="note pink">${ic('saddle')}<span>${esc(t('noSaddleWarn'))}</span></div>` : ''}
    ${atStable ? `<div class="rename"><input class="inp" id="hName" maxlength="24" value="${esc(h.name)}"><button class="btn gh" id="hRen">${ic('edit')}${esc(t('rename'))}${d.renameFee > 0 ? ' · ' + money(d.renameFee) : ''}</button><button class="btn gold" id="hTack">${ic('saddle')}${esc(t('customize'))}</button></div>
    <div class="actions">${h.active ? `<button class="btn cy" id="hCall" ${h.dead ? 'disabled' : ''}>${ic('horse')}${esc(t('callHere'))}</button>` : `<button class="btn cy" id="hMain" ${h.age && h.age.foal ? 'disabled' : ''}>${ic('star')}${esc(t('setMain'))}</button>`}
      <span class="grow"></span>${h.vip ? '' : `<button class="btn gh red" id="hSell">${ic('bag')}${esc(t('sell'))} ${money(h.sell)}</button>`}</div>` :
      `<div class="actions"><button class="btn cy" id="hBag">${ic('bag')}${esc(t('saddlebag'))}</button></div>`}`;
  const refresh = (r2) => { if (r2 && r2.catalog) { S.d = r2; stableView(); } };
  if ($('hRev')) $('hRev').onclick = async () => refresh(await post('revive', { id: h.id }));
  if ($('hRen')) $('hRen').onclick = async () => refresh(await post('rename', { id: h.id, name: $('hName').value }));
  if ($('hMain')) $('hMain').onclick = async () => refresh(await post('setActive', { id: h.id }));
  if ($('hCall')) $('hCall').onclick = () => post('takeHorse', { id: h.id });
  if ($('hTack')) $('hTack').onclick = () => tackOpen(h);
  if ($('hBag')) $('hBag').onclick = () => post('horseStash');
  confirmBtn($('hSell'), async () => refresh(await post('sell', { id: h.id })), t('sellQ'));
}
function myWagonsTab(sb) {
  const d = S.d, list = d.wagons || [];
  sb.innerHTML = `<div class="shop-l"><div class="mylist">${list.map((w) => {
      const r = rar(w.rarity);
      return `<div class="mh" style="${rcv(r.color)}"><span class="art">${wagonSVG()}</span>
        <span><b>${esc(w.name)}</b><small>${esc(WAGON_BY_MODEL[w.model] ? WAGON_BY_MODEL[w.model][S.lang === 'en' ? 2 : 1] : w.model)} · ${esc(t('wagonSlots', w.slots, Math.round(w.weight / 1000)))}</small></span>
        <span class="acts row">${w.vip ? `<span class="tag vip">${ic('crown')}VIP</span>` : ''}${w.out ? `<span class="tag cy">${esc(t('outNow'))}</span>` : ''}
          <button class="btn gh sm" data-wcust="${w.id}">${ic('edit')}${esc(wt('wcBtn'))}</button><button class="btn cy sm" data-out="${w.id}">${ic('wagon')}${esc(t('takeOut'))}</button>${w.vip ? '' : `<button class="btn gh red sm" data-sell="${w.id}">${money(w.sell)}</button>`}</span></div>`;
    }).join('') || `<div class="empty big">${ic('wagon')}<p>${esc(t('noWagons'))}</p></div>`}</div></div>
    <div class="detail"><div class="stage wag" style="${rcv('#787e88')}">${wagonSVG()}</div><p class="hint2">${esc(S.lang === 'en' ? 'Take the wagon out: it appears at the stable wagon spot. Hold ALT next to it to open the chest or store it back.' : 'Retire a carroça: ela aparece na vaga do estábulo. Segure ALT do lado dela para abrir o baú ou guardar de volta.')}</p></div>`;
  sb.querySelectorAll('[data-out]').forEach((b) => b.onclick = () => post('wagonOut', { id: Number(b.dataset.out) }));
  sb.querySelectorAll('[data-wcust]').forEach((b) => b.onclick = () => wcOpen(Number(b.dataset.wcust)));
  sb.querySelectorAll('[data-sell]').forEach((b) => confirmBtn(b, async () => { const r = await post('sellWagon', { id: Number(b.dataset.sell) }); if (r && r.catalog) { S.d = r; stableView(); } }, t('sellQ')));
}

// ficha do cavalo (ALT no cavalo)
function horseView() {
  const root = $('panel');
  root.className = 'panel slim';
  root.hidden = false;
  root.innerHTML = head(t('card'), S.d.horse.name, 'horse') + `<div class="body" id="hb"></div>`;
  bindHead(root);
  horseDetail($('hb'), S.d.horse, false);
}

// ---------------------------------------------------------------------------- CUSTOMIZAR (sela, manta, crina, rabo...)
async function tackOpen(h) {
  const r = await post('tackOpen', { id: h.id });
  if (!r || !r.cats) return;
  S.tk = { d: r, sel: Object.assign({}, r.tack || {}), cat: r.cats[0].id };
  S.pv = true;
  tackView();
}
function tackCost() {
  let c = 0; const list = [];
  for (const cat of S.tk.d.cats) {
    const v = S.tk.sel[cat.id]; if (v == null) continue;
    if (cat.needSaddle && S.tk.sel.saddles == null) continue;
    const it = cat.items.find((i) => i.h === v);
    if (it && !it.own) { c += it.price; list.push([cat, it]); }
  }
  return [Math.round(c * 100) / 100, list];
}
function tackView() {
  const root = $('panel'), K = S.tk, d = K.d;
  root.className = 'panel slim side tack'; root.hidden = false; root.style.height = '';
  const cat = d.cats.find((c) => c.id === K.cat) || d.cats[0];
  const saddle = K.sel.saddles != null;
  const [cost, list] = tackCost();
  const tierOf = (id) => d.tiers.find((x) => x.id === id) || d.tiers[0];
  const lock = cat.needSaddle && !saddle;
  root.innerHTML = head(t('tackT'), d.horse.name, 'saddle', chipCash(d.cash)) + `<div class="body">
    <div class="tcats">${d.cats.map((c) => `<button class="tcat${c.id === cat.id ? ' on' : ''}${K.sel[c.id] != null && (!c.needSaddle || saddle) ? ' has' : ''}${c.needSaddle && !saddle ? ' off' : ''}" data-cat="${c.id}">${ic(c.icon)}<span>${esc(L(c.label))}</span></button>`).join('')}</div>
    ${lock ? `<div class="note pink">${ic('saddle')}<span>${esc(t('needSaddle'))}</span></div>` : `<p class="hint2">${esc(t('tackHint'))}</p>`}
    <div class="tgrid">
      <button class="topt none${K.sel[cat.id] == null ? ' on' : ''}" data-none="1" ${lock ? 'disabled' : ''}>${ic(cat.hair ? 'refresh' : 'x')}<b>${esc(t(cat.hair ? 'original' : 'none'))}</b><small>${esc(t('free0'))}</small></button>
      ${cat.items.map((it) => { const tr = tierOf(it.tier); return `<button class="topt${K.sel[cat.id] === it.h ? ' on' : ''}${it.own ? ' own' : ''}" data-h="${it.h}" style="--tc:${tr.color}" ${lock ? 'disabled' : ''}><i></i><b>#${it.n}</b><small>${it.own ? esc(t('owned')) : money(it.price)}</small></button>`; }).join('')}
    </div>
    <div class="tlegend">${d.tiers.map((x) => `<span><i style="background:${x.color}"></i>${esc(L(x.label))}</span>`).join('')}<span><i class="own"></i>${esc(t('owned'))}</span></div>
    <div class="card tsum"><h3>${ic('bag')}${esc(t('cart'))}</h3>${list.length ? list.map(([c, it]) => `<div class="ln"><span>${esc(L(c.label))} #${it.n}</span><b>${money(it.price)}</b></div>`).join('') : `<p class="muted sm">${esc(t('cartEmpty'))}</p>`}
      <div class="ln tot"><span>${esc(t('totalL'))}</span><b>${money(cost)}</b></div></div>
    ${d.requireSaddle && !saddle ? `<div class="note pink">${ic('x')}<span>${esc(t('noSaddleWarn'))}</span></div>` : ''}
    <div class="pvrow"><button class="btn gh" data-rot="-25">${ic('rl')}</button><button class="btn gh" id="tkCancel">${ic('back')}${esc(t('cancel'))}</button><button class="btn gh" data-rot="25">${ic('rr')}</button></div>
    <button class="btn ${cost > 0 ? 'gold' : 'cy'} big full" id="tkSave" ${cost > (d.cash || 0) ? 'disabled' : ''}>${ic('check')}${esc(cost > 0 ? t('payFor', money(cost)) : t('save'))}</button>
  </div>`;
  bindHead(root);
  const tg = root.querySelector('.tgrid'); const keep = S.tkScroll || 0; tg.scrollTop = keep;
  const redraw = () => { S.tkScroll = root.querySelector('.tgrid').scrollTop; post('tackTry', { tack: K.sel }); tackView(); };
  root.querySelectorAll('[data-cat]').forEach((b) => b.onclick = () => { K.cat = b.dataset.cat; S.tkScroll = 0; tackView(); });
  root.querySelectorAll('[data-h]').forEach((b) => b.onclick = () => { K.sel[cat.id] = Number(b.dataset.h); redraw(); });
  const nb = root.querySelector('[data-none]'); if (nb) nb.onclick = () => { delete K.sel[cat.id]; redraw(); };
  root.querySelectorAll('[data-rot]').forEach((b) => b.onclick = () => post('previewRot', { d: Number(b.dataset.rot) }));
  $('tkCancel').onclick = async () => { const r = await post('tackCancel'); S.tk = null; S.pv = false; if (r && r.catalog) S.d = r; stableView(); };
  $('tkSave').onclick = async () => {
    $('tkSave').disabled = true;
    const r = await post('tackSave', { tack: K.sel });
    if (r && r.catalog) { S.d = r; S.tk = null; S.pv = false; S.tab = 'mine'; sfx('win'); stableView(); } else if ($('tkSave')) $('tkSave').disabled = false;
  };
}

// ---------------------------------------------------------------------------- TREINADOR
const bonusTags = (b) => Object.entries(b || {}).map(([k, v]) => `<span class="tag cy">${ic(STAT_IC[k] || 'bolt')}+${v} ${esc(t(k))}</span>`).join('');
function trainerView() {
  const d = S.d, root = $('panel');
  S.tab = S.tab || 'train';
  root.className = 'panel mid';
  root.hidden = false;
  root.innerHTML = head(d.point && d.point.label ? d.point.label : t('trainerT'), t('trainerS'), 'trophy', chipCash(d.cash) + (d.goldOn ? chipGold(S.gold || d.gold) : '')) +
    tabs([['train', 'trophy'], ['shoes', 'shoe'], ['shop', 'bag']], S.tab) + `<div class="body" id="tb"></div>`;
  bindHead(root); bindTabs(root, trainerView);
  const tb = $('tb'), h = d.horse;
  const horseRow = h ? `<div class="mh sel" style="${rcv(rar(h.rarity).color)}"><span class="art">${horseSVG(h.model)}</span><span><b>${esc(h.name)}</b><small>${esc(breedOf(h.model))}</small></span>
    <span class="acts">${pips(h.train, h.trainMax, true)}</span></div>` : `<div class="empty">${ic('horse')}<p>${esc(t('noHorseHere'))}</p></div>`;
  if (S.tab === 'shoes') {
    tb.innerHTML = `${horseRow}${h ? `<div class="card"><h3>${ic('shoe')}${esc(t('shoeNow'))}</h3><b>${h.shoes ? esc(L(h.shoeLabel)) + ` · ${h.shoeKm} ${esc(t('km'))}` : esc(t('noShoes'))}</b></div>` : ''}
      <div class="shoes">${(d.shoes || []).map((s) => `<div class="shoe${s.vip ? ' vip' : ''}"><span class="ico">${ic('shoe')}</span><b>${esc(L(s.label))}</b>
        <div class="bon">${bonusTags(s.bonus)}</div><span class="sm muted">${esc(t('durab', s.km))}</span><span class="grow"></span>
        ${s.vip || (s.gold > 0 && s.price <= 0) ? `<button class="btn gold" data-shoe="${s.id}" data-pay="gold" ${!h || !d.goldOn ? 'disabled' : ''}>${goldi()}${num(s.gold)}</button>`
          : `<button class="btn cy" data-shoe="${s.id}" data-pay="cash" ${!h ? 'disabled' : ''}>${ic('hammer')}${esc(t('shoeIt'))} ${money(s.price)}</button>`}</div>`).join('')}</div>
      ${d.job ? `<p class="hint2">${esc(t('jobNote'))}</p>` : ''}`;
    tb.querySelectorAll('[data-shoe]').forEach((b) => b.onclick = async () => { b.disabled = true; const ok = await post('shoeBuy', { shoe: b.dataset.shoe, pay: b.dataset.pay }); if (!ok) b.disabled = false; });
    return;
  }
  if (S.tab === 'shop') {
    tb.innerHTML = `<div class="shopg">${(d.shop || []).map((it) => `<div class="shopi"><div class="si-img"><img src="${S.img}${esc(it.image)}" onerror="this.onerror=null;this.style.opacity=0"></div>
      <b>${esc(it.label)}</b><span class="sm muted">${esc(t('have'))}: ${it.have}</span><span class="pr">${money(it.price)}</span>
      <span class="row"><span class="qty" data-q="${esc(it.item)}"><button data-d="-1">−</button><input value="1" readonly><button data-d="1">+</button></span>
      <button class="btn cy sm" data-buy="${esc(it.item)}">${ic('bag')}</button></span></div>`).join('')}</div>${d.job ? `<p class="hint2">${esc(t('jobNote'))}</p>` : ''}`;
    tb.querySelectorAll('.qty').forEach((q) => q.querySelectorAll('button').forEach((b) => b.onclick = () => { const i = q.querySelector('input'); i.value = clamp(Number(i.value) + Number(b.dataset.d), 1, 20); }));
    tb.querySelectorAll('[data-buy]').forEach((b) => b.onclick = async () => {
      const n = Number(tb.querySelector(`[data-q="${b.dataset.buy}"] input`).value);
      const r = await post('trainerBuy', { item: b.dataset.buy, n });
      if (r && r.shop) { S.d = r; sfx('cp'); trainerView(); }
    });
    return;
  }
  const lv = h ? h.train : 0;
  const can = h && !h.dead && lv < d.maxLevel && h.trainCool <= 0 && d.course >= d.minPoints;
  tb.innerHTML = `${horseRow}<div class="grid2" style="grid-template-columns:1.2fr 1fr">
      <div class="card"><h3>${ic('trophy')}${esc(t('trainLv'))}</h3><div class="lvls">${Array.from({ length: d.maxLevel }, (_, i) => i + 1).map((n) =>
        `<div class="lv${n <= lv ? ' done' : (n === lv + 1 ? ' next' : '')}"><b>${n <= lv ? ic('check') : n}</b><div class="bon">${bonusTags((d.bonus || {})[n])}</div></div>`).join('')}</div></div>
      <div class="col">
        <div class="card"><h3>${ic('route')}${esc(t('course'))}</h3>
          ${d.course >= d.minPoints ? `<div class="trio"><div><b>${d.course}</b><small>${esc(t('points'))}</small></div><div><b>${d.course * d.secPer}s</b><small>${esc(t('time'))}</small></div><div><b>${money(d.price)}</b><small>${esc(t('price'))}</small></div></div>`
            : `<p class="muted">${esc(t('noCourse'))}</p>`}
          <p class="hint2">${esc(t('trainHow'))}</p>
          ${h && lv >= d.maxLevel ? `<div class="tag ok">${esc(t('maxed'))}</div>` : ''}
          ${h && h.trainCool > 0 ? `<div class="tag warn">${esc(t('rest'))} · ${mins(h.trainCool)}</div>` : ''}
          <button class="btn cy big full" id="trGo" ${can ? '' : 'disabled'}>${ic('flag')}${esc(t('startTrain'))}</button></div>
      </div></div>`;
  $('trGo').onclick = async () => { $('trGo').disabled = true; const ok = await post('trainStart'); if (!ok) $('trGo').disabled = false; };
}

// ---------------------------------------------------------------------------- DOMADOR
function tamerView() {
  const d = S.d, root = $('panel');
  S.tab = S.tab || d.tab || 'tjob';
  root.className = 'panel ' + (S.tab === 'tbreed' ? 'stable' : 'mid');
  root.hidden = false;
  root.innerHTML = head(d.point && d.point.label ? d.point.label : t('tamerT'), t('tamerS'), 'lasso', `<span class="chip ${d.shift ? 'cash' : ''}">${ic('clock')}<b>${esc(t(d.shift ? 'onShift' : 'offShift'))}</b></span>`) +
    (d.breed ? tabs([['tjob', 'lasso'], ['tbreed', 'heart']], S.tab) : '') + `<div class="body" id="mb"></div>`;
  bindHead(root); bindTabs(root, tamerView);
  const mb = $('mb');
  if (S.tab === 'tbreed' && d.breed) { breedTab(mb); return; }
  const tm = d.tamer || { level: 1, max: 5, xp: 0, cur: 0, tamed: 0, bred: 0, keepLevel: 5 };
  const lvPct = tm.next ? clamp((tm.xp - tm.cur) / (tm.next - tm.cur) * 100, 0, 100) : 100;
  mb.innerHTML = `<div class="grid2" style="grid-template-columns:1.1fr 1fr">
    <div class="col">
      <div class="card tlv"><h3>${ic('star')}${esc(t('tLevel'))}</h3>
        <div class="tlv-row"><span class="lvbig">${tm.level}<small>/${tm.max}</small></span><div class="grow"><div class="mbar gold"><i style="width:${lvPct}%"></i></div>
          <span class="sm muted">${esc(tm.next ? t('xpTo', tm.next - tm.xp, tm.level + 1) : t('maxLv'))}</span></div></div>
        <div class="row wrap"><span class="tag">${ic('lasso')}${esc(t('tamedN'))}: ${tm.tamed}</span><span class="tag">${ic('heart')}${esc(t('bredN'))}: ${tm.bred}</span>
          <span class="tag ${tm.level >= tm.keepLevel ? 'ok' : 'warn'}">${ic(tm.level >= tm.keepLevel ? 'check' : 'x')}${esc(t('keepNeed', tm.keepLevel))}</span></div></div>
      <div class="card shiftcard${d.shift ? ' on' : ''}"><h3>${ic('lasso')}${esc(t(d.shift ? 'onShift' : 'offShift'))}</h3>
        <div class="trio"><div><b>${money(d.earned)}</b><small>${esc(t('earned'))}</small></div><div><b>${d.count}</b><small>${esc(t('delivered'))}</small></div><div><b>${(d.zones || []).length}</b><small>${esc(t('zones'))}</small></div></div>
        ${d.allowed ? `<button class="btn ${d.shift ? 'gh' : 'cy'} big full" id="shift">${ic('clock')}${esc(t(d.shift ? 'clockOut' : 'clockIn'))}</button>` : `<p class="warnp dead">${esc(t('jobNo'))}</p>`}</div>
      <div class="card"><h3>${ic('map')}${esc(t('zones'))}</h3>
        ${d.map ? `<div class="li sm mapit${d.map.have ? '' : ' need'}"><span class="ico"><img src="${S.img}${esc(d.map.image)}" onerror="this.style.display='none'"></span>
          <span class="nm"><b>${esc(d.map.label)}</b><small>${esc(t(d.map.have ? 'mapHave' : 'mapNeed'))}</small></span>
          ${d.map.have ? `<span class="tag ok">${ic('check')}${esc(t('have'))}</span>` : `<button class="btn cy sm" id="mapBuy">${ic('bag')}${money(d.map.price)}</button>`}</div>` : ''}
        <div class="list">${(d.zones || []).map((z) => { const lock = tm.level < (z.minLevel || 1); return `<div class="li sm${lock ? ' off' : ''}" style="${rcv(z.color || '#9ca1a8')}"><span class="ico" style="color:${z.color}">${ic(lock ? 'x' : 'pin')}</span>
        <span class="nm"><b>${esc(z.label || ('#' + z.id))}</b><small><span style="color:${z.color}">${esc(L(z.tierLabel))}</span> · ${Math.round(z.radius)} m${lock ? ' · ' + esc(t('lvlNeed', z.minLevel)) : ''}</small></span>
        <button class="btn gh sm" data-gps="${z.id}" ${d.map && !d.map.have ? 'disabled' : ''}>${ic('map')}GPS</button></div>`; }).join('') || `<p class="muted">${esc(t('noZones'))}</p>`}</div></div>
    </div>
    <div class="col">
      <div class="card"><h3>${ic('star')}${esc(t('payTable'))}</h3><div class="rpay">${(d.rarity || []).map((r) => `<div class="rp" style="--c:${r.color}"><i></i><span>${esc(L(r.label))}</span><b>${money(r.pay)}</b></div>`).join('')}</div>
        <p class="hint2">${esc(t('keepFee'))}: <b>${money(d.keepFee)}</b></p></div>
      <div class="card"><h3>${ic('list')}${esc(t('how'))}</h3><ul class="steps">${[1, 2, 3, 4].map((n) => `<li><span>${n}</span><p>${esc(t('how' + n))}</p></li>`).join('')}</ul></div>
    </div></div>`;
  if ($('mapBuy')) $('mapBuy').onclick = async () => { $('mapBuy').disabled = true; const r = await post('tamerBuyMap'); if (r && r.zones) { S.d = r; sfx('cp'); tamerView(); } else if ($('mapBuy')) $('mapBuy').disabled = false; };
  if ($('shift')) $('shift').onclick = async () => { const r = await post('tameShift', { on: !d.shift }); if (r && r.zones) { S.d = r; tamerView(); } };
  mb.querySelectorAll('[data-gps]').forEach((b) => b.onclick = () => { const z = d.zones.find((x) => x.id === Number(b.dataset.gps)); if (z) post('gps', { x: z.x, y: z.y }); });
}

// ---------------------------------------------------------------------------- CRUZAMENTO
function breedTab(mb) {
  const d = S.d, b = d.breed;
  const males = b.horses.filter((h) => h.gender === 'male'), females = b.horses.filter((h) => h.gender === 'female');
  if (!males.find((h) => h.id === S.bm && !h.block)) S.bm = (males.find((h) => !h.block) || {}).id;
  if (!females.find((h) => h.id === S.bf && !h.block)) S.bf = (females.find((h) => !h.block) || {}).id;
  const m = males.find((h) => h.id === S.bm), f = females.find((h) => h.id === S.bf);
  const bothFree = !!(m && f && m.free && f.free);
  const lock = bothFree ? '' : (!b.job ? t('brNeedJob') : (b.level < b.minLevel ? t('brNeedLv', b.minLevel) : ''));
  const itemsOk = (b.items || []).every((it) => it.have >= it.need);
  const full = b.slots.used >= b.slots.max;
  const chance = Math.min(b.chance.max, b.chance.base + b.level * b.chance.lvl);
  const can = !lock && m && f && itemsOk && !full && (d.cash || 0) >= b.price;
  const pick = (list, cur, key) => list.map((h) => `<button class="bh${h.id === cur ? ' sel' : ''}${h.block ? ' off' : ''}" data-${key}="${h.id}" style="${rcv(rar(h.rarity).color)}">
      <span class="art">${horseSVG(h.model)}</span><span class="nm"><b>${esc(h.name)}</b><small>${esc(breedOf(h.model) || h.model)}</small>${ageMini(h)}
      <small class="${h.block ? 'why' : 'okk'}">${ic(h.block ? 'x' : 'check')}${esc(h.block || t('ok'))}</small>${h.free ? `<small class="fre">${ic('heart')}${esc(t('free'))}</small>` : ''}</span></button>`).join('') || `<div class="empty">${ic('horse')}<p>—</p></div>`;
  const slot = (h, sex) => `<div class="bslot ${sex}" style="${h ? rcv(rar(h.rarity).color) : ''}">${h ? horseSVG(h.model) : ic(sex)}<b>${esc(h ? h.name : t(sex === 'male' ? 'stallion' : 'mare'))}</b>
      <small>${h ? `${ic(sex)}${esc(L(rar(h.rarity).label))} · ${esc(t('bond'))} ${h.bond}` : '&nbsp;'}</small></div>`;
  mb.innerHTML = `${lock ? `<div class="dead">${ic('x')}<b>${esc(lock)}</b></div>` : ''}
    <div class="breed">
      <div class="col"><h3 class="bt">${ic('male')}${esc(t('pickM'))}</h3><div class="blist">${pick(males, S.bm, 'bm')}</div></div>
      <div class="col bmid">
        <div class="pair">${slot(m, 'male')}<span class="hrt">${ic('heart')}</span>${slot(f, 'female')}</div>
        <div class="card" id="bpred"><h3>${ic('star')}${esc(t('brPredict'))}</h3><p class="muted sm">${esc(m && f ? '...' : t('brNone'))}</p></div>
        <div class="trio"><div><b>${chance}%</b><small>${esc(t('brChance'))}</small></div><div><b>${dur(b.gestation * 60)}</b><small>${esc(t('brGest'))}</small></div><div><b>${b.slots.used}/${b.slots.max}</b><small>${esc(t('brSlots'))}</small></div></div>
        <p class="hint2">${esc(t('brChanceTxt', chance, b.chance.skill))}</p>
        <div class="bcost"><span>${esc(t('brCost'))}</span><span class="tag ${(d.cash || 0) >= b.price ? 'ok' : 'red'}">${money(b.price)}</span>
          ${(b.items || []).map((it) => `<span class="tag ${it.have >= it.need ? 'ok' : 'red'}"><img src="${S.img}${esc(it.image)}" onerror="this.style.display='none'">${it.need}× ${esc(it.label)} (${it.have})</span>`).join('')}</div>
        ${full ? `<div class="dead">${ic('x')}${esc(S.lang === 'en' ? 'Your stable is full.' : 'Seu estábulo está cheio.')}</div>` : ''}
        <button class="btn pink big full" id="bGo" ${can ? '' : 'disabled'}>${ic('heart')}${esc(t('brGo'))}</button>
        <div class="card"><h3>${ic('list')}${esc(t('brRules'))}</h3><ul class="steps">
          <li><span>1</span><p>${esc(t('brRule1', b.minBond))}</p></li><li><span>2</span><p>${esc(t('brRule2'))}</p></li>
          <li><span>3</span><p>${esc(t('brRule3', dur(b.gestation * 60)))}</p></li><li><span>4</span><p>${esc(t('brRule4', dur(b.grow * 3600), b.maxFoals))}</p></li></ul></div>
      </div>
      <div class="col"><h3 class="bt">${ic('female')}${esc(t('pickF'))}</h3><div class="blist">${pick(females, S.bf, 'bf')}</div></div>
    </div>`;
  mb.querySelectorAll('[data-bm]').forEach((x) => x.onclick = () => { const h = males.find((y) => y.id === Number(x.dataset.bm)); if (h && !h.block) { S.bm = h.id; breedTab(mb); } });
  mb.querySelectorAll('[data-bf]').forEach((x) => x.onclick = () => { const h = females.find((y) => y.id === Number(x.dataset.bf)); if (h && !h.block) { S.bf = h.id; breedTab(mb); } });
  if ($('bGo')) $('bGo').onclick = async () => { $('bGo').disabled = true; const ok = await post('breedStart', { male: S.bm, female: S.bf }); if (!ok && $('bGo')) $('bGo').disabled = false; };
  if (m && f) {
    const key = m.id + ':' + f.id;
    post('breedPredict', { male: m.id, female: f.id }).then((p) => {
      const el = $('bpred'); if (!el || !p || !p.stats || S.bm + ':' + S.bf !== key) return;
      const r = rar(p.rarity), up = p.rarityUp ? rar(p.rarityUp) : null;
      el.innerHTML = `<h3>${ic('star')}${esc(t('brPredict'))}</h3><div class="stats">${STATS.map((k) => { const [lo, hi] = p.stats[k];
          return `<div class="st"><span>${ic(STAT_IC[k])}${esc(t(k))}</span><div class="segs" style="--n:10">${Array.from({ length: 10 }, (_, i) => `<i class="${i < lo ? 'on' : (i < hi ? 'bo' : '')}"></i>`).join('')}</div><b>${lo === hi ? lo : lo + '–' + hi}</b></div>`; }).join('')}</div>
        <div class="row wrap"><span class="tag" style="color:${r.color}">${esc(L(r.label))}</span>${up ? `<span class="tag gold">${esc(t('brUp', p.rarityUpPct, L(up.label)))}</span>` : ''}<span class="tag">${esc(t('genN', p.gen))}</span></div>
        ${p.inbred ? `<div class="dead">${ic('x')}${esc(t('inbred'))}</div>` : ''}`;
    });
  }
}

// ficar com o domado (nome)
function keepView() {
  const d = S.d, root = $('panel');
  root.className = 'panel slim';
  root.hidden = false;
  root.innerHTML = head(t('keepT'), t('keepS'), 'lasso') + `<div class="body"><div class="stage" style="${rcv(d.color)}">${horseSVG(d.model)}<span class="ribbon">${esc(d.rlabel)}</span></div>
    <label class="f">${esc(t('nameIt'))}<input class="inp" id="kn" maxlength="24"></label>
    <div class="actions"><span class="muted">${esc(t('fee'))}: <b>${money(d.fee)}</b></span><span class="grow"></span><button class="btn cy" id="kok">${ic('check')}${esc(t('confirm'))}</button></div></div>`;
  bindHead(root);
  $('kn').focus();
  $('kok').onclick = () => post('tameKeep', { name: $('kn').value });
}

// ---------------------------------------------------------------------------- FERRADOR: proposta
function offerMakeView() {
  const d = S.d, root = $('panel');
  root.className = 'panel slim';
  root.hidden = false;
  let sel = (d.shoes.find((s) => s.have) || d.shoes[0] || {}).id;
  const draw = () => {
    const s = d.shoes.find((x) => x.id === sel) || {};
    root.innerHTML = head(t('offerT'), `${d.horse} · ${t('offerS')}`, 'hammer') + `<div class="body">
      <div class="shoes" style="grid-template-columns:1fr 1fr">${d.shoes.map((x) => `<button class="shoe${x.id === sel ? ' vip' : ''}" data-s="${x.id}" ${x.have ? '' : 'disabled style="opacity:.45"'}>
        <span class="ico">${ic('shoe')}</span><b>${esc(L(x.label))}</b><div class="bon">${bonusTags(x.bonus)}</div><span class="sm muted">${x.have ? esc(t('durab', x.km)) : esc(t('noKit'))}</span></button>`).join('')}</div>
      <label class="f">${esc(t('yourPrice'))}<input class="inp" id="op" type="number" min="0" step="0.5" value="${(s.price || 10).toFixed(2)}"></label>
      <p class="hint2" id="oget"></p>
      <button class="btn cy big full" id="ogo" ${s.have ? '' : 'disabled'}>${ic('hammer')}${esc(t('send'))}</button></div>`;
    bindHead(root);
    const upd = () => { $('oget').textContent = t('youGet', money(Number($('op').value || 0) * d.jobPay), Math.round(d.jobPay * 100)); };
    $('op').oninput = upd; upd();
    root.querySelectorAll('[data-s]').forEach((b) => b.onclick = () => { sel = b.dataset.s; draw(); });
    $('ogo').onclick = () => post('jobOffer', { shoe: sel, price: Number($('op').value || 0) });
  };
  draw();
}
function offerView() {
  const d = S.d, root = $('panel');
  root.className = 'panel slim';
  root.hidden = false;
  root.innerHTML = head(t('offerIn'), d.from, 'hammer') + `<div class="body"><p class="descr">${esc(t('offerTxt', d.from, d.horse, d.shoe))}</p>
    <div class="big-price" style="font-family:Oswald;font-size:2.6rem;color:#838891">${esc(d.money)}</div>
    <div class="actions"><button class="btn gh red" id="ono">${ic('x')}${esc(t('decline'))}</button><span class="grow"></span><button class="btn cy" id="oyes">${ic('check')}${esc(t('accept'))}</button></div></div>`;
  bindHead(root);
  root.querySelector('[data-a="close"]').onclick = () => post('offerReply', { id: d.id, yes: false });
  $('ono').onclick = () => post('offerReply', { id: d.id, yes: false });
  $('oyes').onclick = () => post('offerReply', { id: d.id, yes: true });
}

// ---------------------------------------------------------------------------- CADASTRO (/estabulo)
async function adm(name, data) { const r = await post(name, data); if (r && r.points) { S.d = r; } return r; }
function adminView() {
  const A = S.d, root = $('panel');
  if (S.pv) { adminPreviewBar(); return; }
  root.className = 'panel stable';
  root.hidden = false;
  S.tab = S.tab || 'ptsT';
  root.innerHTML = head(t('adminT'), t('adminS'), 'gear', A.goldOn ? chipGold(S.gold) : '') +
    tabs([['ptsT', 'pin', (A.points || []).length], ['catT', 'list', (A.catalog || []).length], ['hT', 'horse'], ['itT', 'box', (A.items || []).length], ['logT', 'clock']], S.tab) + `<div class="cols" id="ac"></div>`;
  bindHead(root); bindTabs(root, adminView);
  const ac = $('ac');
  if (S.tab === 'catT') catTab(ac);
  else if (S.tab === 'hT') { ac.style.gridTemplateColumns = '1fr'; horsesTab(ac); }
  else if (S.tab === 'itT') { ac.style.gridTemplateColumns = '1fr'; itemsTab(ac); }
  else if (S.tab === 'logT') { ac.style.gridTemplateColumns = '1fr'; logTab(ac); }
  else pointsTab(ac);
}
function adminPreviewBar() {
  const root = $('panel'), e = S.ed || {};
  root.className = 'panel slim side';
  root.style.height = 'auto';
  root.innerHTML = head(e.label || e.model, e.model, e.kind === 'wagon' ? 'wagon' : 'horse') + `<div class="pvrow"><button class="btn gh" data-rot="-25">${ic('rl')}</button>
    <button class="btn gh" id="pvBack">${ic('back')}${esc(t('backCat'))}</button><button class="btn gh" data-rot="25">${ic('rr')}</button></div>`;
  bindHead(root);
  root.querySelectorAll('[data-rot]').forEach((b) => b.onclick = () => post('previewRot', { d: Number(b.dataset.rot) }));
  $('pvBack').onclick = () => { S.pv = false; root.style.height = ''; post('previewEnd'); adminView(); };
}

function pointsTab(ac) {
  const A = S.d;
  const types = ['estabulo', 'treinador', 'domador', 'zona'];
  const f = S.filt;
  const list = (A.points || []).filter((p) => f === 'all' || p.type === f);
  const tl = (k) => ({ estabulo: S.lang === 'en' ? 'Stable' : 'Estábulo', treinador: S.lang === 'en' ? 'Trainer' : 'Treinador', domador: S.lang === 'en' ? 'Tamer' : 'Domador', zona: S.lang === 'en' ? 'Zone' : 'Zona' })[k] || k;
  ac.innerHTML = `<div class="col">
      <div class="filters"><button class="fchip${f === 'all' ? ' on' : ''}" data-f="all">${esc(t('all'))}</button>${types.map((k) => `<button class="fchip${f === k ? ' on' : ''}" data-f="${k}">${esc(tl(k))}</button>`).join('')}</div>
      <button class="btn cy full" id="newPt">${ic('plus')} ${esc(t('newPt'))}</button>
      <div class="list">${list.map((p) => `<button class="li${S.ed && S.ed.id === p.id ? ' sel' : ''}" data-id="${p.id}"><span class="ico">${ic(TIC[p.type])}</span>
        <span class="nm"><b>${esc(p.label || tl(p.type))}</b><small>#${p.id} · ${esc(tl(p.type))}${p.type === 'zona' ? ' · ' + Math.round((p.data || {}).radius || 60) + ' m' : ''}${p.type === 'treinador' ? ' · ' + (((p.data || {}).course || []).length) + ' ' + esc(t('points')) : ''}</small></span></button>`).join('') || `<div class="empty">—</div>`}</div>
    </div><div class="col" id="pf"></div>`;
  ac.querySelectorAll('[data-f]').forEach((b) => b.onclick = () => { S.filt = b.dataset.f; adminView(); });
  $('newPt').onclick = () => { S.ed = { id: null, type: f !== 'all' ? f : 'estabulo', label: '', npc: '', blip: true, data: { radius: 60 } }; adminView(); };
  ac.querySelectorAll('.li[data-id]').forEach((b) => b.onclick = () => {
    const p = (S.d.points || []).find((x) => x.id === Number(b.dataset.id));
    if (p) { S.ed = JSON.parse(JSON.stringify(p)); S.ed.data = S.ed.data || {}; adminView(); }
  });
  pointForm($('pf'), tl);
}
function pointForm(el, tl) {
  const e = S.ed;
  if (!e || e.model !== undefined) { if (!e || e.model !== undefined) { el.innerHTML = `<div class="empty big">${ic('pin')}<p>${esc(t('pick'))}</p></div>`; return; } }
  const d = e.data = e.data || {};
  let extra = '';
  if (e.type === 'zona') {
    d.wild = d.wild || [];
    const zq = (S.zq || '').toLowerCase();
    const opts = HORSES.filter((h) => !zq || (h[0] + ' ' + h[2] + ' ' + h[3] + ' ' + (BREEDS[h[1]] || [''])[0]).toLowerCase().includes(zq)).slice(0, 80);
    const tiers = S.d.tiers || [];
    if (!d.tier && tiers[0]) d.tier = tiers[0].id;
    const tier = tiers.find((x) => x.id === d.tier) || {};
    extra = `<label class="f">${esc(t('tierL'))}<div class="rsel">${tiers.map((x) => `<button data-tier="${x.id}" class="${d.tier === x.id ? 'on' : ''}" style="--c:${x.color};--cs:${x.color}80">${esc(L(x.label))}<small style="display:block;font-size:.62rem;opacity:.8">${esc(t('lvlNeed', x.minLevel))} · ×${x.hard}</small></button>`).join('')}</div></label>
      <div class="grid2"><label class="f">${esc(t('radius'))}<input class="inp" type="number" id="fRad" value="${d.radius || 60}"></label>
        <label class="f">${esc(t('zCount'))}<input class="inp" type="number" id="fCnt" min="1" max="12" value="${d.count || 3}"></label></div>
      <h3>${ic('horse')}${esc(t('zWild'))} · ${d.wild.length}</h3>
      <p class="hint2">${esc(t('zHint'))}</p>
      <div class="list">${(d.wild.length ? d.wild : (tier.wild || []).map((w) => Object.assign({ _def: true }, w))).map((w, i) => w._def ? `<div class="li sm off" style="${rcv(rar(w.rarity).color)}"><span class="ico">${horseSVG(w.model)}</span>
        <span class="nm"><b>${esc(breedOf(w.model) || w.model)}</b><small>${esc(L(rar(w.rarity).label))} · ${w.weight} · ${esc(L(tier.label))}</small></span></div>` : `<div class="li sm" style="${rcv(rar(w.rarity).color)}"><span class="ico">${horseSVG(w.model)}</span>
        <span class="nm"><b>${esc(breedOf(w.model) || w.model)}</b><small class="mono">${esc(w.model)}</small></span>
        <select class="inp" style="width:7rem;height:2rem" data-wr="${i}">${rars().map((r) => `<option value="${r.id}"${r.id === w.rarity ? ' selected' : ''}>${esc(L(r.label))}</option>`).join('')}</select>
        <label class="f" style="width:4.4rem">${esc(t('zChance'))}<input class="inp" style="height:2rem" type="number" min="1" max="100" data-ww="${i}" value="${w.weight}"></label>
        <button class="btn gh red sm" data-wd="${i}">${ic('trash')}</button></div>`).join('') || `<p class="muted sm">${esc(t('zEmpty'))}</p>`}</div>
      ${d.wild.length ? '' : `<p class="hint2">${esc(t('zEmpty'))}</p>`}
      <label class="f">${esc(t('zAdd'))}<div class="search">${ic('search')}<input class="inp" id="zq" value="${esc(S.zq || '')}" placeholder="${esc(t('search'))}"></div></label>
      <div class="mpick">${opts.map((o) => `<button data-wa="${o[0]}">${horseSVG(o[0])}<span>${esc(`${(BREEDS[o[1]] || BREEDS.other)[S.lang === 'en' ? 1 : 0]} · ${S.lang === 'en' ? o[3] : o[2]}`)}<small class="mono">${esc(o[0])}</small></span></button>`).join('')}</div>`;
  }
  if (e.type === 'estabulo' && e.id) extra = `<div class="grid2">
      <div class="li sm"><span class="ico">${ic('eye')}</span><span class="nm"><b>${esc(t('pvSpot'))}</b><small>${esc(t(d.preview ? 'set' : 'notSet'))}</small></span><button class="btn gh sm" id="fPv">${ic('aim')}</button></div>
      <div class="li sm"><span class="ico">${ic('wagon')}</span><span class="nm"><b>${esc(t('wSpot'))}</b><small>${esc(t(d.wagon ? 'set' : 'notSet'))}</small></span><button class="btn gh sm" id="fWs">${ic('aim')}</button></div></div>`;
  if (e.type === 'treinador' && e.id) extra = `<h3>${ic('route')}${esc(t('course'))} · ${(d.course || []).length} ${esc(t('points'))}</h3>
      <div class="row"><button class="btn cy sm" id="fRec">${ic('flag')}${esc(t('recNew'))}</button>${(d.course || []).length ? `<button class="btn gh sm" id="fRecM">${ic('plus')}${esc(t('recMore'))}</button>` : ''}</div>
      <label class="f">${esc(t('limitS'))}<input class="inp" type="number" id="fLim" value="${d.limit || 0}"></label>`;
  el.innerHTML = `<div class="card">
      <h3>${ic(TIC[e.type])} ${esc(e.id ? '#' + e.id : t('newPt'))}</h3>
      ${!e.id ? `<label class="f">${esc(t('type'))}<div class="seg" id="fType">${['estabulo', 'treinador', 'domador', 'zona'].map((k) => `<button data-k="${k}" class="${e.type === k ? 'on' : ''}">${ic(TIC[k])}${esc(tl(k))}</button>`).join('')}</div></label>` : ''}
      <p class="hint2">${esc(t('h_' + e.type))}</p>
      <label class="f">${esc(t('label'))}<input class="inp" id="fLabel" maxlength="90" value="${esc(e.label || '')}"></label>
      ${e.type !== 'zona' ? `<label class="f">${esc(t('npcM'))}<input class="inp mono" id="fNpc" value="${esc(e.npc || '')}"></label>${tog('blip', e.blip !== false, t('blip'))}` : ''}
    </div>
    ${extra ? `<div class="card">${extra}</div>` : ''}
    ${!e.id ? `<p class="hint2">${esc(t('newHint'))}</p>` : ''}
    <div class="actions">${e.id ? `<button class="btn cy" id="fSave">${ic('save')} ${esc(t('save'))}</button>` : ''}
      <button class="btn ${e.id ? 'gh' : 'cy'}" id="fAim">${ic('aim')} ${esc(t(e.id ? 'aimMove' : 'aimPlace'))}</button>
      ${e.id ? `<button class="btn gh" id="fGo">${ic('tp')} ${esc(t('go'))}</button><button class="btn gh red" id="fDel">${ic('trash')} ${esc(t('del'))}</button>` : ''}</div>`;
  const read = () => {
    e.label = ($('fLabel') || {}).value || '';
    if ($('fNpc')) e.npc = $('fNpc').value.trim();
    if ($('fRad')) d.radius = Number($('fRad').value) || 60;
    if ($('fLim')) d.limit = Number($('fLim').value) || 0;
    if ($('fCnt')) d.count = Number($('fCnt').value) || 3;
    el.querySelectorAll('[data-wr]').forEach((s) => { d.wild[Number(s.dataset.wr)].rarity = s.value; });
    el.querySelectorAll('[data-ww]').forEach((s) => { d.wild[Number(s.dataset.ww)].weight = Number(s.value) || 10; });
  };
  el.querySelectorAll('[data-wa]').forEach((b) => b.onclick = () => { read(); d.wild.push({ model: b.dataset.wa, rarity: 'comum', weight: 10 }); pointForm(el, tl); });
  el.querySelectorAll('[data-wd]').forEach((b) => b.onclick = () => { read(); d.wild.splice(Number(b.dataset.wd), 1); pointForm(el, tl); });
  if ($('zq')) $('zq').oninput = () => { read(); S.zq = $('zq').value; const p = $('zq').selectionStart; pointForm(el, tl); const n = $('zq'); n.focus(); n.setSelectionRange(p, p); };
  el.querySelectorAll('[data-tier]').forEach((b) => b.onclick = () => { read(); d.tier = b.dataset.tier; pointForm(el, tl); });
  el.querySelectorAll('#fType [data-k]').forEach((b) => b.onclick = () => { read(); e.type = b.dataset.k; pointForm(el, tl); });
  el.querySelectorAll('[data-tog="blip"]').forEach((b) => b.onclick = () => { read(); e.blip = e.blip === false; pointForm(el, tl); });
  if ($('fSave')) $('fSave').onclick = async () => { read(); await adm('adminSave', e); const np = (S.d.points || []).find((x) => x.id === e.id); if (np) S.ed = JSON.parse(JSON.stringify(np)); adminView(); };
  $('fAim').onclick = () => { read(); post('adminPlace', e); };
  if ($('fPv')) $('fPv').onclick = () => { read(); post('adminPlace', Object.assign({}, e, { sub: 'preview' })); };
  if ($('fWs')) $('fWs').onclick = () => { read(); post('adminPlace', Object.assign({}, e, { sub: 'wagon' })); };
  if ($('fRec')) $('fRec').onclick = () => post('adminCourse', { id: e.id });
  if ($('fRecM')) $('fRecM').onclick = () => post('adminCourse', { id: e.id, keep: true });
  if ($('fGo')) $('fGo').onclick = () => post('adminTp', { x: e.x, y: e.y, z: e.z });
  confirmBtn($('fDel'), async () => { await adm('adminDelete', { id: e.id }); S.ed = null; adminView(); });
}

// catálogo
function catTab(ac) {
  const A = S.d;
  const f = S.filt === 'wagon' || S.filt === 'vip' || S.filt === 'horse' ? S.filt : 'horse';
  const list = (A.catalog || []).filter((c) => f === 'vip' ? c.vip : c.kind === f);
  ac.innerHTML = `<div class="col">
      <div class="filters">${[['horse', 'horses'], ['wagon', 'wagons'], ['vip', 'vip']].map(([k, l]) => `<button class="fchip${f === k ? ' on' : ''}${k === 'vip' ? ' vipf' : ''}" data-f="${k}">${esc(t(l))}</button>`).join('')}</div>
      <div class="row"><button class="btn cy grow" id="cNew">${ic('plus')}${esc(t('newItem'))}</button><button class="btn gh" id="cSeed">${ic('box')}${esc(t('seed'))}</button></div>
      <div class="list">${list.map((c) => { const r = rar(c.rarity); return `<button class="li sm${S.ed && S.ed.id === c.id && S.ed.model !== undefined ? ' sel' : ''}${c.enabled ? '' : ' off'}" data-id="${c.id}" style="${rcv(r.color)}">
        <span class="ico" style="width:4rem">${artOf(c.kind, c.model)}</span><span class="nm"><b>${esc(c.label)}</b><small><span style="color:${r.color}">${esc(L(r.label))}</span> · ${c.price > 0 && !c.vip ? money(c.price) : ''}${c.gold > 0 ? ' · ' + num(c.gold) + ' ' + 'Bufunfas' : ''}</small></span>
        <span class="tags">${c.vip ? `<span class="tag vip">VIP</span>` : ''}${c.enabled ? '' : `<span class="tag">${esc(t('hideN'))}</span>`}${c.stock >= 0 ? `<span class="tag">${c.stock}</span>` : ''}</span></button>`; }).join('') || `<div class="empty">—</div>`}</div>
    </div><div class="col" id="cf"></div>`;
  ac.querySelectorAll('[data-f]').forEach((b) => b.onclick = () => { S.filt = b.dataset.f; S.ed = null; adminView(); });
  $('cNew').onclick = () => { S.ed = { id: null, kind: f === 'wagon' ? 'wagon' : 'horse', model: f === 'wagon' ? 'cart01' : 'a_c_horse_morgan_bay', label: '', breed: '', price: 100, gold: 0, vip: f === 'vip', rarity: 'comum', stats: { speed: 5, accel: 5, stamina: 5, health: 5, handling: 5 }, stock: -1, enabled: true, sort: 0, descr: '', slots: 20, weight: 60000 }; adminView(); };
  $('cSeed').onclick = async () => { await adm('adminSeed'); adminView(); };
  ac.querySelectorAll('.li[data-id]').forEach((b) => b.onclick = () => { const c = (S.d.catalog || []).find((x) => x.id === Number(b.dataset.id)); if (c) { S.ed = JSON.parse(JSON.stringify(c)); S.mq = ''; adminView(); } });
  catForm($('cf'));
}
function catForm(el) {
  const e = S.ed;
  if (!e || e.model === undefined) { el.innerHTML = `<div class="empty big">${ic('list')}<p>${esc(t('pickItem'))}</p></div>`; return; }
  const horse = e.kind === 'horse';
  const mq = (S.mq || '').toLowerCase();
  const opts = horse ? HORSES.filter((h) => !mq || (h[0] + ' ' + h[2] + ' ' + h[3] + ' ' + (BREEDS[h[1]] || [''])[0]).toLowerCase().includes(mq))
    : WAGONS.filter((w) => !mq || (w[0] + ' ' + w[1] + ' ' + w[2]).toLowerCase().includes(mq));
  const r = rar(e.rarity);
  const total = STATS.reduce((a, k) => a + (e.stats[k] || 0), 0);
  el.innerHTML = `<div class="grid2" style="grid-template-columns:1fr 1fr;align-items:start">
    <div class="col" style="overflow:visible">
      <div class="stage${horse ? '' : ' wag'}" style="${rcv(r.color)};height:11rem">${artOf(e.kind, e.model)}<span class="ribbon">${esc(L(r.label))}</span>${e.vip ? `<span class="vipr tag vip">${ic('crown')}VIP</span>` : ''}</div>
      ${!e.id ? `<label class="f">${esc(t('kind'))}<div class="seg" id="eKind"><button data-k="horse" class="${horse ? 'on' : ''}">${ic('horse')}${esc(t('horses'))}</button><button data-k="wagon" class="${horse ? '' : 'on'}">${ic('wagon')}${esc(t('wagons'))}</button></div></label>` : ''}
      <label class="f">${esc(t('model'))}<div class="search">${ic('search')}<input class="inp" id="eMq" value="${esc(S.mq || '')}" placeholder="${esc(t('search'))}"></div></label>
      <div class="mpick">${opts.slice(0, 120).map((o) => `<button class="${o[0] === e.model ? 'on' : ''}" data-m="${o[0]}">${horse ? horseSVG(o[0]) : wagonSVG()}<span>${esc(horse ? `${(BREEDS[o[1]] || BREEDS.other)[S.lang === 'en' ? 1 : 0]} · ${S.lang === 'en' ? o[3] : o[2]}` : o[S.lang === 'en' ? 2 : 1])}<small class="mono">${esc(o[0])}</small></span></button>`).join('')}</div>
      <label class="f">${esc(t('custom'))}<input class="inp mono" id="eModel" value="${esc(e.model)}"></label>
    </div>
    <div class="col" style="overflow:visible">
      <label class="f">${esc(t('label'))}<input class="inp" id="eLabel" maxlength="60" value="${esc(e.label)}"></label>
      ${horse ? `<label class="f">${esc(t('breed'))}<input class="inp" id="eBreed" maxlength="60" value="${esc(e.breed || '')}" placeholder="${esc(breedOf(e.model))}"></label>` : ''}
      <label class="f">${esc(t('rarityL'))}<div class="rsel">${rars().map((x) => `<button data-r="${x.id}" class="${e.rarity === x.id ? 'on' : ''}" style="--c:${x.color};--cs:${x.color}80">${esc(L(x.label))}</button>`).join('')}</div></label>
      <div class="grid2"><label class="f">${esc(t('priceL'))}<input class="inp" id="ePrice" type="number" min="0" step="0.5" value="${e.price}" ${e.vip ? 'disabled' : ''}></label>
        <label class="f">${esc(t('goldL'))}<input class="inp" id="eGold" type="number" min="0" value="${e.gold}"></label></div>
      <div class="row wrap">${tog('vip', e.vip, t('vipL'))}${tog('enabled', e.enabled, t('enabled'))}</div>
      <div class="grid2"><label class="f">${esc(t('stockL'))}<input class="inp" id="eStock" type="number" min="-1" value="${e.stock}"></label>
        <label class="f">${esc(t('sortL'))}<input class="inp" id="eSort" type="number" value="${e.sort}"></label></div>
      ${horse ? `<div class="card">${STATS.map((k) => `<div class="statin"><span>${esc(t(k))}</span><input type="range" min="1" max="10" value="${e.stats[k] || 5}" data-s="${k}"><b id="sv-${k}">${e.stats[k] || 5}</b></div>`).join('')}
        <div class="total">${esc(t('total'))}: <b id="stot">${total}</b> / 50</div></div>`
        : `<div class="grid2"><label class="f">${esc(t('slots'))}<input class="inp" id="eSlots" type="number" value="${e.slots}"></label><label class="f">${esc(t('weight'))}<input class="inp" id="eWeight" type="number" value="${e.weight}"></label></div>`}
      <label class="f">${esc(t('descr'))}<textarea class="inp" id="eDescr" rows="2" maxlength="240">${esc(e.descr || '')}</textarea></label>
      <div class="actions"><button class="btn cy" id="eSave">${ic('save')}${esc(t('save'))}</button><button class="btn gh" id="eSee">${ic('eye')}${esc(t('seeModel'))}</button>
        <span class="grow"></span>${e.id ? `<button class="btn gh red" id="eDel">${ic('trash')}${esc(t('del'))}</button>` : ''}</div>
    </div></div>`;
  const read = () => {
    e.label = $('eLabel').value; if ($('eBreed')) e.breed = $('eBreed').value;
    e.model = $('eModel').value.trim().toLowerCase();
    e.price = Number($('ePrice').value) || 0; e.gold = Number($('eGold').value) || 0;
    e.stock = Number($('eStock').value); if (Number.isNaN(e.stock)) e.stock = -1;
    e.sort = Number($('eSort').value) || 0; e.descr = $('eDescr').value;
    if ($('eSlots')) { e.slots = Number($('eSlots').value) || 20; e.weight = Number($('eWeight').value) || 60000; }
  };
  el.querySelectorAll('#eKind [data-k]').forEach((b) => b.onclick = () => { read(); e.kind = b.dataset.k; e.model = e.kind === 'wagon' ? 'cart01' : 'a_c_horse_morgan_bay'; catForm(el); });
  el.querySelectorAll('[data-m]').forEach((b) => b.onclick = () => {
    read(); e.model = b.dataset.m;
    if (horse) { const h = HORSE_BY_MODEL[e.model]; if (h) { const br = (BREEDS[h[1]] || BREEDS.other)[S.lang === 'en' ? 1 : 0]; e.label = `${br} ${S.lang === 'en' ? h[3] : h[2]}`; e.breed = br; } }
    else { const w = WAGON_BY_MODEL[e.model]; if (w) e.label = w[S.lang === 'en' ? 2 : 1]; }
    catForm(el);
  });
  const mqi = $('eMq'); mqi.oninput = () => { read(); S.mq = mqi.value; const p = mqi.selectionStart; catForm(el); const n = $('eMq'); n.focus(); n.setSelectionRange(p, p); };
  el.querySelectorAll('[data-r]').forEach((b) => b.onclick = () => { read(); e.rarity = b.dataset.r; catForm(el); });
  el.querySelectorAll('[data-tog]').forEach((b) => b.onclick = () => { read(); e[b.dataset.tog] = !e[b.dataset.tog]; catForm(el); });
  el.querySelectorAll('[data-s]').forEach((s) => s.oninput = () => {
    e.stats[s.dataset.s] = Number(s.value); $('sv-' + s.dataset.s).textContent = s.value;
    $('stot').textContent = STATS.reduce((a, k) => a + (e.stats[k] || 0), 0);
  });
  $('eSave').onclick = async () => { read(); const r2 = await adm('adminCat', e); if (r2 && r2.catalog) { const c = r2.catalog.find((x) => x.id === r2.sel); if (c) S.ed = JSON.parse(JSON.stringify(c)); adminView(); } };
  $('eSee').onclick = () => { read(); S.pv = true; post('preview', { model: e.model, kind: e.kind }); adminView(); };
  confirmBtn($('eDel'), async () => { await adm('adminCatDel', { id: e.id }); S.ed = null; adminView(); });
}

// cavalos dos jogadores
async function horsesTab(ac) {
  ac.innerHTML = `<div class="col"><div class="row"><div class="search grow">${ic('search')}<input class="inp" id="hq" placeholder="${esc(t('search'))}" value="${esc(S.hq || '')}"></div><button class="btn cy" id="hgo">${ic('search')}</button></div><div id="hl"><div class="empty">...</div></div></div>`;
  const load = async () => {
    const r = await post('adminHorses', { q: $('hq').value });
    if (!r || !r.horses) return;
    const cat = (S.d.catalog || []);
    $('hl').innerHTML = `<div class="card"><h3>${ic('plus')}${esc(t('giveT'))}</h3><div class="grid3" style="display:grid;grid-template-columns:1fr 1fr auto;gap:.5rem">
        <select class="inp" id="gT">${r.online.map((p) => `<option value="${p.id}">${p.id} · ${esc(p.name)}</option>`).join('')}</select>
        <select class="inp" id="gC">${cat.map((c) => `<option value="${c.id}">${c.kind === 'wagon' ? '🛞 ' : '🐴 '}${esc(c.label)}</option>`).join('')}</select>
        <button class="btn cy" id="gGo">${ic('plus')}${esc(t('give'))}</button></div></div>
      <div class="list">${r.horses.map((h) => `<div class="li sm" style="${rcv(rar(h.rarity).color)}"><span class="ico" style="width:4rem">${horseSVG(h.model)}</span>
        <span class="nm"><b>${esc(h.name)} ${h.vip ? '<span class="tag vip">VIP</span>' : ''}${h.dead ? `<span class="tag red">${esc(t('hurt'))}</span>` : ''}</b><small>${esc(t('owner'))}: ${esc(h.owner)} · ${esc(h.model)} · ${esc(t('training'))} ${h.train}/${h.trainMax} · ${esc(t('bond'))} ${h.bond} · ${ic(h.gender === 'female' ? 'female' : 'male')}</small>${ageMini(h)}${lifeTags(h)}</span>
        <span class="acts"><select class="inp" style="width:4.2rem;height:2rem" data-tr="${h.id}">${Array.from({ length: h.trainMax + 1 }, (_, i) => `<option${i === h.train ? ' selected' : ''}>${i}</option>`).join('')}</select>
          <input class="inp" type="number" min="0" max="${S.d.lifeDays || 30}" step="1" style="width:4.2rem;height:2rem" title="${esc(t('ageSet'))}" data-age="${h.id}" value="${Math.floor((h.age || {}).days || 0)}">
          <button class="btn ${h.breedFree ? 'gold' : 'gh'} sm" data-free="${h.id}" title="${esc(t(h.breedFree ? 'freeOff' : 'freeOn'))}">${ic('heart')}${esc(t(h.breedFree ? 'freeOff' : 'freeOn'))}</button>
          ${(h.age || {}).preg || (h.age || {}).foal ? `<button class="btn gh sm" data-birth="${h.id}" title="${esc(t('birthNow'))}">${ic('heart')}</button>` : ''}
          ${h.dead ? `<button class="btn gh sm" data-heal="${h.id}">${ic('heart')}${esc(t('heal'))}</button>` : ''}<button class="btn gh red sm" data-del="${h.id}">${ic('trash')}</button></span></div>`).join('') || '<div class="empty">—</div>'}</div>`;
    $('gGo').onclick = async () => { await post('adminHorseAct', { act: 'give', target: Number($('gT').value), cat: Number($('gC').value) }); load(); };
    $('hl').querySelectorAll('[data-tr]').forEach((s) => s.onchange = async () => { await post('adminHorseAct', { act: 'train', id: Number(s.dataset.tr), v: Number(s.value) }); });
    $('hl').querySelectorAll('[data-age]').forEach((s) => s.onchange = async () => { await post('adminHorseAct', { act: 'age', id: Number(s.dataset.age), v: Number(s.value) }); load(); });
    $('hl').querySelectorAll('[data-free]').forEach((b) => b.onclick = async () => { b.disabled = true; await post('adminHorseAct', { act: 'breedFree', id: Number(b.dataset.free) }); load(); });
    $('hl').querySelectorAll('[data-birth]').forEach((b) => b.onclick = async () => { await post('adminHorseAct', { act: 'birth', id: Number(b.dataset.birth) }); setTimeout(load, 1500); });
    $('hl').querySelectorAll('[data-heal]').forEach((b) => b.onclick = async () => { await post('adminHorseAct', { act: 'heal', id: Number(b.dataset.heal) }); load(); });
    $('hl').querySelectorAll('[data-del]').forEach((b) => confirmBtn(b, async () => { await post('adminHorseAct', { act: 'del', id: Number(b.dataset.del) }); load(); }));
  };
  $('hgo').onclick = () => { S.hq = $('hq').value; load(); };
  $('hq').onkeydown = (ev) => { if (ev.key === 'Enter') { S.hq = $('hq').value; load(); } };
  load();
}
// itens: para que serve cada um e onde compra · pegar para testar
function itemsTab(ac) {
  const list = S.d.items || [];
  const groups = [['garden', 'itGarden', 'box'], ['domador', 'itTamer', 'lasso'], ['cuidado', 'itCare', 'heart']];
  const where = (it) => it.where ? `<span class="tag cy">${ic('bag')}${esc(t('soldAt', t(it.where === 'domador' ? 'atTamer' : 'atTrainer')))}${it.price ? ' · ' + money(it.price) : ''}</span>` : `<span class="tag">${esc(t('notSold'))}</span>`;
  ac.innerHTML = `<div class="col"><p class="hint2">${esc(t('itHint'))}</p>${groups.map(([k, lbl, icon]) => { const g = list.filter((it) => it.cat === k); if (!g.length) return '';
    return `<div class="card"><h3>${ic(icon)}${esc(t(lbl))} · ${g.length}</h3><div class="list">${g.map((it) => `<div class="li sm itrow${it.exists ? '' : ' off'}">
      <span class="ico"><img src="${S.img}${esc(it.image)}" onerror="this.style.visibility='hidden'"></span>
      <span class="nm"><b>${esc(it.label)}</b><small class="mono">${esc(it.name)}</small><small>${esc(L(it.use))}</small></span>
      <span class="acts row">${where(it)}${it.exists ? '' : `<span class="tag red">${esc(t('missing'))}</span>`}
        <span class="qty" data-q="${esc(it.name)}"><button data-d="-1">−</button><input value="1" readonly><button data-d="1">+</button></span>
        <button class="btn cy sm" data-take="${esc(it.name)}" ${it.exists ? '' : 'disabled'}>${ic('plus')}${esc(t('takeIt'))}</button></span></div>`).join('')}</div></div>`; }).join('')}</div>`;
  ac.querySelectorAll('.qty').forEach((q) => q.querySelectorAll('button').forEach((b) => b.onclick = () => { const i = q.querySelector('input'); i.value = clamp(Number(i.value) + Number(b.dataset.d), 1, 20); }));
  ac.querySelectorAll('[data-take]').forEach((b) => b.onclick = async () => {
    const n = Number(ac.querySelector(`[data-q="${b.dataset.take}"] input`).value);
    const r = await post('adminHorseAct', { act: 'item', item: b.dataset.take, n });
    if (r) sfx('cp');
  });
}
function logTab(ac) {
  const icon = { compra: 'bag', venda: 'bag', treino: 'trophy', ferrador: 'hammer', domador: 'lasso', admin: 'gear', vida: 'clock' };
  ac.innerHTML = `<div class="col"><div class="list">${(S.d.logs || []).map((l) => `<div class="li sm"><span class="ico">${ic(icon[l.kind] || 'list')}</span>
    <span class="nm"><b>${esc(l.text)}</b><small>${esc(l.who)} · ${esc(when(l.at))}</small></span><span class="tag">${esc(l.kind)}</span></div>`).join('') || `<div class="empty">${esc(t('noLogs'))}</div>`}</div></div>`;
}

// ---------------------------------------------------------------------------- SOM (sintetizado)
let AC = null;
function actx() { if (!AC) { try { AC = new (window.AudioContext || window.webkitAudioContext)(); } catch (e) { AC = null; } } return AC; }
function tone(f, dur, vol, type, delay) {
  const c = actx(); if (!c) return;
  const o = c.createOscillator(), g = c.createGain(), t0 = c.currentTime + (delay || 0);
  o.type = type || 'sine'; o.frequency.setValueAtTime(f, t0);
  g.gain.setValueAtTime(0.0001, t0); g.gain.exponentialRampToValueAtTime((vol || 0.15) * 0.4, t0 + 0.01); g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
  o.connect(g).connect(c.destination); o.start(t0); o.stop(t0 + dur + 0.05);
}
function sfx(k) {
  if (k === 'cp') { tone(880, 0.18, 0.14, 'triangle'); tone(1320, 0.22, 0.1, 'triangle', 0.08); }
  else if (k === 'win') { [523, 659, 784, 1046].forEach((f, i) => tone(f, 0.35, 0.13, 'triangle', i * 0.09)); }
  else if (k === 'clink') { tone(2200, 0.08, 0.16, 'square'); tone(3400, 0.12, 0.08, 'sine', 0.01); }
  else if (k === 'perfect') { tone(2600, 0.1, 0.16, 'square'); tone(3900, 0.25, 0.1, 'sine', 0.03); }
  else if (k === 'bad') { tone(180, 0.25, 0.18, 'sawtooth'); }
  else if (k === 'neigh') { const c = actx(); if (!c) return; [0, 0.12, 0.24].forEach((d, i) => tone(520 - i * 70, 0.18, 0.08, 'sawtooth', d)); }
}

// ---------------------------------------------------------------------------- Garden: sem minijogos
//   Ferrar, domar e cruzar viraram uma barra de progresso com tempo (ESC cancela).
//   ferrar 20 s · domar 20-60 s (pela raridade) · cruzar 30 s
const SG = { on: false }, TG = { on: false, keys: {} }, BG = { on: false };
function timedCard(o) {
  // Garden: barra padrão (Garden-UI); X cancela
  $('game').hidden = true;
  const st = { on: true };
  gardenWork(o.title, o.secs * 1000, false).then((ok) => {
    if (!st.on) return;
    if (ok) { st.on = false; sfx('win'); o.done(); }
    else if (o.cancel) o.cancel();
  });
  return st;
}
function shoeGame(d) {
  TG.on = false; BG.on = false;
  const st = timedCard({ icon: 'shoe', title: t('shoeT'), sub: esc(d.label || ''), secs: 20, cancel: () => SG.cancel && SG.cancel(), done: () => { SG.on = false; post('shoeDone', { quality: 0.9 }); } });
  SG.on = true; SG.job = d.job;
  SG.hit = () => {};
  SG.cancel = () => { st.on = false; SG.on = false; $('game').hidden = true; post('shoeDone', { quality: 0.3, cancel: SG.job }); };
}
function tameGame(d) {
  SG.on = false; BG.on = false;
  const secs = Math.round(Math.min(60, 20 + Math.max(0, (d.hard || 1) - 0.8) * 20));
  const st = timedCard({ icon: 'lasso', title: t('tameT'), sub: `<span style="color:${d.color || ''}">${esc(d.rlabel || '')}</span>`, secs, style: `style="${rcv(d.color || '#787e88')}"`,
    cancel: () => TG.cancel && TG.cancel(), done: () => { TG.on = false; sfx('neigh'); post('tameDone', { ok: true }); } });
  TG.on = true; TG.keys = {};
  TG.cancel = () => { st.on = false; TG.on = false; $('game').hidden = true; post('tameDone', { ok: false }); };
}
function breedGame(d) {
  SG.on = false; TG.on = false;
  const st = timedCard({ icon: 'heart', title: t('bgT'), sub: `${ic('male')} ${esc(d.male)} · ${ic('female')} ${esc(d.female)}`, secs: 30,
    cancel: () => BG.cancel && BG.cancel(), done: () => { BG.on = false; post('breedDone', { score: 0.7 }); } });
  BG.on = true;
  BG.hit = () => {};
  BG.cancel = () => { st.on = false; BG.on = false; $('game').hidden = true; post('breedDone', { score: 0 }); };
}

// ---------------------------------------------------------------------------- HUDs
function trainHud(m) {
  const el = $('trainhud');
  if (!m.show) { el.hidden = true; return; }
  el.hidden = false;
  const pct = Math.max(0, Math.min(100, (m.val / Math.max(1, m.max)) * 100));
  el.innerHTML = `<div class="r1"><span class="sticker" style="width:2.2rem;height:2.2rem">${ic('flag')}</span><b>${esc(t('trainHud'))} · ${m.st}/${m.n}</b>${m.left != null ? `<span class="t${m.left < 10 ? ' low' : ''}">${Math.max(0, m.left).toFixed(1)}s</span>` : ''}</div>
    <div class="cps">${Array.from({ length: m.n }, (_, i) => `<i class="${i < m.st - 1 ? 'on' : (i === m.st - 1 ? 'cur' : '')}"></i>`).join('')}</div>
    <div class="th-st"><b>${esc(m.title || '')}</b><p>${esc(m.desc || '')}</p></div>
    <div class="th-bar"><span>${m.val}${esc(m.unit || '')}</span><div><i style="width:${pct}%"></i></div><span>${m.max}${esc(m.unit || '')}</span></div>
    ${m.out ? `<div class="th-out">${esc(m.outTxt || '')}</div>` : ''}`;
}
let luT = null;
function levelUp(h) {
  const el = $('levelup');
  el.innerHTML = `<small>${esc(t('lvUp'))}</small><h2>${esc(t('level'))} ${h.train}</h2><p>${esc(t('lvTxt', h.name, h.train))}</p>${pips(h.train, h.trainMax, true)}`;
  el.hidden = false; sfx('win');
  clearTimeout(luT); luT = setTimeout(() => { el.hidden = true; }, 4500);
}
function aimHud(m) {
  const el = $('aimhud');
  if (!m.show) { el.hidden = true; return; }
  el.hidden = false;
  el.classList.toggle('lock', !!m.lock);
  el.querySelector('.ah-mode').innerHTML = ic('aim');
  el.querySelector('.ah-title').textContent = m.title || '';
  el.querySelector('.ah-target').textContent = m.target || '';
  el.querySelector('.ah-info').textContent = m.info || '';
  el.querySelector('.ah-keys').innerHTML = (m.keys || []).map(([k, v]) => `<span><kbd>${esc(k)}</kbd>${esc(v)}</span>`).join('');
}

// ---------------------------------------------------------------------------- roteador
function render() {
  const v = S.view;
  if (v === 'stable') stableView();
  else if (v === 'horse') horseView();
  else if (v === 'trainer') trainerView();
  else if (v === 'tamer') tamerView();
  else if (v === 'keep') keepView();
  else if (v === 'offerMake') offerMakeView();
  else if (v === 'offer') offerView();
  else if (v === 'admin') adminView();
}
function close() {
  if (S.view === 'offer' && S.d) { post('offerReply', { id: S.d.id, yes: false }); }
  S.view = null; S.pv = false; closeModal();
  $('panel').hidden = true; $('panel').style.height = '';
  post('close');
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  switch (m.action) {
    case 'open':
      if (m.lang) S.lang = m.lang;
      if (m.img) S.img = m.img;
      if (m.icons) S.icons = m.icons;
      if (m.gold !== undefined) S.gold = m.gold;
      closeModal();
      if (m.view === 'shoe') { $('panel').hidden = true; S.view = 'shoe'; shoeGame(m.data || {}); return; }
      if (m.view === 'tame') { $('panel').hidden = true; S.view = 'tame'; tameGame(m.data || {}); return; }
      if (m.view === 'breed') { $('panel').hidden = true; S.view = 'breed'; breedGame(m.data || {}); return; }
      S.tk = null;
      S.view = m.view; S.d = m.data || {}; S.tab = null; S.sel = null; S.q = ''; S.filt = 'all'; S.pv = false; S.ed = null;
      render(); break;
    case 'close': S.view = null; S.pv = false; $('panel').hidden = true; $('panel').style.height = ''; closeModal(); $('game').hidden = true; SG.on = false; TG.on = false; BG.on = false; break;
    case 'boot': if (m.lang) S.lang = m.lang; if (m.img) S.img = m.img; break;
    case 'toast': toast(m.msg, m.kind); break;
    case 'hint': { const h = $('hint'); if (!m.show) h.hidden = true; else { h.hidden = false; $('hint-k').textContent = m.key || 'ALT'; $('hint-t').textContent = m.text || ''; } break; }
    case 'aim': aimHud(m); break;
    case 'gold': S.gold = m.gold || 0; { const c = $('goldchip'); if (c) c.textContent = num(S.gold); } break;
    case 'stock': if (S.view === 'stable' && S.d && S.d.catalog) { const c = S.d.catalog.find((x) => x.id === m.id); if (c) { c.stock = m.stock; if (!S.pv) stableView(); } } break;
    case 'trainhud': trainHud(m); break;
    case 'levelup': if (m.horse) levelUp(m.horse); break;
    case 'sfx': sfx(m.k); break;
  }
});
window.addEventListener('keydown', (e) => {
  const k = (e.key || '').toLowerCase();
  if (SG.on) { if (k === ' ' || k === 'enter') { e.preventDefault(); SG.hit(); } else if (k === 'escape') SG.cancel(); return; }
  if (TG.on) { if (k === 'escape' && TG.cancel) TG.cancel(); return; }
  if (BG.on) { if (k === ' ' || k === 'enter') { e.preventDefault(); BG.hit(); } else if (k === 'escape') BG.cancel(); return; }
  if (k === 'escape') { if (!$('modal').hidden) closeModal(); else if (S.view && S.view !== 'shoe' && S.view !== 'tame' && S.view !== 'breed') close(); }
});
window.addEventListener('keyup', (e) => { if (TG.on) TG.keys[(e.key || '').toLowerCase()] = false; });

// ---------------------------------------------------------------------------- CUSTOMIZAR A CARROÇA
const WCT = {
  pt: { wcT: 'Carroça', wcBtn: 'Customizar', livery: 'Pintura', tint: 'Cor', extras: 'Acessórios', lantern: 'Lanternas', cargo: 'Carga', tarp: 'Lona', clean: 'Lavar',
    wcHint: 'Clique para provar na carroça. Só paga o que ainda não comprou para ela.', wcDefault: 'Original', wcNone: 'Nenhuma', wcOn: 'Ligado', wcOff: 'Desligado',
    wcEmpty: 'Esta carroça não tem opções nessa parte.', tarpH: 'Altura da lona (carroças cobertas)', cleanH: 'Deixa a carroça limpa, sem lama.', wcPreset: 'Opção %s' },
  en: { wcT: 'Wagon', wcBtn: 'Customize', livery: 'Paint', tint: 'Color', extras: 'Accessories', lantern: 'Lanterns', cargo: 'Cargo', tarp: 'Canvas', clean: 'Wash',
    wcHint: 'Click to try it on the wagon. You only pay for what it does not have yet.', wcDefault: 'Original', wcNone: 'None', wcOn: 'On', wcOff: 'Off',
    wcEmpty: 'This wagon has no options here.', tarpH: 'Canvas height (covered wagons)', cleanH: 'Leaves the wagon clean, no mud.', wcPreset: 'Option %s' },
};
const wt = (k, ...a) => { let s = (WCT[S.lang] || WCT.pt)[k] ?? k; a.forEach((v) => { s = String(s).replace(/%s/, v); }); return s; };
const WC_IC = { livery: 'edit', tint: 'gear', extras: 'list', lantern: 'bolt', cargo: 'trophy', tarp: 'refresh', clean: 'brush' };

async function wcOpen(id) {
  const r = await post('wcOpen', { id });
  if (!r || !r.wagon) return;
  const c = r.custom || {};
  S.wc = { d: r, sel: { livery: c.livery, tint: c.tint, extras: Object.assign({}, c.extras || {}), lantern: c.lantern, cargo: c.cargo, tarp: c.tarp, clean: false }, cat: 'livery' };
  (r.opts.extras || []).forEach((e) => { if (S.wc.sel.extras[e.id] == null) S.wc.sel.extras[e.id] = e.on; });
  S.pv = true;
  wcView();
}
function wcKeys(sel) {
  const k = [];
  if (sel.livery != null) k.push('livery:' + sel.livery);
  if (sel.tint != null) k.push('tint:' + sel.tint);
  Object.entries(sel.extras || {}).forEach(([id, on]) => { if (on) k.push('extra:' + id); });
  if (sel.lantern) k.push('lantern:' + sel.lantern);
  if (sel.cargo) k.push('cargo:' + sel.cargo);
  return k;
}
function wcCost() {
  const W = S.wc, own = new Set(W.d.owned || []), P = W.d.prices || {};
  const extras0 = {}; (W.d.opts.extras || []).forEach((e) => { extras0[e.id] = e.on; });
  let c = 0; const list = [];
  wcKeys(W.sel).forEach((k) => {
    if (own.has(k)) return;
    const [cat, v] = k.split(':');
    if (cat === 'extra' && extras0[v]) return; // já vem ligado de fábrica
    const p = Number(P[cat] || 0); if (p > 0) { c += p; list.push([cat, v, p]); }
  });
  if (W.sel.clean && P.clean) { c += Number(P.clean); list.push(['clean', '', Number(P.clean)]); }
  return [Math.round(c * 100) / 100, list];
}
function wcView() {
  const root = $('panel'), W = S.wc, d = W.d, o = d.opts || {};
  root.className = 'panel slim side tack'; root.hidden = false; root.style.height = '';
  const cats = ['livery', 'tint', 'extras'];
  if ((d.lanterns || []).length) cats.push('lantern');
  if ((d.cargo || []).length) cats.push('cargo');
  cats.push('tarp', 'clean');
  const cat = cats.includes(W.cat) ? W.cat : cats[0];
  const own = new Set(d.owned || []);
  const P = d.prices || {};
  const pr = (key, cat2) => own.has(key) ? `<small>${esc(t('owned'))}</small>` : `<small>${Number(P[cat2] || 0) > 0 ? money(P[cat2]) : esc(t('free0'))}</small>`;
  let grid = '';
  if (cat === 'livery' || cat === 'tint') {
    const list = cat === 'livery' ? (o.liveries || []) : (o.tints || []);
    grid = list.length ? `<div class="tgrid"><button class="topt none${W.sel[cat] == null ? ' on' : ''}" data-wv="none">${ic('refresh')}<b>${esc(wt('wcDefault'))}</b><small>${esc(t('free0'))}</small></button>
      ${list.map((i) => `<button class="topt${W.sel[cat] === i ? ' on' : ''}${own.has(cat + ':' + i) ? ' own' : ''}" data-wv="${i}" style="--tc:#787e88"><i></i><b>#${i + 1}</b>${pr(cat + ':' + i, cat)}</button>`).join('')}</div>` : `<div class="empty">${esc(wt('wcEmpty'))}</div>`;
  } else if (cat === 'extras') {
    const list = o.extras || [];
    grid = list.length ? `<div class="tgrid">${list.map((e) => { const on = !!W.sel.extras[e.id]; return `<button class="topt${on ? ' on' : ''}${own.has('extra:' + e.id) ? ' own' : ''}" data-we="${e.id}" style="--tc:#787e88"><i></i><b>${esc(wt('wcPreset', e.id))}</b><small>${esc(on ? wt('wcOn') : wt('wcOff'))}${on && !own.has('extra:' + e.id) && !e.on && Number(P.extra || 0) > 0 ? ' · ' + money(P.extra) : ''}</small></button>`; }).join('')}</div>` : `<div class="empty">${esc(wt('wcEmpty'))}</div>`;
  } else if (cat === 'lantern' || cat === 'cargo') {
    const list = cat === 'lantern' ? d.lanterns : d.cargo;
    grid = `<div class="tgrid"><button class="topt none${!W.sel[cat] ? ' on' : ''}" data-wn="none">${ic('x')}<b>${esc(wt('wcNone'))}</b><small>${esc(t('free0'))}</small></button>
      ${list.map((x, i) => { const name = typeof x === 'object' ? x.name : x; const lbl = typeof x === 'object' ? L(x.label) : wt('wcPreset', i + 1); return `<button class="topt${W.sel[cat] === name ? ' on' : ''}${own.has(cat + ':' + name) ? ' own' : ''}" data-wn="${esc(name)}" style="--tc:#80858e"><i></i><b>${esc(lbl)}</b>${pr(cat + ':' + name, cat)}</button>`; }).join('')}</div>`;
  } else if (cat === 'tarp') {
    const v = W.sel.tarp == null ? 1 : W.sel.tarp;
    grid = `<div class="card"><p class="hint2">${esc(wt('tarpH'))}</p><input type="range" min="0" max="1" step="0.05" value="${v}" id="wcTarp"><b>${Math.round(v * 100)}%</b></div>`;
  } else {
    grid = `<div class="card"><p class="hint2">${esc(wt('cleanH'))}</p>${tog('wcclean', !!W.sel.clean, `${wt('clean')}${Number(P.clean || 0) > 0 ? ' · ' + money(P.clean) : ''}`)}</div>`;
  }
  const [cost, list] = wcCost();
  const nm = (c, v) => c === 'clean' ? wt('clean') : `${wt(c === 'extra' ? 'extras' : c)}${v !== '' ? ' ' + (isNaN(v) ? '' : '#' + (Number(v) + (c === 'extra' ? 0 : 1))) : ''}`;
  root.innerHTML = head(wt('wcT'), d.wagon.name, 'wagon', chipCash(d.cash)) + `<div class="body">
    <div class="tcats">${cats.map((c) => `<button class="tcat${c === cat ? ' on' : ''}" data-wc="${c}">${ic(WC_IC[c] || 'wagon')}<span>${esc(wt(c))}</span></button>`).join('')}</div>
    <p class="hint2">${esc(wt('wcHint'))}</p>
    ${grid}
    <div class="card tsum"><h3>${ic('bag')}${esc(t('cart'))}</h3>${list.length ? list.map(([c, v, p]) => `<div class="ln"><span>${esc(nm(c, v))}</span><b>${money(p)}</b></div>`).join('') : `<p class="muted sm">${esc(t('cartEmpty'))}</p>`}
      <div class="ln tot"><span>${esc(t('totalL'))}</span><b>${money(cost)}</b></div></div>
    <div class="pvrow"><button class="btn gh" data-rot="-25">${ic('rl')}</button><button class="btn gh" id="wcCancel">${ic('back')}${esc(t('cancel'))}</button><button class="btn gh" data-rot="25">${ic('rr')}</button></div>
    <button class="btn ${cost > 0 ? 'gold' : 'cy'} big full" id="wcSave" ${cost > (d.cash || 0) ? 'disabled' : ''}>${ic('check')}${esc(cost > 0 ? t('payFor', money(cost)) : t('save'))}</button>
  </div>`;
  bindHead(root);
  const tg = root.querySelector('.tgrid'); if (tg) tg.scrollTop = S.wcScroll || 0;
  const tryIt = () => { const g = root.querySelector('.tgrid'); S.wcScroll = g ? g.scrollTop : 0; post('wcTry', { custom: W.sel }); wcView(); };
  root.querySelectorAll('[data-wc]').forEach((b) => b.onclick = () => { W.cat = b.dataset.wc; S.wcScroll = 0; wcView(); });
  root.querySelectorAll('[data-wv]').forEach((b) => b.onclick = () => { W.sel[cat] = b.dataset.wv === 'none' ? null : Number(b.dataset.wv); tryIt(); });
  root.querySelectorAll('[data-we]').forEach((b) => b.onclick = () => { const id = b.dataset.we; W.sel.extras[id] = !W.sel.extras[id]; tryIt(); });
  root.querySelectorAll('[data-wn]').forEach((b) => b.onclick = () => { W.sel[cat] = b.dataset.wn === 'none' ? null : b.dataset.wn; tryIt(); });
  const tr = $('wcTarp'); if (tr) { tr.oninput = () => { tr.nextElementSibling.textContent = Math.round(tr.value * 100) + '%'; }; tr.onchange = () => { W.sel.tarp = Number(tr.value); tryIt(); }; }
  root.querySelectorAll('[data-tog="wcclean"]').forEach((b) => b.onclick = () => { W.sel.clean = !W.sel.clean; wcView(); });
  root.querySelectorAll('[data-rot]').forEach((b) => b.onclick = () => post('previewRot', { d: Number(b.dataset.rot) }));
  $('wcCancel').onclick = async () => { const r = await post('wcCancel'); S.wc = null; S.pv = false; if (r && r.catalog) S.d = r; stableView(); };
  $('wcSave').onclick = async () => {
    $('wcSave').disabled = true;
    const r = await post('wcSave', { custom: W.sel, factory: (W.d.opts.extras || []).filter((e) => e.on).map((e) => e.id) });
    if (r && r.catalog) { S.d = r; S.wc = null; S.pv = false; S.tab = 'mywagons'; sfx('win'); stableView(); } else if ($('wcSave')) $('wcSave').disabled = false;
  };
}

// Garden: barra padrão (Garden-UI) — só a barra e o texto, acima do HUD; o boneco fica parado e a câmera livre (X cancela)
async function gardenWork(label, ms, refocus) {
  const r = await post('gardenWork', { label: String(label || ''), ms: Math.round(ms), refocus: !!refocus });
  return r === true || (r && r.ok === true);
}

// ---------------------------------------------------------------------------- câmera da vitrine
// botão direito + arrastar = gira em volta · roda do mouse (fora das listas) = zoom
(function () {
  let drag = null, last = 0;
  const scrollable = (el) => { for (let n = el; n && n !== document.body; n = n.parentElement) { const s = getComputedStyle(n); if (/(auto|scroll)/.test(s.overflowY) && n.scrollHeight > n.clientHeight) return true; } return false; };
  document.addEventListener('contextmenu', (e) => { if (S.pv) e.preventDefault(); });
  document.addEventListener('mousedown', (e) => { if (S.pv && e.button === 2) { drag = { x: e.clientX, y: e.clientY }; e.preventDefault(); } });
  document.addEventListener('mouseup', (e) => { if (e.button === 2) drag = null; });
  document.addEventListener('mousemove', (e) => {
    if (!drag || !S.pv) return;
    const now = performance.now();
    if (now - last < 16) return;
    last = now;
    const dx = e.clientX - drag.x, dy = e.clientY - drag.y;
    drag = { x: e.clientX, y: e.clientY };
    if (dx || dy) post('previewCam', { dx, dy });
  });
  document.addEventListener('wheel', (e) => {
    if (!S.pv || scrollable(e.target)) return;
    post('previewCam', { zoom: e.deltaY > 0 ? 1 : -1 });
  }, { passive: true });
})();

// ver no curral: setas ← → do teclado passam para o cavalo anterior / próximo
document.addEventListener('keydown', (e) => {
  if (!S.pv || /^(INPUT|TEXTAREA|SELECT)$/.test((e.target || {}).tagName || '')) return;
  const b = e.key === 'ArrowLeft' ? $('pvPrev') : (e.key === 'ArrowRight' ? $('pvNext') : null);
  if (b) { e.preventDefault(); b.click(); }
});
