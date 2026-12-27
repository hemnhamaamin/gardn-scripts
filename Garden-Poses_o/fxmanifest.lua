fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Poses'
author 'Garden Studios'
description 'Garden Poses (Open Source) | https://discord.gg/Gardenstudios | Quick emote menu and sitting with a ghost preview: 229 native animations by category, 111 seat poses for chairs, benches, ground and more, favorites, a quick wheel, fixed seats placed by staff and /e commands (RSG · VORP · Standalone)'
version '1.1.3'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'shared/locale.lua', 'shared/anims.lua', 'shared/seats.lua' }
client_scripts { '@Garden-UI/client/place.lua', 'client/main.lua', 'client/sit.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/style.css', 'html/app.js', 'html/garden-drag.js', 'html/fonts/*.woff', 'html/img/*.png', 'html/img/*.webp' }

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'client/sit.lua',
    'config.lua',
    'server/main.lua',
    'shared/anims.lua',
    'shared/locale.lua',
    'shared/seats.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Poses' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
