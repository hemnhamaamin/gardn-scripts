fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'

name 'Garden-Market'
author 'Garden Studios'
description 'Garden Market (Open Source) | https://discord.gg/Gardenstudios | General market stalls with NPC vendors, daily restock and fixed prices, player-owned shops with their own stock and till, player listings, shopping cart and a 3D preview of every item (RSG · VORP · Standalone)'
version '1.5.1'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts {
    '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua',
    'config.lua',
    'shared/locale.lua'
}
client_scripts {
    '@Garden-UI/client/place.lua', '@Garden-UI/client/preview.lua', 'client/main.lua' }
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

ui_page 'html/index.html'
files {
    'html/index.html', 'html/garden-scroll.js', 'html/garden-drag.js',
    'html/style.css',
    'html/app.js', 'html/garden-sfx.js', 'html/sfx/*.ogg',
    'html/fonts/*.woff',
    'html/img/*.png', 'html/img/*.webp'
}

lua54 'yes'

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'config.lua',
    'server/main.lua',
    'shared/locale.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Market' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
