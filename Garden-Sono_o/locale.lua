-- Garden-Sono · textos PT/EN
SonoLocale = {
    pt = {
        bed = 'Cama', nap = 'Cochilar', night = 'Dormir', ground = 'Lugar de dormir',
        later_nap = 'Um tempinho depois...', later_night = 'Algumas horas depois...',
        slept_nap = 'Você cochilou. Sono: %d%%', slept_night = 'Você dormiu bem. Sono: %d%%', own = ' (cama de casa)',
        wait = 'Você acabou de dormir. Espere %d min.', cancel = 'Você levantou.',
        warn = 'Você está com sono. Procure uma cama.', heavy = 'Seus olhos estão pesando...', zero = 'Você está exausto.',
        buff_on = '%s: o sono vai segurar por %d min.', buff_off = 'O efeito passou. O sono voltou a pesar.',
        status = 'Sono: %d%%%s', status_buff = ' · segurando o sono', lang = 'Idioma: %s', noperm = 'Sem permissão.',
        set_ok = 'Sono ajustado para %d%%.',
        a_title = 'Sono · camas', a_look = 'Marcar a cama que estou olhando', a_look_d = 'Mira no móvel e escolha. Vira cama no jogo todo.',
        a_here = 'Marcar ponto de dormir aqui', a_here_d = 'Para cama de mapa que não é objeto. Usa sua posição.',
        a_models = 'Camas marcadas (modelos)', a_points = 'Pontos de dormir', a_none = 'Nada marcado.', a_del = 'Remover',
        a_nohit = 'Não achei nenhum móvel na mira.', a_added = 'Cama adicionada: %s', a_known = 'Esse modelo já é cama.', a_removed = 'Removido.',
        a_pname = 'Nome do ponto', a_point_ok = 'Ponto de dormir marcado.',
    },
    en = {
        bed = 'Bed', nap = 'Take a nap', night = 'Sleep', ground = 'Sleeping spot',
        later_nap = 'A little while later...', later_night = 'A few hours later...',
        slept_nap = 'You took a nap. Sleep: %d%%', slept_night = 'You slept well. Sleep: %d%%', own = ' (home bed)',
        wait = 'You just slept. Wait %d min.', cancel = 'You got up.',
        warn = 'You are sleepy. Find a bed.', heavy = 'Your eyes are getting heavy...', zero = 'You are exhausted.',
        buff_on = '%s: it will hold your sleep for %d min.', buff_off = 'The effect wore off. Sleep weighs again.',
        status = 'Sleep: %d%%%s', status_buff = ' · holding sleep', lang = 'Language: %s', noperm = 'No permission.',
        set_ok = 'Sleep set to %d%%.',
        a_title = 'Sleep · beds', a_look = 'Mark the bed I am looking at', a_look_d = 'Aim at the furniture and pick. It becomes a bed everywhere.',
        a_here = 'Mark sleeping spot here', a_here_d = 'For map beds that are not objects. Uses your position.',
        a_models = 'Marked beds (models)', a_points = 'Sleeping spots', a_none = 'Nothing marked.', a_del = 'Remove',
        a_nohit = 'No furniture found in your aim.', a_added = 'Bed added: %s', a_known = 'That model is already a bed.', a_removed = 'Removed.',
        a_pname = 'Spot name', a_point_ok = 'Sleeping spot marked.',
    },
}
function SonoT(lang, k, ...)
    local s = (SonoLocale[lang] or SonoLocale.pt)[k] or SonoLocale.pt[k] or k
    return select('#', ...) > 0 and s:format(...) or s
end
