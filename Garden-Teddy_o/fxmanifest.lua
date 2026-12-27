fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Teddy'
author 'Garden Studios'
description 'Garden Teddy - pelúcias no ombro, no braço e na mão, com animações e aviõezinhos com hélice que voam ao redor / plushies on the shoulder, arm and hand, with animations and propeller toys that fly around you (Standalone · RSG · VORP)'
version '1.2.0'

shared_scripts {
    'config.lua',
    'locale.lua',
    'shared/data.lua',
}

client_scripts {
    'bridge/client.lua',
    'client/main.lua',
}

server_scripts {
    'bridge/server.lua',
    'server/main.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/fonts/*.woff',
    'html/img/*.png',
    'html/img/teddy/*.png',
    'stream/*.ytyp',
    'stream/*.ydr',
}

-- pelúcias 1-12 + ytyp de todas / plushies 1-12 + ytyp for all
data_file 'DLC_ITYP_REQUEST' 'stream/*.ytyp'
this_is_a_map 'yes'

-- Garden Studios · arquivos que ficam abertos (editáveis) depois do escrow
escrow_ignore {
    'config.lua',
    'locale.lua',
    'shared/data.lua',
    'bridge/*.lua',
}

-- Garden Brand (Config.Brand: nomes, títulos e cores / names, titles and colors)
client_script 'client/garden_brand.lua'
files { 'html/garden-brand.js' }

client_script 'garden_hide.lua'
provide 'Garden-Teddy' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
