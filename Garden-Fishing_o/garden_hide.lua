-- Garden Studios · some toda a tela deste recurso no Modo Foto / hides this resource's UI in photo mode
AddEventHandler('garden:photoMode', function(on) SendNUIMessage({ action = 'gardenHideAll', on = on == true }) end)
CreateThread(function() Wait(1500) if LocalPlayer.state.photoMode then SendNUIMessage({ action = 'gardenHideAll', on = true }) end end)
