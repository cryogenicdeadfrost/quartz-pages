(* lib/pages/page_playground.ml — 6 Starter Templates (`quartz create`) + Snippet Explorer *)

open Quartz
open Pages_core
open Pages_ui.Site_ui

let render _params =
  let template_cards =
    List.map
      (fun (t : Scaffolder.template_info) ->
        spotlight_card
          ~title:t.title
          ~subtitle:t.description
          ~right:(badge ~variant:Success t.id)
          [
            div ~style:Style.[ flex_col; gap 10 ] [
              span ~style:Style.[ text_xs; font_mono; color Palette.sky_400 ] [ text ("Stack: " ^ t.stack) ];
              code_block ~lang:"bash" (Printf.sprintf "dune exec quartz -- create %s ./my-%s" t.id t.id);
            ];
          ])
      Scaffolder.available_templates
  in
  let snippet_cards = List.map snippet_card Snippet_catalog.catalog in
  shell ~active_id:"playground"
    (div ~style:Style.[ flex_col; gap 28 ] [
      div ~style:Style.[ flex_col; gap 8 ] [
        badge ~variant:Primary "TEMPLATES & CODE EXPLORER";
        h1 ~style:Style.[ text_3xl; bold; m 0 ] [ text "Project Builders & Multi-Renderer Snippets" ];
        p ~style:Style.[ color Palette.slate_300; m 0 ] [
          text "Pick any of the 6 starter templates below or inspect every Quartz snippet rendered to Terminal TUI, HTML DOM, Markdown, and Scene JSON."
        ];
      ];

      div ~style:Style.[ grid_cols 2; gap 16 ] template_cards;

      div ~style:Style.[ flex_col; gap 8 ] [
        badge ~variant:Success "MULTI-RENDERER SNIPPETS";
        h2 ~style:Style.[ text_2xl; bold; m 0 ] [ text "Runnable OCaml Patterns" ];
      ];

      div ~style:Style.[ flex_col; gap 16 ] snippet_cards;
    ])
