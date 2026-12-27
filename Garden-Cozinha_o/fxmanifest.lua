fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Cozinha'
author 'Garden Studios'
description 'Garden Kitchen (Open Source) | https://discord.gg/Gardenstudios | Real cooking for your town: restaurants, saloons, bakeries and home kitchens, 39 recipes by station (stove, oven, prep table, bar), batches, cook levels, supplier, owner menu and sales counter, staff, vintage menu and an admin panel (RSG · VORP · Standalone)'
version '1.2.2'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'shared/locale.lua' }
client_scripts { '@Garden-UI/client/shop3d_bridge.lua',
    '@Garden-UI/client/place.lua', 'client/main.lua', 'client/admin.lua', 'client/places.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua', 'server/moveis.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/garden-drag.js', 'html/style.css', 'html/app.js', 'html/fonts/*.woff', 'html/img/*.png', 'html/img/*.webp' }

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/admin.lua',
    'client/main.lua',
    'client/places.lua',
    'config.lua',
    'server/main.lua',
    'server/moveis.lua',
    'shared/locale.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Cozinha' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
