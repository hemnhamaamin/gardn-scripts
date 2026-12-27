fx_version 'cerulean'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
game 'rdr3'
lua54 'yes'

name 'Garden-Spawn'
author 'Garden Studios (base: rsg-spawn da RSG Framework)'
description 'Garden Spawn (Open Source) | https://discord.gg/Gardenstudios | Spawn selection for RedM: pick the first town with a camera flyover, seven towns with cards and tags (RSG)'
version '3.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}
client_scripts { 'client/client.lua' }
server_scripts { 'server/server.lua' }

ui_page 'html/index.html'
files {
    'html/index.html',
    'html/script.js',
    'html/garden-drag.js',
    'html/style.css',
    'html/fonts/*.woff',
    'html/img/*.png', 'html/img/*.webp',
}

dependencies { 'rsg-core', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/client.lua',
    'config.lua',
    'server/server.lua',
}

client_script 'garden_hide.lua'
