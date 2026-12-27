fx_version 'cerulean'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
game 'rdr3'
lua54 'yes'

name 'Garden-Fishing'
author 'Garden Studios'
description 'Garden Fishing (Open Source) | https://discord.gg/Gardenstudios | Complete fishing: rod, baits and lures that attract different fish, a real bite, a tension fight minigame, weight and star quality, fishing shops and fish markets set up in game (RSG Core)'
version '2.3.2'

shared_scripts {
    '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua',
    'config.lua',
    'shared/locale.lua'
}
client_scripts { '@Garden-UI/client/shop3d_bridge.lua',
    'client/natives.js',
    'client/main.lua',
    'client/fishing.lua'
}
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }

ui_page 'html/index.html'
files {
    'html/index.html', 'html/garden-scroll.js', 'html/garden-drag.js',
    'html/style.css',
    'html/app.js',
    'html/fonts/*.woff2'
}

dependencies { 'Garden-UI', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/fishing.lua',
    'client/main.lua',
    'config.lua',
    'server/main.lua',
    'shared/locale.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Fishing' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
