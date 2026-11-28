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
    (div ~style:Style.[ flex_col; gap 40 ] [
      page_intro
        ~variant:Success
        ~tag:"FULL-STACK SANDBOX"
        ~title:"Express Api_router, Middleware & Persistent SQL DB"
        ~subtitle:"Locally this hits Quartz v4.3.0's native Api_router + SQLite WAL server. On static GitHub Pages, the Service Worker persists mutations in IndexedDB with real rate limiting, CSRF, Bearer auth, and ETag 304."
        ();

      div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 20 ] [
        accent_card
          ~accent:"blue"
          ~tag:"HTTP + MW"
          ~title:"1. Live HTTP & Middleware Runner"
          ~subtitle:"Toggle guards and fire GET/POST/PUT/DELETE requests (click fast with rate_cop enabled to trigger HTTP 429)."
          [
            div
              ~attrs:[ Dom.attr "data-qp-api-workbench" "1" ]
              ~style:Style.[ flex_col; gap 12 ]
              [
                div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
                  Dom.select
                    ~id:"qp-api-method"
                    ~style:Style.[ p 8; rounded_lg; bg Palette.slate_950; color Palette.slate_100; border ~width:1 ~color:Palette.slate_700 () ]
                    [
                      Dom.option ~value:"GET" ~selected:true "GET";
                      Dom.option ~value:"POST" "POST";
                      Dom.option ~value:"PUT" "PUT";
                      Dom.option ~value:"DELETE" "DELETE";
                    ];
                  Dom.select
                    ~id:"qp-api-path"
                    ~style:Style.[ flex_1; p 8; rounded_lg; bg Palette.slate_950; color Palette.slate_100; border ~width:1 ~color:Palette.slate_700 () ]
                    [
                      Dom.option ~value:"/sandbox-api/tasks" ~selected:true "/sandbox-api/tasks";
                      Dom.option ~value:"/sandbox-api/health" "/sandbox-api/health";
                      Dom.option ~value:"/sandbox-api/admin/metrics" "/sandbox-api/admin/metrics (Bearer)";
                      Dom.option ~value:"/sandbox-api/tasks/1" "/sandbox-api/tasks/1 (PUT/DELETE)";
                    ];
                ];
                div ~style:Style.[ flex_row; flex_wrap; gap 10; text_xs; color Palette.slate_200 ] [
                  Dom.label ~style:Style.[ flex_row; gap 4; items_center ] [ Dom.checkbox ~id:"qp-mw-cors" ~checked:true (); text "cors" ];
                  Dom.label ~style:Style.[ flex_row; gap 4; items_center ] [ Dom.checkbox ~id:"qp-mw-rate" ~checked:true (); text "rate_cop (4/5s)" ];
                  Dom.label ~style:Style.[ flex_row; gap 4; items_center ] [ Dom.checkbox ~id:"qp-mw-csrf" ~checked:false (); text "csrf_shield" ];
                  Dom.label ~style:Style.[ flex_row; gap 4; items_center ] [ Dom.checkbox ~id:"qp-mw-bearer" ~checked:false (); text "Bearer Token" ];
                  Dom.label ~style:Style.[ flex_row; gap 4; items_center ] [ Dom.checkbox ~id:"qp-mw-etag" ~checked:true (); text "etag_304" ];
                ];
                Dom.textarea
                  ~id:"qp-api-body"
                  ~rows:3
                  ~value:{|{"title":"Benchmark Keep-Alive","subsystem":"Http","status":"active","priority":1}|}
                  ~placeholder:"JSON body for POST/PUT..."
                  ~style:Style.[ p 10; rounded_lg; bg Palette.slate_950; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:Palette.slate_700 () ]
                  ();
                div ~style:Style.[ flex_row; flex_wrap; gap 10 ] [
                  Dom.button
                    ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-send-api" "1"; Dom.attr "data-q-magnetic" "1" ]
                    ~style:Style.[ px 16; py 9; rounded_lg; bg Palette.sky_400; color Palette.slate_950; border ~width:0 (); bold; text_xs; cursor_pointer ]
                    [ text "Send HTTP Request" ];
                  Dom.button
                    ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-reset-db" "1" ]
                    ~style:Style.[ px 14; py 9; rounded_lg; bg Palette.slate_800; color Palette.amber_400; border ~width:1 ~color:Palette.slate_700 (); bold; text_xs; cursor_pointer ]
                    [ text "Reset Seed Data" ];
                ];
                pre
                  ~attrs:[ Dom.attr "data-qp-api-output" "1" ]
                  ~style:Style.[ p 12; rounded_lg; bg Palette.slate_950; color Palette.emerald_400; text_xs; font_mono; m 0; border ~width:1 ~color:Palette.slate_800 () ]
                  [ text "Click 'Send HTTP Request' to test Express-style routing & middleware." ];
              ];
          ];

        accent_card
          ~accent:"seagreen"
          ~tag:"SQLITE"
          ~title:"2. Working SQL Database (tasks Table)"
          ~subtitle:"Execute SQL queries persisted across reloads in SQLite WAL or browser storage."
          [
            div
              ~attrs:[ Dom.attr "data-qp-sql-workbench" "1" ]
              ~style:Style.[ flex_col; gap 12 ]
              [
                Dom.textarea
                  ~id:"qp-sql-input"
                  ~rows:3
                  ~value:"SELECT id, title, subsystem, status, priority FROM tasks ORDER BY priority ASC;"
                  ~style:Style.[ p 10; rounded_lg; bg Palette.slate_950; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:Palette.slate_700 () ]
                  ();
                div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
                  Dom.button
                    ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-run-sql" "1"; Dom.attr "data-q-magnetic" "1" ]
                    ~style:Style.[ px 16; py 9; rounded_lg; bg Palette.emerald_500; color Palette.slate_950; border ~width:0 (); bold; text_xs; cursor_pointer ]
                    [ text "Run SQL Query" ];
                  Dom.button
                    ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-sql-preset" "insert" ]
                    ~style:Style.[ px 12; py 9; rounded_lg; bg Palette.slate_800; color Palette.slate_200; border ~width:1 ~color:Palette.slate_700 (); text_xs; cursor_pointer ]
                    [ text "Preset: INSERT" ];
                  Dom.button
                    ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-sql-preset" "filter" ]
                    ~style:Style.[ px 12; py 9; rounded_lg; bg Palette.slate_800; color Palette.slate_200; border ~width:1 ~color:Palette.slate_700 (); text_xs; cursor_pointer ]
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

      accent_card
        ~accent:"violet"
        ~tag:"WIRE PROTOCOLS"
        ~title:"Dialect Compilation & RESP2 Framing"
        ~subtitle:"Exact query rewriting and Redis RESP2 frames generated by pure OCaml modules."
        [
          div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 16 ] [
            div ~style:Style.[ flex_col; gap 8 ] [
              span ~style:Style.[ text_xs; bold; color Palette.sky_400 ] [ text "SQLite (?) vs PostgreSQL ($1..$n):" ];
              expressive_code ~title:"compiled-dialects.sql" ~lang:"sql" (Printf.sprintf "-- SQLite / MySQL:\n%s\n\n-- PostgreSQL:\n%s" sqlite_sql pg_sql);
            ];
            div ~style:Style.[ flex_col; gap 8 ] [
              span ~style:Style.[ text_xs; bold; color Palette.emerald_400 ] [ text "Redis RESP2 Wire Command:" ];
              expressive_code ~title:"redis-resp2.txt" ~lang:"text" resp_cmd;
            ];
          ];
        ];
    ])
