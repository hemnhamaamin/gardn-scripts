! function() {
    "use strict";
    const e = window.GS,
        {
            $: t,
            t: a,
            esc: n,
            post: o,
            server: s,
            toast: i
        } = e,
        d = e.state,
        l = {
            perms: {},
            me: null,
            live: !0,
            maps: [],
            team: [],
            world: [],
            edits: {}
        };
    e.collab = l;
    const m = e => !!l.perms[e],
        p = e => {
            if (!e) return "";
            const t = new Date(1e3 * e);
            return t.toLocaleDateString() + " " + t.toLocaleTimeString().slice(0, 5)
        };

    function r() {
        const e = document.querySelector('#ioMode button[data-v="import"]');
        e && (e.hidden = !m("import")), ["exSave", "exResource"].forEach(e => {
            t(e) && (t(e).hidden = !m("export"))
        }), t("mapPublish").disabled = !m("maps"), t("logsCard").hidden = !m("logs"), t("worldRestoreAll").hidden = !m("world");
        const a = document.querySelector('#dock [data-tool="grab"]');
        a && (a.hidden = !!d.guest)
    }

    function c() {
        const e = t("mapScope"),
            o = e.value,
            s = (d.db.layers || []).filter(e => 0 !== String(e.id).indexOf("map_"));
        e.innerHTML = '<option value="all">' + n(a("sc_all")) + '</option><option value="sel">' + n(a("sc_sel")) + "</option>" + s.map(e => '<option value="layer:' + n(e.id) + '">' + n(a("sc_layer", {
            n: "default" === e.id ? a("layer_default") : e.name
        })) + "</option>").join(""), e.value = o || "all", e.value || (e.value = "all");
        const i = t("mapHours");
        if (!i.options.length) {
            const e = [
                [0, a("map_perm")],
                [1, a("map_h", {
                    n: 1
                })],
                [6, a("map_h", {
                    n: 6
                })],
                [24, a("map_d", {
                    n: 1
                })],
                [72, a("map_d", {
                    n: 3
                })],
                [168, a("map_d", {
                    n: 7
                })]
            ];
            i.innerHTML = e.map(([e, t]) => '<option value="' + e + '">' + n(t) + "</option>").join("")
        }!t("mapName").value && d.db.name && (t("mapName").value = d.db.name)
    }

    function u() {
        l.live ? Promise.all([s("mapsList"), o("team", {
            op: "state"
        })]).then(([o, s]) => {
            l.maps = o && o.list || [], l.edits = {}, (s && s.edits || []).forEach(e => {
                    l.edits[e.id] = e
                }),
                function() {
                    const o = t("mapsList");
                    l.maps.length ? o.innerHTML = l.maps.map(t => {
                        const o = !!l.edits[t.id],
                            s = t.editing && !o && !t.mine,
                            i = ['<span class="pill ' + (t.enabled ? "on" : "off") + '">' + n(a(t.enabled ? "map_on" : "map_off")) + "</span>", t.expires ? '<span class="pill temp">' + n(a("map_until", {
                                d: p(t.expires)
                            })) + "</span>" : "", o ? '<span class="pill mine">' + n(a("map_editing_me")) + "</span>" : "", s ? '<span class="pill edit">' + n(a("map_editing_by", {
                                n: t.editing
                            })) + "</span>" : ""].join("");
                        let d = "";
                        return o ? (d += '<button class="btn sm primary" data-op="save">' + n(a("map_save")) + "</button>", d += '<button class="btn sm" data-op="finish">' + n(a("map_finish")) + "</button>", d += '<button class="btn sm ghost" data-op="discard">' + n(a("map_discard")) + "</button>") : m("maps") && (d += '<button class="btn sm primary" data-op="edit"' + (s ? " disabled" : "") + ">" + n(a("map_edit")) + "</button>"), d += '<button class="ibtn sm" data-op="goto" data-tip="map_goto">' + e.icon("target") + "</button>", o || (d += '<button class="ibtn sm" data-op="copy" data-tip="map_copy">' + e.icon("copy") + "</button>"), m("maps") && !o && (d += '<button class="ibtn sm" data-op="toggle" data-tip="' + (t.enabled ? "map_toggle_off" : "map_toggle_on") + '">' + e.icon(t.enabled ? "eye" : "eyeoff") + "</button>", d += '<button class="ibtn sm" data-op="rename" data-tip="rename">' + e.icon("edit") + "</button>"), m("maps") && m("delete") && !o && !s && (d += '<button class="ibtn sm danger" data-op="del">' + e.icon("trash") + "</button>"), '<div class="item col' + (o ? " editing" : "") + '" data-id="' + t.id + '"><div class="info"><b>' + n(t.name) + "</b><span>" + n(a("map_info", {
                            c: t.count,
                            a: t.author || "",
                            d: p(t.updated)
                        })) + '</span><span class="pills">' + i + '</span></div><div class="acts">' + d + "</div></div>"
                    }).join("") : o.innerHTML = '<div class="empty">' + n(a("maps_empty")) + "</div>"
                }()
        }) : t("mapsList").innerHTML = '<div class="empty">' + n(a("maps_empty")) + "</div>"
    }

    function v() {
        const e = (l.team || []).slice().sort((e, t) => e.s === l.me ? -1 : t.s === l.me ? 1 : 0);
        !(e.length <= 1) || e.length && e[0].s !== l.me ? t("teamList").innerHTML = e.map(e => {
            const t = e.s === l.me,
                o = e.c ? e.c.map(e => (+e).toFixed(0)).join(", ") : "—";
            return '<div class="item" data-s="' + e.s + '"><div class="info"><b>' + n(e.n || "?") + (t ? " (" + n(a("team_you")) + ")" : "") + "</b><span>" + n((e.p || "—") + " · " + o) + '</span><span class="pills"><span class="pill ' + (e.open ? "on" : "off") + '">' + n(a(e.open ? "team_open" : "team_closed")) + '</span></span></div><div class="acts">' + (t || !e.c ? "" : '<button class="btn sm ghost" data-op="goto">' + n(a("team_goto")) + "</button>") + "</div></div>"
        }).join("") : t("teamList").innerHTML = '<div class="empty">' + n(a("team_empty")) + "</div>"
    }

    function b() {
        s("worldList").then(o => {
            if (l.world = o && o.list || [], t("worldCount").textContent = l.world.length, !l.world.length) return void(t("worldList").innerHTML = '<div class="empty">' + n(a("world_empty")) + "</div>");
            const s = l.world.slice(-200).reverse();
            t("worldList").innerHTML = s.map(t => '<div class="item" data-i="' + t.i + '"><div class="info"><b>' + n(e.nameOf(t.model) || "hash_" + e.hex8(t.model)) + "</b><span>" + n((+t.x).toFixed(1) + ", " + (+t.y).toFixed(1) + ", " + (+t.z).toFixed(1) + " · " + (t.by || "") + " · " + p(t.t)) + '</span></div><div class="acts"><button class="ibtn sm" data-op="goto" data-tip="map_goto">' + e.icon("target") + "</button>" + (m("world") ? '<button class="btn sm ghost" data-op="restore">' + n(a("world_restore")) + "</button>" : "") + "</div></div>").join("")
        })
    }

    function f() {
        m("logs") && s("logs", {
            limit: 150
        }).then(e => {
            const o = e && e.list || [];
            t("logsList").innerHTML = o.length ? o.map(e => '<div class="item"><div class="info"><b>' + n((e => {
                const t = "act_" + e,
                    n = a(t);
                return n === t ? e : n
            })(e.action)) + " · " + n(e.author || "") + "</b><span>" + n(p(e.time) + (e.detail ? " · " + e.detail : "")) + "</span></div></div>").join("") : '<div class="empty">' + n(a("logs_empty")) + "</div>"
        })
    }

    function h() {
        o("team", {
            op: "state"
        }).then(e => {
            e && (e.team && (l.team = e.team), e.me && (l.me = e.me), t("worldCount").textContent = e.world || 0, v())
        }), f()
    }
    t("mapsList").addEventListener("click", async t => {
        const n = t.target.closest("[data-op]");
        if (!n || n.disabled) return;
        const d = +n.closest(".item").dataset.id,
            m = l.maps.find(e => e.id === d) || {
                name: "?"
            },
            p = n.dataset.op;
        if ("edit" === p) n.disabled = !0, o("team", {
            op: "edit",
            id: d
        }).then(u);
        else if ("save" === p) o("team", {
            op: "save",
            id: d
        }).then(u);
        else if ("finish" === p) o("team", {
            op: "save",
            id: d,
            finish: !0
        }).then(e => {
            e && e.ok && i(a("t_map_ended"), "ok"), u()
        });
        else if ("discard" === p) await e.confirm(a("md_confirm"), a("md_map_discard", {
            n: m.name
        })) && o("team", {
            op: "end",
            id: d
        }).then(u);
        else if ("goto" === p) o("team", {
            op: "gotoMap",
            id: d
        });
        else if ("copy" === p) o("team", {
            op: "copy",
            id: d
        }).then(e => {
            e && e.ok && i(a("t_map_copied", {
                n: e.n || 0
            }), "ok")
        });
        else if ("toggle" === p) s("mapToggle", {
            id: d,
            on: !m.enabled
        }).then(u);
        else if ("rename" === p) {
            const t = await e.prompt(a("rename"), "", m.name);
            t && s("rename", {
                id: d,
                name: t
            }).then(u)
        } else "del" === p && await e.confirm(a("md_confirm"), a("md_map_delete", {
            n: m.name
        })) && s("delete", {
            id: d
        }).then(u)
    }), t("mapPublish").addEventListener("click", () => {
        const e = t("mapName").value.trim();
        if (!e) return i(a("t_map_need_name"), "err"), void t("mapName").focus();
        t("mapPublish").disabled = !0, o("team", {
            op: "publish",
            name: e,
            scope: t("mapScope").value,
            hours: +t("mapHours").value || 0
        }).then(() => {
            t("mapPublish").disabled = !m("maps"), u()
        })
    }), t("mapName").addEventListener("keydown", e => e.stopPropagation()), t("mapsRefresh").addEventListener("click", u), t("teamList").addEventListener("click", e => {
        const t = e.target.closest('[data-op="goto"]');
        if (!t) return;
        const a = +t.closest(".item").dataset.s,
            n = l.team.find(e => e.s === a);
        n && n.c && o("team", {
            op: "gotoPos",
            pos: n.c
        })
    }), t("teamRefresh").addEventListener("click", () => {
        s("team").then(e => {
            e && e.list && (l.team = e.list, v())
        })
    }), t("worldLoad").addEventListener("click", b), t("worldList").addEventListener("click", e => {
        const t = e.target.closest("[data-op]");
        if (!t) return;
        const n = +t.closest(".item").dataset.i,
            d = l.world.find(e => e.i === n);
        d && ("goto" === t.dataset.op ? o("team", {
            op: "gotoPos",
            pos: [d.x, d.y, d.z]
        }) : s("worldRestore", {
            items: [{
                model: d.model,
                x: d.x,
                y: d.y
            }]
        }).then(e => {
            e && e.ok && i(a("t_world_restored", {
                n: e.n || 0
            }), "ok"), b()
        }))
    }), t("worldRestoreAll").addEventListener("click", async () => {
        const n = +t("worldCount").textContent || l.world.length;
        n && await e.confirm(a("md_confirm"), a("md_world_all", {
            n: n
        })) && s("worldRestore", {
            all: !0
        }).then(e => {
            e && e.ok && i(a("t_world_restored", {
                n: e.n || 0
            }), "ok"), b()
        })
    }), t("logsRefresh").addEventListener("click", f), t("sceneSimilar").addEventListener("click", () => o("team", {
        op: "similar"
    })), t("sceneNearby").addEventListener("click", () => o("team", {
        op: "nearby",
        radius: 10
    })), t("sceneHide").addEventListener("click", () => o("team", {
        op: "hideSel"
    })), t("sceneShow").addEventListener("click", () => o("team", {
        op: "showSel"
    })), t("wyCapture").addEventListener("click", () => o("team", {
        op: "captureYaw"
    }).then(e => {
        e && !1 !== e.ok && null != e.yaw ? t("wyInfo").textContent = a("wy_captured", {
            n: (+e.yaw).toFixed(1)
        }) : i(a("wy_none"), "err")
    }));
    const _ = e => o("team", {
        op: "applyYaw",
        add: e
    }).then(e => {
        e && !1 !== e.ok || i(a("wy_none"), "err")
    });
    t("wyApply").addEventListener("click", () => _(0)), t("wyApply90").addEventListener("click", () => _(90)), t("wyApply180").addEventListener("click", () => _(180)), t("inWorldAll").addEventListener("click", () => o("team", {
        op: "worldAll"
    }).then(() => {
        t("inspect").hidden = !0
    })), t("inLiveEdit").addEventListener("click", () => {
        const a = +t("inLiveEdit").dataset.id;
        a && (t("inspect").hidden = !0, o("team", {
            op: "edit",
            id: a
        }).then(() => {
            e.setTool && e.setTool("select")
        }))
    }), t("tabs").addEventListener("click", e => {
        const t = e.target.closest("button[data-tab]");
        t && ("maps" === t.dataset.tab && (c(), u()), "team" === t.dataset.tab && h())
    });
    const w = () => {
        const e = document.querySelector("#tabs button.active");
        return e ? e.dataset.tab : ""
    };
    let g = !1;
    if (window.addEventListener("message", async n => {
            const p = n.data;
            if (p && p.a) switch (p.a) {
                case "open":
                    l.perms = p.perms || l.perms || {}, l.me = p.me || null, l.live = !1 !== p.live, d.guest = !!p.guest, e.applyLang(), r(), setTimeout(() => {
                        const e = w();
                        "maps" === e && (c(), u()), "team" === e && h()
                    }, 50);
                    break;
                case "team":
                    l.team = p.list || [], p.me && (l.me = p.me), "team" === w() && v();
                    break;
                case "worldCount":
                    t("worldCount").textContent = p.n || 0;
                    break;
                case "kitsChanged":
                    e.refreshKits && e.refreshKits();
                    break;
                case "mapsChanged":
                    "maps" === w() && u();
                    break;
                case "db":
                    "maps" === w() && c();
                    break;
                case "wcopy": {
                    e.setTool && (d.tool = "place");
                    const t = await e.prompt(a("md_wcopy_title", {
                        n: p.n || 0
                    }), a("md_wcopy"), "");
                    if (t && p.items) {
                        const n = await s("saveKit", {
                            name: t,
                            items: p.items
                        });
                        n && n.ok ? (i(a("t_group_saved", {
                            n: t
                        }), "ok"), e.refreshKits && e.refreshKits()) : n && !n.handled && i(a("t_save_err", {
                            e: n.err || "?"
                        }), "err")
                    }
                    break
                }
                case "liveAsk":
                    if (g || !m("maps")) return void(m("maps") || i(a("t_is_live"), "err"));
                    g = !0;
                    try {
                        await e.confirm(a("md_confirm"), a("md_live_ask", {
                            n: p.n || "?"
                        })) && (await o("team", {
                            op: "edit",
                            id: p.id,
                            focus: p.i
                        }), e.setTool && e.setTool("select"), "maps" === w() && u())
                    } finally {
                        g = !1
                    }
            }
        }), !e.IN_GAME) {
        l.perms = {
            delete: !0,
            world: !0,
            export: !0,
            import: !0,
            maps: !0,
            logs: !0
        }, l.me = 1;
        const t = e.mock;
        e.mock = (a, n) => "server" === a && "mapsList" === n.action ? {
            ok: !0,
            list: [{
                id: 11,
                name: "Saloon Valentine (ao vivo)",
                count: 182,
                author: "Athenas",
                updated: Date.now() / 1e3 - 600,
                enabled: !0
            }, {
                id: 12,
                name: "Feira de Halloween",
                count: 64,
                author: "Staff 2",
                updated: Date.now() / 1e3 - 7200,
                enabled: !0,
                expires: Date.now() / 1e3 + 86400,
                editing: "Staff 2"
            }, {
                id: 13,
                name: "Acampamento",
                count: 40,
                author: "Athenas",
                updated: Date.now() / 1e3 - 86400,
                enabled: !1
            }]
        } : "team" === a && "state" === n.op ? {
            ok: !0,
            edits: [{
                id: 11,
                name: "Saloon Valentine (ao vivo)"
            }],
            world: 3,
            team: [{
                s: 1,
                n: "Athenas",
                p: "Saloon",
                c: [-279, 804, 118],
                open: !0
            }, {
                s: 2,
                n: "Staff 2",
                p: "Feira",
                c: [-300, 790, 120],
                open: !0
            }],
            me: 1
        } : "server" === a && "worldList" === n.action ? {
            ok: !0,
            list: [{
                i: 1,
                model: e.joaat("p_chair02x"),
                x: -279.4,
                y: 804.1,
                z: 118.4,
                by: "Athenas",
                t: Date.now() / 1e3 - 300
            }]
        } : "server" === a && "logs" === n.action ? {
            ok: !0,
            list: [{
                time: Date.now() / 1e3 - 60,
                author: "Athenas",
                action: "map_publish",
                detail: "Saloon (182)"
            }, {
                time: Date.now() / 1e3 - 600,
                author: "Staff 2",
                action: "world_remove",
                detail: "3 objeto(s)"
            }]
        } : t ? t(a, n) : {
            ok: !0
        }, r()
    }
}();