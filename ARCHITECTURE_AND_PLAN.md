# Quartz Showcase & Docs (`quartz-pages`) — Complete Architecture & Implementation Plan

A standalone **Quartz (`v4.2.2`)** web application designed like [`react.dev`](https://react.dev) and [`ui.shadcn.com`](https://ui.shadcn.com) for OCaml: an interactive documentation portal, component playground, code snippet explorer, and live full-stack sandbox that deploys **100% statically to GitHub Pages** (`https://cryogenicdeadfrost.github.io/quartz-pages/`) **and** runs natively as a full-stack server (`dune exec quartz-pages -- serve 3000`).

---

## 1. The Core Problem & How We Solve It Honestly

A static GitHub Pages origin cannot run an OCaml binary on every incoming HTTP request. Rather than stripping away Quartz's backend, routing, middleware, APIs, database, and JS/Node adapters—or faking them with hardcoded mock strings—`quartz-pages` runs a **Dual-Runtime Architecture from one shared OCaml codebase**:

### Mode A — Native Full-Stack Mode (`quartz-pages serve 3000`)
Executes directly on `Quartz.Server` (`lib/runtime/unix/server/server.ml`):
- Multi-threaded HTTP/1.1 keep-alive + RFC 6455 WebSockets (`/__quartz_ws`) + Server-Sent Events (`/__quartz_sse`)
- Real `Quartz.Middleware` pipeline (`cors`, `rate_cop`, `csrf_shield`, `bearer_guard`, `etag_shield`, `req_timer`, `request_id`, `access_log`)
- Live SQLite / WAL database via `Quartz.Db_driver.Node_sqlite` + `Quartz.Sql`
- Real Node/Bun child-process worker via `Quartz.Npm_server_plug`
- Built-in JSON telemetry & inspector at `/__quartz/inspector`

### Mode B — Static GitHub Pages Mode (`quartz-pages export dist_site --base-path /quartz-pages`)
Pre-renders every page cleanly into static HTML + content-hashed CSS/JS while keeping routing, middleware, APIs, small DB queries, and JS adapters **genuinely executable in the browser**:

| Subsystem | How It Executes Live on Static GitHub Pages |
| :--- | :--- |
| **Multi-Page Routing & Deep Links** | Every route compiles to static `<route>.html` + `404.html` SPA recovery + `.nojekyll`. Client transitions patch `[data-q-root]` smoothly with `BASE_PATH`-aware URLs. |
| **APIs & Middleware Pipeline** | An in-browser **Service Worker (`sw.js`) + Sandbox Fetch Router** intercepts `/sandbox-api/*` requests locally on the visitor's machine, executes real middleware stages (token-bucket rate limiting, HMAC cookie signature checks, CSRF header validation, `X-Request-Id` generation, latency timing, `ETag` `304 Not Modified`), and returns authentic HTTP status codes (`200`, `201`, `304`, `401`, `403`, `429`) and response headers! |
| **Small Working SQL Database** | Hydrates `@sqlite.org/sqlite-wasm` (loaded lazily on demand via `Npm_plug` / `esm.sh`, backed cleanly by OPFS/`localStorage` WAL snapshot persistence when COOP/COEP headers are absent on GitHub Pages) so users run real `CREATE TABLE`, `INSERT`, `SELECT`, `UPDATE`, `DELETE` queries with parameterized `?` / `$1..$n` SQL inspection. |
| **Client JS Adapters (`Npm_plug`)** | Real ESM browser packages (`esm.sh`) mount inside `<quartz-plug>` islands (e.g., interactive Chart.js vs pure-SVG `Quartz.Charts`, KaTeX math, or `canvas-confetti`). |
| **Node Adapter & Codegen Tools** | Full `Quartz.Npm_server_plug` NDJSON stdio protocol inspector + live in-browser **HTML+Tailwind -> OCaml** (`Import_html` logic) and **TypeScript `.d.ts` -> Typed OCaml Plug** (`Import_dts` logic) translators, plus real Node worker execution when run locally in `serve` mode. |
| **Code Snippets & Multi-Renderer** | Every UI/backend snippet ships pre-compiled OCaml outputs across all 4 Quartz renderers (**DOM/HTML**, **Flexbox ANSI TUI**, **Markdown**, and **Canvas2D/Scene JSON**), plus live Signal-reactive state and prop editing on interactive components. |

---

## 2. Site Navigation & Feature Showcase (8 Core Sections)

Designed for zero clutter, clear progressive disclosure, and fast engineering workflows:

### 1. `/` — Hero Showcase & Live Multi-Renderer Split View
- **Interactive Hero Workbench:** One small OCaml counter + status card snippet with live interactive controls (`+1`, `-1`, theme/contrast toggle) and 4 instant output tabs:
  - **Live Browser UI** (interactive Signal-driven preview)
  - **OCaml Source** (clean, copyable snippet)
  - **Terminal TUI (`Quartz.Tui`)** (exact ANSI/ASCII flexbox box layout rendered by Quartz)
  - **Markdown & Scene JSON (`Custom_renderer`)**
- **Architecture Diagram & "Why Quartz"** cards explaining `quartz.core` (zero `Unix` deps) -> `unix` / `browser` / `edge` / `mirage` / `vercel`.
- **CLI Quickstart Bar:** Copyable `quartz create <template>` switcher (`minimal`, `fullstack-saas`, `static-blog`, `realtime-collab`, `webgl-3d`, `js-hybrid`).

### 2. `/docs` — Engineering Documentation & Interactive Snippets
Structured in approachable chapters (modeled after `react.dev/learn`), with **Try-It Live Cards** inline on every topic:
- **Getting Started & Project Structure:** `lib/core`, `lib/runtime`, `lib/adapters`, `quartz.opam`.
- **Reactivity (`Signal`, `Resource`, Undo/Redo):** Derived memos, `Signal.batch`, optimistic async mutations with automatic rollback.
- **Typed Routing (`Router` & `Router.Path` GADTs):** Dynamic `:id` params, GADT type-safe links (`/cluster/:region/:shard`), guards, loaders, `parallel_slot`, `modal_slot`.
- **Forms & Validation (`Form`):** Field signals, built-in validators (`required`, `email`, `min_length`, `pattern`), honeypot spam protection.
- **Styling, Spring Physics & Contrast (`Style`, `Contrast`):** OKLCH scales, WCAG 2.1 AA/AAA + APCA `Lc` live pair checker, RK4 spring curve `linear(...)` generator, FLIP transitions.
- **Data, SQL & Auth (`Sql`, `Db_driver`, `Store`, `Cookie`, `Crypto_util`):** PBKDF2-HMAC-SHA256, signed sessions, WAL snapshots, schema migrations.
- **Bridging JS/NPM (`Npm_plug`, `Npm_server_plug`, `Import_dts`, `Import_html`):** Official plug patterns.

### 3. `/components` — Interactive Component & WAI-ARIA Studio
A filterable showcase of **25+ Quartz components** (similar to `ui.shadcn.com`):
- **Core UI:** `btn`, `badge`, `contrast_badge`, `card`, `spotlight_card`, `stat_card`, `alert`, `code_block`, `avatar`, `skeleton`, `timeline`, `stepper`.
- **Headless WAI-ARIA Primitives:** `modal` (Tab focus trap + Esc dismiss), `drawer`, `accordion`, `tabs` (arrow-key roving tabindex), `menu`, `combobox`, `listbox`, `tooltip`, `switch_toggle`, `slider`, `command_palette`, `toast_rack`.
- **Data Views:** `data_table`, `kanban_board`.
- **Per-Component Inspector Panel:**
  - **Live Interactive Preview** (real keyboard navigation, state toggles, WCAG badge)
  - **Prop Tweaker** (change variant: `Primary` / `Success` / `Warning` / `Danger`, colors, labels)
  - **OCaml Snippet** (updates dynamically to match tweaked props + 1-click Copy)
  - **A11y & Luminance Report** (exact WCAG ratio + APCA `Lc` score computed by `Quartz.Contrast`)

### 4. `/charts-3d` — Pure-SVG Data Viz, RK4 Springs & 3D WebGPU/WebGL2 Lab
- **Charts Gallery (`Quartz.Charts`):** Interactive toggles across all 8 zero-JS SVG charts (`sparkline`, `area_chart`, `bar_chart`, `donut_ring`, `multi_line_chart`, `heatmap`, `radar_chart`, `candlestick_chart`) with switchable datasets.
- **RK4 Spring & Motion Lab:** Adjust `stiffness`, `damping`, `mass` -> live animated CSS `linear(...)` timing curve + SVG trajectory plot.
- **Interactive `Scene3d` Canvas:** Toggle 3D mesh (`Torus`, `Sphere`, `Box`, `Plane`), spin velocity, color, and renderer (`WebGPU` WGSL vs `WebGL2` GLSL) — inspecting both the live 60fps canvas and the serialized OCaml `Scene3d.to_json` descriptor.

### 5. `/backend` — Live API, Middleware, Routing & Small SQL Database Workbench
Everything backend/systems engineers care about, testable live right inside the page:
- **1. Live HTTP + Middleware Request Runner:**
  - Pick an endpoint:
    - `GET /sandbox-api/health`
    - `GET /sandbox-api/tasks`
    - `POST /sandbox-api/tasks` (JSON body editor)
    - `DELETE /sandbox-api/tasks/:id`
    - `GET /sandbox-api/admin/metrics` (requires Bearer / Cookie session)
  - Toggle active `Quartz.Middleware` stages: `cors`, `rate_cop` (set requests/sec burst limit — click rapidly to trigger real HTTP `429 Too Many Requests`!), `csrf_shield`, `bearer_guard`, `etag_shield` (`304 Not Modified`), `req_timer`, `request_id`.
  - Shows **Live Wire Trace**: Stage-by-stage middleware execution log + full HTTP Status, Headers, and JSON Response.
- **2. Small Working Relational Database (`Quartz.Sql` + SQLite WASM / IndexedDB WAL):**
  - Pre-seeded `projects`, `tasks`, and `audit_log` tables.
  - Run interactive parameterized queries or CRUD actions via the visual SQL Builder or SQL console.
  - Displays the **Dialect Compilation Comparison** side-by-side:
    - Input `Sql.q` OCaml AST
    - Compiled SQLite (`?` placeholders)
    - Compiled PostgreSQL (`$1..$n` placeholders)
    - Safe interpolated preview (`Sql.interpolate`)
    - Live persistent query result table!
- **3. Auth & Protocol Micro-Tools:**
  - Sign & verify HMAC-SHA256 session cookies (`Quartz.Cookie`) and hash/verify passwords via PBKDF2-HMAC-SHA256 (`Quartz.Crypto_util`).
  - Inspect WebSocket RFC 6455 frames and Redis RESP2 wire encoding live.

### 6. `/adapters` — JS/Node Ecosystem Bridges, Codegen & Cloud Targets
- **Client `Npm_plug` Live Mounts:** Demonstrates dynamic `esm.sh` Web Component / Vanilla / React island mounting inside `<quartz-plug>` without local `node_modules`.
- **HTML + Tailwind -> OCaml Translator (`Import_html`):** Paste any Tailwind/shadcn HTML snippet -> generates clean `Quartz.Dom` + `Style` + `Headless` OCaml code on the spot.
- **TypeScript `.d.ts` -> OCaml Plug Generator (`Import_dts`):** Paste a `.d.ts` interface -> generates a typed OCaml `Npm_plug.call_typed` / `Npm_plug.component` wrapper module.
- **Node Worker (`Npm_server_plug`) IPC Simulator & Live Mode:** Inspect request/response NDJSON stdio envelopes (`id`, `pkg`, `fn`, `args`), run live against `Node_sqlite` / `crypto` in `serve` mode, or execute inside an isolated browser Web Worker on GitHub Pages.
- **Multi-Cloud Export Matrix:** Inspect exact generated files for `GitHub Pages`, `Cloudflare Workers`, `Vercel Edge/Node/Native`, `Deno Deploy`, `Bun`, `Netlify Edge`, `Docker + Fly.io`, `Caddy`, and `MirageOS 4`.

### 7. `/templates` — Starter Gallery (`quartz create`)
Interactive cards for all 6 built-in templates (`minimal`, `fullstack-saas`, `static-blog`, `realtime-collab`, `webgl-3d`, `js-hybrid`) showing directory tree, `bin/main.ml` source, live feature checklist, and exact CLI commands.

### 8. `/playground` — Interactive OCaml & Quartz Snippet Explorer
Curated categorized library of 15+ runnable/inspectable snippets (Signals, GADT Routes, Forms, Middleware, SQL Queries, Headless Modal, 3D Shaders, Custom Renderers) with shareable URL parameters (`?snippet=...`), rendered previews, and multi-target inspection.

---

## 3. Standalone Repository Directory Structure

```text
quartz-pages/
├── .github/
│   └── workflows/
│       └── pages.yml                 # Pin quartz#v4.2.2 -> test -> check -> export -> GH Pages deploy
├── .gitignore
├── README.md
├── ARCHITECTURE_AND_PLAN.md
├── dune-project                      # (depends on ocaml >= 4.13, dune >= 3.0, quartz = 4.2.2)
├── quartz-pages.opam
├── lib/
│   ├── core/
│   │   ├── site_config.ml            # Base path resolution ("" local vs "/quartz-pages" GH Pages), nav metadata
│   │   ├── snippet_catalog.ml        # Typed repository of doc guides, code snippets, TUI/Markdown snapshots
│   │   ├── sandbox_schema.ml         # Shared SQL tables + Middleware presets + JSON codecs (Quartz.Sql)
│   │   └── dune
│   ├── ui/
│   │   ├── layout.ml                 # Top navbar, sidebar docs nav, footer, SEO meta, Service Worker register
│   │   ├── code_playground.ml        # Reusable tabbed snippet viewer (Preview / OCaml / TUI / HTML+CSS)
│   │   ├── component_studio.ml       # Props inspector + contrast audit badge cards
│   │   └── dune
│   └── pages/
│       ├── home_page.ml
│       ├── docs_page.ml
│       ├── components_page.ml
│       ├── charts_3d_page.ml
│       ├── backend_page.ml
│       ├── adapters_page.ml
│       ├── templates_page.ml
│       ├── playground_page.ml
│       └── dune
├── bin/
│   ├── main.ml                       # CLI: `serve [port]` (live server+DB) | `export <dir> [--base-path <p>]`
│   └── dune
├── public/
│   ├── sw.js                         # GitHub Pages Service Worker implementing real /sandbox-api/* routing & middleware
│   ├── sandbox-client.js             # Client companion: Service Worker bridge, SQLite WASM / WAL DB engine, live Translators
│   ├── favicon.svg
│   └── og-card.svg
└── test/
    ├── test_site.ml                  # Link audit, WCAG/APCA zero-warning check, SQL schema & route resolution tests
    └── dune
```

---

## 4. How the GitHub Pages Static Sandbox Works Under the Hood

### 4.1 Static vs. Live API Parity
1. At build time (`export dist_site --base-path /quartz-pages`):
   - Quartz renders all 8 routes cleanly into `dist_site/*.html`, `dist_site/404.html`, `dist_site/.nojekyll`, `dist_site/sitemap.xml`, `dist_site/robots.txt`, and `dist_site/llms.txt`.
   - Quartz also emits `dist_site/api/catalog.json` (generated directly from `Snippet_catalog` and `Quartz.Scaffolder.available_templates`) and `dist_site/api/seed.json` (generated from `Sandbox_schema`).
   - Copies `public/sw.js` and `public/sandbox-client.js` into `dist_site/`.
2. In the visitor's browser on GitHub Pages:
   - `sandbox-client.js` registers `./sw.js` (scoped cleanly under `/quartz-pages/`). If a browser blocks Service Workers (e.g., private browsing), `sandbox-client.js` transparently routes `/sandbox-api/*` through the same JS Middleware & SQL engine in-memory with zero errors!
   - **Small Working DB:** Uses `@sqlite.org/sqlite-wasm` (loaded on-demand via `esm.sh` when `/backend` is opened) synced to `localStorage` / IndexedDB snapshots, with an immediate built-in pure-JS relational engine fallback so queries work offline or behind strict CSP/ad-blockers too.
   - **Middleware Execution:** Executes the exact same middleware chain semantics as `Quartz.Middleware`: CORS header injection, per-IP token bucket (`rate_cop`), CSRF token validation, HMAC-SHA256 cookie verification (using WebCrypto `crypto.subtle`), `X-Request-Id`, `ETag` hashing + `304`, and `req_timer`.

### 4.2 Base-Path Discipline for GitHub Pages Project URLs
Because `https://cryogenicdeadfrost.github.io/quartz-pages/` is served from `/quartz-pages/`, root-relative `/docs` links would 404 on the domain root.
- **Every internal link, stylesheet link, runtime script src, and Service Worker path goes through `Site_config.href`**, which prepends `~base_path` (`"/quartz-pages"` for GH Pages export, `""` for local `serve` or a custom domain).
- Static HTML files use `<base>` or consistent `Site_config.href` paths tested explicitly in `test/test_site.ml`.

---

## 5. Phased Implementation Plan

### Phase 1 — Repository Setup & Core Infrastructure
- Initialize `quartz-pages` (`dune-project`, `.gitignore`, `.github/workflows/pages.yml`).
- Implement `Site_config`, `Sandbox_schema` (`Quartz.Sql` tables + seed data), and `Layout` with `BASE_PATH` resolution and 0-warning WCAG 2.1 AA + APCA Lc color tokens.
- Verify `dune exec quartz-pages -- serve 3000` and `dune exec quartz-pages -- export dist_site --base-path /quartz-pages`.

### Phase 2 — Documentation Engine, Snippet Catalog & Multi-Renderer UI
- Build `Snippet_catalog` holding runnable OCaml snippets + pre-compiled TUI, Markdown, and Canvas2D representations generated **live by `Quartz.Tui` and `Quartz.Custom_renderer` at build/startup time** (never hardcoded strings!).
- Build `/`, `/docs`, `/templates`, and `/playground`.

### Phase 3 — Interactive Component Studio & Graphics/3D Lab
- Build `/components` with live interactive previews + prop controls + real-time `Quartz.Contrast` audit readouts for all UI and Headless WAI-ARIA primitives.
- Build `/charts-3d` with all 8 SVG charts, RK4 spring curve plotter, and interactive WebGPU/WebGL2 `Scene3d` studio.

### Phase 4 — Live Backend Workbench, Small DB & JS/Node Adapters
- Implement `/backend` backed by real `Quartz.Server` API routes + `Db_driver` in `serve` mode, and `public/sw.js` + `public/sandbox-client.js` (Middleware pipeline + SQLite WASM / WAL DB + WebCrypto) for static GitHub Pages mode.
- Implement `/adapters` with live `Npm_plug` ESM widgets, interactive HTML->OCaml and `.d.ts`->OCaml translators, and NDJSON worker inspector.

### Phase 5 — Automated Quality Gates & GitHub Pages Launch
- Add `test/test_site.ml`: runs `Vite.run_vite_check`, verifies zero broken links across all 8 routes, verifies zero WCAG/APCA violations, tests SQL migrations/queries, and tests static bundle output.
- Push to `github.com/cryogenicdeadfrost/quartz-pages`, verify GitHub Actions deployment to `https://cryogenicdeadfrost.github.io/quartz-pages/`, and link the live website back in `quartz/README.md` and repository metadata.
