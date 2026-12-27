-- Garden Moedas · textos / texts
function LL(t, lang)
    if type(t) ~= 'table' then return t or '' end
    return t[lang or Config.Language] or t.pt or t.en or ''
end

Locale = {
    pt = {
        title = 'Álbum de Moedas',
        need_album = 'Você precisa do Álbum de Moedas na bolsa para colocar.',
        no_stamp = 'Você não tem essa moeda.',
        already = 'Essa moeda já está no seu álbum. Guarde para trocar.',
        pasted = 'Moeda colocada: %s',
        complete = 'Álbum completo! As 24 moedas estão no lugar.',
        page_done = 'Página "%s" completa!',
        wait = 'Calma, abra um lote de cada vez.',
        no_space = 'Sem espaço na bolsa para as moedas.',
        failed = 'Não deu certo. Tente de novo.',
        lang_set = 'Idioma do Álbum de Moedas: português.',
        no_perm = 'Sem permissão.',
        given = 'Entregue: %sx %s para %s.',
        reset_ok = 'Álbum de %s zerado.',
        bad_target = 'Jogador não encontrado.',
        bad_stamp = 'Moeda não existe. Use o id da config (ex.: lobo_sol).',
        case_title = 'Saquinho de Moedas',
        case_put = 'Guardado no saquinho: %sx %s',
        case_take = 'Tirada do saquinho: %s',
        case_full = 'O saquinho está cheio (%s moedas).',
        case_none = 'Você precisa do Saquinho de Moedas na bolsa.',
        case_empty = 'Não há moedas soltas na bolsa para guardar.',
        sec_nobody = 'Não tem ninguém perto o bastante.',
        sec_sent = 'Você passou a moeda em segredo.',
        sec_full = 'A pessoa não tem espaço na bolsa.',
    },
    en = {
        title = 'Coin Album',
        need_album = 'You need the Coin Album in your bag to place it.',
        no_stamp = 'You do not have that coin.',
        already = 'That coin is already in your album. Keep it to trade.',
        pasted = 'Coin placed: %s',
        complete = 'Album complete! All 24 coins are in.',
        page_done = 'Page "%s" complete!',
        wait = 'Easy, one lot at a time.',
        no_space = 'No room in your bag for the coins.',
        failed = 'That did not work. Try again.',
        lang_set = 'Coin Album language: English.',
        no_perm = 'No permission.',
        given = 'Given: %sx %s to %s.',
        reset_ok = '%s album reset.',
        bad_target = 'Player not found.',
        bad_stamp = 'Coin does not exist. Use the config id (e.g. lobo_sol).',
        case_title = 'Coin Pouch',
        case_put = 'Put in the pouch: %sx %s',
        case_take = 'Taken from the pouch: %s',
        case_full = 'The pouch is full (%s coins).',
        case_none = 'You need the Coin Pouch in your bag.',
        case_empty = 'No loose coins in your bag to store.',
        sec_nobody = 'Nobody is close enough.',
        sec_sent = 'You slipped the coin in secret.',
        sec_full = 'That person has no room in their bag.',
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
SecretCoin = {}
for _, id in ipairs((Config.Secret or {}).Coins or {}) do SecretCoin[id] = true end
