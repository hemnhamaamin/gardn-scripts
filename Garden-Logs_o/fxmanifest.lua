fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Logs'
author 'Garden Studios'
description 'Logs do servidor RedM direto no Discord (via Garden Bot ou webhooks) · PT/EN'
version '1.0.0'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts {
    '@ox_lib/init.lua',
    '@Garden-UI/bridge/core.lua',
    'config.lua',
}

server_scripts {
    '@Garden-UI/server/helpers.lua',
    'config_server.lua',
    'server/main.lua',
}

client_scripts {
    'client/main.lua',
}

server_exports {
    'Log',
    'LogError',
    'PlayerInfo',
}
dependencies { 'Garden-UI', 'ox_lib' }
provide 'Garden-Logs' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
