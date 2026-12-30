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

local OUTFIT_PRESET_NATIVE = 0x77FF8D35EEC6BBC4 -- _EQUIP_META_PED_OUTFIT_PRESET (research lead, verify live)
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
    local ok, result = pcall(function()
        return Citizen.InvokeNative(OUTFIT_PRESET_NATIVE, ped, preset.index)
    end)
    if not ok then
        return false, ('outfit preset native failed: %s'):format(tostring(result))
    end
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
