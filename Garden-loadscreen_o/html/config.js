/* ==========================================================================
   Garden Studios · Loadscreen — CONFIGURAÇÃO
   Edite só este arquivo. Para ver a tela dentro do jogo: /loadscreen (ESC fecha).
   ========================================================================== */
window.GARDEN_LOADSCREEN = {

    // 'pt' = Português | 'en' = English
    language: 'pt',

    // ---------------- bloco da direita ----------------
    year: '1888',
    logo: { caps: 'Garden', script: 'Studios', since: 'since' },   // nome do servidor: caps (letras grandes) + script (letra cursiva) / server name
    tagline: {
        pt: ['Garden Studios apresenta • Temporada 01'],
        en: ['Garden Studios presents • Season 01'],
    },
    about: {
        pt: "Bem-vindo à cidade. Escreva aqui a história do seu servidor: o que aconteceu, quem manda e o que espera quem chega.",
        en: "Welcome to town. Write your server's story here: what happened, who rules and what awaits newcomers.",
    },

    // ---------------- fotos do carretel ----------------
    // A tela tenta primeiro a lista da galeria (photosUrl). Se não der, usa as fotos daqui.
    photosUrl: '',   // opcional: link de um JSON com a lista de fotos / optional JSON list of photos
    photoHoldMs: 6500,      // quanto tempo cada foto fica parada
    photos: [
        { img: 'img/fotos/foto01.webp', title: { pt: 'Arquivo nº 001', en: 'File no. 001' }, text: { pt: "Às 02h14, todas as câmeras do setor leste perderam o sinal. Quando as imagens retornaram, havia uma pessoa a mais no corredor. Nenhum registro mostra sua entrada.", en: "At 2:14 a.m., every camera in the east wing lost signal. When the images came back, there was one more person in the hallway. No record shows them coming in." } },
        { img: 'img/fotos/foto02.webp', title: { pt: 'Arquivo nº 002', en: 'File no. 002' }, text: { pt: "A primeira morte foi considerada um caso isolado. A segunda, uma coincidência. Depois da terceira, ninguém mais conseguiu dormir com as luzes apagadas.", en: "The first death was considered an isolated case. The second, a coincidence. After the third, no one could sleep with the lights off anymore." } },
        { img: 'img/fotos/foto03.webp', title: { pt: 'Arquivo nº 003', en: 'File no. 003' }, text: { pt: "Local: Saint Denis\nOcorrência: Homicídio\nSuspeitos: Não identificados\nSituação: Investigação em andamento", en: "Place: Saint Denis\nIncident: Homicide\nSuspects: Unidentified\nStatus: Investigation ongoing" } },
        { img: 'img/fotos/foto04.webp', title: { pt: 'Arquivo nº 004', en: 'File no. 004' }, text: { pt: "Não foi a primeira vez que ouvimos passos durante a madrugada. Foi a primeira vez que encontramos sangue onde não havia ninguém.", en: "It was not the first time we heard footsteps in the middle of the night. It was the first time we found blood where no one had been." } },
    ],

    // selos colados nas pontas das fotos (sorteados a cada foto)
    stamps: [
        'img/selos/alcachofra_vaso.webp',
        'img/selos/amor_perfeito.webp',
        'img/selos/avenca.webp',
        'img/selos/azaleia.webp',
        'img/selos/betta.webp',
        'img/selos/borboleta.webp',
        'img/selos/buque_silvestre.webp',
        'img/selos/cacto.webp',
        'img/selos/campanulas.webp',
        'img/selos/carpas.webp',
        'img/selos/cavalo.webp',
        'img/selos/costela_adao.webp',
        'img/selos/folhas.webp',
        'img/selos/gerberas.webp',
        'img/selos/girassois_vaso.webp',
        'img/selos/girassol.webp',
        'img/selos/girassol_gravura.webp',
        'img/selos/lirios.webp',
        'img/selos/lua.webp',
        'img/selos/maca.webp',
        'img/selos/margarida.webp',
        'img/selos/margarida_seca.webp',
        'img/selos/ninfeias.webp',
        'img/selos/outono.webp',
        'img/selos/peonia.webp',
        'img/selos/pomba.webp',
        'img/selos/relogio.webp',
        'img/selos/rosa_azul.webp',
        'img/selos/rosa_azul_fantasia.webp',
        'img/selos/rosa_dourada.webp',
        'img/selos/rosas_secas.webp',
        'img/selos/xadrez.webp',
    ],

    // ---------------- botões (canto inferior direito) ----------------
    // icon: 'discord' | 'site' | 'store'
    buttons: [
        { pt: 'Discord', en: 'Discord', url: 'https://discord.gg/SEU-CONVITE', icon: 'discord' },
        { pt: 'Site',    en: 'Website', url: 'https://seu-site.com',       icon: 'site' },
    ],

    // ---------------- fundo e música ----------------
    video: 'video/fundo.webm',
    // música e vídeo vêm da mídia da equipe (Cloudflare, carrega rápido); se não abrir, usa o arquivo daqui
    music: { url: '', file: '', volume: 0.35 },   // coloque a sua música em html/music/ (use só músicas que você pode usar) / put your own music in html/music/
    // vídeo novo (24/11) fica no arquivo daqui (video/fundo.webm). Para servir pela mídia da equipe, suba o arquivo lá e cole o link aqui.
    videoUrl: '',
    videoBlur: 0,      // desfoque do vídeo em px (0 = nítido; o vídeo novo já vem com brilho de vidro)
    videoDim: 0.62,    // brilho do vídeo (1 = original, menor = mais escuro)
    // mapa de curvas de nível que os círculos da linha vão desenhando e apagando
    topo: { on: false, label: '1888', opacity: 0.32, draw: 16, hold: 5, erase: 11 },
    glitchEvery: [5, 11], // interferência de TV: a cada X a Y segundos
};
