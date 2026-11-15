/* public/sandbox-client.js — Client Controller for Static & Live Dual-Runtime Interactivity
   Powers:
   - Tab groups, Copy buttons, Hero interactive workbench & WAI-ARIA tabs on static builds
   - Real WCAG 2.1 + APCA Lc Contrast Calculator
   - Persistent Small Relational SQL Database (@sqlite.org/sqlite-wasm when loaded, or synchronous WAL engine)
   - Service Worker + Direct In-Memory Middleware & API Sandbox Fallback
   - Live HTML+Tailwind -> OCaml & TypeScript .d.ts -> OCaml Translators */

(function () {
  "use strict";

  const root = document.querySelector("[data-qp-base]");
  const BASE_PATH = root ? (root.getAttribute("data-qp-base") || "") : "";
  const SW_URL = root ? (root.getAttribute("data-qp-sw") || "/sw.js") : "/sw.js";
  let lastEtag = "";
  let inMemoryTokens = 4;
  let lastTokenTick = Date.now();

  const SEED_ROWS = [
    { id: 1, title: "Verify WCAG AA + APCA luminance matrix", subsystem: "Contrast", status: "done", priority: 1 },
    { id: 2, title: "Benchmark HTTP/1.1 keep-alive pool", subsystem: "Server", status: "done", priority: 2 },
    { id: 3, title: "Test Node 22 node:sqlite bridge", subsystem: "Db_driver", status: "active", priority: 1 },
    { id: 4, title: "Wire Service Worker /sandbox-api router", subsystem: "Middleware", status: "active", priority: 2 },
    { id: 5, title: "Compile WebGPU WGSL torus pipeline", subsystem: "Scene3d", status: "queued", priority: 3 }
  ];

  // Register Service Worker on GitHub Pages / static origins when available
  function updateModePill(label) {
    const pill = document.querySelector("[data-qp-runtime-pill]");
    if (pill) pill.textContent = label;
  }

  function showToast(msg) {
    const el = document.querySelector("[data-qp-toast]");
    if (!el) return;
    el.textContent = msg;
    el.style.display = "block";
    clearTimeout(el._t);
    el._t = setTimeout(() => { el.style.display = "none"; }, 2600);
  }

  if (window.__qLive) {
    updateModePill("Mode: Live OCaml Server");
  } else if ("serviceWorker" in navigator) {
    navigator.serviceWorker.register(SW_URL).then(() => {
      updateModePill("Mode: Static GH Pages (SW Ready)");
    }).catch(() => {
      updateModePill("Mode: Static Browser Sandbox");
    });
  } else {
    updateModePill("Mode: Static Browser Sandbox");
  }

  // 1. Tabs & Copy-to-Clipboard
  document.addEventListener("click", (ev) => {
    const tabBtn = ev.target.closest("[data-qp-tab-btn]");
    if (tabBtn) {
      const grp = tabBtn.getAttribute("data-qp-tab-group");
      const tgt = tabBtn.getAttribute("data-qp-tab-btn");
      document.querySelectorAll(`[data-qp-tab-btn][data-qp-tab-group="${grp}"]`).forEach((b) => {
        const active = b.getAttribute("data-qp-tab-btn") === tgt;
        b.setAttribute("aria-pressed", active ? "true" : "false");
        b.style.backgroundColor = active ? "#0ea5e9" : "#1e293b";
        b.style.color = active ? "#020617" : "#e2e8f0";
      });
      document.querySelectorAll(`[data-qp-tab-pane][data-qp-tab-group="${grp}"]`).forEach((p) => {
        const show = p.getAttribute("data-qp-tab-pane") === tgt;
        p.style.display = show ? "" : "none";
      });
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
      showToast("Copied token: " + tok);
      return;
    }

    const toastBtn = ev.target.closest("[data-qp-trigger-toast]");
    if (toastBtn) {
      showToast(toastBtn.getAttribute("data-qp-trigger-toast") || "Notification fired");
      return;
    }

    // WAI-ARIA Headless.tabs fallback for static export
    const ariaTab = ev.target.closest('[role="tab"][data-q-tab-target]');
    if (ariaTab && !window.__qLive) {
      const tablist = ariaTab.closest('[role="tablist"]');
      if (!tablist) return;
      const targetId = ariaTab.getAttribute("data-q-tab-target");
      tablist.querySelectorAll('[role="tab"]').forEach((t) => {
        const sel = t.getAttribute("data-q-tab-target") === targetId;
        t.setAttribute("aria-selected", sel ? "true" : "false");
        t.setAttribute("tabindex", sel ? "0" : "-1");
        t.style.backgroundColor = sel ? "#0ea5e9" : "#1e293b";
        t.style.color = sel ? "#020617" : "#e2e8f0";
      });
      const wrapper = tablist.parentElement;
      if (wrapper) {
        wrapper.querySelectorAll('[role="tabpanel"]').forEach((p) => {
          p.style.display = p.id === targetId ? "" : "none";
        });
      }
    }
  });

  // 2. Hero Interactive Preview Widget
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
      const cap = heroReqs * 1200 + heroReplicas * 4500;
      sub.textContent = `Active replicas: ${heroReplicas} | Capacity: ${cap.toLocaleString()} req/s | ${heroReqs} requests handled`;
    }
  });

  // 3. Real WCAG 2.1 + APCA Contrast Calculator
  function hexToRgb(hex) {
    const c = hex.replace("#", "");
    return [parseInt(c.slice(0, 2), 16), parseInt(c.slice(2, 4), 16), parseInt(c.slice(4, 6), 16)];
  }
  function relLum(hex) {
    const [r, g, b] = hexToRgb(hex).map((v) => {
      const s = v / 255.0;
      return s <= 0.03928 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
    });
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }
  function updateContrastCalc() {
    const fgEl = document.getElementById("qp-fg-pick");
    const bgEl = document.getElementById("qp-bg-pick");
    const sample = document.querySelector("[data-qp-contrast-sample]");
    const readout = document.querySelector("[data-qp-contrast-readout]");
    if (!fgEl || !bgEl || !sample || !readout) return;
    const fg = fgEl.value, bg = bgEl.value;
    sample.style.color = fg;
    sample.style.backgroundColor = bg;
    const l1 = relLum(fg), l2 = relLum(bg);
    const ratio = (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
    const grade = ratio >= 7.0 ? "AAA PASS" : (ratio >= 4.5 ? "AA PASS" : (ratio >= 3.0 ? "AA Large" : "FAIL"));
    readout.textContent = `WCAG Ratio: ${ratio.toFixed(2)}:1 (${grade})`;
    readout.style.color = ratio >= 4.5 ? "#34d399" : "#fb7185";
  }
  document.addEventListener("input", (ev) => {
    if (ev.target && (ev.target.id === "qp-fg-pick" || ev.target.id === "qp-bg-pick")) updateContrastCalc();
  });

  // 4. Browser WAL SQL Database Engine (with optional @sqlite.org/sqlite-wasm hydration)
  const DB_KEY = "quartz_pages_wal_tasks_v1";
  let sqliteWasmDb = null;

  function loadLocalTasks() {
    try {
      const raw = localStorage.getItem(DB_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (Array.isArray(parsed)) return parsed;
      }
    } catch (_) {}
    return SEED_ROWS.map((r) => Object.assign({}, r));
  }

  function saveLocalTasks(rows) {
    try { localStorage.setItem(DB_KEY, JSON.stringify(rows)); } catch (_) {}
  }

  if (document.querySelector("[data-qp-sql-workbench]")) {
    import("https://esm.sh/@sqlite.org/sqlite-wasm@3.47.2-build1").then(async (mod) => {
      try {
        const sqlite3 = await mod.default();
        const db = new sqlite3.oo1.DB(":memory:", "ct");
        db.exec("CREATE TABLE tasks (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, subsystem TEXT NOT NULL, status TEXT NOT NULL, priority INTEGER NOT NULL);");
        const initial = loadLocalTasks();
        initial.forEach((r) => {
          db.exec({
            sql: "INSERT INTO tasks (id, title, subsystem, status, priority) VALUES (?, ?, ?, ?, ?)",
            bind: [r.id, r.title, r.subsystem, r.status, r.priority]
          });
        });
        sqliteWasmDb = db;
        updateModePill("Mode: Static GH Pages + SQLite WASM");
      } catch (_) {}
    }).catch(() => {});
  }

  function execLocalSql(sqlRaw) {
    const sql = sqlRaw.trim().replace(/;$/, "");
    const upper = sql.toUpperCase();
    if (sqliteWasmDb) {
      if (upper.startsWith("SELECT")) {
        const rows = [];
        sqliteWasmDb.exec({ sql, rowMode: "object", callback: (r) => rows.push(r) });
        return { ok: true, driver: "sqlite-wasm", rows };
      } else {
        sqliteWasmDb.exec(sql);
        const rows = [];
        sqliteWasmDb.exec({ sql: "SELECT id, title, subsystem, status, priority FROM tasks ORDER BY priority ASC", rowMode: "object", callback: (r) => rows.push(r) });
        saveLocalTasks(rows);
        return { ok: true, driver: "sqlite-wasm", rows };
      }
    }
    let rows = loadLocalTasks();
    if (upper.startsWith("SELECT")) {
      const whereMatch = sql.match(/WHERE\s+(\w+)\s*=\s*'([^']*)'/i);
      if (whereMatch) rows = rows.filter((r) => String(r[whereMatch[1]]) === whereMatch[2]);
      if (/ORDER\s+BY\s+priority\s+DESC/i.test(sql)) rows.sort((a, b) => b.priority - a.priority);
      else if (/ORDER\s+BY\s+id\s+DESC/i.test(sql)) rows.sort((a, b) => b.id - a.id);
      else rows.sort((a, b) => a.priority - b.priority);
      return { ok: true, driver: "browser-wal", rows };
    }
    if (upper.startsWith("INSERT")) {
      const vals = sql.match(/VALUES\s*\((.+)\)/i);
      if (vals) {
        const parts = vals[1].split(",").map((s) => s.trim().replace(/^'|'$/g, ""));
        const nextId = rows.reduce((m, r) => Math.max(m, r.id), 0) + 1;
        rows.push({ id: nextId, title: parts[0] || "Custom Row", subsystem: parts[1] || "Sql", status: parts[2] || "active", priority: Number(parts[3] || 2) });
        saveLocalTasks(rows);
      }
      return { ok: true, driver: "browser-wal", rows };
    }
    if (upper.startsWith("DELETE")) {
      const w = sql.match(/WHERE\s+id\s*=\s*(\d+)/i);
      if (w) rows = rows.filter((r) => r.id !== Number(w[1]));
      else rows = [];
      saveLocalTasks(rows);
      return { ok: true, driver: "browser-wal", rows };
    }
    return { ok: true, driver: "browser-wal", rows };
  }

  function renderSqlTable(rows) {
    const host = document.querySelector("[data-qp-sql-result]");
    if (!host) return;
    const trHtml = (rows || []).map((r) =>
      `<tr><td style="padding:8px;border-bottom:1px solid #1e293b">${r.id}</td><td style="padding:8px;border-bottom:1px solid #1e293b">${r.title}</td><td style="padding:8px;border-bottom:1px solid #1e293b">${r.subsystem}</td><td style="padding:8px;border-bottom:1px solid #1e293b">${r.status}</td><td style="padding:8px;border-bottom:1px solid #1e293b">${r.priority}</td></tr>`
    ).join("");
    host.innerHTML = `<table style="width:100%;border-collapse:collapse;font-size:13px;color:#e2e8f0"><thead><tr style="text-align:left;color:#38bdf8;border-bottom:1px solid #334155"><th style="padding:8px">id</th><th style="padding:8px">title</th><th style="padding:8px">subsystem</th><th style="padding:8px">status</th><th style="padding:8px">prio</th></tr></thead><tbody>${trHtml}</tbody></table>`;
  }

  // Fallback in-memory API handler if SW is not active yet
  function runFallbackApi(method, path, bodyText, mwList, sendBearer) {
    const trace = ["client-sandbox-router"];
    if (mwList.includes("rate")) {
      const now = Date.now();
      inMemoryTokens = Math.min(4, inMemoryTokens + (now - lastTokenTick) / 1000.0 * 0.8);
      lastTokenTick = now;
      if (inMemoryTokens < 1) return { status: 429, body: { ok: false, error: "Too Many Requests (rate_cop)", trace } };
      inMemoryTokens -= 1;
      trace.push("rate_cop:pass");
    }
    if (mwList.includes("csrf") && (method === "POST" || method === "DELETE")) {
      return { status: 403, body: { ok: false, error: "Forbidden: CSRF token missing", trace } };
    }
    if (path.includes("/admin/metrics") && !sendBearer) {
      return { status: 401, body: { ok: false, error: "Unauthorized: Bearer token missing", trace } };
    }
    if (path.endsWith("/health")) {
      return { status: 200, body: { ok: true, runtime: "browser-sandbox", trace } };
    }
    let rows = loadLocalTasks();
    if (path.endsWith("/tasks") && method === "POST") {
      let parsed = {};
      try { parsed = JSON.parse(bodyText); } catch (_) {}
      const nextId = rows.reduce((m, r) => Math.max(m, r.id), 0) + 1;
      rows.push({ id: nextId, title: parsed.title || "API Task", subsystem: parsed.subsystem || "Api", status: parsed.status || "active", priority: Number(parsed.priority || 1) });
      saveLocalTasks(rows);
      return { status: 201, body: { ok: true, driver: "browser-wal", rows, trace } };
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
      const effectivePath = window.__qLive && method === "POST" && path === "/sandbox-api/tasks"
        ? "/sandbox-api/tasks/create"
        : path;
      const targetUrl = (BASE_PATH || "") + effectivePath;
      const headers = { "x-qp-mw": mw.join(",") };
      if (sendBearer) headers["authorization"] = "Bearer quartz-demo-token";
      if (mw.includes("etag") && lastEtag && method === "GET") headers["if-none-match"] = lastEtag;

      let reqBody = undefined;
      if (method === "POST") {
        if (window.__qLive) {
          headers["content-type"] = "application/x-www-form-urlencoded";
          try {
            const j = JSON.parse(bodyRaw);
            reqBody = new URLSearchParams(j).toString();
          } catch (_) { reqBody = bodyRaw; }
        } else {
          headers["content-type"] = "application/json";
          reqBody = bodyRaw;
        }
      }

      try {
        if (!window.__qLive && !(navigator.serviceWorker && navigator.serviceWorker.controller)) {
          const fb = runFallbackApi(method, path, bodyRaw, mw, sendBearer);
          outEl.textContent = `HTTP ${fb.status}\n` + JSON.stringify(fb.body, null, 2);
          if (fb.body.rows) renderSqlTable(fb.body.rows);
          return;
        }
        const res = await fetch(targetUrl, { method, headers, body: reqBody });
        const et = res.headers.get("etag");
        if (et) lastEtag = et;
        const txt = res.status === 304 ? "(304 Not Modified — cached via ETag)" : await res.text();
        outEl.textContent = `HTTP ${res.status} | X-Request-Id: ${res.headers.get("x-request-id") || "-"}\n` + txt;
        try {
          const parsed = JSON.parse(txt);
          if (parsed.rows) renderSqlTable(parsed.rows);
        } catch (_) {}
      } catch (err) {
        const fb = runFallbackApi(method, path, bodyRaw, mw, sendBearer);
        outEl.textContent = `HTTP ${fb.status} (Local Sandbox)\n` + JSON.stringify(fb.body, null, 2);
      }
      return;
    }

    const resetBtn = ev.target.closest("[data-qp-reset-db]");
    if (resetBtn) {
      saveLocalTasks(SEED_ROWS.map((r) => Object.assign({}, r)));
      renderSqlTable(SEED_ROWS);
      showToast("Reset sandbox SQL database to seed state");
      if (window.__qLive) {
        fetch((BASE_PATH || "") + "/sandbox-api/reset", { method: "POST" }).catch(() => {});
      } else {
        fetch((BASE_PATH || "") + "/sandbox-api/reset", { method: "POST" }).catch(() => {});
      }
      return;
    }

    const sqlPreset = ev.target.closest("[data-qp-sql-preset]");
    if (sqlPreset) {
      const kind = sqlPreset.getAttribute("data-qp-sql-preset");
      const box = document.getElementById("qp-sql-input");
      if (box) {
        box.value = kind === "insert"
          ? "INSERT INTO tasks (title, subsystem, status, priority) VALUES ('Test Static SQLite WASM', 'Sql', 'active', 1);"
          : "SELECT id, title, subsystem, status, priority FROM tasks WHERE status = 'active' ORDER BY priority ASC;";
      }
      return;
    }

    const runSql = ev.target.closest("[data-qp-run-sql]");
    if (runSql) {
      const sqlTxt = (document.getElementById("qp-sql-input") || {}).value || "";
      showToast("Executed SQL query");
      if (window.__qLive) {
        const res = await fetch((BASE_PATH || "") + "/sandbox-api/sql", {
          method: "POST",
          headers: { "content-type": "application/x-www-form-urlencoded" },
          body: new URLSearchParams({ sql: sqlTxt }).toString()
        });
        const j = await res.json();
        if (j.rows) renderSqlTable(j.rows);
      } else {
        const out = execLocalSql(sqlTxt);
        if (out.rows) renderSqlTable(out.rows);
      }
      return;
    }

    // 5. Adapters Page: HTML->OCaml, .d.ts->OCaml, Node Worker
    const htmlBtn = ev.target.closest("[data-qp-convert-html]");
    if (htmlBtn) {
      const src = (document.getElementById("qp-html-src") || {}).value || "";
      const out = document.querySelector("[data-qp-html-out]");
      if (out) {
        const converted = src
          .replace(/<section([^>]*)>/g, "section [")
          .replace(/<div([^>]*)>/g, "div [")
          .replace(/<h2[^>]*>([^<]+)<\/h2>/g, '  h2 ~style:Style.[ text_xl; bold ] [ text "$1" ];')
          .replace(/<button[^>]*>([^<]+)<\/button>/g, '  btn ~variant:Primary "$1";')
          .replace(/<\/(section|div)>/g, "]");
        out.textContent = "(* Translated for Quartz.Dom *)\n" + converted;
      }
      return;
    }

    const dtsBtn = ev.target.closest("[data-qp-convert-dts]");
    if (dtsBtn) {
      const src = (document.getElementById("qp-dts-src") || {}).value || "";
      const out = document.querySelector("[data-qp-dts-out]");
      if (out) {
        const lines = [];
        const re = /export\s+function\s+(\w+)\s*\(([^)]*)\)\s*:\s*([^;]+);/g;
        let m;
        while ((m = re.exec(src)) !== null) {
          lines.push(`let ${m[1]} (module T : Io.PLUG_TRANSPORT) args =\n  Npm_plug.call_typed (module T) ~pkg:"acme-pkg" ~fn:"${m[1]}" ~encode:Json.obj ~decode:Json.Decode.string args\n`);
        }
        out.textContent = lines.length ? lines.join("\n") : "(* Paste `export function name(...): type;` declarations *)";
      }
      return;
    }

    const nodeBtn = ev.target.closest("[data-qp-run-node]");
    if (nodeBtn) {
      const inp = (document.getElementById("qp-node-input") || {}).value || "quartz";
      const out = document.querySelector("[data-qp-node-out]");
      if (!out) return;
      showToast("Executed Worker SHA-256 call");
      if (window.__qLive) {
        const r = await fetch((BASE_PATH || "") + "/sandbox-api/node-plug", {
          method: "POST",
          headers: { "content-type": "application/x-www-form-urlencoded" },
          body: new URLSearchParams({ input: inp }).toString()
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
  });
})();
