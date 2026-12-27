-- ============================================================================
--  Garden Itens · teste das armas nativas  /gardenarmas
--  Testa cada arma de 3 jeitos e manda o resultado para o console do servidor
--  e para os logs (o Claude lê de lá). Só admin e tester.
-- ============================================================================
local WEAPONS = {
    -- controle (já funcionam)
    'weapon_melee_knife', 'weapon_melee_knife_trader', 'weapon_melee_hatchet',
    -- as da história
    'weapon_melee_knife_miner', 'weapon_melee_knife_civil_war', 'weapon_melee_knife_bear', 'weapon_melee_knife_john',
    'weapon_melee_knife_vampire', 'weapon_melee_hatchet_viking', 'weapon_melee_hatchet_hewing', 'weapon_melee_hatchet_double_bit',
    'weapon_melee_hatchet_double_bit_rusted', 'weapon_melee_hatchet_hunter_rusted', 'weapon_melee_ancient_hatchet',
    'weapon_melee_broken_sword', 'weapon_melee_lantern_electric', 'weapon_moonshinejug', 'weapon_moonshinejug_mp',
    'weapon_pistol_mauser_drunk', 'weapon_revolver_cattleman_john', 'weapon_revolver_cattleman_pig',
    'weapon_revolver_doubleaction_exotic', 'weapon_revolver_schofield_calloway', 'weapon_revolver_schofield_golden',
    'weapon_shotgun_semiauto_hosea', 'weapon_melee_hammer', 'weapon_melee_lantern',
}

local function held(ped) return Citizen.InvokeNative(0x8425C5F057012DAB, ped) end
local function has(ped, h) return HasPedGotWeapon(ped, h, 0, false) end

local function clean(ped, h)
    SetCurrentPedWeapon(ped, joaat('WEAPON_UNARMED'), true)
    Wait(200)
    RemoveWeaponFromPed(ped, h, true, 0)
    Wait(200)
end

local function loadAsset(h)
    if Citizen.InvokeNative(0xFF07CF465F48B830, h) then return true end
    Citizen.InvokeNative(0x72D4CB5DB927009C, h, 0, true)
    local t = GetGameTimer() + 3000
    while not Citizen.InvokeNative(0xFF07CF465F48B830, h) and GetGameTimer() < t do Wait(10) end
    return Citizen.InvokeNative(0xFF07CF465F48B830, h) and true or false
end

-- jeito 3: pelo inventário interno do jogo (como o rsg-weapons faz com os revólveres)
local function guidOf(inv, parent, cat, slot)
    local out = DataView.ArrayBuffer(8 * 13)
    local ok = Citizen.InvokeNative(0x886DFD3E185C8A89, inv, parent or 0, cat, slot, out:Buffer())
    return ok and out or nil
end
local function viaInventory(h, slotName)
    local char = guidOf(1, nil, joaat('CHARACTER'), 0xA1212100)
    if not char then return 'sem_char' end
    local wep = guidOf(1, char:Buffer(), 923904168, -740156546)
    if not wep then return 'sem_container' end
    local item = DataView.ArrayBuffer(8 * 13)
    local added = Citizen.InvokeNative(0xCB5D11F9508A928D, 1, item:Buffer(), wep:Buffer(), h, joaat(slotName), 1, joaat('ADD_REASON_DEFAULT'))
    if not added then return 'nao_add' end
    local eq = Citizen.InvokeNative(0x734311E2852760D0, 1, item:Buffer(), true)
    Citizen.InvokeNative(0x12FB95FE3D579238, PlayerPedId(), item:Buffer(), true, 0, false, false)
    return eq and 'ok' or 'nao_equip'
end

local function test(name)
    local ped = PlayerPedId()
    local h = joaat(name)
    local r = { name = name }
    r.valid = Citizen.InvokeNative(0x937C71165CF334B3, h) and true or false          -- IS_WEAPON_VALID
    r.itemdb = Citizen.InvokeNative(0x6D5D51B188333FD1, h, 0) and true or false       -- ITEMDATABASE_IS_KEY_VALID
    r.asset = loadAsset(h)
    clean(ped, h)
    -- jeito 1: GiveWeaponToPed simples
    GiveWeaponToPed(ped, h, 0, false, true)
    SetCurrentPedWeapon(ped, h, true)
    Wait(600)
    r.m1 = has(ped, h) and (held(ped) == h and 'mao' or 'tem') or 'nao'
    clean(ped, h)
    -- jeito 2: nativo completo (o do rsg-weapons)
    Citizen.InvokeNative(0x5E3BDDBCB83F3D84, ped, h, 0, true, false, 0, false, 0.5, 1.0, joaat('ADD_REASON_DEFAULT'), true, 0.0, false)
    SetCurrentPedWeapon(ped, h, true, 0, false, false)
    Wait(600)
    r.m2 = has(ped, h) and (held(ped) == h and 'mao' or 'tem') or 'nao'
    clean(ped, h)
    -- jeito 3: inventário interno
    local ok, res = pcall(viaInventory, h, 'SLOTID_WEAPON_0')
    r.m3inv = ok and res or ('erro:' .. tostring(res))
    SetCurrentPedWeapon(ped, h, true, 0, false, false)
    Wait(600)
    r.m3 = has(ped, h) and (held(ped) == h and 'mao' or 'tem') or 'nao'
    clean(ped, h)
    -- jeito 4: GiveDelayedWeaponToPed (o do VORP)
    GiveDelayedWeaponToPed(ped, h, 0, true, 0)
    Wait(800)
    SetCurrentPedWeapon(ped, h, true, 0, false, false)
    Wait(400)
    r.m4 = has(ped, h) and (held(ped) == h and 'mao' or 'tem') or 'nao'
    clean(ped, h)
    return r
end

RegisterCommand('gardenarmas', function(_, args)
    if not lib.callback.await('garden-itens:canDiag', false) then
        lib.notify({ description = 'Só admin e tester.', type = 'error' }); return
    end
    local list = args[1] and { args[1] } or WEAPONS
    lib.notify({ description = ('Testando %d arma(s)... não mexa no personagem.'):format(#list), type = 'inform' })
    local out = {}
    for _, n in ipairs(list) do
        local r = test(n)
        out[#out + 1] = r
        print(('[Garden armas] %-40s valid=%s itemdb=%s asset=%s | m1=%s m2=%s m3=%s(%s) m4=%s'):format(r.name, tostring(r.valid), tostring(r.itemdb), tostring(r.asset), r.m1, r.m2, r.m3, r.m3inv, r.m4))
    end
    TriggerServerEvent('garden-itens:diagResult', out)
    lib.notify({ description = 'Teste das armas pronto. Resultado no F8 e no console do servidor.', type = 'success' })
end, false)
