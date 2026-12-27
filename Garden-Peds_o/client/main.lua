-- Garden-Peds · cliente: só o painel (a troca do ped quem faz é o rsg-appearance: evento garden:setped:apply)
local open = false
RegisterCommand(Config.Commands.panel, function()
    if open then return end
    local d = lib.callback.await('gardenpeds:data', false)
    if not d then lib.notify({ description = PedsT(Config.Language, 'noperm'), type = 'error' }) return end
    open = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', data = d })
end, false)
RegisterNUICallback('close', function(_, cb) cb(1) open = false SetNuiFocus(false, false) end)
RegisterNUICallback('grant', function(d, cb) cb(lib.callback.await('gardenpeds:grant', false, d) or false) end)
RegisterNUICallback('renew', function(d, cb) cb(lib.callback.await('gardenpeds:renew', false, d.id, d.days) or false) end)
RegisterNUICallback('remove', function(d, cb) cb(lib.callback.await('gardenpeds:remove', false, d.id) or false) end)
RegisterNUICallback('outfit', function(d, cb) cb(lib.callback.await('gardenpeds:outfit', false, d.id, d.outfit) or false) end)
RegisterNUICallback('note', function(d, cb) cb(lib.callback.await('gardenpeds:note', false, d.id, d.note) or false) end)
RegisterNUICallback('refresh', function(_, cb) cb(lib.callback.await('gardenpeds:data', false) or false) end)
RegisterNUICallback('lang', function(d, cb) cb(1) TriggerServerEvent('gardenpeds:lang', d.lang) end)
AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() and open then SetNuiFocus(false, false) end end)
