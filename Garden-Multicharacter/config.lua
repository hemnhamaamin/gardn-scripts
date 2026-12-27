Config = {}

-- Idioma da tela de personagens: 'pt' = Português | 'en' = English
Config.Language = 'pt'

-- Cavalo de presente para personagem novo / starter horse for new characters
Config.StarterHorse = false
Config.StarterHorseModel = 'a_c_horse_mp_mangy_backup'
Config.StarterHorseStable = 'valentine'
Config.StarterHorseName = 'Starter Horse'

Config.DefaultNumberOfCharacters = 5 -- slots que aparecem na tela (os que passam do liberado ficam trancados como VIP)
Config.StarterJob = 'convidado'           -- profissão inicial de todo personagem novo (precisa existir no rsg-core/shared/jobs.lua)

-- ----------------------------------------------------------------------------
--  KIT INICIAL / STARTER KIT
--  Dinheiro: o personagem novo começa com exatamente isto (troca o que o rsg-core dá).
--  Itens: entra só o que existir no seu servidor. / Only items that exist on your server are given.
-- ----------------------------------------------------------------------------
Config.StarterMoney = { cash = 25.0, bank = 25.0 }
Config.StarterKit = {
    { item = 'bread',                amount = 2 },
    { item = 'water',                amount = 3 },
    { item = 'coffee',               amount = 1 },
    { item = 'bandage',              amount = 1 },
    { item = 'weapon_melee_lantern', amount = 1 },
}
Config.FreeSlots = 5                  -- slots liberados para todo mundo
Config.VipSlotText = { pt = 'Slots extras são benefício VIP. Fale com a staff no Discord.', en = 'Extra slots are a VIP perk. Talk to the staff on Discord.' }
-- slots liberados por licença direto no config (além da tabela garden_char_slots / comando /darslot)
Config.PlayersNumberOfCharacters = {
    -- { license = "license:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx", numberOfChars = 2 },
}

---------------------------------------------------------------------------
-- Garden Studios · cena da seleção de personagem
---------------------------------------------------------------------------
Config.Scene = {
    -- ONDE O FANTASMA APARECE (x, y, z, heading). Troque pela coordenada do seu local.
    -- z = altura do chão onde ele fica em pé. heading = para onde ele olha.
    Ped = vector4(2535.2119, -1292.0437, 49.2179, 0.1986), -- palco do teatro (Saint Denis)
    -- estúdio Garden (antigo): vector4(2951.10, 2357.17, 194.68, 136.80)
    -- sala original da RSG: vector4(-558.91, -3776.25, 237.63, 90.0)

    -- câmera: calculada a partir do fantasma (não precisa de coordenada própria)
    CamDistance = 3.2,   -- distância da câmera até o fantasma (metros)
    CamHeight   = 0.55,  -- altura da câmera acima do chão do fantasma
    CamSide     = 0.1,   -- (era 0.9) 0.1 = ped no meio, entre o menu da esquerda e o card da direita   -- desloca a câmera para o lado (positivo = fantasma aparece mais à direita da tela)
    CamFov      = 38.0,
    IntroHeight = 3.0,   -- (era 25.0) dentro do teatro a câmera desce pouco para não atravessar o teto  -- a câmera de entrada começa esta altura acima e desce até o fantasma
    IntroTime   = 3800,  -- duração da descida da câmera (ms)

    -- horário que o jogador vê durante a seleção (0-23). nil = não mexe no horário
    Hour = nil,          -- (era 0) dentro do teatro o horário não importa

    -- desfoque da tela durante a seleção (true = borrado como a RSG original)
    Blur = false,

    -- animação do personagem na seleção (scenario do RDR2). nil = parado e flutuando
    -- exemplos: 'WORLD_HUMAN_COFFEE_DRINK' (café), 'WORLD_HUMAN_SMOKE' (fumando),
    --           'WORLD_HUMAN_LEAN_WALL_LEFT', 'WORLD_HUMAN_STAND_WAITING', 'WORLD_HUMAN_WRITE_NOTEBOOK'
    Scenario = 'WORLD_HUMAN_COFFEE_DRINK',

    -- altura da cintura do ped acima do chão (o jogo posiciona o ped pela cintura)
    PedRoot = 1.0,
}

Config.Ghost = {
    Enabled    = true,
    AlphaMin   = 110,    -- transparência mínima (0 = invisível, 255 = sólido)
    AlphaMax   = 200,    -- transparência máxima
    PulseSpeed = 1.6,    -- velocidade do "pulsar"
    Float      = 0.12,   -- quanto ele flutua acima do chão (metros)
    FloatSwing = 0.06,   -- sobe e desce suave
    FadeInMs   = 1400,   -- tempo para o fantasma "aparecer" ao trocar de personagem
    Light      = nil,    -- Garden: sem luz extra no personagem (usa só a luz do lugar). Para voltar: { r = 140, g = 215, b = 255, range = 4.5, intensity = 14.0 }
    SolidInInterior = true, -- dentro de interior (teatro) o jogo não desenha ped transparente: fica sólido com a luz azul
}
