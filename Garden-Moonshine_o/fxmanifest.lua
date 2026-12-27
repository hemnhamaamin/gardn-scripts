fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Moonshine'
author 'Garden Studios'
description 'Garden Moonshine (Open Source) | https://discord.gg/Gardenstudios | Moonshine for RedM: secret cellar shacks, mash barrel, still with ten recipes, wagon deliveries, speakeasy bar with a band, upgrades and partners (RSG)'
version '1.0.3'

shared_scripts { '@ox_lib/init.lua', 'config.lua', 'shared/core.lua', 'shared/locale.lua' }
client_scripts { 'client/main.lua', 'client/shack.lua', 'client/fx.lua', 'client/delivery.lua', 'client/place.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/style.css', 'html/app.js', 'html/fonts/*.woff', 'html/img/*.png' }

dependencies { 'rsg-core', 'rsg-inventory', 'ox_lib', 'oxmysql' }
-- Garden-UI (opcional / optional): menu do ALT no padrão Garden

-- Garden Brand (Config.Brand: nomes, títulos e cores / names, titles and colors)
client_script 'client/garden_brand.lua'
files { 'html/garden-brand.js' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/delivery.lua',
    'client/fx.lua',
    'client/garden_brand.lua',
    'client/main.lua',
    'client/place.lua',
    'client/shack.lua',
    'config.lua',
    'server/main.lua',
    'shared/core.lua',
    'shared/locale.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Moonshine' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
