-- ============================================================================
--  Garden Cozinha · painel (/cozinha) e modo de colocar com a mira
-- ============================================================================
GCZ = GCZ or {}

-- kind: 'stove' | 'station' | 'supplier' | 'object'   cfg.props = lista de modelos (G troca)   cfg.npc = modelo do NPC
-- Usa o modo de colocar PADRÃO (Garden-UI place): clique coloca, roda/← → gira sem abrir a roda de armas,
-- ↑ ↓ sobe/desce, Ctrl ajuste fino, G troca modelo, dá para andar e correr; botão direito / X cancela.
-- Uses the standard placement (Garden-UI place). done(result) -> { x, y, z, h, prop } | nil
function GCZ.placeMode(kind, cfg, done)
    if GCZ.placing then return end
    GCZ.placing = true
    cfg = cfg or {}
    local models = {}
    if kind == 'supplier' then models = { (cfg.npc and cfg.npc ~= '') and cfg.npc or Config.Supplier.Npc }
    else for _, m in ipairs(cfg.props or {}) do models[#models + 1] = m end end
    if kind == 'station' or cfg.allowMap then table.insert(models, 1, '') end   -- '' = usar o móvel do mapa
    local first = nil
    if (kind == 'station' or cfg.allowMap) and cfg.prop then first = cfg.prop end
    CreateThread(function()
        if kind == 'prev3d' then models = { (Config.Scene or {}).Dummy or 'p_bottlejd01x' } end
        local titleKey = cfg.titleKey or (kind == 'stove' and 'place_stove' or (kind == 'supplier' and 'place_supplier' or 'place_station'))
        local r = GardenPlace({
            title = GCZ.T(titleKey), models = models, model = first, ped = kind == 'supplier',
            dist = kind == 'stove' and 6.0 or (kind == 'prev3d' and 15.0 or 30.0),
        })
        local result = nil
        if r and r.x then result = { x = r.x, y = r.y, z = r.z, h = r.h % 360.0, prop = r.model or '' } end
        GCZ.placing = false
        if done then done(result) end
    end)
end

-- ---------------------------------------------------------------------------
-- painel
-- ---------------------------------------------------------------------------
function GCZ.openAdmin(extra)
    local d = lib.callback.await('gcz:adminData', false)
    if not d then return end
    if extra then for k, v in pairs(extra) do d[k] = v end end
    GCZ.open('admin', d)
end
RegisterNetEvent('gcz:openAdmin', function() GCZ.openAdmin() end)

local ALLOWED = { adminData = true, adminPlaceSave = true, adminPlaceDelete = true, adminStationSave = true, adminStationDelete = true,
    adminSupplierSave = true, adminSupplierDelete = true, adminChefs = true, adminXp = true }
RegisterNUICallback('adm', function(d, cb)
    if not d or not ALLOWED[d.ev] then cb({}) return end
    cb({ r = lib.callback.await('gcz:' .. d.ev, false, d.data) })
end)

RegisterNUICallback('adminPlace', function(d, cb)
    cb('ok')
    GCZ.close()
    Wait(150)
    GCZ.placeMode(d.kind, d.cfg or {}, function(pos)
        GCZ.openAdmin()
        if pos then SendNUIMessage({ action = 'placed', kind = d.kind, pos = pos }) end
    end)
end)

RegisterNUICallback('adminHere', function(_, cb)
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    cb({ x = c.x, y = c.y, z = c.z, h = GetEntityHeading(ped) })
end)

RegisterNUICallback('adminTp', function(d, cb)
    cb('ok')
    local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
    if not x then return end
    GCZ.close()
    DoScreenFadeOut(300) Wait(350)
    SetEntityCoordsNoOffset(PlayerPedId(), x + 1.0, y, z + 0.3, false, false, false)
    Wait(500) DoScreenFadeIn(400)
end)
