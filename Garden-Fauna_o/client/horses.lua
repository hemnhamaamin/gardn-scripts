---------------------------------------------------------------------------
-- Garden Fauna · cliente · cavalos (marca "montado" + pelagens)
---------------------------------------------------------------------------
local last = { ent = 0, t = 0 }

CreateThread(function()
    while true do
        Wait(2500)
        if GC.Ready and (not Config.Items.book or GC.Has(Config.Items.book)) then
            local ped = PlayerPedId()
            local mount = Citizen.InvokeNative(0xE7E11B8DCBED1058, ped) -- GET_MOUNT
            if mount and mount ~= 0 and DoesEntityExist(mount) then
                local model = GetEntityModel(mount)
                local sp = GNAT_MODEL_TO_ANIMAL[model]
                local def = sp and GNAT_ANIMAL_BY_ID[sp]
                if def and def.horse then
                    local m = GC.Marks[sp] or {}
                    local coat = GNAT_HORSE_COAT[model]
                    local need = not m.ride or (coat and not (m.cs and m.cs[tostring(coat)]))
                    if need and (last.ent ~= mount or GetGameTimer() - last.t > 60000) then
                        last.ent, last.t = mount, GetGameTimer()
                        lib.callback.await('gfauna:ride', false, { species = sp, netId = GC.NetId(mount), model = model, ctx = GC.Ctx(mount) })
                    end
                end
            end
        end
    end
end)
