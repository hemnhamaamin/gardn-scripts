fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Humor'
author 'Garden Studios'
description 'Garden Mood (Open Source) | https://discord.gg/Gardenstudios | Mood status for RedM: goes up with leisure (riding, fishing, trolley, radio, food, drink, bath, sleep) and down with hunger, thirst, no sleep, dirt and wounds (RSG · VORP · Standalone)'
version '1.1.0'

shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'locale.lua' }
client_scripts { 'client/main.lua' }
server_scripts { '@Garden-UI/server/helpers.lua', 'server/main.lua' }

dependencies { 'Garden-UI', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'config.lua',
    'locale.lua',
    'server/main.lua',
}
