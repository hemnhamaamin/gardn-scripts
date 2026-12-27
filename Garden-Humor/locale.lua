-- Garden-Humor · textos PT/EN
HumorLocale = {
    pt = { status = 'Humor: %d%%', high = 'Você está se sentindo bem.', low = 'Você está pra baixo.', verylow = 'Você está muito desanimado.',
        normal = 'Seu humor melhorou.', lang = 'Idioma: %s', noperm = 'Sem permissão.', set_ok = 'Humor ajustado para %d%%.' },
    en = { status = 'Mood: %d%%', high = 'You are feeling good.', low = 'You are feeling down.', verylow = 'You are very discouraged.',
        normal = 'Your mood got better.', lang = 'Language: %s', noperm = 'No permission.', set_ok = 'Mood set to %d%%.' },
}
function HumorT(lang, k, ...)
    local s = (HumorLocale[lang] or HumorLocale.pt)[k] or HumorLocale.pt[k] or k
    return select('#', ...) > 0 and s:format(...) or s
end
