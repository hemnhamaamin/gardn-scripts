! function() {
    "use strict";
    const e = window.GS,
        {
            $: t,
            $$: n,
            t: a,
            esc: o,
            post: i,
            server: s,
            toast: l
        } = e,
        d = e.Gizmo,
        c = e.Formats,
        r = window.GS_DATA || {},
        p = {
            open: !1,
            tool: "select",
            gz: e.store.get("gz", "move"),
            pivot: "median",
            orient: "global",
            sel: [],
            active: null,
            rec: null,
            db: {
                list: [],
                layers: [],
                active: "default",
                deleted: 0,
                name: "",
                dirty: !1
            },
            hist: {
                u: 0,
                r: 0
            },
            frame: null,
            speeds: [.5, 1, 2, 3.5, 5, 8, 12, 18, 28, 45, 70, 110],
            speed: 5,
            spawn: null,
            storage: "",
            uiHidden: !1,
            favs: new Set,
            cats: {},
            recent: [],
            fillModels: [],
            mx: 0,
            my: 0,
            inside: !1,
            rmb: null,
            mmb: null,
            press: null,
            dragGizmo: !1,
            mods: {
                shift: !1,
                ctrl: !1,
                alt: !1
            },
            clipT: null,
            place: {
                align: "up",
                wall: !0,
                randomYaw: !1
            }
        };
    e.state = p, e.paintIcons(document), e.lang = e.store.get("lang", "pt"), e.applyLang();
    const u = t("gizmo"),
        m = u.getContext("2d");

    function v() {
        const e = window.devicePixelRatio || 1;
        u.width = Math.round(innerWidth * e), u.height = Math.round(innerHeight * e), m.setTransform(e, 0, 0, e, 0, 0)
    }
    v(), window.addEventListener("resize", () => {
        v(), h(), Mt()
    });
    const f = t("win"),
        h = () => {
            const e = f.getBoundingClientRect(),
                t = Math.min(Math.max(0, e.left), innerWidth - 120),
                n = Math.min(Math.max(0, e.top), innerHeight - 60);
            f.style.left = t + "px", f.style.top = n + "px"
        };
    let g;

    function k(e) {
        p.uiHidden = e, ["win", "topbar", "dock", "rail", "status"].forEach(n => {
            t(n).hidden = e
        }), e && (t("inspect").hidden = !0), clearTimeout(g), t("hiddenBanner").hidden = !e, e && (g = setTimeout(() => {
            t("hiddenBanner").hidden = !0
        }, 2500))
    }! function() {
        const n = e.store.get("win", null);
        n && (f.style.left = n.x + "px", f.style.top = n.y + "px", n.w && (f.style.width = n.w + "px"), n.h && (f.style.height = n.h + "px"), n.min && f.classList.add("min"));
        const a = () => {
            const t = f.getBoundingClientRect();
            e.store.set("win", {
                x: t.left,
                y: t.top,
                w: t.width,
                h: f.classList.contains("min") ? n && n.h : t.height,
                min: f.classList.contains("min")
            })
        };
        let o = null,
            s = null;
        t("winHead").addEventListener("mousedown", e => {
            if (0 !== e.button || e.target.closest("button")) return;
            const t = f.getBoundingClientRect();
            o = {
                dx: e.clientX - t.left,
                dy: e.clientY - t.top
            }, e.preventDefault()
        }), t("grip").addEventListener("mousedown", e => {
            const t = f.getBoundingClientRect();
            s = {
                x: e.clientX,
                y: e.clientY,
                w: t.width,
                h: t.height
            }, e.preventDefault()
        }), window.addEventListener("mousemove", e => {
            o && (f.style.left = e.clientX - o.dx + "px", f.style.top = e.clientY - o.dy + "px"), s && (f.style.width = Math.max(340, s.w + e.clientX - s.x) + "px", f.style.height = Math.max(240, Math.min(innerHeight - 10, s.h + e.clientY - s.y)) + "px", Mt())
        }), window.addEventListener("mouseup", () => {
            (o || s) && (o = null, s = null, h(), a())
        }), t("btnMin").addEventListener("click", () => {
            f.classList.toggle("min"), a()
        }), t("btnClose").addEventListener("click", () => i("close")), t("btnHide").addEventListener("click", () => k(!0))
    }();
    const y = document.createElement("div");

    function x(t) {
        n("#tabs button").forEach(e => e.classList.toggle("active", e.dataset.tab === t)), n(".page").forEach(e => e.classList.toggle("active", e.dataset.page === t)), e.store.set("tab", t), "projects" === t && je(), "tools" === t && (Ee(), fe()), "export" === t && Ae(), Mt()
    }

    function b(e, a) {
        t(e).addEventListener("click", t => {
            const o = t.target.closest("button[data-v]");
            o && (n("#" + e + " button").forEach(e => e.classList.toggle("active", e === o)), a(o.dataset.v))
        })
    }

    function _(e, t) {
        n("#" + e + " button").forEach(e => e.classList.toggle("active", e.dataset.v === t))
    }
    y.className = "tipbox", y.hidden = !0, document.body.appendChild(y), document.addEventListener("mouseover", e => {
        const t = e.target.closest && e.target.closest("[data-tip]");
        if (!t) return void(y.hidden = !0);
        y.textContent = a(t.dataset.tip), y.hidden = !1;
        const n = t.getBoundingClientRect();
        y.style.left = Math.max(6, Math.min(innerWidth - y.offsetWidth - 8, n.left)) + "px", y.style.top = (n.bottom + y.offsetHeight + 12 > innerHeight ? n.top - y.offsetHeight - 8 : n.bottom + 6) + "px"
    }), e.switchTab = e => x(e), t("tabs").addEventListener("click", e => {
        const t = e.target.closest("button[data-tab]");
        t && x(t.dataset.tab)
    });
    const L = e => {
        const n = t(e).querySelector("button.active");
        return n ? n.dataset.v : null
    };
    p.favs = new Set(e.store.get("favs", [])), p.cats = e.store.get("cats", {}), p.recent = e.store.get("recent", []), p.fillModels = e.store.get("fill", []);
    const E = e.throttle(() => {
        const t = {
            favs: Array.from(p.favs),
            cats: p.cats,
            recent: p.recent.slice(0, 40),
            fill: p.fillModels
        };
        e.store.set("favs", t.favs), e.store.set("cats", t.cats), e.store.set("recent", t.recent), e.store.set("fill", t.fill), s("userSet", {
            data: t
        })
    }, 1500);
    e.kits = e.kits || [];
    const w = [{
            id: "groups",
            key: "cat_groups"
        }, {
            id: "objects",
            key: "cat_objects",
            kind: "object"
        }, {
            id: "propsets",
            key: "cat_propsets",
            kind: "propset"
        }, {
            id: "peds",
            key: "cat_peds",
            kind: "ped"
        }, {
            id: "vehicles",
            key: "cat_vehicles",
            kind: "vehicle"
        }, {
            id: "pickups",
            key: "cat_pickups",
            kind: "pickup"
        }, {
            id: "fav",
            key: "cat_fav"
        }, {
            id: "recent",
            key: "cat_recent"
        }, {
            id: "garden",
            key: "cat_garden",
            kind: "object"
        }],
        M = new Map;
    w.forEach(e => {
        e.kind && r[e.id] && r[e.id].forEach(t => {
            M.has(t.toLowerCase()) || M.set(t.toLowerCase(), e.kind)
        })
    });
    const C = e => M.get(String(e).toLowerCase()) || "object";
    let S = e.store.get("cat", "garden");

    function z(t) {
        return "fav" === t ? Array.from(p.favs) : "recent" === t ? p.recent.slice() : "groups" === t ? e.kits.map(e => e.name) : t.startsWith("c:") ? (p.cats[t.slice(2)] || []).slice() : r[t] || []
    }

    function j() {
        const e = w.map(e => ({
            id: e.id,
            label: a(e.key),
            n: z(e.id).length
        })).concat(Object.keys(p.cats).map(e => ({
            id: "c:" + e,
            label: e,
            n: p.cats[e].length
        })));
        t("catChips").innerHTML = e.map(e => "groups" === e.id ? '<button class="chip gchip' + ("groups" === S ? " active" : "") + '" data-c="groups" title="' + o(e.label) + '"><span class="gmark">G</span><span class="n">' + e.n + "</span></button>" : '<button class="chip' + (e.id === S ? " active" : "") + ("fav" === e.id ? " fav" : "") + '" data-c="' + o(e.id) + '">' + o(e.label) + '<span class="n">' + e.n + "</span></button>").join("") + '<button class="chip" data-c="__new">' + o(a("cat_new")) + "</button>"
    }

    function T(t) {
        e.prompt(a("md_new_cat"), a("md_cat_name"), "").then(e => {
            e && (p.cats[e] = p.cats[e] || [], t && !p.cats[e].includes(t) && p.cats[e].push(t), E(), j(), O())
        })
    }
    w.some(e => e.id === S) || String(S).startsWith("c:") || (S = "garden"), t("catChips").addEventListener("click", t => {
        const n = t.target.closest(".chip");
        n && ("__new" !== n.dataset.c ? (S = n.dataset.c, e.store.set("cat", S), j(), O()) : T())
    }), t("catChips").addEventListener("contextmenu", e => {
        const t = e.target.closest(".chip");
        if (!t || !t.dataset.c.startsWith("c:")) return;
        e.preventDefault();
        const n = t.dataset.c.slice(2);
        B(e.clientX, e.clientY, [{
            label: a("ctx_del_cat"),
            fn: () => {
                delete p.cats[n], S === t.dataset.c && (S = "garden"), E(), j(), O()
            }
        }])
    });
    const R = new e.VList(t("catList"), {
            render: t => "group" === t.k ? '<span class="gmark sm">G</span><span class="nm">' + o(t.n) + '</span><span class="badge k-group">' + (t.c || 0) + " · " + o(t.a || "") + "</span>" : '<button class="star' + (p.favs.has(t.n) ? " on" : "") + '" data-star="1">' + e.icon("star") + '</button><span class="nm">' + o(t.n) + "</span>" + ("object" !== t.k ? '<span class="badge k-' + t.k + '">' + o(a("kind_" + t.k) || t.k) + "</span>" : ""),
            cls: e => p.spawn && p.spawn.name === e.n ? "cur" : "",
            click: (t, n) => {
                "group" !== t.k ? n.target.closest("[data-star]") ? I(t.n) : K(t.n, t.k) : e.placeKit && e.placeKit(t.id)
            },
            ctx: (t, n) => "group" === t.k ? (n.preventDefault && n.preventDefault(), void B(n.clientX, n.clientY, [{
                label: a("place_kit"),
                fn: () => e.placeKit && e.placeKit(t.id)
            }, {
                label: a("g_rename"),
                fn: () => e.prompt(a("g_rename"), a("md_cat_name"), t.n).then(n => {
                    n && s("rename", {
                        id: t.id,
                        name: n
                    }).then(() => e.refreshKits())
                })
            }, {
                sep: !0
            }, {
                label: a("g_delete"),
                fn: () => e.confirm(a("md_confirm"), a("md_delete", {
                    n: t.n
                })).then(n => {
                    n && s("delete", {
                        id: t.id
                    }).then(() => e.refreshKits())
                })
            }])) : function(t, n) {
                const o = [{
                    label: a(p.favs.has(t.n) ? "ctx_unfav" : "ctx_fav"),
                    fn: () => I(t.n)
                }, {
                    sep: !0
                }];
                Object.keys(p.cats).forEach(e => {
                    const n = p.cats[e].includes(t.n);
                    o.push({
                        label: a(n ? "ctx_rm_cat" : "ctx_add_cat", {
                            n: e
                        }),
                        fn: () => {
                            n ? p.cats[e] = p.cats[e].filter(e => e !== t.n) : p.cats[e].push(t.n), E(), j(), O()
                        }
                    })
                }), o.push({
                    label: a("ctx_new_cat"),
                    fn: () => T(t.n)
                }), o.push({
                    sep: !0
                }), o.push({
                    label: a("ctx_copy"),
                    fn: () => e.copyText(t.n)
                }), o.push({
                    label: a("ctx_fill"),
                    fn: () => {
                        p.fillModels.includes(t.n) || p.fillModels.push(t.n), E(), he()
                    }
                }), p.sel.length && o.push({
                    label: a("ctx_swap"),
                    fn: () => Ce(t.n, t.k)
                }), B(n.clientX, n.clientY, o)
            }(t, n),
            hover: e => P(e),
            leave: () => P(null)
        }),
        F = e => String(e || "").replace(/["'`´“”‘’,;]/g, "").trim();

    function O() {
        const n = F(t("catSearch").value).toLowerCase(),
            o = w.find(e => e.id === S);
        let i = "groups" === S ? e.kits.map(e => ({
            n: e.name,
            k: "group",
            id: e.id,
            c: e.count,
            a: e.author
        })).sort((e, t) => String(e.n).localeCompare(String(t.n), "pt", {
            sensitivity: "base",
            numeric: !0
        })) : z(S).map(e => ({
            n: e,
            k: o && o.kind ? o.kind : C(e)
        }));
        if (n) {
            const e = n.split(/\s+/).filter(Boolean);
            i = i.filter(t => {
                const n = t.n.toLowerCase();
                return e.every(e => n.includes(e))
            })
        }
        R.set(i), t("catCount").textContent = i.length;
        const s = n && i.some(e => e.n.toLowerCase() === n);
        t("catByName").hidden = !n || s || "groups" === S, "groups" !== S || i.length || n ? t("catList").removeAttribute("data-empty") : t("catList").setAttribute("data-empty", a("groups_empty")), t("catUseNameTxt").textContent = a("use_name", {
            n: F(t("catSearch").value)
        })
    }

    function A() {
        const e = F(t("catSearch").value).split(/\s+/)[0];
        e && K(e, C(e))
    }

    function I(e) {
        p.favs.has(e) ? p.favs.delete(e) : p.favs.add(e), E(), j(), R.paint()
    }
    t("catSearch").addEventListener("input", O), t("catSearch").addEventListener("keydown", e => {
        if ("Enter" === e.key) {
            const e = R.items[0];
            e ? K(e.n, e.k) : A()
        }
    }), t("catUseName").addEventListener("click", A);
    let N = null,
        D = null;

    function P(e) {
        clearTimeout(N), e ? "place" !== p.tool && (N = setTimeout(() => {
            D !== e.n && (D = e.n, i("preview", {
                op: "start",
                kind: e.k,
                model: e.n
            }))
        }, 350)) : D && (D = null, i("preview", {
            op: "stop"
        }))
    }

    function K(e, t) {
        return clearTimeout(N), D = null, i("place", {
            op: "set",
            name: e,
            kind: t || "object",
            source: "catalog",
            label: e
        }).then(n => {
            if (n && !1 === n.ok) {
                const t = n.err && ["not_found", "timeout", "create_fail"].includes(n.err) ? "t_model_" + n.err : "t_bad_model";
                return l(a(t, {
                    n: e
                }), "err"), !1
            }
            return p.spawn = {
                name: e,
                kind: t || "object"
            }, p.recent = [e].concat(p.recent.filter(t => t !== e)).slice(0, 40), E(), H("place", !0), Y(), R.paint(), !0
        })
    }

    function Y() {
        t("spawnCard").hidden = !p.spawn, t("spawnName").textContent = p.spawn ? p.spawn.name : "—", t("swapTxt").textContent = p.spawn ? a("swap_to", {
            n: p.spawn.name
        }) : a("swap_none")
    }

    function B(e, n, a) {
        const i = t("ctx");
        i.innerHTML = a.map((e, t) => e.sep ? "<hr>" : '<button data-i="' + t + '">' + o(e.label) + "</button>").join(""), i.hidden = !1;
        const s = i.getBoundingClientRect();
        i.style.left = Math.min(e, innerWidth - s.width - 8) + "px", i.style.top = Math.min(n, innerHeight - s.height - 8) + "px", i.onclick = e => {
            const t = e.target.closest("button[data-i]");
            t && (i.hidden = !0, a[+t.dataset.i].fn())
        }
    }

    function H(e, n) {
        if ("place" === e && !p.spawn && !n) return l(a("swap_none")), void x("catalog");
        "place" !== e || n ? ("place" !== p.tool || "place" === e || n || i("place", {
            op: "clear"
        }), p.tool = e, "place" === e || n || i("tool", {
            tool: e
        }), "eyedrop" !== e && (t("inspect").hidden = !0), X()) : K(p.spawn.name, p.spawn.kind)
    }

    function G(t) {
        p.gz = t, e.store.set("gz", t), d.st.type = t, "select" !== p.tool && H("select"), X()
    }

    function X() {
        n("#dock [data-tool]").forEach(e => {
            const t = e.dataset.tool === p.tool && ("select" !== p.tool || e.dataset.gz === p.gz);
            e.classList.toggle("on", t)
        }), t("tbPlace").classList.toggle("off", "place" !== p.tool), t("dUndo").disabled = !p.hist.u, t("dRedo").disabled = !p.hist.r;
        const e = p.sel.length > 0;
        ["dDup", "dGround", "dDel", "dFrame"].forEach(n => {
            t(n).disabled = !e
        }), t("dLabels").classList.toggle("on", !!p.labels), t("tbSnap").classList.toggle("on", d.st.snap.on), t("tbWall").classList.toggle("on", p.place.wall), t("tbRandom").classList.toggle("on", p.place.randomYaw), _("tbAlign", p.place.align), t("tbSnapInfo").textContent = d.st.snap.move + " m · " + d.st.snap.rot + "°"
    }

    function W() {
        p.labels = !p.labels, i("act", {
            op: "labels",
            on: p.labels
        }), t("setLabels").checked = p.labels, X()
    }

    function V(e, t) {
        return i("act", Object.assign({
            op: e
        }, t || {})).then(t => (t = t || {}, "delete" === e && t.n && l(a("t_deleted", {
            n: t.n
        })), "duplicate" === e && t.n && l(a("t_dup", {
            n: t.n
        }), "ok"), "copy" === e && l(t.n ? a("t_copied_n", {
            n: t.n
        }) : a("t_no_sel"), t.n ? "ok" : void 0), t))
    }

    function U() {
        const e = p.speeds.length,
            a = t("spdTicks");
        a.children.length !== e && (a.innerHTML = "<i></i>".repeat(e)), n("#spdTicks i").forEach((t, n) => t.classList.toggle("on", e - n <= p.speed)), t("spdVal").textContent = (p.speeds[p.speed - 1] || 0) + " m/s"
    }
    e.spawnModel = (e, t) => K(e, t || "object"), t("spawnClear").addEventListener("click", () => {
        p.spawn = null, Y(), H("select"), R.paint()
    }), document.addEventListener("mousedown", e => {
        e.target.closest("#ctx") || (t("ctx").hidden = !0)
    }, !0), e.setTool = e => H(e), e.refreshProjects = () => je(), t("dock").addEventListener("click", e => {
        const t = e.target.closest("button[data-tool]");
        t && ("select" === t.dataset.tool ? G(t.dataset.gz) : H(t.dataset.tool))
    }), t("dUndo").addEventListener("click", () => V("undo")), t("dRedo").addEventListener("click", () => V("redo")), t("dDup").addEventListener("click", () => V("duplicate")), t("dGround").addEventListener("click", () => V("ground")), t("dDel").addEventListener("click", () => V("delete")), t("dFrame").addEventListener("click", () => V("frame")), t("dLabels").addEventListener("click", () => W()), b("tbOrient", e => {
        p.orient = e, d.st.orient = e
    }), b("tbPivot", e => {
        p.pivot = e, i("gizmo", {
            op: "pivot",
            pivot: e
        })
    }), t("tbSnap").addEventListener("click", () => {
        d.st.snap.on = !d.st.snap.on, i("act", {
            op: "snap",
            on: d.st.snap.on
        }), e.store.set("snapOn", d.st.snap.on), X()
    }), b("tbAlign", t => {
        p.place.align = t, i("place", {
            op: "opts",
            align: t
        }), e.store.set("place", p.place)
    }), t("tbWall").addEventListener("click", () => {
        p.place.wall = !p.place.wall, i("place", {
            op: "opts",
            wall: p.place.wall
        }), e.store.set("place", p.place), X()
    }), t("tbRandom").addEventListener("click", () => {
        p.place.randomYaw = !p.place.randomYaw, i("place", {
            op: "opts",
            randomYaw: p.place.randomYaw
        }), e.store.set("place", p.place), X()
    }), t("spdUp").addEventListener("click", () => i("cam", {
        speed: 1
    }).then(e => {
        e && e.speed && (p.speed = e.speed, U())
    })), t("spdDown").addEventListener("click", () => i("cam", {
        speed: -1
    }).then(e => {
        e && e.speed && (p.speed = e.speed, U())
    })), t("spdTicks").addEventListener("click", e => {
        const n = t("spdTicks").getBoundingClientRect(),
            a = Math.max(1, Math.min(p.speeds.length, Math.round((1 - (e.clientY - n.top) / n.height) * p.speeds.length + .5)));
        p.speed = a, U(), i("cam", {
            speedIndex: a
        })
    });
    let Z = "all";

    function $(e) {
        const t = p.db.layers.find(t => t.id === e);
        return t ? "default" === t.id ? a("layer_default") : t.name : e
    }

    function q() {
        const n = {};
        p.db.list.forEach(e => {
            n[e.l] = (n[e.l] || 0) + 1
        }), t("layerList").innerHTML = p.db.layers.map(t => '<div class="layer' + (t.id === p.db.active ? " on" : "") + '" data-id="' + o(t.id) + '"><button class="ibtn sm' + (t.visible ? "" : " off") + '" data-op="visible" data-tip="tip_layer_vis">' + e.icon(t.visible ? "eye" : "eyeoff") + '</button><button class="ibtn sm' + (t.locked ? " lk" : "") + '" data-op="lock" data-tip="tip_layer_lock">' + e.icon(t.locked ? "lock" : "unlock") + '</button><span class="ln" data-op="active">' + o($(t.id)) + '</span><span class="lc">' + (n[t.id] || 0) + '</span><button class="ibtn sm" data-op="select" data-tip="tip_layer_sel">' + e.icon("selall") + '</button><button class="ibtn sm" data-op="moveSel" data-tip="tip_layer_move">' + e.icon("into") + "</button>" + ("default" !== t.id ? '<button class="ibtn sm" data-op="remove" data-tip="tip_layer_del">' + e.icon("trash") + "</button>" : "") + "</div>").join("");
        const a = p.db.layers.map(e => '<option value="' + o(e.id) + '">' + o($(e.id)) + "</option>").join("");
        t("pLayer").innerHTML = a, p.rec && (t("pLayer").value = p.rec.layer || "default")
    }
    t("layerList").addEventListener("click", t => {
        const n = t.target.closest(".layer");
        if (!n) return;
        const o = t.target.closest("[data-op]");
        if (!o) return;
        const s = o.dataset.op,
            l = n.dataset.id;
        "remove" !== s ? i("layer", {
            op: s,
            id: l,
            add: t.shiftKey
        }) : e.confirm(a("md_confirm"), a("md_delete", {
            n: $(l)
        })).then(e => {
            e && i("layer", {
                op: s,
                id: l
            })
        })
    }), t("layerList").addEventListener("dblclick", e => {
        const t = e.target.closest(".ln");
        if (!t) return;
        const n = t.closest(".layer").dataset.id,
            a = document.createElement("input");
        a.className = "rn", a.value = $(n), t.replaceWith(a), a.focus(), a.select();
        const o = e => {
            e && a.value.trim() ? i("layer", {
                op: "rename",
                id: n,
                name: a.value.trim()
            }) : q()
        };
        a.addEventListener("keydown", e => {
            e.stopPropagation(), "Enter" === e.key && o(!0), "Escape" === e.key && o(!1)
        }), a.addEventListener("blur", () => o(!0))
    }), t("layerAdd").addEventListener("click", () => e.prompt(a("md_new_layer"), a("md_layer_name"), "").then(e => {
        e && i("layer", {
            op: "add",
            name: e
        })
    })), t("sceneKinds").addEventListener("click", e => {
        const t = e.target.closest(".chip");
        t && (Z = t.dataset.k, ee())
    });
    const J = new Set,
        Q = new e.VList(t("sceneList"), {
            render: t => '<button class="ibtn sm vis' + (t.h ? " off" : "") + '" data-vis="' + t.u + '" title="' + o(a(t.h ? "vis_show" : "vis_hide")) + '">' + e.icon(t.h ? "eyeoff" : "eye") + '</button><span class="uid">#' + t.u + '</span><span class="nm">' + o(t.n || e.nameOf(t.m) || "hash_" + e.hex8(t.m)) + (t.a ? " <em>⛓</em>" : "") + "</span>" + ("object" !== t.k ? '<span class="badge k-' + t.k + '">' + o(a("kind_" + t.k)) + "</span>" : "") + '<span class="badge">' + o($(t.l)) + "</span>",
            cls: e => (J.has(e.u) ? "sel" : "") + (p.active === e.u ? " act" : "") + (e.h ? " hid" : ""),
            click: (e, t) => t.target.closest("[data-vis]") ? i("entVis", {
                uid: e.u,
                v: !!e.h
            }) : e.h ? null : i("sel", {
                op: t.shiftKey || t.ctrlKey ? "toggle" : "set",
                uids: [e.u]
            }),
            dbl: e => V("goto", {
                uid: e.u
            })
        });

    function ee() {
        ! function() {
            const e = {
                all: p.db.list.length,
                object: 0,
                ped: 0,
                vehicle: 0,
                pickup: 0
            };
            p.db.list.forEach(t => {
                e[t.k] = (e[t.k] || 0) + 1
            }), t("sceneKinds").innerHTML = ["all", "object", "ped", "vehicle", "pickup"].filter(t => "all" === t || e[t]).map(t => '<button class="chip' + (t === Z ? " active" : "") + '" data-k="' + t + '">' + o(a("k_" + t)) + '<span class="n">' + e[t] + "</span></button>").join("")
        }();
        const n = t("sceneSearch").value.trim().toLowerCase();
        let i = p.db.list;
        "all" !== Z && (i = i.filter(e => e.k === Z)), n && (i = i.filter(t => ((t.n || e.nameOf(t.m) || "") + " #" + t.u + " " + $(t.l)).toLowerCase().includes(n))), Q.set(i), t("sceneCount").textContent = i.length, t("sceneDeleted").textContent = p.db.deleted ? a("scene_deleted", {
            n: p.db.deleted
        }) : ""
    }

    function te() {
        t("projName").textContent = p.db.name || "—", t("projCount").textContent = p.db.list.length, t("projChip").classList.toggle("dirty", !!p.db.dirty), document.activeElement !== t("projInput") && (t("projInput").value = p.db.name || "")
    }
    t("sceneSearch").addEventListener("input", ee), t("sceneSelAll").addEventListener("click", () => i("sel", {
        op: "all"
    })), t("sceneSelNone").addEventListener("click", () => i("sel", {
        op: "none"
    })), t("sceneInvert").addEventListener("click", () => i("sel", {
        op: "invert"
    }));
    const ne = e => document.activeElement === e;

    function ae(e, t) {
        n(e + " input").forEach(e => {
            !ne(e) && t && (e.value = (+t[e.dataset.a] || 0).toFixed(e.step && +e.step >= 1 ? 2 : 3))
        })
    }

    function oe() {
        const n = p.rec;
        if (t("propsEmpty").hidden = !!n, t("propsBody").hidden = !n, fe(), !n) return;
        const i = e.recName(n);
        t("pKind").textContent = a("kind_" + n.kind) + " · #" + n.uid, t("pModel").textContent = i, t("pMeta").textContent = "hash " + e.s32(n.model) + " · 0x" + e.hex8(n.model) + (n.netId ? " · net " + n.netId : ""), ne(t("pName")) || (t("pName").value = n.name && n.name !== i ? n.name : n.name || ""), t("pLayer").value = n.layer || "default", t("pMulti").hidden = p.sel.length < 2, t("pMulti").textContent = a("multi_sel", {
            n: p.sel.length
        }), ae('.xyz[data-field="pos"]', n.pos), ae('.xyz[data-field="rot"]', n.rot), t("pFrozen").checked = !1 !== n.frozen, t("pCollision").checked = !1 !== n.collision, t("pVisible").checked = !1 !== n.visible, t("pSize").textContent = n.size ? a("scale") + ": " + e.fmt(n.size.x) + " × " + e.fmt(n.size.y) + " × " + e.fmt(n.size.z) + " m" : "";
        const s = n.ymap || {};
        if (ne(t("yLod")) || (t("yLod").value = s.lod || ""), ne(t("yScaleXY")) || (t("yScaleXY").value = s.scaleXY || ""), ne(t("yScaleZ")) || (t("yScaleZ").value = s.scaleZ || ""), ne(t("yFlags")) || (t("yFlags").value = s.flags || ""), se !== n.uid && (se = n.uid, delete t("sLock").dataset.user), ce(s), t("pScale").hidden = "object" !== n.kind, t("pYmap").hidden = "object" !== n.kind, t("pLights").hidden = "object" !== n.kind, n.lights) {
            const a = n.lights;
            null != a.intensity && (t("lInt").value = Math.round(10 * a.intensity), t("lIntV").textContent = (+a.intensity).toFixed(1), e.paintRange(t("lInt"))), a.color && (t("lColor").value = "#" + [a.color.r, a.color.g, a.color.b].map(e => ("0" + (0 | e).toString(16)).slice(-2)).join("")), null != a.type && (t("lType").value = a.type)
        } {
            const a = n.lights || {};
            t("lNoLeak").checked = !!a.noleak, null != a.range && (t("lRange").value = Math.round(10 * a.range)), null != a.power && (t("lPower").value = Math.round(10 * a.power)), null != a.oz && (t("lOz").value = Math.round(100 * a.oz)), ["lRange", "lPower", "lOz"].forEach(n => e.paintRange(t(n))), ue()
        }
        if (t("pPed").hidden = "ped" !== n.kind, "ped" === n.kind) {
            const a = n.ped || {};
            ne(t("pedOutfit")) || (t("pedOutfit").value = a.outfit ?? -1), t("pedBlock").checked = !!a.block, t("pedInv").checked = !!a.invincible, t("pedScale").value = Math.round(100 * (a.scale || 1)), t("pedScaleV").textContent = (a.scale || 1).toFixed(2), e.paintRange(t("pedScale")), ne(t("pedScenario")) || (t("pedScenario").value = a.scenario || ""), a.anim && (ne(t("pedAnimDict")) || (t("pedAnimDict").value = a.anim.dict || ""), ne(t("pedAnimName")) || (t("pedAnimName").value = a.anim.name || ""))
        }
        const l = ['<option value="">—</option>', '<option value="-1">' + o(a("attach_player")) + "</option>"].concat(p.db.list.filter(e => e.u !== n.uid).map(t => '<option value="' + t.u + '">#' + t.u + " " + o(t.n || e.nameOf(t.m) || e.hex8(t.m)) + "</option>"));
        t("atTo").innerHTML = l.join("");
        const d = n.attach;
        t("atTo").value = d ? String(d.to) : "", d && (ne(t("atBone")) || (t("atBone").value = d.bone || ""), ae("#atOff", d.off), ae("#atRot", d.rot), t("atCol").checked = !1 !== d.collision, t("atFixed").checked = !1 !== d.fixedRot), t("pTransform").classList.toggle("disabled", !!d)
    }

    function ie(e, t, n) {
        return i("prop", {
            field: e,
            value: t,
            uids: n
        }).then(e => (e && !1 === e.ok && l(a("t_no_sel")), e))
    }
    t("pName").addEventListener("change", () => ie("name", t("pName").value.trim(), p.active ? [p.active] : void 0)), t("pLayer").addEventListener("change", () => ie("layer", t("pLayer").value)), ["pos", "rot"].forEach(e => {
        n('.xyz[data-field="' + e + '"] input').forEach(t => {
            t.addEventListener("change", () => {
                const n = {};
                n[t.dataset.a] = parseFloat(t.value), !isNaN(n[t.dataset.a]) && p.active && ie(e, n, [p.active])
            }), t.addEventListener("keydown", e => {
                e.stopPropagation(), "Enter" === e.key && t.blur()
            })
        })
    }), t("pFrozen").addEventListener("change", () => ie("frozen", t("pFrozen").checked)), t("pCollision").addEventListener("change", () => ie("collision", t("pCollision").checked)), t("pVisible").addEventListener("change", () => ie("visible", t("pVisible").checked)), t("pGround").addEventListener("click", () => V("ground")), t("pResetRot").addEventListener("click", () => ie("resetRot", !0)), t("pGoto").addEventListener("click", () => {
        p.active && V("goto", {
            uid: p.active
        })
    }), t("pCopyName").addEventListener("click", () => {
        p.rec && e.copyText(e.recName(p.rec))
    }), t("pNudge").addEventListener("click", () => {
        t("nudgeBox").hidden = !t("nudgeBox").hidden
    }), t("nudgeBox").addEventListener("click", e => {
        const n = e.target.closest("button[data-n]");
        if (!n) return;
        const a = parseFloat(t("nudgeStep").value) || .05,
            o = {
                x: 0,
                y: 0,
                z: 0
            };
        o[n.dataset.n[0]] = "+" === n.dataset.n[1] ? a : -a, ie("move", o)
    }), [
        ["yLod", "lod"],
        ["yScaleXY", "scaleXY"],
        ["yScaleZ", "scaleZ"],
        ["yFlags", "flags"]
    ].forEach(([e, n]) => {
        const a = () => {
            const a = {},
                o = parseFloat(t(e).value);
            a[n] = !(isNaN(o) || o <= 0) && o, p.rec && (p.rec.ymap = Object.assign({}, p.rec.ymap || {}, a)), "scaleXY" !== n && "scaleZ" !== n || ce(p.rec ? p.rec.ymap : a), ie("ymap", a)
        };
        t(e).addEventListener("change", a);
        let o = null;
        t(e).addEventListener("input", () => {
            clearTimeout(o), o = setTimeout(a, 400)
        })
    });
    let se = null,
        le = null;
    const de = e => ({
        xy: +(e && e.scaleXY) || 1,
        z: +(e && e.scaleZ) || 1
    });

    function ce(n) {
        const a = de(n),
            o = Math.abs(a.xy - a.z) < 1e-6;
        document.activeElement !== t("sRange") && (t("sRange").value = Math.round(100 * Math.max(a.xy, a.z)), e.paintRange(t("sRange"))), t("sVal").textContent = o ? a.xy.toFixed(2) + "×" : a.xy.toFixed(2) + "× · " + a.z.toFixed(2) + "×", t("sLock").dataset.user || (t("sLock").checked = o, t("sAxes").hidden = o), ne(t("yScaleXY")) || (t("yScaleXY").value = 1 === a.xy ? "" : a.xy), ne(t("yScaleZ")) || (t("yScaleZ").value = 1 === a.z ? "" : a.z)
    }

    function re(e, t) {
        const n = e => Math.max(.05, Math.min(20, +e || 1));
        e = n(e), t = n(t);
        const o = {
            scaleXY: !(Math.abs(e - 1) < 1e-4) && +e.toFixed(3),
            scaleZ: !(Math.abs(t - 1) < 1e-4) && +t.toFixed(3)
        };
        return p.rec && (p.rec.ymap = Object.assign({}, p.rec.ymap || {}, o)), ce(p.rec ? p.rec.ymap : o), ie("ymap", o).then(e => (p.sel.length > 1 && l(a("t_scale_multi", {
            n: p.sel.length
        })), e))
    }

    function pe() {
        const e = +t("sRange").value / 100;
        if (t("sLock").checked) return re(e, e);
        const n = de(p.rec && p.rec.ymap),
            a = e / Math.max(n.xy, n.z);
        return re(n.xy * a, n.z * a)
    }
    t("sRange").addEventListener("input", () => {
        t("sVal").textContent = (+t("sRange").value / 100).toFixed(2) + "×", e.paintRange(t("sRange")), clearTimeout(le), le = setTimeout(pe, 120)
    }), t("sRange").addEventListener("change", () => {
        clearTimeout(le), pe()
    }), n("#sQuick [data-sc]").forEach(e => e.addEventListener("click", () => re(+e.dataset.sc, +e.dataset.sc))), t("sLock").addEventListener("change", () => {
        if (t("sLock").dataset.user = "1", t("sAxes").hidden = t("sLock").checked, t("sLock").checked) {
            const e = de(p.rec && p.rec.ymap);
            re(e.xy, e.xy)
        }
    }), t("lInt").addEventListener("input", () => {
        t("lIntV").textContent = (+t("lInt").value / 10).toFixed(1)
    });
    const ue = () => {
        t("lNoLeakBox").hidden = !t("lNoLeak").checked, t("lRangeV").textContent = (+t("lRange").value / 10).toFixed(1) + " m", t("lPowerV").textContent = (+t("lPower").value / 10).toFixed(1), t("lOzV").textContent = (+t("lOz").value / 100).toFixed(2) + " m"
    };
    ["lNoLeak", "lRange", "lPower", "lOz"].forEach(e => t(e).addEventListener("input", ue)), t("lNoLeak").addEventListener("change", ue), t("lApply").addEventListener("click", () => {
        const e = t("lColor").value;
        ie("lights", {
            intensity: +t("lInt").value / 10,
            color: {
                r: parseInt(e.slice(1, 3), 16),
                g: parseInt(e.slice(3, 5), 16),
                b: parseInt(e.slice(5, 7), 16)
            },
            type: +t("lType").value,
            noleak: t("lNoLeak").checked,
            range: +t("lRange").value / 10,
            power: +t("lPower").value / 10,
            oz: +t("lOz").value / 100
        })
    }), t("lOff").addEventListener("click", () => ie("lightsOff", !0));
    const me = e => ie("ped", e);
    t("pedOutPrev").addEventListener("click", () => {
        const e = Math.max(-1, (+t("pedOutfit").value || 0) - 1);
        t("pedOutfit").value = e, me({
            outfit: e
        })
    }), t("pedOutNext").addEventListener("click", () => {
        const e = (+t("pedOutfit").value || 0) + 1;
        t("pedOutfit").value = e, me({
            outfit: e
        })
    }), t("pedOutfit").addEventListener("change", () => me({
        outfit: +t("pedOutfit").value
    })), t("pedBlock").addEventListener("change", () => me({
        block: t("pedBlock").checked
    })), t("pedInv").addEventListener("change", () => me({
        invincible: t("pedInv").checked
    })), t("pedScale").addEventListener("input", () => {
        t("pedScaleV").textContent = (+t("pedScale").value / 100).toFixed(2)
    }), t("pedScale").addEventListener("change", () => me({
        scale: +t("pedScale").value / 100
    })), t("pedPlayScen").addEventListener("click", () => me({
        scenario: t("pedScenario").value.trim()
    })), t("pedPlayAnim").addEventListener("click", () => {
        at(), me({
            anim: {
                dict: t("pedAnimDict").value.trim(),
                name: t("pedAnimName").value.trim(),
                flag: +t("pedAnimFlag").value || 1
            }
        })
    }), t("pedClear").addEventListener("click", () => me({
        clearTasks: !0
    })), t("pedGiveW").addEventListener("click", () => {
        const e = t("pedWeapon").value.trim();
        e && me({
            weapon: e
        })
    }), t("pedRemoveW").addEventListener("click", () => me({
        removeWeapons: !0
    }));
    const ve = e => {
        const t = {};
        return n(e + " input").forEach(e => {
            t[e.dataset.a] = parseFloat(e.value) || 0
        }), t
    };

    function fe() {
        t("toolsSelInfo").textContent = p.sel.length ? a("tools_sel", {
            n: p.sel.length
        }) : a("tools_nosel")
    }

    function he() {
        t("fillModels").innerHTML = p.fillModels.length ? p.fillModels.map((e, t) => '<button class="chip" data-i="' + t + '" title="×">' + o(e) + " ×</button>").join("") : '<span class="hint">—</span>'
    }
    t("atApply").addEventListener("click", () => {
        const e = t("atTo").value;
        "" !== e && ie("attach", {
            to: +e,
            bone: t("atBone").value.trim() || void 0,
            off: ve("#atOff"),
            rot: ve("#atRot"),
            collision: t("atCol").checked,
            fixedRot: t("atFixed").checked
        }, p.active ? [p.active] : void 0)
    }), t("atDetach").addEventListener("click", () => ie("detach", !0)), n("#atOff input, #atRot input").forEach(e => e.addEventListener("change", () => {
        p.rec && p.rec.attach && t("atApply").click()
    })), t("pCopyT").addEventListener("click", () => {
        p.rec && (p.clipT = {
            pos: Object.assign({}, p.rec.pos),
            rot: Object.assign({}, p.rec.rot)
        }, l(a("t_copied"), "ok"))
    }), t("pPasteT").addEventListener("click", () => {
        p.clipT && ie("pos", p.clipT.pos).then(() => ie("rot", p.clipT.rot))
    }), t("pCopyFormats").addEventListener("click", n => {
        const a = n.target.closest("[data-cf]");
        if (!a || !p.rec) return;
        const o = p.rec,
            i = o.pos,
            s = o.rot,
            l = e => (+e).toFixed(4),
            d = e.recName(o);
        let r = "";
        switch (a.dataset.cf) {
            case "vec3":
                r = "vec3(" + l(i.x) + ", " + l(i.y) + ", " + l(i.z) + ")";
                break;
            case "vec4":
                r = "vec4(" + l(i.x) + ", " + l(i.y) + ", " + l(i.z) + ", " + l(s.z) + ")";
                break;
            case "heading":
                r = l(s.z);
                break;
            case "lua":
                r = "{ model = '" + d + "', coords = vector3(" + l(i.x) + ", " + l(i.y) + ", " + l(i.z) + "), rotation = vector3(" + l(s.x) + ", " + l(s.y) + ", " + l(s.z) + ") }";
                break;
            case "json":
                r = JSON.stringify({
                    model: d,
                    x: +l(i.x),
                    y: +l(i.y),
                    z: +l(i.z),
                    pitch: +l(s.x),
                    roll: +l(s.y),
                    yaw: +l(s.z)
                });
                break;
            case "xml":
                r = c.exporters.ymap({
                    entities: [o]
                }, {
                    lod: +t("exLod").value || 150
                }).split("<entities>\n")[1].split("\t</entities>")[0]
        }
        e.copyText(r)
    }), b("alAxis", () => {}), n("[data-al]").forEach(e => e.addEventListener("click", () => {
        if (p.sel.length < 2) return l(a("t_need2"));
        V("align", {
            axis: L("alAxis"),
            mode: e.dataset.al
        })
    })), t("alDist").addEventListener("click", () => {
        if (p.sel.length < 3) return l(a("t_need3"));
        V("distribute", {
            axis: L("alAxis")
        })
    }), t("mirX").addEventListener("click", () => V("mirror", {
        axis: "x"
    })), t("mirY").addEventListener("click", () => V("mirror", {
        axis: "y"
    })), t("tGround").addEventListener("click", () => V("ground")), t("alKit").addEventListener("click", () => {
        if (!p.sel.length) return l(a("t_no_sel"));
        i("place", {
            op: "alignKit"
        }).then(e => {
            if (!e || !1 === e.ok) return l(a("t_no_sel"), "err");
            p.tool = "place", X(), l(a("t_align_kit"), "ok")
        })
    }), b("arMode", e => {
        t("arLine").hidden = "line" !== e, t("arCircle").hidden = "circle" !== e
    }), t("arFromSize").addEventListener("click", () => {
        if (!p.rec || !p.rec.size) return l(a("t_no_sel"));
        const e = n("#arOff input");
        e[0].value = (+p.rec.size.x).toFixed(3), e[1].value = 0, e[2].value = 0, t("arLocal").checked = !0
    }), t("arRun").addEventListener("click", () => {
        if (!p.sel.length) return l(a("t_no_sel"));
        const e = L("arMode"),
            n = ve("#arOff");
        V("array", {
            params: {
                mode: e,
                count: +t("arCount").value || 1,
                x: n.x,
                y: n.y,
                z: n.z,
                yaw: +t("arYaw").value || 0,
                local_: t("arLocal").checked,
                radius: +t("arRadius").value || 3,
                rotate: t("arRotate").checked,
                center: t("arCursor").checked ? "cursor" : "auto"
            }
        }).then(e => {
            e && e.n && l(a("t_array_n", {
                n: e.n
            }), "ok")
        })
    }), t("fillModels").addEventListener("click", e => {
        const t = e.target.closest("[data-i]");
        t && (p.fillModels.splice(+t.dataset.i, 1), E(), he())
    }), t("fillAddSpawn").addEventListener("click", () => {
        p.spawn && !p.fillModels.includes(p.spawn.name) && (p.fillModels.push(p.spawn.name), E(), he())
    }), t("fillClearModels").addEventListener("click", () => {
        p.fillModels = [], E(), he()
    });
    const ge = () => {
        t("fillSpacingV").textContent = (+t("fillSpacing").value / 10).toFixed(1) + " m", t("fillJitterV").textContent = t("fillJitter").value + "%"
    };
    ["fillSpacing", "fillJitter"].forEach(e => t(e).addEventListener("input", ge)), ge(), t("fillDraw").addEventListener("click", () => {
        p.tool = "fill", i("tool", {
            tool: "fill",
            keepFill: !0
        }), X()
    }), t("fillUndo").addEventListener("click", () => i("fill", {
        op: "undo"
    }).then(e => {
        t("fillInfo").textContent = a("fill_points", {
            n: e.n || 0
        })
    })), t("fillPreview").addEventListener("click", () => {
        if (!p.fillModels.length) return l(a("t_fill_models"), "err");
        const e = {
            models: p.fillModels,
            spacing: +t("fillSpacing").value / 10,
            jitter: +t("fillJitter").value / 100,
            randomYaw: t("fillYaw").checked,
            slope: t("fillSlope").checked,
            zMin: -(+t("fillZMin").value || 0),
            zMax: -(+t("fillZMax").value || 0)
        };
        i("fill", {
            op: "preview",
            params: e
        }).then(e => {
            if (e && "need_points" === e.err) return l(a("t_fill_need"), "err");
            t("fillInfo").textContent = a("fill_prev_n", {
                n: e && e.n || 0
            })
        })
    }), t("fillOk").addEventListener("click", () => i("fill", {
        op: "confirm"
    }).then(e => {
        t("fillInfo").textContent = "", e && e.n && l(a("t_loaded", {
            n: e.n
        }), "ok"), H("select")
    })), [
        ["decCount", e => e],
        ["decWall", e => e + "%"],
        ["decSpacing", e => (e / 10).toFixed(1) + " m"]
    ].forEach(([n, a]) => {
        t(n).addEventListener("input", () => {
            t(n + "V").textContent = a(+t(n).value), e.paintRange(t(n))
        })
    });
    let ke = !1,
        ye = [];
    const xe = e.store.get("decOff", {});

    function be() {
        const a = ye.find(e => e.id === t("decPreset").value),
            i = xe[t("decPreset").value] || [];
        t("decCats").innerHTML = a ? a.cats.map(e => `<button class="chip${i.includes(e.id)?"":" active"}" data-dc="${o(e.id)}">${o(e.label)}</button>`).join("") : "", n("#decCats [data-dc]").forEach(n => n.addEventListener("click", () => {
            const a = n.dataset.dc,
                o = xe[t("decPreset").value] = xe[t("decPreset").value] || [],
                i = o.indexOf(a);
            i >= 0 ? o.splice(i, 1) : o.push(a), e.store.set("decOff", xe), be()
        }))
    }

    function _e() {
        i("decorList", {
            lang: e.lang || "pt"
        }).then(n => {
            ye = n && n.list || [];
            const a = t("decPreset").value || e.store.get("decKit", "dungeon");
            t("decPreset").innerHTML = ye.map(e => `<option value="${o(e.id)}">${o(e.label)}</option>`).join(""), ye.some(e => e.id === a) && (t("decPreset").value = a), be()
        })
    }
    t("decPreset").addEventListener("change", () => {
        e.store.set("decKit", t("decPreset").value), be()
    }), _e(), n('[data-tab="tools"]').forEach(e => e.addEventListener("click", () => {
        ye.length || _e()
    })), t("decRun").addEventListener("click", () => {
        if (ke) return;
        const n = ye.find(e => e.id === t("decPreset").value),
            o = xe[t("decPreset").value] || [],
            s = n ? n.cats.filter(e => !o.includes(e.id)).map(e => e.id) : [];
        if (n && !s.length) return l(a("decor_nocats"), "err");
        ke = !0, t("decRun").disabled = !0, t("decInfo").textContent = a("decor_working"), i("decor", {
            preset: t("decPreset").value,
            cats: s,
            count: +t("decCount").value,
            wall: +t("decWall").value / 100,
            spacing: +t("decSpacing").value / 10,
            floorOnly: t("decFloor").checked,
            ground: t("decGround").checked,
            lang: e.lang || "pt"
        }).then(e => {
            if (ke = !1, t("decRun").disabled = !1, e) {
                if ("full" === e.err) return t("decInfo").textContent = a("decor_full", {
                    m: e.max || 1e3
                }), l(a("decor_full", {
                    m: e.max || 1e3
                }), "err");
                if (!e.n) return t("decInfo").textContent = a("decor_none"), l(a("decor_none"), "err");
                t("decInfo").textContent = a("decor_done", {
                    n: e.n,
                    t: e.total,
                    m: e.max
                }), l(a("decor_done", {
                    n: e.n,
                    t: e.total,
                    m: e.max
                }), "ok")
            } else t("decInfo").textContent = ""
        })
    }), t("decUndo").addEventListener("click", () => V("undo")), t("fillCancel").addEventListener("click", () => {
        i("fill", {
            op: "reset"
        }), t("fillInfo").textContent = "", H("select")
    });
    let Le = [];

    function Ee() {
        s("list", {
            kind: "kit"
        }).then(t => {
            Le = t && t.list || [], Le.sort((e, t) => String(e.name).localeCompare(String(t.name), "pt", {
                sensitivity: "base",
                numeric: !0
            })), e.kits = Le.slice(), we(), j(), "groups" === S && O()
        })
    }

    function we() {
        t("kitList").innerHTML = Le.length ? Le.map(t => '<div class="item" data-id="' + t.id + '"><div class="info"><b>' + o(t.name) + "</b><span>" + t.count + " · " + o(t.author || "") + '</span></div><div class="acts"><button class="btn sm primary" data-op="place">' + o(a("place_kit")) + '</button><button class="ibtn sm danger" data-op="del">' + e.icon("trash") + "</button></div></div>").join("") : '<div class="hint">' + o(a("kits_empty")) + "</div>"
    }

    function Me() {
        i("place", {
            op: "clipboard"
        }).then(e => {
            if (!e || !1 === e.ok) return l(a("t_clip_empty"));
            p.tool = "place", X(), l(a("t_ghost"))
        })
    }

    function Ce(e, t) {
        if (!p.sel.length) return l(a("t_no_sel"));
        V("swap", {
            kind: t,
            name: e
        }).then(e => l(a("t_swap_n", {
            n: e && e.n || 0
        }), e && e.n ? "ok" : "err"))
    }
    e.refreshKits = () => Ee(), t("kitList").addEventListener("click", t => {
        const n = t.target.closest("[data-op]");
        if (!n) return;
        const o = +n.closest(".item").dataset.id,
            i = Le.find(e => e.id === o);
        "del" !== n.dataset.op ? e.placeKit(o) : e.confirm(a("md_confirm"), a("md_delete", {
            n: i ? i.name : o
        })).then(e => {
            e && s("delete", {
                id: o
            }).then(Ee)
        })
    }), e.placeKit = e => {
        s("get", {
            id: e
        }).then(e => {
            e && e.ok && i("place", {
                op: "set",
                items: e.record.data.items,
                source: "kit",
                label: e.record.name
            }).then(t => {
                if (t && !1 === t.ok) return l(a("t_bad_model", {
                    n: e.record.name
                }), "err");
                p.tool = "place", X(), l(a("t_ghost"))
            })
        })
    }, Ee(), t("kitSave").addEventListener("click", () => {
        const e = t("kitName").value.trim();
        e ? V("kitItems").then(n => {
            if (!n || !n.items) return l(a("t_no_sel"), "err");
            s("saveKit", {
                name: e,
                items: n.items
            }).then(e => {
                e && e.ok && (l(a("t_kit_saved"), "ok"), t("kitName").value = "", Ee())
            })
        }) : t("kitName").focus()
    }), t("sceneSaveKit").addEventListener("click", () => {
        if (!p.sel.length) return l(a("t_no_sel"));
        e.prompt(a("save_kit_quick"), a("kit_name_ph"), "").then(e => {
            (e = (e || "").trim()) && V("kitItems").then(t => {
                if (!t || !t.items) return l(a("t_no_sel"), "err");
                s("saveKit", {
                    name: e,
                    items: t.items
                }).then(e => {
                    e && e.ok && (l(a("t_kit_saved"), "ok"), Ee())
                })
            })
        })
    }), t("tCopy").addEventListener("click", () => V("copy")), t("tPaste").addEventListener("click", Me), t("swapRun").addEventListener("click", () => {
        p.spawn ? Ce(p.spawn.name, p.spawn.kind) : l(a("swap_none"))
    });
    let Se = "project",
        ze = [];

    function je() {
        s("list", {
            kind: Se
        }).then(n => {
            ze = n && n.list || [], n && n.storage && (p.storage = n.storage), t("storageInfo").textContent = p.storage ? a("storage_" + p.storage) : e.IN_GAME ? "" : a("storage_preview"), Re()
        })
    }

    function Te(e) {
        if (!e) return "";
        const t = new Date(1e3 * e);
        return t.toLocaleDateString() + " " + t.toLocaleTimeString().slice(0, 5)
    }

    function Re() {
        t("projList").innerHTML = ze.length ? ze.map(t => '<div class="item' + (t.name === p.db.name && "project" === Se ? " cur" : "") + '" data-id="' + t.id + '"><div class="info"><b>' + o(t.name) + "</b><span>" + o(a("proj_by", {
            n: t.count,
            a: t.author || "",
            d: Te(t.updated)
        })) + (t.editing ? " · " + o(a("proj_editing", {
            n: t.editing
        })) : "") + '</span></div><div class="acts"><button class="btn sm primary" data-op="load">' + o(a("load")) + "</button>" + ("project" === Se ? '<button class="ibtn sm" data-op="rename" data-tip="rename">' + e.icon("edit") + "</button>" : "") + '<button class="ibtn sm danger" data-op="del">' + e.icon("trash") + "</button></div></div>").join("") : '<div class="empty">' + o(a("proj_empty")) + "</div>"
    }

    function Fe(e, t, n) {
        return i("project", {
            op: "load",
            data: e,
            mode: t
        }).then(e => {
            if (e && !1 !== e.ok) return e.ghost ? (p.tool = "place", X(), void l(a("t_ghost"))) : void l(n || a("t_loaded", {
                n: e.n || 0
            }), "ok");
            l(a(e && "no_cursor" === e.err ? "t_no_cursor" : "t_import_err"), "err")
        })
    }

    function Oe(e) {
        if (!(e = (e || t("projInput").value || p.db.name || "").trim())) return x("projects"), void t("projInput").focus();
        s("saveProject", {
            name: e
        }).then(t => {
            t && t.ok ? (l(a("t_saved", {
                n: e
            }), "ok"), i("project", {
                op: "saved",
                name: e
            }), "project" === Se && je()) : t && t.handled || l(a("t_save_err", {
                e: t && t.err || "?"
            }), "err")
        })
    }

    function Ae() {
        const e = t("exScope").value;
        t("exScope").innerHTML = '<option value="all">' + o(a("sc_all")) + '</option><option value="sel">' + o(a("sc_sel")) + "</option>" + p.db.layers.map(e => '<option value="layer:' + o(e.id) + '">' + o(a("sc_layer", {
            n: $(e.id)
        })) + "</option>").join(""), e && (t("exScope").value = e), t("exScope").value || (t("exScope").value = "all"), t("exName").value || (t("exName").value = (p.db.name || "garden_map").replace(/[^\w-]/g, "_"))
    }

    function Ie() {
        const n = t("exFormat").value;
        e.store.set("exFormat", n), t("exMlo").hidden = "mlo" !== n, t("exLodRow").hidden = "ymap" !== n && "mlo" !== n, "mlo" !== n || t("exLod").dataset.touched || (t("exLod").value = 30), "ymap" !== n || t("exLod").dataset.touched || (t("exLod").value = 150);
        const o = {
            plants: "note_plants",
            mlo: "note_mlo",
            ymap: "note_peds"
        } [n];
        t("exNote").hidden = !o, o && (t("exNote").textContent = a(o)), t("exResource").hidden = "ymap" !== n
    }
    b("projKind", e => {
        Se = e, je()
    }), b("projLoadMode", () => {}), t("projRefresh").addEventListener("click", je), t("projList").addEventListener("click", async t => {
        const n = t.target.closest("[data-op]");
        if (!n) return;
        const o = +n.closest(".item").dataset.id,
            i = ze.find(e => e.id === o);
        if ("del" === n.dataset.op) return void(await e.confirm(a("md_confirm"), a("md_delete", {
            n: i.name
        })) && s("delete", {
            id: o
        }).then(() => {
            l(a("t_deleted_proj")), je()
        }));
        if ("rename" === n.dataset.op) {
            const t = await e.prompt(a("rename"), "", i.name);
            return void(t && s("rename", {
                id: o,
                name: t
            }).then(je))
        }
        const d = L("projLoadMode");
        if ("replace" === d && p.db.dirty && p.db.list.length && !await e.confirm(a("md_confirm"), a("t_unsaved"))) return;
        const c = await s("get", {
            id: o
        });
        if (!c || !c.ok) return;
        if (c.lockedBy && !await e.confirm(a("md_confirm"), a("md_proj_locked", {
                n: c.lockedBy
            }))) return;
        const r = c.record.data || {};
        "project" === Se && "replace" === d && (r.name = c.record.name), Fe(r, d, "backup" === Se ? a("t_backup") : null)
    }), t("projSave").addEventListener("click", () => Oe()), t("projInput").addEventListener("keydown", e => {
        e.stopPropagation(), "Enter" === e.key && Oe()
    }), t("projNew").addEventListener("click", async () => {
        await e.confirm(a("md_confirm"), a("md_new_proj")) && i("project", {
            op: "new",
            name: ""
        }).then(() => l(a("t_new")))
    }), t("migrateRun").addEventListener("click", () => {
        i("project", {
            op: "kvp"
        }).then(async e => {
            const t = e && e.dbs || [];
            try {
                const t = e && e.favourites ? JSON.parse(e.favourites) : null;
                t && "object" == typeof t && Object.values(t).forEach(e => {
                    Array.isArray(e) && e.forEach(e => "string" == typeof e && p.favs.add(e))
                }), E()
            } catch (e) {}
            if (!t.length) return l(a("t_migrate_none"));
            let n = 0;
            for (const e of t) try {
                const t = c.spoonerDb(JSON.parse(e.raw)),
                    a = {
                        format: "garden-spawner",
                        version: 5,
                        name: e.name,
                        layers: [{
                            id: "default",
                            name: "Padrão",
                            visible: !0,
                            locked: !1
                        }],
                        entities: t.entities,
                        deleted: t.deleted
                    },
                    o = await s("saveProject", {
                        name: "spooner · " + e.name,
                        data: a
                    });
                o && o.ok && n++
            } catch (e) {}
            l(a("t_migrated", {
                n: n
            }), "ok"), je()
        })
    }), b("ioMode", e => {
        t("exportBox").hidden = "export" !== e, t("importBox").hidden = "import" !== e
    }), t("exFormat").addEventListener("change", Ie), t("exLod").addEventListener("input", () => {
        t("exLod").dataset.touched = "1", De()
    });
    let Ne = null;

    function De() {
        clearTimeout(Ne), Ne = setTimeout(() => {
            t("exOut").value && t("exRun").click()
        }, 250)
    }

    function Pe() {
        const e = ve("#exOrigin");
        return {
            lod: +t("exLod").value || 150,
            origin: {
                x: e.x,
                y: e.y,
                z: e.z,
                h: e.h
            },
            wrap: t("exMloWrap").checked,
            creator: "Garden Spawner"
        }
    }

    function Ke() {
        return i("project", {
            op: "serialize",
            scope: t("exScope").value
        }).then(e => e && e.data || {
            entities: [],
            deleted: []
        })
    } ["exFormat", "exScope", "exMloWrap"].forEach(e => {
        const n = t(e);
        n && n.addEventListener("change", De)
    }), n("#exOrigin input").forEach(e => e.addEventListener("input", De)), t("exRun").addEventListener("click", () => {
        Ke().then(e => {
            if (!e.entities.length && !(e.deleted || []).length) return l(a("t_export_empty"), "err"), void(t("exOut").value = "");
            t("exOut").value = c.exporters[t("exFormat").value](e, Pe())
        })
    }), t("exCopy").addEventListener("click", () => {
        t("exOut").value && e.copyText(t("exOut").value)
    }), t("exSave").addEventListener("click", () => {
        const e = t("exFormat").value,
            n = () => s("exportFile", {
                name: t("exName").value || "garden_map",
                ext: c.EXT[e],
                content: t("exOut").value
            }).then(e => l(e && e.ok ? a("t_file_saved", {
                p: e.path
            }) : a("t_save_err", {
                e: e && e.err || "?"
            }), e && e.ok ? "ok" : "err"));
        t("exOut").value ? n() : (t("exRun").click(), setTimeout(n, 300))
    }), t("exResource").addEventListener("click", () => {
        Ke().then(e => {
            if (!e.entities.length) return l(a("t_export_empty"), "err");
            const n = (t("exName").value || "garden_map").replace(/[^\w-]/g, "_");
            s("generate", {
                name: n,
                files: c.resourceFiles(e, n, Pe())
            }).then(e => l(e && e.ok ? a("t_res_saved", {
                p: e.folder
            }) : a("t_save_err", {
                e: e && e.err || "?"
            }), e && e.ok ? "ok" : "err"))
        })
    });
    const Ye = (e, t, a, o) => {
        const i = n("#exOrigin input");
        i[0].value = (+e).toFixed(3), i[1].value = (+t).toFixed(3), i[2].value = (+a).toFixed(3), i[3].value = (+o).toFixed(2)
    };

    function Be() {
        e.applyLang(), _("setLang", e.lang), t("exFormat").innerHTML = c.EXPORT_LIST.map(e => '<option value="' + e + '">' + o(a(c.LABEL[e])) + "</option>").join(""), t("imFormat").innerHTML = c.IMPORT_LIST.map(e => '<option value="' + e + '">' + o(a(c.LABEL[e])) + "</option>").join(""), t("exFormat").value = e.store.get("exFormat", "ymap"), c.exporters[t("exFormat").value] || (t("exFormat").value = "ymap"), Ie(), Ae(), j(), O(), ee(), q(), oe(), Y(), Ve(), te(), he(), we(), ze.length && Re()
    }
    t("exOrigSel").addEventListener("click", () => {
        if (!p.rec) return l(a("t_no_sel"));
        Ye(p.rec.pos.x, p.rec.pos.y, p.rec.pos.z, p.rec.rot.z)
    }), t("exOrigMouse").addEventListener("click", () => {
        const e = p.frame && p.frame.h;
        if (!e) return l(a("t_no_cursor"));
        Ye(e[0], e[1], e[2], 0)
    }), t("exOrigOld").addEventListener("click", () => {
        Ye(0, 0, 120, 0), t("exMloWrap").checked = !0, t("exLod").value = 30
    }), t("imFetch").addEventListener("click", () => {
        const e = t("imUrl").value.trim();
        e && fetch(e).then(e => e.text()).then(e => {
            t("imIn").value = e
        }).catch(() => l(a("t_fetch_err"), "err"))
    }), b("imMode", () => {}), t("imRun").addEventListener("click", async () => {
        const n = t("imIn").value,
            o = c.parse(n, t("imFormat").value);
        if (!o) return l(a("t_import_err"), "err"), void(t("imInfo").textContent = "");
        if (o.backup) {
            let e = 0;
            for (const t of Object.keys(o.backup)) {
                const n = o.backup[t],
                    a = await s("saveProject", {
                        name: "spooner · " + t,
                        data: {
                            format: "garden-spawner",
                            version: 5,
                            name: t,
                            layers: [{
                                id: "default",
                                name: "Padrão",
                                visible: !0,
                                locked: !1
                            }],
                            entities: n.entities,
                            deleted: n.deleted
                        }
                    });
                a && a.ok && e++
            }
            return void l(a("t_migrated", {
                n: e
            }), "ok")
        }
        const i = {
            format: "garden-spawner",
            entities: o.entities || [],
            deleted: o.deleted || [],
            layers: o.layers,
            name: o.name
        };
        t("imInfo").textContent = a(c.LABEL[o._format]) + " · " + i.entities.length + " · " + (i.deleted || []).length;
        let d = L("imMode");
        o.relative && (d = "cursor"), "replace" === d && p.db.dirty && p.db.list.length && !await e.confirm(a("md_confirm"), a("t_unsaved")) || Fe(i, d, a("t_import_ok", {
            n: i.entities.length
        }))
    }), b("setLang", t => {
        e.lang = t, e.store.set("lang", t), Be()
    });
    const He = Object.assign({
            sens: 14,
            fov: 55,
            gizmo: 100,
            ui: 100,
            snapMove: .25,
            snapRot: 15
        }, e.store.get("settings", {})),
        Ge = () => e.store.set("settings", He);

    function Xe() {
        t("setSens").value = He.sens, t("setSensV").textContent = (He.sens / 100).toFixed(2), t("setFov").value = He.fov, t("setFovV").textContent = He.fov, t("setGizmo").value = He.gizmo, t("setGizmoV").textContent = He.gizmo + "%", t("setUi").value = He.ui, t("setUiV").textContent = He.ui + "%", t("setSnapMove").value = He.snapMove, t("setSnapRot").value = He.snapRot, d.st.size = He.gizmo / 100, d.st.snap.move = He.snapMove, d.st.snap.rot = He.snapRot, document.documentElement.style.setProperty("--ui", He.ui / 100), n("input[type=range]").forEach(e.paintRange)
    }
    t("setSens").addEventListener("input", () => {
        He.sens = +t("setSens").value, t("setSensV").textContent = (He.sens / 100).toFixed(2), i("cam", {
            sensitivity: He.sens / 100
        }), Ge()
    }), t("setFov").addEventListener("input", () => {
        He.fov = +t("setFov").value, t("setFovV").textContent = He.fov, i("cam", {
            fov: He.fov
        }), Ge()
    }), t("setGizmo").addEventListener("input", () => {
        He.gizmo = +t("setGizmo").value, Xe(), Ge()
    }), t("setUi").addEventListener("change", () => {
        He.ui = +t("setUi").value, Xe(), Ge(), Mt()
    }), t("setUi").addEventListener("input", () => {
        t("setUiV").textContent = t("setUi").value + "%"
    }), t("setSnapMove").addEventListener("change", () => {
        He.snapMove = Math.max(.001, +t("setSnapMove").value || .25), Xe(), Ge(), i("act", {
            op: "snap",
            move: He.snapMove
        }), X()
    }), t("setSnapRot").addEventListener("change", () => {
        He.snapRot = Math.max(.1, +t("setSnapRot").value || 15), Xe(), Ge(), i("act", {
            op: "snap",
            rot: He.snapRot
        }), X()
    }), t("setLabels").addEventListener("change", () => {
        p.labels = !t("setLabels").checked, W()
    }), t("setToPlayer").addEventListener("click", () => i("cam", {
        toPlayer: !0
    })), t("setTeleport").addEventListener("click", () => i("act", {
        op: "teleport"
    }));
    const We = [
        ["help_nav", [
            ["RMB + mouse", "k_look"],
            ["RMB + W A S D", "k_fly"],
            ["Q / E", "k_updown"],
            ["Shift / Ctrl", "k_fast"],
            ["MMB", "k_orbit"],
            ["Shift + MMB", "k_pan"],
            ["Roda", "k_zoom"],
            ["RMB + roda", "k_speed"],
            ["F", "k_frame"]
        ]],
        ["help_sel", [
            ["Clique", "k_click"],
            ["Shift + clique", "k_shiftclick"],
            ["Arrastar", "k_box"],
            ["A / Alt+A", "k_selall"],
            ["G", "k_g"],
            ["R", "k_r"],
            ["X  Y  Z", "k_xyz"],
            ["Shift + X Y Z", "k_shiftxyz"],
            ["0-9 . -", "k_num"],
            ["Enter / Esc", "k_confirm"],
            ["Ctrl", "k_ctrl"],
            ["Shift", "k_shift"]
        ]],
        ["help_edit", [
            ["Shift + D", "k_dup"],
            ["Del / X", "k_del"],
            ["Ctrl+Z / Ctrl+Y", "k_undo"],
            ["Ctrl+C / Ctrl+V", "k_copy"],
            ["End", "k_end"],
            ["Ctrl+S", "k_save"],
            ["Ctrl+K", "k_palette"]
        ]],
        ["help_tools", [
            ["P", "k_place"],
            ["Roda", "k_wheelplace"],
            ["I", "k_eyedrop"],
            ["M", "k_measure"],
            ["T", "k_grab"],
            ["B", "k_wcopy"],
            ["N", "k_labels"],
            ["H", "k_hide"],
            ["Esc", "k_esc"]
        ]]
    ];

    function Ve() {
        t("helpKeys").innerHTML = We.map(([e, t]) => "<h4>" + o(a(e)) + "</h4>" + t.map(([e, t]) => "<kbd>" + o(e) + "</kbd><span>" + o(a(t)) + "</span>").join("")).join("")
    }
    let Ue = null;

    function Ze(n) {
        if (Ue = n, !n) return void(t("inspect").hidden = !0);
        const o = e.nameOf(n.model);
        t("inName").textContent = o || "hash_" + e.hex8(n.model), t("inMeta").textContent = (n.world ? a("in_world") : a("in_project", {
            n: n.uid
        })) + " · " + e.s32(n.model) + " · 0x" + e.hex8(n.model) + "\n" + e.fmt(n.size.x) + " × " + e.fmt(n.size.y) + " × " + e.fmt(n.size.z) + " m · " + e.fmt(n.pos.x) + ", " + e.fmt(n.pos.y) + ", " + e.fmt(n.pos.z), n.owner && (t("inMeta").textContent = a("in_owner", {
            n: n.owner
        }) + "\n" + t("inMeta").textContent), n.live && (t("inMeta").textContent = a("in_live", {
            n: n.live.n
        }) + "\n" + t("inMeta").textContent);
        const i = n.world && !n.owner && !n.live;
        t("inWorldActs").hidden = !i, t("inWorldAll").hidden = !i || !n.canWorld || 3 !== n.type, t("inLiveEdit").hidden = !n.live, t("inLiveEdit").dataset.id = n.live ? n.live.id : "", t("inspect").hidden = p.uiHidden
    }
    t("inClose").addEventListener("click", () => Ze(null)), t("inUse").addEventListener("click", () => {
        Ue && K(e.nameOf(Ue.model) || String(e.s32(Ue.model)), Ue.kind || "object")
    }), t("inCopy").addEventListener("click", () => {
        Ue && e.copyText(e.nameOf(Ue.model) || "hash_" + e.hex8(Ue.model))
    }), t("inHash").addEventListener("click", () => {
        Ue && e.copyText(String(e.s32(Ue.model)))
    }), t("inAdopt").addEventListener("click", () => i("eyedrop", {
        op: "adopt"
    }).then(e => {
        e && e.uid && (Ze(null), G(p.gz))
    })), t("inDelete").addEventListener("click", () => i("eyedrop", {
        op: "delete"
    }).then(() => Ze(null)));
    const $e = [
            ["a_undo", () => V("undo")],
            ["a_redo", () => V("redo")],
            ["a_delete", () => V("delete")],
            ["a_dup", () => V("duplicate")],
            ["a_ground", () => V("ground")],
            ["a_frame", () => V("frame")],
            ["a_save", () => Oe()],
            ["a_selall", () => i("sel", {
                op: "all"
            })],
            ["a_labels", () => W()],
            ["a_snap", () => t("tbSnap").click()]
        ].concat(["catalog", "scene", "props", "tools", "projects", "maps", "team", "export", "settings", "help"].map(e => ["tab_" + e, () => {
            p.uiHidden && k(!1), x(e)
        }])),
        qe = new e.VList(t("palList"), {
            render: e => '<span class="nm">' + o(e.label) + '</span><span class="badge' + (e.k ? " k-" + e.k : "") + '">' + o(e.badge) + "</span>",
            cls: (e, t) => t === Je ? "cur" : "",
            click: e => tt(e)
        });
    let Je = 0;

    function Qe() {
        t("palette").hidden = !0, t("palInput").blur()
    }

    function et() {
        const e = t("palInput").value.trim().toLowerCase(),
            n = $e.map(([e, t]) => ({
                label: a(e),
                badge: "⌘",
                fn: t
            })).filter(t => !e || t.label.toLowerCase().includes(e));
        let o = [];
        if (e.length >= 2) {
            const t = ["garden", "objects", "propsets", "peds", "vehicles", "pickups"];
            for (const n of t) {
                for (const t of r[n] || [])
                    if (t.toLowerCase().includes(e) && (o.push({
                            label: t,
                            badge: a("cat_" + n),
                            k: C(t),
                            name: t
                        }), o.length > 300)) break;
                if (o.length > 300) break
            }
        }
        Je = 0, qe.set(n.concat(o))
    }

    function tt(e) {
        Qe(), e.fn ? e.fn() : K(e.name, e.k)
    }
    t("palInput").addEventListener("input", et), t("palInput").addEventListener("keydown", e => {
        if (e.stopPropagation(), "Escape" !== e.key) {
            if ("ArrowDown" !== e.key && "ArrowUp" !== e.key || (e.preventDefault(), Je = Math.max(0, Math.min(qe.items.length - 1, Je + ("ArrowDown" === e.key ? 1 : -1))), qe.scrollTo(Je)), "Enter" === e.key) {
                const e = qe.items[Je];
                e && tt(e)
            }
        } else Qe()
    });
    let nt = !1;

    function at() {
        if (window.GS_ANIMS || nt) return;
        nt = !0;
        const e = document.createElement("script");
        e.src = "data/animations.js", e.onload = () => {
            const e = Object.keys(window.GS_ANIMS || {});
            t("dlAnimDicts").innerHTML = e.slice(0, 4e4).map(e => '<option value="' + o(e) + '">').join("")
        }, document.body.appendChild(e)
    }
    t("pedAnimDict").addEventListener("focus", at), t("pedAnimDict").addEventListener("change", () => {
        const e = (window.GS_ANIMS || {})[t("pedAnimDict").value.trim()] || [];
        t("dlAnimNames").innerHTML = e.map(e => '<option value="' + o(e) + '">').join("")
    });
    const ot = e => !!e && !!e.closest && !!e.closest("#win, #topbar, #dock, .zoom, #inspect, #palette, #modalBg, #ctx, .toasts, #online"),
        it = () => {
            const e = document.activeElement;
            return e && /^(INPUT|TEXTAREA|SELECT)$/.test(e.tagName) && "range" !== e.type && "checkbox" !== e.type
        },
        st = (e, t) => ({
            x: e / innerWidth,
            y: t / innerHeight
        }),
        lt = e.throttle(e => {
            const t = st(p.mx, p.my);
            i("cursor", {
                x: t.x,
                y: t.y,
                inside: e,
                aspect: innerWidth / innerHeight
            })
        }, 33);
    let dt = null,
        ct = 0;

    function rt(e) {
        e && (dt = e, ct || (ct = requestAnimationFrame(() => {
            ct = 0, dt && (i("gizmo", Object.assign({
                op: "update"
            }, dt)), dt = null)
        })))
    }

    function pt() {
        ct && (cancelAnimationFrame(ct), ct = 0), dt && (i("gizmo", Object.assign({
            op: "update"
        }, dt)), dt = null)
    }
    let ut = {
            dx: 0,
            dy: 0
        },
        mt = {
            dx: 0,
            dy: 0
        };
    const vt = e.throttle(() => {
            (ut.dx || ut.dy) && (i("cam", {
                look: [ut.dx, ut.dy]
            }), ut.dx = 0, ut.dy = 0)
        }, 16),
        ft = e.throttle(() => {
            (mt.dx || mt.dy) && (p.mmb && p.mmb.pan ? i("cam", {
                pan: [mt.dx, mt.dy]
            }) : i("cam", {
                orbit: [mt.dx, mt.dy]
            }), mt.dx = 0, mt.dy = 0)
        }, 16),
        ht = {
            w: "W",
            a: "A",
            s: "S",
            d: "D",
            q: "Q",
            e: "E",
            " ": "Space",
            shift: "Shift",
            control: "Ctrl"
        },
        gt = new Set;

    function kt() {
        gt.size && (gt.clear(), i("cam", {
            releaseKeys: !0
        }))
    }

    function yt() {
        if (!p.rmb) return null;
        const e = p.rmb;
        p.rmb = null, document.body.classList.remove("look");
        try {
            document.pointerLockElement && document.exitPointerLock()
        } catch (e) {}
        return kt(), e
    }

    function xt(e) {
        d.hasPivot() && "select" === p.tool && (d.modal() || d.dragging() || d.modalBegin(e, p.mx, p.my) && (i("gizmo", {
            op: "begin",
            mode: e,
            pivot: p.pivot
        }), bt()))
    }

    function bt() {
        rt(d.modalUpdate(p.mx, p.my, p.mods)), Lt(), wt(!0)
    }

    function _t(e) {
        d.modal() && (e ? (bt(), pt(), i("gizmo", {
            op: "end"
        })) : (dt = null, pt(), i("gizmo", {
            op: "cancel"
        })), d.modalEnd(), Lt(), wt(!0))
    }

    function Lt() {
        d.st.visible = p.open && "select" === p.tool, d.st.type = p.gz, d.draw(m)
    }
    document.addEventListener("contextmenu", e => e.preventDefault()), document.addEventListener("mousedown", e => {
        if (!p.open) return;
        if (p.mx = e.clientX, p.my = e.clientY, ot(e.target)) return;
        if (document.activeElement && it() && document.activeElement.blur(), 2 === e.button) return d.modal() ? void _t(!1) : p.dragGizmo ? (p.dragGizmo = !1, d.end(), dt = null, i("gizmo", {
            op: "cancel"
        }), void Lt()) : (n = e, p.rmb = {
            x: n.clientX,
            y: n.clientY,
            moved: 0
        }, void document.body.classList.add("look"));
        var n;
        if (1 === e.button) return e.preventDefault(), p.mmb = {
            pan: e.shiftKey
        }, void i("cam", {
            orbitStart: !0
        });
        if (0 !== e.button) return;
        if (d.modal()) return void _t(!0);
        const o = st(e.clientX, e.clientY);
        if ("grab" !== p.tool && "wcopy" !== p.tool) {
            if ("select" === p.tool) {
                const t = d.hit(e.clientX, e.clientY);
                if (t) {
                    const n = d.begin(t, e.clientX, e.clientY, p.mods);
                    if (n) return p.dragGizmo = !0, document.body.classList.add("drag-gizmo"), i("gizmo", {
                        op: "begin",
                        mode: n,
                        pivot: p.pivot
                    }), void Lt()
                }
                return void(p.press = {
                    x: e.clientX,
                    y: e.clientY,
                    box: !1,
                    shift: e.shiftKey,
                    ctrl: e.ctrlKey
                })
            }
            "place" !== p.tool ? i("click", {
                x: o.x,
                y: o.y,
                shift: e.shiftKey,
                ctrl: e.ctrlKey
            }).then(e => {
                e && (void 0 !== e.eyedrop && Ze(e.eyedrop), void 0 !== e.fill && (t("fillInfo").textContent = a("fill_points", {
                    n: e.fill
                })))
            }) : i("click", {
                x: o.x,
                y: o.y,
                shift: e.shiftKey
            }).then(e => {
                e && e.tool && "place" !== e.tool && (p.tool = e.tool, X())
            })
        } else p.press = {
            x: e.clientX,
            y: e.clientY,
            box: !1,
            shift: e.shiftKey,
            ctrl: e.ctrlKey
        }
    }), document.addEventListener("mousemove", e => {
        if (!p.open) return;
        const n = e.movementX || 0,
            a = e.movementY || 0;
        if (p.rmb) return p.rmb.moved += Math.abs(n) + Math.abs(a), ut.dx += n, ut.dy += a, void vt();
        if (p.mx = e.clientX, p.my = e.clientY, d.st.mouseX = p.mx, d.st.mouseY = p.my, p.mmb) return mt.dx += n, mt.dy += a, void ft();
        if (d.modal()) return void bt();
        if (p.dragGizmo) return rt(d.update(p.mx, p.my, p.mods)), Lt(), void wt(!0);
        if (p.press) {
            const e = p.press;
            if (!e.box && Math.hypot(p.mx - e.x, p.my - e.y) > 5 && (e.box = !0), e.box) {
                const n = t("boxSel");
                n.hidden = !1, n.style.left = Math.min(e.x, p.mx) + "px", n.style.top = Math.min(e.y, p.my) + "px", n.style.width = Math.abs(p.mx - e.x) + "px", n.style.height = Math.abs(p.my - e.y) + "px"
            }
            return
        }
        const o = !ot(e.target);
        if ((o || p.inside) && lt(o), p.inside = o, o && "select" === p.tool) {
            const e = d.hit(p.mx, p.my);
            e !== d.st.hover && (d.st.hover = e, Lt())
        } else d.st.hover && (d.st.hover = null, Lt())
    }), document.addEventListener("mouseup", e => {
        if (p.open) {
            if (2 === e.button) {
                const t = yt();
                return void(t && t.moved < 6 && !ot(e.target) && ("place" === p.tool ? H("select") : "measure" === p.tool ? i("measure", {
                    op: "clear"
                }) : "eyedrop" === p.tool || "grab" === p.tool || "wcopy" === p.tool ? H("select") : "fill" === p.tool && (p.tool = "select", i("tool", {
                    tool: "select",
                    keepFill: !0
                }), X())))
            }
            if (1 !== e.button) {
                if (0 === e.button) {
                    if (p.dragGizmo) return p.dragGizmo = !1, document.body.classList.remove("drag-gizmo"), pt(), i("gizmo", {
                        op: "end"
                    }), d.end(), Lt(), void wt(!0);
                    if (p.press) {
                        const e = p.press;
                        if (p.press = null, t("boxSel").hidden = !0, e.box) {
                            const t = st(e.x, e.y),
                                n = st(p.mx, p.my);
                            i("box", {
                                x1: t.x,
                                y1: t.y,
                                x2: n.x,
                                y2: n.y,
                                add: e.shift
                            })
                        } else {
                            const t = st(e.x, e.y);
                            i("click", {
                                x: t.x,
                                y: t.y,
                                shift: e.shift,
                                ctrl: e.ctrl
                            })
                        }
                    }
                }
            } else p.mmb = null
        }
    }), document.addEventListener("wheel", e => {
        if (!p.open || ot(e.target)) return;
        const t = e.deltaY < 0 ? 1 : -1;
        if (p.rmb) i("cam", {
            speed: t
        }).then(e => {
            e && e.speed && (p.speed = e.speed, U())
        });
        else {
            if ("place" === p.tool) {
                const n = e.altKey ? 90 : e.shiftKey ? 1 : 15;
                return void i("place", {
                    op: "rotate",
                    deg: n * t,
                    snap: e.altKey ? 90 : e.shiftKey ? 0 : 15
                })
            }
            i("cam", {
                dolly: t
            })
        }
    }, {
        passive: !0
    }), window.addEventListener("blur", () => {
        kt(), yt(), p.mmb = null, i("focusLost")
    }), document.addEventListener("keydown", e => {
        if (!p.open) return;
        const n = e.key.toLowerCase();
        if ("shift" === n && (p.mods.shift = !0), "control" === n && (p.mods.ctrl = !0), "alt" === n && (p.mods.alt = !0, e.preventDefault()), !t("modalBg").hidden || !t("palette").hidden) return;
        if (p.openKey && e.key.toUpperCase() === p.openKey.toUpperCase()) return e.preventDefault(), void i("close");
        if (d.modal()) return e.preventDefault(), "escape" === n ? _t(!1) : "enter" === n ? _t(!0) : "x" === n || "y" === n || "z" === n ? (d.modalAxis({
            x: 0,
            y: 1,
            z: 2
        } [n], e.shiftKey), bt()) : "g" === n && "move" !== d.modal().mode ? (_t(!1), xt("move")) : "r" === n && "rotate" !== d.modal().mode ? (_t(!1), xt("rotate")) : /^[0-9.,-]$/.test(e.key) || "backspace" === n ? (d.modalType("Backspace" === e.key ? "Backspace" : e.key), bt()) : "shift" === n || "control" === n ? bt() : void 0;
        if (it()) return void("escape" === n && document.activeElement.blur());
        if (p.rmb && ht[n]) return e.preventDefault(), void(gt.has(n) || (gt.add(n), i("cam", {
            key: ht[n],
            down: !0
        })));
        const a = e.ctrlKey || e.metaKey;
        if (a && "k" === n) return e.preventDefault(), t("palette").hidden = !1, t("palInput").value = "", et(), void setTimeout(() => t("palInput").focus(), 20);
        if (a && "z" === n) return e.preventDefault(), void V(e.shiftKey ? "redo" : "undo");
        if (a && "y" === n) return e.preventDefault(), void V("redo");
        if (a && "c" === n) return e.preventDefault(), void V("copy");
        if (a && "v" === n) return e.preventDefault(), void Me();
        if (a && "s" === n) return e.preventDefault(), void Oe();
        if (a && "d" === n) return e.preventDefault(), void V("duplicate");
        if (a && "i" === n) return e.preventDefault(), void i("sel", {
            op: "invert"
        });
        if (!a) {
            if ("escape" === n) return e.preventDefault(), t("ctx").hidden ? p.uiHidden ? void k(!1) : "select" !== p.tool ? void H("select") : p.sel.length ? void i("sel", {
                op: "none"
            }) : void i("close") : void(t("ctx").hidden = !0);
            if ("h" !== n)
                if ("g" !== n)
                    if ("r" !== n)
                        if ("d" === n && e.shiftKey) V("duplicate").then(e => {
                            e && e.n && setTimeout(() => xt("move"), 120)
                        });
                        else if ("delete" !== n && "x" !== n)
                if ("a" !== n)
                    if ("f" !== n)
                        if ("end" !== n)
                            if ("n" !== n)
                                if ("i" !== n)
                                    if ("m" !== n)
                                        if ("t" !== n)
                                            if ("b" !== n) {
                                                if ("p" !== n) {
                                                    if ("o" === n) {
                                                        const e = "global" === p.orient ? "local" : "global";
                                                        return p.orient = e, d.st.orient = e, _("tbOrient", e), void Lt()
                                                    }
                                                    return "1" === n ? G("none") : "2" === n ? G("move") : "3" === n ? G("rotate") : "4" === n ? G("both") : void 0
                                                }
                                                H("place")
                                            } else H("wcopy" === p.tool ? "select" : "wcopy");
            else H("grab" === p.tool ? "select" : "grab");
            else H("measure" === p.tool ? "select" : "measure");
            else H("eyedrop" === p.tool ? "select" : "eyedrop");
            else W();
            else V("ground");
            else V("frame");
            else i("sel", {
                op: e.altKey ? "none" : "all"
            });
            else V("delete");
            else xt("rotate");
            else xt("move");
            else k(!p.uiHidden)
        }
    }), document.addEventListener("keyup", e => {
        const t = e.key.toLowerCase();
        "shift" === t && (p.mods.shift = !1), "control" === t && (p.mods.ctrl = !1), "alt" === t && (p.mods.alt = !1), gt.has(t) && (gt.delete(t), i("cam", {
            key: ht[t],
            down: !1
        })), !d.modal() || "shift" !== t && "control" !== t || bt()
    });
    let Et = 0;

    function wt(n) {
        const o = Date.now();
        if (!n && o - Et < 90) return;
        Et = o;
        const i = p.frame;
        let s;
        const l = d.modal();
        if (s = l ? d.modalText() : p.dragGizmo ? a(d.st.drag && "rotate" === d.st.drag.mode ? "m_rotate" : "m_move") + " · " + d.dragText() : "select" === p.tool ? a({
                none: "m_select",
                move: "m_move",
                rotate: "m_rotate",
                both: "m_both"
            } [p.gz]) : "place" === p.tool ? a("m_place") + (i && i.pl ? " · " + (i.pl[0] || "") + " · " + Math.round(i.pl[1]) + "°" : "") : a("m_" + p.tool), t("stMode").textContent = s, t("stMode").classList.toggle("modal", !!l || p.dragGizmo), i) {
            t("stCursor").textContent = i.h ? i.h.map(e => e.toFixed(2)).join(", ") : "—", t("stCam").textContent = i.c.slice(0, 3).map(e => e.toFixed(1)).join(", ") + " · " + Math.round(i.c[4]) + "°";
            const n = i.m;
            t("stMeasureRow").hidden = !n || !n.n, n && n.n && (t("stMeasure").textContent = n.dist.toFixed(2) + " m  (↔ " + n.flat.toFixed(2) + " · ↕ " + n.dz.toFixed(2) + ")"), i.hv && 0 === i.hv[0] && "eyedrop" === p.tool && (t("stMode").textContent = a("m_eyedrop") + " · " + (e.nameOf(i.hv[1]) || "hash_" + e.hex8(i.hv[1])))
        }
        t("stSel").textContent = p.sel.length + (p.active ? " · #" + p.active : "")
    }

    function Mt() {
        R.paint(), Q.paint(), t("palette").hidden || qe.paint()
    }
    if (window.addEventListener("message", n => {
            const o = n.data;
            if (o && o.a) switch (o.a) {
                case "open":
                    c = o, p.open = !0, c.resource && (e.RES = c.resource), c.speeds && (p.speeds = c.speeds), c.speed && (p.speed = c.speed), p.storage = c.storage || p.storage, p.openKey = c.openKey || "F6", null != c.labels && (p.labels = c.labels), e.lang = e.store.get("lang", null) || c.lang || "pt", window.GS_I18N[e.lang] || (e.lang = "pt"), t("ui").hidden = !1, k(!1), p.tool = "select", d.st.snap.on = e.store.get("snapOn", !1), p.place = Object.assign(p.place, e.store.get("place", {})), i("act", {
                        op: "snap",
                        on: d.st.snap.on,
                        move: He.snapMove,
                        rot: He.snapRot
                    }), i("place", {
                        op: "opts",
                        align: p.place.align,
                        wall: p.place.wall,
                        randomYaw: p.place.randomYaw
                    }), i("cam", {
                        sensitivity: He.sens / 100,
                        fov: He.fov
                    }), Xe(), Be(), U(), X(), x(e.store.get("tab", "catalog")), s("userGet").then(e => {
                        if (!e || !e.ok || !e.data) return;
                        const t = e.data;
                        Array.isArray(t.favs) && t.favs.forEach(e => p.favs.add(e)), t.cats && "object" == typeof t.cats && Object.keys(t.cats).forEach(e => {
                            p.cats[e] = Array.from(new Set([...p.cats[e] || [], ...t.cats[e] || []]))
                        }), Array.isArray(t.recent) && !p.recent.length && (p.recent = t.recent), Array.isArray(t.fill) && !p.fillModels.length && (p.fillModels = t.fill), j(), O(), he()
                    }), lt(!1);
                    break;
                case "close":
                    p.open = !1, t("ui").hidden = !0, t("palette").hidden = !0, t("modalBg").hidden = !0, t("ctx").hidden = !0, t("hiddenBanner").hidden = !0, kt(), yt(), p.mmb = null, p.press = null, p.dragGizmo = !1, d.modalEnd(), d.end(), m.clearRect(0, 0, innerWidth, innerHeight);
                    break;
                case "f":
                    p.open && function(e) {
                        p.frame = e, e.sp && e.sp !== p.speed && (p.speed = e.sp, U()), e.t && e.t !== p.tool && ("place" !== p.tool || "select" !== e.t || p.spawn) && (p.tool = e.t, X()), d.setCamera(e.c, innerWidth, innerHeight), d.setPivot(e.p || null);
                        const t = e.ps && e.p ? [
                            [e.p[0], e.p[1], e.p[2]], e.ps[0], e.ps[1]
                        ] : e.cal ? [
                            [e.cal[0], e.cal[1], e.cal[2]], e.cal[3], e.cal[4]
                        ] : null;
                        if (t) {
                            const n = d.calibrate(t[0], t[1], t[2]);
                            null !== n && (i("calib", {
                                horizontal: n
                            }), d.setCamera(e.c, innerWidth, innerHeight))
                        }
                        Lt(), wt(!1)
                    }(o);
                    break;
                case "db":
                    p.db = {
                        list: o.list || [],
                        layers: o.layers || [],
                        active: o.active,
                        deleted: o.deleted || 0,
                        name: o.name || "",
                        dirty: !!o.dirty
                    }, q(), ee(), te(), Ae(), p.rec && oe();
                    break;
                case "sel":
                    p.sel = o.sel || [], p.active = o.active || null, p.rec = o.rec || null, J.clear(), p.sel.forEach(e => J.add(e)), oe(), Q.paint(), X(), wt(!0);
                    break;
                case "hist":
                    p.hist = {
                        u: o.u,
                        r: o.r
                    }, X();
                    break;
                case "toast":
                    l(a(o.key, o.vars), o.kind)
            }
            var c
        }), t("dlScenarios").innerHTML = (r.scenarios || []).map(e => '<option value="' + o(e) + '">').join(""), t("dlWeapons").innerHTML = (r.weapons || []).map(e => '<option value="' + o(e) + '">').join(""), t("dlBones").innerHTML = (r.bones || []).map(e => '<option value="' + o(e) + '">').join(""), Y(), Ve(), he(), Xe(), U(), X(), i("ready").then(t => {
            t && t.resource && (e.RES = t.resource)
        }), !e.IN_GAME) {
        const t = [{
                u: 1,
                n: "p_chair02x",
                m: e.joaat("p_chair02x"),
                k: "object",
                l: "default"
            }, {
                u: 2,
                n: "p_table04x",
                m: e.joaat("p_table04x"),
                k: "object",
                l: "default"
            }, {
                u: 3,
                n: "p_lantern05x",
                m: e.joaat("p_lantern05x"),
                k: "object",
                l: "l1"
            }, {
                u: 4,
                n: null,
                m: e.joaat("a_m_m_valtownfolk_01"),
                k: "ped",
                l: "l1"
            }],
            n = {
                uid: 2,
                kind: "object",
                model: e.joaat("p_table04x"),
                name: "p_table04x",
                pos: {
                    x: -279.42,
                    y: 804.11,
                    z: 118.39
                },
                rot: {
                    x: 0,
                    y: 0,
                    z: 35
                },
                frozen: !0,
                collision: !0,
                visible: !0,
                layer: "default",
                size: {
                    x: 1.8,
                    y: .9,
                    z: .82
                }
            };
        e.mock = (e, t) => "place" === e && "set" === t.op ? {
            ok: !0
        } : "server" === e && "list" === t.action ? {
            ok: !0,
            storage: "mysql",
            list: "kit" === t.payload.kind ? [{
                id: 9,
                name: "Mesa de jantar",
                count: 5,
                author: "Athenas"
            }] : [{
                id: 1,
                name: "Saloon Valentine",
                count: 182,
                author: "Athenas",
                updated: Date.now() / 1e3 - 3600
            }, {
                id: 2,
                name: "Casa Lumeddie",
                count: 96,
                author: "Athenas",
                updated: Date.now() / 1e3 - 86400
            }]
        } : "project" === e && "serialize" === t.op ? {
            data: {
                entities: [n],
                deleted: []
            }
        } : "cam" === e ? {
            ok: !0,
            speed: p.speed
        } : {
            ok: !0
        }, setTimeout(() => {
            window.postMessage({
                a: "open",
                lang: "pt",
                storage: "mysql",
                speeds: p.speeds,
                speed: 5
            }, "*"), window.postMessage({
                a: "db",
                list: t,
                layers: [{
                    id: "default",
                    name: "Padrão",
                    visible: !0
                }, {
                    id: "l1",
                    name: "Salão",
                    visible: !0,
                    locked: !1
                }],
                active: "default",
                deleted: 3,
                name: "Saloon Valentine",
                dirty: !0
            }, "*"), window.postMessage({
                a: "sel",
                sel: [2, 1],
                active: 2,
                rec: n
            }, "*"), window.postMessage({
                a: "hist",
                u: 4,
                r: 1
            }, "*");
            let e = 0;
            const a = () => {
                e += .15, window.postMessage({
                    a: "f",
                    c: [-283, 796, 121, -14, 4 * Math.sin(e / 20) - 25, 55],
                    sp: 5,
                    t: "select",
                    h: [-279.2, 803.6, 118.4],
                    p: [-279.42, 804.11, 118.39].concat(d.basis(0, 0, 35).flat())
                }, "*")
            };
            setInterval(a, 50), a()
        }, 50)
    }
}();