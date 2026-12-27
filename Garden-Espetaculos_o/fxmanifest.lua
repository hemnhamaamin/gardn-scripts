fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Espetaculos'
author 'Garden Studios'
description 'Garden Shows | https://discord.gg/Gardenstudios | Teatro e cinema de Saint Denis: bilheteria, sessões com contagem, ingresso com assento e série, cartaz, bomboniere, porta que rasga o ingresso, números nativos do palco, filmes da lanterna mágica, câmera do palco, binóculo e painel da staff | Open Source edition'
version '1.2.1'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts {
    '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua',
    'config.lua',
    'locale.lua',
    'shared/stage.lua'
}

client_scripts {
    'client/freeplace.lua',
    'client/main.lua',
    'client/stage.lua',
    'client/cinema.lua',
    'client/cam.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html', 'html/style.css', 'html/app.js',
    'html/garden-drag.js', 'html/garden-scroll.js',
    'html/fonts/*.woff'
}

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · arquivos que ficam abertos (editáveis) depois do escrow
escrow_ignore {
    'client/cam.lua',
    'client/cinema.lua',
    'client/freeplace.lua',
    'client/main.lua',
    'client/stage.lua',
    'config.lua',
    'locale.lua',
    'server/main.lua',
    'shared/stage.lua'
}

client_script 'garden_hide.lua'
provide 'Garden-Espetaculos' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
