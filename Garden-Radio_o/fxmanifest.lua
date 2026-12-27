fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Radio'
author 'Garden Studios'
description 'Garden Radio (Open Source) | https://discord.gg/Gardenstudios | Live broadcast studio with real voice, loudspeaker posts, vintage table radios with frequencies and cassette tapes, wall telephones with rotary dial and phone book, antennas that wear out and a radio technician job (RSG · VORP · Standalone · pma-voice)'
version '1.9.2'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts { '@ox_lib/init.lua', '@Garden-UI/bridge/core.lua', 'config.lua', 'shared/locale.lua' }
client_scripts { 'client/main.lua', 'client/broadcast.lua', 'client/radio.lua', 'client/phone.lua', 'client/repair.lua', 'client/admin.lua', 'client/poles.lua', 'client/estudio.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua', 'server/voice.lua', 'server/estudio.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/garden-scroll.js', 'html/style.css', 'html/app.js', 'html/discoteca.js', 'html/radio-vintage.js', 'html/garden-drag.js', 'html/fonts/*.woff', 'html/img/*.png', 'html/img/*.webp', 'html/audio/*.mp3', 'html/audio/*.ogg', 'html/audio/*.webm',
    'html/audio/fitas/fita1/*.mp3', 'html/audio/fitas/fita2/*.mp3', 'html/audio/fitas/fita3/*.mp3',
    'html/audio/fitas/fita4/*.mp3', 'html/audio/fitas/fita5/*.mp3', 'html/audio/fitas/fita1888/*.mp3' }

-- Os props (antena, poste, rádio, telefone) ficam no recurso [props]/Ath-radio, que já registra o garden_radio_props.ytyp.
-- Esta linha pedia o MESMO ytyp numa pasta stream que não existe aqui (registro duplicado e vazio). Desligada em 23/11/2026.
-- data_file 'DLC_ITYP_REQUEST' 'stream/garden_radio_props.ytyp'

dependencies { 'Garden-UI', 'ox_lib', 'oxmysql' }

-- Garden Studios · edição Open Source: todo o código fica aberto
escrow_ignore {
    'client/admin.lua',
    'client/broadcast.lua',
    'client/estudio.lua',
    'client/main.lua',
    'client/phone.lua',
    'client/poles.lua',
    'client/radio.lua',
    'client/repair.lua',
    'config.lua',
    'server/estudio.lua',
    'server/main.lua',
    'server/voice.lua',
    'shared/locale.lua',
}

client_script 'garden_hide.lua'
provide 'Garden-Radio' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
