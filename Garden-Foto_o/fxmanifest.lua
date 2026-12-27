fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'Garden-Foto'
author 'Garden Studios'
description 'Garden Foto - Modo Foto profissional: câmera livre (/foto e /freecam), orbitar, lentes reais, inclinação, suavidade, filtros nativos do Modo Foto e gradações de cor, profundidade de campo, bordas de cinema, vinheta, grão, vazamento de luz, molduras, legenda, carimbo de data, grades, hora e clima locais, poses, expressões, luzes de estúdio, temporizador, visuais salvos e galeria / Professional photo mode (Standalone · RSG · VORP)'
version '1.1.1'

shared_script 'garden_alias.lua' -- exports com o nome oficial / exports under the store name
shared_scripts {
    'config.lua',
    'locale.lua',
}

client_scripts {
    'bridge/client.lua',
    'client/main.lua',
    'client/camera.lua',
    'client/look.lua',
    'client/lugares.lua',
}

server_scripts {
    'bridge/server.lua',
    'server/main.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/fonts/*.woff',
    'html/img/*.png',
    'html/sfx/*.ogg',
}

-- Garden Studios · arquivos que ficam abertos (editáveis) depois do escrow
escrow_ignore {
    'config.lua',
    'locale.lua',
}
provide 'Garden-Foto' -- outros scripts Garden acham este pelo nome oficial / other Garden scripts find it by its store name
