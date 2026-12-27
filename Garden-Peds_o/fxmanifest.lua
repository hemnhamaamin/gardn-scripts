fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Peds'
author 'Garden Studios'
description 'Garden VIP Peds (Open Source) | https://discord.gg/Gardenstudios | Sell peds to players: staff put a ped (custom ones too) on a character with an expiry, a panel with every active ped, renewals, outfit swap, notes, 24h expiry warnings and an automatic return to the old character when it ends (RSG Core)'
version '1.0.3'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'locale.lua' }
client_scripts { 'client/main.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/style.css', 'html/app.js', 'html/fonts/*.woff' }

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'config.lua',
    'locale.lua',
    'server/main.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Peds' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
