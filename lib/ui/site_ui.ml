(* lib/ui/site_ui.ml — Sleek 2026 Glass Shell, Portal Ctrl+K Palette, Bento Cards & Magnetic CTAs *)

open Quartz
open Pages_core

let tab_button ~group ~tab_id ~active label_txt =
  let bg_col = if active then Palette.sky_400 else Palette.slate_800 in
  let fg_col = if active then Palette.slate_950 else Palette.slate_200 in
  Dom.button
    ~attrs:
      [
        Dom.attr "type" "button";
        Dom.attr "data-qp-tab-btn" tab_id;
        Dom.attr "data-qp-tab-group" group;
        Dom.attr "aria-pressed" (if active then "true" else "false");
      ]
    ~style:
      Style.[
        px 14;
        py 7;
        rounded_lg;
        bg bg_col;
        color fg_col;
        border ~width:0 ();
        text_xs;
        bold;
        cursor_pointer;
        transition_all;
      ]
    [ text label_txt ]

let code_panel ~group ~tab_id ~visible ?(lang = "ocaml") content =
  Dom.div
    ~attrs:
      [
        Dom.attr "data-qp-tab-pane" tab_id;
        Dom.attr "data-qp-tab-group" group;
      ]
    ~style:(if visible then [] else Style.[ hidden ])
    [
      Dom.div ~style:Style.[ flex_row; justify_end; mb 8 ] [
        Dom.button
          ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-copy" content ]
          ~style:
            Style.[
              px 12;
              py 5;
              rounded_md;
              bg Palette.slate_800;
              color Palette.sky_400;
              border ~width:1 ~color:Palette.slate_700 ();
              text_xs;
              bold;
              cursor_pointer;
            ]
          [ text "Copy" ];
      ];
      code_block ~lang content;
    ]

let page_intro ?(variant = Components.Primary) ~tag ~title ~subtitle () : Dom.node =
  div
    ~attrs:[ Dom.attr "data-qp-reveal" "1" ]
    ~style:Style.[ flex_col; gap 12; mb 6 ]
    [
      div ~style:Style.[ flex_row; items_center; gap 10 ] [
        badge ~variant tag;
      ];
      h1 ~style:Style.[ text_4xl; bold; color Palette.slate_50; m 0 ] [ text title ];
      p ~style:Style.[ text_base; color Palette.slate_300; m 0; max_w 740 ] [ text subtitle ];
    ]

let accent_card ?(tilt = false) ~(accent : string) ~(tag : string) ~(title : string) ~(subtitle : string) (children : Dom.node list) : Dom.node =
  let variant : Components.variant =
    match accent with
    | "emerald" -> Components.Success
    | "amber" -> Components.Warning
    | "rose" -> Components.Danger
    | _ -> Components.Primary
  in
  let attrs =
    [
      Dom.attr "data-qp-accent-card" accent;
      Dom.attr "data-q-spotlight" "1";
      Dom.attr "data-qp-reveal" "1";
    ]
    @ (if tilt then [ Dom.attr "data-qp-tilt" "1" ] else [])
  in
  Dom.div
    ~attrs
    ~style:
      Style.[
        p 24;
        rounded_xl;
        bg Palette.slate_900;
        border ~width:1 ~color:Palette.slate_800 ();
        flex_col;
        gap 14;
      ]
    [
      div ~style:Style.[ flex_row; justify_between; items_center; gap 12 ] [
        h3 ~style:Style.[ text_lg; bold; color Palette.slate_50; m 0 ] [ text title ];
        badge ~variant tag;
      ];
      p ~style:Style.[ text_sm; color Palette.slate_300; m 0 ] [ text subtitle ];
      div ~style:Style.[ flex_col; gap 12 ] children;
    ]

let magnetic_link ~href ~bg_c ~fg_c ?border_c label_txt =
  let b_style =
    match border_c with
    | Some c -> [ Style.border ~width:1 ~color:c () ]
    | None -> []
  in
  Dom.a
    ~href
    ~attrs:[ Dom.attr "data-q-magnetic" "1" ]
    ~style:
      (Style.[
         px 20;
         py 11;
         rounded_lg;
         bg bg_c;
         color fg_c;
         bold;
         text_sm;
         no_underline;
       ]
       @ b_style)
    [ text label_txt ]

let snippet_card (s : Snippet_catalog.snippet) : Dom.node =
  let gid = "snip-" ^ s.id in
  accent_card
    ~accent:"cyan"
    ~tag:s.category
    ~title:s.title
    ~subtitle:s.summary
    [
      Dom.div
        ~attrs:[ Dom.attr "data-qp-tabs-root" gid ]
        ~style:Style.[ flex_col; gap 14 ]
        [
          Dom.div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
            tab_button ~group:gid ~tab_id:"ocaml" ~active:true "OCaml Source";
            tab_button ~group:gid ~tab_id:"tui" ~active:false "Terminal TUI";
            tab_button ~group:gid ~tab_id:"html" ~active:false "HTML DOM";
            tab_button ~group:gid ~tab_id:"md" ~active:false "Markdown";
            tab_button ~group:gid ~tab_id:"scene" ~active:false "Scene JSON";
          ];
          code_panel ~group:gid ~tab_id:"ocaml" ~visible:true ~lang:"ocaml" s.ocaml_code;
          code_panel ~group:gid ~tab_id:"tui" ~visible:false ~lang:"text" s.tui_output;
          code_panel ~group:gid ~tab_id:"html" ~visible:false ~lang:"html" s.html_output;
          code_panel ~group:gid ~tab_id:"md" ~visible:false ~lang:"markdown" s.markdown_output;
          code_panel ~group:gid ~tab_id:"scene" ~visible:false ~lang:"json" s.scene_json_output;
        ];
    ]

let nav_link_node ~(active_id : string) (item : Site_config.nav_item) =
  let target = Site_config.href item.path in
  let is_cur = item.id = active_id in
  let link_style =
    if is_cur then
      Style.[
        px 12;
        py 7;
        rounded_lg;
        bg Palette.sky_400;
        color Palette.slate_950;
        text_sm;
        bold;
        no_underline;
      ]
    else
      Style.[
        px 11;
        py 7;
        rounded_lg;
        color Palette.slate_200;
        text_sm;
        no_underline;
      ]
  in
  let attrs =
    [ Dom.attr "data-qp-nav-link" item.id ]
    @ (if is_cur then [ Dom.attr "data-qp-nav-active" "1" ] else [])
  in
  Dom.a ~href:target ~prefetch:true ~attrs ~style:link_style [ text item.label ]

let theme_dot ~theme_id ~hex_bg ~aria_lbl =
  Dom.button
    ~attrs:
      [
        Dom.attr "type" "button";
        Dom.attr "data-qp-theme-dot" theme_id;
        Dom.attr "aria-label" aria_lbl;
        Dom.attr "title" aria_lbl;
      ]
    ~style:Style.[ bg (`Hex hex_bg) ]
    []

let command_palette_portal () : Dom.node =
  portal ~target:"body"
    [
      Dom.div
        ~attrs:[ Dom.attr "data-qp-cmdk-backdrop" "1" ]
        ~style:Style.[ hidden ]
        [
          Dom.div
            ~attrs:[ Dom.attr "data-qp-cmdk-box" "1"; Dom.attr "role" "dialog"; Dom.attr "aria-label" "Quick Command Palette" ]
            [
              div ~style:Style.[ p 14; border_b ~width:1 ~color:Palette.slate_800 (); flex_row; items_center; gap 10 ] [
                Dom.input
                  ~id:"qp-cmdk-input"
                  ~type_:"text"
                  ~placeholder:"Jump to page or switch theme... (Esc to close)"
                  ~style:Style.[ flex_1; p 8; rounded_md; bg Palette.slate_950; color Palette.slate_100; border ~width:1 ~color:Palette.slate_700 (); text_sm ]
                  ();
                Dom.button
                  ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-cmdk-close" "1" ]
                  ~style:Style.[ px 10; py 6; rounded_md; bg Palette.slate_800; color Palette.slate_200; border ~width:0 (); text_xs; bold; cursor_pointer ]
                  [ text "ESC" ];
              ];
              div ~attrs:[ Dom.attr "data-qp-cmdk-list" "1" ] ~style:Style.[ p 10; flex_col; gap 4 ]
                (List.map
                   (fun (it : Site_config.nav_item) ->
                     Dom.a
                       ~href:(Site_config.href it.path)
                       ~attrs:[ Dom.attr "data-qp-cmdk-item" (String.lowercase_ascii (it.label ^ " " ^ it.title)) ]
                       ~style:Style.[ px 12; py 9; rounded_md; flex_row; justify_between; items_center; color Palette.slate_100; text_sm; no_underline ]
                       [
                         span ~style:Style.[ bold ] [ text it.label ];
                         span ~style:Style.[ text_xs; font_mono; color Palette.slate_400 ] [ text it.path ];
                       ])
                   Site_config.nav_items);
            ];
        ];
    ]

let shell ~(active_id : string) (content : Dom.node) : Dom.node =
  let bp = Site_config.get_base_path () in
  let sw_url = Site_config.href "/sw.js" in
  let theme_url = "theme.css" in
  let client_js_url = Site_config.href "/sandbox-client.js" in
  div
    ~attrs:
      [
        Dom.attr "data-qp-shell" "1";
        Dom.attr "data-qp-base" bp;
        Dom.attr "data-qp-sw" sw_url;
        Dom.attr "data-qp-active" active_id;
      ]
    ~style:
      Style.[
        h_screen;
        bg Palette.slate_950;
        color Palette.slate_100;
        font_sans;
        flex_col;
        justify_between;
      ]
    [
      Dom.el "link" ~attrs:[ Dom.attr "rel" "stylesheet"; Dom.attr "href" theme_url ] [];
      Dom.div ~attrs:[ Dom.attr "data-qp-cursor-orb" "1"; Dom.attr "aria-hidden" "true" ] [];
      header
        ~attrs:[ Dom.attr "data-qp-header" "1" ]
        ~style:
          Style.[
            bg Palette.slate_900;
            px 28;
            py 14;
            flex_row;
            flex_wrap;
            justify_between;
            items_center;
            gap 16;
          ]
        [
          div ~style:Style.[ flex_row; items_center; gap 12 ] [
            Dom.a
              ~href:(Site_config.href "/")
              ~attrs:[ Dom.attr "data-qp-brand" "1" ]
              ~style:Style.[ flex_row; items_center; gap 10; no_underline; color Palette.slate_50 ]
              [
                badge ~variant:Primary ("QUARTZ " ^ Site_config.quartz_version);
                span ~style:Style.[ text_lg; bold; color Palette.slate_50 ] [ text "Studio" ];
              ];
          ];
          nav ~attrs:[ Dom.attr "aria-label" "Main Navigation" ]
            ~style:Style.[ flex_row; flex_wrap; items_center; gap 4 ]
            (List.map (nav_link_node ~active_id) Site_config.nav_items);
          div ~style:Style.[ flex_row; items_center; gap 10 ] [
            div ~style:Style.[ flex_row; items_center; gap 6; px 8; py 5; rounded_full; bg Palette.slate_950; border ~width:1 ~color:Palette.slate_800 () ] [
              theme_dot ~theme_id:"cyan" ~hex_bg:"#38bdf8" ~aria_lbl:"Cyan Theme";
              theme_dot ~theme_id:"emerald" ~hex_bg:"#34d399" ~aria_lbl:"Emerald Theme";
              theme_dot ~theme_id:"violet" ~hex_bg:"#a78bfa" ~aria_lbl:"Violet Theme";
              theme_dot ~theme_id:"coral" ~hex_bg:"#fb7185" ~aria_lbl:"Coral Theme";
            ];
            Dom.button
              ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-cmdk-open" "1"; Dom.attr "aria-label" "Open Command Palette" ]
              ~style:Style.[ px 10; py 6; rounded_lg; bg Palette.slate_800; color Palette.slate_200; border ~width:1 ~color:Palette.slate_700 (); text_xs; font_mono; cursor_pointer ]
              [ text "Ctrl+K" ];
            Dom.a
              ~href:Site_config.repo_url
              ~style:
                Style.[
                  px 12;
                  py 6;
                  rounded_lg;
                  bg Palette.indigo_600;
                  color Palette.white;
                  text_xs;
                  bold;
                  no_underline;
                ]
              [ text "GitHub ->" ];
          ];
        ];
      main ~style:Style.[ flex_1; max_w 1180; w_full; mx_auto; px 28; py 40 ] [ content ];
      footer
        ~style:
          Style.[
            bg Palette.slate_900;
            border_t ~width:1 ~color:Palette.slate_800 ();
            px 28;
            py 22;
            flex_row;
            flex_wrap;
            justify_between;
            items_center;
            gap 12;
            text_xs;
            color Palette.slate_300;
          ]
        [
          span [ text ("Built strictly on Quartz " ^ Site_config.quartz_version ^ " (github.com/cryogenicdeadfrost/quartz)") ];
          span ~attrs:[ Dom.attr "data-qp-runtime-pill" "1" ]
            ~style:Style.[ font_mono; color Palette.emerald_400 ]
            [ text "Mode: Ready" ];
        ];
      command_palette_portal ();
      Dom.div
        ~attrs:[ Dom.attr "data-qp-toast" "1"; Dom.attr "role" "status"; Dom.attr "aria-live" "polite" ]
        ~style:Style.[ hidden ]
        [];
      Dom.el "script"
        ~attrs:[ Dom.attr "src" client_js_url; Dom.attr "defer" "defer" ]
        [];
    ]
