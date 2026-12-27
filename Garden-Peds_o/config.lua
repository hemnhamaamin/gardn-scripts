-- ============================================================================
--  Garden-Peds · Garden Studios
--  Peds vendidos: a staff coloca um ped (do jogo ou custom) no personagem por um tempo.
--   • /peds abre o painel: Ativos (tempo que falta, renovar, trocar outfit, remover),
--     Novo ped, Histórico e Registro.
--   • Faltando Config.WarnDays dias, a pessoa recebe aviso a cada 24 h (quando estiver na cidade).
--   • Venceu: o personagem volta sozinho para o boneco de antes (a aparência antiga fica guardada).
--   • Um ped = até Config.MaxPerPed personagens ao mesmo tempo (28/11: 2, para RP de clone/sósia).
-- ============================================================================
Config = {}
Config.Language = 'pt'                          -- 'pt' | 'en' (troca no painel)
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { 'tester' }
Config.Commands = { panel = 'peds', mine = 'meuped', set = 'setped', unset = 'tirarped' }

Config.WarnDays   = 3          -- começa a avisar quando faltam estes dias
Config.WarnEvery  = 24         -- horas entre um aviso e outro
Config.CheckEvery = 5          -- minutos entre as conferências de vencimento
Config.MaxPerPed  = 2          -- 28/11: quantos personagens podem usar o mesmo ped ao mesmo tempo (1 = único)

-- prazos que aparecem como botão no painel (dias · 0 = permanente)
Config.Durations = { 7, 15, 30, 60, 90, 0 }

-- peds custom do servidor que aparecem na lista (além dos que o script acha na pasta [peds])
Config.CustomPeds = {
    -- 'nome_do_ped',
}
