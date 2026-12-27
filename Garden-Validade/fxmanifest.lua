fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Validade'
author 'Garden Studios'
description 'Garden Expiry (Open Source) | https://discord.gg/Gardenstudios | Item expiry for RedM: every item gets a shelf life by category, never more than seven days; documents, keys and money never expire (RSG · VORP · Standalone)'
version '1.2.0'

shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua' }
server_scripts { '@Garden-UI/server/helpers.lua', 'server.lua' }

dependencies { 'Garden-UI', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'config.lua',
    'server.lua',
}
