GardenC_Locale = {
    pt = {
        title = 'Fabricação', no_perm = 'Sem permissão.', far = 'Chegue mais perto.', busy = 'Aguarde um instante.',
        no_job = 'Esta bancada é de outro ofício.', missing = 'Falta: %s', inv_full = 'Sem espaço na bolsa.',
        locked = 'Você precisa do blueprint desta receita.', made = 'Pronto: %sx %s (%s)', queue_done = 'Fila terminada.',
        cancel = 'Fabricação cancelada. O que não foi feito voltou para a bolsa.', saved = 'Salvo.', deleted = 'Apagado.',
        bp_given = 'Blueprint entregue: %s', bp_sold_out = 'Edição esgotada: %s', folder_full = 'A pasta está cheia (%s).',
        folder_put = 'Blueprint guardado na pasta.', folder_take = 'Blueprint tirado da pasta.', copy_need = 'Para copiar: %s',
        copy_ok = 'Cópia feita: %s', copy_no = 'Esta receita não pode ser copiada.', copy_copy = 'Não dá para copiar uma cópia.',
        copy_job = 'Só um escrivão sabe copiar receitas.', folder_other = 'Esta pasta não é sua. A etiqueta diz: %s.',
        open = 'Abrir bancada', bench = 'Bancada', prev3d_spot = 'Prévia 3D: mire onde o item vai girar', prev3d_far = 'Longe demais da bancada (máx. 25 m).', model_bad = 'Modelo não encontrado:',
        bp_desc = '%s · %s', bp_orig = 'Original', bp_copy = 'Cópia', bp_ed = 'Edição %s/%s',
        folder_desc = 'Pertence a %s · %s blueprint(s)',
        bp_life = 'vence em %s dia(s)', bp_expired = 'Blueprint vencido: %s',
        open_shop = 'Abrir o cartório', shop_bought = 'Blueprint comprado: %s', shop_renewed = 'Blueprint renovado: %s', shop_copied = 'Cópia feita: %s',
        shop_good = 'Comprado: %sx %s', shop_cash = 'Dinheiro insuficiente.', shop_closed = 'Esse blueprint só sai %s.', shop_job = 'Esse blueprint não é do seu ofício.',
        shop_paper = 'Traga um Papel de Receita para a cópia.', shop_err = 'Não deu.',
        bp_perm = 'não vence', need_mastery = 'Precisa de maestria %s nesta bancada.', mastery = 'Maestria %s', mastery_next = '%s/%s para %s', mastery_max = 'mestre',
    },
    en = {
        title = 'Crafting', no_perm = 'No permission.', far = 'Get closer.', busy = 'Hold on a moment.',
        no_job = 'This bench belongs to another trade.', missing = 'Missing: %s', inv_full = 'No room in your bag.',
        locked = 'You need this recipe\'s blueprint.', made = 'Done: %sx %s (%s)', queue_done = 'Queue finished.',
        cancel = 'Crafting cancelled. What was not made went back to your bag.', saved = 'Saved.', deleted = 'Deleted.',
        bp_given = 'Blueprint handed over: %s', bp_sold_out = 'Edition sold out: %s', folder_full = 'The folder is full (%s).',
        folder_put = 'Blueprint stored in the folder.', folder_take = 'Blueprint taken from the folder.', copy_need = 'To copy: %s',
        copy_ok = 'Copy made: %s', copy_no = 'This recipe cannot be copied.', copy_copy = 'You cannot copy a copy.',
        copy_job = 'Only a scribe knows how to copy recipes.', folder_other = 'This folder is not yours. The tag says: %s.',
        open = 'Open bench', bench = 'Bench', prev3d_spot = '3D preview: aim where the item will spin', prev3d_far = 'Too far from the bench (max 25 m).', model_bad = 'Model not found:',
        bp_desc = '%s · %s', bp_orig = 'Original', bp_copy = 'Copy', bp_ed = 'Edition %s/%s',
        folder_desc = 'Belongs to %s · %s blueprint(s)',
        bp_life = 'expires in %s day(s)', bp_expired = 'Blueprint expired: %s',
        open_shop = 'Open the registry', shop_bought = 'Blueprint bought: %s', shop_renewed = 'Blueprint renewed: %s', shop_copied = 'Copy made: %s',
        shop_good = 'Bought: %sx %s', shop_cash = 'Not enough money.', shop_closed = 'This blueprint is only sold %s.', shop_job = 'This blueprint is not for your trade.',
        shop_paper = 'Bring a Recipe Paper for the copy.', shop_err = 'Could not do it.',
        bp_perm = 'never expires', need_mastery = 'Needs mastery %s at this bench.', mastery = 'Mastery %s', mastery_next = '%s/%s to %s', mastery_max = 'master',
    },
}
function GardenC_T(key, lang, ...)
    local t = GardenC_Locale[lang] or GardenC_Locale.pt
    local s = t[key] or GardenC_Locale.pt[key] or key
    if select('#', ...) > 0 then return s:format(...) end
    return s
end
function GardenC_L(v, lang) if type(v) == 'table' then return v[lang] or v.pt or v.en or '' end return v or '' end
