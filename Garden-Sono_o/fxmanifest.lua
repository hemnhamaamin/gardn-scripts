fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Sono'
author 'Garden Studios'
description 'Garden Sleep (Open Source) | https://discord.gg/Gardenstudios | A sleep need for roleplay: tiredness over real time, sleep or nap in any bed of the game with ALT, your own bed rests more, coffee, tonics and cigars hold it off, gradual effects and dream or nightmare screens (RSG Core)'
version '1.1.2'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'locale.lua' }
client_scripts { 'client/main.lua' }
server_scripts { '@Garden-UI/server/helpers.lua', 'server/main.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/fonts/*.woff' }

dependencies { 'Garden-UI', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'config.lua',
    'locale.lua',
    'server/main.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Sono' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
