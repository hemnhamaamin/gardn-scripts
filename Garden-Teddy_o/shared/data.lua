-- ============================================================================
--  Garden Teddy · lista das pelúcias / plushie list
--  id = número do modelo (ath_teddyN) e do item (gt_teddyN)
--  prop = hélice presa no corpo (pos = onde fica, axis = eixo de giro) / propeller attached to the body
--  Quer mudar um nome? Edite o label. / Want to rename? Edit the label.
-- ============================================================================
GT = GT or {}
GT.Teddies = {
    { id = 1, model = 'ath_teddy1', pack = 'base', cat = { pt = 'Halloween', en = 'Halloween' }, label = { pt = 'Ursinho Abóbora', en = 'Pumpkin Teddy' } },
    { id = 2, model = 'ath_teddy2', pack = 'base', cat = { pt = 'Halloween', en = 'Halloween' }, label = { pt = 'Ursinho Bruxa', en = 'Witch Teddy' } },
    { id = 3, model = 'ath_teddy3', pack = 'base', cat = { pt = 'Halloween', en = 'Halloween' }, label = { pt = 'Ursinho Morcego', en = 'Bat Teddy' } },
    { id = 4, model = 'ath_teddy4', pack = 'base', cat = { pt = 'Halloween', en = 'Halloween' }, label = { pt = 'Ursinho Fantasma', en = 'Ghost Teddy' } },
    { id = 5, model = 'ath_teddy5', pack = 'base', cat = { pt = 'Natal', en = 'Christmas' }, label = { pt = 'Ursinho Boneco de Neve', en = 'Snowman Teddy' } },
    { id = 6, model = 'ath_teddy6', pack = 'base', cat = { pt = 'Natal', en = 'Christmas' }, label = { pt = 'Ursinho Árvore de Natal', en = 'Christmas Tree Teddy' } },
    { id = 7, model = 'ath_teddy7', pack = 'base', cat = { pt = 'Natal', en = 'Christmas' }, label = { pt = 'Ursinho Coelho', en = 'Bunny Teddy' } },
    { id = 8, model = 'ath_teddy8', pack = 'base', cat = { pt = 'Natal', en = 'Christmas' }, label = { pt = 'Ursinho Rena', en = 'Reindeer Teddy' } },
    { id = 9, model = 'ath_teddy9', pack = 'base', cat = { pt = 'Natal', en = 'Christmas' }, label = { pt = 'Ursinho Estrela', en = 'Star Teddy' } },
    { id = 10, model = 'ath_teddy10', pack = 'base', cat = { pt = 'Natal', en = 'Christmas' }, label = { pt = 'Ursinho Papai Noel', en = 'Santa Teddy' } },
    { id = 11, model = 'ath_teddy11', pack = 'base', cat = { pt = 'Natal', en = 'Christmas' }, label = { pt = 'Ursinho Anjo', en = 'Angel Teddy' } },
    { id = 12, model = 'ath_teddy12', pack = 'base', cat = { pt = 'Natal', en = 'Christmas' }, label = { pt = 'Ursinho Elfo', en = 'Elf Teddy' } },
    { id = 13, model = 'ath_teddy13', pack = 'fazenda', cat = { pt = 'Fofos', en = 'Cute' }, label = { pt = 'Rena Fofinha', en = 'Cute Reindeer' } },
    { id = 14, model = 'ath_teddy14', pack = 'fazenda', cat = { pt = 'Fofos', en = 'Cute' }, label = { pt = 'Cavalinho Fofinho', en = 'Cute Pony' } },
    { id = 15, model = 'ath_teddy15', pack = 'fazenda', cat = { pt = 'Fofos', en = 'Cute' }, label = { pt = 'Alce Fofinho', en = 'Cute Moose' } },
    { id = 16, model = 'ath_teddy16', pack = 'fazenda', cat = { pt = 'Fofos', en = 'Cute' }, label = { pt = 'Burrinho Fofinho', en = 'Cute Donkey' } },
    { id = 17, model = 'ath_teddy17', pack = 'fazenda', cat = { pt = 'Fazenda', en = 'Farm' }, label = { pt = 'Cavalo', en = 'Horse' } },
    { id = 18, model = 'ath_teddy18', pack = 'fazenda', cat = { pt = 'Fazenda', en = 'Farm' }, label = { pt = 'Burro', en = 'Donkey' } },
    { id = 19, model = 'ath_teddy19', pack = 'fazenda', cat = { pt = 'Fazenda', en = 'Farm' }, label = { pt = 'Porquinho', en = 'Piglet' } },
    { id = 20, model = 'ath_teddy20', pack = 'fazenda', cat = { pt = 'Fazenda', en = 'Farm' }, label = { pt = 'Vaquinha', en = 'Little Cow' } },
    { id = 21, model = 'ath_teddy21', pack = 'fazenda', cat = { pt = 'Fazenda', en = 'Farm' }, label = { pt = 'Cabrinha', en = 'Little Goat' } },
    { id = 22, model = 'ath_teddy22', pack = 'fazenda', cat = { pt = 'Fazenda', en = 'Farm' }, label = { pt = 'Carneiro', en = 'Ram' } },
    { id = 23, model = 'ath_teddy23', pack = 'fazenda', cat = { pt = 'Fazenda', en = 'Farm' }, label = { pt = 'Ovelhinha', en = 'Little Sheep' } },
    { id = 24, model = 'ath_teddy24', pack = 'floresta', cat = { pt = 'Floresta', en = 'Forest' }, label = { pt = 'Urso', en = 'Bear' } },
    { id = 25, model = 'ath_teddy25', pack = 'floresta', cat = { pt = 'Floresta', en = 'Forest' }, label = { pt = 'Esquilo', en = 'Squirrel' } },
    { id = 26, model = 'ath_teddy26', pack = 'floresta', cat = { pt = 'Floresta', en = 'Forest' }, label = { pt = 'Lobo', en = 'Wolf' } },
    { id = 27, model = 'ath_teddy27', pack = 'floresta', cat = { pt = 'Floresta', en = 'Forest' }, label = { pt = 'Cervo', en = 'Deer' } },
    { id = 28, model = 'ath_teddy28', pack = 'floresta', cat = { pt = 'Floresta', en = 'Forest' }, label = { pt = 'Coelho', en = 'Rabbit' } },
    { id = 29, model = 'ath_teddy29', pack = 'floresta', cat = { pt = 'Floresta', en = 'Forest' }, label = { pt = 'Javali', en = 'Boar' } },
    { id = 30, model = 'ath_teddy30', pack = 'floresta', cat = { pt = 'Floresta', en = 'Forest' }, label = { pt = 'Raposa', en = 'Fox' } },
    { id = 31, model = 'ath_teddy31', pack = 'passaros', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Arara Azul', en = 'Blue Macaw' } },
    { id = 32, model = 'ath_teddy32', pack = 'passaros', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Arara Vermelha', en = 'Red Macaw' } },
    { id = 33, model = 'ath_teddy33', pack = 'passaros', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Cacatua Rosa', en = 'Pink Cockatoo' } },
    { id = 34, model = 'ath_teddy34', pack = 'passaros', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Cacatua Branca', en = 'White Cockatoo' } },
    { id = 35, model = 'ath_teddy35', pack = 'passaros', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Pardal', en = 'Sparrow' } },
    { id = 36, model = 'ath_teddy36', pack = 'passaros', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Pardal Pintado', en = 'Spotted Sparrow' } },
    { id = 37, model = 'ath_teddy37', pack = 'passaros', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Corvo', en = 'Crow' } },
    { id = 38, model = 'ath_teddy38', pack = 'passaros', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Pombo', en = 'Pigeon' } },
    { id = 39, model = 'ath_teddy39', pack = 'passaros', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Galinha', en = 'Hen' } },
    { id = 40, model = 'ath_teddy40', pack = 'passaros', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Galo', en = 'Rooster' } },
    { id = 41, model = 'ath_teddy41', pack = 'lagomar', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Pato', en = 'Mallard' } },
    { id = 42, model = 'ath_teddy42', pack = 'lagomar', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Ganso', en = 'Goose' } },
    { id = 43, model = 'ath_teddy43', pack = 'lagomar', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Gansa', en = 'Grey Goose' } },
    { id = 44, model = 'ath_teddy44', pack = 'lagomar', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Cisne Branco', en = 'White Swan' } },
    { id = 45, model = 'ath_teddy45', pack = 'lagomar', cat = { pt = 'Pássaros', en = 'Birds' }, label = { pt = 'Cisne Negro', en = 'Black Swan' } },
    { id = 46, model = 'ath_teddy46', pack = 'lagomar', cat = { pt = 'Mar', en = 'Sea' }, label = { pt = 'Golfinho Claro', en = 'Light Dolphin' } },
    { id = 47, model = 'ath_teddy47', pack = 'lagomar', cat = { pt = 'Mar', en = 'Sea' }, label = { pt = 'Golfinho Azul', en = 'Blue Dolphin' } },
    { id = 48, model = 'ath_teddy48', pack = 'voo', cat = { pt = 'Voo', en = 'Flight' }, label = { pt = 'Biplano do Ursinho', en = 'Teddy Biplane' }, flyer = true,
      prop = { model = 'ath_teddy49', pos = { -0.0008, -0.1716, 0.0867 }, axis = 'y' } },
    { id = 50, model = 'ath_teddy50', pack = 'voo', cat = { pt = 'Voo', en = 'Flight' }, label = { pt = 'Aviãozinho do Ursinho', en = 'Teddy Monoplane' }, flyer = true,
      prop = { model = 'ath_teddy51', pos = { 0.0006, -0.1422, 0.0963 }, axis = 'y' } },
    { id = 52, model = 'ath_teddy52', pack = 'voo', cat = { pt = 'Voo', en = 'Flight' }, label = { pt = 'Helicóptero do Ursinho', en = 'Teddy Helicopter' }, flyer = true,
      prop = { model = 'ath_teddy53', pos = { 0.0004, 0.0082, 0.2803 }, axis = 'z' } },
}

-- pelúcias próprias do servidor (Config.CustomTeddies) / server's own plushies
do
    local used = {}
    for _, t in ipairs(GT.Teddies) do used[t.id] = true end
    for _, c in ipairs(Config.CustomTeddies or {}) do
        local id = type(c) == 'table' and tonumber(c.id)
        if id and type(c.model) == 'string' and c.model ~= '' then
            if used[id] then
                print(('^3[Garden-Teddy] CustomTeddies: id %s já existe, escolha outro / id already in use, pick another^0'):format(id))
            else
                used[id] = true
                GT.Teddies[#GT.Teddies + 1] = {
                    id = id, model = c.model, pack = 'custom', custom = true,
                    cat = type(c.cat) == 'table' and c.cat or { pt = 'Extras', en = 'Extras' },
                    label = type(c.label) == 'table' and c.label or { pt = c.model, en = c.model },
                    flyer = c.flyer == true or nil,
                    prop = type(c.prop) == 'table' and c.prop or nil,
                }
            end
        end
    end
end

GT.ById = {}
for _, t in ipairs(GT.Teddies) do
    t.item = (Config.ItemPrefix or 'gt_teddy') .. t.id
    GT.ById[t.id] = t
end

-- recurso de cada pacote add-on / resource of each add-on pack
GT.PackRes = {
    base     = nil,                       -- vem dentro do script / ships inside the script
    fazenda  = 'Garden-Teddy-Fazenda',
    floresta = 'Garden-Teddy-Floresta',
    passaros = 'Garden-Teddy-Passaros',
    lagomar  = 'Garden-Teddy-LagoMar',
    voo      = 'Garden-Teddy-Voo',
}

local function running(res)
    local st = GetResourceState(res)
    return st == 'started' or st == 'starting'
end

-- true = sempre ligado · 'auto' = liga se o recurso do pacote estiver rodando · false = desligado
-- true = always on · 'auto' = on if the pack resource is running · false = off
function GT.Enabled(t)
    if t == nil then return false end
    local v = Config.Packs[t.pack]
    if t.pack == 'custom' then return v ~= false end
    if v == true then return true end
    if v == 'auto' then
        local res = GT.PackRes[t.pack]
        return res == nil or running(res)
    end
    return false
end

function GT.ByItem(name)
    local n = tonumber(tostring(name or ''):match('(%d+)$'))
    local t = n and GT.ById[n]
    if t and t.item == name then return t end
    return nil
end
