-- ado_cat_pack_2_tester - server side
-- The tester commands are permission-limited: the client asks the server
-- whether the player holds the 'adocat.test' ACE before spawning anything.
-- Grant it in server.cfg, for example:
--   add_ace group.admin adocat.test allow
--   add_principal identifier.<license> group.admin

local ACE = 'adocat.test'

RegisterNetEvent('ado_cat_pack_2_tester:checkAce', function(requestId)
    local src = source
    local allowed = IsPlayerAceAllowed(src, ACE)
    TriggerClientEvent('ado_cat_pack_2_tester:checkAceResult', src, requestId, allowed)
end)

RegisterNetEvent('ado_cat_pack_2_tester:log', function(message)
    -- server-visible audit trail of test spawns (no gameplay effect)
    print(('[ado_cat_pack_2_tester] player %s (%s): %s'):format(tostring(source), GetPlayerName(source), tostring(message)))
end)
