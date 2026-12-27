fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Comando'
author 'Garden Studios'
description 'Garden Command Box (Open Source) | https://discord.gg/Gardenstudios | Replaces the chat with a clean command box on T: suggestions with descriptions, Tab to complete, arrow history, and commands filtered by job and by the scripts you run (RSG · VORP · Standalone)'
version '1.2.1'

provide 'chat'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua' }
client_scripts { 'client.lua' }
server_scripts { '@Garden-UI/server/helpers.lua', 'server.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/style.css', 'html/app.js', 'html/fonts/*.woff' }

dependencies { 'Garden-UI', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client.lua',
    'config.lua',
    'server.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Comando' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
