-- Garden-Peds · textos PT/EN
PedsLocale = {
    pt = {
        noperm = 'Sem permissão.', notOnline = 'Jogador não está na cidade.', taken = 'Esse ped já está no limite de personagens (%s).',
        granted = 'Ped %s colocado em %s (%s).', youGot = 'Seu personagem agora é %s. Vale até %s.', youGotPerm = 'Seu personagem agora é %s (permanente).',
        renewed = 'Ped renovado até %s.', youRenewed = 'Seu ped foi renovado até %s.', removed = 'Ped removido. Voltou ao boneco de antes.',
        youRemoved = 'Seu ped saiu. Você voltou ao seu boneco.', expired = 'Seu ped venceu. Você voltou ao seu boneco. Fale com a staff para renovar.',
        warn = 'Seu ped (%s) vence em %s. Fale com a staff para renovar.', mine = 'Seu ped: %s · vence em %s.', minePerm = 'Seu ped: %s · permanente.',
        mineNone = 'Seu personagem não tem ped ativo.', outfit = 'Outfit trocado para %d.', usage = 'Use: /setped [id] [modelo] [dias, 0 = permanente] [outfit]',
        permanent = 'permanente', days = '%d dias', hours = '%d h', mins = '%d min',
    },
    en = {
        noperm = 'No permission.', notOnline = 'Player is not in town.', taken = 'That ped already reached its character limit (%s).',
        granted = 'Ped %s set on %s (%s).', youGot = 'Your character is now %s. Valid until %s.', youGotPerm = 'Your character is now %s (permanent).',
        renewed = 'Ped renewed until %s.', youRenewed = 'Your ped was renewed until %s.', removed = 'Ped removed. Back to the previous look.',
        youRemoved = 'Your ped was removed. You are back to your character.', expired = 'Your ped expired. You are back to your character. Talk to staff to renew.',
        warn = 'Your ped (%s) expires in %s. Talk to staff to renew.', mine = 'Your ped: %s · expires in %s.', minePerm = 'Your ped: %s · permanent.',
        mineNone = 'Your character has no active ped.', outfit = 'Outfit changed to %d.', usage = 'Use: /setped [id] [model] [days, 0 = permanent] [outfit]',
        permanent = 'permanent', days = '%d days', hours = '%d h', mins = '%d min',
    },
}
function PedsT(lang, k, ...)
    local s = (PedsLocale[lang] or PedsLocale.pt)[k] or k
    return select('#', ...) > 0 and s:format(...) or s
end
