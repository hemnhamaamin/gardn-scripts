Config = {}

-- ============================================================================
--  Garden Mercado Noturno · mercado clandestino que só abre à noite
--  PT: a staff cadastra mercados (vários lugares possíveis, senha, estoque e
--      receptador). Toda noite cada mercado aparece num lugar sorteado, com
--      vendedor, lampiões e caixotes. Quem quer achar compra um boato com um
--      informante (local + senha). O estoque é limitado e muda de preço a cada
--      noite; a reputação libera mercadorias melhores. O receptador compra
--      objetos roubados, e às vezes a lei fica sabendo.
--  EN: staff register markets (several possible spots, password, stock and a
--      fence). Every night each market shows up at a random spot, with a vendor,
--      lanterns and crates. Informants sell rumors (spot + password). Stock is
--      limited and prices change each night; reputation unlocks better goods.
-- ============================================================================

Config.Language     = 'pt'
Config.AdminCommand = 'mercadonoturno'
Config.LangCommand  = 'mercado_idioma'
Config.AdminAce     = 'gardennightmarket.admin'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

Config.Money        = 'cash'
Config.MoneyLabel   = '$'
Config.CreateItems  = true

-- Horário / clock
--  'game' = relógio do jogo (o cliente informa a hora; padrão do RedM)
--  'real' = hora do servidor (os.date)
Config.Clock        = 'game'
Config.OpenHour     = 21           -- abre às / opens at
Config.CloseHour    = 5            -- fecha às / closes at
Config.SpawnDistance = 120.0       -- distância para montar as barracas / stalls appear within
Config.PriceSwing   = 20           -- variação de preço por noite (%) / nightly price swing
Config.RumorPrice   = 3.0          -- preço do boato / rumor price
Config.PasswordTries = 3           -- tentativas de senha por noite / password tries per night
Config.SellCooldown = 4            -- segundos entre vendas ao receptador / seconds between fence sales

-- Polícia / law
Config.LawJobs      = { 'sheriff', 'police', 'marshal', 'lawman' }
Config.AlertChance  = 15           -- % de chance de avisar a lei quando alguém vende ao receptador
Config.AlertBlipSeconds = 90

-- Reputação / reputation (pontos: 1 por $ gasto ou recebido, arredondado)
Config.Levels = {
    { at = 0,    pt = 'Estranho',    en = 'Stranger' },
    { at = 60,   pt = 'Conhecido',   en = 'Known face' },
    { at = 200,  pt = 'De confiança', en = 'Trusted' },
    { at = 500,  pt = 'Da casa',     en = 'Insider' },
}

-- Modelos permitidos na central (conferidos no jogo)
Config.VendorModels = { 'a_m_m_sdtownfolk_01', 'a_m_m_valtownfolk_01', 'u_m_m_valtownfolk_01', 'a_f_m_valtownfolk_01', 'a_m_o_sdupperclass_01' }
Config.InformantModels = { 'a_m_m_valtownfolk_01', 'a_m_m_sdtownfolk_01', 'u_m_m_valtownfolk_01' }
Config.StallProps = {
    table   = 'p_table04x',
    lantern = 'p_lanternstick09x',
    crate   = 'p_crate08x',
}

-- Itens do script / script items
Config.Items = {
    gm_jewels    = { pt = 'Joias roubadas',        en = 'Stolen jewelry',     w = 200 },
    gm_watch     = { pt = 'Relógio de ouro',       en = 'Gold pocket watch',  w = 150 },
    gm_silver    = { pt = 'Talheres de prata',     en = 'Silverware',         w = 600 },
    gm_papers    = { pt = 'Documentos falsos',     en = 'Forged papers',      w = 50 },
    gm_lockpick  = { pt = 'Gazua',                 en = 'Lockpick',           w = 50 },
    gm_crate     = { pt = 'Caixote de contrabando', en = 'Smuggled crate',    w = 4000 },
}

-- Valores iniciais para um mercado novo (a staff edita na central)
-- estoque: item:preço:quantidade:nível   ·   receptador: item:preço
Config.DefaultStock = 'gm_lockpick:4:10:1, gm_papers:18:4:2, gm_crate:35:2:3, gm_watch:60:1:4'
Config.DefaultFence = 'gm_jewels:12, gm_watch:22, gm_silver:9, gm_crate:20'
