// Garden-Fishing · ponte com a estrutura nativa da pescaria do RDR2
// 28 campos de 8 bytes; alguns são float, o resto inteiro (estado, flags, handles).
const GF_FLOATS = new Set([1, 2, 3, 4, 8, 9, 13, 14, 15, 17, 20, 21, 22, 23, 24, 25, 26, 27]);
const GF_FIELDS = 28;

// devolve [minigame ligado, [campo0 .. campo27]]
exports('gfRead', () => {
    const view = new DataView(new ArrayBuffer(256));
    const on = Citizen.invokeNative('0xF3735ACD11ACD500', PlayerPedId(), view);
    const out = [];
    for (let i = 0; i < GF_FIELDS; i++) out.push(GF_FLOATS.has(i) ? view.getFloat32(i * 8, true) : view.getInt32(i * 8, true));
    return [!!on, out];
});

// tem água nesse ponto? devolve [achou, altura da água] (TEST_VERTICAL_PROBE_AGAINST_ALL_WATER)
exports('gfWater', (x, y, z) => {
    const view = new DataView(new ArrayBuffer(8));
    const r = Citizen.invokeNative('0x2B3451FA1E3142E2', x, y, z, 1, view);
    return [!!r, view.getFloat32(0, true)];
});

// recebe [campo0 .. campo27]
exports('gfWrite', (fields) => {
    const view = new DataView(new ArrayBuffer(256));
    for (let i = 0; i < GF_FIELDS; i++) {
        const v = Number((fields && fields[i]) || 0);
        if (GF_FLOATS.has(i)) view.setFloat32(i * 8, v, true); else view.setInt32(i * 8, v | 0, true);
    }
    Citizen.invokeNative('0xF3735ACD11ACD501', PlayerPedId(), view);
});
