fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Menu'
author 'Garden Studios'
description 'Garden Menu (Open Source) | https://discord.gg/Gardenstudios | A custom pause menu on ESC/P: resume, map, player card and wallet, server news editable in game, keybinds, rules, links, settings and leave town, with a cinematic camera behind it (RSG Core)'
version '1.0.2'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua' }
client_scripts { 'client/main.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/garden-drag.js', 'html/style.css', 'html/app.js', 'html/fonts/*.woff', 'html/img/*.png', 'html/img/*.webp' }

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'config.lua',
    'server/main.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Menu' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
