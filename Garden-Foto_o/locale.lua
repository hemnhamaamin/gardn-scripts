-- ============================================================================
--  Garden Foto · textos / texts  (PT · EN)
--  Os textos da tela ficam em html/app.js (I18N). / Window texts live in html/app.js.
-- ============================================================================
Locale = {
    pt = {
        lang_set = 'Idioma do Modo Foto: português.',
        no_perm = 'Você não tem permissão para usar o Modo Foto.',
        blocked = 'Agora não dá para abrir o Modo Foto.',
        too_far = 'A câmera não pode ir tão longe de você.',
        saved = 'Salvo.', deleted = 'Apagado.',
        sent = 'Foto enviada.', send_fail = 'Não foi possível enviar a foto.', send_off = 'O envio de fotos está desligado neste servidor.', send_wait = 'Espere %ss para enviar outra foto.',
        no_shot = 'Galeria indisponível: instale o screenshot-basic. Use H para limpar a tela e tire o print (F12 / PrtSc).',
        pose_fail = 'Essa pose não carregou.',
        sug_foto = 'Modo Foto (câmera livre, filtros, bordas de cinema...)',
        sug_free = 'Câmera livre (TAB abre o painel do Modo Foto)',
        sug_lang = 'Modo Foto: idioma (pt | en)',
    },
    en = {
        lang_set = 'Photo Mode language: English.',
        no_perm = 'You are not allowed to use Photo Mode.',
        blocked = "You can't open Photo Mode right now.",
        too_far = "The camera can't go that far from you.",
        saved = 'Saved.', deleted = 'Deleted.',
        sent = 'Photo sent.', send_fail = 'Could not send the photo.', send_off = 'Photo sending is off on this server.', send_wait = 'Wait %ss to send another photo.',
        no_shot = 'Gallery unavailable: install screenshot-basic. Use H to clear the screen and take your screenshot (F12 / PrtSc).',
        pose_fail = "That pose didn't load.",
        sug_foto = 'Photo Mode (free camera, filters, cinematic bars...)',
        sug_free = 'Free camera (TAB opens the Photo Mode panel)',
        sug_lang = 'Photo Mode: language (pt | en)',
    },
}

function LT(lang, key, ...)
    local t = Locale[lang] or Locale[Config.Language] or Locale.pt
    local s = t[key] or Locale.pt[key] or key
    if type(s) == 'string' and select('#', ...) > 0 then
        local ok, r = pcall(string.format, s, ...)
        if ok then return r end
    end
    return s
end

-- rótulo bilíngue {pt=,en=} / bilingual label
function LL(v, lang)
    if type(v) ~= 'table' then return tostring(v or '') end
    return v[lang or Config.Language] or v.pt or v.en or ''
end
