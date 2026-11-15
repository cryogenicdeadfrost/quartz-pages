(* lib/ui/site_ui.ml — Responsive Shell Layout, Interactive Tabbed Snippet Card & Audit Badges *)

open Quartz
open Pages_core

let tab_button ~group ~tab_id ~active label_txt =
  let bg_col = if active then Palette.sky_500 else Palette.slate_800 in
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
        px 12;
        py 6;
        rounded_md;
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
      Dom.div ~style:Style.[ flex_row; justify_end; mb 6 ] [
        Dom.button
          ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-copy" content ]
          ~style:
            Style.[
              px 10;
              py 4;
              rounded_md;
              bg Palette.slate_800;
              color Palette.sky_400;
              border ~width:0 ();
              text_xs;
              cursor_pointer;
            ]
          [ text "Copy" ];
      ];
      code_block ~lang content;
    ]

let snippet_card (s : Snippet_catalog.snippet) : Dom.node =
  let gid = "snip-" ^ s.id in
  spotlight_card
    ~title:s.title
    ~subtitle:s.summary
    ~right:(badge ~variant:Primary s.category)
    [
      Dom.div
        ~attrs:[ Dom.attr "data-qp-tabs-root" gid ]
        ~style:Style.[ flex_col; gap 12 ]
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

let accent_card ~(accent : string) ~(tag : string) ~(title : string) ~(subtitle : string) (children : Dom.node list) : Dom.node =
  let variant : Components.variant =
    match accent with
    | "emerald" -> Components.Success
    | "amber" -> Components.Warning
    | "rose" -> Components.Danger
    | _ -> Components.Primary
  in
  let border_c =
    match accent with
    | "emerald" -> Palette.emerald_600
    | "violet" -> Palette.violet_500
    | "amber" -> Palette.amber_500
    | "rose" -> Palette.rose_500
    | _ -> Palette.sky_600
  in
  Dom.div
    ~attrs:[ Dom.attr "data-qp-accent-card" accent; Dom.attr "data-q-spotlight" "1" ]
    ~style:
      Style.[
        p 20;
        rounded_xl;
        bg Palette.slate_900;
        border ~width:1 ~color:border_c ();
        flex_col;
        gap 12;
      ]
    [
      div ~style:Style.[ flex_row; justify_between; items_center; gap 10 ] [
        span ~style:Style.[ text_base; bold; color Palette.slate_100 ] [ text title ];
        badge ~variant tag;
      ];
      p ~style:Style.[ text_sm; color Palette.slate_300; m 0 ] [ text subtitle ];
      div ~style:Style.[ flex_col; gap 10 ] children;
    ]

let nav_link_node ~(active_id : string) (item : Site_config.nav_item) =
  let target = Site_config.href item.path in
  let is_cur = item.id = active_id in
  let link_style =
    if is_cur then
      Style.[
        px 12;
        py 6;
        rounded_md;
        bg Palette.sky_500;
        color Palette.slate_950;
        text_sm;
        bold;
        no_underline;
        transition_all;
      ]
    else
      Style.[
        px 10;
        py 6;
        rounded_md;
        color Palette.slate_200;
        text_sm;
        no_underline;
        transition_all;
      ]
  in
  Dom.a
    ~href:target
    ~prefetch:true
    ~attrs:[ Dom.attr "data-qp-nav-link" item.id ]
    ~style:link_style
    [ text item.label ]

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
      Dom.el "link"
        ~attrs:[ Dom.attr "rel" "stylesheet"; Dom.attr "href" theme_url ]
        [];
      header
        ~attrs:[ Dom.attr "data-qp-header" "1" ]
        ~style:
          Style.[
            bg Palette.slate_900;
            border ~width:1 ~color:Palette.slate_800 ();
            px 24;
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
              ~style:Style.[ flex_row; items_center; gap 10; no_underline; color Palette.slate_100 ]
              [
                badge ~variant:Primary ("QUARTZ " ^ Site_config.quartz_version);
                span ~style:Style.[ text_lg; bold; color Palette.slate_100 ] [ text "Showcase & Docs" ];
              ];
          ];
          nav ~attrs:[ Dom.attr "aria-label" "Main Navigation" ]
            ~style:Style.[ flex_row; flex_wrap; items_center; gap 6 ]
            (List.map (nav_link_node ~active_id) Site_config.nav_items);
          div ~style:Style.[ flex_row; items_center; gap 10 ] [
            span ~attrs:[ Dom.attr "data-qp-runtime-pill" "1" ]
              ~style:Style.[ text_xs; font_mono; color Palette.emerald_400 ]
              [ text "Mode: Ready" ];
            Dom.a
              ~href:Site_config.repo_url
              ~style:
                Style.[
                  px 12;
                  py 6;
                  rounded_md;
                  bg Palette.indigo_600;
                  color Palette.white;
                  text_xs;
                  bold;
                  no_underline;
                ]
              [ text "GitHub ->" ];
          ];
        ];
      main ~style:Style.[ flex_1; max_w 1140; w_full; mx_auto; p 24 ] [ content ];
      footer
        ~style:
          Style.[
            bg Palette.slate_900;
            border ~width:1 ~color:Palette.slate_800 ();
            px 24;
            py 18;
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
          span [ text "Dual-Runtime: Static GitHub Pages Service Worker + SQLite WASM / Native OCaml Server" ];
        ];
      Dom.div
        ~attrs:[ Dom.attr "data-qp-toast" "1"; Dom.attr "role" "status"; Dom.attr "aria-live" "polite" ]
        ~style:Style.[ hidden ]
        [];
      Dom.el "script"
        ~attrs:[ Dom.attr "src" client_js_url; Dom.attr "defer" "defer" ]
        [];
    ]
