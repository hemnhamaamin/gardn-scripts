fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Gardenia'
author 'Garden Studios'
description 'Madame Gardenia (Open Source) | https://discord.gg/Gardenstudios | Travelling merchant for RedM in the style of Madam Nazar: moves around the map, buys herbs, flowers, orchids and berries, sells naturalist tools and rare perfume ingredients (RSG)'
version '1.1.2'

shared_script 'config.lua'
client_script 'client/main.lua'
server_script 'server/main.lua'

ui_page 'html/index.html'
files { 'html/index.html', 'html/style.css', 'html/app.js', 'html/fonts/*.woff', 'html/img/*.png' }

dependency 'rsg-core'

-- Garden Brand (Config.Brand: nomes, títulos e cores / names, titles and colors)
client_script 'client/garden_brand.lua'
files { 'html/garden-brand.js' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/garden_brand.lua',
    'client/main.lua',
    'config.lua',
    'server/main.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Gardenia' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
