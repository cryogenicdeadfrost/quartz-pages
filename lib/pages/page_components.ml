(* lib/pages/page_components.ml — Interactive UI & WAI-ARIA Component Showcase *)

open Quartz
open Pages_ui.Site_ui

let render _params =
  let tab_spec : Headless.tab_spec list = [
    {
      id = "signals-tab";
      label = "Signals";
      panel = (fun () -> p ~style:Style.[ color Palette.slate_200; m 0 ] [ text "ArrowLeft / ArrowRight keys cycle WAI-ARIA tabs cleanly with roving tabindex." ]);
    };
    {
      id = "a11y-tab";
      label = "Focus & ARIA";
      panel = (fun () -> p ~style:Style.[ color Palette.slate_200; m 0 ] [ text "Modals trap Tab focus inside [data-q-trap-focus='1'] and dismiss on Escape." ]);
    };
    {
      id = "css-tab";
      label = "OKLCH Style";
      panel = (fun () -> p ~style:Style.[ color Palette.slate_200; m 0 ] [ text "Scoped atomic utility classes deduplicate CSS rules automatically across pages." ]);
    };
  ] in
  let step_items = [
    ("v4.0.0", "Pure Core Split", "Decoupled quartz.core from Unix & Threads.");
    ("v4.2.1", "Universal NPM Plug", "Added dynamic esm.sh + Node NDJSON worker transport.");
    ("v4.2.2", "SQLite / PG / Redis", "Added Quartz.Sql dialect compiler and Db_driver.");
  ] in
  shell ~active_id:"components"
    (div ~style:Style.[ flex_col; gap 24 ] [
      div ~style:Style.[ flex_col; gap 8 ] [
        badge ~variant:Success "COMPONENT STUDIO";
        h1 ~style:Style.[ text_3xl; bold; m 0 ] [ text "UI Kit & Headless WAI-ARIA Primitives" ];
        p ~style:Style.[ color Palette.slate_300; m 0 ] [
          text "Test interactive buttons, badges, modals, keyboard-accessible tabs, accordions, comboboxes, listboxes, data tables, and live contrast checks."
        ];
      ];

      spotlight_card
        ~title:"Interactive Button & Badge Variant Lab"
        ~subtitle:"Toggle variants dynamically and copy the matching Quartz OCaml expression"
        [
          div ~style:Style.[ flex_col; gap 14 ] [
            div ~style:Style.[ flex_row; flex_wrap; gap 10; items_center ] [
              btn ~variant:Primary "Primary Action";
              btn ~variant:Success "Deploy Passing";
              btn ~variant:Warning "Rate Limit Near";
              btn ~variant:Danger "Revoke Session";
              badge ~variant:Primary "NEW v4.2.2";
              contrast_badge ~bg_color:Palette.indigo_600 "Auto Contrast Ink";
            ];
            code_block ~lang:"ocaml"
{|btn ~variant:Primary "Primary Action";;
contrast_badge ~bg_color:Palette.indigo_600 "Auto Contrast Ink"|};
          ];
        ];

      div ~style:Style.[ grid_cols 2; gap 16 ] [
        spotlight_card
          ~title:"Headless WAI-ARIA Tabs & Accordion"
          ~subtitle:"Built with Quartz.Headless (keyboard arrow navigation + semantic <details>)"
          [
            div ~style:Style.[ flex_col; gap 14 ] [
              Headless.tabs
                ~group_id:"comp-demo-tabs"
                ~active_id:"signals-tab"
                ~bar_style:Style.[ flex_row; gap 8 ]
                ~tab_style:(fun is_active ->
                  let bg_col = if is_active then Palette.sky_500 else Palette.slate_800 in
                  let fg_col = if is_active then Palette.slate_950 else Palette.slate_200 in
                  Style.[
                    px 12;
                    py 6;
                    rounded_md;
                    border ~width:0 ();
                    cursor_pointer;
                    bg bg_col;
                    color fg_col;
                    bold;
                  ])
                ~panel_style:Style.[ p 14; rounded_md; bg Palette.slate_950; border ~width:1 ~color:Palette.slate_800 () ]
                tab_spec;
              Headless.accordion_item
                ~open_:true
                ~summary_style:Style.[ font_bold; color Palette.sky_400; cursor_pointer ]
                ~panel_style:Style.[ pt 8; color Palette.slate_300 ]
                ~summary_kids:[ text "Zero-JS Progressive Disclosure (<details>)" ]
                [ text "Renders open/collapsible panels natively even with JavaScript completely disabled." ];
            ];
          ];

        spotlight_card
          ~title:"Combobox, Listbox & Tooltip"
          ~subtitle:"WAI-ARIA combobox filtering and focus-managed listbox controls"
          [
            div ~style:Style.[ flex_col; gap 12 ] [
              Headless.combobox
                ~id:"target-combo"
                ~list_id:"target-combo-list"
                ~value:"GitHub Pages"
                ~expanded:false
                ~placeholder:"Search deploy targets..."
                [ ("GitHub Pages", true); ("Cloudflare Workers", false); ("Vercel Edge", false); ("Docker + Fly.io", false) ];
              Headless.listbox
                ~id:"driver-listbox"
                ~aria_label:"Database Backends"
                [
                  ("Node 22 node:sqlite", true, None);
                  ("PostgreSQL (pg)", false, None);
                  ("Turso / LibSQL Hrana", false, None);
                  ("Pure-OCaml Embedded WAL", false, None);
                ];
              Headless.tooltip
                ~trigger_id:"wcag-tip-btn"
                ~tip_id:"wcag-tip-box"
                ~text:"Verified >= 4.5:1 WCAG AA ratio"
                (badge ~variant:Success "Hover for A11y Info");
            ];
          ];
      ];

      spotlight_card
        ~title:"Data Views, Progress & Stepper"
        ~subtitle:"Sortable data tables, progress meters, alerts, and release timelines"
        [
          div ~style:Style.[ flex_col; gap 16 ] [
            alert ~variant:Primary ~title:"WCAG + APCA Verified"
              "All components on this page passed contrast checking with 0 violations.";
            stepper ~current_step:2 [ "Core AST"; "WAI-ARIA"; "SQL Driver"; "GitHub Pages" ];
            progress_bar ~label:"Test Suite Coverage" ~pct:100.0 ~color:Palette.emerald_500 ();
            data_table
              ~columns:[
                ("Module", fun (m, _, _, _) -> text m);
                ("Package", fun (_, p, _, _) -> text p);
                ("Runtime", fun (_, _, r, _) -> text r);
                ("Status", fun (_, _, _, s) -> badge ~variant:Success s);
              ]
              ~rows:[
                ("Signal / Resource", "quartz.core", "All Targets", "Stable");
                ("Sql / Db_driver", "quartz.core + unix", "SQLite / PG / Redis", "Stable");
                ("Scene3d (WGSL)", "quartz.browser", "WebGPU / WebGL2", "Stable");
                ("Npm_plug / Worker", "quartz.core + unix", "esm.sh + Node.js", "Stable");
              ];
            timeline step_items;
          ];
        ];
    ])
