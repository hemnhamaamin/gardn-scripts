fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Itens'
author 'Garden Studios'
description 'Garden Items (Open Source) | https://discord.gg/Gardenstudios | Native usable items for RedM: canned food, tonics, snake oil, tobacco, whiskey, horse care, baits and pocket watch with native animation, prop and effect (RSG · VORP · Standalone)'
version '1.0.1'

shared_scripts {
    '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua',
    'shared/config.lua',
    'shared/locale.lua'
}
client_scripts {
    'client/dataview.lua',
    'client/main.lua',
    'client/diag.lua'
}
server_scripts {
    'server/main.lua'
}

dependencies { 'Garden-UI', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/dataview.lua',
    'client/diag.lua',
    'client/main.lua',
    'server/main.lua',
    'shared/config.lua',
    'shared/locale.lua',
}
