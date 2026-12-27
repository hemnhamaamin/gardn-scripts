-- Garden Selos · textos / texts
function LL(t, lang)
    if type(t) ~= 'table' then return t or '' end
    return t[lang or Config.Language] or t.pt or t.en or ''
end

Locale = {
    pt = {
        title = 'Álbum de Selos',
        need_album = 'Você precisa do Álbum de Selos na bolsa para colar.',
        no_stamp = 'Você não tem esse selo na bolsa.',
        already = 'Esse selo já está colado no seu álbum. Guarde para trocar.',
        pasted = 'Selo colado: %s',
        complete = 'Álbum completo! Os 32 selos estão colados.',
        page_done = 'Página "%s" completa!',
        wait = 'Calma, abra um pacote de cada vez.',
        no_space = 'Sem espaço na bolsa para os selos.',
        failed = 'Não deu certo. Tente de novo.',
        lang_set = 'Idioma do Álbum de Selos: português.',
        no_perm = 'Sem permissão.',
        given = 'Entregue: %sx %s para %s.',
        reset_ok = 'Álbum de %s zerado.',
        bad_target = 'Jogador não encontrado.',
        bad_stamp = 'Selo não existe. Use o id da config (ex.: borboleta).',
        case_title = 'Estojo de Selos',
        case_put = 'Guardado no estojo: %sx %s',
        case_take = 'Tirado do estojo: %s',
        case_full = 'O estojo está cheio (%s selos).',
        case_none = 'Você precisa do Estojo de Selos na bolsa.',
        case_empty = 'Não há selos soltos na bolsa para guardar.',
    },
    en = {
        title = 'Stamp Album',
        need_album = 'You need the Stamp Album in your bag to paste.',
        no_stamp = 'You do not have that stamp in your bag.',
        already = 'That stamp is already in your album. Keep it to trade.',
        pasted = 'Stamp pasted: %s',
        complete = 'Album complete! All 32 stamps are in.',
        page_done = 'Page "%s" complete!',
        wait = 'Easy, one pack at a time.',
        no_space = 'No room in your bag for the stamps.',
        failed = 'That did not work. Try again.',
        lang_set = 'Stamp Album language: English.',
        no_perm = 'No permission.',
        given = 'Given: %sx %s to %s.',
        reset_ok = '%s album reset.',
        bad_target = 'Player not found.',
        bad_stamp = 'Stamp does not exist. Use the config id (e.g. borboleta).',
        case_title = 'Stamp Case',
        case_put = 'Put in the case: %sx %s',
        case_take = 'Taken from the case: %s',
        case_full = 'The case is full (%s stamps).',
        case_none = 'You need the Stamp Case in your bag.',
        case_empty = 'No loose stamps in your bag to store.',
    },
}
function T(key, lang, ...)
    local l = Locale[lang or Config.Language] or Locale.pt
    local s = l[key] or Locale.pt[key] or key
    if select('#', ...) > 0 then return s:format(...) end
    return s
end

-- índice rápido / quick index
StampById = {}
for i, s in ipairs(Config.Stamps) do s.order = i; StampById[s.id] = s end
