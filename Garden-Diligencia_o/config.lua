Config = {}

-- ============================================================================
--  Garden Stagecoach · cocheiro de diligência
--  PT: estações de diligência com agente NPC. O cocheiro escolhe o destino,
--      a diligência aparece com passageiros NPC e ele leva todos até a outra
--      estação no tempo. Paga pela distância, pelos passageiros, pelo estado
--      da diligência e pela pontualidade. Pode ter assalto na estrada. Níveis
--      liberam diligências maiores.
--  EN: stagecoach stations with an NPC agent. The driver picks a destination,
--      the coach spawns with NPC passengers and they ride to the other station
--      on time. Pays by distance, passengers, coach condition and punctuality.
--      Robbers may hit the road. Ranks unlock bigger coaches.
-- ============================================================================

Config.Language      = 'pt'
Config.AdminCommand  = 'diligencia'
Config.LangCommand   = 'diligencia_idioma'
Config.AdminAce      = 'gardenstagecoach.admin'
Config.AdminGroups   = { 'admin', 'god', 'superadmin' }
Config.AdminJobs     = { tester = 0 }
Config.Jobs          = nil        -- ex.: { 'stagecoach' } para limitar quem dirige / to restrict who drives

Config.Money         = 'cash'
Config.MoneyLabel    = '$'

Config.BasePay       = 4.0        -- por viagem / per run
Config.PerKm         = 3.2        -- por km de distância em linha reta / per km (straight line)
Config.PerPassenger  = 0.18       -- +18% por passageiro / per passenger
Config.OnTimeBonus   = 1.2        -- chegou antes de 60% do tempo / arrived before 60% of the time
Config.MinutesPerKm  = 2.6        -- tempo limite / time limit
Config.MinMinutes    = 6
Config.MinDistance   = 600.0      -- destinos mais perto que isso não aparecem / closer destinations are hidden
Config.Cooldown      = 2          -- minutos entre viagens / minutes between runs
Config.ArriveRadius  = 14.0

-- Diligências por nível / coaches by rank
Config.Coaches = {
    { id = 'buggy', pt = 'Charrete',          en = 'Buggy',            model = 'buggy01',  seats = 1, rank = 1 },
    { id = 'coach', pt = 'Diligência',        en = 'Stagecoach',       model = 'coach3',   seats = 4, rank = 3 },
    { id = 'big',   pt = 'Diligência grande', en = 'Large stagecoach', model = 'coach2',   seats = 6, rank = 6 },
}
Config.XpPerRun  = 10
Config.XpPerKm   = 6
Config.Ranks     = { 0, 60, 150, 280, 450, 680, 960, 1300, 1700, 2200 }   -- XP de cada nível / XP per rank

-- Assalto na estrada / road robbery
Config.Robbery = { chance = 25, count = { 2, 4 }, models = { 'g_m_m_unibanditos_01', 'g_m_m_unicriminals_01', 'a_m_m_valcriminals_01' },
    weapons = { 'WEAPON_REVOLVER_CATTLEMAN', 'WEAPON_REPEATER_CARBINE' } }

Config.AgentModels     = { 'a_m_m_valtownfolk_01', 'a_m_m_sdtownfolk_01', 'a_m_m_rhdtownfolk_01' }
Config.PassengerModels = { 'a_f_m_valtownfolk_01', 'a_m_m_valtownfolk_01', 'a_f_m_sdtownfolk_01', 'a_m_m_sdtownfolk_01', 'a_m_m_rhdtownfolk_01', 'a_f_m_rhdtownfolk_01' }
