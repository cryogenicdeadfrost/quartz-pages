/* public/sw.js — IndexedDB-Persisted Service Worker Sandbox (Quartz v4.4.4.4)
   Intercepts /sandbox-api/* on static GitHub Pages with real CORS, token-bucket
   rate limiting (429), CSRF, Bearer auth (401), ETag 304, GET/POST/PUT/DELETE,
   and durable IndexedDB storage across worker restarts. */

const DB_NAME = "quartz_sandbox_v43";
const STORE_NAME = "tasks";

const SEED_TASKS = [
  { id: 1, title: "Verify WCAG AA + APCA luminance matrix", subsystem: "Contrast", status: "done", priority: 1 },
  { id: 2, title: "Benchmark HTTP/1.1 keep-alive pool", subsystem: "Server", status: "done", priority: 2 },
  { id: 3, title: "Test Node 22 node:sqlite bridge", subsystem: "Db_driver", status: "active", priority: 1 },
  { id: 4, title: "Wire IndexedDB Service Worker API router", subsystem: "Api_router", status: "active", priority: 2 },
  { id: 5, title: "Compile WebGPU WGSL torus pipeline", subsystem: "Scene3d", status: "queued", priority: 3 }
];

let reqSeq = 0;
let bucketTokens = 4;
let bucketLastRefill = Date.now();
const BUCKET_CAPACITY = 4;
const REFILL_PER_MS = 1 / 1250;

function openDb() {
  return new Promise((resolve, reject) => {
    const req = indexedDB.open(DB_NAME, 1);
    req.onupgradeneeded = () => {
      const db = req.result;
      if (!db.objectStoreNames.contains(STORE_NAME)) {
        db.createObjectStore(STORE_NAME, { keyPath: "id" });
      }
    };
    req.onsuccess = () => resolve(req.result);
    req.onerror = () => reject(req.error);
  });
}

async function readAllTasks() {
  try {
    const db = await openDb();
    const rows = await new Promise((resolve, reject) => {
      const tx = db.transaction(STORE_NAME, "readonly");
      const r = tx.objectStore(STORE_NAME).getAll();
      r.onsuccess = () => resolve(r.result || []);
      r.onerror = () => reject(r.error);
    });
    if (rows.length === 0) {
      await writeAllTasks(SEED_TASKS);
      return SEED_TASKS.map((x) => Object.assign({}, x));
    }
    return rows.sort((a, b) => a.priority - b.priority || a.id - b.id);
  } catch (_) {
    return SEED_TASKS.map((x) => Object.assign({}, x));
  }
}

async function writeAllTasks(rows) {
  try {
    const db = await openDb();
    await new Promise((resolve, reject) => {
      const tx = db.transaction(STORE_NAME, "readwrite");
      const st = tx.objectStore(STORE_NAME);
      st.clear();
      rows.forEach((row) => st.put(row));
      tx.oncomplete = () => resolve();
      tx.onerror = () => reject(tx.error);
    });
  } catch (_) {}
}

function takeRateToken() {
  const now = Date.now();
  const elapsed = Math.max(0, now - bucketLastRefill);
  bucketTokens = Math.min(BUCKET_CAPACITY, bucketTokens + elapsed * REFILL_PER_MS);
  bucketLastRefill = now;
  if (bucketTokens >= 1) {
    bucketTokens -= 1;
    return true;
  }
  return false;
}

function quickEtag(str) {
  let h = 2166136261;
  for (let i = 0; i < str.length; i++) {
    h ^= str.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return 'W/"q43-' + (h >>> 0).toString(16) + '"';
}

function parseBody(raw) {
  if (!raw) return {};
  try { return JSON.parse(raw); } catch (_) {}
  const out = {};
  new URLSearchParams(raw).forEach((v, k) => { out[k] = v; });
  return out;
}

self.addEventListener("install", (ev) => {
  ev.waitUntil(self.skipWaiting());
});

self.addEventListener("activate", (ev) => {
  ev.waitUntil(self.clients.claim());
});

self.addEventListener("fetch", (event) => {
  const url = new URL(event.request.url);
  if (!url.pathname.includes("/sandbox-api/")) return;

  event.respondWith((async () => {
    const t0 = performance.now();
    reqSeq += 1;
    const reqId = `sw_req_${String(reqSeq).padStart(5, "0")}`;
    const mwHeader = (event.request.headers.get("x-qp-mw") || "cors,etag").split(",").map((s) => s.trim());
    const hasMw = (name) => mwHeader.includes(name);
    const trace = ["request_id:" + reqId];

    const headers = new Headers({
      "content-type": "application/json",
      "x-request-id": reqId,
      "x-quartz-runtime": "static-sw-indexeddb-v4.4.4.4"
    });

    if (hasMw("cors")) {
      headers.set("access-control-allow-origin", "*");
      headers.set("access-control-allow-methods", "GET, POST, PUT, DELETE, OPTIONS");
      trace.push("cors:pass");
    }

    if (event.request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers });
    }

    if (hasMw("rate")) {
      if (!takeRateToken()) {
        trace.push("rate_cop:429_throttled");
        headers.set("retry-after", "2");
        headers.set("x-response-time-ms", (performance.now() - t0).toFixed(2));
        return new Response(
          JSON.stringify({ ok: false, status: 429, error: "Rate limit exceeded (4 req / 5s)", trace }, null, 2),
          { status: 429, headers }
        );
      }
      trace.push(`rate_cop:ok(${bucketTokens.toFixed(1)} left)`);
    }

    const meth = event.request.method.toUpperCase();
    const subPath = url.pathname.slice(url.pathname.indexOf("/sandbox-api/"));

    if (hasMw("csrf") && (meth === "POST" || meth === "PUT" || meth === "DELETE")) {
      const tok = event.request.headers.get("x-csrf-token");
      if (!tok || tok !== "quartz-demo-csrf") {
        trace.push("csrf_shield:403_blocked");
        return new Response(
          JSON.stringify({ ok: false, status: 403, error: "CSRF token missing or invalid", trace }, null, 2),
          { status: 403, headers }
        );
      }
      trace.push("csrf_shield:pass");
    }

    if (subPath === "/sandbox-api/admin/metrics") {
      const auth = event.request.headers.get("authorization") || "";
      if (!auth.startsWith("Bearer ")) {
        trace.push("bearer_guard:401_unauthorized");
        return new Response(
          JSON.stringify({ ok: false, status: 401, error: "Unauthorized: Bearer token required", trace }, null, 2),
          { status: 401, headers }
        );
      }
      trace.push("bearer_guard:pass");
    }

    let status = 200;
    let payload = {};
    let tasks = await readAllTasks();

    if (subPath === "/sandbox-api/health") {
      payload = { ok: true, runtime: "quartz-static-sw-v4.4.4.4", storage: "IndexedDB (persistent)", trace };
    } else if (subPath === "/sandbox-api/admin/metrics") {
      payload = { ok: true, rowsInIndexedDb: tasks.length, requestsServed: reqSeq, trace };
    } else if (subPath === "/sandbox-api/tasks" && meth === "GET") {
      const st = url.searchParams.get("status");
      const rows = (st && st !== "all") ? tasks.filter((r) => r.status === st) : tasks;
      payload = { ok: true, driver: "indexeddb_sw", count: rows.length, rows, trace };
    } else if (subPath === "/sandbox-api/tasks" && meth === "POST") {
      const parsed = parseBody(await event.request.text());
      const nextId = tasks.reduce((m, r) => Math.max(m, r.id), 0) + 1;
      const row = {
        id: nextId,
        title: String(parsed.title || "New Sandbox Task"),
        subsystem: String(parsed.subsystem || "Core"),
        status: String(parsed.status || "active"),
        priority: Number(parsed.priority || 2)
      };
      tasks.push(row);
      await writeAllTasks(tasks);
      status = 201;
      payload = { ok: true, driver: "indexeddb_sw", inserted: row, count: tasks.length, rows: tasks, trace };
    } else if (subPath.startsWith("/sandbox-api/tasks/") && meth === "PUT") {
      const id = Number(subPath.split("/").pop());
      const parsed = parseBody(await event.request.text());
      tasks = tasks.map((r) => (r.id === id ? Object.assign({}, r, { status: String(parsed.status || "done") }) : r));
      await writeAllTasks(tasks);
      payload = { ok: true, driver: "indexeddb_sw", updatedId: id, count: tasks.length, rows: tasks, trace };
    } else if (subPath.startsWith("/sandbox-api/tasks/") && meth === "DELETE") {
      const id = Number(subPath.split("/").pop());
      const before = tasks.length;
      tasks = tasks.filter((r) => r.id !== id);
      await writeAllTasks(tasks);
      payload = { ok: true, driver: "indexeddb_sw", deleted: before - tasks.length, count: tasks.length, rows: tasks, trace };
    } else if (subPath === "/sandbox-api/reset") {
      tasks = SEED_TASKS.map((r) => Object.assign({}, r));
      await writeAllTasks(tasks);
      payload = { ok: true, driver: "indexeddb_sw", reset: true, count: tasks.length, rows: tasks, trace };
    } else if (subPath === "/sandbox-api/node-plug" && meth === "POST") {
      const parsed = parseBody(await event.request.text());
      const data = new TextEncoder().encode(String(parsed.input || "quartz-v4.4.4.4"));
      const digest = await crypto.subtle.digest("SHA-256", data);
      const hex = Array.from(new Uint8Array(digest)).map((b) => b.toString(16).padStart(2, "0")).join("");
      payload = { ok: true, sha256: hex, worker: "webcrypto-sw-v4.4.4.4", trace };
    } else {
      status = 404;
      payload = { ok: false, error: "Route not matched: " + meth + " " + subPath, trace };
    }

    const bodyStr = JSON.stringify(payload, null, 2);
    if (hasMw("etag") && meth === "GET" && status === 200) {
      const et = quickEtag(bodyStr);
      headers.set("etag", et);
      if (event.request.headers.get("if-none-match") === et) {
        headers.set("x-response-time-ms", (performance.now() - t0).toFixed(2));
        return new Response(null, { status: 304, headers });
      }
    }

    headers.set("x-response-time-ms", (performance.now() - t0).toFixed(2));
    return new Response(bodyStr, { status, headers });
  })());
});
