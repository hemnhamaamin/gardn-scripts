-- ============================================================================
--  Garden Moedas · configuração / config
--  Álbum de moedas antigas: 24 moedas em 2 páginas (12 + 12).
--  Cada página: 4 comuns, 4 raras e 4 lendárias.
--  O lote sorteia a raridade pela chance abaixo e depois uma moeda dessa raridade.
--  A moeda vira item: a pessoa coloca no álbum (fica para sempre) ou guarda para trocar.
--  Moedas são itens comuns: dá para dar, trocar e mandar pelo Correio (encomenda).
--  Moedas SIM e NÃO: servem para passar recado em segredo, de mão em mão.
-- ============================================================================
Config = {}

Config.Language = 'pt'                       -- 'pt' | 'en'  (cada jogador troca com /moedas_idioma)
Config.Debug    = false

Config.AdminJobs   = { 'tester' }            -- tester sempre pode usar os comandos de staff
Config.AdminGroups = { 'admin', 'god', 'superadmin', 'mod' }

-- Itens / items (criados sozinhos no rsg-core se não existirem)
Config.PackItem   = 'garden_moedas_pacote'      -- lote de moedas (usar = abrir)
Config.AlbumItem  = 'garden_moedas_album'       -- álbum (usar = abrir)
Config.StampPrefix = 'moeda_'                -- cada moeda vira o item moeda_<id>
Config.NeedAlbum  = true                     -- precisa ter o álbum na bolsa para colocar
Config.PerPack    = 1                        -- quantas moedas vêm em cada lote
Config.Cooldown   = 3                        -- segundos entre um lote e outro

Config.PackInfo  = { label = { pt = 'Lote de Moedas', en = 'Coin Lot' }, weight = 20, image = 'money_coinstack.png',
    lore = { pt = 'Embrulho de moedas antigas de um colecionador. Abra para ganhar uma moeda.', en = 'A collector wrap of old coins. Open it to get a coin.' } }
Config.AlbumInfo = { label = { pt = 'Álbum de Moedas', en = 'Coin Album' }, weight = 300, image = 'garden_moedas_album.png',
    lore = { pt = 'Álbum de veludo com encaixes redondos. 24 moedas para completar.', en = 'Velvet album with round slots. 24 coins to complete.' } }
Config.StampWeight = 3

-- Saquinho de Moedas: guarda as moedas (repetidas ou não) sem ocupar espaço na bolsa.
Config.CaseItem = 'garden_moedas_saquinho'
Config.CaseMax  = 300
Config.CaseInfo = { label = { pt = 'Saquinho de Moedas', en = 'Coin Pouch' }, weight = 120, image = 'money_coinpurse.png',
    lore = { pt = 'Saquinho de couro com cordão para guardar as moedas repetidas. O álbum puxa daqui.',
             en = 'Leather drawstring pouch to keep duplicate coins. The album takes them from here.' } }

-- Chance de cada raridade (soma 100) / rarity odds
Config.Rarity = {
    { id = 'comum',    chance = 75, label = { pt = 'Comum',    en = 'Common' } },
    { id = 'raro',     chance = 20, label = { pt = 'Rara',     en = 'Rare' } },
    { id = 'lendario', chance = 5,  label = { pt = 'Lendária', en = 'Legendary' } },
}

-- Páginas do álbum / album pages
Config.Pages = {
    { pt = 'Coroas e Impérios', en = 'Crowns and Empires' },
    { pt = 'Lendas e Segredos', en = 'Legends and Secrets' },
}

-- Moedas: id (vira item moeda_<id> e imagem html/img/moedas/<id>.webp), página, raridade e nome.
-- A ordem aqui é a ordem dos espaços no álbum (comuns, depois raras, depois lendárias).
Config.Stamps = {
    -- Página 1 · Coroas e Impérios
    { id = 'guangxu',          page = 1, rarity = 'comum',    name = { pt = 'Cash de Guangxu',       en = 'Guangxu Cash' } },
    { id = 'sol_de_maio',      page = 1, rarity = 'comum',    name = { pt = 'Sol do Uruguai',        en = 'Uruguayan Sun' } },
    { id = 'bordo',            page = 1, rarity = 'comum',    name = { pt = 'Folha de Bordo',        en = 'Maple Leaf' } },
    { id = 'navio_farol',      page = 1, rarity = 'comum',    name = { pt = 'Navio e Farol',         en = 'Ship and Lighthouse' } },
    { id = 'alexandre',        page = 1, rarity = 'raro',     name = { pt = 'Alexandre, o Grande',   en = 'Alexander the Great' } },
    { id = 'vitoria',          page = 1, rarity = 'raro',     name = { pt = 'Rainha Vitória',        en = 'Queen Victoria' } },
    { id = 'ceilao_elefante',  page = 1, rarity = 'raro',     name = { pt = 'Elefante do Ceilão',    en = 'Ceylon Elephant' } },
    { id = 'leao_e_sol',       page = 1, rarity = 'raro',     name = { pt = 'Leão e Sol',            en = 'Lion and Sun' } },
    { id = 'carneiro',         page = 1, rarity = 'lendario', name = { pt = 'Carneiro de Ouro',      en = 'Golden Ram' } },
    { id = 'grous',            page = 1, rarity = 'lendario', name = { pt = 'Três Grous',            en = 'Three Cranes' } },
    { id = 'sirin',            page = 1, rarity = 'lendario', name = { pt = 'Sirin',                 en = 'Sirin' } },
    { id = 'cavaleiro_dragao', page = 1, rarity = 'lendario', name = { pt = 'Cavaleiro e Dragão',    en = 'Knight and Dragon' } },
    -- Página 2 · Lendas e Segredos
    { id = 'sim',              page = 2, rarity = 'comum',    name = { pt = 'Moeda do Sim',          en = 'Yes Coin' } },
    { id = 'nao',              page = 2, rarity = 'comum',    name = { pt = 'Moeda do Não',          en = 'No Coin' } },
    { id = 'cabeca_de_vaca',   page = 2, rarity = 'comum',    name = { pt = 'Caveira de Boi',        en = 'Longhorn Skull' } },
    { id = 'aguia_americana',  page = 2, rarity = 'comum',    name = { pt = 'Águia Americana',       en = 'American Eagle' } },
    { id = 'naja',             page = 2, rarity = 'raro',     name = { pt = 'Naja',                  en = 'Cobra' } },
    { id = 'cavaleiro',        page = 2, rarity = 'raro',     name = { pt = 'Cavaleiro dos Brasões', en = 'Knight of Arms' } },
    { id = 'aguia_dourada',    page = 2, rarity = 'raro',     name = { pt = 'Águia Dourada',         en = 'Golden Eagle' } },
    { id = 'cavalo_e_nativo',  page = 2, rarity = 'raro',     name = { pt = 'Cavalo e Nativo',       en = 'Horse and Native' } },
    { id = 'caveira_sol',      page = 2, rarity = 'lendario', name = { pt = 'Caveira do Sol',        en = 'Sun Skull' } },
    { id = 'lobo_sol',         page = 2, rarity = 'lendario', name = { pt = 'Lobo que Uiva ao Sol',  en = 'Wolf Howling at the Sun' } },
    { id = 'olho_criador',     page = 2, rarity = 'lendario', name = { pt = 'Olho do Criador',       en = 'Eye of the Maker' } },
    { id = 'velho_lampiao',    page = 2, rarity = 'lendario', name = { pt = 'Velho do Lampião',      en = 'Old Man with Lantern' } },
}

-- Prêmio por completar o álbum (opcional): { item = 'nome', amount = 1 } ou nil
Config.CompleteReward = nil

-- ----------------------------------------------------------------------------
-- Recado secreto (moedas SIM e NÃO)
--   Usar a moeda abre a mãozinha: escreve um sussurro (opcional) e passa a moeda
--   para a pessoa mais perto. Só ela vê a moeda e o recado na tela.
-- ----------------------------------------------------------------------------
Config.Secret = {
    Coins   = { 'sim', 'nao' },
    Dist    = 2.5,        -- metros até a pessoa
    Seconds = 9,          -- quanto tempo o recado fica na tela de quem recebe
    MaxText = 90,         -- letras do sussurro
}
