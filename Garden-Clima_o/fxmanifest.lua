fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Clima'
author 'Garden Studios'
description 'Garden Clima - weather & time center: 1 real hour = 24 game hours, two-weather mixing, smooth transitions, weekly schedule, custom climates, events, weather bulletins, newspaper forecast and weather items (Standalone · RSG · VORP)'
version '1.1.2'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', 'config.lua', 'shared/locale.lua', 'shared/climates.lua', 'shared/util.lua' }
client_scripts { 'client/world.lua', 'client/main.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/framework.lua', 'server/main.lua', 'server/engine.lua', 'server/news.lua', 'server/bridge.lua', 'server/base_teste.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/style.css', 'html/app.js', 'html/fonts/*.woff', 'html/img/*.png', 'html/img/*.jpg', 'html/data/*.json' }

dependencies { 'ox_lib', 'oxmysql' }

escrow_ignore {
    'client/garden_brand.lua',
    'client/main.lua',
    'client/world.lua',
    'config.lua',
    'server/bridge.lua',
    'server/engine.lua',
    'server/framework.lua',
    'server/main.lua',
    'server/news.lua',
    'shared/climates.lua',
    'shared/locale.lua',
    'shared/util.lua',
}

-- Garden Brand (Config.Brand: nomes, títulos e cores / names, titles and colors)
client_script 'client/garden_brand.lua'
files { 'html/garden-brand.js' }

client_script 'garden_hide.lua'
provide 'Garden-Clima' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
