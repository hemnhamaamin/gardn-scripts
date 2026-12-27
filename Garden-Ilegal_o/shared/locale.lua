-- ============================================================================
--  Garden Ilegal · textos (avisos). A interface tem os textos dela no app.js.
-- ============================================================================
GIL_Locale = {
    pt = {
        no_perm = 'Sem permissão.', no_money = 'Dinheiro insuficiente.', inv_full = 'Sem espaço na bolsa.',
        need_item = 'Você precisa de: %s.', wait = 'Calma... espere um pouco.',
        shaky = 'Suas mãos estão tremendo demais para isso. Acalme-se primeiro.',
        mono_on = 'Monóculo no olho. Ative os Olhos de Águia para seguir pistas. Cuidado: cansa a cabeça.', mono_off = 'Monóculo guardado.', mono_tired = 'Sua cabeça não aguenta mais: você tirou o monóculo.', mono_lost = 'Você não está mais com o monóculo.',
        light_on = 'Mãos leves: LIGADAS. Chegue perto de alguém e segure ALT.', light_off = 'Mãos leves: desligadas.',
        gloves_worn = 'Suas luvas gastaram.', robbed_already = 'Essa pessoa já foi aliviada há pouco.',
        pick_ok = 'Você surrupiou: %s', pick_nothing = 'Bolsos vazios... só fiapos.', pick_fail = 'A pessoa percebeu!',
        cash_got = '+ %s em dinheiro', lockbox_cd = 'Este cofre já foi esvaziado. Volte mais tarde.',
        lock_ok = 'Cofre aberto!', lock_fail = 'A fechadura travou.', pick_broke = 'Sua gazua quebrou!',
        ladder_far = 'Mire numa parede mais perto.', ladder_placed = 'Escada posicionada.', ladder_took = 'Você recolheu a escada.',
        ladder_gone = 'A escada não existe mais.', ladder_max = 'Você já tem %s escadas montadas. Recolha uma antes.',
        alert_law = 'Testemunha: %s perto de %s.', alert_kind_pick = 'furto', alert_kind_lock = 'arrombamento', alert_kind_smuggle = 'carga suspeita',
        scene_new = 'Você deixou rastros por aqui...', clue_got = 'Pista recolhida: %s', clue_wiped = 'Pista apagada.',
        contract_took = 'Contrato aceito: %s', contract_done = 'Contrato concluído! + %s e %d de reputação.', contract_fail = 'Contrato perdido: %s',
        contract_one = 'Você já tem um contrato. Termine ou desista dele.', contract_expired = 'O prazo do contrato acabou.',
        target_here = 'O alvo está nesta área. Procure: %s', spy_suspect = 'O alvo desconfiou e foi embora!', spy_done = 'Relatório completo.',
        spy_need = 'Use a luneta e observe o alvo de longe.', package_got = 'Pacote lacrado na bolsa. Entregue no ponto marcado.',
        delivered = 'Entregue.', sold = 'Vendido: %dx %s por %s', bought = 'Comprou: %dx %s por %s', no_stock = 'Sem estoque.',
        level_low = 'Precisa de reputação nível %d.', group_created = 'Grupo criado: %s', group_need = 'Você não está em um grupo.',
        group_full = 'O grupo está cheio.', group_invited = '%s convidou você para o grupo %s. Abra /grupo para aceitar.',
        group_joined = 'Você entrou no grupo %s.', group_left = 'Você saiu do grupo.', group_kicked = 'Você foi removido do grupo.',
        group_signal = '%s mandou um sinal no mapa.', group_name_taken = 'Já existe um grupo com esse nome.', group_has = 'Você já está em um grupo.',
        map_marked = 'O mapa marcou um esconderijo. Corra antes que alguém ache.', under_on = 'O Mapa do Submundo está aberto no seu mapa por %d min.', under_safe = 'O Mapa do Submundo aponta um cofre escondido! As marcas somem em %d min.', under_empty = 'O mapa está em branco: nada para marcar agora.', under_off = 'A tinta do Mapa do Submundo sumiu.', mask_on = 'Rosto coberto.', mask_off = 'Rosto descoberto.',
        fence_closed = 'O receptador não está aqui hoje.', not_here = 'Chegue mais perto.',
        case_scratching = 'Raspando a etiqueta...', case_scratch_ok = 'Etiqueta raspada. Agora ninguém sabe de quem é a maleta.', case_forging = 'Escrevendo na etiqueta...',
        case_forge_ok = 'Etiqueta nova: "%s".', case_forge_title = 'Etiqueta falsa', case_forge_label = 'Nome que vai na etiqueta',
        case_none = 'Você precisa de uma maleta de roupas lacrada (com etiqueta) na bolsa.', case_none_scratched = 'Você precisa de uma maleta com a etiqueta raspada na bolsa.',
        case_on_ground = 'Guarde a maleta antes (ela está no chão).', case_forge_name = 'Escreva um nome.', case_no_camarim = 'O camarim está fechado agora.',
    },
    en = {
        no_perm = 'No permission.', no_money = 'Not enough money.', inv_full = 'No room in your bag.',
        need_item = 'You need: %s.', wait = 'Easy... wait a moment.',
        shaky = 'Your hands are shaking too much for that. Calm down first.',
        mono_on = 'Monocle on. Activate Eagle Eye to follow clues. Careful: it strains the mind.', mono_off = 'Monocle put away.', mono_tired = 'Your head cannot take any more: you took the monocle off.', mono_lost = 'You no longer have the monocle.',
        light_on = 'Light fingers: ON. Get close to someone and hold ALT.', light_off = 'Light fingers: off.',
        gloves_worn = 'Your gloves wore out.', robbed_already = 'This person was relieved not long ago.',
        pick_ok = 'You lifted: %s', pick_nothing = 'Empty pockets... just lint.', pick_fail = 'They noticed you!',
        cash_got = '+ %s in cash', lockbox_cd = 'This strongbox was already emptied. Come back later.',
        lock_ok = 'Strongbox open!', lock_fail = 'The lock jammed.', pick_broke = 'Your lockpick broke!',
        ladder_far = 'Aim at a closer wall.', ladder_placed = 'Ladder placed.', ladder_took = 'You took the ladder.',
        ladder_gone = 'The ladder is gone.', ladder_max = 'You already have %s ladders set up. Take one down first.',
        alert_law = 'Witness: %s near %s.', alert_kind_pick = 'pickpocketing', alert_kind_lock = 'break-in', alert_kind_smuggle = 'suspicious cargo',
        scene_new = 'You left traces here...', clue_got = 'Clue collected: %s', clue_wiped = 'Clue wiped.',
        contract_took = 'Contract accepted: %s', contract_done = 'Contract done! + %s and %d reputation.', contract_fail = 'Contract lost: %s',
        contract_one = 'You already have a contract. Finish it or give it up.', contract_expired = 'The contract time ran out.',
        target_here = 'The target is in this area. Look for: %s', spy_suspect = 'The target got suspicious and left!', spy_done = 'Report complete.',
        spy_need = 'Use the spyglass and watch the target from afar.', package_got = 'Sealed package in your bag. Deliver it at the marked spot.',
        delivered = 'Delivered.', sold = 'Sold: %dx %s for %s', bought = 'Bought: %dx %s for %s', no_stock = 'Out of stock.',
        level_low = 'Needs reputation level %d.', group_created = 'Group created: %s', group_need = 'You are not in a group.',
        group_full = 'The group is full.', group_invited = '%s invited you to the group %s. Open /grupo to accept.',
        group_joined = 'You joined the group %s.', group_left = 'You left the group.', group_kicked = 'You were removed from the group.',
        group_signal = '%s sent a signal on the map.', group_name_taken = 'A group with that name already exists.', group_has = 'You are already in a group.',
        map_marked = 'The map marked a hideout. Hurry before someone else finds it.', under_on = 'The Underworld Map is on your map for %d min.', under_safe = 'The Underworld Map points to a hidden strongbox! The marks fade in %d min.', under_empty = 'The map is blank: nothing to mark right now.', under_off = 'The Underworld Map ink faded.', mask_on = 'Face covered.', mask_off = 'Face uncovered.',
        fence_closed = 'The fence is not here today.', not_here = 'Get closer.',
        case_scratching = 'Scraping the tag...', case_scratch_ok = 'Tag scraped off. Nobody can tell whose case this is now.', case_forging = 'Writing on the tag...',
        case_forge_ok = 'New tag: "%s".', case_forge_title = 'Fake tag', case_forge_label = 'Name to write on the tag',
        case_none = 'You need a sealed clothes case (with a tag) in your bag.', case_none_scratched = 'You need a case with a scraped tag in your bag.',
        case_on_ground = 'Pack the case first (it is on the ground).', case_forge_name = 'Write a name.', case_no_camarim = 'The dressing room is closed right now.',
    },
}
function GIL_T(key, lang, ...)
    local s = (GIL_Locale[lang] or GIL_Locale.pt)[key] or GIL_Locale.pt[key] or key
    if select('#', ...) > 0 then return s:format(...) end
    return s
end
function GIL_L(o, lang)
    if type(o) ~= 'table' then return o or '' end
    return o[lang] or o.pt or o.en or ''
end
