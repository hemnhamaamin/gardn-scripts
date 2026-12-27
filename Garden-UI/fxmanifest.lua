fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-UI'
author 'Garden Studios'
description 'Garden UI | https://discord.gg/Gardenstudios | notificações, textos de interação, barras de progresso, menus, formulários e alertas no padrão Garden (substitui o visual do ox_lib e do rNotify)'
version '1.11.1'

shared_scripts { '@ox_lib/init.lua', 'config.lua', 'bridge/core.lua' }
client_scripts { 'client/main.lua', 'client/place.lua', 'client/voice.lua', 'client/minigame.lua', 'client/preview.lua', 'client/shop3d.lua'}
server_scripts { 'server/helpers.lua', 'server/store.lua', 'server/main.lua', 'models3d.lua', 'server/shop3d.lua'}

ui_page 'html/index.html'
files { 'bridge/core.lua', 'html/index.html', 'html/garden-scroll.js', 'html/garden-drag.js', 'html/style.css', 'html/minigame.css', 'html/minigame.js', 'html/app.js', 'html/garden-sfx.js', 'html/sfx/*.ogg', 'html/pv3d.js', 'html/garden-3d.js', 'client/shop3d_bridge.lua', 'client/preview.lua', 'client/place.lua', 'html/fonts/*.woff', 'html/img/*.png', 'html/img/*.webp' }

-- Garden Studios · abertos depois do escrow: o config e os arquivos que os outros scripts Garden carregam (@Garden-UI/...)
escrow_ignore { 'config.lua', 'bridge/core.lua', 'server/helpers.lua', 'client/place.lua', 'client/preview.lua', 'client/shop3d_bridge.lua' }

client_script 'garden_hide.lua'
