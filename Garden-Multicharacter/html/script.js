/* ==========================================================================
   Garden Studios · rsg-multicharacter (NUI)
   Mesmos callbacks do script original: setupCharacters · cDataPed · selectCharacter
   createNewCharacter · removeCharacter · removeBlur
   ========================================================================== */
const RES = (() => { try { return GetParentResourceName(); } catch (e) { return 'rsg-multicharacter'; } })();
const post = (name, data = {}) => fetch(`https://${RES}/${name}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(data)
}).catch(() => {});

const $ = s => document.querySelector(s);
const app = $('#app');
const slotsEl = $('#slots');
const LOADING_MIN_MS = 2600; // tempo mínimo da tela de carregamento (a câmera faz a entrada nesse tempo)

let nChar = 5;
let unlocked = 1;     // slots liberados (o resto é VIP)
let vipText = '';
let chars = {};        // cid -> dados do personagem
let selected = null;   // cid selecionado
let openedAt = 0;
let loadingTexts = [];
let loadTimer = null;

// ---------------- idioma (Config.Language = 'pt' | 'en') ----------------
const LANGS = {
    en: {
        title: 'Characters', lead: 'Choose who walks the frontier today, or bring a new soul into the world.',
        delete: 'Delete', back: 'Return', create: 'Create', play: 'Play', select: 'Select a character',
        tip: 'Your soul waits between worlds<br>until you choose to ride.',
        newTitle: 'New character', newText: 'You will be taken to the character creator. Your new soul will be stored in this slot.',
        delTitle: 'Delete character?', delText: 'will be gone forever. This can not be undone.',
        loading: ['Loading characters', 'Summoning souls', 'Almost there'],
        civilian: 'Civilian', emptySlot: 'Empty slot', createNew: 'Create a new character', slot: 'Slot', character: 'Character',
        emptyNote: 'This slot has no character yet. Press <b>Create</b> to open the character creator.',
        vipSlot: 'VIP slot', locked: 'Locked', vipNote: 'Extra slots are a VIP perk. Talk to the staff on Discord.',
        woman: 'Woman', man: 'Man', birth: 'Birth date', nationality: 'Nationality', job: 'Job', cash: 'Cash', cid: 'Citizen ID', currency: '$',
        locale: 'en-US',
    },
    pt: {
        title: 'Personagens', lead: 'Escolha quem vai cavalgar pela fronteira hoje, ou traga uma nova alma ao mundo.',
        delete: 'Apagar', back: 'Voltar', create: 'Criar', play: 'Jogar', select: 'Escolha um personagem',
        tip: 'Sua alma espera entre mundos<br>até você decidir cavalgar.',
        newTitle: 'Novo personagem', newText: 'Você será levado ao criador de personagem. Sua nova alma ficará salva neste slot.',
        delTitle: 'Apagar personagem?', delText: 'vai sumir para sempre. Isso não pode ser desfeito.',
        loading: ['Carregando personagens', 'Invocando almas', 'Quase lá'],
        civilian: 'Civil', emptySlot: 'Slot vazio', createNew: 'Criar um novo personagem', slot: 'Slot', character: 'Personagem',
        emptyNote: 'Este slot ainda não tem personagem. Aperte <b>Criar</b> para abrir o criador de personagem.',
        vipSlot: 'Slot VIP', locked: 'Trancado', vipNote: 'Slots extras são benefício VIP. Fale com a staff no Discord.',
        woman: 'Mulher', man: 'Homem', birth: 'Nascimento', nationality: 'Nacionalidade', job: 'Profissão', cash: 'Dinheiro', cid: 'ID de cidadão', currency: '$',
        locale: 'pt-BR',
    },
};
let LANG = 'pt';
const T = k => (LANGS[LANG] || LANGS.en)[k];
function setLang(l) {
    LANG = LANGS[l] ? l : 'en';
    document.documentElement.lang = LANG === 'pt' ? 'pt-BR' : 'en';
    document.querySelectorAll('[data-i18n]').forEach(el => el.textContent = T(el.dataset.i18n));
    document.querySelectorAll('[data-i18n-html]').forEach(el => el.innerHTML = T(el.dataset.i18nHtml));
    document.querySelectorAll('[data-i18n-title]').forEach(el => el.title = T(el.dataset.i18nTitle));
    loadingTexts = T('loading');
}

const ICON_LOCK = '<svg viewBox="0 0 24 24"><rect x="5" y="11" width="14" height="10" rx="1.5"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>';
const ICON_PLUS = '<svg viewBox="0 0 24 24"><path d="M12 5v14M5 12h14"/></svg>';
const esc = s => String(s ?? '').replace(/[&<>"'`=\/]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;', '/': '&#x2F;', '`': '&#x60;', '=': '&#x3D;' }[c]));
const initials = c => ((c.charinfo.firstname || '?')[0] + (c.charinfo.lastname || '')[0]).toUpperCase();
const money = v => '$' + Number(v || 0).toLocaleString(T('locale'), { minimumFractionDigits: 0, maximumFractionDigits: 2 });

// ---------------- slots VIP ----------------
const usedSlots = () => Object.keys(chars).length;
const isLocked = i => !chars[i] && usedSlots() >= unlocked;

// ---------------- render ----------------
function renderSlots() {
    let html = '';
    for (let i = 1; i <= nChar; i++) {
        const c = chars[i];
        const active = selected === i ? ' active' : '';
        if (c) {
            html += `<button class="slot${active}" data-cid="${i}">
                <span class="av">${esc(initials(c))}</span>
                <span class="meta"><span class="name">${esc(c.charinfo.firstname)} ${esc(c.charinfo.lastname)}</span>
                <span class="sub">${esc(c.job?.label || T('civilian'))} · ${money(c.money?.cash)}</span></span>
                <span class="num">${String(i).padStart(2, '0')}</span></button>`;
        } else if (isLocked(i)) {
            html += `<button class="slot empty locked${active}" data-cid="${i}">
                <span class="av">${ICON_LOCK}</span>
                <span class="meta"><span class="name">${T('vipSlot')}</span><span class="sub">${T('locked')}</span></span>
                <span class="num">${String(i).padStart(2, '0')}</span></button>`;
        } else {
            html += `<button class="slot empty${active}" data-cid="${i}">
                <span class="av">${ICON_PLUS}</span>
                <span class="meta"><span class="name">${T('emptySlot')}</span><span class="sub">${T('createNew')}</span></span>
                <span class="num">${String(i).padStart(2, '0')}</span></button>`;
        }
    }
    slotsEl.innerHTML = html;
}

function renderInfo() {
    const info = $('#info');
    if (!selected) { info.classList.remove('on'); return; }
    const c = chars[selected];
    if (!c && isLocked(selected)) {
        $('#info-kicker').textContent = T('slot') + ' ' + String(selected).padStart(2, '0');
        $('#info-name').textContent = T('vipSlot');
        $('#info-rows').innerHTML = '<p class="empty-note">' + esc(vipText || T('vipNote')) + '</p>';
    } else if (!c) {
        $('#info-kicker').textContent = T('slot') + ' ' + String(selected).padStart(2, '0');
        $('#info-name').textContent = T('emptySlot');
        $('#info-rows').innerHTML = '<p class="empty-note">' + T('emptyNote') + '</p>';
    } else {
        const ci = c.charinfo;
        $('#info-kicker').textContent = (ci.gender == 1 ? T('woman') : T('man')) + ' · ' + T('slot') + ' ' + String(selected).padStart(2, '0');
        $('#info-name').textContent = `${ci.firstname} ${ci.lastname}`;
        $('#info-rows').innerHTML = `
            <div class="row"><span>${T('birth')}</span><b>${esc(ci.birthdate)}</b></div>
            <div class="row"><span>${T('nationality')}</span><b>${esc(ci.nationality)}</b></div>
            <div class="row"><span>${T('job')}</span><b>${esc(c.job?.label || T('civilian'))}</b></div>
            <div class="row cash"><span>${T('cash')}</span><b>${money(c.money?.cash)}</b></div>
            <div class="row wide"><span>${T('cid')}</span><b>${esc(c.citizenid)}</b></div>`;
    }
    info.classList.remove('on'); void info.offsetWidth; info.classList.add('on');
}

function renderButtons() {
    const play = $('#play'), del = $('#delete');
    play.disabled = !selected || isLocked(selected);
    del.disabled = !(selected && chars[selected]);
    $('#play-text').textContent = !selected ? T('select') : (chars[selected] ? T('play') : (isLocked(selected) ? T('locked') : T('create')));
}

function select(cid, fromClick) {
    if (selected === cid) { if (fromClick && !chars[cid] && !isLocked(cid)) $('#modal-create').classList.add('on'); return; }
    selected = cid;
    renderSlots(); renderInfo(); renderButtons();
    post('cDataPed', { cData: chars[cid] || null });
    // slot vazio e livre: já leva para o criador (com confirmação)
    if (fromClick && !chars[cid] && !isLocked(cid)) $('#modal-create').classList.add('on');
}

// ---------------- abrir / fechar ----------------
function open(n, u, vt) {
    nChar = n || nChar;
    unlocked = Number(u) || 1;
    vipText = vt || '';
    chars = {}; selected = null; openedAt = Date.now();
    app.classList.remove('hidden', 'ready');
    $('#loading').classList.remove('out');
    $('#info').classList.remove('on');
    closeModals();
    renderSlots(); renderButtons();
    let k = 0; $('#loading-text').textContent = loadingTexts[0];
    clearInterval(loadTimer);
    loadTimer = setInterval(() => { k = (k + 1) % loadingTexts.length; $('#loading-text').textContent = loadingTexts[k]; }, 1100);
    setTimeout(() => post('setupCharacters'), 600);
}

function finishLoading() {
    const wait = Math.max(0, LOADING_MIN_MS - (Date.now() - openedAt));
    setTimeout(() => {
        clearInterval(loadTimer);
        $('#loading').classList.add('out');
        app.classList.add('ready');
        post('removeBlur');
    }, wait);
}

function close() {
    clearInterval(loadTimer);
    app.classList.add('hidden');
    closeModals();
}

function closeModals() { document.querySelectorAll('.modal').forEach(m => m.classList.remove('on')); }

// ---------------- eventos ----------------
slotsEl.addEventListener('click', e => {
    const b = e.target.closest('.slot');
    if (b) select(Number(b.dataset.cid), true);
});

$('#play').addEventListener('click', () => {
    if (!selected) return;
    if (isLocked(selected)) return;
    if (chars[selected]) {
        post('selectCharacter', { cData: chars[selected] });
        app.classList.remove('ready');
        $('#info').classList.remove('on');
    } else {
        $('#modal-create').classList.add('on');
    }
});

$('#create-confirm').addEventListener('click', () => {
    if (!selected || chars[selected] || isLocked(selected)) { closeModals(); return; }
    post('createNewCharacter', { cid: String(selected) });
    close();
});

$('#delete').addEventListener('click', () => {
    const c = chars[selected];
    if (!c) return;
    $('#del-name').textContent = `${c.charinfo.firstname} ${c.charinfo.lastname}`;
    $('#modal-delete').classList.add('on');
});

$('#delete-confirm').addEventListener('click', () => {
    const c = chars[selected];
    closeModals();
    if (c) post('removeCharacter', { citizenid: c.citizenid });
});

document.querySelectorAll('[data-close]').forEach(b => b.addEventListener('click', closeModals));
document.addEventListener('keydown', e => { if (e.key === 'Escape') closeModals(); });

window.addEventListener('message', ({ data }) => {
    if (data.action === 'ui') {
        if (data.lang) setLang(data.lang);
        if (data.toggle) open(data.nChar, data.unlocked, data.vipText); else close();
    }
    if (data.action === 'setupCharacters') {
        chars = {};
        (data.characters || []).forEach(c => { chars[Number(c.cid)] = c; });
        renderSlots(); renderButtons();
        finishLoading();
        // seleciona o primeiro personagem automaticamente para já mostrar o fantasma
        const first = Object.keys(chars).map(Number).sort((a, b) => a - b)[0];
        setTimeout(() => select(first || 1), Math.max(0, LOADING_MIN_MS - (Date.now() - openedAt)) + 150);
    }
});

setLang(LANG);
