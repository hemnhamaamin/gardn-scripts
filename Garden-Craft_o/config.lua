Config = {}

-- ============================================================================
--  Garden-Craft · configuração
--  • Um sistema de fabricação para a cidade toda, sem minijogo.
--  • Toda receita pode exigir BLUEPRINT (item). Os blueprints ficam na PASTA DE
--    RECEITAS (abre igual ao molho de chaves) para não encher a bolsa. A bancada lê
--    os blueprints soltos na bolsa e os que estão dentro das pastas.
--  • Central (/craft): uma aba por esquema. Abas "bancada" (Médico, Delegacia,
--    Ferreiro, Outros) são cadastradas inteiras aqui. Abas de script (Cozinha, Costura,
--    Perfumaria, Floricultura) mostram as receitas do script e cuidam dos blueprints
--    delas; o resto continua no painel do próprio script.
-- ============================================================================

Config.Language = 'pt'     -- 'pt' | 'en' (a pessoa troca no botão PT / EN)
Config.Debug    = false

-- quem abre a Central
Config.AdminCommand = 'craft'
Config.AdminAce     = 'command'
Config.AdminGroups  = { 'admin', 'god', 'superadmin' }
Config.AdminJobs    = { tester = 0 }

Config.MoneyLabel = '$'
Config.ImagePath  = GardenImagePath or 'nui://rsg-inventory/html/images/'

-- ----------------------------------------------------------------------------
-- Abas da Central
--   kind = 'bench'  -> bancadas e receitas cadastradas aqui
--   kind = 'script' -> receitas vêm do script (res); aqui só blueprints e registro
-- ----------------------------------------------------------------------------
Config.Tabs = {
    -- bancadas próprias (funcionam sozinhas) / own benches (work on their own)
    { id = 'medico',       kind = 'bench',  icon = 'cross',   label = { pt = 'Médico', en = 'Doctor' } },
    { id = 'delegacia',    kind = 'bench',  icon = 'badge',   label = { pt = 'Delegacia', en = 'Sheriff' } },
    { id = 'ferreiro',     kind = 'bench',  icon = 'anvil',   label = { pt = 'Ferreiro', en = 'Blacksmith' } },
    { id = 'cozinha',      kind = 'bench',  icon = 'pot',     label = { pt = 'Cozinha', en = 'Kitchen' } },
    { id = 'relojoaria',   kind = 'bench',  icon = 'clock',   label = { pt = 'Relojoaria', en = 'Watchmaker' } },
    { id = 'outros',       kind = 'bench',  icon = 'box',     label = { pt = 'Outros', en = 'Others' } },
    -- Cartório: não é bancada, é a loja dos blueprints (os locais são cadastrados nesta aba da Central)
    -- Registry: not a bench, it is the blueprint shop (its places are registered in this Central tab)
    { id = 'cartorio',     kind = 'shop',   icon = 'stamp',   label = { pt = 'Cartório', en = 'Registry' } },
    -- abas de outros scripts Garden Studios (só aparecem ligadas se o script estiver no servidor)
    -- tabs from other Garden Studios scripts (only active when that script is running)
    { id = 'perfumaria',   kind = 'script', res = 'Garden-Perfumaria',   icon = 'flask',   label = { pt = 'Perfumaria', en = 'Perfumery' } },
    { id = 'ilegal',       kind = 'script', res = 'Garden-Ilegal',       icon = 'flask',   label = { pt = 'Submundo', en = 'Underworld' } },
}

-- ----------------------------------------------------------------------------
-- Itens
-- ----------------------------------------------------------------------------
Config.Items = {
    blueprint = { name = 'garden_blueprint', image = 'document_rcm_inventor_plans.png', weight = 20,
                  label = { pt = 'Blueprint', en = 'Blueprint' },
                  desc = { pt = 'Receita de fabricação. Libera o item na bancada certa. Guarde na pasta de receitas.', en = 'Crafting recipe. Unlocks the item at the right bench. Keep it in the recipe folder.' } },
    folder    = { name = 'garden_pasta_receitas', image = 'folder_recipe_pamphlets.png', weight = 150,
                  label = { pt = 'Pasta de Receitas', en = 'Recipe Folder' },
                  desc = { pt = 'Guarda vários blueprints num lugar só. Use para abrir. Leva o nome do dono na etiqueta.', en = 'Keeps many blueprints together. Use it to open. Carries the owner name on its tag.' } },
    pen       = { name = 'garden_pena_tinta', image = 'provision_marys_fountain_pen.png', weight = 50,
                  label = { pt = 'Pena e Tinta', en = 'Quill & Ink' },
                  desc = { pt = 'Para copiar um blueprint da pasta (com papel). Gasta um pouco a cada cópia.', en = 'To copy a blueprint from the folder (with paper). Wears a little with each copy.' } },
    paper     = { name = 'garden_papel_receita', image = 'document_letter_shepherd.png', weight = 10, unique = false, useable = false,
                  label = { pt = 'Papel de Receita', en = 'Recipe Paper' },
                  desc = { pt = 'Folha em branco para copiar um blueprint.', en = 'Blank sheet to copy a blueprint.' } },
}
-- receitas dos scripts (Cozinha, Costura...) pedem blueprint por padrão? (cada uma pode mudar na Central)
Config.BlueprintDefault = true
Config.FolderMax = 40            -- blueprints numa pasta

-- cópia por escrivão: quem pode copiar (vazio = qualquer um)
-- a cópia vence junto com o original (mesma data)
Config.Copy = {
    Jobs     = {},               -- ex.: { escrivao = 0 }
    PenUses  = 5,                -- cópias por pena e tinta
    Seconds  = 12,               -- tempo escrevendo
}

-- ============================================================================
--  MAESTRIA (estrelas = habilidade do artesão, por aba/bancada)
--    • O blueprint LIBERA a receita e VENCE (a tinta apaga) depois de Config.Blueprint.Days dias.
--      Antes de vencer dá pra RENOVAR no Cartório. Venceu, compra outro ou usa uma cópia.
--    • Cada receita feita na aba soma prática. Começa em ★, chega em ★★ e ★★★.
--    • Estrelas = itens por receita feita (★ = 1 · ★★ = 2 · ★★★ = 3) e a bancada fica mais rápida.
--    • Receita pode pedir maestria mínima (Central → receita → Maestria mínima). Ex.: as 3★ da Relojoaria.
--    • Maestria não se compra: só se pratica. O dinheiro compra o papel (blueprint) no Engenheiro.
--  Enabled = false volta a regra antiga (as estrelas são o frescor do blueprint).
-- ============================================================================
Config.Mastery = {
    Enabled  = true,
    Need     = { [2] = 40, [3] = 150 },              -- receitas feitas NA ABA para chegar em ★★ / ★★★
    TimeMult = { [1] = 1.0, [2] = 0.85, [3] = 0.7 }, -- tempo da bancada por estrela
}

Config.Blueprint = { Days = 7 }                  -- dias até a tinta do blueprint apagar

-- ============================================================================
--  CARTÓRIO (aba "Cartório" da Central): onde a cidade compra, renova e copia blueprints
--    • Locais: Central → Cartório → Locais → Salvar aqui.
--    • Cada blueprint: Central → (aba da receita) → receita → Cartório:
--      à venda sim/não · preço · horário (ex.: só à noite) · jobs (só aparece pra quem tem o job).
--      Sem job = geral (todo mundo vê). Edição limitada continua valendo.
--    • Renovar: a tinta volta nova (conta os dias de novo). Só original.
--    • Cópia no cartório: o escrivão faz na hora. A cópia vence junto com o original.
--    • Papelaria: pasta de receitas, papel e pena.
-- ============================================================================
Config.Cartorio = {
    DefaultPrice = { [1] = 5.0, [2] = 15.0, [3] = 40.0 },   -- preço quando a receita não tem preço (por maestria pedida)
    -- 06/12: preço fixo por aba (vale por cima do preço da Central). Culinária toda a 2,50.
    -- Fixed price per tab (overrides the price set in the Central).
    TabPrice = { cozinha = 2.50 },   -- ex.: Cozinha toda a 2,50 / e.g. the whole Kitchen at 2.50
    Renew = { Mult = 0.5 },                                  -- renovar = 50% do preço do blueprint
    Copy  = { Mult = 0.35, Paper = true },                   -- cópia = 35% do preço + 1 Papel de Receita da pessoa
    Goods = {                                                -- papelaria
        { item = 'garden_pasta_receitas', price = 3.00 },
        { item = 'garden_papel_receita',  price = 0.25 },
        { item = 'garden_pena_tinta',     price = 1.50 },
    },
}

-- ============================================================================
--  REGRA DOS BLUEPRINTS (26/11) · aplicada sozinha em todas as receitas que pedem blueprint
--    • Todo mundo VÊ todos no Cartório (separados por categoria), mas só o ofício certo COMPRA.
--    • Comida e bebida (Cozinha) são de todos.
--    • Submundo: só aparece das 00h às 01h (fora disso nem aparece) e qualquer um compra.
--    • AllForSale = põe todas à venda.
--  Version: suba o número para reaplicar a regra em todas (o que a staff mudou na Central depois fica,
--  até subir o número de novo).
--  Abas sem job (false) ficam para todos. / Tabs set to false are for everyone.
-- ============================================================================
Config.BlueprintRules = {
    Version    = 1,
    AllForSale = true,
    TabJobs = {
        medico       = { medic = 0 },
        delegacia    = { sheriff = 0 },
        perfumaria   = false,
        cozinha      = false,   -- comida e bebida: de todos / food and drinks: everyone
        ferreiro     = false, relojoaria = false, outros = false,
        ilegal       = false,
    },
    Illegal = {
        Tabs  = { ilegal = true },
        Keys  = {},                             -- receitas avulsas ilegais / single illegal recipes: { ['tab:id'] = true }
        Hours = { 0, 1 },                       -- das 00h às 01h (hora do jogo)
    },
}

-- receitas de exemplo criadas sozinhas no 1º start (se a aba estiver vazia). Itens nativos do RDR.
-- example recipes created on first start (only if the tab is empty). Native RDR items.
-- Troque os nomes pelos itens do seu servidor / swap the names for your server items. Config.Seed = false desliga / turns off.
Config.Seed = {
    medico = {
        { label = 'Bandage', desc = 'Clean cloth for wounds.', cat = 'remedy', out = { item = 'bandage', n = 2 }, ing = { { 'consumable_herb_yarrow', 2 } }, anim = 'medico', minStars = 1 },
        { label = 'Medicine', desc = 'Bitter, but it works.', cat = 'remedy', out = { item = 'consumable_medicine', n = 1 }, ing = { { 'consumable_herb_ginseng', 1 }, { 'consumable_herb_yarrow', 1 } }, anim = 'medico', minStars = 1 },
    },
    cozinha = {
        { label = 'Camp Stew', desc = 'Meat, herbs and a slow fire.', cat = 'food', out = { item = 'consumable_meal_camp_stew_best', n = 1 }, ing = { { 'consumable_meat_game_cooked', 1 }, { 'consumable_herb_wild_carrots', 1 }, { 'consumable_herb_oregano', 1 } }, anim = 'preparo', minStars = 1 },
    },
}

-- bancada
Config.BenchRange  = 1.8
Config.FilaMax     = 10          -- máximo por pedido
Config.DefaultAnim = { scenario = 'WORLD_HUMAN_CROUCH_INSPECT' }
-- animações por tipo (receita pode escolher). dict/name ou scenario.
Config.Anims = {
    mesa    = { scenario = 'PROP_HUMAN_SEAT_CHAIR_CRAFTING' },
    preparo = { dict = 'mech_inventory@crafting@fallbacks', name = 'full_craft_and_stow', loop = true },
    mexer   = { scenario = 'WORLD_HUMAN_CROUCH_INSPECT' },
    medico  = { dict = 'mech_inventory@crafting@fallbacks', name = 'full_craft_and_stow', loop = true },
    forja   = { scenario = 'WORLD_HUMAN_HAMMER_TABLE' },
}
-- câmera de cena e prévia 3D em cima da mesa
Config.Scene = { Cam = true, Height = 1.15, Back = 0.55, Fov = 42.0, PreviewUp = 0.95, PreviewSpin = 18.0,
    -- local 3D marcado com a mira (Central → bancada → Prévia 3D)
    PrevDist = 0.9, PrevHeight = 0.35, PrevLook = 0.12, PrevLift = 0.02, PrevDummy = 'p_bottlejd01x',
    -- luz quente em cima do item que gira (Up = altura em metros, Power = força)
    Light = { On = true, Up = 0.9, R = 255, G = 196, B = 130, Range = 2.2, Power = 6.0 } }

-- Minijogo ao fabricar (28/11): vale para todos os ofícios que usam o Garden-Craft (cozinha, bebidas, perfumaria,
--   floricultura, camarim, ferraria...). Sequência de letras no cartão do Garden-UI; errou, só recomeça.
--   EveryUnit = false → só na 1ª unidade da fornada (as outras vão na barra). Enabled = false → só a barra.
Config.Minigame = { Enabled = true, Keys = 4, EveryUnit = false, Icon = 'mortar-pestle' }
