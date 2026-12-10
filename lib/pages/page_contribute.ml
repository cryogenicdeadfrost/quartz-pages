(* lib/pages/page_contribute.ml — Interactive Bug/Docs Issue Builder, Contributing Rules & PR Guide *)

open Quartz
open Pages_core
open Pages_ui.Site_ui

let render _params =
  let rule_row ~num ~title ~body =
    div
      ~style:
        Style.[
          p 16;
          rounded_xl;
          bg deep_canvas;
          border ~width:1 ~color:indigo_border ();
          flex_col;
          gap 6;
        ]
      [
        div ~style:Style.[ flex_row; items_center; gap 8 ] [
          badge ~variant:Primary num;
          span ~style:Style.[ text_sm; bold; color Palette.slate_50 ] [ text title ];
        ];
        p ~style:Style.[ text_sm; color Palette.slate_300; m 0 ] (render_rich_prose body);
      ]
  in
  shell ~active_id:"contribute"
    (div ~style:Style.[ flex_col; gap 40 ] [
      page_intro
        ~variant:Primary
        ~tag:"OPEN SOURCE · MIT"
        ~title:"Found a Bug? Docs Lying to You? Fix It Here."
        ~subtitle:"Quartz is built for people who care about fast, honest web tooling. File a bug report, propose a doc fix straight from this page, or open a PR — dry developer humor welcome, gatekeeping not welcome."
        ();

      (* Interactive Bug & Docs Contribution Launcher *)
      div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 20 ] [
        accent_card
          ~accent:"seagreen"
          ~tag:"DIRECT FROM SITE"
          ~title:"1. Report a Bug or Submit a Doc Fix"
          ~subtitle:"Fill out what broke (or which doc section needs work) and launch a pre-filled GitHub Issue, or copy the formatted Markdown directly."
          [
            div ~style:Style.[ flex_col; gap 10 ] [
              div ~style:Style.[ flex_row; flex_wrap; gap 10 ] [
                div ~style:Style.[ flex_col; gap 4; flex_1 ] [
                  Dom.label ~for_:"qp-issue-repo" ~style:Style.[ text_xs; bold; color Palette.slate_300 ] [ text "Target Repo" ];
                  Dom.select
                    ~id:"qp-issue-repo"
                    ~style:Style.[ p 9; rounded_lg; bg deep_canvas; color Palette.slate_100; border ~width:1 ~color:indigo_border (); text_xs ]
                    [
                      Dom.option ~value:"quartz" ~selected:true "quartz (Framework & CLI)";
                      Dom.option ~value:"quartz-pages" "quartz-pages (Docs & Website)";
                    ];
                ];
                div ~style:Style.[ flex_col; gap 4; flex_1 ] [
                  Dom.label ~for_:"qp-issue-kind" ~style:Style.[ text_xs; bold; color Palette.slate_300 ] [ text "Type" ];
                  Dom.select
                    ~id:"qp-issue-kind"
                    ~style:Style.[ p 9; rounded_lg; bg deep_canvas; color Palette.slate_100; border ~width:1 ~color:indigo_border (); text_xs ]
                    [
                      Dom.option ~value:"bug" ~selected:true "Bug Report";
                      Dom.option ~value:"docs" "Docs Fix / New Guide";
                      Dom.option ~value:"feature" "Feature / Toolbox Proposal";
                      Dom.option ~value:"security" "Security / Auth Hardening";
                    ];
                ];
              ];
              Dom.input
                ~id:"qp-issue-title"
                ~type_:"text"
                ~placeholder:"Short summary (e.g. Router.href drops trailing query on subpath)"
                ~style:Style.[ p 9; rounded_lg; bg deep_canvas; color Palette.slate_100; border ~width:1 ~color:indigo_border (); text_xs ]
                ();
              Dom.input
                ~id:"qp-issue-area"
                ~type_:"text"
                ~placeholder:"Module, CLI command, or Doc chapter (e.g. Server, Auth, /docs?ch=signals)"
                ~style:Style.[ p 9; rounded_lg; bg deep_canvas; color Palette.slate_100; border ~width:1 ~color:indigo_border (); text_xs ]
                ();
              Dom.textarea
                ~id:"qp-issue-body"
                ~rows:4
                ~placeholder:"What happened, how to reproduce it (OS + OCaml version), or the exact doc wording you'd improve..."
                ~style:Style.[ p 9; rounded_lg; bg deep_canvas; color Palette.slate_100; border ~width:1 ~color:indigo_border (); text_xs; font_mono ]
                ();
              div ~style:Style.[ flex_row; flex_wrap; gap 10; pt 4 ] [
                Dom.button
                  ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-open-issue" "1" ]
                  ~style:Style.[ px 16; py 9; rounded_lg; bg sea_green_solid; color Palette.slate_950; border ~width:0 (); bold; text_xs; cursor_pointer ]
                  [ text "Open Pre-Filled GitHub Issue ->" ];
                Dom.button
                  ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-copy-issue" "1" ]
                  ~style:Style.[ px 14; py 9; rounded_lg; bg surface_elev; color Palette.slate_100; border ~width:1 ~color:indigo_border (); bold; text_xs; cursor_pointer ]
                  [ text "Copy Markdown" ];
              ];
            ];
          ];

        accent_card
          ~accent:"blue"
          ~tag:"EDIT DOCS"
          ~title:"2. Contribute Directly to Docs & Code"
          ~subtitle:"The entire website and every single documentation chapter is plain OCaml in `quartz-pages`. Edit a chapter in GitHub's web editor or fork locally."
          [
            div ~style:Style.[ flex_col; gap 10 ] [
              Dom.a
                ~href:(Site_config.site_repo_url ^ "/edit/main/lib/core/docs_catalog.ml")
                ~style:Style.[ p 12; rounded_lg; bg deep_canvas; border ~width:1 ~color:indigo_border (); color sea_green; text_sm; bold; no_underline ]
                [ text "Edit Documentation Chapters (docs_catalog.ml) ->" ];
              Dom.a
                ~href:(Site_config.repo_url ^ "/issues")
                ~style:Style.[ p 12; rounded_lg; bg deep_canvas; border ~width:1 ~color:indigo_border (); color cobalt_blue; text_sm; bold; no_underline ]
                [ text "Browse Open Framework Issues (quartz) ->" ];
              Dom.a
                ~href:(Site_config.site_repo_url ^ "/issues")
                ~style:Style.[ p 12; rounded_lg; bg deep_canvas; border ~width:1 ~color:indigo_border (); color soft_violet; text_sm; bold; no_underline ]
                [ text "Browse Docs & Website Issues (quartz-pages) ->" ];
            ];
            expressive_code ~title:"Local PR verification loop" ~lang:"bash"
{|# 1. Framework repo (quartz)
opam exec -- dune build -p quartz @install @doc
opam exec -- dune runtest --force
opam lint quartz.opam

# 2. Docs & Showcase repo (quartz-pages)
opam exec -- dune build @all && opam exec -- dune runtest --force
opam exec -- dune exec quartz_pages -- check|};
          ];
      ];

      (* Contributing Rules & Engineering Bar *)
      accent_card
        ~accent:"indigo"
        ~tag:"GROUND RULES"
        ~title:"3. Contributing Rules & The \"No BS\" Engineering Bar"
        ~subtitle:"Keep PRs small, honest, and tested across OSes. Here are the 6 rules every maintainer and contributor follows:"
        [
          div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 14 ] [
            rule_row ~num:"RULE 01" ~title:"Keep quartz.core 100% Pure Stdlib"
              ~body:"Nothing under `lib/core/` may import `Unix`, `Threads`, or third-party opam packages. That single rule is why MirageOS, Edge, Desktop, and Unix share one core.";
            rule_row ~num:"RULE 02" ~title:"Zero Placeholders, Zero Hardcoded Telemetry"
              ~body:"If you add a CLI command, deploy emitter, or adapter, it has to actually work and ship with a real test in `test/`. Label any comparison estimates clearly as estimates.";
            rule_row ~num:"RULE 03" ~title:"Security Is Not Optional"
              ~body:"Use `Crypto_util.equal_const_time` for secrets, `Sql.q` placeholders for queries, `Unix_adapters.os_random_bytes` for entropy, and guard file paths against `..` and Windows `\\`.";
            rule_row ~num:"RULE 04" ~title:"Cross-Platform First (Linux, macOS, Windows)"
              ~body:"CI runs OCaml 4.14 & 5.2 across Linux, macOS, Windows, and `FROM scratch` Docker. Never assume `bash`, `PATH`, or `/dev/urandom` exist on Windows.";
            rule_row ~num:"RULE 05" ~title:"Respect the 64 kB Budget & WCAG/APCA"
              ~body:"Every `quartz-pages` route must pass `quartz_pages check` with `0` broken links, `<= 64 kB` per page, and `0` WCAG 2.1 / APCA / ARIA warnings.";
            rule_row ~num:"RULE 06" ~title:"Human Code, Chill Reviews"
              ~body:"Write readable OCaml with clear `.mli` docs for public APIs. Dry CS humor in comments/PRs is great; ego, bikeshedding, and punching down on OCaml newcomers are not.";
          ];
        ];

      (* High-Impact Starter Areas *)
      accent_card
        ~accent:"violet"
        ~tag:"IDEAS"
        ~title:"4. Great Places to Jump In"
        ~subtitle:"Want to land your first OCaml PR without reading 10,000 lines first? Pick any of these self-contained modules:"
        [
          data_table
            ~columns:[
              ("Area", fun (a, _, _) -> span ~style:Style.[ bold; color Palette.slate_50 ] [ text a ]);
              ("Files", fun (_, f, _) -> span ~style:Style.[ font_mono; text_xs; color sea_green ] [ text f ]);
              ("What Helps Most", fun (_, _, w) -> text w);
            ]
            ~rows:[
              ("Docs & Examples", "quartz-pages/lib/core/docs_catalog.ml", "Clearer guides, TS->OCaml idioms, fixing typos, adding runnable recipes");
              ("WAI-ARIA Widgets", "quartz/lib/core/ui/headless.ml", "More keyboard-accessible primitives (menu, popover, date picker) with tests");
              ("SVG Charts", "quartz/lib/core/ui/charts.ml", "Scatter plots, stacked bars, legend helpers, zero-JS crisp SVG");
              ("Deploy & Mobile", "quartz/lib/runtime/unix/tooling/deploy.ml", "Real-device testing for macOS WKWebView, Capacitor iOS/Android, Fly/Render");
              ("Public .mli Docs", "quartz/lib/core/**/*.mli", "Expanding clean odoc signatures so `dune build @doc` reads like a book");
            ];
        ];
    ])
