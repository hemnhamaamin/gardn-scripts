fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'

name 'Garden-Tesouro'
author 'Garden Studios'
description 'Garden Treasure (Open Source) | https://discord.gg/Gardenstudios | Treasure hunts with parchment maps, riddles, a live compass, shovels and buried chests: several spots per treasure, loot tables, tiers, map dealers, hunter ranking and a central · RSG · VORP · Standalone · PT/EN'
version '1.0.3'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua' }
client_scripts { 'client/main.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/style.css', 'html/app.js', 'html/garden-scroll.js', 'html/garden-drag.js', 'html/fonts/*', 'html/img/*', 'inventory_images/*' }

dependencies { 'ox_lib', 'oxmysql', 'Garden-UI' }
lua54 'yes'
-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'config.lua',
    'server/main.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Tesouro' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
