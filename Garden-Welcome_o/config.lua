Config = {}

-- Idioma padrão: 'pt' = Português | 'en' = English (a pessoa também troca no botão PT/EN do painel)
Config.Language = 'pt'

-- ============================================================================
--  Garden Welcome · boas-vindas da Garden Studios
--  Depois que o personagem nasce, abre o painel de boas-vindas: a pessoa resgata
--  os kits de cada script NA ORDEM, lê o tutorial de cada um e confirma.
--  Não tem botão de fechar nem de pular. No fim, "Concluir" libera o mundo.
--  Os scripts de ferramenta não têm kit: viram páginas do Folheto Garden, que vai
--  para o inventário e pode ser relido quando quiser (usar o item ou /guia).
-- ============================================================================

-- Quem NÃO passa pelas boas-vindas (já tem tudo liberado)
Config.SkipJobs   = { 'tester' }
Config.SkipGroups = {}                         -- ex.: { 'admin', 'god' }

-- Job de convidado: todo mundo que entra no servidor sem job (desempregado) vira convidado.
-- Personagens novos já nascem convidado (rsg-core/config.lua). O tester você dá manualmente.
-- '' = não mexe no job
Config.GiveJob      = 'convidado'
Config.GiveJobGrade = 0
Config.GiveJobOnJoin = true                    -- true = ao entrar no servidor | false = só ao concluir as boas-vindas
Config.UnemployedJobs = { 'unemployed' }

-- Comandos
Config.GuideCommand = 'guia'                   -- /guia abre o Folheto Garden (leitura). '' desliga
Config.AdminCommand = 'gwelcomereset'          -- /gwelcomereset [id] zera e reabre (admin / tester)
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { 'tester' }
Config.Ace          = 'gardenwelcome.admin'

-- Tempo depois que a tela clareia até o painel abrir (ms)
Config.OpenDelay = 2500
Config.FreezePlayer = true                     -- segura o personagem parado enquanto o painel está aberto

-- Item do folheto (registrado sozinho no rsg-core se ainda não existir)
Config.Leaflet = { Item = 'garden_folheto', Image = 'generic_pamphlet.png' }

Config.ImagePath = 'nui://rsg-inventory/html/images/'
Config.MoneyType  = 'cash'                       -- dinheiro dado pelos kits que têm money = X
Config.MoneyImage = 'money_moneystack.png'

-- ============================================================================
--  ETAPAS (na ordem). type = 'kit' (dá itens) ou 'guide' (página do folheto)
--  items = { { 'item', quantidade }, ... }   (nomes do rsg-core)
--  icon  = ícone do painel: compass, book, leaf, flask, fish, map, shield, user,
--          box, hammer, ship, star, key, heart, bolt, eye, camera, scissors, feather, chat
--  card  = o tutorial que aparece depois de resgatar
--     about = para que serve o script
--     how  = passos (icon + texto)    keys = teclas / comandos    tip = dica final
-- ============================================================================
Config.Steps = {
    -- --------------------------------------------------------------- VIAJANTE
    {
        id = 'viajante', type = 'kit', icon = 'compass',
        title = { pt = 'Kit do Viajante', en = "Traveler's Kit" },
        desc  = { pt = 'O básico para dar os primeiros passos no Velho Oeste.', en = 'The basics for your first steps in the Old West.' },
        items = { { 'mapa', 1 }, { 'bread', 5 }, { 'coffee', 5 }, { 'garden_folheto', 1 } },
        money = 500,                                   -- Gardens (dinheiro em mãos)
        card = {
            how = {
                { icon = 'map',  text = { pt = 'Com o Mapa no inventário o minimapa aparece. Use o item (ou M) para abrir o mapa grande.', en = 'With the Map in your inventory the minimap shows up. Use the item (or M) to open the big map.' } },
                { icon = 'heart', text = { pt = 'Pão e café recuperam fome e sede. Use pelo inventário.', en = 'Bread and coffee restore hunger and thirst. Use them from the inventory.' } },
                { icon = 'page',  text = { pt = 'O Folheto Garden guarda todos os guias destas boas-vindas. Use o item (ou /guia) para ler de novo quando quiser.', en = 'The Garden Leaflet keeps every guide from this welcome. Use the item (or /guia) to read them again any time.' } },
                { icon = 'star',  text = { pt = 'Você também recebeu 500 Gardens em mãos para começar.', en = 'You also got 500 Gardens in cash to get started.' } },
            },
            keys = {
                { key = 'I', text = { pt = 'Inventário', en = 'Inventory' } },
                { key = 'M', text = { pt = 'Mapa', en = 'Map' } },
            },
            tip = { pt = 'Marque um ponto no mapa grande para ver o caminho no minimapa.', en = 'Set a waypoint on the big map to see the route on the minimap.' },
        },
    },
    -- ------------------------------------------------------------ GARDEN BOOK
    {
        id = 'gardenbook', type = 'kit', icon = 'book',
        title = { pt = 'Garden Book', en = 'Garden Book' },
        desc  = { pt = 'O livro dos mapas da Garden Studios: veja cada mapa e viaje até ele.', en = 'The Garden Studios map book: see every map and travel to it.' },
        items = { { 'book_of_garden', 1 } },
        card = {
            about = {
                pt = 'O Book of Garden é a vitrine dos mapas da Garden Studios. Nele você vê todos os mapas do servidor, com foto, nome e descrição, e viaja até qualquer um deles com um clique. É por ele que você conhece e visita cada cenário que a Garden criou.',
                en = 'The Book of Garden is the showcase of the Garden Studios maps. In it you see every map on the server, with picture, name and description, and travel to any of them with one click. It is how you discover and visit every set Garden has made.',
            },
            how = {
                { icon = 'book',    text = { pt = 'Abra o inventário e use o Book of Garden (clique duas vezes ou arraste para usar).', en = 'Open your inventory and use the Book of Garden (double-click or drag to use).' } },
                { icon = 'eye',     text = { pt = 'Navegue pelos mapas: cada um tem imagem, nome e uma descrição do que você vai encontrar lá.', en = 'Browse the maps: each one has a picture, a name and a description of what you will find there.' } },
                { icon = 'map',     text = { pt = 'Clique no botão de teleporte do mapa para ir até ele. Se estiver a cavalo, o cavalo vai junto.', en = 'Click the map teleport button to go there. If you are on horseback, your horse comes along.' } },
                { icon = 'compass', text = { pt = 'Use "Voltar para onde eu estava" para retornar ao ponto de onde saiu.', en = 'Use "Back to where I was" to return to the spot you left from.' } },
                { icon = 'star',    text = { pt = 'Os mapas também aparecem como blips no mapa do jogo. Quando o mapa tiver link, o botão da loja leva à página dele.', en = 'The maps also show up as blips on the game map. When a map has a link, the store button opens its page.' } },
            },
            keys = {
                { key = 'I', text = { pt = 'Inventário (use o Book of Garden)', en = 'Inventory (use the Book of Garden)' } },
                { key = 'ESC', text = { pt = 'Fecha o livro', en = 'Closes the book' } },
            },
            tip = { pt = 'Guarde o livro na bolsa: sem ele você não consegue ver os mapas nem viajar até eles. Há uma pequena espera entre um teleporte e outro.', en = 'Keep the book in your satchel: without it you cannot see the maps or travel to them. There is a short wait between teleports.' },
        },
    },
    -- ------------------------------------------------------------- FAUNA (Garden-Fauna)
    {
        id = 'fauna', type = 'kit', icon = 'eye',
        title = { pt = 'Kit da Fauna', en = 'Fauna Kit' },
        desc  = { pt = 'Observe, fotografe e colete amostras dos animais para completar o seu Bestiário Fauna.', en = 'Observe, photograph and sample animals to fill your Fauna Bestiary.' },
        items = {
            { 'bestiario_fauna', 1 }, { 'weapon_rifle_varmint', 1 }, { 'ammo_box_varmint_tranquilizer', 5 },
            { 'weapon_kit_camera', 1 }, { 'weapon_kit_binoculars', 1 }, { 'kit_amostra', 1 }, { 'frasco_vazio', 5 },
            { 'mapa_lendarios', 1 }, { 'pagina_rasgada', 1 }, { 'tonico_reanimador', 2 }, { 'feromonio_lendario', 1 },
        },
        card = {
            how = {
                { icon = 'eye',     text = { pt = 'Mire num animal com o Binóculo e segure alguns segundos para estudar. A Câmera registra a espécie.', en = 'Aim at an animal with the Binoculars and hold a few seconds to study it. The Camera records the species.' } },
                { icon = 'bolt',    text = { pt = 'Use a Varmint com munição tranquilizante: o animal dorme sem morrer.', en = 'Use the Varmint with tranquilizer ammo: the animal sleeps without dying.' } },
                { icon = 'box',     text = { pt = 'Use o Kit de Amostra: ele vai para o chão e, perto dele, aperte E no animal dormindo para coletar.', en = 'Use the Sample Kit: it goes on the ground and, near it, press E on the sleeping animal to collect.' } },
                { icon = 'feather', text = { pt = 'Aves dão pena em vez de amostra: depene a ave caída e prense a pena no livro.', en = 'Birds give a feather instead of a sample: pluck the fallen bird and press the feather in the book.' } },
                { icon = 'fish',    text = { pt = 'Peixes pescados com a vara e cavalos montados também entram no Bestiário Fauna.', en = 'Fish caught with the rod and horses you ride are logged in the Fauna Bestiary too.' } },
                { icon = 'map',     text = { pt = 'O Mapa de Lendários, a Página Rasgada e o Feromônio ajudam a encontrar os animais lendários.', en = 'The Legendary Map, the Torn Page and the Pheromone help you find the legendary animals.' } },
                { icon = 'heart',   text = { pt = 'O Tônico Reanimador acorda um animal que caiu: use logo depois, antes que seja tarde.', en = 'The Reviving Tonic wakes up an animal that went down: use it right away, before it is too late.' } },
            },
            keys = {
                { key = '/fauna', text = { pt = 'Abre o Bestiário Fauna', en = 'Opens the Fauna Bestiary' } },
                { key = 'E', text = { pt = 'Coletar / interagir', en = 'Collect / interact' } },
                { key = 'TAB', text = { pt = 'Roda de armas (binóculo, câmera, varmint)', en = 'Weapon wheel (binoculars, camera, varmint)' } },
            },
            tip = { pt = 'Quanto mais espécies você registra, mais o seu nível na fauna sobe.', en = 'The more species you log, the higher your fauna level.' },
        },
    },
    -- ------------------------------------------------------------- FLORA (Garden-Flora)
    {
        id = 'flora', type = 'kit', icon = 'leaf',
        title = { pt = 'Kit da Flora', en = 'Flora Kit' },
        desc  = { pt = 'Estude, colha e prense plantas para completar o seu Bestiário Flora.', en = 'Study, harvest and press plants to fill your Flora Bestiary.' },
        items = {
            { 'bestiario_flora', 1 }, { 'bolsa_naturalista', 1 }, { 'lupa_campo', 1 }, { 'tesoura_poda', 1 }, { 'pagina_herbario', 1 },
        },
        card = {
            how = {
                { icon = 'eye',      text = { pt = 'Olhe para uma planta com a Lupa de Campo na bolsa e aperte E para estudá-la.', en = 'Look at a plant with the Field Lens in your bag and press E to study it.' } },
                { icon = 'scissors', text = { pt = 'Com a Tesoura de Poda, aperte E nas plantas e nos arbustos do mapa para colher.', en = 'With the Pruning Shears, press E on plants and map bushes to harvest.' } },
                { icon = 'book',     text = { pt = 'No Bestiário Flora, abra a ficha da planta e prense uma erva no herbário.', en = 'In the Flora Bestiary, open the plant sheet and press a herb in the herbarium.' } },
                { icon = 'box',      text = { pt = 'A Bolsa de Naturalista é um baú no item: guarda as ervas e cresce com o seu nível.', en = 'The Naturalist Satchel is a stash inside the item: it holds your herbs and grows with your level.' } },
                { icon = 'page',     text = { pt = 'A Página do Herbário revela onde e quando nasce uma planta rara (orquídeas!).', en = 'The Herbarium Page reveals where and when a rare plant grows (orchids!).' } },
            },
            keys = {
                { key = '/flora', text = { pt = 'Abre o Bestiário Flora', en = 'Opens the Flora Bestiary' } },
                { key = 'E', text = { pt = 'Estudar / colher', en = 'Study / harvest' } },
            },
            tip = { pt = 'As ervas colhidas valem dinheiro com a Madame Gardenia e viram perfume e moonshine.', en = 'Harvested herbs sell to Madame Gardenia and turn into perfume and moonshine.' },
        },
    },
    -- -------------------------------------------------------------- PERFUMISTA
    {
        id = 'perfumista', type = 'kit', icon = 'flask',
        title = { pt = 'Kit do Perfumista', en = "Perfumer's Kit" },
        desc  = { pt = 'Ervas, álcool e frascos para criar o seu primeiro perfume.', en = 'Herbs, alcohol and bottles to make your first perfume.' },
        items = {
            -- iniciais: caderno, álcool (1 por perfume), 5 frascos e papel para folhetos
            { 'gperf_caderno', 1 }, { 'gperf_alcool', 5 }, { 'gperf_frasco_imperatriz_cristal', 5 }, { 'gperf_papel', 2 },
            -- ervas para a receita inicial "Lavanda & Cedro" (todas de nível 1)
            { 'gperf_raw_bergamota', 6 }, { 'gperf_raw_hortela', 4 }, { 'gperf_raw_lavanda', 6 }, { 'gperf_raw_rosa', 4 }, { 'gperf_raw_cedro', 6 },
        },
        card = {
            how = {
                { icon = 'hammer', text = { pt = 'Na Prensa ou no Alambique da perfumaria, aperte E e extraia a essência das ervas.', en = 'At the perfumery Press or Still, press E and extract the essence from the herbs.' } },
                { icon = 'star',   text = { pt = 'Na mesa de Alquimia, combine as essências com o álcool para criar o acorde.', en = 'At the Alchemy Bench, blend the essences with alcohol to create the accord.' } },
                { icon = 'flask',  text = { pt = 'Engarrafe: segure ESPAÇO e solte na linha. Acertar a marca rende frascos extras.', en = 'Bottle it: hold SPACE and release on the line. Hitting the mark gives extra bottles.' } },
                { icon = 'feather', text = { pt = 'Use o perfume pelo inventário. Com o Papel você imprime um folheto para mostrar seus perfumes.', en = 'Use the perfume from the inventory. With Paper you print a leaflet to show off your perfumes.' } },
            },
            keys = {
                { key = 'E', text = { pt = 'Usar a estação', en = 'Use the station' } },
                { key = 'ESPAÇO', text = { pt = 'Engarrafar', en = 'Bottling' } },
                { key = { pt = 'Caderno', en = 'Notebook' }, text = { pt = 'Fórmulas e encomendas', en = 'Formulas and orders' } },
            },
            tip = { pt = 'Receita inicial "Lavanda & Cedro": 25% bergamota (topo), 40% lavanda (coração) e 35% cedro (fundo). Hortelã e rosa servem para variar. Mais ervas e frascos no Fornecedor.', en = 'Starter recipe "Lavender & Cedar": 25% bergamot (top), 40% lavender (heart) and 35% cedar (base). Mint and rose let you play with it. More herbs and bottles at the Supplier.' },
        },
    },
    -- --------------------------------------------------------------- PESCADOR
    {
        id = 'pescador', type = 'kit', icon = 'fish',
        title = { pt = 'Kit do Pescador', en = "Angler's Kit" },
        desc  = { pt = 'Vara e iscas para pescar nos rios e lagos.', en = 'Rod and bait to fish in rivers and lakes.' },
        items = { { 'weapon_fishingrod', 1 }, { 'p_baitworm01x', 5 }, { 'p_baitbread01x', 5 }, { 'p_finisdfishlure01x', 1 }, { 'p_finishedragonfly01x', 1 } },
        card = {
            how = {
                { icon = 'fish',  text = { pt = 'Equipe a vara pela roda de armas e use uma isca pelo inventário.', en = 'Equip the rod from the weapon wheel and use a bait from the inventory.' } },
                { icon = 'bolt',  text = { pt = 'Mire com o botão direito e lance com o esquerdo. Quando morder, puxe sem arrebentar a linha.', en = 'Aim with right click and cast with left click. When it bites, reel in without snapping the line.' } },
                { icon = 'star',  text = { pt = 'Venda os peixes nas lojas de pesca: o preço sai pelo peso.', en = 'Sell your fish at the fishing shops: the price goes by weight.' } },
            },
            keys = {
                { key = 'TAB', text = { pt = 'Roda de armas', en = 'Weapon wheel' } },
                { key = 'E', text = { pt = 'Loja de pesca', en = 'Fishing shop' } },
            },
            tip = { pt = 'Minhoca e pão servem em quase todo lugar. A isca Peixinho é para lagos e a Libélula para rios.', en = 'Worms and bread work almost anywhere. The Fish Lure is for lakes and the Dragonfly for rivers.' },
        },
    },
    -- ------------------------------------------------- FOLHETO: PAINEL CONVIDADO
    {
        id = 'convidado', type = 'guide', icon = 'shield',
        title = { pt = 'Painel do Convidado', en = 'Guest Panel' },
        desc  = { pt = 'Seu painel para se curar, viajar e voar pelo mapa.', en = 'Your panel to heal, travel and fly around the map.' },
        card = {
            how = {
                { icon = 'heart',   text = { pt = 'Curar: recupera a vida na hora.', en = 'Heal: restores your health instantly.' } },
                { icon = 'map',     text = { pt = 'Teleporte: escolha uma cidade ou um mapa da Garden na lista.', en = 'Teleport: pick a town or a Garden map from the list.' } },
                { icon = 'feather', text = { pt = 'Noclip: voe livre. A roda do mouse muda a velocidade.', en = 'Noclip: fly freely. The mouse wheel changes the speed.' } },
                { icon = 'chat',    text = { pt = '/me mostra um balão de ação em cima do seu personagem.', en = '/me shows an action balloon above your character.' } },
            },
            keys = {
                { key = 'F11', text = { pt = 'Abre o painel', en = 'Opens the panel' } },
                { key = '/convidado', text = { pt = 'Abre o painel', en = 'Opens the panel' } },
                { key = '/curar', text = { pt = 'Curar', en = 'Heal' } },
                { key = '/tpm', text = { pt = 'Vai até o marcador do mapa', en = 'Goes to the map waypoint' } },
                { key = '/me', text = { pt = 'Balão de ação', en = 'Action balloon' } },
            },
            tip = { pt = 'Marque um ponto no mapa e use /tpm para chegar lá na hora.', en = 'Set a waypoint on the map and use /tpm to get there instantly.' },
        },
    },
    -- ------------------------------------------------------- FOLHETO: PED EDITOR
    {
        id = 'pededitor', type = 'guide', icon = 'user',
        title = { pt = 'Garden Ped Editor', en = 'Garden Ped Editor' },
        desc  = { pt = 'O estúdio de personagens da Garden: roupas, rosto, corpo, expressões e poses.', en = 'The Garden character studio: clothes, face, body, expressions and poses.' },
        card = {
            about = {
                pt = 'Serve para montar e testar visuais de personagens e NPCs. Você troca de ped (mais de 2.000), veste roupas da loja do jogo ou de qualquer NPC, muda cores e texturas, ajusta rosto e corpo, testa expressões, jeitos de andar e animações, e salva o look para usar depois ou compartilhar com a equipe.',
                en = 'It is for building and testing character and NPC looks. You switch peds (over 2,000), wear clothes from the game store or from any NPC, change colors and textures, adjust face and body, try expressions, walk styles and animations, and save the look to reuse it or share it with the team.',
            },
            how = {
                { icon = 'map',    text = { pt = 'Ao abrir, você vai direto para o pedestal do estúdio. Ao fechar, continua no estúdio e pode andar pelo cenário.', en = 'When you open it you go straight to the studio pedestal. When you close it you stay in the studio and can walk around.' } },
                { icon = 'user',   text = { pt = 'Aba Peds: busque um ped por nome, categoria ou gênero e escolha o outfit. "Só a cabeça" deixa só a cabeça para você montar o corpo.', en = 'Peds tab: search a ped by name, category or gender and pick the outfit. "Head only" keeps just the head so you can build the body.' } },
                { icon = 'box',    text = { pt = 'Aba Roupas: use a Loja do jogo (lista ou setas ‹ ›) ou Roupas de NPC (escolha um NPC, ex.: cs_dutch, e vista as peças dele). Clique na peça e mexa na paleta e nos tints.', en = 'Clothes tab: use the game Store (list or ‹ › arrows) or NPC Clothes (pick an NPC, e.g. cs_dutch, and wear its pieces). Click a piece and play with the palette and tints.' } },
                { icon = 'star',   text = { pt = 'Aba Modelagem: tom de pele, rosto, corpo, peso, altura e cerca de 60 ajustes de rosto e corpo (mp_male / mp_female).', en = 'Shaping tab: skin tone, face, body, weight, height and about 60 face and body sliders (mp_male / mp_female).' } },
                { icon = 'chat',   text = { pt = 'Abas Expressões e Animações: feições do rosto, humores, jeitos de andar, emotes, cenários e animações livres (botão de parar).', en = 'Expressions and Animations tabs: face features, moods, walk styles, emotes, scenarios and free animations (stop button).' } },
                { icon = 'feather', text = { pt = 'Aba Look: veja as peças aplicadas, renomeie, oculte ou remova, salve o look no servidor e exporte (XML, Lua, JSON).', en = 'Look tab: see the applied pieces, rename, hide or remove them, save the look on the server and export it (XML, Lua, JSON).' } },
                { icon = 'camera', text = { pt = 'Botão da câmera: atalhos de rosto, tronco, pernas e pés, mais câmera livre. A barra de baixo tem despir, limpar sujeira, desfazer e modo screenshot.', en = 'Camera button: face, torso, legs and feet shortcuts, plus a free camera. The bottom bar has undress, clean dirt, undo and screenshot mode.' } },
            },
            keys = {
                { key = 'F7', text = { pt = 'Abre o Ped Editor', en = 'Opens the Ped Editor' } },
                { key = '/gardenped', text = { pt = 'Abre o Ped Editor', en = 'Opens the Ped Editor' } },
                { key = 'W A S D', text = { pt = 'Move a câmera', en = 'Moves the camera' } },
                { key = { pt = 'ESPAÇO / SHIFT', en = 'SPACE / SHIFT' }, text = { pt = 'Sobe / desce a câmera', en = 'Camera up / down' } },
                { key = 'Q / E', text = { pt = 'Zoom', en = 'Zoom' } },
                { key = { pt = 'Setas', en = 'Arrows' }, text = { pt = 'Giram a câmera', en = 'Rotate the camera' } },
                { key = 'H', text = { pt = 'Esconde a interface', en = 'Hides the interface' } },
                { key = 'Ctrl+Z / Ctrl+Y', text = { pt = 'Desfazer / refazer', en = 'Undo / redo' } },
                { key = 'ENTER', text = { pt = 'Volta ao editor depois de soltar o mouse', en = 'Back to the editor after freeing the mouse' } },
                { key = 'ESC', text = { pt = 'Fecha', en = 'Closes' } },
            },
            tip = { pt = 'Sua skin original fica guardada em Cena › Skin original: dá para voltar a ela a qualquer momento.', en = 'Your original skin is kept in Scene › Original skin: you can go back to it any time.' },
        },
    },
    -- ---------------------------------------------------------- FOLHETO: SPAWNER
    {
        id = 'spawner', type = 'guide', icon = 'box',
        title = { pt = 'Garden Spawner', en = 'Garden Spawner' },
        desc  = { pt = 'Editor de mapas dentro do jogo: coloque objetos, monte cenários e exporte.', en = 'In-game map editor: place objects, build sets and export them.' },
        card = {
            about = {
                pt = 'Serve para mobiliar e decorar o mundo. Você escolhe objetos num catálogo com prévia 3D, coloca com um fantasma que segue o mouse, move e gira com um gizmo igual ao do Blender, organiza em camadas e salva tudo como projeto. Depois dá para exportar para YMAP, MLO e outros formatos, ou gerar um recurso pronto que carrega o mapa sozinho.',
                en = 'It is for furnishing and decorating the world. You pick objects from a catalog with 3D preview, place them with a ghost that follows the mouse, move and rotate them with a Blender-style gizmo, organize them in layers and save it all as a project. Then you can export to YMAP, MLO and other formats, or generate a ready resource that loads the map by itself.',
            },
            how = {
                { icon = 'eye',    text = { pt = 'Câmera: segure o botão direito e mexa o mouse para olhar. Com ele apertado, W A S D voa e Q / E desce e sobe. F enquadra o que está selecionado.', en = 'Camera: hold right click and move the mouse to look. While holding it, W A S D flies and Q / E goes down and up. F frames the selection.' } },
                { icon = 'box',    text = { pt = 'Colocar: clique num modelo do Catálogo (passar o mouse mostra a prévia 3D). O fantasma segue o mouse: clique coloca, Shift + clique continua colocando, a roda gira e o botão direito sai.', en = 'Place: click a model in the Catalog (hovering shows the 3D preview). The ghost follows the mouse: click places, Shift + click keeps placing, the wheel rotates and right click exits.' } },
                { icon = 'hammer', text = { pt = 'Mover: clique seleciona e o gizmo aparece (setas movem num eixo, anéis giram). Ou aperte G para mover e R para girar, X / Y / Z trava no eixo e Enter confirma.', en = 'Move: click selects and the gizmo shows up (arrows move on an axis, rings rotate). Or press G to move and R to rotate, X / Y / Z locks the axis and Enter confirms.' } },
                { icon = 'star',   text = { pt = 'Ferramentas: alinhar, distribuir, espelhar, array em linha ou círculo, preencher área, kits e trocar modelo.', en = 'Tools: align, distribute, mirror, line or circle array, fill area, kits and swap model.' } },
                { icon = 'book',   text = { pt = 'Projetos: carregue os projetos da equipe para ver como foram montados (substituindo, juntando ou no mouse).', en = 'Projects: load the team projects to see how they were built (replacing, merging or on the mouse).' } },
                { icon = 'shield', text = { pt = 'Como convidado, você coloca até 40 objetos e só você vê. Salvar projetos, apagar e exportar arquivos fica com a equipe.', en = 'As a guest you place up to 40 objects and only you see them. Saving projects, deleting and exporting files is up to the team.' } },
            },
            keys = {
                { key = 'F6', text = { pt = 'Abre o Spawner', en = 'Opens the Spawner' } },
                { key = '/gspawner', text = { pt = 'Abre o Spawner', en = 'Opens the Spawner' } },
                { key = 'Shift+D', text = { pt = 'Duplicar e mover', en = 'Duplicate and move' } },
                { key = 'Del / X', text = { pt = 'Apagar', en = 'Delete' } },
                { key = 'Ctrl+Z / Ctrl+Y', text = { pt = 'Desfazer / refazer', en = 'Undo / redo' } },
                { key = 'Ctrl+C / Ctrl+V', text = { pt = 'Copiar e colar no mouse', en = 'Copy and paste on the mouse' } },
                { key = 'End', text = { pt = 'Joga no chão', en = 'Drops to the ground' } },
                { key = 'Ctrl+K', text = { pt = 'Busca rápida', en = 'Quick search' } },
                { key = 'I', text = { pt = 'Conta-gotas (copia um objeto do mapa)', en = 'Eyedropper (copies a map object)' } },
                { key = 'M', text = { pt = 'Medir', en = 'Measure' } },
                { key = 'H', text = { pt = 'Esconde a interface', en = 'Hides the interface' } },
            },
            tip = { pt = 'Ctrl liga e desliga o snap enquanto arrasta, e Shift dá precisão. Use camadas para separar partes do cenário.', en = 'Ctrl toggles snapping while dragging and Shift gives precision. Use layers to split parts of the set.' },
        },
    },
    -- --------------------------------------------------------- FOLHETO: ULTIMATE
    {
        id = 'ultimate', type = 'guide', icon = 'bolt',
        title = { pt = 'Garden Ultimate', en = 'Garden Ultimate' },
        desc  = { pt = 'A caixa de ferramentas do criador de RedM, tudo num painel só.', en = 'The RedM creator toolbox, all in one panel.' },
        card = {
            about = {
                pt = 'Serve para criar e testar coisas no mundo sem escrever código: pegar coordenadas, ver entidades, abrir portas, desenhar zonas, colocar props, NPCs, luzes, blips e partículas, testar timecycle, post FX, sons, animações, interiores, hora e clima. Quase toda aba gera o código pronto, e muitas criam um recurso pronto para colocar no servidor.',
                en = 'It is for creating and testing things in the world without writing code: grab coordinates, inspect entities, open doors, draw zones, place props, NPCs, lights, blips and particles, test timecycles, post FX, sounds, animations, interiors, time and weather. Almost every tab generates ready code, and many create a ready resource for the server.',
            },
            how = {
                { icon = 'compass', text = { pt = 'Abra o painel e escolha a aba da ferramenta. Ctrl+K busca em todas as abas e ★ guarda nos favoritos.', en = 'Open the panel and pick the tool tab. Ctrl+K searches every tab and ★ saves to favorites.' } },
                { icon = 'eye',     text = { pt = 'Modo mundo: ferramentas que agem no mundo soltam o mouse e mostram uma mira. Clique faz a ação e o botão direito desfaz.', en = 'World mode: tools that act on the world free the mouse and show a crosshair. Click does the action and right click undoes it.' } },
                { icon = 'hammer',  text = { pt = 'No modo mundo, a roda ajusta tamanho ou rotação e R troca o que a roda ajusta. ALT volta para o painel.', en = 'In world mode the wheel adjusts size or rotation and R switches what the wheel adjusts. ALT goes back to the panel.' } },
                { icon = 'map',     text = { pt = 'Zonas: desenhe polígono, quadrado ou círculo e escolha os efeitos (som, música, clima, mensagem, teleporte, zona segura...). Ele gera o script completo.', en = 'Zones: draw a polygon, square or circle and pick the effects (sound, music, weather, message, teleport, safe zone...). It generates the full script.' } },
                { icon = 'page',    text = { pt = 'Código pronto: quase toda aba mostra o código do que você montou. Use Copiar para levar para o seu script.', en = 'Ready code: almost every tab shows the code for what you built. Use Copy to take it to your script.' } },
                { icon = 'shield',  text = { pt = 'Como convidado, você usa todas as ferramentas, mas salvar no mundo, apagar, gerar recurso e explosões ficam com a equipe.', en = 'As a guest you use every tool, but saving to the world, deleting, generating resources and explosions are up to the team.' } },
            },
            keys = {
                { key = 'F10', text = { pt = 'Abre o Ultimate', en = 'Opens Ultimate' } },
                { key = '/gultimate', text = { pt = 'Abre o Ultimate', en = 'Opens Ultimate' } },
                { key = '/gu_waypoint', text = { pt = 'Liga / desliga o waypoint 3D', en = 'Toggles the 3D waypoint' } },
                { key = 'Ctrl+K', text = { pt = 'Busca global', en = 'Global search' } },
                { key = 'R', text = { pt = 'Troca o ajuste da roda (modo mundo)', en = 'Switches the wheel adjustment (world mode)' } },
                { key = 'SHIFT / CTRL', text = { pt = 'Ajuste grosso / fino', en = 'Coarse / fine adjustment' } },
                { key = 'ALT', text = { pt = 'Volta para o painel', en = 'Back to the panel' } },
                { key = 'ESC', text = { pt = 'Fecha tudo', en = 'Closes everything' } },
            },
            tip = { pt = 'As dicas de cada ferramenta aparecem no topo da tela enquanto você usa o modo mundo.', en = 'Each tool shows its tips at the top of the screen while you are in world mode.' },
        },
    },
    -- --------------------------------------------------------- FOLHETO: PORTSHIP
    {
        id = 'portship', type = 'kit', icon = 'ship',
        items = { { 'kit_conserto_portship', 2 }, { 'combustivel_portship', 2 } },
        title = { pt = 'Garden Portship', en = 'Garden Portship' },
        desc  = { pt = 'O barco-balão voador da Garden: chame, pilote e leve passageiros.', en = 'The Garden flying balloon ship: call it, fly it and carry passengers.' },
        card = {
            about = {
                pt = 'Serve para viajar pelo mapa voando. Você chama o Portship, ele chega voando e pousa ao seu lado. Você sobe pela escada, assume o leme e pilota, podendo convidar outros jogadores para voar junto. Ele gasta combustível e o casco sofre dano com batidas, então cuide dele.',
                en = 'It is for traveling across the map by air. You call the Portship, it flies in and lands next to you. You climb the ladder, take the helm and fly it, and can invite other players along. It burns fuel and the hull takes damage from crashes, so take care of it.',
            },
            how = {
                { icon = 'ship',   text = { pt = 'Use /portship: ele vem voando e pousa ao seu lado. Suba pela escada de corda e aperte E no leme para pilotar.', en = 'Use /portship: it flies in and lands next to you. Climb the rope ladder and press E at the helm to fly.' } },
                { icon = 'compass', text = { pt = 'No ar: W / S frente e ré, A / D gira, ESPAÇO sobe, CTRL desce, SHIFT turbo. X faz ele pairar parado no ar.', en = 'In the air: W / S forward and back, A / D turn, SPACE climbs, CTRL descends, SHIFT boost. X makes it hover in place.' } },
                { icon = 'user',   text = { pt = 'Aperte G para convidar quem está perto. Os passageiros descem com /portshipsair.', en = 'Press G to invite nearby players. Passengers get off with /portshipsair.' } },
                { icon = 'map',    text = { pt = 'Para pousar, desça até o chão e aperte E: ele estaciona e você sai ao lado da escada. /portshipfim guarda o Portship.', en = 'To land, go down to the ground and press E: it parks and you get off next to the ladder. /portshipfim stores the Portship.' } },
                { icon = 'flask',  text = { pt = 'Combustível: use o combustível no inventário (o galão vai para a mão), suba no deck e segure ALT no bocal azul: +50% no tanque.', en = 'Fuel: use the fuel in your inventory (the can goes to your hand), get on the deck and hold ALT at the blue inlet: +50% tank.' } },
                { icon = 'shield', text = { pt = 'Casco: batidas tiram vida. Com o Portship parado, use o Kit de Conserto a bordo: +50% no casco. Em 0% ele explode.', en = 'Hull: crashes take health. With the Portship stopped, use the Repair Kit on board: +50% hull. At 0% it explodes.' } },
            },
            keys = {
                { key = '/portship', text = { pt = 'Chama o Portship', en = 'Calls the Portship' } },
                { key = '/portshipfim', text = { pt = 'Guarda o Portship', en = 'Stores the Portship' } },
                { key = '/portshipsair', text = { pt = 'Passageiro desce', en = 'Passenger gets off' } },
                { key = 'E', text = { pt = 'Leme / estacionar', en = 'Helm / park' } },
                { key = 'W / S', text = { pt = 'Frente / ré', en = 'Forward / back' } },
                { key = 'A / D', text = { pt = 'Girar', en = 'Turn' } },
                { key = { pt = 'ESPAÇO / CTRL', en = 'SPACE / CTRL' }, text = { pt = 'Subir / descer', en = 'Climb / descend' } },
                { key = 'SHIFT', text = { pt = 'Turbo', en = 'Boost' } },
                { key = 'G', text = { pt = 'Convidar', en = 'Invite' } },
                { key = 'X', text = { pt = 'Pairar / retomar', en = 'Hover / resume' } },
                { key = 'V', text = { pt = 'Câmera afastada', en = 'Far camera' } },
                { key = 'ALT', text = { pt = 'Abastecer / inspecionar', en = 'Refuel / inspect' } },
            },
            tip = { pt = 'Só dá para chamar o Portship a cada 30 minutos. Na tempestade ele fica mais lento e gasta mais combustível.', en = 'You can only call the Portship every 30 minutes. In storms it is slower and burns more fuel.' },
        },
    },
-- ----------------------------------------------------------- FOLHETO: POSES
    {
        id = 'poses', type = 'guide', icon = 'user',
        title = { pt = 'Garden Poses', en = 'Garden Poses' },
        desc  = { pt = 'Animações para o seu roleplay e um jeito novo de sentar: com fantasma.', en = 'Animations for your roleplay and a new way to sit: with a ghost.' },
        card = {
            about = {
                pt = 'Serve para dar vida ao seu personagem: leque, guarda-chuva, café, chá, música, gestos, reações, danças e poses. Na aba Sentar, um fantasma transparente do seu personagem mostra como a pose fica no lugar que você aponta. Em cadeiras, bancos, sofás e camas ele encaixa sozinho. Confirmou, o personagem anda até lá e senta.',
                en = 'It brings your character to life: hand fan, umbrella, coffee, tea, music, gestures, reactions, dances and poses. In the Sit tab, a see-through ghost of your character shows how the pose looks where you aim. On chairs, benches, sofas and beds it snaps by itself. Confirm and your character walks there and sits.',
            },
            how = {
                { icon = 'user',  text = { pt = 'Abra o painel (F3), escolha a categoria e clique na animação. X para.', en = 'Open the panel (F3), pick a category and click the animation. X stops it.' } },
                { icon = 'eye',   text = { pt = 'Aba Sentar: escolha a pose e aponte. O fantasma mostra o resultado. E senta, a roda do mouse gira, as setas ajustam a altura e trocam a pose.', en = 'Sit tab: pick the pose and aim. The ghost shows the result. E sits, the mouse wheel rotates, the arrows adjust height and switch the pose.' } },
                { icon = 'star',  text = { pt = 'Toque na estrela para favoritar. Os 8 primeiros favoritos vão para a roda rápida (F4).', en = 'Tap the star to favorite. The first 8 favorites go to the quick wheel (F4).' } },
                { icon = 'map',   text = { pt = 'Teste no Banco de teste da estação de Valentine (blip no mapa): chegue perto e aperte E.', en = 'Try the Test bench at Valentine station (blip on the map): get close and press E.' } },
                { icon = 'chat',  text = { pt = 'Prefere digitar? /e leque, /e cafe, /e acenar... /e c para.', en = 'Prefer typing? /e leque, /e cafe, /e acenar... /e c stops.' } },
            },
            keys = {
                { key = 'F3', text = { pt = 'Painel de animações', en = 'Animation panel' } },
                { key = 'F4', text = { pt = 'Roda rápida', en = 'Quick wheel' } },
                { key = 'X', text = { pt = 'Parar / levantar', en = 'Stop / stand up' } },
                { key = '/sentar', text = { pt = 'Abre a aba Sentar', en = 'Opens the Sit tab' } },
                { key = '/e', text = { pt = 'Animação pelo chat', en = 'Animation by chat' } },
            },
            tip = { pt = 'Na roda rápida, segure F4, passe o mouse na animação e solte a tecla.', en = 'On the quick wheel, hold F4, hover the animation and release the key.' },
        },
    },
-- ---------------------------------------------------------- FOLHETO: ANIMLAB
    {
        id = 'animlab', type = 'guide', icon = 'star',
        title = { pt = 'Garden AnimLab', en = 'Garden AnimLab' },
        desc  = { pt = 'Laboratório de animações: ache, misture e teste animações com itens na mão.', en = 'Animation lab: find, mix and test animations with props in hand.' },
        card = {
            about = {
                pt = 'Serve para achar e testar qualquer animação do jogo. A biblioteca é separada por categorias (animações, cenários e emotes), com busca e favoritos. Dá para misturar a parte de cima e a de baixo do corpo e o rosto, colocar itens na mão e ajustar a posição deles com um gizmo, e gerar o código pronto para usar nos scripts.',
                en = 'It is for finding and testing any animation in the game. The library is split into categories (animations, scenarios and emotes), with search and favorites. You can mix upper body, lower body and face, put props in your hands and adjust them with a gizmo, and generate ready-to-use code for scripts.',
            },
            how = {
                { icon = 'eye',    text = { pt = 'Abra o painel (F5), escolha a categoria ou busque pelo nome e clique para tocar.', en = 'Open the panel (F5), pick a category or search by name and click to play.' } },
                { icon = 'star',   text = { pt = 'Toque na estrela para favoritar e achar rápido depois.', en = 'Tap the star to favorite it and find it fast later.' } },
                { icon = 'user',   text = { pt = 'Mixer: uma animação da cintura para cima, outra para baixo e uma expressão no rosto, juntas.', en = 'Mixer: one animation from the waist up, another for the legs and a face expression, together.' } },
                { icon = 'box',    text = { pt = 'Itens na mão: escolha o objeto e ajuste com o gizmo (setas movem, anéis giram).', en = 'Props in hand: pick the object and adjust it with the gizmo (arrows move, rings rotate).' } },
                { icon = 'camera', text = { pt = 'Câmera de estúdio: arraste para girar, roda do mouse para zoom. F ou clique na rodinha abre a câmera livre.', en = 'Studio camera: drag to rotate, mouse wheel to zoom. F or a wheel click opens the free camera.' } },
            },
            keys = {
                { key = 'F5', text = { pt = 'Abre o AnimLab', en = 'Opens AnimLab' } },
                { key = '/animlab', text = { pt = 'Abre o AnimLab', en = 'Opens AnimLab' } },
                { key = '/animlab_parar', text = { pt = 'Para tudo e tira os itens', en = 'Stops everything and removes props' } },
            },
            tip = { pt = 'Travou numa animação? Use /animlab_parar e o personagem volta ao normal.', en = 'Stuck in an animation? Use /animlab_parar and your character goes back to normal.' },
        },
    },
-- ---------------------------------------------------------- FOLHETO: FOTO
    {
        id = 'foto', type = 'guide', icon = 'camera',
        title = { pt = 'Garden Foto', en = 'Garden Photo' },
        desc  = { pt = 'Modo Foto e câmera cinematográfica: câmera livre, lentes, filtros e bordas de cinema.', en = 'Photo mode and cinematic camera: free camera, lenses, filters and cinema bars.' },
        card = {
            about = {
                pt = 'Serve para tirar fotos e gravar cenas com cara de cinema. A câmera solta do personagem, voa livre ou orbita em volta dele, com lentes reais, inclinação, profundidade de campo, filtros do jogo, gradações de cor, vinheta, grão, molduras e bordas de cinema. Também dá para mudar a hora e o clima só para você, fazer poses e expressões e acender luzes de estúdio.',
                en = 'It is for taking photos and filming scenes that look like cinema. The camera leaves your character and flies freely or orbits around it, with real lenses, roll, depth of field, game filters, color grades, vignette, grain, frames and cinema bars. You can also change time and weather just for you, strike poses and expressions and turn on studio lights.',
            },
            how = {
                { icon = 'camera',  text = { pt = 'Use /foto para abrir com o painel ou /freecam para só a câmera (TAB mostra o painel).', en = 'Use /foto to open with the panel or /freecam for the camera only (TAB shows the panel).' } },
                { icon = 'feather', text = { pt = 'W A S D movem, E e Q sobem e descem, ↑ ↓ mudam a velocidade. V troca entre livre e orbitar.', en = 'W A S D move, E and Q go up and down, ↑ ↓ change speed. V switches between free and orbit.' } },
                { icon = 'eye',     text = { pt = 'Modo cinema: B liga as bordas de cinema, ← → trocam o filtro e H deixa a tela limpa para gravar.', en = 'Cinema mode: B turns on the cinema bars, ← → switch the filter and H clears the screen for recording.' } },
                { icon = 'star',    text = { pt = 'ENTER ou clique tira a foto. Os visuais ficam salvos para usar de novo.', en = 'ENTER or a click takes the photo. Your looks are saved to use again.' } },
            },
            keys = {
                { key = '/foto', text = { pt = 'Modo Foto com painel', en = 'Photo mode with panel' } },
                { key = '/freecam', text = { pt = 'Só a câmera', en = 'Camera only' } },
                { key = 'B', text = { pt = 'Bordas de cinema', en = 'Cinema bars' } },
                { key = 'H', text = { pt = 'Tela limpa', en = 'Clean screen' } },
                { key = 'G', text = { pt = 'Grade', en = 'Guides' } },
                { key = 'Z / C', text = { pt = 'Inclina a câmera (R zera)', en = 'Roll the camera (R resets)' } },
                { key = 'BACKSPACE', text = { pt = 'Sai', en = 'Exits' } },
            },
            tip = { pt = 'Para gravar uma cena, use o modo orbitar (V), ligue as bordas (B) e esconda tudo (H).', en = 'To film a scene, use orbit mode (V), turn on the bars (B) and hide everything (H).' },
        },
    },
-- ---------------------------------------------------------- KIT: CORREIO
    {
        id = 'correio', type = 'kit', icon = 'feather',
        title = { pt = 'Garden Correio', en = 'Garden Post' },
        desc  = { pt = 'Cartas lacradas, telegramas, encomendas e um pombo-correio para começar.', en = 'Sealed letters, telegrams, parcels and a carrier pigeon to get started.' },
        items = { { 'gco_pombo', 1 }, { 'gco_racao_pombo', 5 } },
        card = {
            about = {
                pt = 'O correio da época: você escreve no papel (simples, fino, pergaminho ou perfumado), escolhe a cor do lacre de cera e manda para a Caixa Postal de alguém. A carta viaja um tempo entre as agências e chega como item na bolsa: dá para guardar, entregar em mãos ou rasgar. Cuidado: um ladrão pode roubar e ler suas cartas.',
                en = 'The post of the era: you write on paper (plain, fine, parchment or scented), pick the wax seal color and send it to someone\'s P.O. Box. The letter travels a while between offices and arrives as an item in your bag: keep it, hand it over or tear it. Careful: a thief can steal and read your letters.',
            },
            how = {
                { icon = 'key',     text = { pt = 'Você tem uma Caixa Postal (ex.: VL-4821). Use /caixapostal para ver o código, a agenda de contatos e o que está a caminho.', en = 'You have a P.O. Box (e.g. VL-4821). Use /caixapostal to see your code, address book and what is on the way.' } },
                { icon = 'feather', text = { pt = 'Cada serviço tem o seu balcão, todos na estação de Valentine para testar: Cartas, Telégrafo, Encomendas, Pombos, Mural e Posto do Carteiro.', en = 'Each service has its own counter, all at Valentine station to try: Letters, Telegraph, Parcels, Pigeons, Board and Mail Carrier Post.' } },
                { icon = 'page',    text = { pt = 'Chegou algo? Aba Retirar do balcão certo. A carta vai para a bolsa; use o item para ler e quebrar o lacre.', en = 'Got mail? Pick up tab at the right counter. The letter goes to your bag; use the item to read it and break the seal.' } },
                { icon = 'chat',    text = { pt = 'Pombo-correio: adicione a pessoa na agenda, vá ao ar livre e use o pombo. Ele voa até ela e pousa ao lado. Cada voo gasta 1 ração.', en = 'Carrier pigeon: add the person to your address book, go outdoors and use the pigeon. It flies to them and lands nearby. Each flight uses 1 feed.' } },
                { icon = 'box',     text = { pt = 'Carteiro: no Posto do Carteiro, pegue um malote e siga o GPS. Entregue em cada parada com E e receba no final.', en = 'Mail carrier: at the Mail Carrier Post, take a mailbag and follow the GPS. Deliver at each stop with E and get paid at the end.' } },
                { icon = 'map',     text = { pt = 'Mural da cidade: pregue anúncios de venda, procura-se e eventos por alguns dias.', en = 'Town board: pin notices for sales, wanted posts and events for a few days.' } },
            },
            keys = {
                { key = 'E', text = { pt = 'Usar o balcão', en = 'Use the counter' } },
                { key = '/caixapostal', text = { pt = 'Código, agenda e saldo', en = 'Code, address book and balance' } },
                { key = '/largarmalote', text = { pt = 'Larga o malote do carteiro', en = 'Drops the mailbag' } },
            },
            tip = { pt = 'Escreva para alguém agora: pegue o código de um amigo e mande o pombo. Carta registrada avisa quando ela for aberta.', en = 'Write to someone now: get a friend\'s code and send the pigeon. A registered letter tells you when it is opened.' },
        },
    },
}
