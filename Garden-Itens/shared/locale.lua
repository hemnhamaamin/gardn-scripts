-- Textos / Texts (PT e EN)
Locale = {
    pt = {
        no_horse   = 'Nenhum cavalo seu por perto.',
        busy       = 'Espere terminar o que está fazendo.',
        watch_hint = 'BACKSPACE fecha o relógio',
        bait_done  = 'Isca colocada. Fique longe e em silêncio.',
        scent      = 'Seu cheiro está disfarçado por alguns minutos.',
        visual     = 'Efeito visual (sem mudança de status).',
        horse_ok   = 'Seu cavalo se sente melhor.',
        loaded     = '%d item(ns) criado(s) aqui, %d já vinham do rsg-core',
    },
    en = {
        no_horse   = 'None of your horses is close by.',
        busy       = 'Wait until you finish what you are doing.',
        watch_hint = 'BACKSPACE closes the watch',
        bait_done  = 'Bait placed. Keep your distance and stay quiet.',
        scent      = 'Your scent is masked for a few minutes.',
        visual     = 'Visual effect (no status change).',
        horse_ok   = 'Your horse feels better.',
        loaded     = '%d item(s) created here, %d already came from rsg-core',
    },
}

function GI_T(key, ...)
    local lang = Locale[Config.Language] and Config.Language or 'en'
    local s = Locale[lang][key] or Locale.en[key] or key
    if select('#', ...) > 0 then return s:format(...) end
    return s
end

function GI_Label(it)
    if type(it.label) == 'table' then return it.label[Config.Language] or it.label.en or it.name end
    return it.label or it.name
end

GI_ByName = {}
for _, it in ipairs(Config.Items) do GI_ByName[it.name] = it end
