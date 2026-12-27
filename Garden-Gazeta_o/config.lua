Config = {}

-- ============================================================================
--  Garden Gazette · jornal da cidade
--  PT: a redação (jobs de imprensa) escreve matérias, monta a edição com
--      manchete e classificados, publica e imprime exemplares. O povo compra
--      o jornal nas bancas (ALT no jornaleiro), lê as páginas no item e pode
--      publicar classificados. O dinheiro das vendas vai para o caixa do jornal.
--  EN: the newsroom (press jobs) writes articles, builds the edition with a
--      headline and classifieds, publishes and prints copies. People buy the
--      paper at the stands (ALT on the newsboy), read it from the item and can
--      post classified ads. Sales go to the newspaper fund.
-- ============================================================================

Config.Language      = 'pt'
Config.Command       = 'gazeta'            -- redação / newsroom
Config.AdminCommand  = 'gazeta_admin'      -- central da staff / staff central
Config.LangCommand   = 'gazeta_idioma'
Config.AdminAce      = 'gardengazette.admin'
Config.AdminGroups   = { 'admin', 'god', 'superadmin' }
Config.AdminJobs     = { tester = 0 }

-- Quem é da redação (job = grau mínimo) / newsroom jobs (job = minimum grade)
Config.PressJobs     = { jornal = 0, jornalista = 0, reporter = 0, newspaper = 0, tester = 0 }
-- Grau que publica edições, aprova classificados e mexe no caixa / grade that publishes, approves ads and uses the fund
Config.EditorGrade   = 2

Config.Money         = 'cash'
Config.MoneyLabel    = '$'
Config.CreateItems   = true

-- Valores iniciais (a central muda tudo isso no jogo) / defaults (editable in the central)
Config.Defaults = {
    name      = 'The Garden Gazette',
    motto     = 'Notícias da cidade, todos os dias',
    price     = 0.50,     -- preço do jornal / paper price
    adPrice   = 1.00,     -- preço do classificado / classified price
    printCost = 0.10,     -- custo por exemplar impresso (sai do caixa) / cost per printed copy (from the fund)
}

Config.MaxArticles   = 6        -- matérias por edição (além da manchete) / articles per edition (besides the headline)
Config.MaxAds        = 10       -- classificados por edição / classifieds per edition
Config.MaxPrint      = 200      -- exemplares por impressão / copies per print run
Config.BuyCooldown   = 3        -- segundos entre compras / seconds between purchases

Config.Categories = {
    { id = 'city',    pt = 'Cidade',     en = 'Town' },
    { id = 'law',     pt = 'Polícia',    en = 'Law' },
    { id = 'politics',pt = 'Política',   en = 'Politics' },
    { id = 'society', pt = 'Sociedade',  en = 'Society' },
    { id = 'trade',   pt = 'Comércio',   en = 'Trade' },
    { id = 'weather', pt = 'Tempo',      en = 'Weather' },
    { id = 'opinion', pt = 'Opinião',    en = 'Opinion' },
}

-- Jornaleiros (modelos do jogo) / newsboys (game models)
Config.StandModels = { 'a_m_m_sdtownfolk_01', 'a_m_m_valtownfolk_01', 'u_m_m_valtownfolk_01', 'a_f_m_valtownfolk_01', 'a_m_o_sdupperclass_01' }

-- Itens / items
Config.Items = {
    gz_newspaper = { pt = 'Jornal', en = 'Newspaper', w = 0.1 },
}
