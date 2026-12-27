fx_version 'cerulean'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
game 'rdr3'
lua54 'yes'

name 'Garden-Memoria'
author 'Garden Studios'
description 'Garden Memory (Open Source) | https://discord.gg/Gardenstudios | A living town for RedM: every common NPC gets a name, birthday, trade, temper and family, remembers how each character treated them, spreads rumors and comes back as a nemesis (RSG · VORP · Standalone)'
version '1.0.1'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts {
    '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua',
    'config.lua',
    'shared/names.lua',
    'shared/locale.lua'
}
client_scripts { 'client/main.lua', 'client/nemesis.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }

ui_page 'html/index.html'
files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/fonts/*.woff2'
}

dependencies { 'ox_lib', 'oxmysql', 'Garden-UI' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'client/nemesis.lua',
    'config.lua',
    'server/main.lua',
    'shared/locale.lua',
    'shared/names.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Memoria' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
