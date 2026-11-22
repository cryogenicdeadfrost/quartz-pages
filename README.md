# quartz-pages

Live docs, component demos, and an interactive sandbox for [Quartz](https://github.com/cryogenicdeadfrost/quartz) (`v4.3.0`), written in OCaml.

Live site: https://cryogenicdeadfrost.github.io/quartz-pages/

## What's in here

- `/` — overview, interactive cluster preview, and multi-renderer output tabs (TUI, HTML, Markdown, Scene JSON)
- `/docs` — handbook chapters + live WCAG / APCA contrast checker
- `/components` — UI components, palette swatches, WAI-ARIA tabs/accordion, error boundary, lazy loading, and `Ctrl+K` command palette
- `/charts-3d` — pure SVG charts, RK4 spring physics, and WebGL2 / WebGPU 3D scenes
- `/backend` — REST API & middleware tester (`GET`/`POST`/`PUT`/`DELETE`) + SQLite / IndexedDB `tasks` database
- `/adapters` — HTML-to-OCaml and TypeScript `.d.ts`-to-OCaml translators, `esm.sh` widget mount, and Node worker call
- `/playground` — starter templates and snippet browser

## Running locally

```bash
opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.3.0 -y
opam exec -- dune build @all
opam exec -- dune runtest --force

# run the site locally on http://localhost:3000/
opam exec -- dune exec quartz_pages -- serve 3000
```

## Exporting static files

```bash
opam exec -- dune exec quartz_pages -- check
opam exec -- dune exec quartz_pages -- export dist_site --base-path /quartz-pages
```

When run with `serve`, `/sandbox-api/*` hits the native OCaml server (`Api_router`, SQLite WAL, and the Node worker). On static hosting, `public/sw.js` and `public/sandbox-client.js` handle those routes in the browser with IndexedDB so the demos still work without a live backend.

## License

MIT
