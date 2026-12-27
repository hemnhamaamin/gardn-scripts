-- Garden-Bueiros · textos PT/EN
BueLocale = {
    pt = {
        need = 'Precisa de um pé de cabra.', prying = 'Forçando a tampa', hint = 'Digite os números na ordem',
        fail = 'A tampa não cedeu. Tente de novo.', noexit = 'Este bueiro não leva a lugar nenhum ainda.', wanted = 'Com a polícia atrás de você, não dá.',
        wait = 'Espere um pouco antes de tentar de novo.', far = 'Chegue mais perto.', down = 'Você desceu para o Submundo.', up = 'Você saiu por um bueiro da cidade.',
        marked = 'Marcado: %s.', unmarked = 'Removido.', lang = 'Idioma: %s', noperm = 'Sem permissão.',
        hanging = 'Segure ALT para soltar da escada.',
        saved = 'Clima do Submundo salvo.', centered = 'Centro da caixa marcado aqui.',
        nodream = 'O sonho ainda não tem lugar para acontecer.', dreambusy = 'Agora não dá.',
    },
    en = {
        need = 'You need a crowbar.', prying = 'Prying the lid', hint = 'Type the numbers in order',
        fail = 'The lid did not budge. Try again.', noexit = 'This manhole does not lead anywhere yet.', wanted = 'Not with the police after you.',
        wait = 'Wait a little before trying again.', far = 'Get closer.', down = 'You went down to the Underworld.', up = 'You came out of a city manhole.',
        marked = 'Marked: %s.', unmarked = 'Removed.', lang = 'Language: %s', noperm = 'No permission.',
        hanging = 'Hold ALT to let go of the ladder.',
        saved = 'Underworld weather saved.', centered = 'Box center marked here.',
        nodream = 'The dream has nowhere to happen yet.', dreambusy = 'Not now.',
    },
}
function BueT(lang, k, ...)
    local s = (BueLocale[lang] or BueLocale.pt)[k] or k
    return select('#', ...) > 0 and s:format(...) or s
end
function BueL(o, lang) if type(o) ~= 'table' then return tostring(o or '') end return o[lang] or o.pt or o.en or '' end
