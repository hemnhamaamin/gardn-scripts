fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Moedas'
author 'Garden Studios'
description 'Garden Coins (Open Source) | https://discord.gg/Gardenstudios | Old coin album with 24 coins from crowns, empires, legends and secrets, rarity-weighted coin lots, a coin pouch for duplicates and YES/NO coins for secret messages (RSG · VORP · Standalone)'
version '1.0.3'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'locale.lua' }
client_scripts { 'client/main.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/bridge.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/style.css', 'html/app.js', 'html/garden-drag.js', 'html/fonts/*.woff2', 'html/img/*.webp', 'html/img/moedas/*.webp', 'html/sfx/*.ogg' }

dependencies { 'Garden-UI', 'oxmysql', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'config.lua',
    'locale.lua',
    'server/bridge.lua',
    'server/main.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Moedas' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
