fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Imobiliaria'
author 'Garden Studios'
description 'Garden Real Estate | https://discord.gg/Gardenstudios | Imobiliária: casas vendidas pela porta de fora, interiores nativos em espaços separados (o mesmo interior vira várias casas), o comprador escolhe o interior, chaves, moradores, baús, móveis, corretor com comissão, contratos, escritura e códigos VIP com prazo | Open Source edition'
version '1.1.3'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'shared/locale.lua' }
client_scripts { '@Garden-UI/client/place.lua', 'client/main.lua', 'client/world.lua', 'client/moveis.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua', 'server/broker.lua', 'server/admin.lua', 'server/chaves.lua', 'server/moveis.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/garden-drag.js', 'html/style.css', 'html/app.js', 'html/garden-sfx.js', 'html/sfx/*.ogg', 'html/fonts/*.woff', 'html/img/*.png', 'html/img/*.webp' }

dependencies { 'ox_lib', 'oxmysql', 'Garden-UI' }

-- Garden Studios · arquivos que ficam abertos (editáveis) depois do escrow
escrow_ignore {
    'client/main.lua',
    'client/moveis.lua',
    'client/world.lua',
    'config.lua',
    'server/admin.lua',
    'server/broker.lua',
    'server/chaves.lua',
    'server/main.lua',
    'server/moveis.lua',
    'shared/locale.lua'
}

client_script 'garden_hide.lua'
provide 'Garden-Imobiliaria' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
