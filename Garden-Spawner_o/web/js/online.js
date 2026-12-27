! function() {
    "use strict";
    const t = window.GS,
        e = window.ONLINE_CATALOG;
    if (!t || !e) return;
    const o = t.$,
        a = () => "en" === document.documentElement.lang,
        n = {
            pt: {
                title: "Catálogo online",
                ph: "Buscar prop...",
                all: "Todos",
                fav: "Favoritos",
                recent: "Recentes",
                allsub: "Tudo",
                empty: "Nada encontrado",
                favEmpty: "Clique na estrela de um prop para favoritar",
                more: "Role para ver mais",
                star: "Favoritar",
                fail: "Não foi possível colocar"
            },
            en: {
                title: "Online catalog",
                ph: "Search prop...",
                all: "All",
                fav: "Favorites",
                recent: "Recent",
                allsub: "All",
                empty: "Nothing found",
                favEmpty: "Click a prop's star to add it to favorites",
                more: "Scroll to see more",
                star: "Favorite",
                fail: "Could not place"
            }
        },
        s = t => (a() ? n.en : n.pt)[t],
        r = {
            bank: "Banco",
            "barrel-sets-boxes": "Barris e caixas",
            "body-parts": "Partes do corpo",
            bottles: "Garrafas",
            campfire: "Fogueira",
            deco: "Decoração",
            "drawer-decoration": "Gavetas e enfeites",
            factory: "Fábrica",
            fishing: "Pesca",
            fort: "Forte",
            furniture: "Móveis",
            games: "Jogos",
            ingredients: "Ingredientes",
            "item-store": "Itens de loja",
            kitchen: "Cozinha",
            light: "Iluminação",
            moonshine: "Destilaria",
            native: "Indígena",
            nature: "Natureza",
            parts: "Peças",
            port: "Porto",
            religion: "Religião",
            "signs-flags": "Placas e bandeiras",
            tableware: "Mesa e louça",
            tent: "Barracas",
            "textiles-curtains": "Tecidos e cortinas",
            tnt: "Explosivos",
            tools: "Ferramentas",
            trash: "Lixo",
            wagon: "Carroças",
            washroom: "Banheiro",
            work: "Trabalho"
        },
        i = {
            "spooni-props": !0
        },
        c = t => String(t || "").replace(/[_-]+/g, " ").replace(/\b\w/g, t => t.toUpperCase()),
        l = t => a() ? c(t) : r[t] || c(t),
        d = e.img,
        u = e.props.filter(t => !i[e.cats[t[1]]]),
        f = {
            cat: t.store.get("onl_cat", "all"),
            sub: -1,
            q: "",
            shown: 0,
            list: [],
            fav: new Set(t.store.get("onl_fav", [])),
            recent: t.store.get("onl_recent", [])
        },
        p = {};
    u.forEach(t => {
        p[t[1]] = (p[t[1]] || 0) + 1
    });
    const v = Object.keys(p).map(Number).sort((t, o) => l(e.cats[t]).localeCompare(l(e.cats[o])));

    function g() {
        const t = (t, e) => `<button data-c="${t}" class="${String(f.cat)===String(t)?"on":""}">${e}</button>`;
        let a = t("all", s("all")) + t("fav", "★ " + s("fav")) + t("recent", s("recent"));
        v.forEach(o => {
            a += t(o, l(e.cats[o]))
        }), o("ocCats").innerHTML = a, b()
    }

    function b() {
        const t = o("ocSubs"),
            a = Number(f.cat);
        if (isNaN(a)) return t.hidden = !0, void(f.sub = -1);
        const n = {};
        u.forEach(t => {
            t[1] === a && t[2] >= 0 && (n[t[2]] = (n[t[2]] || 0) + 1)
        });
        const r = Object.keys(n).map(Number).sort((t, o) => e.subs[t].localeCompare(e.subs[o]));
        if (r.length < 2) return t.hidden = !0, void(f.sub = -1);
        t.hidden = !1;
        let i = `<button data-s="-1" class="${-1===f.sub?"on":""}">${s("allsub")}</button>`;
        r.forEach(t => {
            i += `<button data-s="${t}" class="${f.sub===t?"on":""}">${c(e.subs[t])} <em>${n[t]}</em></button>`
        }), t.innerHTML = i
    }

    function m() {
        const t = f.q.trim().toLowerCase();
        let e;
        if ("fav" === f.cat) e = u.filter(t => f.fav.has(t[0]));
        else if ("recent" === f.cat) {
            const t = new Map(u.map(t => [t[0], t]));
            e = f.recent.map(e => t.get(e) || [e, -1, -1])
        } else if ("all" === f.cat) e = u;
        else {
            const t = Number(f.cat);
            e = u.filter(e => e[1] === t && (-1 === f.sub || e[2] === f.sub))
        }
        t && (e = e.filter(e => e[0].toLowerCase().includes(t))), f.list = e, f.shown = 0, o("ocGrid").innerHTML = "", o("ocGrid").scrollTop = 0, o("ocCount").textContent = e.length, L()
    }
    const h = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"><path d="M12 3.5l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.9l-5.2 2.7 1-5.8L3.5 9.7l5.9-.9z"/></svg>',
        w = t => String(t).replace(/[&<>"]/g, t => ({
            "&": "&amp;",
            "<": "&lt;",
            ">": "&gt;",
            '"': "&quot;"
        } [t]));

    function L() {
        const t = o("ocGrid"),
            e = t.querySelector(".oc-more, .oc-empty");
        if (e && e.remove(), !f.list.length) return void t.insertAdjacentHTML("beforeend", `<div class="oc-empty">${"fav"===f.cat?s("favEmpty"):s("empty")}</div>`);
        const a = Math.min(f.list.length, f.shown + 60);
        let n = "";
        for (let t = f.shown; t < a; t++) {
            const e = w(f.list[t][0]);
            n += `<div class="oc-it" data-n="${e}" title="${e}"><div class="ph"><img loading="lazy" src="${d}${e}.webp" alt=""></div><button class="st ${f.fav.has(f.list[t][0])?"on":""}" data-star="1" title="${s("star")}">${h}</button><span class="nm">${e}</span></div>`
        }
        t.insertAdjacentHTML("beforeend", n), f.shown = a, f.shown < f.list.length && t.insertAdjacentHTML("beforeend", `<div class="oc-more">${s("more")}</div>`)
    }

    function y(e) {
        o("online").hidden = !e, o("btnOnline").classList.toggle("on", e), t.store.set("onl_open", e), e && !f.ready && (f.ready = !0, g(), m())
    }

    function C() {
        if (!o("online") || !o("btnOnline")) return;
        o("ocTitle").textContent = s("title"), o("ocSearch").placeholder = s("ph"), t.paintIcons && t.paintIcons(o("online")), o("btnOnline").addEventListener("click", () => y(o("online").hidden)), o("ocClose").addEventListener("click", () => y(!1)), o("ocCats").addEventListener("click", e => {
            const o = e.target.closest("button[data-c]");
            o && (f.cat = isNaN(Number(o.dataset.c)) ? o.dataset.c : Number(o.dataset.c), f.sub = -1, t.store.set("onl_cat", f.cat), g(), m())
        }), o("ocSubs").addEventListener("click", t => {
            const e = t.target.closest("button[data-s]");
            e && (f.sub = Number(e.dataset.s), b(), m())
        });
        let e = null;
        o("ocSearch").addEventListener("input", () => {
            clearTimeout(e), e = setTimeout(() => {
                f.q = o("ocSearch").value, m()
            }, 200)
        }), o("ocGrid").addEventListener("scroll", () => {
            const t = o("ocGrid");
            t.scrollTop + t.clientHeight > t.scrollHeight - 200 && f.shown < f.list.length && L()
        }), o("ocGrid").addEventListener("click", e => {
            const o = e.target.closest(".oc-it");
            if (!o) return;
            const a = o.dataset.n;
            if (e.target.closest("[data-star]")) {
                const o = e.target.closest("[data-star]");
                return f.fav.has(a) ? f.fav.delete(a) : f.fav.add(a), o.classList.toggle("on", f.fav.has(a)), t.store.set("onl_fav", Array.from(f.fav)), void("fav" === f.cat && m())
            }
            f.recent = [a].concat(f.recent.filter(t => t !== a)).slice(0, 60), t.store.set("onl_recent", f.recent), t.spawnModel && t.spawnModel(a, "object")
        }), o("ocGrid").addEventListener("error", t => {
            "IMG" === t.target.tagName && (t.target.style.visibility = "hidden")
        }, !0), t.store.get("onl_open", !1) && y(!0)
    }
    "loading" === document.readyState ? document.addEventListener("DOMContentLoaded", C) : C()
}();