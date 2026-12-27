-- ============================================================================
--  Garden Curral · textos PT / EN
-- ============================================================================
function LL(t, lang)
    if type(t) ~= 'table' then return tostring(t or '') end
    return t[lang or Config.Language] or t.pt or t.en or ''
end

Locale = {
    title        = { pt = 'Curral', en = 'Pen' },
    no_job       = { pt = 'Só o Cuidador do Curral pode fazer isso.', en = 'Only the Pen Keeper can do that.' },
    missing      = { pt = 'Falta: %s.', en = 'Missing: %s.' },
    too_far      = { pt = 'Chegue mais perto.', en = 'Get closer.' },
    busy         = { pt = 'Termine o que está fazendo.', en = 'Finish what you are doing.' },
    cooldown     = { pt = 'Você já cuidou deste animal. Volte em %d min.', en = 'You already tended this animal. Come back in %d min.' },
    got          = { pt = 'Você recebeu %s.', en = 'You received %s.' },
    failed       = { pt = 'Não deu certo. Tente de novo.', en = 'It did not work. Try again.' },
    cancelled    = { pt = 'Cancelado.', en = 'Cancelled.' },
    full_bag     = { pt = 'Sem espaço na bolsa.', en = 'No room in your satchel.' },
    -- 24/11: kit grátis, cocho, cartão do animal
    kit_name     = { pt = 'Kit do cuidador', en = 'Keeper kit' },
    kit_take     = { pt = 'Pegar kit grátis', en = 'Take free kit' },
    kit_wait     = { pt = 'Próximo kit em %d min.', en = 'Next kit in %d min.' },
    kit_off      = { pt = 'O kit grátis está desligado.', en = 'The free kit is disabled.' },
    fp_put       = { pt = 'Pôr %s no cocho', en = 'Put %s in the trough' },
    fp_doing     = { pt = 'Enchendo o cocho', en = 'Filling the trough' },
    fp_done      = { pt = '%d animais alimentados.', en = '%d animals fed.' },
    fp_none      = { pt = 'Nenhum animal com fome neste cercado.', en = 'No hungry animal in this pen.' },
    ac_food      = { pt = 'Comida', en = 'Food' },
    ac_water     = { pt = 'Água', en = 'Water' },
    ac_clean     = { pt = 'Curral', en = 'Pen' },
    ac_brush     = { pt = 'Escovado', en = 'Brushed' },
    ac_ready     = { pt = 'Pronto para %s', en = 'Ready to %s' },
    ac_wait      = { pt = 'Coleta em %d min', en = 'Collect in %d min' },
    ac_need      = { pt = 'Falta: %s', en = 'Missing: %s' },
    ac_milk      = { pt = 'ordenhar', en = 'milk' },
    ac_eggs      = { pt = 'recolher ovos', en = 'collect eggs' },
    ac_none      = { pt = 'Não produz nada', en = 'Produces nothing' },
    p_bulk       = { pt = '%d pontos criados (#%d a #%d).', en = '%d points created (#%d to #%d).' },
    -- animais
    a_feed       = { pt = 'Dar %s', en = 'Give %s' },
    a_brush      = { pt = 'Escovar', en = 'Brush' },
    a_milk       = { pt = 'Ordenhar', en = 'Milk' },
    a_eggs       = { pt = 'Recolher ovos', en = 'Collect eggs' },
    a_status     = { pt = 'Ver como está', en = 'Check on it' },
    fed_ok       = { pt = '%s alimentado.', en = '%s fed.' },
    already_fed  = { pt = 'Este animal já comeu. Volte mais tarde.', en = 'This animal already ate. Come back later.' },
    wrong_food   = { pt = 'Este animal não come isso.', en = 'This animal does not eat that.' },
    no_animal    = { pt = 'Nenhum animal do curral por perto.', en = 'No pen animal nearby.' },
    brushed      = { pt = 'Animal escovado. Ele vai render mais.', en = 'Animal brushed. It will yield more.' },
    need_food    = { pt = 'Está com fome', en = 'Hungry' },
    need_water   = { pt = 'Bebedouro seco', en = 'Trough is dry' },
    need_clean   = { pt = 'Curral sujo', en = 'Pen is dirty' },
    not_ready    = { pt = 'Ainda não dá: %s.', en = 'Not yet: %s.' },
    st_line      = { pt = 'Comida: %s · Água: %s · Curral: %s · Escovado: %s', en = 'Food: %s · Water: %s · Pen: %s · Brushed: %s' },
    yes          = { pt = 'ok', en = 'ok' },
    no           = { pt = 'falta', en = 'missing' },
    -- água
    w_fill       = { pt = 'Encher o balde', en = 'Fill the bucket' },
    w_filled     = { pt = 'Balde cheio.', en = 'Bucket filled.' },
    t_name       = { pt = 'Bebedouro · %d%%', en = 'Trough · %d%%' },
    t_pour       = { pt = 'Despejar o balde', en = 'Pour the bucket' },
    t_full       = { pt = 'O bebedouro já está cheio.', en = 'The trough is already full.' },
    t_poured     = { pt = 'Bebedouro em %d%%.', en = 'Trough at %d%%.' },
    -- limpeza
    c_name       = { pt = 'Curral %s', en = 'Pen %s' },
    c_start      = { pt = 'Varrer o curral', en = 'Sweep the pen' },
    c_spot       = { pt = 'Varrer aqui', en = 'Sweep here' },
    c_go         = { pt = 'Vá aos %d pontos marcados e varra cada um.', en = 'Go to the %d marked spots and sweep each one.' },
    c_left       = { pt = 'Faltam %d.', en = '%d left.' },
    c_done       = { pt = 'Curral limpo!', en = 'Pen clean!' },
    c_clean      = { pt = 'Este curral já está limpo.', en = 'This pen is already clean.' },
    c_none       = { pt = 'Este curral não tem pontos de limpeza.', en = 'This pen has no cleaning spots.' },
    c_blip       = { pt = 'Varrer', en = 'Sweep' },
    -- esterco
    d_name       = { pt = 'Esterco', en = 'Manure' },
    d_take       = { pt = 'Recolher esterco', en = 'Collect manure' },
    d_gone       = { pt = 'Este esterco já foi recolhido.', en = 'This manure was already collected.' },
    -- colmeia
    h_name       = { pt = 'Colmeia', en = 'Beehive' },
    h_status     = { pt = 'Ver a colmeia', en = 'Check the hive' },
    h_harvest    = { pt = 'Colher mel', en = 'Harvest honey' },
    h_pickup     = { pt = 'Recolher a colmeia', en = 'Pick up the hive' },
    h_place      = { pt = 'Colocar colmeia', en = 'Place beehive' },
    h_placed     = { pt = 'Colmeia colocada. Plante flores em volta.', en = 'Hive placed. Plant flowers around it.' },
    h_max        = { pt = 'Você já tem %d colmeias.', en = 'You already have %d hives.' },
    h_empty      = { pt = 'Ainda não tem mel para colher.', en = 'No honey to harvest yet.' },
    h_owner      = { pt = 'Só o dono pode fazer isso.', en = 'Only the owner can do that.' },
    h_back       = { pt = 'Colmeia de volta na bolsa.', en = 'Hive back in your satchel.' },
    h_placed_b   = { pt = 'Colmeia colocada. Agora deposite Abelhas Engarrafadas e plante flores em volta.', en = 'Hive placed. Now put Bottled Bees in it and plant flowers around it.' },
    h_bees       = { pt = 'Depositar abelhas', en = 'Put bees in' },
    h_beesin     = { pt = 'As abelhas entraram na colmeia. Com flores por perto, o mel começa a sair.', en = 'The bees moved into the hive. With flowers nearby, honey starts coming.' },
    h_hasbees    = { pt = 'Essa colmeia já tem abelhas.', en = 'This hive already has bees.' },
    h_nobees     = { pt = 'Colmeia vazia: deposite Abelhas Engarrafadas. O Dedetizador engarrafa os enxames que espanta.', en = 'Empty hive: put Bottled Bees in it. The Exterminator bottles the swarms they drive off.' },
    h_usebees    = { pt = 'Use perto de uma colmeia sua que ainda está vazia.', en = 'Use it near one of your empty hives.' },
    h_noflower   = { pt = 'Sem flores por perto: as abelhas não trabalham. Compre sementes de flor na Floricultura e plante em volta.', en = 'No flowers nearby: the bees do not work. Buy flower seeds at the Florist and plant around it.' },
    -- loja
    s_name       = { pt = 'Armazém do Curral', en = 'Pen Store' },
    s_buy        = { pt = '%s · $%s', en = '%s · $%s' },
    s_bought     = { pt = 'Comprou %s.', en = 'Bought %s.' },
    s_money      = { pt = 'Dinheiro insuficiente.', en = 'Not enough money.' },
    -- admin
    p_added      = { pt = 'Ponto %s #%d salvo.', en = 'Point %s #%d saved.' },
    p_removed    = { pt = 'Ponto #%d removido.', en = 'Point #%d removed.' },
    p_none       = { pt = 'Nenhum ponto a 3 m.', en = 'No point within 3 m.' },
    p_usage      = { pt = 'Use: /curral_add animal <cercado> <galinha|vaca|porco> · bebedouro <cercado> · limpeza <cercado> · esterco <cercado> · agua · loja', en = 'Use: /curral_add animal <pen> <galinha|vaca|porco> · bebedouro <pen> · limpeza <pen> · esterco <pen> · agua · loja' },
    p_show       = { pt = 'Mostrar pontos: %s', en = 'Show points: %s' },
    lang_set     = { pt = 'Idioma: português.', en = 'Language: English.' },
    -- minigames
    mg_feed      = { pt = 'Jogue a comida', en = 'Throw the feed' },
    mg_feed_h    = { pt = 'Aperte as teclas na ordem', en = 'Press the keys in order' },
    mg_milk      = { pt = 'Ordenhando', en = 'Milking' },
    mg_milk_h    = { pt = 'Aperte ← e → quando acender', en = 'Press ← and → when lit' },
    mg_eggs      = { pt = 'Pegue os ovos', en = 'Pick up the eggs' },
    mg_eggs_h    = { pt = 'Segure ESPAÇO e solte na faixa', en = 'Hold SPACE and release in the band' },
    mg_cancel    = { pt = 'X cancela', en = 'X cancels' },
    follow_h     = { pt = 'Fique perto do animal · X cancela', en = 'Stay close to the animal · X cancels' },
    follow_far   = { pt = 'Muito longe! Siga o animal', en = 'Too far! Follow the animal' },
}
function T(key, lang, ...)
    local s = LL(Locale[key] or key, lang)
    if select('#', ...) > 0 then return s:format(...) end
    return s
end
