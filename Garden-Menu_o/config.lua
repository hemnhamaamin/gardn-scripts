Config = {}

-- ============================================================================
--  Garden Menu · Garden Studios
--  Substitui o menu de pausa do jogo (ESC / P) por um menu no padrão Garden:
--    • Continuar · Mapa · Jogador · Novidades · Teclas · Regras · Links
--      · Configurações do jogo · Sair da cidade
--    • Câmera de cinema girando em volta do personagem enquanto o menu está aberto
--    • Novidades editáveis dentro do jogo (admin, god, superadmin e job tester)
--    • SHIFT + ESC abre o menu original do jogo (Social Club, Online, etc.)
-- ============================================================================

-- Idioma padrão: 'pt' = Português | 'en' = English (cada pessoa troca no botão PT/EN)
Config.Language = 'pt'

-- Nome que aparece grande no topo do menu
Config.ServerName = { pt = 'Garden Studios', en = 'Garden Studios' }
Config.Tagline    = { pt = 'Bem-vindo de volta à cidade.', en = 'Welcome back to town.' }

-- ----------------------------------------------------------------------------
-- Teclas (hash dos controles do RedM)
-- ----------------------------------------------------------------------------
Config.Keys = {
    Esc      = 0x4A903C11,   -- ESC (abre o nosso menu)
    Pause    = 0xD82E0BD2,   -- P   (bloqueado: não abre nada; o menu é só no ESC)
    Original = 0x8FFC75D6,   -- segurando SHIFT + ESC: abre o menu original do jogo
}

-- ----------------------------------------------------------------------------
-- Permissões (editar as novidades no menu)
-- ----------------------------------------------------------------------------
Config.AdminAce    = 'gardenmenu.admin'
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { tester = 0 }

-- ----------------------------------------------------------------------------
-- Visual
-- ----------------------------------------------------------------------------
Config.Camera = {
    Enabled  = true,     -- câmera girando em volta do personagem
    Distance = 3.4,      -- distância (m)
    Height   = 0.55,     -- altura acima do peito
    Speed    = 4.0,      -- graus por segundo
    Fov      = 42.0,
}
Config.HideRadar = true   -- esconde o minimapa com o menu aberto

-- Eventos para esconder/mostrar a sua HUD quando o menu abre/fecha (deixe vazio se não usar)
Config.HudEvents = {
    open  = { },   -- ex.: { 'minha-hud:hide' }
    close = { },   -- ex.: { 'minha-hud:show' }
}

-- Sair da cidade (desconecta com esta mensagem)
Config.QuitMessage = { pt = 'Até a próxima, forasteiro!', en = 'See you next time, stranger!' }

-- ----------------------------------------------------------------------------
-- Itens do menu (ordem e quais aparecem). Tire da lista o que não quiser.
--   native = abre uma tela do próprio jogo (UIApp)
-- ----------------------------------------------------------------------------
Config.Menu = {
    { id = 'resume'   },
    { id = 'map',      native = 'map' },
    { id = 'player'   },
    { id = 'news'     },
    { id = 'keys'     },
    { id = 'rules'    },
    { id = 'links'    },
    { id = 'settings', native = 'settings_menu' },
    { id = 'quit'     },
}

-- ----------------------------------------------------------------------------
-- Teclas que aparecem na aba "Teclas" (para o jogador novo)
-- ----------------------------------------------------------------------------
Config.Keybinds = {
    { cat = { pt = 'Personagem', en = 'Character' }, list = {
        { key = 'ALT',   label = { pt = 'Segurar perto de algo: opções de interação', en = 'Hold near something: interaction options' } },
        { key = 'I',     label = { pt = 'Inventário', en = 'Inventory' } },
        { key = 'M',     label = { pt = 'Mapa', en = 'Map' } },
        { key = 'B',     label = { pt = 'Emotes e poses', en = 'Emotes and poses' } },
    } },
    { cat = { pt = 'Cavalo e carroça', en = 'Horse and wagon' }, list = {
        { key = 'H',     label = { pt = 'Assobiar: chamar o cavalo', en = 'Whistle: call your horse' } },
        { key = 'J',     label = { pt = 'Chamar a carroça', en = 'Call your wagon' } },
        { key = 'E',     label = { pt = 'Montar no cavalo (só perto dele; perto de pessoas o E agarra)', en = 'Mount the horse (only next to it; near people E grabs them)' } },
    } },
    { cat = { pt = 'Comunicação', en = 'Communication' }, list = {
        { key = 'T',     label = { pt = 'Chat', en = 'Chat' } },
        { key = 'N',     label = { pt = 'Falar (voz)', en = 'Push to talk' } },
    } },
}

-- ----------------------------------------------------------------------------
-- Regras da cidade (aba "Regras")
-- ----------------------------------------------------------------------------
Config.Rules = {
    { title = { pt = 'Respeito acima de tudo', en = 'Respect above all' }, text = { pt = 'Sem ofensas, preconceito ou assédio, dentro ou fora do personagem.', en = 'No insults, prejudice or harassment, in or out of character.' } },
    { title = { pt = 'Viva o personagem', en = 'Stay in character' }, text = { pt = 'Evite quebrar a imersão. Assuntos fora do RP vão para o Discord.', en = 'Avoid breaking immersion. Out-of-RP talk goes to Discord.' } },
    { title = { pt = 'Sem RDM / VDM', en = 'No RDM / VDM' }, text = { pt = 'Toda ação violenta precisa de motivo dentro do roleplay.', en = 'Every violent action needs an in-roleplay reason.' } },
    { title = { pt = 'Metagaming e powergaming', en = 'Metagaming and powergaming' }, text = { pt = 'Não use informação de fora do jogo e não force ações impossíveis.', en = 'Do not use outside info and do not force impossible actions.' } },
    { title = { pt = 'Bugs e exploits', en = 'Bugs and exploits' }, text = { pt = 'Achou um bug? Avise a staff. Abusar dele dá banimento.', en = 'Found a bug? Tell the staff. Abusing it means a ban.' } },
}

-- ----------------------------------------------------------------------------
-- Links (aba "Links"). Clique copia o endereço.
-- ----------------------------------------------------------------------------
Config.Links = {
    { icon = 'discord', label = { pt = 'Discord', en = 'Discord' },  url = 'discord.gg/gardenstudios', text = { pt = 'Avisos, suporte e comunidade', en = 'News, support and community' } },
    { icon = 'store',   label = { pt = 'Loja',    en = 'Store' },    url = 'discord.gg/gardenstudios',  text = { pt = 'VIP e Bufunfas', en = 'VIP and Bufunfas' } },
    { icon = 'globe',   label = { pt = 'Site',    en = 'Website' },  url = 'gardenstudios.site',        text = { pt = 'Regras completas e lore', en = 'Full rules and lore' } },
}

-- ----------------------------------------------------------------------------
-- Novidades iniciais (só entram no banco na primeira vez; depois edite no jogo)
--   tag: novo | ajuste | evento | aviso
-- ----------------------------------------------------------------------------
Config.News = {
    { tag = 'novo',   title = 'Menu novo da cidade', text = 'Agora o ESC abre o nosso menu. Segure SHIFT + ESC para o menu original do jogo.' },
    { tag = 'evento', title = 'Corrida de cavalos no sábado', text = 'Inscrições no estábulo de Valentine. Prêmio em barras de ouro!' },
}

-- Barras de ouro (Garden-Ouro). Sem o recurso, o card de ouro some.
Config.GoldResource = 'Garden-Bufunfas'
