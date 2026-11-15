(* lib/pages/page_home.ml — Modern Gradient Hero, Color Pillar Showcase & Live Multi-Renderer Workbench *)

open Quartz
open Pages_core
open Pages_ui.Site_ui

let render _params =
  let hero_snip = List.hd Snippet_catalog.catalog in
  let gid = "hero-workbench" in
  let quick_cli =
{|opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.2.3 -y
opam exec -- dune exec quartz -- templates
opam exec -- dune exec quartz -- create fullstack-saas ./my-app|}
  in
  let rendered_preview =
    div
      ~attrs:[ Dom.attr "data-qp-hero-live" "1" ]
      ~style:
        Style.[
          p 20;
          rounded_lg;
          bg Palette.slate_950;
          border ~width:1 ~color:Palette.sky_600 ();
          flex_col;
          gap 14;
        ]
      [
        div ~style:Style.[ flex_row; justify_between; items_center; gap 10 ] [
          div ~style:Style.[ flex_col; gap 4 ] [
            span ~style:Style.[ font_bold; color Palette.slate_100 ] [ text "Cluster Edge Control Plane" ];
            span ~attrs:[ Dom.attr "data-qp-hero-sub" "1" ]
              ~style:Style.[ text_xs; font_mono; color Palette.sky_400 ]
              [ text "Active replicas: 3 | Capacity: 18,900 req/s | 42 requests handled" ];
          ];
          badge ~variant:Success "LIVE PREVIEW";
        ];
        div ~style:Style.[ flex_row; flex_wrap; gap 10; items_center ] [
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "add-replica" ]
            ~style:Style.[ px 14; py 8; rounded_md; bg Palette.sky_500; color Palette.slate_950; border ~width:0 (); bold; cursor_pointer ]
            [ text "+ Add Replica" ];
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "inc-req" ]
            ~style:Style.[ px 14; py 8; rounded_md; bg Palette.emerald_500; color Palette.slate_950; border ~width:0 (); bold; cursor_pointer ]
            [ text "Simulate +10 reqs" ];
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "reset" ]
            ~style:Style.[ px 14; py 8; rounded_md; bg Palette.slate_800; color Palette.amber_400; border ~width:1 ~color:Palette.amber_500 (); bold; cursor_pointer ]
            [ text "Reset State" ];
        ];
      ]
  in
  shell ~active_id:"home"
    (div ~style:Style.[ flex_col; gap 28 ] [
      section
        ~attrs:[ Dom.attr "data-qp-accent-card" "cyan" ]
        ~style:
          Style.[
            p 32;
            rounded_xl;
            bg Palette.slate_900;
            border ~width:1 ~color:Palette.sky_600 ();
            flex_col;
            gap 18;
          ]
        [
          div ~style:Style.[ flex_row; flex_wrap; gap 8; items_center ] [
            badge ~variant:Primary ("QUARTZ " ^ Site_config.quartz_version);
            contrast_badge ~bg_color:Palette.emerald_600 "ZERO UNIX DEPS CORE";
            badge ~variant:Warning "WCAG AA + APCA VERIFIED";
            contrast_badge ~bg_color:Palette.indigo_600 "STATIC SW + NATIVE SQLITE";
          ];
          h1 ~attrs:[ Dom.attr "class" "qp-gradient-heading" ]
            ~style:Style.[ text_4xl; bold; color Palette.slate_50; m 0 ]
            [ text "Full-Stack Web Apps in Pure OCaml. Shipped Everywhere." ];
          p ~style:Style.[ text_lg; color Palette.slate_200; m 0 ] [
            text
              "Write reactive Signals, GADT routes, parameterized SQL, HTTP/1.1 middleware, WAI-ARIA primitives, pure-SVG charts, and WebGPU/WebGL2 3D scenes once in OCaml. Run natively over sockets, at the Edge, or statically on GitHub Pages."
          ];
          div ~style:Style.[ flex_row; flex_wrap; gap 12; pt 6 ] [
            Dom.a
              ~href:(Site_config.href "/docs")
              ~style:Style.[ px 18; py 10; rounded_lg; bg Palette.sky_500; color Palette.slate_950; bold; text_sm; no_underline ]
              [ text "Read Architecture Docs ->" ];
            Dom.a
              ~href:(Site_config.href "/backend")
              ~style:Style.[ px 18; py 10; rounded_lg; bg Palette.emerald_500; color Palette.slate_950; bold; text_sm; no_underline ]
              [ text "Launch Live Backend & SQL" ];
            Dom.a
              ~href:(Site_config.href "/components")
              ~style:Style.[ px 18; py 10; rounded_lg; bg Palette.indigo_600; color Palette.white; bold; text_sm; no_underline ]
              [ text "Color UI & WAI-ARIA Studio" ];
            Dom.a
              ~href:(Site_config.href "/charts-3d")
              ~style:Style.[ px 18; py 10; rounded_lg; bg Palette.slate_800; color Palette.amber_400; border ~width:1 ~color:Palette.amber_500 (); bold; text_sm; no_underline ]
              [ text "SVG Charts & 3D Lab" ];
          ];
        ];

      div
        ~attrs:[ Dom.attr "data-qp-grid-2" "1" ]
        ~style:Style.[ grid_cols 2; gap 16 ]
        [
          accent_card
            ~accent:"cyan"
            ~tag:"UI + A11Y"
            ~title:"Scoped Atomic CSS, OKLCH & Headless ARIA"
            ~subtitle:"Type-safe styling with automatic contrast checks across light, dark, and perceptual APCA thresholds."
            [
              Dom.a ~href:(Site_config.href "/components")
                ~style:Style.[ text_sm; bold; color Palette.sky_400; no_underline ]
                [ text "Open Color Swatches & Components ->" ];
            ];
          accent_card
            ~accent:"emerald"
            ~tag:"DATA + API"
            ~title:"Middleware Pipeline, REST & Parameterized SQL"
            ~subtitle:"Zero-injection SQL queries compiled identically for SQLite WAL, PostgreSQL, Turso Hrana, and Browser WASM."
            [
              Dom.a ~href:(Site_config.href "/backend")
                ~style:Style.[ text_sm; bold; color Palette.emerald_400; no_underline ]
                [ text "Open Live Middleware & SQL Runner ->" ];
            ];
          accent_card
            ~accent:"violet"
            ~tag:"PLUGS"
            ~title:"Zero-Porting JS & Node.js Adapters"
            ~subtitle:"Use esm.sh React/Vanilla components or synchronous Node NDJSON workers without writing bindings from scratch."
            [
              Dom.a ~href:(Site_config.href "/adapters")
                ~style:Style.[ text_sm; bold; color Palette.indigo_400; no_underline ]
                [ text "Try HTML->OCaml & Node Worker ->" ];
            ];
          accent_card
            ~accent:"amber"
            ~tag:"CHARTS + 3D"
            ~title:"Pure-SVG Visualizations, RK4 Springs & WebGPU"
            ~subtitle:"8 crisp zero-dependency SVG chart types paired with spring-physics motion and WGSL/WebGL2 meshes."
            [
              Dom.a ~href:(Site_config.href "/charts-3d")
                ~style:Style.[ text_sm; bold; color Palette.amber_400; no_underline ]
                [ text "Inspect Charts & 3D Scenes ->" ];
            ];
        ];

      spotlight_card
        ~title:"One OCaml View, Five Target Renderers"
        ~subtitle:"Switch tabs to inspect live browser UI, OCaml source, ANSI Terminal TUI, HTML, Markdown, and Scene JSON compiled by Quartz"
        [
          Dom.div ~attrs:[ Dom.attr "data-qp-tabs-root" gid ] ~style:Style.[ flex_col; gap 12 ] [
            div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
              tab_button ~group:gid ~tab_id:"preview" ~active:true "Interactive Preview";
              tab_button ~group:gid ~tab_id:"ocaml" ~active:false "OCaml Source";
              tab_button ~group:gid ~tab_id:"tui" ~active:false "Flexbox TUI Output";
              tab_button ~group:gid ~tab_id:"html" ~active:false "Compiled HTML";
              tab_button ~group:gid ~tab_id:"md" ~active:false "Markdown Output";
              tab_button ~group:gid ~tab_id:"scene" ~active:false "Scene JSON AST";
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
        ~attrs:[ Dom.attr "data-qp-grid-3" "1" ]
        ~style:Style.[ grid_cols 3; gap 16 ]
        [
          stat_card ~label:"Core Dependencies" ~value:"0 External" ~delta:"Pure OCaml stdlib core" ~positive:true ();
          stat_card ~label:"WCAG + APCA Engine" ~value:"Auto-Verified" ~delta:"Build fails on broken links or low contrast" ~positive:true ();
          stat_card ~label:"Supported Backends" ~value:"SQLite / PG / Redis" ~delta:"node:sqlite, pg, Hrana HTTP & WAL" ~positive:true ();
        ];

      spotlight_card
        ~title:"Install & Scaffold a New Project in 30 Seconds"
        ~subtitle:"Install Quartz v4.2.3 directly from GitHub and generate one of 6 starter apps"
        [ code_block ~lang:"bash" quick_cli ];
    ])
