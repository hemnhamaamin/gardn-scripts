-- ado_cat_pack_2 - client entry point
-- Standalone appearance pack: no framework, no shop, no database needed.
-- Other scripts (menus, spawners) select a coat through the exported
-- ApplyAdoCat(ped, key) function. It applies the MetaPed outfit preset for
-- the given ADO key to an existing a_c_cat_01 ped and never touches the
-- player model or any other ped.
--
-- IMPORTANT (build status): the numeric indices below are the planned
-- positions in the ADO2 outfit array (vanilla outfits 0-2 stay first,
-- ADO2 outfits follow at 3-14). Applying them requires the compiled
-- stream/a_c_cat_01.ymt from a verified build; until then the game still
-- holds the vanilla 3-outfit set and out-of-range presets will not take
-- effect. See README_EN.md. Live verification is PENDING (owner, b1491).

-- Native signatures are the documented 3-argument EquipMetaPedOutfitPreset
-- (ped, presetId, p2) with p2=false in every public example, followed by the
-- variation-refresh pair and a bounded IsPedReadyToRender wait. All three are
-- PENDING LIVE confirmation on b1491 for cats (horses/players are documented).
local OUTFIT_PRESET_NATIVE = 0x77FF8D35EEC6BBC4 -- EquipMetaPedOutfitPreset(ped, index, p2)
local READY_TO_RENDER_NATIVE = 0xA0BC8FAED8CFEB3C -- IsPedReadyToRender(ped)
local GET_NUM_PRESETS_NATIVE = 0x10C70A515BC03707 -- GetNumOutfitPresets(ped) (diagnostic)
local REFRESH_VARIATION_A = 0xAAB86462966168CE -- pattern/palette refresh
local REFRESH_VARIATION_B = 0xCC8CA3E88256E58F -- UpdatePedVariation
local CAT_MODEL_NAME = 'a_c_cat_01'
local CAT_MODEL_HASH = 0x573201B8 -- joaat('a_c_cat_01'), decoded offline from the ped list

local PRESETS = {
    salt_short      = { index = 3,  name = 'Salt and Pepper', fur = 'short'  },
    salt_fluffy     = { index = 4,  name = 'Salt and Pepper', fur = 'fluffy' },
    bengal_short    = { index = 5,  name = 'Bengal',          fur = 'short'  },
    bengal_fluffy   = { index = 6,  name = 'Bengal',          fur = 'fluffy' },
    cinnamon_short  = { index = 7,  name = 'Cinnamon',        fur = 'short'  },
    cinnamon_fluffy = { index = 8,  name = 'Cinnamon',        fur = 'fluffy' },
    ghost_short     = { index = 9,  name = 'Ghost Black',     fur = 'short'  },
    ghost_fluffy    = { index = 10, name = 'Ghost Black',     fur = 'fluffy' },
    calico_short    = { index = 11, name = 'Dilute Calico',   fur = 'short'  },
    calico_fluffy   = { index = 12, name = 'Dilute Calico',   fur = 'fluffy' },
    tuxedo_short    = { index = 13, name = 'Tuxedo',          fur = 'short'  },
    tuxedo_fluffy   = { index = 14, name = 'Tuxedo',          fur = 'fluffy' },
}

local function applyPreset(ped, key)
    if not ped or ped == 0 or not DoesEntityExist(ped) then
        return false, 'invalid ped'
    end
    if GetEntityModel(ped) ~= CAT_MODEL_HASH then
        return false, 'ped is not an a_c_cat_01 cat (model hash mismatch)'
    end
    local preset = PRESETS[key]
    if not preset then
        return false, ('unknown ADO cat key: %s'):format(tostring(key))
    end
    -- Diagnostic only: if the compiled .ymt is not registered the game still
    -- reports the vanilla 3 presets and every ADO2 index (>=3) would no-op.
    local okCount, numPresets = pcall(function()
        return Citizen.InvokeNative(GET_NUM_PRESETS_NATIVE, ped)
    end)
    if okCount and type(numPresets) == 'number' and numPresets >= 1 and numPresets <= preset.index then
        return false, ('ped reports only %d outfit presets; index %d needs the compiled stream/a_c_cat_01.ymt registered')
            :format(numPresets, preset.index)
    end
    local ok, result = pcall(function()
        return Citizen.InvokeNative(OUTFIT_PRESET_NATIVE, ped, preset.index, false)
    end)
    if not ok then
        return false, ('outfit preset native failed: %s'):format(tostring(result))
    end
    -- Bounded ready-to-render wait (documented pattern for freshly spawned
    -- peds), then the variation refresh pair.
    local deadline = GetGameTimer() + 5000
    while GetGameTimer() < deadline do
        local readyOk, ready = pcall(function()
            return Citizen.InvokeNative(READY_TO_RENDER_NATIVE, ped)
        end)
        if readyOk and ready then break end
        Citizen.Wait(50)
    end
    pcall(function()
        Citizen.InvokeNative(REFRESH_VARIATION_A, ped, true)
        Citizen.InvokeNative(REFRESH_VARIATION_B, ped, false, true, true, true, false)
    end)
    -- give the variation refresh a moment to settle before callers screenshot
    Citizen.Wait(350)
    return true, preset
end

exports('ApplyAdoCat', applyPreset)
exports('GetAdoCatPresets', function() return PRESETS end)
exports('GetAdoCatModel', function() return CAT_MODEL_NAME, CAT_MODEL_HASH end)

-- Convenience event for simple menu/spawner scripts:
--   TriggerEvent('ado_cat_pack_2:apply', ped, 'bengal_fluffy')
RegisterNetEvent('ado_cat_pack_2:apply', function(ped, key)
    local ok, info = applyPreset(ped, key)
    if not ok then
        print(('[ado_cat_pack_2] apply failed for %s: %s'):format(tostring(key), tostring(info)))
    end
end)

print('[ado_cat_pack_2] loaded (standalone). 12 presets registered in code; '
    .. 'compiled .ymt registration is pending a verified build - see README_EN.md.')
