(* lib/pages/page_graphics.ml — All 8 Pure-SVG Charts, RK4 Springs & WebGPU/WebGL2 3D Lab *)

open Quartz
open Pages_ui.Site_ui

let render _params =
  let spring_css, spring_ms = Style.spring_solve ~stiffness:220.0 ~damping:20.0 ~mass:1.0 () in
  let torus_scene =
    Scene3d.create
      ~renderer:`WebGL2
      ~background:"#020617"
      [
        Scene3d.mesh
          ~geometry:(Scene3d.Torus { radius = 1.15; tube = 0.36 })
          ~material:(Scene3d.Pbr { color = "#38bdf8"; metalness = 0.7; roughness = 0.2; emissive = "#000000" })
          ();
      ]
  in
  let webgpu_scene =
    Scene3d.create
      ~renderer:`WebGPU
      ~background:"#020617"
      [
        Scene3d.mesh
          ~geometry:(Scene3d.Sphere { radius = 1.25; segments = 24 })
          ~material:(Scene3d.Pbr { color = "#34d399"; metalness = 0.6; roughness = 0.25; emissive = "#000000" })
          ();
      ]
  in
  shell ~active_id:"graphics"
    (div ~style:Style.[ flex_col; gap 40 ] [
      page_intro
        ~variant:Warning
        ~tag:"DATA VIZ, MOTION & 3D"
        ~title:"Pure-SVG Charts, RK4 Springs & WebGPU/WebGL2"
        ~subtitle:"Zero-dependency vector charts rendered server-side alongside 60fps WebGPU WGSL and WebGL2 shaders, RK4 spring physics, and magnetic cursor pull."
        ();

      div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 20 ] [
        accent_card
          ~accent:"cyan"
          ~tag:"PURE SVG"
          ~title:"Area, Bar & Multi-Line Charts"
          ~subtitle:"Rendered cleanly with zero Chart.js or D3 overhead."
          [
            div ~style:Style.[ flex_col; gap 16 ] [
              area_chart ~width:440 ~height:120 ~color:"#38bdf8"
                [ 22.0; 34.0; 29.0; 48.0; 62.0; 58.0; 81.0; 94.0 ];
              bar_chart ~width:440 ~height:120 ~fill:"#a78bfa"
                [ ("SSR", 92.0); ("WAL", 76.0); ("SQL", 84.0); ("Edge", 97.0) ];
              multi_line_chart ~width:440 ~height:120
                [
                  ("OCaml", "#34d399", [ 1.2; 1.3; 1.1; 1.4; 1.2 ]);
                  ("Node", "#fbbf24", [ 8.4; 11.2; 9.8; 14.1; 12.6 ]);
                ];
            ];
          ];

        accent_card
          ~accent:"emerald"
          ~tag:"ANALYTICS"
          ~title:"Donut, Radar, Heatmap & Candlestick"
          ~subtitle:"Financial OHLC, multi-axis scoring, and dense matrix heatmaps."
          [
            div ~style:Style.[ flex_col; gap 16 ] [
              div ~style:Style.[ flex_row; flex_wrap; gap 16; items_center ] [
                donut_ring ~size:110 ~color:"#34d399" ~pct:98.4 ~label:"WCAG Pass" ();
                radar_chart ~size:170 ~color:"#38bdf8"
                  [ ("SSR", 0.96); ("SQL", 0.9); ("A11y", 1.0); ("3D", 0.88); ("Edge", 0.94) ];
              ];
              heatmap ~cols:8
                [ 0.1; 0.3; 0.7; 0.9; 0.4; 0.8; 0.95; 0.6; 0.2; 0.5; 0.88; 0.74; 0.31; 0.66; 0.92; 0.81 ];
              candlestick_chart ~width:440 ~height:110
                [ (100.0, 114.0, 98.0, 111.0); (111.0, 118.0, 107.0, 116.0); (116.0, 119.0, 109.0, 112.0); (112.0, 126.0, 110.0, 124.0) ];
            ];
          ];
      ];

      div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 20 ] [
        accent_card
          ~accent:"violet"
          ~tag:"WEBGL2"
          ~title:"Declarative 3D Scene (WebGL2 Torus)"
          ~subtitle:"OCaml Scene3d AST hydrated to a 60fps PBR shader loop."
          [ canvas3d ~width:460 ~height:260 torus_scene ];

        accent_card
          ~accent:"amber"
          ~tag:"WEBGPU WGSL"
          ~title:"Declarative 3D Scene (WebGPU Sphere)"
          ~subtitle:"Native WGSL pipeline when navigator.gpu is available, with automatic WebGL2 fallback."
          [ canvas3d ~width:460 ~height:260 webgpu_scene ];
      ];

      accent_card
        ~accent:"rose"
        ~tag:"MOTION PHYSICS"
        ~title:"RK4 Spring Physics Solver & Magnetic Cursor Pull"
        ~subtitle:"Solved numerically in OCaml to emit exact CSS linear(...) keyframes."
        [
          div ~style:Style.[ flex_col; gap 14 ] [
            div ~style:Style.[ flex_row; flex_wrap; gap 14; items_center ] [
              div
                ~attrs:[ Dom.attr "data-q-magnetic" "1" ]
                ~style:Style.[ px 18; py 11; rounded_lg; bg Palette.indigo_600; color Palette.white; bold; text_sm; cursor_pointer ]
                [ text "Hover for Magnetic Pull ([data-q-magnetic='1'])" ];
              span ~style:Style.[ text_xs; font_mono; color Palette.emerald_400 ]
                [ textf "Settled Duration: %d ms" spring_ms ];
            ];
            code_block ~lang:"css" spring_css;
          ];
        ];
    ])
