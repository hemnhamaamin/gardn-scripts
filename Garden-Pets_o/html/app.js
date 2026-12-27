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
/* ==========================================================================
   Garden Studios · Garden Pets · telas separadas
   loja (adotar · loja · vender) · ficha dos pets · adestramento · roda · veterinário · mestre · bolsa · HUD
   ========================================================================== */
'use strict';
const IN_GAME = typeof window.GetParentResourceName === 'function';
const RES = IN_GAME ? window.GetParentResourceName() : 'Garden-Pets';
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const esc = (v) => String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

/* ------------------------------------------------------------------ textos */
const I18N = {
  pt: {
    shop: 'Loja de Pets', shop_s: 'Adote um companheiro, compre o que ele precisa e venda o que ele achar.', t_adopt: 'Adotar', t_items: 'Loja', t_sell: 'Vender achados',
    all: 'Todos', k_dog: 'Cães', k_cat: 'Gatos', k_wild: 'Selvagens', k_farm: 'Fazenda', k_critter: 'Bichinhos', k_bird: 'Pássaros',
    rot: 'Os raros trocam em', season: 'Estação', all_year: 'O ano todo', out_season: 'Fora de estação', sold_out: 'Esgotado', not_now: 'Não apareceu nesta rotação', left: 'restam',
    coat: 'Pelagem', random: 'Sorte', gender: 'Sexo', male: 'Macho', female: 'Fêmea', name: 'Nome', name_ph: 'Dê um nome', adopt: 'Adotar', preview: 'Ver de perto', abilities: 'Habilidades',
    yours: 'Seus pets', buy: 'Comprar', sell: 'Vender', sell_all: 'Vender tudo', have: 'tem', free: 'grátis', nothing_sell: 'Nada para vender. Os achados da caça ao tesouro aparecem aqui.',
    pets: 'Meus Pets', pets_s: 'A ficha de cada companheiro: necessidades, truques, cuidados e opções.', no_pets: 'Você ainda não tem pets. Adote um na Loja de Pets.',
    t_status: 'Ficha', t_tricks: 'Truques', t_care: 'Cuidar', t_opts: 'Opções',
    level: 'Nível', lv: 'nv', xp: 'XP', age: 'Idade', days: 'dias', size: 'Tamanho', adult: 'adulto', mood: 'Humor', health: 'Vida',
    n_hunger: 'Fome', n_thirst: 'Sede', n_fun: 'Diversão', n_clean: 'Limpeza', n_energy: 'Energia',
    traits: 'Personalidade', traits_hidden: 'O veterinário revela o resto da personalidade (Ficha completa).', out: 'Com você', home: 'Em casa', caged: 'Na gaiola', fainted: 'Desmaiado', vaccinated: 'Vacinado',
    call: 'Chamar', store: 'Guardar', train: 'Treinar', do: 'Fazer', learned: 'Aprendido', locked: 'Nível', learn_s: 'Treine com petiscos. Cada sessão perfeita ensina um pedaço do truque.',
    c_pet: 'Carinho', c_feed: 'Ração', c_seed: 'Alpiste', c_water: 'Água', c_treat: 'Petisco', c_bone: 'Osso', c_brush: 'Escovar', c_soap: 'Banho', c_meds: 'Remédio', c_tonic: 'Reanimar',
    care_s: 'Use os itens perto do pet. Também dá para usar direto do inventário.',
    rename: 'Renomear', save: 'Salvar', gift: 'Doar para', gift_ph: 'ID do jogador', give: 'Doar', release: 'Soltar na natureza', release_s: 'O pet vai embora para sempre.', sure: 'Tem certeza?',
    stats: 'Feitos', st_fetch: 'Bolas buscadas', st_treasure: 'Tesouros', st_tricks: 'Truques feitos',
    can_fetch: 'Buscar a bola', can_dig: 'Caça ao tesouro', can_hunt: 'Caçar', can_guard: 'Proteger', can_track: 'Farejar rastro', can_shoulder: 'Ombro', can_cage: 'Gaiola', can_fly: 'Voar',
    wheel_hint: 'Escolha uma ação', w_call: 'Chamar', w_store: 'Guardar', w_follow: 'Seguir', w_stay: 'Ficar', w_sit: 'Sentar', w_rest: 'Deitar', w_fetch: 'Buscar', w_treasure: 'Tesouro', w_hunt: 'Caçar',
    w_track: 'Farejar rastro', w_sniff: 'Farejar pessoas', life_left: 'Dias de vida', days: 'dias', w_steal: 'Furtar', can_sniff: 'Farejar pessoas', can_steal: 'Furtar', w_fly: 'Voar', w_shoulder: 'Ombro', w_tricks: 'Truques', w_sheet: 'Ficha', w_train: 'Treinar', w_pet: 'Carinho', w_feed: 'Ração', back: 'Voltar', no_tricks: 'Nenhum truque aprendido ainda.',
    sh_title: 'Abrigo de Pets', sh_s: 'Entregue os pets que você resgatou da rua. Uma família vem buscar e você recebe quando ele for adotado.', sh_mine: 'Seus pets', sh_wait: 'Esperando família',
    sh_give: 'Entregar', sh_sure: 'Confirmar?', sh_reward: 'Recompensa', sh_stray: 'Da rua', sh_not: 'Só pets resgatados da rua', sh_none_wait: 'Ninguém esperando agora.', sh_arrive: 'família chega em',
    sh_seen: 'Viram pets de rua em', sh_seen_none: 'Ninguém viu pets de rua por aí agora.', sh_tip: 'Compre uma Coleira na Loja de Pets, ache um bicho largado, chegue andando (correr assusta) e segure ALT.', sh_care: 'Bem cuidado (comida, água, banho) rende mais.',
    sh_yours: 'seu', sh_empty: 'Você não tem pets para entregar.',
    fit_title: 'Ajustar no ombro', fit_s: 'Arraste os controles ou use W A S D · Q E (altura) · Z C (girar). SHIFT = fino.', fit_x: 'Lado (esq. / dir.)', fit_y: 'Frente / trás', fit_z: 'Altura', fit_rz: 'Girar', fit_rx: 'Inclinar', fit_ry: 'Deitar de lado',
    fit_cam: 'Câmera', fit_reset: 'Padrão', fit_cancel: 'Cancelar', fit_save: 'Salvar',
    sg_title: 'Conquistar', sg_s: 'Aperte <b>ESPAÇO</b> (ou clique) quando a patinha estiver no coração.', sg_btn: 'Estender a mão', sg_trust: 'Confiança', sg_fear: 'Paciência',
    sg_m0: 'Ele está desconfiado...', sg_m1: 'Cheirou sua mão.', sg_m2: 'Abanou o rabo!', sg_m3: 'Chegou mais pertinho...', sg_m4: 'Quase lá!', sg_m5: 'Ele confia em você!',
    sg_miss: 'Ele recuou e rosnou!', sg_win: 'Conquistado!', sg_name: 'Como ele vai se chamar?', sg_take: 'Levar pra casa', sg_fled: 'Ele fugiu assustado...', sg_fled_s: 'Ele vai aparecer em outro lugar mais tarde.', sg_home: 'Agora tem um lar!',
    tr_title: 'Adestramento', tr_s: 'Aperte a seta certa antes do tempo acabar.', tr_ready: 'Prepare-se...', tr_good: 'Muito bem!', tr_bad: 'Errou', tr_late: 'Tarde demais',
    tr_done: 'Sessão terminada', tr_score: 'Acertos', tr_close: 'Fechar', tr_keys: 'Setas ou W A S D',
    vet: 'Veterinário', vet_s: 'Consulta, vacina, banho e tosa. Pets desmaiados acordam aqui.', vet_job: 'Desconto de veterinário', choose_pet: 'Escolha o pet', service: 'Serviço',
    hud_lv: 'nv',
    master: 'Painel dos Pets', master_s: 'Pontos, espécies, loja, regras, regiões de animais e os pets de cada jogador.', points: 'Pontos', regions: 'Regiões',
    rg_hint: 'Região de animais: marque o centro, ajuste o raio (aparece desenhado no chão enquanto edita) e escolha os animais. Quando alguém chega perto, um jogador vira o anfitrião e os bichos nascem em rede: todo mundo vê os mesmos, sem duplicar.',
    rg_new: 'Nova região (aqui onde estou)', rg_name: 'Nome', rg_center: 'Centro', rg_place: 'Colocar centro (clique)', rg_here: 'Aqui onde estou', rg_radius: 'Raio', rg_animals: 'Animais',
    rg_add: 'Animal', rg_max: 'máx', rg_from: 'das', rg_to: 'às', rg_hours: 'vazio = o dia todo (hora do jogo)', rg_days: 'dias (nenhum = todos)', rg_save: 'Salvar região', rg_clear: 'Recriar animais',
    rg_del: 'Apagar região', rg_alive: 'vivos', rg_host: 'anfitrião', rg_none: 'Nenhuma região ainda.', rg_nopos: 'Sem centro', rg_needmodel: 'Coloque pelo menos um modelo.', rg_off: 'desligada',
    rg_dnames: ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'], species: 'Espécies', mshop: 'Loja', rules: 'Regras', players: 'Jogadores', log: 'Registro',
    new: 'Novo', move: 'Mover', tp: 'Ir', del: 'Apagar', none: 'Nada aqui.', label: 'Nome', model: 'Modelo', kind: 'Tipo', price: 'Preço', rarity: 'Raridade', coats: 'Pelagens', on: 'Ligado',
    reset: 'Padrão', newsp: 'Nova espécie com o modelo', add: 'Adicionar', sellp: 'Compra de volta', needs: 'Necessidades (por hora)', n_out: 'fora', n_home: 'em casa',
    lim_owned: 'Pets por personagem', lim_out: 'Pets fora juntos', lim_places: 'Objetos colocados', grow_h: 'Horas até adulto', faint_m: 'Minutos desmaiado', rot_h: 'Horas da rotação', treas_cd: 'Recarga do tesouro (min)',
    vet_prices: 'Preços do veterinário', reset_all: 'Voltar tudo ao padrão', give_pet: 'Dar pet', heal: 'Curar', lvset: 'Nível', alltricks: 'Todos os truques', db: 'Banco',
    pv_back: 'Voltar', pv_rot: 'Girar', pv_zoom: 'Zoom', pv_keys: '← → girar · ↑ ↓ zoom · ESC volta', bag: 'Bolsa', use: 'Usar', lvup: 'Subiu de nível', tr_hot: 'Quente!', tr_warm: 'Morno', tr_cold: 'Frio', treasure: 'Caça ao tesouro',
  },
  en: {
    shop: 'Pet Shop', shop_s: 'Adopt a companion, buy what it needs and sell what it finds.', t_adopt: 'Adopt', t_items: 'Shop', t_sell: 'Sell finds',
    all: 'All', k_dog: 'Dogs', k_cat: 'Cats', k_wild: 'Wild', k_farm: 'Farm', k_critter: 'Critters', k_bird: 'Birds',
    rot: 'Rares rotate in', season: 'Season', all_year: 'All year', out_season: 'Out of season', sold_out: 'Sold out', not_now: 'Not in this rotation', left: 'left',
    coat: 'Coat', random: 'Luck', gender: 'Sex', male: 'Male', female: 'Female', name: 'Name', name_ph: 'Give it a name', adopt: 'Adopt', preview: 'Look closer', abilities: 'Abilities',
    yours: 'Your pets', buy: 'Buy', sell: 'Sell', sell_all: 'Sell all', have: 'have', free: 'free', nothing_sell: 'Nothing to sell. Treasure hunt finds show up here.',
    pets: 'My Pets', pets_s: 'Each companion record: needs, tricks, care and options.', no_pets: 'You have no pets yet. Adopt one at the Pet Shop.',
    t_status: 'Record', t_tricks: 'Tricks', t_care: 'Care', t_opts: 'Options',
    level: 'Level', lv: 'lv', xp: 'XP', age: 'Age', days: 'days', size: 'Size', adult: 'adult', mood: 'Mood', health: 'Health',
    n_hunger: 'Hunger', n_thirst: 'Thirst', n_fun: 'Fun', n_clean: 'Clean', n_energy: 'Energy',
    traits: 'Personality', traits_hidden: 'The vet reveals the rest of the personality (Full record).', out: 'With you', home: 'At home', caged: 'In the cage', fainted: 'Fainted', vaccinated: 'Vaccinated',
    call: 'Call', store: 'Store', train: 'Train', do: 'Do it', learned: 'Learned', locked: 'Level', learn_s: 'Train with treats. Each perfect session teaches a piece of the trick.',
    c_pet: 'Pet', c_feed: 'Food', c_seed: 'Birdseed', c_water: 'Water', c_treat: 'Treat', c_bone: 'Bone', c_brush: 'Brush', c_soap: 'Bath', c_meds: 'Medicine', c_tonic: 'Revive',
    care_s: 'Use the items near the pet. You can also use them straight from the inventory.',
    rename: 'Rename', save: 'Save', gift: 'Give to', gift_ph: 'Player ID', give: 'Give', release: 'Release to the wild', release_s: 'The pet leaves forever.', sure: 'Are you sure?',
    stats: 'Deeds', st_fetch: 'Balls fetched', st_treasure: 'Treasures', st_tricks: 'Tricks done',
    can_fetch: 'Fetch', can_dig: 'Treasure hunt', can_hunt: 'Hunt', can_guard: 'Guard', can_track: 'Track', can_shoulder: 'Shoulder', can_cage: 'Cage', can_fly: 'Fly',
    wheel_hint: 'Pick an action', w_call: 'Call', w_store: 'Store', w_follow: 'Follow', w_stay: 'Stay', w_sit: 'Sit', w_rest: 'Lie down', w_fetch: 'Fetch', w_treasure: 'Treasure', w_hunt: 'Hunt',
    w_track: 'Track', w_sniff: 'Sniff people', life_left: 'Days left', days: 'days', w_steal: 'Steal', can_sniff: 'Sniff people', can_steal: 'Steal', w_fly: 'Fly', w_shoulder: 'Shoulder', w_tricks: 'Tricks', w_sheet: 'Record', w_train: 'Train', w_pet: 'Pet', w_feed: 'Food', back: 'Back', no_tricks: 'No tricks learned yet.',
    sh_title: 'Pet Shelter', sh_s: 'Hand in the pets you rescued from the street. A family comes to pick them up and you get paid when they are adopted.', sh_mine: 'Your pets', sh_wait: 'Waiting for a family',
    sh_give: 'Hand in', sh_sure: 'Confirm?', sh_reward: 'Reward', sh_stray: 'Stray', sh_not: 'Rescued strays only', sh_none_wait: 'Nobody waiting right now.', sh_arrive: 'family arrives in',
    sh_seen: 'Strays were seen in', sh_seen_none: 'Nobody has seen strays around right now.', sh_tip: 'Buy a Collar at the Pet Shop, find a stray, walk up (running scares it) and hold ALT.', sh_care: 'Well cared for (food, water, bath) pays more.',
    sh_yours: 'yours', sh_empty: 'You have no pets to hand in.',
    fit_title: 'Adjust on shoulder', fit_s: 'Drag the sliders or use W A S D · Q E (height) · Z C (rotate). SHIFT = fine.', fit_x: 'Side (left / right)', fit_y: 'Front / back', fit_z: 'Height', fit_rz: 'Rotate', fit_rx: 'Tilt', fit_ry: 'Lie on side',
    fit_cam: 'Camera', fit_reset: 'Default', fit_cancel: 'Cancel', fit_save: 'Save',
    sg_title: 'Win it over', sg_s: 'Press <b>SPACE</b> (or click) when the paw is on the heart.', sg_btn: 'Reach out', sg_trust: 'Trust', sg_fear: 'Patience',
    sg_m0: 'It is wary...', sg_m1: 'It sniffed your hand.', sg_m2: 'It wagged its tail!', sg_m3: 'It came a little closer...', sg_m4: 'Almost there!', sg_m5: 'It trusts you!',
    sg_miss: 'It backed off and growled!', sg_win: 'Won over!', sg_name: 'What will its name be?', sg_take: 'Take it home', sg_fled: 'It ran away scared...', sg_fled_s: 'It will show up somewhere else later.', sg_home: 'It has a home now!',
    tr_title: 'Training', tr_s: 'Press the right arrow before time runs out.', tr_ready: 'Get ready...', tr_good: 'Good boy!', tr_bad: 'Wrong', tr_late: 'Too late',
    tr_done: 'Session over', tr_score: 'Hits', tr_close: 'Close', tr_keys: 'Arrows or W A S D',
    vet: 'Veterinarian', vet_s: 'Checkups, vaccines, bath and grooming. Fainted pets wake up here.', vet_job: 'Vet discount', choose_pet: 'Choose the pet', service: 'Service',
    hud_lv: 'lv',
    master: 'Pets Panel', master_s: 'Spots, species, shop, rules, animal regions and every player pets.', points: 'Spots', regions: 'Regions',
    rg_hint: 'Animal region: mark the center, set the radius (drawn on the ground while you edit) and pick the animals. When someone gets close, one player becomes the host and the animals spawn networked: everyone sees the same ones, no duplicates.',
    rg_new: 'New region (where I stand)', rg_name: 'Name', rg_center: 'Center', rg_place: 'Place center (click)', rg_here: 'Where I stand', rg_radius: 'Radius', rg_animals: 'Animals',
    rg_add: 'Animal', rg_max: 'max', rg_from: 'from', rg_to: 'to', rg_hours: 'empty = all day (game time)', rg_days: 'days (none = every day)', rg_save: 'Save region', rg_clear: 'Respawn animals',
    rg_del: 'Delete region', rg_alive: 'alive', rg_host: 'host', rg_none: 'No regions yet.', rg_nopos: 'No center', rg_needmodel: 'Add at least one model.', rg_off: 'off',
    rg_dnames: ['S', 'M', 'T', 'W', 'T', 'F', 'S'], species: 'Species', mshop: 'Shop', rules: 'Rules', players: 'Players', log: 'Log',
    new: 'New', move: 'Move', tp: 'Go', del: 'Delete', none: 'Nothing here.', label: 'Name', model: 'Model', kind: 'Kind', price: 'Price', rarity: 'Rarity', coats: 'Coats', on: 'On',
    reset: 'Default', newsp: 'New species with model', add: 'Add', sellp: 'Buy-back', needs: 'Needs (per hour)', n_out: 'out', n_home: 'home',
    lim_owned: 'Pets per character', lim_out: 'Pets out together', lim_places: 'Placed objects', grow_h: 'Hours to adult', faint_m: 'Fainted minutes', rot_h: 'Rotation hours', treas_cd: 'Treasure cooldown (min)',
    vet_prices: 'Vet prices', reset_all: 'Reset everything', give_pet: 'Give pet', heal: 'Heal', lvset: 'Level', alltricks: 'All tricks', db: 'Database',
    pv_back: 'Back', pv_rot: 'Rotate', pv_zoom: 'Zoom', pv_keys: '← → rotate · ↑ ↓ zoom · ESC back', bag: 'Satchel', use: 'Use', lvup: 'Level up', tr_hot: 'Hot!', tr_warm: 'Warm', tr_cold: 'Cold', treasure: 'Treasure hunt',
  },
};
let LANG = 'pt';
const T = (k) => (I18N[LANG] && I18N[LANG][k] !== undefined ? I18N[LANG][k] : I18N.pt[k] ?? k);

/* ------------------------------------------------------------------ ícones / icons */
const paw = (x, y, s) => `<g transform="translate(${x} ${y}) scale(${s})"><ellipse cx="0" cy="3" rx="3.4" ry="2.9"/><circle cx="-4.2" cy="-1.6" r="1.4"/><circle cx="-1.5" cy="-4.4" r="1.4"/><circle cx="1.5" cy="-4.4" r="1.4"/><circle cx="4.2" cy="-1.6" r="1.4"/></g>`;
const IC = {
  paw: `<svg viewBox="0 0 24 24">${paw(12, 13, 1.5)}</svg>`,
  shop: '<svg viewBox="0 0 24 24"><path d="M4 9l1.5-5h13L20 9M4 9h16v11H4zM4 9c0 1.7 1.3 3 3 3s3-1.3 3-3c0 1.7 1.3 3 3 3s3-1.3 3-3c0 1.7 1.3 3 3 3"/><path d="M10 20v-5h4v5"/></svg>',
  vet: '<svg viewBox="0 0 24 24"><rect x="4" y="6" width="16" height="14" rx="2"/><path d="M9 6V4h6v2M12 10v6M9 13h6"/></svg>',
  master: '<svg viewBox="0 0 24 24"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/></svg>',
  x: '<svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg>',
  plus: '<svg viewBox="0 0 24 24"><path d="M12 5v14M5 12h14"/></svg>',
  trash: '<svg viewBox="0 0 24 24"><path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/></svg>',
  move: '<svg viewBox="0 0 24 24"><path d="M12 3v18M3 12h18M12 3l-3 3M12 3l3 3M12 21l-3-3M12 21l3-3M3 12l3-3M3 12l3 3M21 12l-3-3M21 12l-3 3"/></svg>',
  pin: '<svg viewBox="0 0 24 24"><path d="M12 21s-6-5.5-6-11a6 6 0 0 1 12 0c0 5.5-6 11-6 11z"/><circle cx="12" cy="10" r="2"/></svg>',
  save: '<svg viewBox="0 0 24 24"><path d="M5 12l5 5L20 7"/></svg>',
  info: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M12 8h.01M11 12h1v5h1"/></svg>',
  lock: '<svg viewBox="0 0 24 24"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>',
  clock: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>',
  heart: '<svg viewBox="0 0 24 24"><path d="M12 20s-7-4.4-7-9.5A3.8 3.8 0 0 1 12 8a3.8 3.8 0 0 1 7 2.5C19 15.6 12 20 12 20z"/></svg>',
  eye: '<svg viewBox="0 0 24 24"><path d="M2 12s3.5-6 10-6 10 6 10 6-3.5 6-10 6S2 12 2 12z"/><circle cx="12" cy="12" r="2.8"/></svg>',
  whistle: '<svg viewBox="0 0 24 24"><path d="M3 11h9a5 5 0 1 1-5 5V11M12 11V7h5"/><circle cx="12" cy="16" r="1.4"/></svg>',
  home: '<svg viewBox="0 0 24 24"><path d="M3 11l9-7 9 7M5 10v10h14V10"/></svg>',
  sit: '<svg viewBox="0 0 24 24"><path d="M6 20v-5l4-3V6M10 12h6l2 8M14 6a2 2 0 1 0 0-.01"/></svg>',
  rest: '<svg viewBox="0 0 24 24"><path d="M3 18h18M5 18v-4h9l3-3h3v7M8 11a2 2 0 1 0 0-.01"/></svg>',
  stay: '<svg viewBox="0 0 24 24"><path d="M7 12V6.5a1.5 1.5 0 0 1 3 0V11M10 11V5a1.5 1.5 0 0 1 3 0v6M13 11V6a1.5 1.5 0 0 1 3 0v6M16 12V8.5a1.5 1.5 0 0 1 3 0V14c0 4-3 7-7 7s-6-2.5-7-5l-1.5-3.2a1.4 1.4 0 0 1 2.4-1.4L7 13"/></svg>',
  follow: '<svg viewBox="0 0 24 24"><path d="M5 12h12M13 6l6 6-6 6"/></svg>',
  ball: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/><path d="M5 9c4 1 10 1 14 0M5 15c4-1 10-1 14 0"/></svg>',
  dig: '<svg viewBox="0 0 24 24"><path d="M4 20h16M7 20c0-3 2-5 5-5s5 2 5 5M12 15V4M9 7l3-3 3 3"/></svg>',
  chest: '<svg viewBox="0 0 24 24"><path d="M4 10a3 3 0 0 1 3-3h10a3 3 0 0 1 3 3v9H4zM4 12h16M11 12v3h2v-3"/></svg>',
  hunt: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="7"/><circle cx="12" cy="12" r="2.5"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/></svg>',
  nose: '<svg viewBox="0 0 24 24"><path d="M4 14c2-4 6-6 10-6 3 0 6 2 6 5s-3 4-5 4H9"/><circle cx="17" cy="12" r="1"/><path d="M3 19c2-1 4-1 6 0"/></svg>',
  wing: '<svg viewBox="0 0 24 24"><path d="M3 15c5-1 9-4 11-10 2 5 3 9 7 12-6 1-12 1-18-2z"/><path d="M8 13c2-1 4-3 5-6"/></svg>',
  shoulder: '<svg viewBox="0 0 24 24"><path d="M4 21v-3a5 5 0 0 1 5-5h6a5 5 0 0 1 5 5v3"/><circle cx="12" cy="6" r="3"/><path d="M17 10c1-2 3-2 4-1-1 0-2 1-2 2"/></svg>',
  star: '<svg viewBox="0 0 24 24"><path d="M12 3l2.6 5.6 6 .7-4.5 4.1 1.2 6L12 16.4 6.7 19.4l1.2-6L3.4 9.3l6-.7z"/></svg>',
  book: '<svg viewBox="0 0 24 24"><path d="M4 5a2 2 0 0 1 2-2h13v16H6a2 2 0 0 0-2 2z"/><path d="M4 19V5"/></svg>',
  food: '<svg viewBox="0 0 24 24"><path d="M3 14h18l-2 6H5zM7 14c0-3 2-5 5-5s5 2 5 5"/></svg>',
  drop: '<svg viewBox="0 0 24 24"><path d="M12 3s-6 7-6 11a6 6 0 0 0 12 0c0-4-6-11-6-11z"/></svg>',
  smile: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M8 14c2 2.5 6 2.5 8 0M9 9.5h.01M15 9.5h.01"/></svg>',
  sparkle: '<svg viewBox="0 0 24 24"><path d="M12 3l1.6 4.4L18 9l-4.4 1.6L12 15l-1.6-4.4L6 9l4.4-1.6z"/><path d="M18 15l.8 2.2L21 18l-2.2.8L18 21l-.8-2.2L15 18l2.2-.8z"/></svg>',
  bolt: '<svg viewBox="0 0 24 24"><path d="M13 2L4 14h7l-1 8 9-12h-7z"/></svg>',
  cross: '<svg viewBox="0 0 24 24"><path d="M9 3h6v6h6v6h-6v6H9v-6H3V9h6z"/></svg>',
  brush: '<svg viewBox="0 0 24 24"><rect x="4" y="11" width="16" height="5" rx="2"/><path d="M6 16v4M9 16v4M12 16v4M15 16v4M18 16v4M10 11V5h4v6"/></svg>',
  gift: '<svg viewBox="0 0 24 24"><rect x="3" y="9" width="18" height="12" rx="2"/><path d="M3 13h18M12 9v12M12 9c-2-4-6-4-6-1s6 1 6 1 6 2 6-1-4-3-6 1"/></svg>',
  arrow: '<svg viewBox="0 0 24 24"><path d="M12 19V5M5 12l7-7 7 7"/></svg>',
  bag: '<svg viewBox="0 0 24 24"><path d="M6 8h12l-1 13H7z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/></svg>',
  coin: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/><path d="M14.5 9.5c-.5-1-1.5-1.5-2.5-1.5-1.5 0-2.5.8-2.5 2s1 1.7 2.5 2 2.5.8 2.5 2-1 2-2.5 2c-1 0-2-.5-2.5-1.5M12 6.5V8M12 16v1.5"/></svg>',
};
const KINDI = {
  dog: '<svg viewBox="0 0 24 24"><path d="M5 5c-1 0-2 2-2 4l2 2V8M19 5c1 0 2 2 2 4l-2 2V8"/><path d="M5 8c0-2 3-4 7-4s7 2 7 4v5c0 4-3 7-7 7s-7-3-7-7z"/><path d="M9.5 11h.01M14.5 11h.01M10.5 15h3l-1.5 1.5z"/></svg>',
  cat: '<svg viewBox="0 0 24 24"><path d="M5 4l3 4h8l3-4v9a7 7 0 0 1-14 0z"/><path d="M9.5 12h.01M14.5 12h.01M11 15.5l1 1 1-1M3 14h4M3 17h4M17 14h4M17 17h4"/></svg>',
  fox: '<svg viewBox="0 0 24 24"><path d="M3 4l5 6h8l5-6-2 8-7 8-7-8z"/><path d="M9.5 12.5h.01M14.5 12.5h.01"/></svg>',
  wolf: '<svg viewBox="0 0 24 24"><path d="M4 4l4 5h8l4-5-1 9-3 4-4 3-4-3-3-4z"/><path d="M9.5 12.5h.01M14.5 12.5h.01M11 16l1 1 1-1"/></svg>',
  pig: '<svg viewBox="0 0 24 24"><path d="M5 6l2 3M19 6l-2 3"/><ellipse cx="12" cy="13" rx="8" ry="7"/><ellipse cx="12" cy="15" rx="3" ry="2.2"/><path d="M11 15h.01M13 15h.01M8.5 11h.01M15.5 11h.01"/></svg>',
  goat: '<svg viewBox="0 0 24 24"><path d="M8 7C6 5 6 3 7 2M16 7c2-2 2-4 1-5M4 9l4 1M20 9l-4 1"/><path d="M8 8h8l-1 8-3 5-3-5z"/><path d="M10 12h.01M14 12h.01"/></svg>',
  poultry: '<svg viewBox="0 0 24 24"><path d="M9 6c0-2 1-3 3-3 0 1 1 1 2 0 1 1 1 2 0 3"/><path d="M8 8c-2 0-3 1-4 2l3 1c-1 5 2 9 7 9s7-3 7-7c-2 1-4 0-5-2-1-2-2-3-4-3z"/><path d="M8 20v2M12 20v2"/></svg>',
  critter: '<svg viewBox="0 0 24 24"><path d="M15 6c3 0 5 3 5 7 0 5-4 8-8 8s-7-2-7-5c0-2 2-3 4-3"/><path d="M9 13c-3 0-5-2-5-5 0-2 2-4 4-4s3 2 3 4"/><path d="M7 7h.01"/></svg>',
  bird: '<svg viewBox="0 0 24 24"><path d="M16 7a3 3 0 1 0-6 1c-3 1-6 4-6 8 3 0 6-1 8-3l3 7 1-6c2-1 3-3 3-5l2-1-2-1c0-.5-1.5-1-3 0z"/><path d="M14 7h.01"/></svg>',
};
const CANI = { sniff: IC.nose, steal: IC.paw || IC.hunt, fetch: IC.ball, dig: IC.chest, hunt: IC.hunt, guard: IC.master, track: IC.nose, shoulder: IC.shoulder, cage: IC.home, fly: IC.wing };
const NEEDI = { hunger: IC.food, thirst: IC.drop, fun: IC.smile, clean: IC.sparkle, energy: IC.bolt };
const NEEDS = ['hunger', 'thirst', 'fun', 'clean', 'energy'];
const CAT = { dog: 'dog', cat: 'cat', fox: 'wild', wolf: 'wild', pig: 'farm', goat: 'farm', poultry: 'farm', critter: 'critter', bird: 'bird' };

/* ------------------------------------------------------------------ estado */
const S = { view: null, d: null, tab: 'adopt', cat: 'all', pick: null, coat: 0, gender: '', pname: '', ptab: 'status', sel: null, atab: 'points', open: null, wsub: null, hover: null, wpet: null, vsel: null, game: null, sure: null };

async function post(name, data) {
  if (!IN_GAME) return MOCK(name, data || {});
  try {
    const r = await fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(data || {}) });
    return await r.json();
  } catch (e) { return { ok: false }; }
}
const act = (name, data) => post('act', { name, data: data || {} });
const keep = (r) => { if (r && r.ok && r.items) { S.d = Object.assign(S.d || {}, r); } return r; };

const it = (n) => (S.d && S.d.items && S.d.items[n]) || { label: n };
const cnt = (n) => (S.d && S.d.counts && S.d.counts[n]) || 0;
// 26/11: mesmos ícones do inventário (rsg-inventory); se faltar lá, usa o da pasta do script
const INV_IMG = 'nui://rsg-inventory/html/images/';
const img = (n) => `<img src="${INV_IMG}${esc(n)}.png" alt="" onerror="if(!this.dataset.f){this.dataset.f=1;this.src='img/items/${esc(n)}.png'}else{this.onerror=null;this.src='img/items/_none.png'}">`;
const money = (v) => (S.d && S.d.framework === 'standalone' ? T('free') : '$' + Number(v || 0).toFixed(2).replace(/\.00$/, ''));
const fmtS = (s) => { s = Math.max(0, Math.floor(s || 0)); const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60); return h ? `${h}h ${m}min` : m ? `${m}:${String(s % 60).padStart(2, '0')}` : `${s}s`; };
const roman = (n) => ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII'][n] || String(n);
const kindI = (k) => KINDI[k] || IC.paw;
const bar = (v, cls) => `<div class="nbar ${cls || ''}"><i style="width:${Math.max(0, Math.min(100, Math.round(v || 0)))}%" class="${(v || 0) < 25 ? 'low' : ''}"></i></div>`;

function head(title, sub, icon, extra) {
  return `<div class="head"><span class="sticker">${icon || IC.paw}</span><div class="tt"><h1>${esc(title)}</h1><p>${esc(sub || '')}</p></div>${extra || ''}
    <button class="hb" data-a="lang">${LANG.toUpperCase()}</button><button class="hb x" data-a="close">${IC.x}</button></div>`;
}
function panel(cls, html) { const p = $('#panel'); p.className = 'panel ' + (cls || ''); p.innerHTML = html; p.hidden = false; }

/* ------------------------------------------------------------------ abrir / fechar */
function open(m) {
  LANG = m.lang || LANG;
  S.view = m.view; S.d = m.data || {}; S.sure = null; S.wsub = null; S.hover = null;
  if (m.view === 'shop') { S.tab = 'adopt'; S.pick = null; }
  if (m.view === 'pet') { S.sel = S.d.focus || S.sel; S.ptab = S.d.tab || 'status'; }
  if (m.view === 'wheel') { S.wpet = S.d.focus; }
  if (m.view === 'vet') { S.vsel = null; }
  if (m.view === 'admin') S.cfg = null;
  render();
  SFX.play('open', 0.35);
}
function close() {
  if (S.pv) { S.pv = null; $('#pv').hidden = true; }
  if (S.game) endTrain(true);
  $('#panel').hidden = true; $('#wheel').hidden = true; S.view = null; post('close');
}
function render() {
  if (S.view === 'wheel') { $('#panel').hidden = true; return vWheel(); }
  $('#wheel').hidden = true;
  const fn = { shop: vShop, pet: vPet, vet: vVet, admin: vAdmin, bag: vBag, shelter: vShelter }[S.view];
  if (fn) fn();
}

/* ------------------------------------------------------------------ loja de pets / pet shop */
const qty = {};
function petMeta(c) {
  return `<span class="rar" style="--rc:${esc(c.color || '#9ca1a8')}">${esc(c.rarityLabel || '')}</span>${c.seasonLabel ? `<span class="tag">${esc(c.seasonLabel)}</span>` : ''}`;
}
function vShop() {
  const d = S.d;
  const tabs = ['adopt', 'items', 'sell'].map((k) => `<button class="tab ${S.tab === k ? 'on' : ''}" data-stab="${k}">${T('t_' + k)}</button>`).join('');
  const extra = `<span class="chip"><b>${esc(d.seasonLabel || '')}</b></span>`;
  let body = '';
  if (S.tab === 'adopt') {
    const cats = ['all', 'dog', 'cat', 'wild', 'farm', 'critter', 'bird'];
    const chips = cats.map((c) => `<button class="fchip ${S.cat === c ? 'on' : ''}" data-cat="${c}">${c === 'all' ? T('all') : T('k_' + c)}</button>`).join('');
    const list = (d.catalog || []).filter((c) => S.cat === 'all' || CAT[c.kind] === S.cat);
    list.sort((a, b) => (b.avail - a.avail) || a.price - b.price);
    if (!S.pick || !list.find((c) => c.id === S.pick)) S.pick = (list.find((c) => c.avail) || list[0] || {}).id;
    const cards = list.map((c) => `<button class="pcard2 ${c.id === S.pick ? 'on' : ''} ${c.avail ? '' : 'off'}" data-pick="${c.id}" style="--rc:${esc(c.color)}">
      <span class="pc-ic">${kindI(c.kind)}</span><b>${esc(c.label)}</b><small>${c.avail ? money(c.price) : (c.stock === 0 ? T('sold_out') : !c.inSeason ? T('out_season') : T('not_now'))}</small>
      <i class="rdot"></i>${c.stock != null && c.avail ? `<em>${c.stock}</em>` : ''}</button>`).join('');
    const c = list.find((x) => x.id === S.pick);
    let det = `<div class="sm muted">${T('none')}</div>`;
    if (c) {
      if (S.coat > c.coats) S.coat = 0;
      const coats = `<button class="pill2 ${!S.coat ? 'on' : ''}" data-coat="0">${T('random')}</button>` + Array.from({ length: c.coats }, (_, i) => `<button class="pill2 ${S.coat === i + 1 ? 'on' : ''}" data-coat="${i + 1}">${roman(i + 1)}</button>`).join('');
      const can = Object.keys(c.can || {}).filter((k) => c.can[k]).map((k) => `<span class="cani" title="${esc(T('can_' + k))}">${CANI[k] || ''}<b>${T('can_' + k)}</b></span>`).join('') || '<span class="sm muted">—</span>';
      det = `<div class="hero"><div class="big kindbig" style="--rc:${esc(c.color)}">${kindI(c.kind)}</div><div><div class="tags">${petMeta(c)}</div><h2>${esc(c.label)}</h2><p>${esc(c.lore)}</p></div></div>
        <h3>${T('abilities')}</h3><div class="canis">${can}</div>
        <h3>${T('coat')}</h3><div class="btns">${coats}<button class="btn sm g" data-preview="${c.id}">${IC.eye}${T('preview')}</button></div>
        <h3>${T('gender')}</h3><div class="btns"><button class="pill2 ${!S.gender ? 'on' : ''}" data-gender="">${T('random')}</button><button class="pill2 ${S.gender === 'm' ? 'on' : ''}" data-gender="m">♂ ${T('male')}</button><button class="pill2 ${S.gender === 'f' ? 'on' : ''}" data-gender="f">♀ ${T('female')}</button></div>
        <h3>${T('name')}</h3><div class="btns"><input class="inp" id="pName" maxlength="20" placeholder="${T('name_ph')}" value="${esc(S.pname)}" style="width:16rem"><span class="price">${money(c.price)}</span>
          <button class="btn" data-adopt="${c.id}" ${c.avail && (d.pets || []).length < d.maxOwned ? '' : 'disabled'}>${IC.heart}${T('adopt')}</button></div>
        <div class="sm muted">${T('yours')}: ${(d.pets || []).length}/${d.maxOwned}</div>`;
    }
    body = `<div class="btns">${chips}<span class="grow"></span><span class="chip">${IC.clock}${T('rot')} <b>${fmtS(d.rotateIn)}</b></span></div>
      <div class="cols" style="grid-template-columns:1fr 24rem"><div class="col"><div class="cards">${cards}</div></div><div class="col">${det}</div></div>`;
  } else if (S.tab === 'items') {
    body = `<div class="col" style="max-height:60vh">${(d.shop || []).map((s) => { const q = qty[s.name] || 1; return `<div class="srow">${img(s.name)}<div class="tx"><b>${esc(it(s.name).label)}</b><small>${esc(it(s.name).lore || '')} · ${T('have')} ${cnt(s.name)}</small></div>
      <div class="qty"><button data-q="${s.name}" data-d="-1">−</button><span>${q}</span><button data-q="${s.name}" data-d="1">+</button></div>
      <span class="price">${money(s.price * q)}</span><button class="btn sm" data-buy="${s.name}">${T('buy')}</button></div>`; }).join('')}</div>`;
  } else {
    const rows = (d.sell || []).filter((s) => cnt(s.name) > 0);
    body = `<div class="col" style="max-height:60vh">${rows.length ? rows.map((s) => `<div class="srow">${img(s.name)}<div class="tx"><b>${esc(it(s.name).label)}</b><small>${T('have')} ${cnt(s.name)} · ${money(s.sell)}</small></div>
      <span class="price">${money(s.sell * cnt(s.name))}</span><button class="btn sm" data-sell="${s.name}">${T('sell_all')}</button></div>`).join('') : `<div class="note">${IC.info}<span>${T('nothing_sell')}</span></div>`}</div>`;
  }
  panel('w72a', head(T('shop'), T('shop_s'), IC.shop, extra) + `<div class="tabs">${tabs}<span class="grow"></span><button class="tab" data-go="pet">${IC.paw}${T('pets')}</button></div>${body}`);
}

/* ------------------------------------------------------------------ ficha dos pets / pet records */
function petRow(p, selId, attr) {
  const st = p.fainted ? `<span class="tag red">${T('fainted')}</span>` : p.out ? `<span class="tag cy">${T('out')}</span>` : p.caged ? `<span class="tag">${T('caged')}</span>` : `<span class="tag">${T('home')}</span>`;
  return `<button class="row ${p.id === (selId === undefined ? S.sel : selId) ? 'on' : ''}" data-${attr || 'sel'}="${p.id}"><span class="ic kic">${kindI(p.kind)}</span><span class="tx"><b>${esc(p.name)}</b><small>${esc(p.label)} · ${T('lv')}${p.level}</small></span>${st}</button>`;
}
function vPet() {
  const d = S.d, list = d.pets || [];
  if (!list.length) { panel('w44', head(T('pets'), T('pets_s'), IC.paw) + `<div class="note">${IC.info}<span>${T('no_pets')}</span></div>`); return; }
  if (!S.sel || !list.find((p) => p.id === S.sel)) S.sel = list[0].id;
  const p = list.find((x) => x.id === S.sel);
  const tabs = ['status', 'tricks', 'care', 'opts'].map((k) => `<button class="tab ${S.ptab === k ? 'on' : ''}" data-ptab="${k}">${T('t_' + k)}</button>`).join('');
  const pct = p.lvTo ? Math.round(((p.xp - p.lvFrom) / (p.lvTo - p.lvFrom)) * 100) : 100;
  const main = p.fainted ? '' : p.out ? `<button class="btn g sm" data-pact="store">${IC.home}${T('store')}</button>` : `<button class="btn sm" data-pact="call">${IC.whistle}${T('call')}</button>`;
  let page = '';
  if (S.ptab === 'status') {
    const needs = NEEDS.map((k) => `<div class="need"><span class="ni">${NEEDI[k]}</span><div class="grow"><small>${T('n_' + k)}</small>${bar(p.needs[k])}</div><b>${Math.round(p.needs[k] || 0)}</b></div>`).join('');
    const life = p.lifeLeft != null ? `<div class="need"><span class="ni">${IC.heart || ''}</span><div class="grow"><small>${T('life_left')}</small></div><b>${p.lifeLeft} ${T('days')}</b></div>` : '';
    const can = Object.keys(p.can || {}).map((k) => `<span class="cani ${p.can[k].ok ? '' : 'off'}">${CANI[k] || ''}<b>${T('can_' + k)}</b>${p.can[k].ok ? '' : `<i>${T('lv')}${p.can[k].level}</i>`}</span>`).join('') || '<span class="sm muted">—</span>';
    const st = p.stats || {};
    page = `<div class="needs2">${life}${needs}<div class="need"><span class="ni hp">${IC.cross}</span><div class="grow"><small>${T('health')}</small>${bar(p.health, 'hp')}</div><b>${p.health}</b></div></div>
      <h3>${T('traits')}</h3><div class="btns">${(p.traits || []).map((t) => `<span class="chip ${t === '???' ? '' : 'cy'}">${esc(t)}</span>`).join('')}</div>
      ${(p.traits || []).includes('???') ? `<div class="sm muted">${T('traits_hidden')}</div>` : ''}
      <h3>${T('abilities')}</h3><div class="canis">${can}</div>
      <h3>${T('stats')}</h3><div class="stats"><div class="stat"><b>${st.fetch || 0}</b><small>${T('st_fetch')}</small></div><div class="stat"><b>${st.treasure || 0}</b><small>${T('st_treasure')}</small></div><div class="stat"><b>${st.tricks || 0}</b><small>${T('st_tricks')}</small></div></div>`;
  } else if (S.ptab === 'tricks') {
    page = `<div class="note">${IC.info}<span>${T('learn_s')} (${esc(it('gp_petisco').label)}: ${cnt('gp_petisco')})</span></div>` + (p.tricks || []).map((t) => {
      const done = t.p >= 100;
      return `<div class="trow ${t.ok ? '' : 'lock'}"><span class="ti">${done ? IC.star : t.ok ? IC.book : IC.lock}</span><div class="grow"><b>${esc(t.label)}</b>${bar(t.p)}<small>${done ? T('learned') : `${t.p}% · ${T('locked')} ${t.level}`}</small></div>
        ${done ? `<button class="btn sm" data-trick="${t.id}" ${p.out ? '' : 'disabled'}>${T('do')}</button>` : `<button class="btn sm g" data-train="${t.id}" ${t.ok && p.out ? '' : 'disabled'}>${T('train')}</button>`}</div>`;
    }).join('');
  } else if (S.ptab === 'care') {
    const kinds = p.fainted ? ['tonic'] : ['pet', p.bird ? 'seed' : 'feed', 'water', 'treat', 'bone', p.bird ? null : 'brush', 'meds'].filter(Boolean);
    const itemOf = { feed: 'gp_racao', seed: 'gp_alpiste', water: 'gp_agua', treat: 'gp_petisco', bone: 'gp_osso', brush: 'gp_escova', meds: 'gp_remedio', tonic: 'gp_tonico' };
    page = `<div class="note">${IC.info}<span>${T('care_s')}</span></div><div class="acts">${kinds.map((k) => { const itn = itemOf[k]; const have = !itn || cnt(itn) > 0; const okOut = k === 'tonic' || p.out;
      return `<button class="act ${have && okOut ? '' : 'lock'}" data-care="${k}">${itn ? img(itn).replace('<img', '<img style="width:2rem;height:2rem"') : IC.heart}${T('c_' + k)}${itn ? `<small>${cnt(itn)}</small>` : ''}</button>`; }).join('')}</div>`;
  } else {
    page = `<h3>${T('rename')}</h3><div class="btns"><input class="inp" id="pRename" maxlength="20" value="${esc(p.name)}" style="width:16rem"><button class="btn sm g" data-rename>${IC.save}${T('save')}</button></div>
      <h3>${T('gift')}</h3><div class="btns"><input class="inp" id="pGift" type="number" placeholder="${T('gift_ph')}" style="width:9rem"><button class="btn sm g" data-gift>${IC.gift}${T('give')}</button></div>
      <h3>${T('release')}</h3><div class="btns"><button class="btn sm red" data-release>${S.sure === 'release' ? T('sure') : T('release')}</button><span class="sm muted">${T('release_s')}</span></div>`;
  }
  const sub = `${esc(p.label)} · ${p.gender === 'f' ? '♀' : '♂'} · ${T('age')} ${p.age} ${T('days')}`;
  panel('w72a', head(T('pets'), T('pets_s'), IC.paw) + `<div class="cols" style="grid-template-columns:18rem 1fr"><div class="col">${list.map((x) => petRow(x)).join('')}</div>
    <div class="col"><div class="pethead"><div class="por kindbig">${kindI(p.kind)}</div><div class="grow"><h2>${esc(p.name)}</h2><div class="sm muted">${sub}</div>
      <div class="lvline"><span class="lvn">${p.level}</span><div class="grow">${bar(pct)}<small>${T('xp')} ${p.xp}${p.lvTo ? ' / ' + p.lvTo : ''}</small></div></div>
      <div class="sm muted">${T('size')} ${Math.round((p.grow == null ? 1 : p.grow) * 100)}%${p.grow >= 1 ? ' · ' + T('adult') : ''} · ${T('mood')} ${p.mood}${p.vaccine ? ` · <span class="tag cy">${T('vaccinated')} ${fmtS(p.vaccine)}</span>` : ''}${p.fainted ? ` · <span class="tag red">${T('fainted')} ${fmtS(p.fainted)}</span>` : ''}</div></div>
      <div class="btns">${main}</div></div><div class="tabs">${tabs}</div>${page}</div></div>`);
}

/* ------------------------------------------------------------------ adestramento / training */
const DIRS = [null, { k: ['ArrowUp', 'KeyW'], r: 0 }, { k: ['ArrowRight', 'KeyD'], r: 90 }, { k: ['ArrowDown', 'KeyS'], r: 180 }, { k: ['ArrowLeft', 'KeyA'], r: 270 }];
// Garden: sem minijogo — barra de progresso com tempo; o bicho ensaia o truque a cada etapa
async function startTrain(id, trick) {
  const r = await act('trainStart', { id, trick });
  if (!r || !r.ok) { SFX.play('bad'); return; }
  $('#panel').hidden = true;
  const steps = (r.seq || [1, 2, 3, 4, 1]).length;
  S.game = { id, seq: r.seq || [1, 2, 3, 4, 1], hits: 0, label: r.label, ms: steps * 3000, t0: performance.now(), done: 0 };
  $('#game').hidden = true;
  const g = S.game;
  // Garden: barra padrão (Garden-UI); o bicho ensaia o truque a cada etapa; X cancela
  const stepTick = () => {
    if (S.game !== g) return;
    const f = Math.min(1, (performance.now() - g.t0) / g.ms);
    const step = Math.min(g.seq.length, Math.floor(f * g.seq.length));
    if (step > g.done) { g.done = step; g.hits = step; act('trainStep', { ok: true }); SFX.play('tick', 0.5); }
    if (f < 1) setTimeout(stepTick, 150);
  };
  stepTick();
  const ok = await gardenWork(`${T('tr_title')} · ${g.label || ''}`, g.ms, true);
  if (S.game !== g) return;
  if (!ok) { await endTrain(true); if (S.view === 'pet') { $('#panel').hidden = false; render(); } return; }
  g.hits = g.seq.length;
  return endTrain();
}
function answer() {}
async function endTrain(quit) {
  const g = S.game;
  if (!g) return;
  clearTimeout(g.timer);
  S.game = null;
  const score = quit ? 0 : g.hits / g.seq.length;
  const r = await act('trainEnd', { score });
  if (quit) { $('#game').hidden = true; return; }
  SFX.play(score >= 0.7 ? 'chime' : 'bad');
  gardenDone({ title: T('tr_done'), sub: `${T('tr_score')}: ${g.hits}/${g.seq.length}`, bad: score < 0.7 });
  if (r && r.ok && r.pets) { S.d = Object.assign(S.d || {}, r); }
  $('#game').hidden = true;
  if (S.view === 'pet') { $('#panel').hidden = false; render(); }
}

/* ------------------------------------------------------------------ roda rápida / quick wheel */
function wheelActs(p) {
  const L = [];
  const A = (id, icon, ok, lvl) => L.push({ id, icon, ok: ok !== false, lvl });
  const can = p.can || {};
  if (!p.out) { A('call', IC.whistle, !p.fainted && !p.caged); A('sheet', IC.book); A('train', IC.star, false); return L; }
  A('store', IC.home);
  if (p.bird) { A(p.mode === 'shoulder' ? 'stay' : 'shoulder', p.mode === 'shoulder' ? IC.stay : IC.shoulder, !!can.shoulder || p.mode === 'shoulder'); }
  else { A(p.mode === 'follow' ? 'stay' : 'follow', p.mode === 'follow' ? IC.stay : IC.follow); A('sit', IC.sit); A('rest', IC.rest); }
  A('pet', IC.heart);
  A('feed', IC.food);
  if (can.fetch) A('fetch', IC.ball, can.fetch.ok, can.fetch.level);
  if (can.dig) A('treasure', IC.chest, can.dig.ok, can.dig.level);
  if (can.hunt) A('hunt', IC.hunt, can.hunt.ok, can.hunt.level);
  if (can.track) A('track', IC.nose, can.track.ok, can.track.level);
  if (can.sniff) A('sniff', IC.nose, can.sniff.ok, can.sniff.level);
  if (can.steal) A('steal', IC.paw || IC.hunt, can.steal.ok, can.steal.level);
  if (can.fly) A('fly', IC.wing, can.fly.ok, can.fly.level);
  A('tricks', IC.star, (p.tricks || []).some((t) => t.p >= 100));
  A('sheet', IC.book);
  return L;
}
function vWheel() {
  const d = S.d, list = d.pets || [];
  if (!S.wpet || !list.find((p) => p.id === S.wpet)) S.wpet = (list[0] || {}).id;
  const p = list.find((x) => x.id === S.wpet) || {};
  let items = wheelActs(p);
  if (S.wsub === 'tricks') items = (p.tricks || []).filter((t) => t.p >= 100).map((t) => ({ id: 'trick:' + t.id, icon: IC.star, ok: true, label: t.label }));
  const n = Math.max(1, items.length), R = 14.6;
  const nodes = items.map((a, i) => {
    const ang = -Math.PI / 2 + (i / n) * Math.PI * 2;
    const x = 50 + Math.cos(ang) * (R / 38 * 100), y = 50 + Math.sin(ang) * (R / 38 * 100);
    return `<button class="wnode ${a.ok ? '' : 'lock'}" style="left:${x}%;top:${y}%" data-wa="${esc(a.id)}" data-i="${i}">${a.icon}${a.lvl && !a.ok ? `<span class="lv">${a.lvl}</span>` : ''}<span class="wl">${esc(a.label || T('w_' + a.id))}</span></button>`;
  }).join('');
  const h = S.hover != null ? items[S.hover] : null;
  const needs = p.needs ? NEEDS.map((k) => `<span class="wn" title="${T('n_' + k)}">${NEEDI[k]}${bar(p.needs[k])}</span>`).join('') : '';
  const center = `<div class="kindbig sm">${kindI(p.kind)}</div><div class="t">${esc(p.name || '')}</div><div class="l">${h ? esc(h.label || T('w_' + h.id)) : `${esc(p.label || '')} · ${T('lv')}${p.level || 1}`}</div>
    <div class="wneeds">${needs}</div>`;
  const tabs = list.map((x) => `<button class="hb ${x.id === S.wpet ? 'on' : ''}" data-wpet="${x.id}">${esc(x.name)}${x.out ? ' •' : ''}</button>`).join('');
  $('#wheel').innerHTML = `<div class="wheel"><div class="ring"></div>${nodes}<div class="wcenter">${center}</div>
    <div class="wtop">${S.wsub ? `<button class="hb" data-wback>${T('back')}</button>` : ''}${tabs}<button class="hb" data-a="lang">${LANG.toUpperCase()}</button><button class="hb x" data-a="close">${IC.x}</button></div>
    ${S.wsub === 'tricks' && !items.length ? `<div class="wempty">${T('no_tricks')}</div>` : ''}</div>`;
  $('#wheel').hidden = false;
}

/* ------------------------------------------------------------------ veterinário / vet */
function vVet() {
  const d = S.d, list = d.pets || [];
  if (!S.vsel || !list.find((p) => p.id === S.vsel)) S.vsel = (list.find((p) => p.fainted) || list[0] || {}).id;
  const p = list.find((x) => x.id === S.vsel);
  const svc = (d.services || []).map((s) => {
    const dis = !p || (s.id === 'reviver' ? !p.fainted : !!p.fainted);
    return `<div class="srow"><span class="svc">${{ cura: IC.cross, reviver: IC.heart, banho: IC.sparkle, vacina: IC.drop, ficha: IC.book }[s.id] || IC.vet}</span><div class="tx"><b>${esc(s.label)}</b><small>${esc(s.lore)}</small></div>
      <span class="price">${money(s.price)}</span><button class="btn sm" data-vet="${s.id}" ${dis ? 'disabled' : ''}>${T('buy')}</button></div>`;
  }).join('');
  const needs = p ? NEEDS.map((k) => `<div class="need"><span class="ni">${NEEDI[k]}</span><div class="grow"><small>${T('n_' + k)}</small>${bar(p.needs[k])}</div><b>${Math.round(p.needs[k] || 0)}</b></div>`).join('') : '';
  panel('w60', head(T('vet'), T('vet_s'), IC.vet, d.vetJob ? `<span class="chip cy">${T('vet_job')}</span>` : '') + (list.length ? `<div class="cols" style="grid-template-columns:17rem 1fr"><div class="col"><h3>${T('choose_pet')}</h3>${list.map((x) => petRow(x, S.vsel, 'vsel')).join('')}</div>
    <div class="col">${p ? `<div class="needs2">${needs}<div class="need"><span class="ni hp">${IC.cross}</span><div class="grow"><small>${T('health')}</small>${bar(p.health, 'hp')}</div><b>${p.health}</b></div></div>` : ''}<h3>${T('service')}</h3>${svc}</div></div>` : `<div class="note">${IC.info}<span>${T('no_pets')}</span></div>`));
}

/* ------------------------------------------------------------------ abrigo / shelter */
function vShelter() {
  const d = S.d, list = d.pets || [], wait = d.waiting || [], spots = d.spots || [];
  const mine = list.map((p) => {
    const ok = !d.onlyRescued || p.stray;
    const sure = S.sure === 'give' + p.id;
    return `<div class="srow"><span class="svc">${kindI(p.kind)}</span><div class="tx"><b>${esc(p.name)} ${p.stray ? `<span class="tag cy">${T('sh_stray')}</span>` : ''}</b><small>${esc(p.label)} · ${T('lv')}${p.level}${ok ? '' : ' · ' + T('sh_not')}</small></div>
      ${ok ? `<span class="price">${money(p.reward)}</span>` : ''}<button class="btn sm ${sure ? 'g' : ''}" data-sgive="${p.id}" ${ok && !p.fainted ? '' : 'disabled'}>${sure ? T('sh_sure') : T('sh_give')}</button></div>`;
  }).join('') || `<div class="sm muted">${T('sh_empty')}</div>`;
  const w = wait.map((x) => `<div class="srow"><span class="svc">${kindI(x.kind)}</span><div class="tx"><b>${esc(x.name)}${x.mine ? ` <span class="tag">${T('sh_yours')}</span>` : ''}</b><small>${esc(x.label)} · ${T('sh_arrive')} ${fmtS(x.left)}</small></div><span class="sh-heart">${IC.heart}</span></div>`).join('') || `<div class="sm muted">${T('sh_none_wait')}</div>`;
  const sp = spots.length ? `<div class="chips">${spots.map((x) => `<span class="chip">${IC.pin}<b>${esc(x.name)}</b> ×${x.n}</span>`).join('')}</div>` : `<div class="sm muted">${T('sh_seen_none')}</div>`;
  panel('w60', head(T('sh_title'), T('sh_s'), IC.home, `<span class="chip">${wait.length}/${d.max || 6}</span>`) + `<div class="cols" style="grid-template-columns:1fr 1fr">
    <div class="col"><h3>${T('sh_mine')}</h3>${mine}<div class="note">${IC.info}<span>${T('sh_care')}</span></div></div>
    <div class="col"><h3>${T('sh_wait')}</h3>${w}<h3>${T('sh_seen')}</h3>${sp}<div class="note">${IC.info}<span>${T('sh_tip')}</span></div></div></div>`);
}

/* ------------------------------------------------------------------ conquistar pet de rua / win over a stray */
function startStray(m) {
  LANG = m.lang || LANG;
  const g = m.game || {};
  S.stray = { label: m.label, kind: m.kind, rarity: m.rarity, color: m.color, hits: 0, misses: 0, need: g.hits || 4, maxMiss: g.misses || 3,
    speed: 48 * (g.speed || 1), zone: g.zone || 22, z0: 0, x: 0, dir: 1, last: performance.now(), stage: 'play', msg: T('sg_m0'), lock: false,
    // Garden: sem minijogo — fica perto ganhando confiança; mais raro = mais tempo (20 / 30 / 45 / 60 s)
    ms: ({ 4: 20, 5: 30, 6: 45, 7: 60 }[g.hits || 4] || 30) * 1000, t0: performance.now(), done: 0 };
  // Garden: barra padrão (Garden-UI) enquanto ganha a confiança; X cancela. Depois abre a tela do nome.
  $('#game').hidden = true;
  SFX.play('open', 0.35);
  const g0 = S.stray;
  const stepTick = () => {
    const g = S.stray;
    if (g !== g0 || g.stage !== 'play') return;
    const f = Math.min(1, (performance.now() - g.t0) / g.ms);
    const step = Math.min(g.need, Math.floor(f * g.need));
    if (step > g.done) { g.done = step; g.hits = step; act('strayStep', { ok: true, n: step }); SFX.play('tick', 0.5); }
    if (f < 1) setTimeout(stepTick, 150);
  };
  stepTick();
  gardenWork(`${T('sg_title')} · ${g0.label || ''}`, g0.ms, true).then((ok) => {
    if (S.stray !== g0 || g0.stage !== 'play') return;
    if (!ok) return strayQuit();
    g0.hits = g0.need; g0.stage = 'name'; SFX.play('chime');
    drawStray(); $('#game').hidden = false;
  });
}
function newZone() { const g = S.stray; g.z0 = 8 + Math.random() * (84 - g.zone); }
function strayTick(now) {
  const g = S.stray;
  if (!g || g.stage !== 'play') return;
  const f = Math.min(1, (now - g.t0) / g.ms);
  const el = $('#sgBar'); if (el) el.style.transform = `scaleX(${f})`;
  const step = Math.floor(f * g.need);
  if (step > g.done) {
    g.done = step; g.hits = step; act('strayStep', { ok: true, n: step }); SFX.play('tick', 0.5);
    g.msg = T('sg_m' + Math.min(5, Math.round((g.hits / g.need) * 5)));
    const h = $('.sg-hearts'); if (h) h.innerHTML = Array.from({ length: g.need }, (_, n) => `<i class="${n < g.hits ? 'on' : ''}">${IC.heart}</i>`).join('');
    const m = $('.sg-msg'); if (m) m.textContent = g.msg;
  }
  if (f >= 1) { g.stage = 'name'; SFX.play('chime'); drawStray(); return; }
  g.raf = requestAnimationFrame(strayTick);
}
function drawStray() {
  const g = S.stray; if (!g) return;
  const hearts = Array.from({ length: g.need }, (_, n) => `<i class="${n < g.hits ? 'on' : ''}">${IC.heart}</i>`).join('');
  const pat = Array.from({ length: g.maxMiss }, (_, n) => `<i class="${n < g.maxMiss - g.misses ? 'on' : ''}"></i>`).join('');
  const top = `<div class="gtop"><span class="sticker">${kindI(g.kind)}</span><div class="tt"><h1>${T('sg_title')} · ${esc(g.label)}</h1><p><span class="rar" style="--rc:${esc(g.color || '#9ca1a8')}">${esc(g.rarity || '')}</span></p></div>${g.stage === 'play' || g.stage === 'name' ? `<button class="hb x" data-squit>${IC.x}</button>` : ''}</div>`;
  let body = '';
  if (g.stage === 'play') {
    body = `<div class="sg"><div class="sg-msg">${esc(g.msg)}</div><div class="gardenbar"><i id="sgBar"></i></div>
      <div class="sg-row"><div><small>${T('sg_trust')}</small><div class="sg-hearts">${hearts}</div></div></div></div>`;
  } else if (g.stage === 'name') {
    body = `<div class="sg"><div class="sg-msg win">${T('sg_win')}</div><div class="sg-hearts big">${hearts}</div><label class="sm">${T('sg_name')}</label>
      <input id="sgName" class="inp" maxlength="20" placeholder="${T('name_ph')}"><button class="btn" data-stake>${T('sg_take')}</button></div>`;
  } else if (g.stage === 'won') {
    body = `<div class="result"><span class="sticker" style="width:4.5rem;height:4.5rem">${IC.heart}</span><div class="grow"><h2>${T('sg_home')}</h2><p>${esc(g.name || '')}</p></div></div>`;
  } else if (g.stage === 'fled') {
    body = `<div class="result"><span class="sticker" style="width:4.5rem;height:4.5rem">${kindI(g.kind)}</span><div class="grow"><h2>${T('sg_fled')}</h2><p>${T('sg_fled_s')}</p></div></div>`;
  }
  $('#game').innerHTML = top + body;
  if (g.stage === 'name') setTimeout(() => { const i = $('#sgName'); if (i) i.focus(); }, 50);
}
function strayTry() { return; // Garden: sem minijogo (a barra enche sozinha)
  const g = S.stray;
  if (!g || g.stage !== 'play' || g.lock) return;
  const ok = g.x >= g.z0 - 1.5 && g.x <= g.z0 + g.zone + 1.5;
  g.lock = true; setTimeout(() => { if (S.stray) S.stray.lock = false; }, 280);
  const tr = $('.sg-track');
  if (ok) {
    g.hits += 1;
    g.msg = T('sg_m' + Math.min(5, Math.round((g.hits / g.need) * 5)));
    g.speed *= 1.1; newZone();
    SFX.play('tick', 0.6);
    act('strayStep', { ok: true, n: g.hits });
    if (g.hits >= g.need) { g.stage = 'name'; cancelAnimationFrame(g.raf); SFX.play('chime'); drawStray(); return; }
  } else {
    g.misses += 1; g.msg = T('sg_miss');
    SFX.play('bad', 0.5);
    act('strayStep', { ok: false });
    if (g.misses >= g.maxMiss) { strayFinish(false); return; }
  }
  drawStray();
  const t2 = $('.sg-track'); if (t2) { t2.classList.add(ok ? 'good' : 'badf'); }
}
async function strayFinish(win, name) {
  const g = S.stray; if (!g) return;
  cancelAnimationFrame(g.raf);
  g.stage = win ? 'won' : 'fled'; g.name = name;
  const r = await act('strayDone', { win, name: name || '' });
  if (win && r && r.name) g.name = r.name;
  SFX.play(win ? 'chime' : 'bad');
  S.stray = null; $('#game').hidden = true;
  gardenDone(win ? { title: T('sg_home'), sub: g.name || '' } : { bad: true, title: T('sg_fled'), sub: T('sg_fled_s') });
}
function strayQuit() {
  const g = S.stray; if (!g) return;
  cancelAnimationFrame(g.raf);
  S.stray = null; $('#game').hidden = true;
  act('strayDone', { quit: true });
}

/* ------------------------------------------------------------------ ajustar no ombro / shoulder fit */
const FITS = [['x', 'pos', 0, -0.8, 0.8], ['y', 'pos', 1, -0.8, 0.8], ['z', 'pos', 2, -0.2, 1.2], ['rz', 'rot', 2, -180, 180], ['rx', 'rot', 0, -180, 180], ['ry', 'rot', 1, -180, 180]];
function fitOpen(m) {
  LANG = m.lang || LANG;
  S.fit = { name: m.name, pos: (m.pos || [0, 0, 0.5]).map(Number), rot: (m.rot || [0, 0, 0]).map(Number) };
  fitDraw();
  $('#fit').hidden = false;
  SFX.play('open', 0.3);
}
function fitDraw() {
  const f = S.fit; if (!f) return;
  const rows = FITS.map(([k, g, i, lo, hi]) => { const v = f[g][i]; const st = g === 'pos' ? 0.005 : 1;
    return `<label class="fr"><span>${T('fit_' + k)}</span><input type="range" min="${lo}" max="${hi}" step="${st}" value="${v}" data-fit="${k}"><b id="fv_${k}">${g === 'pos' ? v.toFixed(2) : Math.round(v) + '°'}</b></label>`; }).join('');
  $('#fit').innerHTML = `<div class="gtop"><span class="sticker">${IC.shoulder}</span><div class="tt"><h1>${T('fit_title')}</h1><p>${esc(f.name || '')}</p></div></div>
    <div class="frs">${rows}</div><p class="gsub">${T('fit_s')}</p>
    <div class="btns"><button class="btn sm g" data-fitcam>${IC.eye}${T('fit_cam')}</button><button class="btn sm g" data-fitreset>${T('fit_reset')}</button><span class="grow"></span>
    <button class="btn sm g" data-fitdone="0">${T('fit_cancel')}</button><button class="btn sm" data-fitdone="1">${IC.save}${T('fit_save')}</button></div>`;
}
let fitT = 0;
function fitSend() { const f = S.fit; if (!f) return; const now = Date.now(); if (now - fitT < 40) { clearTimeout(f.tm); f.tm = setTimeout(fitSend, 45); return; } fitT = now; act('fitSet', { pos: f.pos, rot: f.rot }); }
function fitSetVal(k, v) {
  const f = S.fit; const d = FITS.find((x) => x[0] === k); if (!f || !d) return;
  const [, g, i, lo, hi] = d;
  v = Math.max(lo, Math.min(hi, v)); f[g][i] = v;
  const inp = document.querySelector(`[data-fit="${k}"]`); if (inp) inp.value = v;
  const lb = $('#fv_' + k); if (lb) lb.textContent = g === 'pos' ? v.toFixed(2) : Math.round(v) + '°';
  fitSend();
}
document.addEventListener('input', (e) => { const k = e.target.dataset && e.target.dataset.fit; if (k) fitSetVal(k, Number(e.target.value)); });
async function fitDone(save) { if (!S.fit) return; S.fit = null; $('#fit').hidden = true; SFX.play(save ? 'chime' : 'tick', 0.4); await act('fitDone', { save }); }

/* ------------------------------------------------------------------ bolsa (standalone) */
function vBag() {
  const d = S.d;
  const names = Object.keys(d.counts || {}).filter((n) => cnt(n) > 0);
  panel('w60', head(T('bag'), '', IC.bag) + `<div class="grid">${names.map((n) => `<div class="slot"><span class="q">${cnt(n)}</span>${img(n)}<b>${esc(it(n).label)}</b>${it(n).useable ? `<button class="btn sm" data-use="${n}">${T('use')}</button>` : ''}</div>`).join('') || `<div class="sm muted">${T('none')}</div>`}</div>`);
}

/* ------------------------------------------------------------------ mestre / master */
async function admin(op) {
  const r = await act('admin', op);
  if (r && r.ok) {
    if (r.admin) S.d.admin = r.admin;
    if (r.regions && S.d.admin) S.d.admin.regions = r.regions;
    if (r.cfg) S.cfg = r.cfg;
    render();
  }
  return r;
}
const L2 = (v) => (v && typeof v === 'object' ? (v[LANG] || v.pt || v.en || '') : (v || ''));
const fv = (box, k) => { const e = box.querySelector(`[data-f="${k}"]`); return e ? e.value : ''; };
function vAdmin() {
  const d = S.d, a = d.admin || {};
  const tabs = ['points', 'regions', 'species', 'mshop', 'rules', 'players', 'log'].map((k) => `<button class="tab ${S.atab === k ? 'on' : ''}" data-atab="${k}">${T(k)}</button>`).join('');
  let body = '';
  const needCfg = ['species', 'mshop', 'rules'].includes(S.atab);
  if (needCfg && !S.cfg) { if (!S.cfgLoading) { S.cfgLoading = true; admin({ op: 'cfgView' }).then(() => { S.cfgLoading = false; }); } body = '<div class="sm muted">...</div>'; }
  else if (S.atab === 'points') {
    const types = a.types || {};
    const news = Object.keys(types).map((k) => `<button class="btn sm" data-new="${k}">${IC.plus}${esc(types[k].label)}</button>`).join('');
    body = `<div class="btns">${news}<span class="grow"></span><span class="chip">${T('db')}: <b>${esc(a.db || '')}</b></span></div>` + ((a.points || []).map((p) => `<div class="pt" data-pid="${p.id}"><b>#${p.id} ${esc((types[p.type] || {}).label || p.type)}</b>
      <input class="inp" data-f="label" value="${esc(p.label || '')}" placeholder="${T('label')}"><select class="inp" data-f="mode">${['npc', 'prop', 'ponto'].map((m) => `<option ${p.mode === m ? 'selected' : ''}>${m}</option>`).join('')}</select>
      <button class="ib" data-psave="${p.id}">${IC.save}</button><button class="ib" data-pmove="${p.id}">${IC.move}</button><button class="ib" data-ptp="${p.id}">${IC.pin}</button><button class="ib del" data-pdel="${p.id}">${IC.trash}</button></div>`).join('') || `<div class="sm muted">${T('none')}</div>`);
  } else if (S.atab === 'regions') {
    body = vRegions(a);
  } else if (S.atab === 'species') {
    const c = S.cfg;
    body = `<div class="btns"><input class="inp" id="nsModel" placeholder="a_c_..." style="width:16rem"><select class="inp" id="nsKind" style="width:9rem">${c.kinds.map((k) => `<option>${k}</option>`).join('')}</select><button class="btn sm" data-nsp>${IC.plus}${T('newsp')}</button></div>` +
      c.pets.map((p) => {
        const openB = S.open === 'p:' + p.id;
        const row = `<button class="row ${openB ? 'on' : ''} ${p.off ? 'lock' : ''}" data-open="p:${p.id}"><span class="ic kic">${kindI(p.kind)}</span><span class="tx"><b>${esc(L2(p.label))}</b><small>${esc(p.model)} · ${esc(p.rarity)} · ${esc(p.season)} · ${money(p.price)}${p.changed ? ' · ✎' : ''}</small></span></button>`;
        if (!openB) return row;
        return row + `<div class="cfgbox" data-spid="${p.id}"><div class="cf"><label>${T('label')} PT</label><input class="inp" data-f="lpt" value="${esc(p.label.pt || '')}"><label>EN</label><input class="inp" data-f="len" value="${esc(p.label.en || '')}"></div>
          <div class="cf"><label>${T('model')}</label><input class="inp" data-f="model" value="${esc(p.model)}"><label>${T('kind')}</label><select class="inp" data-f="kind">${c.kinds.map((k) => `<option ${k === p.kind ? 'selected' : ''}>${k}</option>`).join('')}</select></div>
          <div class="cf"><label>${T('price')}</label><input class="inp" type="number" data-f="price" value="${p.price}"><label>${T('rarity')}</label><select class="inp" data-f="rarity">${c.rarities.map((r) => `<option value="${r.id}" ${r.id === p.rarity ? 'selected' : ''}>${esc(r.label)}</option>`).join('')}</select>
            <label>${T('season')}</label><select class="inp" data-f="season">${c.seasons.map((s) => `<option value="${s.id}" ${s.id === p.season ? 'selected' : ''}>${esc(s.label)}</option>`).join('')}</select><label>${T('coats')}</label><input class="inp" type="number" data-f="coats" value="${p.coats}" style="max-width:5rem"></div>
          <div class="cf">${c.cans.map((k) => `<button class="pill2 ${p.can[k] ? 'on' : ''}" data-cantog="${k}">${T('can_' + k)}</button>`).join('')}</div>
          <div class="btns"><span class="switch ${p.off ? '' : 'on'}" data-sw></span><span class="sm muted">${T('on')}</span><span class="grow"></span>
            <button class="btn sm" data-spsave="${p.id}">${IC.save}${T('save')}</button>${p.isNew ? `<button class="btn sm red" data-spdel="${p.id}">${IC.trash}</button>` : `<button class="btn sm g" data-spreset="${p.id}">${T('reset')}</button>`}</div></div>`;
      }).join('');
  } else if (S.atab === 'mshop') {
    body = S.cfg.items.map((i) => `<div class="prow" data-iname="${i.name}">${img(i.name).replace('<img', '<img style="width:2rem;height:2rem"')}<b>${esc(i.label)}</b><label class="sm muted">${T('price')}</label><input class="inp" type="number" data-f="price" value="${i.price}" style="width:6rem">
      <label class="sm muted">${T('sellp')}</label><input class="inp" type="number" data-f="sell" value="${i.sell}" style="width:6rem"><span class="switch ${i.off ? '' : 'on'}" data-sw></span><button class="ib" data-isave="${i.name}">${IC.save}</button></div>`).join('');
  } else if (S.atab === 'rules') {
    const r = S.cfg.rules;
    const F = (k, lab, v) => `<div class="cf"><label>${lab}</label><input class="inp" type="number" data-f="${k}" value="${v}"></div>`;
    body = `<div class="cfgbox" data-rules>${F('owned', T('lim_owned'), r.owned)}${F('out', T('lim_out'), r.out)}${F('places', T('lim_places'), r.places)}${F('growHours', T('grow_h'), r.growHours)}${F('faintMinutes', T('faint_m'), r.faintMinutes)}${F('rotationHours', T('rot_h'), r.rotationHours)}${F('treasureCd', T('treas_cd'), r.treasureCd)}
      <h3>${T('needs')}</h3>${S.cfg.needs.map((n) => `<div class="cf" data-need="${n.id}"><label style="min-width:6rem">${T('n_' + n.id)}</label><label>${T('n_out')}</label><input class="inp" type="number" data-f="out" value="${n.out}"><label>${T('n_home')}</label><input class="inp" type="number" data-f="home" value="${n.home}"></div>`).join('')}
      <h3>${T('vet_prices')}</h3>${S.cfg.vet.map((v) => `<div class="cf" data-vp="${v.id}"><label style="min-width:9rem">${esc(v.label)}</label><input class="inp" type="number" data-f="price" value="${v.price}"></div>`).join('')}
      <div class="btns"><button class="btn sm" data-rsave>${IC.save}${T('save')}</button><span class="grow"></span><button class="btn sm red" data-resetall>${S.sure === 'all' ? T('sure') : T('reset_all')}</button></div></div>`;
  } else if (S.atab === 'players') {
    const sp = (a.species || []).map((s) => `<option value="${s.id}">${esc(s.label)}</option>`).join('');
    body = (a.players || []).map((pl) => `<div class="cfgbox"><div class="btns"><b>#${pl.id} ${esc(pl.name)}</b><span class="grow"></span><select class="inp" id="gs${pl.id}" style="width:12rem">${sp}</select><input class="inp" id="gn${pl.id}" placeholder="${T('name')}" style="width:9rem"><button class="btn sm" data-m="givePet" data-t="${pl.id}">${IC.plus}${T('give_pet')}</button></div>
      ${(pl.pets || []).map((p) => `<div class="prow"><b>${esc(p.name)}</b><span class="sm muted">${esc(p.label)} · ${T('lv')}${p.level} · ${p.health}%${p.fainted ? ' · ' + T('fainted') : ''}${p.out ? ' · ' + T('out') : ''}</span><span class="grow"></span>
        <button class="btn sm g" data-m="healPet" data-t="${pl.id}" data-p="${p.id}">${T('heal')}</button><input class="inp" id="lv${pl.id}_${p.id}" type="number" min="1" max="10" value="${p.level}" style="width:4rem"><button class="btn sm g" data-m="levelPet" data-t="${pl.id}" data-p="${p.id}">${T('lvset')}</button>
        <button class="btn sm g" data-m="tricksPet" data-t="${pl.id}" data-p="${p.id}">${T('alltricks')}</button><button class="ib del" data-m="delPet" data-t="${pl.id}" data-p="${p.id}">${IC.trash}</button></div>`).join('')}</div>`).join('') || `<div class="sm muted">${T('none')}</div>`;
  } else if (S.atab === 'log') {
    body = (a.logs || []).slice(0, 100).map((l) => `<div class="log"><time>${new Date(l.t * 1000).toLocaleTimeString(LANG === 'en' ? 'en-US' : 'pt-BR', { hour: '2-digit', minute: '2-digit' })}</time><span><b>${esc(l.who)}</b> · ${esc(l.kind)} · ${esc(l.text)}${l.target ? ` → <b>${esc(l.target)}</b>` : ''}</span></div>`).join('') || `<div class="sm muted">${T('none')}</div>`;
  }
  panel('w72', head(T('master'), T('master_s'), IC.master) + `<div class="tabs">${tabs}</div><div class="body">${body}</div>`);
  regDraft();
}

/* ------------------------------------------------------------------ regiões de animais / animal regions */
const f1 = (v) => Number(v || 0).toFixed(1);
let rgT = null;
function regDraft() {
  clearTimeout(rgT);
  rgT = setTimeout(() => {
    const r = S.reg;
    if (S.view === 'admin' && S.atab === 'regions' && r && r.x != null) act('regDraft', { x: r.x, y: r.y, z: r.z, r: r.r });
    else act('regDraft', { off: true });
  }, 90);
}
function regEditor(r, a) {
  const cfg = a.regionCfg || { min: 5, max: 300, perRegion: 12 };
  const dn = T('rg_dnames');
  const an = (r.animals || []).map((x, i) => `<div class="cf ranim" data-ai="${i}"><input class="inp" list="dlRegModels" data-af="model" value="${esc(x.model || '')}" placeholder="a_c_deer_01" style="width:13rem">
      <label>${T('rg_max')}</label><input class="inp" type="number" min="1" max="${cfg.perRegion}" data-af="max" value="${x.max || 1}" style="width:4.2rem">
      <label>${T('rg_from')}</label><input class="inp" type="number" min="0" max="23" data-af="from" value="${x.from ?? ''}" placeholder="--" style="width:4rem">
      <label>${T('rg_to')}</label><input class="inp" type="number" min="0" max="23" data-af="to" value="${x.to ?? ''}" placeholder="--" style="width:4rem">
      <span class="rdays">${dn.map((l, d) => `<button class="pill2 ${(x.days || []).includes(d) ? 'on' : ''}" data-rgday="${i}:${d}">${l}</button>`).join('')}</span>
      <button class="ib del" data-rgadel="${i}">${IC.trash}</button></div>`).join('');
  return `<div class="cfgbox reged" data-reg>
    <div class="cf"><label>${T('rg_name')}</label><input class="inp" data-rf="name" value="${esc(r.name || '')}" maxlength="40" style="width:16rem"><button class="switch ${r.on !== false ? 'on' : ''}" data-rgsw></button><span class="sm muted">${T('on')}</span></div>
    <div class="cf"><label>${T('rg_center')}</label><span class="mono sm">${r.x != null ? `${f1(r.x)}, ${f1(r.y)}, ${f1(r.z)}` : T('rg_nopos')}</span><span class="grow"></span>
      <button class="btn sm" data-rgplace>${IC.pin}${T('rg_place')}</button><button class="btn sm g" data-rghere>${IC.move}${T('rg_here')}</button>${r.x != null ? `<button class="btn sm g" data-rgtp>${T('tp')}</button>` : ''}</div>
    <div class="cf"><label>${T('rg_radius')}</label><input type="range" class="rrange" min="${cfg.min}" max="${cfg.max}" step="1" data-rf="r" value="${r.r}"><input class="inp" type="number" min="${cfg.min}" max="${cfg.max}" data-rf="r" value="${r.r}" style="width:5rem"><span class="sm muted">m</span></div>
    <h3>${T('rg_animals')} <small class="sm muted">· ${T('rg_hours')} · ${T('rg_days')}</small></h3>
    ${an}
    <div class="btns"><button class="btn sm g" data-rgadd>${IC.plus}${T('rg_add')}</button></div>
    <div class="btns"><button class="btn sm" data-rgsave>${IC.save}${T('rg_save')}</button>${r.id ? `<button class="btn sm g" data-rgclear>${T('rg_clear')}</button>` : ''}<span class="grow"></span>${r.id ? `<button class="btn sm red" data-rgdel>${S.sure === 'rg' + r.id ? T('sure') : T('rg_del')}</button>` : ''}</div>
    <datalist id="dlRegModels">${(a.regionModels || []).map((m) => `<option value="${esc(m)}"${(a.regionTags || {})[m] ? ` label="${esc(a.regionTags[m])}"` : ''}>${esc((a.regionTags || {})[m] || '')}</option>`).join('')}</datalist></div>`;
}
function vRegions(a) {
  const list = a.regions || [];
  const cur = S.reg;
  let h = `<div class="btns"><button class="btn sm" data-rgnew>${IC.plus}${T('rg_new')}</button><span class="grow"></span><span class="chip">${T('regions')}: <b>${list.length}</b></span></div><div class="sm muted rhint">${T('rg_hint')}</div>`;
  if (cur && !cur.id) h += regEditor(cur, a);
  h += list.map((r) => {
    const on = cur && cur.id === r.id;
    const row = `<button class="row ${on ? 'on' : ''} ${r.on === false ? 'lock' : ''}" data-rgopen="${r.id}"><span class="ic kic">${IC.pin}</span><span class="tx"><b>#${r.id} ${esc(r.name || '')}</b>
      <small>${Math.round(r.r || 0)} m · ${(r.animals || []).map((x) => `${x.max}× ${esc(String(x.model).replace(/^a_c_/, ''))}`).join(', ') || '—'} · ${r.alive || 0} ${T('rg_alive')}${r.host ? ` · ${T('rg_host')}: ${esc(r.host)}` : ''}${r.on === false ? ' · ' + T('rg_off') : ''}</small></span></button>`;
    return on ? row + regEditor(cur, a) : row;
  }).join('');
  if (!list.length && !(cur && !cur.id)) h += `<div class="sm muted">${T('rg_none')}</div>`;
  return h;
}
function regRead() {
  const r = S.reg, box = $('[data-reg]');
  if (!r || !box) return;
  r.name = fv(box, 'name') || r.name;
  $$('[data-ai]', box).forEach((row) => {
    const x = r.animals[Number(row.dataset.ai)]; if (!x) return;
    const g = (k) => { const e = row.querySelector(`[data-af="${k}"]`); return e ? e.value : ''; };
    x.model = g('model').trim(); x.max = Math.max(1, Number(g('max')) || 1);
    const fr = g('from'), to = g('to');
    x.from = fr === '' ? null : Number(fr); x.to = to === '' ? null : Number(to);
  });
}
document.addEventListener('input', (e) => {
  const el = e.target.closest('[data-rf]');
  if (!el || !S.reg) return;
  const k = el.dataset.rf;
  if (k === 'r') { S.reg.r = Number(el.value) || S.reg.r; $$('[data-rf="r"]').forEach((o) => { if (o !== el) o.value = S.reg.r; }); regDraft(); }
  else if (k === 'name') S.reg.name = el.value;
});

/* ------------------------------------------------------------------ sons (biblioteca própria em html/sfx) */
const SFX = (() => {
  let ctx = null, master = null;
  const bufs = {}, loading = {};
  const ac = () => {
    if (!ctx) { ctx = new (window.AudioContext || window.webkitAudioContext)(); master = ctx.createGain(); master.gain.value = 0.25; master.connect(ctx.destination); }
    if (ctx.state === 'suspended') ctx.resume();
    return ctx;
  };
  function load(name) {
    if (bufs[name]) return Promise.resolve(bufs[name]);
    if (loading[name]) return loading[name];
    loading[name] = fetch(`sfx/${name}.ogg`).then((r) => r.arrayBuffer()).then((a) => ac().decodeAudioData(a)).then((b) => (bufs[name] = b)).catch(() => null);
    return loading[name];
  }
  setTimeout(() => ['open', 'drop', 'bad', 'chime', 'tick'].forEach(load), 1500);
  return {
    play(kind, vol) {
      try {
        const name = kind === 'drop' && Math.random() < 0.5 ? 'drop_2' : kind;
        load(name).then((b) => { if (!b) return; const c = ac(), s = c.createBufferSource(), g = c.createGain(); s.buffer = b; g.gain.value = vol == null ? 1 : vol; s.connect(g); g.connect(master); s.start(); });
      } catch (e) { /* sem som / no sound */ }
    },
  };
})();

/* ------------------------------------------------------------------ cliques */
document.addEventListener('click', async (e) => {
  const b = e.target.closest('button, [data-a], [data-sw]');
  if (!b) return;
  const d = b.dataset;
  if (d.a === 'close') return close();
  if (d.a === 'lang') { LANG = LANG === 'pt' ? 'en' : 'pt'; const r = await post('lang', { lang: LANG }); if (r && r.ok && r.items) { const keepAdmin = S.d.admin; keep(r); if (S.view === 'admin' && r.admin) S.d.admin = r.admin; else if (keepAdmin) S.d.admin = keepAdmin; S.cfg = null; } render(); return; }
  if ('sw' in d) { b.classList.toggle('on'); return; }
  // loja / shop
  if (d.stab) { S.tab = d.stab; return render(); }
  if (d.cat) { S.cat = d.cat; S.pick = null; return render(); }
  if (d.pick) { S.pname = ($('#pName') || {}).value || S.pname; S.pick = d.pick; S.coat = 0; SFX.play('tick', 0.3); return render(); }
  if (d.coat !== undefined && S.view === 'shop') { S.pname = ($('#pName') || {}).value || S.pname; S.coat = Number(d.coat); return render(); }
  if (d.gender !== undefined) { S.pname = ($('#pName') || {}).value || S.pname; S.gender = d.gender; return render(); }
  if (d.preview) { pvStart(d.preview); return; }
  if (d.pvrot) { act('previewCtl', { rot: Number(d.pvrot) }); return; }
  if (d.pvzoom) { act('previewCtl', { zoom: Number(d.pvzoom) }); return; }
  if (d.pvcoat) { pvCoat(Number(d.pvcoat)); return; }
  if ('pvback' in d) { pvEnd(); return; }
  if (d.adopt) { const name = ($('#pName') || {}).value || ''; const r = await act('adopt', { id: d.adopt, name, coat: S.coat, gender: S.gender }); if (r && r.ok) { keep(r); SFX.play('chime'); S.pname = ''; S.sel = r.adopted; S.view = 'pet'; S.ptab = 'status'; const pr = await act('pet', { id: r.adopted }); if (pr && pr.ok) keep(pr); render(); } else SFX.play('bad'); return; }
  if (d.q) { qty[d.q] = Math.max(1, Math.min(20, (qty[d.q] || 1) + Number(d.d))); return render(); }
  if (d.buy) { const r = await act('buy', { name: d.buy, qty: qty[d.buy] || 1 }); if (r && r.ok) { keep(r); SFX.play('drop'); render(); } else SFX.play('bad'); return; }
  if (d.sell) { const r = await act('sell', { name: d.sell }); if (r && r.ok) { keep(r); SFX.play('chime'); render(); } return; }
  if (d.go === 'pet') { const r = await act('pet', {}); if (r && r.ok) { keep(r); S.view = 'pet'; render(); } return; }
  // ficha / record
  if (d.sel) { S.sel = Number(d.sel); S.sure = null; SFX.play('tick', 0.3); return render(); }
  if (d.ptab) { S.ptab = d.ptab; S.sure = null; return render(); }
  if (d.pact) { const r = await act(d.pact, { id: S.sel }); if (r && r.ok) { SFX.play('drop'); setTimeout(async () => { const pr = await act('pet', { id: S.sel }); if (pr && pr.ok) { keep(pr); render(); } }, 900); } return; }
  if (d.trick) { act('wheel', { id: S.sel, act: 'trick:' + d.trick }); return; }
  if (d.train) { startTrain(S.sel, d.train); return; }
  if (d.care) { act('care', { id: S.sel, kind: d.care }); return; }
  if ('rename' in d) { const r = await act('rename', { id: S.sel, name: ($('#pRename') || {}).value || '' }); if (r && r.ok) { keep(r); SFX.play('drop'); render(); } return; }
  if ('gift' in d) { const r = await act('transfer', { id: S.sel, target: Number(($('#pGift') || {}).value) }); if (r && r.ok) { keep(r); S.sel = null; render(); } else SFX.play('bad'); return; }
  if ('release' in d) { if (S.sure !== 'release') { S.sure = 'release'; return render(); } S.sure = null; const r = await act('release', { id: S.sel }); if (r && r.ok) { keep(r); S.sel = null; render(); } return; }
  // roda / wheel
  if (d.wpet) { S.wpet = Number(d.wpet); S.wsub = null; S.hover = null; SFX.play('tick', 0.3); return render(); }
  if ('wback' in d) { S.wsub = null; S.hover = null; return render(); }
  if (d.wa) {
    const p = (S.d.pets || []).find((x) => x.id === S.wpet);
    const list = S.wsub === 'tricks' ? [] : wheelActs(p || {});
    const a = list[Number(d.i)];
    if (a && !a.ok) { SFX.play('bad', 0.5); return; }
    if (d.wa === 'tricks') { S.wsub = 'tricks'; S.hover = null; return render(); }
    const map = { pet: 'care:pet', feed: p && p.bird ? 'care:seed' : 'care:feed' };
    SFX.play('tick', 0.3);
    act('wheel', { id: S.wpet, act: map[d.wa] || d.wa });
    return;
  }
  // veterinário / vet
  if (d.vsel) { S.vsel = Number(d.vsel); return render(); }
  if (d.vet) { const r = await act('vetDo', { id: S.vsel, service: d.vet }); if (r && r.ok) { keep(r); SFX.play('chime'); render(); } else SFX.play('bad'); return; }
  // bolsa / satchel
  if (d.use) { act('use', { name: d.use }); return; }
  // abrigo e pet de rua / shelter & stray
  if (d.sgive) { const id = Number(d.sgive); if (S.sure !== 'give' + id) { S.sure = 'give' + id; return render(); } S.sure = null; const r = await act('shelterGive', { id }); if (r && r.ok) { keep(r); SFX.play('chime'); render(); } else SFX.play('bad'); return; }
  if ('sgo' in d) { strayTry(); return; }
  if ('fitcam' in d) { act('fitView'); return; }
  if ('fitreset' in d) { const r = await act('fitReset'); if (r && r.ok && S.fit) { S.fit.pos = r.pos.map(Number); S.fit.rot = r.rot.map(Number); fitDraw(); } return; }
  if (d.fitdone !== undefined) { fitDone(d.fitdone === '1'); return; }
  if ('stake' in d) { strayFinish(true, ($('#sgName') || {}).value || ''); return; }
  if ('squit' in d) { strayQuit(); return; }
  // minijogo / minigame
  if (d.dir) { answer(Number(d.dir)); return; }
  if ('gquit' in d) { endTrain(true); if (S.view === 'pet') { $('#panel').hidden = false; render(); } return; }
  if ('gdone' in d) { $('#game').hidden = true; if (S.view === 'pet') { $('#panel').hidden = false; const pr = await act('pet', { id: S.sel }); if (pr && pr.ok) keep(pr); render(); } return; }
  // mestre / master
  if (d.atab) { S.atab = d.atab; S.sure = null; return render(); }
  // regiões / regions
  if ('rgnew' in d) { const p = await act('regHere'); S.reg = { id: null, name: '', on: true, x: p && p.x, y: p && p.y, z: p && p.z, r: 40, animals: [{ model: 'a_c_deer_01', max: 3 }] }; return render(); }
  if (d.rgopen) { regRead(); const id = Number(d.rgopen); if (S.reg && S.reg.id === id) { S.reg = null; return render(); } const r = ((S.d.admin || {}).regions || []).find((x) => x.id === id); S.reg = r ? JSON.parse(JSON.stringify(r)) : null; if (S.reg) S.reg.animals = S.reg.animals || []; S.sure = null; return render(); }
  if ('rgsw' in d) { if (S.reg) { regRead(); S.reg.on = S.reg.on === false; } return render(); }
  if ('rghere' in d) { regRead(); const p = await act('regHere'); if (p && p.ok && S.reg) Object.assign(S.reg, { x: p.x, y: p.y, z: p.z }); return render(); }
  if ('rgplace' in d) { regRead(); return act('regPlace', { name: S.reg && S.reg.name }); }
  if ('rgtp' in d) { regRead(); return act('tp', { x: S.reg.x, y: S.reg.y, z: S.reg.z }); }
  if ('rgadd' in d) { regRead(); S.reg.animals.push({ model: '', max: 2 }); return render(); }
  if (d.rgadel) { regRead(); S.reg.animals.splice(Number(d.rgadel), 1); return render(); }
  if (d.rgday) { regRead(); const [i, dd] = d.rgday.split(':').map(Number); const x = S.reg.animals[i]; x.days = x.days || []; const k = x.days.indexOf(dd); if (k >= 0) x.days.splice(k, 1); else x.days.push(dd); return render(); }
  if ('rgsave' in d) {
    regRead();
    const r = S.reg;
    if (!r || r.x == null) { toast(T('rg_nopos'), 'error'); return; }
    r.animals = r.animals.filter((x) => x.model);
    if (!r.animals.length) { toast(T('rg_needmodel'), 'error'); return render(); }
    const res = await admin({ op: 'regSave', region: { id: r.id, name: r.name, on: r.on !== false, x: r.x, y: r.y, z: r.z, r: r.r, animals: r.animals.map((x) => ({ model: x.model, max: x.max, from: x.from, to: x.to, days: x.days })) } });
    if (res && res.saved) { const n = (S.d.admin.regions || []).find((x) => x.id === res.saved); S.reg = n ? JSON.parse(JSON.stringify(n)) : null; SFX.play('chime', 0.4); render(); }
    return;
  }
  if ('rgclear' in d) { return admin({ op: 'regClear', id: S.reg.id }); }
  if ('rgdel' in d) { const id = S.reg.id; if (S.sure !== 'rg' + id) { S.sure = 'rg' + id; return render(); } S.sure = null; S.reg = null; return admin({ op: 'regDelete', id }); }
  if (d.new) { const t = (S.d.admin.types || {})[d.new]; return act('place', { type: d.new, mode: t && t.mode }); }
  if (d.psave) { const box = b.closest('[data-pid]'); return admin({ op: 'pointSave', point: { id: Number(d.psave), type: (S.d.admin.points.find((p) => p.id === Number(d.psave)) || {}).type, label: fv(box, 'label'), mode: fv(box, 'mode') } }); }
  if (d.pmove) { const p = S.d.admin.points.find((x) => x.id === Number(d.pmove)); return act('place', { id: p.id, type: p.type, mode: p.mode, label: p.label }); }
  if (d.ptp) { const p = S.d.admin.points.find((x) => x.id === Number(d.ptp)); return act('tp', { x: p.x, y: p.y, z: p.z }); }
  if (d.pdel) return admin({ op: 'pointDelete', id: Number(d.pdel) });
  if (d.open) { S.open = S.open === d.open ? null : d.open; return render(); }
  if (d.cantog) { b.classList.toggle('on'); return; }
  if ('nsp' in d) { const m = ($('#nsModel') || {}).value; if (m) { await admin({ op: 'cfgPetNew', model: m, kind: ($('#nsKind') || {}).value }); const l = S.cfg.pets[S.cfg.pets.length - 1]; if (l) { S.open = 'p:' + l.id; render(); } } return; }
  if (d.spsave) {
    const box = $(`[data-spid="${d.spsave}"]`); const can = {};
    $$('[data-cantog]', box).forEach((x) => { if (x.classList.contains('on')) can[x.dataset.cantog] = true; });
    return admin({ op: 'cfgPet', id: d.spsave, data: { label: { pt: fv(box, 'lpt'), en: fv(box, 'len') }, model: fv(box, 'model'), kind: fv(box, 'kind'), price: Number(fv(box, 'price')), rarity: fv(box, 'rarity'),
      season: fv(box, 'season'), coats: Number(fv(box, 'coats')), can, off: !box.querySelector('[data-sw]').classList.contains('on') } });
  }
  if (d.spreset) return admin({ op: 'cfgPetReset', id: d.spreset });
  if (d.spdel) { S.open = null; return admin({ op: 'cfgPetDel', id: d.spdel }); }
  if (d.isave) { const box = $(`[data-iname="${d.isave}"]`); return admin({ op: 'cfgItem', name: d.isave, price: Number(fv(box, 'price')), sell: Number(fv(box, 'sell')), off: !box.querySelector('[data-sw]').classList.contains('on') }); }
  if ('rsave' in d) {
    const box = $('[data-rules]'); const needs = {}, vet = {};
    $$('[data-need]', box).forEach((x) => { needs[x.dataset.need] = { out: Number(fv(x, 'out')), home: Number(fv(x, 'home')) }; });
    $$('[data-vp]', box).forEach((x) => { vet[x.dataset.vp] = Number(fv(x, 'price')); });
    return admin({ op: 'cfgRules', data: { owned: Number(fv(box, 'owned')), out: Number(fv(box, 'out')), places: Number(fv(box, 'places')), growHours: Number(fv(box, 'growHours')), faintMinutes: Number(fv(box, 'faintMinutes')),
      rotationHours: Number(fv(box, 'rotationHours')), treasureCd: Number(fv(box, 'treasureCd')), needs, vet } });
  }
  if ('resetall' in d) { if (S.sure !== 'all') { S.sure = 'all'; return render(); } S.sure = null; return admin({ op: 'cfgResetAll' }); }
  if (d.m) {
    const t = Number(d.t), op = { op: d.m, target: t, pet: Number(d.p) };
    if (d.m === 'givePet') { op.species = $(`#gs${t}`).value; op.name = $(`#gn${t}`).value; }
    if (d.m === 'levelPet') op.level = Number($(`#lv${t}_${d.p}`).value);
    return admin(op);
  }
});
document.addEventListener('mouseover', (e) => {
  if (S.view !== 'wheel') return;
  const n = e.target.closest('.wnode');
  const i = n ? Number(n.dataset.i) : null;
  if (i !== S.hover) { S.hover = i; if (i != null) SFX.play('tick', 0.12); vWheel(); }
});
/* ------------------------------------------------------------------ ver de perto / look closer */
function pvDraw() {
  const v = S.pv; if (!v) return;
  const c = ((S.d && S.d.catalog) || []).find((x) => x.id === v.id) || { label: v.id, coats: 1 };
  $('#pv').innerHTML = `<div class="pvt"><span class="sticker">${IC.eye}</span><div><small>${T('preview')}</small><b>${esc(c.label)}</b></div></div>
    <div class="btns"><button class="ib" data-pvrot="-25" title="${T('pv_rot')}">${IC.arrow.replace('<svg', '<svg style="transform:rotate(-90deg)"')}</button><button class="ib" data-pvrot="25" title="${T('pv_rot')}">${IC.arrow.replace('<svg', '<svg style="transform:rotate(90deg)"')}</button>
      <button class="ib" data-pvzoom="-0.4" title="${T('pv_zoom')}">${IC.plus}</button><button class="ib" data-pvzoom="0.4" title="${T('pv_zoom')}"><svg viewBox="0 0 24 24"><path d="M5 12h14"/></svg></button>
      ${c.coats > 1 ? `<button class="ib" data-pvcoat="-1">‹</button><span class="chip">${T('coat')} <b>${roman(v.coat)}</b></span><button class="ib" data-pvcoat="1">›</button>` : ''}
      <button class="btn sm" data-pvback>${T('pv_back')}</button></div><div class="sm muted">${T('pv_keys')}</div>`;
}
function pvStart(id) {
  S.pv = { id, coat: S.coat || 1 };
  $('#panel').hidden = true; $('#pv').hidden = false;
  pvDraw();
  act('preview', { id, coat: S.pv.coat });
}
function pvCoat(dir) {
  const v = S.pv; if (!v) return;
  const c = ((S.d && S.d.catalog) || []).find((x) => x.id === v.id) || { coats: 1 };
  v.coat = ((v.coat - 1 + dir + c.coats) % c.coats) + 1;
  S.coat = v.coat;
  pvDraw();
  act('preview', { id: v.id, coat: v.coat });
}
function pvEnd() {
  if (!S.pv) return;
  S.pv = null; $('#pv').hidden = true;
  act('previewEnd');
  if (S.view) { $('#panel').hidden = false; render(); }
}
document.addEventListener('keydown', (e) => {
  if (S.pv) {
    const k = e.key;
    if (k === 'Escape' || k === 'Backspace') { e.preventDefault(); return pvEnd(); }
    if (k === 'ArrowLeft' || k === 'a') { e.preventDefault(); return act('previewCtl', { rot: -15 }); }
    if (k === 'ArrowRight' || k === 'd') { e.preventDefault(); return act('previewCtl', { rot: 15 }); }
    if (k === 'ArrowUp' || k === 'w') { e.preventDefault(); return act('previewCtl', { zoom: -0.3 }); }
    if (k === 'ArrowDown' || k === 's') { e.preventDefault(); return act('previewCtl', { zoom: 0.3 }); }
    return;
  }

  if (S.fit) {
    const st = e.shiftKey ? 0.005 : 0.02, rs = e.shiftKey ? 1 : 5, f = S.fit;
    const K = { KeyA: ['x', -st], KeyD: ['x', st], KeyW: ['y', st], KeyS: ['y', -st], KeyQ: ['z', st], KeyE: ['z', -st], KeyZ: ['rz', -rs], KeyC: ['rz', rs] }[e.code];
    if (K) { e.preventDefault(); const d = FITS.find((x) => x[0] === K[0]); fitSetVal(K[0], f[d[1]][d[2]] + K[1]); return; }
    if (e.key === 'Enter') { e.preventDefault(); fitDone(true); return; }
    if (e.key === 'Escape') { e.preventDefault(); fitDone(false); return; }
    return;
  }
  if (S.stray) {
    if (S.stray.stage === 'play' && (e.code === 'Space' || e.code === 'Enter')) { e.preventDefault(); if (!e.repeat) strayTry(); return; }
    if (S.stray.stage === 'name' && e.key === 'Enter') { e.preventDefault(); strayFinish(true, ($('#sgName') || {}).value || ''); return; }
    if (e.key === 'Escape' && (S.stray.stage === 'play' || S.stray.stage === 'name')) { e.preventDefault(); strayQuit(); return; }
    return;
  }
  if (S.game && S.game.i >= 0) {
    const dir = DIRS.findIndex((x) => x && x.k.includes(e.code));
    if (dir > 0) { e.preventDefault(); if (!e.repeat) answer(dir); return; }
  }
  if (e.key === 'Escape') { if (S.view === 'wheel' && S.wsub) { S.wsub = null; return render(); } close(); }
});

/* ------------------------------------------------------------------ mensagens do jogo / game messages */
function toast(text, kind) {
  const el = document.createElement('div');
  el.className = `toast ${kind || 'info'}`; el.innerHTML = `<div>${esc(text)}</div>`;
  $('#toasts').appendChild(el);
  setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 350); }, 4200);
}
function aimHud(m) {
  const el = $('#aimhud');
  if (!m.show) { el.hidden = true; return; }
  el.hidden = false; el.classList.toggle('lock', !!m.lock);
  el.querySelector('.ah-title').textContent = m.title || '';
  el.querySelector('.ah-target').textContent = m.target || '';
  el.querySelector('.ah-info').textContent = m.info || '';
  el.querySelector('.ah-keys').innerHTML = (m.keys || []).map(([k, v]) => `<span><kbd>${esc(k)}</kbd>${esc(v)}</span>`).join('');
}
function hint(m) {
  const el = $('#hint');
  if (!m.show) { el.hidden = true; return; }
  el.hidden = false;
  el.innerHTML = `<b>${esc(m.title || '')}</b><span class="hk"><kbd>${esc(m.key || 'ALT')}</kbd></span>`;
}
function altMenu(m) {
  const el = $('#altmenu');
  if (!m.show) { el.hidden = true; el.innerHTML = ''; return; }
  el.hidden = false;
  el.innerHTML = (m.groups || []).map((g) => `<div class="am-g"><div class="am-t">${esc(g.title)}</div>${g.items.map((x, n) =>
    `<button class="am-i" data-am="${esc(g.id)}" data-ai="${x.i}"><kbd>${n === 0 ? esc(m.key || 'ALT') : n + 1}</kbd>${esc(x.label)}</button>`).join('')}</div>`).join('');
  SFX.play('tick', 0.2);
}
document.addEventListener('mousedown', (e) => {
  const b = e.target.closest('[data-am]');
  if (!b) return;
  post('altChoose', { id: b.dataset.am, i: Number(b.dataset.ai) });
});
// HUD dos pets fora / HUD of pets out
function hud(m) {
  LANG = m.lang || LANG;
  const el = $('#hud');
  const list = m.list || [];
  if (!list.length) { el.hidden = true; return; }
  el.hidden = false;
  el.innerHTML = list.map((p) => `<div class="hcard"><span class="hic">${kindI(p.kind)}</span><div class="grow"><div class="hn"><b>${esc(p.name)}</b><small>${T('hud_lv')}${p.level}</small></div>
    <div class="hbars">${['hunger', 'thirst', 'fun', 'energy'].map((k) => `<span title="${T('n_' + k)}">${NEEDI[k]}${bar(p.needs && p.needs[k])}</span>`).join('')}</div>${bar(p.health, 'hp')}</div></div>`).join('');
}
function treasure(m) {
  const el = $('#treasure');
  if (!m.on) { el.hidden = true; return; }
  LANG = m.lang || LANG;
  el.hidden = false;
  const p = m.p || 0;
  const txt = p > 0.85 ? T('tr_hot') : p > 0.5 ? T('tr_warm') : T('tr_cold');
  el.innerHTML = `<span class="pi">${IC.chest}</span><div><small>${T('treasure')} · ${esc(m.name || '')}</small><b>${txt}</b>${bar(p * 100, p > 0.85 ? 'hot' : '')}</div>`;
}
function levelUp(m) {
  LANG = m.lang || LANG;
  const el = $('#levelup');
  el.innerHTML = `<span class="n">${m.level}</span><div><small>${T('lvup')}</small><b>${esc(m.label || '')}</b></div>`;
  el.hidden = false; el.style.animation = 'none'; void el.offsetWidth; el.style.animation = '';
  setTimeout(() => { el.hidden = true; }, 4700);
}
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'open') open(m);
  else if (m.action === 'close') { $('#panel').hidden = true; $('#wheel').hidden = true; if (!S.game) $('#game').hidden = true; S.view = null; }
  else if (m.action === 'toast') toast(m.text, m.kind);
  else if (m.action === 'regPlaced') { if (S.reg) { Object.assign(S.reg, m.pos); S.atab = 'regions'; if (S.view === 'admin') render(); } }
  else if (m.action === 'sfx') SFX.play(m.kind, m.vol);
  else if (m.action === 'aim') aimHud(m);
  else if (m.action === 'hint') hint(m);
  else if (m.action === 'altmenu') altMenu(m);
  else if (m.action === 'hud') hud(m);
  else if (m.action === 'treasure') treasure(m);
  else if (m.action === 'levelup') levelUp(m);
  else if (m.action === 'stray') startStray(m);
  else if (m.action === 'fit') { if (m.show) fitOpen(m); else { S.fit = null; $('#fit').hidden = true; } }
});

/* ------------------------------------------------------------------ prévia no navegador (fora do jogo) */
function MOCK(name, data) {
  const st = MOCK.st;
  if (name !== 'act') return Promise.resolve(st);
  const d = data.data || {};
  switch (data.name) {
    case 'shelterGive': return Promise.resolve(Object.assign({ ok: true }, st));
    case 'strayDone': return Promise.resolve({ ok: true, name: d.name || 'Vira-lata De Rua' });
    case 'trainStart': return Promise.resolve({ ok: true, seq: [1, 3, 2, 4, 1], window: 1.6, label: 'Rolar' });
    case 'admin': return Promise.resolve({ ok: true, admin: MOCK.admin, cfg: MOCK.cfg });
    default: return Promise.resolve(Object.assign({ ok: true }, st));
  }
}
if (!IN_GAME) {
  const P = (id, name, species, label, kind, level, extra) => Object.assign({ id, name, species, label, kind, level, xp: level * 40, lvFrom: level * 30, lvTo: level * 60, grow: 0.62, gender: 'm', age: 3,
    needs: { hunger: 72, thirst: 40, fun: 85, clean: 20, energy: 66 }, health: 90, mood: 57, out: true, traits: ['Brincalhão', '???'], stats: { fetch: 12, treasure: 3, tricks: 20 },
    can: { fetch: { ok: true, level: 2 }, dig: { ok: true, level: 3 }, guard: { ok: false, level: 5 } },
    tricks: [{ id: 'sentar', label: 'Sentar', level: 1, p: 100, ok: true }, { id: 'rolar', label: 'Rolar', level: 3, p: 40, ok: true }, { id: 'morto', label: 'Fingir de Morto', level: 5, p: 0, ok: false }] }, extra || {});
  const items = { gp_racao: { label: 'Ração', lore: 'Um pote de ração.', useable: true }, gp_agua: { label: 'bebedouro', useable: true }, gp_petisco: { label: 'Petisco', useable: true }, gp_bola: { label: 'Bola', useable: true },
    gp_osso: { label: 'Osso de Brinquedo', useable: true }, gp_escova: { label: 'Escova', useable: true }, gp_remedio: { label: 'Remédio Veterinário', useable: true },
    gp_tonico: { label: 'Tônico Reanimador', useable: true }, gp_moeda: { label: 'Moeda 1888' }, gp_trufa: { label: 'Trufa' }, gp_alpiste: { label: 'Alpiste', useable: true } };
  const R = (id, label, kind, rarity, price, avail, extra) => Object.assign({ id, label, kind, rarity, price, avail, lore: 'Esperto, leal e sempre com fome.', coats: 4, can: { fetch: true, dig: true }, inSeason: true,
    rarityLabel: { comum: 'Comum', incomum: 'Incomum', raro: 'Raro', lendario: 'Lendário' }[rarity], color: { comum: '#9ca1a8', incomum: '#80858e', raro: '#787e88', lendario: '#828790' }[rarity] }, extra || {});
  MOCK.st = {
    ok: true, lang: 'pt', framework: 'rsg', items, counts: { gp_racao: 4, gp_petisco: 6, gp_moeda: 3, gp_trufa: 1, gp_escova: 1, gp_agua: 2 },
    pets: [P(1, 'Bob', 'viralata', 'Vira-lata', 'dog', 4), P(2, 'Mia', 'gato', 'Gato', 'cat', 2, { out: false, can: {} }), P(3, 'Louro', 'papagaio', 'Papagaio', 'bird', 3, { bird: true, can: { shoulder: { ok: true, level: 1 }, fly: { ok: true, level: 2 } }, mode: 'shoulder' })],
    maxOwned: 4, maxOut: 2, season: 'outono', seasonLabel: 'Outono', rotateIn: 18000,
    catalog: [R('viralata', 'Vira-lata', 'dog', 'comum', 40, true), R('husky', 'Husky', 'dog', 'raro', 160, false, { inSeason: false, seasonLabel: 'Inverno' }), R('raposa', 'Raposa', 'fox', 'raro', 140, true, { stock: 2, seasonLabel: 'Outono' }),
      R('gato', 'Gato', 'cat', 'comum', 35, true, { coats: 6 }), R('papagaio', 'Papagaio', 'bird', 'raro', 220, true, { stock: 1 }), R('porco', 'Porquinho', 'pig', 'comum', 60, true), R('rufus', 'Cão Lendário', 'dog', 'lendario', 350, false, { stock: 0 }), R('guaxinim', 'Guaxinim', 'critter', 'incomum', 90, true, { stock: 3 })],
    shop: [{ name: 'gp_racao', price: 3 }, { name: 'gp_agua', price: 2 }, { name: 'gp_petisco', price: 2 }, { name: 'gp_bola', price: 6 }, { name: 'gp_escova', price: 8 }],
    sell: [{ name: 'gp_moeda', sell: 3 }, { name: 'gp_trufa', sell: 8 }],
    services: [{ id: 'cura', label: 'Consulta e cura', lore: 'Vida cheia.', price: 8 }, { id: 'reviver', label: 'Reanimar', lore: 'Para pets desmaiados.', price: 20 }, { id: 'vacina', label: 'Vacina', lore: '7 dias mais devagar.', price: 15 }],
  };
  MOCK.admin = { types: { loja: { label: 'Loja de Pets', mode: 'npc' }, vet: { label: 'Veterinário', mode: 'npc' } }, points: [{ id: 1, type: 'loja', mode: 'npc', x: 0, y: 0, z: 0, label: '' }], db: 'mysql',
    regions: [{ id: 1, name: 'Bosque de Valentine', on: true, x: -280.4, y: 790.2, z: 118.3, r: 60, alive: 5, host: 'Athenas', animals: [{ model: 'a_c_deer_01', max: 4 }, { model: 'a_c_rabbit_01', max: 3, from: 6, to: 19, days: [0, 6] }] },
      { id: 2, name: 'Pântano', on: false, x: 2100, y: -600, z: 41, r: 120, alive: 0, animals: [{ model: 'a_c_alligator_01', max: 2 }] }],
    regionModels: ['a_c_deer_01', 'a_c_rabbit_01', 'a_c_alligator_01'], regionCfg: { min: 5, max: 300, perRegion: 12 },
    players: [{ id: 1, name: 'Athenas', pets: [{ id: 1, name: 'Bob', label: 'Vira-lata', level: 4, health: 90 }] }], species: [{ id: 'viralata', label: 'Vira-lata' }], logs: [{ t: 1700000000, who: 'Athenas', kind: 'adopt', text: 'adotou Bob' }] };
  MOCK.cfg = { kinds: ['bird', 'cat', 'dog'], rarities: [{ id: 'comum', label: 'Comum' }, { id: 'raro', label: 'Raro' }], seasons: [{ id: 'all', label: 'O ano todo' }, { id: 'outono', label: 'Outono' }], cans: ['fetch', 'dig', 'hunt', 'guard', 'track', 'shoulder', 'cage', 'fly'],
    pets: [{ id: 'viralata', model: 'a_c_dogstreet_01', kind: 'dog', label: { pt: 'Vira-lata', en: 'Mutt' }, price: 40, rarity: 'comum', season: 'all', coats: 4, can: { fetch: true } }],
    items: [{ name: 'gp_racao', label: 'Ração', price: 3, sell: 0 }], vet: [{ id: 'cura', label: 'Consulta', price: 8 }], needs: [{ id: 'hunger', out: 6, home: 2 }],
    rules: { owned: 4, out: 2, places: 3, growHours: 48, faintMinutes: 30, rotationHours: 24, treasureCd: 8 } };
  const q = new URLSearchParams(location.search);
  const view = q.get('view') || 'shop';
  setTimeout(() => {
    if (q.get('atab')) S.atab = q.get('atab');
    if (q.get('reg')) S.reg = JSON.parse(JSON.stringify(MOCK.admin.regions[0]));
    const data = Object.assign({}, MOCK.st);
    if (view === 'admin') data.admin = MOCK.admin;
    if (view === 'wheel') data.focus = 1;
    if (view === 'shelter') Object.assign(data, { pets: data.pets.map((p, i) => Object.assign({}, p, { stray: i !== 1, reward: 30 + i * 12 })), onlyRescued: true, max: 6,
      waiting: [{ name: 'Pipoca', label: 'Gato', kind: 'cat', mine: true, left: 74 }, { name: 'Trovão', label: 'Husky', kind: 'dog', left: 12 }], spots: [{ name: 'Saint Denis', n: 2 }, { name: 'Valentine', n: 1 }] });
    open({ action: 'open', view, lang: 'pt', data });
    if (q.get('hud')) hud({ list: MOCK.st.pets.slice(0, 2) });
    if (q.get('train')) startTrain(1, 'rolar');
    if (q.get('fit')) fitOpen({ name: 'Bob', pos: [0, -0.12, 0.5], rot: [0, 0, 90] });
    if (q.get('stray')) startStray({ label: 'Vira-lata', kind: 'dog', rarity: 'Comum', color: '#9ca1a8', game: { hits: 4, misses: 3, speed: 1, zone: 22 } });
    if (q.get('treasure')) treasure({ on: true, p: 0.7, name: 'Bob' });
  }, 50);
}


// ============================================================================
// Garden · resultado pequeno no canto da tela (some sozinho) · padrão de todos os crafts
// ============================================================================
function gardenDone(o) {
  o = o || {};
  let w = document.getElementById('gardenDone');
  if (!w) { w = document.createElement('div'); w.id = 'gardenDone'; document.body.appendChild(w); }
  const e = (s) => String(s == null ? '' : s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const n = Math.max(0, Math.min(3, o.stars | 0));
  const st = n ? `<span class="ud-st">${'★'.repeat(n)}${'☆'.repeat(3 - n)}</span>` : '';
  const ico = o.img ? `<img src="${e(o.img)}" alt="" onerror="this.style.display='none'">` : `<span class="ud-ic">${o.bad ? '✕' : '✓'}</span>`;
  w.className = 'garden-done' + (o.bad ? ' bad' : '');
  w.innerHTML = `<div class="ud-row">${ico}<div class="ud-tt"><b>${e(o.title)}</b><small>${st}${st && o.sub ? ' · ' : ''}${e(o.sub || '')}</small></div></div>`;
  w.hidden = false;
  w.style.animation = 'none'; void w.offsetWidth; w.style.animation = '';
  clearTimeout(gardenDone.t);
  gardenDone.t = setTimeout(() => { w.hidden = true; }, o.ms || 5000);
}

// Garden: barra padrão (Garden-UI) — só a barra e o texto, acima do HUD; o boneco fica parado e a câmera livre (X cancela)
async function gardenWork(label, ms, refocus) {
  const r = await post('gardenWork', { label: String(label || ''), ms: Math.round(ms), refocus: !!refocus });
  return r === true || (r && r.ok === true);
}
