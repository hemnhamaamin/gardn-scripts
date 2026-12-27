fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Correio'
author 'Garden Studios'
description 'Garden Correio - cartas, telegramas, encomendas, pombo-correio, mural e carteiro (RSG)'
version '1.5.3'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', 'config.lua', 'shared/locale.lua' }
client_scripts { 'client/main.lua', 'client/letter.lua', 'client/pigeon.lua', 'client/carteiro.lua', 'client/admin.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/style.css', 'html/app.js', 'html/fonts/*.woff', 'html/img/*.png', 'html/img/*.jpg', 'html/img/*.webp' }

dependencies { 'rsg-core', 'rsg-inventory', 'ox_lib', 'oxmysql' }

-- Garden Studios · arquivos que ficam abertos (editáveis) depois do escrow
escrow_ignore {
    'config.lua',
}

-- Garden Brand (Config.Brand: nomes, títulos e cores / names, titles and colors)
client_script 'client/garden_brand.lua'
files { 'html/garden-brand.js' }

client_script 'garden_hide.lua'
provide 'Garden-Correio' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
