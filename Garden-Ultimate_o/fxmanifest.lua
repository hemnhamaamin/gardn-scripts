fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'

author 'Garden Studios'
description 'Garden Ultimate - ferramenta completa para criadores RedM'
version '1.0.8'
lua54 'yes'

shared_scripts {
    'config.lua',
}

client_scripts {
    'client/core.lua',
    'client/world.lua',
    'client/tools/*.lua',
}

server_scripts {
    'server/storage.lua',
    'server/main.lua',
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/css/*.css',
    'web/js/*.js',
    'web/data/*.json',
    'web/img/*.png',
    'web/img/blips/*.png',
    'web/fonts/*.woff',
}

dependency '/assetpacks'

-- oxmysql é opcional: sem ele tudo é salvo em data/storage.json

-- Garden Studios · arquivos que ficam abertos (editáveis) depois do escrow
escrow_ignore {
    'config.lua',
}

-- Garden Brand (Config.Brand: nomes, títulos e cores / names, titles and colors)
client_script 'client/garden_brand.lua'
files { 'web/garden-brand.js' }

client_script 'garden_hide.lua'
provide 'Garden-Ultimate' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
