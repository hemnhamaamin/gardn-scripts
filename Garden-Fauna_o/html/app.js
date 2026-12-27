/* ==========================================================================
   Garden Fauna · Bestiário (NUI)
   ========================================================================== */
const RES = (() => { try { return GetParentResourceName(); } catch (e) { return 'Garden-Fauna'; } })();
const post = (cb, data = {}) => fetch(`https://${RES}/${cb}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(data)
}).then(r => r.json()).catch(() => null);
const $ = s => document.querySelector(s);
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const FALLBACK = "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64'><path d='M14 40c0-12 8-20 18-20s18 8 18 20c0 6-4 10-8 10H22c-4 0-8-4-8-10z' fill='%238a6e4c' opacity='.35'/><circle cx='24' cy='16' r='5' fill='%238a6e4c' opacity='.35'/><circle cx='40' cy='16' r='5' fill='%238a6e4c' opacity='.35'/></svg>";

/* ---------------------------------------------------------------- idioma */
const ED = 'fauna';   // edição: fauna | flora
const EDT = {
    pt: {
        book_title: 'BESTIÁRIO FAUNA', book_lead: 'Diário de campo da fauna: observe, fotografe, colete amostras e catalogue os bichos da fronteira.',
        lh_line: 'Expedição Naturalista · Fauna',
        news_body: (n, c, ti) => `Segundo relatos recentes, ${n}, conhecido(a) entre os colegas como ${ti}, já registrou ${c} espécies da fauna da fronteira, munido de binóculo, câmera e muita paciência.`,
        news_foot: 'Gazeta da Fronteira · Edição da Fauna',
        hint_desc: 'Cada página rasgada revela onde e quando encontrar um animal raro (ou uma lenda) que você ainda não registrou. Use a página no inventário para colá-la no livro.',
    },
    en: {
        book_title: 'FAUNA BESTIARY', book_lead: "The fauna field journal: observe, photograph, sample and catalogue the wildlife of the frontier.",
        lh_line: 'Naturalist Expedition · Fauna',
        news_body: (n, c, ti) => `According to recent reports, ${n}, known among colleagues as ${ti}, has already recorded ${c} species of frontier wildlife, armed with binoculars, a camera and plenty of patience.`,
        news_foot: 'Frontier Gazette · Fauna Edition',
        hint_desc: 'Each torn page reveals where and when to find a rare animal (or a legend) you have not recorded yet. Use the page from your inventory to paste it into the book.',
    },
};
const T = {
    pt: {
        lh_line: 'Expedição Naturalista · Fronteira', habitat: 'Habitat', catalogued: 'catalogadas', report: 'Relatório de campo', stats_title: 'Registros',
        signed: 'assinado pelo naturalista', news_head: 'Novas espécies catalogadas na fronteira', news_kick: n => `O diário de ${n} segue enchendo de páginas`,
        news_body: (n, c, ti) => `Segundo relatos recentes, ${n}, conhecido(a) entre os colegas como ${ti}, já registrou ${c} espécies entre animais e plantas da fronteira, munido de binóculo, câmera e muita paciência.`,
        news_body2: (l, s) => `Fala-se ainda em ${l} criaturas lendárias avistadas e ${s} selos de cera conquistados. A Sociedade Naturalista acompanha os trabalhos com entusiasmo.`,
        news_foot: 'Gazeta da Fronteira · Edição do Naturalista', collection: 'Coleção', hint_teaser: '…perto do riacho, quando a névoa…', order_form: 'Ficha de recompensas', rank_head: 'Os maiores naturalistas', rank_kick: 'Ranking atualizado a cada 5 minutos',
        book_title: 'BESTIÁRIO', book_lead: 'Diário de campo do naturalista: observe, registre, colete e catalogue a vida da fronteira.',
        points: 'pontos', close: 'Fechar', cancel_x: '[X] cancelar', level_up: 'Subiu de nível', new_species: 'NOVA ESPÉCIE',
        torn_kicker: 'PÁGINA RASGADA', hint_paste: 'Colar no Bestiário',
        tab_home: 'Resumo', tab_animals: 'Animais', tab_fish: 'Peixes', tab_horses: 'Cavalos', tab_plants: 'Herbário', tab_legend: 'Lendários', tab_cols: 'Coleções',
        tab_hints: 'Pistas', tab_rewards: 'Recompensas', tab_rank: 'Ranking', tab_admin: 'Admin',
        all: 'Todos', search: 'Procurar no livro…', unknown: 'Espécie desconhecida', unknown_short: '? ? ?',
        cat_mammal: 'Mamíferos', cat_bird: 'Aves', cat_reptile: 'Répteis', cat_amphibian: 'Anfíbios', cat_fish: 'Peixes', cat_domestic: 'Domésticos', cat_horse: 'Cavalo',
        g_lake: 'Lago', g_river: 'Rio', g_swamp: 'Pântano', g_sea: 'Mar e litoral', g_draft: 'Tração', g_war: 'Guerra', g_race: 'Corrida', g_riding: 'Montaria', g_work: 'Trabalho',
        m_catch: 'Pescado', m_trophy: 'Troféu', m_ride: 'Montado', m_feather: 'Pena', how_feather: 'depenar + prensar', note_mark_feather: 'pena prensada', feather_btn: 'Prensar a pena', feather_ok: 'Pena prensada', how_catch: 'vara de pescar', how_trophy: 'peixe grande', how_ride: 'montar',
        note_mark_catch: 'pescado', note_mark_trophy: 'troféu', note_mark_ride: 'montado', fish_record: 'Recorde', fish_count: 'Pescados', coats_seen: 'Pelagens vistas',
        stats_fish: 'Peixes', stats_horses: 'Cavalos', col_fish: 'Peixes', col_horse: 'Cavalos', fish_sub: 'Pesque com a vara pra catalogar', horses_sub: 'Observe, fotografe e monte cada raça', trophy_rule: 'Troféu: o maior tamanho ou acima de',
        cat_herb: 'Ervas', cat_root: 'Raízes', cat_berry: 'Frutos', cat_mushroom: 'Cogumelos', cat_flower: 'Flores', cat_orchid: 'Orquídeas', cat_egg: 'Ovos', cat_tree: 'Árvores', t_editor: 'Editor de plantas e árvores', t_editor_d: 'Cadastre e edite plantas, árvores de insumo, props no mundo, itens e imagens (salvo no banco).', cat_legendary: 'Lendário',
        hab_swamp: 'Pântano', hab_forest: 'Floresta', hab_plains: 'Planície', hab_mountain: 'Montanha', hab_desert: 'Deserto', hab_farm: 'Fazenda', hab_coast: 'Litoral', hab_town: 'Cidade', hab_tropical: 'Tropical',
        m_study: 'Observado', m_record: 'Registrado', m_sample: 'Amostra', m_lens: 'Estudada', m_harvest: 'Colhida', m_press: 'Prensada',
        how_study: 'binóculo', how_record: 'câmera', how_sample: 'Varmint + kit', how_lens: 'lupa', how_harvest: 'tesoura', how_press: 'herbário',
        where: 'Onde encontrar', notes: 'Anotações de campo', no_notes: 'Nenhuma anotação ainda. Vá a campo!', not_sampleable: 'não dá amostra',
        press_btn: 'Prensar no herbário', you_have: 'Na bolsa', pressed_ok: 'Prensada', no_press: 'Ovos não vão para o herbário',
        diary: 'Diário do Naturalista', level: 'Nível', next: 'próximo', max_level: 'nível máximo', stats_animals: 'Animais', stats_plants: 'Herbário',
        stats_legend: 'Lendários', stats_seals: 'Selos', stats_samples: 'Amostras', stats_rescues: 'Resgates',
        recent: 'Anotações recentes', unlocks: 'Desbloqueios', next_rewards: 'No próximo nível',
        u_camera: 'Registrar com câmera', u_sample: 'Amostras com a Varmint', u_rescue: 'Resgate de animais', u_legendary: 'Lendários aparecem', u_pheromone: 'Usar feromônio', u_legendMap: 'Mapa de lendários',
        legend_sub: 'Criaturas de que só se ouve falar', where_legend: 'Território', cond_hidden: 'A condição para encontrá-lo está numa página rasgada…',
        cols_sub: 'Complete coleções e ganhe selos de cera', seal_reward: 'Selo', master_reward: 'Selo de Mestre', all_marks: 'todas as marcas',
        col_animal: 'Animais', col_plant: 'Herbário', col_legend: 'Lendas', progress: 'progresso',
        hints_sub: 'Pedaços de diários antigos', hints_mine: 'Pistas coladas', no_hints: 'Nenhuma pista colada ainda.', buy_hint: 'Comprar página',
        buy_hint_pts: 'Trocar por pontos', hint_shop: 'O mascate de papéis velhos', hint_desc: 'Cada página rasgada revela onde e quando encontrar uma espécie rara (ou uma lenda) que você ainda não registrou. Use a página no inventário para colá-la no livro.',
        your_money: 'Seu dinheiro', rewards_sub: 'Troque seus pontos de naturalista', archive: 'Arquivo de amostras', no_samples: 'Nenhuma amostra na bolsa.',
        archive_btn: 'Arquivar', redeem: 'Resgatar', min_level: 'nível', no_rewards: 'O dono do servidor ainda não cadastrou recompensas.',
        rank_sub: 'Os maiores naturalistas da fronteira', firsts: 'Primeiras descobertas do servidor', no_rank: 'Ninguém no ranking ainda.', species: 'espécies',
        admin_sub: 'Ferramentas do dono do servidor', rw_editor: 'Cadastrar recompensa', f_item: 'Item (nome)', f_label: 'Nome exibido', f_amount: 'Quantidade',
        f_cost: 'Custo em pontos', f_level: 'Nível mínimo', f_image: 'Imagem (opcional)', save: 'Salvar', del: 'Apagar', edit: 'Editar', new: 'Nova',
        tools: 'Ferramentas', t_mark: 'Marcar pontos de planta', t_mark_d: 'Ande pelo mapa e marque onde a planta escolhida sempre vai nascer.',
        t_model: 'Cadastrar modelo do mapa', t_model_d: 'Mire num arbusto/erva do mapa (YDR) e cadastre como planta coletável pra todo mundo. Modelos cadastrados', t_scan: 'Scanner de props (YDR)', t_scan_d: 'Lista no F8 os modelos perto de você para usar em Config.WorldPlants.', t_region: 'Ver distrito atual', t_region_d: 'Mostra o distrito do jogo e a região do Bestiário onde você está.',
        t_legend: 'Preview de lendário', t_legend_d: 'Mostra o lendário na sua frente; troque a pelagem com ← → e imprima no F8.', open: 'Abrir',
        item_missing: 'Esse item não existe no rsg-core.', searching: 'Procurando…', studying: 'Observando', done_study: '✓ já anotado', done_record: '✓ já registrado',
        cam_hint: 'clique para registrar', locked_lvl: 'nível', note_mark_study: 'observado', note_mark_record: 'registrado', note_mark_sample: 'amostra',
        note_mark_lens: 'lupa', note_mark_harvest: 'colhida', note_mark_press: 'prensada',
        new_note: 'Nova anotação', marked: 'Marcado', seal_got: 'Selo de cera conquistado', seal_master: 'Selo de Mestre conquistado',
        hours: (a, b) => ` entre ${a}h e ${b}h`, weather_on: w => ` em dias de ${w}`, or: ' ou ',
        h_plant: (n, w, c) => `Dizem que a ${n} cresce ${w}${c}. Leve a tesoura e não conte a ninguém.`,
        h_animal: (n, w, c) => `Vi um(a) ${n} ${w}${c}. Bicho arisco — chegue de mansinho, contra o vento.`,
        h_legend: (n, w, c) => `Os velhos caçadores falam de um(a) ${n} que ronda ${w}${c}. Leve dardos de sobra e muita paciência.`,
        in_regions: r => `pelos lados de ${r}`,
        w_rain: 'chuva', w_drizzle: 'garoa', w_shower: 'pancadas de chuva', w_thunderstorm: 'tempestade', w_thunder: 'trovoada', w_hurricane: 'furacão',
        w_fog: 'neblina', w_misty: 'névoa', w_overcastdark: 'céu fechado', w_overcast: 'céu nublado', w_snow: 'neve', w_sunny: 'sol', w_clouds: 'nublado', w_snowlight: 'neve fraca', w_blizzard: 'nevasca', w_highpressure: 'tempo firme', w_sleet: 'granizo fino', w_hail: 'granizo', w_sandstorm: 'tempestade de areia', w_snowclearing: 'fim de neve', w_groundblizzard: 'nevasca', w_whiteout: 'nevasca',
        q: ['ruim', 'boa', 'perfeita'], date_locale: 'pt-BR', archive_pts: 'pts',
    },
    en: {
        lh_line: 'Naturalist Expedition · Frontier', habitat: 'Habitat', catalogued: 'catalogued', report: 'Field report', stats_title: 'Records',
        signed: 'signed by the naturalist', news_head: 'New species catalogued on the frontier', news_kick: n => `${n}'s journal keeps filling up`,
        news_body: (n, c, ti) => `According to recent reports, ${n}, known among colleagues as ${ti}, has already recorded ${c} species of animals and plants across the frontier, armed with binoculars, a camera and plenty of patience.`,
        news_body2: (l, s) => `There is also talk of ${l} legendary creatures sighted and ${s} wax seals earned. The Naturalist Society follows the work with great enthusiasm.`,
        news_foot: 'Frontier Gazette · Naturalist Edition', collection: 'Collection', hint_teaser: '…near the creek, when the fog…', order_form: 'Reward order form', rank_head: 'The greatest naturalists', rank_kick: 'Ranking updated every 5 minutes',
        book_title: 'BESTIARY', book_lead: "The naturalist's field journal: observe, record, sample and catalogue the life of the frontier.",
        points: 'points', close: 'Close', cancel_x: '[X] cancel', level_up: 'Level up', new_species: 'NEW SPECIES',
        torn_kicker: 'TORN PAGE', hint_paste: 'Paste into the Bestiary',
        tab_home: 'Summary', tab_animals: 'Animals', tab_fish: 'Fish', tab_horses: 'Horses', tab_plants: 'Herbarium', tab_legend: 'Legendary', tab_cols: 'Collections',
        tab_hints: 'Clues', tab_rewards: 'Rewards', tab_rank: 'Ranking', tab_admin: 'Admin',
        all: 'All', search: 'Search the book…', unknown: 'Unknown species', unknown_short: '? ? ?',
        cat_mammal: 'Mammals', cat_bird: 'Birds', cat_reptile: 'Reptiles', cat_amphibian: 'Amphibians', cat_fish: 'Fish', cat_domestic: 'Domestic', cat_horse: 'Horse',
        g_lake: 'Lake', g_river: 'River', g_swamp: 'Swamp', g_sea: 'Sea & coast', g_draft: 'Draft', g_war: 'War', g_race: 'Race', g_riding: 'Riding', g_work: 'Work',
        m_catch: 'Caught', m_trophy: 'Trophy', m_ride: 'Ridden', m_feather: 'Feather', how_feather: 'pluck + press', note_mark_feather: 'feather pressed', feather_btn: 'Press the feather', feather_ok: 'Feather pressed', how_catch: 'fishing rod', how_trophy: 'big fish', how_ride: 'ride one',
        note_mark_catch: 'caught', note_mark_trophy: 'trophy', note_mark_ride: 'ridden', fish_record: 'Record', fish_count: 'Caught', coats_seen: 'Coats seen',
        stats_fish: 'Fish', stats_horses: 'Horses', col_fish: 'Fish', col_horse: 'Horses', fish_sub: 'Fish with a rod to catalogue', horses_sub: 'Observe, photograph and ride each breed', trophy_rule: 'Trophy: largest size or above',
        cat_herb: 'Herbs', cat_root: 'Roots', cat_berry: 'Berries', cat_mushroom: 'Mushrooms', cat_flower: 'Flowers', cat_orchid: 'Orchids', cat_egg: 'Eggs', cat_tree: 'Trees', t_editor: 'Plant & tree editor', t_editor_d: 'Create and edit plants, resource trees, world props, items and images (saved in the database).', cat_legendary: 'Legendary',
        hab_swamp: 'Swamp', hab_forest: 'Forest', hab_plains: 'Plains', hab_mountain: 'Mountain', hab_desert: 'Desert', hab_farm: 'Farm', hab_coast: 'Coast', hab_town: 'Town', hab_tropical: 'Tropical',
        m_study: 'Observed', m_record: 'Recorded', m_sample: 'Sampled', m_lens: 'Studied', m_harvest: 'Harvested', m_press: 'Pressed',
        how_study: 'binoculars', how_record: 'camera', how_sample: 'Varmint + kit', how_lens: 'lens', how_harvest: 'shears', how_press: 'herbarium',
        where: 'Where to find', notes: 'Field notes', no_notes: 'No notes yet. Go out in the field!', not_sampleable: 'no sample',
        press_btn: 'Press in herbarium', you_have: 'In satchel', pressed_ok: 'Pressed', no_press: 'Eggs do not go in the herbarium',
        diary: "Naturalist's Journal", level: 'Level', next: 'next', max_level: 'max level', stats_animals: 'Animals', stats_plants: 'Herbarium',
        stats_legend: 'Legendary', stats_seals: 'Seals', stats_samples: 'Samples', stats_rescues: 'Rescues',
        recent: 'Recent notes', unlocks: 'Unlocks', next_rewards: 'Next level',
        u_camera: 'Record with camera', u_sample: 'Varmint samples', u_rescue: 'Animal rescues', u_legendary: 'Legends appear', u_pheromone: 'Use pheromone', u_legendMap: 'Legendary map',
        legend_sub: 'Creatures only spoken of in whispers', where_legend: 'Territory', cond_hidden: 'The condition to find it is written on a torn page…',
        cols_sub: 'Complete collections and earn wax seals', seal_reward: 'Seal', master_reward: 'Master Seal', all_marks: 'all marks',
        col_animal: 'Animals', col_plant: 'Herbarium', col_legend: 'Legends', progress: 'progress',
        hints_sub: 'Scraps of old journals', hints_mine: 'Pasted clues', no_hints: 'No clues pasted yet.', buy_hint: 'Buy page',
        buy_hint_pts: 'Trade for points', hint_shop: 'The old paper peddler', hint_desc: 'Each torn page reveals where and when to find a rare species (or a legend) you have not recorded yet. Use the page from your inventory to paste it into the book.',
        your_money: 'Your money', rewards_sub: 'Trade your naturalist points', archive: 'Sample archive', no_samples: 'No samples in your satchel.',
        archive_btn: 'File', redeem: 'Redeem', min_level: 'level', no_rewards: 'The server owner has not added rewards yet.',
        rank_sub: 'The greatest naturalists of the frontier', firsts: 'Server first discoveries', no_rank: 'Nobody on the ranking yet.', species: 'species',
        admin_sub: 'Server owner tools', rw_editor: 'Register reward', f_item: 'Item (name)', f_label: 'Display name', f_amount: 'Amount',
        f_cost: 'Cost in points', f_level: 'Minimum level', f_image: 'Image (optional)', save: 'Save', del: 'Delete', edit: 'Edit', new: 'New',
        tools: 'Tools', t_mark: 'Mark plant spots', t_mark_d: 'Walk around and mark where the chosen plant will always grow.',
        t_model: 'Register map model', t_model_d: 'Aim at a map bush/herb (YDR) and register it as a harvestable plant for everyone. Registered models', t_scan: 'Prop scanner (YDR)', t_scan_d: 'Lists nearby models in F8 to use in Config.WorldPlants.', t_region: 'Show current district', t_region_d: 'Shows the game district and Bestiary region you are in.',
        t_legend: 'Legendary preview', t_legend_d: 'Spawns the legend in front of you; change the coat with ← → and print to F8.', open: 'Open',
        item_missing: 'This item does not exist in rsg-core.', searching: 'Searching…', studying: 'Observing', done_study: '✓ already noted', done_record: '✓ already recorded',
        cam_hint: 'click to record', locked_lvl: 'level', note_mark_study: 'observed', note_mark_record: 'recorded', note_mark_sample: 'sample',
        note_mark_lens: 'lens', note_mark_harvest: 'harvested', note_mark_press: 'pressed',
        new_note: 'New note', marked: 'Marked', seal_got: 'Wax seal earned', seal_master: 'Master seal earned',
        hours: (a, b) => ` between ${a}:00 and ${b}:00`, weather_on: w => ` on days of ${w}`, or: ' or ',
        h_plant: (n, w, c) => `They say ${n} grows ${w}${c}. Bring your shears and tell no one.`,
        h_animal: (n, w, c) => `I saw a ${n} ${w}${c}. Skittish thing — approach slowly, downwind.`,
        h_legend: (n, w, c) => `Old hunters speak of a ${n} roaming ${w}${c}. Bring plenty of darts and patience.`,
        in_regions: r => `around ${r}`,
        w_rain: 'rain', w_drizzle: 'drizzle', w_shower: 'showers', w_thunderstorm: 'storm', w_thunder: 'thunder', w_hurricane: 'hurricane',
        w_fog: 'fog', w_misty: 'mist', w_overcastdark: 'dark skies', w_overcast: 'overcast', w_snow: 'snow', w_sunny: 'sun', w_clouds: 'cloudy', w_snowlight: 'light snow', w_blizzard: 'blizzard', w_highpressure: 'clear skies', w_sleet: 'sleet', w_hail: 'hail', w_sandstorm: 'sandstorm', w_snowclearing: 'clearing snow', w_groundblizzard: 'blizzard', w_whiteout: 'whiteout',
        q: ['poor', 'good', 'perfect'], date_locale: 'en-US', archive_pts: 'pts',
    },
};
const S = { st: null, book: null, lang: 'pt', tab: 'home', filter: { animals: 'all', plants: 'all', cols: ED === 'flora' ? 'plant' : 'animal' }, q: '', sel: {}, items: null, editing: null };
const t = k => { const o = EDT[S.lang] || EDT.pt; if (o[k] !== undefined) return o[k]; const d = T[S.lang] || T.pt; return d[k] !== undefined ? d[k] : (T.pt[k] !== undefined ? T.pt[k] : k); };
const nm = d => d ? (typeof d.name === 'object' ? (d.name[S.lang] || d.name.pt) : d.name) : '?';
const img = f => f ? (String(f).startsWith('http') || String(f).startsWith('nui:') ? f : (S.st ? S.st.imagePath : '') + f) : FALLBACK;
const imgTag = (f, cls = '') => `<img class="${cls}" src="${esc(img(f))}" onerror="gnFb(this)" alt="">`;
window.gnFb = el => { el.onerror = null; el.src = FALLBACK; };
function hash(s) { let h = 2166136261; for (const c of String(s)) { h ^= c.charCodeAt(0); h = Math.imul(h, 16777619); } return h >>> 0; }
function rnd(seed) { let x = seed || 1; return () => { x ^= x << 13; x >>>= 0; x ^= x >> 17; x ^= x << 5; x >>>= 0; return x / 4294967296; }; }

function applyStatic() {
    document.documentElement.lang = S.lang === 'pt' ? 'pt-BR' : 'en';
    document.querySelectorAll('[data-i18n]').forEach(el => el.textContent = t(el.dataset.i18n));
    document.querySelectorAll('#lang button').forEach(b => b.classList.toggle('on', b.dataset.l === S.lang));
}

/* ---------------------------------------------------------------- dados */
const IDX = {};
function indexStatic() {
    IDX.all = {};
    for (const a of S.st.animals) IDX.all[a.id] = { kind: 'animal', def: a };
    for (const p of S.st.plants) IDX.all[p.id] = { kind: 'plant', def: p };
    for (const l of S.st.legendary) IDX.all[l.id] = { kind: 'legend', def: l };
    IDX.num = {};
    S.st.animals.forEach((a, i) => IDX.num[a.id] = i + 1);
    S.st.plants.forEach((p, i) => IDX.num[p.id] = i + 1);
    S.st.legendary.forEach((l, i) => IDX.num[l.id] = i + 1);
}
const marksOf = id => (S.book && S.book.marks && S.book.marks[id]) || {};
const ALL_MARKS = ['study', 'record', 'sample', 'lens', 'harvest', 'press', 'catch', 'trophy', 'ride', 'feather'];
const known = id => { const m = marksOf(id); return ALL_MARKS.some(k => m[k]); };
const kindMarks = (kind, def) => (def && def.marks) || (kind === 'plant' ? ['lens', 'harvest', 'press'] : ['study', 'record', 'sample']);
function reqMarks(kind, def) { return kindMarks(kind, def).filter(m => !(m === 'sample' && def.sample === false) && !(m === 'press' && def.press === false)); }
const full = id => { const e = IDX.all[id]; if (!e) return false; const m = marksOf(id); return reqMarks(e.kind, e.def).every(k => m[k]); };
const hinted = id => !!(S.book && S.book.hints && S.book.hints[id]);
function levelInfo(xp) {
    const L = S.st.levels; let lvl = 1;
    for (let i = 0; i < L.length; i++) if (xp >= L[i].xp) lvl = i + 1;
    const cur = L[lvl - 1].xp, nxt = L[lvl] ? L[lvl].xp : null;
    return { lvl, cur, nxt, pct: nxt ? (xp - cur) / (nxt - cur) : 1, title: L[lvl - 1].title };
}
function condText(c) {
    if (!c) return '';
    let s = '';
    if (c.hours) s += t('hours')(String(c.hours[0]).padStart(2, '0'), String(c.hours[1]).padStart(2, '0'));
    if (c.weather) {
        const names = [...new Set(c.weather.map(w => t('w_' + w)).filter(x => !String(x).startsWith('w_')))].slice(0, 3);
        if (names.length) s += t('weather_on')(names.join(t('or')));
    }
    return s;
}
function regionsText(def, kind) {
    if (kind === 'legend') return def.region;
    const r = (def.regions || []).map(x => x === 'town' ? t('hab_town') : x);
    return r.slice(0, 4).join(', ');
}
function hintText(id) {
    const e = IDX.all[id]; if (!e) return '';
    const d = e.def, n = nm(d), where = t('in_regions')(regionsText(d, e.kind) || '…'), c = condText(d.cond);
    return e.kind === 'plant' ? t('h_plant')(n, where, c) : e.kind === 'legend' ? t('h_legend')(n, where, c) : t('h_animal')(n, where, c);
}

/* ---------------------------------------------------------------- SVG: carimbo e selo */
const MARK_ICON = {
    study: '<g fill="none" stroke="currentColor" stroke-width="2.4"><circle cx="40" cy="54" r="7"/><circle cx="60" cy="54" r="7"/><path d="M47 52h6M34 50l4-12h5l2 13M66 50l-4-12h-5l-2 13"/></g>',
    record: '<g fill="none" stroke="currentColor" stroke-width="2.4" stroke-linejoin="round"><path d="M32 42h9l4-6h10l4 6h9v22H32z"/><circle cx="50" cy="53" r="6"/></g>',
    sample: '<g fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M58 36l6 6M61 39 44 56l-6 1 1-6 17-17M44 56l-6 6"/><path d="M48 44l5 5"/></g>',
    lens: '<g fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="46" cy="48" r="10"/><path d="M53 55l10 10"/></g>',
    harvest: '<g fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><circle cx="40" cy="60" r="5"/><circle cx="58" cy="60" r="5"/><path d="M43 56l16-20M55 56 39 36"/></g>',
    press: '<g fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M50 66V44M50 50c-8-2-12-8-10-14 6 0 10 6 10 14zM50 46c6-2 10-7 8-12-6 0-8 6-8 12z"/></g>',
    catch: '<g fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M33 52c6-8 18-9 26 0-8 9-20 8-26 0zM59 52l8-6v12z"/><circle cx="39" cy="50" r="1.4" fill="currentColor"/></g>',
    trophy: '<g fill="none" stroke="currentColor" stroke-width="2.4" stroke-linejoin="round"><path d="M42 38h16v7a8 8 0 0 1-16 0zM42 41h-5c0 5 2 8 6 8M58 41h5c0 5-2 8-6 8M50 53v6M44 64h12M46 59h8"/></g>',
    feather: '<g fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M36 66 62 36M62 36c-14 0-24 10-24 26 14 0 22-10 24-26zM44 54h8M48 48h8"/></g>',
    ride: '<g fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round"><path d="M40 64c-4-6-4-20 4-25s14-1 16 5c2 6 0 14-4 20"/><path d="M41 47h2M41 54h2M57 47h2M57 54h2"/></g>',
};
function stampSvg(mark, on, seed, date) {
    const r = rnd(hash(seed + mark));
    const rot = on ? (r() * 30 - 15) : 0;
    const label = t('m_' + mark).toUpperCase();
    const id = 'sp' + hash(seed + mark + (on ? 1 : 0));
    const col = on ? '#1d8fae' : 'rgba(27,28,31,.28)';
    return `<svg viewBox="0 0 100 100" style="transform:rotate(${rot.toFixed(1)}deg);color:${col}">
        <defs><path id="${id}" d="M16 50a34 34 0 1 1 68 0"/><path id="${id}b" d="M20 52a30 30 0 0 0 60 0"/></defs>
        <circle cx="50" cy="50" r="44" fill="none" stroke="currentColor" stroke-width="${on ? 3 : 1.6}" ${on ? '' : 'stroke-dasharray="4 4"'}/>
        <circle cx="50" cy="50" r="38" fill="none" stroke="currentColor" stroke-width="1.2" ${on ? '' : 'stroke-dasharray="2 4"'}/>
        <text font-family="Oswald" font-weight="700" font-size="11" letter-spacing="2" fill="currentColor"><textPath href="#${id}" startOffset="50%" text-anchor="middle">${esc(label)}</textPath></text>
        ${MARK_ICON[mark] || ''}
        <text font-family="Oswald" font-size="8" letter-spacing="1" fill="currentColor"><textPath href="#${id}b" startOffset="50%" text-anchor="middle">${on ? esc(date || '★') : esc(t('how_' + mark))}</textPath></text>
        ${on ? `<circle cx="${30 + r() * 40}" cy="${30 + r() * 40}" r="${1 + r() * 2}" fill="currentColor" opacity=".5"/>` : ''}
    </svg>`;
}
function sealSvg(color, icon, state, seed) {
    const r = rnd(hash(seed));
    const pts = [], n = 18;
    for (let i = 0; i < n; i++) {
        const a = (i / n) * Math.PI * 2, rad = 43 + r() * 5 - (i % 3 === 0 ? 3 : 0);
        pts.push([50 + Math.cos(a) * rad, 50 + Math.sin(a) * rad]);
    }
    let d = `M${pts[0][0].toFixed(1)} ${pts[0][1].toFixed(1)}`;
    for (let i = 0; i < n; i++) {
        const p = pts[(i + 1) % n], c = pts[i];
        const mx = (c[0] + p[0]) / 2 + (r() - .5) * 4, my = (c[1] + p[1]) / 2 + (r() - .5) * 4;
        d += ` Q${c[0].toFixed(1)} ${c[1].toFixed(1)} ${mx.toFixed(1)} ${my.toFixed(1)}`;
    }
    d += 'Z';
    const gid = 'g' + hash(seed + state);
    if (state === 0) {
        return `<svg viewBox="0 0 100 100"><path d="${d}" fill="rgba(27,28,31,.05)" stroke="rgba(27,28,31,.3)" stroke-width="1.4" stroke-dasharray="3 3"/>
            <circle cx="50" cy="50" r="30" fill="none" stroke="rgba(27,28,31,.25)" stroke-width="1.2" stroke-dasharray="2 3"/>
            <text x="50" y="58" text-anchor="middle" font-family="Cinzel Deco" font-weight="900" font-size="${icon.length > 2 ? 15 : 24}" fill="rgba(27,28,31,.3)">${esc(icon)}</text></svg>`;
    }
    const base = state === 2 ? `url(#${gid}m)` : `url(#${gid})`;
    return `<svg viewBox="0 0 100 100"><defs>
        <radialGradient id="${gid}" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="${shade(color, 40)}"/><stop offset=".55" stop-color="${color}"/><stop offset="1" stop-color="${shade(color, -45)}"/></radialGradient>
        <radialGradient id="${gid}m" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="#fff1b8"/><stop offset=".5" stop-color="#c99a3a"/><stop offset="1" stop-color="#6e4b16"/></radialGradient></defs>
        <path d="${d}" fill="${base}"/>
        <circle cx="50" cy="50" r="31" fill="none" stroke="rgba(0,0,0,.28)" stroke-width="3"/>
        <circle cx="50" cy="50" r="31" fill="none" stroke="rgba(255,255,255,.18)" stroke-width="1" transform="translate(-.8 -.8)"/>
        ${state === 2 ? '<g fill="rgba(255,250,220,.55)">' + [0, 1, 2, 3, 4, 5, 6, 7].map(i => { const a = i / 8 * Math.PI * 2; return `<circle cx="${50 + Math.cos(a) * 37}" cy="${50 + Math.sin(a) * 37}" r="1.6"/>`; }).join('') + '</g>' : ''}
        <text x="50" y="${icon.length > 2 ? 56 : 59}" text-anchor="middle" font-family="Cinzel Deco" font-weight="900" font-size="${icon.length > 2 ? 17 : 27}" fill="rgba(0,0,0,.35)" transform="translate(1 1)">${esc(icon)}</text>
        <text x="50" y="${icon.length > 2 ? 56 : 59}" text-anchor="middle" font-family="Cinzel Deco" font-weight="900" font-size="${icon.length > 2 ? 17 : 27}" fill="rgba(255,240,210,.55)">${esc(icon)}</text>
        <ellipse cx="38" cy="32" rx="12" ry="6" fill="rgba(255,255,255,.18)" transform="rotate(-30 38 32)"/></svg>`;
}
function shade(hex, p) {
    const n = parseInt(hex.slice(1), 16);
    const f = c => Math.max(0, Math.min(255, Math.round(c + (p / 100) * (p > 0 ? 255 - c : c))));
    return '#' + [(n >> 16) & 255, (n >> 8) & 255, n & 255].map(f).map(c => c.toString(16).padStart(2, '0')).join('');
}

/* ---------------------------------------------------------------- livro: estrutura */
const TABS = [
    { id: 'home', icon: 'i-home' }, { id: 'animals', icon: 'i-paw', ed: 'fauna' }, { id: 'fish', icon: 'i-fish', ed: 'fauna' }, { id: 'horses', icon: 'i-horse', ed: 'fauna' },
    { id: 'plants', icon: 'i-leaf', ed: 'flora' }, { id: 'legend', icon: 'i-crown', ed: 'fauna' },
    { id: 'cols', icon: 'i-seal' }, { id: 'hints', icon: 'i-page' }, { id: 'rewards', icon: 'i-gift' }, { id: 'rank', icon: 'i-trophy' }, { id: 'admin', icon: 'i-gear', admin: true },
];
const visTabs = () => TABS.filter(x => (!x.ed || x.ed === ED) && (!x.admin || (S.book && S.book.isAdmin)));
function renderDock() {
    $('#dock').innerHTML = visTabs().map(x =>
        `<button data-tab="${x.id}" class="${S.tab === x.id ? 'on' : ''}"><svg><use href="#${x.icon}"/></svg><span>${esc(t('tab_' + x.id))}</span></button>`).join('');
}
function renderTop() {
    const li = levelInfo(S.book.xp);
    $('#tb-level').textContent = li.lvl;
    $('#tb-title').textContent = li.title[S.lang] || li.title.pt;
    $('#tb-points').textContent = S.book.points.toLocaleString(t('date_locale'));
}
const head = (title, sub) => `<div class="p-head"><div class="p-title">${esc(title)}</div><div class="rule"></div>${sub ? `<div class="p-sub">${esc(sub)}</div>` : ''}</div>`;
const rot = (seed, max = 2.2) => ((hash(seed) % 1000) / 1000 * 2 - 1) * max;
const letterhead = () => `<div class="lh"><b>${esc(t('book_title'))}</b><small>Garden Studios · ${esc(t('lh_line'))}</small></div>`;
const fmtDate = ts => new Date((ts || Date.now() / 1000) * 1000).toLocaleDateString(t('date_locale'), { day: 'numeric', month: 'long', year: 'numeric' });
const corners = () => '<i class="cn a"></i><i class="cn b"></i><i class="cn c"></i><i class="cn d"></i>';
function photo(def, opts = {}) {
    const cls = ['photo', opts.unk ? 'unk' : '', opts.cabinet ? 'cabinet' : '', opts.cls || ''].join(' ');
    return `<div class="${cls}" style="--r:${(opts.r ?? 0).toFixed(2)}deg">${opts.corners ? corners() : ''}${opts.tape ? '<i class="tape"></i>' : ''}
        <div class="print">${imgTag(def.img)}</div>${opts.cap != null ? `<div class="cap">${esc(opts.cap)}</div>` : ''}</div>`;
}
let flipT = 0;
function render(flip) {
    if (!S.book || !S.st) return;
    applyStatic(); renderDock(); renderTop();
    if (!visTabs().some(x => x.id === S.tab)) S.tab = 'home';
    const R = RENDER[S.tab] || RENDER.home;
    const [l, r] = R();
    const L = $('#pg-left'), Rr = $('#pg-right');
    L.innerHTML = l; Rr.innerHTML = r;
    if (flip) { [L, Rr].forEach(el => { el.classList.remove('flip'); void el.offsetWidth; el.classList.add('flip'); }); }
    const base = visTabs().findIndex(x => x.id === S.tab) * 2 + 1;
    $('#folio-l').textContent = '— ' + base + ' —'; $('#folio-r').textContent = '— ' + (base + 1) + ' —';
    const sc = document.querySelector('#pg-left .scroll');
    if (sc && S.scrollTop && S.scrollTab === S.tab) sc.scrollTop = S.scrollTop;
}

/* ---------------------------------------------------------------- páginas */
function notesHtml(id, h, k) {
    return ((S.book.notes || {})[id] || []).map(n => {
        const time = n.h != null ? `${String(n.h).padStart(2, '0')}:${String(n.mi || 0).padStart(2, '0')}` : '';
        const d = new Date(n.t * 1000).toLocaleDateString(t('date_locale'), { day: '2-digit', month: '2-digit' });
        const w = n.w ? (t('w_' + n.w).startsWith('w_') ? n.w : t('w_' + n.w)) : '';
        return `<div class="note"><b>${d} ${time}</b>${esc(t('note_mark_' + n.k))}${n.kg ? ' (' + Number(n.kg).toFixed(2) + ' kg)' : ''}, ${esc(n.r || '')}${w ? ', ' + esc(w) : ''}${n.b ? ' — ' + esc(n.b) : ''} ${'★'.repeat(n.q || 1)}</div>`;
    }).join('');
}
function extraLines(def, m, k) {
    let h = '';
    if (def.fishing) {
        h += `<div class="ltr-line"><b>${esc(t('fish_record'))}:</b> ${m.w ? Number(m.w).toFixed(2) + ' kg' : '—'} · <b>${esc(t('fish_count'))}:</b> ${m.n || 0}</div>`;
        h += `<div class="ltr-line red">✦ ${esc(t('trophy_rule'))} ${Number(def.trophyKg || 0).toFixed(1)} kg</div>`;
    }
    if (def.coats && def.coats.length) {
        const cs = m.cs || {};
        const seen = def.coats.filter((c, i) => cs[String(i + 1)]).length;
        h += `<div class="ltr-line"><b>${esc(t('coats_seen'))}:</b> ${seen} / ${def.coats.length}</div><div class="coats">${def.coats.map((c, i) => `<span class="${cs[String(i + 1)] ? 'on' : ''}">${cs[String(i + 1)] ? '✓ ' : ''}${esc(cs[String(i + 1)] || k ? c.name : '? ? ?')}</span>`).join('')}</div>`;
    }
    return h;
}
function speciesDetail(id) {
    const e = IDX.all[id];
    if (!e) return `<div class="empty">—</div>`;
    const { kind, def } = e;
    const m = marksOf(id), k = known(id), h = hinted(id);
    const other = S.lang === 'pt' ? def.name.en : def.name.pt;
    const rar = def.rarity >= 4 ? '♛♛♛' : '❦'.repeat(def.rarity) + '·'.repeat(3 - def.rarity);
    const habitats = kind === 'legend' ? t('cat_legendary') : (def.habitats || []).map(x => t('hab_' + x)).join(', ');
    const stamps = kindMarks(kind, def).map(mk => {
        const off = (mk === 'sample' && def.sample === false) || (mk === 'press' && def.press === false);
        const date = m[mk] ? new Date(m[mk] * 1000).toLocaleDateString(t('date_locale'), { day: '2-digit', month: '2-digit', year: '2-digit' }) : '';
        return `<div class="stamp" style="${off ? 'opacity:.3' : ''}" title="${esc(off ? t('not_sampleable') : t('how_' + mk))}">${stampSvg(mk, !!m[mk], id, date)}</div>`;
    }).join('');
    const pressed = kind === 'plant' && m.press;
    const featherPressed = def.cat === 'bird' && m.feather;
    const showCond = def.cond && (k || h);
    let actions = '';
    if (kind === 'plant' && def.press !== false && !pressed) {
        const have = (S.book.inv || {})[def.item] || 0;
        actions = `<button class="g-btn cyan sm" data-act="press" data-id="${id}" ${have > 0 ? '' : 'disabled'}>${esc(t('press_btn'))}</button><span class="tag">${esc(t('you_have'))}: ${have}</span>`;
    }
    if (def.cat === 'bird' && !m.feather) {
        const have = (S.book.feathers || {})[id] || 0;
        actions = `<button class="g-btn cyan sm" data-act="pressfeather" data-id="${id}" ${have > 0 ? '' : 'disabled'}>${esc(t('feather_btn'))}</button><span class="tag">${esc(t('you_have'))}: ${have}</span>`;
    }
    const firstTs = Math.min(...ALL_MARKS.map(x => m[x] || Infinity));
    const visual = featherPressed
        ? `<div class="specimen sheet"><i class="tape a"></i><i class="tape b"></i>${imgTag(def.featherImg || def.img)}<div class="lbl">${esc(def.latin)} · ${esc(t('feather_ok'))}</div></div>`
        : pressed
        ? `<div class="specimen sheet"><i class="tape a"></i><i class="tape b"></i>${imgTag(def.img)}<div class="lbl">${esc(def.latin)} · ${esc(t('pressed_ok'))}</div></div>`
        : photo(def, { unk: !k, cabinet: kind === 'legend', cls: 'main', r: 3.5, tape: kind !== 'legend', corners: kind === 'legend', cap: k ? nm(def) : '?' });
    const notes = notesHtml(id, h, k);
    return `<div class="det2">
        <div class="letter sheet deckle">
            ${letterhead()}
            <div class="ltr-top"><span>Nº ${String(IDX.num[id]).padStart(3, '0')}</span><span>${k && isFinite(firstTs) ? esc(fmtDate(firstTs)) : '— — —'}</span></div>
            <div class="ltr-name">${esc(k ? nm(def) : t('unknown'))}</div>
            <div class="ltr-latin">${esc(k ? def.latin : '— ? —')}</div>
            ${k ? `<div class="ltr-line">${esc(other)} · ${esc(kind === 'legend' ? t('cat_legendary') : t('cat_' + def.cat))}${def.group ? ' · ' + esc(t('g_' + def.group)) : ''} · ${rar}</div>` : ''}
            ${extraLines(def, m, k)}
            <div class="ltr-line"><b>${esc(t('habitat'))}:</b> ${esc(habitats)}</div>
            <div class="ltr-line"><b>${esc(kind === 'legend' ? t('where_legend') : t('where'))}:</b> ${esc(regionsText(def, kind))}</div>
            ${showCond ? `<div class="ltr-line red">✦${esc(condText(def.cond))}</div>` : (def.cond && kind === 'legend' ? `<div class="ltr-line red">${esc(t('cond_hidden'))}</div>` : '')}
            <div class="stamps">${stamps}</div>
            ${actions ? `<div class="det-actions">${actions}</div>` : ''}
        </div>
        ${visual}
        <div class="slip sheet">
            <div class="notes">${notes || `<div class="empty">${esc(h && !k ? hintText(id) : t('no_notes'))}</div>`}</div>
            <div class="sign">${esc(S.book.name || '')}</div>
        </div>
    </div>`;
}

function card(id, kind) {
    const e = IDX.all[id], d = e.def, k = known(id), m = marksOf(id);
    const dots = reqMarks(e.kind, d).map(mk => `<i class="${m[mk] ? 'on' : ''}">●</i>`).join('');
    const cls = ['snap', full(id) ? 'full' : '', S.sel[S.tab] === id ? 'sel' : ''].join(' ');
    return `<div class="${cls}" data-act="sel" data-id="${id}">${hinted(id) && !k ? '<span class="hint">✉</span>' : ''}
        ${photo(d, { unk: !k, cabinet: kind === 'legend', r: rot(id), cap: k ? nm(d) : '? ? ?' })}<span class="dots">${dots}</span></div>`;
}

function listPage(kind, list, title, sub, cats, key = 'cat', pre = 'cat_') {
    const f = S.filter[S.tab] || 'all';
    const q = S.q.trim().toLowerCase();
    const filtered = list.filter(d => (f === 'all' || d[key] === f) && (!q || (known(d.id) && (nm(d).toLowerCase().includes(q) || (d.latin || '').toLowerCase().includes(q)))));
    const total = list.length, got = list.filter(d => known(d.id)).length;
    const chips = cats ? `<div class="chips"><button class="chip ${f === 'all' ? 'on' : ''}" style="--r:${rot('all' + kind, 1.5)}deg" data-act="filter" data-f="all">${esc(t('all'))}<small>${got}/${total}</small></button>` +
        cats.map(c => { const n = list.filter(d => d[key] === c), g = n.filter(d => known(d.id)).length; return `<button class="chip ${f === c ? 'on' : ''}" style="--r:${rot(c, 1.5)}deg" data-act="filter" data-f="${c}">${esc(t(pre + c))}<small>${g}/${n.length}</small></button>`; }).join('') + '</div>' : '';
    return head(title, sub || `${got} / ${total} · ${t('catalogued')}`) + chips +
        `<label class="search"><input id="q" placeholder="${esc(t('search'))}" value="${esc(S.q)}"><span class="count">${filtered.length}</span></label>
        <div class="scroll"><div class="grid">${filtered.map(d => card(d.id, kind)).join('')}</div></div>`;
}

function stampLevel(lvl) {
    return `<svg viewBox="0 0 100 100"><defs><path id="lvp" d="M16 50a34 34 0 1 1 68 0"/><path id="lvp2" d="M20 52a30 30 0 0 0 60 0"/></defs>
        <circle cx="50" cy="50" r="45" fill="none" stroke="currentColor" stroke-width="3"/><circle cx="50" cy="50" r="38" fill="none" stroke="currentColor" stroke-width="1.2"/>
        <text font-family="Oswald" font-size="10" letter-spacing="2" fill="currentColor"><textPath href="#lvp" startOffset="50%" text-anchor="middle">${esc(t('level').toUpperCase())}</textPath></text>
        <text x="50" y="62" text-anchor="middle" font-family="Oswald" font-weight="700" font-size="34" fill="currentColor">${lvl}</text>
        <text font-family="Oswald" font-size="7.5" letter-spacing="1.5" fill="currentColor"><textPath href="#lvp2" startOffset="50%" text-anchor="middle">GARDEN STUDIOS</textPath></text></svg>`;
}

const landAnimals = () => S.st.animals.filter(d => d.cat !== 'fish' && d.cat !== 'horse');
const tabOfSpecies = e => e.kind === 'plant' ? 'plants' : e.kind === 'legend' ? 'legend' : e.def.cat === 'fish' ? 'fish' : e.def.cat === 'horse' ? 'horses' : 'animals';
const RENDER = {
    home() {
        const b = S.book, li = levelInfo(b.xp), st = b.stats || {};
        const cnt = list => list.filter(d => known(d.id)).length;
        const seals = Object.values(b.seals || {}).filter(v => v >= 1).length;
        const row = (label, val) => `<div class="rp-row"><span>${esc(label)}</span><i></i><b>${val}</b></div>`;
                const unl = Object.entries(S.st.unlocks).sort((a, z) => a[1] - z[1]).map(([k, lv]) =>
            `<div class="unl ${li.lvl >= lv ? 'on' : ''}"><span class="ck">${li.lvl >= lv ? '✓' : '🔒'}</span>${esc(t('u_' + k))}<small>${t('min_level')} ${lv}</small></div>`).join('');
        const left = `<div class="report sheet deckle">${letterhead()}
            <div class="ltr-top" style="max-width:none"><span>${esc(t('report'))}</span><span>${esc(fmtDate())}</span></div>
            <div class="ltr-name" style="font-size:24px;max-width:calc(100% - 120px)">${esc(b.name)}</div>
            <div class="ltr-latin" style="max-width:none">${esc(li.title[S.lang] || li.title.pt)}</div>
            <div class="rp-stamp">${stampLevel(li.lvl)}</div>
            <div class="xpbar-g"><i style="width:${Math.round(li.pct * 100)}%"></i></div>
            <div class="xpline"><span>${b.xp.toLocaleString(t('date_locale'))} XP</span><span>${li.nxt ? t('next') + ' ' + li.nxt.toLocaleString(t('date_locale')) : t('max_level')}</span></div>
            <div class="rp-sub">${esc(t('stats_title'))}</div>
            ${row(t('stats_animals'), `${cnt(landAnimals())} / ${landAnimals().length}`)}${row(t('stats_fish'), `${cnt(S.st.animals.filter(d => d.cat === 'fish'))} / ${S.st.animals.filter(d => d.cat === 'fish').length}`)}${row(t('stats_horses'), `${cnt(S.st.animals.filter(d => d.cat === 'horse'))} / ${S.st.animals.filter(d => d.cat === 'horse').length}`)}
            ${row(t('stats_legend'), `${cnt(S.st.legendary)} / ${S.st.legendary.length}`)}${row(t('stats_seals'), `${seals} / ${S.st.collections.length}`)}
            ${row(t('stats_samples'), st.samples || 0)}${row(t('stats_rescues'), st.rescues || 0)}${row(t('points'), b.points.toLocaleString(t('date_locale')))}
            <div class="rp-sub">${esc(t('unlocks'))}</div>${unl}
            <div class="sign"><span class="pen">${esc(b.name)}</span><small>${esc(t('signed'))}</small></div></div>`;
        const all = [];
        for (const [id, list] of Object.entries(b.notes || {})) for (const n of list) all.push({ id, n });
        all.sort((a, z) => z.n.t - a.n.t);
        const seen = [], strip = [];
        for (const x of all) { if (!seen.includes(x.id) && IDX.all[x.id]) { seen.push(x.id); strip.push(IDX.all[x.id].def); } if (strip.length >= 5) break; }
        const recent = all.slice(0, 6).map(({ id, n }) => {
            const e = IDX.all[id]; if (!e) return '';
            const time = n.h != null ? `${String(n.h).padStart(2, '0')}:${String(n.mi || 0).padStart(2, '0')}` : '';
            return `<div class="note"><b>${time}</b>${esc(nm(e.def))} — ${esc(t('note_mark_' + n.k))}, ${esc(n.r || '')}</div>`;
        }).join('');
        const total = cnt(S.st.animals) + cnt(S.st.plants) + cnt(S.st.legendary);
        const right = `<div class="clip sheet deckle">
            <h2>${esc(t('news_head'))}</h2>
            <div class="kick">${esc(t('news_kick')(b.name))}</div>
            ${strip.length ? `<div class="strip">${strip.map(d => `<span>${imgTag(d.img)}</span>`).join('')}</div>` : ''}
            <div class="cols"><p>${esc(t('news_body')(b.name, total, li.title[S.lang] || li.title.pt))}</p><p>${esc(t('news_body2')(cnt(S.st.legendary), seals))}</p></div>
            <div class="foot">${esc(t('news_foot'))}</div></div>
            <div class="home-row"><div class="slip sheet free"><div class="notes">${recent || `<div class="empty">${esc(t('no_notes'))}</div>`}</div></div>
            ${strip[0] ? photo(strip[0], { r: 4, tape: true, cap: nm(strip[0]) }) : ''}</div>
            ${(() => { const got = S.st.collections.filter(c => (b.seals || {})[c.id] >= 1).slice(0, 6); return got.length ? `<div class="seal-row sheet deckle"><span>${esc(t('stats_seals'))}</span>${got.map(c => `<i title="${esc(nm(c))}">${sealSvg(c.color, c.icon, b.seals[c.id], c.id)}</i>`).join('')}</div>` : ''; })()}`;
        return [left, right];
    },
    animals() {
        const list = landAnimals();
        const sel = (S.sel.animals && list.some(d => d.id === S.sel.animals)) ? S.sel.animals : (list.find(d => known(d.id)) || list[0]).id;
        S.sel.animals = sel;
        return [listPage('animal', list, t('tab_animals'), null, ['mammal', 'bird', 'reptile', 'amphibian', 'domestic']), speciesDetail(sel)];
    },
    fish() {
        const list = S.st.animals.filter(d => d.cat === 'fish');
        const sel = (S.sel.fish && list.some(d => d.id === S.sel.fish)) ? S.sel.fish : (list.find(d => known(d.id)) || list[0]).id;
        S.sel.fish = sel;
        const got = list.filter(d => known(d.id)).length;
        return [listPage('animal', list, t('tab_fish'), `${got} / ${list.length} · ${t('fish_sub')}`, ['lake', 'river', 'swamp', 'sea'], 'group', 'g_'), speciesDetail(sel)];
    },
    horses() {
        const list = S.st.animals.filter(d => d.cat === 'horse');
        const sel = (S.sel.horses && list.some(d => d.id === S.sel.horses)) ? S.sel.horses : (list.find(d => known(d.id)) || list[0]).id;
        S.sel.horses = sel;
        const got = list.filter(d => known(d.id)).length;
        return [listPage('animal', list, t('tab_horses'), `${got} / ${list.length} · ${t('horses_sub')}`, ['draft', 'war', 'race', 'riding', 'work'], 'group', 'g_'), speciesDetail(sel)];
    },
    plants() {
        const list = S.st.plants;
        const sel = S.sel.plants || (list.find(d => known(d.id)) || list[0]).id;
        S.sel.plants = sel;
        return [listPage('plant', list, t('tab_plants'), null, ['herb', 'root', 'berry', 'mushroom', 'flower', 'orchid', 'egg', 'tree']), speciesDetail(sel)];
    },
    legend() {
        const list = S.st.legendary;
        const sel = S.sel.legend || (list.find(d => known(d.id)) || list[0]).id;
        S.sel.legend = sel;
        return [listPage('legend', list, t('tab_legend'), t('legend_sub'), null), speciesDetail(sel)];
    },
    cols() {
        const kind = S.filter.cols || 'animal';
        const list = S.st.collections.filter(c => c.kind === kind);
        const sel = (S.sel.cols && list.find(c => c.id === S.sel.cols)) ? S.sel.cols : list[0].id;
        S.sel.cols = sel;
        const seals = S.book.seals || {};
        const chips = `<div class="chips">${(ED === 'flora' ? [] : ['animal', 'fish', 'horse', 'legend']).map(k => `<button class="chip ${kind === k ? 'on' : ''}" style="--r:${rot(k, 1.5)}deg" data-act="colkind" data-f="${k}">${esc(t('col_' + k))}</button>`).join('')}</div>`;
        const grid = list.map(c => {
            const got = c.items.filter(known).length;
            return `<div class="seal-card ${sel === c.id ? 'sel' : ''}" style="--r:${rot(c.id, 1.8)}deg" data-act="selcol" data-id="${c.id}">${sealSvg(c.color, c.icon, seals[c.id] || 0, c.id)}
                <b>${esc(nm(c))}</b><small>${got}/${c.items.length}</small></div>`;
        }).join('');
        const left = head(t('tab_cols'), t('cols_sub')) + chips + `<div class="scroll"><div class="seals">${grid}</div></div>`;
        const c = S.st.collections.find(x => x.id === sel);
        const state = seals[c.id] || 0;
        const rw = r => [r.xp ? `+${r.xp} XP` : '', r.points ? `+${r.points} ${t('points')}` : '', r.item ? `${r.amount || 1}x ${itemLabel(r.item)}` : ''].filter(Boolean).join(' · ');
        const items = c.items.map(id => {
            const e = IDX.all[id]; if (!e) return '';
            const k = known(id), f = full(id);
            return `<div class="col-item ${k ? 'got' : 'unk'} ${f ? 'master' : ''}" data-act="goto" data-id="${id}"><span class="ck">${f ? '★' : k ? '✓' : ''}</span>${esc(k ? nm(e.def) : t('unknown_short'))}</div>`;
        }).join('');
        const got = c.items.filter(known).length;
        const right = `<div class="col-letter sheet deckle">${letterhead()}
            <div class="ltr-top" style="max-width:none"><span>${esc(t('collection'))}</span><span>${got} / ${c.items.length}</span></div>
            <div class="ltr-name" style="font-size:22px;max-width:none">${esc(nm(c))}</div>
            <div class="reward-line" style="margin-top:8px">${esc(t('seal_reward'))}: <b>${esc(rw(c.reward))}</b></div>
            <div class="reward-line">${esc(t('master_reward'))} (${esc(t('all_marks'))}): <b>${esc(rw(c.master))}</b></div>
            <div class="sec-t">${esc(t('species'))}</div>
            <div class="scroll" style="padding-right:130px"><div class="col-list">${items}</div></div>
            <div class="col-seal">${sealSvg(c.color, c.icon, state, c.id)}</div></div>`;
        return [left, right];
    },
    hints() {
        const ids = Object.entries(S.book.hints || {}).sort((a, z) => z[1] - a[1]).map(x => x[0]).filter(id => IDX.all[id]);
        const mine = ids.map(id => { const k = known(id); return `<div class="torn-mini" data-act="goto" data-id="${id}"><b>${k ? '✓ ' : '✉ '}${esc(nm(IDX.all[id].def))}</b>${esc(hintText(id))}</div>`; }).join('');
        const left = head(t('hints_mine'), t('hints_sub')) + `<div class="scroll">${mine || `<div class="empty">${esc(t('no_hints'))}</div>`}</div>`;
        const right = `<div class="shop-hint sheet deckle">${letterhead()}
            <div class="ltr-name" style="font-size:20px;max-width:none;text-decoration:none">${esc(t('hint_shop'))}</div>
            <div class="paper"><span>“${esc(t('hint_teaser'))}”</span></div>
            <div class="price">$${S.st.hintPrice} <small>Gardens</small></div>
            <div style="display:flex;gap:8px">
              <button class="g-btn cyan" data-act="buyhint" data-mode="cash" ${S.st.hintsEnabled ? '' : 'disabled'}>${esc(t('buy_hint'))}</button>
              ${S.st.hintPoints > 0 ? `<button class="g-btn" data-act="buyhint" data-mode="points">${esc(t('buy_hint_pts'))} · ${S.st.hintPoints}</button>` : ''}
            </div>
            <div class="tag">${esc(t('your_money'))}: $${Number(S.book.money || 0).toLocaleString(t('date_locale'))}</div>
            <p class="para">${esc(t('hint_desc'))}</p></div>`;
        return [left, right];
    },
    rewards() {
        const b = S.book, li = levelInfo(b.xp);
        const samples = (b.samples || []).map(s => {
            const i = s.info || {}, e = IDX.all[i.species];
            const rar = e ? (e.kind === 'legend' ? 4 : e.def.rarity) : 1;
            const pts = Math.round((S.st.archive[rar - 1] || 10) * (S.st.qmult[(i.quality || 2) - 1] || 1));
            return `<div class="sample-row"><div>${esc(e ? nm(e.def) : (i.label || '?'))} ${'★'.repeat(i.quality || 1)}<small>${esc(i.region || '')} · ${esc(i.date || '')}</small></div>
                <button class="g-btn sm cyan" data-act="archive" data-slot="${s.slot}">${esc(t('archive_btn'))} +${pts}</button></div>`;
        }).join('');
        const left = `<div class="form-sheet sheet deckle">${letterhead()}<div class="big-pts"><b>${b.points.toLocaleString(t('date_locale'))}</b><small>${esc(t('points'))}</small></div>
            <div class="sec-t">${esc(t('archive'))}</div><div class="scroll">${samples || `<div class="empty">${esc(t('no_samples'))}</div>`}</div></div>`;
        const rws = (b.rewards || []).map(r => {
            const lock = li.lvl < r.min_level, poor = b.points < r.cost;
            return `<div class="rw ${lock ? 'locked' : ''}">${imgTag(r.image)}<div><b>${r.amount > 1 ? r.amount + 'x ' : ''}${esc(r.label)}</b>
                <small>${lock ? '🔒 ' : ''}${esc(t('min_level'))} ${r.min_level}</small></div>
                <div><span class="cost">${r.cost.toLocaleString(t('date_locale'))} pts</span><button class="g-btn sm ${lock || poor ? '' : 'cyan'}" data-act="redeem" data-id="${r.id}" ${lock || poor ? 'disabled' : ''}>${esc(t('redeem'))}</button></div></div>`;
        }).join('');
        const right = `<div class="form-sheet sheet deckle" style="--r:.4deg">${letterhead()}<div class="ltr-name" style="font-size:20px;max-width:none">${esc(t('order_form'))}</div>
            <div class="scroll" style="margin-top:8px">${rws || `<div class="empty">${esc(t('no_rewards'))}</div>`}</div></div>`;
        return [left, right];
    },
    rank() {
        const lb = (S.book.leaderboard || []).map((r, i) => `<div class="rank"><span class="pos">${i + 1}</span><span>${esc(r.name || '?')}<br><small>${r.discovered || 0} ${esc(t('species'))}</small></span><small>${Number(r.xp).toLocaleString(t('date_locale'))} XP</small></div>`).join('');
        const left = `<div class="clip sheet deckle" style="flex:1;display:flex;flex-direction:column;min-height:0;margin:0">
            <h2>${esc(t('rank_head'))}</h2><div class="kick">${esc(t('rank_kick'))}</div>
            <div class="scroll">${lb || `<div class="empty">${esc(t('no_rank'))}</div>`}</div><div class="foot">${esc(t('news_foot'))}</div></div>`;
        const firsts = Object.entries(S.book.first || {}).filter(([id]) => IDX.all[id]).map(([id, who]) =>
            `<div class="first"><span>${esc(known(id) ? nm(IDX.all[id].def) : t('unknown_short'))}</span><i>${esc(who)}</i></div>`).join('');
        const right = `<div class="form-sheet sheet deckle" style="--r:.4deg">${letterhead()}<div class="ltr-name" style="font-size:20px;max-width:none">${esc(t('firsts'))}</div>
            <div class="scroll" style="margin-top:8px">${firsts || `<div class="empty">—</div>`}</div></div>`;
        return [left, right];
    },
    admin() {
        const e = S.editing || { id: '', item: '', label: '', amount: 1, cost: 100, min_level: 1, image: '' };
        const opts = (S.items || []).map(i => `<option value="${esc(i.name)}">${esc(i.label || '')}</option>`).join('');
        const list = (S.book.rewards || []).map(r => `<div class="sample-row"><div>${r.amount}x ${esc(r.label)}<small>${esc(r.item)} · ${r.cost} pts · ${t('min_level')} ${r.min_level}</small></div>
            <div style="display:flex;gap:6px"><button class="g-btn sm" data-act="editrw" data-id="${r.id}">${esc(t('edit'))}</button><button class="g-btn sm dark" data-act="delrw" data-id="${r.id}">${esc(t('del'))}</button></div></div>`).join('');
        const left = `<div class="form-sheet sheet deckle">${letterhead()}<div class="sec-t">${esc(t('rw_editor'))}</div>
            <div class="form">
              <div class="fld full"><label>${esc(t('f_item'))}</label><input id="f-item" list="items-dl" value="${esc(e.item)}" spellcheck="false"><datalist id="items-dl">${opts}</datalist></div>
              <div class="fld"><label>${esc(t('f_label'))}</label><input id="f-label" value="${esc(e.label || '')}"></div>
              <div class="fld"><label>${esc(t('f_image'))}</label><input id="f-image" value="${esc(e.image || '')}" placeholder="item.png"></div>
              <div class="fld"><label>${esc(t('f_amount'))}</label><input id="f-amount" type="number" min="1" value="${e.amount}"></div>
              <div class="fld"><label>${esc(t('f_cost'))}</label><input id="f-cost" type="number" min="0" value="${e.cost}"></div>
              <div class="fld"><label>${esc(t('f_level'))}</label><input id="f-level" type="number" min="1" max="20" value="${e.min_level}"></div>
              <div class="fld" style="justify-content:flex-end;flex-direction:row;gap:6px;align-items:flex-end">
                <button class="g-btn sm" data-act="newrw">${esc(t('new'))}</button><button class="g-btn sm cyan" data-act="saverw">${esc(t('save'))}</button></div>
            </div>
            <div class="scroll" style="margin-top:10px">${list}</div></div>`;
        const legOpts = S.st.legendary.map(l => `<option value="${l.id}">${esc(nm(l))}</option>`).join('');
        const right = head(t('tools'), t('admin_sub')) + `<div class="scroll">
            <div class="tool" style="--r:-.4deg"><b>${esc(t('t_region'))}</b><p>${esc(t('t_region_d'))}</p><span></span><button class="g-btn sm cyan" data-act="tool" data-tool="region">${esc(t('open'))}</button></div>
            <div class="tool" style="--r:.6deg"><b>${esc(t('t_legend'))}</b><p>${esc(t('t_legend_d'))}</p><div class="fld"><select id="t-legend">${legOpts}</select></div><button class="g-btn sm cyan" data-act="tool" data-tool="legend">${esc(t('open'))}</button></div>
            </div>`;
        return [left, right];
    },
};

function itemLabel(name) {
    const l = S.st && S.st.itemLabels && S.st.itemLabels[name];
    if (l) return typeof l === 'object' ? (l[S.lang] || l.pt) : l;
    const it = (S.items || []).find(i => i.name === name);
    return it ? it.label : name;
}

/* ---------------------------------------------------------------- eventos do livro */
async function act(el) {
    const a = el.dataset.act, id = el.dataset.id;
    if (a === 'sel') { S.sel[S.tab] = id; const sc = document.querySelector('#pg-left .scroll'); S.scrollTop = sc ? sc.scrollTop : 0; S.scrollTab = S.tab; render(false); }
    else if (a === 'filter') { S.filter[S.tab] = el.dataset.f; render(false); }
    else if (a === 'colkind') { S.filter.cols = el.dataset.f; S.sel.cols = null; render(true); }
    else if (a === 'selcol') { S.sel.cols = id; const sc = document.querySelector('#pg-left .scroll'); S.scrollTop = sc ? sc.scrollTop : 0; S.scrollTab = S.tab; render(false); }
    else if (a === 'goto') {
        const e = IDX.all[id]; if (!e) return;
        S.tab = tabOfSpecies(e); S.sel[S.tab] = id; S.filter[S.tab] = 'all'; S.q = ''; render(true);
    }
    else if (a === 'pressfeather') { el.disabled = true; const r = await post('pressFeather', { species: id }); if (r && r.ok && r.data) { S.book = r.data; render(false); } else el.disabled = false; }
    else if (a === 'press') { el.disabled = true; const r = await post('press', { species: id }); if (r && r.ok && r.data) { S.book = r.data; render(false); } else el.disabled = false; }
    else if (a === 'archive') { el.disabled = true; const r = await post('archive', { slot: Number(el.dataset.slot) }); if (r && r.ok && r.data) { S.book = r.data; render(false); } else el.disabled = false; }
    else if (a === 'buyhint') { el.disabled = true; const r = await post('buyHint', { mode: el.dataset.mode }); if (r && r.ok && r.data) S.book = r.data; render(false); }
    else if (a === 'redeem') { el.disabled = true; const r = await post('redeem', { id: Number(id) }); if (r && r.ok && r.data) S.book = r.data; render(false); }
    else if (a === 'newrw') { S.editing = null; render(false); }
    else if (a === 'editrw') { const r = (S.book.rewards || []).find(x => String(x.id) === id); S.editing = r ? { ...r } : null; render(false); }
    else if (a === 'delrw') { const r = await post('adminDeleteReward', { id: Number(id) }); if (r && r.ok && r.data) { S.book = r.data; S.editing = null; render(false); } }
    else if (a === 'saverw') {
        const v = { id: S.editing && S.editing.id, item: $('#f-item').value.trim(), label: $('#f-label').value.trim(), image: $('#f-image').value.trim(),
            amount: Number($('#f-amount').value), cost: Number($('#f-cost').value), min_level: Number($('#f-level').value) };
        const r = await post('adminSaveReward', v);
        if (r && r.ok && r.data) { S.book = r.data; S.editing = null; render(false); toast({ kind: 'good', text: '✓' }); }
        else toast({ kind: 'error', text: t('item_missing') });
    }
    else if (a === 'tool') {
        const tool = el.dataset.tool;
        post('adminTool', { tool, species: tool === 'mark' ? $('#t-plant').value : tool === 'model' ? $('#t-plant2').value : null, id: tool === 'legend' ? $('#t-legend').value : null });
    }
}
['#pg-left', '#pg-right'].forEach(s => $(s).addEventListener('click', e => { const el = e.target.closest('[data-act]'); if (el && !el.disabled) act(el); }));
$('#pg-left').addEventListener('input', e => {
    if (e.target.id === 'q') {
        S.q = e.target.value; const pos = e.target.selectionStart; render(false);
        const q = $('#q'); if (q) { q.focus(); q.setSelectionRange(pos, pos); }
    }
});
$('#dock').addEventListener('click', async e => {
    const b = e.target.closest('[data-tab]'); if (!b) return;
    S.tab = b.dataset.tab; S.q = ''; S.scrollTop = 0;
    if (S.tab === 'admin' && !S.items) S.items = await post('itemImages') || [];
    render(true);
});
$('#close').addEventListener('click', () => post('close'));
$('#lang').addEventListener('click', e => {
    const b = e.target.closest('[data-l]'); if (!b) return;
    S.lang = b.dataset.l; post('setLang', { lang: S.lang }); render(false);
});
document.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
        if (!$('#hint-wrap').classList.contains('hidden')) closeHint();
        else if (!$('#book-wrap').classList.contains('hidden')) post('close');
    }
});

/* ---------------------------------------------------------------- HUD */
function toast(d) {
    const el = document.createElement('div');
    el.className = 'toast ' + (d.kind || 'info');
    el.innerHTML = `${d.img ? `<div class="t-img">${imgTag(d.img)}</div>` : ''}<div class="t-txt">${d.title ? `<b>${esc(d.title)}</b>` : ''}${esc(d.text || '')}</div>`;
    const box = $('#toasts');
    box.prepend(el);
    while (box.children.length > 5) box.lastChild.remove();
    setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 320); }, d.ms || 4200);
}
function xpFloat(xp, pts) {
    if (!xp && !pts) return;
    const el = document.createElement('div');
    el.className = 'xpf';
    el.innerHTML = `${xp ? `+${xp} XP` : ''}${pts ? `<em>+${pts} ${esc(t('points'))}</em>` : ''}`;
    $('#xpfloat').appendChild(el);
    setTimeout(() => el.remove(), 1900);
}
let bubbleKey = '';
function bubble(d) {
    const el = $('#bubble');
    if (!d.show) { el.classList.add('hidden'); bubbleKey = ''; return; }
    el.style.left = (d.x * 100) + 'vw'; el.style.top = (d.y * 100) + 'vh';
    const key = JSON.stringify([d.title, d.img, d.keys]);
    if (key !== bubbleKey) {
        bubbleKey = key;
        el.querySelector('.b-title').textContent = d.title || '';
        const im = el.querySelector('.b-img');
        if (d.img) { im.src = img(d.img); im.style.display = ''; } else { im.removeAttribute('src'); im.style.display = 'none'; }
        el.querySelector('.b-head').style.display = d.title ? '' : 'none';
        el.querySelector('.b-keys').innerHTML = (d.keys || []).map(k => `<div class="b-key"><kbd>${esc(k.key)}</kbd>${esc(k.label)}</div>`).join('');
    }
    el.classList.remove('hidden');
}
let progT = null;
function progress(d) {
    const el = $('#progress'), bar = $('#pr-bar');
    clearTimeout(progT);
    if (!d.show) { el.classList.add('hidden'); gx('progress', []); return; }
    $('#pr-label').textContent = d.label || '';
    gx('progress', [['X', String(t('cancel_x')).replace(/^\[X\]\s*/i, '')]]);
    bar.style.transition = 'none'; bar.style.width = '0%';
    el.classList.remove('hidden');
    requestAnimationFrame(() => requestAnimationFrame(() => { bar.style.transition = `width ${d.ms}ms linear`; bar.style.width = '100%'; }));
    progT = setTimeout(() => { el.classList.add('hidden'); gx('progress', []); }, d.ms + 400);
}
function study(d) {
    const el = $('#study');
    if (!d.show) { el.classList.add('hidden'); return; }
    el.classList.remove('hidden');
    el.classList.toggle('cam', d.mode === 'cam');
    el.classList.toggle('lock', !d.searching);
    el.classList.toggle('done', !!d.done);
    el.querySelector('.st-ico use').setAttribute('href', d.mode === 'cam' ? '#i-cam' : '#i-bino');
    el.querySelector('circle.prog').style.strokeDashoffset = 289 * (1 - (d.progress || 0));
    const e = d.species && S.st ? IDX.all[d.species] : null;
    $('#st-name').textContent = d.searching ? t('searching') : (e && d.known ? nm(e.def) : t('unknown_short'));
    let sub = '';
    if (!d.searching) {
        if (d.mode === 'cam') sub = d.locked ? `🔒 ${t('locked_lvl')} ${d.locked}` : (d.done ? t('done_record') : t('cam_hint')) + ` · ${d.dist}m`;
        else sub = d.done ? t('done_study') : `${t('studying')} ${Math.round((d.progress || 0) * 100)}% · ${d.dist}m`;
    }
    $('#st-sub').textContent = sub;
    $('#st-stars').innerHTML = d.quality ? '★'.repeat(d.quality) + `<span class="off">${'★'.repeat(3 - d.quality)}</span>` : '';
}
let lvT = null, dcT = null, spT = null;
function levelup(d) {
    $('#lv-num').textContent = d.level;
    $('#lv-title').textContent = d.title ? (d.title[S.lang] || d.title.pt) : '';
    $('#lv-rewards').innerHTML = (d.rewards || []).map(r => `<span>${r.item ? `${r.amount || 1}x ${esc(itemLabel(r.item))}` : `+${r.points} ${esc(t('points'))}`}</span>`).join('');
    const el = $('#levelup'); el.classList.remove('hidden'); el.style.animation = 'none'; void el.offsetWidth; el.style.animation = '';
    clearTimeout(lvT); lvT = setTimeout(() => el.classList.add('hidden'), 5500);
}
function discovery(d) {
    const e = S.st && IDX.all[d.species]; if (!e) return;
    $('#dc-img').src = img(e.def.img); $('#dc-img').onerror = function () { this.onerror = null; this.src = FALLBACK; };
    $('#dc-name').textContent = nm(e.def); $('#dc-latin').textContent = e.def.latin || '';
    $('#dc-stamp').innerHTML = `<span class="dc-mark"><i>✓</i>${esc(t('m_' + d.mark))}</span>`;
    $('#dc-gain').innerHTML = `${d.xp ? `+${d.xp} XP` : ''}${d.points ? `<em>+${d.points} ${esc(t('points'))}</em>` : ''}`;
    const el = $('#discovery'); el.classList.remove('hidden'); el.style.animation = 'none'; void el.offsetWidth; el.style.animation = '';
    clearTimeout(dcT); dcT = setTimeout(() => el.classList.add('hidden'), 6500);
}
function sealPop(d) {
    const c = S.st && S.st.collections.find(x => x.id === d.id);
    $('#sp-seal').innerHTML = sealSvg(d.color || (c && c.color) || '#7a1f1f', c ? c.icon : '★', d.master ? 2 : 1, d.id);
    $('#sp-name').textContent = d.name ? (d.name[S.lang] || d.name.pt) : '';
    $('#sp-sub').textContent = d.master ? t('seal_master') : t('seal_got');
    const el = $('#sealpop'); el.classList.remove('hidden'); el.style.animation = 'none'; void el.offsetWidth; el.style.animation = '';
    clearTimeout(spT); spT = setTimeout(() => el.classList.add('hidden'), 4200);
}
function openHint(id) {
    const e = S.st && IDX.all[id];
    $('#hint-img').src = e ? img(e.def.img) : FALLBACK;
    $('#hint-text').textContent = e ? hintText(id) : '…';
    $('#hint-wrap').classList.remove('hidden');
}
function closeHint() { $('#hint-wrap').classList.add('hidden'); post('closeHint'); }
$('#hint-close').addEventListener('click', closeHint);

/* ---------------------------------------------------------------- mensagens do Lua */
window.addEventListener('message', ({ data: d }) => {
    if (!d || !d.action) return;
    switch (d.action) {
        case 'static': S.st = d.data; S.st.archive = S.st.archive || [10, 20, 40, 120]; S.st.qmult = S.st.qmult || [0.7, 1, 1.4];
            if (d.lang) S.lang = d.lang; indexStatic(); applyStatic(); break;
        case 'book':
            if (d.open) {
                S.book = d.data; if (d.lang) S.lang = d.lang; if (d.tab) S.tab = d.tab;
                $('#book-wrap').classList.remove('hidden'); $('#bubble').classList.add('hidden'); render(true);
            } else $('#book-wrap').classList.add('hidden');
            break;
        case 'toast': toast(d); break;
        case 'bubble': bubble(d); break;
        case 'progress': progress(d); break;
        case 'study': study(d); break;
        case 'flash': { const f = $('#flash'); f.classList.remove('on'); void f.offsetWidth; f.classList.add('on'); break; }
        case 'levelup': levelup(d); break;
        case 'discovery': discovery(d); break;
        case 'seal': sealPop(d); break;
        case 'markToast': { const e = S.st && IDX.all[d.species]; if (e) { toast({ kind: 'good', title: t('marked') + ': ' + t('m_' + d.mark), text: nm(e.def), img: e.def.img }); xpFloat(d.xp, d.points); } break; }
        case 'noteToast': { const e = S.st && IDX.all[d.species]; if (e) toast({ kind: 'info', title: t('new_note'), text: nm(e.def), img: e.def.img, ms: 2600 }); break; }
        case 'xpFloat': xpFloat(d.xp, d.points); break;
        case 'stats': if (S.book) { S.book.xp = d.xp; S.book.points = d.points; if (!$('#book-wrap').classList.contains('hidden')) renderTop(); } break;
        case 'hint': openHint(d.species); break;
    }
});
applyStatic();

// ============================================================================
//  Garden · cancelar discreto
//  O "X cancelar / voltar / parar" sai das caixas grandes e vira um botãozinho
//  no canto superior esquerdo, logo abaixo da hora, da voz e da temperatura.
// ============================================================================
const GX_KEYS = /^(x|alt|esc|backspace|bksp|\[x\])$/i;
const GX_WORDS = /^(cancelar|cancel|voltar|back|sair|exit|parar|stop|desistir|give up|levantar|stand up|largar|drop)\b/i;
const GX_EXACT = /^(cancelar|cancel|voltar|back|parar|stop|desistir|give up|levantar|stand up)$/i;
function gxIs(k) {
  if (!k) return false;
  if (k.cancel) return true;
  const key = String((Array.isArray(k) ? k[0] : (k.key ?? k.k)) ?? '').trim();
  const lb = String((Array.isArray(k) ? k[1] : (k.label ?? k.t ?? k.text)) ?? '').trim();
  return (GX_KEYS.test(key) && GX_WORDS.test(lb)) || GX_EXACT.test(lb);
}
const GX_SET = {};
function gx(id, list) {
  let box = document.getElementById('gx-cancel');
  if (!box) {
    const st = document.createElement('style');
    st.textContent = '#gx-cancel{position:fixed;left:1.4vw;top:13.5vh;z-index:9999;display:flex;flex-direction:column;align-items:flex-start;gap:.5vh;pointer-events:none}' +
      '#gx-cancel[hidden]{display:none!important}' +
      '#gx-cancel .gx{display:inline-flex;align-items:center;gap:.6vh;height:2.4vh;padding:0 1vh 0 .3vh;border-radius:99px;background:rgba(27,28,31,.78);border:1px solid rgba(255,255,255,.1);' +
      'font:600 1.05vh/1 Inter,sans-serif;letter-spacing:.05em;text-transform:uppercase;color:#c9cdd2;text-shadow:0 1px 3px rgba(0,0,0,.6);white-space:nowrap;animation:gxIn .25s ease}' +
      '#gx-cancel kbd{display:inline-grid;place-items:center;min-width:1.8vh;height:1.8vh;padding:0 .45vh;border-radius:99px;background:#ff5a6a;color:#fff;font:800 .95vh/1 Inter,sans-serif;box-shadow:none;margin:0;border:0}' +
      '@keyframes gxIn{from{opacity:0;transform:translateX(-.6vh)}}';
    document.head.appendChild(st);
    box = document.createElement('div');
    box.id = 'gx-cancel';
    box.hidden = true;
    document.body.appendChild(box);
  }
  GX_SET[id] = (list || []).map((k) => (Array.isArray(k) ? { key: k[0], label: k[1] } : { key: k.key ?? k.k, label: k.label ?? k.t ?? k.text }));
  const all = [];
  Object.keys(GX_SET).forEach((n) => GX_SET[n].forEach((i) => all.push(i)));
  const e = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  box.innerHTML = all.map((i) => '<span class="gx"><kbd>' + e(i.key) + '</kbd>' + e(i.label) + '</span>').join('');
  box.hidden = !all.length;
}
