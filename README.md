# Quartz Showcase, Docs & Full-Stack Sandbox (`quartz-pages`)

Standalone documentation portal, component studio, multi-renderer code explorer, and interactive full-stack sandbox built strictly against the released [`quartz` v4.3.0](https://github.com/cryogenicdeadfrost/quartz/releases/tag/v4.3.0) OCaml framework (`git+https://github.com/cryogenicdeadfrost/quartz.git#v4.3.0`).

Deploys in two modes from the same OCaml codebase:
1. **Local Live Server (`serve`)**: Multi-threaded HTTP/1.1 + Keep-Alive + middleware stack (`request_id`, `cors`, `security_headers`, `req_timer`) + real SQLite WAL (`Db_driver.Node_sqlite` / `Embedded_wal`) + Node.js NDJSON worker IPC (`Npm_server_plug`).
2. **Static Online Bundle (`export`)**: Pre-rendered multi-page HTML/CSS + hashed JS runtime + `sitemap.xml` / `llms.txt` / `.nojekyll` + Service Worker (`public/sw.js`) intercepting `/sandbox-api/*` requests with real CORS, token-bucket rate limiting (`429`), CSRF checks, Bearer auth, and ETag `304`, paired with client-side SQLite WASM / `localStorage` WAL (`public/sandbox-client.js`).

## Pages & Capabilities

- `/` (`Page_home`) — Overview hero, live signal controls, multi-renderer workbench (`TUI`, `HTML`, `Markdown`, `Scene JSON`) compiled directly in OCaml, and CLI quickstart.
- `/docs` (`Page_docs`) — Architecture manual covering `quartz.core`, `quartz.browser`, `quartz.unix`, plus a live WCAG 2.1 + APCA perceptual contrast analyzer.
- `/components` (`Page_components`) — Headless WAI-ARIA tabs, accordion, alerts, stepper, progress meters, and sortable data tables.
- `/charts-3d` (`Page_graphics`) — Pure SVG charts (`area_chart`, `bar_chart`, `donut_ring`, `multi_line_chart`, `heatmap`, `radar_chart`, `candlestick_chart`), RK4 spring solver, and WebGPU WGSL / WebGL2 `Scene3d` meshes.
- `/backend` (`Page_backend`) — Live HTTP request runner, middleware toggles (rate limiter `429`, CORS, Bearer token guard, ETag `304`), interactive SQL runner (`tasks` table + migrations), and Postgres / SQLite / Redis RESP2 dialect output.
- `/adapters` (`Page_adapters`) — HTML-to-Quartz-OCaml translator, TypeScript `.d.ts`-to-external generator, `Npm_plug` browser ESM examples, and live `Npm_server_plug` SHA-256 worker call.
- `/playground` (`Page_playground`) — All 6 `Scaffolder` templates (`quartz create`) plus full multi-renderer inspection of every catalog snippet.

## Quickstart (Local)

```bash
# 1. Pin the released v4.3.0 version from GitHub
opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.3.0 -y

# 2. Build and run integration + WCAG/APCA + static build tests
opam exec -- dune build @all
opam exec -- dune runtest --force

# 3. Run the 6-stage Doctor / WCAG / Budget audit
opam exec -- dune exec quartz_pages -- check

# 4. Launch live local server on http://localhost:3000/
opam exec -- dune exec quartz_pages -- serve 3000
```

## Static Export & Online Deployment

### Default Subpath (`/<repo-name>/`)

```bash
opam exec -- dune exec quartz_pages -- export dist_site \
  --base-path /quartz-pages \
  --base-url https://cryogenicdeadfrost.github.io/quartz-pages
```

`.github/workflows/pages.yml` automates pinning `quartz#v4.3.0`, running `dune runtest`, auditing (`check`), exporting `dist_site`, and deploying via `actions/deploy-pages@v4`.

### Deploying Without Your Personal Username in the URL

- **Custom Domain (`CNAME`)**: Place your domain name (for example `quartz.yourdomain.dev`) inside `public/CNAME`, export with `--base-path ""` and `--base-url https://quartz.yourdomain.dev`, and point your DNS (`CNAME` or `A` records) to GitHub Pages.
- **GitHub Organization Site**: Push `quartz-pages` under a dedicated organization (e.g., `quartz-ocaml/quartz-ocaml.github.io`) with `--base-path ""` to serve cleanly at `https://quartz-ocaml.github.io/` without touching your personal `*.github.io` site.
- **Alternative Static Hosts**: Upload `dist_site/` built with `--base-path ""` directly to Cloudflare Pages (`*.pages.dev`), Netlify, or Vercel.
