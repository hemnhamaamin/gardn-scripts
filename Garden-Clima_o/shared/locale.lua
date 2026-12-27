-- ============================================================================
--  Garden Clima · textos (PT/EN). A tela tem os próprios textos em html/app.js.
-- ============================================================================
GCL_Locale = {
    pt = {
        no_perm      = 'Você não tem permissão.',
        saved        = 'Salvo.',
        applied      = 'Clima aplicado: %s',
        back_plan    = 'De volta à programação.',
        plan_saved   = '%s período(s) programado(s).',
        plan_auto    = '%s período(s) voltaram para o automático.',
        regen        = 'Automáticos gerados de novo (%s períodos).',
        season       = 'Estação: %s',
        clim_saved   = 'Clima salvo: %s',
        clim_del     = 'Clima apagado.',
        clim_bad     = 'Preencha o nome e os climas do jogo.',
        ev_start     = 'Evento iniciado: %s',
        ev_stop      = 'Evento encerrado.',
        clock_ok     = 'Relógio atualizado.',
        bul_sent     = 'Boletim publicado para a cidade.',
        bul_empty    = 'Escreva o título e a mensagem.',
        ed_pub       = 'Edição nº %s publicada!',
        ed_new       = '%s · nova edição nas bancas: "%s"',
        ed_empty     = 'Escreva a manchete da edição.',
        printed      = 'Você imprimiu %s exemplar(es) da edição nº %s.',
        no_money     = 'Dinheiro insuficiente.',
        inv_full     = 'Sua bolsa está cheia.',
        no_edition   = 'Ainda não saiu nenhuma edição.',
        auto_alert_t = 'Alerta meteorológico',
        auto_alert   = '%s previsto para as %s (em %s min). %s',
        sev_tip_3    = 'Evite estradas e campos abertos.',
        sev_tip_4    = 'Procure abrigo e fique em casa.',
        test_local   = 'Prévia só para você por %s segundos.',
        ext_blocked  = 'O script %s tentou mudar o clima e foi bloqueado (Config.Bridge).',
        weather_now  = 'Agora: %s · %s',
    },
    en = {
        no_perm      = 'You are not allowed to do that.',
        saved        = 'Saved.',
        applied      = 'Weather applied: %s',
        back_plan    = 'Back to the schedule.',
        plan_saved   = '%s period(s) scheduled.',
        plan_auto    = '%s period(s) back to automatic.',
        regen        = 'Automatic periods rolled again (%s).',
        season       = 'Season: %s',
        clim_saved   = 'Weather saved: %s',
        clim_del     = 'Weather deleted.',
        clim_bad     = 'Fill in the name and the game weathers.',
        ev_start     = 'Event started: %s',
        ev_stop      = 'Event ended.',
        clock_ok     = 'Clock updated.',
        bul_sent     = 'Bulletin published to the town.',
        bul_empty    = 'Write the title and the message.',
        ed_pub       = 'Edition #%s published!',
        ed_new       = '%s · new edition out now: "%s"',
        ed_empty     = 'Write the edition headline.',
        printed      = 'You printed %s copy(ies) of edition #%s.',
        no_money     = 'Not enough money.',
        inv_full     = 'Your bag is full.',
        no_edition   = 'No edition has been published yet.',
        auto_alert_t = 'Weather alert',
        auto_alert   = '%s expected at %s (in %s min). %s',
        sev_tip_3    = 'Avoid roads and open fields.',
        sev_tip_4    = 'Take shelter and stay indoors.',
        test_local   = 'Preview just for you for %s seconds.',
        ext_blocked  = 'Script %s tried to change the weather and was blocked (Config.Bridge).',
        weather_now  = 'Now: %s · %s',
    },
}

function GCL_T(key, lang, ...)
    local l = GCL_Locale[lang or Config.Language] or GCL_Locale.pt
    local s = l[key] or GCL_Locale.pt[key] or key
    if select('#', ...) > 0 then
        local ok, r = pcall(string.format, s, ...)
        if ok then return r end
    end
    return s
end
