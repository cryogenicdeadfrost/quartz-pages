(* lib/ui/site_ui.ml — Abyssal Indigo & Sea-Green Shell, Expressive Code Frames,
   Inline Backtick Parser, Translucent Frosted Navbar & Portal Ctrl+K Palette *)

open Quartz
open Pages_core

let sea_green = `Hex "#2dd4bf"
let sea_green_solid = `Hex "#14b8a6"
let cobalt_blue = `Hex "#60a5fa"
let soft_violet = `Hex "#a78bfa"
let deep_canvas = `Hex "#090b14"
let surface_card = `Hex "#101426"
let surface_elev = `Hex "#151b33"
let indigo_border = `Hex "#242c4c"

(* Parse `inline code` inside prose strings into styled <code class="qp-inline-code"> pills *)
let render_rich_prose (s : string) : Dom.node list =
  let parts = String.split_on_char '`' s in
  let rec go is_code acc = function
    | [] -> List.rev acc
    | seg :: rest ->
      let node =
        if is_code && seg <> "" then
          Dom.el "code" ~class_:"qp-inline-code" [ text seg ]
        else text seg
      in
      go (not is_code) (node :: acc) rest
  in
  go false [] parts

(* Lightweight pure-OCaml syntax highlighter for Expressive Code Frames *)
let ocaml_keywords = [
  "open"; "let"; "in"; "fun"; "function"; "match"; "with"; "if"; "then"; "else";
  "type"; "module"; "struct"; "end"; "rec"; "and"; "true"; "false"; "try"; "ignore"; "val";
]

let is_ident_char = function
  | 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '_' | '\'' -> true
  | _ -> false

let highlight_code_html ~(lang : string) (src : string) : string =
  let esc = Dom.escape_html in
  let n = String.length src in
  let b = Buffer.create (n * 2) in
  let i = ref 0 in
  let is_code_lang =
    lang = "ocaml" || lang = "bash" || lang = "sql" || lang = "css" || lang = "json" || lang = "dockerfile"
  in
  if not is_code_lang then esc src
  else (
    while !i < n do
      let c = src.[!i] in
      if lang = "ocaml" && c = '(' && !i + 1 < n && src.[!i + 1] = '*' then (
        let start = !i in
        i := !i + 2;
        while !i + 1 < n && not (src.[!i] = '*' && src.[!i + 1] = ')') do incr i done;
        if !i + 1 < n then i := !i + 2 else i := n;
        Buffer.add_string b "<span class=\"qp-tok-cmt\">";
        Buffer.add_string b (esc (String.sub src start (!i - start)));
        Buffer.add_string b "</span>"
      ) else if ((lang = "bash" || lang = "dockerfile") && c = '#') || (lang = "sql" && c = '-' && !i + 1 < n && src.[!i + 1] = '-') then (
        let start = !i in
        while !i < n && src.[!i] <> '\n' do incr i done;
        Buffer.add_string b "<span class=\"qp-tok-cmt\">";
        Buffer.add_string b (esc (String.sub src start (!i - start)));
        Buffer.add_string b "</span>"
      ) else if c = '"' then (
        let start = !i in
        incr i;
        while !i < n && src.[!i] <> '"' do
          if src.[!i] = '\\' && !i + 1 < n then i := !i + 2 else incr i
        done;
        if !i < n then incr i;
        Buffer.add_string b "<span class=\"qp-tok-str\">";
        Buffer.add_string b (esc (String.sub src start (!i - start)));
        Buffer.add_string b "</span>"
      ) else if (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c = '_' then (
        let start = !i in
        while !i < n && is_ident_char src.[!i] do incr i done;
        let tok = String.sub src start (!i - start) in
        if lang = "ocaml" && List.mem tok ocaml_keywords then (
          Buffer.add_string b "<span class=\"qp-tok-kw\">";
          Buffer.add_string b (esc tok);
          Buffer.add_string b "</span>"
        ) else if lang = "ocaml" && tok.[0] >= 'A' && tok.[0] <= 'Z' then (
          Buffer.add_string b "<span class=\"qp-tok-mod\">";
          Buffer.add_string b (esc tok);
          Buffer.add_string b "</span>"
        ) else if lang = "sql" && List.mem (String.uppercase_ascii tok) [ "SELECT"; "FROM"; "WHERE"; "ORDER"; "BY"; "INSERT"; "INTO"; "VALUES"; "CREATE"; "TABLE"; "IF"; "NOT"; "EXISTS"; "UPDATE"; "SET"; "DELETE"; "PRIMARY"; "KEY"; "INTEGER"; "TEXT"; "NULL"; "ASC"; "DESC" ] then (
          Buffer.add_string b "<span class=\"qp-tok-kw\">";
          Buffer.add_string b (esc tok);
          Buffer.add_string b "</span>"
        ) else if lang = "bash" && List.mem tok [ "opam"; "dune"; "exec"; "pin"; "add"; "create"; "check"; "export"; "serve"; "deploy"; "cd"; "docker"; "mirage" ] then (
          Buffer.add_string b "<span class=\"qp-tok-mod\">";
          Buffer.add_string b (esc tok);
          Buffer.add_string b "</span>"
        ) else if lang = "dockerfile" && List.mem tok [ "FROM"; "AS"; "WORKDIR"; "RUN"; "COPY"; "EXPOSE"; "ENV"; "ENTRYPOINT"; "CMD" ] then (
          Buffer.add_string b "<span class=\"qp-tok-kw\">";
          Buffer.add_string b (esc tok);
          Buffer.add_string b "</span>"
        ) else Buffer.add_string b (esc tok)
      ) else if c >= '0' && c <= '9' then (
        let start = !i in
        while !i < n && ((src.[!i] >= '0' && src.[!i] <= '9') || src.[!i] = '.' || src.[!i] = '_') do incr i done;
        Buffer.add_string b "<span class=\"qp-tok-num\">";
        Buffer.add_string b (esc (String.sub src start (!i - start)));
        Buffer.add_string b "</span>"
      ) else (
        Buffer.add_string b (esc (String.make 1 c));
        incr i
      )
    done;
    Buffer.contents b
  )

let expressive_code ?title ~(lang : string) (content : string) : Dom.node =
  let label = Option.value ~default:(String.uppercase_ascii lang) title in
  let highlighted = highlight_code_html ~lang content in
  Dom.div ~class_:"qp-code-frame" [
    Dom.div ~class_:"qp-code-header" [
      div ~style:Style.[ flex_row; items_center; gap 8 ] [
        span ~style:Style.[ text_xs; font_mono; color Palette.slate_300 ] [ text label ];
      ];
      div ~style:Style.[ flex_row; items_center; gap 8 ] [
        span ~style:Style.[ text_xs; font_mono; color Palette.slate_400 ] [ text lang ];
        Dom.button
          ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-copy" content ]
          ~style:Style.[ px 10; py 4; rounded_md; bg surface_card; color sea_green; border ~width:1 ~color:indigo_border (); text_xs; bold; cursor_pointer ]
          [ text "Copy" ];
      ];
    ];
    Dom.el "pre" ~class_:"qp-code-pre" [
      Dom.el "code" [ Dom.raw_html highlighted ];
    ];
  ]

let tab_button ~group ~tab_id ~active label_txt =
  let bg_col = if active then sea_green_solid else surface_elev in
  let fg_col = if active then Palette.slate_950 else Palette.slate_200 in
  let bdr_col = if active then sea_green else indigo_border in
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
        px 13;
        py 7;
        rounded_lg;
        bg bg_col;
        color fg_col;
        border ~width:1 ~color:bdr_col ();
        text_xs;
        bold;
        cursor_pointer;
        transition_all;
      ]
    [ text label_txt ]

let code_panel ~group ~tab_id ~visible ?title ?(lang = "ocaml") content =
  Dom.div
    ~attrs:
      [
        Dom.attr "data-qp-tab-pane" tab_id;
        Dom.attr "data-qp-tab-group" group;
      ]
    ~style:(if visible then [] else Style.[ hidden ])
    [ expressive_code ?title ~lang content ]

let page_intro ?(variant = Components.Primary) ~tag ~title ~subtitle () : Dom.node =
  div
    ~attrs:[ Dom.attr "data-qp-reveal" "1" ]
    ~style:Style.[ flex_col; gap 12; mb 6 ]
    [
      div ~style:Style.[ flex_row; items_center; gap 10 ] [
        badge ~variant tag;
      ];
      h1 ~style:Style.[ text_4xl; bold; color Palette.slate_50; m 0 ] [ text title ];
      p ~style:Style.[ text_base; color Palette.slate_300; m 0; max_w 740 ] (render_rich_prose subtitle);
    ]

let normalize_accent = function
  | "seagreen" | "emerald" -> ("seagreen", Components.Success)
  | "blue" | "cyan" -> ("blue", Components.Primary)
  | "violet" | "rose" -> ("violet", Components.Primary)
  | _ -> ("indigo", Components.Primary)

let accent_card ?(tilt = false) ~(accent : string) ~(tag : string) ~(title : string) ~(subtitle : string) (children : Dom.node list) : Dom.node =
  let acc_key, variant = normalize_accent accent in
  let attrs =
    [
      Dom.attr "data-qp-accent-card" acc_key;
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
        bg surface_card;
        border ~width:1 ~color:indigo_border ();
        flex_col;
        gap 14;
      ]
    [
      div ~style:Style.[ flex_row; justify_between; items_center; gap 12 ] [
        h3 ~style:Style.[ text_lg; bold; color Palette.slate_50; m 0 ] [ text title ];
        badge ~variant tag;
      ];
      p ~style:Style.[ text_sm; color Palette.slate_300; m 0 ] (render_rich_prose subtitle);
      div ~style:Style.[ flex_col; gap 12; flex_1 ] children;
    ]

let cta_link ~href ~bg_c ~fg_c ?border_c label_txt =
  let b_style =
    match border_c with
    | Some c -> [ Style.border ~width:1 ~color:c () ]
    | None -> []
  in
  Dom.a
    ~href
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
         transition_all;
       ]
       @ b_style)
    [ text label_txt ]

let snippet_card (s : Snippet_catalog.snippet) : Dom.node =
  let gid = "snip-" ^ s.id in
  accent_card
    ~accent:"blue"
    ~tag:s.category
    ~title:s.title
    ~subtitle:s.summary
    [
      Dom.div
        ~attrs:[ Dom.attr "data-qp-tabs-root" gid ]
        ~style:Style.[ flex_col; gap 14 ]
        [
          Dom.div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
            tab_button ~group:gid ~tab_id:"ocaml" ~active:true "OCaml";
            tab_button ~group:gid ~tab_id:"tui" ~active:false "TUI";
            tab_button ~group:gid ~tab_id:"html" ~active:false "HTML";
            tab_button ~group:gid ~tab_id:"md" ~active:false "Markdown";
            tab_button ~group:gid ~tab_id:"scene" ~active:false "Scene JSON";
          ];
          code_panel ~group:gid ~tab_id:"ocaml" ~visible:true ~title:(s.id ^ ".ml") ~lang:"ocaml" s.ocaml_code;
          code_panel ~group:gid ~tab_id:"tui" ~visible:false ~title:"Terminal TUI" ~lang:"text" s.tui_output;
          code_panel ~group:gid ~tab_id:"html" ~visible:false ~title:"Compiled HTML" ~lang:"html" s.html_output;
          code_panel ~group:gid ~tab_id:"md" ~visible:false ~title:"Markdown" ~lang:"markdown" s.markdown_output;
          code_panel ~group:gid ~tab_id:"scene" ~visible:false ~title:"Scene AST" ~lang:"json" s.scene_json_output;
        ];
    ]

let nav_link_node ~(active_id : string) (item : Site_config.nav_item) =
  let target = Site_config.href item.path in
  let is_cur = item.id = active_id in
  let link_style =
    if is_cur then
      Style.[ px 11; py 7; rounded_md; bg surface_elev; color sea_green; text_sm; font_semibold; no_underline ]
    else
      Style.[ px 11; py 7; rounded_md; color Palette.slate_300; text_sm; no_underline ]
  in
  let attrs =
    [ Dom.attr "data-qp-nav-link" item.id ]
    @ (if is_cur then [ Dom.attr "data-qp-nav-active" "1" ] else [])
  in
  Dom.a ~href:target ~prefetch:true ~attrs ~style:link_style [ text item.label ]

let command_palette_portal () : Dom.node =
  portal ~target:"body"
    [
      Dom.div
        ~attrs:[ Dom.attr "data-qp-cmdk-backdrop" "1" ]
        ~style:Style.[ hidden ]
        [
          Dom.div
            ~attrs:[ Dom.attr "data-qp-cmdk-box" "1"; Dom.attr "role" "dialog"; Dom.attr "aria-label" "Quick Search & Navigation" ]
            [
              div ~style:Style.[ p 14; border_b ~width:1 ~color:indigo_border (); flex_row; items_center; gap 10 ] [
                Dom.input
                  ~id:"qp-cmdk-input"
                  ~type_:"text"
                  ~placeholder:"Search pages or docs chapters... (Esc to close)"
                  ~style:Style.[ flex_1; p 8; rounded_md; bg deep_canvas; color Palette.slate_100; border ~width:1 ~color:indigo_border (); text_sm ]
                  ();
                Dom.button
                  ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-cmdk-close" "1" ]
                  ~style:Style.[ px 10; py 6; rounded_md; bg surface_elev; color Palette.slate_200; border ~width:0 (); text_xs; bold; cursor_pointer ]
                  [ text "ESC" ];
              ];
              div ~attrs:[ Dom.attr "data-qp-cmdk-list" "1" ] ~style:Style.[ p 10; flex_col; gap 4 ]
                ((List.map
                    (fun (it : Site_config.nav_item) ->
                      Dom.a
                        ~href:(Site_config.href it.path)
                        ~class_:"qp-cmdk-row"
                        ~attrs:[ Dom.attr "data-qp-cmdk-item" (String.lowercase_ascii (it.label ^ " " ^ it.title)) ]
                        [
                          strong [ text it.label ];
                          span ~class_:"qp-cmdk-tag" [ text it.path ];
                        ])
                    Site_config.nav_items)
                 @ List.map
                     (fun (ch : Docs_catalog.doc_chapter) ->
                       Dom.a
                         ~href:(Site_config.href ("/docs?ch=" ^ ch.id))
                         ~class_:"qp-cmdk-doc"
                         ~attrs:[ Dom.attr "data-qp-cmdk-item" (String.lowercase_ascii ("docs " ^ ch.category ^ " " ^ ch.title ^ " " ^ ch.badge_txt)) ]
                         [
                           span [ text ("Docs · " ^ ch.title) ];
                           span ~class_:"qp-cmdk-badge" [ text ch.badge_txt ];
                         ])
                     Docs_catalog.chapters);
            ];
        ];
    ]

let search_icon_svg =
  Dom.raw_html
    {|<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/></svg>|}

let github_icon_svg =
  Dom.raw_html
    {|<svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 2C6.477 2 2 6.484 2 12.017c0 4.425 2.865 8.18 6.839 9.504.5.092.682-.217.682-.483 0-.237-.008-.868-.013-1.703-2.782.605-3.369-1.343-3.369-1.343-.454-1.158-1.11-1.466-1.11-1.466-.908-.62.069-.608.069-.608 1.003.07 1.53 1.032 1.53 1.032.892 1.53 2.341 1.088 2.91.832.092-.647.35-1.088.636-1.338-2.22-.253-4.555-1.113-4.555-4.951 0-1.093.39-1.988 1.029-2.688-.103-.253-.446-1.272.098-2.65 0 0 .84-.27 2.75 1.026A9.564 9.564 0 0112 6.844c.85.004 1.705.115 2.504.337 1.909-1.296 2.747-1.027 2.747-1.027.546 1.379.202 2.398.1 2.651.64.7 1.028 1.595 1.028 2.688 0 3.848-2.339 4.695-4.566 4.943.359.309.678.92.678 1.855 0 1.338-.012 2.419-.012 2.747 0 .268.18.58.688.482A10.019 10.019 0 0022 12.017C22 6.484 17.522 2 12 2z"/></svg>|}

let shell ?(wide = false) ~(active_id : string) (content : Dom.node) : Dom.node =
  let bp = Site_config.get_base_path () in
  let sw_url = Site_config.href "/sw.js" in
  let client_js_url = Site_config.href "/sandbox-client.js" in
  let top_nav_items = List.filter (fun (it : Site_config.nav_item) -> it.id <> "home") Site_config.nav_items in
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
        bg deep_canvas;
        color Palette.slate_100;
        font_sans;
        flex_col;
        justify_between;
      ]
    [
      Dom.el "link" ~attrs:[ Dom.attr "rel" "icon"; Dom.attr "type" "image/svg+xml"; Dom.attr "href" "favicon.svg" ] [];
      Dom.el "link" ~attrs:[ Dom.attr "rel" "stylesheet"; Dom.attr "href" "theme.css" ] [];
      Dom.div ~attrs:[ Dom.attr "class" "qp-bg-aurora"; Dom.attr "aria-hidden" "true" ] [];
      header
        ~attrs:[ Dom.attr "data-qp-header" "1" ]
        ~style:
          Style.[
            bg (`Rgba (9, 11, 20, 0.78));
            px 28;
            py 12;
            flex_row;
            flex_wrap;
            justify_between;
            items_center;
            gap 16;
          ]
        [
          Dom.a
            ~href:(Site_config.href "/")
            ~attrs:[ Dom.attr "data-qp-brand" "1" ]
            ~style:Style.[ flex_row; items_center; gap 10; no_underline; color Palette.slate_50 ]
            [
              span ~style:Style.[ text_lg; bold; color Palette.slate_50 ] [ text "Quartz" ];
              badge ~variant:Success Site_config.quartz_version;
            ];
          nav ~attrs:[ Dom.attr "aria-label" "Main Navigation" ]
            ~style:Style.[ flex_row; flex_wrap; items_center; gap 4 ]
            (List.map (nav_link_node ~active_id) top_nav_items);
          div ~style:Style.[ flex_row; items_center; gap 10 ] [
            Dom.button
              ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-cmdk-open" "1"; Dom.attr "aria-label" "Search docs and pages" ]
              ~style:Style.[ px 10; py 6; rounded_lg; bg surface_card; color Palette.slate_300; border ~width:1 ~color:indigo_border (); text_xs; flex_row; items_center; gap 8; cursor_pointer ]
              [
                search_icon_svg;
                span [ text "Search" ];
                span ~style:Style.[ flex_row; gap 3 ] [
                  Dom.el "kbd" ~class_:"qp-kbd" [ text "Ctrl" ];
                  Dom.el "kbd" ~class_:"qp-kbd" [ text "K" ];
                ];
              ];
            Dom.a
              ~href:Site_config.repo_url
              ~style:
                Style.[
                  px 11;
                  py 6;
                  rounded_lg;
                  bg surface_card;
                  color Palette.slate_200;
                  border ~width:1 ~color:indigo_border ();
                  text_xs;
                  font_semibold;
                  flex_row;
                  items_center;
                  gap 6;
                  no_underline;
                ]
              [ github_icon_svg; span [ text "GitHub" ] ];
          ];
        ];
      main ~style:Style.[ flex_1; max_w (if wide then 1340 else 1200); w_full; mx_auto; px 28; py 40 ] [ content ];
      footer
        ~style:
          Style.[
            bg deep_canvas;
            border_t ~width:1 ~color:indigo_border ();
            px 28;
            py 22;
            flex_row;
            flex_wrap;
            justify_between;
            items_center;
            gap 12;
            text_xs;
            color Palette.slate_400;
          ]
        [
          span [ text ("Quartz " ^ Site_config.quartz_version ^ " · Pure OCaml Full-Stack Web Framework") ];
          div ~style:Style.[ flex_row; flex_wrap; items_center; gap 14 ] [
            Dom.a ~href:(Site_config.href "/ocaml-for-web") ~style:Style.[ color Palette.slate_300; no_underline ] [ text "OCaml 101" ];
            Dom.a ~href:(Site_config.href "/contribute") ~style:Style.[ color sea_green; no_underline ] [ text "Contribute & Report Bugs" ];
            span ~attrs:[ Dom.attr "data-qp-runtime-pill" "1" ]
              ~style:Style.[ font_mono; color sea_green ]
              [ text "Mode: Ready" ];
          ];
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
