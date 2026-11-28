(* lib/pages/page_graphics.ml — Pure-SVG Charts, Centered WebGL2/WebGPU 3D & RK4 Springs *)

open Quartz
open Pages_ui.Site_ui

let render _params =
  let spring_css, spring_ms = Style.spring_solve ~stiffness:220.0 ~damping:20.0 ~mass:1.0 () in
  let centered_cam =
    Scene3d.perspective_camera ~fov:45.0 ~pos:(0.0, 0.0, 4.1) ~look_at:(0.0, 0.0, 0.0) ()
  in
  let torus_scene =
    Scene3d.create
      ~renderer:`WebGL2
      ~camera:centered_cam
      ~background:"#090b14"
      [
        Scene3d.mesh
          ~geometry:(Scene3d.Torus { radius = 1.05; tube = 0.34 })
          ~material:(Scene3d.Pbr { color = "#2dd4bf"; metalness = 0.7; roughness = 0.22; emissive = "#000000" })
          ();
      ]
  in
  let webgpu_scene =
    Scene3d.create
      ~renderer:`WebGPU
      ~camera:centered_cam
      ~background:"#090b14"
      [
        Scene3d.mesh
          ~geometry:(Scene3d.Sphere { radius = 1.15; segments = 24 })
          ~material:(Scene3d.Pbr { color = "#818cf8"; metalness = 0.6; roughness = 0.25; emissive = "#000000" })
          ();
      ]
  in
  shell ~active_id:"graphics"
    (div ~style:Style.[ flex_col; gap 40 ] [
      page_intro
        ~variant:Primary
        ~tag:"CHARTS & 3D"
        ~title:"Pure-SVG Charts, RK4 Springs & WebGPU/WebGL2"
        ~subtitle:"Zero-dependency vector charts rendered server-side alongside centered 60fps WebGPU WGSL and WebGL2 shaders, RK4 spring physics, and magnetic cursor pull."
        ();

      div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 20 ] [
        accent_card
          ~accent:"blue"
          ~tag:"PURE SVG"
          ~title:"Area, Bar & Multi-Line Charts"
          ~subtitle:"Rendered cleanly on the server with zero Chart.js or D3 overhead."
          [
            div ~style:Style.[ flex_col; gap 16 ] [
              area_chart ~width:440 ~height:120 ~color:"#2dd4bf"
                [ 22.0; 34.0; 29.0; 48.0; 62.0; 58.0; 81.0; 94.0 ];
              bar_chart ~width:440 ~height:120 ~fill:"#818cf8"
                [ ("SSR", 92.0); ("WAL", 76.0); ("SQL", 84.0); ("Edge", 97.0) ];
              multi_line_chart ~width:440 ~height:120
                [
                  ("OCaml", "#2dd4bf", [ 1.2; 1.3; 1.1; 1.4; 1.2 ]);
                  ("Node", "#a78bfa", [ 8.4; 11.2; 9.8; 14.1; 12.6 ]);
                ];
            ];
          ];

        accent_card
          ~accent:"seagreen"
          ~tag:"ANALYTICS"
          ~title:"Donut, Radar, Heatmap & Candlestick"
          ~subtitle:"Financial OHLC, multi-axis scoring, and dense matrix heatmaps."
          [
            div ~style:Style.[ flex_col; gap 18 ] [
              div ~style:Style.[ flex_row; flex_wrap; justify_around; items_center; gap 16; py 6 ] [
                donut_ring ~size:120 ~color:"#2dd4bf" ~pct:98.4 ~label:"WCAG Pass" ();
                radar_chart ~size:180 ~color:"#60a5fa"
                  [ ("SSR", 96.0); ("SQL", 90.0); ("A11y", 100.0); ("3D", 88.0); ("Edge", 94.0) ];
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
          ~accent:"indigo"
          ~tag:"WEBGL2"
          ~title:"Declarative 3D Scene (WebGL2 Torus)"
          ~subtitle:"Centered OCaml `Scene3d` AST hydrated to a 60fps PBR shader loop."
          [
            div ~style:Style.[ mt 4 ] [ canvas3d ~width:460 ~height:260 torus_scene ];
          ];

        accent_card
          ~accent:"violet"
          ~tag:"WEBGPU"
          ~title:"Declarative 3D Scene (WebGPU Sphere)"
          ~subtitle:"Native WGSL pipeline with automatic WebGL2 fallback when `navigator.gpu` is absent."
          [
            div ~style:Style.[ mt 4 ] [ canvas3d ~width:460 ~height:260 webgpu_scene ];
          ];
      ];

      accent_card
        ~accent:"seagreen"
        ~tag:"SPRINGS"
        ~title:"RK4 Spring Physics Solver & Magnetic Cursor Pull"
        ~subtitle:"Solved numerically in OCaml via `Style.spring_solve` to emit CSS `linear(...)` timing curves."
        [
          div ~style:Style.[ flex_col; gap 14 ] [
            div ~style:Style.[ flex_row; flex_wrap; gap 14; items_center ] [
              div
                ~attrs:[ Dom.attr "data-q-magnetic" "1" ]
                ~style:Style.[ px 18; py 11; rounded_lg; bg Palette.indigo_600; color Palette.white; bold; text_sm; cursor_pointer ]
                [ text "Hover for Magnetic Pull" ];
              span ~style:Style.[ text_xs; font_mono; color sea_green ]
                [ textf "Settled Duration: %d ms" spring_ms ];
            ];
            expressive_code ~title:"spring-curve.css" ~lang:"css" spring_css;
          ];
        ];
    ])
