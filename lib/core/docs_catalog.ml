(* lib/core/docs_catalog.ml — Deep 12-Chapter Engineering Handbook for Quartz v4.3.0
   Structured like Nuxt / NestJS / SolidJS docs: categories, prose, API tables,
   runnable OCaml examples, and semantic callouts. Exported to api/docs.json. *)

open Quartz

type api_row = {
  symbol : string;
  signature : string;
  desc : string;
}

type callout = {
  kind : string; (* "tip" | "note" | "important" *)
  title : string;
  body : string;
}

type doc_section = {
  heading : string;
  anchor : string;
  paragraphs : string list;
  code_title : string option;
  code_lang : string;
  code : string option;
  api_rows : api_row list;
  callout : callout option;
}

type doc_chapter = {
  id : string;
  category : string;
  title : string;
  badge_txt : string;
  lead : string;
  sections : doc_section list;
}

let chapters : doc_chapter list = [
  {
    id = "introduction";
    category = "Getting Started";
    title = "Introduction & Architecture";
    badge_txt = "quartz.core";
    lead = "Quartz splits pure application logic from target runtimes so one OCaml codebase serves native HTTP/1.1 sockets, serverless edge workers, MirageOS unikernels, and static GitHub Pages.";
    sections = [
      {
        heading = "One Core, Many Targets";
        anchor = "one-core";
        paragraphs = [
          "Everything under lib/core/ depends exclusively on the OCaml standard library. Signals, Promises, HTML/CSS compilation, WCAG/APCA contrast math, GADT routing, cryptographic hashing, and SQL query compilation have zero Unix, C, or thread dependencies.";
          "Target packages under lib/runtime/ plug into abstract module interfaces (Io.CLOCK, Io.STORAGE, Io.PUBSUB, Io.PLUG_TRANSPORT) so switching from local Unix sockets to Cloudflare Workers or static SSG requires no rewrite of views or business logic.";
        ];
        code_title = Some "lib/facade/quartz.ml — unified entry point";
        code_lang = "ocaml";
        code = Some
{|open Quartz

(* Pure core runs identically on Unix, Edge, MirageOS, and SSG *)
let count = use_signal 0
let doubled = use_memo (fun () -> !~count * 2)

let page _params =
  div ~style:Style.[ p 24; flex_col; gap 12 ] [
    h1 [ text "Quartz Control Plane" ];
    rx (fun () -> p [ textf "Count: %d (2x = %d)" !~count !~doubled ]);
    btn ~variant:Primary ~on_click:(fun () -> Signal.update count succ) "+1";
  ]|};
        api_rows = [
          { symbol = "quartz.core"; signature = "Zero-Unix stdlib library"; desc = "Signals, Promises, DOM, Style, Contrast, Router, Middleware, SQL, TUI" };
          { symbol = "quartz.unix"; signature = "Multi-threaded runtime"; desc = "HTTP/1.1 keep-alive server, Fetch, Env, Db_driver, Vite bundler" };
          { symbol = "quartz.browser"; signature = "Client hydration chunk"; desc = "Keyed DOM patcher, Portals, Lazy IntersectionObserver, WebGPU/WebGL2" };
          { symbol = "quartz.edge"; signature = "WinterCG Fetch adapter"; desc = "Cloudflare Workers, Vercel Edge, Deno Deploy, Bun" };
        ];
        callout = Some {
          kind = "tip";
          title = "Zero Lock-In";
          body = "Opening Quartz gives ergonomic top-level shortcuts while every underlying module (Quartz.Signal, Quartz.Router, Quartz.Sql, Quartz.Api_router) stays directly accessible.";
        };
      };
      {
        heading = "Package & Directory Layout";
        anchor = "layout";
        paragraphs = [
          "When scaffolding a project with `quartz create`, keep pure domain schemas and UI views separate from your CLI entry point so unit tests run in milliseconds without touching sockets or disk.";
        ];
        code_title = Some "Recommended app layout";
        code_lang = "text";
        code = Some
{|my_app/
├── dune-project          # pins ocaml >= 4.13, dune >= 3.0, quartz >= 4.3.0
├── lib/
│   ├── core/             # pure schemas, state, SQL queries (no Unix deps)
│   ├── ui/               # shared layout shell, typography, reusable cards
│   └── pages/            # one module per route handler
├── public/               # static assets, theme.css, sw.js, favicon.svg
├── bin/main.ml           # serve / check / export CLI + Api_router wiring
└── test/test_app.ml      # route audit, <= 64 kB budget, WCAG & SQL tests|};
        api_rows = [];
        callout = None;
      };
    ];
  };
  {
    id = "installation";
    category = "Getting Started";
    title = "Installation & Scaffolding";
    badge_txt = "CLI";
    lead = "Pin Quartz v4.3.0 directly from GitHub with opam and scaffold a working app from 6 built-in templates in under 30 seconds.";
    sections = [
      {
        heading = "Pinning & Building";
        anchor = "pinning";
        paragraphs = [
          "Quartz has zero mandatory third-party opam dependencies beyond Dune and OCaml >= 4.13. Pin the release tag cleanly so CI and local switches stay deterministic.";
        ];
        code_title = Some "Terminal";
        code_lang = "bash";
        code = Some
{|opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.3.0 -y
opam exec -- dune exec quartz -- templates
opam exec -- dune exec quartz -- create fullstack-saas ./my-app
cd my-app && opam exec -- dune build @all && opam exec -- dune runtest|};
        api_rows = [
          { symbol = "quartz templates"; signature = "CLI command"; desc = "Lists all 6 starter project templates and their stacks" };
          { symbol = "quartz create <tpl> <dir>"; signature = "CLI command"; desc = "Generates dune-project, lib/, bin/, public/, and tests" };
          { symbol = "quartz check"; signature = "6-stage auditor"; desc = "Verifies links, <= 64 kB budget, WCAG 2.1, APCA, APIs, and loopback port" };
          { symbol = "quartz build"; signature = "Static bundler"; desc = "Minifies CSS/JS, hashes assets, emits sitemap.xml, llms.txt, .nojekyll" };
        ];
        callout = Some {
          kind = "note";
          title = "Node 22 Optional";
          body = "Pure OCaml Embedded WAL storage works everywhere with zero external tools. Installing Node.js 22+ unlocks native `node:sqlite`, `pg`, and `Npm_server_plug` workers automatically.";
        };
      };
    ];
  };
  {
    id = "signals";
    category = "Core & Reactivity";
    title = "Signals, Memos & Context";
    badge_txt = "Signal";
    lead = "Fine-grained dependency tracking inspired by SolidJS. Reads subscribe automatically, writes notify only affected observers, and Context eliminates prop drilling.";
    sections = [
      {
        heading = "Reactive Primitives & Cleanup";
        anchor = "reactive-primitives";
        paragraphs = [
          "Signals store typed values with customizable equality checks. Derived memos (`use_memo`) and collection combinators (`Signal.map`, `filter`, `reduce`, `group_by`) recompute lazily when upstream signals change.";
          "Register teardown callbacks inside effects using `on_cleanup` so timers, sockets, or subscriptions dispose cleanly before the next run or on unmount.";
        ];
        code_title = Some "Signals, collections, persistence & Context";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let items = use_signal [ ("core", 12); ("ui", 28); ("sql", 19) ]
let total = Signal.reduce (fun acc (_, n) -> acc + n) 0 items
let by_bucket = Signal.group_by (fun (k, _) -> k) items

let theme_ctx = create_context "indigo"

let _handle =
  use_effect (fun () ->
    let cur = !~total in
    on_cleanup (fun () -> Printf.printf "Disposed effect for %d\n" cur))

let rendered =
  provide_context theme_ctx "sea-green" (fun () ->
    let active_theme = use_context theme_ctx in
    span [ text ("Theme: " ^ active_theme) ])|};
        api_rows = [
          { symbol = "use_signal / use_state"; signature = "'a -> 'a Signal.t"; desc = "Create a reactive signal cell (or value + setter tuple)" };
          { symbol = "use_memo"; signature = "(unit -> 'a) -> 'a Signal.computed"; desc = "Cached derived signal recomputed only on dependency change" };
          { symbol = "use_effect / on_cleanup"; signature = "(unit -> unit) -> effect_handle"; desc = "Run side effects with automatic pre-rerun & unmount cleanup" };
          { symbol = "Signal.filter / reduce / group_by"; signature = "Reactive collection ops"; desc = "Solid-style derived list filtering, folding, and ES2024 groupBy" };
          { symbol = "create_context / provide_context / use_context"; signature = "Scoped dynamic context"; desc = "Pass theme, auth, or locale down any component tree safely" };
          { symbol = "use_persisted"; signature = "~key ~encode ~decode ~load ~save"; desc = "Auto-syncs signal updates with storage or browser localStorage" };
        ];
        callout = Some {
          kind = "important";
          title = "Batching Multi-Signal Updates";
          body = "Wrap multi-signal mutations in `batch (fun () -> ...)` so downstream memos and DOM renderers flush once instead of once per write.";
        };
      };
    ];
  };
  {
    id = "promises";
    category = "Core & Reactivity";
    title = "Promises, Abort, Timers & Scope";
    badge_txt = "ES2025/2026";
    lead = "First-class JS-style async primitives in pure OCaml: deferred Promises with let* syntax, AbortController cancellation, debounce/throttle timers, and LIFO resource scopes.";
    sections = [
      {
        heading = "Deferred Promises & Combinators";
        anchor = "promise-combinators";
        paragraphs = [
          "Quartz.Promise implements ES2024 `with_resolvers` and ES2025 `try_` alongside `all`, `race`, `any`, and `all_settled`. Binding with `let*` and `let+` gives clean async/await ergonomics.";
        ];
        code_title = Some "Async composition with cancellation & LIFO Scope";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let load_profile () =
  let open Promise in
  let* user = try_ (fun () -> "ada@ocaml.org") in
  let+ perms = resolve [ "read"; "deploy" ] in
  (user, perms)

let ctrl = Abort.create_controller ()
let timeout_sig = Abort.timeout ~ms:3000 ()
let combined = Abort.any [ Abort.signal ctrl; timeout_sig ]

let () =
  Scope.with_scope (fun sc ->
    let tid = Timers.set_interval ~ms:1000 (fun () -> ()) in
    Scope.defer sc (fun () -> Timers.clear_timer tid))|};
        api_rows = [
          { symbol = "Promise.with_resolvers"; signature = "unit -> 'a resolver"; desc = "ES2024 deferred handle returning { promise; resolve; reject }" };
          { symbol = "Promise.try_"; signature = "(unit -> 'a) -> 'a Promise.t"; desc = "ES2025 safe sync/exception lift into a settled Promise" };
          { symbol = "Promise.all / race / any / all_settled"; signature = "'a t list -> ..."; desc = "Parallel combinators with AggregateError & settled status" };
          { symbol = "Abort.create_controller / timeout / any"; signature = "Cancellation primitives"; desc = "Cancels Fetch calls and async pipelines cleanly without leaks" };
          { symbol = "Timers.debounce / throttle"; signature = "~ms:int -> ('a -> unit) -> 'a -> unit"; desc = "Rate-limits search inputs, scroll handlers, and resize callbacks" };
          { symbol = "Scope.with_scope / defer"; signature = "ES2026 DisposableStack"; desc = "Guarantees LIFO resource teardown even when exceptions occur" };
        ];
        callout = None;
      };
    ];
  };
  {
    id = "dom-primitives";
    category = "Core & Reactivity";
    title = "DOM, Portals, Error Boundaries & Refs";
    badge_txt = "Quartz.Dom";
    lead = "Declarative HTML5/SVG nodes with keyed list reconciliation, subtree crash isolation, DOM portals for overlays, IntersectionObserver lazy loading, and CSS selector querying.";
    sections = [
      {
        heading = "Resilient Subtrees & Overlays";
        anchor = "resilient-subtrees";
        paragraphs = [
          "`error_boundary` catches exceptions raised during subtree rendering and displays a scoped fallback instead of breaking the page.";
          "`portal ~target:\"body\"` mounts modals, drawers, and `Ctrl+K` command palettes outside clipping `overflow: hidden` parents. `lazy_load` wraps heavy subtrees in `<template data-q-lazy-tpl>` hydrated on scroll by `IntersectionObserver`.";
        ];
        code_title = Some "Error boundaries, portals, lazy load & query_selector";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let view items =
  let input_ref = use_ref ~id:"search-box" () in
  div [
    attach_ref input_ref (input ~placeholder:"Search docs..." ());
    error_boundary
      ~fallback:(fun err -> alert ~variant:Danger ~title:"Widget Error" err)
      (fun () ->
        for_each ~key:fst ~items:(fun () -> items) (fun (id, label) ->
          div ~attrs:[ Dom.attr "data-item" id ] [ text label ]));
    lazy_load
      ~fallback:(fun () -> span [ text "Loading chart..." ])
      (fun () -> area_chart [ 10.0; 24.0; 42.0; 65.0 ]);
    portal ~target:"body" [ div ~class_:"overlay-root" [] ];
  ]

(* Query virtual/SSR DOM trees directly in OCaml tests *)
let found = query_selector "#search-box" (view [ ("1", "Core") ])|};
        api_rows = [
          { symbol = "for_each"; signature = "~key ~items render -> node"; desc = "Keyed reactive list renderer emitting stable data-q-key markers" };
          { symbol = "error_boundary"; signature = "~fallback:(string -> node) -> (unit -> node) -> node"; desc = "Isolates render exceptions per component subtree" };
          { symbol = "portal"; signature = "?target:string -> node list -> node"; desc = "Teleports modals, toasts, and command palettes into target DOM node" };
          { symbol = "lazy_load"; signature = "?root_margin ~fallback render -> node"; desc = "Defers subtree hydration until visible via IntersectionObserver" };
          { symbol = "query_selector / query_selector_all"; signature = "string -> node -> node option / list"; desc = "Supports #id, .class, tag, [attr=val], and descendant selectors" };
        ];
        callout = Some {
          kind = "tip";
          title = "Testable Without a Browser";
          body = "`Dom.query_selector` and `Dom.diagnose` run natively in OCaml tests in under 1 ms, letting you assert DOM structure, ARIA roles, and contrast ratios in `dune runtest`.";
        };
      };
    ];
  };
  {
    id = "styling-contrast";
    category = "Core & Reactivity";
    title = "Styling, OKLCH & WCAG/APCA Contrast";
    badge_txt = "Style + Contrast";
    lead = "Type-safe atomic CSS compiler paired with build-time WCAG 2.1 and APCA perceptual luminance auditing so illegible color combinations fail checks before shipping.";
    sections = [
      {
        heading = "Automatic Ink Selection & Build Audits";
        anchor = "contrast-math";
        paragraphs = [
          "Every `Style.color` supports Hex, RGB/RGBA, OKLCH, and CSS custom properties. `Contrast.pick_ink` selects dark or light ink automatically for any surface color, while `Dom.diagnose` evaluates every foreground/background pair across your routes during `quartz check`.";
        ];
        code_title = Some "Computing live WCAG & APCA scores in OCaml";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let surface = `Hex "#14b8a6" (* Sea-Green *)
let ink = Contrast.pick_ink surface
let ratio = Contrast.contrast_ratio ink surface
let apca = Contrast.apca_lc ~fg:ink ~bg:surface
let ok_aa = Contrast.passes_aa ink surface

(* RK4 Spring solver emitting native CSS linear(...) curves *)
let spring_css, settled_ms =
  Style.spring_solve ~stiffness:210.0 ~damping:22.0 ~mass:1.0 ()|};
        api_rows = [
          { symbol = "Contrast.contrast_ratio"; signature = "color -> color -> float"; desc = "Exact WCAG 2.1 relative luminance ratio (1.0 to 21.0)" };
          { symbol = "Contrast.apca_lc"; signature = "~fg:color -> ~bg:color -> float"; desc = "APCA perceptual lightness contrast (Lc) for modern dark/light UIs" };
          { symbol = "Contrast.pick_ink"; signature = "?light ?dark -> color -> color"; desc = "Chooses optimal high-contrast text color for any background" };
          { symbol = "Style.spring_solve"; signature = "~stiffness ~damping ~mass -> string * int"; desc = "Numerically integrates RK4 spring physics into CSS linear(...)" };
        ];
        callout = None;
      };
    ];
  };
  {
    id = "routing";
    category = "Backend & Data";
    title = "GADT Routing & Subpath Base Paths";
    badge_txt = "Quartz.Router";
    lead = "Combine expressive string patterns with compile-time GADT routes, guards, layouts, redirects, and native base-path support for GitHub Pages and reverse proxies.";
    sections = [
      {
        heading = "Type-Safe Paths & Native Base Path";
        anchor = "base-path";
        paragraphs = [
          "Call `Router.set_base_path \"/my-repo\"` once during export or startup. `Router.navigate`, `Router.resolve`, `Router.link`, and `Router.audit_routes` automatically strip incoming prefixes and prepend them on generated links—no duplicate route tables required.";
          "`Router.with_path` uses `Fun.protect` to restore the previous path and query parameters after scoped SSR renders.";
        ];
        code_title = Some "GADT routes + base-path deployment";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let () = Router.set_base_path "/quartz-pages"

let routes = [
  route ~title:"Home" "/" home_view;
  route ~title:"Doc Page" "/docs/:slug" doc_view;
  gadt_route ~title:"Shard"
    Router.Path.(s "cluster" @@ str @@ int nil)
    (fun region shard_id ->
      div [ textf "Region %s · Shard #%d" region shard_id ]);
]

(* Link resolves cleanly to "/quartz-pages/docs/routing" *)
let docs_href = Router.href "/docs/routing"|};
        api_rows = [
          { symbol = "Router.set_base_path / href"; signature = "string -> unit / string"; desc = "Native subpath mounting for project sites and proxies" };
          { symbol = "Router.gadt_route"; signature = "('fn, node) Path.t -> 'fn -> route_def"; desc = "Compile-time verified typed URL segments (str, int, bool)" };
          { symbol = "Router.with_path"; signature = "string -> (unit -> 'a) -> 'a"; desc = "Scoped path override that restores prior active_path cleanly" };
          { symbol = "Router.audit_routes"; signature = "route_def list -> string list -> ..."; desc = "Crawls every route to detect dead or broken internal links" };
        ];
        callout = None;
      };
    ];
  };
  {
    id = "api-router";
    category = "Backend & Data";
    title = "Express Api_router, Middleware & Fetch";
    badge_txt = "Server + Net";
    lead = "Mount full REST sub-routers (GET/POST/PUT/PATCH/DELETE/OPTIONS) with :param extraction, centralized error handling, /healthz probes, dev proxy, and outbound Fetch.";
    sections = [
      {
        heading = "Composable REST Sub-Routers";
        anchor = "express-api";
        paragraphs = [
          "Build modular API groups with `Api_router.create ()`, attach route-scoped middleware (auth, rate limiting, CSRF, error boundaries), and mount them cleanly under versioned prefixes.";
          "Servers include automatic `/healthz` and `/readyz` endpoints, `SIGTERM`/`SIGINT` graceful drain hooks (`on_shutdown`), and Vite-style `~proxy` rules backed by Quartz's outbound `Fetch` client.";
        ];
        code_title = Some "Mounted Api_router + Fetch + Dev Proxy";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let tasks_api = Api_router.create ()

let () =
  Api_router.use tasks_api (Middleware.error_handler ());
  Api_router.get tasks_api "/:id" (fun params _req ->
    let id = Option.value ~default:"" (List.assoc_opt "id" params) in
    Middleware.json_res (Json.obj [ ("id", Json.string id) ]));
  Api_router.put tasks_api "/:id" (fun params req ->
    let id = Option.value ~default:"" (List.assoc_opt "id" params) in
    Middleware.created (Json.obj [ ("updated", Json.string id); ("body", Json.string req.body) ]));
  Api_router.delete tasks_api "/:id" (fun _ _ -> Middleware.no_content ());

  mount_router ~prefix:"/api/v1/tasks" tasks_api;
  on_shutdown (fun () -> print_endline "Drained cleanly");
  run_browser ~port:3000 ~proxy:[ ("/upstream", "http://127.0.0.1:4000") ] app|};
        api_rows = [
          { symbol = "Api_router.get/post/put/patch/delete"; signature = "?middlewares -> router -> string -> handler"; desc = "Full HTTP verb routing with :param extraction" };
          { symbol = "mount_router"; signature = "?middlewares ~prefix:string -> router -> unit"; desc = "Mounts sub-routers with inherited middleware stacks" };
          { symbol = "Middleware.error_handler"; signature = "?include_trace:bool -> unit -> Middleware.t"; desc = "Catches uncaught exceptions and formats 500 JSON responses" };
          { symbol = "Fetch.request / get / post_json"; signature = "?meth ?headers ?body ?abort -> string -> result"; desc = "Outbound HTTP/HTTPS client honoring AbortController timeouts" };
          { symbol = "/healthz & /readyz"; signature = "Built-in probes"; desc = "Container liveness & customizable readiness checks (`set_readiness_check`)" };
        ];
        callout = Some {
          kind = "note";
          title = "Immutable Asset Caching";
          body = "Static files served under `/assets/*` automatically receive `Cache-Control: public, max-age=31536000, immutable` for instant repeat visits.";
        };
      };
    ];
  };
  {
    id = "sql-databases";
    category = "Backend & Data";
    title = "Parameterized SQL & Database Drivers";
    badge_txt = "Sql + Db_driver";
    lead = "Write injection-safe queries once with ? placeholders, generate DDL migrations, and run against Node 22 node:sqlite, PostgreSQL, Turso LibSQL Hrana, Redis RESP2, or Embedded WAL.";
    sections = [
      {
        heading = "Dialect Compilation & Migrations";
        anchor = "sql-dialects";
        paragraphs = [
          "`Quartz.Sql` parses parameter placeholders and rewrites them cleanly for SQLite/MySQL (`?`) or PostgreSQL (`$1, $2, ...`). `Db_driver.migrate` tracks schema versions idempotently on startup.";
        ];
        code_title = Some "Migrations and typed parameterized queries";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let db = Db_driver.connect (Db_driver.Node_sqlite "production.db")

let () =
  ignore (Db_driver.migrate db [
    (1, "init_tasks",
     "CREATE TABLE IF NOT EXISTS tasks (id INTEGER PRIMARY KEY, title TEXT NOT NULL, status TEXT NOT NULL);");
  ]);
  ignore (Db_driver.exec db
    (Sql.q "INSERT INTO tasks (title, status) VALUES (?, ?)"
      [ Sql.Text "Ship v4.3.0"; Sql.Text "done" ]))

let active () =
  Db_driver.query db
    (Sql.q "SELECT id, title FROM tasks WHERE status = ?" [ Sql.Text "active" ])|};
        api_rows = [
          { symbol = "Sql.q / Sql.compile"; signature = "dialect -> query -> string * value list"; desc = "Rewrites ? placeholders into Postgres $1..$n safely" };
          { symbol = "Db_driver.Node_sqlite"; signature = "string -> backend"; desc = "Real SQLite3 via Node 22 `node:sqlite` or `better-sqlite3`" };
          { symbol = "Db_driver.Postgres_node"; signature = "string -> backend"; desc = "PostgreSQL / Neon / Supabase connection pooling via `pg`" };
          { symbol = "Db_driver.Libsql_http"; signature = "{ url; auth_token }"; desc = "Turso / LibSQL / Cloudflare D1 Hrana v2 HTTP pipeline" };
          { symbol = "Db_driver.Embedded_wal"; signature = "string -> backend"; desc = "Zero-dependency crash-safe pure OCaml WAL relational engine" };
        ];
        callout = None;
      };
    ];
  };
  {
    id = "es-std-env";
    category = "Backend & Data";
    title = "ES2025/2026 Stdlib, Url, Temporal & Env";
    badge_txt = "Es_std + Env";
    lead = "Everyday web utilities in pure OCaml: RFC URL/SearchParams, lazy Seq Iter helpers, Set math, RegExp.escape, Temporal dates/durations, typed EventEmitter, Path, and .env loading.";
    sections = [
      {
        heading = "Zero-Bloat Standard Utilities";
        anchor = "es-std";
        paragraphs = [
          "Avoid ad-hoc string splitting for URLs, dates, and configuration. `Env.load` reads `.env` and `.env.local` while `Env.public_vars` strictly filters `PUBLIC_` / `QUARTZ_PUBLIC_` / `VITE_` prefixes so server secrets never leak to client bundles.";
        ];
        code_title = Some "Url, Iter, Temporal, Emitter & Env";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let u = Result.get_ok (Url.parse "https://api.example.com/v1/items?tag=ocaml&tag=fast")
let tags = Search_params.get_all "tag" u.query

let top2 =
  Iter.of_list [ 1; 2; 3; 4; 5; 6 ]
  |> Iter.filter (fun n -> n mod 2 = 0)
  |> Iter.map (fun n -> n * 10)
  |> Iter.take 2
  |> Iter.to_list

let release_day = Result.get_ok (Temporal.Plain_date.of_iso "2026-11-24")
let next_sprint = Temporal.Plain_date.add_days release_day 14

let () =
  ignore (Env.load ());
  let port = Env.int ~default:3000 "PORT" in
  Printf.printf "Listening on %d (%s)\n" port (Temporal.Plain_date.to_iso next_sprint)|};
        api_rows = [
          { symbol = "Url / Search_params"; signature = "parse, resolve, get_all, to_string"; desc = "RFC URL resolution and multi-value query manipulation" };
          { symbol = "Iter"; signature = "Seq-backed lazy pipeline"; desc = "ES2025 zero-allocation map, filter, take, drop, chunk, zip, group_by" };
          { symbol = "Set_ops & Regex_util.escape"; signature = "ES2025 Set & RegExp"; desc = "union, intersection, difference, symmetric_difference, safe escaping" };
          { symbol = "Temporal"; signature = "Duration, Instant, Plain_date"; desc = "ES2026 timezone-safe date/duration arithmetic and ISO formatting" };
          { symbol = "Env.load / require / public_vars"; signature = ".env & .env.local loader"; desc = "Typed env parsing with strict server vs client prefix isolation" };
        ];
        callout = None;
      };
    ];
  };
  {
    id = "npm-plugs";
    category = "Tooling & Deployment";
    title = "Universal JS & Node Plugs";
    badge_txt = "Npm_plug";
    lead = "Use any npm browser library via native ESM (`esm.sh`) or call server-side Node/Bun packages over a persistent NDJSON stdio worker—without hand-porting libraries to OCaml.";
    sections = [
      {
        heading = "Client ESM Islands & Server NDJSON Workers";
        anchor = "plug-bridge";
        paragraphs = [
          "`Npm_plug.component` mounts Vanilla, React, or Web Component packages declaratively into `<quartz-plug>` islands with typed JSON props and SSR fallbacks.";
          "`Npm_server_plug` spawns a persistent Node/Bun worker speaking line-delimited JSON over stdio so you can invoke `crypto`, `stripe`, `sharp`, or `zod` directly from OCaml.";
        ];
        code_title = Some "Client ESM mount + Server worker + .d.ts codegen";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let chart_island =
  Npm_plug.component ~pkg:"chart.js" ~version:"4.4.1"
    ~export_name:"Chart" ~framework:`Vanilla
    ~props:[ ("type", Json.string "line") ] ()

let sha256_via_node input =
  Npm_server_plug.eval_js
    ~expr_fn:"(s, req) => req('crypto').createHash('sha256').update(String(s)).digest('hex')"
    ~args_json:(Json.to_string (Json.string input))|};
        api_rows = [
          { symbol = "Npm_plug.component"; signature = "~pkg ~version ~export_name ~framework"; desc = "Declarative client-side ESM package mount with SSR fallback" };
          { symbol = "Npm_server_plug.eval_js"; signature = "~expr_fn ~args_json -> result"; desc = "Synchronous NDJSON RPC call into persistent Node/Bun worker" };
          { symbol = "Import_dts.generate_ocaml_plug"; signature = "~pkg:string -> string -> string"; desc = "Generates typed OCaml wrappers from TypeScript .d.ts files" };
          { symbol = "Import_html.convert_html_to_ocaml"; signature = "string -> string"; desc = "Translates HTML + Tailwind classes into Quartz.Dom expressions" };
        ];
        callout = None;
      };
    ];
  };
  {
    id = "vite-deploy";
    category = "Tooling & Deployment";
    title = "Vite Bundler, Auditing & Multi-Cloud Deploy";
    badge_txt = "Vite + Deploy";
    lead = "Run a 6-stage accessibility/budget doctor, minify and content-hash production assets, and emit ready-to-deploy configs for GitHub Pages, Cloudflare, Vercel, Docker, and MirageOS.";
    sections = [
      {
        heading = "Production Build Pipeline";
        anchor = "vite-pipeline";
        paragraphs = [
          "`Vite.run_vite_build` deduplicates and minifies CSS (`Vite.minify_css`), minifies the shared runtime (`Vite.minify_js`), fingerprints static assets (`Vite.Asset_manifest`), and emits `sitemap.xml`, `robots.txt`, `llms.txt`, `404.html`, `.nojekyll`, and `build-manifest.json`.";
        ];
        code_title = Some "Check, build, and emit cloud targets";
        code_lang = "bash";
        code = Some
{|# 6-stage route, <=64 kB budget, WCAG 2.1, APCA, API & port check
opam exec -- dune exec quartz_pages -- check

# Export static bundle with native subpath base-path
opam exec -- dune exec quartz_pages -- export dist_site --base-path /quartz-pages

# Emit cloud target configs
opam exec -- dune exec quartz -- deploy pages .
opam exec -- dune exec quartz -- deploy cloudflare ./cf
opam exec -- dune exec quartz -- deploy docker .|};
        api_rows = [
          { symbol = "Vite.run_vite_check"; signature = "?max_kb ~routes ~sample_paths app"; desc = "6-stage static analyzer enforcing zero broken links and contrast passes" };
          { symbol = "Vite.run_vite_build"; signature = "~out_dir ?minify ~base_url pages"; desc = "Multi-page SSG bundler with minified hashed CSS/JS and assetMap" };
          { symbol = "Vite.Asset_manifest"; signature = "fingerprint_public_dir / resolve"; desc = "Content-hashes static files into assets/<name>.<hash>.<ext>" };
          { symbol = "Deploy.emit_*"; signature = "pages, cloudflare, vercel, docker, mirage"; desc = "One-command config generators for static, edge, and container hosts" };
        ];
        callout = Some {
          kind = "tip";
          title = "Keep Pages Fast";
          body = "Use `~max_kb:64.0` (the default) in CI so page bloat is caught early and heavy catalogs stay cleanly split into lazy JSON endpoints.";
        };
      };
    ];
  };
]

let json_of_api_row (r : api_row) : Json.t =
  Json.obj [ ("symbol", Json.string r.symbol); ("signature", Json.string r.signature); ("desc", Json.string r.desc) ]

let json_of_callout (c : callout) : Json.t =
  Json.obj [ ("kind", Json.string c.kind); ("title", Json.string c.title); ("body", Json.string c.body) ]

let json_of_section (s : doc_section) : Json.t =
  Json.obj
    [
      ("heading", Json.string s.heading);
      ("anchor", Json.string s.anchor);
      ("paragraphs", Json.array (List.map Json.string s.paragraphs));
      ("codeTitle", match s.code_title with Some t -> Json.string t | None -> Json.null);
      ("codeLang", Json.string s.code_lang);
      ("code", match s.code with Some c -> Json.string c | None -> Json.null);
      ("apiRows", Json.array (List.map json_of_api_row s.api_rows));
      ("callout", match s.callout with Some c -> json_of_callout c | None -> Json.null);
    ]

let json_of_chapter (ch : doc_chapter) : Json.t =
  Json.obj
    [
      ("id", Json.string ch.id);
      ("category", Json.string ch.category);
      ("title", Json.string ch.title);
      ("badge", Json.string ch.badge_txt);
      ("lead", Json.string ch.lead);
      ("sections", Json.array (List.map json_of_section ch.sections));
    ]

let catalog_json () : Json.t =
  Json.array (List.map json_of_chapter chapters)

let categories () : (string * doc_chapter list) list =
  let order = [ "Getting Started"; "Core & Reactivity"; "Backend & Data"; "Tooling & Deployment" ] in
  List.filter_map
    (fun cat ->
      let items = List.filter (fun c -> c.category = cat) chapters in
      if items = [] then None else Some (cat, items))
    order
