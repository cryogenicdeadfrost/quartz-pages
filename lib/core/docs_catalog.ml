(* lib/core/docs_catalog.ml — Deep 14-Chapter Engineering Handbook for Quartz v4.4.2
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
          "Everything under `lib/core/` depends exclusively on the OCaml standard library. Signals, Promises, HTML/CSS compilation, WCAG/APCA contrast math, GADT routing, cryptographic hashing, and SQL query compilation have zero Unix, C, or thread dependencies.";
          "Target packages under `lib/runtime/` plug into abstract module interfaces (`Io.CLOCK`, `Io.STORAGE`, `Io.PUBSUB`, `Io.PLUG_TRANSPORT`) so switching from local Unix sockets to Cloudflare Workers or static SSG requires no rewrite of views or business logic.";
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
          body = "Opening `Quartz` gives ergonomic top-level shortcuts while every underlying module (`Quartz.Signal`, `Quartz.Router`, `Quartz.Sql`, `Quartz.Api_router`) stays directly accessible.";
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
├── dune-project          # pins ocaml >= 4.13, dune >= 3.0, quartz >= 4.4.2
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
    lead = "Pin Quartz v4.4.2 directly from GitHub with opam and scaffold a working app from 6 built-in templates in under 30 seconds.";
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
{|opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.4.2 -y
opam exec -- dune exec quartz -- templates
opam exec -- dune exec quartz -- create fullstack-saas ./my-app
cd my-app && opam exec -- dune build @all && opam exec -- dune runtest|};
        api_rows = [
          { symbol = "quartz templates"; signature = "CLI command"; desc = "Lists all 6 starter project templates and their stacks" };
          { symbol = "quartz create <tpl> <dir>"; signature = "CLI command"; desc = "Generates dune-project, lib/, bin/, public/, and tests" };
          { symbol = "quartz dev --watch"; signature = "Process supervisor"; desc = "Rebuilds via dune build, restarts child server PID, and reloads browser" };
          { symbol = "quartz check"; signature = "6-stage auditor"; desc = "Verifies links, <= 64 kB budget, WCAG 2.1, APCA, APIs, and loopback port" };
          { symbol = "quartz build"; signature = "Static bundler"; desc = "Minifies CSS/JS, hashes assets, emits sitemap.xml, llms.txt, .nojekyll" };
        ];
        callout = Some {
          kind = "note";
          title = "Node 22 Optional";
          body = "Pure OCaml Embedded WAL storage works everywhere with zero external tools. Installing Node.js 22+ unlocks native `node:sqlite`, `pg`, and `Npm_server_plug` workers automatically.";
        };
      };
      {
        heading = "Starter Templates & Dev Server Workflow";
        anchor = "templates-dev";
        paragraphs = [
          "Every scaffolded app wires up the same 3-command lifecycle: `serve` for local HTTP/1.1 hot iteration with Vite-style `~proxy` forwarding, `check` for 6-stage static verification, and `export` for minified static deployment.";
          "Because `quartz.core` builds in sub-second incremental compiles under Dune, you can run full route audits, DOM queries, and SQL migration tests directly inside `dune runtest` without booting a headless browser.";
        ];
        code_title = Some "bin/main.ml — minimal full-stack entry point";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let app = App.create ~title:"Acme Control Plane" ~routes:[
  route ~title:"Home" "/" (fun _ -> h1 [ text "Hello Quartz v4.4.2" ]);
] ()

let () =
  match Array.to_list Sys.argv with
  | _ :: "check" :: _ ->
    let _report = Vite.run_vite_check ~max_kb:64.0 ~routes:app.routes ~sample_paths:[ "/" ] app in
    ()
  | _ :: "export" :: out :: _ ->
    ignore (Vite.run_vite_build ~out_dir:out ~minify:true [ ("/", App.render_route app "/") ])
  | _ ->
    run_browser ~port:3000 app|};
        api_rows = [
          { symbol = "minimal"; signature = "Template"; desc = "Reactive Signals, validated Form fields, SSR + keyed DOM patching" };
          { symbol = "fullstack-saas"; signature = "Template"; desc = "Parameterized SQLite/WAL, task CRUD dashboard & signed sessions" };
          { symbol = "static-blog"; signature = "Template"; desc = "Zero-JS-by-default static blog/docs with sitemap.xml & llms.txt" };
          { symbol = "realtime-collab"; signature = "Template"; desc = "RFC 6455 WebSocket rooms, PubSub topics & live SSE stream" };
          { symbol = "webgl-3d"; signature = "Template"; desc = "Declarative 3D meshes, custom WebGL2/WebGPU shaders & RK4 springs" };
          { symbol = "js-hybrid"; signature = "Template"; desc = "Client ESM islands (Npm_plug) + Node worker IPC (Npm_server_plug)" };
        ];
        callout = Some {
          kind = "tip";
          title = "CI Reproducibility";
          body = "Commit your `dune-project` and pin `quartz` to a tagged release (`#v4.4.2`) in GitHub Actions so builds never drift across branches.";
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
      {
        heading = "Glitch-Free Propagation & Untracked Reads";
        anchor = "glitch-free";
        paragraphs = [
          "Unlike Virtual DOM frameworks that re-execute entire component subtrees on every state update, Quartz maintains a topological dependency graph. When `a` feeds both `b` and `c`, and `d` depends on both `b` and `c`, updating `a` inside `batch` computes `d` exactly once with consistent values.";
          "Use `untrack (fun () -> !~sig)` inside an effect whenever you want to inspect a signal's current value without subscribing the effect to future changes—preventing accidental infinite update loops.";
        ];
        code_title = Some "Batching, untrack, and persisted state";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let first_name = use_signal "Ada"
let last_name = use_signal "Lovelace"
let full_name = use_memo (fun () -> !~first_name ^ " " ^ !~last_name)

let rename ~first ~last =
  batch (fun () ->
    first_name := first;
    last_name := last)

let audit_count = use_signal 0

let _logger =
  use_effect (fun () ->
    let name = !~full_name in
    (* Read audit_count without re-triggering this effect when it increments *)
    let n = untrack (fun () -> !~audit_count) in
    audit_count := n + 1;
    Printf.printf "[#%d] Renamed to %s\n" (n + 1) name)|};
        api_rows = [
          { symbol = "batch"; signature = "(unit -> 'a) -> 'a"; desc = "Coalesces multiple signal writes into a single downstream flush" };
          { symbol = "untrack"; signature = "(unit -> 'a) -> 'a"; desc = "Reads signals without registering reactive subscriptions" };
          { symbol = "Signal.update"; signature = "'a t -> ('a -> 'a) -> unit"; desc = "Functional state transition avoiding stale read-modify-write" };
          { symbol = "Signal.peek"; signature = "'a t -> 'a"; desc = "Shorthand untracked read for event handlers and logging" };
        ];
        callout = Some {
          kind = "tip";
          title = "Prefer Memos Over Effects for Derived State";
          body = "Never copy one signal into another inside `use_effect`. Express derived values with `use_memo` so they remain lazy, synchronous, and impossible to desync.";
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
          "`Quartz.Promise` implements ES2024 `with_resolvers` and ES2025 `try_` alongside `all`, `race`, `any`, and `all_settled`. Binding with `let*` and `let+` gives clean async/await ergonomics.";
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
      {
        heading = "Structured Cancellation & Rate-Limited Input";
        anchor = "cancellation-patterns";
        paragraphs = [
          "Combine `Abort.create_controller`, `Abort.timeout`, and `Timers.debounce` for resilient search-as-you-type pipelines: every new keystroke aborts the previous in-flight `Fetch` call while `Abort.any` caps worst-case latency.";
          "Whenever a handler allocates temporary files, DB cursors, or timers, wrap the block in `Scope.with_scope`. Registered `Scope.defer` cleanups execute in strict LIFO order even when exceptions unwind the stack.";
        ];
        code_title = Some "Debounced fetch with Abort.any timeout guard";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let active_ctrl : Abort.controller option ref = ref None

let search_docs =
  Timers.debounce ~ms:180 (fun query ->
    Option.iter (fun c -> Abort.abort ~reason:"superseded" c) !active_ctrl;
    let ctrl = Abort.create_controller () in
    active_ctrl := Some ctrl;
    let deadline = Abort.timeout ~ms:2500 () in
    let sig_ = Abort.any [ Abort.signal ctrl; deadline ] in
    let _res = Fetch.get ~abort:sig_ ("https://api.example.com/search?q=" ^ Url.encode_component query) in
    ())|};
        api_rows = [
          { symbol = "Abort.abort"; signature = "?reason:string -> controller -> unit"; desc = "Marks signal aborted and invokes all registered listeners once" };
          { symbol = "Abort.throw_if_aborted"; signature = "signal -> unit"; desc = "Fast guard inside long loops before committing side effects" };
          { symbol = "Timers.set_timeout / set_interval"; signature = "~ms:int -> (unit -> unit) -> timer_id"; desc = "Cross-runtime timer handles cleared deterministically by ID" };
        ];
        callout = Some {
          kind = "note";
          title = "Pure Core Determinism";
          body = "All Promise combinators and Scope stacks live in `quartz.core` with zero Unix runtime assumptions, so async orchestration tests run synchronously and deterministically.";
        };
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
      {
        heading = "Multi-Renderer Output: HTML, TUI, Markdown & JSON";
        anchor = "multi-renderer";
        paragraphs = [
          "Every `Quartz.Dom.node` is an immutable algebraic data type, not a mutable browser object. The exact same component function renders to minified HTML5 for SSR/SSG, ANSI box-drawing Terminal UI via `Tui_renderer`, clean Markdown for LLM/agent ingestion (`llms.txt`), or structured Scene JSON.";
          "Keep domain components pure (`props -> Dom.node`) and push browser-only behavior into progressive `data-*` attributes or `Npm_plug` islands so SSR output stays complete with JavaScript disabled.";
        ];
        code_title = Some "Rendering one component across 3 output targets";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let status_banner ~ok ~label =
  div ~style:Style.[ p 16; rounded_lg; border ~width:1 ~color:Palette.slate_700 () ] [
    badge ~variant:(if ok then Success else Warning) (if ok then "ONLINE" else "DEGRADED");
    p [ text label ];
  ]

let node = status_banner ~ok:true ~label:"All 4 regional shards healthy"
let html_str = Dom.render_to_string node
let tui_str  = Tui_renderer.render ~width:60 node
let md_str   = Markdown_renderer.render node|};
        api_rows = [
          { symbol = "Dom.render_to_string"; signature = "Dom.node -> string"; desc = "Emits escaped HTML5 with scoped atomic style classes" };
          { symbol = "Tui_renderer.render"; signature = "?width:int -> Dom.node -> string"; desc = "Compiles layout boxes and badges into ANSI terminal frames" };
          { symbol = "Markdown_renderer.render"; signature = "Dom.node -> string"; desc = "Extracts structured Markdown for docs indexing and AI agents" };
          { symbol = "Dom.raw_html"; signature = "string -> Dom.node"; desc = "Injects pre-sanitized HTML (e.g., syntax highlighter output)" };
        ];
        callout = Some {
          kind = "important";
          title = "Escape Untrusted Input";
          body = "`Dom.text` escapes all HTML entities automatically. Reserve `Dom.raw_html` strictly for build-time generated markup or syntax-highlighted tokens you control.";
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
      {
        heading = "Design Tokens, Dark Surfaces & RK4 Motion";
        anchor = "tokens-motion";
        paragraphs = [
          "Structure your UI around layered obsidian surfaces (`#090b14` canvas, `#101426` card, `#151b33` elevated pill) separated by crisp `1px` borders rather than heavy drop shadows. Reserve high-chroma accents (Sea-Green `#2dd4bf` for primary actions, Cobalt `#60a5fa` for links, Indigo `#818cf8` and Violet `#a78bfa` for code and highlights) so contrast stays calm and legible.";
          "`Style.spring_solve` integrates second-order spring physics using 4th-order Runge-Kutta (RK4) at build time and outputs a pure CSS `linear(...)` easing string—giving physical spring motion at 60/120fps with zero runtime JS animation loop.";
        ];
        code_title = Some "Validating a full design palette in dune runtest";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let assert_palette_accessible () =
  let pairs = [
    ("Primary CTA", `Hex "#020617", `Hex "#14b8a6");
    ("Body on Card", `Hex "#f1f5f9", `Hex "#101426");
    ("Muted on Canvas", `Hex "#94a3b8", `Hex "#090b14");
  ] in
  List.iter (fun (name, fg, bg) ->
    let ratio = Contrast.contrast_ratio fg bg in
    let lc = Float.abs (Contrast.apca_lc ~fg ~bg) in
    if ratio < 4.5 || lc < 60.0 then
      failwith (Printf.sprintf "%s failed contrast (%.2f:1, Lc %.1f)" name ratio lc))
    pairs|};
        api_rows = [
          { symbol = "Contrast.passes_aa / passes_aaa"; signature = "color -> color -> bool"; desc = "Checks WCAG 2.1 AA (4.5:1) and AAA (7.0:1) normal text thresholds" };
          { symbol = "Dom.diagnose"; signature = "Dom.node -> diagnostic list"; desc = "Scans an entire rendered tree for contrast, alt text, and heading order" };
          { symbol = "Style.oklch"; signature = "float -> float -> float -> color"; desc = "Perceptually uniform OKLCH colors with consistent visual lightness" };
        ];
        callout = Some {
          kind = "important";
          title = "Avoid overflow-x: hidden on html/body";
          body = "Use `overflow-x: clip` on root scroll containers. Setting `overflow-x: hidden` creates a scroll container that silently disables `position: sticky` on navbars and doc sidebars.";
        };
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
      {
        heading = "Route Guards, Query Deep Links & Link Auditing";
        anchor = "route-auditing";
        paragraphs = [
          "During `quartz check`, `Router.audit_routes` walks every rendered page and verifies that every internal `href` resolves to a declared route. Query strings (`?ch=signals`) are stripped cleanly before route matching while `#hash` anchors target in-page headings.";
          "When deploying under a GitHub Pages subpath (`/quartz-pages`), emit a matching `404.html` or static route directories (`/docs/index.html`, `/backend/index.html`) so direct browser refreshes return HTTP 200 with zero flash of unstyled content.";
        ];
        code_title = Some "Scoped SSR rendering and automated route link audit";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let render_all_pages app paths =
  List.map (fun path ->
    Router.with_path path (fun () ->
      (path, App.render_route app path)))
    paths

let verify_no_broken_links routes sample_paths =
  let issues = Router.audit_routes routes sample_paths in
  if issues <> [] then
    failwith (Printf.sprintf "Found %d dead internal links" (List.length issues))|};
        api_rows = [
          { symbol = "Router.get_base_path"; signature = "unit -> string"; desc = "Returns active normalized subpath prefix (empty string at root)" };
          { symbol = "Router.navigate"; signature = "string -> unit"; desc = "Updates active route signal with base-path normalization" };
          { symbol = "Router.query_param"; signature = "string -> string option"; desc = "Reads typed query string parameters on both server and client" };
        ];
        callout = Some {
          kind = "tip";
          title = "Use ?query Params for Dynamic Chapter Deep Links";
          body = "Linking to `/docs?ch=api-router` passes `Router.audit_routes` cleanly and allows server or client hydration to select the chapter before scrolling to `#anchors`.";
        };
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
      {
        heading = "Security Middleware Pipeline & Graceful Shutdown";
        anchor = "security-pipeline";
        paragraphs = [
          "Compose security middleware in outer-to-inner order: `error_handler` at the outermost layer to guarantee JSON error responses, followed by `cors`, `rate_cop` token buckets, `csrf_shield` on state-changing verbs, `bearer_auth` on private namespaces, and `etag_304` on cacheable reads.";
          "Register database close callbacks via `on_shutdown` and wire container readiness probes via `set_readiness_check` so orchestrators (Fly.io, Kubernetes, Docker) drain active HTTP/1.1 keep-alive connections cleanly before process exit.";
        ];
        code_title = Some "Hardened production middleware stack & readiness probe";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let admin_api = Api_router.create ()

let () =
  Api_router.use admin_api (Middleware.error_handler ~include_trace:false ());
  Api_router.use admin_api (Middleware.cors ~origins:[ "https://app.example.com" ] ());
  Api_router.use admin_api (Middleware.rate_cop ~max_requests:60 ~window_sec:60 ());
  Api_router.use admin_api (Middleware.bearer_auth ~validate:(fun tok -> tok = Env.require "ADMIN_TOKEN") ());
  Api_router.get admin_api "/metrics" (fun _ _ ->
    Middleware.json_res (Json.obj [ ("status", Json.string "ok"); ("uptime_s", Json.int 420) ]));
  set_readiness_check (fun () -> Ok "db_connected");
  mount_router ~prefix:"/api/admin" admin_api|};
        api_rows = [
          { symbol = "Middleware.cors"; signature = "?origins -> unit -> Middleware.t"; desc = "Handles preflight OPTIONS and Access-Control-Allow-* headers" };
          { symbol = "Middleware.rate_cop"; signature = "~max_requests ~window_sec -> Middleware.t"; desc = "Per-IP sliding window limiter emitting HTTP 429 + Retry-After" };
          { symbol = "Middleware.csrf_shield"; signature = "unit -> Middleware.t"; desc = "Double-submit / header verification guarding POST/PUT/DELETE" };
          { symbol = "Middleware.etag_304"; signature = "unit -> Middleware.t"; desc = "Computes strong ETag hashes and short-circuits with 304 Not Modified" };
        ];
        callout = Some {
          kind = "important";
          title = "Keep Secrets Out of Error Traces";
          body = "Always set `~include_trace:false` in production `Middleware.error_handler` so internal file paths and SQL snippets are logged server-side without leaking to clients.";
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
      [ Sql.Text "Ship v4.4.2"; Sql.Text "done" ]))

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
      {
        heading = "Choosing the Right Storage Backend";
        anchor = "storage-backends";
        paragraphs = [
          "Because every driver accepts the exact same `Sql.query` values, you can prototype locally with zero-dependency `Embedded_wal`, run single-node production on `Node_sqlite` with WAL concurrency, and scale horizontally to `Postgres_node` (Neon/Supabase) or `Libsql_http` (Turso/D1) by changing a single `Db_driver.connect` line.";
          "For caching, distributed rate limits, and pub/sub queues, `Db_driver.encode_resp_command` frames Redis RESP2 commands directly in pure OCaml without C client libraries.";
        ];
        code_title = Some "Environment-driven backend selection with safe fallback";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let open_database () =
  match Env.get "DATABASE_URL" with
  | Some url when String.starts_with ~prefix:"postgres://" url ->
    Db_driver.connect (Db_driver.Postgres_node url)
  | Some url when String.starts_with ~prefix:"libsql://" url ->
    let token = Env.require "TURSO_AUTH_TOKEN" in
    Db_driver.connect (Db_driver.Libsql_http { url; auth_token = token })
  | _ ->
    Db_driver.connect (Db_driver.Embedded_wal "data/local.wal")|};
        api_rows = [
          { symbol = "Db_driver.migrate"; signature = "db -> (int * string * string) list -> result"; desc = "Applies numbered schema migrations once in transactional order" };
          { symbol = "Db_driver.exec / query"; signature = "db -> Sql.query -> result"; desc = "Executes parameterized DML or returns typed row maps" };
          { symbol = "Db_driver.encode_resp_command"; signature = "string list -> string"; desc = "Encodes Redis RESP2 bulk-string arrays cleanly in pure OCaml" };
        ];
        callout = Some {
          kind = "tip";
          title = "Never Interpolate SQL Strings";
          body = "Always bind user inputs through `Sql.Text`, `Sql.Int`, `Sql.Float`, or `Sql.Bool` in `Sql.q`. Compilation guarantees placeholder counts match parameter lists before execution.";
        };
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
      {
        heading = "Set Algebra, Typed EventEmitters & Path Safety";
        anchor = "set-emitter-path";
        paragraphs = [
          "Beyond URL and Temporal primitives, `quartz.core` ships ES2025 `Set_ops` (`union`, `intersection`, `difference`, `is_subset_of`), `Regex_util.escape` for safe dynamic search patterns, a typed `Emitter` for decoupled domain events, and POSIX/normalized `Path` utilities (`join`, `normalize`, `extname`) that prevent directory traversal bugs.";
          "Combine `Env.load ()` with `Env.require` during application boot so missing production secrets fail fast at startup instead of crashing mid-request.";
        ];
        code_title = Some "Set_ops, Regex_util.escape, Emitter & Env isolation";
        code_lang = "ocaml";
        code = Some
{|open Quartz

let required_scopes = [ "read"; "write"; "deploy" ]
let user_scopes = [ "read"; "deploy" ]
let missing = Set_ops.difference required_scopes user_scopes

let safe_pattern = Regex_util.escape "v4.4.2 (stable)"

let bus : string Emitter.t = Emitter.create ()
let _off = Emitter.on bus (fun msg -> Printf.printf "Event: %s\n" msg)
let () = Emitter.emit bus ("Missing scopes: " ^ String.concat ", " missing)

(* Only PUBLIC_ / QUARTZ_PUBLIC_ / VITE_ keys are exposed to client HTML *)
let client_safe_env = Env.public_vars ()|};
        api_rows = [
          { symbol = "Emitter.create / on / once / emit"; signature = "Typed pub/sub bus"; desc = "Decouples domain notifications with explicit unsubscribe handles" };
          { symbol = "Path.join / normalize / basename"; signature = "Safe path manipulation"; desc = "Resolves relative segments cleanly across static asset pipelines" };
          { symbol = "Env.int / bool / require"; signature = "Typed config accessors"; desc = "Parses numeric/boolean flags with explicit defaults or startup errors" };
        ];
        callout = Some {
          kind = "important";
          title = "Secret Hygiene with Env.public_vars";
          body = "Never serialize `Unix.environment ()` into SSR state. Always pass `Env.public_vars ()` to client templates so `DATABASE_URL` and signing keys stay strictly server-side.";
        };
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
      {
        heading = "Translating Existing HTML & TypeScript Definitions";
        anchor = "html-dts-migration";
        paragraphs = [
          "Migrating an existing Tailwind landing page or integrating a typed npm SDK does not require manual boilerplate. `Import_html.convert_html_to_ocaml` maps HTML tags and Tailwind utility classes directly into `Quartz.Dom` and `Quartz.Style` expressions.";
          "`Import_dts.generate_ocaml_plug` parses exported function signatures from `.d.ts` files and emits ready-to-compile OCaml wrapper modules backed by `Npm_plug` or `Npm_server_plug`.";
        ];
        code_title = Some "Generating OCaml modules from HTML and .d.ts inputs";
        code_lang = "ocaml";
        code = Some
{code|open Quartz

let ocaml_view =
  Import_html.convert_html_to_ocaml
    {|<div class="p-6 rounded-xl bg-slate-900"><h2 class="text-xl font-bold">Metrics</h2></div>|}

let stripe_bindings =
  Import_dts.generate_ocaml_plug ~pkg:"stripe"
    "export function createCheckout(priceId: string, qty: number): string;"|code};
        api_rows = [
          { symbol = "Npm_plug.fallback"; signature = "Dom.node list"; desc = "Server-rendered placeholder shown immediately before ESM hydration" };
          { symbol = "Npm_server_plug.call"; signature = "~pkg ~fn ~args_json -> result"; desc = "Invokes installed Node/Bun packages without spawning per-request processes" };
          { symbol = "quartz import-html / import-dts"; signature = "CLI codegen"; desc = "Batch-converts templates and TypeScript declarations from the terminal" };
        ];
        callout = Some {
          kind = "tip";
          title = "Zero-Flicker SSR Fallbacks";
          body = "Always pass `~fallback` to `Npm_plug.component` so static crawlers, slow connections, and `quartz check` contrast audits see meaningful content before client ESM executes.";
        };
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
      {
        heading = "The 6-Stage Quality Gate & Asset Fingerprinting";
        anchor = "quality-gate";
        paragraphs = [
          "`Vite.run_vite_check` executes 6 automated verification stages before deployment: (1) route resolution and dead internal link crawl, (2) strict per-route HTML/CSS byte budget enforcement (`<= 64 kB`), (3) WCAG 2.1 contrast ratio verification, (4) APCA perceptual lightness audit, (5) ARIA landmark/label checks, and (6) loopback HTTP health probe.";
          "When building for production, `Vite.Asset_manifest.fingerprint_public_dir` hashes static CSS/JS files into content-addressed URLs (`assets/theme.<hash>.css`) and writes `build-manifest.json` so CDN caches never serve stale bundles after a release.";
        ];
        code_title = Some ".github/workflows/pages.yml — automated check + deploy";
        code_lang = "yaml";
        code = Some
{|name: Deploy Quartz Static Site
on:
  push:
    branches: [ main ]
jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: ocaml/setup-ocaml@v3
        with:
          ocaml-compiler: 5.2.x
      - run: opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.4.2 -y
      - run: opam exec -- dune build @all && opam exec -- dune runtest
      - run: opam exec -- dune exec quartz_pages -- check
      - run: opam exec -- dune exec quartz_pages -- export dist_site --base-path /quartz-pages|};
        api_rows = [
          { symbol = "Vite.minify_css / minify_js"; signature = "string -> string"; desc = "Pure OCaml minifiers stripping comments and redundant whitespace safely" };
          { symbol = "build-manifest.json"; signature = "Export artifact"; desc = "Maps original asset paths to content-hashed URLs and route sizes" };
          { symbol = "llms.txt & sitemap.xml"; signature = "Discovery artifacts"; desc = "Auto-generated machine-readable index for search engines and AI agents" };
        ];
        callout = Some {
          kind = "note";
          title = "Zero-Downtime GitHub Pages";
          body = "Always emit `.nojekyll` and `404.html` alongside `index.html` inside every exported route directory so Jekyll never strips hashed assets or underscores.";
        };
      };
    ];
  };
  {
    id = "tinyvm-unikernel";
    category = "Tooling & Deployment";
    title = "TinyVMs, Scratch Containers & MirageOS";
    badge_txt = "Mirage + Scratch";
    lead = "Compile your entire full-stack Quartz server into a CI-verified 3.36 MB FROM scratch static container (2.3 MB stripped musl ELF) or a MirageOS 4 Solo5 TCP unikernel with zero OS packages and zero shell.";
    sections = [
      {
        heading = "Static Native Binaries & FROM scratch Containers";
        anchor = "scratch-containers";
        paragraphs = [
          "Typical JavaScript full-stack containers ship a Linux base OS, libc, OpenSSL, the Node.js binary, and `node_modules` (reference estimate: ~280 MB). Because `quartz.core` compiles natively with zero external opam dependencies, passing `OCAMLPARAM=\"_,ccopt=-static\"` on Alpine/musl produces a `2.3 MB` stripped static ELF with zero shared libraries (`ldd`: Not a valid dynamic program).";
          "In GitHub Actions (`docker-scratch-smoke`), the complete `FROM scratch` image measures **`3.36 MB`**, boots with zero shell or package manager, and answers `200 OK` on `/healthz` and `/api/health` (`\"csprng\":\"linux-getrandom\"`).";
        ];
        code_title = Some "Dockerfile — CI-verified static musl -> FROM scratch";
        code_lang = "dockerfile";
        code = Some
{|FROM ocaml/opam:alpine-3.20-ocaml-5.2 AS builder
WORKDIR /app
RUN sudo apk add --no-cache musl-dev
COPY . .
RUN OCAMLPARAM="_,ccopt=-static" opam exec -- dune build bin/main.exe --profile=release \
 && install -m 755 _build/default/bin/main.exe /tmp/quartz_pages \
 && strip /tmp/quartz_pages \
 && ! ldd /tmp/quartz_pages 2>&1 | grep -q '=>'

FROM scratch
WORKDIR /srv
COPY --from=builder /tmp/quartz_pages /srv/quartz_pages
COPY --from=builder /app/public /srv/public
EXPOSE 8080
ENTRYPOINT ["/srv/quartz_pages", "serve", "8080"]|};
        api_rows = [
          { symbol = "quartz static ELF (CI)"; signature = "2.3 MB stripped ELF"; desc = "Statically linked against musl via OCAMLPARAM=\"_,ccopt=-static\" (0 dynamic libs)" };
          { symbol = "FROM scratch image (CI)"; signature = "3.36 MB measured"; desc = "Verified in GitHub Actions with live curl /healthz and /api/health" };
          { symbol = "/healthz & /readyz"; signature = "Built-in HTTP probes"; desc = "Native liveness & readiness endpoints for Fly.io, Cloud Run, and k8s" };
        ];
        callout = Some {
          kind = "tip";
          title = "Test Locally in One Command";
          body = "Run `docker build -t quartz-tiny . && docker run -p 8080:8080 quartz-tiny` right from the `quartz-pages` repository root to boot the full site in a micro-container.";
        };
      };
      {
        heading = "MirageOS 4 Solo5 Unikernels via Mirage_adapter.Make";
        anchor = "mirage-unikernels";
        paragraphs = [
          "To eliminate even the Linux kernel, `Quartz.Mirage_adapter.Make` parameterizes your application over abstract `Io.CLOCK`, `KV_RO` (`crunch` in-memory static assets), `Io.STORAGE`, and `Io.PUBSUB` functors with zero `Unix` dependency.";
          "`handle_raw_http` parses raw HTTP/1.1 TCP bytes directly from a MirageOS `Tcpip.Stack.V4V6` flow, serves crunched assets out of memory without a filesystem, and dispatches dynamic routes through `Core_app.handle` inside a ~6 MB bootable Solo5 `hvt` micro-VM.";
        ];
        code_title = Some "Wiring Quartz.Mirage_adapter.Make in a MirageOS 4 unikernel";
        code_lang = "ocaml";
        code = Some
{|open Quartz

module Static_kv = Mirage_adapter.List_kv_ro (struct
  let files = [ ("/assets/app.css", "body{background:#090b14}") ]
end)

module Wal = Store.Wal_store (Io.Hook_clock)
module Vm_app = Mirage_adapter.Make (Io.Hook_clock) (Static_kv) (Wal) (Pubsub.Bus)

(* Feed raw TCP bytes directly from Solo5 / mirage-tcpip with zero Unix syscalls *)
let handle_tcp_frame app raw_bytes =
  match Vm_app.handle_raw_http app ~peer_ip:"10.0.0.2" raw_bytes with
  | Http.Complete _, Some wire_response -> wire_response
  | _ -> ""|};
        api_rows = [
          { symbol = "Mirage_adapter.Make"; signature = "Functor -> Vm_app"; desc = "Zero-Unix MirageOS 4 adapter wrapping Quartz.App.Make" };
          { symbol = "Mirage_adapter.handle_raw_http"; signature = "t -> string -> parse_state * string option"; desc = "Parses raw HTTP/1.1 frames and formats wire responses directly" };
          { symbol = "Mirage_adapter.List_kv_ro"; signature = "In-memory KV_RO"; desc = "Serves crunched static files from memory with zero disk syscalls" };
          { symbol = "Deploy.emit_mirage"; signature = "~out_dir ~app_name ~static_dir -> string"; desc = "Generates ready-to-build MirageOS `config.ml` and `unikernel.ml`" };
        ];
        callout = Some {
          kind = "important";
          title = "One Codebase, Zero Rewrites";
          body = "Because `quartz.core` never imports `Unix` or `Threads`, the exact same OCaml views, Signals, SQL compiler, and middleware run unmodified on native sockets, `FROM scratch` containers, and MirageOS Solo5 TinyVMs.";
        };
      };
    ];
  };
  {
    id = "auth-desktop-mobile";
    category = "Tooling & Deployment";
    title = "Auth, Native Desktop & Mobile Apps";
    badge_txt = "v4.4.2";
    lead = "Native OS CSPRNG (BCryptGenRandom / getrandom / arc4random_buf), hardened PBKDF2/JWT/PKCE auth, single-exe desktop bundling, and offline-first mobile PWAs or Capacitor bundles.";
    sections = [
      {
        heading = "OS CSPRNG, PBKDF2 Passwords, HS256 JWT & OAuth2 PKCE";
        anchor = "quartz-auth";
        paragraphs = [
          "Quartz `v4.4.2` backs `Crypto_util.random_bytes` with a native C stub (`quartz_csprng_stubs.c`) calling `BCryptGenRandom` on Windows, `arc4random_buf` on macOS/BSD, and `SYS_getrandom` on Linux. Passwords hash with PBKDF2-HMAC-SHA256 (default `100,000` iterations) and constant-time verification.";
          "For stateless APIs or cookie sessions, sign RFC 7519 HS256 tokens via `Auth.sign_jwt` with `exp`, `nbf`, `iss`, and `aud` claims, attach them via `Auth.set_auth_cookie` (`HttpOnly; SameSite=Lax`), and protect sub-routers with `Auth.require_jwt` (which validates Bearer headers or cookies and injects `x-quartz-sub`).";
        ];
        code_title = Some "Hardened login, HS256 JWT (exp/nbf/iss/aud), and OAuth2 PKCE";
        code_lang = "ocaml";
        code = Some
{code|open Quartz

let secret = Env.require "JWT_SECRET"

let login_handler ~password ~stored_hash ~user_id =
  if not (Auth.verify_password ~password ~stored_hash) then
    Middleware.unauthorized "Invalid credentials"
  else
    let now = int_of_float (Unix.time ()) in
    let token =
      Auth.sign_jwt ~secret ~sub:user_id ~iss:"quartz.auth" ~aud:"quartz.api"
        ~iat:now ~nbf:now ~exp:(now + 86400) ()
    in
    Middleware.ok {|{"ok":true}|}
    |> Auth.set_auth_cookie ~max_age:86400 ~token

let pkce = Auth.pkce_pair ()
let login_url =
  Auth.oauth2_authorize_url
    ~authorize_endpoint:"https://github.com/login/oauth/authorize"
    ~client_id:"my-client" ~redirect_uri:"https://app.example.com/cb"
    ~scopes:[ "read:user" ] ~state:"csrf-state" ~pkce ()|code};
        api_rows = [
          { symbol = "Unix_adapters.csprng_backend"; signature = "unit -> string"; desc = "Reports active kernel CSPRNG: win32-bcrypt, bsd-arc4random, or linux-getrandom" };
          { symbol = "Auth.hash_password / verify_password"; signature = "PBKDF2-HMAC-SHA256"; desc = "Salted password hashing (100k default rounds) with constant-time compare" };
          { symbol = "Auth.sign_jwt / verify_jwt"; signature = "RFC 7519 HS256"; desc = "Signs and verifies JWTs enforcing exp, nbf, expected_iss, and expected_aud" };
          { symbol = "Auth.set_auth_cookie / clear_auth_cookie"; signature = "Middleware.res -> res"; desc = "Attaches or expires HttpOnly SameSite JWT cookies cleanly" };
          { symbol = "Auth.require_jwt"; signature = "~secret ?expected_iss ?expected_aud -> Middleware.t"; desc = "Guards routes via Bearer token or cookie and sets x-quartz-sub" };
          { symbol = "Auth.pkce_pair / oauth2_authorize_url"; signature = "RFC 7636 S256"; desc = "Generates OAuth2 PKCE verifiers, S256 challenges, and auth URLs" };
        ];
        callout = Some {
          kind = "note";
          title = "Terminate TLS at the Edge";
          body = "Quartz's stdlib server speaks HTTP/1.1 directly; place it behind Caddy (`quartz deploy caddy`), Fly.io, or Cloudflare for automatic HTTPS so `Secure` cookies stay encrypted in transit.";
        };
      };
      {
        heading = "Native Desktop Launcher, --bundle Single-Exe & Mobile Packaging";
        anchor = "desktop-mobile";
        paragraphs = [
          "Call `run_desktop` (or `quartz desktop`) to boot your compiled OCaml binary on an ephemeral `127.0.0.1` port guarded by a per-launch cryptographic token, locate Edge/Chrome/Brave directly at standard OS install paths (no PATH assumption), and track the isolated `--user-data-dir` window so closing it exits the OCaml server cleanly.";
          "Run `quartz desktop --bundle` (`Desktop.bundle_embedded_assets` + `Server.serve_embedded_asset`) to compile `public/` directly into an OCaml module for true single-`.exe` desktop apps. For installers or phones, `quartz deploy desktop` emits Windows WebView2 (verified with `dotnet build -c Release`), macOS `WKWebView` Swift (ephemeral port), and Tauri v2, while `quartz deploy mobile` emits an offline PWA and Capacitor 6 Android/iOS project.";
        ];
        code_title = Some "Instant desktop window, --bundle single-exe, and mobile/desktop hosts";
        code_lang = "bash";
        code = Some
{|# Instant zero-Electron native desktop window
opam exec -- dune exec quartz -- desktop

# Pack public/ into embedded_assets.ml for a single-.exe desktop binary
opam exec -- dune exec quartz -- desktop --bundle

# Emit Windows WebView2 (.exe host), macOS WKWebView, and Tauri v2 configs
opam exec -- dune exec quartz -- deploy desktop ./desktop

# Emit offline Mobile PWA + Capacitor 6 (Android APK / iOS App Store)
opam exec -- dune exec quartz -- deploy mobile ./mobile|};
        api_rows = [
          { symbol = "Desktop.run / run_desktop"; signature = "?title ?embedded_assets app -> unit"; desc = "Loopback token-guarded server + OS-path browser discovery & isolated window" };
          { symbol = "Desktop.bundle_embedded_assets"; signature = "~src_dir ~out_ml () -> int * int"; desc = "Compiles static assets into an OCaml module for single-exe distribution" };
          { symbol = "Deploy.emit_desktop"; signature = "?out_dir ?app_name -> string"; desc = "Generates Windows WebView2, macOS WKWebView, and Tauri v2 hosts" };
          { symbol = "Deploy.emit_mobile"; signature = "?out_dir ?app_name -> string"; desc = "Generates PWA manifest, offline SW, safe-area CSS & Capacitor 6" };
          { symbol = "Dom.mobile_head_tags"; signature = "?manifest_href ?theme_color -> string"; desc = "Emits viewport-fit=cover, status-bar, and manifest meta tags" };
        ];
        callout = Some {
          kind = "tip";
          title = "Same Core Across Every Form Factor";
          body = "Desktop runs your local OCaml binary over loopback (with optional `--bundle` embedded assets), Mobile wraps your static bundle + offline Service Worker in Capacitor, and Cloud runs the same binary in a `3.36 MB` `FROM scratch` container or MirageOS.";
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
