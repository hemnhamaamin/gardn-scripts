fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Jogos'
author 'Garden Studios'
description 'Garden Games (Open Source) | https://discord.gg/Gardenstudios | Poker (Texas Hold\'em), Blackjack against the house, Dominoes and Liar\'s Dice at real saloon tables, with native minigame animations, NPC locals that fill seats, staff-placed tables and portable table items (RSG · VORP · Standalone)'
version '1.0.2'

shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'locale.lua' }
client_scripts { 'client/freemark.lua', 'client/place.lua', 'client/main.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/cards.lua', 'server/main.lua', 'server/stake.lua', 'server/bots.lua', 'server/poker.lua', 'server/blackjack.lua', 'server/domino.lua', 'server/dice.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/style.css', 'html/app.js', 'html/fonts/*.woff', 'html/fonts/*.woff2', 'html/img/*.png' }

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/freemark.lua',
    'client/main.lua',
    'client/place.lua',
    'config.lua',
    'locale.lua',
    'server/blackjack.lua',
    'server/bots.lua',
    'server/cards.lua',
    'server/dice.lua',
    'server/domino.lua',
    'server/main.lua',
    'server/poker.lua',
    'server/stake.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Jogos' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
