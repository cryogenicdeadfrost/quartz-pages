# quartz-pages

Live docs, component demos, and an interactive sandbox for [Quartz](https://github.com/cryogenicdeadfrost/quartz) (`v4.4.4.4`), written in OCaml.

Live site: https://cryogenicdeadfrost.github.io/quartz-pages/

## What's in here

- `/` — overview, interactive cluster preview, and multi-renderer output tabs (TUI, HTML, Markdown, Scene JSON)
- `/ocaml-for-web` — welcoming zero-ego OCaml 101 crash course for JS/TS/React devs + 3-file from-scratch walkthrough
- `/docs` — 20-chapter engineering handbook + live WCAG / APCA contrast checker + direct GitHub doc-edit links
- `/components` — UI components, palette swatches, WAI-ARIA tabs/accordion, error boundary, lazy loading, and `Ctrl+K` command palette
- `/charts-3d` — pure SVG charts, RK4 spring physics, and WebGL2 / WebGPU 3D scenes
- `/backend` — REST API & middleware tester (`GET`/`POST`/`PUT`/`DELETE`) + SQLite / IndexedDB `tasks` database
- `/adapters` — CI-verified `3.36 MB` `FROM scratch` micro-container, MirageOS TCP unikernel, HTML/TS translators, and NPM plugs
- `/playground` — starter templates and snippet browser
- `/contribute` — interactive pre-filled GitHub bug & doc-fix issue builder, contributing rules, and PR verification checklist

## Running locally

```bash
opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.4.4.4 -y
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

## Running in a tiny container or MirageOS unikernel

The compiled static Alpine/musl OCaml server strips down to `2.3 MB` (`3.36 MB` total `FROM scratch` image verified in Quartz CI) with zero Node.js, zero libc, and zero shell packages at runtime:

```bash
# Multi-stage static musl -> FROM scratch micro-container (CI-verified 3.36 MB)
docker build -t quartz-pages-tiny .
docker run --rm -p 8080:8080 quartz-pages-tiny

# Or configure the MirageOS 4 Solo5 TCP unikernel in mirage/
cd mirage && mirage configure -t hvt
```

When run with `serve`, `/sandbox-api/*` hits the native OCaml server (`Api_router`, SQLite WAL, and the Node worker). On static hosting, `public/sw.js` and `public/sandbox-client.js` handle those routes in the browser with IndexedDB so the demos still work without a live backend.

## License

MIT
