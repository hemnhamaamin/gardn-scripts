fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Underworld'
author 'Garden Studios'
description 'Garden Underworld | https://discord.gg/Gardenstudios | Underground tunnel map + manhole script: choose your own entrances anywhere in the city, code minigame to pry the lid, own weather, fog, ambience and rats down below | Open Source edition'
version '1.3.1'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'locale.lua' }
client_scripts { 'client/freemark.lua', 'client/main.lua', 'client/ratos.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/style.css', 'html/app.js', 'html/fonts/*.woff', 'html/fonts/*.woff2', 'html/data/*.json', 'html/sfx/*.ogg', 'html/sfx/*.mp3', 'html/video/*.webm' }

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

escrow_ignore {
    'client/freemark.lua',
    'client/main.lua',
    'client/ratos.lua',
    'config.lua',
    'locale.lua',
    'server/main.lua'
}

client_script 'garden_hide.lua'
provide 'Garden-Underworld' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
