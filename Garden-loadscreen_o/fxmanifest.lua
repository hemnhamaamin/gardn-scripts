fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'

name 'Garden-Loadscreen'
author 'Garden Studios'
description 'Garden Loadscreen (Open Source) | https://discord.gg/Gardenstudios | A cinematic loading screen for RedM: a film reel of your server photos with stamps and case files, your server name and story, real loading progress, music or video background and an in-game preview with /loadscreen (any framework)'
version '4.3.1'

loadscreen 'html/index.html'
loadscreen_cursor 'yes'           -- mostra o mouse para os botões
loadscreen_manual_shutdown 'yes'  -- só fecha quando a seleção de personagem estiver pronta

-- a mesma página também abre dentro do jogo pelo /loadscreen (prévia)
ui_page 'html/index.html'
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua' }

client_script 'client.lua'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/config.js',
    'html/fonts.css',
    'html/fonts/*.woff2',
    'html/img/*.webp',
    'html/img/fotos/*.webp',
    'html/img/selos/*.webp',
    'html/video/*.webm',
    'html/music/*.mp3',
    'html/music/*.ogg'
}

dependencies { 'Garden-UI', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client.lua',
}

client_script 'garden_hide.lua'
