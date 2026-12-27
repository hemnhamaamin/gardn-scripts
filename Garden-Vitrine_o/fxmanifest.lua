fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Vitrine'
author 'Garden Studios'
description 'Garden Vitrine - showcase of Garden maps with image, description and teleports, managed in-game by admins/testers (RSG) | https://discord.gg/ZdhpX2ZKgB'
version '1.0.2'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'locale.lua',
}
client_scripts { 'client/main.lua' }
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

ui_page 'html/index.html'
files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/fonts/*.woff',
    'html/img/*.png',
}

escrow_ignore { 'config.lua', 'locale.lua' }

dependencies { 'rsg-core', 'oxmysql', 'ox_lib' }

client_script 'garden_hide.lua'
provide 'Garden-Vitrine' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
