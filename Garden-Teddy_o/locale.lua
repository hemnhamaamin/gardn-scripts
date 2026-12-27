-- ============================================================================
--  Garden Teddy · textos do jogo / in-game texts (o painel tem os textos dele em html/app.js)
-- ============================================================================
Locale = {
    pt = {
        lang_set      = 'Idioma das pelúcias: português.',
        not_installed = 'O modelo %s não está instalado no servidor.',
        no_item       = 'Você não tem essa pelúcia.',
        pack_off      = 'Esse pacote não está ativo neste servidor.',
        stored        = '%s foi guardado.',
        out           = '%s está com você. %s',
        hint_hold     = 'Segure %s para ajustar.',
        hint_toggle   = 'Aperte %s para ajustar.',
        hint_command  = 'Use /%s para ajustar.',
        given         = 'Entregue: %sx %s.',
        got           = 'Você ganhou: %s.',
        no_perm       = 'Sem permissão.',
        bad_args      = 'Use: /%s [id do jogador] [número da pelúcia] [quantidade]',
        copied        = 'Linha do config escrita no F8.',
        reset         = 'Posição voltou ao padrão.',
        nothing_out   = 'Nenhuma pelúcia fora.',
        lost_item     = '%s voltou para o inventário (item não encontrado).',
        calibrated    = 'Osso medido de novo.',
        expired       = '%s foi guardado sozinho (%s min). Use o item de novo para tirar.',
    },
    en = {
        lang_set      = 'Plushies language: English.',
        not_installed = 'Model %s is not installed on the server.',
        no_item       = 'You do not have this plushie.',
        pack_off      = 'This pack is not active on this server.',
        stored        = '%s was put away.',
        out           = '%s is with you. %s',
        hint_hold     = 'Hold %s to adjust.',
        hint_toggle   = 'Press %s to adjust.',
        hint_command  = 'Use /%s to adjust.',
        given         = 'Given: %sx %s.',
        got           = 'You got: %s.',
        no_perm       = 'No permission.',
        bad_args      = 'Use: /%s [player id] [plushie number] [amount]',
        copied        = 'Config line printed to F8.',
        reset         = 'Position back to default.',
        nothing_out   = 'No plushie out.',
        lost_item     = '%s went back (item not found).',
        calibrated    = 'Bone re-measured.',
        expired       = '%s was put away automatically (%s min). Use the item again to take it out.',
    },
}

function LL(t, lang)
    if type(t) ~= 'table' then return tostring(t or '') end
    return t[lang] or t.pt or t.en or ''
end

function LT(lang, key, ...)
    local l = Locale[lang] or Locale.pt
    local s = l[key] or Locale.pt[key] or key
    if select('#', ...) > 0 then
        local ok, r = pcall(string.format, s, ...)
        if ok then return r end
    end
    return s
end
