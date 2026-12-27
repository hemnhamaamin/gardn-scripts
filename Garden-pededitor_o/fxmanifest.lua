fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'

author 'Garden Studios'
description 'Garden Studios - Ped Editor'
version '3.1.0'
lua54 'yes'

shared_scripts {
    'game/shared/*.lua'
}

client_scripts {
    'game/client/*.lua'
}

server_scripts {
    'game/server/*.lua'
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/css/*.css',
    'web/js/*.js',
    'web/data/*.js',
    'web/img/*.png', 'web/img/*.webp',
    'web/img/tecidos/*.webp',
    'web/img/palettes/*.png',
    'web/fonts/*.woff'
}

escrow_ignore {
    'client/garden_brand.lua',
    'game/client/client.lua',
    'game/server/server.lua',
    'game/shared/shared.lua',
}

dependency '/assetpacks'

-- Garden Brand (Config.Brand: nomes, títulos e cores / names, titles and colors)
client_script 'client/garden_brand.lua'
files { 'web/garden-brand.js' }

client_script 'garden_hide.lua'
provide 'Garden-pededitor' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
