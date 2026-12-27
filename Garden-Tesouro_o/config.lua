Config = {}

-- ============================================================================
--  Garden Tesouro · caça ao tesouro com mapas, pás e baús enterrados
--  PT: a staff cadastra tesouros (vários pontos possíveis, enigma, saque e
--      tempo de volta). O jogador usa um mapa do tesouro: o pergaminho mostra o
--      enigma, a bússola e se está longe ou perto. No ponto certo, com a pá, cava
--      e desenterra o baú. Ranking dos caçadores e loja de mapas.
--  EN: staff register treasures (several possible spots, riddle, loot and
--      respawn). Players read a treasure map: riddle, compass and how far they
--      are. At the spot, with a shovel, they dig up the chest.
-- ============================================================================

Config.Language     = 'pt'
Config.AdminCommand = 'tesouros'
Config.LangCommand  = 'tesouros_idioma'
Config.AdminAce     = 'gardentreasure.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

Config.Money        = 'cash'
Config.MoneyLabel   = '$'
Config.CreateItems  = true
Config.DigRadius    = 3.0          -- distância do ponto para poder cavar / dig distance
Config.DigSeconds   = 9            -- tempo cavando / digging time
Config.ChestSeconds = 120          -- o baú some depois de X s se ninguém abrir / chest despawn
Config.MapBands     = { 40, 150, 500, 1500 }   -- quente, morno, frio, gelado (metros) / hot, warm, cold, freezing

-- Itens / items
Config.Items = {
    gt_map    = { pt = 'Mapa do tesouro',  en = 'Treasure map', w = 50,   use = true,  price = 0 },
    gt_shovel = { pt = 'Pá',               en = 'Shovel',       w = 2500, use = false, price = 6 },
}

-- Níveis / tiers (preço do mapa na loja, modelo do baú, cor do selo)
Config.Tiers = {
    { id = 'common',    pt = 'Comum',     en = 'Common',    price = 5,  model = 'p_chestmedburied01x' },
    { id = 'rare',      pt = 'Raro',      en = 'Rare',      price = 15, model = 'p_strongbox_muddy_01x' },
    { id = 'legendary', pt = 'Lendário',  en = 'Legendary', price = 40, model = 'mp009_p_mp_chestornate01x' },
}

-- Modelos de baú permitidos na central (todos conferidos no jogo)
Config.Models = { 'p_chestmedburied01x', 'p_chest01x', 'p_chest02x', 'p_chest03x', 'p_strongbox_muddy_01x', 'p_strongboxsm_rusted_01x', 'mp009_p_mp_chestornate01x' }
