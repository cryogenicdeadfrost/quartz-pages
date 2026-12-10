(* bin/main.ml — Quartz v4.4.4.4 Dual-Runtime CLI (`serve`, `check`, `export`)
   Uses native Router.set_base_path, Express-style Api_router (GET/POST/PUT/DELETE),
   Middleware.error_handler, live Import_html/Import_dts endpoints, and strict <= 64 kB checks. *)

open Quartz
open Pages_core
open Pages_routes

let db = Db_driver.connect (Db_driver.Node_sqlite "quartz_pages_sandbox.db")

let make_routes () : Router.route_def list =
  [
    Router.route ~title:"Overview" "/" Page_home.render;
    Router.route ~title:"OCaml 101" "/ocaml-for-web" Page_ocaml.render;
    Router.route ~title:"Docs" "/docs" Page_docs.render;
    Router.route ~title:"Components" "/components" Page_components.render;
    Router.route ~title:"Charts & 3D" "/charts-3d" Page_graphics.render;
    Router.route ~title:"Backend & DB" "/backend" Page_backend.render;
    Router.route ~title:"TinyVM & Plugs" "/adapters" Page_adapters.render;
    Router.route ~title:"Templates" "/playground" Page_playground.render;
    Router.route ~title:"Contribute" "/contribute" Page_contribute.render;
  ]

let json_of_rows (rows : Sql.row list) : Json.t =
  Json.obj
    [
      ("ok", Json.bool true);
      ("driver", Json.string "native_sqlite_wal");
      ("count", Json.int (List.length rows));
      ("rows", Sql.rows_to_json rows);
    ]

let parse_req_fields (req : Middleware.req) : (string * string) list =
  match Json.parse req.body with
  | Ok (Json.Object kvs) ->
    List.filter_map
      (fun (k, v) ->
        match v with
        | Json.String s -> Some (k, s)
        | Json.Int i -> Some (k, string_of_int i)
        | Json.Float f -> Some (k, string_of_float f)
        | Json.Bool b -> Some (k, string_of_bool b)
        | _ -> None)
      kvs
  | _ -> Http.parse_form_urlencoded req.body

let all_tasks_res () : Middleware.res =
  match Db_driver.query db (Sql.q "SELECT id, title, subsystem, status, priority FROM tasks ORDER BY priority ASC, id ASC" []) with
  | Ok rows -> Middleware.json_res (json_of_rows rows)
  | Error err -> Middleware.json_res ~status:"500 Internal Server Error" (Json.obj [ ("ok", Json.bool false); ("error", Json.string err) ])

let register_sandbox_apis () =
  Sandbox_schema.bootstrap_db db;
  use_middleware (Middleware.error_handler ());
  use_middleware (Middleware.request_id ());
  use_middleware (Middleware.cors ());
  use_middleware (Middleware.security_headers ());
  use_middleware (Middleware.req_timer ());

  let api = Api_router.create () in

  Api_router.get api "/health" (fun _ _ ->
    Middleware.json_res
      (Json.obj
         [
           ("ok", Json.bool true);
           ("runtime", Json.string ("quartz-native-" ^ Site_config.quartz_version));
           ("db", Json.string "Node_sqlite / WAL");
           ("worker", Json.string (Option.value (Npm_server_plug.detect_js_runtime ()) ~default:"embedded"));
         ]));

  Api_router.get api "/admin/metrics" (fun _ req ->
    match Middleware.header_opt "authorization" req with
    | Some v when String.length v >= 7 && String.sub v 0 7 = "Bearer " ->
      let st = Isr.get_stats () in
      Middleware.json_res
        (Json.obj
           [
             ("ok", Json.bool true);
             ("isrHits", Json.int st.hits);
             ("isrMisses", Json.int st.misses);
             ("mode", Json.string "native_server_v43");
           ])
    | _ -> Middleware.unauthorized "Bearer token required for /sandbox-api/admin/metrics");

  Api_router.get api "/tasks" (fun _ req ->
    match List.assoc_opt "status" req.query with
    | Some st when st <> "" && st <> "all" ->
      (match Db_driver.query db
               (Sql.q "SELECT id, title, subsystem, status, priority FROM tasks WHERE status = ? ORDER BY priority ASC, id ASC"
                  [ Sql.Text st ])
       with
       | Ok rows -> Middleware.json_res (json_of_rows rows)
       | Error err -> Middleware.bad_request err)
    | _ -> all_tasks_res ());

  Api_router.post api "/tasks" (fun _ req ->
    let fields = parse_req_fields req in
    let title = Option.value (List.assoc_opt "title" fields) ~default:"Untitled Task" in
    let sub = Option.value (List.assoc_opt "subsystem" fields) ~default:"Core" in
    let status = Option.value (List.assoc_opt "status" fields) ~default:"active" in
    let prio =
      match List.assoc_opt "priority" fields with
      | Some p -> Option.value (int_of_string_opt p) ~default:2
      | None -> 2
    in
    match
      Db_driver.exec db
        (Sql.q "INSERT INTO tasks (title, subsystem, status, priority) VALUES (?, ?, ?, ?)"
           [ Sql.Text title; Sql.Text sub; Sql.Text status; Sql.Int prio ])
    with
    | Ok _ ->
      (match Db_driver.query db (Sql.q "SELECT id, title, subsystem, status, priority FROM tasks ORDER BY priority ASC, id ASC" []) with
       | Ok rows -> Middleware.created (json_of_rows rows)
       | Error err -> Middleware.bad_request err)
    | Error err -> Middleware.bad_request err);

  Api_router.put api "/tasks/:id" (fun params req ->
    let id = Option.value (List.assoc_opt "id" params |> Option.map int_of_string_opt |> Option.join) ~default:0 in
    let fields = parse_req_fields req in
    let status = Option.value (List.assoc_opt "status" fields) ~default:"done" in
    match Db_driver.exec db (Sql.q "UPDATE tasks SET status = ? WHERE id = ?" [ Sql.Text status; Sql.Int id ]) with
    | Ok _ -> all_tasks_res ()
    | Error err -> Middleware.bad_request err);

  Api_router.delete api "/tasks/:id" (fun params _ ->
    let id = Option.value (List.assoc_opt "id" params |> Option.map int_of_string_opt |> Option.join) ~default:0 in
    match Db_driver.exec db (Sql.q "DELETE FROM tasks WHERE id = ?" [ Sql.Int id ]) with
    | Ok _ -> all_tasks_res ()
    | Error err -> Middleware.bad_request err);

  Api_router.post api "/sql" (fun _ req ->
    let fields = parse_req_fields req in
    let raw_sql = String.trim (Option.value (List.assoc_opt "sql" fields) ~default:"") in
    if raw_sql = "" then Middleware.bad_request "Empty SQL statement"
    else
      let upper = String.uppercase_ascii raw_sql in
      if String.length upper >= 6 && String.sub upper 0 6 = "SELECT" then
        match Db_driver.query db (Sql.q raw_sql []) with
        | Ok rows -> Middleware.json_res (json_of_rows rows)
        | Error err -> Middleware.bad_request err
      else
        match Db_driver.exec db (Sql.q raw_sql []) with
        | Ok changes ->
          let rows =
            match Db_driver.query db (Sql.q "SELECT id, title, subsystem, status, priority FROM tasks ORDER BY priority ASC, id ASC" []) with
            | Ok rs -> rs
            | Error _ -> []
          in
          Middleware.json_res
            (Json.obj [ ("ok", Json.bool true); ("changes", Json.int changes); ("rows", Sql.rows_to_json rows) ])
        | Error err -> Middleware.bad_request err);

  Api_router.post api "/node-plug" (fun _ req ->
    let fields = parse_req_fields req in
    let input = Option.value (List.assoc_opt "input" fields) ~default:("quartz-" ^ Version.tag) in
    match
      Npm_server_plug.eval_js
        ~expr_fn:"(s, req) => ({ sha256: req('crypto').createHash('sha256').update(String(s)).digest('hex'), nodeVersion: process.version })"
        ~args_json:(Json.to_string (Json.string input))
    with
    | Ok res_json -> Middleware.ok res_json
    | Error err -> Middleware.bad_request err);

  Api_router.post api "/import-html" (fun _ req ->
    let fields = parse_req_fields req in
    let src = Option.value (List.assoc_opt "html" fields) ~default:"" in
    let ocaml = Import_html.convert_html_to_ocaml src in
    Middleware.json_res (Json.obj [ ("ok", Json.bool true); ("ocaml", Json.string ocaml) ]));

  Api_router.post api "/gen-plug" (fun _ req ->
    let fields = parse_req_fields req in
    let pkg = Option.value (List.assoc_opt "pkg" fields) ~default:"acme-crypto" in
    let src = Option.value (List.assoc_opt "dts" fields) ~default:"" in
    let ocaml = Import_dts.generate_ocaml_plug ~pkg src in
    Middleware.json_res (Json.obj [ ("ok", Json.bool true); ("ocaml", Json.string ocaml) ]));

  Api_router.get api "/docs" (fun _ _ ->
    Middleware.json_res (Docs_catalog.catalog_json ()));

  Api_router.post api "/reset" (fun _ _ ->
    ignore (Db_driver.exec db (Sql.q "DELETE FROM tasks" []));
    Sandbox_schema.bootstrap_db db;
    all_tasks_res ());

  mount_router ~prefix:"/sandbox-api" api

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
  run_vite_check ~port:3000 ~max_kb:64.0 ~routes ~sample_paths app;
  let pages =
    List.map
      (fun (it : Site_config.nav_item) -> (it.static_file, Site_config.href it.path, app))
      Site_config.nav_items
  in
  run_vite_build ~out_dir ~base_url ~title:"Quartz — Full-Stack OCaml Web Framework" ~public_dir:"public" pages;
  write_json_asset (Filename.concat out_dir "api/catalog.json") (Snippet_catalog.catalog_json ());
  write_json_asset (Filename.concat out_dir "api/docs.json") (Docs_catalog.catalog_json ());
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
    run_vite_check ~port:3000 ~max_kb:64.0 ~routes ~sample_paths (fun () -> Router.router routes)
  | _ :: "export" :: rest ->
    let out_dir, base_path, base_url =
      parse_export_flags "dist_site" "" "https://cryogenicdeadfrost.github.io/quartz-pages" rest
    in
    run_export ~out_dir ~base_path ~base_url
  | _ ->
    run_export ~out_dir:"dist_site" ~base_path:"" ~base_url:"https://cryogenicdeadfrost.github.io/quartz-pages"
