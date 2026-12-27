fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Pets'
author 'Garden Studios'
description 'Garden Pets | https://discord.gg/Gardenstudios | Pets com necessidades, personalidade, crescimento, nível e truques: loja com raros por estação, roda rápida, buscar a bola, caça ao tesouro, pássaros no ombro e na gaiola, comedouros e caminhas, veterinário, abrigo e painel do mestre | Open Source edition'
version '1.0.4'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts {
    'config.lua',
    'locale.lua',
    'shared/data.lua'
}

client_scripts {
    '@Garden-UI/client/place.lua',
    'bridge/client.lua',
    'client/main.lua',
    'client/interact.lua',
    'client/world.lua',
    'client/pets.lua',
    'client/play.lua',
    'client/regions.lua'
}

server_scripts {
    'server/limpeza.lua',
    'bridge/server.lua',
    'server/db.lua',
    'server/main.lua',
    'server/shop.lua',
    'server/pets.lua',
    'server/places.lua',
    'server/admin.lua',
    'server/regions.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html', 'html/garden-scroll.js',
    'html/style.css',
    'html/app.js',
    'html/garden-drag.js',
    'html/fonts/*.woff',
    'html/img/*.png', 'html/img/*.webp',
    'html/img/items/*.png',
    'html/sfx/*.ogg'
}

-- Garden Studios · arquivos que ficam abertos (editáveis) depois do escrow
escrow_ignore {
    'bridge/client.lua',
    'bridge/server.lua',
    'client/interact.lua',
    'client/main.lua',
    'client/pets.lua',
    'client/play.lua',
    'client/regions.lua',
    'client/world.lua',
    'config.lua',
    'locale.lua',
    'server/admin.lua',
    'server/db.lua',
    'server/limpeza.lua',
    'server/main.lua',
    'server/pets.lua',
    'server/places.lua',
    'server/regions.lua',
    'server/shop.lua',
    'shared/data.lua'
}

dependencies { 'Garden-UI' }

-- móveis de pet (ath_cat* / ath_dog*) na pasta stream / pet furniture in the stream folder
data_file 'DLC_ITYP_REQUEST' 'stream/ath_dog.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/ath_cat.ytyp'

client_script 'garden_hide.lua'
provide 'Garden-Pets' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
