(* lib/pages/page_home.ml — Calm, High-Contrast Abyssal Indigo & Sea-Green Hero & Bento *)

open Quartz
open Pages_core
open Pages_ui.Site_ui

let render _params =
  let hero_snip = List.hd Snippet_catalog.catalog in
  let gid = "hero-workbench" in
  let install_cmd = "opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.3.0 -y" in
  let rendered_preview =
    div
      ~attrs:[ Dom.attr "data-qp-hero-live" "1" ]
      ~style:
        Style.[
          p 22;
          rounded_xl;
          bg deep_canvas;
          border ~width:1 ~color:indigo_border ();
          flex_col;
          gap 16;
        ]
      [
        div ~style:Style.[ flex_row; flex_wrap; justify_between; items_center; gap 10 ] [
          div ~style:Style.[ flex_col; gap 4 ] [
            span ~style:Style.[ text_base; bold; color Palette.slate_50 ] [ text "Cluster Edge Control Plane" ];
            span ~attrs:[ Dom.attr "data-qp-hero-sub" "1" ]
              ~style:Style.[ text_xs; font_mono; color sea_green ]
              [ text "Active replicas: 3 | Capacity: 18,900 req/s | 42 requests handled" ];
          ];
          badge ~variant:Success "LIVE PREVIEW";
        ];
        div ~style:Style.[ flex_row; flex_wrap; gap 10; items_center ] [
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "add-replica"; Dom.attr "data-q-magnetic" "1" ]
            ~style:Style.[ px 16; py 9; rounded_lg; bg sea_green_solid; color Palette.slate_950; border ~width:0 (); bold; text_xs; cursor_pointer ]
            [ text "+ Add Replica" ];
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "inc-req" ]
            ~style:Style.[ px 16; py 9; rounded_lg; bg Palette.indigo_600; color Palette.white; border ~width:0 (); bold; text_xs; cursor_pointer ]
            [ text "Simulate +10 Reqs" ];
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "reset" ]
            ~style:Style.[ px 14; py 9; rounded_lg; bg surface_elev; color Palette.slate_200; border ~width:1 ~color:indigo_border (); bold; text_xs; cursor_pointer ]
            [ text "Reset" ];
        ];
      ]
  in
  shell ~active_id:"home"
    (div ~style:Style.[ flex_col; gap 48 ] [
      section
        ~attrs:[ Dom.attr "data-qp-hero" "1"; Dom.attr "data-q-spotlight" "1" ]
        ~style:
          Style.[
            p 40;
            rounded_2xl;
            bg surface_card;
            flex_col;
            gap 20;
          ]
        [
          div ~style:Style.[ flex_row; flex_wrap; gap 8; items_center ] [
            badge ~variant:Success ("QUARTZ " ^ Site_config.quartz_version);
            badge ~variant:Primary "PURE OCAML CORE";
          ];
          h1 ~style:Style.[ text_4xl; bold; color Palette.slate_50; m 0; max_w 820 ]
            [ text "The Full-Stack OCaml Framework. Fast, Typed, Zero Bloat." ];
          p ~style:Style.[ text_lg; color Palette.slate_300; m 0; max_w 720 ] [
            text
              "Fine-grained Signals, ES2025 Promises, Express-style Api_router, parameterized SQL, WAI-ARIA primitives, pure-SVG charts, and WebGPU 3D—compiled cleanly for native servers, edge workers, and static sites."
          ];
          div ~style:Style.[ flex_row; flex_wrap; gap 12; pt 6 ] [
            magnetic_link ~href:(Site_config.href "/docs") ~bg_c:sea_green_solid ~fg_c:Palette.slate_950 "Get Started ->";
            magnetic_link ~href:(Site_config.href "/backend") ~bg_c:Palette.indigo_600 ~fg_c:Palette.white "Live API & SQL Sandbox";
            magnetic_link ~href:(Site_config.href "/components") ~bg_c:surface_elev ~fg_c:Palette.slate_100 ~border_c:indigo_border "Explore UI Studio";
          ];
          div ~style:Style.[ flex_row; flex_wrap; items_center; justify_between; gap 12; mt 8; px 16; py 11; rounded_lg; bg deep_canvas; border ~width:1 ~color:indigo_border () ] [
            code ~style:Style.[ text_xs; color sea_green ] [ text ("$ " ^ install_cmd) ];
            Dom.button
              ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-copy" install_cmd ]
              ~style:Style.[ px 10; py 5; rounded_md; bg surface_elev; color Palette.slate_200; border ~width:1 ~color:indigo_border (); text_xs; bold; cursor_pointer ]
              [ text "Copy" ];
          ];
        ];

      div
        ~attrs:[ Dom.attr "data-qp-bento" "1" ]
        ~style:Style.[ grid_cols 2; gap 20 ]
        [
          accent_card ~tilt:true
            ~accent:"seagreen"
            ~tag:"REACTIVITY"
            ~title:"Fine-Grained Signals, Promises & Context"
            ~subtitle:"Zero-VDOM Signals paired with ES2025 Promises, AbortController, Context, Error Boundaries, Portals, and lazy IntersectionObserver hydration."
            [
              Dom.a ~href:(Site_config.href "/docs?ch=signals")
                ~style:Style.[ text_sm; bold; color sea_green; no_underline ]
                [ text "Read Reactivity Guide ->" ];
            ];
          accent_card ~tilt:true
            ~accent:"blue"
            ~tag:"EXPRESS + SQL"
            ~title:"Full REST Api_router & Parameterized SQL"
            ~subtitle:"Mount GET/POST/PUT/DELETE sub-routers with :param extraction, error middleware, and SQLite/Postgres/IndexedDB persistence."
            [
              Dom.a ~href:(Site_config.href "/backend")
                ~style:Style.[ text_sm; bold; color cobalt_blue; no_underline ]
                [ text "Open Live Backend Sandbox ->" ];
            ];
          accent_card ~tilt:true
            ~accent:"indigo"
            ~tag:"DESIGN + A11Y"
            ~title:"OKLCH Contrast Math & Headless ARIA"
            ~subtitle:"Automatic WCAG 2.1 + APCA auditing at build time, RK4 spring physics, magnetic pull, and WAI-ARIA keyboard primitives."
            [
              Dom.a ~href:(Site_config.href "/components")
                ~style:Style.[ text_sm; bold; color Palette.indigo_400; no_underline ]
                [ text "Inspect UI & Contrast Studio ->" ];
            ];
          accent_card ~tilt:true
            ~accent:"violet"
            ~tag:"CHARTS + 3D + PLUGS"
            ~title:"8 Pure-SVG Charts, WebGPU 3D & NPM Plugs"
            ~subtitle:"Server-rendered SVG charts, 60fps WGSL/WebGL2 meshes, and zero-porting esm.sh + Node NDJSON worker adapters."
            [
              div ~style:Style.[ flex_row; flex_wrap; gap 16 ] [
                Dom.a ~href:(Site_config.href "/charts-3d")
                  ~style:Style.[ text_sm; bold; color (`Hex "#a78bfa"); no_underline ]
                  [ text "Charts & 3D ->" ];
                Dom.a ~href:(Site_config.href "/adapters")
                  ~style:Style.[ text_sm; bold; color sea_green; no_underline ]
                  [ text "JS/Node Plugs ->" ];
              ];
            ];
        ];

      accent_card
        ~accent:"indigo"
        ~tag:"MULTI-RENDERER"
        ~title:"One OCaml View, Five Compiled Targets"
        ~subtitle:"Switch tabs to inspect live browser UI, OCaml source, ANSI Terminal TUI, HTML DOM, Markdown, and Scene JSON compiled directly by Quartz."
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
          stat_card ~label:"Documentation" ~value:"10 Chapters" ~delta:"3-column handbook + Ctrl+K search" ~positive:true ();
        ];
    ])
