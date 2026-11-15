/* public/sw.js — GitHub Pages Static Origin Service Worker Sandbox
   Executes real Middleware stages (CORS, Token-Bucket Rate Limit, CSRF, Bearer Guard, ETag 304, X-Request-Id)
   and /sandbox-api/* JSON endpoints directly in the browser on static hosting. */

const SEED_TASKS = [
  { id: 1, title: "Verify WCAG AA + APCA luminance matrix", subsystem: "Contrast", status: "done", priority: 1 },
  { id: 2, title: "Benchmark HTTP/1.1 keep-alive pool", subsystem: "Server", status: "done", priority: 2 },
  { id: 3, title: "Test Node 22 node:sqlite bridge", subsystem: "Db_driver", status: "active", priority: 1 },
  { id: 4, title: "Wire Service Worker /sandbox-api router", subsystem: "Middleware", status: "active", priority: 2 },
  { id: 5, title: "Compile WebGPU WGSL torus pipeline", subsystem: "Scene3d", status: "queued", priority: 3 }
];

let memTasks = SEED_TASKS.map(r => Object.assign({}, r));
let rateTokens = 4;
let lastRefill = Date.now();
let reqSeq = 0;

self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", (ev) => ev.waitUntil(self.clients.claim()));

function makeEtag(str) {
  let h = 2166136261;
  for (let i = 0; i < str.length; i++) {
    h ^= str.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return '"' + (h >>> 0).toString(16) + '"';
}

function parseKvBody(raw) {
  if (!raw) return {};
  const trimmed = raw.trim();
  if (trimmed.startsWith("{")) {
    try { return JSON.parse(trimmed); } catch (_) {}
  }
  const out = {};
  for (const [k, v] of new URLSearchParams(trimmed).entries()) out[k] = v;
  return out;
}

self.addEventListener("fetch", (event) => {
  const url = new URL(event.request.url);
  if (!url.pathname.includes("/sandbox-api/")) return;

  event.respondWith((async () => {
    const t0 = performance.now();
    reqSeq += 1;
    const reqId = "sw-" + Date.now().toString(36) + "-" + reqSeq;
    const hdrs = event.request.headers;
    const mwRaw = hdrs.get("x-qp-mw") || "cors,rate,etag";
    const mwSet = new Set(mwRaw.split(",").map(s => s.trim()).filter(Boolean));
    const trace = ["request_id:" + reqId];

    const baseHeaders = {
      "content-type": "application/json; charset=utf-8",
      "x-request-id": reqId,
      "x-quartz-runtime": "service-worker-static-sandbox"
    };
    if (mwSet.has("cors")) {
      baseHeaders["access-control-allow-origin"] = "*";
      trace.push("cors:pass");
    }

    if (mwSet.has("rate")) {
      const now = Date.now();
      const elapsedSec = (now - lastRefill) / 1000.0;
      rateTokens = Math.min(4, rateTokens + elapsedSec * 0.8);
      lastRefill = now;
      baseHeaders["x-ratelimit-remaining"] = String(Math.floor(Math.max(0, rateTokens)));
      if (rateTokens < 1) {
        trace.push("rate_cop:429_throttled");
        const dt = (performance.now() - t0).toFixed(2);
        baseHeaders["x-response-time"] = dt + "ms";
        return new Response(JSON.stringify({
          ok: false,
          error: "Too Many Requests (rate_cop token bucket exhausted)",
          trace
        }), { status: 429, headers: baseHeaders });
      }
      rateTokens -= 1;
      trace.push("rate_cop:pass(tokens=" + rateTokens.toFixed(1) + ")");
    }

    const meth = event.request.method.toUpperCase();
    if (mwSet.has("csrf") && (meth === "POST" || meth === "DELETE")) {
      const csrfHdr = hdrs.get("x-csrf-token");
      if (!csrfHdr) {
        trace.push("csrf_shield:403_missing_token");
        return new Response(JSON.stringify({
          ok: false,
          error: "Forbidden: missing X-CSRF-Token header",
          trace
        }), { status: 403, headers: baseHeaders });
      }
      trace.push("csrf_shield:pass");
    }

    const subPath = url.pathname.slice(url.pathname.indexOf("/sandbox-api/"));
    if (subPath === "/sandbox-api/admin/metrics") {
      const auth = hdrs.get("authorization") || "";
      if (!auth.startsWith("Bearer ")) {
        trace.push("bearer_guard:401_unauthorized");
        return new Response(JSON.stringify({
          ok: false,
          error: "Unauthorized: enable 'Send Bearer Token' to pass bearer_guard",
          trace
        }), { status: 401, headers: baseHeaders });
      }
      trace.push("bearer_guard:pass");
    }

    let status = 200;
    let payload = null;

    if (subPath === "/sandbox-api/health") {
      payload = { ok: true, runtime: "quartz-static-sw", storage: "indexeddb+sqlite-wasm", trace };
    } else if (subPath === "/sandbox-api/admin/metrics") {
      payload = { ok: true, rowsInMemory: memTasks.length, requestsServed: reqSeq, trace };
    } else if (subPath === "/sandbox-api/tasks" && meth === "GET") {
      const st = url.searchParams.get("status");
      const rows = (st && st !== "all") ? memTasks.filter(r => r.status === st) : memTasks;
      payload = { ok: true, driver: "service_worker_sandbox", count: rows.length, rows, trace };
    } else if ((subPath === "/sandbox-api/tasks" || subPath === "/sandbox-api/tasks/create") && meth === "POST") {
      const bodyText = await event.request.text();
      const parsed = parseKvBody(bodyText);
      const nextId = memTasks.reduce((m, r) => Math.max(m, r.id), 0) + 1;
      const row = {
        id: nextId,
        title: String(parsed.title || "New Sandbox Task"),
        subsystem: String(parsed.subsystem || "Core"),
        status: String(parsed.status || "active"),
        priority: Number(parsed.priority || 2)
      };
      memTasks.push(row);
      status = 201;
      payload = { ok: true, inserted: row, count: memTasks.length, rows: memTasks, trace };
    } else if (subPath.startsWith("/sandbox-api/tasks/") && meth === "DELETE") {
      const id = Number(subPath.split("/").pop());
      const before = memTasks.length;
      memTasks = memTasks.filter(r => r.id !== id);
      payload = { ok: true, deleted: before - memTasks.length, rows: memTasks, trace };
    } else if (subPath === "/sandbox-api/reset") {
      memTasks = SEED_TASKS.map(r => Object.assign({}, r));
      payload = { ok: true, reset: true, rows: memTasks, trace };
    } else if (subPath === "/sandbox-api/node-plug" && meth === "POST") {
      const bodyText = await event.request.text();
      const parsed = parseKvBody(bodyText);
      const data = new TextEncoder().encode(String(parsed.input || "quartz"));
      const digest = await crypto.subtle.digest("SHA-256", data);
      const hex = Array.from(new Uint8Array(digest)).map(b => b.toString(16).padStart(2, "0")).join("");
      payload = { ok: true, sha256: hex, worker: "webcrypto-worker-fallback", trace };
    } else {
      status = 404;
      payload = { ok: false, error: "Route not matched: " + subPath, trace };
    }

    const bodyJson = JSON.stringify(payload, null, 2);
    if (mwSet.has("etag") && meth === "GET") {
      const etag = makeEtag(bodyJson);
      baseHeaders["etag"] = etag;
      if (hdrs.get("if-none-match") === etag) {
        trace.push("etag_shield:304_not_modified");
        baseHeaders["x-response-time"] = (performance.now() - t0).toFixed(2) + "ms";
        return new Response(null, { status: 304, headers: baseHeaders });
      }
      trace.push("etag_shield:" + etag);
    }
    baseHeaders["x-response-time"] = (performance.now() - t0).toFixed(2) + "ms";
    return new Response(bodyJson, { status, headers: baseHeaders });
  })());
});
