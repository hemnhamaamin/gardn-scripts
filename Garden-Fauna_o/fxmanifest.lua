fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Fauna'
author 'Garden Studios'
description 'Garden Fauna (Open Source) | https://discord.gg/Gardenstudios | Fauna bestiary for RedM: 131 species, fish and horse breeds, 44 legendary animals, binoculars and camera, samples, feathers, collections with wax seals, rewards and ranking (RSG)'
version '1.0.3'

ui_page 'html/index.html'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/locale.lua',
    'shared/animals.lua',
    'shared/fish.lua',
    'shared/horses.lua',
    'shared/legendary.lua',
    'shared/regions.lua',
    'shared/collections.lua',
    'shared/index.lua',
}

client_scripts {
    'client/events.js',
    'client/util.lua',
    'client/main.lua',
    'client/study.lua',
    'client/kit.lua',
    'client/sedate.lua',
    'client/horses.lua',
    'client/feathers.lua',
    'client/legendary.lua',
    'client/admin.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/bridge.lua',
    'server/main.lua',
}

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/sketches.js',
    'html/fonts/*.woff2',
    'html/img/*.png',
}

dependencies {
    'rsg-core',
    'rsg-inventory',
    'ox_lib',
    'oxmysql',
}

-- Garden Brand (Config.Brand: nomes, títulos e cores / names, titles and colors)
client_script 'client/garden_brand.lua'
files { 'html/garden-brand.js' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/admin.lua',
    'client/feathers.lua',
    'client/garden_brand.lua',
    'client/horses.lua',
    'client/kit.lua',
    'client/legendary.lua',
    'client/main.lua',
    'client/sedate.lua',
    'client/study.lua',
    'client/util.lua',
    'config.lua',
    'server/bridge.lua',
    'server/main.lua',
    'shared/animals.lua',
    'shared/collections.lua',
    'shared/fish.lua',
    'shared/horses.lua',
    'shared/index.lua',
    'shared/legendary.lua',
    'shared/locale.lua',
    'shared/regions.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Fauna' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
