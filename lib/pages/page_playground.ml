(* lib/pages/page_playground.ml — 6 Starter Templates + Lightweight Multi-Renderer Code Studio (<= 64 kB) *)

open Quartz
open Pages_core
open Pages_ui.Site_ui

let render _params =
  let first_snip = List.hd Snippet_catalog.catalog in
  let accents = [| "seagreen"; "blue"; "violet"; "indigo"; "seagreen"; "blue" |] in
  let template_cards =
    List.mapi
      (fun i (t : Scaffolder.template_info) ->
        let acc = accents.(i mod Array.length accents) in
        accent_card ~tilt:true
          ~accent:acc
          ~tag:t.id
          ~title:t.title
          ~subtitle:t.description
          [
            span ~style:Style.[ text_xs; font_mono; color sea_green ] [ text ("Stack: " ^ t.stack) ];
            Dom.div ~class_:"qp-template-cmd" [
              expressive_code ~title:"cli" ~lang:"bash" (Printf.sprintf "quartz create %s ./app" t.id);
            ];
          ])
      Scaffolder.available_templates
  in
  shell ~active_id:"playground"
    (div ~style:Style.[ flex_col; gap 40 ] [
      page_intro
        ~variant:Primary
        ~tag:"PROJECT BUILDERS & CODE STUDIO"
        ~title:"Scaffold in Seconds. Inspect Every Renderer."
        ~subtitle:"Choose any of the 6 built-in starter templates or browse the multi-renderer snippet catalog loaded cleanly from `api/catalog.json` to stay well under the 64 kB page budget."
        ();

      div
        ~attrs:[ Dom.attr "data-qp-grid-3" "1" ]
        ~style:Style.[ grid_cols 3; gap 18 ]
        template_cards;

      accent_card
        ~accent:"violet"
        ~tag:"INTERACTIVE CATALOG"
        ~title:"Multi-Renderer Snippet Explorer"
        ~subtitle:"Select any OCaml pattern below to view its live compiled Terminal TUI, HTML DOM, Markdown, and Scene JSON outputs."
        [
          div ~style:Style.[ flex_row; flex_wrap; gap 8 ]
            (List.mapi
               (fun i (s : Snippet_catalog.snippet) ->
                 let bg_c = if i = 0 then sea_green_solid else surface_elev in
                 let fg_c = if i = 0 then Palette.slate_950 else Palette.slate_200 in
                 let bdr_c = if i = 0 then sea_green else indigo_border in
                 Dom.button
                   ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-catalog-select" s.id ]
                   ~style:Style.[ px 12; py 7; rounded_lg; bg bg_c; color fg_c; border ~width:1 ~color:bdr_c (); text_xs; bold; cursor_pointer ]
                   [ text s.title ])
               Snippet_catalog.catalog);
          div ~attrs:[ Dom.attr "data-qp-catalog-viewer" "1" ] [
            snippet_card first_snip;
          ];
        ];
    ])
