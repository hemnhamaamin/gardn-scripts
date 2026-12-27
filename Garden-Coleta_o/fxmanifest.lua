fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Coleta'
author 'Garden Studios'
description 'Garden Harvest (Open Source) | https://discord.gg/Gardenstudios | Hunting and woodcutting drops: skinning gives meat, lard, hides and feathers by animal group, chopping trees gives logs, resin, moss and bark, with a custom skinning prompt, star quality, tree charges and a staff drops editor (RSG Core)'
version '1.1.2'

shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'shared/locale.lua' }
client_scripts { '@Garden-UI/client/place.lua', 'client/dataview.lua', 'client/main.lua', 'client/hunt.lua', 'client/wood.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua', 'server/admin.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/garden-drag.js', 'html/style.css', 'html/app.js', 'html/fonts/*.woff', 'html/img/*.webp' }

dependencies { 'ox_lib', 'oxmysql', 'Garden-UI' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/dataview.lua',
    'client/hunt.lua',
    'client/main.lua',
    'client/wood.lua',
    'config.lua',
    'server/admin.lua',
    'server/main.lua',
    'shared/locale.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Coleta' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
