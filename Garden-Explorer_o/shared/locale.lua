-- Garden Explorer · textos PT/EN
EXP_Locale = {
    pt = {
        title = 'Garden Explorer',
        no_perm = 'Sem permissão.',
        found = 'Descoberta: %s',
        found_reward = 'Descoberta: %s · recompensa recebida',
        new_district = 'Nova região: %s',
        new_town = 'Primeira visita: %s',
        rank_up = 'Novo título de explorador: %s',
        saved = 'Salvo.',
        reset_me = 'Seu progresso do mapa foi apagado.',
        reset_other = 'Progresso de %s apagado.',
        peek_on = 'Mapa todo revelado só para você. Clique de novo para voltar.',
        peek_off = 'Névoa de volta.',
        reapplied = 'Névoa reaplicada.',
        warn_core = 'Aviso: o rsg-core está com RevealMap = true. Coloque false no config dele.',
        lang = 'Idioma: Português',
    },
    en = {
        title = 'Garden Explorer',
        no_perm = 'No permission.',
        found = 'Discovered: %s',
        found_reward = 'Discovered: %s · reward received',
        new_district = 'New region: %s',
        new_town = 'First visit: %s',
        rank_up = 'New explorer title: %s',
        saved = 'Saved.',
        reset_me = 'Your map progress was erased.',
        reset_other = 'Progress of %s erased.',
        peek_on = 'Whole map revealed for you only. Click again to go back.',
        peek_off = 'Fog is back.',
        reapplied = 'Fog reapplied.',
        warn_core = 'Warning: rsg-core has RevealMap = true. Set it to false in its config.',
        lang = 'Language: English',
    },
}
function EXP_T(k, lang, ...)
    local s = (EXP_Locale[lang] or EXP_Locale.pt)[k] or EXP_Locale.pt[k] or k
    if select('#', ...) > 0 then return s:format(...) end
    return s
end
