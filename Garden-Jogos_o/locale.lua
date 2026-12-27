-- Garden-Jogos · textos PT/EN (avisos do servidor e do cliente; a tela tem os dela no html/app.js)
JogLocale = {
    pt = {
        sit = 'Sentar', watch = 'Assistir', rules = 'Regras', pickup = 'Recolher a mesa',
        full = 'A mesa está cheia.', far = 'Chegue mais perto da mesa.', nomoney = 'Você não tem $%.2f na mão.',
        busy = 'Você já está numa mesa.', off = 'Esta mesa está fechada.', noperm = 'Sem permissão.',
        left = 'Você saiu da mesa.', left_lost = 'Você saiu no meio da partida e perdeu o que tinha apostado.',
        cashout = 'Você recolheu $%.2f em fichas.', won = 'Você ganhou $%.2f.', lost = 'Você perdeu $%.2f.', push = 'Empate: a aposta voltou.',
        house_cap = 'A Casa não aceita mais suas apostas hoje.', cap_bots = 'Mesa com Moradores: a Casa só cobre mais $%.2f de ganho seu hoje.', placed = 'Mesa aberta aqui.', removed = 'Mesa recolhida.',
        notyours = 'A mesa não é sua.', notempty = 'Ainda tem gente jogando.', saved = 'Mesa salva.', deleted = 'Mesa apagada.',
        lang = 'Idioma: %s', wait_end = 'Espere a partida acabar.', ground = 'Aqui não dá: procure um chão plano.',
        portable_off = 'Mesas portáteis estão desligadas.', stake = 'Aposta da mesa: $%.2f.', invalid = 'Jogada inválida.',
    },
    en = {
        sit = 'Sit down', watch = 'Watch', rules = 'Rules', pickup = 'Pack up the table',
        full = 'The table is full.', far = 'Get closer to the table.', nomoney = 'You do not have $%.2f in cash.',
        busy = 'You are already at a table.', off = 'This table is closed.', noperm = 'No permission.',
        left = 'You left the table.', left_lost = 'You left mid-game and lost your stake.',
        cashout = 'You cashed out $%.2f in chips.', won = 'You won $%.2f.', lost = 'You lost $%.2f.', push = 'Push: your bet came back.',
        cap_bots = 'Table with Locals: the House only covers $%.2f more of your winnings today.', house_cap = 'The House will not take your bets anymore today.', placed = 'Table opened here.', removed = 'Table packed up.',
        notyours = 'This is not your table.', notempty = 'People are still playing.', saved = 'Table saved.', deleted = 'Table deleted.',
        lang = 'Language: %s', wait_end = 'Wait for the game to end.', ground = 'Not here: find flat ground.',
        portable_off = 'Portable tables are off.', stake = 'Table stake: $%.2f.', invalid = 'Invalid move.',
    },
}
function JogT(lang, k, ...)
    local s = (JogLocale[lang] or JogLocale.pt)[k] or k
    return select('#', ...) > 0 and s:format(...) or s
end
function JogL(o, lang) if type(o) ~= 'table' then return tostring(o or '') end return o[lang] or o.pt or o.en or '' end
