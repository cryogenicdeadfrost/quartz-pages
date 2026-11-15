(* bin/main.ml — CLI Entry Point for Quartz Showcase & Sandbox (`serve`, `check`, `export`) *)

open Quartz
open Pages_core
open Pages_routes

let db = Db_driver.connect (Db_driver.Node_sqlite "quartz_pages_sandbox.db")

let make_routes () : Router.route_def list =
  let bp = Site_config.get_base_path () in
  let defs = [
    ("/", "Overview", Page_home.render);
    ("/docs", "Docs", Page_docs.render);
    ("/components", "Components", Page_components.render);
    ("/charts-3d", "Charts & 3D", Page_graphics.render);
    ("/backend", "Backend & DB", Page_backend.render);
    ("/adapters", "JS Adapters", Page_adapters.render);
    ("/playground", "Playground", Page_playground.render);
  ] in
  List.concat_map
    (fun (path, title, fn) ->
      let primary = Router.route ~title path fn in
      if bp = "" then [ primary ]
      else
        let prefixed_path = if path = "/" then bp ^ "/" else bp ^ path in
        [ primary; Router.route ~title prefixed_path fn ])
    defs

let json_of_rows (rows : Sql.row list) : string =
  Json.to_string
    (Json.obj
       [
         ("ok", Json.bool true);
         ("driver", Json.string "native_sqlite_wal");
         ("count", Json.int (List.length rows));
         ("rows", Sql.rows_to_json rows);
       ])

let register_sandbox_apis () =
  Sandbox_schema.bootstrap_db db;
  use_middleware (Middleware.request_id ());
  use_middleware (Middleware.cors ());
  use_middleware (Middleware.security_headers ());
  use_middleware (Middleware.req_timer ());

  api_get "/sandbox-api/health" (fun _ ->
    Json.to_string
      (Json.obj
         [
           ("ok", Json.bool true);
           ("runtime", Json.string ("quartz-native-" ^ Site_config.quartz_version));
           ("db", Json.string "Node_sqlite / WAL");
           ("worker", Json.string (Option.value (Npm_server_plug.detect_js_runtime ()) ~default:"embedded"));
         ]));

  api_get "/sandbox-api/tasks" (fun qs ->
    let status_opt = List.assoc_opt "status" qs in
    let q =
      match status_opt with
      | Some st when st <> "" && st <> "all" ->
        Sql.q "SELECT id, title, subsystem, status, priority FROM tasks WHERE status = ? ORDER BY priority ASC"
          [ Sql.Text st ]
      | _ ->
        Sql.q "SELECT id, title, subsystem, status, priority FROM tasks ORDER BY priority ASC" []
    in
    match Db_driver.query db q with
    | Ok rows -> json_of_rows rows
    | Error err -> Json.to_string (Json.obj [ ("ok", Json.bool false); ("error", Json.string err) ]));

  api_get "/sandbox-api/admin/metrics" (fun _ ->
    let st = Isr.get_stats () in
    Json.to_string
      (Json.obj
         [
           ("ok", Json.bool true);
           ("isrHits", Json.int st.hits);
           ("isrMisses", Json.int st.misses);
           ("mode", Json.string "native_server");
         ]));

  api_post "/sandbox-api/tasks/create" (fun form ->
    let title = Option.value (List.assoc_opt "title" form) ~default:"Untitled Task" in
    let sub = Option.value (List.assoc_opt "subsystem" form) ~default:"Core" in
    let status = Option.value (List.assoc_opt "status" form) ~default:"active" in
    let prio =
      match List.assoc_opt "priority" form with
      | Some p -> Option.value (int_of_string_opt p) ~default:2
      | None -> 2
    in
    match
      Db_driver.exec db
        (Sql.q
           "INSERT INTO tasks (title, subsystem, status, priority) VALUES (?, ?, ?, ?)"
           [ Sql.Text title; Sql.Text sub; Sql.Text status; Sql.Int prio ])
    with
    | Ok _ ->
      (match Db_driver.query db (Sql.q "SELECT id, title, subsystem, status, priority FROM tasks ORDER BY priority ASC" []) with
       | Ok rows -> json_of_rows rows
       | Error err -> Json.to_string (Json.obj [ ("ok", Json.bool false); ("error", Json.string err) ]))
    | Error err -> Json.to_string (Json.obj [ ("ok", Json.bool false); ("error", Json.string err) ]));

  api_post "/sandbox-api/sql" (fun form ->
    let raw_sql = String.trim (Option.value (List.assoc_opt "sql" form) ~default:"") in
    if raw_sql = "" then
      Json.to_string (Json.obj [ ("ok", Json.bool false); ("error", Json.string "Empty SQL statement") ])
    else
      let upper = String.uppercase_ascii raw_sql in
      if String.length upper >= 6 && String.sub upper 0 6 = "SELECT" then
        match Db_driver.query db (Sql.q raw_sql []) with
        | Ok rows -> json_of_rows rows
        | Error err -> Json.to_string (Json.obj [ ("ok", Json.bool false); ("error", Json.string err) ])
      else
        match Db_driver.exec db (Sql.q raw_sql []) with
        | Ok changes ->
          let rows =
            match Db_driver.query db (Sql.q "SELECT id, title, subsystem, status, priority FROM tasks ORDER BY priority ASC" []) with
            | Ok rs -> rs
            | Error _ -> []
          in
          Json.to_string
            (Json.obj
               [
                 ("ok", Json.bool true);
                 ("changes", Json.int changes);
                 ("rows", Sql.rows_to_json rows);
               ])
        | Error err -> Json.to_string (Json.obj [ ("ok", Json.bool false); ("error", Json.string err) ]));

  api_post "/sandbox-api/node-plug" (fun form ->
    let input = Option.value (List.assoc_opt "input" form) ~default:"quartz-v4.2.2" in
    match
      Npm_server_plug.eval_js
        ~expr_fn:"(s, req) => ({ sha256: req('crypto').createHash('sha256').update(String(s)).digest('hex'), nodeVersion: process.version })"
        ~args_json:(Json.to_string (Json.string input))
    with
    | Ok res_json -> res_json
    | Error err -> Json.to_string (Json.obj [ ("ok", Json.bool false); ("error", Json.string err) ]));

  api_post "/sandbox-api/reset" (fun _ ->
    ignore (Db_driver.exec db (Sql.q "DELETE FROM tasks" []));
    Sandbox_schema.bootstrap_db db;
    match Db_driver.query db (Sql.q "SELECT id, title, subsystem, status, priority FROM tasks ORDER BY priority ASC" []) with
    | Ok rows -> json_of_rows rows
    | Error err -> Json.to_string (Json.obj [ ("ok", Json.bool false); ("error", Json.string err) ]))

let write_json_asset path json =
  Deploy.ensure_dir_p (Filename.dirname path);
  let oc = open_out_bin path in
  Fun.protect
    ~finally:(fun () -> close_out_noerr oc)
    (fun () -> output_string oc (Json.to_pretty_string json))

let rec parse_export_flags out_dir base_path base_url = function
  | [] -> (out_dir, base_path, base_url)
  | "--base-path" :: p :: rest -> parse_export_flags out_dir p base_url rest
  | "--base-url" :: u :: rest -> parse_export_flags out_dir base_path u rest
  | dir :: rest when String.length dir > 0 && dir.[0] <> '-' && out_dir = "dist_site" ->
    parse_export_flags dir base_path base_url rest
  | _ :: rest -> parse_export_flags out_dir base_path base_url rest

let run_export ~out_dir ~base_path ~base_url =
  Site_config.set_base_path base_path;
  let routes = make_routes () in
  let app () = Router.router routes in
  let sample_paths = List.map (fun (it : Site_config.nav_item) -> Site_config.href it.path) Site_config.nav_items in
  run_vite_check ~port:3000 ~max_kb:96.0 ~routes ~sample_paths app;
  let pages =
    List.map
      (fun (it : Site_config.nav_item) ->
        let route_p = Site_config.href it.path in
        let page_view () =
          match Router.resolve routes route_p with
          | Router.Matched { view; _ } -> view
          | _ -> app ()
        in
        (it.static_file, route_p, page_view))
      Site_config.nav_items
  in
  run_vite_build ~out_dir ~base_url ~title:"Quartz — Full-Stack OCaml Web Framework" ~public_dir:"public" pages;
  write_json_asset (Filename.concat out_dir "api/catalog.json") (Snippet_catalog.catalog_json ());
  write_json_asset (Filename.concat out_dir "api/seed.json") (Sandbox_schema.seed_json_payload ());
  Printf.printf "  [OK] Wrote static API catalogs -> %s/api/*.json\n%!" out_dir

let () =
  register_sandbox_apis ();
  let args = Array.to_list Sys.argv in
  match args with
  | _ :: "serve" :: port_s :: _ ->
    Site_config.set_base_path "";
    let port = Option.value ~default:3000 (int_of_string_opt port_s) in
    let routes = make_routes () in
    run_browser ~port ~title:"Quartz Showcase & Docs" ~public_dir:"public" ~routes (fun () -> Router.router routes)
  | _ :: "serve" :: _ ->
    Site_config.set_base_path "";
    let routes = make_routes () in
    run_browser ~port:3000 ~title:"Quartz Showcase & Docs" ~public_dir:"public" ~routes (fun () -> Router.router routes)
  | _ :: "check" :: _ ->
    Site_config.set_base_path "";
    let routes = make_routes () in
    let sample_paths = List.map (fun (it : Site_config.nav_item) -> it.path) Site_config.nav_items in
    run_vite_check ~port:3000 ~max_kb:96.0 ~routes ~sample_paths (fun () -> Router.router routes)
  | _ :: "export" :: rest ->
    let out_dir, base_path, base_url =
      parse_export_flags "dist_site" "" "https://cryogenicdeadfrost.github.io/quartz-pages" rest
    in
    run_export ~out_dir ~base_path ~base_url
  | _ ->
    run_export ~out_dir:"dist_site" ~base_path:"" ~base_url:"https://cryogenicdeadfrost.github.io/quartz-pages"
