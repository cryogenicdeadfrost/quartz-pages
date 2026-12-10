(* lib/pages/page_docs.ml — True Sticky 3-Column Nuxt / NestJS / SolidJS Documentation Portal
   Left Sticky Categorized Tree (12 Deep Chapters), Center Prose with Parsed Inline `code`
   + Syntax-Highlighted Expressive Code Frames + API Tables + Tinted Callouts, Right Sticky TOC. *)

open Quartz
open Pages_core
open Pages_ui.Site_ui

let callout_icon = function
  | "tip" ->
    Dom.raw_html {|<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M12 2a7 7 0 0 0-4 12.7V17h8v-2.3A7 7 0 0 0 12 2z"/><path d="M9 21h6"/></svg>|}
  | "important" ->
    Dom.raw_html {|<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 8v4"/><path d="M12 16h.01"/></svg>|}
  | _ ->
    Dom.raw_html {|<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 16v-4"/><path d="M12 8h.01"/></svg>|}

let render_callout (c : Docs_catalog.callout) : Dom.node =
  let cls = "qp-callout qp-callout-" ^ c.kind in
  let title_col =
    match c.kind with
    | "tip" -> sea_green
    | "important" -> soft_violet
    | _ -> cobalt_blue
  in
  Dom.div ~class_:cls
    [
      div ~style:Style.[ flex_row; items_center; gap 6; text_xs; bold; color title_col; mb 6 ] [
        callout_icon c.kind;
        span [ text (String.uppercase_ascii c.kind ^ " · " ^ c.title) ];
      ];
      p ~style:Style.[ text_sm; color Palette.slate_200; m 0 ] (render_rich_prose c.body);
    ]

let render_api_table (rows : Docs_catalog.api_row list) : Dom.node =
  if rows = [] then Dom.empty
  else
    Dom.table ~class_:"qp-api-table"
      [
        thead [
          tr [
            th [ text "API / Module" ];
            th [ text "Signature / Kind" ];
            th [ text "Description" ];
          ];
        ];
        tbody
          (List.map
             (fun (r : Docs_catalog.api_row) ->
               tr [
                 td ~style:Style.[ color sea_green; font_mono; bold ] [ text r.symbol ];
                 td ~style:Style.[ color soft_violet; font_mono; text_xs ] [ text r.signature ];
                 td (render_rich_prose r.desc);
               ])
             rows);
      ]

let render_section (s : Docs_catalog.doc_section) : Dom.node =
  let code_node =
    match s.code with
    | None -> Dom.empty
    | Some src ->
      div ~style:Style.[ my 14 ] [
        expressive_code ?title:s.code_title ~lang:s.code_lang src;
      ]
  in
  section ~id:s.anchor ~style:Style.[ flex_col; gap 10; mt 32 ] [
    h2 ~style:Style.[ text_2xl; bold; color Palette.slate_50; m 0; pb 8; border_b ~width:1 ~color:indigo_border () ]
      [ text s.heading ];
    div ~style:Style.[ flex_col; gap 6 ]
      (List.map (fun para -> p (render_rich_prose para)) s.paragraphs);
    code_node;
    render_api_table s.api_rows;
    (match s.callout with Some c -> render_callout c | None -> Dom.empty);
  ]

let render _params =
  let first = List.hd Docs_catalog.chapters in
  let second = List.nth Docs_catalog.chapters 1 in
  let cats = Docs_catalog.categories () in
  let demo_ratio = Contrast.contrast_ratio Palette.slate_100 surface_card in
  let demo_lc = Float.abs (Contrast.apca_lc ~fg:Palette.slate_100 ~bg:surface_card) in
  shell ~wide:true ~active_id:"docs"
    (Dom.div ~class_:"qp-docs-grid" [
      (* 1. Left Sticky Hierarchical Sidebar *)
      aside ~class_:"qp-docs-sidebar" ~attrs:[ Dom.attr "aria-label" "Documentation Chapters" ]
        [
          div ~style:Style.[ flex_col; gap 20 ]
            (List.map
               (fun (cat_name, items) ->
                 div ~style:Style.[ flex_col; gap 4 ] [
                   span ~style:Style.[ text_xs; bold; color Palette.slate_400; px 10; mb 4 ]
                     [ text (String.uppercase_ascii cat_name) ];
                   div ~style:Style.[ flex_col; gap 2 ]
                     (List.map
                        (fun (ch : Docs_catalog.doc_chapter) ->
                          let is_first = ch.id = first.id in
                          Dom.button
                            ~attrs:
                              ([
                                 Dom.attr "type" "button";
                                 Dom.attr "class" "qp-docs-nav-btn";
                                 Dom.attr "data-qp-doc-nav" ch.id;
                               ]
                               @ (if is_first then [ Dom.attr "aria-current" "page" ] else []))
                            [ text ch.title ])
                        items);
                 ])
               cats);
        ];

      (* 2. Center Readable Prose Column *)
      article ~class_:"qp-docs-prose"
        [
          div ~attrs:[ Dom.attr "data-qp-doc-body" "1" ] [
            div ~style:Style.[ flex_row; items_center; gap 10; mb 10 ] [
              badge ~variant:Success first.badge_txt;
              span ~style:Style.[ text_xs; font_mono; color Palette.slate_400 ] [ text first.category ];
            ];
            h1 ~style:Style.[ text_4xl; bold; color Palette.slate_50; m 0; mb 14 ] [ text first.title ];
            p ~style:Style.[ text_lg; color Palette.slate_300; m 0 ] (render_rich_prose first.lead);
            div ~style:Style.[ flex_col; gap 8 ] (List.map render_section first.sections);
            div ~style:Style.[ flex_row; flex_wrap; justify_between; items_center; gap 12; mt 36; pt 20; border_t ~width:1 ~color:indigo_border () ] [
              div ~style:Style.[ flex_row; flex_wrap; gap 14; items_center ] [
                Dom.a ~href:(Site_config.site_repo_url ^ "/edit/main/lib/core/docs_catalog.ml")
                  ~style:Style.[ text_xs; color cobalt_blue; no_underline ]
                  [ text "Edit this chapter on GitHub ->" ];
                Dom.a ~href:(Site_config.href "/contribute")
                  ~style:Style.[ text_xs; color Palette.slate_300; no_underline ]
                  [ text "Report a doc bug" ];
              ];
              Dom.button
                ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-doc-nav" second.id ]
                ~style:Style.[ px 16; py 10; rounded_lg; bg surface_card; color sea_green; border ~width:1 ~color:indigo_border (); text_sm; bold; cursor_pointer ]
                [ text ("Next: " ^ second.title ^ " ->") ];
            ];
          ];

          (* Live WCAG + APCA Contrast Lab at bottom of Docs *)
          div ~id:"contrast-lab" ~style:Style.[ mt 48 ] [
            accent_card
              ~accent:"seagreen"
              ~tag:"CONTRAST LAB"
              ~title:"Interactive WCAG 2.1 + APCA Verifier"
              ~subtitle:"Test any foreground/background pair with the exact math Quartz runs during `quartz check`."
              [
                div ~style:Style.[ flex_row; flex_wrap; gap 16; items_center ] [
                  div ~style:Style.[ flex_col; gap 6 ] [
                    Dom.label ~for_:"qp-fg-pick" ~style:Style.[ text_xs; bold; color Palette.slate_300 ] [ text "Foreground" ];
                    Dom.input ~id:"qp-fg-pick" ~type_:"color" ~value:"#f1f5f9" ~attrs:[ Dom.attr "aria-label" "Foreground Color Picker" ] ();
                  ];
                  div ~style:Style.[ flex_col; gap 6 ] [
                    Dom.label ~for_:"qp-bg-pick" ~style:Style.[ text_xs; bold; color Palette.slate_300 ] [ text "Background" ];
                    Dom.input ~id:"qp-bg-pick" ~type_:"color" ~value:"#101426" ~attrs:[ Dom.attr "aria-label" "Background Color Picker" ] ();
                  ];
                  div
                    ~attrs:[ Dom.attr "data-qp-contrast-sample" "1" ]
                    ~style:Style.[ px 18; py 11; rounded_lg; bg surface_card; color Palette.slate_100; border ~width:1 ~color:indigo_border () ]
                    [ text "Sample UI Text Preview" ];
                ];
                p ~attrs:[ Dom.attr "data-qp-contrast-readout" "1" ]
                  ~style:Style.[ text_sm; font_mono; color sea_green; m 0 ]
                  [ textf "WCAG Ratio: %.2f:1 (AAA PASS) | APCA Lc: %.1f" demo_ratio demo_lc ];
              ];
          ];
        ];

      (* 3. Right Sticky "On This Page" TOC *)
      aside ~class_:"qp-docs-toc" ~attrs:[ Dom.attr "aria-label" "On This Page" ]
        [
          div ~style:Style.[ flex_col; gap 12 ] [
            span ~style:Style.[ text_xs; bold; color Palette.slate_400 ] [ text "ON THIS PAGE" ];
            div ~attrs:[ Dom.attr "data-qp-doc-toc" "1" ] ~style:Style.[ flex_col; gap 8 ]
              (List.map
                 (fun (s : Docs_catalog.doc_section) ->
                   Dom.a
                     ~href:("#" ^ s.anchor)
                     ~style:Style.[ text_xs; color Palette.slate_300; no_underline ]
                     [ text s.heading ])
                 first.sections);
            div ~style:Style.[ pt 14; mt 8; border_t ~width:1 ~color:indigo_border (); flex_col; gap 6 ] [
              span ~style:Style.[ text_xs; bold; color Palette.slate_400 ] [ text "RELEASE SPEC" ];
              span ~style:Style.[ text_xs; font_mono; color sea_green ] [ text ("Quartz " ^ Site_config.quartz_version) ];
              span ~style:Style.[ text_xs; font_mono; color Palette.slate_400 ] [ text "OCaml >= 4.14 · 0 Deps" ];
              Dom.a ~href:(Site_config.href "/ocaml-for-web") ~style:Style.[ text_xs; color sea_green; no_underline; pt 4 ] [ text "New to OCaml? Start here ->" ];
              Dom.a ~href:(Site_config.href "/contribute") ~style:Style.[ text_xs; color cobalt_blue; no_underline ] [ text "Report Bug / Edit Docs ->" ];
              Dom.a ~href:"#contrast-lab" ~style:Style.[ text_xs; color Palette.slate_300; no_underline ] [ text "Contrast Lab ->" ];
            ];
          ];
        ];
    ])
