GV_Locale = {
    pt = {
        no_perm      = 'Você não tem permissão para editar a vitrine.',
        saved        = 'Mapa salvo.',
        deleted      = 'Mapa apagado.',
        tp_added     = 'Teleporte cadastrado.',
        tp_deleted   = 'Teleporte removido.',
        tp_saved     = 'Teleporte atualizado.',
        tp_limit     = 'Limite de teleportes deste mapa atingido.',
        invalid      = 'Dados inválidos.',
        not_found    = 'Esse mapa ou teleporte não existe mais.',
        cooldown     = 'Aguarde %ss para teleportar de novo.',
        dead         = 'Você não pode teleportar agora.',
        cuffed       = 'Você não pode teleportar algemado.',
        going        = 'Indo para %s...',
        arrived      = 'Bem-vindo a %s!',
        returned     = 'Você voltou para onde estava.',
        no_coords    = 'Não consegui ler sua posição.',
        need_item    = 'Você precisa do Book of Garden na bolsa.',
        no_blip_pos  = 'Defina a posição do blip (sua posição ou o 1º teleporte).',
        cmd_help     = 'Abrir a vitrine de mapas da Garden (admin / tester)',
        key_help     = 'Garden Vitrine · abrir mapas',
    },
    en = {
        no_perm      = 'You are not allowed to edit the showcase.',
        saved        = 'Map saved.',
        deleted      = 'Map deleted.',
        tp_added     = 'Teleport added.',
        tp_deleted   = 'Teleport removed.',
        tp_saved     = 'Teleport updated.',
        tp_limit     = 'This map reached its teleport limit.',
        invalid      = 'Invalid data.',
        not_found    = 'This map or teleport no longer exists.',
        cooldown     = 'Wait %ss to teleport again.',
        dead         = 'You cannot teleport right now.',
        cuffed       = 'You cannot teleport while cuffed.',
        going        = 'Travelling to %s...',
        arrived      = 'Welcome to %s!',
        returned     = 'You went back to where you were.',
        no_coords    = 'Could not read your position.',
        need_item    = 'You need the Book of Garden in your bag.',
        no_blip_pos  = 'Set the blip position (your position or the 1st teleport).',
        cmd_help     = 'Open the Garden map showcase (admin / tester)',
        key_help     = 'Garden Vitrine · open maps',
    },
}

function GV_T(key, ...)
    local lang = GV_Locale[Config.Language] and Config.Language or 'pt'
    local s = GV_Locale[lang][key] or GV_Locale.pt[key] or key
    if select('#', ...) > 0 then return s:format(...) end
    return s
end
