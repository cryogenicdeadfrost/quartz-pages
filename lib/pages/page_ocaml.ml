(* lib/pages/page_ocaml.ml — Welcoming, Zero-Ego Introduction to OCaml for Web Developers *)

open Quartz
open Pages_core
open Pages_ui.Site_ui

let render _params =
  let gid = "ocaml-translate-tabs" in
  shell ~active_id:"ocaml"
    (div ~style:Style.[ flex_col; gap 40 ] [
      page_intro
        ~variant:Success
        ~tag:"NEW TO OCAML?"
        ~title:"OCaml for Web Devs, Without the Ivory Tower"
        ~subtitle:"If you write TypeScript, React, or Go, you already know 80% of OCaml — minus `undefined is not a function`, 400 MB `node_modules` folders, and waiting 14 seconds for a bundler to remember what day it is."
        ();

      (* Interactive Side-by-Side JS/TS -> OCaml Mental Model Tabs *)
      accent_card
        ~accent:"seagreen"
        ~tag:"5-MIN TRANSLATOR"
        ~title:"1. Your JS/TS Brain, Mapped Straight to OCaml"
        ~subtitle:"Click through the 4 patterns you use every single day in web dev. Notice how little type annotation you actually have to write — the compiler infers it all for you."
        [
          Dom.div ~attrs:[ Dom.attr "data-qp-tabs-root" gid ] ~style:Style.[ flex_col; gap 14 ] [
            div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
              tab_button ~group:gid ~tab_id:"basics" ~active:true "Variables & Pipes";
              tab_button ~group:gid ~tab_id:"nulls" ~active:false "No Null / Match";
              tab_button ~group:gid ~tab_id:"ui" ~active:false "Components & Signals";
              tab_button ~group:gid ~tab_id:"api" ~active:false "REST API + JSON";
            ];
            code_panel ~group:gid ~tab_id:"basics" ~visible:true ~title:"Variables, functions, and |> pipelines" ~lang:"ocaml"
{|(* JS: const active = users.filter(u => u.ok).map(u => u.name); *)
(* OCaml: |> pipes left-to-right, and types are inferred automatically *)
let active =
  users
  |> List.filter (fun u -> u.ok)
  |> List.map (fun u -> u.name)

(* Labeled & optional args replace giant options objects *)
let greet ?(excited = false) ~name () =
  "Hey " ^ name ^ (if excited then "!" else ".")|};
            code_panel ~group:gid ~tab_id:"nulls" ~visible:false ~title:"Option, Result & exhaustive pattern matching" ~lang:"ocaml"
{|(* No null. No undefined. If something can be missing, it is an `option`. *)
type load_state = Loading | Ready of string list | Failed of string

let render_state = function
  | Loading -> p [ text "Spinning up..." ]
  | Ready items -> ul (List.map (fun s -> li [ text s ]) items)
  | Failed msg -> alert ~variant:Danger ~title:"Oops" msg
(* Forget one branch? The compiler politely tells you before you ship. *)|};
            code_panel ~group:gid ~tab_id:"ui" ~visible:false ~title:"Components without React hook footguns" ~lang:"ocaml"
{|(* No dependency arrays. No stale closures. Just functions returning Dom.node. *)
open Quartz

let count = use_signal 0
let doubled = use_memo (fun () -> !~count * 2)

let counter_card () =
  div ~style:Style.[ p 20; rounded_xl; bg Palette.slate_900; flex_col; gap 10 ] [
    rx (fun () -> p [ textf "Count: %d (2x = %d)" !~count !~doubled ]);
    btn ~variant:Primary ~on_click:(fun () -> Signal.update count succ) "+1";
  ]|};
            code_panel ~group:gid ~tab_id:"api" ~visible:false ~title:"Express-style API routes, zero npm packages" ~lang:"ocaml"
{|open Quartz

let api = Api_router.create ()
let () =
  Api_router.get api "/users/:id" (fun params _req ->
    let id = Option.value ~default:"0" (List.assoc_opt "id" params) in
    Middleware.json_res (Json.obj [ ("id", Json.string id); ("ok", Json.bool true) ]));
  mount_router ~prefix:"/api" api|};
          ];
        ];

      (* 4 Bento Reasons Why OCaml Works Great for Web Dev *)
      div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 20 ] [
        accent_card
          ~accent:"blue"
          ~tag:"COMPILER"
          ~title:"Type Safety Without Type Gymnastics"
          ~subtitle:"OCaml's Hindley-Milner type inference checks your whole app in milliseconds without writing 18-line generic conditional types. If it compiles, whole classes of prod 500s just vanish."
          [
            span ~style:Style.[ text_xs; font_mono; color cobalt_blue ]
              [ text "Sub-second incremental rebuilds via `dune build`" ];
          ];
        accent_card
          ~accent:"seagreen"
          ~tag:"FOOTPRINT"
          ~title:"One Native Binary, Not a Dependency Crater"
          ~subtitle:"Your server, HTML compiler, SQL builder, and JWT auth compile straight to native machine code: `2.3 MB` static musl ELF, `3.36 MB` `FROM scratch` container (CI-verified), zero runtime bloat."
          [
            span ~style:Style.[ text_xs; font_mono; color sea_green ]
              [ text "Zero Node.js required unless you opt into `Npm_server_plug`" ];
          ];
        accent_card
          ~accent:"violet"
          ~tag:"ARCHITECTURE"
          ~title:"One Pure Core, Every Target"
          ~subtitle:"Because `Dom.node` is an immutable OCaml value (not a mutable browser handle), the exact same component renders to SSR HTML, static GitHub Pages, Desktop windows, MirageOS TinyVMs, or ANSI TUI."
          [
            span ~style:Style.[ text_xs; font_mono; color soft_violet ]
              [ text "`quartz.core` has 0 Unix deps — works everywhere" ];
          ];
        accent_card
          ~accent:"indigo"
          ~tag:"ESCAPE HATCH"
          ~title:"Keep the npm Widgets You Actually Like"
          ~subtitle:"Nobody wants to rewrite Chart.js, Three.js, or Stripe from scratch at 2 AM. Mount browser ESM packages with `Npm_plug` or talk to Node workers via `Npm_server_plug` whenever you want."
          [
            Dom.a ~href:(Site_config.href "/adapters")
              ~style:Style.[ text_sm; bold; color sea_green; no_underline ]
              [ text "Try JS/NPM Plugs Live ->" ];
          ];
      ];

      (* Zero-Template Build-From-Scratch Walkthrough *)
      accent_card
        ~accent:"violet"
        ~tag:"ZERO MAGIC"
        ~title:"2. Build Your Entire Site From Scratch in 3 Files"
        ~subtitle:"Even without `quartz create`, you only need `dune-project`, `bin/dune`, and `bin/main.ml`. No hidden webpack configs, no 12 dotfiles, no black boxes."
        [
          expressive_code ~title:"Terminal — install opam + pin Quartz" ~lang:"bash"
            ("opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#" ^ Site_config.quartz_version ^ " -y\nmkdir my_site && cd my_site && mkdir bin");
          expressive_code ~title:"dune-project & bin/dune" ~lang:"text"
{|# dune-project
(lang dune 3.0)
(name my_site)

# bin/dune
(executable
 (name main)
 (libraries quartz unix threads))|};
          expressive_code ~title:"bin/main.ml — full-stack server + API + security headers" ~lang:"ocaml"
{|open Quartz

let counter = use_signal 0

let home _params =
  div ~style:Style.[ p 32; max_w 720; mx_auto; flex_col; gap 16 ] [
    h1 ~style:Style.[ text_3xl; bold ] [ text "Built from Scratch in OCaml" ];
    rx (fun () -> p [ textf "Clicks: %d" !~counter ]);
    btn ~variant:Primary ~on_click:(fun () -> Signal.update counter succ) "+1";
  ]

let () =
  use_middleware (Middleware.security_headers ());
  use_middleware (Middleware.rate_cop ~max_burst:60.0 ~refill_per_sec:20.0 ());
  let api = Api_router.create () in
  Api_router.get api "/ping" (fun _ _ ->
    Middleware.json_res (Json.obj [ ("ok", Json.bool true) ]));
  mount_router ~prefix:"/api" api;
  let routes = [ route ~title:"Home" "/" home ] in
  run_browser ~host:"127.0.0.1" ~port:3000 ~title:"My Site" ~routes
    (fun () -> Router.router routes)|};
          div ~style:Style.[ flex_row; flex_wrap; gap 12; pt 6 ] [
            cta_link ~href:(Site_config.href "/docs?ch=ocaml-crash-course") ~bg_c:sea_green_solid ~fg_c:Palette.slate_950 "Read Full OCaml Handbook ->";
            cta_link ~href:(Site_config.href "/contribute") ~bg_c:surface_elev ~fg_c:Palette.slate_100 ~border_c:indigo_border "Report Bug or Edit Docs";
          ];
        ];
    ])
