fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Ilegal'
author 'Garden Studios'
description 'Garden Illegal (Open Source) | https://discord.gg/Gardenstudios | Underworld for RedM: contacts and contracts, reputation, crew groups, lockpick minigame, safes and bombs, loot, fence, rumors, case notebook for the law and NPC police (RSG · VORP · Standalone)'
version '1.8.2'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'shared/locale.lua' }
client_scripts { '@Garden-UI/client/shop3d_bridge.lua',
    '@Garden-UI/client/place.lua', 'client/main.lua', 'client/crime.lua', 'client/ladder.lua', 'client/zipline.lua', 'client/contracts.lua', 'client/admin.lua', 'client/stress.lua', 'client/npcpolice.lua', 'client/labitems.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua', 'server/profile.lua', 'server/crime.lua', 'server/contracts.lua', 'server/groups.lua', 'server/npcpolice.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/garden-drag.js', 'html/style.css', 'html/app.js', 'html/garden-sfx.js', 'html/sfx/*.ogg', 'html/fonts/*.woff', 'html/img/*.png', 'html/img/*.webp', 'html/img/*.jpg' }

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/admin.lua',
    'client/contracts.lua',
    'client/crime.lua',
    'client/labitems.lua',
    'client/ladder.lua',
    'client/main.lua',
    'client/npcpolice.lua',
    'client/stress.lua',
    'client/zipline.lua',
    'config.lua',
    'server/contracts.lua',
    'server/crime.lua',
    'server/groups.lua',
    'server/main.lua',
    'server/npcpolice.lua',
    'server/profile.lua',
    'shared/locale.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Ilegal' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
