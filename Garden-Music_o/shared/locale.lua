-- Garden Music · textos PT/EN
GM_Locale = {
    pt = {
        title = 'Garden Music', phono = 'Fonógrafo', no_perm = 'Sem permissão.', lang = 'Idioma: Português',
        a_open = 'Escolher disco', a_crank = 'Dar corda', a_stop = 'Parar', a_pick = 'Guardar',
        crank_mg = 'Dando corda', cranked = 'Corda: %d min de música.', no_wind = 'Sem corda. Dê corda no fonógrafo.',
        placed = 'Fonógrafo colocado.', picked = 'Fonógrafo guardado.', max_placed = 'Você já tem %d fonógrafos colocados.',
        not_yours = 'Esse fonógrafo não é seu.', bad_url = 'Link inválido (use https e .mp3 ou .ogg).', playing = 'Tocando: %s',
        place_title = 'Colocar fonógrafo', saved = 'Salvo.', no_space = 'Sem espaço na bolsa.',
    },
    en = {
        title = 'Garden Music', phono = 'Phonograph', no_perm = 'No permission.', lang = 'Language: English',
        a_open = 'Choose a record', a_crank = 'Wind it up', a_stop = 'Stop', a_pick = 'Pick up',
        crank_mg = 'Winding up', cranked = 'Wound: %d min of music.', no_wind = 'No spring left. Wind up the phonograph.',
        placed = 'Phonograph placed.', picked = 'Phonograph picked up.', max_placed = 'You already have %d phonographs placed.',
        not_yours = 'This phonograph is not yours.', bad_url = 'Invalid link (use https and .mp3 or .ogg).', playing = 'Playing: %s',
        place_title = 'Place phonograph', saved = 'Saved.', no_space = 'No room in your bag.',
    },
}
function GM_T(k, lang, ...)
    local s = (GM_Locale[lang] or GM_Locale.pt)[k] or GM_Locale.pt[k] or k
    if select('#', ...) > 0 then return s:format(...) end
    return s
end
