Config = {}

Config.Language = 'pt'          -- 'pt' | 'en'
Config.MaxSuggestions = 6       -- quantas sugestões aparecem
Config.History = 20             -- comandos guardados (setas ↑ ↓)

Config.Text = {
  pt = { placeholder = 'Digite um comando' },
  en = { placeholder = 'Type a command' },
}

-- Só estes comandos aparecem nas sugestões (os outros continuam funcionando, só não aparecem).
-- res  = só mostra se o script estiver ligado
-- jobs = só mostra para quem tem um desses empregos
Config.Player = {
  -- personagem
  { cmd = 'me',            res = 'Garden-Me',           pt = 'Pensamentos: escreve o que seu personagem pensa ou faz', en = 'Thoughts: what your character thinks or does' },
  { cmd = 'e',             res = 'Garden-Poses',        pt = 'Faz uma pose (/e c para parar)',          en = 'Plays a pose (/e c to stop)' },
  { cmd = 'poses',         res = 'Garden-Poses',        pt = 'Painel de poses',                          en = 'Poses panel' },
  { cmd = 'posesroda',     res = 'Garden-Poses',        pt = 'Roda de poses',                            en = 'Poses wheel' },
  { cmd = 'sentar',        res = 'Garden-Poses',        pt = 'Sentar',                                   en = 'Sit down' },
  { cmd = 'roupa',         res = 'Garden-Camarim',      pt = 'Veste de novo a sua roupa salva',          en = 'Puts your saved outfit back on' },
  { cmd = 'armas',         res = 'rsg-weapons',      pt = 'Guarda as armas e itens de mão',           en = 'Holsters weapons and hand items' },
  { cmd = 'hud',           res = 'Garden-Hud',          pt = 'Traz a HUD de volta se ela sumiu',         en = 'Brings the HUD back' },
  { cmd = 'edithud',       res = 'Garden-Hud',          pt = 'Muda a posição da HUD',                    en = 'Moves the HUD' },
  { cmd = 'resethud',      res = 'Garden-Hud',          pt = 'Volta a HUD ao padrão',                    en = 'Resets the HUD' },
  { cmd = 'foto',          res = 'Garden-Foto',         pt = 'Modo foto',                                en = 'Photo mode' },
  { cmd = 'fotos',         res = 'Garden-Fotos',        pt = 'Seu álbum de fotos',                       en = 'Your photo album' },
  { cmd = 'meupassaporte', res = 'Garden-Passaporte',   pt = 'Abre o passaporte que você carrega',       en = 'Opens your passport' },
  { cmd = 'fecharnota',    res = 'Garden-Notas',        pt = 'Fecha o papel que te mostraram',           en = 'Closes the paper shown to you' },
  { cmd = 'pets',          res = 'Garden-Pets',         pt = 'Roda dos seus pets',                       en = 'Your pets wheel' },
  -- convivência
  { cmd = 'revistar',      res = 'Garden-Interacoes',   pt = 'Pede para revistar quem está perto',       en = 'Asks to search someone nearby' },
  { cmd = 'carregar',      res = 'Garden-Interacoes',   pt = 'Carrega no ombro quem está perto',         en = 'Carries someone nearby' },
  { cmd = 'soltar',        res = 'Garden-Interacoes',   pt = 'Solta quem você carrega',                  en = 'Drops who you carry' },
  { cmd = 'socorro',       res = 'Garden-CentralMedica', pt = 'Chama a Central Médica',                  en = 'Calls the Medical Center' },
  { cmd = 'denunciar',     res = 'Garden-Allowlist',    pt = 'Denuncia um jogador para a staff',         en = 'Reports a player to staff' },
  -- cidade
  { cmd = 'casa',          res = 'Garden-Imobiliaria',  pt = 'Menu da casa em que você está',            en = 'Menu of the house you are in' },
  { cmd = 'sairdecasa',    res = 'Garden-Imobiliaria',  pt = 'Sai da casa (se a porta não aparecer)',    en = 'Leaves the house' },
  { cmd = 'caixapostal',   res = 'Garden-Correio',      pt = 'Sua caixa postal',                         en = 'Your mailbox' },
  { cmd = 'tempo',         res = 'Garden-Clima',        pt = 'Clima agora e previsão do jornal',         en = 'Weather and forecast' },
  { cmd = 'resgatar',      res = 'Garden-Bufunfas',     pt = 'Resgata um código de Bufunfas',            en = 'Redeems a Bufunfas code' },
  { cmd = 'flora',         res = 'Garden-Flora',        pt = 'Bestiário da Flora',                       en = 'Flora bestiary' },
  { cmd = 'floricultura',  res = 'Garden-Floricultura', pt = 'Herbário: suas plantas e receitas',        en = 'Herbarium' },
  { cmd = 'grupo',         res = 'Garden-Ilegal',       pt = 'Painel do seu grupo',                      en = 'Your group panel' },
  -- empregos
  { cmd = 'plantao',       res = 'Garden-CentralMedica', jobs = { 'medic', 'delegacia' }, pt = 'Entra ou sai do plantão', en = 'Go on or off duty' },
  { cmd = 'centralmedica', res = 'Garden-CentralMedica', jobs = { 'medic' },     pt = 'Painel da Central Médica',   en = 'Medical Center panel' },
  { cmd = 'chamados',      res = 'Garden-CentralMedica', jobs = { 'medic' },     pt = 'Chamados do médico',         en = 'Doctor calls' },
  { cmd = 'delegacia',     res = 'Garden-Delegacia',     jobs = { 'delegacia' }, pt = 'Central da Delegacia',       en = 'Police central' },
  { cmd = 'alertas',       res = 'Garden-Delegacia',     jobs = { 'delegacia' }, pt = 'Alertas de crime',           en = 'Crime alerts' },
  { cmd = 'corretor',      res = 'Garden-Imobiliaria',   jobs = { 'corretor', 'escrivao' }, pt = 'Mesa do corretor', en = 'Realtor desk' },
}

-- Staff: estes empregos veem também todos os comandos do Painel do Tester (Garden-TesterPanel/shared/commands.lua)
Config.StaffJobs = { 'tester' }
