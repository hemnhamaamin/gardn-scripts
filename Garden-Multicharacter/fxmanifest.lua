fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'

name 'Garden-Multicharacter'
author 'Garden Studios (base: rsg-multicharacter da RSG Framework)'
description 'Garden Multicharacter (Open Source) | https://discord.gg/Gardenstudios | Character selection for RedM: ghost characters on a theatre stage, VIP slots, starter money and kit (RSG)'
version '2.3.6'

ui_page "html/index.html"

client_scripts { 'client/main.lua',
    'client/feed.lua'
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/versionchecker.lua'
}

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/garden-drag.js',
    'html/fonts/*.woff',
    'html/img/*.png', 'html/img/*.webp',
}

dependencies {
    'rsg-core'
}

lua54 'yes'

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/feed.lua',
    'client/main.lua',
    'config.lua',
    'locales/ar.lua',
    'locales/el.lua',
    'locales/en.lua',
    'locales/es.lua',
    'locales/fr.lua',
    'locales/it.lua',
    'locales/pl.lua',
    'locales/pt-br.lua',
    'locales/sv.lua',
    'server/main.lua',
    'server/versionchecker.lua',
}

client_script 'garden_hide.lua'
