---------------------------------------------------------------------------
-- Garden Fauna · cliente · ferramentas de admin
--   distrito atual · preview de lendário
---------------------------------------------------------------------------
function GC.AdminRegion()
    if not GC.IsAdmin then return end
    local pc = GetEntityCoords(PlayerPedId())
    local h = GC.DistrictHash(pc)
    local r, town = GC.Region(pc)
    local msg = GT('region_info', town and town.name or '-', tostring(h), r and r.name or '?')
    print('[Garden-Fauna] ' .. msg .. (' · coords %.1f, %.1f, %.1f'):format(pc.x, pc.y, pc.z))
    GC.Toast('info', msg)
end
RegisterCommand('faunaregiao', function() GC.AdminRegion() end, false)

-- preview de lendário: troca a pelagem com as setas pra achar o número certo
function GC.AdminLegendPreview(id)
    if not GC.IsAdmin then return end
    local def = GNAT_LEGEND_BY_ID[id or ''] or GNAT_LEGENDARY[1]
    local ok, hash = GC.LoadModel(def.model)
    if not ok then return end
    local ped = PlayerPedId()
    local c = GetOffsetFromEntityInWorldCoords(ped, 0.0, 5.0, 0.0)
    local z = GC.Ground(c.x, c.y, c.z) or c.z
    local an = CreatePed(hash, c.x, c.y, z, GetEntityHeading(ped) + 180.0, true, true, false, false)
    GC.LocalLegend[an] = def.id
    CreateThread(function()
        local t = GetGameTimer()
        while not NetworkGetEntityIsNetworked(an) and GetGameTimer() - t < 2000 do Wait(50) end
        pcall(function() Entity(an).state:set('gnatLegend', def.id, true) end)
    end)
    SetModelAsNoLongerNeeded(hash)
    FreezeEntityPosition(an, true)
    SetBlockingOfNonTemporaryEvents(an, true)
    SetEntityInvincible(an, true)
    local outfit = def.outfit or 0
    local function apply()
        pcall(Citizen.InvokeNative, 0x77FF8D35EEC6BBC4, an, outfit, false)
        GC.Toast('info', GT('legend_preview', GName(def), outfit), def.img)
    end
    apply()
    CreateThread(function()
        while DoesEntityExist(an) do
            Wait(0)
            if IsControlJustPressed(0, Config.Keys.Right) then outfit = outfit + 1 apply()
            elseif IsControlJustPressed(0, Config.Keys.Left) then outfit = math.max(0, outfit - 1) apply()
            elseif IsControlJustPressed(0, Config.Keys.Enter) then
                print(('[Garden-Fauna] %s (%s) -> outfit = %d'):format(def.id, def.model, outfit))
            elseif IsControlJustPressed(0, Config.Keys.Cancel) then
                DeleteEntity(an)
            end
        end
    end)
end
RegisterCommand('gardenlendario', function(_, args) GC.AdminLegendPreview(args[1]) end, false)
