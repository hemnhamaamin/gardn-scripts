-- ============================================================================
--  Garden-Estabulo · bônus por pelagem (modelo)
--  Fixo = os atributos do cadastro (/estabulo → Catálogo). Aqui entra o que muda com o cuidado:
--    train = quanto o cavalo ganha no TOTAL com o treino completo (nível 5). Nos níveis abaixo
--            ganha proporcional. Se a pelagem estiver aqui, isso substitui o bônus geral do treino.
--    shoes = quanto ganha A MAIS quando está ferrado (soma com o bônus da ferradura usada)
--    both  = bônus extra só quando tem treino (nível 1+) E ferradura ao mesmo tempo
--  Atributos: speed (velocidade) · accel (aceleração) · stamina (fôlego) · health (vida) · handling (manejo)
--  Pelagem fora da lista = regras gerais (Config.Train.Bonus e Config.Shoes).
--
--  Exemplo:
--  ['a_c_horse_arabian_white'] = { train = { speed = 2, accel = 1 }, shoes = { handling = 1 }, both = { stamina = 1 } },
-- ============================================================================
Config.Buffs = {
    -- 22/11/2026 · regra: quanto melhor a categoria, mais o cavalo responde ao cuidado. VIP é o topo.
    --   comum: treino dá 4 pontos · raro: 6 + ferradura · sazonal e lendario: 7 + ferradura + combo · vip: 8 + ferradura + combo
    --   corrida puxa velocidade/aceleração · trabalho puxa fôlego/vida · versátil é equilibrado
    ['a_c_horse_appaloosa_blacksnowflake'] = { train = { speed = 1, stamina = 1, health = 1, handling = 1 } },   -- Appaloosa Floco Negro · comum
    ['a_c_horse_appaloosa_brownleopard'] = { train = { speed = 1, stamina = 1, health = 1, handling = 1 } },   -- Appaloosa Leopardo Marrom · comum
    ['a_c_horse_appaloosa_fewspotted_pc'] = { train = { speed = 1, stamina = 1, health = 1, handling = 1 } },   -- Appaloosa Poucas Pintas · comum
    ['a_c_horse_criollo_blueroanovero'] = { train = { speed = 1, stamina = 1, health = 1, handling = 1 } },   -- Crioulo Ruão Azul Overo · comum
    ['a_c_horse_criollo_dun'] = { train = { speed = 1, stamina = 1, health = 1, handling = 1 } },   -- Crioulo Baio · comum
    ['a_c_horse_kentuckysaddle_black'] = { train = { speed = 1, accel = 1, stamina = 1, handling = 1 } },   -- Kentucky Negro · comum
    ['a_c_horse_kladruber_silver'] = { train = { speed = 1, stamina = 2, health = 1 } },   -- Kladruber Prata · comum
    ['a_c_horse_missourifoxtrotter_sablechampagne'] = { train = { speed = 1, accel = 1, stamina = 1, handling = 1 } },   -- Missouri Champanhe · comum
    ['a_c_horse_americanpaint_greyovero'] = { train = { speed = 2, accel = 1, stamina = 1, health = 1, handling = 1 }, shoes = { handling = 1 } },   -- Paint Overo Cinza · raro
    ['a_c_horse_americanstandardbred_black'] = { train = { speed = 2, accel = 2, stamina = 1, handling = 1 }, shoes = { accel = 1 } },   -- Standardbred Negro · raro
    ['a_c_horse_appaloosa_leopard'] = { train = { speed = 2, accel = 1, stamina = 1, health = 1, handling = 1 }, shoes = { handling = 1 } },   -- Appaloosa Leopardo · raro
    ['a_c_horse_ardennes_bayroan'] = { train = { speed = 1, accel = 1, stamina = 2, health = 2 }, shoes = { stamina = 1 } },   -- Ardennes Ruão Baio · raro
    ['a_c_horse_shire_ravenblack'] = { train = { speed = 1, accel = 1, stamina = 2, health = 2 }, shoes = { stamina = 1 } },   -- Shire Corvo · raro
    ['a_c_horse_thoroughbred_blackchestnut'] = { train = { speed = 2, accel = 2, stamina = 1, handling = 1 }, shoes = { accel = 1 } },   -- Puro-Sangue Alazão Negro · raro
    ['a_c_horse_turkoman_darkbay'] = { train = { speed = 2, accel = 2, stamina = 1, handling = 1 }, shoes = { accel = 1 } },   -- Turcomano Baio Escuro · raro
    ['a_c_horse_arabian_black'] = { train = { speed = 2, accel = 2, stamina = 1, health = 1, handling = 1 }, shoes = { accel = 1 }, both = { stamina = 1, handling = 1 } },   -- Árabe Negro · lendario
    ['a_c_horse_arabian_redchestnut'] = { train = { speed = 2, accel = 2, stamina = 1, health = 1, handling = 1 }, shoes = { accel = 1 }, both = { stamina = 1, handling = 1 } },   -- Árabe Alazão Vermelho · lendario
    ['a_c_horse_arabian_white'] = { train = { speed = 2, accel = 2, stamina = 1, health = 1, handling = 1 }, shoes = { accel = 1 }, both = { stamina = 1, handling = 1 } },   -- Árabe Branco · lendario
    ['a_c_horse_breton_sealbrown'] = { train = { speed = 1, accel = 1, stamina = 2, health = 2, handling = 1 }, shoes = { stamina = 1 }, both = { speed = 1, health = 1 } },   -- Bretão Castanho Foca · lendario
    ['a_c_horse_gang_kieran'] = { train = { speed = 2, accel = 1, stamina = 2, health = 1, handling = 1 }, shoes = { handling = 1 }, both = { accel = 1, stamina = 1 } },   -- Tennessee Baio Rodado · lendario
    ['a_c_horse_gang_sadie'] = { train = { speed = 2, accel = 2, stamina = 1, health = 1, handling = 1 }, shoes = { accel = 1 }, both = { stamina = 1, handling = 1 } },   -- Turcomano Ouro Velho · lendario
    ['a_c_horse_kladruber_cremello'] = { train = { speed = 2, accel = 1, stamina = 2, health = 1, handling = 1 }, shoes = { handling = 1 }, both = { accel = 1, stamina = 1 } },   -- Kladruber Cremelo · lendario
    ['a_c_horse_kladruber_white'] = { train = { speed = 2, accel = 1, stamina = 2, health = 1, handling = 1 }, shoes = { handling = 1 }, both = { accel = 1, stamina = 1 } },   -- Kladruber Branco · lendario
    ['a_c_horse_breton_grullodun'] = { train = { speed = 2, accel = 1, stamina = 2, health = 2, handling = 1 }, shoes = { stamina = 1 }, both = { speed = 1, handling = 1 } },   -- Bretão Grullo · vip
    ['a_c_horse_criollo_sorrelovero'] = { train = { speed = 2, accel = 2, stamina = 2, health = 1, handling = 1 }, shoes = { handling = 1 }, both = { stamina = 1, health = 1 } },   -- Crioulo Alazão Overo · vip
    ['a_c_horse_gang_dutch'] = { train = { speed = 3, accel = 2, stamina = 1, health = 1, handling = 1 }, shoes = { accel = 1 }, both = { stamina = 1, health = 1 } },   -- Árabe Albino · vip
    ['a_c_horse_kentuckysaddle_chestnutpinto'] = { train = { speed = 3, accel = 2, stamina = 1, health = 1, handling = 1 }, shoes = { accel = 1 }, both = { stamina = 1, health = 1 } },   -- Kentucky Alazão Pintado · vip
    ['a_c_horse_kladruber_black'] = { train = { speed = 2, accel = 2, stamina = 2, health = 1, handling = 1 }, shoes = { handling = 1 }, both = { stamina = 1, health = 1 } },   -- Kladruber Negro · vip
    ['a_c_horse_norfolkroadster_black'] = { train = { speed = 3, accel = 2, stamina = 1, health = 1, handling = 1 }, shoes = { accel = 1 }, both = { stamina = 1, health = 1 } },   -- Norfolk Negro · vip
    ['a_c_horse_norfolkroadster_spottedtricolor'] = { train = { speed = 3, accel = 2, stamina = 1, health = 1, handling = 1 }, shoes = { accel = 1 }, both = { stamina = 1, health = 1 } },   -- Norfolk Tricolor Pintado · vip
    ['a_c_horse_gypsycob_palominoblagdon'] = { train = { speed = 2, accel = 1, stamina = 2, health = 2, handling = 1 }, shoes = { stamina = 1 }, both = { speed = 1, handling = 1 } },   -- Cigano Palomino Blagdon · vip
    ['a_c_horse_missourifoxtrotter_blacktovero'] = { train = { speed = 3, accel = 2, stamina = 1, health = 1, handling = 1 }, shoes = { accel = 1 }, both = { stamina = 1, health = 1 } },   -- Missouri Tovero Negro · vip
    ['a_c_horse_mustang_blackovero'] = { train = { speed = 2, accel = 2, stamina = 2, health = 1, handling = 1 }, shoes = { handling = 1 }, both = { stamina = 1, health = 1 } },   -- Mustang Overo Negro · vip
    ['a_c_horse_turkoman_black'] = { train = { speed = 3, accel = 2, stamina = 1, health = 1, handling = 1 }, shoes = { accel = 1 }, both = { stamina = 1, health = 1 } },   -- Turcomano Negro · vip
    ['a_c_horse_turkoman_chestnut'] = { train = { speed = 3, accel = 2, stamina = 1, health = 1, handling = 1 }, shoes = { accel = 1 }, both = { stamina = 1, health = 1 } },   -- Turcomano Alazão · vip
    ['a_c_horsemulepainted_01'] = { train = { speed = 1, accel = 1, stamina = 2, health = 2, handling = 1 }, shoes = { stamina = 1 }, both = { health = 1 } },   -- Mula Pintada · sazonal
    ['a_c_horse_mustang_goldendun'] = { train = { speed = 2, accel = 1, stamina = 2, health = 1, handling = 1 }, shoes = { handling = 1 }, both = { stamina = 1 } },   -- Mustang Baio Dourado · sazonal
    ['a_c_horse_gypsycob_piebald'] = { train = { speed = 1, accel = 1, stamina = 2, health = 2, handling = 1 }, shoes = { stamina = 1 }, both = { health = 1 } },   -- Cigano Malhado · sazonal
    ['a_c_horse_mustang_reddunovero'] = { train = { speed = 2, accel = 1, stamina = 2, health = 1, handling = 1 }, shoes = { handling = 1 }, both = { stamina = 1 } },   -- Mustang Baio Vermelho Overo · sazonal
}
