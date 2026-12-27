fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Curral'
author 'Garden Studios'
description 'Garden Ranch (Open Source) | https://discord.gg/Gardenstudios | Pen animals that stay put (pigs, hens, cows), chores with native animations and small corner minigames: feed, milk, collect eggs, brush, fill troughs with a bucket, shovel manure, sweep, and beehives fed by nearby flowers (RSG · VORP · Standalone)'
version '2.1.2'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'locale.lua' }
client_scripts { '@Garden-UI/client/place.lua', 'client/main.lua', 'client/world.lua' }
server_scripts { 'server/limpeza.lua', 'server/bridge.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/style.css', 'html/app.js', 'html/admin.js', 'html/fonts/*.woff', 'html/img/*.png', 'html/img/*.webp' }

dependencies { 'Garden-UI', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'client/world.lua',
    'config.lua',
    'locale.lua',
    'server/bridge.lua',
    'server/limpeza.lua',
    'server/main.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Curral' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
