-- ============================================================================
--  Garden Selos · configuração / config
--  Álbum de selos colecionáveis: 32 selos em 2 páginas (16 + 16).
--  Cada página: 8 comuns, 4 raros e 4 lendários.
--  O pacote sorteia a raridade pela chance abaixo e depois um selo dessa raridade.
--  O selo vira item: a pessoa cola no álbum (fica para sempre) ou guarda para trocar.
-- ============================================================================
Config = {}

Config.Language = 'pt'                       -- 'pt' | 'en'  (cada jogador troca com /selos_idioma)
Config.Debug    = false

Config.AdminJobs   = { 'tester' }            -- tester sempre pode usar os comandos de staff
Config.AdminGroups = { 'admin', 'god', 'superadmin', 'mod' }

-- Itens / items (criados sozinhos no rsg-core se não existirem)
Config.PackItem   = 'garden_selos_pacote'       -- pacote de selos (usar = abrir)
Config.AlbumItem  = 'garden_selos_album'        -- álbum (usar = abrir o livrinho)
Config.StampPrefix = 'selo_'                 -- cada selo vira o item selo_<id>
Config.NeedAlbum  = true                     -- precisa ter o álbum na bolsa para colar
Config.PerPack    = 1                        -- quantos selos vêm em cada pacote
Config.Cooldown   = 3                        -- segundos entre um pacote e outro

Config.PackInfo  = { label = { pt = 'Pacote de Selos', en = 'Stamp Pack' }, weight = 20,
    lore = { pt = 'Abra para ganhar um selo para o seu álbum.', en = 'Open it to get a stamp for your album.' } }
Config.AlbumInfo = { label = { pt = 'Álbum de Selos', en = 'Stamp Album' }, weight = 300,
    lore = { pt = 'Um livrinho para colar os seus selos. 32 para completar.', en = 'A little book for your stamps. 32 to complete.' } }
Config.StampWeight = 2

-- Estojo de Selos: guarda os selos (repetidos ou não) sem ocupar espaço na bolsa.
-- Correio, cadernos, post-its, cartazes e o álbum puxam os selos de dentro dele também.
Config.CaseItem = 'garden_selos_estojo'
Config.CaseMax  = 300                       -- selos que cabem em um estojo
Config.CaseInfo = { label = { pt = 'Estojo de Selos', en = 'Stamp Case' }, weight = 150,
    lore = { pt = 'Estojo de couro com folhas de cristal para guardar selos. O Correio, os cadernos e o álbum puxam daqui.',
             en = 'Leather case with glassine leaves to keep stamps. The Post, notebooks and the album take them from here.' } }

-- Chance de cada raridade (soma 100) / rarity odds
Config.Rarity = {
    { id = 'comum',    chance = 75, label = { pt = 'Comum',    en = 'Common' } },
    { id = 'raro',     chance = 20, label = { pt = 'Raro',     en = 'Rare' } },
    { id = 'lendario', chance = 5,  label = { pt = 'Lendário', en = 'Legendary' } },
}

-- Páginas do álbum / album pages
Config.Pages = {
    { pt = 'Jardim', en = 'Garden' },
    { pt = 'Herbário', en = 'Herbarium' },
}

-- Selos: id (vira item selo_<id> e imagem html/img/selos/<id>.webp), página, raridade e nome.
-- A ordem aqui é a ordem dos espaços no álbum (comuns, depois raros, depois lendários).
Config.Stamps = {
    -- Página 1 · Jardim
    { id = 'girassol_gravura', page = 1, rarity = 'comum',    name = { pt = 'Girassol Gravado',     en = 'Engraved Sunflower' } },
    { id = 'cacto',            page = 1, rarity = 'comum',    name = { pt = 'Cacto em Flor',        en = 'Blooming Cactus' } },
    { id = 'margarida_seca',   page = 1, rarity = 'comum',    name = { pt = 'Margarida Seca',       en = 'Dried Daisy' } },
    { id = 'rosas_secas',      page = 1, rarity = 'comum',    name = { pt = 'Rosas Secas',          en = 'Dried Roses' } },
    { id = 'margarida',        page = 1, rarity = 'comum',    name = { pt = 'Margarida',            en = 'Daisy' } },
    { id = 'girassol',         page = 1, rarity = 'comum',    name = { pt = 'Girassol',             en = 'Sunflower' } },
    { id = 'gerberas',         page = 1, rarity = 'comum',    name = { pt = 'Gérberas',             en = 'Gerberas' } },
    { id = 'buque_silvestre',  page = 1, rarity = 'comum',    name = { pt = 'Buquê Silvestre',      en = 'Wildflower Bouquet' } },
    { id = 'maca',             page = 1, rarity = 'raro',     name = { pt = 'Ramo de Maçãs',        en = 'Apple Branch' } },
    { id = 'campanulas',       page = 1, rarity = 'raro',     name = { pt = 'Campânulas',           en = 'Bellflowers' } },
    { id = 'ninfeias',         page = 1, rarity = 'raro',     name = { pt = 'Ninfeias',             en = 'Water Lilies' } },
    { id = 'outono',           page = 1, rarity = 'raro',     name = { pt = 'Outono',               en = 'Autumn' } },
    { id = 'borboleta',        page = 1, rarity = 'lendario', name = { pt = 'Borboleta-Monarca',    en = 'Monarch Butterfly' } },
    { id = 'betta',            page = 1, rarity = 'lendario', name = { pt = 'Peixe Betta',          en = 'Betta Fish' } },
    { id = 'carpas',           page = 1, rarity = 'lendario', name = { pt = 'Carpas',               en = 'Koi' } },
    { id = 'pomba',            page = 1, rarity = 'lendario', name = { pt = 'Pomba Branca',         en = 'White Dove' } },
    -- Página 2 · Herbário
    { id = 'lirios',           page = 2, rarity = 'comum',    name = { pt = 'Lírios Brancos',       en = 'White Lilies' } },
    { id = 'avenca',           page = 2, rarity = 'comum',    name = { pt = 'Avenca',               en = 'Maidenhair Fern' } },
    { id = 'costela_adao',     page = 2, rarity = 'comum',    name = { pt = 'Costela-de-Adão',      en = 'Monstera' } },
    { id = 'folhas',           page = 2, rarity = 'comum',    name = { pt = 'Folhas de Roseira',    en = 'Rose Leaves' } },
    { id = 'amor_perfeito',    page = 2, rarity = 'comum',    name = { pt = 'Amor-Perfeito',        en = 'Pansy' } },
    { id = 'rosa_azul',        page = 2, rarity = 'comum',    name = { pt = 'Rosa Azul',            en = 'Blue Rose' } },
    { id = 'azaleia',          page = 2, rarity = 'comum',    name = { pt = 'Azaleia',              en = 'Azalea' } },
    { id = 'peonia',           page = 2, rarity = 'comum',    name = { pt = 'Peônia',               en = 'Peony' } },
    { id = 'rosa_dourada',     page = 2, rarity = 'raro',     name = { pt = 'Rosa Dourada',         en = 'Golden Rose' } },
    { id = 'rosa_azul_fantasia', page = 2, rarity = 'raro',   name = { pt = 'Fantasia Floral',      en = 'Floral Fantasy' } },
    { id = 'girassois_vaso',   page = 2, rarity = 'raro',     name = { pt = 'Vaso de Girassóis',    en = 'Vase of Sunflowers' } },
    { id = 'alcachofra_vaso',  page = 2, rarity = 'raro',     name = { pt = 'Vaso de Flores Amarelas', en = 'Vase of Yellow Flowers' } },
    { id = 'cavalo',           page = 2, rarity = 'lendario', name = { pt = 'Cavalo',               en = 'Horse' } },
    { id = 'lua',              page = 2, rarity = 'lendario', name = { pt = 'Lua Cheia',            en = 'Full Moon' } },
    { id = 'relogio',          page = 2, rarity = 'lendario', name = { pt = 'Relógio de Bolso',     en = 'Pocket Watch' } },
    { id = 'xadrez',           page = 2, rarity = 'lendario', name = { pt = 'Xadrez',               en = 'Chess' } },
}

-- Prêmio por completar o álbum (opcional): { item = 'nome', amount = 1 } ou nil
Config.CompleteReward = nil
