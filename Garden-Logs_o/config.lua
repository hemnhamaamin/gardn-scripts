-- ============================================================================
--  Garden Logs · config
--  Manda os logs do servidor para o Garden Bot (que separa nos canais do
--  Discord e guarda no banco para busca) ou, se o bot cair, direto para webhooks.
-- ============================================================================
Config = {}

Config.Language   = 'pt'            -- 'pt' | 'en'
Config.ServerName = 'Garden · Teste' -- aparece no rodapé de cada log

-- Endereço do bot, senha e webhooks ficam em config_server.lua (só o servidor lê).

Config.FlushInterval = 3000  -- ms entre os envios (junta os logs em lote)
Config.MaxBatch      = 50

-- Logs automáticos
Config.Auto = {
    entrada   = true,   -- conectou / carregou personagem
    saida     = true,   -- saiu (com motivo)
    morte     = true,   -- morreu (quem matou, causa, local)
    reviver   = true,   -- voltou a viver
    dinheiro  = true,   -- mudanças de dinheiro do RSG
    job       = true,   -- troca de job
    txadmin   = true,   -- kick, ban, warn, heal, anúncio do txAdmin
    recursos  = true,   -- script ligado / desligado
}
Config.MoneyMin = 50       -- só loga mudanças de dinheiro a partir deste valor
Config.MoneyIgnoreReasons = { 'paycheck', 'salario' }

-- Quem pode usar /logtest e /logstatus
Config.AdminGroups = { 'admin', 'god', 'superadmin' }
Config.AdminJobs   = { 'tester' }

Config.Locales = {
    pt = {
        connect = 'Conectando', loaded = 'Personagem carregado', drop = 'Saiu do servidor', reason = 'Motivo',
        died = 'Morreu', killed_by = 'Morto por', cause = 'Causa', place = 'Local', revived = 'Reviveu', self = 'Ele mesmo / ambiente',
        money_add = 'Recebeu dinheiro', money_remove = 'Perdeu dinheiro', money_set = 'Dinheiro definido', type = 'Tipo', amount = 'Valor',
        job = 'Job alterado', kicked = 'Expulso (txAdmin)', banned = 'Banido (txAdmin)', warned = 'Advertido (txAdmin)', healed = 'Curado (txAdmin)',
        announce = 'Anúncio (txAdmin)', by = 'Por', started = 'Script ligado', stopped = 'Script desligado',
        test = 'Teste do Garden Logs', no_perm = 'Sem permissão.', test_ok = 'Log de teste enviado: %s', status = 'Fila: %s · Enviados: %s · Falhas: %s · Último erro: %s',
    },
    en = {
        connect = 'Connecting', loaded = 'Character loaded', drop = 'Left the server', reason = 'Reason',
        died = 'Died', killed_by = 'Killed by', cause = 'Cause', place = 'Location', revived = 'Revived', self = 'Self / environment',
        money_add = 'Money received', money_remove = 'Money lost', money_set = 'Money set', type = 'Type', amount = 'Amount',
        job = 'Job changed', kicked = 'Kicked (txAdmin)', banned = 'Banned (txAdmin)', warned = 'Warned (txAdmin)', healed = 'Healed (txAdmin)',
        announce = 'Announcement (txAdmin)', by = 'By', started = 'Resource started', stopped = 'Resource stopped',
        test = 'Garden Logs test', no_perm = 'No permission.', test_ok = 'Test log sent: %s', status = 'Queue: %s · Sent: %s · Failed: %s · Last error: %s',
    },
}
