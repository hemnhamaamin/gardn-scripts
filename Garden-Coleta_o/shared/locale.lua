COL_Locale = {
    pt = {
        title = 'Coleta', no_perm = 'Sem permissão.', far = 'Chegue mais perto.', busy = 'Aguarde um instante.',
        skinned = 'Você aproveitou: %s', nothing = 'Não deu para aproveitar nada desse bicho.', full = 'Sua bolsa está cheia: parte ficou para trás.',
        too_many = 'Você já esfolou demais nesta hora. Descanse um pouco.',
        chop = 'Cortar madeira', tree = 'Árvore', chopping = 'Cortando madeira...', aim_new = 'Modelo novo', aim_has = 'Já catalogado', aim_none = 'Mire numa árvore', aim_add = 'catalogar', aim_exit = 'sair', model_saved = 'Modelo catalogado: %s', too_many_wood = 'Você já cortou demais nesta hora. Descanse um pouco.', no_tool = 'Precisa de uma machadinha ou facão na bolsa.', empty = 'Essa árvore já foi cortada. Volta em %s min.',
        chopped = 'Você juntou: %s', saved = 'Salvo.', deleted = 'Apagado.',
        fly_mark = 'marcar', fly_undo = 'desfazer a última / sair', fly_move = 'voar', fly_fast = 'rápido / devagar', fly_speed = 'velocidade', fly_noground = 'mire no chão ou na árvore', batch_n = '%d marcadas', batch_save = 'salvar todas', batch_undo = 'Última marca desfeita.', batch_saved = '%d árvores salvas.',
    },
    en = {
        title = 'Gathering', no_perm = 'No permission.', far = 'Get closer.', busy = 'Wait a moment.',
        skinned = 'You gathered: %s', nothing = 'Nothing useful came from this animal.', full = 'Your bag is full: part was left behind.',
        too_many = 'You skinned too much this hour. Rest a little.',
        chop = 'Chop wood', tree = 'Tree', chopping = 'Chopping wood...', aim_new = 'New model', aim_has = 'Already catalogued', aim_none = 'Aim at a tree', aim_add = 'catalogue', aim_exit = 'exit', model_saved = 'Model catalogued: %s', too_many_wood = 'You chopped too much this hour. Rest a little.', no_tool = 'You need a hatchet or machete in your bag.', empty = 'This tree was already chopped. Back in %s min.',
        chopped = 'You gathered: %s', saved = 'Saved.', deleted = 'Deleted.',
        fly_mark = 'mark', fly_undo = 'undo last / exit', fly_move = 'fly', fly_fast = 'fast / slow', fly_speed = 'speed', fly_noground = 'aim at the ground or the tree', batch_n = '%d marked', batch_save = 'save all', batch_undo = 'Last mark undone.', batch_saved = '%d trees saved.',
    },
}
function COL_T(key, lang, ...)
    local t = COL_Locale[lang] or COL_Locale.pt
    local s = t[key] or COL_Locale.pt[key] or key
    if select('#', ...) > 0 then return s:format(...) end
    return s
end
function COL_L(o, lang) if type(o) ~= 'table' then return o or '' end return o[lang] or o.pt or o.en or '' end
