// Garden Fauna · lê eventos nativos do jogo (loot / carregar carcaça) e repassa pro Lua
const GN_LOOT = GetHashKey('EVENT_LOOT_COMPLETE');
const GN_CARRY = GetHashKey('EVENT_CARRIABLE_UPDATE_CARRY_STATE');
setTick(() => {
    const n = GetNumberOfEvents(0);
    if (!n) return;
    for (let i = 0; i < n; i++) {
        const ev = GetEventAtIndex(0, i);
        const e = ev >>> 0, isLoot = e === (GN_LOOT >>> 0);
        if (!isLoot && e !== (GN_CARRY >>> 0)) continue;
        const size = isLoot ? 3 : 5;
        const view = new DataView(new ArrayBuffer(8 * size));
        if (!Citizen.invokeNative('0x57EC5FA4D4D6AFCA', 0, i, view, size, Citizen.returnResultAnyway())) continue;
        if (isLoot) {
            // initiator, alvo, sucesso
            emit('gfauna:nativeLoot', view.getInt32(0, true), view.getInt32(8, true), view.getInt32(16, true) === 1);
        } else {
            // alvo, autor, quem carrega
            emit('gfauna:nativeCarry', view.getInt32(0, true), view.getInt32(16, true));
        }
    }
});
