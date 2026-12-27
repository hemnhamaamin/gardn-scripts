fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Roda'
author 'Garden Studios'
description 'Garden Weapon Wheel (Open Source) | https://discord.gg/Gardenstudios | A custom weapon wheel on TAB replacing the native one: equipped and satchel weapons, thrown weapons, ammo types per weapon and a quick items tab (RSG Core · rsg-inventory)'
version '1.1.2'

shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua' }

client_scripts { 'client/main.lua' }ui_page 'html/index.html'
files { 'html/index.html', 'html/style.css', 'html/app.js', 'html/fonts/*.woff' }

dependencies { 'Garden-UI', 'ox_lib' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/main.lua',
    'config.lua',
}
provide 'Garden-Roda' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
