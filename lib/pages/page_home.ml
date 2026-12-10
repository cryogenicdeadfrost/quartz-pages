(* lib/pages/page_home.ml — Unboxed Nuxt/SolidJS 2-Column Split Hero + Above-the-Fold Workbench *)

open Quartz
open Pages_core
open Pages_ui.Site_ui

let render _params =
  let hero_snip = List.hd Snippet_catalog.catalog in
  let gid = "hero-workbench" in
  let install_cmd = "opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.4.4.4 -y" in
  let rendered_preview =
    div
      ~attrs:[ Dom.attr "data-qp-hero-live" "1" ]
      ~style:
        Style.[
          p 22;
          rounded_xl;
          bg (`Hex "#0c1020");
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
              [ text "Replicas: 3 · Capacity: 18,900 req/s · 42 reqs" ];
          ];
          badge ~variant:Success "LIVE";
        ];
        div ~style:Style.[ flex_row; flex_wrap; gap 8; items_center ] [
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "add-replica" ]
            ~style:Style.[ px 14; py 8; rounded_lg; bg sea_green_solid; color Palette.slate_950; border ~width:0 (); bold; text_xs; cursor_pointer ]
            [ text "+ Add Replica" ];
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "inc-req" ]
            ~style:Style.[ px 14; py 8; rounded_lg; bg surface_elev; color Palette.slate_100; border ~width:1 ~color:indigo_border (); bold; text_xs; cursor_pointer ]
            [ text "+10 Reqs" ];
          Dom.button
            ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-hero-action" "reset" ]
            ~style:Style.[ px 12; py 8; rounded_lg; bg deep_canvas; color Palette.slate_300; border ~width:1 ~color:indigo_border (); bold; text_xs; cursor_pointer ]
            [ text "Reset" ];
        ];
      ]
  in
  shell ~active_id:"home"
    (div ~style:Style.[ flex_col; gap 56 ] [
      (* Unboxed 2-Column Split Hero (Nuxt + SolidJS structure) *)
      section ~class_:"qp-hero-split" [
        div ~style:Style.[ flex_col; gap 20 ] [
          div ~style:Style.[ flex_row; items_center; gap 8 ] [
            badge ~variant:Success ("QUARTZ " ^ Site_config.quartz_version);
            badge ~variant:Primary "PURE OCAML";
          ];
          h1 ~class_:"qp-hero-title" ~style:Style.[ color Palette.slate_50; m 0 ] [
            text "Full-Stack OCaml. ";
            span ~style:Style.[ color sea_green ] [ text "Shipped Everywhere." ];
          ];
          p ~style:Style.[ text_base; color Palette.slate_300; m 0; max_w 510 ] [
            text
              "Fine-grained Signals, HS256 JWT & OAuth2 Auth, Express-style Api_router, parameterized SQL, WAI-ARIA primitives, pure-SVG charts, and WebGPU 3D—shipped as static sites, 3 MB containers, native desktop windows, and mobile PWAs."
          ];
          div ~style:Style.[ flex_row; flex_wrap; gap 12; pt 4 ] [
            cta_link ~href:(Site_config.href "/ocaml-for-web") ~bg_c:sea_green_solid ~fg_c:Palette.slate_950 "New to OCaml? Start Here ->";
            cta_link ~href:(Site_config.href "/docs") ~bg_c:surface_card ~fg_c:Palette.slate_100 ~border_c:indigo_border "20-Chapter Docs";
            cta_link ~href:(Site_config.href "/contribute") ~bg_c:surface_card ~fg_c:sea_green ~border_c:indigo_border "Contribute";
          ];
          div ~style:Style.[ flex_row; items_center; gap 10; px 12; py 9; rounded_lg; bg surface_card; border ~width:1 ~color:indigo_border () ] [
            code ~style:Style.[ text_xs; color sea_green; flex_1 ] [ text "$ opam pin add quartz .../quartz.git#v4.4.4.4 -y" ];
            Dom.button
              ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-copy" install_cmd ]
              ~style:Style.[ px 10; py 4; rounded_md; bg surface_elev; color Palette.slate_200; border ~width:1 ~color:indigo_border (); text_xs; bold; cursor_pointer ]
              [ text "Copy" ];
          ];
        ];

        (* Right Hero Column: Above-the-Fold Interactive Multi-Renderer Studio *)
        Dom.div
          ~attrs:[ Dom.attr "data-qp-tabs-root" gid; Dom.attr "data-q-spotlight" "1" ]
          ~style:Style.[ p 20; rounded_2xl; bg surface_card; border ~width:1 ~color:indigo_border (); flex_col; gap 14 ]
          [
            div ~style:Style.[ flex_row; justify_between; items_center; gap 8 ] [
              span ~style:Style.[ text_xs; font_mono; color Palette.slate_400 ] [ text "One OCaml AST · 5 Compiled Targets" ];
              badge ~variant:Primary "INTERACTIVE";
            ];
            div ~style:Style.[ flex_row; flex_wrap; gap 6 ] [
              tab_button ~group:gid ~tab_id:"ocaml" ~active:true "OCaml";
              tab_button ~group:gid ~tab_id:"preview" ~active:false "Live UI";
              tab_button ~group:gid ~tab_id:"tui" ~active:false "TUI";
              tab_button ~group:gid ~tab_id:"html" ~active:false "HTML";
              tab_button ~group:gid ~tab_id:"md" ~active:false "Markdown";
              tab_button ~group:gid ~tab_id:"scene" ~active:false "Scene JSON";
            ];
            code_panel ~group:gid ~tab_id:"ocaml" ~visible:true ~title:"cluster_card.ml" ~lang:"ocaml" hero_snip.ocaml_code;
            Dom.div ~attrs:[ Dom.attr "data-qp-tab-pane" "preview"; Dom.attr "data-qp-tab-group" gid ] ~style:Style.[ hidden ] [ rendered_preview ];
            code_panel ~group:gid ~tab_id:"tui" ~visible:false ~title:"Terminal TUI" ~lang:"text" hero_snip.tui_output;
            code_panel ~group:gid ~tab_id:"html" ~visible:false ~title:"Compiled HTML" ~lang:"html" hero_snip.html_output;
            code_panel ~group:gid ~tab_id:"md" ~visible:false ~title:"Markdown" ~lang:"markdown" hero_snip.markdown_output;
            code_panel ~group:gid ~tab_id:"scene" ~visible:false ~title:"Scene AST" ~lang:"json" hero_snip.scene_json_output;
          ];
      ];

      (* 4 Balanced Bento Architecture Cards *)
      div
        ~attrs:[ Dom.attr "data-qp-bento" "1" ]
        ~style:Style.[ grid_cols 2; gap 20 ]
        [
          accent_card ~tilt:true
            ~accent:"seagreen"
            ~tag:"REACTIVITY"
            ~title:"Fine-Grained Signals, Promises & Context"
            ~subtitle:"Zero-VDOM Signals paired with ES2025 `Promise`, `Abort`, `Context`, `error_boundary`, `portal`, and `lazy_load`."
            [
              Dom.a ~href:(Site_config.href "/docs?ch=signals")
                ~style:Style.[ text_sm; bold; color sea_green; no_underline ]
                [ text "Read Reactivity Guide ->" ];
            ];
          accent_card ~tilt:true
            ~accent:"blue"
            ~tag:"API + SQL"
            ~title:"Full REST Api_router & Parameterized SQL"
            ~subtitle:"Mount `GET`/`POST`/`PUT`/`DELETE` sub-routers with `:param` extraction, error middleware, and SQLite/Postgres/IndexedDB."
            [
              Dom.a ~href:(Site_config.href "/backend")
                ~style:Style.[ text_sm; bold; color cobalt_blue; no_underline ]
                [ text "Open Live Backend Sandbox ->" ];
            ];
          accent_card ~tilt:true
            ~accent:"indigo"
            ~tag:"UI + A11Y"
            ~title:"OKLCH Contrast Math & Headless ARIA"
            ~subtitle:"Build-time WCAG 2.1 + APCA auditing, RK4 spring physics, magnetic pull, and WAI-ARIA keyboard primitives."
            [
              Dom.a ~href:(Site_config.href "/components")
                ~style:Style.[ text_sm; bold; color Palette.indigo_400; no_underline ]
                [ text "Inspect UI & Contrast Studio ->" ];
            ];
          accent_card ~tilt:true
            ~accent:"violet"
            ~tag:"TINYVM + 3D"
            ~title:"3.36 MB Containers, MirageOS & 3D"
            ~subtitle:"Ship a CI-verified static musl `FROM scratch` container (`3.36 MB`), a Solo5 unikernel, or a single-`.exe` desktop bundle alongside SVG charts and WebGPU 3D."
            [
              div ~style:Style.[ flex_row; flex_wrap; gap 16 ] [
                Dom.a ~href:(Site_config.href "/adapters")
                  ~style:Style.[ text_sm; bold; color sea_green; no_underline ]
                  [ text "TinyVM & Plugs ->" ];
                Dom.a ~href:(Site_config.href "/charts-3d")
                  ~style:Style.[ text_sm; bold; color soft_violet; no_underline ]
                  [ text "Charts & 3D ->" ];
              ];
            ];
        ];

      (* Clean Non-Colliding Metrics Row *)
      div
        ~attrs:[ Dom.attr "data-qp-grid-3" "1"; Dom.attr "data-qp-reveal" "1" ]
        ~style:Style.[ grid_cols 3; gap 18 ]
        [
          stat_card ~label:"FROM scratch Image" ~value:"3.36 MB" ~delta:"CI-Verified ELF" ~positive:true ();
          stat_card ~label:"Page Budget" ~value:"<= 64 kB" ~delta:"Minified SSG" ~positive:true ();
          stat_card ~label:"Handbook" ~value:"20 Chapters" ~delta:"Ctrl+K + OCaml 101" ~positive:true ();
        ];
    ])
