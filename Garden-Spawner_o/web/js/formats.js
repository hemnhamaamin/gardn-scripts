! function() {
    "use strict";
    const e = window.GS,
        t = {};
    e.Formats = t;
    const n = Math.PI / 180,
        o = e => (Number(e) || 0).toFixed(6);

    function a(t, n, o) {
        const [a, i, r] = e.Gizmo.basis(t, n, o), l = a[0], s = i[0], c = r[0], p = a[1], d = i[1], u = r[1], m = a[2], y = i[2], f = r[2], h = l + d + f;
        let x, g, z, b, M;
        return h > 0 ? (M = 2 * Math.sqrt(h + 1), x = M / 4, g = (y - u) / M, z = (c - m) / M, b = (p - s) / M) : l > d && l > f ? (M = 2 * Math.sqrt(1 + l - d - f), x = (y - u) / M, g = M / 4, z = (s + p) / M, b = (c + m) / M) : d > f ? (M = 2 * Math.sqrt(1 + d - l - f), x = (c - m) / M, g = (s + p) / M, z = M / 4, b = (u + y) / M) : (M = 2 * Math.sqrt(1 + f - l - d), x = (p - s) / M, g = (c + m) / M, z = (u + y) / M, b = M / 4), x < 0 && (x = -x, g = -g, z = -z, b = -b), {
            x: -g,
            y: -z,
            z: -b,
            w: x
        }
    }

    function i(e, t, n, o) {
        return [1 - 2 * (n * n + o * o), 2 * (t * n - o * e), 2 * (t * o + n * e), 2 * (t * n + o * e), 1 - 2 * (t * t + o * o), 2 * (n * o - t * e), 2 * (t * o - n * e), 2 * (n * o + t * e), 1 - 2 * (t * t + n * n)]
    }

    function r(e, t, o) {
        const a = Math.max(-1, Math.min(1, t[2])),
            i = Math.asin(a);
        let r, l;
        return Math.abs(Math.cos(i)) > 1e-5 ? (r = Math.atan2(-e[2], o[2]), l = Math.atan2(-t[0], t[1])) : (r = 0, l = Math.atan2(e[1], e[0])), {
            x: i / n,
            y: r / n,
            z: l / n
        }
    }

    function l(e) {
        const t = -(e.x || 0),
            n = -(e.y || 0),
            o = -(e.z || 0),
            a = i(null == e.w ? 1 : e.w, t, n, o);
        return r([a[0], a[3], a[6]], [a[1], a[4], a[7]], [a[2], a[5], a[8]])
    }

    function s(t, o) {
        const a = e.Gizmo.basis(t.x, t.y, t.z),
            i = o * n,
            l = Math.cos(i),
            s = Math.sin(i),
            c = e => [e[0] * l - e[1] * s, e[0] * s + e[1] * l, e[2]];
        return r(c(a[0]), c(a[1]), c(a[2]))
    }
    t.toQuat = a, t.quatToEuler = l;
    const c = e => (e.entities || []).filter(e => "object" === (e.kind || "object"));

    function p(e, t) {
        let n = null,
            o = null;
        return e.forEach(e => {
            const a = t ? e[t] : e.pos;
            if (!n) return n = {
                x: a.x,
                y: a.y,
                z: a.z
            }, void(o = {
                x: a.x,
                y: a.y,
                z: a.z
            });
            n.x = Math.min(n.x, a.x), n.y = Math.min(n.y, a.y), n.z = Math.min(n.z, a.z), o.x = Math.max(o.x, a.x), o.y = Math.max(o.y, a.y), o.z = Math.max(o.z, a.z)
        }), n ? {
            mn: n,
            mx: o
        } : null
    }
    const d = (e, t, n) => "\t<" + e + ' x="' + o(t.x + n) + '" y="' + o(t.y + n) + '" z="' + o(t.z + n) + '"/>\n';

    function u(t, n, i, r, l) {
        const s = a(i.x, i.y, i.z),
            c = t.ymap || {},
            p = c.lod ? +c.lod : r;
        let d = "";
        return d += '\t\t<Item type="CEntityDef">\n', d += "\t\t\t<archetypeName>" + e.esc(e.recName(t)) + "</archetypeName>\n", d += '\t\t\t<flags value="' + (l && null != l.flags ? l.flags : function(e) {
            return e.ymap && e.ymap.flags ? Math.floor(+e.ymap.flags) : 1572865 + (!1 !== e.frozen ? 32 : 0)
        }(t)) + '"/>\n', d += '\t\t\t<position x="' + o(n.x) + '" y="' + o(n.y) + '" z="' + o(n.z) + '"/>\n', d += '\t\t\t<rotation w="' + o(s.w) + '" x="' + o(s.x) + '" y="' + o(s.y) + '" z="' + o(s.z) + '"/>\n', d += '\t\t\t<scaleXY value="' + (c.scaleXY ? +c.scaleXY : 1) + '"/>\n', d += '\t\t\t<scaleZ value="' + (c.scaleZ ? +c.scaleZ : 1) + '"/>\n', d += '\t\t\t<parentIndex value="-1"/>\n', d += '\t\t\t<lodDist value="' + p + '"/>\n', d += '\t\t\t<childLodDist value="0"/>\n', d += "\t\t\t<lodLevel>LODTYPES_DEPTH_HD</lodLevel>\n", d += '\t\t\t<numChildren value="0"/>\n', d += '\t\t\t<ambientOcclusionMultiplier value="255"/>\n', d += '\t\t\t<artificialAmbientOcclusion value="255"/>\n', l && l.extensions && (d += l.extensions), d += "\t\t</Item>\n", d
    }

    function m(e, t, n, o) {
        let a = '<?xml version="1.0"?>\n<CMapData>\n\t<flags value="2"/>\n\t<contentFlags value="65"/>\n';
        return t && (a += d("streamingExtentsMin", t.mn, -n), a += d("streamingExtentsMax", t.mx, n), a += d("entitiesExtentsMin", t.mn, -o), a += d("entitiesExtentsMax", t.mx, o), a += "\t<entities>\n" + e + "\t</entities>\n"), a += "</CMapData>", a
    }
    const y = {};
    t.exporters = y;
    const f = (e, t) => {
            const n = e.ymap || {};
            return +n.lod > 0 ? +n.lod : t
        },
        h = (e, t) => e.reduce((e, n) => Math.max(e, f(n.r || n, t)), t),
        x = e => e.reduce((e, t) => {
            const n = (t.r || t).ymap || {};
            return Math.max(e, +n.scaleXY || 1, +n.scaleZ || 1)
        }, 1);
    y.ymap = (e, t) => {
        const n = c(e),
            o = +t.lod || 150;
        let a = "";
        return n.forEach(e => {
            a += u(e, e.pos, e.rot, o)
        }), m(a, p(n), Math.max(400, h(n, o) + 50), 50 * x(n))
    }, y.mlo = (e, t) => {
        const a = t.origin || {
                x: 0,
                y: 0,
                z: 0,
                h: 0
            },
            i = +a.h || 0,
            r = Math.cos(-i * n),
            l = Math.sin(-i * n),
            d = c(e).map(e => {
                const t = e.pos.x - a.x,
                    n = e.pos.y - a.y,
                    o = e.pos.z - a.z;
                return {
                    r: e,
                    lp: {
                        x: t * r - n * l,
                        y: t * l + n * r,
                        z: o
                    },
                    lr: i ? s(e.rot, -i) : e.rot
                }
            });
        let y = "";
        const f = +t.lod || 30;
        return d.forEach(e => {
            y += u(e.r, e.lp, e.lr, f)
        }), t.wrap ? m(y, p(d, "lp"), Math.max(400, h(d, f) + 50), 50 * x(d)) : "\x3c!-- Garden Spawner · MLO: origem " + o(a.x) + ", " + o(a.y) + ", " + o(a.z) + " heading " + i + " --\x3e\n\t<entities>\n" + y + "\t</entities>"
    }, y.plants = t => {
        const n = c(t),
            r = new Map,
            l = new Map;
        n.forEach(t => {
            const n = e.recName(t),
                o = a(t.rot.x, t.rot.y, t.rot.z),
                s = i(o.w, o.x, o.y, o.z),
                c = t.ymap || {};
            r.has(n) || r.set(n, []), +c.lod > 0 && l.set(n, Math.max(l.get(n) || 0, +c.lod)), r.get(n).push({
                mat: [s[0], s[1], s[2], t.pos.x, s[3], s[4], s[5], t.pos.y, s[6], s[7], s[8], t.pos.z],
                rcpXY: 1 / (+c.scaleXY || 1),
                rcpZ: 1 / (+c.scaleZ || 1),
                tint: null != c.tint ? Math.floor(+c.tint) : 4294967295
            })
        });
        const s = p(n),
            u = e => "\t".repeat(e),
            m = e => Math.abs(e - 1) < 1e-6 ? "1" : String(+e.toFixed(6));
        let y = '<?xml version="1.0" encoding="UTF-8"?>\n<CMapData>\n\t<parent />\n\t<flags value="0"/>\n\t<contentFlags value="1088"/>\n';
        return s ? (y += d("streamingExtentsMin", s.mn, -400), y += d("streamingExtentsMax", s.mx, 400), y += d("entitiesExtentsMin", s.mn, -200), y += d("entitiesExtentsMax", s.mx, 200), y += "\t<entities />\n\t<containerLods />\n\t<boxOccluders />\n\t<occludeModels />\n\t<physicsDictionaries />\n", y += '\t<instancedData type="rage__fwInstancedMapData">\n\t\t<ImapLink />\n', y += '\t\t<PropInstanceList itemType="rage__fwPropInstanceListDef">\n', r.forEach((t, n) => {
            const a = {
                    x: 1 / 0,
                    y: 1 / 0,
                    z: 1 / 0
                },
                i = {
                    x: -1 / 0,
                    y: -1 / 0,
                    z: -1 / 0
                };
            y += u(3) + "<Item>\n", y += u(4) + "<archetypeName>" + e.esc(n) + "</archetypeName>\n", y += u(4) + '<flags value="1572864" />\n', y += u(4) + '<id value="0x0000000000000000" />\n', y += u(4) + '<position x="0" y="0" z="0" />\n', y += u(4) + '<rotation x="0" y="0" z="0" w="0" />\n', y += u(4) + '<scaleXY value="0" />\n', y += u(4) + '<scaleZ value="0" />\n', y += u(4) + '<parentIndex value="0" />\n', y += u(4) + '<lodDist value="' + (l.get(n) || 473) + '" />\n', y += u(4) + '<childLodDist value="0" />\n', y += u(4) + "<lodLevel>-1</lodLevel>\n", y += u(4) + '<numChildren value="0" />\n', y += u(4) + "<priorityLevel>-1</priorityLevel>\n", y += u(4) + "<extensions />\n", y += u(4) + '<powerGridId value="0" />\n', y += u(4) + '<InstanceList itemType="rage__fwPropInstanceListDef__InstanceData">\n', t.forEach(e => {
                const t = e.mat[3],
                    n = e.mat[7],
                    r = e.mat[11];
                a.x = Math.min(a.x, t), a.y = Math.min(a.y, n), a.z = Math.min(a.z, r), i.x = Math.max(i.x, t), i.y = Math.max(i.y, n), i.z = Math.max(i.z, r);
                const l = e.mat.map(o);
                y += u(5) + "<Item>\n", y += u(6) + "<InstMat>\n", y += u(7) + l.slice(0, 4).join(", ") + "\n", y += u(7) + l.slice(4, 8).join(", ") + "\n", y += u(7) + l.slice(8, 12).join(", ") + "\n", y += u(6) + "</InstMat>\n", y += u(6) + '<RcpScaleXY value="' + m(e.rcpXY) + '" />\n', y += u(6) + '<Tint value="' + e.tint + '" />\n', y += u(6) + '<RcpScaleZ value="' + m(e.rcpZ) + '" />\n', y += u(5) + "</Item>\n"
            }), y += u(4) + "</InstanceList>\n", y += u(4) + '<BatchAABB type="rage__spdAABB">\n', y += u(5) + '<min x="' + o(a.x - 5) + '" y="' + o(a.y - 5) + '" z="' + o(a.z - 5) + '" w="0" />\n', y += u(5) + '<max x="' + o(i.x + 5) + '" y="' + o(i.y + 5) + '" z="' + o(i.z + 5) + '" w="0" />\n', y += u(4) + "</BatchAABB>\n", y += u(4) + '<InstanceLodDist value="300" />\n', y += u(4) + '<ScaleRange x="1" y="1" z="1" w="1" />\n', y += u(4) + '<PopulationGridData type="rage__fwEntityBatchPopulationData">\n', y += u(5) + "<Bitset>\n";
            for (let e = 0; e < 15; e++) y += u(6) + "0x0000000000000000\n";
            y += u(5) + "</Bitset>\n", y += u(5) + '<GridSizeX value="0" />\n', y += u(5) + '<GridSizeY value="0" />\n', y += u(5) + '<RowSpan value="0" />\n', y += u(4) + "</PopulationGridData>\n", y += u(4) + '<EnableEntityPromotion value="True" />\n', y += u(4) + '<PreBakeCollision value="True" />\n', y += u(4) + '<DeviceResources value="0x0000000000000000" />\n', y += u(3) + "</Item>\n"
        }), y += "\t\t</PropInstanceList>\n\t</instancedData>\n</CMapData>", y) : y + "</CMapData>"
    }, y.mapeditor = (t, n) => {
        let o = '<?xml version="1.0"?>\n<Map>\n\t<MapMeta Creator="' + e.esc(n.creator || "Garden Spawner") + '"/>\n';
        return (t.deleted || []).forEach(t => {
            o += '\t<DeletedObject Hash="' + e.s32(t.model) + '" Position_x="' + t.x + '" Position_y="' + t.y + '" Position_z="' + t.z + '"/>\n'
        }), (t.entities || []).forEach(t => {
            const n = "ped" === t.kind ? "Ped" : "vehicle" === t.kind ? "Vehicle" : "Object",
                a = !1 === t.collision ? "false" : "true",
                i = !1 === t.visible ? "false" : "true";
            o += "\t<" + n + ' Hash="' + e.s32(t.model) + '" Position_x="' + t.pos.x + '" Position_y="' + t.pos.y + '" Position_z="' + t.pos.z + '" Rotation_x="' + t.rot.x + '" Rotation_y="' + t.rot.y + '" Rotation_z="' + t.rot.z + '"' + ("Ped" === n ? ' Preset="' + (t.ped && null != t.ped.outfit ? t.ped.outfit : -1) + '"' : "") + ' Collision="' + a + '" Visible="' + i + '"/>\n'
        }), o + "</Map>"
    };
    const g = {
        ped: 1,
        vehicle: 2,
        object: 3,
        pickup: 5
    };
    y.spooner = t => {
        const n = {};
        (t.entities || []).forEach(t => {
            const o = t.ped || {},
                a = t.attach;
            n[String(t.uid)] = {
                name: e.recName(t),
                type: g[t.kind] || 3,
                model: e.s32(t.model),
                x: t.pos.x,
                y: t.pos.y,
                z: t.pos.z,
                pitch: t.rot.x,
                roll: t.rot.y,
                yaw: t.rot.z,
                isFrozen: !1 !== t.frozen,
                collisionDisabled: !1 === t.collision,
                isVisible: !1 !== t.visible,
                outfit: null != o.outfit ? o.outfit : -1,
                scenario: o.scenario,
                animation: o.anim ? {
                    dict: o.anim.dict,
                    name: o.anim.name,
                    flag: o.anim.flag,
                    blendInSpeed: 1,
                    blendOutSpeed: 1,
                    duration: -1,
                    playbackRate: 0
                } : void 0,
                blockNonTemporaryEvents: !!o.block,
                weapons: o.weapons || [],
                walkStyle: o.walk,
                scale: o.scale,
                lightsIntensity: t.lights ? t.lights.intensity : void 0,
                lightsColour: t.lights && t.lights.color ? {
                    red: t.lights.color.r,
                    green: t.lights.color.g,
                    blue: t.lights.color.b
                } : void 0,
                lightsType: t.lights ? t.lights.type : void 0,
                attachment: a ? {
                    to: a.to,
                    bone: a.bone,
                    x: a.off.x,
                    y: a.off.y,
                    z: a.off.z,
                    pitch: a.rot.x,
                    roll: a.rot.y,
                    yaw: a.rot.z,
                    useSoftPinning: !!a.soft,
                    collision: !1 !== a.collision,
                    vertex: 0,
                    fixedRot: !1 !== a.fixedRot
                } : {
                    to: 0,
                    x: 0,
                    y: 0,
                    z: 0,
                    pitch: 0,
                    roll: 0,
                    yaw: 0
                }
            }
        });
        const o = (t.deleted || []).map(t => ({
            x: t.x,
            y: t.y,
            z: t.z,
            model: e.s32(t.model),
            name: e.nameOf(t.model) || String(t.model),
            distance: .1
        }));
        return JSON.stringify({
            spawn: n,
            delete: o
        })
    }, y.garden = e => JSON.stringify(e), y.propplacer = t => {
        const n = {};
        return c(t).forEach(t => {
            n[t.rot.z + "-" + t.pos.x] = {
                prophash: e.s32(t.model),
                x: t.pos.x,
                y: t.pos.y,
                z: t.pos.z,
                heading: t.rot.z
            }
        }), JSON.stringify(n)
    }, t.resourceFiles = (t, n, a) => {
        const i = +(a = a || {}).lod || 150,
            r = c(t).filter(e => {
                const t = e.ymap || {};
                return +t.scaleXY && 1 !== +t.scaleXY || +t.scaleZ && 1 !== +t.scaleZ
            }).length,
            l = c(t).map(t => "\t{ m = " + JSON.stringify(e.recName(t)) + ", x = " + o(t.pos.x) + ", y = " + o(t.pos.y) + ", z = " + o(t.pos.z) + ", rx = " + o(t.rot.x) + ", ry = " + o(t.rot.y) + ", rz = " + o(t.rot.z) + ", f = " + (!1 !== t.frozen) + ", c = " + (!1 !== t.collision) + ", v = " + (!1 !== t.visible) + ", d = " + Math.round(f(t, i)) + " },"),
            s = (t.deleted || []).map(t => "\t{ m = " + e.s32(t.model) + ", x = " + o(t.x) + ", y = " + o(t.y) + ", z = " + o(t.z) + " },"),
            p = "-- Gerado pelo Garden Spawner\nMap = {}\nMap.Objects = {\n" + l.join("\n") + "\n}\nMap.Delete = {\n" + s.join("\n") + "\n}\n",
            d = {
                "fxmanifest.lua": "fx_version 'cerulean'\ngame 'rdr3'\nrdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'\nlua54 'yes'\n\nauthor 'Garden Studios'\ndescription '" + n + " - gerado pelo Garden Spawner'\n\nclient_scripts {\n    'map.lua',\n    'client.lua',\n}\n",
                "client.lua": ["-- Garden Spawner · carregador de mapa (não precisa do Garden Spawner)", '-- Cada objeto aparece na distância "d" do map.lua (o lodDist que você escolheu no editor) e some 30 m depois dela.', "local DEFAULT_DIST = " + i + ".0", "local SPAWN_DIST = DEFAULT_DIST", "local spawned = {}", "", "local function load(model)", "    if HasModelLoaded(model) then return true end", "    local known = IsModelInCdimage(model) or IsModelValid(model)", "    RequestModel(model, false)", "    local t = GetGameTimer() + (known and 20000 or 2000)", "    while not HasModelLoaded(model) do", "        if GetGameTimer() > t then return false end", "        Wait(0)", "    end", "    return true", "end", "", "CreateThread(function()", "    for _, o in ipairs(Map.Objects) do", "        o.h = GetHashKey(o.m)", "        o.d = (o.d or DEFAULT_DIST) + 0.0", "        if o.d > SPAWN_DIST then SPAWN_DIST = o.d end", "    end", "    while true do", "        local me = GetEntityCoords(PlayerPedId())", "        for i, o in ipairs(Map.Objects) do", "            local d = #(me - vector3(o.x, o.y, o.z))", "            local e = spawned[i]", "            if d < o.d and not e then", "                if load(o.h) then", "                    e = CreateObjectNoOffset(o.h, o.x, o.y, o.z, false, false, false)", "                    SetEntityRotation(e, o.rx, o.ry, o.rz, 2)", "                    FreezeEntityPosition(e, o.f)", "                    if not o.c then SetEntityCollision(e, false, false) end", "                    if not o.v then SetEntityVisible(e, false) end", "                    SetModelAsNoLongerNeeded(o.h)", "                    spawned[i] = e", "                end", "            elseif d > o.d + 30.0 and e then", "                DeleteEntity(e)", "                spawned[i] = nil", "            end", "            if i % 40 == 0 then Wait(0) end", "        end", "        for _, r in ipairs(Map.Delete) do", "            if #(me - vector3(r.x, r.y, r.z)) < SPAWN_DIST then", "                local h = GetClosestObjectOfType(r.x, r.y, r.z, 1.0, r.m, false, false, false)", "                if h ~= 0 then SetEntityAsMissionEntity(h, true, true) DeleteEntity(h) end", "            end", "        end", "        Wait(1500)", "    end", "end)", "", "AddEventHandler('onResourceStop', function(res)", "    if res ~= GetCurrentResourceName() then return end", "    for _, e in pairs(spawned) do if DoesEntityExist(e) then DeleteEntity(e) end end", "end)", ""].join("\n"),
                "map.lua": p,
                "README.md": "# " + n + "\n\nGerado pelo Garden Spawner.\n\n- `ensure " + n + "` no server.cfg e pronto: os objetos aparecem perto do jogador e somem longe.\n- Distância de carregamento: cada objeto usa o lodDist dele (campo `d` no map.lua). Padrão desta exportação: " + i + " m.\n- `" + n + ".ymap.xml` é o mesmo mapa em YMAP: abra no CodeX, converta para .ymap e coloque numa pasta `stream/` se preferir o mapa nativo (aí apague o client.lua).\n" + (r ? "- ATENÇÃO: " + r + " objeto(s) têm escala diferente de 1. O RedM não aumenta objetos criados por script, então a escala só aparece usando o YMAP (stream/).\n" : "")
            };
        return d[n + ".ymap.xml"] = y.ymap(t, {
            lod: i
        }), d
    };
    const z = {
        1: "ped",
        2: "vehicle",
        3: "object",
        4: "object",
        5: "pickup"
    };

    function b(e) {
        e.spawn && e.delete || (e = {
            spawn: e,
            delete: []
        });
        const t = [];
        Object.keys(e.spawn || {}).forEach(n => {
            const o = function(e, t) {
                if (null == (t = t.props || t).x || null == t.y || null == t.z) return null;
                let n = {
                    x: +t.pitch || 0,
                    y: +t.roll || 0,
                    z: +t.yaw || 0
                };
                t.quaternion && null != t.quaternion.w && (n = l(t.quaternion));
                const o = {
                    uid: /^\d+$/.test(String(e)) ? +e : void 0,
                    kind: z[t.type] || "object",
                    model: t.name && !/^-?\d+$/.test(t.name) ? t.name : null != t.model ? t.model : t.name,
                    name: t.name && !/^-?\d+$/.test(t.name) ? t.name : void 0,
                    pos: {
                        x: +t.x,
                        y: +t.y,
                        z: +t.z
                    },
                    rot: n,
                    frozen: !1 !== t.isFrozen,
                    collision: !t.collisionDisabled,
                    visible: !1 !== t.isVisible
                };
                (null != t.lightsIntensity || t.lightsColour || null != t.lightsType) && (o.lights = {
                    intensity: t.lightsIntensity,
                    type: t.lightsType
                }, t.lightsColour && (o.lights.color = {
                    r: t.lightsColour.red,
                    g: t.lightsColour.green,
                    b: t.lightsColour.blue
                })), "ped" === o.kind && (o.frozen = !!t.isFrozen, o.ped = {
                    outfit: null != t.outfit ? t.outfit : -1,
                    scenario: t.scenario,
                    block: !!t.blockNonTemporaryEvents,
                    weapons: t.weapons || [],
                    walk: t.walkStyle,
                    scale: t.scale
                }, t.animation && t.animation.dict && (o.ped.anim = {
                    dict: t.animation.dict,
                    name: t.animation.name,
                    flag: t.animation.flag || 1
                }));
                const a = t.attachment;
                return a && a.to && 0 !== a.to && (o.attach = {
                    to: a.to,
                    bone: "string" == typeof a.bone ? a.bone : void 0,
                    off: {
                        x: +a.x || 0,
                        y: +a.y || 0,
                        z: +a.z || 0
                    },
                    rot: {
                        x: +a.pitch || 0,
                        y: +a.roll || 0,
                        z: +a.yaw || 0
                    },
                    collision: !1 !== a.collision,
                    fixedRot: !1 !== a.fixedRot,
                    soft: !!a.useSoftPinning
                }), o
            }(n, e.spawn[n]);
            o && t.push(o)
        });
        const n = (e.delete || []).filter(e => e && null != e.x).map(e => ({
            model: null != e.model ? e.model : e.name,
            x: +e.x,
            y: +e.y,
            z: +e.z
        }));
        return {
            entities: t,
            deleted: n
        }
    }

    function M(e) {
        const t = (new DOMParser).parseFromString(e, "application/xml");
        return t.getElementsByTagName("parsererror").length ? null : t
    }
    t.spoonerDb = b;
    const v = (e, t) => e && parseFloat(e.getAttribute(t)) || 0,
        w = (e, t) => {
            for (const n of e.children)
                if (n.tagName === t) return n;
            return null
        };
    t.detect = e => {
        const t = e.trim();
        if (!t) return null;
        if ("{" === t[0] || "[" === t[0]) {
            let e;
            try {
                e = JSON.parse(t)
            } catch (e) {
                return null
            }
            if (Array.isArray(e)) return null;
            if ("garden-spawner" === e.format) return "garden";
            if (e.spawn) return "spooner";
            const n = Object.values(e);
            return n.length && n[0] && null != n[0].prophash ? "propplacer" : n.length && n[0] && null != n[0].x ? "spooner" : n.length && n[0] && "object" == typeof n[0] ? "backup" : null
        }
        return "<" === t[0] ? /<Map[\s>]/.test(t) && /Position_x=/.test(t) ? "mapeditor" : /CEntityDef/.test(t) ? "ymap" : null : null
    };
    const E = {};
    t.importers = E, E.garden = e => JSON.parse(e), E.spooner = e => b(JSON.parse(e)), E.backup = e => {
        const t = JSON.parse(e),
            n = {};
        return Object.keys(t).forEach(e => {
            t[e] && "object" == typeof t[e] && (n[e] = b(t[e]))
        }), {
            backup: n
        }
    }, E.propplacer = e => {
        const t = JSON.parse(e);
        return {
            entities: Object.values(t).filter(e => e && null != e.x).map(e => ({
                kind: "object",
                model: e.prophash,
                pos: {
                    x: +e.x,
                    y: +e.y,
                    z: +e.z
                },
                rot: {
                    x: 0,
                    y: 0,
                    z: +e.heading || 0
                },
                frozen: !0
            }))
        }
    }, E.ymap = t => {
        const n = M(t);
        if (!n) return null;
        const o = [];
        return Array.from(n.getElementsByTagName("Item")).forEach(t => {
            if ("CEntityDef" !== t.getAttribute("type")) return;
            const n = w(t, "archetypeName");
            if (!n) return;
            const a = n.textContent.trim(),
                i = w(t, "position"),
                r = w(t, "rotation"),
                s = parseInt((w(t, "flags") || {
                    getAttribute: () => "0"
                }).getAttribute("value"), 10) || 0,
                c = {
                    x: v(r, "x"),
                    y: v(r, "y"),
                    z: v(r, "z"),
                    w: r ? v(r, "w") : 1
                },
                p = w(t, "lodDist"),
                d = w(t, "scaleXY"),
                u = w(t, "scaleZ"),
                m = {};
            p && (m.lod = v(p, "value")), d && 1 !== v(d, "value") && (m.scaleXY = v(d, "value")), u && 1 !== v(u, "value") && (m.scaleZ = v(u, "value"));
            const y = /^hash_([0-9a-f]{8})$/i.exec(a);
            o.push({
                kind: "object",
                model: y ? e.s32(parseInt(y[1], 16)) : a,
                name: y ? void 0 : a,
                pos: {
                    x: v(i, "x"),
                    y: v(i, "y"),
                    z: v(i, "z")
                },
                rot: l(c),
                frozen: !(32 & ~s) || 0 === s,
                ymap: m
            })
        }), {
            entities: o
        }
    }, E.mapeditor = e => {
        const t = M(e);
        if (!t) return null;
        const n = [],
            o = [],
            a = (e, t) => ({
                kind: t,
                model: e.getAttribute("Hash"),
                pos: {
                    x: v(e, "Position_x"),
                    y: v(e, "Position_y"),
                    z: v(e, "Position_z")
                },
                rot: {
                    x: v(e, "Rotation_x"),
                    y: v(e, "Rotation_y"),
                    z: v(e, "Rotation_z")
                },
                collision: "false" !== e.getAttribute("Collision"),
                visible: "false" !== e.getAttribute("Visible"),
                frozen: "object" === t
            });
        return Array.from(t.getElementsByTagName("Object")).forEach(e => n.push(a(e, "object"))), Array.from(t.getElementsByTagName("Ped")).forEach(e => {
            const t = a(e, "ped");
            t.ped = {
                outfit: parseInt(e.getAttribute("Preset") || "-1", 10)
            }, n.push(t)
        }), Array.from(t.getElementsByTagName("Vehicle")).forEach(e => n.push(a(e, "vehicle"))), Array.from(t.getElementsByTagName("DeletedObject")).forEach(e => o.push({
            model: e.getAttribute("Hash"),
            x: v(e, "Position_x"),
            y: v(e, "Position_y"),
            z: v(e, "Position_z")
        })), {
            entities: n,
            deleted: o
        }
    }, t.parse = (e, n) => {
        const o = n && "auto" !== n ? n : t.detect(e);
        if (!o || !E[o]) return null;
        try {
            const t = E[o](e);
            return t && (t._format = o), t
        } catch (e) {
            return null
        }
    }, t.EXPORT_LIST = ["ymap", "mlo", "plants", "mapeditor", "spooner", "garden", "propplacer"], t.IMPORT_LIST = ["auto", "garden", "ymap", "mapeditor", "spooner", "backup", "propplacer"], t.LABEL = {
        ymap: "f_ymap",
        mlo: "f_mlo",
        plants: "f_plants",
        mapeditor: "f_mapeditor",
        spooner: "f_spooner",
        garden: "f_garden",
        propplacer: "f_propplacer",
        auto: "f_auto",
        backup: "f_backup"
    }, t.EXT = {
        ymap: ".ymap.xml",
        mlo: ".ytyp.xml",
        plants: ".ymap.xml",
        mapeditor: ".xml",
        spooner: ".json",
        garden: ".json",
        propplacer: ".json"
    }
}();