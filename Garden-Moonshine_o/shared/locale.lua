-- ============================================================================
--  Garden Moonshine · textos (servidor e cliente). A interface tem os dela no app.js
-- ============================================================================
GMS_TEXT = {
    pt = {
        p_enter = 'Entrar na cabana', p_exit = 'Sair do porão', p_buy = 'Comprar cabana', p_locked = 'Cabana trancada',
        p_visit = 'Entrar no bar', p_still = 'Alambique', p_mash = 'Barril de mosto', p_ledger = 'Livro do destilador',
        p_supply = 'Caixa de suprimentos', p_bar = 'Balcão do bar', p_buyer = 'Entregar a carga',
        no_access = 'Você não tem acesso a esta cabana.', not_member = 'Só o dono e os sócios podem fazer isso.',
        no_money = 'Dinheiro insuficiente.', no_space = 'Sem espaço ou peso no inventário.', missing = 'Faltam: %s',
        bought_shack = 'A cabana agora é sua!', max_shacks = 'Você já tem o máximo de cabanas.', owned = 'Esta cabana já tem dono.',
        mash_done = 'Você preparou %d mosto(s).', batch_started = 'Lote de %s começou. Fica pronto em %d min.',
        batch_busy = 'O alambique já está trabalhando.', batch_ready = 'Lote pronto! %d garrafas foram para o estoque.',
        batch_wait = 'Ainda falta %s para o lote ficar pronto.', stock_full = 'O estoque está cheio (%d).',
        level_low = 'Precisa do nível %d de destilador.', learned = 'Nível %d de destilador!',
        upgrade_done = 'Melhoria comprada: %s.', theme_done = 'Decoração trocada.', already = 'Você já tem isso.',
        needs = 'Precisa antes: %s.', partner_add = '%s agora é sócio.', partner_rm = 'Sócio removido.',
        partner_max = 'Limite de sócios atingido.', not_found = 'Pessoa não encontrada.',
        took = 'Você pegou %dx %s.', stored = 'Você guardou %dx %s.', bought = 'Você comprou %dx %s.',
        bar_closed = 'O bar está fechado.', bar_empty = 'O bar não tem isso no estoque.', bar_sold = 'Você comprou %s.',
        bar_collect = 'Você recolheu %s %s do bar.', bar_open = 'Bar aberto ao público.', bar_shut = 'Bar fechado.',
        need_bar = 'Compre a melhoria do bar primeiro.',
        del_need = 'Precisa de %d garrafas no estoque.', del_cool = 'Espere %d min para a próxima entrega.',
        del_nobuyer = 'Nenhum comprador cadastrado perto o bastante.', del_nowagon = 'Esta cabana não tem ponto da carroça.',
        del_start = 'Leve a carroça até o comprador marcado no mapa.', del_done = 'Entrega feita! %d garrafas por %s %s.',
        del_fail = 'A entrega falhou.', del_spill = 'Garrafas quebraram! (%d restantes)', del_time = 'O tempo da entrega acabou.',
        del_ambush = 'Emboscada! Proteja a carga.', del_far = 'Você precisa estar perto do comprador.',
        drunk = 'Você está bêbado.', passout = 'Você apagou...',
        admin_saved = 'Salvo.', admin_deleted = 'Apagado.', admin_imported = '%d cabanas importadas.',
        no_perm = 'Sem permissão.', bad = 'Não deu certo.',
    },
    en = {
        p_enter = 'Enter the shack', p_exit = 'Leave the cellar', p_buy = 'Buy shack', p_locked = 'Shack locked',
        p_visit = 'Enter the bar', p_still = 'Still', p_mash = 'Mash barrel', p_ledger = "Distiller's ledger",
        p_supply = 'Supply crate', p_bar = 'Bar counter', p_buyer = 'Deliver the cargo',
        no_access = 'You have no access to this shack.', not_member = 'Only the owner and partners can do that.',
        no_money = 'Not enough money.', no_space = 'Not enough inventory space or weight.', missing = 'Missing: %s',
        bought_shack = 'The shack is yours now!', max_shacks = 'You already own the maximum number of shacks.', owned = 'This shack already has an owner.',
        mash_done = 'You prepared %d mash.', batch_started = '%s batch started. Ready in %d min.',
        batch_busy = 'The still is already working.', batch_ready = 'Batch ready! %d bottles went to the stock.',
        batch_wait = '%s left until the batch is ready.', stock_full = 'The stock is full (%d).',
        level_low = 'Requires distiller level %d.', learned = 'Distiller level %d!',
        upgrade_done = 'Upgrade bought: %s.', theme_done = 'Decoration changed.', already = 'You already have that.',
        needs = 'Requires first: %s.', partner_add = '%s is now a partner.', partner_rm = 'Partner removed.',
        partner_max = 'Partner limit reached.', not_found = 'Player not found.',
        took = 'You took %dx %s.', stored = 'You stored %dx %s.', bought = 'You bought %dx %s.',
        bar_closed = 'The bar is closed.', bar_empty = 'The bar does not have that in stock.', bar_sold = 'You bought %s.',
        bar_collect = 'You collected %s %s from the bar.', bar_open = 'Bar open to the public.', bar_shut = 'Bar closed.',
        need_bar = 'Buy the bar upgrade first.',
        del_need = 'You need %d bottles in stock.', del_cool = 'Wait %d min for the next delivery.',
        del_nobuyer = 'No buyer registered close enough.', del_nowagon = 'This shack has no wagon point.',
        del_start = 'Drive the wagon to the buyer marked on the map.', del_done = 'Delivered! %d bottles for %s %s.',
        del_fail = 'The delivery failed.', del_spill = 'Bottles broke! (%d left)', del_time = 'Delivery time is over.',
        del_ambush = 'Ambush! Protect the cargo.', del_far = 'You need to be near the buyer.',
        drunk = 'You are drunk.', passout = 'You passed out...',
        admin_saved = 'Saved.', admin_deleted = 'Deleted.', admin_imported = '%d shacks imported.',
        no_perm = 'No permission.', bad = 'That did not work.',
    },
}

function GMS_T(key, lang, ...)
    local t = (GMS_TEXT[lang or Config.Language] or GMS_TEXT.pt)[key] or GMS_TEXT.pt[key] or key
    if select('#', ...) > 0 then return t:format(...) end
    return t
end
