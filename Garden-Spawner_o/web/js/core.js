! function() {
    "use strict";
    const t = window.GS = window.GS || {},
        e = window.GS_I18N;
    t.IN_GAME = "function" == typeof window.GetParentResourceName, t.RES = t.IN_GAME ? window.GetParentResourceName() : "Garden-Spawner", t.$ = t => document.getElementById(t), t.$$ = (t, e) => Array.from((e || document).querySelectorAll(t));
    const a = {
        eye: '<path d="M2.5 12c1-2.6 4.5-7 9.5-7s8.5 4.4 9.5 7c-1 2.6-4.5 7-9.5 7s-8.5-4.4-9.5-7z"/><circle cx="12" cy="12" r="3"/>',
        eyeoff: '<path d="M3 3l18 18"/><path d="M10.6 10.6a2 2 0 0 0 2.8 2.8"/><path d="M9.4 5.2A9.9 9.9 0 0 1 12 5c5 0 8.5 4.4 9.5 7-.4 1-1.2 2.3-2.3 3.5M6.6 6.6C4.5 8 3.1 10 2.5 12c1 2.6 4.5 7 9.5 7 1.7 0 3.2-.5 4.5-1.2"/>',
        minus: '<path d="M5 12h14"/>',
        x: '<path d="M6 6l12 12M18 6L6 18"/>',
        plus: '<path d="M12 5v14M5 12h14"/>',
        cube: '<path d="M12 2.5l8.5 4.8v9.4L12 21.5l-8.5-4.8V7.3z"/><path d="M3.5 7.3L12 12l8.5-4.7M12 12v9.5"/>',
        search: '<circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/>',
        copy: '<rect x="9" y="9" width="11" height="11" rx="2"/><path d="M5 15V5a2 2 0 0 1 2-2h8"/>',
        paste: '<path d="M9 4h6v3H9z"/><path d="M15 5h2a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2h2"/>',
        target: '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3"/>',
        ground: '<path d="M12 3v11m0 0l-4-4m4 4l4-4"/><path d="M3 19h18"/><path d="M7 22h10"/>',
        reset: '<path d="M4 12a8 8 0 1 0 2.4-5.7"/><path d="M4 4v4h4"/>',
        move: '<path d="M12 2v20M2 12h20M9 5l3-3 3 3M9 19l3 3 3-3M5 9l-3 3 3 3M19 9l3 3-3 3"/>',
        left: '<path d="M15 6l-6 6 6 6"/>',
        right: '<path d="M9 6l6 6-6 6"/>',
        grid: '<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/>',
        pen: '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>',
        swap: '<path d="M4 8h13l-3-3M20 16H7l3 3"/>',
        save: '<path d="M5 3h11l3 3v13a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2z"/><path d="M7 3v5h8V3M7 21v-7h10v7"/>',
        file: '<path d="M14 3H6a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V9z"/><path d="M14 3v6h6"/>',
        refresh: '<path d="M20 11a8 8 0 0 0-14.3-4.9L4 8"/><path d="M4 3v5h5"/><path d="M4 13a8 8 0 0 0 14.3 4.9L20 16"/><path d="M20 21v-5h-5"/>',
        play: '<path d="M7 4l13 8-13 8z"/>',
        box: '<path d="M3 7l9-4 9 4-9 4z"/><path d="M3 7v10l9 4 9-4V7"/><path d="M12 11v10"/>',
        load: '<path d="M12 4v11m0 0l-4-4m4 4l4-4"/><path d="M4 17v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2"/>',
        magnet: '<path d="M5 4h4v7a3 3 0 0 0 6 0V4h4v7a7 7 0 0 1-14 0z"/><path d="M5 8h4M15 8h4"/>',
        wall: '<rect x="3" y="4" width="18" height="16" rx="1"/><path d="M3 9.3h18M3 14.7h18M9 4v5.3M15 9.3v5.4M9 14.7V20"/>',
        dice: '<rect x="3.5" y="3.5" width="17" height="17" rx="3"/><circle cx="8.5" cy="8.5" r="1.2"/><circle cx="15.5" cy="15.5" r="1.2"/><circle cx="12" cy="12" r="1.2"/>',
        cursor: '<path d="M5 3l14 7-6 2-2 6z"/>',
        rotate: '<path d="M20 12a8 8 0 1 1-3-6.2"/><path d="M20 4v5h-5"/>',
        transform: '<path d="M10 3v7M10 3L7.5 5.5M10 3l2.5 2.5"/><path d="M3 10h7M3 10l2.5-2.5M3 10l2.5 2.5"/><circle cx="15.5" cy="15.5" r="5"/>',
        plusbox: '<rect x="3.5" y="3.5" width="17" height="17" rx="3"/><path d="M12 8v8M8 12h8"/>',
        drop: '<path d="M12 3s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11z"/>',
        ruler: '<path d="M3 17L17 3l4 4L7 21z"/><path d="M7 13l2 2M10 10l2 2M13 7l2 2"/>',
        undo: '<path d="M9 14L4 9l5-5"/><path d="M4 9h10.5a5.5 5.5 0 0 1 0 11H11"/>',
        redo: '<path d="M15 14l5-5-5-5"/><path d="M20 9H9.5a5.5 5.5 0 0 0 0 11H13"/>',
        dup: '<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2"/><path d="M14 11v6M11 14h6"/>',
        trash: '<path d="M4 7h16M10 11v6M14 11v6M5 7l1 12a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2l1-12M9 7V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v3"/>',
        focus: '<path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2"/><circle cx="12" cy="12" r="3"/>',
        tag: '<path d="M3 12V4a1 1 0 0 1 1-1h8l9 9-9 9z"/><circle cx="7.5" cy="7.5" r="1.5"/>',
        mouse: '<rect x="6" y="3" width="12" height="18" rx="6"/><path d="M12 7v4"/>',
        orbit: '<ellipse cx="12" cy="12" rx="9.5" ry="4"/><circle cx="12" cy="12" r="2.5"/>',
        wheel: '<path d="M12 3v18M8 7l4-4 4 4M8 17l4 4 4-4"/>',
        lock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
        unlock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 7.5-2"/>',
        star: '<path d="M12 3.5l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.9l-5.2 2.7 1-5.8L3.5 9.7l5.9-.9z"/>',
        check: '<path d="M5 12l5 5 9-10"/>',
        edit: '<path d="M4 7V5h12v2"/><path d="M10 5v14"/><path d="M7.5 19h5"/><path d="M15 15l4-4 2 2-4 4h-2z"/>',
        layers: '<path d="M12 3l9 5-9 5-9-5z"/><path d="M3 13l9 5 9-5"/>',
        into: '<path d="M4 12h11m0 0l-4-4m4 4l-4 4"/><path d="M20 4v16"/>',
        hand: '<path d="M7 11V6.5a1.5 1.5 0 0 1 3 0V11M10 10V4.5a1.5 1.5 0 0 1 3 0V10M13 10V5.5a1.5 1.5 0 0 1 3 0V11M16 11V8.5a1.5 1.5 0 0 1 3 0V14a7 7 0 0 1-7 7h-1a6 6 0 0 1-4.6-2.2L4 16.5a1.6 1.6 0 0 1 2.3-2.2L7 15v-4"/>',
        globe: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18"/>',
        users: '<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20a6.5 6.5 0 0 1 13 0"/><path d="M16 4.5a3.5 3.5 0 0 1 0 7M18 14.5a6.5 6.5 0 0 1 3.5 5.5"/>',
        map: '<path d="M3 6l6-2 6 2 6-2v14l-6 2-6-2-6 2z"/><path d="M9 4v14M15 6v14"/>',
        compass: '<circle cx="12" cy="12" r="9"/><path d="M15.5 8.5l-2 5-5 2 2-5z"/>',
        selall: '<rect x="4" y="4" width="16" height="16" rx="2" stroke-dasharray="3 2.4"/><path d="M8 12l3 3 5-6"/>'
    };
    t.icon = t => '<svg viewBox="0 0 24 24">' + (a[t] || "") + "</svg>", t.paintIcons = e => t.$$("i[data-ic]", e).forEach(e => {
        e.outerHTML = t.icon(e.dataset.ic)
    }), t.lang = "pt", t.t = (a, h) => {
        let l = (e[t.lang] || e.pt)[a] ?? e.pt[a] ?? a;
        return h && Object.keys(h).forEach(t => {
            l = l.split("{" + t + "}").join(h[t])
        }), l
    }, t.applyLang = e => {
        t.$$("[data-t]", e).forEach(e => {
            e.textContent = t.t(e.dataset.t)
        }), t.$$("[data-ph]", e).forEach(e => {
            e.placeholder = t.t(e.dataset.ph)
        }), document.documentElement.lang = t.lang
    }, t.esc = t => String(null == t ? "" : t).replace(/[&<>"']/g, t => ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#39;"
    } [t])), t.joaat = t => {
        t = String(t).toLowerCase();
        let e = 0;
        for (let a = 0; a < t.length; a++) e = e + t.charCodeAt(a) >>> 0, e = e + (e << 10) >>> 0, e = (e ^ e >>> 6) >>> 0;
        return e = e + (e << 3) >>> 0, e = (e ^ e >>> 11) >>> 0, e = e + (e << 15) >>> 0, e >>> 0
    }, t.u32 = t => Number(t) >>> 0, t.s32 = t => 0 | Number(t), t.hex8 = e => ("00000000" + t.u32(e).toString(16).toUpperCase()).slice(-8);
    let h = null;

    function l() {
        h = new Map;
        const e = window.GS_DATA || {};
        ["garden", "objects", "peds", "vehicles", "propsets", "pickups"].forEach(a => {
            (e[a] || []).forEach(e => {
                const a = t.joaat(e);
                h.has(a) || h.set(a, e)
            })
        })
    }
    t.addNames = e => {
        h || l(), e.forEach(e => h.set(t.joaat(e), e))
    }, t.nameOf = e => null == e ? null : "string" != typeof e || /^-?\d+$/.test(e) ? (h || l(), h.get(t.u32(e)) || null) : e, t.recName = e => e.name || t.nameOf(e.model) || "hash_" + t.hex8(e.model), t.store = {
        get(t, e) {
            try {
                const a = localStorage.getItem("gsp_" + t);
                return null == a ? e : JSON.parse(a)
            } catch (t) {
                return e
            }
        },
        set(t, e) {
            try {
                localStorage.setItem("gsp_" + t, JSON.stringify(e))
            } catch (t) {}
        }
    }, t.throttle = (t, e) => {
        let a = 0,
            h = null,
            l = null;
        return function() {
            l = arguments;
            const o = Date.now(),
                r = () => {
                    a = Date.now(), h = null, t.apply(null, l)
                };
            o - a >= e ? r() : h || (h = setTimeout(r, e - (o - a)))
        }
    }, t.fmt = (t, e) => (Number(t) || 0).toFixed(null == e ? 2 : e), t.paintRange = t => {
        const e = +t.min || 0,
            a = +t.max || 100,
            h = +t.value;
        t.style.setProperty("--fill", (h - e) / (a - e || 1) * 100 + "%")
    }, document.addEventListener("input", e => {
        "range" === e.target.type && t.paintRange(e.target)
    }, !0), t.copyText = e => {
        const a = document.createElement("textarea");
        a.value = e, a.style.position = "fixed", a.style.opacity = "0", document.body.appendChild(a), a.select();
        try {
            document.execCommand("copy")
        } catch (t) {}
        a.remove(), t.toast(t.t("t_copied"), "ok")
    }, t.toast = (e, a) => {
        const h = t.$("toasts");
        if (!h) return;
        const l = document.createElement("div");
        for (l.className = "toast" + ("ok" === a ? " ok" : "err" === a ? " err" : ""), l.innerHTML = "<span>" + t.esc(e) + "</span>", h.appendChild(l); h.children.length > 4;) h.firstChild.remove();
        setTimeout(() => {
            l.classList.add("out"), setTimeout(() => l.remove(), 320)
        }, "err" === a ? 4200 : 2600)
    }, t.mock = null, t.post = (e, a) => t.IN_GAME ? fetch("https://" + t.RES + "/" + e, {
        method: "POST",
        headers: {
            "Content-Type": "application/json; charset=UTF-8"
        },
        body: JSON.stringify(a || {})
    }).then(t => t.json()).catch(t => ({
        ok: !1,
        err: String(t)
    })) : Promise.resolve(t.mock ? t.mock(e, a || {}) : {
        ok: !0
    }), t.server = (e, a) => t.post("server", {
        action: e,
        payload: a || {}
    }).then(e => (e && "guest" === e.err && t.toast("en" === document.documentElement.lang ? "Guests can use the editor, but cannot save, delete or export." : "Convidado pode usar o editor, mas não pode salvar, apagar nem exportar.", !0), e || {
        ok: !1
    })), t.VList = function(t, e) {
        this.el = t, this.items = [], this.opts = e, this.spacer = document.createElement("div"), this.spacer.className = "spacer", this.pool = document.createElement("div"), t.appendChild(this.spacer), t.appendChild(this.pool), t.addEventListener("scroll", () => this.paint()), t.addEventListener("click", t => {
            const a = t.target.closest(".vrow");
            if (!a) return;
            const h = +a.dataset.i,
                l = this.items[h];
            null != l && e.click && e.click(l, t, a)
        }), t.addEventListener("dblclick", t => {
            const a = t.target.closest(".vrow");
            if (!a) return;
            const h = this.items[+a.dataset.i];
            null != h && e.dbl && e.dbl(h, t)
        }), t.addEventListener("contextmenu", t => {
            const a = t.target.closest(".vrow");
            if (!a) return;
            t.preventDefault();
            const h = this.items[+a.dataset.i];
            null != h && e.ctx && e.ctx(h, t)
        }), t.addEventListener("mouseover", t => {
            const a = t.target.closest(".vrow");
            if (!a || !e.hover) return;
            const h = this.items[+a.dataset.i];
            null != h && e.hover(h, t)
        }), t.addEventListener("mouseleave", () => {
            e.leave && e.leave()
        })
    }, t.VList.prototype.rowH = function() {
        return parseFloat(getComputedStyle(document.documentElement).fontSize) * (this.opts.rowRem || 2.5)
    }, t.VList.prototype.set = function(t) {
        this.items = t, this.el.scrollTop = Math.min(this.el.scrollTop, t.length * this.rowH()), this.paint()
    }, t.VList.prototype.paint = function() {
        const t = this.rowH();
        this.spacer.style.height = this.items.length * t + "px";
        const e = this.el.scrollTop,
            a = this.el.clientHeight || 400,
            h = Math.max(0, Math.floor(e / t) - 4),
            l = Math.min(this.items.length, Math.ceil((e + a) / t) + 4);
        let o = "";
        for (let e = h; e < l; e++) o += '<div class="vrow ' + (this.opts.cls ? this.opts.cls(this.items[e], e) : "") + '" data-i="' + e + '" style="top:' + e * t + 'px">' + this.opts.render(this.items[e], e) + "</div>";
        this.pool.innerHTML = o
    }, t.VList.prototype.scrollTo = function(t) {
        const e = this.rowH(),
            a = t * e,
            h = this.el;
        (a < h.scrollTop || a > h.scrollTop + h.clientHeight - e) && (h.scrollTop = Math.max(0, a - h.clientHeight / 2)), this.paint()
    }, t.prompt = (e, a, h, l) => new Promise(o => {
        const r = t.$("modalBg");
        t.$("mdTitle").textContent = e, t.$("mdText").textContent = a || "", t.$("mdText").hidden = !a, t.$("mdField").hidden = !1 === l;
        const c = t.$("mdInput");
        c.value = h || "", r.hidden = !1, !1 !== l && setTimeout(() => {
            c.focus(), c.select()
        }, 30);
        const s = e => {
            r.hidden = !0, t.$("mdOk").onclick = null, t.$("mdCancel").onclick = null, c.onkeydown = null, o(e)
        };
        t.$("mdOk").onclick = () => s(!1 === l || c.value.trim()), t.$("mdCancel").onclick = () => s(null), c.onkeydown = t => {
            t.stopPropagation(), "Enter" === t.key && s(c.value.trim()), "Escape" === t.key && s(null)
        }
    }), t.confirm = (e, a) => t.prompt(e, a, "", !1)
}();