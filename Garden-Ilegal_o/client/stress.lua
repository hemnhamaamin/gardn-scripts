-- ============================================================================
--  Garden-Ilegal · estresse do crime (soma no estresse da HUD) e mãos trêmulas
--  Config.Stress no config.lua
-- ============================================================================
local CS = Config.Stress or {}
function GIL.stress(n) if n and n > 0 then TriggerEvent('hud:client:GainStress', n + 0.0) end end
-- estresse alto: as mãos tremem e as ferramentas finas não funcionam
function GIL.shaky()
    if (LocalPlayer.state.stress or 0) >= (CS.BlockAt or 85) then GIL.notify(GIL.T('shaky'), 'error') return true end
    return false
end

local LOOT = {}
for _, it in ipairs(Config.Items or {}) do if it.cat == 'saque' then LOOT[#LOOT + 1] = it.name end end

-- lenço no rosto, crime recente e saque na bolsa: um pouco a cada 30 s
CreateThread(function()
    while true do
        Wait(30000)
        local st = LocalPlayer.state
        if not st.gardenDown then
            if GIL.masked then GIL.stress(CS.Masked) end
            if (st.gardenCrimeUntil or 0) > GetCloudTimeAsInt() then GIL.stress(CS.Wanted) end
            for _, n in ipairs(LOOT) do if GIL.has(n) then GIL.stress(CS.Loot) break end end
        end
    end
end)
