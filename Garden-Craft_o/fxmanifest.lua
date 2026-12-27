fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Craft'
author 'Garden Studios'
description 'Garden Craft | https://discord.gg/Gardenstudios | Fabricação da cidade num sistema só: bancadas por ofício, receitas por blueprint, maestria por prática, pasta de receitas, Cartório para comprar, renovar e copiar blueprints, prévia 3D e Central da staff com uma aba por ofício | Open Source edition'
version '1.2.1'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'locale.lua' }
client_scripts { '@Garden-UI/client/place.lua', 'client/main.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/style.css', 'html/app.js', 'html/garden-sfx.js', 'html/sfx/*.ogg', 'html/fonts/*.woff', 'html/img/*' }

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · arquivos que ficam abertos (editáveis) depois do escrow
escrow_ignore {
    'client/main.lua',
    'config.lua',
    'locale.lua',
    'server/main.lua'
}

client_script 'garden_hide.lua'
provide 'Garden-Craft' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
