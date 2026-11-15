(* lib/pages/page_docs.ml — React.dev-Style Interactive Documentation Chapters + Live Contrast Calculator *)

open Quartz
open Pages_ui.Site_ui

type doc_chapter = {
  id : string;
  title : string;
  tag : string;
  summary : string;
  code : string;
  notes : string list;
}

let chapters : doc_chapter list = [
  {
    id = "arch";
    title = "1. Architecture: One Core, Many Targets";
    tag = "quartz.core";
    summary = "Everything in lib/core/ compiles without Unix or C libraries so identical application logic runs natively, on MirageOS unikernels, edge workers, and static sites.";
    code =
{|(* lib/core -> zero Unix deps; lib/runtime -> Unix, Browser, Edge, Mirage, Vercel *)
open Quartz

module Mem_store = Store.Wal_store (Io.Wall_clock)
module My_app = App.Make (Io.Wall_clock) (Mem_store) (Pubsub.Bus)|};
    notes = [
      "lib/core/reactivity: Signal, Resource, Debug_registry";
      "lib/core/ui: Dom, Style, Contrast, Headless, Components, Charts, Scene3d, Tui";
      "lib/core/web: Http, Router, Form, Middleware, Cookie, Websocket, Pubsub, Isr, App";
      "lib/core/data: Io, Json, Crypto_util, I18n, Store, Sql, Jobs";
    ];
  };
  {
    id = "signals";
    title = "2. Fine-Grained Reactivity & Async Resources";
    tag = "Signal + Resource";
    summary = "Signals track subscribers without Virtual DOM overhead. Derive memos, batch multi-signal mutations, track undo/redo history, or run optimistic async mutations.";
    code =
{|open Quartz

let count, set_count = use_state 0
let doubled = use_memo (fun () -> !~count * 2)
let history_sig = use_history "initial draft"

let () =
  batch (fun () ->
    set_count 5;
    Signal.set history_sig "updated draft")|};
    notes = [
      "Signal.make / use_state creates reactive state cells";
      "Signal.computed / use_memo caches derived computations";
      "Resource.make handles loading/ready/error states with automatic rollback on failure";
    ];
  };
  {
    id = "routing";
    title = "3. Dynamic & Type-Safe GADT Routing";
    tag = "Router.Path";
    summary = "Mix expressive string patterns (/service/:id) with compile-time verified GADT combinators so malformed URL parameters never compile.";
    code =
{|open Quartz

let routes =
  with_layout my_shell [
    route ~title:"Home" "/" home_page;
    route ~title:"Service" "/service/:id" service_page;
    gadt_route ~title:"Shard"
      Router.Path.(s "cluster" @@ str @@ int nil)
      (fun region shard_id ->
        div [ textf "Region %s Shard #%d" region shard_id ]);
  ]|};
    notes = [
      "Supports redirects (301/302), guards, route loaders, modal_slot, and parallel_slot";
      "Router.audit_routes statically checks every internal <a href> during `quartz check`";
    ];
  };
  {
    id = "forms";
    title = "4. Type-Safe Forms, Validation & Honeypots";
    tag = "Quartz.Form";
    summary = "Declarative field state with built-in email, min/max length, numeric, and pure-OCaml regex/glob pattern validators plus bot honeypot protection.";
    code =
{|open Quartz

let email = Form.field ~name:"email" ~validators:[ Form.required; Form.email ] ""
let code = Form.field ~name:"code" ~validators:[ Form.pattern "^[A-Z0-9-]+$" ] ""
let ok = Form.validate_all [ email; code ]|};
    notes = [
      "Optional PCRE acceleration via the `quartz.re` opam adapter";
      "Automatic aria-invalid & error message binding in Form views";
    ];
  };
  {
    id = "sql";
    title = "5. Parameterized SQL & Multi-Backend Database Drivers";
    tag = "Sql + Db_driver";
    summary = "Write parameterized queries once with ? or $1..$n placeholders; compile safely for SQLite, PostgreSQL, or MySQL and execute via Node 22 node:sqlite, pg, LibSQL/Turso Hrana, or WAL.";
    code =
{|open Quartz

let db = Db_driver.connect (Db_driver.Node_sqlite "app.db")
let () = ignore (Db_driver.migrate db [
  (1, "users", "CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, email TEXT UNIQUE);")
])
let rows = Db_driver.query db (Sql.q "SELECT * FROM users WHERE email = ?" [ Sql.Text "ada@ocaml.org" ])|};
    notes = [
      "Sql.compile Postgres rewrites ? -> $1, $2 ... automatically";
      "Sql.Embedded provides in-memory + WAL-persisted transactions with rollback";
    ];
  };
  {
    id = "deploy";
    title = "6. Static Sites, Edge Workers, Docker & MirageOS";
    tag = "Deploy + Vite";
    summary = "Generate production GitHub Pages bundles (with .nojekyll, 404.html, sitemap.xml, llms.txt), Cloudflare Workers, Vercel v3 outputs, Dockerfiles, or MirageOS unikernels in one CLI command.";
    code =
{|# Export static bundle & run 6-stage doctor
dune exec quartz -- check
dune exec quartz -- build

# Emit cloud target configs
dune exec quartz -- deploy pages .
dune exec quartz -- deploy cloudflare ./cf_dist
dune exec quartz -- deploy docker .|};
    notes = [
      "Vite.run_vite_build automatically hashes styles.<hash>.css & quartz-runtime.<hash>.js";
      "deploy emitters generate standalone quartz_edge.bc.js for Edge runtimes";
    ];
  };
]

let render _params =
  let gid = "docs-reader" in
  let demo_ratio = Contrast.contrast_ratio Palette.slate_100 Palette.slate_900 in
  let demo_lc = Contrast.apca_lc ~fg:Palette.slate_100 ~bg:Palette.slate_900 in
  shell ~active_id:"docs"
    (div ~style:Style.[ flex_col; gap 24 ] [
      div ~style:Style.[ flex_col; gap 8 ] [
        badge ~variant:Primary "DOCUMENTATION";
        h1 ~style:Style.[ text_3xl; bold; m 0 ] [ text "Learn Quartz Step-by-Step" ];
        p ~style:Style.[ color Palette.slate_300; m 0 ] [
          text "Interactive developer handbook covering reactivity, typed routing, SQL databases, middleware, and deployment."
        ];
      ];

      spotlight_card
        ~title:"Handbook Chapters"
        ~subtitle:"Select a topic to read architecture notes and runnable OCaml code"
        [
          Dom.div ~attrs:[ Dom.attr "data-qp-tabs-root" gid ] ~style:Style.[ flex_col; gap 16 ] [
            div ~style:Style.[ flex_row; flex_wrap; gap 8 ]
              (List.mapi (fun i ch ->
                tab_button ~group:gid ~tab_id:ch.id ~active:(i = 0) ch.title) chapters);
            div ~style:Style.[ flex_col; gap 12 ]
              (List.mapi (fun i ch ->
                Dom.div
                  ~attrs:[ Dom.attr "data-qp-tab-pane" ch.id; Dom.attr "data-qp-tab-group" gid ]
                  ~style:(if i = 0 then Style.[ flex_col; gap 14 ] else Style.[ hidden ])
                  [
                    div ~style:Style.[ flex_row; justify_between; items_center ] [
                      h2 ~style:Style.[ text_xl; bold; m 0; color Palette.slate_100 ] [ text ch.title ];
                      badge ~variant:Success ch.tag;
                    ];
                    p ~style:Style.[ color Palette.slate_300; m 0 ] [ text ch.summary ];
                    code_block ~lang:"ocaml" ch.code;
                    ul ~style:Style.[ flex_col; gap 6; color Palette.slate_200 ]
                      (List.map (fun n -> li [ text n ]) ch.notes);
                  ]) chapters);
          ];
        ];

      spotlight_card
        ~title:"Live WCAG 2.1 + APCA Color Contrast Analyzer"
        ~subtitle:"Quartz.Contrast verifies every color pair at compile/check time and in browser DevTools"
        [
          div ~style:Style.[ flex_col; gap 14 ] [
            div ~style:Style.[ flex_row; flex_wrap; gap 12; items_center ] [
              div ~style:Style.[ flex_col; gap 4 ] [
                Dom.label ~for_:"qp-fg-pick" ~style:Style.[ text_xs; color Palette.slate_300 ] [ text "Foreground Hex" ];
                Dom.input ~id:"qp-fg-pick" ~type_:"color" ~value:"#f1f5f9" ~attrs:[ Dom.attr "aria-label" "Foreground Color Picker" ] ();
              ];
              div ~style:Style.[ flex_col; gap 4 ] [
                Dom.label ~for_:"qp-bg-pick" ~style:Style.[ text_xs; color Palette.slate_300 ] [ text "Background Hex" ];
                Dom.input ~id:"qp-bg-pick" ~type_:"color" ~value:"#0f172a" ~attrs:[ Dom.attr "aria-label" "Background Color Picker" ] ();
              ];
              div
                ~attrs:[ Dom.attr "data-qp-contrast-sample" "1" ]
                ~style:Style.[ px 16; py 10; rounded_lg; bg Palette.slate_900; color Palette.slate_100; border ~width:1 ~color:Palette.slate_700 () ]
                [ text "Sample UI Text Contrast Preview" ];
            ];
            p ~attrs:[ Dom.attr "data-qp-contrast-readout" "1" ]
              ~style:Style.[ text_sm; font_mono; color Palette.emerald_400; m 0 ]
              [ textf "WCAG Ratio: %.2f:1 (AAA PASS) | APCA Lc: %.1f" demo_ratio demo_lc ];
          ];
        ];
    ])
