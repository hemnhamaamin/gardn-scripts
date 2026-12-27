fx_version 'cerulean'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
game 'rdr3'
lua54 'yes'

name 'Garden-Me'
author 'Garden Studios'
description 'Garden Me (Open Source) | https://discord.gg/Gardenstudios | /me thought bubbles floating over the character\'s head, stacked, faded by distance and hidden behind walls (RSG · VORP · Standalone)'
version '1.1.1'

shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua' }

client_scripts { 'client/main.lua' }
server_scripts { '@Garden-UI/server/helpers.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-drag.js', 'html/style.css', 'html/app.js', 'html/fonts/*.woff2' }

dependencies { 'Garden-UI', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'config.lua',
    'server/main.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Me' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
