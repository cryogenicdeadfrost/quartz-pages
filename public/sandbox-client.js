/* public/sandbox-client.js — Quartz v4.4.4.4 Showcase Client Controller
   Powers:
   - Ambient cursor orb, subtle 3D card tilt, scroll-reveal observer, live accent themes
   - Portal-mounted Ctrl+K Command Palette with live filtering
   - View Transitions API tab switching + Playground api/catalog.json loader
   - Live WCAG 2.1 + APCA Lc Contrast Calculator
   - IndexedDB Service Worker / Live OCaml Api_router client (GET/POST/PUT/DELETE)
   - Persistent SQL workbench + live HTML->OCaml & .d.ts->OCaml translators */

(function () {
  "use strict";

  const root = document.querySelector("[data-qp-base]");
  const BASE_PATH = root ? (root.getAttribute("data-qp-base") || "") : "";
  const SW_URL = root ? (root.getAttribute("data-qp-sw") || "/sw.js") : "/sw.js";
  const reducedMotion = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  let lastEtag = "";
  let inMemoryTokens = 4;
  let lastTokenTick = Date.now();
  let isLiveServer = Boolean(window.__qLive);
  let catalogCache = null;
  let docsCache = null;

  const SEED_ROWS = [
    { id: 1, title: "Verify WCAG AA + APCA luminance matrix", subsystem: "Contrast", status: "done", priority: 1 },
    { id: 2, title: "Benchmark HTTP/1.1 keep-alive pool", subsystem: "Server", status: "done", priority: 2 },
    { id: 3, title: "Test Node 22 node:sqlite bridge", subsystem: "Db_driver", status: "active", priority: 1 },
    { id: 4, title: "Wire IndexedDB Service Worker API router", subsystem: "Api_router", status: "active", priority: 2 },
    { id: 5, title: "Compile WebGPU WGSL torus pipeline", subsystem: "Scene3d", status: "queued", priority: 3 }
  ];

  function showToast(msg) {
    const el = document.querySelector("[data-qp-toast]");
    if (!el) return;
    el.textContent = msg;
    el.style.display = "block";
    clearTimeout(el._t);
    el._t = setTimeout(() => { el.style.display = "none"; }, 2600);
  }

  function updateModePill(label) {
    const pill = document.querySelector("[data-qp-runtime-pill]");
    if (pill) pill.textContent = label;
  }

  function withTransition(fn) {
    if (!reducedMotion && typeof document.startViewTransition === "function") {
      document.startViewTransition(fn);
    } else {
      fn();
    }
  }

  // Restore saved accent theme immediately
  function applyTheme(name, announce) {
    const clean = ["cyan", "emerald", "violet", "coral"].includes(name) ? name : "cyan";
    if (clean === "cyan") document.documentElement.removeAttribute("data-qp-theme");
    else document.documentElement.setAttribute("data-qp-theme", clean);
    try { localStorage.setItem("qp_theme_v43", clean); } catch (_) {}
    if (announce) showToast("Switched accent theme: " + clean);
  }
  try {
    const savedTheme = localStorage.getItem("qp_theme_v43");
    if (savedTheme) applyTheme(savedTheme, false);
  } catch (_) {}

  // Detect live OCaml server vs static GitHub Pages Service Worker
  if (isLiveServer) {
    updateModePill("Mode: Live OCaml Server (v4.4.4.4)");
  } else if ("serviceWorker" in navigator) {
    navigator.serviceWorker.register(SW_URL).then(() => {
      updateModePill("Mode: Static Pages (SW + IndexedDB)");
    }).catch(() => {
      updateModePill("Mode: Static Browser Sandbox");
    });
  } else {
    updateModePill("Mode: Static Browser Sandbox");
  }

  // 1. Subtle 3D tilt cards (restrained, respects reduced-motion)
  if (!reducedMotion) {
    document.addEventListener("mousemove", (ev) => {
      const card = ev.target.closest('[data-qp-tilt="1"]');
      document.querySelectorAll('[data-qp-tilt="1"]').forEach((c) => {
        if (c !== card) c.style.transform = "";
      });
      if (card) {
        const r = card.getBoundingClientRect();
        const px = (ev.clientX - r.left) / r.width - 0.5;
        const py = (ev.clientY - r.top) / r.height - 0.5;
        card.style.transform = `perspective(960px) rotateX(${(-py * 3.5).toFixed(2)}deg) rotateY(${(px * 3.5).toFixed(2)}deg) translateY(-2px)`;
      }
    });
  }

  // 1b. Interactive 3-Column Documentation Reader (hydrates api/docs.json or /sandbox-api/docs)
  async function loadDocsCatalog() {
    if (docsCache) return docsCache;
    const url = isLiveServer ? (BASE_PATH || "") + "/sandbox-api/docs" : (BASE_PATH || "") + "/api/docs.json";
    try {
      const r = await fetch(url);
      if (r.ok) {
        docsCache = await r.json();
        return docsCache;
      }
    } catch (_) {}
    return null;
  }

  function renderRichProseHtml(str) {
    const parts = String(str || "").split("`");
    return parts.map((seg, i) =>
      (i % 2 === 1 && seg) ? `<code class="qp-inline-code">${escapeHtml(seg)}</code>` : escapeHtml(seg)
    ).join("");
  }

  function highlightClientCode(lang, src) {
    const s = String(src || "");
    if (!["ocaml", "bash", "sql", "css", "json", "dockerfile"].includes(lang)) return escapeHtml(s);
    const ocamlKw = new Set(["open","let","in","fun","function","match","with","if","then","else","type","module","struct","end","rec","and","true","false","try","ignore","val"]);
    const sqlKw = new Set(["SELECT","FROM","WHERE","ORDER","BY","INSERT","INTO","VALUES","CREATE","TABLE","IF","NOT","EXISTS","UPDATE","SET","DELETE","PRIMARY","KEY","INTEGER","TEXT","NULL","ASC","DESC"]);
    const bashKw = new Set(["opam","dune","exec","pin","add","create","check","export","serve","deploy","cd","docker","mirage"]);
    const dockerKw = new Set(["FROM","AS","WORKDIR","RUN","COPY","EXPOSE","ENV","ENTRYPOINT","CMD"]);
    let out = "", i = 0;
    while (i < s.length) {
      const c = s[i];
      if (lang === "ocaml" && c === "(" && s[i + 1] === "*") {
        const end = s.indexOf("*)", i + 2);
        const stop = end < 0 ? s.length : end + 2;
        out += `<span class="qp-tok-cmt">${escapeHtml(s.slice(i, stop))}</span>`;
        i = stop;
      } else if (((lang === "bash" || lang === "dockerfile") && c === "#") || (lang === "sql" && c === "-" && s[i + 1] === "-")) {
        const nl = s.indexOf("\n", i);
        const stop = nl < 0 ? s.length : nl;
        out += `<span class="qp-tok-cmt">${escapeHtml(s.slice(i, stop))}</span>`;
        i = stop;
      } else if (c === '"') {
        let j = i + 1;
        while (j < s.length && s[j] !== '"') { j += s[j] === "\\" ? 2 : 1; }
        const stop = Math.min(s.length, j + 1);
        out += `<span class="qp-tok-str">${escapeHtml(s.slice(i, stop))}</span>`;
        i = stop;
      } else if (/[A-Za-z_]/.test(c)) {
        let j = i;
        while (j < s.length && /[A-Za-z0-9_']/.test(s[j])) j++;
        const tok = s.slice(i, j);
        if (lang === "ocaml" && ocamlKw.has(tok)) out += `<span class="qp-tok-kw">${escapeHtml(tok)}</span>`;
        else if (lang === "ocaml" && /^[A-Z]/.test(tok)) out += `<span class="qp-tok-mod">${escapeHtml(tok)}</span>`;
        else if (lang === "sql" && sqlKw.has(tok.toUpperCase())) out += `<span class="qp-tok-kw">${escapeHtml(tok)}</span>`;
        else if (lang === "bash" && bashKw.has(tok)) out += `<span class="qp-tok-mod">${escapeHtml(tok)}</span>`;
        else if (lang === "dockerfile" && dockerKw.has(tok)) out += `<span class="qp-tok-kw">${escapeHtml(tok)}</span>`;
        else out += escapeHtml(tok);
        i = j;
      } else if (/[0-9]/.test(c)) {
        let j = i;
        while (j < s.length && /[0-9._]/.test(s[j])) j++;
        out += `<span class="qp-tok-num">${escapeHtml(s.slice(i, j))}</span>`;
        i = j;
      } else {
        out += escapeHtml(c);
        i++;
      }
    }
    return out;
  }

  function renderDocChapter(chapters, chId, pushHash) {
    const bodyEl = document.querySelector("[data-qp-doc-body]");
    const tocEl = document.querySelector("[data-qp-doc-toc]");
    if (!bodyEl || !Array.isArray(chapters)) return;
    const idx = chapters.findIndex((c) => c.id === chId);
    if (idx < 0) return;
    const ch = chapters[idx];
    const prev = idx > 0 ? chapters[idx - 1] : null;
    const next = idx + 1 < chapters.length ? chapters[idx + 1] : null;

    document.querySelectorAll("[data-qp-doc-nav]").forEach((btn) => {
      if (btn.getAttribute("data-qp-doc-nav") === ch.id) btn.setAttribute("aria-current", "page");
      else btn.removeAttribute("aria-current");
    });

    const secHtml = ch.sections.map((s) => {
      const paras = (s.paragraphs || []).map((p) => `<p>${renderRichProseHtml(p)}</p>`).join("");
      const codeHtml = s.code
        ? `<div class="qp-code-frame" style="margin:14px 0"><div class="qp-code-header"><span style="font-size:12px;font-family:var(--qp-font-mono);color:#cbd5e1">${escapeHtml(s.codeTitle || (s.codeLang || "text").toUpperCase())}</span><div style="display:flex;align-items:center;gap:8px"><span style="font-size:12px;font-family:var(--qp-font-mono);color:#94a3b8">${escapeHtml(s.codeLang || "text")}</span><button type="button" data-qp-copy="${escapeHtml(s.code)}" style="padding:4px 10px;border-radius:6px;background:#101426;color:#2dd4bf;border:1px solid #242c4c;font-size:11px;font-weight:700;cursor:pointer">Copy</button></div></div><pre class="qp-code-pre"><code>${highlightClientCode(s.codeLang || "text", s.code)}</code></pre></div>`
        : "";
      const apiHtml = (s.apiRows && s.apiRows.length)
        ? `<table class="qp-api-table"><thead><tr><th>API / Module</th><th>Signature / Kind</th><th>Description</th></tr></thead><tbody>${s.apiRows.map((r) => `<tr><td class="qp-api-sym">${escapeHtml(r.symbol)}</td><td class="qp-api-sig">${escapeHtml(r.signature)}</td><td>${renderRichProseHtml(r.desc)}</td></tr>`).join("")}</tbody></table>`
        : "";
      const coColor = s.callout ? (s.callout.kind === "tip" ? "#2dd4bf" : s.callout.kind === "important" ? "#a78bfa" : "#60a5fa") : "#60a5fa";
      const coHtml = s.callout
        ? `<div class="qp-callout qp-callout-${escapeHtml(s.callout.kind)}"><div style="font-size:11px;font-weight:700;color:${coColor};margin-bottom:6px">${escapeHtml(s.callout.kind.toUpperCase() + " · " + s.callout.title)}</div><p style="margin:0;font-size:14px;color:#e2e8f0">${renderRichProseHtml(s.callout.body)}</p></div>`
        : "";
      return `<section id="${escapeHtml(s.anchor)}" style="display:flex;flex-direction:column;gap:8px;margin-top:32px"><h2 style="font-size:24px;font-weight:700;color:#f8fafc;margin:0 0 8px 0;padding-bottom:8px;border-bottom:1px solid #242c4c">${escapeHtml(s.heading)}</h2>${paras}${codeHtml}${apiHtml}${coHtml}</section>`;
    }).join("");

    const contribBase = (BASE_PATH || "") + "/contribute";
    const issueUrl = `https://github.com/cryogenicdeadfrost/quartz-pages/issues/new?title=${encodeURIComponent("[docs] " + ch.title)}&labels=documentation&body=${encodeURIComponent("Chapter: `/docs?ch=" + ch.id + "`\n\nWhat should be clearer or fixed:\n")}`;
    const editRow = `<div style="display:flex;flex-wrap:wrap;gap:14px;align-items:center;margin-top:24px;padding-top:16px;border-top:1px solid #242c4c;font-size:12px"><a href="https://github.com/cryogenicdeadfrost/quartz-pages/edit/main/lib/core/docs_catalog.ml" style="color:#60a5fa;text-decoration:none">Edit this chapter on GitHub -></a><a href="${issueUrl}" target="_blank" rel="noopener" style="color:#2dd4bf;text-decoration:none">Report doc bug for "${escapeHtml(ch.title)}"</a><a href="${contribBase}" style="color:#cbd5e1;text-decoration:none">Contributing Rules</a></div>`;
    const navFoot = `${editRow}<div style="display:flex;justify-content:space-between;gap:12px;margin-top:16px">${prev ? `<button type="button" data-qp-doc-nav="${escapeHtml(prev.id)}" style="padding:10px 14px;border-radius:8px;background:#101426;color:#cbd5e1;border:1px solid #242c4c;font-size:13px;font-weight:600;cursor:pointer"><- ${escapeHtml(prev.title)}</button>` : "<span></span>"}${next ? `<button type="button" data-qp-doc-nav="${escapeHtml(next.id)}" style="padding:10px 14px;border-radius:8px;background:#101426;color:#2dd4bf;border:1px solid #242c4c;font-size:13px;font-weight:600;cursor:pointer">Next: ${escapeHtml(next.title)} -></button>` : ""}</div>`;

    withTransition(() => {
      bodyEl.innerHTML = `<div style="display:flex;align-items:center;gap:10px;margin-bottom:10px"><span style="display:inline-block;padding:2px 10px;border-radius:9999px;font-size:12px;font-weight:600;color:#2dd4bf;background:rgba(45,212,191,0.12);border:1px solid #14b8a6">${escapeHtml(ch.badge)}</span><span style="font-size:12px;font-family:var(--qp-font-mono);color:#94a3b8">${escapeHtml(ch.category)}</span></div><h1 style="font-size:clamp(1.9rem,3vw,2.6rem);font-weight:700;color:#f8fafc;margin:0 0 14px 0">${escapeHtml(ch.title)}</h1><p style="font-size:16px;color:#cbd5e1;margin:0">${renderRichProseHtml(ch.lead)}</p>${secHtml}${navFoot}`;
      if (tocEl) {
        tocEl.innerHTML = ch.sections.map((s) => `<a href="#${escapeHtml(s.anchor)}" style="font-size:12px;color:#cbd5e1;text-decoration:none">${escapeHtml(s.heading)}</a>`).join("");
      }
    });

    if (pushHash) {
      try {
        const nextUrl = new URL(window.location.href);
        nextUrl.searchParams.set("ch", ch.id);
        nextUrl.hash = "";
        history.replaceState(null, "", nextUrl.pathname + nextUrl.search);
      } catch (_) {}
      window.scrollTo({ top: 0, behavior: reducedMotion ? "auto" : "smooth" });
    }
  }

  // Deep-link support for /docs?ch=<chapter-id> or /docs#<chapter-id>
  if (document.querySelector("[data-qp-doc-body]")) {
    const qpCh = new URLSearchParams(window.location.search).get("ch") || "";
    const hashId = (window.location.hash || "").replace(/^#/, "");
    const targetCh = qpCh || hashId;
    if (targetCh && targetCh !== "ocaml-crash-course" && targetCh !== "contrast-lab") {
      loadDocsCatalog().then((chs) => { if (chs) renderDocChapter(chs, targetCh, false); });
    }
  }

  // 2. Staggered IntersectionObserver scroll reveal
  const revealNodes = Array.from(document.querySelectorAll("[data-qp-reveal]"));
  if (reducedMotion || typeof IntersectionObserver !== "function") {
    revealNodes.forEach((n) => n.setAttribute("data-qp-reveal", "in"));
  } else {
    const io = new IntersectionObserver((entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          entry.target.setAttribute("data-qp-reveal", "in");
          io.unobserve(entry.target);
        }
      });
    }, { threshold: 0.06, rootMargin: "0px 0px -24px 0px" });
    revealNodes.forEach((n, idx) => {
      n.style.transitionDelay = `${Math.min(idx * 45, 220)}ms`;
      io.observe(n);
    });
  }

  // 3. Portal Ctrl+K Command Palette
  function openCmdK() {
    const bd = document.querySelector("[data-qp-cmdk-backdrop]");
    if (!bd) return;
    bd.style.display = "flex";
    const inp = document.getElementById("qp-cmdk-input");
    if (inp) { inp.value = ""; filterCmdK(""); inp.focus(); }
  }
  function closeCmdK() {
    const bd = document.querySelector("[data-qp-cmdk-backdrop]");
    if (bd) bd.style.display = "none";
  }
  function filterCmdK(q) {
    const needle = (q || "").trim().toLowerCase();
    document.querySelectorAll("[data-qp-cmdk-item]").forEach((el) => {
      const hay = el.getAttribute("data-qp-cmdk-item") || "";
      el.style.display = (!needle || hay.includes(needle)) ? "flex" : "none";
    });
  }
  document.addEventListener("keydown", (ev) => {
    if ((ev.ctrlKey || ev.metaKey) && ev.key.toLowerCase() === "k") {
      ev.preventDefault();
      const bd = document.querySelector("[data-qp-cmdk-backdrop]");
      if (bd && bd.style.display === "flex") closeCmdK();
      else openCmdK();
    } else if (ev.key === "Escape") {
      closeCmdK();
    }
  });
  document.addEventListener("input", (ev) => {
    if (ev.target && ev.target.id === "qp-cmdk-input") filterCmdK(ev.target.value);
  });

  // 4. Tabs, Copy, Swatches, Theme Dots, Command Palette Triggers & Catalog Loader
  function switchTab(grp, tgt) {
    withTransition(() => {
      document.querySelectorAll(`[data-qp-tab-btn][data-qp-tab-group="${grp}"]`).forEach((b) => {
        const active = b.getAttribute("data-qp-tab-btn") === tgt;
        b.setAttribute("aria-pressed", active ? "true" : "false");
        b.style.backgroundColor = active ? "#14b8a6" : "#151b33";
        b.style.color = active ? "#020617" : "#e2e8f0";
        b.style.borderColor = active ? "#2dd4bf" : "#252f52";
      });
      document.querySelectorAll(`[data-qp-tab-pane][data-qp-tab-group="${grp}"]`).forEach((p) => {
        p.style.display = p.getAttribute("data-qp-tab-pane") === tgt ? "" : "none";
      });
    });
  }

  function escapeHtml(s) {
    return String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
  }

  function renderCatalogItem(item) {
    const viewer = document.querySelector("[data-qp-catalog-viewer]");
    if (!viewer || !item) return;
    const gid = "dyn-snip-" + item.id;
    const tabs = [
      ["ocaml", "OCaml Source", "ocaml", item.ocaml],
      ["tui", "Terminal TUI", "text", item.tui],
      ["html", "HTML DOM", "html", item.html],
      ["md", "Markdown", "markdown", item.markdown],
      ["scene", "Scene JSON", "json", item.jsonScene]
    ];
    const btns = tabs.map(([id, lbl], i) =>
      `<button type="button" data-qp-tab-btn="${id}" data-qp-tab-group="${gid}" aria-pressed="${i === 0}" style="padding:7px 14px;border-radius:8px;background:${i === 0 ? "#14b8a6" : "#151b33"};color:${i === 0 ? "#020617" : "#e2e8f0"};border:1px solid ${i === 0 ? "#2dd4bf" : "#252f52"};font-size:12px;font-weight:700;cursor:pointer">${lbl}</button>`
    ).join("");
    const panes = tabs.map(([id, lbl, lang, code], i) =>
      `<div data-qp-tab-pane="${id}" data-qp-tab-group="${gid}" style="${i === 0 ? "" : "display:none"}"><div class="qp-code-frame"><div class="qp-code-header"><span style="font-size:12px;font-family:var(--qp-font-mono);color:#cbd5e1">${escapeHtml(lbl)}</span><div style="display:flex;align-items:center;gap:8px"><span style="font-size:11px;font-family:var(--qp-font-mono);color:#94a3b8">${escapeHtml(lang)}</span><button type="button" data-qp-copy="${escapeHtml(code)}" style="padding:4px 10px;border-radius:6px;background:#101426;color:#2dd4bf;border:1px solid #252f52;font-size:11px;font-weight:700;cursor:pointer">Copy</button></div></div><pre class="qp-code-pre"><code>${highlightClientCode(lang, code)}</code></pre></div></div>`
    ).join("");
    withTransition(() => {
      viewer.innerHTML = `<div style="display:flex;flex-direction:column;gap:14px;padding:20px;border-radius:12px;background:#101426;border:1px solid #252f52"><div style="display:flex;justify-content:space-between;align-items:center;gap:10px"><strong style="font-size:16px;color:#f8fafc">${escapeHtml(item.title)}</strong><span style="font-size:12px;color:#2dd4bf">${escapeHtml(item.category)}</span></div><p style="margin:0;font-size:14px;color:#cbd5e1">${renderRichProseHtml(item.summary)}</p><div style="display:flex;flex-wrap:wrap;gap:8px">${btns}</div>${panes}</div>`;
    });
  }

  document.addEventListener("click", async (ev) => {
    const themeDot = ev.target.closest("[data-qp-theme-dot]");
    if (themeDot) {
      applyTheme(themeDot.getAttribute("data-qp-theme-dot"), true);
      return;
    }

    if (ev.target.closest("[data-qp-cmdk-open]")) { openCmdK(); return; }
    if (ev.target.closest("[data-qp-cmdk-close]") || ev.target.hasAttribute("data-qp-cmdk-backdrop")) {
      closeCmdK();
      return;
    }

    const docNavBtn = ev.target.closest("[data-qp-doc-nav]");
    if (docNavBtn) {
      const chId = docNavBtn.getAttribute("data-qp-doc-nav");
      const chs = await loadDocsCatalog();
      if (chs) renderDocChapter(chs, chId, true);
      return;
    }

    const tabBtn = ev.target.closest("[data-qp-tab-btn]");
    if (tabBtn) {
      switchTab(tabBtn.getAttribute("data-qp-tab-group"), tabBtn.getAttribute("data-qp-tab-btn"));
      return;
    }

    const catBtn = ev.target.closest("[data-qp-catalog-select]");
    if (catBtn) {
      const sid = catBtn.getAttribute("data-qp-catalog-select");
      document.querySelectorAll("[data-qp-catalog-select]").forEach((b) => {
        const active = b === catBtn;
        b.style.backgroundColor = active ? "#14b8a6" : "#151b33";
        b.style.color = active ? "#020617" : "#e2e8f0";
        b.style.borderColor = active ? "#2dd4bf" : "#252f52";
      });
      try {
        if (!catalogCache) {
          const r = await fetch((BASE_PATH || "") + "/api/catalog.json");
          if (r.ok) catalogCache = await r.json();
        }
        if (Array.isArray(catalogCache)) {
          const found = catalogCache.find((x) => x.id === sid);
          if (found) renderCatalogItem(found);
        }
      } catch (_) {}
      return;
    }

    const copyBtn = ev.target.closest("[data-qp-copy]");
    if (copyBtn && navigator.clipboard) {
      navigator.clipboard.writeText(copyBtn.getAttribute("data-qp-copy") || "").then(() => {
        const orig = copyBtn.textContent;
        copyBtn.textContent = "Copied!";
        showToast("Copied snippet to clipboard");
        setTimeout(() => { copyBtn.textContent = orig; }, 1200);
      }).catch(() => {});
      return;
    }

    const swatchBtn = ev.target.closest("[data-qp-copy-swatch]");
    if (swatchBtn) {
      const tok = swatchBtn.getAttribute("data-qp-copy-swatch") || "";
      if (navigator.clipboard) navigator.clipboard.writeText(tok).catch(() => {});
      showToast("Copied Quartz token: " + tok);
      return;
    }

    const toastBtn = ev.target.closest("[data-qp-trigger-toast]");
    if (toastBtn) {
      showToast(toastBtn.getAttribute("data-qp-trigger-toast") || "Notification fired");
      return;
    }

    const ariaTab = ev.target.closest('[role="tab"][data-q-tab-target]');
    if (ariaTab && !isLiveServer) {
      const tablist = ariaTab.closest('[role="tablist"]');
      if (!tablist) return;
      const targetId = ariaTab.getAttribute("data-q-tab-target");
      tablist.querySelectorAll('[role="tab"]').forEach((t) => {
        const sel = t.getAttribute("data-q-tab-target") === targetId;
        t.setAttribute("aria-selected", sel ? "true" : "false");
        t.setAttribute("tabindex", sel ? "0" : "-1");
        t.style.backgroundColor = sel ? "#14b8a6" : "#151b33";
        t.style.color = sel ? "#020617" : "#e2e8f0";
        t.style.borderColor = sel ? "#2dd4bf" : "#252f52";
      });
      const wrapper = tablist.parentElement;
      if (wrapper) {
        wrapper.querySelectorAll('[role="tabpanel"]').forEach((p) => {
          p.style.display = p.id === targetId ? "" : "none";
        });
      }
    }
  });

  // 5. Hero Interactive Preview Widget
  let heroReplicas = 3;
  let heroReqs = 42;
  document.addEventListener("click", (ev) => {
    const act = ev.target.closest("[data-qp-hero-action]");
    if (!act) return;
    const op = act.getAttribute("data-qp-hero-action");
    if (op === "add-replica") heroReplicas += 1;
    else if (op === "inc-req") heroReqs += 10;
    else if (op === "reset") { heroReplicas = 3; heroReqs = 42; }
    const sub = document.querySelector("[data-qp-hero-sub]");
    if (sub) {
      const rps = heroReplicas * 4500 + heroReqs * 120;
      sub.textContent = `Active replicas: ${heroReplicas} | Capacity: ${rps.toLocaleString()} req/s | ${heroReqs} requests handled`;
    }
  });

  // 6. Live WCAG 2.1 + APCA Contrast Analyzer
  function hexToRgb(hex) {
    const c = (hex || "#000000").replace("#", "");
    return [parseInt(c.slice(0, 2), 16) || 0, parseInt(c.slice(2, 4), 16) || 0, parseInt(c.slice(4, 6), 16) || 0];
  }
  function relLum(rgb) {
    const lin = rgb.map((v) => {
      const s = v / 255;
      return s <= 0.03928 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
    });
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2];
  }
  function calcApca(fgRgb, bgRgb) {
    const y = (rgb) => 0.2126729 * Math.pow(rgb[0] / 255, 2.4) + 0.7151522 * Math.pow(rgb[1] / 255, 2.4) + 0.072175 * Math.pow(rgb[2] / 255, 2.4);
    const yt = y(fgRgb), yb = y(bgRgb);
    if (yb > yt) return (Math.pow(yb, 0.56) - Math.pow(yt, 0.57)) * 1.14 * 100;
    return (Math.pow(yb, 0.65) - Math.pow(yt, 0.62)) * 1.14 * 100;
  }
  function refreshContrast() {
    const fgEl = document.getElementById("qp-fg-pick");
    const bgEl = document.getElementById("qp-bg-pick");
    const sample = document.querySelector("[data-qp-contrast-sample]");
    const out = document.querySelector("[data-qp-contrast-readout]");
    if (!fgEl || !bgEl || !sample || !out) return;
    sample.style.color = fgEl.value;
    sample.style.backgroundColor = bgEl.value;
    const l1 = relLum(hexToRgb(fgEl.value)), l2 = relLum(hexToRgb(bgEl.value));
    const ratio = (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
    const lc = calcApca(hexToRgb(fgEl.value), hexToRgb(bgEl.value));
    const grade = ratio >= 7.0 ? "AAA PASS" : ratio >= 4.5 ? "AA PASS" : ratio >= 3.0 ? "AA LARGE" : "FAIL";
    out.textContent = `WCAG Ratio: ${ratio.toFixed(2)}:1 (${grade}) | APCA Lc: ${Math.abs(lc).toFixed(1)}`;
    out.style.color = ratio >= 4.5 ? "#34d399" : ratio >= 3.0 ? "#fbbf24" : "#fb7185";
  }
  document.addEventListener("input", (ev) => {
    if (ev.target && (ev.target.id === "qp-fg-pick" || ev.target.id === "qp-bg-pick")) refreshContrast();
  });

  // 7. Browser Local SQL Store + Backend API Workbench
  const STORAGE_KEY = "quartz_pages_tasks_v43";
  function loadLocalTasks() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed) && parsed.length > 0) return parsed;
      }
    } catch (_) {}
    return SEED_ROWS.map((r) => Object.assign({}, r));
  }
  function saveLocalTasks(rows) {
    try { localStorage.setItem(STORAGE_KEY, JSON.stringify(rows)); } catch (_) {}
  }

  function renderSqlTable(rows) {
    const host = document.querySelector("[data-qp-sql-result]");
    if (!host) return;
    if (!rows || !rows.length) {
      host.innerHTML = '<div style="padding:12px;color:#94a3b8;font-size:12px">0 rows returned.</div>';
      return;
    }
    const cols = Object.keys(rows[0]);
    const ths = cols.map((c) => `<th style="text-align:left;padding:8px;border-bottom:1px solid #334155;color:#38bdf8;font-size:12px">${escapeHtml(c)}</th>`).join("");
    const trs = rows.map((r) =>
      `<tr>${cols.map((c) => `<td style="padding:8px;border-bottom:1px solid #1e293b;color:#e2e8f0;font-size:12px">${escapeHtml(r[c])}</td>`).join("")}</tr>`
    ).join("");
    host.innerHTML = `<div style="overflow-x:auto"><table style="width:100%;border-collapse:collapse"><thead><tr>${ths}</tr></thead><tbody>${trs}</tbody></table></div>`;
  }

  function execLocalSql(sqlRaw) {
    const sql = (sqlRaw || "").trim();
    let rows = loadLocalTasks();
    if (/^INSERT\s+INTO\s+tasks/i.test(sql)) {
      const m = sql.match(/VALUES\s*\(\s*'([^']+)'\s*,\s*'([^']+)'\s*,\s*'([^']+)'\s*,\s*(\d+)\s*\)/i);
      const nextId = rows.reduce((mx, r) => Math.max(mx, r.id), 0) + 1;
      rows.push({
        id: nextId,
        title: m ? m[1] : "Inserted SQL Row",
        subsystem: m ? m[2] : "Sql",
        status: m ? m[3] : "active",
        priority: m ? Number(m[4]) : 1
      });
      saveLocalTasks(rows);
      return { ok: true, changes: 1, rows };
    }
    if (/^DELETE\s+FROM\s+tasks/i.test(sql)) {
      const m = sql.match(/WHERE\s+id\s*=\s*(\d+)/i);
      rows = m ? rows.filter((r) => r.id !== Number(m[1])) : [];
      saveLocalTasks(rows);
      return { ok: true, changes: 1, rows };
    }
    if (/^UPDATE\s+tasks/i.test(sql)) {
      const ms = sql.match(/status\s*=\s*'([^']+)'/i);
      const mi = sql.match(/WHERE\s+id\s*=\s*(\d+)/i);
      if (ms && mi) {
        rows = rows.map((r) => (r.id === Number(mi[1]) ? Object.assign({}, r, { status: ms[1] }) : r));
        saveLocalTasks(rows);
      }
      return { ok: true, changes: 1, rows };
    }
    const whereStatus = sql.match(/WHERE\s+status\s*=\s*'([^']+)'/i);
    let filtered = whereStatus ? rows.filter((r) => r.status === whereStatus[1]) : rows.slice();
    filtered.sort((a, b) => a.priority - b.priority || a.id - b.id);
    return { ok: true, driver: "browser-wal-v43", count: filtered.length, rows: filtered };
  }

  function runFallbackApi(method, path, bodyText, mw, sendBearer) {
    const trace = ["fallback_sandbox_v43"];
    if (mw.includes("rate")) {
      const now = Date.now();
      inMemoryTokens = Math.min(4, inMemoryTokens + (now - lastTokenTick) / 1250);
      lastTokenTick = now;
      if (inMemoryTokens < 1) {
        trace.push("rate_cop:429_throttled");
        return { status: 429, body: { ok: false, error: "Rate limit exceeded (4 req / 5s)", trace } };
      }
      inMemoryTokens -= 1;
      trace.push(`rate_cop:ok(${inMemoryTokens.toFixed(1)} left)`);
    }
    if (path.includes("/admin/metrics") && !sendBearer) {
      return { status: 401, body: { ok: false, error: "Unauthorized: Bearer token missing", trace } };
    }
    if (path.endsWith("/health")) {
      return { status: 200, body: { ok: true, runtime: "browser-sandbox-v4.4.4.4", trace } };
    }
    let rows = loadLocalTasks();
    if (path.endsWith("/tasks") && method === "POST") {
      let parsed = {};
      try { parsed = JSON.parse(bodyText); } catch (_) {}
      const nextId = rows.reduce((m, r) => Math.max(m, r.id), 0) + 1;
      rows.push({ id: nextId, title: parsed.title || "API Task", subsystem: parsed.subsystem || "Api", status: parsed.status || "active", priority: Number(parsed.priority || 1) });
      saveLocalTasks(rows);
      return { status: 201, body: { ok: true, driver: "browser-wal", count: rows.length, rows, trace } };
    }
    if (path.includes("/tasks/") && method === "PUT") {
      const id = Number(path.split("/").pop());
      let parsed = {};
      try { parsed = JSON.parse(bodyText); } catch (_) {}
      rows = rows.map((r) => (r.id === id ? Object.assign({}, r, { status: parsed.status || "done" }) : r));
      saveLocalTasks(rows);
      return { status: 200, body: { ok: true, driver: "browser-wal", updatedId: id, rows, trace } };
    }
    if (path.includes("/tasks/") && method === "DELETE") {
      const id = Number(path.split("/").pop());
      rows = rows.filter((r) => r.id !== id);
      saveLocalTasks(rows);
      return { status: 200, body: { ok: true, driver: "browser-wal", deletedId: id, rows, trace } };
    }
    if (path.endsWith("/reset")) {
      rows = SEED_ROWS.map((r) => Object.assign({}, r));
      saveLocalTasks(rows);
      return { status: 200, body: { ok: true, reset: true, rows, trace } };
    }
    return { status: 200, body: { ok: true, driver: "browser-wal", count: rows.length, rows, trace } };
  }

  document.addEventListener("click", async (ev) => {
    const sendBtn = ev.target.closest("[data-qp-send-api]");
    if (sendBtn) {
      const method = document.getElementById("qp-api-method").value;
      const path = document.getElementById("qp-api-path").value;
      const bodyRaw = document.getElementById("qp-api-body").value;
      const mw = [];
      if (document.getElementById("qp-mw-cors").checked) mw.push("cors");
      if (document.getElementById("qp-mw-rate").checked) mw.push("rate");
      if (document.getElementById("qp-mw-csrf").checked) mw.push("csrf");
      if (document.getElementById("qp-mw-etag").checked) mw.push("etag");
      const sendBearer = document.getElementById("qp-mw-bearer").checked;

      const outEl = document.querySelector("[data-qp-api-output]");
      const targetUrl = (BASE_PATH || "") + path;
      const headers = { "x-qp-mw": mw.join(",") };
      if (sendBearer) headers["authorization"] = "Bearer quartz-demo-token";
      if (mw.includes("etag") && lastEtag && method === "GET") headers["if-none-match"] = lastEtag;

      let reqBody = undefined;
      if (method === "POST" || method === "PUT") {
        headers["content-type"] = "application/json";
        reqBody = bodyRaw;
      }

      try {
        if (!isLiveServer && !(navigator.serviceWorker && navigator.serviceWorker.controller)) {
          const fb = runFallbackApi(method, path, bodyRaw, mw, sendBearer);
          outEl.textContent = `HTTP ${fb.status}\n` + JSON.stringify(fb.body, null, 2);
          if (fb.body.rows) renderSqlTable(fb.body.rows);
          showToast(`${method} ${path} -> HTTP ${fb.status}`);
          return;
        }
        const res = await fetch(targetUrl, { method, headers, body: reqBody });
        const et = res.headers.get("etag");
        if (et) lastEtag = et;
        const txt = res.status === 304 ? "(304 Not Modified — cached via ETag)" : await res.text();
        outEl.textContent = `HTTP ${res.status} | X-Request-Id: ${res.headers.get("x-request-id") || "-"}\n` + txt;
        showToast(`${method} ${path} -> HTTP ${res.status}`);
        try {
          const parsed = JSON.parse(txt);
          if (parsed.rows) renderSqlTable(parsed.rows);
        } catch (_) {}
      } catch (_) {
        const fb = runFallbackApi(method, path, bodyRaw, mw, sendBearer);
        outEl.textContent = `HTTP ${fb.status} (Local Sandbox)\n` + JSON.stringify(fb.body, null, 2);
      }
      return;
    }

    if (ev.target.closest("[data-qp-reset-db]")) {
      saveLocalTasks(SEED_ROWS.map((r) => Object.assign({}, r)));
      renderSqlTable(SEED_ROWS);
      showToast("Reset sandbox database to seed rows");
      fetch((BASE_PATH || "") + "/sandbox-api/reset", { method: "POST" }).catch(() => {});
      return;
    }

    const sqlPreset = ev.target.closest("[data-qp-sql-preset]");
    if (sqlPreset) {
      const kind = sqlPreset.getAttribute("data-qp-sql-preset");
      const box = document.getElementById("qp-sql-input");
      if (box) {
        box.value = kind === "insert"
          ? "INSERT INTO tasks (title, subsystem, status, priority) VALUES ('Test IndexedDB Persistence', 'Sql', 'active', 1);"
          : "SELECT id, title, subsystem, status, priority FROM tasks WHERE status = 'active' ORDER BY priority ASC;";
      }
      return;
    }

    if (ev.target.closest("[data-qp-run-sql]")) {
      const sqlTxt = (document.getElementById("qp-sql-input") || {}).value || "";
      showToast("Executed SQL query");
      if (isLiveServer) {
        const res = await fetch((BASE_PATH || "") + "/sandbox-api/sql", {
          method: "POST",
          headers: { "content-type": "application/json" },
          body: JSON.stringify({ sql: sqlTxt })
        });
        const j = await res.json();
        if (j.rows) renderSqlTable(j.rows);
      } else {
        const out = execLocalSql(sqlTxt);
        if (out.rows) renderSqlTable(out.rows);
      }
      return;
    }

    // 8. Adapters Page: Real server Import_html / Import_dts or clean client parser
    if (ev.target.closest("[data-qp-convert-html]")) {
      const src = (document.getElementById("qp-html-src") || {}).value || "";
      const out = document.querySelector("[data-qp-html-out]");
      if (!out) return;
      if (isLiveServer) {
        const r = await fetch((BASE_PATH || "") + "/sandbox-api/import-html", {
          method: "POST",
          headers: { "content-type": "application/json" },
          body: JSON.stringify({ html: src })
        });
        const j = await r.json();
        out.textContent = j.ocaml || "";
      } else {
        const doc = new DOMParser().parseFromString(src, "text/html");
        function walk(node, indent) {
          const pad = " ".repeat(indent);
          if (node.nodeType === 3) {
            const t = node.textContent.trim();
            return t ? `${pad}text ${JSON.stringify(t)}` : "";
          }
          if (node.nodeType !== 1) return "";
          const tag = node.tagName.toLowerCase();
          const kids = Array.from(node.childNodes).map((c) => walk(c, indent + 2)).filter(Boolean);
          const cls = node.getAttribute("class");
          const clsArg = cls ? ` ~class_:${JSON.stringify(cls)}` : "";
          if (!kids.length) return `${pad}${tag}${clsArg} []`;
          return `${pad}${tag}${clsArg} [\n${kids.join(";\n")}\n${pad}]`;
        }
        const roots = Array.from(doc.body.children).map((c) => walk(c, 0)).filter(Boolean);
        out.textContent = roots.length ? "open Quartz\n\n" + roots.join("\n") : "(* Paste valid HTML markup *)";
      }
      showToast("Translated HTML to Quartz OCaml");
      return;
    }

    if (ev.target.closest("[data-qp-convert-dts]")) {
      const pkg = ((document.getElementById("qp-dts-pkg") || {}).value || "my-npm-pkg").trim();
      const src = (document.getElementById("qp-dts-src") || {}).value || "";
      const out = document.querySelector("[data-qp-dts-out]");
      if (!out) return;
      if (isLiveServer) {
        const r = await fetch((BASE_PATH || "") + "/sandbox-api/gen-plug", {
          method: "POST",
          headers: { "content-type": "application/json" },
          body: JSON.stringify({ pkg, dts: src })
        });
        const j = await r.json();
        out.textContent = j.ocaml || "";
      } else {
        const lines = [`(* Generated Quartz Plug for npm package "${pkg}" *)`, "open Quartz", ""];
        const re = /export\s+(?:async\s+)?function\s+(\w+)\s*\(([^)]*)\)\s*:\s*([^;]+);/g;
        let m;
        let count = 0;
        while ((m = re.exec(src)) !== null) {
          count += 1;
          const fnName = m[1];
          const retType = m[3].trim();
          const dec = retType.includes("boolean") ? "Json.Decode.bool"
            : retType.includes("number") ? "Json.Decode.float"
            : "Json.Decode.string";
          lines.push(`let ${fnName} (module T : Io.PLUG_TRANSPORT) args =\n  Npm_plug.call_typed (module T) ~pkg:${JSON.stringify(pkg)} ~fn:${JSON.stringify(fnName)} ~encode:Json.obj ~decode:${dec} args\n`);
        }
        out.textContent = count ? lines.join("\n") : "(* Paste `export function name(...): type;` declarations *)";
      }
      showToast(`Generated OCaml plug for ${pkg}`);
      return;
    }

    if (ev.target.closest("[data-qp-run-node]")) {
      const inp = (document.getElementById("qp-node-input") || {}).value || "quartz-v4.4.4.4";
      const out = document.querySelector("[data-qp-node-out]");
      if (!out) return;
      showToast("Executed Worker SHA-256 call");
      if (isLiveServer) {
        const r = await fetch((BASE_PATH || "") + "/sandbox-api/node-plug", {
          method: "POST",
          headers: { "content-type": "application/json" },
          body: JSON.stringify({ input: inp })
        });
        out.textContent = await r.text();
      } else {
        const buf = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(inp));
        const hex = Array.from(new Uint8Array(buf)).map((b) => b.toString(16).padStart(2, "0")).join("");
        out.textContent = JSON.stringify({
          protocol: "NDJSON stdio (Npm_server_plug parity)",
          request: { id: 1, pkg: "crypto", fn: "createHash('sha256')", args: inp },
          response: { ok: true, sha256: hex }
        }, null, 2);
      }
    }

    // 9. Contribute Page: Pre-filled GitHub Bug & Docs Issue Launcher
    if (ev.target.closest("[data-qp-open-issue]") || ev.target.closest("[data-qp-copy-issue]")) {
      const repo = (document.getElementById("qp-issue-repo") || {}).value || "quartz";
      const kind = (document.getElementById("qp-issue-kind") || {}).value || "bug";
      const rawTitle = ((document.getElementById("qp-issue-title") || {}).value || "").trim();
      const area = ((document.getElementById("qp-issue-area") || {}).value || "").trim() || "General";
      const details = ((document.getElementById("qp-issue-body") || {}).value || "").trim() || "(Add steps to reproduce or suggested doc update here)";
      const prefix = kind === "docs" ? "[docs]" : kind === "feature" ? "[feat]" : kind === "security" ? "[security]" : "[bug]";
      const title = rawTitle ? `${prefix} ${rawTitle}` : `${prefix} ${area}`;
      const label = kind === "docs" ? "documentation" : kind === "feature" ? "enhancement" : "bug";
      const md = `### Area / Module\n${area}\n\n### Details / Reproduction\n${details}\n\n### Environment\n- Quartz version: v4.4.4.4\n- Submitted via: quartz-pages /contribute\n`;
      if (ev.target.closest("[data-qp-copy-issue]")) {
        if (navigator.clipboard) navigator.clipboard.writeText(`# ${title}\n\n${md}`).catch(() => {});
        showToast("Copied formatted issue Markdown");
      } else {
        const repoSlug = repo === "quartz-pages" ? "cryogenicdeadfrost/quartz-pages" : "cryogenicdeadfrost/quartz";
        const ghUrl = `https://github.com/${repoSlug}/issues/new?title=${encodeURIComponent(title)}&labels=${encodeURIComponent(label)}&body=${encodeURIComponent(md)}`;
        window.open(ghUrl, "_blank", "noopener");
        showToast("Opened pre-filled GitHub issue");
      }
      return;
    }
  });
})();
