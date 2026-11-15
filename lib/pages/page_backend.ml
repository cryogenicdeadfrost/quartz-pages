(* lib/pages/page_backend.ml — Interactive Backend Routing, Middleware, REST APIs & SQL DB Workbench *)

open Quartz
open Pages_core
open Pages_ui.Site_ui

let render _params =
  let sample_q = Sql.q "SELECT id, title, status FROM tasks WHERE status = ? ORDER BY priority ASC" [ Sql.Text "active" ] in
  let pg_sql, _ = Sql.compile Sql.Postgres sample_q in
  let sqlite_sql, _ = Sql.compile Sql.Sqlite sample_q in
  let resp_cmd = Db_driver.encode_resp_command [ "SET"; "session:demo"; "quartz_v4" ] in
  let seed_tasks_preview =
    List.mapi (fun i (title, sub, st, prio) ->
      (string_of_int (i + 1), title, sub, st, string_of_int prio))
      Sandbox_schema.default_seed_tasks
  in
  shell ~active_id:"backend"
    (div ~style:Style.[ flex_col; gap 24 ] [
      div ~style:Style.[ flex_col; gap 8 ] [
        badge ~variant:Success "FULL-STACK SANDBOX";
        h1 ~style:Style.[ text_3xl; bold; m 0 ] [ text "Middleware, Routing, REST APIs & Small SQL DB" ];
        p ~style:Style.[ color Palette.slate_300; m 0 ] [
          text "In `serve` mode this hits the native OCaml HTTP/1.1 + SQLite server. On static GitHub Pages, the Service Worker + SQLite/WAL browser engine intercepts `/sandbox-api/*` to run real middleware rules and SQL mutations live."
        ];
      ];

      div ~style:Style.[ grid_cols 2; gap 16 ] [
        spotlight_card
          ~title:"1. Live HTTP + Middleware Pipeline Runner"
          ~subtitle:"Toggle middleware guards and fire requests (click fast with Rate Limit enabled to trigger HTTP 429!)"
          [
            div
              ~attrs:[ Dom.attr "data-qp-api-workbench" "1" ]
              ~style:Style.[ flex_col; gap 12 ]
              [
                div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
                  Dom.select
                    ~id:"qp-api-method"
                    ~style:Style.[ p 8; rounded_md; bg Palette.slate_950; color Palette.slate_100; border ~width:1 ~color:Palette.slate_700 () ]
                    [
                      Dom.option ~value:"GET" ~selected:true "GET";
                      Dom.option ~value:"POST" "POST";
                      Dom.option ~value:"DELETE" "DELETE";
                    ];
                  Dom.select
                    ~id:"qp-api-path"
                    ~style:Style.[ flex_1; p 8; rounded_md; bg Palette.slate_950; color Palette.slate_100; border ~width:1 ~color:Palette.slate_700 () ]
                    [
                      Dom.option ~value:"/sandbox-api/tasks" ~selected:true "/sandbox-api/tasks";
                      Dom.option ~value:"/sandbox-api/health" "/sandbox-api/health";
                      Dom.option ~value:"/sandbox-api/admin/metrics" "/sandbox-api/admin/metrics (Protected)";
                      Dom.option ~value:"/sandbox-api/tasks/1" "/sandbox-api/tasks/1";
                    ];
                ];
                div ~style:Style.[ flex_row; flex_wrap; gap 10; text_xs; color Palette.slate_200 ] [
                  Dom.label ~style:Style.[ flex_row; gap 4; items_center ] [ Dom.checkbox ~id:"qp-mw-cors" ~checked:true (); text "cors" ];
                  Dom.label ~style:Style.[ flex_row; gap 4; items_center ] [ Dom.checkbox ~id:"qp-mw-rate" ~checked:true (); text "rate_cop (4 req/5s)" ];
                  Dom.label ~style:Style.[ flex_row; gap 4; items_center ] [ Dom.checkbox ~id:"qp-mw-csrf" ~checked:false (); text "csrf_shield" ];
                  Dom.label ~style:Style.[ flex_row; gap 4; items_center ] [ Dom.checkbox ~id:"qp-mw-bearer" ~checked:false (); text "Send Bearer Token" ];
                  Dom.label ~style:Style.[ flex_row; gap 4; items_center ] [ Dom.checkbox ~id:"qp-mw-etag" ~checked:true (); text "etag_304" ];
                ];
                Dom.textarea
                  ~id:"qp-api-body"
                  ~rows:3
                  ~value:{|{"title":"Benchmark Keep-Alive","subsystem":"Http","status":"active","priority":1}|}
                  ~placeholder:"JSON body for POST..."
                  ~style:Style.[ p 8; rounded_md; bg Palette.slate_950; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:Palette.slate_700 () ]
                  ();
                div ~style:Style.[ flex_row; gap 10 ] [
                  Dom.button
                    ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-send-api" "1" ]
                    ~style:Style.[ px 14; py 8; rounded_md; bg Palette.sky_500; color Palette.slate_950; border ~width:0 (); bold; cursor_pointer ]
                    [ text "Send HTTP Request" ];
                  Dom.button
                    ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-reset-db" "1" ]
                    ~style:Style.[ px 12; py 8; rounded_md; bg Palette.slate_800; color Palette.amber_400; border ~width:0 (); bold; cursor_pointer ]
                    [ text "Reset Seed Data" ];
                ];
                pre
                  ~attrs:[ Dom.attr "data-qp-api-output" "1" ]
                  ~style:Style.[ p 12; rounded_md; bg Palette.slate_950; color Palette.emerald_400; text_xs; font_mono; m 0; border ~width:1 ~color:Palette.slate_800 () ]
                  [ text "Click 'Send HTTP Request' to execute live Middleware + Routing." ];
              ];
          ];

        spotlight_card
          ~title:"2. Small Working SQL Database (`tasks` Table)"
          ~subtitle:"Run parameterized SQL queries (`?` / `$1..$n`) persisted in SQLite / WAL"
          [
            div
              ~attrs:[ Dom.attr "data-qp-sql-workbench" "1" ]
              ~style:Style.[ flex_col; gap 12 ]
              [
                Dom.textarea
                  ~id:"qp-sql-input"
                  ~rows:3
                  ~value:"SELECT id, title, subsystem, status, priority FROM tasks ORDER BY priority ASC;"
                  ~style:Style.[ p 8; rounded_md; bg Palette.slate_950; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:Palette.slate_700 () ]
                  ();
                div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
                  Dom.button
                    ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-run-sql" "1" ]
                    ~style:Style.[ px 14; py 8; rounded_md; bg Palette.emerald_500; color Palette.slate_950; border ~width:0 (); bold; cursor_pointer ]
                    [ text "Run SQL Query" ];
                  Dom.button
                    ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-sql-preset" "insert" ]
                    ~style:Style.[ px 10; py 8; rounded_md; bg Palette.slate_800; color Palette.slate_200; border ~width:0 (); text_xs; cursor_pointer ]
                    [ text "Preset: INSERT Row" ];
                  Dom.button
                    ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-sql-preset" "filter" ]
                    ~style:Style.[ px 10; py 8; rounded_md; bg Palette.slate_800; color Palette.slate_200; border ~width:0 (); text_xs; cursor_pointer ]
                    [ text "Preset: WHERE active" ];
                ];
                div ~attrs:[ Dom.attr "data-qp-sql-result" "1" ] [
                  data_table
                    ~columns:[
                      ("id", fun (id, _, _, _, _) -> text id);
                      ("title", fun (_, t, _, _, _) -> text t);
                      ("subsystem", fun (_, _, s, _, _) -> text s);
                      ("status", fun (_, _, _, st, _) -> badge ~variant:(if st = "done" then Success else if st = "queued" then Warning else Primary) st);
                      ("prio", fun (_, _, _, _, p) -> text p);
                    ]
                    ~rows:seed_tasks_preview;
                ];
              ];
          ];
      ];

      spotlight_card
        ~title:"Dialect Compilation & Protocol Framing (`Quartz.Sql` + `Db_driver`)"
        ~subtitle:"Exact query rewriting and wire frames generated by pure OCaml modules"
        [
          div ~style:Style.[ grid_cols 2; gap 14 ] [
            div ~style:Style.[ flex_col; gap 8 ] [
              span ~style:Style.[ text_xs; bold; color Palette.sky_400 ] [ text "SQLite (?) vs PostgreSQL ($1..$n) Compiled Output:" ];
              code_block ~lang:"sql" (Printf.sprintf "-- SQLite / MySQL:\n%s\n\n-- PostgreSQL:\n%s" sqlite_sql pg_sql);
            ];
            div ~style:Style.[ flex_col; gap 8 ] [
              span ~style:Style.[ text_xs; bold; color Palette.emerald_400 ] [ text "Redis RESP2 Wire Command (Db_driver.encode_resp_command):" ];
              code_block ~lang:"text" resp_cmd;
            ];
          ];
        ];
    ])
