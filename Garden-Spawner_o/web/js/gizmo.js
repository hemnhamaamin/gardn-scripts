! function() {
    "use strict";
    const t = window.GS,
        n = {};
    t.Gizmo = n;
    const o = (t, n) => [t[0] + n[0], t[1] + n[1], t[2] + n[2]],
        e = (t, n) => [t[0] - n[0], t[1] - n[1], t[2] - n[2]],
        s = (t, n) => [t[0] * n, t[1] * n, t[2] * n],
        a = (t, n) => t[0] * n[0] + t[1] * n[1] + t[2] * n[2],
        r = (t, n) => [t[1] * n[2] - t[2] * n[1], t[2] * n[0] - t[0] * n[2], t[0] * n[1] - t[1] * n[0]],
        l = t => Math.sqrt(a(t, t)),
        i = t => {
            const n = l(t);
            return n < 1e-9 ? [0, 0, 0] : s(t, 1 / n)
        },
        c = Math.PI / 180;

    function f(t, n, o) {
        const e = t * c,
            s = n * c,
            a = o * c,
            r = Math.cos(e),
            l = Math.sin(e),
            i = Math.cos(s),
            f = Math.sin(s),
            u = Math.cos(a),
            p = Math.sin(a);
        return [
            [u * i - p * l * f, p * i + u * l * f, -r * f],
            [-p * r, u * r, l],
            [u * f + p * l * i, p * f - u * l * i, r * i]
        ]
    }
    n.v = {
        add: o,
        sub: e,
        mul: s,
        dot: a,
        cross: r,
        len: l,
        norm: i
    }, n.basis = f;
    const u = ["#ff3352", "#8bdc00", "#2890ff"],
        p = ["#ff8a9c", "#c2f25c", "#7cb8ff"],
        h = ["X", "Y", "Z"],
        m = {
            type: "move",
            orient: "global",
            size: 1,
            snap: {
                on: !1,
                move: .25,
                rot: 15
            },
            hover: null,
            drag: null,
            modal: null,
            visible: !0,
            fovH: !1,
            votes: 0
        };
    n.st = m;
    let d = null,
        x = null,
        y = 1920,
        v = 1080;
    n.setCamera = (t, n, o) => {
        y = n, v = o;
        const [e, s, a] = f(t[3], 0, t[4]), r = n / o;
        let l = Math.tan(t[5] * c / 2);
        m.fovH && (l /= r), d = {
            pos: [t[0], t[1], t[2]],
            R: e,
            F: s,
            U: a,
            fov: t[5],
            tanV: l,
            aspect: r
        }
    }, n.setPivot = t => {
        x = t ? {
            pos: [t[0], t[1], t[2]],
            local: [
                [t[3], t[4], t[5]],
                [t[6], t[7], t[8]],
                [t[9], t[10], t[11]]
            ]
        } : null
    }, n.hasPivot = () => !!x, n.pivot = () => x, n.project = t => {
        if (!d) return null;
        const n = e(t, d.pos),
            o = a(n, d.F);
        if (o < .05) return null;
        const s = a(n, d.R),
            r = a(n, d.U);
        return {
            x: y / 2 + s / (o * d.tanV * d.aspect) * y / 2,
            y: v / 2 - r / (o * d.tanV) * v / 2,
            z: o
        }
    }, n.ray = (t, n) => {
        const e = t / y * 2 - 1,
            a = 1 - n / v * 2,
            r = o(d.F, o(s(d.R, e * d.tanV * d.aspect), s(d.U, a * d.tanV)));
        return {
            o: d.pos,
            d: i(r)
        }
    };
    const g = t => 2 * Math.max(.05, a(e(t, d.pos), d.F)) * d.tanV / v;

    function b() {
        return "local" === m.orient && x ? x.local : [
            [1, 0, 0],
            [0, 1, 0],
            [0, 0, 1]
        ]
    }

    function M() {
        return 92 * m.size
    }

    function k() {
        if (!d || !x) return null;
        const t = n.project(x.pos);
        if (!t) return null;
        const r = g(x.pos),
            l = M() * r,
            c = b(),
            f = {
                c: t,
                px: r,
                Lw: l,
                arrows: [],
                planes: [],
                rings: [],
                view: null
            },
            u = "move" === m.type || "both" === m.type,
            p = "rotate" === m.type || "both" === m.type;
        if (u) {
            for (let t = 0; t < 3; t++) {
                const e = c[t],
                    a = n.project(o(x.pos, s(e, .18 * l))),
                    r = n.project(o(x.pos, s(e, l)));
                a && r && (Math.hypot(r.x - a.x, r.y - a.y) < .18 * M() || f.arrows.push({
                    i: t,
                    s: a,
                    e: r
                }))
            }
            const t = [
                [0, 1, 2],
                [0, 2, 1],
                [1, 2, 0]
            ];
            for (const [r, u, p] of t) {
                const t = c[r],
                    h = c[u],
                    m = [o(x.pos, o(s(t, .28 * l), s(h, .28 * l))), o(x.pos, o(s(t, .46 * l), s(h, .28 * l))), o(x.pos, o(s(t, .46 * l), s(h, .46 * l))), o(x.pos, o(s(t, .28 * l), s(h, .46 * l)))].map(n.project);
                if (m.some(t => !t)) continue;
                const y = c[p];
                Math.abs(a(i(e(d.pos, x.pos)), y)) < .12 || f.planes.push({
                    k: p,
                    pts: m
                })
            }
        }
        if (p) {
            const t = l * ("both" === m.type ? 1.22 : .95),
                u = i(e(d.pos, x.pos));
            for (let e = 0; e < 3; e++) {
                const r = c[(e + 1) % 3],
                    l = c[(e + 2) % 3],
                    i = [];
                for (let e = 0; e <= 64; e++) {
                    const c = e / 64 * Math.PI * 2,
                        f = o(s(r, Math.cos(c) * t), s(l, Math.sin(c) * t)),
                        p = n.project(o(x.pos, f));
                    i.push(p ? {
                        x: p.x,
                        y: p.y,
                        front: a(f, u) >= .02 * -t
                    } : null)
                }
                f.rings.push({
                    i: e,
                    pts: i
                })
            }
            f.view = {
                r: t / r * 1.13
            }
        }
        return f
    }

    function w(t, n, o, e) {
        const s = e.x - o.x,
            a = e.y - o.y,
            r = s * s + a * a || 1;
        let l = ((t - o.x) * s + (n - o.y) * a) / r;
        return l = Math.max(0, Math.min(1, l)), Math.hypot(t - (o.x + s * l), n - (o.y + a * l))
    }

    function P(t, n, o) {
        let e = !1;
        for (let s = 0, a = o.length - 1; s < o.length; a = s++) {
            const r = o[s].x,
                l = o[s].y,
                i = o[a].x,
                c = o[a].y;
            l > n != c > n && t < (i - r) * (n - l) / (c - l || 1e-9) + r && (e = !e)
        }
        return e
    }

    function T(t, n, r) {
        const l = a(t.d, r);
        if (Math.abs(l) < 1e-6) return null;
        const i = a(e(n, t.o), r) / l;
        return i < 0 ? null : o(t.o, s(t.d, i))
    }

    function A(t, n, o) {
        const s = i(r(o, r(d.F, o)));
        if (l(s) < 1e-6) return null;
        const c = T(t, n, s);
        return c ? a(e(c, n), o) : null
    }
    n.pxSize = g, n.calibrate = (t, n, o) => {
        if (!d || m.votes > 40) return null;
        const s = Math.abs(n - .5),
            r = Math.abs(o - .5);
        if (s < .12 && r < .12) return null;
        const l = s => {
                const r = y / v;
                let l = Math.tan(d.fov * c / 2);
                s && (l /= r);
                const i = e(t, d.pos),
                    f = a(i, d.F);
                if (f < .05) return 9;
                const u = .5 + a(i, d.R) / (f * l * r) * .5,
                    p = .5 - a(i, d.U) / (f * l) * .5;
                return Math.abs(u - n) + Math.abs(p - o)
            },
            i = l(!1),
            f = l(!0);
        if (Math.abs(i - f) < .01) return null;
        m.votes++;
        const u = f < i;
        return u !== m.fovH ? (m.fovH = u, u) : null
    }, n.axes = b, n.hit = (t, n) => {
        if (!m.visible || "none" === m.type) return null;
        const o = k();
        if (!o) return null;
        if (("move" === m.type || "both" === m.type) && Math.hypot(t - o.c.x, n - o.c.y) < 9) return "mv";
        for (const e of o.planes)
            if (P(t, n, e.pts)) return "p" + e.k;
        let e = null,
            s = 9;
        for (const a of o.arrows) {
            const o = w(t, n, a.s, a.e);
            o < s && (s = o, e = "m" + a.i)
        }
        if (e) return e;
        s = 7;
        for (const a of o.rings)
            for (let o = 0; o < a.pts.length - 1; o++) {
                const r = a.pts[o],
                    l = a.pts[o + 1];
                if (!(r && l && r.front && l.front)) continue;
                const i = w(t, n, r, l);
                i < s && (s = i, e = "r" + a.i)
            }
        return e || (o.view && Math.abs(Math.hypot(t - o.c.x, n - o.c.y) - o.view.r) < 7 ? "rv" : null)
    };
    const S = (t, n) => n > 0 ? Math.round(t / n) * n : t;

    function F(t, o, r, l, i) {
        if (!d || !x) return null;
        const c = i || b(),
            f = {
                handle: t,
                p0: x.pos.slice(),
                mx0: o,
                my0: r,
                base: null,
                ref: null,
                shift: !!l.shift,
                value: null
            },
            u = n.ray(o, r),
            p = t[0];
        if ("m" === p && "mv" !== t) {
            if (f.mode = "move", f.ai = +t[1], f.axis = c[f.ai], f.kindDrag = "axis", f.t0 = A(u, f.p0, f.axis), null == f.t0) return null
        } else if ("p" === p || "mv" === t) {
            if (f.mode = "move", f.kindDrag = "plane", "mv" === t) f.n = d.F.slice(), f.planeAxes = null;
            else {
                const n = +t[1];
                f.n = c[n], f.planeAxes = [c[(n + 1) % 3], c[(n + 2) % 3]], f.planeIdx = [(n + 1) % 3, (n + 2) % 3]
            }
            if (f.h0 = T(u, f.p0, f.n), !f.h0) return null
        } else {
            f.mode = "rotate", f.kindDrag = "ring", f.axis = "rv" === t ? s(d.F, -1) : c[+t[1]];
            const l = n.project(f.p0);
            if (!l) return null;
            f.c = {
                x: l.x,
                y: l.y
            }, f.ang0 = Math.atan2(-(r - l.y), o - l.x), f.last = f.ang0, f.acc = 0, f.sign = a(f.axis, e(d.pos, f.p0)) >= 0 ? 1 : -1
        }
        return f
    }

    function I(t, r, i, f) {
        const u = function(t, o, a) {
                const r = n.ray(o, a);
                if ("axis" === t.kindDrag) {
                    const n = A(r, t.p0, t.axis);
                    return null == n ? t.lastRaw ?? 0 : t.lastRaw = n - t.t0
                }
                if ("plane" === t.kindDrag) {
                    const n = T(r, t.p0, t.n);
                    if (!n) return t.lastRaw || [0, 0, 0];
                    let o = e(n, t.h0);
                    const a = l(o),
                        i = 500;
                    return a > i && (o = s(o, i / a)), t.lastRaw = o
                }
                const i = Math.atan2(-(a - t.c.y), o - t.c.x);
                return t.acc += (t => {
                    for (; t > Math.PI;) t -= 2 * Math.PI;
                    for (; t < -Math.PI;) t += 2 * Math.PI;
                    return t
                })(i - t.last), t.last = i, t.acc / c * t.sign
            }(t, r, i),
            p = Array.isArray(u);
        null == t.base && (t.base = p ? [0, 0, 0] : 0, t.ref = p ? [0, 0, 0] : 0), !!f.shift !== t.shift && (t.base = t.value ?? t.base, t.ref = u, t.shift = !!f.shift);
        const h = t.shift ? .1 : 1;
        let d = p ? o(t.base, s(e(u, t.ref), h)) : t.base + (u - t.ref) * h;
        if (t.value = d, m.snap.on !== !!f.ctrl)
            if ("rotate" === t.mode) d = S(d, m.snap.rot);
            else if (p)
            if (t.planeAxes) {
                const n = t.planeAxes[0],
                    e = t.planeAxes[1];
                d = o(s(n, S(a(d, n), m.snap.move)), s(e, S(a(d, e), m.snap.move)))
            } else d = [S(d[0], m.snap.move), S(d[1], m.snap.move), S(d[2], m.snap.move)];
        else d = S(d, m.snap.move);
        return t.shown = d, d
    }

    function z(t, n) {
        if ("rotate" === t.mode) return {
            mode: "rotate",
            axis: {
                x: t.axis[0],
                y: t.axis[1],
                z: t.axis[2]
            },
            angle: n
        };
        const o = Array.isArray(n) ? n : s(t.axis, n);
        return {
            mode: "move",
            delta: {
                x: o[0],
                y: o[1],
                z: o[2]
            }
        }
    }

    function j() {
        const t = m.modal;
        let n, o = null;
        t.con ? (o = t.con.local && x ? x.local : [
            [1, 0, 0],
            [0, 1, 0],
            [0, 0, 1]
        ], n = "move" === t.mode ? (t.con.plane ? "p" : "m") + t.con.i : "r" + t.con.i) : n = "move" === t.mode ? "mv" : "rv", m.drag = F(n, t.mx0, t.my0, {}, o)
    }

    function R(t, n, o, e, s) {
        const a = o.x - n.x,
            r = o.y - n.y,
            l = Math.hypot(a, r) || 1,
            i = a / l,
            c = r / l,
            f = 14 * m.size,
            u = 6.5 * m.size;
        t.beginPath(), t.moveTo(o.x + i * f * .35, o.y + c * f * .35), t.lineTo(o.x - i * f * .65 - c * u, o.y - c * f * .65 + i * u), t.lineTo(o.x - i * f * .65 + c * u, o.y - c * f * .65 - i * u), t.closePath(), t.fillStyle = e, t.fill()
    }

    function D(t, r, l, i) {
        const c = a(e(r, d.pos), d.F),
            f = a(l, d.F);
        let u = -600,
            p = 600;
        if (Math.abs(f) < 1e-6) {
            if (c < .25) return
        } else {
            const t = (.25 - c) / f;
            f > 0 ? u = Math.max(u, t) : p = Math.min(p, t)
        }
        if (p <= u) return;
        const h = n.project(o(r, s(l, u))),
            m = n.project(o(r, s(l, p)));
        h && m && (t.save(), t.strokeStyle = i, t.globalAlpha = .75, t.lineWidth = 1.5, t.beginPath(), t.moveTo(h.x, h.y), t.lineTo(m.x, m.y), t.stroke(), t.restore())
    }

    function W(t, n, o, e) {
        t.lineCap = "round", t.lineJoin = "round", t.strokeStyle = "rgba(0,0,0,.45)", t.lineWidth = e + 2.5, t.beginPath(), n(), t.stroke(), t.strokeStyle = o, t.lineWidth = e, t.beginPath(), n(), t.stroke()
    }
    n.begin = (t, n, o, e) => {
        const s = F(t, n, o, e || {});
        return s ? (m.drag = s, s.mode) : null
    }, n.update = (t, n, o) => {
        const e = m.drag;
        return e ? z(e, I(e, t, n, o || {})) : null
    }, n.end = () => {
        m.drag = null
    }, n.dragging = () => !!m.drag, n.modalBegin = (t, n, o) => !!x && (m.modal = {
        mode: t,
        mx0: n,
        my0: o,
        con: null,
        num: "",
        mx: n,
        my: o
    }, j(), !0), n.modalAxis = (t, n) => {
        const o = m.modal;
        o && (o.con && o.con.i === t && !!o.con.plane == !!n ? o.con.local ? o.con = null : o.con.local = !0 : o.con = {
            i: t,
            plane: !!n,
            local: !1
        }, j())
    }, n.modalType = t => {
        const n = m.modal;
        n && ("Backspace" === t ? n.num = n.num.slice(0, -1) : "-" === t ? n.num = n.num.startsWith("-") ? n.num.slice(1) : "-" + n.num : /^[0-9.,]$/.test(t) && (n.num += "," === t ? "." : t))
    }, n.modalUpdate = (t, n, o) => {
        const e = m.modal;
        if (!e || !m.drag) return null;
        e.mx = t, e.my = n;
        const a = m.drag,
            r = parseFloat(e.num);
        if ("" !== e.num && !isNaN(r)) {
            if (a.shown = r, "rotate" === a.mode) return z(a, r);
            if ("axis" === a.kindDrag) return z(a, r);
            const t = e.con && e.con.local && x ? x.local : [
                [1, 0, 0],
                [0, 1, 0],
                [0, 0, 1]
            ];
            return z(a, s(t[e.con ? e.con.i : 0], r))
        }
        return z(a, I(a, t, n, o || {}))
    }, n.modalEnd = () => {
        m.modal = null, m.drag = null
    }, n.modal = () => m.modal, n.modalText = () => {
        const n = m.modal;
        if (!n) return "";
        let o = t.t("move" === n.mode ? "m_grab" : "m_rot");
        n.con && (o += " · " + t.t(n.con.plane ? "m_plane" : "m_axis", {
            a: h[n.con.i]
        }) + (n.con.local ? " " + t.t("m_local") : ""));
        const e = m.drag;
        return "" !== n.num ? o += " · " + t.t("m_typing", {
            v: n.num
        }) : e && null != e.shown && ("rotate" === e.mode ? o += " · " + e.shown.toFixed(1) + "°" : Array.isArray(e.shown) ? o += " · " + e.shown.map(t => t.toFixed(2)).join(" ") : o += " · " + e.shown.toFixed(3) + " m"), o
    }, n.dragText = () => {
        const t = m.drag;
        return t && null != t.shown ? "rotate" === t.mode ? t.shown.toFixed(1) + "°" : Array.isArray(t.shown) ? "Δ " + t.shown.map(t => t.toFixed(2)).join("  ") : (t.shown >= 0 ? "+" : "") + t.shown.toFixed(3) + " m" : ""
    }, n.draw = t => {
        if (t.clearRect(0, 0, y, v), !d || !x || !m.visible) return;
        const o = m.drag,
            e = o ? o.handle : null;
        if (o) {
            if ("axis" === o.kindDrag && D(t, o.p0, o.axis, u[o.ai] || "#fff"), "plane" === o.kindDrag && o.planeAxes && o.planeAxes.forEach((n, e) => D(t, o.p0, n, u[o.planeIdx[e]] || "#fff")), "ring" === o.kindDrag) {
                const e = n.project(x.pos) || o.c,
                    s = 70 * m.size,
                    a = -o.ang0,
                    r = o.acc;
                t.save(), t.beginPath(), t.moveTo(e.x, e.y), t.arc(e.x, e.y, s, a, a - r, r > 0), t.closePath(), t.fillStyle = "rgba(255, 216, 77, .22)", t.fill(), t.strokeStyle = "rgba(255, 216, 77, .9)", t.lineWidth = 1.5, t.beginPath(), t.moveTo(e.x, e.y), t.lineTo(e.x + Math.cos(a) * s, e.y + Math.sin(a) * s), t.stroke(), t.restore();
                const l = "rv" === o.handle ? -1 : +o.handle[1];
                l >= 0 && D(t, o.p0, o.axis, u[l])
            }
            const e = n.dragText();
            if (e) {
                const n = m.modal || {},
                    o = (n.mx ?? (m.mouseX || y / 2)) + 18,
                    s = (n.my ?? (m.mouseY || v / 2)) + 26;
                t.font = "600 13px Inter, Segoe UI, sans-serif";
                const a = t.measureText(e).width;
                t.fillStyle = "rgba(27,28,31,.88)", t.beginPath(), t.roundRect ? t.roundRect(o - 8, s - 15, a + 16, 22, 6) : t.rect(o - 8, s - 15, a + 16, 22), t.fill(), t.fillStyle = "#fff", t.fillText(e, o, s)
            }
            if (m.modal) return
        }
        if ("none" === m.type) return;
        const s = k();
        if (!s) return;
        const a = m.hover;
        if (s.view) {
            const n = "rv" === a || "rv" === e;
            t.save(), t.strokeStyle = n ? "#ffe680" : "rgba(255,255,255,.75)", t.lineWidth = n ? 3 : 1.8, t.beginPath(), t.arc(s.c.x, s.c.y, s.view.r, 0, 2 * Math.PI), t.stroke(), t.restore()
        }
        for (const n of s.rings) {
            const o = "r" + n.i;
            if (e && e !== o) continue;
            const s = a === o || e === o;
            t.save(), t.globalAlpha = .18, t.strokeStyle = u[n.i], t.lineWidth = 2, t.beginPath();
            let r = !1;
            for (const o of n.pts) o && !o.front ? r ? t.lineTo(o.x, o.y) : (t.moveTo(o.x, o.y), r = !0) : r = !1;
            t.stroke(), t.restore(), W(t, () => {
                let o = !1;
                for (const e of n.pts) e && e.front ? o ? t.lineTo(e.x, e.y) : (t.moveTo(e.x, e.y), o = !0) : o = !1
            }, s ? p[n.i] : u[n.i], s ? 4.2 : 2.8)
        }
        for (const n of s.planes) {
            const o = "p" + n.k;
            if (e && e !== o) continue;
            const s = a === o || e === o;
            t.save(), t.beginPath(), n.pts.forEach((n, o) => o ? t.lineTo(n.x, n.y) : t.moveTo(n.x, n.y)), t.closePath(), t.globalAlpha = s ? .75 : .42, t.fillStyle = s ? p[n.k] : u[n.k], t.fill(), t.globalAlpha = 1, t.lineWidth = 1.2, t.strokeStyle = s ? "#fff" : u[n.k], t.stroke(), t.restore()
        }
        const r = s.arrows.slice().sort((t, n) => n.e.z - t.e.z);
        for (const n of r) {
            const o = "m" + n.i;
            if (e && e !== o) continue;
            const s = a === o || e === o,
                r = s ? p[n.i] : u[n.i];
            if (W(t, () => {
                    t.moveTo(n.s.x, n.s.y), t.lineTo(n.e.x, n.e.y)
                }, r, s ? 4.2 : 3), R(t, n.s, n.e, r), s || m.size >= 1) {
                t.font = "700 11px Inter, Segoe UI, sans-serif", t.fillStyle = r;
                const o = n.e.x - n.s.x,
                    e = n.e.y - n.s.y,
                    s = Math.hypot(o, e) || 1;
                t.fillText(h[n.i], n.e.x + o / s * 16 - 4, n.e.y + e / s * 16 + 4)
            }
        }
        if ("move" === m.type || "both" === m.type) {
            if (!e || "mv" === e) {
                const n = "mv" === a || "mv" === e;
                t.save(), t.beginPath(), t.arc(s.c.x, s.c.y, n ? 8 : 6.5, 0, 2 * Math.PI), t.fillStyle = n ? "#ffe680" : "rgba(255,255,255,.92)", t.strokeStyle = "rgba(0,0,0,.5)", t.lineWidth = 1.5, t.fill(), t.stroke(), t.restore()
            }
        } else t.save(), t.beginPath(), t.arc(s.c.x, s.c.y, 3.5, 0, 2 * Math.PI), t.fillStyle = "#fff", t.fill(), t.restore()
    }
}();