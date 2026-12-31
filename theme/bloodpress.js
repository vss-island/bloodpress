/*! Bloodpress, MIT License: see license.txt in this folder. */
(() => {
    const html = document.documentElement;
    const toggle = document.getElementById("theme-toggle");
    if (toggle) {
        toggle.addEventListener("click", () => {
            const next = html.dataset.theme === "dark" ? "light" : "dark";
            html.dataset.theme = next;
            try { localStorage.setItem("pref-theme", next); } catch {}
        });
    }

    const topLink = document.getElementById("top-link");
    if (topLink) {
        const update = () => {
            const show = (document.body.scrollTop || document.documentElement.scrollTop) > window.innerHeight * 0.6;
            topLink.classList.toggle("hidden", !show);
        };
        addEventListener("scroll", update, { passive: true });
        update();
    }

    const reduced = matchMedia("(prefers-reduced-motion: reduce)");
    document.querySelectorAll('a[href^="#"]').forEach((anchor) => {
        anchor.addEventListener("click", (e) => {
            const id = anchor.getAttribute("href").slice(1);
            if (!id) return;
            const target = document.getElementById(decodeURIComponent(id));
            if (!target) return;
            e.preventDefault();
            target.scrollIntoView({ behavior: reduced.matches ? "auto" : "smooth" });
            if (id === "top") {
                history.replaceState(null, "", " ");
            } else {
                history.pushState(null, "", `#${id}`);
            }
        });
    });

    document.querySelectorAll(".bp-content pre").forEach((pre) => {
        const code = pre.querySelector("code");
        if (!code || !navigator.clipboard) return;
        const wrap = document.createElement("div");
        wrap.className = "bp-code-wrap";
        pre.parentNode.insertBefore(wrap, pre);
        wrap.appendChild(pre);
        const btn = document.createElement("button");
        btn.type = "button";
        btn.className = "bp-copy-btn";
        btn.textContent = "Copy";
        btn.addEventListener("click", () => {
            const say = (text) => {
                btn.textContent = text;
                setTimeout(() => { btn.textContent = "Copy"; }, 1600);
            };
            navigator.clipboard.writeText(code.textContent).then(() => say("Copied"), () => say("Failed"));
        });
        wrap.appendChild(btn);
    });
})();
