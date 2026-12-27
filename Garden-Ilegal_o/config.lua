Config = {}

-- ============================================================================
--  Garden Ilegal · o submundo
--  Furto (mãos leves), arrombamento de cofres, espionagem, contrabando,
--  grupos (quadrilhas, redes de espiões, agências de investigação),
--  cenas de crime com PISTAS para investigar, receptador com preço do dia
--  e escada portátil para subir em telhados e sacadas.
--  Tudo que é lugar se cadastra no jogo com /ilegal (fica no banco).
-- ============================================================================

Config.Language = 'pt'                       -- 'pt' ou 'en' (cada jogador troca no botão PT/EN)

-- Quem administra (/ilegal): grupos, ace e jobs (grau mínimo)
Config.AdminCommand = 'ilegal'
Config.AdminAce     = 'gardenilegal.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

Config.GroupCommand = 'grupo'                -- /grupo abre o painel do seu grupo em qualquer lugar

-- Jobs da lei: recebem os alertas de testemunhas (área aproximada no mapa)
Config.LawJobs = { 'delegacia', 'sheriff', 'police', 'marshal', 'xerife', 'policia', 'tester' }

-- ----------------------------------------------------------------------------
--  Testemunhas e alertas (pronto para o sistema de polícia)
--  NPCs que VEEM o crime (perto e com visão livre) aumentam a chance de alerta.
--  Todo alerta dispara o evento de servidor abaixo, com os dados do crime,
--  para outro script (ex.: o sistema de polícia) receber:
--    AddEventHandler('garden-ilegal:alert', function(a) ... end)
--    a = { id, kind, label, x, y, z (área aproximada), exact = {x,y,z}, region, time,
--          witnesses, suspect = { cloth, masked, group }, culprit (cid, só servidor) }
--  exports['Garden-Ilegal']:GetAlerts() devolve os últimos alertas.
-- ----------------------------------------------------------------------------
Config.Police = {
    Event        = 'garden-ilegal:alert',   -- evento de servidor para o sistema de polícia
    Builtin      = true,                    -- também avisa os jobs de Config.LawJobs (blip + mensagem)
    Radius       = 80.0,                    -- tamanho da área no mapa
    Offset       = 35,                      -- quanto a área sai do ponto exato (m)
    Keep         = 50,                      -- quantos alertas ficam guardados
}
-- ----------------------------------------------------------------------------
--  POLÍCIA NPC (28/11) · enquanto a cidade não tem polícia de jogador
--  Todo crime que chama a lei faz sair uma patrulha da delegacia atrás de quem cometeu.
--  Eles correm até o lugar, caçam a pessoa e atiram. Passou o tempo, somem (a pessoa despistou).
--  /policia_npc_local (staff): marca onde você está como o ponto de saída (fica gravado e vale mais que Station).
--  /policia_npc_teste chama em você · /policia_npc_fim encerra.
-- ----------------------------------------------------------------------------
Config.NpcPolice = {
    Enabled        = true,
    OnlyWithoutLaw = false,     -- true = só sai se NÃO houver jogador da lei em serviço (quando a polícia de verdade existir)
    Count          = 3,         -- quantos policiais
    Seconds        = 300,       -- tempo para despistar (5 min); depois eles somem
    Station        = { x = 2507.6, y = -1309.0, z = 48.95, h = 180.0 },   -- frente da delegacia de Saint Denis (ajuste com /policia_npc_local)
    MaxTravel      = 140.0,     -- crime mais longe que isso da delegacia: eles já chegam por perto, vindo do lado dela
    FarSpawn       = 110.0,     -- nesse caso, a que distância da pessoa eles aparecem
    SeeDist        = 45.0,      -- até aqui, com visão livre, eles enxergam a pessoa e atiram
    MemorySecs     = 12,        -- depois de perder de vista, ainda correm atrás por esse tempo
    WanderRadius   = 22.0,      -- raio em que ficam rodando no último lugar visto
    ResearchSecs   = 25,        -- de quanto em quanto tempo voltam a procurar
    TrackDist      = 260.0,     -- só voltam a achar a pista se a pessoa estiver até essa distância do último lugar visto
    Accuracy       = 22,        -- pontaria (0 a 100)
    Weapon         = 'WEAPON_REVOLVER_CATTLEMAN',
    Models         = { 'S_M_M_AmbientSDPolice_01', 'S_M_M_DispatchPolice_01' },
    Commands       = { set = 'policia_npc_local', test = 'policia_npc_teste', stop = 'policia_npc_fim', send = 'policia_npc' },   -- send: /policia_npc <id>
    -- Sorteio de quando a patrulha sai: cada pessoa recebe um número secreto entre Min e Max. Cada crime conta 1;
    -- chegou no número, a patrulha sai e sorteia outro. Pode ser no 1º crime ou só no 10º.
    Heat = {
        Enabled       = true,
        Min           = 1,
        Max           = 10,
        ForgetMinutes = 0,      -- 0 = a contagem não zera sozinha (só no reinício do servidor); ex.: 60 = zera após 1 h sem crime
        SameCrimeMs   = 4000,
    },
    -- Várias caçadas ao mesmo tempo (uma por pessoa). Cuidado com peso: cada caçada cheia são 5 NPCs de rede.
    ShareDist = 60.0,       -- crime a até essa distância de quem JÁ é caçado: entra na mesma patrulha (nenhum NPC novo)
    MaxChases = 10,         -- teto de caçadas ao mesmo tempo no servidor; acima disso o crime novo fica sem patrulha
    Scale = {               -- com muitas caçadas ativas, as novas saem menores
        { Chases = 3, Cops = 2, Dogs = 1 },   -- já tem 3 ou mais: 2 policiais e 1 cão
        { Chases = 6, Cops = 2, Dogs = 0 },   -- já tem 6 ou mais: 2 policiais, sem cão
    },
    Leash = 200.0,          -- NPC mais longe que isso da pessoa volta para perto dela (fora da vista)
    -- Um dos policiais nasce em cima de um telhado perto da pessoa e vigia de lá (para quem foge pelos telhados)
    Roof = {
        Enabled   = true,
        MinDist   = 22.0,   -- distância mínima da pessoa
        MaxDist   = 45.0,   -- distância máxima
        MinHeight = 3.5,    -- altura mínima acima da rua para contar como telhado
        See       = 70.0,   -- de cima ele enxerga mais longe
        MoveSecs  = 40,     -- se a pessoa foi para longe, ele troca de telhado de tanto em tanto tempo
    },
    -- Derrubou todos os policiais: chega reforço e o tempo RECOMEÇA com este valor (fugir compensa, brigar não)
    Reinforce = {
        Enabled  = true,
        Seconds  = 360,     -- 6 minutos
        Count    = 3,       -- quantos policiais no reforço
        MaxWaves = 0,       -- 0 = sem limite de reforços
    },
    -- Bolinha no mapa: fica ligada o tempo todo, até a patrulha sumir
    Blip = { Style = 'BLIP_STYLE_ENEMY', Sprite = '', Color = '' },
    -- Cães farejadores: NÃO atacam. Sentem o cheiro, correm até a pessoa e latem perto dela, mostrando onde ela está.
    Dogs = {
        Enabled      = true,
        Count        = 2,
        Models       = { 'A_C_DogBloodhound_01', 'A_C_DogHound_01', 'A_C_DogAmericanFoxhound_01' },   -- usa o primeiro que existir
        SniffDist    = 150.0,   -- o cão só pega o rastro se algum ponto dele estiver até essa distância
        ScentSecs    = 75,      -- quanto tempo o cheiro fica no chão; abriu mais vantagem que isso, o rastro some
        Speed        = 2.4,     -- velocidade seguindo o rastro (3.0 = corrida cheia)
        SniffMs      = 2500,    -- de vez em quando ele para esse tempo cheirando o chão
        SniffScenario = 'WORLD_ANIMAL_DOG_SNIFFING_GROUND',
        PointDist    = 10.0,    -- a essa distância da pessoa ele "aponta": a patrulha passa a saber onde ela está
        KeepDist     = 4.0,     -- para a essa distância e fica latindo
        BarkScenario = 'WORLD_ANIMAL_DOG_BARKING_UP',
    },
}

Config.Witness = {
    Dist          = 25.0,   -- NPCs até essa distância e com visão livre viram testemunhas
    PerWitness    = 15,     -- +% de chance de alerta por testemunha
    SuccessChance = 8,      -- % por testemunha de chamar a lei mesmo quando o furto dá certo
    Flee          = true,   -- a testemunha mais perto sai correndo (indo "contar")
}

Config.MoneyType  = 'cash'
Config.MoneyLabel = '$'
Config.ImagePath  = GardenImagePath or 'nui://rsg-inventory/html/images/'
Config.RegisterItems = true                  -- cria sozinho os itens que ainda não existem no rsg-core

-- Teclas (só nos modos de colocar / minijogos; no mundo é o ALT do Garden-UI)
Config.Keys = {
    Place  = 0x07CE1E61, PlaceLabel  = 'LMB',   -- clique esquerdo: confirmar
    Cancel = 0xF84FA74F, CancelLabel = 'RMB',   -- clique direito: cancelar
    Interact = 0x8AAA0AD4, InteractLabel = 'ALT', -- sem Garden-UI, esta tecla abre direto
}
Config.InteractDist = 2.0

-- ----------------------------------------------------------------------------
--  Itens (criados sozinhos no rsg-core). Preço de compra/venda e estoque
--  ficam no painel /ilegal → Itens (lá também dá pra criar itens novos).
--  cat: ferramenta | saque | prova
--  buy  = preço na loja do receptador (0 = não vende)   sell = quanto o receptador paga
--  level = nível de reputação para comprar
-- ----------------------------------------------------------------------------
Config.Items = {
    -- ferramentas
    { name = 'gil_gazua',    cat = 'ferramenta', image = 'gil_gazua.png', weight = 100, buy = 4.00, sell = 1.00, level = 1, useable = true,
      label = { pt = 'Gazua', en = 'Lockpick' }, desc = { pt = 'Abre cofres (ALT no cofre) e portas trancadas da cidade. Pode quebrar.', en = 'Opens strongboxes (ALT at it) and Garden-Chaves locked doors. It can break.' } },
    { name = 'gil_canivete', cat = 'ferramenta', image = 'gil_canivete.png', weight = 150, buy = 3.00, sell = 0.80, level = 1,
      label = { pt = 'pé de cabra', en = 'Crowbar' }, desc = { pt = 'Arranca pregos e alfinetes: tira anúncios do mural.', en = 'Pries out nails and pins: tears notices off the board.' } },
    { name = 'gil_luvas',    cat = 'ferramenta', image = 'gil_luvas.png', weight = 80, buy = 6.00, sell = 1.50, level = 1, useable = true,
      label = { pt = 'Luvas pretas', en = 'Black gloves' }, desc = { pt = 'Use para ligar as mãos leves: segure ALT perto de alguém para furtar. Deixam menos pistas.', en = 'Use to turn on light fingers: hold ALT near someone to pickpocket. Leave fewer clues.' } },
    { name = 'gil_escada',   cat = 'ferramenta', image = 'gil_escada.png', weight = 2500, buy = 12.00, sell = 3.00, level = 2, useable = true,
      label = { pt = 'Escada dobrável pequena', en = 'Small folding ladder' }, desc = { pt = 'Um lance de escada. Use para encostar na parede e subir em sacadas e telhados baixos.', en = 'One ladder section. Lean it on a wall to reach balconies and low roofs.' } },
    -- 29/11: média = 2 lances encaixados · grande = 3 lances (mesmo ícone)
    { name = 'gil_escada_media', cat = 'ferramenta', image = 'gil_escada.png', weight = 4500, buy = 22.00, sell = 5.50, level = 2, useable = true,
      label = { pt = 'Escada dobrável média', en = 'Medium folding ladder' }, desc = { pt = 'Dois lances de escada encaixados. Alcança o segundo andar.', en = 'Two ladder sections joined together. Reaches the second floor.' } },
    { name = 'gil_escada_grande', cat = 'ferramenta', image = 'gil_escada.png', weight = 6500, buy = 32.00, sell = 8.00, level = 3, useable = true,
      label = { pt = 'Escada dobrável grande', en = 'Large folding ladder' }, desc = { pt = 'Três lances de escada encaixados. Para os telhados mais altos.', en = 'Three ladder sections joined together. For the tallest roofs.' } },
    { name = 'gil_extrato',  cat = 'ferramenta', image = 'gil_extrato.png', weight = 60, buy = 45.00, sell = 10.00, level = 3,
      label = { pt = 'Extrato de Meia-Noite', en = 'Midnight Extract' }, desc = { pt = 'Frasquinho escuro, sem rótulo. Perfumistas e cozinheiros de mão fina sabem o que fazer com ele.', en = 'A small dark vial, no label. Fine-handed perfumers and cooks know what to do with it.' } },
    { name = 'gil_molde_cera', cat = 'ferramenta', image = 'gil_molde_cera.png', weight = 80, buy = 18.00, sell = 3.00, level = 2, useable = true,
      label = { pt = 'Molde de Cera', en = 'Wax Mould' }, desc = { pt = 'Use com uma chave na bolsa para tirar a impressão dela. Depois use o molde marcado para fundir uma cópia que nenhum chaveiro registra.', en = 'Use it with a key in your bag to take its imprint. Then use the marked mould to cast a copy no locksmith records.' } },
    { name = 'gil_laudo_falso', cat = 'ferramenta', image = 'gil_laudo_falso.png', weight = 10, buy = 30.00, sell = 0, level = 3, useable = true,
      label = { pt = 'Formulário de Laudo', en = 'Report Form' }, desc = { pt = 'Papel timbrado da Central Médica, em branco. Use para preencher.', en = 'Blank Medical Center letterhead. Use it to fill it in.' } },
    { name = 'gil_tonico_negro', cat = 'ferramenta', image = 'consumable_potent_tonic.png', weight = 80, buy = 22.00, sell = 5.00, level = 3,
      label = { pt = 'Tônico Negro', en = 'Black Tonic' }, desc = { pt = 'Um tônico sem rótulo, vendido por fora da Central Médica.', en = 'An unlabelled tonic, sold outside the Medical Center.' } },
    { name = 'gil_fumaca', cat = 'ferramenta', image = 'gil_fumaca.png', weight = 150, buy = 0, sell = 4.00, level = 2, useable = true,
      label = { pt = 'Fumaça de Fuga', en = 'Escape Smoke' }, desc = { pt = 'Arremesse: onde cair sobe uma fumaça espessa por alguns segundos.', en = 'Throw it: thick smoke rises where it lands for a few seconds.' } },
    -- 28/11 · feitos só no laboratório clandestino (buy = 0: o receptador não vende, só compra)
    { name = 'gil_tonico_folego', cat = 'ferramenta', image = 'consumable_special_tonic.png', weight = 80, buy = 0, sell = 3.00, level = 2, useable = true,
      label = { pt = 'Tônico do Fôlego', en = 'Wind Tonic' }, desc = { pt = 'Beba: por um minuto você corre sem cansar.', en = 'Drink it: for one minute you run without tiring.' } },
    { name = 'gil_oleo_dedos', cat = 'ferramenta', image = 'consumable_hair_tonic.png', weight = 60, buy = 0, sell = 3.00, level = 2, useable = true,
      label = { pt = 'Óleo de Dedos', en = 'Finger Oil' }, desc = { pt = 'Passe nas mãos: os próximos furtos de bolso ficam mais fáceis.', en = 'Rub it on your hands: the next pickpockets get easier.' } },
    { name = 'gil_cloroformio', cat = 'ferramenta', image = 'cv_tonico_eter.png', weight = 60, buy = 0, sell = 5.00, level = 3, useable = true,
      label = { pt = 'Clorofórmio de Bolso', en = 'Pocket Chloroform' }, desc = { pt = 'Use colado em alguém: a pessoa apaga e não vê nada.', en = 'Use it right next to someone: they pass out and see nothing.' } },
    { name = 'gil_sabao_soda', cat = 'ferramenta', image = 'gil_cera.png', weight = 120, buy = 0, sell = 3.00, level = 2, useable = true,
      label = { pt = 'Sabão de Soda', en = 'Lye Soap' }, desc = { pt = 'Lava uma cena de crime inteira: apaga todas as pistas (ALT perto de uma pista).', en = 'Scrubs a whole crime scene: wipes every clue (ALT near a clue).' } },
    { name = 'gil_laudano', cat = 'ferramenta', image = 'gmd_laudano.png', weight = 60, buy = 0, sell = 4.00, level = 2, useable = true,
      label = { pt = 'Láudano Caseiro', en = 'Homemade Laudanum' }, desc = { pt = 'Beba: os nervos assentam e o crime de hoje para de pesar.', en = 'Drink it: your nerves settle and today\'s crime stops weighing on you.' } },
    { name = 'gil_antidoto', cat = 'ferramenta', image = 'gmd_antidoto.png', weight = 60, buy = 0, sell = 8.00, level = 3, useable = true,
      label = { pt = 'Antídoto de Beco', en = 'Back-alley Antidote' }, desc = { pt = 'Beba se foi envenenado: corta o efeito sem precisar de médico.', en = 'Drink it if you were poisoned: it stops the effect without a doctor.' } },
    -- insumos que o receptador compra (plantas venenosas, peixe, coleta)
    { name = 'flo_papoulav', cat = 'insumo', image = 'flo_papoulav.png', sell = 1.50, level = 1, label = { pt = 'Acônito', en = 'Aconite' } },
    { name = 'flo_oleandro', cat = 'insumo', image = 'flo_oleandro.png', sell = 1.20, level = 1, label = { pt = 'Oleandro', en = 'Oleander' } },
    { name = 'nat_oleander_sage', cat = 'insumo', image = 'consumable_herb_oleander_sage.png', sell = 0.80, level = 1, label = { pt = 'Espirradeira', en = 'Oleander Sage' } },
    { name = 'a_c_fishlongnosegar_01_lg', cat = 'insumo', image = 'provision_fish_longnose_gar.png', sell = 6.00, level = 2, label = { pt = 'Baiacu', en = 'Pufferfish' } },
    { name = 'col_cera_silvestre', cat = 'insumo', image = 'gil_cera.png', weight = 80, sell = 1.50, level = 1,
      label = { pt = 'Cera Silvestre', en = 'Wild Wax' }, desc = { pt = 'Cera escura tirada de colmeias no alto das árvores.', en = 'Dark wax taken from hives high up in the trees.' } },
    -- 29/11: tirado das cobras do Dedetizador (Garden-Empregos)
    { name = 'gil_veneno_cobra', cat = 'insumo', image = 'consumable_poison_tonic.png', weight = 40, sell = 2.50, level = 1,
      label = { pt = 'Veneno de Cobra', en = 'Snake Venom' }, desc = { pt = 'Algumas gotas espremidas das presas de uma cobra. Quem sabe usar, paga bem.', en = 'A few drops squeezed from a snake\'s fangs. Those who know how to use it pay well.' } },
    { name = 'col_cogumelo_alto', cat = 'insumo', image = 'consumable_herb_rams_head.png', weight = 60, sell = 1.50, level = 1,
      label = { pt = 'Cogumelo-de-copa', en = 'Canopy Mushroom' }, desc = { pt = 'Cresce só no tronco de árvores altas. Solta um pó cinzento.', en = 'Only grows on the trunks of tall trees. Gives off a grey dust.' } },
    { name = 'gil_monoculo', cat = 'ferramenta', image = 'gil_monoculo.png', weight = 120, buy = 25.00, sell = 6.00, level = 2, useable = true,
      label = { pt = 'Monóculo', en = 'Monocle' }, desc = { pt = 'Use para pôr o monóculo: só com ele dá para usar os Olhos de Águia e seguir pistas. Cansa a cabeça: quanto mais tempo, mais estresse.', en = 'Use to put the monocle on: only with it you can use Eagle Eye and follow clues. It strains the mind: the longer, the more stress.' } },
    { name = 'gil_luneta',   cat = 'ferramenta', image = 'gil_luneta.png', weight = 300, buy = 9.00, sell = 2.00, level = 2, useable = true,
      label = { pt = 'Luneta de bolso', en = 'Pocket spyglass' }, desc = { pt = 'Use para observar de longe (contratos de espionagem).', en = 'Use to watch from afar (spying contracts).' } },
    { name = 'gil_mascara',  cat = 'ferramenta', image = 'gil_mascara.png', weight = 60, buy = 5.00, sell = 1.00, level = 3, useable = true,
      label = { pt = 'Lenço de rosto', en = 'Face cloth' }, desc = { pt = 'Use para cobrir o rosto: as pistas não ligam o crime a você tão fácil.', en = 'Use to cover your face: clues will not link the crime to you so easily.' } },
    { name = 'gil_trapo',    cat = 'ferramenta', image = 'gil_trapo.png', weight = 40, buy = 1.50, sell = 0.20, level = 2,
      label = { pt = 'Trapo com álcool', en = 'Alcohol rag' }, desc = { pt = 'Apaga uma pista de uma cena de crime (ALT perto da pista).', en = 'Wipes one clue from a crime scene (ALT near the clue).' } },
    -- maleta de roupas (Garden-Camarim): mexer na etiqueta / clothes case tag tampering
    { name = 'gil_raspador', cat = 'ferramenta', image = 'gil_raspador.png', weight = 80, buy = 8.00, sell = 1.50, level = 2, useable = true,
      label = { pt = 'Raspador de etiqueta', en = 'Tag scraper' }, desc = { pt = 'Use com uma maleta de roupas lacrada na bolsa: raspa o nome do dono e o número da etiqueta. Gasta ao usar.', en = 'Use with a sealed clothes case in your bag: scrapes the owner name and number off its tag. Used up.' } },
    { name = 'gil_etiqueta', cat = 'ferramenta', image = 'gil_etiqueta.png', weight = 20, buy = 15.00, sell = 3.00, level = 3, useable = true,
      label = { pt = 'Etiqueta falsa', en = 'Fake tag' }, desc = { pt = 'Use com uma maleta de etiqueta raspada: escreva o nome que quiser. Quem olhar com lupa percebe a letra diferente.', en = 'Use with a scraped case: write any name you like. Someone with a magnifier notices the odd handwriting.' } },
    -- investigação
    { name = 'gil_mapa_submundo', cat = 'ferramenta', image = 'gil_mapa_submundo.png', weight = 40, buy = 60.00, sell = 0, level = 2, useable = true,
      label = { pt = 'Mapa do Submundo', en = 'Underworld Map' },
      desc = { pt = 'Rabiscado a lápis por quem conhece os becos. Use para ver no seu mapa os locais de contrato. Às vezes aponta um cofre escondido. A tinta some em pouco tempo.',
               en = 'Pencil-scribbled by someone who knows the alleys. Use it to see contract spots on your map. Sometimes it points to a hidden strongbox. The ink fades fast.' } },
    { name = 'gil_lupa',     cat = 'ferramenta', image = 'gil_lupa.png', weight = 60, buy = 4.00, sell = 1.00, level = 1, legal = true,
      label = { pt = 'Lupa', en = 'Magnifying glass' }, desc = { pt = 'Com ela na bolsa você enxerga pistas nas cenas de crime.', en = 'With it in your bag you can see clues at crime scenes.' } },
    { name = 'gil_caderno',  cat = 'ferramenta', image = 'gil_caderno.png', weight = 120, buy = 2.00, sell = 0.50, level = 1, legal = true, useable = true, unique = true,
      label = { pt = 'Caderno de investigação', en = 'Case notebook' }, desc = { pt = 'As pistas que você recolhe ficam coladas aqui. Use para cruzar e montar o perfil dos suspeitos.', en = 'Clues you collect get pasted here. Use it to cross them and build suspect profiles.' } },
    { name = 'gil_pista',    cat = 'prova', image = 'gil_pista.png', weight = 10, unique = true, useable = true,
      label = { pt = 'Pista', en = 'Clue' }, desc = { pt = 'Algo achado numa cena de crime.', en = 'Something found at a crime scene.' } },
    -- contratos
    { name = 'gil_encomenda', cat = 'prova', image = 'gil_encomenda.png', weight = 100, unique = true,
      label = { pt = 'encomenda anonima', en = 'Anonymous parcel' }, desc = { pt = 'Leve ao Informante.', en = 'Take it to the Informant.' } },
    { name = 'gil_relatorio', cat = 'prova', image = 'gil_relatorio.png', weight = 30, unique = true, useable = true,
      label = { pt = 'Relatório', en = 'Report' }, desc = { pt = 'Anotações sobre alguém. Leve ao Informante.', en = 'Notes about someone. Take it to the Informant.' } },
    { name = 'gil_pacote',   cat = 'prova', image = 'gil_pacote.png', weight = 800, unique = true, useable = true,
      label = { pt = 'caixa de joias', en = 'Jewelry box' }, desc = { pt = 'Não abra. Use para ler a etiqueta (onde entregar).', en = 'Do not open. Use it to read the label (where to deliver).' } },
    -- saque (o receptador compra)
    { name = 'gil_lenco',      cat = 'saque', image = 'gil_lenco.png', weight = 20, sell = 0.30, label = { pt = 'Lenço de seda', en = 'Silk handkerchief' } },
    { name = 'gil_cigarreira', cat = 'saque', image = 'gil_cigarreira.png', weight = 60, sell = 0.40, label = { pt = 'carteira', en = 'Wallet' } },
    { name = 'gil_pente',      cat = 'saque', image = 'gil_pente.png', weight = 20, sell = 0.35, label = { pt = 'Pente de ouro', en = 'Gold comb' } },
    { name = 'gil_brinco',     cat = 'saque', image = 'gil_brinco.png', weight = 10, sell = 1.20, label = { pt = 'Brinco de perola', en = 'Pearl earring' } },
    { name = 'gil_caneta',     cat = 'saque', image = 'gil_caneta.png', weight = 20, sell = 1.10, label = { pt = 'Tiara de Safiras', en = 'Sapphire tiara' } },
    { name = 'gil_colar_perolas', cat = 'saque', image = 'gil_colar_perolas.png', weight = 30, sell = 5.00, label = { pt = 'Colar de pérolas', en = 'Pearl necklace' } },
    { name = 'gil_dente_prata', cat = 'saque', image = 'gil_dente_prata.png', weight = 5, sell = 1.30, label = { pt = 'Dente de Prata', en = 'Silver tooth' } },
    { name = 'gil_dente_ouro', cat = 'saque', image = 'gil_dente_ouro.png', weight = 5, sell = 3.80, label = { pt = 'Dente de ouro', en = 'Gold tooth' } },
    { name = 'gil_anel_diamante', cat = 'saque', image = 'gil_anel_diamante.png', weight = 10, sell = 14.00, label = { pt = 'Anel de diamante', en = 'Diamond ring' } },
    { name = 'gil_tirolesa',   cat = 'saque', image = 'gil_tirolesa.png', weight = 3000, sell = 45.00, useable = true,
      label = { pt = 'tirolesa', en = 'Zipline' }, desc = { pt = 'Use num lugar alto e mire mais embaixo: estica um cabo para descer pendurado.', en = 'Use it up high and aim lower: stretches a cable to slide down hanging.' } },
    { name = 'gil_diamante',   cat = 'saque', image = 'gil_diamante.png', weight = 5, sell = 35.00, label = { pt = 'Diamante bruto', en = 'Rough diamond' } },
    { name = 'gil_chave_banco', cat = 'saque', image = 'gil_chave_banco.png', weight = 40, sell = 40.00, useable = true,
      label = { pt = 'Chave do cofre', en = 'Vault key' }, desc = { pt = 'Quem perdeu isso deve estar desesperado.', en = 'Whoever lost this must be desperate.' } },
}

-- ----------------------------------------------------------------------------
--  Raridades e o que cai (furto de NPC e cofres)
-- ----------------------------------------------------------------------------
Config.Rarities = {
    -- ordem importa: do mais comum ao mais raro (o boost puxa todas depois da 1ª)
    { id = 'comum',    weight = 960, color = '#b9bec6', label = { pt = 'Comum', en = 'Common' },          cash = { 0.05, 0.40 } },
    { id = 'raro',     weight = 32,  color = '#c08af5', label = { pt = 'Raro', en = 'Rare' },             cash = { 2.00, 5.00 } },
    { id = 'lendario', weight = 8,   color = '#f2b34a', label = { pt = 'Lendário', en = 'Legendary' },    cash = { 5.00, 12.00 } },
}
Config.Loot = {
    comum    = { 'gil_lenco', 'gil_cigarreira', 'gil_pente' },
    lendario = { 'gil_anel_diamante' },
    raro     = { 'gil_diamante', 'gil_chave_banco', 'gil_tirolesa' },
}
Config.CashChance = 45       -- % de vir dinheiro junto
-- NPCs ricos (modelos): o sorteio puxa para cima
Config.RichModels = {
    'a_m_m_sdupperclass_01', 'a_f_m_sdupperclass_01', 'a_m_m_nbxupperclass_01', 'a_f_m_nbxupperclass_01',
    'a_m_m_rhdupperclass_01', 'a_f_m_rhdupperclass_01', 'a_m_m_bivfancytravellers_01', 'a_f_m_bivfancytravellers_01',
    'a_m_m_blwupperclass_01', 'a_f_m_blwupperclass_01', 'a_m_o_sdupperclass_01', 'a_f_o_sdupperclass_01',
}
Config.RichBoost = 2.2       -- multiplica o peso de lendário / raro

-- ----------------------------------------------------------------------------
--  Furto (mãos leves)
-- ----------------------------------------------------------------------------
Config.Pickpocket = {
    Item        = 'gil_luvas',
    Uses        = 30,        -- furtos até as luvas gastarem
    Dist        = 1.7,       -- distância para tentar
    Escape      = 2.6,       -- se a pessoa se afastar mais que isso, falha
    PlayerCd    = 10,        -- segundos entre tentativas
    NpcCd       = 900,       -- a mesma pessoa só pode ser furtada de novo depois de X s
    Hits        = 4,         -- acertos no minijogo (o 1º é tranquilo, o último é o mais difícil)
    Zone        = 0.23,      -- faixa verde no começo (0-1) (+15% em 08/11, para teste)
    BehindBonus = 0.05,      -- de costas: faixa maior
    MovingMalus = 0.03,      -- andando: faixa menor
    Speed       = 1.0,       -- velocidade do ponteiro no começo
    AlertChance = 40,        -- % de chamar a lei quando falha
    ClueOnFail  = true,      -- falhou: sempre deixa cena de crime
    ClueChance  = 30,        -- deu certo: % de deixar cena mesmo assim
    FightChance = 15,        -- % da pessoa partir pra cima quando percebe
    Players     = false,     -- furtar jogadores (desligado: só NPC)
    Anim = { dict = 'mech_pickup@loot@desk', name = 'base' },
}

-- ----------------------------------------------------------------------------
--  Escada dobrável
-- ----------------------------------------------------------------------------
Config.Ladder = {
    Item      = 'gil_escada',
    -- 29/11: tamanhos = quantos lances (props) a escada monta, um em cima do outro
    Sizes     = { gil_escada = 1, gil_escada_media = 2, gil_escada_grande = 3 },
    Stack     = 0.0,          -- altura de um lance para encaixar o próximo · 0 = mede o modelo sozinho
    -- 29/11 (2): o lance de cima DESCE até o primeiro degrau dele ficar no último degrau do de baixo (as pontas se sobrepõem)
    StackTrim = -0.50,        -- encaixe (m): negativo desce o lance de cima · ajuste com SETA CIMA/BAIXO na hora de colocar ou /escada_encaixe
    Models    = { 'p_beechers_ladder01x', 's_armoredcar02xladder02x' },  -- modelo da escada (se falhar, tenta os próximos da lista)
    MaxPlaced = 3,            -- quantas escadas cada pessoa pode ter montadas ao mesmo tempo
    Height    = 0.0,          -- 0 = mede o modelo sozinho (a altura da escada)
    Gap       = 0.22,         -- distância da parede
    Rotate    = 0.0,          -- se a escada aparecer virada, ajuste aqui (ex.: 180.0 ou 90.0)
    Lifetime  = 1800,         -- s até sumir sozinha (volta ninguém)
    -- subir é nativo do jogo (encosta e sobe); o modelo precisa ser uma escada que o jogo reconhece
    -- climbing is native (walk into it); the model must be a ladder the game recognizes
    MaxAim    = 6.0,          -- distância máxima para posicionar
}

-- ----------------------------------------------------------------------------
--  Cofres (pontos cadastrados: telhados, sacadas, escritórios...)
-- ----------------------------------------------------------------------------
Config.Lockbox = {
    Item        = 'gil_gazua',
    Model       = 'p_strongbox_muddy_01x', -- objeto padrão (cada cofre pode ter o seu ou "só ponto")
    Cooldown    = 2700,                    -- s até o cofre "encher" de novo
    BreakChance = 30,                      -- % da gazua quebrar a cada erro
    Lives       = 3,
    AlertChance = 55,
    Levels = {                             -- dificuldade e quantos itens saem
        { pins = 4, speed = 0.9, zone = 0.22, rolls = 2, boost = 1.0 },
        { pins = 5, speed = 1.05, zone = 0.19, rolls = 3, boost = 1.6 },
        { pins = 6, speed = 1.2, zone = 0.16, rolls = 4, boost = 2.4 },
    },
    Anim = { dict = 'mech_pickup@loot@vaults@med@safecrack@base', name = 'base' },
}
-- ----------------------------------------------------------------------------
--  CAIXA-FORTE ESQUECIDA (04/12) · os portões de ferro gigantes do Submundo (ponto "caixaforte" no /ilegal)
--   Gazua + minijogo no nível mais difícil. Dá de 1 a 5 itens sorteados SÓ desta lista, cada um com quantidade sorteada.
--   Pedras: entram uma a uma (1 a 3 de cada quando sair). Beba-me é o mais raro.
-- ----------------------------------------------------------------------------
Config.Strongroom = {
    -- 04/12 · TRÊS TRAVAS: 1) barrinha (Garden-UI) · 2) gazua de girar (a roda) · 3) plantar a dinamite (sequência de teclas)
    --   Plantou: cronômetro na tela, a pessoa tem que se afastar; explode a porta e só então dá para recolher os itens.
    --   Errou qualquer trava = perdeu a tentativa (a gazua pode quebrar nas duas primeiras).
    Stage1 = { hits = 4, misses = 1, time = 16, zone = 0.18, speed = 0.85 },   -- barrinha
    Stage3 = { keys = 7, time = 9 },                                          -- teclas para armar a dinamite
    Bomb = {
        Seconds = 10,                -- cronômetro
        Safe    = 15.0,              -- m: a tela pede para ficar pelo menos a essa distância
        Type    = 26,                -- EXP_TAG_DYNAMITESTACK (explosão grande)
        Scale   = 1.6,
        Extra   = 2,                 -- explosões menores em volta, logo depois
        CollectTime = 300,           -- s para recolher depois que explodir
        Models  = { 'p_dynamite01x', 'w_throw_dynamite01', 'p_dynamitebundle01x', 's_dynamite01x', 'p_dynamitecrate01x' },
    },
    Level       = 3,        -- nível da roda da gazua (trava 2) · Config.Lockbox.Levels
    Lives       = 3,        -- vidas na roda da gazua (trava 2) · 04/12: voltou para 3 depois do conserto da roda
    BreakChance = 30,       -- % da gazua quebrar quando a tentativa na caixa-forte FALHA (errar no meio só gasta vida)
    Cooldown    = 10800,    -- s até encher de novo (3 h)
    AlertChance = 70,       -- % de chamar a lei quando falha
    Items       = { 1, 5 }, -- quantos itens saem (mín, máx)
    -- 20/12: só itens deste script (o comprador já tem todos). Troque pelos itens do seu servidor se quiser.
    -- 20/12: only items from this script (every buyer has them). Swap for your server's items if you like.
    Loot = {
        { item = 'gil_colar_perolas', w = 10, min = 1, max = 2 }, { item = 'gil_dente_ouro', w = 10, min = 1, max = 3 },
        { item = 'gil_brinco', w = 9, min = 1, max = 3 }, { item = 'gil_caneta', w = 8, min = 1, max = 2 },
        { item = 'gil_dente_prata', w = 8, min = 1, max = 3 }, { item = 'gil_pente', w = 6, min = 1, max = 2 },
        { item = 'gil_anel_diamante', w = 4 }, { item = 'gil_diamante', w = 3, min = 1, max = 2 },
        { item = 'gil_chave_banco', w = 2 }, { item = 'gil_tirolesa', w = 1.5 },
    },
}
-- Minijogo simples (28/11): furto de bolso e cofre usam a barrinha do Garden-UI · 3 acertos, 3 vidas, nada difícil.
--   É crime: acabaram as vidas ou o tempo, falha (e aí valem as chances de alerta, cena e gazua quebrar).
--   Zone = tamanho da faixa clara (maior = mais fácil) · Speed = velocidade do risco (menor = mais fácil).
--   Enabled = false volta para os minijogos antigos do painel (os valores de Config.Minigame abaixo).
Config.SimpleGame = { Enabled = true, Hits = 3, Lives = 3, Seconds = 18, Zone = 0.26, Speed = 0.65 }

-- Dificuldade dos minijogos (vale para furto e cofre)
Config.Minigame = {
    -- PROGRESSIVO: começa tranquilo e cada acerto deixa o próximo mais difícil
    SpeedUp   = 0.22,   -- a cada acerto o ponteiro fica 22% mais rápido
    Shrink    = 0.80,   -- a cada acerto a faixa verde encolhe (x0,80)
    Flip      = 25,     -- % por segundo de o ponteiro inverter sozinho (só depois do 2º acerto, e cresce)
    FlipFrom  = 2,      -- a partir de qual acerto ele começa a inverter
    Jitter    = true,   -- velocidade oscila de leve (só depois do 1º acerto)
    TimeLimit = 16,     -- s para terminar o furto (+15% em 08/11, para teste)
    LockTime  = 30,     -- s para terminar o cofre
}
-- MAPA DO SUBMUNDO (vendido caro no receptador): mostra no mapa (Garden-Map) os locais de contrato
-- e, com sorte, um cofre (área aproximada, e esse cofre fica pronto e rende mais pra quem tem o mapa).
-- chance = de cada tipo de ponto aparecer (0 a 1) · Minutes = quanto tempo as marcas ficam
Config.UnderMap = {
    Item    = 'gil_mapa_submundo',
    Minutes = 20,
    Chance  = { ['local'] = 1.0, contato = 0.35, laboratorio = 0.20 },
    Icons   = { ['local'] = 'alvo', contato = 'olho', laboratorio = 'fogo' },
    Safe    = 0.40,     -- chance de também marcar um cofre (círculo de 45 m)
    Open    = true,     -- abre o mapa da cidade na hora (se a pessoa tiver o mapa)
}
Config.MapLife = 1800          -- s que o "Mapa rabiscado" fica marcado (item gil_mapa removido do catálogo; sem efeito enquanto ele não voltar)

-- ----------------------------------------------------------------------------
--  Cenas de crime e pistas
-- ----------------------------------------------------------------------------
Config.Scenes = {
    Duration  = 1800,          -- s que a cena fica no lugar
    Clues     = { 2, 4 },      -- quantas pistas aparecem
    Radius    = 5.0,           -- espalhadas neste raio
    SeeDist   = 18.0,          -- de quão longe quem tem a lupa vê
    GlovesLess = 1,            -- com as luvas (gil_luvas): uma pista a menos
    Reveal = { initials = 3, group = 4, name = 5 },  -- pistas do mesmo suspeito para revelar
    NotebookMax = 40,          -- pistas que cabem coladas no caderno (com caderno na bolsa, a pista vai direto pra ele)
}

-- ----------------------------------------------------------------------------
--  Espionagem (luneta)
-- ----------------------------------------------------------------------------
Config.Spy = {
    Item     = 'gil_luneta',
    MinDist  = 12.0,           -- mais perto que isso o alvo desconfia
    MaxDist  = 90.0,
    Time     = 22,             -- s observando para encher
    Suspect  = 4.0,            -- s perto demais até ele perceber e ir embora
    Fov      = { 30.0, 8.0 },  -- zoom (roda do mouse)
    ObserveDist = 120.0,       -- observar pessoas: até essa distância
    ObserveTime = 1.5,         -- s com a pessoa no centro para ler o que dá pra ver
    MaxObs   = 20,             -- anotações que cabem no caderno
}
Config.RPYear = 1888           -- ano do RP (para a idade aparente na descrição)

-- ----------------------------------------------------------------------------
--  Tirolesa (item raro): cabo entre um ponto alto e um mais baixo
-- ----------------------------------------------------------------------------
Config.Zipline = {
    Item       = 'gil_tirolesa',
    Post       = 'ath_tirolesa_estaca',   -- estaca com polia ([props]/Ath-tirolesa)
    PostFallback = 'p_hitchingpost01x',   -- se o recurso de props não estiver ligado
    Cable      = 'ath_tirolesa_cabo',     -- pedaço de 1 m de cabo de aço; '' = cabo desenhado
    Anchor     = vector3(0.0, 0.47, 3.43),-- saída do cabo (topo da polia) a partir da base da estaca; +Y = lado do cabo
    Sag        = 0.12,         -- barriga do cabo: metros a cada 10 m de cabo
    MaxPieces  = 90,           -- máximo de pedaços de cabo por tirolesa
    MaxLen     = 70.0,         -- comprimento máximo do cabo
    MinLen     = 8.0,
    MinDrop    = 1.5,          -- a ponta final precisa ser pelo menos isso mais baixa
    RopeHeight = 2.3,          -- altura do cabo (só para a estaca do jogo, sem polia)
    HangOffset = 0.95,         -- reserva: altura das mãos acima do ped (o script mede as mãos sozinho na hora)
    HandDrop   = 0.0,          -- ajuste fino das mãos no pegador (+ = mãos mais baixas)
    Trolley    = 'ath_tirolesa_roldana',  -- roldana com pegador que corre no cabo; '' = sem roldana (mãos no cabo)
    -- encaixe da roldana na mão (valores do AnimLab). bone = '' usa o cálculo automático
    TrolleyAttach = { bone = 'PH_R_Hand', pos = vector3(0.6121, 0.257, 0.0377), rot = vector3(1.23, 80.94, 84.95) },
    Grip       = 0.60,         -- distância do cabo até o pegador da roldana (m)
    StopBefore = 1.0,          -- para a descida X m antes da polia de baixo
    MaxSpeed   = 16.0,
    Lifetime   = 1800,         -- s até o cabo sumir
    -- pose de pendurado: braços abertos no alto, mãos no pegador. phase = ponto da animação (0 a 1) que fica congelado
    Anim       = { dict = 'script_story@wnt4@ig@ig_5_lenny_train_hang@enter', name = 'pull_up_start_enter_l_lenny', flag = 1, phase = 0.26, freeze = true },
}

-- ----------------------------------------------------------------------------
--  Informante: contratos
-- ----------------------------------------------------------------------------
Config.Contracts = {
    Offers   = 3,
    Refresh  = 1500,           -- s até chegarem ofertas novas
    Expire   = 1500,           -- s para cumprir
    Pay = {                    -- pagamento (min, max) e reputação
        furto       = { 3.0, 6.0, 25 },
        cofre       = { 4.0, 8.0, 35 },
        espionagem  = { 3.5, 7.0, 30 },
        contrabando = { 5.0, 9.0, 40 },
    },
    LevelBonus = 0.15,         -- +15% por nível de reputação
    SmuggleAlert = 35,         -- % da lei saber de "carga suspeita"
    -- alvos de furto e espionagem: modelo + descrição para achar
    Targets = {
        { model = 'a_m_m_sdupperclass_01', pt = 'cavalheiro de cartola e bengala', en = 'gentleman with top hat and cane' },
        { model = 'a_f_m_sdupperclass_01', pt = 'senhora de chapéu grande e luvas', en = 'lady with a large hat and gloves' },
        { model = 'a_m_m_sddockworkers_02', pt = 'estivador de boina e mangas dobradas', en = 'dockworker with a cap and rolled sleeves' },
        { model = 'a_m_m_sdobesemen_01', pt = 'comerciante gordo de colete', en = 'stout merchant in a waistcoat' },
        { model = 'a_m_y_nbxstreetkids_01', pt = 'rapaz magro de suspensórios', en = 'skinny lad in suspenders' },
        { model = 'a_f_m_sdfancywhore_01', pt = 'mulher de vestido vermelho', en = 'woman in a red dress' },
    },
    SpyScenarios = { 'WORLD_HUMAN_SMOKE', 'WORLD_HUMAN_READ_NEWSPAPER', 'WORLD_HUMAN_LEAN_WALL_LEFT', 'WORLD_HUMAN_STAND_WAITING' },
}

-- ----------------------------------------------------------------------------
--  Reputação (sobe com contratos, furtos e cofres)
-- ----------------------------------------------------------------------------
Config.Rep = {
    Furto = 4, Cofre = 10, Fail = -2,
    Levels = {
        { xp = 0,    label = { pt = 'Batedor de carteira', en = 'Pickpocket' } },
        { xp = 120,  label = { pt = 'Gatuno', en = 'Sneak thief' } },
        { xp = 350,  label = { pt = 'Arrombador', en = 'Cracksman' } },
        { xp = 800,  label = { pt = 'Sombra de Saint Denis', en = 'Saint Denis shadow' } },
        { xp = 1600, label = { pt = 'Lenda do submundo', en = 'Underworld legend' } },
    },
}

-- ----------------------------------------------------------------------------
--  Grupos
-- ----------------------------------------------------------------------------
Config.Groups = {
    CreatePrice = 25.0,
    MaxMembers  = 8,
    Signal      = 90,          -- s que o "sinal" fica no mapa dos colegas
    Types = {
        quadrilha       = { label = { pt = 'Quadrilha', en = 'Gang' },                     icon = 'mask' },
        espioes         = { label = { pt = 'Rede de espiões', en = 'Spy ring' },            icon = 'eye' },
        investigadores  = { label = { pt = 'Agência de investigação', en = 'Detective agency' }, icon = 'lens' },
    },
    Ranks = { [0] = { pt = 'Membro', en = 'Member' }, [1] = { pt = 'Braço direito', en = 'Right hand' }, [2] = { pt = 'Líder', en = 'Leader' } },
}

-- ----------------------------------------------------------------------------
--  Receptador
-- ----------------------------------------------------------------------------
Config.Fence = {
    -- 27/11: insumo (cat 'insumo') que dá pra colher em muitos lugares do Garden-Flora paga menos.
    --   Até Free lugares paga cheio; acima, paga Free/lugares (nunca menos que Min). Ex.: 30 cogumelos = 25%.
    Scarcity = { Enabled = true, Free = 6, Min = 0.25 },
    Rotate   = true,           -- com mais de um receptador cadastrado, só um atende por dia
    Hour     = 6,              -- hora (servidor) em que ele troca de lugar e de preços
    Var      = { 0.75, 1.30 }, -- variação diária dos preços
    Hot      = 2,              -- itens "em alta" por dia
    HotMult  = 1.6,
    RepBonus = 0.04,           -- +4% no que ele paga por nível de reputação
}

-- ----------------------------------------------------------------------------
--  Pontos (cadastro no /ilegal)
-- ----------------------------------------------------------------------------
Config.PointTypes = {
    contato    = { npc = 'u_m_m_sdtrapper_01', label = { pt = 'Informante', en = 'Informant' }, prompt = { pt = 'Falar com o Informante', en = 'Talk to the Informant' } },
    receptador = { npc = 'u_m_m_valtownfolk_01', label = { pt = 'Receptador', en = 'Fence' }, prompt = { pt = 'Negociar', en = 'Deal' } },
    laboratorio = { prop = 'p_table04x', label = { pt = 'Laboratório clandestino', en = 'Hidden lab' }, prompt = { pt = 'Preparar', en = 'Prepare' } },
    cofre      = { prop = 'p_strongbox_muddy_01x', label = { pt = 'Cofre', en = 'Strongbox' }, prompt = { pt = 'Arrombar o cofre', en = 'Crack the strongbox' } },
    -- 04/12: os portões de ferro gigantes do Submundo (só ponto, sem objeto: marque na frente da porta)
    caixaforte = { label = { pt = 'Caixa-Forte Esquecida', en = 'Forgotten Strongroom' }, prompt = { pt = 'Arrombar a caixa-forte', en = 'Crack the strongroom' } },
    ['local']  = { label = { pt = 'Local de contrato', en = 'Contract spot' } },
}
Config.NpcFallback = { 'u_m_m_valtownfolk_01', 'a_m_m_valtownfolk_01' }

-- ----------------------------------------------------------------------------
--  MONÓCULO · único jeito de usar os Olhos de Águia do jogo
--  Usar o item põe/tira o monóculo. Com ele posto, a pessoa ativa os Olhos de Águia
--  pelo comando normal do jogo. Enquanto os Olhos estão ATIVOS o estresse da HUD sobe,
--  e sobe cada vez mais rápido quanto mais tempo seguido a pessoa fica usando.
-- ----------------------------------------------------------------------------
Config.Monocle = {
    Item   = 'gil_monoculo',
    Tick   = 2,        -- de quantos em quantos segundos soma estresse
    Base   = 0.3,      -- estresse por tick no começo
    Growth = 0.04,     -- + isto por segundo seguido de uso (30 s seguidos = +1.2 por tick)
    Max    = 2.0,      -- teto do estresse por tick
    Rest   = 20,       -- segundos sem usar para a conta do "tempo seguido" zerar
    OffAt  = 100,      -- com o estresse nesse valor o monóculo sai sozinho (0 = nunca)
}

-- ----------------------------------------------------------------------------
--  ESTRESSE (HUD) no crime. Valores somados ao estresse (0 a 100).
--  Com o estresse em BlockAt ou mais, as mãos tremem: gazua, luvas, monóculo e luneta não funcionam.
-- ----------------------------------------------------------------------------
Config.Stress = {
    LockStart   = 2,     -- começar a abrir cofre/porta com gazua
    LockMiss    = 2,     -- cada erro na gazua
    LockBroke   = 4,     -- gazua quebrou
    PickTry     = 1,     -- tentar furtar um bolso
    PickCaught  = 5,     -- a pessoa percebeu
    Masked      = 0.3,   -- a cada 30 s com o lenço no rosto
    Spy         = 0.4,   -- a cada 2 s olhando pela luneta
    Wanted      = 0.5,   -- a cada 30 s com crime recente registrado
    WantedMinutes = 20,  -- quanto tempo o crime fica "recente" para quem cometeu
    Loot        = 0.3,   -- a cada 30 s carregando saque (itens de cat 'saque')
    BlockAt     = 85,
}

-- ----------------------------------------------------------------------------
--  Laboratório clandestino (ponto do /ilegal › Pontos: "Laboratório clandestino").
--  ALT no laboratório › Preparar: escolhe a receita, gasta os ingredientes e espera a barra.
--  time = segundos · level = nível de reputação mínimo
-- ----------------------------------------------------------------------------
Config.Recipes = {
    { id = 'extrato_aconito', label = { pt = 'Extrato de Meia-Noite (acônito)', en = 'Midnight Extract (aconite)' }, out = { item = 'gil_extrato', n = 1 }, ing = { { 'flo_papoulav', 3 }, { 'flo_oleandro', 1 }, { 'gperf_alcool', 1 } }, time = 25, level = 3 },
    { id = 'extrato_baiacu',  label = { pt = 'Extrato de Meia-Noite (baiacu)', en = 'Midnight Extract (pufferfish)' }, out = { item = 'gil_extrato', n = 1 }, ing = { { 'a_c_fishlongnosegar_01_lg', 1 }, { 'gperf_alcool', 1 } }, time = 25, level = 3 },
    -- 28/11 · seis receitas novas (ingredientes da Cozinha, Perfumaria, Reciclagem e ervas do mato)
    { id = 'tonico_folego', label = { pt = 'Tônico do Fôlego', en = 'Wind Tonic' }, out = { item = 'gil_tonico_folego', n = 1 }, ing = { { 'gcz_hortela', 2 }, { 'gcz_mel', 1 }, { 'gcz_cafe_po', 1 }, { 'gperf_alcool', 1 } }, time = 20, level = 2 },
    { id = 'oleo_dedos',    label = { pt = 'Óleo de Dedos', en = 'Finger Oil' }, out = { item = 'gil_oleo_dedos', n = 1 }, ing = { { 'gcz_banha', 1 }, { 'gperf_raw_cera', 1 }, { 'gperf_raw_lavanda', 1 } }, time = 20, level = 2 },
    { id = 'cloroformio',   label = { pt = 'Clorofórmio de Bolso', en = 'Pocket Chloroform' }, out = { item = 'gil_cloroformio', n = 1 }, ing = { { 'gperf_alcool', 2 }, { 'gcz_sal', 1 }, { 'rec_trapo', 1 }, { 'rec_vidro', 1 } }, time = 30, level = 3 },
    { id = 'sabao_soda',    label = { pt = 'Sabão de Soda', en = 'Lye Soap' }, out = { item = 'gil_sabao_soda', n = 1 }, ing = { { 'gcz_banha', 2 }, { 'gcz_sal', 1 }, { 'gcz_agua', 1 }, { 'rec_trapo', 1 } }, time = 25, level = 2 },
    { id = 'laudano',       label = { pt = 'Láudano Caseiro', en = 'Homemade Laudanum' }, out = { item = 'gil_laudano', n = 1 }, ing = { { 'nat_prairie_poppy', 3 }, { 'gperf_alcool', 1 }, { 'gcz_acucar', 1 } }, time = 25, level = 2 },
    { id = 'antidoto',      label = { pt = 'Antídoto de Beco', en = 'Back-alley Antidote' }, out = { item = 'gil_antidoto', n = 1 }, ing = { { 'nat_english_mace', 2 }, { 'gcz_hortela', 1 }, { 'gcz_leite', 1 }, { 'gperf_alcool', 1 } }, time = 30, level = 3 },
    { id = 'fumaca',          label = { pt = 'Fumaça de Fuga', en = 'Escape Smoke' }, out = { item = 'gil_fumaca', n = 1 }, ing = { { 'col_cera_silvestre', 1 }, { 'col_cogumelo_alto', 1 }, { 'nat_oleander_sage', 1 } }, time = 20, level = 2 },
}
-- Efeitos dos itens do laboratório (28/11)
Config.LabItems = {
    Folego      = { Seconds = 60 },                          -- Tônico do Fôlego: tempo correndo sem cansar
    Oleo        = { Uses = 5, Speed = 0.6, Zone = 1.25 },    -- Óleo de Dedos: quantos furtos; barra a 60% da velocidade; faixa 25% maior
    Cloroformio = { Dist = 2.2, Seconds = 90, Stress = 2 },  -- Clorofórmio: distância para usar; quanto tempo a pessoa fica apagada
    Laudano     = { Stress = 40 },                           -- Láudano: quanto estresse tira (e zera o "crime recente")
}
-- Fumaça de Fuga: arremessável. Usar o item = joga a garrafinha para onde a câmera olha;
-- onde ela cair sobem 3 fumaças lado a lado (bem densa). / Throwable: 3 smoke clouds side by side where it lands.
Config.Smoke = {
    Asset   = 'core', Name = 'ent_amb_generic_roof_smoke_fog',
    Scale   = 10.0,           -- tamanho de cada fumaça / size of each cloud
    Count   = 3,              -- quantas fumaças lado a lado / how many side by side
    Spacing = 2.5,            -- distância entre elas (m) / distance between them (m)
    Seconds = 30, Range = 150.0,
    Throw   = { Prop = 'p_bottlebeer01a', Force = 16.0, Lift = 5.0, MaxDist = 35.0,
                Dict = 'mech_weapons_thrown@base', Anim = 'throw_m_fb_stand' },
}
