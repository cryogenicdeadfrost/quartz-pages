(* lib/pages/page_home.ml — Sleek 2026 Hero, Bento Pillars & Multi-Renderer Workbench *)

open Quartz
open Pages_core
open Pages_ui.Site_ui

let render _params =
  let hero_snip = List.hd Snippet_catalog.catalog in
  let gid = "hero-workbench" in
  let quick_cli =
{|opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.3.0 -y
opam exec -- dune exec quartz -- templates
opam exec -- dune exec quartz -- create fullstack-saas ./my-app|}
  in
  let rendered_preview =
    div
      ~attrs:[ Dom.attr "data-qp-hero-live" "1" ]
      ~style:
        Style.[
          p 22;
          rounded_xl;
          bg Palette.slate_950;
          border ~width:1 ~color:Palette.slate_800 ();
          flex_col;
          gap 16;
        ]
      [
        div ~style:Style.[ flex_row; flex_wrap; justify_between; items_center; gap 10 ] [
          div ~style:Style.[ flex_col; gap 4 ] [
            span ~style:Style.[ text_base; bold; color Palette.slate_50 ] [ text "Cluster Edge Control Plane" ];
            span ~attrs:[ Dom.attr "data-qp-hero-sub" "1" ]
              ~style:Style.[ text_xs; font_mono; color Palette.sky_400 ]
              [ text "Active replicas: 3 | Capacity: 18,900 req/s | 42 requests handled" ];
          ];
          badge ~variant:Success "INTERACTIVE";
        ];
        div ~style:Style.[ flex_row; flex_wrap; gap 10; items_center ] [
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "add-replica"; Dom.attr "data-q-magnetic" "1" ]
            ~style:Style.[ px 16; py 9; rounded_lg; bg Palette.sky_400; color Palette.slate_950; border ~width:0 (); bold; text_xs; cursor_pointer ]
            [ text "+ Add Replica" ];
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "inc-req" ]
            ~style:Style.[ px 16; py 9; rounded_lg; bg Palette.emerald_500; color Palette.slate_950; border ~width:0 (); bold; text_xs; cursor_pointer ]
            [ text "Simulate +10 Reqs" ];
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "reset" ]
            ~style:Style.[ px 14; py 9; rounded_lg; bg Palette.slate_800; color Palette.amber_400; border ~width:1 ~color:Palette.slate_700 (); bold; text_xs; cursor_pointer ]
            [ text "Reset" ];
        ];
      ]
  in
  shell ~active_id:"home"
    (div ~style:Style.[ flex_col; gap 44 ] [
      section
        ~attrs:[ Dom.attr "data-qp-hero" "1"; Dom.attr "data-q-spotlight" "1" ]
        ~style:
          Style.[
            p 36;
            rounded_2xl;
            bg Palette.slate_900;
            flex_col;
            gap 20;
          ]
        [
          div ~style:Style.[ flex_row; flex_wrap; gap 8; items_center ] [
            badge ~variant:Primary ("QUARTZ " ^ Site_config.quartz_version);
            badge ~variant:Success "ES2025/2026 PRIMITIVES";
            badge ~variant:Warning "WCAG AA + APCA AUDITED";
          ];
          h1 ~style:Style.[ text_4xl; bold; color Palette.slate_50; m 0; max_w 860 ]
            [ text "Full-Stack Web Apps in Pure OCaml. Shipped Everywhere." ];
          p ~style:Style.[ text_lg; color Palette.slate_300; m 0; max_w 760 ] [
            text
              "Signals, Promises, AbortController, Express-style Api_router, parameterized SQL, WAI-ARIA primitives, pure-SVG charts, and WebGPU 3D—compiled cleanly for native servers, edge workers, and static GitHub Pages."
          ];
          div ~style:Style.[ flex_row; flex_wrap; gap 12; pt 8 ] [
            magnetic_link ~href:(Site_config.href "/backend") ~bg_c:Palette.sky_400 ~fg_c:Palette.slate_950 "Launch Live API & SQL ->";
            magnetic_link ~href:(Site_config.href "/components") ~bg_c:Palette.emerald_500 ~fg_c:Palette.slate_950 "UI & Motion Studio";
            magnetic_link ~href:(Site_config.href "/docs") ~bg_c:Palette.slate_800 ~fg_c:Palette.slate_100 ~border_c:Palette.slate_700 "Read the Docs";
          ];
        ];

      div
        ~attrs:[ Dom.attr "data-qp-bento" "1" ]
        ~style:Style.[ grid_cols 2; gap 20 ]
        [
          accent_card ~tilt:true
            ~accent:"cyan"
            ~tag:"REACT + SOLID"
            ~title:"Fine-Grained Signals, Promises & Context"
            ~subtitle:"Zero-VDOM Signals paired with ES2025 Promises, AbortController, Context, Error Boundaries, Portals, and lazy IntersectionObserver hydration."
            [
              Dom.a ~href:(Site_config.href "/docs")
                ~style:Style.[ text_sm; bold; color Palette.sky_400; no_underline ]
                [ text "Explore Reactivity & Architecture ->" ];
            ];
          accent_card ~tilt:true
            ~accent:"emerald"
            ~tag:"EXPRESS + SQL"
            ~title:"Full REST Api_router & Parameterized SQL"
            ~subtitle:"Mount GET/POST/PUT/DELETE sub-routers with :param extraction, error middleware, and SQLite/Postgres/IndexedDB persistence."
            [
              Dom.a ~href:(Site_config.href "/backend")
                ~style:Style.[ text_sm; bold; color Palette.emerald_400; no_underline ]
                [ text "Open Live Middleware & SQL Sandbox ->" ];
            ];
          accent_card ~tilt:true
            ~accent:"rose"
            ~tag:"UI + MOTION"
            ~title:"Depth Shadows, Springs & Live WCAG Contrast"
            ~subtitle:"Magnetic buttons, cursor spotlight surfaces, RK4 spring physics, draggable cards, and compile-time + live WCAG/APCA verification."
            [
              Dom.a ~href:(Site_config.href "/components")
                ~style:Style.[ text_sm; bold; color Palette.rose_400; no_underline ]
                [ text "Try Motion, Portals & Contrast Swatches ->" ];
            ];
          accent_card ~tilt:true
            ~accent:"amber"
            ~tag:"CHARTS + 3D + PLUGS"
            ~title:"8 SVG Charts, WebGPU 3D & Universal NPM Plugs"
            ~subtitle:"Server-rendered SVG charts, 60fps WGSL/WebGL2 meshes, and zero-porting esm.sh + Node NDJSON worker adapters."
            [
              div ~style:Style.[ flex_row; flex_wrap; gap 14 ] [
                Dom.a ~href:(Site_config.href "/charts-3d")
                  ~style:Style.[ text_sm; bold; color Palette.amber_400; no_underline ]
                  [ text "Charts & 3D Lab ->" ];
                Dom.a ~href:(Site_config.href "/adapters")
                  ~style:Style.[ text_sm; bold; color Palette.indigo_400; no_underline ]
                  [ text "JS/Node Adapters ->" ];
              ];
            ];
        ];

      accent_card
        ~accent:"violet"
        ~tag:"MULTI-RENDERER"
        ~title:"One OCaml View, Five Target Outputs"
        ~subtitle:"Switch tabs to inspect live interactive preview, OCaml source, ANSI Terminal TUI, HTML DOM, Markdown, and Scene JSON compiled directly by Quartz."
        [
          Dom.div ~attrs:[ Dom.attr "data-qp-tabs-root" gid ] ~style:Style.[ flex_col; gap 14 ] [
            div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
              tab_button ~group:gid ~tab_id:"preview" ~active:true "Interactive Preview";
              tab_button ~group:gid ~tab_id:"ocaml" ~active:false "OCaml Source";
              tab_button ~group:gid ~tab_id:"tui" ~active:false "Terminal TUI";
              tab_button ~group:gid ~tab_id:"html" ~active:false "HTML DOM";
              tab_button ~group:gid ~tab_id:"md" ~active:false "Markdown";
              tab_button ~group:gid ~tab_id:"scene" ~active:false "Scene JSON";
            ];
            Dom.div ~attrs:[ Dom.attr "data-qp-tab-pane" "preview"; Dom.attr "data-qp-tab-group" gid ] [ rendered_preview ];
            code_panel ~group:gid ~tab_id:"ocaml" ~visible:false ~lang:"ocaml" hero_snip.ocaml_code;
            code_panel ~group:gid ~tab_id:"tui" ~visible:false ~lang:"text" hero_snip.tui_output;
            code_panel ~group:gid ~tab_id:"html" ~visible:false ~lang:"html" hero_snip.html_output;
            code_panel ~group:gid ~tab_id:"md" ~visible:false ~lang:"markdown" hero_snip.markdown_output;
            code_panel ~group:gid ~tab_id:"scene" ~visible:false ~lang:"json" hero_snip.scene_json_output;
          ];
        ];

      div
        ~attrs:[ Dom.attr "data-qp-grid-3" "1"; Dom.attr "data-qp-reveal" "1" ]
        ~style:Style.[ grid_cols 3; gap 18 ]
        [
          stat_card ~label:"Core Dependencies" ~value:"0 External" ~delta:"Pure OCaml stdlib core" ~positive:true ();
          stat_card ~label:"Page Weight Budget" ~value:"<= 64 kB" ~delta:"Minified & hashed by Quartz Vite" ~positive:true ();
          stat_card ~label:"Press Ctrl+K" ~value:"Portal Command" ~delta:"Powered by Dom.portal + Theme Switcher" ~positive:true ();
        ];

      accent_card
        ~accent:"emerald"
        ~tag:"QUICKSTART"
        ~title:"Install & Scaffold in 30 Seconds"
        ~subtitle:"Pin Quartz v4.3.0 from GitHub and generate one of 6 ready-to-run starter templates."
        [ code_block ~lang:"bash" quick_cli ];
    ])
