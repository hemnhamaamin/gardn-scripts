fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Estabulo'
author 'Garden Studios'
description 'Garden Stable (Open Source) | https://discord.gg/Gardenstudios | Horses and wagons with stats and rarity (cash, gold bars or VIP), trainer course and horseshoes, farrier and horse tamer jobs, breeding with genetics, 30-day horse life, tack and wagon customization, bonding, sidesaddle (RSG · VORP · Standalone)'
version '1.6.3'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'shared/locale.lua', 'shared/tack.lua', 'shared/buffs.lua' }
client_scripts {
    '@Garden-UI/client/place.lua', 'client/main.lua', 'client/horse.lua', 'client/stable.lua', 'client/tack.lua', 'client/train.lua', 'client/tame.lua', 'client/breed.lua', 'client/admin.lua', 'client/wagon.lua', 'client/garupa.lua', 'client/lado.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua', 'server/jobs.lua', 'server/life.lua', 'server/wagon.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/garden-drag.js', 'html/style.css', 'html/app.js', 'html/horses.js', 'html/fonts/*.woff', 'html/img/*.png', 'html/img/*.webp' }

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/admin.lua',
    'client/breed.lua',
    'client/garupa.lua',
    'client/horse.lua',
    'client/lado.lua',
    'client/main.lua',
    'client/stable.lua',
    'client/tack.lua',
    'client/tame.lua',
    'client/train.lua',
    'client/wagon.lua',
    'config.lua',
    'server/jobs.lua',
    'server/life.lua',
    'server/main.lua',
    'server/wagon.lua',
    'shared/buffs.lua',
    'shared/locale.lua',
    'shared/tack.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Estabulo' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
