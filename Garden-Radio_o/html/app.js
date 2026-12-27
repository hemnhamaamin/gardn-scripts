// ============================================================================
//  Garden Rádio · NUI (telas, minijogo, HUDs e o som: música, chiado, sino, telefone)
// ============================================================================
const RES = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'Garden-Radio';
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const fmt = (v) => Number(v || 0).toFixed(2);
const post = (n, d) => fetch(`https://${RES}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) })
  .then((r) => r.json()).catch(() => ({}));
const S = { view: null, d: null, lang: 'pt', tab: null, ed: null, filter: 'all', q: '', cat: 'all', num: '', img: 'nui://rsg-inventory/html/images/' };
const L = (o) => (o && typeof o === 'object') ? (o[S.lang] || o.pt || o.en || '') : (o || '');
const mmss = (s) => { s = Math.max(0, Math.floor(s || 0)); return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`; };
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));

const IC = {
  dial: '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="3"/><circle cx="12" cy="6.5" r="1"/><circle cx="16.8" cy="9.3" r="1"/><circle cx="16.8" cy="14.7" r="1"/><circle cx="7.2" cy="9.3" r="1"/>',
  antenna: '<path d="M12 10v11M8 21h8M9 13l3-3 3 3M7.5 6.5a6.4 6.4 0 0 1 9 0M5 4a10 10 0 0 1 14 0"/><circle cx="12" cy="9" r="1.3"/>',
  speaker: '<path d="M4 10v4h4l5 4V6L8 10H4Z"/><path d="M16.5 9a4 4 0 0 1 0 6M19 6.5a8 8 0 0 1 0 11"/>',
  phone: '<path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2Z"/>',
  mic: '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21M8.5 21h7"/>',
  office: '<path d="M4 21V8l8-5 8 5v13M9 21v-6h6v6M3 21h18"/>',
  radio: '<rect x="3" y="8" width="18" height="12" rx="2"/><circle cx="8.5" cy="14" r="3"/><path d="M14 12h4M14 15h4M7 8l9-5"/>',
  wrench: '<path d="M14.5 6.5a4 4 0 0 0 5 5L21 13l-8 8-3.5-3.5 6-6M14.5 6.5 13 5a4 4 0 0 0-5.6 5.6L3 15l3 3 4.4-4.4"/>',
  map: '<path d="M9 4 3 6v14l6-2 6 2 6-2V4l-6 2-6-2Z"/><path d="M9 4v14M15 6v14"/>',
  x: '<path d="M6 6l12 12M18 6 6 18"/>', check: '<path d="M5 12l4 4 10-10"/>', plus: '<path d="M12 5v14M5 12h14"/>',
  trash: '<path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/>', aim: '<circle cx="12" cy="12" r="7"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/>',
  tp: '<path d="M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21Z"/><circle cx="12" cy="9.5" r="2.5"/>',
  save: '<path d="M5 3h11l3 3v15H5z"/><path d="M8 3v5h7M8 21v-7h8v7"/>', refresh: '<path d="M20 12a8 8 0 1 1-2.3-5.6M20 4v4h-4"/>',
  book: '<path d="M5 4h11a3 3 0 0 1 3 3v13H8a3 3 0 0 1-3-3V4Z"/><path d="M5 17a3 3 0 0 1 3-3h11M9 8h6"/>',
  signal: '<path d="M4 20v-3M9 20v-7M14 20V9M19 20V4"/>', coin: '<circle cx="12" cy="12" r="8"/><path d="M12 8v8M9.5 10c0-1 1-1.6 2.5-1.6s2.5.6 2.5 1.6-1 1.4-2.5 1.8-2.5.8-2.5 1.8 1 1.6 2.5 1.6 2.5-.6 2.5-1.6"/>',
  clock: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>', list: '<path d="M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01"/>',
  music: '<path d="M9 18V5l11-2v13"/><circle cx="6.5" cy="18" r="2.5"/><circle cx="17.5" cy="16" r="2.5"/>', power: '<path d="M12 3v8M6.4 6.6a8 8 0 1 0 11.2 0"/>',
  bag: '<path d="M5 8h14l-1 12H6L5 8Z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>', star: '<path d="m12 3 2.8 5.7 6.2.9-4.5 4.4 1 6.2L12 17.3 6.5 20.2l1-6.2L3 9.6l6.2-.9z"/>',
  bell: '<path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15L6 16ZM10 20a2 2 0 0 0 4 0"/>', user: '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.4 3.6-8 8-8s8 3.6 8 8"/>',
  back: '<path d="M10 7 5 12l5 5M5 12h14"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${IC[n] || IC.radio}</svg>`;
const TIC = { antena: 'antenna', poste: 'speaker', telefone: 'phone', estudio: 'mic', loja: 'bag', emprego: 'wrench' };

const T = {
  pt: {
    close: 'Fechar', save: 'Salvar', del: 'Apagar', delQ: 'Apagar? Clique de novo', go: 'Ir até', aimPlace: 'Posicionar com a mira', aimMove: 'Mover com a mira',
    adminT: 'Rádio · Cadastro', adminS: 'Antenas, postes, telefones, estúdios, loja e emprego', points: 'Pontos', radios: 'Rádios', station: 'Estação', log: 'Registro',
    all: 'Todos', newPt: 'Novo ponto', pick: 'Escolha um ponto ao lado ou crie um novo.', type: 'Tipo', label: 'Nome', mode: 'Como aparece', mProp: 'Objeto do script', mPonto: 'Só ponto (o objeto já está no mapa)',
    prop: 'Modelo do objeto (vazio = padrão)', blip: 'Mostrar no mapa', radiusA: 'Raio de cobertura (m)', radiusP: 'Raio do som (m)', health: 'Vida', setH: 'Ajustar vida (teste)',
    number: 'Número', cat: 'Categoria', addr: 'Endereço (aparece na lista)', listed: 'Aparece na lista telefônica', jobs: 'Jobs (job:grau, separados por vírgula)', jobsHintPh: 'vazio = qualquer um liga daqui',
    jobsHintSt: 'vazio = usa os jobs do config', kind: 'Tipo de estúdio', kRadio: 'Programa da rádio', kOficial: 'Comunicado oficial', toPosts: 'Sai nos postes', toRadios: 'Sai nas rádios de mesa',
    signal: 'Sinal aqui', noSig: 'SEM SINAL', offAir: 'FORA DO AR', weak: 'FRACA', ok: 'OK', saved: 'Salvo.', newHint: 'Preencha e clique em "Posicionar com a mira": aponte o lugar e clique esquerdo.',
    antHint: 'Antena no zero = sem telefone, rádio e transmissão dentro do raio dela. Coloque em telhados: o técnico precisa subir para consertar.',
    postHint: 'O poste espalha a voz do estúdio no raio dele. Também perde vida (emprego), mas nunca para de funcionar.',
    phoneHint: 'Telefone fixo. Ligue de um número para outro. Ninguém atende? Toca por um tempo e desiste.',
    studioHint: 'Quem fala aqui dentro sai AO VIVO nos postes e/ou rádios (com sinal). Comunicado oficial toca o sino e corta um programa no ar.',
    shopHint: 'Loja da Rádio: vende rádio de mesa, kit de reparo, lista telefônica e fichas de telefone.', jobHint: 'Emprego de técnico: bater o ponto, pegar kits e ver a rede (o que precisa de conserto).',
    m_npc: 'NPC (atendente)', m_prop: 'Objeto', m_ponto: 'Só ponto', npcM: 'Modelo do NPC (vazio = padrão)', jobT: 'Técnico da rádio', shopT: 'Loja da Rádio', have: 'você tem',
    phHook: 'Fone no gancho. Tire do gancho para ouvir a linha.', phCoin: 'Deposite %d ficha(s) na fenda.', phDial: 'Sinal de linha. Gire o disco até o batente.', phDialing: 'Discando... pare para completar a ligação.',
    phCalling: 'Completando a ligação...', dialThis: 'Disque', hangUp: 'Pôr no gancho', lift: 'Tirar do gancho', dropHere: 'Ficha aqui', noCoins: 'Sem fichas. Compre na Loja da Rádio.', liftFirst: 'Tire o fone do gancho primeiro.',
    rotHint: 'Ponha o dedo no furo do número e gire até o batente de metal. Soltou antes, o número não conta.',
    owner: 'Dono', on: 'Ligada', off: 'Desligada', vol: 'Volume', noRadios: 'Nenhuma rádio de mesa colocada ainda.',
    stCentral: 'Central do estúdio', stSetup: 'Transmissão', descIn: 'Descrição (opcional)', descPh: 'Ex.: Resumo do dia, recados e música até a meia-noite', destIn: 'Para onde vai', dAll: 'Todos', dPosts: 'Só postes', dRadios: 'Só rádios', dFreq: 'Só uma frequência', freqOnly: 'Frequência', freqBad: 'Escolha uma frequência entre 88.0 e 108.0.',
    destH_all: 'Sai nos postes da cidade e em todas as rádios ligadas com sinal.', destH_posts: 'Só os alto-falantes dos postes. Rádios em casa e de mão ficam mudas.', destH_radios: 'Só as rádios ligadas (casa e de mão). Os postes ficam mudos.', destH_freq: 'Só as rádios sintonizadas nessa frequência. Postes e as outras rádios ficam mudos.',
    hudIn: 'Aparece na tela de quem escuta', disguiseIn: 'Voz disfarçada', prevIn: 'Como o ouvinte vê', hudHidden: 'Sem aviso na tela: quem estiver perto só escuta.', stUpdate: 'Atualizar no ar', stUpdated: 'Transmissão atualizada.', dkPrep: 'Fora do ar: monte o fundo e a fila agora. Começa a tocar quando você entrar no ar.', dkFirst: 'Abrir a fila',
    dkTitle: 'Mesa de som', dkSub: 'Fundo musical e músicas por link', dkOff: 'Só quem tem autorização para transmitir neste estúdio mexe na mesa de som.', dkBed: 'Fundo musical', dkTrack: 'Tocando agora', dkNone: 'Nada tocando', dkVol: 'Volume', dkStopBed: 'Tirar o fundo', dkNext: 'Próxima', dkStop: 'Parar', dkAdd: 'Adicionar música', dkName: 'Nome', dkNamePh: 'Ex.: Valsa da noite', dkLink: 'Link do áudio', dkPlayNow: 'Tocar agora', dkToQueue: 'Pôr na fila', dkAsBed: 'Usar de fundo', dkSave: 'Salvar na biblioteca', dkHint: 'Link direto do arquivo (mp3, ogg, m4a, wav). YouTube e Spotify não tocam. Nada fica no servidor: cada ouvinte toca o link.', dkQueue: 'Fila', dkAuto: 'Tocar em sequência', dkLoop: 'Repetir a fila', dkEmptyQ: 'Fila vazia.', dkLib: 'Biblioteca do estúdio', dkEmptyLib: 'Nenhum link salvo ainda.', dsOpen: 'Abrir a discoteca', dsTitle: 'Discoteca do estúdio', dsSub: '%d discos prontos. Use "Ouvir antes" para escutar no seu fone (só você ouve) e depois solte no ar.', dsSearch: 'Procurar disco ou artista', dsAll: 'Todos', ds_epoca: '1908 a 1923', ds_instr: 'Instrumentais', ds_anos40: 'Anos 40 e 50', ds_fado: 'Fado', ds_fundo: 'Bom de fundo', ds_tocar: 'Tocar sozinha', dsHear: 'Ouvir antes', dsStopHear: 'Parar prévia', dsSaveLib: 'Guardar na biblioteca', dsNone: 'Nenhum disco encontrado.', dsClose: 'Fechar', dkErr: 'Esse link não tocou. Confira se é o link direto do arquivo de áudio.', 
    stName: 'Nome da estação', music: 'Programação gravada (toca nas rádios de mesa quando ninguém está no ar)', tracks: 'Arquivos (html/audio)', bump: 'Atualizei o arquivo da semana',
    bumpHint: 'Trocou o MP3 em html/audio? Clique aqui: todas as rádios baixam a versão nova e recomeçam do início.', version: 'versão', liveNow: 'No ar agora', nobody: 'Ninguém no ar.',
    listeners: 'ouvintes', items: 'Itens (pegar 1)', noLogs: 'Nada registrado ainda.',
    officeT: 'Escritório da rádio', net: 'Rede', job: 'Trabalho', shop: 'Loja', antennas: 'Antenas', posts: 'Postes', gps: 'GPS', radiusM: 'raio %d m',
    noAnt: 'Nenhuma antena cadastrada: a rede funciona em todo lugar.', jobNo: 'Este emprego é só para a equipe da rádio.', onShift: 'Em serviço', offShift: 'Fora de serviço',
    clockIn: 'Bater o ponto', clockOut: 'Encerrar turno', earned: 'Ganhou no turno', repairs: 'Consertos', kit: 'Pegar kit grátis', kits: 'kits',
    how: 'Como funciona', how1: 'Bata o ponto aqui. No mapa aparecem as antenas e postes que precisam de conserto.', how2: 'Vá até lá (antenas ficam nos telhados: leve uma escada).',
    how3: 'Segure ALT → Consertar. Aperte os parafusos e sintonize a onda.', how4: 'Recebe na hora, proporcional ao que consertou.', payA: 'Antena (do zero)', payP: 'Poste (do zero)',
    flyMany: 'Marcar vários voando', mapBuy: 'Comprar o mapa da rede + %d kits · %s', mapHave: 'Você já tem o mapa da rede', mapHint: 'Use o mapa na bolsa para ver no mapa todas as antenas e postes e quais precisam de conserto.',
    buy: 'Comprar', cash: 'Seu dinheiro',
    studioT: 'Estúdio', goLive: 'Entrar no ar', stopLive: 'Sair do ar', youLive: 'Você está no ar', titleIn: 'Título (aparece para quem escuta)', titlePh: 'Ex.: Notícias da manhã',
    freqIn: 'Frequência (opcional)', freqPh: 'vazio = aberta', freqHint: 'Com frequência, só as rádios sintonizadas nela escutam (os postes ficam mudos).', disguise: 'Voz', disguiseOff: 'Normal', disguiseOn: 'Disfarçada', cant: 'Você não tem autorização para entrar no ar neste estúdio.', noSigS: 'A antena da região está fora do ar. Sem sinal, sem transmissão.', goesTo: 'Vai sair em',
    official: 'Comunicado oficial', program: 'Programa', willCut: 'Comunicado oficial: o programa no ar agora será interrompido.', busy: 'Ocupado: espere sair do ar.',
    phoneT: 'Telefone', book: 'Lista telefônica', search: 'Buscar nome ou número...', call: 'Ligar', clear: 'Limpar', price: 'Ligação', free: 'grátis',
    noUse: 'Este telefone é de uso restrito.', thisPhone: 'Este telefone', noPhones: 'Nenhum telefone na lista.', dialHint: 'Clique num nome da lista ou digite o número.',
    calling: 'Chamando', talking: 'Em ligação', hangHint: 'ALT no telefone para desligar · se afastar desliga',
    live: 'AO VIVO', weakSig: 'sinal fraco', onAirYou: 'VOCÊ ESTÁ NO AR', offHint: 'ALT no microfone para sair',
    repT: 'Conserto', bolts: 'Aperte os parafusos', boltsH: 'Aperte a tecla mostrada antes do tempo acabar', tune: 'Sintonize a onda', tuneH: 'A / D frequência · W / S força · segure a onda em cima da marcada',
    strikes: 'erros', done: 'Consertado!', failed: 'Não deu certo', esc: 'ESC desiste',
  },
  en: {
    close: 'Close', save: 'Save', del: 'Delete', delQ: 'Delete? Click again', go: 'Go to', aimPlace: 'Place with aim', aimMove: 'Move with aim',
    adminT: 'Radio · Setup', adminS: 'Antennas, posts, telephones, studios, shop and job', points: 'Points', radios: 'Radios', station: 'Station', log: 'Log',
    all: 'All', newPt: 'New point', pick: 'Pick a point on the side or create a new one.', type: 'Type', label: 'Name', mode: 'How it shows', mProp: 'Script object', mPonto: 'Point only (object already on the map)',
    prop: 'Object model (empty = default)', blip: 'Show on map', radiusA: 'Coverage radius (m)', radiusP: 'Sound radius (m)', health: 'Health', setH: 'Set health (test)',
    number: 'Number', cat: 'Category', addr: 'Address (shown in the book)', listed: 'Listed in the phone book', jobs: 'Jobs (job:grade, comma separated)', jobsHintPh: 'empty = anyone can call from here',
    jobsHintSt: 'empty = uses the config jobs', kind: 'Studio type', kRadio: 'Radio program', kOficial: 'Official announcement', toPosts: 'Goes out on posts', toRadios: 'Goes out on table radios',
    signal: 'Signal here', noSig: 'NO SIGNAL', offAir: 'OFF THE AIR', weak: 'WEAK', ok: 'OK', saved: 'Saved.', newHint: 'Fill it in and click "Place with aim": point at the spot and left click.',
    antHint: 'Antenna at zero = no phone, radio or broadcast inside its radius. Put them on rooftops: the technician has to climb up to repair.',
    postHint: 'The post spreads the studio voice in its radius. It also loses health (job), but never stops working.',
    phoneHint: 'Fixed telephone. Call from one number to another. Nobody answers? It rings for a while and gives up.',
    studioHint: 'Whoever talks in here goes LIVE on the posts and/or radios (with signal). An official announcement rings the bell and cuts a program on the air.',
    shopHint: 'Radio Shop: sells table radios, repair kits, phone books and telephone tokens.', jobHint: 'Technician job: clock in, take kits and see the network (what needs repair).',
    m_npc: 'NPC (clerk)', m_prop: 'Object', m_ponto: 'Point only', npcM: 'NPC model (empty = default)', jobT: 'Radio technician', shopT: 'Radio Shop', have: 'you have',
    phHook: 'Receiver on the hook. Lift it to hear the line.', phCoin: 'Drop %d token(s) in the slot.', phDial: 'Dial tone. Turn the dial to the finger stop.', phDialing: 'Dialing... stop to place the call.',
    phCalling: 'Placing the call...', dialThis: 'Dial', hangUp: 'Hang up', lift: 'Lift the receiver', dropHere: 'Token here', noCoins: 'No tokens. Buy them at the Radio Shop.', liftFirst: 'Lift the receiver first.',
    rotHint: 'Put your finger in the number hole and turn it to the metal stop. Let go early and the number does not count.',
    owner: 'Owner', on: 'On', off: 'Off', vol: 'Volume', noRadios: 'No table radio placed yet.',
    stCentral: 'Studio desk', stSetup: 'Broadcast', descIn: 'Description (optional)', descPh: 'E.g.: Daily round-up, notices and music until midnight', destIn: 'Where it goes', dAll: 'Everyone', dPosts: 'Posts only', dRadios: 'Radios only', dFreq: 'One frequency', freqOnly: 'Frequency', freqBad: 'Pick a frequency between 88.0 and 108.0.',
    destH_all: 'Goes out on the city posts and every powered radio with signal.', destH_posts: 'Only the post speakers. Home and hand radios stay silent.', destH_radios: 'Only powered radios (home and hand). Posts stay silent.', destH_freq: 'Only radios tuned to this frequency. Posts and other radios stay silent.',
    hudIn: 'Shows on listeners\' screen', disguiseIn: 'Disguised voice', prevIn: 'What listeners see', hudHidden: 'No on-screen notice: people nearby only hear it.', stUpdate: 'Update on air', stUpdated: 'Broadcast updated.', dkPrep: 'Off the air: set up the background and queue now. It starts playing when you go on the air.', dkFirst: 'Open the queue',
    dkTitle: 'Sound desk', dkSub: 'Background music and songs by link', dkOff: 'Only people allowed to broadcast from this studio can use the sound desk.', dkBed: 'Background music', dkTrack: 'Now playing', dkNone: 'Nothing playing', dkVol: 'Volume', dkStopBed: 'Remove background', dkNext: 'Next', dkStop: 'Stop', dkAdd: 'Add a song', dkName: 'Name', dkNamePh: 'E.g.: Night waltz', dkLink: 'Audio link', dkPlayNow: 'Play now', dkToQueue: 'Add to queue', dkAsBed: 'Use as background', dkSave: 'Save to library', dkHint: 'Direct file link (mp3, ogg, m4a, wav). YouTube and Spotify do not play. Nothing is stored on the server: each listener plays the link.', dkQueue: 'Queue', dkAuto: 'Play in sequence', dkLoop: 'Repeat queue', dkEmptyQ: 'Queue is empty.', dkLib: 'Studio library', dkEmptyLib: 'No saved links yet.', dsOpen: 'Open the record library', dsTitle: 'Studio record library', dsSub: '%d records ready. Use "Preview" to listen in your headphones (only you hear it), then send it on air.', dsSearch: 'Search record or artist', dsAll: 'All', ds_epoca: '1908 to 1923', ds_instr: 'Instrumentals', ds_anos40: '1940s and 50s', ds_fado: 'Fado', ds_fundo: 'Good as background', ds_tocar: 'Play on its own', dsHear: 'Preview', dsStopHear: 'Stop preview', dsSaveLib: 'Save to library', dsNone: 'No records found.', dsClose: 'Close', dkErr: 'That link did not play. Check that it is the direct link to the audio file.', 
    stName: 'Station name', music: 'Recorded program (plays on table radios when nobody is on the air)', tracks: 'Files (html/audio)', bump: 'I updated this week\'s file',
    bumpHint: 'Replaced the MP3 in html/audio? Click here: every radio downloads the new version and restarts from the beginning.', version: 'version', liveNow: 'On the air now', nobody: 'Nobody on the air.',
    listeners: 'listeners', items: 'Items (take 1)', noLogs: 'Nothing logged yet.',
    officeT: 'Radio office', net: 'Network', job: 'Work', shop: 'Shop', antennas: 'Antennas', posts: 'Posts', gps: 'GPS', radiusM: 'radius %d m',
    noAnt: 'No antenna registered: the network works everywhere.', jobNo: 'This job is only for the radio staff.', onShift: 'On duty', offShift: 'Off duty',
    clockIn: 'Clock in', clockOut: 'End shift', earned: 'Earned this shift', repairs: 'Repairs', kit: 'Take free kit', kits: 'kits',
    how: 'How it works', how1: 'Clock in here. The antennas and posts that need repair show up on the map.', how2: 'Go there (antennas are on rooftops: bring a ladder).',
    how3: 'Hold ALT → Repair. Tighten the bolts and tune the wave.', how4: 'You get paid right away, by how much you repaired.', payA: 'Antenna (from zero)', payP: 'Post (from zero)',
    flyMany: 'Mark many while flying', mapBuy: 'Buy the network map + %d kits · %s', mapHave: 'You already have the network map', mapHint: 'Use the map in your satchel to see every antenna and post on the map and which ones need repair.',
    buy: 'Buy', cash: 'Your money',
    studioT: 'Studio', goLive: 'Go on the air', stopLive: 'Go off the air', youLive: 'You are on the air', titleIn: 'Title (listeners see it)', titlePh: 'E.g.: Morning news',
    freqIn: 'Frequency (optional)', freqPh: 'empty = open', freqHint: 'With a frequency, only radios tuned to it can hear (posts stay silent).', disguise: 'Voice', disguiseOff: 'Normal', disguiseOn: 'Disguised', cant: 'You are not allowed to go on the air in this studio.', noSigS: 'The area antenna is down. No signal, no broadcast.', goesTo: 'Goes out on',
    official: 'Official announcement', program: 'Program', willCut: 'Official announcement: the program on the air now will be cut.', busy: 'Busy: wait until they go off the air.',
    phoneT: 'Telephone', book: 'Phone book', search: 'Search name or number...', call: 'Call', clear: 'Clear', price: 'Call', free: 'free',
    noUse: 'This telephone is restricted.', thisPhone: 'This telephone', noPhones: 'No telephone in the book.', dialHint: 'Click a name in the book or type the number.',
    calling: 'Calling', talking: 'On the line', hangHint: 'ALT at the telephone to hang up · walking away hangs up',
    live: 'LIVE', weakSig: 'weak signal', onAirYou: 'YOU ARE ON THE AIR', offHint: 'ALT at the microphone to stop',
    repT: 'Repair', bolts: 'Tighten the bolts', boltsH: 'Press the key shown before time runs out', tune: 'Tune the wave', tuneH: 'A / D frequency · W / S strength · hold your wave over the marked one',
    strikes: 'misses', done: 'Repaired!', failed: 'It did not work', esc: 'ESC gives up',
  },
};
const t = (k, ...a) => { let s = (T[S.lang] || T.pt)[k] ?? k; a.forEach((v) => { s = s.replace(/%d|%s/, v); }); return s; };

// ---------------------------------------------------------------------------- base
function toast(msg, kind) {
  const el = document.createElement('div');
  el.className = 'toast ' + (kind || '');
  el.innerHTML = `<span class="tico">${ic(kind === 'error' ? 'x' : 'phone')}</span><span>${esc(msg)}</span>`;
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
function bindTabs(root, fn) { root.querySelectorAll('[data-t]').forEach((b) => b.onclick = () => { S.tab = b.dataset.t; S.ed = null; fn(); }); }
function stepper(id, v, max) { return `<span class="stepper" data-st="${id}" data-max="${max || 10}"><button data-d="-1">−</button><input value="${v || 1}" readonly><button data-d="1">+</button></span>`; }
function bindSteppers(root) {
  root.querySelectorAll('[data-st]').forEach((st) => st.querySelectorAll('button').forEach((b) => b.onclick = () => {
    const i = st.querySelector('input'); i.value = Math.max(1, Math.min(Number(st.dataset.max), Number(i.value) + Number(b.dataset.d)));
  }));
}
const stv = (root, id) => Number((root.querySelector(`[data-st="${id}"] input`) || {}).value || 1);
const tog = (k, on, lbl) => `<label class="toggle${on ? ' on' : ''}" data-tog="${k}"><span></span>${esc(lbl)}</label>`;
const hcol = (h) => h <= 0 ? 'var(--err)' : (h < 25 ? 'var(--warn)' : (h < 40 ? '#858a93' : 'var(--ok)'));
const hbar = (h) => `<div class="hbar"><i style="width:${clamp(h, 0, 100)}%;background:${hcol(h)}"></i></div>`;
const htag = (h, ant) => h <= 0 ? `<span class="tag red">${t(ant ? 'offAir' : 'noSig')}</span>` : (h < 25 ? `<span class="tag warn">${t('weak')}</span>` : `<span class="tag ok">${h}%</span>`);
function confirmBtn(b, fn) { if (!b) return; b.onclick = () => { if (b.dataset.armed) { fn(); return; } b.dataset.armed = '1'; b.innerHTML = `${ic('trash')} ${esc(t('delQ'))}`; b.classList.add('solid'); setTimeout(() => { if (b.isConnected) { delete b.dataset.armed; b.innerHTML = `${ic('trash')} ${esc(t('del'))}`; b.classList.remove('solid'); } }, 2500); }; }
const jobsStr = (o) => Object.entries(o || {}).map(([j, g]) => `${j}:${g}`).join(', ');
const jobsObj = (s) => { const o = {}; String(s || '').split(',').forEach((p) => { const [j, g] = p.split(':').map((x) => (x || '').trim()); if (j) o[j.toLowerCase()] = Number(g) || 0; }); return o; };
const when = (at) => { try { return new Date(at * 1000).toLocaleString(S.lang === 'en' ? 'en-US' : 'pt-BR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }); } catch (e) { return ''; } };

// ---------------------------------------------------------------------------- ADMIN
function adminView() {
  const A = S.d, root = $('panel');
  root.className = 'panel'; root.hidden = false;
  S.tab = S.tab || 'points';
  root.innerHTML = head(t('adminT'), t('adminS'), 'antenna', A.live ? `<span class="chip live">${ic('mic')} <b>${esc(t('live'))}</b></span>` : '') +
    tabs([['points', 'antenna', (A.points || []).length], ['radios', 'radio', (A.radios || []).length], ['station', 'music'], ['log', 'list']], S.tab) + `<div class="cols" id="ac"></div>`;
  bindHead(root); bindTabs(root, adminView);
  const ac = $('ac');
  if (S.tab === 'radios') { ac.style.gridTemplateColumns = '1fr'; radiosTab(ac); }
  else if (S.tab === 'station') { ac.style.gridTemplateColumns = '1fr'; stationTab(ac); }
  else if (S.tab === 'log') { ac.style.gridTemplateColumns = '1fr'; logTab(ac); }
  else { ac.style.gridTemplateColumns = ''; pointsTab(ac); }
}
async function adm(name, data) { const r = await post(name, data); if (r && r.points) { S.d = r; } return r; }

function pointsTab(ac) {
  const A = S.d;
  const types = Object.keys(A.types || {});
  const f = S.filter;
  const list = (A.points || []).filter((p) => f === 'all' || p.type === f);
  ac.innerHTML = `<div class="col">
      <div class="chips">${['all', ...types].map((k) => `<button class="chipb${f === k ? ' on' : ''}" data-f="${k}">${k === 'all' ? esc(t('all')) : `${ic(TIC[k])}${esc(A.types[k].label)}`}</button>`).join('')}</div>
      <button class="btn cy full" id="newPt">${ic('plus')} ${esc(t('newPt'))}</button>
      <div class="list">${list.map((p) => `<button class="li${S.ed && S.ed.id === p.id ? ' sel' : ''}" data-id="${p.id}"><span class="ico">${ic(TIC[p.type])}</span>
        <span class="nm"><b>${esc(p.label)}</b><small>#${p.id} · ${esc(A.types[p.type] ? A.types[p.type].label : p.type)}${p.number ? ' · ' + esc(p.number) : ''}${p.mode === 'ponto' ? ' · ' + esc(S.lang === 'en' ? 'point' : 'ponto') : ''}</small></span>
        <span class="tags">${p.health != null ? htag(p.health, p.type === 'antena') : ''}${p.signal <= 0 && p.type !== 'antena' ? `<span class="tag red">${t('noSig')}</span>` : ''}${p.kind === 'oficial' ? `<span class="tag gold">${esc(t('official'))}</span>` : ''}</span></button>`).join('') || `<div class="empty">—</div>`}</div>
    </div><div class="col" id="pf"></div>`;
  ac.querySelectorAll('[data-f]').forEach((b) => b.onclick = () => { S.filter = b.dataset.f; adminView(); });
  $('newPt').onclick = () => { const ty = f !== 'all' ? f : 'antena'; S.ed = { id: null, type: ty, label: '', mode: (A.types[ty] || {}).mode || 'prop', prop: '', npc: '', blip: false, data: { listed: true, posts: true, radios: true, kind: 'radio' } }; adminView(); };
  ac.querySelectorAll('.li[data-id]').forEach((b) => b.onclick = () => {
    const p = (S.d.points || []).find((x) => x.id === Number(b.dataset.id));
    if (p) { S.ed = JSON.parse(JSON.stringify(p)); S.ed.data = S.ed.data || {}; adminView(); }
  });
  pointForm($('pf'));
}

function pointForm(el) {
  const e = S.ed, A = S.d;
  if (!e) { el.innerHTML = `<div class="empty big">${ic('antenna')}<p>${esc(t('pick'))}</p></div>`; return; }
  const d = e.data = e.data || {};
  const types = Object.keys(A.types || {});
  const hint = { antena: 'antHint', poste: 'postHint', telefone: 'phoneHint', estudio: 'studioHint', loja: 'shopHint', emprego: 'jobHint' }[e.type];
  const defModel = ((A.models || {})[e.type] || []).join(' → ');
  let extra = '';
  if (e.type === 'antena' || e.type === 'poste') {
    extra = `<div class="grid2"><label class="f"><span>${esc(t(e.type === 'antena' ? 'radiusA' : 'radiusP'))}</span><input class="inp" type="number" id="fRad" value="${d.radius ?? (A.defaults || {})[e.type] ?? ''}"></label>
      ${e.id ? `<label class="f"><span>${esc(t('health'))} · ${e.health}%</span>${hbar(e.health)}</label>` : '<span></span>'}</div>
      ${e.id ? `<div class="row wrap"><span class="muted sm">${esc(t('setH'))}</span>${[100, 50, 20, 0].map((v) => `<button class="btn gh sm" data-h="${v}">${v}%</button>`).join('')}</div>` : ''}`;
  } else if (e.type === 'telefone') {
    extra = `<div class="grid2"><label class="f"><span>${esc(t('number'))}</span><input class="inp mono" id="fNum" maxlength="7" inputmode="numeric" value="${esc(d.number || '')}" placeholder="104"></label>
      <label class="f"><span>${esc(t('cat'))}</span><select class="inp" id="fCat">${(A.cats || []).map((c) => `<option value="${c.id}"${d.cat === c.id ? ' selected' : ''}>${esc(c.label)}</option>`).join('')}</select></label></div>
      <label class="f"><span>${esc(t('addr'))}</span><input class="inp" id="fAddr" maxlength="60" value="${esc(d.addr || '')}"></label>
      ${tog('listed', d.listed !== false, t('listed'))}
      <label class="f"><span>${esc(t('jobs'))}</span><input class="inp" id="fJobs" value="${esc(jobsStr(d.jobs))}" placeholder="${esc(t('jobsHintPh'))}"></label>`;
  } else if (e.type === 'estudio') {
    extra = `<label class="f"><span>${esc(t('kind'))}</span><div class="seg" id="fKind"><button data-k="radio" class="${d.kind !== 'oficial' ? 'on' : ''}">${ic('radio')} ${esc(t('kRadio'))}</button><button data-k="oficial" class="${d.kind === 'oficial' ? 'on' : ''}">${ic('bell')} ${esc(t('kOficial'))}</button></div></label>
      <div class="row wrap">${tog('posts', d.posts !== false, t('toPosts'))}${tog('radios', d.radios !== false, t('toRadios'))}</div>
      <label class="f"><span>${esc(t('jobs'))}</span><input class="inp" id="fJobs" value="${esc(jobsStr(d.jobs))}" placeholder="${esc(t('jobsHintSt'))}"></label>`;
  }
  el.innerHTML = `<div class="card">
      <h3>${ic(TIC[e.type])} ${esc(e.id ? '#' + e.id : t('newPt'))}${e.id && e.signal != null && e.type !== 'antena' ? `<span class="sigchip ${e.signal <= 0 ? 'bad' : ''}">${ic('signal')} ${esc(t('signal'))}: ${e.signal}%</span>` : ''}</h3>
      ${!e.id ? `<label class="f"><span>${esc(t('type'))}</span><div class="seg" id="fType">${types.map((k) => `<button data-k="${k}" class="${e.type === k ? 'on' : ''}">${ic(TIC[k])}</button>`).join('')}</div></label>` : ''}
      <p class="hint2">${esc(t(hint))}</p>
      <label class="f"><span>${esc(t('label'))}</span><input class="inp" id="fLabel" maxlength="90" value="${esc(e.label || '')}" placeholder="${esc((A.types[e.type] || {}).label || '')}"></label>
      <label class="f"><span>${esc(t('mode'))}</span><div class="seg" id="fMode">${['npc', 'prop', 'ponto'].map((m) => `<button data-k="${m}" class="${e.mode === m ? 'on' : ''}">${esc(t('m_' + m))}</button>`).join('')}</div></label>
      ${e.mode === 'prop' ? `<label class="f"><span>${esc(t('prop'))}</span><input class="inp mono" id="fProp" value="${esc(e.prop || '')}" placeholder="${esc(defModel)}"></label>` : ''}
      ${e.mode === 'npc' ? `<label class="f"><span>${esc(t('npcM'))}</span><input class="inp mono" id="fNpc" value="${esc(e.npc || '')}" placeholder="${esc((A.types[e.type] || {}).npc || 'u_m_m_valtownfolk_01')}"></label>` : ''}
      ${['antena', 'estudio', 'loja', 'emprego'].includes(e.type) ? tog('blip', !!e.blip, t('blip')) : ''}
    </div>
    ${extra ? `<div class="card">${extra}</div>` : ''}
    ${!e.id ? `<p class="hint2">${esc(t('newHint'))}</p>` : ''}
    <div class="actions">${e.id ? `<button class="btn cy" id="fSave">${ic('save')} ${esc(t('save'))}</button>` : ''}
      <button class="btn ${e.id ? 'gh' : 'cy'}" id="fAim">${ic('aim')} ${esc(t(e.id ? 'aimMove' : 'aimPlace'))}</button>
      ${!e.id && e.type === 'poste' ? `<button class="btn gh" id="fFly">${ic('speaker')} ${esc(t('flyMany'))}</button>` : ''}
      ${e.id ? `<button class="btn gh" id="fGo">${ic('tp')} ${esc(t('go'))}</button><button class="btn gh red" id="fDel">${ic('trash')} ${esc(t('del'))}</button>` : ''}</div>`;
  const read = () => {
    e.label = ($('fLabel') || {}).value || '';
    if ($('fProp')) e.prop = $('fProp').value.trim();
    if ($('fNpc')) e.npc = $('fNpc').value.trim();
    if ($('fRad')) d.radius = Number($('fRad').value) || undefined;
    if ($('fNum')) d.number = $('fNum').value.replace(/\D/g, '');
    if ($('fCat')) d.cat = $('fCat').value;
    if ($('fAddr')) d.addr = $('fAddr').value;
    if ($('fJobs')) d.jobs = jobsObj($('fJobs').value);
  };
  el.querySelectorAll('#fType [data-k]').forEach((b) => b.onclick = () => { read(); e.type = b.dataset.k; e.mode = (A.types[e.type] || {}).mode || 'prop'; pointForm(el); });
  el.querySelectorAll('#fMode [data-k]').forEach((b) => b.onclick = () => { read(); e.mode = b.dataset.k; pointForm(el); });
  el.querySelectorAll('#fKind [data-k]').forEach((b) => b.onclick = () => { read(); d.kind = b.dataset.k; pointForm(el); });
  el.querySelectorAll('[data-tog]').forEach((b) => b.onclick = () => {
    read(); const k = b.dataset.tog;
    if (k === 'blip') e.blip = !e.blip; else d[k] = d[k] === false;
    pointForm(el);
  });
  el.querySelectorAll('[data-h]').forEach((b) => b.onclick = async () => { await adm('adminHealth', { id: e.id, v: Number(b.dataset.h) }); const np = (S.d.points || []).find((x) => x.id === e.id); if (np) { S.ed = JSON.parse(JSON.stringify(np)); } adminView(); });
  if ($('fSave')) $('fSave').onclick = async () => { read(); await adm('adminSave', e); const np = (S.d.points || []).find((x) => x.id === e.id); if (np) S.ed = JSON.parse(JSON.stringify(np)); toast(t('saved'), 'success'); adminView(); };
  $('fAim').onclick = () => { read(); post('adminPlace', e); };
  if ($('fFly')) $('fFly').onclick = () => post('adminBatch');
  if ($('fGo')) $('fGo').onclick = () => post('adminTp', { x: e.x, y: e.y, z: e.z });
  confirmBtn($('fDel'), async () => { await adm('adminDelete', { id: e.id }); S.ed = null; adminView(); });
}

function radiosTab(ac) {
  const list = S.d.radios || [];
  ac.innerHTML = `<div class="col"><div class="list">${list.map((r) => `<div class="li"><span class="ico">${ic('radio')}</span>
      <span class="nm"><b>#${r.id} · ${esc(r.oname || r.owner)}</b><small>${esc(t('owner'))}: ${esc(r.owner)} · ${esc(t('vol'))} ${r.vol}%</small></span>
      <span class="tag ${r.on ? 'ok' : ''}">${esc(t(r.on ? 'on' : 'off'))}</span>
      <span class="acts"><button class="btn gh sm" data-go="${r.id}">${ic('tp')}</button><button class="btn gh red sm" data-del="${r.id}">${ic('trash')}</button></span></div>`).join('') || `<div class="empty">${esc(t('noRadios'))}</div>`}</div></div>`;
  ac.querySelectorAll('[data-go]').forEach((b) => b.onclick = () => { const r = list.find((x) => x.id === Number(b.dataset.go)); if (r) post('adminTp', { x: r.x, y: r.y, z: r.z + 0.5 }); });
  ac.querySelectorAll('[data-del]').forEach((b) => confirmBtn(b, async () => { await adm('adminRadioDelete', { id: Number(b.dataset.del) }); adminView(); }));
}

function stationTab(ac) {
  const st = S.d.station || {}, lv = S.d.live;
  ac.innerHTML = `<div class="col"><div class="grid2">
    <div class="card"><h3>${ic('radio')} ${esc(t('station'))}</h3>
      <label class="f"><span>${esc(t('stName'))}</span><div class="row"><input class="inp" id="sName" maxlength="48" value="${esc(st.name || '')}"><button class="btn cy sm" id="sNameB">${ic('save')}</button></div></label>
      ${tog('music', st.music, t('music'))}
      <h3>${ic('music')} ${esc(t('tracks'))} <span class="tag cy">${esc(t('version'))} ${st.ver || 1}</span></h3>
      <div class="list">${(st.tracks || []).map((tr) => `<div class="li sm"><span class="ico">${ic('music')}</span><span class="nm"><b>${esc(L(tr.label))}</b><small class="mono">html/audio/${esc(tr.file)}</small></span></div>`).join('')}</div>
      <button class="btn gh full" id="sBump">${ic('refresh')} ${esc(t('bump'))}</button><p class="hint2">${esc(t('bumpHint'))}</p>
    </div>
    <div class="col">
      <div class="card ${lv ? 'livecard' : ''}"><h3>${ic('mic')} ${esc(t('liveNow'))}</h3>
        ${lv ? `<div class="lvrow"><span class="dot"></span><div><b>${esc(lv.name)}</b><small>${esc(lv.kind === 'oficial' ? t('official') : t('program'))}${lv.title ? ' · ' + esc(lv.title) : ''} · ${esc(lv.studio)}</small></div><span class="tag cy">${lv.n || 0} ${esc(t('listeners'))}</span></div>` : `<p class="muted">${esc(t('nobody'))}</p>`}
      </div>
    </div></div></div>`;
  $('sNameB').onclick = async () => { await adm('adminStation', { name: $('sName').value }); toast(t('saved'), 'success'); adminView(); };
  ac.querySelectorAll('[data-tog="music"]').forEach((b) => b.onclick = async () => { await adm('adminStation', { music: !st.music }); adminView(); });
  $('sBump').onclick = async () => { await adm('adminStation', { bump: true }); toast(t('saved'), 'success'); adminView(); };
}

function logTab(ac) {
  const icon = { ar: 'mic', telefone: 'phone', conserto: 'wrench', antena: 'antenna', turno: 'clock', estacao: 'music', admin: 'star' };
  ac.innerHTML = `<div class="col"><div class="list">${(S.d.logs || []).map((l) => `<div class="li sm"><span class="ico">${ic(icon[l.kind] || 'list')}</span>
    <span class="nm"><b>${esc(l.text)}</b><small>${esc(l.who)} · ${esc(when(l.at))}</small></span><span class="tag">${esc(l.kind)}</span></div>`).join('') || `<div class="empty">${esc(t('noLogs'))}</div>`}</div></div>`;
}

// ---------------------------------------------------------------------------- EMPREGO e LOJA (cada ponto, uma função)
function jobView() {
  const d = S.d, root = $('panel');
  root.className = 'panel mid'; root.hidden = false;
  S.tab = S.tab || 'job';
  const need = (d.antennas || []).filter((a) => a.health < 40).length + (d.posts || []).filter((a) => a.health < 40).length;
  root.innerHTML = head(t('jobT'), d.station, 'wrench', `<span class="chip ${d.shift ? 'okc' : ''}">${ic('clock')} <b>${esc(t(d.shift ? 'onShift' : 'offShift'))}</b></span>`) +
    tabs([['job', 'wrench'], ['net', 'antenna', need]], S.tab) + `<div class="body" id="ob"></div>`;
  bindHead(root); bindTabs(root, jobView);
  const ob = $('ob');
  if (S.tab === 'net') netBody(ob); else jobBody(ob);
}
function netBody(ob) {
  const d = S.d;
  ob.innerHTML = `<h3>${ic('antenna')} ${esc(t('antennas'))}</h3>
    ${(d.antennas || []).length ? `<div class="ants">${d.antennas.map((a) => `<div class="ant ${a.health <= 0 ? 'down' : (a.health < 25 ? 'weak' : '')}">
      <div class="ant-ic">${ic('antenna')}</div><div class="ant-b"><b>${esc(a.label)}</b><small>${esc(t('radiusM', Math.round(a.radius)))}</small>${hbar(a.health)}</div>
      <div class="ant-h"><b style="color:${hcol(a.health)}">${a.health}%</b>${htag(a.health, true)}<button class="btn gh sm" data-gps="${a.x},${a.y}">${ic('map')} ${esc(t('gps'))}</button></div></div>`).join('')}</div>`
    : `<p class="hint2">${esc(t('noAnt'))}</p>`}
    <h3>${ic('speaker')} ${esc(t('posts'))}</h3>
    <div class="grid2">${(d.posts || []).map((p) => `<div class="li sm"><span class="ico">${ic('speaker')}</span><span class="nm"><b>${esc(p.label)}</b>${hbar(p.health)}</span><b class="pct" style="color:${hcol(p.health)}">${p.health}%</b><button class="btn gh sm" data-gps="${p.x},${p.y}">${ic('map')}</button></div>`).join('') || `<div class="empty">—</div>`}</div>`;
  ob.querySelectorAll('[data-gps]').forEach((b) => b.onclick = () => { const [x, y] = b.dataset.gps.split(',').map(Number); post('gps', { x, y }); });
}
function jobBody(ob) {
  const d = S.d, sh = d.shift;
  if (!d.jobOk) { ob.innerHTML = `<div class="empty big">${ic('wrench')}<p>${esc(t('jobNo'))}</p></div>`; return; }
  ob.innerHTML = `<div class="grid2">
    <div class="card shiftcard ${sh ? 'on' : ''}"><h3>${ic('clock')} ${esc(t(sh ? 'onShift' : 'offShift'))}</h3>
      ${sh ? `<div class="stats"><div class="stat"><b>${esc(d.money || '$')}${fmt(sh.earned)}</b><small>${esc(t('earned'))}</small></div><div class="stat"><b>${sh.repairs}</b><small>${esc(t('repairs'))}</small></div><div class="stat"><b>${sh.kits}/${d.freeKits}</b><small>${esc(t('kits'))}</small></div></div>
        <div class="actions"><button class="btn cy" id="jKit" ${sh.kits >= d.freeKits ? 'disabled' : ''}>${ic('bag')} ${esc(t('kit'))}</button><button class="btn gh red" id="jOff">${ic('power')} ${esc(t('clockOut'))}</button></div>`
      : `<button class="btn cy full big" id="jOn">${ic('power')} ${esc(t('clockIn'))}</button>`}
      <div class="pay"><span>${esc(t('payA'))}</span><b>${esc(d.money || '$')}${fmt(d.pay.antena)}</b><span>${esc(t('payP'))}</span><b>${esc(d.money || '$')}${fmt(d.pay.poste)}</b></div>
      ${d.map ? `<div class="actions"><button class="btn gh full" id="jMap" ${d.map.have ? 'disabled' : ''}>${ic('map')} ${esc(d.map.have ? t('mapHave') : t('mapBuy', d.map.kits, (d.money || '$') + fmt(d.map.price)))}</button></div><p class="hint2">${esc(t('mapHint'))}</p>` : ''}
    </div>
    <div class="card"><h3>${ic('book')} ${esc(t('how'))}</h3><ol class="steps">${['how1', 'how2', 'how3', 'how4'].map((k, i) => `<li><span>${i + 1}</span><p>${esc(t(k))}</p></li>`).join('')}</ol></div></div>`;
  const upd = (r) => { if (r && r.job) { S.d = r; jobView(); } };
  if ($('jOn')) $('jOn').onclick = async () => upd(await post('shift', { on: true }));
  if ($('jOff')) $('jOff').onclick = async () => upd(await post('shift', { on: false }));
  if ($('jKit')) $('jKit').onclick = async () => upd(await post('jobKit'));
  if ($('jMap')) $('jMap').onclick = async () => upd(await post('jobMap'));
}
function shopView() {
  const d = S.d, root = $('panel');
  root.className = 'panel mid'; root.hidden = false;
  root.innerHTML = head(t('shopT'), d.station, 'bag', `<span class="chip cash">${ic('coin')} <b>${esc(d.money || '$')}${fmt(d.cash)}</b></span>`) +
    `<div class="body"><div class="shopg">${(d.shop || []).map((s) => `<div class="shopi"><div class="si-img"><img src="${esc((d.img || S.img) + s.image)}" onerror="this.style.opacity=.2"></div>
    <b>${esc(s.label)}</b><small class="muted">${esc(t('have'))}: ${s.have || 0}</small><span class="pr">${esc(d.money || '$')}${fmt(s.price)}</span><div class="row">${stepper(s.item, 1, 20)}<button class="btn cy sm" data-buy="${s.item}">${ic('bag')} ${esc(t('buy'))}</button></div></div>`).join('')}</div></div>`;
  bindHead(root);
  bindSteppers(root);
  root.querySelectorAll('[data-buy]').forEach((b) => b.onclick = async () => { const r = await post('buy', { item: b.dataset.buy, n: stv(root, b.dataset.buy) }); if (r && r.shop) { S.d = r; shopView(); } });
}

// ---------------------------------------------------------------------------- ESTÚDIO · central (28/11)
//  Uma tela só: à esquerda o cadastro da transmissão (título, descrição, destino, tela, voz),
//  à direita a mesa de som. Dá para montar tudo ANTES de entrar no ar.
const DESTS = ['all', 'posts', 'radios', 'freq'];
function stForm(d) {
  const lv = d.mine && d.live;
  if (!S.sf || S.sf.studio !== d.id || S.sf.wasLive !== !!lv) {
    S.sf = lv ? { studio: d.id, wasLive: true, title: lv.title || '', desc: lv.desc || '', dest: lv.dest || 'all', freq: lv.freq || '', hud: lv.hud !== false, disguise: !!lv.disguise }
      : { studio: d.id, wasLive: false, title: (S.sf && S.sf.studio === d.id && S.sf.title) || '', desc: (S.sf && S.sf.studio === d.id && S.sf.desc) || '', dest: d.posts ? 'all' : 'radios', freq: '', hud: true, disguise: false };
  }
  return S.sf;
}
const destOk = (d, k) => k === 'posts' ? d.posts : (k === 'radios' || k === 'freq') ? d.radios : (d.posts || d.radios);
async function stRefresh() { const r = await post('studioData'); if (r && r.id) { S.d = r; if (S.view === 'studio') studioView(); } }
function studioView() {
  const d = S.d, root = $('panel');
  root.className = 'panel deckp studiop'; root.hidden = false;
  const lv = d.live, other = lv && !d.mine;
  const cut = other && d.kind === 'oficial' && lv.kind !== 'oficial';
  const blocked = !d.can || d.signal <= 0 || (other && !cut);
  const f = stForm(d);
  const dl = { all: t('dAll'), posts: t('dPosts'), radios: t('dRadios'), freq: t('dFreq') };
  const di = { all: 'signal', posts: 'speaker', radios: 'radio', freq: 'radio' };
  const left = `<div class="dkcol stcol">
    <div class="card dkbox ${d.mine ? 'live' : ''}">
      <div class="sthead"><div class="onair-sign sm ${d.mine ? 'lit' : ''}"><span>ON AIR</span></div>
        <div class="sig ${d.signal <= 0 ? 'bad' : ''}">${ic('signal')} ${esc(t('signal'))}: <b>${d.signal}%</b>${d.mine ? `<span class="tag cy">${ic('user')} <b id="stN">${S.airN || 0}</b></span>` : ''}</div></div>
      ${other ? `<div class="card livecard"><div class="lvrow"><span class="dot"></span><div><b>${esc(lv.name)}</b><small>${esc(lv.kind === 'oficial' ? t('official') : t('program'))}${lv.title ? ' · ' + esc(lv.title) : ''}</small></div></div><p class="hint2">${esc(cut ? t('willCut') : t('busy'))}</p></div>` : ''}
      <h3>${ic('mic')} ${esc(t('stSetup'))}</h3>
      <label class="f"><span>${esc(t('titleIn'))}</span><input class="inp" id="stTitle" maxlength="60" placeholder="${esc(t('titlePh'))}" value="${esc(f.title)}"></label>
      <label class="f"><span>${esc(t('descIn'))}</span><textarea class="inp" id="stDesc" maxlength="140" rows="2" placeholder="${esc(t('descPh'))}">${esc(f.desc)}</textarea></label>
      <div class="f"><span>${esc(t('destIn'))}</span><div class="seg">${DESTS.map((k) => `<button class="${f.dest === k ? 'on' : ''}" data-dest="${k}" ${destOk(d, k) ? '' : 'disabled'}>${ic(di[k])} ${esc(dl[k])}</button>`).join('')}</div></div>
      ${f.dest === 'freq' ? `<label class="f"><span>${esc(t('freqOnly'))}</span><input class="inp" id="stFreq" type="number" step="0.1" min="88" max="108" placeholder="88.0 – 108.0" value="${esc(String(f.freq || ''))}"></label>` : ''}
      <p class="hint2">${esc(t('destH_' + f.dest))}</p>
      <div class="row wrap">${tog('hud', f.hud, t('hudIn'))}${d.mine ? '' : tog('disguise', f.disguise, t('disguiseIn'))}</div>
      <div class="lvprev ${f.hud ? '' : 'off'}"><small class="muted">${esc(t('prevIn'))}</small>${f.hud ? `<div class="livehud mini ${d.kind === 'oficial' ? 'gold' : ''}"><span class="lv-dot"></span><b>${esc(d.kind === 'oficial' ? t('official').toUpperCase() : t('live'))}</b><span class="lv-st">${esc(d.station || '')}</span>${f.title ? `<span class="lv-t">${esc(f.title)}</span>` : ''}${f.desc ? `<span class="lv-d">${esc(f.desc)}</span>` : ''}</div>` : `<p class="hint2">${esc(t('hudHidden'))}</p>`}</div>
      ${!d.can ? `<p class="warnp">${esc(t('cant'))}</p>` : (d.signal <= 0 && !d.mine ? `<p class="warnp">${esc(t('noSigS'))}</p>` : '')}
      ${d.mine ? `<div class="row"><button class="btn cy full big" id="stUpd">${ic('save')} ${esc(t('stUpdate'))}</button><button class="btn red solid full big" id="stStop">${ic('power')} ${esc(t('stopLive'))}</button></div>`
        : `<button class="btn cy full big" id="stGo" ${blocked ? 'disabled' : ''}>${ic('mic')} ${esc(t('goLive'))}</button>`}
    </div></div>`;
  const dr = { mine: d.dmine, lib: d.lib || [], deck: d.deck || {} };
  root.innerHTML = head(t('stCentral'), d.label + (d.station ? ' · ' + d.station : ''), 'mic', `<span class="chip ${d.kind === 'oficial' ? 'gold' : ''}">${ic(d.kind === 'oficial' ? 'bell' : 'radio')} <b>${esc(d.kind === 'oficial' ? t('official') : t('program'))}</b></span>${d.mine ? `<span class="chip gold">${ic('mic')} <b>ON AIR</b></span>` : ''}`) +
    `<div class="body deck three">${left}${deckCols(dr, d.mine)}</div>` + (S.ds && S.ds.open && dr.mine ? discoHtml(d.mine) : '');
  bindHead(root);
  const keep = () => { f.title = $('stTitle').value; f.desc = $('stDesc').value; if ($('stFreq')) f.freq = $('stFreq').value; };
  ['stTitle', 'stDesc', 'stFreq'].forEach((id) => { const el = $(id); if (el) el.oninput = () => { keep(); const pv = root.querySelector('.lvprev .livehud'); if (pv) { const tt = pv.querySelector('.lv-t'), dd = pv.querySelector('.lv-d'); if (id === 'stTitle' || id === 'stDesc') { studioPrev(pv, f); } } }; });
  root.querySelectorAll('[data-dest]').forEach((x) => x.onclick = () => { keep(); f.dest = x.dataset.dest; studioView(); if (f.dest === 'freq' && $('stFreq')) $('stFreq').focus(); });
  root.querySelectorAll('.stcol [data-tog]').forEach((x) => x.onclick = () => { keep(); f[x.dataset.tog] = !f[x.dataset.tog]; studioView(); });
  const opts = () => { keep(); return { title: f.title.trim(), desc: f.desc.trim(), dest: f.dest, freq: f.dest === 'freq' ? (Number(f.freq) || 0) : 0, hud: !!f.hud, disguise: !!f.disguise }; };
  if ($('stGo')) $('stGo').onclick = async () => {
    const o = opts();
    if (o.dest === 'freq' && !(o.freq >= 88 && o.freq <= 108)) { toast(t('freqBad'), 'error'); return; }
    $('stGo').disabled = true; const r = await post('airStart', o);
    if (r && r.d) { S.d = r.d; S.sf = null; studioView(); } else if ($('stGo')) $('stGo').disabled = false;
  };
  if ($('stUpd')) $('stUpd').onclick = async () => {
    const o = opts();
    if (o.dest === 'freq' && !(o.freq >= 88 && o.freq <= 108)) { toast(t('freqBad'), 'error'); return; }
    const r = await post('airEdit', o); if (r && r.d) { S.d = r.d; S.sf = null; studioView(); toast(t('stUpdated'), 'success'); }
  };
  if ($('stStop')) $('stStop').onclick = async () => { const r = await post('airStop'); if (r && r.d) { S.d = r.d; S.sf = null; studioView(); } };
  bindDeck(root, dr);
  if (dr.mine) bindDisco(root); else if (S.ds) S.ds.open = false;
}
function studioPrev(pv, f) {
  let tt = pv.querySelector('.lv-t'), dd = pv.querySelector('.lv-d');
  if (!tt) { tt = document.createElement('span'); tt.className = 'lv-t'; pv.appendChild(tt); }
  if (!dd) { dd = document.createElement('span'); dd.className = 'lv-d'; pv.appendChild(dd); }
  tt.textContent = f.title; tt.hidden = !f.title; dd.textContent = f.desc; dd.hidden = !f.desc;
}

// ---------------------------------------------------------------------------- TELEFONE (disco antigo) e LISTA
//  minijogo: tirar o fone do gancho → depositar a ficha → girar o disco até o batente
//  em cada número (soltou antes = o número não conta) → parado alguns segundos, completa a ligação.
const ROT = { stop: 140, holeR: 148, hole: 27, cx: 200, cy: 200 };
const kOf = (n) => (n === 0 ? 10 : n);
const holeAng = (n) => ROT.stop - (kOf(n) + 1) * 30;
const maxRot = (n) => kOf(n) * 30 + 6;
const polar = (a, r) => [ROT.cx + r * Math.sin(a * Math.PI / 180), ROT.cy - r * Math.cos(a * Math.PI / 180)];
const angDiff = (a, b) => { let d = a - b; while (d > 180) d -= 360; while (d < -180) d += 360; return d; };
const DIGITS = [1, 2, 3, 4, 5, 6, 7, 8, 9, 0];
function circlePath(cx, cy, r) { return `M${cx - r},${cy}a${r},${r} 0 1,0 ${r * 2},0a${r},${r} 0 1,0 ${-r * 2},0`; }
function rotarySVG() {
  const holes = DIGITS.map((n) => polar(holeAng(n), ROT.holeR));
  const wheel = circlePath(200, 200, 190) + holes.map(([x, y]) => circlePath(x, y, ROT.hole)).join('') + circlePath(200, 200, 116);
  const scratches = Array.from({ length: 70 }, () => { const a = Math.random() * 360, r = 120 + Math.random() * 68, l = 6 + Math.random() * 30, [x, y] = polar(a, r), b = a + 90 + (Math.random() - .5) * 60;
    const [x2, y2] = [x + l * Math.sin(b * Math.PI / 180), y - l * Math.cos(b * Math.PI / 180)]; return `<line x1="${x.toFixed(1)}" y1="${y.toFixed(1)}" x2="${x2.toFixed(1)}" y2="${y2.toFixed(1)}"/>`; }).join('');
  const [sx1, sy1] = polar(ROT.stop + 4, 196), [sx2, sy2] = polar(ROT.stop - 2, 168);
  return `<svg viewBox="0 0 400 400" id="rot">
    <defs>
      <radialGradient id="gm" cx="42%" cy="35%" r="75%"><stop offset="0" stop-color="#c6c4c0"/><stop offset=".45" stop-color="#848992"/><stop offset=".8" stop-color="#6b7079"/><stop offset="1" stop-color="#313438"/></radialGradient>
      <radialGradient id="gb" cx="50%" cy="50%" r="50%"><stop offset=".6" stop-color="#131416"/><stop offset="1" stop-color="#25272a"/></radialGradient>
      <radialGradient id="gc" cx="40%" cy="35%" r="70%"><stop offset="0" stop-color="#757a83"/><stop offset=".7" stop-color="#222427"/><stop offset="1" stop-color="#0d0e10"/></radialGradient>
      <radialGradient id="gh" cx="50%" cy="50%" r="50%"><stop offset=".72" stop-color="rgba(0, 0, 2, 0)"/><stop offset="1" stop-color="rgba(0, 0, 2, .65)"/></radialGradient>
      <filter id="fn"><feTurbulence type="fractalNoise" baseFrequency="1.4" numOctaves="2" seed="7"/><feColorMatrix values="0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  0 0 0 .22 0"/><feComposite in2="SourceGraphic" operator="in"/></filter>
    </defs>
    <circle cx="200" cy="200" r="198" fill="url(#gb)"/><circle cx="200" cy="200" r="${ROT.holeR}" fill="none" stroke="#0d0e10" stroke-width="58"/>
    <g id="wheel" style="transform-origin:200px 200px">
      <path d="${wheel}" fill="url(#gm)" fill-rule="evenodd"/>
      <path d="${wheel}" fill="#fff" fill-rule="evenodd" filter="url(#fn)" opacity=".7"/>
      <g stroke="rgba(255, 255, 255, .22)" stroke-width=".7">${scratches}</g>
      ${holes.map(([x, y]) => `<circle cx="${x}" cy="${y}" r="${ROT.hole}" fill="url(#gh)"/><circle cx="${x}" cy="${y}" r="${ROT.hole + 1}" fill="none" stroke="rgba(0, 0, 2, .55)" stroke-width="3"/><circle cx="${x}" cy="${y}" r="${ROT.hole + 3}" fill="none" stroke="rgba(255, 255, 255, .18)" stroke-width="1.5"/>`).join('')}
      <circle cx="200" cy="200" r="189" fill="none" stroke="rgba(255, 255, 255, .25)" stroke-width="2"/>
    </g>
    <circle cx="200" cy="200" r="114" fill="#111214" stroke="#666a72" stroke-width="3"/>
    ${DIGITS.map((n) => { const [x, y] = polar(holeAng(n), 92); return `<text x="${x}" y="${y}" class="rd">${n}</text>`; }).join('')}
    <circle cx="200" cy="200" r="64" fill="#191a1c" stroke="#323539" stroke-width="2"/>
    <circle cx="200" cy="200" r="40" fill="url(#gc)"/>
    <circle cx="200" cy="200" r="9" fill="#656971" stroke="#b0aeaa" stroke-width="2"/>
    <circle cx="190" cy="183" r="2.6" fill="#07080a"/><circle cx="212" cy="214" r="2.6" fill="#07080a"/>
    <path d="M${sx1},${sy1} L${sx2},${sy2}" stroke="#d4d2ce" stroke-width="9" stroke-linecap="round"/><path d="M${sx1},${sy1} L${sx2},${sy2}" stroke="#6c717a" stroke-width="3" stroke-linecap="round"/>
  </svg>`;
}
function phStatus() {
  const P = S.ph, d = S.d;
  if (P.calling) return t('phCalling');
  if (!P.lifted) return t('phHook');
  if (d.coinItem && P.coins < d.coinsNeed) return t('phCoin', d.coinsNeed);
  if (!P.digits) return t('phDial');
  return t('phDialing');
}
// ---------------------------------------------------------------------------- TELEFONE (painel do canto, v2)
// visor de papel com dígitos que "viram", fone que levanta, disco maior, ficha que cai,
// ondas quando chama e lista telefônica em gaveta (fecha para não poluir)
const PH_TXT = {
  pt: { line: 'Linha', idle: 'Fone no gancho', ready: 'Pronto para discar', to: 'Para', book: 'Lista', closeBook: 'Fechar lista', pick: 'Escolha um nome na lista ou gire o disco', contacts: 'contatos' },
  en: { line: 'Line', idle: 'On the hook', ready: 'Ready to dial', to: 'To', book: 'Book', closeBook: 'Close book', pick: 'Pick a name from the book or turn the dial', contacts: 'contacts' },
};
const pt2 = (k) => (PH_TXT[S.lang] || PH_TXT.pt)[k] || k;
const HANDSET = '<svg viewBox="0 0 64 24" class="hs"><path d="M6 6c0-2.5 2-4 4.5-4h43c2.5 0 4.5 1.5 4.5 4v1c0 2.2-1.8 3.5-4 3.5H48c-2 0-3 1-3 3v1c0 2.4-2 4.5-4.5 4.5h-17C21 19 19 17 19 14.5v-1c0-2-1-3-3-3h-6c-2.2 0-4-1.3-4-3.5V6Z"/><circle cx="12.5" cy="15.5" r="5.5"/><circle cx="51.5" cy="15.5" r="5.5"/></svg>';
function phDigits(str) {
  const d = String(str || '');
  const cells = Array.from({ length: 7 }, (_, i) => `<span class="dg${i < d.length ? ' on' : ''}${i === d.length - 1 ? ' new' : ''}">${i < d.length ? esc(d[i]) : '·'}</span>`).join('');
  return cells;
}
function phContacts(d) {
  const q = S.q.toLowerCase();
  const list = (d.list || []).filter((p) => (S.cat === 'all' || p.cat === S.cat) && (!q || (p.label + ' ' + p.number + ' ' + (p.addr || '')).toLowerCase().includes(q)));
  const ini = (n) => String(n || '?').trim().split(/\s+/).slice(0, 2).map((w) => w[0]).join('').toUpperCase();
  return `<div class="search">${ic('book')}<input class="inp" id="bq" placeholder="${esc(t('search'))}" value="${esc(S.q)}" spellcheck="false"></div>
    <div class="chips">${[{ id: 'all', label: t('all') }, ...(d.cats || [])].map((c) => `<button class="chipb${S.cat === c.id ? ' on' : ''}" data-cat="${c.id}">${esc(c.label)}</button>`).join('')}</div>
    <div class="pp-list">${list.map((p, i) => `<button class="bk ct${S.ph && S.ph.target === p.number ? ' on' : ''}" data-n="${esc(p.number)}" style="--i:${Math.min(i, 12)}">
        <span class="av">${esc(ini(p.label))}</span><span class="bk-l"><b>${esc(p.label)}</b>${p.addr ? `<small>${esc(p.addr)}</small>` : ''}</span><span class="bk-n">${esc(p.number)}</span></button>`).join('')
      || `<div class="empty">${esc(t('noPhones'))}</div>`}</div>`;
}
function phoneView() {
  const d = S.d, root = $('phone');
  const first = !S.ph;
  S.ph = S.ph || { lifted: false, coins: 0, digits: '', target: '', calling: false };
  if (S.phBook === undefined) S.phBook = false;
  const P = S.ph;
  root.className = 'phonep v2' + (first ? ' enter' : '') + (P.lifted ? ' is-lifted' : '') + (P.calling ? ' is-calling' : '') + (S.phBook ? ' book-open' : '');
  root.hidden = false;
  const left = Math.max(0, (d.coins || 0) - P.coins);
  const need = d.coinItem ? d.coinsNeed : 0;
  const bad = !d.can || d.signal <= 0;
  const status = !d.can ? t('noUse') : (d.signal <= 0 ? t('noSigS') : phStatus());
  const bars = [25, 50, 75, 100].map((v, i) => `<i class="${d.signal >= v - 12 ? 'on' : ''}" style="--h:${(i + 1) * 25}%"></i>`).join('');
  const tgt = (d.list || []).find((p) => p.number === P.target);
  root.innerHTML = `<div class="pp-head" data-drag>
      <span class="sticker">${ic('phone')}</span>
      <div class="tt"><h1>${esc(d.label || t('phoneT'))}</h1><p>${esc(t('thisPhone'))} · <b>${esc(d.number || '—')}</b></p></div>
      <span class="bars ${d.signal <= 0 ? 'bad' : ''}" title="${d.signal}%">${bars}<small>${d.signal}%</small></span>
      <button class="hb no-drag" data-a="lang">${S.lang.toUpperCase()}</button><button class="hb x no-drag" data-a="close">${ic('x')}</button>
    </div>
    <div class="pp-ticket ${bad ? 'bad' : ''}">
      <div class="tk-top"><span class="led ${P.lifted ? (P.calling ? 'call' : 'on') : ''}"></span><small id="phSt">${esc(status)}</small><em>${esc(pt2('line'))}</em></div>
      <div class="tk-num" id="phNum">${phDigits(P.digits)}</div>
    </div>
    <div class="pp-stage">
      <div class="cradle">
        <button class="hook ${P.lifted ? 'up' : ''}" id="phHook" title="${esc(P.lifted ? t('hangUp') : t('lift'))}">
          ${HANDSET}<span class="cord"></span>
          <b>${esc(P.lifted ? t('hangUp') : t('lift'))}</b>
        </button>
        ${d.coinItem ? `<div class="coinbox2">
            <button class="slot2 no-drag" id="slot" title="${esc(t('dropHere'))}"><i></i><span class="drop"></span></button>
            <div class="cnt">${Array.from({ length: need }, (_, i) => `<span class="${i < P.coins ? 'on' : ''}"></span>`).join('')}</div>
            <small>${esc(d.coinLabel || t('dropHere'))} · <b>${left}x</b></small></div>`
          : `<div class="coinbox2 price"><small>${esc(t('price'))}</small><b>${Number(d.price || 0) > 0 ? esc(d.money || '$') + fmt(d.price) : esc(t('free'))}</b></div>`}
      </div>
      <div class="dialwrap">
        <span class="wave w1"></span><span class="wave w2"></span><span class="wave w3"></span>
        <div class="dialbox ${P.lifted ? 'lifted' : ''}" id="dialbox">${rotarySVG()}</div>
      </div>
    </div>
    <div class="pp-call">
      ${tgt ? `<div class="to"><span class="av sm">${esc(String(tgt.label || '?').trim()[0] || '?').toUpperCase()}</span><span><small>${esc(pt2('to'))}</small><b>${esc(tgt.label)}</b></span><em>${esc(tgt.number)}</em></div>`
        : `<div class="to empty"><small>${esc(pt2('pick'))}</small></div>`}
      <button class="pbtn go" id="phAuto"${P.target && canDial() ? '' : ' disabled'}>${ic('dial')}<span>${esc(t('dialThis'))}</span></button>
    </div>
    <button class="drawer-t no-drag" id="phBookT">${ic('book')}<span>${esc(S.phBook ? pt2('closeBook') : t('book'))}</span><small>${(d.list || []).length} ${esc(pt2('contacts'))}</small><i class="chev"></i></button>
    <div class="pp-drawer"><div class="pp-book">${phContacts(d)}</div></div>`;
  if (first) setTimeout(() => root.classList.remove('enter'), 600);
  root.querySelectorAll('[data-a="close"]').forEach((b) => b.onclick = close);
  root.querySelectorAll('[data-a="lang"]').forEach((b) => b.onclick = () => { S.lang = S.lang === 'pt' ? 'en' : 'pt'; post('lang', { lang: S.lang }); render(); });
  $('phBookT').onclick = () => { S.phBook = !S.phBook; phoneView(); };
  if (S.phBook) bindBook(root, phoneView);
  root.querySelectorAll('.bk[data-n]').forEach((b) => b.onclick = () => { S.ph.target = b.dataset.n; S.phBook = false; phoneView(); });
  $('phHook').onclick = () => { if (S.ph.lifted) hangUp(); else lift(); };
  $('phAuto').onclick = () => autoDial(S.ph.target);
  const slot = $('slot');
  if (slot) slot.onclick = () => { slot.classList.remove('fall'); void slot.offsetWidth; slot.classList.add('fall'); setTimeout(dropCoin, 260); };
  bindRotary();
}
// discagem automática do número escolhido na lista: o disco gira sozinho, número por número
function spinDigit(n) {
  return new Promise((res) => {
    const max = maxRot(n); let t0 = null; let pulses = 0; const total = kOf(n);
    S.ph.returning = true; sfx('stop');
    const fwd = (now) => {
      if (!S.ph) return res(false);
      if (t0 === null) t0 = now;
      const w = $('wheel'); const r = Math.min(max, (now - t0) / 1000 * 900);
      if (w) w.style.transform = `rotate(${r}deg)`;
      if (r < max) { requestAnimationFrame(fwd); return; }
      const t1 = performance.now();
      const back = (nw) => {
        if (!S.ph) return res(false);
        const rr = Math.max(0, max - (nw - t1) / 1000 * 420);
        const w2 = $('wheel'); if (w2) w2.style.transform = `rotate(${rr}deg)`;
        const want = Math.min(total, Math.floor((max - rr) / 30));
        while (pulses < want) { pulses++; sfx('pulse'); }
        if (rr > 0) { requestAnimationFrame(back); return; }
        while (pulses < total) { pulses++; sfx('pulse'); }
        S.ph.returning = false; digitIn(n); res(true);
      };
      requestAnimationFrame(back);
    };
    requestAnimationFrame(fwd);
  });
}
async function autoDial(num) {
  const P = S.ph;
  if (!P || P.auto || P.returning || !canDial()) { sfx('bad'); return; }
  const digits = String(num || '').replace(/\D/g, '').slice(0, 7);
  if (!digits) return;
  P.auto = true; P.digits = '';
  for (const ch of digits) {
    if (!S.ph || S.view !== 'phone' || !canDial()) break;
    const ok = await spinDigit(Number(ch));
    if (!ok) break;
  }
  if (S.ph) S.ph.auto = false;
}
function lift() {
  const d = S.d;
  if (!d.can || d.signal <= 0) { sfx('bad'); return; }
  S.ph.lifted = true; sfx('hook'); dialTone(true); phoneView();
}
function hangUp() {
  smpStop('tel_disco');
  S.ph.lifted = false; S.ph.digits = ''; S.ph.calling = false;
  if (S.ph.coins) { sfx('coinback'); S.ph.coins = 0; }
  clearTimeout(S.ph.timer); dialTone(false); sfx('hook'); phoneView();
}
function dropCoin() {
  const d = S.d, P = S.ph;
  if (!P.lifted) { toast(t('liftFirst'), 'error'); return; }
  if (P.coins >= d.coinsNeed) return;
  if ((d.coins || 0) - P.coins <= 0) { toast(t('noCoins'), 'error'); return; }
  P.coins++; sfx('coin'); phoneView();
}
function canDial() { const P = S.ph, d = S.d; return P.lifted && !P.calling && (!d.coinItem || P.coins >= d.coinsNeed); }
function bindRotary() {
  const svg = $('rot'), wheel = $('wheel'), box = $('dialbox');
  if (!svg) return;
  const A = { drag: null, back: false };
  const local = (e) => {
    const r = svg.getBoundingClientRect(), sz = Math.min(r.width, r.height);
    return [(e.clientX - r.left - (r.width - sz) / 2) / sz * 400, (e.clientY - r.top - (r.height - sz) / 2) / sz * 400];
  };
  const angAt = (x, y) => (Math.atan2(x - 200, -(y - 200)) * 180 / Math.PI + 360) % 360;
  svg.onpointerdown = (e) => {
    if (A.back || S.ph.returning) return;
    const [x, y] = local(e); const dist = Math.hypot(x - 200, y - 200);
    if (dist < 116 || dist > 182) return;
    const a = angAt(x, y);
    const n = DIGITS.find((k) => Math.abs(angDiff(a, (holeAng(k) + 360) % 360)) < 15);
    if (n === undefined) return;
    if (!canDial()) { box.classList.add('nope'); setTimeout(() => box.classList.remove('nope'), 350); sfx('bad'); $('phSt').textContent = phStatus(); return; }
    A.drag = { n, last: a, rot: 0, max: maxRot(n) };
    svg.setPointerCapture(e.pointerId);
    clearTimeout(S.ph.timer);
  };
  svg.onpointermove = (e) => {
    if (!A.drag) return;
    const [x, y] = local(e); const a = angAt(x, y);
    A.drag.rot = clamp(A.drag.rot + angDiff(a, A.drag.last), 0, A.drag.max);
    A.drag.last = a;
    wheel.style.transform = `rotate(${A.drag.rot}deg)`;
    if (A.drag.rot >= A.drag.max - 0.5 && !A.drag.hit) { A.drag.hit = true; sfx('stop'); box.classList.add('hit'); }
    else if (A.drag.rot < A.drag.max - 7 && A.drag.hit) { A.drag.hit = false; box.classList.remove('hit'); }
  };
  const release = () => {
    if (!A.drag) return;
    const D = A.drag; A.drag = null; box.classList.remove('hit');
    const ok = D.rot >= D.max - 7;
    S.ph.returning = true;
    // volta sozinho (mola), fazendo "tec-tec" uma vez por número
    const speed = 300; const t0 = performance.now(); const from = D.rot;
    let pulses = 0; const total = ok ? kOf(D.n) : 0;
    const step = (now) => {
      const r = Math.max(0, from - (now - t0) / 1000 * speed);
      wheel.style.transform = `rotate(${r}deg)`;
      const want = ok ? Math.min(total, Math.floor((from - r) / 30)) : 0;
      while (pulses < want) { pulses++; sfx('pulse'); }
      if (r > 0) { requestAnimationFrame(step); return; }
      while (pulses < total) { pulses++; sfx('pulse'); }
      if (S.ph) S.ph.returning = false;
      if (ok) digitIn(D.n);
    };
    requestAnimationFrame(step);
  };
  svg.onpointerup = release; svg.onpointercancel = release;
}
function digitIn(n) {
  const P = S.ph;
  if (!P || S.view !== 'phone') return;
  dialTone(false);
  P.digits = (P.digits + n).slice(0, 7);
  const el = $('phNum'); if (el) el.innerHTML = phDigits(P.digits);
  $('phSt').textContent = phStatus();
  clearTimeout(P.timer);
  P.timer = setTimeout(placeCall, (S.d.pause || 2.5) * 1000);
}
async function placeCall() {
  const P = S.ph;
  if (!P || S.view !== 'phone' || !P.digits || !canDial()) return;
  P.calling = true; $('phSt').textContent = phStatus(); { const r0 = $('phone'); if (r0) r0.classList.add('is-calling'); const l = r0 && r0.querySelector('.led'); if (l) l.className = 'led call'; }
  const r = await post('dial', { number: P.digits, coins: P.coins });
  if (r && r.ok) { S.ph = null; return; }
  P.calling = false; P.digits = ''; sfx('busy');
  if ($('phNum')) $('phNum').innerHTML = phDigits(''); { const r0 = $('phone'); if (r0) r0.classList.remove('is-calling'); }
  if ($('phSt')) $('phSt').textContent = phStatus();
}
function bookList(d, clickable) {
  const q = S.q.toLowerCase();
  const list = (d.list || []).filter((p) => (S.cat === 'all' || p.cat === S.cat) && (!q || (p.label + ' ' + p.number + ' ' + (p.addr || '')).toLowerCase().includes(q)));
  return `<div class="search">${ic('book')}<input class="inp" id="bq" placeholder="${esc(t('search'))}" value="${esc(S.q)}" spellcheck="false"></div>
    <div class="chips">${[{ id: 'all', label: t('all') }, ...(d.cats || [])].map((c) => `<button class="chipb${S.cat === c.id ? ' on' : ''}" data-cat="${c.id}">${esc(c.label)}</button>`).join('')}</div>
    <div class="list book">${list.map((p) => `<${clickable ? 'button' : 'div'} class="bk${S.ph && S.ph.target === p.number ? ' on' : ''}" data-n="${esc(p.number)}"><span class="bk-l"><b>${esc(p.label)}</b>${p.addr ? `<small>${esc(p.addr)}</small>` : ''}</span><span class="bk-n">${esc(p.number)}</span></${clickable ? 'button' : 'div'}>`).join('') || `<div class="empty">${esc(t('noPhones'))}</div>`}</div>`;
}
function bindBook(root, rerender) {
  const q = $('bq');
  q.oninput = () => { S.q = q.value; const pos = q.selectionStart; rerender(); const nq = $('bq'); nq.focus(); nq.setSelectionRange(pos, pos); };
  root.querySelectorAll('[data-cat]').forEach((b) => b.onclick = () => { S.cat = b.dataset.cat; rerender(); });
}
function bookView() {
  const d = S.d, root = $('panel');
  root.className = 'panel slim tall'; root.hidden = false;
  root.innerHTML = head(t('book'), d.station, 'book') + `<div class="body booklet solo" id="bb">${bookList(d, false)}</div>`;
  bindHead(root);
  bindBook(root, bookView);
}

// ---------------------------------------------------------------------------- CONSERTO (minijogo)
const RP = { on: false };
function repairOpen(d) {
  Object.assign(RP, { on: true, d, stage: 'bolts', i: 0, strikes: 0, keys: [], hold: 0, t0: 0, res: null, keysDown: {} });
  const pool = ['W', 'A', 'S', 'D', 'Q', 'E'];
  for (let i = 0; i < d.bolts; i++) RP.keys.push(pool[Math.floor(Math.random() * pool.length)]);
  const el = $('repair'); el.hidden = false;
  el.innerHTML = `<div class="rp-card"><div class="rp-top"><span class="sticker sm">${ic('wrench')}</span><div><b>${esc(t('repT'))} · ${esc(d.label)}</b><small>${d.health}% · ${esc(t('esc'))}</small></div>
      <div class="rp-steps"><span id="rs1" class="on">1 · ${esc(t('bolts'))}</span><span id="rs2">2 · ${esc(t('tune'))}</span></div></div>
    <div id="rp-b"></div></div>`;
  boltStart();
}
function boltStart() {
  if (!RP.on) return;
  if (RP.i >= RP.keys.length) { tuneStart(); return; }
  const k = RP.keys[RP.i];
  const dur = RP.d.boltTime * Math.pow(0.92, RP.i);
  RP.bEnd = performance.now() + dur * 1000; RP.bDur = dur;
  $('rp-b').innerHTML = `<div class="bolts"><div class="bolt-ring"><svg viewBox="0 0 100 100"><circle cx="50" cy="50" r="44" class="bg"/><circle cx="50" cy="50" r="44" class="fg" id="bfg"/></svg><kbd class="huge">${k}</kbd></div>
    <div class="bolt-row">${RP.keys.map((_, i) => `<span class="${i < RP.i ? 'ok' : (i === RP.i ? 'cur' : '')}"></span>`).join('')}</div>
    <p class="hint2">${esc(t('boltsH'))} · ${RP.strikes}/3 ${esc(t('strikes'))}</p></div>`;
  cancelAnimationFrame(RP.raf);
  const tick = () => {
    if (!RP.on || RP.stage !== 'bolts') return;
    const left = (RP.bEnd - performance.now()) / 1000;
    const fg = $('bfg'); if (fg) fg.style.strokeDashoffset = String(276.5 * (1 - clamp(left / RP.bDur, 0, 1)));
    if (left <= 0) { boltMiss(); return; }
    RP.raf = requestAnimationFrame(tick);
  };
  RP.raf = requestAnimationFrame(tick);
}
function boltMiss() {
  RP.strikes++; sfx('bad');
  const card = document.querySelector('.rp-card'); if (card) { card.classList.add('shake'); setTimeout(() => card.classList.remove('shake'), 350); }
  if (RP.strikes >= 3) { repairFinish(false); return; }
  const pool = ['W', 'A', 'S', 'D', 'Q', 'E'];
  RP.keys[RP.i] = pool[Math.floor(Math.random() * pool.length)];
  boltStart();
}
function tuneStart() {
  RP.stage = 'tune';
  $('rs1').className = 'done'; $('rs2').className = 'on';
  const ant = RP.d.kind === 'antena';
  RP.tf = 1.6 + Math.random() * 2.6; RP.ta = 0.35 + Math.random() * 0.5;
  RP.f = RP.tf + (Math.random() < .5 ? -1 : 1) * (1 + Math.random() * 1.2); RP.a = clamp(RP.ta + (Math.random() < .5 ? -1 : 1) * (0.25 + Math.random() * 0.2), 0.12, 0.95);
  RP.drift = ant ? 0.35 : 0.12; RP.hold = 0; RP.t0 = performance.now(); RP.last = performance.now();
  $('rp-b').innerHTML = `<div class="tune"><canvas id="tcv" width="640" height="190"></canvas>
    <div class="tbars"><div><small>${esc(t('tune'))}</small><div class="bar"><i id="thold"></i></div></div><div><small>${esc(S.lang === 'en' ? 'Time' : 'Tempo')}</small><div class="bar warn"><i id="ttime"></i></div></div></div>
    <p class="hint2">${esc(t('tuneH'))}</p></div>`;
  cancelAnimationFrame(RP.raf);
  const cv = $('tcv'), cx = cv.getContext('2d');
  const tick = (now) => {
    if (!RP.on || RP.stage !== 'tune') return;
    const dt = Math.min(0.05, (now - RP.last) / 1000); RP.last = now;
    const el = (now - RP.t0) / 1000;
    const K = RP.keysDown;
    if (K.a) RP.f -= 1.25 * dt; if (K.d) RP.f += 1.25 * dt;
    if (K.w) RP.a += 0.5 * dt; if (K.s) RP.a -= 0.5 * dt;
    RP.f = clamp(RP.f, 0.6, 6.0); RP.a = clamp(RP.a, 0.08, 1.0);
    const tf = RP.tf + Math.sin(el * 0.7) * RP.drift, ta = clamp(RP.ta + Math.sin(el * 0.45 + 1) * RP.drift * 0.15, 0.1, 1);
    const ok = Math.abs(RP.f - tf) < 0.2 && Math.abs(RP.a - ta) < 0.09;
    RP.hold = clamp(RP.hold + (ok ? dt : -dt * 0.6), 0, RP.d.tuneHold);
    // desenho
    const W = cv.width, H = cv.height, mid = H / 2;
    cx.clearRect(0, 0, W, H);
    cx.strokeStyle = 'rgba(255, 255, 255, .06)'; cx.lineWidth = 1;
    for (let x = 0; x < W; x += 32) { cx.beginPath(); cx.moveTo(x, 0); cx.lineTo(x, H); cx.stroke(); }
    for (let y = 0; y < H; y += 32) { cx.beginPath(); cx.moveTo(0, y); cx.lineTo(W, y); cx.stroke(); }
    const wave = (f, a, ph, col, w, dash) => {
      cx.beginPath(); cx.setLineDash(dash || []); cx.strokeStyle = col; cx.lineWidth = w;
      for (let x = 0; x <= W; x += 3) { const y = mid - Math.sin((x / W) * Math.PI * 2 * f + ph) * a * (H * 0.42) + (ok ? 0 : (Math.random() - .5) * 3); x ? cx.lineTo(x, y) : cx.moveTo(x, y); }
      cx.stroke(); cx.setLineDash([]);
    };
    wave(tf, ta, el * 2, 'rgba(255, 255, 255, .55)', 2, [8, 6]);
    wave(RP.f, RP.a, el * 2, ok ? '#797f89' : '#787e88', 3.5);
    $('thold').style.width = (RP.hold / RP.d.tuneHold * 100) + '%';
    $('ttime').style.width = clamp(100 - el / RP.d.tuneTime * 100, 0, 100) + '%';
    if (RP.hold >= RP.d.tuneHold) { repairFinish(true); return; }
    if (el >= RP.d.tuneTime) { repairFinish(false); return; }
    RP.raf = requestAnimationFrame(tick);
  };
  RP.raf = requestAnimationFrame(tick);
}
function repairFinish(ok) {
  if (!RP.on) return;
  RP.on = false; RP.stage = 'end';
  cancelAnimationFrame(RP.raf);
  sfx(ok ? 'good' : 'bad');
  $('rp-b').innerHTML = `<div class="rp-res ${ok ? 'ok' : 'bad'}">${ic(ok ? 'check' : 'x')}<b>${esc(t(ok ? 'done' : 'failed'))}</b></div>`;
  setTimeout(() => { $('repair').hidden = true; post('repairDone', { ok }); }, 1200);
}
window.addEventListener('keydown', (e) => {
  const k = (e.key || '').toLowerCase();
  if (RP.on) {
    if (k === 'escape') { repairFinish(false); return; }
    if (RP.stage === 'bolts' && /^[a-z]$/.test(k)) {
      if (k.toUpperCase() === RP.keys[RP.i]) { RP.i++; sfx('tick'); boltStart(); } else boltMiss();
    } else if (RP.stage === 'tune') RP.keysDown[k] = true;
    return;
  }
  if (k === 'g' && S.view === 'radio') { close(); return; }
  if (k === 'escape' && S.view) { if (S.view === 'phone' && S.ph) { clearTimeout(S.ph.timer); dialTone(false); S.ph = null; } close(); return; }
  if (S.view === 'studio' && k === 'enter' && document.activeElement && document.activeElement.id === 'stTitle' && $('stGo') && !$('stGo').disabled) $('stGo').click();
});
window.addEventListener('keyup', (e) => { if (RP.on) RP.keysDown[(e.key || '').toLowerCase()] = false; });

// ---------------------------------------------------------------------------- HUDs
function liveHud(m) {
  const el = $('livehud');
  if (!m.show) { el.hidden = true; return; }
  el.hidden = false;
  const hj = m.kind === 'invasao';
  el.className = 'livehud' + (m.kind === 'oficial' ? ' gold' : '') + (hj ? ' hijack' : '');
  const bars = Array.from({ length: 5 }, (_, i) => `<i style="animation-delay:${i * 0.12}s"></i>`).join('');
  el.innerHTML = `<span class="lv-dot"></span><b>${esc(hj ? (S.lang === 'en' ? 'SIGNAL HIJACKED' : 'SINAL INVADIDO') : m.kind === 'oficial' ? t('official').toUpperCase() : t('live'))}</b><span class="lv-st">${esc(hj ? '???' : (m.station || ''))}</span>
    ${m.title ? `<span class="lv-t">${esc(m.title)}</span>` : ''}${m.desc ? `<span class="lv-d">${esc(m.desc)}</span>` : ''}${m.weak ? `<span class="tag warn">${esc(t('weakSig'))}</span>` : ''}<span class="eq">${bars}</span>`;
  AU.liveWeak = !!m.weak || hj; AU.liveOn = true; noiseUpdate();
}
let airTimer = null;
function onAirHud(l) {
  const el = $('onair');
  clearInterval(airTimer);
  if (!l) { el.hidden = true; return; }
  el.hidden = false;
  el.className = 'onair' + (l.kind === 'oficial' ? ' gold' : '');
  const start = Date.now();
  const draw = () => { el.innerHTML = `<span class="lv-dot"></span><b>${esc(t('onAirYou'))}</b><span>${ic('user')} <b id="oa-n">${S.airN || 0}</b> ${esc(t('listeners'))}</span><span>${ic('clock')} ${mmss((Date.now() - start) / 1000)}</span><small>${esc(t('offHint'))}</small>`; };
  S.airN = 0; draw(); airTimer = setInterval(draw, 1000);
}
let callTimer = null;
function callHud(c, now) {
  const el = $('callhud');
  clearInterval(callTimer);
  if (!c) { el.hidden = true; return; }
  el.hidden = false;
  const skew = (now || Date.now() / 1000) - Date.now() / 1000;
  const draw = () => {
    const secs = (Date.now() / 1000 + skew) - (c.start || 0);
    el.innerHTML = `<span class="ch-ic ${c.state === 'ring' ? 'ring' : ''}">${ic('phone')}</span><div><b>${esc(c.state === 'ring' ? t('calling') : t('talking'))} · ${esc(c.other)}</b><small>${esc(c.number || '')}${c.state === 'talk' ? ' · ' + mmss(secs) : ''} · ${esc(t('hangHint'))}</small></div>`;
  };
  draw(); callTimer = setInterval(draw, 1000);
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

// ---------------------------------------------------------------------------- SOM
//  música: um <audio> sincronizado pelo relógio do servidor (todas as rádios no mesmo ponto)
//  chiado: ruído gerado (sem sinal / sinal fraco) · sino e telefone: sintetizados
const AU = { ctx: null, ng: null, music: new Audio(), durs: [], urls: [], station: null, skew: 0, mode: 'off', level: 0, weak: false, master: 0.55, liveWeak: false, liveOn: false, ring: 0, back: false, ringT: 0, backT: 0 };
AU.music.preload = 'auto';
function actx() {
  if (!AU.ctx) {
    try {
      AU.ctx = new (window.AudioContext || window.webkitAudioContext)();
      const len = AU.ctx.sampleRate * 2, buf = AU.ctx.createBuffer(1, len, AU.ctx.sampleRate), ch = buf.getChannelData(0);
      let last = 0;
      for (let i = 0; i < len; i++) { const w = Math.random() * 2 - 1; last = (last + 0.06 * w) / 1.06; ch[i] = (w * 0.5 + last * 3) * (Math.random() < 0.002 ? 2.5 : 1); }
      const src = AU.ctx.createBufferSource(); src.buffer = buf; src.loop = true;
      const bp = AU.ctx.createBiquadFilter(); bp.type = 'bandpass'; bp.frequency.value = 1800; bp.Q.value = 0.6;
      AU.ng = AU.ctx.createGain(); AU.ng.gain.value = 0;
      src.connect(bp); bp.connect(AU.ng); AU.ng.connect(AU.ctx.destination); src.start();
    } catch (e) { AU.ctx = null; }
  }
  if (AU.ctx && AU.ctx.state === 'suspended') AU.ctx.resume();
  return AU.ctx;
}
const nowSrv = () => Date.now() / 1000 + AU.skew;
// Os arquivos do jogo (nui) não deixam pular para o meio da música: o áudio voltava para o começo.
// Baixamos a faixa inteira para a memória (blob) e aí o pulo funciona. Guarda as últimas faixas.
const BLOBS = new Map();
function audBlob(u) {
  if (BLOBS.has(u)) { const p = BLOBS.get(u); BLOBS.delete(u); BLOBS.set(u, p); return p; }
  const p = fetch(u).then((r) => { if (!r.ok) throw new Error(r.status); return r.blob(); }).then((b) => URL.createObjectURL(b));
  p.catch(() => BLOBS.delete(u));
  BLOBS.set(u, p);
  while (BLOBS.size > 8) {
    const [k, old] = BLOBS.entries().next().value;
    BLOBS.delete(k);
    old.then((b) => setTimeout(() => URL.revokeObjectURL(b), 60000)).catch(() => { });
  }
  return p;
}
// troca a faixa de um player e começa no ponto certo (pos() devolve onde a música deve estar)
function audLoad(a, url, pos, isCur) {
  audBlob(url).then((b) => { if (isCur()) { a.src = b; a.onloadedmetadata = () => { const o = pos(); try { a.currentTime = o || 0; } catch (e) { } a.play().catch(() => { }); }; } })
    .catch(() => { if (isCur()) { a.src = url; a.onloadedmetadata = () => { const o = pos(); try { a.currentTime = o || 0; } catch (e) { } a.play().catch(() => { }); }; } });
}
// 06/12: programa do Estúdio (site) para as rádios de mesa / Studio (website) program for table radios
const progMesa = (st) => { const p = st && st.prog; return p && p.url && (p.dest === 'tudo' || p.dest === 'mesa') ? p : null; };
function setStation(st, now) {
  if (now) AU.skew = now - Date.now() / 1000;
  const old = AU.station;
  AU.station = st;
  AU.pm = progMesa(st);
  const urls = AU.pm ? [AU.pm.url] : (st.tracks || []).map((tr) => `audio/${tr.file}?v=${st.ver || 1}`);
  if (!old || JSON.stringify(urls) !== JSON.stringify(AU.urls)) {
    AU.urls = urls; AU.durs = urls.map(() => 0);
    urls.forEach((u, i) => { const a = new Audio(); a.preload = 'metadata'; a.onloadedmetadata = () => { AU.durs[i] = a.duration || 0; musicUpdate(); }; a.src = u; });
    AU.music.pause(); AU.music.removeAttribute('src'); AU.cur = -1;
  }
  musicUpdate();
  progPostUpdate();
}
function musicPos() {
  if (AU.pm) {
    const dur = AU.durs[0] || AU.pm.dur || 0;
    let p = nowSrv() - (AU.pm.t0 || 0);
    if (p < 0 || !dur) return null;                 // ainda vai começar / about to start
    if (AU.pm.loop) p = p % dur; else if (p >= dur) return null;   // tocou uma vez e acabou
    return { i: 0, off: p };
  }
  const total = AU.durs.reduce((a, b) => a + b, 0);
  if (!total || AU.durs.some((d) => !d)) return null;
  let p = ((nowSrv() - (AU.station.epoch || 0)) % total + total) % total;
  for (let i = 0; i < AU.durs.length; i++) { if (p < AU.durs[i]) return { i, off: p }; p -= AU.durs[i]; }
  return { i: 0, off: 0 };
}
function musicUpdate() {
  const want = AU.mode === 'music' && AU.level > 0.01 && AU.station && (AU.station.music || AU.pm) && AU.urls.length;
  if (!want) { if (!AU.music.paused) AU.music.pause(); noiseUpdate(); progPostUpdate(); return; }
  const mp = musicPos();
  if (!mp) { if (AU.pm && !AU.music.paused) AU.music.pause(); return; }
  if (AU.cur !== mp.i) {
    AU.cur = mp.i; const k = mp.i;
    audLoad(AU.music, AU.urls[k], () => { const q = musicPos(); return q && q.i === k ? q.off : 0; }, () => AU.cur === k);
  } else {
    if (Math.abs(AU.music.currentTime - mp.off) > 2.5 && AU.music.readyState >= 1 && !AU.music.seeking) { try { AU.music.currentTime = mp.off; } catch (e) { } }
    if (AU.music.paused && AU.music.readyState >= 1) AU.music.play().catch(() => { });
  }
  AU.music.volume = clamp(AU.level * AU.master, 0, 1);
  noiseUpdate();
}
AU.music.addEventListener('ended', () => { AU.cur = -1; musicUpdate(); });

// 06/12: programa do Estúdio (site) nos POSTES / Studio (website) program on the POSTS
//   O Lua manda o quanto se ouve do poste mais perto (progpost). Se uma rádio de mesa já toca
//   o mesmo programa perto, o poste só completa o que falta (não dobra o volume).
const PP = { a: new Audio(), lvl: 0, master: 0.6, cur: '' };
PP.a.preload = 'auto';
function progPost() { const p = AU.station && AU.station.prog; return p && p.url && (p.dest === 'tudo' || p.dest === 'postes') ? p : null; }
function progPostPos(p) {
  const dur = PP.a.duration || p.dur || 0;
  let off = nowSrv() - (p.t0 || 0);
  if (off < 0 || !dur) return null;
  if (p.loop) off = off % dur; else if (off >= dur) return null;
  return off;
}
function progPostUpdate() {
  const p = progPost();
  if (!p || PP.lvl < 0.01) { if (!PP.a.paused) PP.a.pause(); return; }
  const off = progPostPos(p);
  if (off == null) { if (!PP.a.paused) PP.a.pause(); return; }
  if (PP.cur !== p.url) {
    PP.cur = p.url; const u = p.url;
    audLoad(PP.a, u, () => progPostPos(p) || 0, () => PP.cur === u);
  } else {
    if (Math.abs(PP.a.currentTime - off) > 2.5 && PP.a.readyState >= 1 && !PP.a.seeking) { try { PP.a.currentTime = off; } catch (e) { } }
    if (PP.a.paused && PP.a.readyState >= 1) PP.a.play().catch(() => { });
  }
  const mesa = AU.pm && AU.pm.url === p.url && AU.mode === 'music' && !AU.music.paused ? AU.level : 0;
  PP.a.volume = clamp(Math.max(0, PP.lvl - mesa) * PP.master, 0, 1);
}
PP.a.addEventListener('ended', () => { PP.cur = ''; progPostUpdate(); });
setInterval(() => { if (PP.lvl > 0.01) progPostUpdate(); }, 1500);
setInterval(() => { if (AU.mode === 'music') musicUpdate(); }, 1500);
function noiseUpdate() {
  let g = 0;
  if (AU.mode === 'static') g = 0.22 * AU.level;
  else if (AU.mode === 'idle') g = 0.025 * AU.level;
  else if (AU.mode === 'music' && AU.weak) g = 0.06 * AU.level;
  if (AU.liveOn && AU.liveWeak) g = Math.max(g, 0.05);
  if (g > 0 && !actx()) return;
  if (AU.ng) AU.ng.gain.setTargetAtTime(g, AU.ctx.currentTime, 0.25);
}
function tone(freqs, dur, vol, type, attack) {
  const c = actx(); if (!c) return;
  const g = c.createGain(); g.connect(c.destination);
  const t0 = c.currentTime;
  g.gain.setValueAtTime(0.0001, t0); g.gain.exponentialRampToValueAtTime(Math.max(0.0002, vol * 0.4), t0 + (attack || 0.01)); g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
  freqs.forEach((f) => { const o = c.createOscillator(); o.type = type || 'sine'; o.frequency.value = f; o.connect(g); o.start(t0); o.stop(t0 + dur + 0.05); });
}
function chime() { [[659.3, 0], [523.3, 0.55], [784, 1.1], [1046.5, 1.65]].forEach(([f, d]) => setTimeout(() => { tone([f, f * 2.01], 1.8, 0.22, 'triangle', 0.005); tone([f * 3.0], 0.9, 0.04, 'sine'); }, d * 1000)); }
function bell(level) {
  // campainha antiga: martelinho batendo rápido em dois sinos
  const c = actx(); if (!c) return;
  for (let burst = 0; burst < 2; burst++) {
    for (let i = 0; i < 16; i++) setTimeout(() => tone(i % 2 ? [1180, 2360] : [1420, 2840], 0.09, 0.12 * level, 'triangle', 0.002), burst * 900 + i * 45);
  }
}
setInterval(() => {
  const n = Date.now();
  if (AU.ring > 0.02 && n - AU.ringT > 3600) { AU.ringT = n; bell(AU.ring); }
  if (AU.back && n - AU.backT > 4000) { AU.backT = n; tone([425], 1.1, 0.06, 'sine', 0.03); }
}, 120);
let DT = null;
function dialTone(on) {
  if (!on) { if (DT) { try { DT.g.gain.setTargetAtTime(0.0001, AU.ctx.currentTime, 0.03); DT.o.forEach((o) => o.stop(AU.ctx.currentTime + 0.2)); } catch (e) { } DT = null; } return; }
  const c = actx(); if (!c || DT) return;
  const g = c.createGain(); g.gain.value = 0.015; g.connect(c.destination);
  DT = { g, o: [350, 440].map((f) => { const o = c.createOscillator(); o.frequency.value = f; o.connect(g); o.start(); return o; }) };
}
// sons gravados (kit da staff): disco voltando e discagem automática
const SMP = {};
function smp(n, vol) { try { const a = SMP[n] || (SMP[n] = new Audio('audio/' + n + '.ogg')); a.volume = vol || 0.8; a.currentTime = 0; a.play().catch(() => {}); } catch (e) {} }
function smpStop(n) { try { if (SMP[n]) SMP[n].pause(); } catch (e) {} }
window.radioSmp = smp;
function sfx(k) {
  if (k === 'pulse') return;                       // os cliques do disco agora vêm do som gravado
  else if (k === 'stop') smp('tel_disco', 0.8);    // disco bateu no batente e volta girando
  else if (k === 'hook') { tone([140, 95], 0.16, 0.22, 'sine', 0.004); setTimeout(() => tone([2200], 0.05, 0.04, 'triangle'), 40); }
  else if (k === 'coin') { tone([2600, 3900], 0.35, 0.12, 'triangle', 0.002); setTimeout(() => tone([1800, 2700], 0.25, 0.08, 'triangle', 0.002), 140); setTimeout(() => tone([900], 0.08, 0.1, 'square', 0.002), 380); }
  else if (k === 'coinback') { [0, 90, 170].forEach((d) => setTimeout(() => tone([2400 - d * 3, 3600], 0.15, 0.08, 'triangle', 0.002), d)); }
  else if (k === 'busy') { [0, 500, 1000].forEach((d) => setTimeout(() => tone([480, 620], 0.25, 0.06, 'sine', 0.01), d)); }
  else if (k === 'tick') tone([880], 0.08, 0.08, 'square');
  else if (k === 'good') { tone([660], 0.15, 0.1, 'triangle'); setTimeout(() => tone([990], 0.25, 0.1, 'triangle'), 120); }
  else if (k === 'bad') tone([180, 190], 0.3, 0.12, 'sawtooth');
}


// ---------------------------------------------------------------------------- MESA DE SOM (28/11)
//  fundo musical em loop + músicas/fila por LINK direto. Cada ouvinte toca o link no próprio jogo,
//  na mesma força em que escuta a voz (poste/rádio). O locutor ouve o retorno (Config.Deck.Monitor).
const DK = { bed: new Audio(), trk: new Audio(), d: null, lvl: 0, mine: false, master: 0.75, skew: 0, bedUrl: '', trkKey: '' };
DK.bed.loop = true; DK.bed.preload = 'auto'; DK.trk.preload = 'auto';
const dkNow = () => Date.now() / 1000 + DK.skew;
function dkLoad(a, url, off) {
  a.src = url;
  a.onloadedmetadata = () => { try { const dur = a.duration || 0; let o = off(); if (a.loop && dur > 0) o = o % dur; if (o > 0 && (!dur || o < dur)) a.currentTime = o; } catch (e) { } a.play().catch(() => { }); };
  a.load();
}
function deckUpdate() {
  const d = DK.d, on = DK.lvl > 0.001 || DK.mine;
  // fundo
  const b = d && d.bed;
  if (b && on) {
    if (DK.bedUrl !== b.url + ':' + b.t0) { DK.bedUrl = b.url + ':' + b.t0; dkLoad(DK.bed, b.url, () => dkNow() - b.t0); }
    else if (DK.bed.paused && DK.bed.readyState >= 1) DK.bed.play().catch(() => { });
    DK.bed.volume = clamp(DK.lvl * DK.master * (b.vol / 100), 0, 1);
  } else { if (!DK.bed.paused) DK.bed.pause(); if (!b) { DK.bedUrl = ''; DK.bed.removeAttribute('src'); } }
  // música
  const m = d && d.track;
  if (m && on) {
    const key = m.id + ':' + m.t0;
    if (DK.trkKey !== key) { DK.trkKey = key; dkLoad(DK.trk, m.url, () => dkNow() - m.t0); }
    else {
      const want = dkNow() - m.t0;
      if (DK.trk.readyState >= 1 && !DK.trk.seeking && DK.trk.duration && want < DK.trk.duration && Math.abs(DK.trk.currentTime - want) > 3) { try { DK.trk.currentTime = want; } catch (e) { } }
      if (DK.trk.paused && DK.trk.readyState >= 1 && !DK.trk.ended) DK.trk.play().catch(() => { });
    }
    DK.trk.volume = clamp(DK.lvl * DK.master * ((d.trackVol ?? 80) / 100), 0, 1);
  } else { if (!DK.trk.paused) DK.trk.pause(); if (!m) { DK.trkKey = ''; DK.trk.removeAttribute('src'); } }
}
DK.trk.addEventListener('ended', () => { const m = DK.d && DK.d.track; if (DK.mine && m) post('deckEnded', { id: m.id }); });
DK.trk.addEventListener('error', () => { const m = DK.d && DK.d.track; if (DK.mine && m && DK.trk.getAttribute('src')) { toast(t('dkErr'), 'error'); post('deckEnded', { id: m.id }); } });
DK.bed.addEventListener('error', () => { if (DK.mine && DK.d && DK.d.bed && DK.bed.getAttribute('src')) toast(t('dkErr'), 'error'); });
setInterval(() => { if (DK.d) deckUpdate(); if (S.view === 'studio') deckClock(); }, 1500);

function deckClock() {
  const el = $('dkNow'); if (!el || !DK.d || !DK.d.track) return;
  const dur = DK.trk.duration || 0, pos = DK.trk.currentTime || 0;
  el.textContent = mmss(pos) + (dur ? ' / ' + mmss(dur) : '');
  const bar = $('dkBar'); if (bar && dur) bar.style.width = clamp(pos / dur * 100, 0, 100) + '%';
}
const dkName = (x) => x ? (x.title || x.name || x.url.split('/').pop().split('?')[0]) : '';
async function dk(op, data) {
  const r = await post('deck', { op, data: data || {} });
  if (!r) return;
  if (r.deck !== undefined && r.mine && S.d && S.d.mine) { DK.d = r.deck; deckUpdate(); }
  if (S.view === 'studio' && S.d) { S.d.deck = r.deck; S.d.lib = r.lib; S.d.dmine = r.mine; studioView(); }
}
function deckCols(r, live) {
  const d = r.deck || {}, lib = r.lib || [];
  if (!r.mine) return `<div class="dkcol span2"><div class="card dkbox"><h3>${ic('music')} ${esc(t('dkTitle'))}</h3><p class="warnp">${esc(t('dkOff'))}</p></div></div>`;
  const b = d.bed, m = d.track, q = d.queue || [];
  return `<div class="dkcol">
      ${live ? '' : `<p class="hint2 prep">${ic('clock')} ${esc(t('dkPrep'))}</p>`}
      <div class="card dkbox"><h3>${ic('music')} ${esc(t('dkBed'))}</h3>
        <div class="dknow">${b ? `<b>${esc(dkName(b))}</b><small class="mono">${esc(b.url)}</small>` : `<small class="muted">${esc(t('dkNone'))}</small>`}</div>
        <div class="dkvol"><span>${esc(t('dkVol'))}</span><input type="range" min="0" max="100" value="${b ? b.vol : 30}" id="dkBedVol"><b id="dkBedVolN">${b ? b.vol : 30}</b></div>
        ${b ? `<button class="btn gh sm" id="dkBedStop">${ic('x')} ${esc(t('dkStopBed'))}</button>` : ''}</div>
      <div class="card dkbox"><h3>${ic('radio')} ${esc(t('dkTrack'))}</h3>
        <div class="dknow">${m ? `<b>${esc(dkName(m))}</b><span class="mono" id="dkNow">0:00</span><div class="hbar"><i id="dkBar" style="width:0%;background:var(--cy, #fff)"></i></div>` : `<small class="muted">${esc(t('dkNone'))}</small>`}</div>
        <div class="dkvol"><span>${esc(t('dkVol'))}</span><input type="range" min="0" max="100" value="${d.trackVol ?? 80}" id="dkTrkVol"><b id="dkTrkVolN">${d.trackVol ?? 80}</b></div>
        <div class="row">${m ? `<button class="btn gh sm" id="dkNext">${ic('go')} ${esc(t('dkNext'))}</button><button class="btn gh sm" id="dkStop">${ic('x')} ${esc(t('dkStop'))}</button>` : ''}</div></div>
      <div class="card dkbox"><h3>${ic('plus')} ${esc(t('dkAdd'))}</h3>
        <label class="f"><span>${esc(t('dkName'))}</span><input class="inp" id="dkT" maxlength="60" placeholder="${esc(t('dkNamePh'))}"></label>
        <label class="f"><span>${esc(t('dkLink'))}</span><input class="inp mono" id="dkU" maxlength="500" placeholder="https://.../musica.mp3" spellcheck="false"></label>
        <div class="row wrap"><button class="btn cy sm" id="dkPlay">${ic('radio')} ${esc(t(live ? 'dkPlayNow' : 'dkFirst'))}</button><button class="btn gh sm" id="dkQ">${ic('list')} ${esc(t('dkToQueue'))}</button>
          <button class="btn gh sm" id="dkAsBed">${ic('music')} ${esc(t('dkAsBed'))}</button><button class="btn gh sm" id="dkSave">${ic('save')} ${esc(t('dkSave'))}</button></div>
        <p class="hint2">${esc(t('dkHint'))}</p></div>
    </div>
    <div class="dkcol">
      <div class="card dkbox"><h3>${ic('list')} ${esc(t('dkQueue'))} <span class="tag">${q.length}</span></h3>
        <div class="row">${tog('auto', d.auto, t('dkAuto'))}${tog('loop', d.loop, t('dkLoop'))}</div>
        <div class="list dklist">${q.map((x, i) => `<div class="li sm"><span class="ico">${i + 1}</span><span class="nm"><b>${esc(dkName(x))}</b></span>${i ? `<button class="hb" data-up="${x.id}" title="↑">↑</button>` : ''}<button class="hb x" data-unq="${x.id}">${ic('x')}</button></div>`).join('') || `<div class="empty">${esc(t('dkEmptyQ'))}</div>`}</div></div>
      <div class="card dkbox"><h3>${ic('book')} ${esc(t('dkLib'))} <span class="tag">${lib.length}</span></h3>
        ${DS().length ? `<button class="btn cy full sm" id="dsOpen">${ic('book')} ${esc(t('dsOpen'))} <span class="tag">${DS().length}</span></button>` : ''}
        <div class="list dklist">${lib.map((x) => `<div class="li sm"><span class="nm"><b>${esc(x.name)}</b><small class="mono">${esc(x.url)}</small></span>
          <button class="btn gh xs" data-lb="${esc(x.id)}" title="${esc(t('dkAsBed'))}">${ic('music')}</button><button class="btn gh xs" data-lp="${esc(x.id)}" title="${esc(t(live ? 'dkPlayNow' : 'dkFirst'))}">${ic('radio')}</button><button class="btn gh xs" data-lq="${esc(x.id)}" title="${esc(t('dkToQueue'))}">${ic('list')}</button><button class="hb x" data-ld="${esc(x.id)}">${ic('trash')}</button></div>`).join('') || `<div class="empty">${esc(t('dkEmptyLib'))}</div>`}</div></div>
    </div>`;
}
function bindDeck(root, r) {
  if (!r.mine || !$('dkPlay')) return;
  const lib = r.lib || [];
  const val = () => ({ title: $('dkT').value.trim(), url: $('dkU').value.trim() });
  const slide = (id, n, op) => { const el = $(id); let tm; el.oninput = () => { $(n).textContent = el.value; clearTimeout(tm); tm = setTimeout(() => post('deck', { op, data: { vol: Number(el.value) } }).then((x) => { if (x && x.deck !== undefined) { if (S.d && S.d.mine) { DK.d = x.deck; deckUpdate(); } if (S.d) S.d.deck = x.deck; } }), 250); }; };
  slide('dkBedVol', 'dkBedVolN', 'bedVol'); slide('dkTrkVol', 'dkTrkVolN', 'trackVol');
  if ($('dkBedStop')) $('dkBedStop').onclick = () => dk('bedStop');
  if ($('dkNext')) $('dkNext').onclick = () => dk('next');
  if ($('dkStop')) $('dkStop').onclick = () => dk('stop');
  $('dkPlay').onclick = () => dk('play', val());
  $('dkQ').onclick = () => dk('queue', val());
  $('dkAsBed').onclick = () => dk('bed', { ...val(), vol: Number($('dkBedVol').value) });
  $('dkSave').onclick = () => dk('libAdd', val());
  root.querySelectorAll('.dkcol:not(.stcol) [data-tog]').forEach((x) => x.onclick = () => dk(x.dataset.tog, { on: !x.classList.contains('on') }));
  root.querySelectorAll('[data-unq]').forEach((x) => x.onclick = () => dk('unqueue', { id: Number(x.dataset.unq) }));
  root.querySelectorAll('[data-up]').forEach((x) => x.onclick = () => dk('up', { id: Number(x.dataset.up) }));
  const byId = (id) => lib.find((x) => String(x.id) === String(id)) || {};
  root.querySelectorAll('[data-lb]').forEach((x) => x.onclick = () => { const it = byId(x.dataset.lb); dk('bed', { title: it.name, url: it.url, vol: Number($('dkBedVol').value) }); });
  root.querySelectorAll('[data-lp]').forEach((x) => x.onclick = () => { const it = byId(x.dataset.lp); dk('play', { title: it.name, url: it.url }); });
  root.querySelectorAll('[data-lq]').forEach((x) => x.onclick = () => { const it = byId(x.dataset.lq); dk('queue', { title: it.name, url: it.url }); });
  root.querySelectorAll('[data-ld]').forEach((x) => x.onclick = () => dk('libDel', { id: x.dataset.ld }));
  deckClock();
}

// ---------------------------------------------------------------------------- DISCOTECA (29/11)
//  discos prontos (html/discoteca.js). "Ouvir antes" toca só no NUI de quem está no estúdio (prévia
//  no fone); "Tocar/Fila/Fundo" mandam o link para a mesa de som como se tivesse colado à mão.
const DS = () => (window.GARDEN_DISCOTECA || []);
const DS_CATS = ['all', 'epoca', 'instr', 'anos40', 'fado'];
const PV = { a: new Audio(), id: '' };
PV.a.preload = 'auto'; PV.a.volume = 0.8;
function pvPaint() {
  document.querySelectorAll('[data-pv]').forEach((b) => { const on = b.dataset.pv === PV.id; b.classList.toggle('on', on); b.innerHTML = on ? `${ic('x')} ${esc(t('dsStopHear'))}` : `${ic('speaker')} ${esc(t('dsHear'))}`; });
  document.querySelectorAll('.ds-it').forEach((x) => x.classList.toggle('pv', x.dataset.id === PV.id));
  document.querySelectorAll('[data-pvbar]').forEach((x) => { if (x.dataset.pvbar !== PV.id) x.style.width = '0%'; });
}
function pvStop() { if (!PV.id) return; PV.a.pause(); PV.a.removeAttribute('src'); PV.id = ''; pvPaint(); }
function pvToggle(id) {
  const it = DS().find((x) => x.id === id); if (!it) return;
  if (PV.id === id) { pvStop(); return; }
  PV.id = id; PV.a.src = it.url; PV.a.play().catch(() => { }); pvPaint();
}
PV.a.addEventListener('timeupdate', () => {
  if (!PV.id) return;
  const b = document.querySelector(`[data-pvbar="${PV.id}"]`); if (b && PV.a.duration) b.style.width = clamp(PV.a.currentTime / PV.a.duration * 100, 0, 100) + '%';
  const tt = document.querySelector(`[data-pvt="${PV.id}"]`); if (tt) tt.textContent = mmss(PV.a.currentTime);
});
PV.a.addEventListener('ended', pvStop);
PV.a.addEventListener('error', () => { if (PV.id && PV.a.getAttribute('src')) { toast(t('dkErr'), 'error'); pvStop(); } });
setInterval(() => { if (PV.id && (S.view !== 'studio' || $('panel').hidden || !(S.ds && S.ds.open))) pvStop(); }, 700);
const dsTitle = (x) => (x.name + ' · ' + x.artist).slice(0, 60);
function discoHtml(live) {
  const f = S.ds, q = (f.q || '').toLowerCase();
  const list = DS().filter((x) => (f.cat === 'all' || x.cat === f.cat) && (!q || (x.name + ' ' + x.artist).toLowerCase().includes(q)));
  return `<div class="disco"><div class="ds-in">
    <div class="ds-head"><h3>${ic('book')} ${esc(t('dsTitle'))} <span class="tag">${DS().length}</span></h3><button class="hb x" id="dsClose" title="${esc(t('dsClose'))}">${ic('x')}</button></div>
    <p class="hint2">${esc(t('dsSub', DS().length))}</p>
    <div class="ds-top"><input class="inp" id="dsQ" maxlength="40" placeholder="${esc(t('dsSearch'))}" value="${esc(f.q || '')}" spellcheck="false">
      <div class="seg ds-seg">${DS_CATS.map((k) => `<button class="${f.cat === k ? 'on' : ''}" data-dscat="${k}">${esc(k === 'all' ? t('dsAll') : t('ds_' + k))}</button>`).join('')}</div></div>
    <div class="ds-list" id="dsList">${list.map((x) => `<div class="ds-it ${PV.id === x.id ? 'pv' : ''}" data-id="${esc(x.id)}">
        <div class="ds-disc"></div>
        <div class="ds-info"><b>${esc(x.name)}</b><small>${esc(x.artist)}${x.year ? ' · ' + x.year : ''} · ${esc(x.dur || '')}</small>
          <p>${esc(L(x.desc))}</p>
          <div class="ds-tags"><span class="tag">${esc(t('ds_' + x.cat))}</span><span class="tag cy">${esc(t('ds_' + (x.uso || 'tocar')))}</span><span class="tag mono" data-pvt="${esc(x.id)}"></span></div>
          <div class="hbar"><i data-pvbar="${esc(x.id)}" style="width:0%;background:var(--accent)"></i></div></div>
        <div class="ds-acts"><button class="btn gh sm" data-pv="${esc(x.id)}">${ic('speaker')} ${esc(t('dsHear'))}</button>
          <button class="btn cy sm" data-dsp="${esc(x.id)}">${ic('radio')} ${esc(t(live ? 'dkPlayNow' : 'dkFirst'))}</button>
          <button class="btn gh sm" data-dsq="${esc(x.id)}">${ic('list')} ${esc(t('dkToQueue'))}</button>
          <button class="btn gh sm" data-dsb="${esc(x.id)}">${ic('music')} ${esc(t('dkAsBed'))}</button>
          <button class="hb" data-dss="${esc(x.id)}" title="${esc(t('dsSaveLib'))}">${ic('save')}</button></div>
      </div>`).join('') || `<div class="empty">${esc(t('dsNone'))}</div>`}</div>
  </div></div>`;
}
function bindDisco(root) {
  if ($('dsOpen')) $('dsOpen').onclick = () => { S.ds = S.ds || { cat: 'all', q: '' }; S.ds.open = true; S.ds.scroll = 0; studioView(); };
  if (!S.ds || !S.ds.open || !$('dsList')) return;
  const f = S.ds, byId = (id) => DS().find((x) => x.id === id);
  $('dsClose').onclick = () => { f.open = false; pvStop(); studioView(); };
  const list = $('dsList'); list.scrollTop = f.scroll || 0; list.onscroll = () => { f.scroll = list.scrollTop; };
  const qi = $('dsQ'); let tm;
  qi.oninput = () => { f.q = qi.value; f.typing = true; clearTimeout(tm); tm = setTimeout(() => { f.scroll = 0; studioView(); }, 220); };
  qi.onblur = () => { f.typing = false; };
  if (f.typing) { qi.focus(); qi.setSelectionRange(qi.value.length, qi.value.length); }
  root.querySelectorAll('[data-dscat]').forEach((x) => x.onclick = () => { f.cat = x.dataset.dscat; f.scroll = 0; studioView(); });
  root.querySelectorAll('[data-pv]').forEach((x) => x.onclick = () => pvToggle(x.dataset.pv));
  const send = (op, id, extra) => { const it = byId(id); if (!it) return; pvStop(); dk(op, { title: dsTitle(it), url: it.url, ...(extra || {}) }); };
  root.querySelectorAll('[data-dsp]').forEach((x) => x.onclick = () => send('play', x.dataset.dsp));
  root.querySelectorAll('[data-dsq]').forEach((x) => x.onclick = () => send('queue', x.dataset.dsq));
  root.querySelectorAll('[data-dsb]').forEach((x) => x.onclick = () => send('bed', x.dataset.dsb, { vol: Number(($('dkBedVol') || {}).value || 30) }));
  root.querySelectorAll('[data-dss]').forEach((x) => x.onclick = () => { const it = byId(x.dataset.dss); if (it) dk('libAdd', { title: dsTitle(it), url: it.url }); });
  pvPaint();
}

// ---------------------------------------------------------------------------- geral
function render() {
  if (S.view === 'admin') adminView();
  else if (S.view === 'job') jobView();
  else if (S.view === 'shop') shopView();
  else if (S.view === 'studio') studioView();
  else if (S.view === 'phone') phoneView();
  else if (S.view === 'book') bookView();
  else if (S.view === 'radio' && window.radioView) radioView();
}
function close() {
  if (S.ph) { clearTimeout(S.ph.timer); S.ph = null; }
  dialTone(false);
  S.view = null;
  $('panel').hidden = true;
  $('phone').hidden = true;
  if ($('radiop')) $('radiop').hidden = true;
  if (typeof RV !== 'undefined') { RV.range = null; RV.freq = false; RV.pick = null; }   // 07/12
  post('close');
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  switch (m.action) {
    case 'open':
      if (m.lang) S.lang = m.lang;
      if (m.view === 'repair') { S.view = null; $('panel').hidden = true; repairOpen(m.data || {}); return; }
      if (S.ph) clearTimeout(S.ph.timer);
      S.view = m.view; S.d = m.data || {}; S.tab = null; S.ed = null; S.q = ''; S.cat = 'all'; S.ph = null; dialTone(false);
      $('panel').hidden = true; $('phone').hidden = true; if ($('radiop')) $('radiop').hidden = true;
      render(); break;
    case 'close': S.phBook = undefined; S.view = null; $('panel').hidden = true; $('phone').hidden = true; if ($('radiop')) $('radiop').hidden = true; dialTone(false); if (S.ph) { clearTimeout(S.ph.timer); S.ph = null; } if (RP.on) { RP.on = false; $('repair').hidden = true; } break;
    case 'boot': if (m.lang) S.lang = m.lang; if (m.img) S.img = m.img; actx(); break;
    case 'toast': toast(m.msg, m.kind); break;
    case 'hint': { const h = $('hint'); if (!m.show) h.hidden = true; else { h.hidden = false; $('hint-k').textContent = m.key || 'ALT'; $('hint-t').textContent = m.text || ''; } break; }
    case 'aim': aimHud(m); break;
    case 'station': setStation(m.station || {}, m.now); if (window.tapeStation) tapeStation(); break;
    case 'radio': if (m.now) AU.skew = m.now - Date.now() / 1000; AU.mode = m.mode; AU.level = m.level || 0; AU.weak = !!m.weak; AU.master = m.master ?? AU.master; musicUpdate();
      if (window.tapeRadio) tapeRadio(m); break;
    case 'radioState': if (S.view === 'radio') { S.d = m.data || S.d; radioView(); } break;
    case 'radiochip': if (window.radioChip) radioChip(m); break;
    case 'livehud': if (m.show) liveHud(m); else { $('livehud').hidden = true; AU.liveOn = false; noiseUpdate(); } break;
    case 'onair': onAirHud(m.live); if (S.view === 'studio') stRefresh(); break;
    case 'onaircount': S.airN = m.n || 0; { const n = $('oa-n'); if (n) n.textContent = S.airN; const n2 = $('stN'); if (n2) n2.textContent = S.airN; } break;
    case 'chime': chime(); break;
    case 'deck': DK.d = m.deck || null; DK.mine = !!m.mine; if (m.master != null) DK.master = m.master; if (m.now) DK.skew = m.now - Date.now() / 1000; deckUpdate();
      if (S.view === 'studio' && S.d && S.d.mine && m.deck) { S.d.deck = m.deck; studioView(); } break;
    case 'decklvl': DK.lvl = m.level || 0; deckUpdate(); break;
    case 'progpost': PP.lvl = m.level || 0; if (m.master != null) PP.master = m.master; progPostUpdate(); break;
    case 'ring': AU.ring = m.level || 0; AU.back = !!m.back; break;
    case 'callhud': callHud(m.call, m.now); break;
  }
});
