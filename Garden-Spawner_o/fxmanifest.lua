fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

author 'Garden Studios'
description 'Garden Spawner - editor de mapas e mobilia para RedM'
version '1.2.0'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts {
    'config.lua',
}

client_scripts {
    'client/util.lua',
    'client/state.lua',
    'client/entities.lua',
    'client/lights.lua',
    'client/history.lua',
    'client/camera.lua',
    'client/tools.lua',
    'client/decor.lua',
    'client/nui.lua',
    'client/main.lua',
    'client/live.lua',
}

server_scripts {
    'server/storage.lua',
    'server/main.lua',
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/css/*.css',
    'web/js/*.js',
    'web/data/*.js',
    'web/img/*.png',
    'web/fonts/*.woff',
}

dependency '/assetpacks'

-- Garden Studios · arquivos que ficam abertos (editáveis) depois do escrow
escrow_ignore {
    'client/camera.lua',
    'client/decor.lua',
    'client/entities.lua',
    'client/garden_brand.lua',
    'client/history.lua',
    'client/lights.lua',
    'client/live.lua',
    'client/main.lua',
    'client/nui.lua',
    'client/state.lua',
    'client/tools.lua',
    'client/util.lua',
    'config.lua',
    'server/main.lua',
    'server/storage.lua',
}

-- Garden Brand (Config.Brand: nomes, títulos e cores / names, titles and colors)
client_script 'client/garden_brand.lua'
files { 'web/garden-brand.js' }

client_script 'garden_hide.lua'
provide 'Garden-Spawner' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
