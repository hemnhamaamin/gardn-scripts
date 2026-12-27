// Garden Curral · painel central (/curral_mestre)
(() => {
  const $ = (s) => document.querySelector(s);
  const post = (n, d) => fetch(`https://${GetParentResourceName()}/${n}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(d || {}) }).then((r) => r.json()).catch(() => ({}));
  const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const L = {
    pt: { sub: 'Painel central · só admin e tester', pens: 'Cercados', points: 'Pontos', hives: 'Colmeias', rules: 'Regras', show: 'Mostrar pontos', hide: 'Esconder pontos',
      add: 'Marcar ponto novo', kind: 'Tipo', pen: 'Cercado', sp: 'Espécie', mark: 'Marcar no chão', newPen: 'nome do cercado (ex.: galinheiro)',
      k: { animal: 'Animal', bebedouro: 'Bebedouro', limpeza: 'Ponto de varrer', esterco: 'Ponto de esterco', agua: 'Água', loja: 'Armazém', kit: 'Kit grátis' },
      kk: { animal: 'Animal', trough: 'Bebedouro', clean: 'Varrer', dung: 'Esterco', water: 'Água', shop: 'Armazém', kit: 'Kit grátis' },
      qty: 'Quantos', multi: 'Marcar vários seguidos (Backspace termina)', qtyHint: 'Animais, varrer e esterco: cria vários em volta de onde você mirar.',
      prop: 'Prop', noProp: 'Sem prop (usa o do mapa)', propPh: 'Escolha ou digite o nome do prop',
      animals: 'animais', troughs: 'bebedouros', cleanPts: 'pontos de varrer', dungPts: 'pontos de esterco', dungNow: 'esterco no chão',
      clean: 'Limpo', dirty: 'Sujo', water: 'Com água', dry: 'Seco', ago: 'há {n} min', fed: 'comeu', hungry: 'com fome', alive: 'vivo', dead: 'morto', away: 'fora (ninguém perto)', back: 'volta em', aliveN: 'vivos', deadN: 'mortos',
      aReady: 'Pronto para colher', aReadyAll: 'Tudo pronto para colher (teste)', readyHint: 'Deixa os animais alimentados e escovados, bebedouros cheios, curral limpo e zera a espera de coleta.', aClean: 'Limpar agora', aWater: 'Encher bebedouros', aFeed: 'Alimentar todos', aDung: 'Tirar esterco', aRename: 'Renomear', aDel: 'Apagar cercado', sure: 'Clique de novo para confirmar',
      go: 'Ir até', del: 'Apagar', fill: 'Encher mel', owner: 'Dono', flowers: 'Flores', honey: 'Mel', nat: 'Flores nativas', natHint: 'Jardim do mapa em volta que o jogo não conta sozinho', own: 'canteiros', scan: 'achadas', natN: 'nativas', all: 'Todos os cercados', noPens: 'Nenhum cercado ainda. Marque um animal ou um bebedouro com um nome de cercado.',
      noPts: 'Nenhum ponto.', noHives: 'Nenhuma colmeia colocada.', reset: 'Padrão', rulesHint: 'Muda na hora para todo mundo e fica salvo. "Padrão" volta ao valor do config.lua.', rename: 'Novo nome', ok: 'OK' },
    en: { sub: 'Central panel · admin and tester only', pens: 'Pens', points: 'Points', hives: 'Hives', rules: 'Rules', show: 'Show points', hide: 'Hide points',
      add: 'Mark a new point', kind: 'Kind', pen: 'Pen', sp: 'Species', mark: 'Mark on the ground', newPen: 'pen name (e.g. coop)',
      k: { animal: 'Animal', bebedouro: 'Trough', limpeza: 'Sweep spot', esterco: 'Manure spot', agua: 'Water', loja: 'Store', kit: 'Free kit' },
      kk: { animal: 'Animal', trough: 'Trough', clean: 'Sweep', dung: 'Manure', water: 'Water', shop: 'Store', kit: 'Free kit' },
      qty: 'How many', multi: 'Mark several in a row (Backspace ends)', qtyHint: 'Animals, sweep and manure: creates several around where you aim.',
      prop: 'Prop', noProp: 'No prop (use the map one)', propPh: 'Pick or type the prop name',
      animals: 'animals', troughs: 'troughs', cleanPts: 'sweep spots', dungPts: 'manure spots', dungNow: 'manure on the ground',
      clean: 'Clean', dirty: 'Dirty', water: 'Has water', dry: 'Dry', ago: '{n} min ago', fed: 'fed', hungry: 'hungry', alive: 'alive', dead: 'dead', away: 'away (nobody near)', back: 'back in', aliveN: 'alive', deadN: 'dead',
      aReady: 'Ready to collect', aReadyAll: 'Everything ready to collect (test)', readyHint: 'Leaves animals fed and brushed, troughs full, pen clean and resets the collect wait.', aClean: 'Clean now', aWater: 'Fill troughs', aFeed: 'Feed all', aDung: 'Remove manure', aRename: 'Rename', aDel: 'Delete pen', sure: 'Click again to confirm',
      go: 'Go to', del: 'Delete', fill: 'Fill honey', owner: 'Owner', flowers: 'Flowers', honey: 'Honey', nat: 'Native flowers', natHint: 'Map garden around it that the game does not count by itself', own: 'beds', scan: 'found', natN: 'native', all: 'All pens', noPens: 'No pens yet. Mark an animal or a trough with a pen name.',
      noPts: 'No points.', noHives: 'No hives placed.', reset: 'Default', rulesHint: 'Changes right away for everyone and is saved. "Default" goes back to config.lua.', rename: 'New name', ok: 'OK' },
  };
  let D = null, tab = 'pens', T = L.pt, pf = '', showOn = false;
  const sp = (id) => (D.species.find((x) => x.id === id) || {}).label || id || '';
  const call = (name, data, reload = true) => post('adm', { name, data, reload });
  // contagem dos mortos: cada animal morto guarda a hora em que volta (relógio do navegador)
  let got = Date.now();
  const mmss = (sec) => { sec = Math.max(0, Math.ceil(sec)); const m = Math.floor(sec / 60), x = sec % 60; return `${m}:${String(x).padStart(2, '0')}`; };
  const until = (a) => got + (a.left || 0) * 1000;
  const stTag = (a) => a.st === 'dead'
    ? `<span class="tag dead">${T.dead} · ${T.back} <b data-until="${until(a)}">${mmss(a.left)}</b></span>`
    : a.st === 'alive' ? `<span class="tag on">${T.alive}</span>` : `<span class="tag off">${T.away}</span>`;
  setInterval(() => {
    if (!D || $('#adm').hidden) return;
    let ended = false;
    document.querySelectorAll('[data-until]').forEach((el) => {
      const left = (+el.dataset.until - Date.now()) / 1000;
      el.textContent = mmss(left);
      if (left <= 0) ended = true;
    });
    const typing = /INPUT|SELECT|TEXTAREA/.test((document.activeElement || {}).tagName || '');
    if ((ended || Date.now() - got > 30000) && !typing) { got = Date.now() + 1e9; post('adm', { name: 'isAdmin', data: {}, reload: true }); }
  }, 1000);

  function render() {
    if (!D) return;
    $('#aSub').textContent = T.sub;
    const n = { pens: D.pens.length, points: D.points.length, hives: D.hives.length };
    $('#aTabs').innerHTML = ['pens', 'points', 'hives', 'rules'].map((k) => `<button type="button" class="tab ${tab === k ? 'on' : ''}" data-tab="${k}">${T[k]}${n[k] != null ? ` <span class="n">${n[k]}</span>` : ''}</button>`).join('');
    $('#aTabs').querySelectorAll('[data-tab]').forEach((b) => b.onclick = () => { tab = b.dataset.tab; render(); });
    $('#aShow').textContent = showOn ? T.hide : T.show; $('#aShow').className = 'hb' + (showOn ? ' on' : '');
    const penNames = D.pens.map((p) => p.name);
    const addBar = `<div class="card"><h3>${T.add}</h3><div class="row">
      <label class="f">${T.kind}<select class="inp" id="nKind">${Object.entries(T.k).map(([k, v]) => `<option value="${k}">${v}</option>`).join('')}</select></label>
      <label class="f">${T.pen}<input class="inp" id="nPen" list="penDL" placeholder="${esc(T.newPen)}" value="${esc(pf)}"><datalist id="penDL">${penNames.map((x) => `<option value="${esc(x)}">`).join('')}</datalist></label>
      <label class="f" id="nSpW">${T.sp}<select class="inp" id="nSp">${D.species.map((x) => `<option value="${x.id}">${esc(x.label)}</option>`).join('')}</select></label>
      <label class="f" id="nPropW">${T.prop}<input class="inp" id="nProp" list="nPropDL" placeholder="${esc(T.propPh)}" autocomplete="off" spellcheck="false"><datalist id="nPropDL"></datalist></label>
      <label class="f" id="nQtyW" style="max-width:6rem;min-width:5rem">${T.qty}<input class="inp" id="nQty" type="number" min="1" max="12" value="1"></label>
      <button type="button" class="btn cy" id="nGo">${T.mark}</button></div>
      <div class="row" style="margin-top:.5rem;align-items:center"><label class="check"><input type="checkbox" id="nMulti"><i></i></label><span class="hint2" style="flex:1">${T.multi} · ${T.qtyHint}</span></div></div>`;
    const tag = (on, a, b) => `<span class="tag ${on ? 'on' : 'off'}">${on ? a : b}</span>`;
    let body = '';
    if (tab === 'pens') {
      body = addBar + `<div class="card"><div class="row" style="align-items:center"><span class="hint2" style="flex:1">${T.readyHint}</span><button class="btn cy" data-pen="" data-op="readyAll">${T.aReadyAll}</button></div></div><h3>${T.pens}</h3>` + (D.pens.length ? `<div class="pens">${D.pens.map((p) => {
        const by = {}; p.animals.forEach((a) => { by[a.sp] = (by[a.sp] || 0) + 1; });
        const fed = p.animals.filter((a) => a.food).length;
        const nDead = p.animals.filter((a) => a.st === 'dead').length, nAlive = p.animals.filter((a) => a.st === 'alive').length;
        const deadList = p.animals.filter((a) => a.st === 'dead');
        return `<div class="card"><div class="ct">${esc(p.name)}<small>${p.animals.length} ${T.animals} · ${p.troughs.length} ${T.troughs}</small></div>
          <div class="tags">${tag(p.isClean, T.clean + (p.cleanAgo != null ? ' · ' + T.ago.replace('{n}', p.cleanAgo) : ''), T.dirty)}${tag(p.water, T.water, T.dry)}
            ${p.animals.length ? tag(fed === p.animals.length, `${fed}/${p.animals.length} ${T.fed}`, `${fed}/${p.animals.length} ${T.fed}`) : ''}
            ${p.animals.length ? `<span class="tag on">${nAlive} ${T.aliveN}</span>` : ''}${nDead ? `<span class="tag dead">${nDead} ${T.deadN}</span>` : ''}</div>
          ${deadList.length ? `<div class="chips">${deadList.map((a) => `<span class="chip dead"><b>#${a.id}</b> ${esc(sp(a.sp))} · ${T.back} <b data-until="${until(a)}">${mmss(a.left)}</b></span>`).join('')}</div>` : ''}
          <div class="chips">${Object.entries(by).map(([k, c]) => `<span class="chip"><b>${c}×</b> ${esc(sp(k))}</span>`).join('')}
            ${p.troughs.map((t) => `<span class="chip"><b>#${t.id}</b> ${t.lvl}%</span>`).join('')}
            <span class="chip"><b>${p.clean}</b> ${T.cleanPts}</span><span class="chip"><b>${p.dung}</b> ${T.dungPts}</span><span class="chip"><b>${p.dungNow}</b> ${T.dungNow}</span></div>
          <div class="acts"><button class="btn cy sm" data-pen="${esc(p.name)}" data-op="ready">${T.aReady}</button><button class="btn gh sm" data-pen="${esc(p.name)}" data-op="clean">${T.aClean}</button><button class="btn gh sm" data-pen="${esc(p.name)}" data-op="water">${T.aWater}</button>
            <button class="btn gh sm" data-pen="${esc(p.name)}" data-op="feed">${T.aFeed}</button><button class="btn gh sm" data-pen="${esc(p.name)}" data-op="dung">${T.aDung}</button>
            <button class="btn gh sm" data-pts="${esc(p.name)}">${T.points}</button><button class="btn gh sm" data-ren="${esc(p.name)}">${T.aRename}</button>
            <button class="btn red sm" data-pen="${esc(p.name)}" data-op="delete" data-confirm="1">${T.aDel}</button></div></div>`;
      }).join('')}</div>` : `<div class="empty">${T.noPens}</div>`);
    } else if (tab === 'points') {
      const list = D.points.filter((p) => !pf || p.pen === pf);
      body = addBar + `<div class="card"><div class="row"><label class="f">${T.pen}<select class="inp" id="pFilter"><option value="">${T.all}</option>${penNames.map((x) => `<option ${x === pf ? 'selected' : ''}>${esc(x)}</option>`).join('')}</select></label></div></div>` +
        (list.length ? `<div class="list">${list.map((p) => `<div class="li"><span class="ico">#${p.id}</span>
          <span class="nm"><b>${T.kk[p.k] || p.k}${p.k === 'animal' ? ' · ' + esc(sp(p.sp)) : ''}</b>${p.k === 'animal' && p.st ? ' ' + stTag(p) : ''}<small>${esc(p.pen || '—')} · ${(+p.x).toFixed(1)}, ${(+p.y).toFixed(1)}, ${(+p.z).toFixed(1)}</small></span>
          <span class="acts">${p.k === 'animal' ? `<select class="inp" data-spid="${p.id}">${D.species.map((x) => `<option value="${x.id}" ${x.id === p.sp ? 'selected' : ''}>${esc(x.label)}</option>`).join('')}</select>` : ''}
          ${p.k !== 'animal' ? `<input class="inp" style="width:13rem" data-propid="${p.id}" list="pDL${p.id}" value="${esc(p.prop || '')}" placeholder="${esc(T.noProp)}" title="${esc(T.propPh)}" autocomplete="off" spellcheck="false"><datalist id="pDL${p.id}">${((D.props || {})[p.k] || []).map((m) => `<option value="${esc(m)}">`).join('')}</datalist>` : ''}
          <button class="btn gh sm" data-go="${p.x},${p.y},${p.z}">${T.go}</button><button class="btn red sm" data-pdel="${p.id}" data-confirm="1">${T.del}</button></span></div>`).join('')}</div>` : `<div class="empty">${T.noPts}</div>`);
    } else if (tab === 'hives') {
      body = D.hives.length ? `<div class="list">${D.hives.map((h) => `<div class="li"><span class="ico">#${h.id}</span>
        <span class="nm"><b>${T.flowers}: ${h.f} · ${T.honey}: ${(+h.honey).toFixed(1)}</b><small>${T.owner}: ${esc(h.owner)} · ${h.own} ${T.own} + ${h.scan} ${T.scan} + ${h.nat} ${T.natN}</small></span>
        <span class="acts"><label class="f" style="min-width:7rem;max-width:8rem" title="${esc(T.natHint)}">${T.nat}<input class="inp" type="number" min="0" max="20" data-hnat="${h.id}" value="${h.nat}"></label>
        <button class="btn gh sm" data-go="${h.x},${h.y},${h.z}">${T.go}</button><button class="btn gh sm" data-hfill="${h.id}">${T.fill}</button><button class="btn red sm" data-hdel="${h.id}" data-confirm="1">${T.del}</button></span></div>`).join('')}</div>` : `<div class="empty">${T.noHives}</div>`;
    } else {
      body = `<p class="hint2">${T.rulesHint}</p><div class="rules">${D.ruleList.map((r, i) => `<div class="rule ${r.changed ? 'chg' : ''}"><span>${esc(r.label)}</span>
        ${r.kind === 'bool' ? `<label class="check"><input type="checkbox" data-ri="${i}" ${r.value ? 'checked' : ''}><i></i></label>` : `<input class="inp" data-ri="${i}" ${r.kind === 'num' ? 'type="number" step="any"' : ''} value="${esc(r.value)}">`}
        <button class="btn gh sm" data-rreset="${i}" ${r.changed ? '' : 'disabled'}>${T.reset}</button></div>`).join('')}</div>`;
    }
    $('#aBody').innerHTML = body;
    bind();
  }

  function bind() {
    const b = $('#aBody');
    const nk = $('#nKind');
    if (nk) {
      const pk = { bebedouro: 'trough', agua: 'water', limpeza: 'clean', esterco: 'dung', loja: 'shop', kit: 'kit' };
      const upd = () => {
        $('#nSpW').hidden = nk.value !== 'animal';
        $('#nQtyW').hidden = !['animal', 'limpeza', 'esterco'].includes(nk.value);
        const list = ((D.props || {})[pk[nk.value]]) || [];
        $('#nPropW').hidden = nk.value === 'animal';
        $('#nProp').value = '';
        $('#nPropDL').innerHTML = list.map((m) => `<option value="${esc(m)}">`).join('');
      };
      nk.onchange = upd; upd();
      $('#nGo').onclick = () => post('admPlace', { kind: nk.value, pen: $('#nPen').value.trim().replace(/\s+/g, '_'), sp: $('#nSp').value, prop: $('#nProp').value.trim(),
        count: Math.max(1, Math.min(12, Number($('#nQty').value) || 1)), multi: $('#nMulti').checked });
    }
    // confirmação dentro do painel: o primeiro clique só arma
    b.querySelectorAll('[data-confirm]').forEach((x) => x.addEventListener('click', (e) => {
      if (!x.dataset.armed) { e.stopImmediatePropagation(); x.dataset.armed = '1'; x.classList.add('armed'); x.textContent = T.sure; setTimeout(() => { if (x.isConnected) { delete x.dataset.armed; render(); } }, 3000); }
    }, true));
    b.querySelectorAll('[data-op]').forEach((x) => x.onclick = () => call('adminPen', { pen: x.dataset.pen, op: x.dataset.op }));
    b.querySelectorAll('[data-pts]').forEach((x) => x.onclick = () => { pf = x.dataset.pts; tab = 'points'; render(); });
    b.querySelectorAll('[data-ren]').forEach((x) => x.onclick = () => {
      const pen = x.dataset.ren;
      x.parentNode.innerHTML = `<input class="inp" style="width:14rem;height:2rem" id="renI" value="${esc(pen)}" placeholder="${T.rename}"><button class="btn cy sm" id="renOk">${T.ok}</button>`;
      $('#renI').focus();
      $('#renOk').onclick = () => call('adminPen', { pen, op: 'rename', to: $('#renI').value.trim() });
    });
    b.querySelectorAll('[data-go]').forEach((x) => x.onclick = () => { const [px, py, pz] = x.dataset.go.split(',').map(Number); post('admGo', { x: px, y: py, z: pz }); });
    b.querySelectorAll('[data-pdel]').forEach((x) => x.onclick = () => call('adminPoint', { id: +x.dataset.pdel, op: 'delete' }));
    b.querySelectorAll('[data-propid]').forEach((x) => x.onchange = () => call('adminPoint', { id: +x.dataset.propid, op: 'prop', prop: x.value.trim() }));
    b.querySelectorAll('[data-spid]').forEach((x) => x.onchange = () => call('adminPoint', { id: +x.dataset.spid, op: 'species', sp: x.value }));
    b.querySelectorAll('[data-hdel]').forEach((x) => x.onclick = () => call('adminHive', { id: +x.dataset.hdel, op: 'delete' }));
    b.querySelectorAll('[data-hnat]').forEach((x) => x.onchange = () => call('adminHive', { id: +x.dataset.hnat, op: 'nat', n: Number(x.value) }));
    b.querySelectorAll('[data-hfill]').forEach((x) => x.onclick = () => call('adminHive', { id: +x.dataset.hfill, op: 'fill' }));
    const pfS = $('#pFilter'); if (pfS) pfS.onchange = () => { pf = pfS.value; render(); };
    b.querySelectorAll('[data-ri]').forEach((x) => x.onchange = () => {
      const r = D.ruleList[+x.dataset.ri];
      const value = r.kind === 'bool' ? x.checked : r.kind === 'num' ? Number(x.value) : x.value;
      call('adminRule', { path: r.path, value });
    });
    b.querySelectorAll('[data-rreset]').forEach((x) => x.onclick = () => call('adminRule', { path: D.ruleList[+x.dataset.rreset].path, reset: true }));
  }

  $('#aClose').onclick = () => post('admClose');
  $('#aShow').onclick = () => post('admShow').then((r) => { showOn = !!r.on; render(); });
  window.addEventListener('keydown', (e) => { if (e.key === 'Escape' && !$('#adm').hidden) post('admClose'); });
  window.addEventListener('message', ({ data: m }) => {
    if (!m || m.action !== 'admin') return;
    if (m.close) { $('#adm').hidden = true; return; }
    D = m.data; T = L[D.lang] || L.pt; got = Date.now();
    $('#adm').hidden = false; render();
  });
})();
