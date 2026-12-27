-- Garden-Memoria · textos dos avisos e falas (a tela tem os dela no app.js)
MemLocale = {
    pt = {
        stranger   = 'Desconhecido',
        o_greet    = 'Cumprimentar',
        o_talk     = 'Conversar',
        o_tip      = 'Dar gorjeta (%s)',
        o_insult   = 'Provocar',
        o_rob      = 'Assaltar',
        o_spare    = 'Poupar a vida',
        o_pay      = 'Pagar %s',
        o_refuse   = 'Recusar',
        met        = 'Você conheceu %s.',
        tip_ok     = 'Você deu %s para %s.',
        no_money   = 'Você não tem dinheiro para isso.',
        rob_ok     = 'Você levou %s.',
        rob_wait   = 'Espere um pouco para assaltar de novo.',
        rob_off    = 'Assaltos estão desligados.',
        rob_none   = 'Ele não tinha nada.',
        far        = 'Chegue mais perto.',
        err        = 'Não deu certo. Tente de novo.',
        noperm     = 'Sem permissão.',
        lang       = 'Idioma: %s',
        nem_on     = 'Nêmesis ligados na cidade.',
        nem_off    = 'Nêmesis desligados na cidade.',
        nem_test   = 'Chamando %s (teste).',
        nem_none   = 'Ninguém guarda rancor desse personagem. Ofenda alguém primeiro.',
        nem_busy   = 'Já tem um nêmesis atrás desse personagem.',
        forgot     = 'Os NPCs esqueceram %s.',
        nobody     = 'Jogador não encontrado.',
        -- legendas (sem quem fala, em itálico)
        s_hogtie   = '%s não vai esquecer a corda.',
        s_rob      = '%s não vai esquecer o assalto.',
        s_hurt     = '%s vai lembrar disso.',
        s_witness  = 'Alguém viu o que você fez.',
        s_family   = 'A família %s vai querer vingança.',
        s_mercy    = '%s vai lembrar da sua misericórdia.',
        s_coming   = 'Alguém está vindo atrás de você.',
        s_won      = '%s venceu desta vez. E ficou mais forte.',
        s_fled     = '%s perdeu você de vista. Por enquanto.',
        s_dead     = '%s não vai mais lembrar de nada.',
        -- falas
        g_esquentado = { '%s. Fala logo o que quer.', '%s. E não me olha torto.' },
        g_orgulhoso  = { '%s, a seu dispor.', '%s. Guarde bem esse nome.' },
        g_frio       = { '%s.', 'Me chamam de %s.' },
        g_covarde    = { 'Ah... %s, às suas ordens.', '%s. Não quero confusão.' },
        g_ganancioso = { '%s. Tem algum serviço pra mim?', '%s. Se pagar bem, sou seu amigo.' },
        g_leal       = { '%s, da família %s.', '%s. Os %s cuidam dos seus.' },
        g_andarilho  = { '%s, de passagem.', '%s. Ninguém fica muito tempo em lugar nenhum.' },
        g_again      = { 'Você de novo.', 'Eu lembro de você.', 'Olha só quem voltou.' },
        g_friend     = { 'Bom te ver, amigo.', 'Que bom te encontrar de novo.' },
        g_grudge     = { 'Some da minha frente.', 'Eu não esqueci.' },
        i_fight      = { 'Repete isso, se tiver coragem.', 'Vai engolir essas palavras.' },
        i_flee       = { 'Me deixa em paz!', 'Socorro!' },
        i_ignore     = { 'Não tenho tempo pra isso.', 'Vai procurar o que fazer.' },
        n_brawl      = { 'Lembra de mim? Eu lembro de você.', 'Hoje a gente acerta as contas, no braço.' },
        n_duel       = { 'Saque, se tiver coragem.', 'Na frente de todo mundo. Como deve ser.' },
        n_ambush     = { 'Você não devia andar sozinho por aqui.', 'Eu esperei muito por isso.' },
        n_extort     = { 'Você me deve %s. Hoje eu cobro.', 'São %s. Ou paga, ou paga de outro jeito.' },
        n_gang       = { 'Eu trouxe a família. Agora fala grosso.', 'Somos muitos. Você é um só.' },
        n_avenge     = { 'Você matou %s, meu %s.', '%s era meu %s. Hoje você paga.' },
        n_again      = { 'De novo você? Da última vez foi fácil.', 'Eu disse que voltava.' },
        n_surrender  = { 'Chega! Chega... eu desisto.', 'Por favor... eu tenho família.' },
        n_paid       = { 'Fica esperto. Da próxima vez é mais.', 'Negócio fechado. Por enquanto.' },
        n_refuse     = { 'Então vai ser do jeito difícil.', 'Péssima escolha.' },
        -- parentesco (para as falas)
        rel = {
            spouse = { 'marido', 'esposa' }, sibling = { 'irmão', 'irmã' }, parent = { 'pai', 'mãe' },
            child = { 'filho', 'filha' }, grand = { 'avô', 'avó' }, grandchild = { 'neto', 'neta' },
            inlaw = { 'cunhado', 'cunhada' }, kin = { 'parente', 'parente' },
        },
    },
    en = {
        stranger   = 'Stranger',
        o_greet    = 'Greet',
        o_talk     = 'Talk',
        o_tip      = 'Tip (%s)',
        o_insult   = 'Antagonize',
        o_rob      = 'Rob',
        o_spare    = 'Spare their life',
        o_pay      = 'Pay %s',
        o_refuse   = 'Refuse',
        met        = 'You met %s.',
        tip_ok     = 'You gave %s to %s.',
        no_money   = 'You do not have the money.',
        rob_ok     = 'You took %s.',
        rob_wait   = 'Wait a little before robbing again.',
        rob_off    = 'Robberies are turned off.',
        rob_none   = 'They had nothing.',
        far        = 'Get closer.',
        err        = 'Something went wrong. Try again.',
        noperm     = 'No permission.',
        lang       = 'Language: %s',
        nem_on     = 'Nemeses turned on in town.',
        nem_off    = 'Nemeses turned off in town.',
        nem_test   = 'Calling %s (test).',
        nem_none   = 'Nobody holds a grudge against this character. Offend someone first.',
        nem_busy   = 'A nemesis is already after this character.',
        forgot     = 'The NPCs forgot %s.',
        nobody     = 'Player not found.',
        s_hogtie   = "%s won't forget the rope.",
        s_rob      = "%s won't forget the robbery.",
        s_hurt     = '%s will remember that.',
        s_witness  = 'Someone saw what you did.',
        s_family   = 'The %s family will want revenge.',
        s_mercy    = '%s will remember your mercy.',
        s_coming   = 'Someone is coming after you.',
        s_won      = '%s won this time. And grew stronger.',
        s_fled     = '%s lost sight of you. For now.',
        s_dead     = "%s won't remember anything anymore.",
        g_esquentado = { "%s. Say what you want.", "%s. And don't look at me like that." },
        g_orgulhoso  = { '%s, at your service.', '%s. Remember that name.' },
        g_frio       = { '%s.', 'They call me %s.' },
        g_covarde    = { 'Oh... %s, at your service.', "%s. I don't want trouble." },
        g_ganancioso = { '%s. Got any work for me?', "%s. Pay well and I'm your friend." },
        g_leal       = { '%s, of the %s family.', '%s. The %s look after their own.' },
        g_andarilho  = { '%s, just passing through.', "%s. Nobody stays anywhere for long." },
        g_again      = { 'You again.', 'I remember you.', 'Look who came back.' },
        g_friend     = { 'Good to see you, friend.', 'Glad to run into you again.' },
        g_grudge     = { 'Get out of my sight.', "I haven't forgotten." },
        i_fight      = { 'Say that again, if you dare.', "You'll swallow those words." },
        i_flee       = { 'Leave me alone!', 'Help!' },
        i_ignore     = { "I don't have time for this.", 'Go find something to do.' },
        n_brawl      = { 'Remember me? I remember you.', 'Today we settle this, with fists.' },
        n_duel       = { 'Draw, if you have the nerve.', 'In front of everyone. As it should be.' },
        n_ambush     = { "You shouldn't ride alone out here.", 'I waited a long time for this.' },
        n_extort     = { 'You owe me %s. Today I collect.', "It's %s. Pay, or pay another way." },
        n_gang       = { 'I brought the family. Talk big now.', "There's many of us. You're just one." },
        n_avenge     = { 'You killed %s, my %s.', '%s was my %s. Today you pay.' },
        n_again      = { 'You again? Last time was easy.', 'I said I would come back.' },
        n_surrender  = { 'Enough! Enough... I give up.', 'Please... I have a family.' },
        n_paid       = { 'Watch yourself. Next time it costs more.', 'Deal. For now.' },
        n_refuse     = { "Then it's the hard way.", 'Bad choice.' },
        rel = {
            spouse = { 'husband', 'wife' }, sibling = { 'brother', 'sister' }, parent = { 'father', 'mother' },
            child = { 'son', 'daughter' }, grand = { 'grandfather', 'grandmother' }, grandchild = { 'grandson', 'granddaughter' },
            inlaw = { 'brother-in-law', 'sister-in-law' }, kin = { 'relative', 'relative' },
        },
    },
}

-- texto pronto: ML(lang, chave, ...) · listas sorteiam uma linha
function ML(lang, key, ...)
    local t = MemLocale[lang] or MemLocale.pt
    local s = t[key]
    if s == nil then s = MemLocale.pt[key] or key end
    if type(s) == 'table' then s = s[math.random(#s)] end
    if select('#', ...) > 0 then
        local ok, r = pcall(string.format, s, ...)
        if ok then return r end
    end
    return s
end

-- palavra de parentesco: sex 0 = homem, 1 = mulher
function MLRel(lang, kind, sex)
    local t = (MemLocale[lang] or MemLocale.pt).rel
    local r = t[kind] or t.kin
    return r[(sex == 1) and 2 or 1]
end

-- regiao pelo x, y
function MemRegion(x, y)
    for _, r in ipairs(Config.Regions or {}) do
        local dx, dy = x - r.x, y - r.y
        if dx * dx + dy * dy <= r.r * r.r then return r.name end
    end
    return nil
end
