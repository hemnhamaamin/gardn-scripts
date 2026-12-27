-- Garden Brand · entrega o Config.Brand para a interface (NUI) · sends Config.Brand to the UI
local function brand()
    local C = rawget(_G, 'Config') or rawget(_G, 'Cfg') or rawget(_G, 'config') or {}
    return C.Brand or {}
end
RegisterNUICallback('gvBrand', function(_, cb) cb(brand()) end)
