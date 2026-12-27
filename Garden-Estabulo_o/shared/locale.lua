-- ============================================================================
--  Garden Estábulo · textos (PT/EN). A tela tem os próprios textos em html/app.js.
-- ============================================================================
GES_Locale = {
    pt = {
        no_perm      = 'Você não tem permissão.',
        far          = 'Chegue mais perto.',
        no_money     = 'Dinheiro insuficiente.',
        no_gold      = 'Bufunfas insuficientes.',
        no_goldres   = 'A loja VIP está fechada agora.',
        vip_only     = 'Este só sai por Bufunfas.',
        max_horses   = 'Você já tem %s cavalos. Venda ou dê um antes.',
        max_wagons   = 'Você já tem %s carroças.',
        no_stock     = 'Acabou o estoque deste.',
        bought       = 'Comprado: %s. Ele espera por você aqui no estábulo.',
        bought_w     = 'Comprada: %s.',
        bad_name     = 'Escolha um nome para ele.',
        active       = '%s agora é o seu cavalo principal. Assobie (H) para chamar.',
        renamed      = 'Nome trocado.',
        sold         = 'Vendido por %s.',
        no_sell_vip  = 'Cavalos VIP não podem ser vendidos por dinheiro.',
        no_active    = 'Escolha um cavalo principal no estábulo.',
        horse_inside = 'Saia do estabelecimento para chamar seu cavalo.',
        horse_dead   = '%s está ferido. Leve ao estábulo ou use um reanimador.',
        horse_healed = '%s está de pé de novo.',
        revived_auto = '%s se recuperou.',
        revive_paid  = 'Tratamento: %s',
        horse_hurt   = 'Seu cavalo caiu ferido!',
        bond_up      = 'O laço com %s subiu para o nível %s!',
        fed          = '%s gostou!',
        brushed      = '%s está limpinho.',
        brush_wait   = 'Ele já foi escovado há pouco.',
        no_item      = 'Você não tem %s.',
        shoes_worn   = 'As ferraduras de %s gastaram.',
        stored       = 'Guardado no estábulo.',
        -- carroças
        wagon_out    = 'Sua carroça está pronta lá fora.',
        wagon_in     = 'Carroça guardada.',
        wagon_busy   = 'Esta carroça já está fora.',
        no_wagon     = 'Você não tem carroça. Compre uma no estábulo.',
        no_spot      = 'O estábulo não tem vaga de carroça cadastrada.',
        -- treinador
        tr_none      = 'Traga o seu cavalo principal até aqui (montado ou do lado).',
        tr_max       = '%s já está no nível máximo de treino.',
        tr_cool      = '%s precisa descansar mais %s min.',
        tr_nocourse  = 'A pista ainda não foi montada.',
        tr_go        = 'Treino começou! Siga as etapas no canto da tela.',
        tr_out       = 'Volte para a área de treino.',
        season_gone  = 'Esse cavalo sazonal já foi embora da loja.',
        tier_full    = 'Essa categoria já tem o máximo de %s cavalos ativos.',
        tr_session   = 'O treino passou do tempo. Tente de novo depois.',
        tr_ok        = 'Treino concluído! %s subiu para o nível %s.',
        tr_fail      = 'Não deu tempo. Tente de novo depois.',
        tr_dismount  = 'Você desceu do cavalo: treino cancelado.',
        sh_done      = '%s está ferrado com %s.',
        sh_fail      = 'As ferraduras entortaram. Tente de novo.',
        sh_offer     = '%s quer ferrar seu cavalo (%s) por %s.',
        sh_sent      = 'Proposta enviada. Espere o dono aceitar.',
        sh_refused   = 'O dono recusou.',
        sh_paid      = 'Você recebeu %s pela ferragem.',
        sh_notyours  = 'Este cavalo não tem dono registrado.',
        sh_nojob     = 'Só ferradores podem ferrar cavalos dos outros.',
        -- domador
        tm_on        = 'Turno começou. Use o Mapa dos cavalos para ver as zonas.',
        map_on       = 'Zonas de cavalos selvagens no mapa.',
        map_off      = 'Zonas escondidas do mapa.',
        map_shift    = 'Bata o ponto no curral do domador para usar o mapa.',
        map_bought   = 'Você comprou o Mapa dos cavalos. Use na bolsa para ver as zonas.',
        map_have     = 'Você já tem o Mapa dos cavalos.',
        tm_off       = 'Turno encerrado.',
        tm_lasso     = 'Você recebeu um laço.',
        tm_go        = 'Monte nele! Segure firme (A / D) até ele se acalmar.',
        tm_ok        = 'Domado! Leve até o curral do domador.',
        tm_fail      = 'Ele te derrubou!',
        tm_paid      = 'Entrega: %s (%s)',
        tm_kept      = '%s agora é seu! Está no estábulo.',
        tm_nojob     = 'Este emprego é só para domadores.',
        tm_notamed   = 'Traga um cavalo domado montado.',
        tm_shift     = 'Bata o ponto com o domador primeiro.',
        -- vida e cruzamento
        foal_no_main = '%s ainda é potro. Fica adulto em %s.',
        preg_no_train= '%s está prenha. Nada de pista agora.',
        old_warn     = '%s está velhinho: falta(m) %s dia(s) de vida.',
        old_death    = '%s morreu de velhice aos %s dias. Descanse em paz.',
        revived_here = '%s levantou!',
        tm_lvl       = 'Você agora é domador nível %s!',
        tm_keeplvl   = 'Só domador nível %s pode ficar com um domado. Entregue este.',
        tm_zonelvl   = 'Esta área precisa de domador nível %s.',
        br_nojob     = 'Só quem tem o emprego de domador pode cruzar cavalos.',
        br_lvl       = 'Você precisa ser domador nível %s para cruzar.',
        br_pick      = 'Escolha um macho e uma fêmea seus.',
        br_bad       = '%s não pode cruzar agora: %s.',
        br_full      = 'Seu estábulo está cheio. Libere uma vaga para o potro.',
        br_ok        = 'Deu certo! %s está prenha. O potro nasce em %s.',
        br_fail      = 'Não pegou dessa vez (chance de %s). Descansem %s min.',
        br_born      = '%s nasceu! Filho de %s e %s. Está no seu estábulo.',
        br_wait      = 'O potro de %s quer nascer, mas o estábulo está cheio. Libere uma vaga.',
        r_dead = 'está ferido', r_foal = 'ainda é potro', r_young = 'ainda é novo demais', r_old = 'já passou da idade',
        r_bond = 'precisa de laço %s', r_foals = 'já teve %s potros', r_rest = 'descansando (%s)', r_preg = 'já está prenha',
        no_saddle    = '%s está sem sela. Compre uma no estábulo (Meus cavalos → Customizar).',
        no_bag       = '%s não tem alforje. Compre um no estábulo (Customizar).',
        tack_saved   = '%s está de visual novo! Total: %s.',
        wcust_saved  = 'A carroça %s está de cara nova! Total: %s.',
        wcust_free   = 'Carroça %s atualizada.',
        tack_free    = 'Visual de %s salvo.',
        tack_bad     = 'Esta peça não existe.',
        -- admin
        saved        = 'Salvo.',
        deleted      = 'Apagado.',
        seeded       = 'Catálogo padrão importado (%s itens).',
        course_rec   = 'Gravando a pista: ALT marca um ponto · Backspace desfaz · ENTER salva · RMB cancela',
        course_saved = 'Pista salva com %s pontos.',
    },
    en = {
        no_perm      = 'You do not have permission.',
        far          = 'Get closer.',
        no_money     = 'Not enough money.',
        no_gold      = 'Not enough Bufunfas.',
        no_goldres   = 'The VIP shop is closed right now.',
        vip_only     = 'This one is only sold for Bufunfas.',
        max_horses   = 'You already have %s horses. Sell or give one away first.',
        max_wagons   = 'You already have %s wagons.',
        no_stock     = 'This one is out of stock.',
        bought       = 'Bought: %s. It is waiting for you here at the stable.',
        bought_w     = 'Bought: %s.',
        bad_name     = 'Pick a name for it.',
        active       = '%s is now your main horse. Whistle (H) to call it.',
        renamed      = 'Name changed.',
        sold         = 'Sold for %s.',
        no_sell_vip  = 'VIP horses cannot be sold for money.',
        no_active    = 'Pick a main horse at the stable.',
        horse_inside = 'Step outside to call your horse.',
        horse_dead   = '%s is injured. Take it to the stable or use a reviver.',
        horse_healed = '%s is back on its feet.',
        revived_auto = '%s recovered.',
        revive_paid  = 'Treatment: %s',
        horse_hurt   = 'Your horse went down injured!',
        bond_up      = 'Your bond with %s went up to level %s!',
        fed          = '%s liked it!',
        brushed      = '%s is all clean.',
        brush_wait   = 'It was brushed a moment ago.',
        no_item      = 'You do not have %s.',
        shoes_worn   = '%s\'s horseshoes wore out.',
        stored       = 'Stored at the stable.',
        wagon_out    = 'Your wagon is ready outside.',
        wagon_in     = 'Wagon stored.',
        wagon_busy   = 'This wagon is already out.',
        no_wagon     = 'You have no wagon. Buy one at the stable.',
        no_spot      = 'This stable has no wagon spot set.',
        tr_none      = 'Bring your main horse here (riding it or next to you).',
        tr_max       = '%s is already at the top training level.',
        tr_cool      = '%s needs to rest %s more min.',
        tr_nocourse  = 'The course is not set up yet.',
        tr_go        = 'Training started! Follow the steps on screen.',
        tr_out       = 'Get back to the training grounds.',
        season_gone  = 'This seasonal horse has already left the shop.',
        tier_full    = 'This category already has the maximum of %s active horses.',
        tr_session   = 'The session ran out of time. Try again later.',
        tr_ok        = 'Training done! %s reached level %s.',
        tr_fail      = 'Out of time. Try again later.',
        tr_dismount  = 'You got off the horse: training cancelled.',
        sh_done      = '%s now has %s.',
        sh_fail      = 'The shoes bent. Try again.',
        sh_offer     = '%s wants to shoe your horse (%s) for %s.',
        sh_sent      = 'Offer sent. Wait for the owner to accept.',
        sh_refused   = 'The owner said no.',
        sh_paid      = 'You got %s for the shoeing.',
        sh_notyours  = 'This horse has no registered owner.',
        sh_nojob     = 'Only farriers can shoe other people\'s horses.',
        tm_on        = 'Shift started. Use the Horse map to see the zones.',
        map_on       = 'Wild horse zones on the map.',
        map_off      = 'Zones hidden from the map.',
        map_shift    = 'Clock in at the tamer corral to use the map.',
        map_bought   = 'You bought the Horse map. Use it from your bag to see the zones.',
        map_have     = 'You already have the Horse map.',
        tm_off       = 'Shift ended.',
        tm_lasso     = 'You got a lasso.',
        tm_go        = 'Get on it! Hold on (A / D) until it calms down.',
        tm_ok        = 'Tamed! Take it to the tamer corral.',
        tm_fail      = 'It threw you off!',
        tm_paid      = 'Delivery: %s (%s)',
        tm_kept      = '%s is yours now! It is at the stable.',
        tm_nojob     = 'This job is only for horse tamers.',
        tm_notamed   = 'Bring a tamed horse, riding it.',
        tm_shift     = 'Clock in with the tamer first.',
        foal_no_main = '%s is still a foal. Grown in %s.',
        preg_no_train= '%s is pregnant. No course for now.',
        old_warn     = '%s is getting old: %s day(s) of life left.',
        old_death    = '%s died of old age at %s days. Rest in peace.',
        revived_here = '%s is back up!',
        tm_lvl       = 'You are now a level %s tamer!',
        tm_keeplvl   = 'Only level %s tamers can keep a tamed horse. Deliver this one.',
        tm_zonelvl   = 'This area needs a level %s tamer.',
        br_nojob     = 'Only people with the horse tamer job can breed horses.',
        br_lvl       = 'You need to be a level %s tamer to breed.',
        br_pick      = 'Pick a stallion and a mare of yours.',
        br_bad       = '%s cannot breed now: %s.',
        br_full      = 'Your stable is full. Free a spot for the foal.',
        br_ok        = 'It worked! %s is pregnant. The foal is born in %s.',
        br_fail      = 'It did not take this time (%s chance). Let them rest %s min.',
        br_born      = '%s was born! Foal of %s and %s. It is at your stable.',
        br_wait      = '%s\'s foal is ready to be born, but your stable is full. Free a spot.',
        r_dead = 'is injured', r_foal = 'is still a foal', r_young = 'is too young', r_old = 'is past breeding age',
        r_bond = 'needs bond %s', r_foals = 'already had %s foals', r_rest = 'resting (%s)', r_preg = 'is already pregnant',
        no_saddle    = '%s has no saddle. Buy one at the stable (My horses → Customize).',
        no_bag       = '%s has no saddlebag. Buy one at the stable (Customize).',
        tack_saved   = '%s has a new look! Total: %s.',
        wcust_saved  = 'Wagon %s has a new look! Total: %s.',
        wcust_free   = 'Wagon %s updated.',
        tack_free    = '%s\'s look saved.',
        tack_bad     = 'This piece does not exist.',
        saved        = 'Saved.',
        deleted      = 'Deleted.',
        seeded       = 'Default catalog imported (%s items).',
        course_rec   = 'Recording the course: ALT drops a point · Backspace undo · ENTER save · RMB cancel',
        course_saved = 'Course saved with %s points.',
    },
}

function GES_L(v, lang)
    if type(v) ~= 'table' then return v end
    return v[lang] or v.pt or v.en or ''
end

function GES_T(key, lang, ...)
    local t = GES_Locale[lang] or GES_Locale.pt
    local s = t[key] or GES_Locale.pt[key] or key
    if select('#', ...) > 0 then
        local ok, r = pcall(string.format, s, ...)
        if ok then return r end
    end
    return s
end

-- atributos e o que soma neles
GES_STATS = { 'speed', 'accel', 'stamina', 'health', 'handling' }

function GES_Rarity(id)
    for _, r in ipairs(Config.Rarity) do if r.id == id then return r end end
    return Config.Rarity[1]
end

function GES_Shoe(id)
    for _, s in ipairs(Config.Shoes) do if s.id == id then return s end end
end

function GES_BondLevel(xp)
    local lv = 1
    for i, need in ipairs(Config.Bond.Levels) do if (xp or 0) >= need then lv = i end end
    return lv
end

-- atributos finais: base + treino + ferradura + laço (limite Config.MaxRank)
function GES_Effective(h)
    local base = h.stats or {}
    local out, bonus = {}, {}
    for _, k in ipairs(GES_STATS) do out[k] = tonumber(base[k]) or 5 bonus[k] = 0 end
    local function add(t) for k, v in pairs(t or {}) do if bonus[k] then bonus[k] = bonus[k] + v end end end
    local B = (Config.Buffs or {})[h.model or '']
    local lv = math.min(h.train or 0, Config.Train.MaxLevel)
    if B and B.train then
        -- pelagem com bônus próprio de treino: proporcional ao nível
        local t = {}
        for k, v in pairs(B.train) do t[k] = math.floor(v * lv / Config.Train.MaxLevel + 0.0001) end
        add(t)
    else
        for i = 1, lv do add(Config.Train.Bonus[i]) end
    end
    local sh = h.shoes and GES_Shoe(h.shoes)
    local shod = sh and (h.shoe_km or 0) > 0
    if shod then add(sh.bonus) if B then add(B.shoes) end end
    if B and shod and lv >= 1 then add(B.both) end
    add(Config.Bond.Bonus[GES_BondLevel(h.xp)])
    add(h.ageBonus)                                   -- fase da vida (jovem, idoso...)
    if h.pregnant then add({ speed = -1 }) end        -- égua prenha fica mais lenta
    for _, k in ipairs(GES_STATS) do out[k] = math.max(1, math.min(Config.MaxRank, out[k] + bonus[k])) end
    return out, bonus
end

-- fase da vida pela % vivida
function GES_Stage(pct)
    for _, st in ipairs(Config.Life.Stages) do if pct <= st.upTo then return st end end
    return Config.Life.Stages[#Config.Life.Stages]
end

-- nível do domador pelo xp
function GES_TamerLevel(xp)
    local lv = 1
    for i, need in ipairs(Config.Tame.Levels) do if (xp or 0) >= need then lv = i end end
    return lv
end

function GES_Tier(id)
    for _, t in ipairs(Config.Tame.Tiers) do if t.id == id then return t end end
    return Config.Tame.Tiers[1]
end

-- tempo legível: 2d 4h · 3h 10min · 12 min
function GES_Dur(sec, lang)
    sec = math.max(0, math.floor(sec or 0))
    local d, h, m = sec // 86400, (sec % 86400) // 3600, (sec % 3600) // 60
    if d > 0 then return ('%dd %dh'):format(d, h) end
    if h > 0 then return ('%dh %dmin'):format(h, m) end
    return ('%d min'):format(math.max(1, m))
end
