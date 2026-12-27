fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Narrador'
author 'Garden Studios'
description 'Garden Narrator (Open Source) | https://discord.gg/Gardenstudios | A story director panel for server owners: NPC crime scenes and hostages, recorded ghost echoes, red Eagle Eye trails, clues with photos and items, black and white events and radio hijacks (RSG · VORP · Standalone)'
version '1.2.2'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua', 'server/extra.lua', 'server/catalog.lua' }
client_scripts { '@Garden-UI/client/place.lua', '@Garden-UI/client/preview.lua', 'client/main.lua', 'client/extra.lua', 'client/preview.lua' }
ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/style.css', 'html/app.js', 'html/data/*.js', 'html/fonts/*.woff', 'html/audio/*' }

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/extra.lua',
    'client/main.lua',
    'client/preview.lua',
    'config.lua',
    'server/catalog.lua',
    'server/extra.lua',
    'server/main.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Narrador' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
