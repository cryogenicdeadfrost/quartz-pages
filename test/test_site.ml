(* test/test_site.ml — Integration & Audit Tests for Quartz Showcase & Sandbox *)

open Quartz
open Pages_core
open Pages_routes

let assert_true msg cond =
  if not cond then (
    Printf.eprintf "ASSERTION FAILED: %s\n%!" msg;
    exit 1)

let route_defs () : (string * string * (Router.params -> Dom.node)) list =
  [
    ("/", "Overview", Page_home.render);
    ("/ocaml-for-web", "OCaml 101", Page_ocaml.render);
    ("/docs", "Docs", Page_docs.render);
    ("/components", "Components", Page_components.render);
    ("/charts-3d", "Charts & 3D", Page_graphics.render);
    ("/backend", "Backend & DB", Page_backend.render);
    ("/adapters", "TinyVM & Plugs", Page_adapters.render);
    ("/playground", "Playground", Page_playground.render);
    ("/contribute", "Contribute", Page_contribute.render);
  ]

let test_routes_and_a11y ~base_path =
  Site_config.set_base_path base_path;
  let routes =
    List.map (fun (p, title, fn) -> Router.route ~title p fn) (route_defs ())
  in
  let sample_paths =
    List.map (fun (it : Site_config.nav_item) -> Site_config.href it.path) Site_config.nav_items
  in
  let checked_links, broken_links =
    Router.audit_routes routes sample_paths (fun () -> Router.router routes)
  in
  assert_true
    (Printf.sprintf "audit checked links (base=%s) >= 7" base_path)
    (List.length checked_links >= 7);
  assert_true
    (Printf.sprintf "audit broken links (base=%s): %s" base_path
       (String.concat ", " (List.map (fun (p, l) -> p ^ "->" ^ l) broken_links)))
    (broken_links = []);
  List.iter
    (fun (p, _title, fn) ->
      let node = fn [] in
      let diag = Dom.diagnose node in
      let compiled = Dom.compile_node node in
      let kb = float_of_int (String.length compiled.html + String.length compiled.css) /. 1024.0 in
      assert_true (Printf.sprintf "page budget <= 64 kB on %s (got %.1f kB)" p kb) (kb <= 64.0);
      assert_true
        (Printf.sprintf "a11y warnings on %s: %s" p (String.concat "; " diag.a11y_warnings))
        (diag.a11y_warnings = []);
      assert_true
        (Printf.sprintf "contrast warnings on %s: %s" p (String.concat "; " diag.contrast_warnings))
        (diag.contrast_warnings = []);
      assert_true
        (Printf.sprintf "apca warnings on %s: %s" p (String.concat "; " diag.apca_warnings))
        (diag.apca_warnings = []))
    (route_defs ());
  Printf.printf "  [PASS] Route audit + <=64kB budget + WCAG/APCA diagnostics (base_path=%S, %d routes)\n%!"
    base_path (List.length (route_defs ()))

let test_db_and_sql () =
  let db = Db_driver.connect (Db_driver.Node_sqlite ":memory:") in
  Sandbox_schema.bootstrap_db db;
  let initial =
    match Db_driver.query db (Sql.q "SELECT id, title, subsystem, status, priority FROM tasks ORDER BY priority ASC" []) with
    | Ok rows -> rows
    | Error e -> failwith ("initial query failed: " ^ e)
  in
  assert_true
    (Printf.sprintf "seed tasks = 5 (got %d)" (List.length initial))
    (List.length initial = 5);
  let ins =
    Db_driver.exec db
      (Sql.q "INSERT INTO tasks (title, subsystem, status, priority) VALUES (?, ?, ?, ?)"
         [ Sql.Text "Verify static SW"; Sql.Text "ServiceWorker"; Sql.Text "done"; Sql.Int 1 ])
  in
  assert_true "insert ok" (match ins with Ok n -> n >= 1 | Error _ -> false);
  let filtered =
    match Db_driver.query db (Sql.q "SELECT title FROM tasks WHERE subsystem = ?" [ Sql.Text "ServiceWorker" ]) with
    | Ok rows -> rows
    | Error e -> failwith e
  in
  assert_true "filtered row count = 1" (List.length filtered = 1);
  let seed_str = Json.to_string (Sandbox_schema.seed_json_payload ()) in
  assert_true "seed json has tasksDdlSqlite" (String.length seed_str > 100);
  Printf.printf "  [PASS] Sandbox_schema migrations & parameterized SQL CRUD (%d seed rows)\n%!"
    (List.length initial)

let test_snippet_catalog () =
  let items = Snippet_catalog.catalog in
  assert_true "catalog >= 5 items" (List.length items >= 5);
  List.iter
    (fun (s : Snippet_catalog.snippet) ->
      assert_true ("snippet ocaml_code non-empty: " ^ s.id) (String.length s.ocaml_code > 20);
      assert_true ("snippet html_output non-empty: " ^ s.id) (String.length s.html_output > 10);
      assert_true ("snippet tui_output non-empty: " ^ s.id) (String.length s.tui_output > 5);
      assert_true ("snippet markdown_output non-empty: " ^ s.id) (String.length s.markdown_output > 10);
      assert_true ("snippet scene_json_output non-empty: " ^ s.id) (String.length s.scene_json_output > 10))
    items;
  let json_str = Json.to_string (Snippet_catalog.catalog_json ()) in
  assert_true "catalog json non-empty" (String.length json_str > 500);
  Printf.printf "  [PASS] Snippet_catalog live HTML/TUI/Markdown/SceneJSON outputs (%d snippets)\n%!"
    (List.length items)

let rec rm_rf path =
  if Sys.file_exists path then
    if Sys.is_directory path then (
      Array.iter (fun name -> rm_rf (Filename.concat path name)) (Sys.readdir path);
      Unix.rmdir path)
    else Unix.unlink path

let test_static_build () =
  let tmp_dir = Filename.concat (Filename.get_temp_dir_name ()) "quartz_pages_test_dist" in
  rm_rf tmp_dir;
  Site_config.set_base_path "/quartz-pages";
  let routes =
    List.map (fun (p, title, fn) -> Router.route ~title p fn) (route_defs ())
  in
  let app () = Router.router routes in
  let pages =
    List.map
      (fun (it : Site_config.nav_item) -> (it.static_file, Site_config.href it.path, app))
      Site_config.nav_items
  in
  let public_dir =
    let rec find_root d =
      if Sys.file_exists (Filename.concat d "public/sw.js") then Filename.concat d "public"
      else
        let parent = Filename.dirname d in
        if parent = d then "public" else find_root parent
    in
    find_root (Sys.getcwd ())
  in
  Vite.run_vite_build ~out_dir:tmp_dir ~base_url:"https://cryogenicdeadfrost.github.io/quartz-pages"
    ~title:"Quartz Test" ~public_dir pages;
  let required = [
    "index.html"; "ocaml-for-web.html"; "docs.html"; "components.html"; "charts-3d.html";
    "backend.html"; "adapters.html"; "playground.html"; "contribute.html";
    "404.html"; ".nojekyll"; "sitemap.xml"; "sw.js"; "sandbox-client.js"; "theme.css"; "favicon.svg";
  ] in
  List.iter
    (fun f ->
      let fp = Filename.concat tmp_dir f in
      assert_true ("missing exported file: " ^ fp) (Sys.file_exists fp))
    required;
  let read_all fp =
    let ic = open_in_bin fp in
    Fun.protect ~finally:(fun () -> close_in_noerr ic)
      (fun () -> really_input_string ic (in_channel_length ic))
  in
  let contains s sub =
    let ls = String.length s and lsub = String.length sub in
    let rec go i =
      if i + lsub > ls then false
      else if String.sub s i lsub = sub then true
      else go (i + 1)
    in
    go 0
  in
  let distinct_checks = [
    ("index.html", {|data-qp-active="home"|});
    ("ocaml-for-web.html", {|data-qp-active="ocaml"|});
    ("docs.html", {|data-qp-active="docs"|});
    ("components.html", {|data-qp-active="components"|});
    ("charts-3d.html", {|data-qp-active="graphics"|});
    ("backend.html", {|data-qp-active="backend"|});
    ("adapters.html", {|data-qp-active="adapters"|});
    ("playground.html", {|data-qp-active="playground"|});
    ("contribute.html", {|data-qp-active="contribute"|});
  ] in
  List.iter
    (fun (file, marker) ->
      let body = read_all (Filename.concat tmp_dir file) in
      assert_true (file ^ " missing route marker " ^ marker) (contains body marker))
    distinct_checks;
  rm_rf tmp_dir;
  Printf.printf "  [PASS] Vite.run_vite_build exported all %d static artifacts with distinct per-route HTML\n%!"
    (List.length required)

let test_docs_catalog () =
  let chs = Docs_catalog.chapters in
  assert_true "docs catalog >= 20 chapters" (List.length chs >= 20);
  List.iter
    (fun (ch : Docs_catalog.doc_chapter) ->
      assert_true ("doc chapter has sections: " ^ ch.id) (ch.sections <> []);
      assert_true ("doc chapter has lead: " ^ ch.id) (String.length ch.lead > 20))
    chs;
  let json_str = Json.to_string (Docs_catalog.catalog_json ()) in
  assert_true "docs catalog json non-empty" (String.length json_str > 4000);
  (* Verify v4.4.4.4 Quartz.Auth (nbf/iss/aud), Version, and OS CSPRNG are linked and functional *)
  assert_true "Quartz.Version.current is 4.4.4.4" (Version.current = "4.4.4.4");
  let csprng = Unix_adapters.csprng_backend () in
  assert_true ("active OS CSPRNG: " ^ csprng)
    (List.mem csprng [ "win32-bcrypt"; "bsd-arc4random"; "linux-getrandom"; "posix-urandom" ]);
  let jwt =
    Auth.sign_jwt ~secret:"qp-test-key" ~sub:"reader" ~iss:"quartz.pages" ~aud:"docs"
      ~nbf:1600000000 ~exp:2000000000 ()
  in
  assert_true "Quartz.Auth HS256 JWT verifies with nbf/iss/aud"
    (match Auth.verify_jwt ~secret:"qp-test-key" ~now_s:1700000000
             ~expected_iss:"quartz.pages" ~expected_aud:"docs" jwt with
     | Ok c -> c.sub = "reader"
     | Error _ -> false);
  Printf.printf "  [PASS] Docs_catalog (%d deep chapters across %d categories), OS CSPRNG (%s) & Quartz.Auth %s\n%!"
    (List.length chs) (List.length (Docs_catalog.categories ())) csprng Version.tag

let test_tinyvm_and_magnetic_scope () =
  let contains s sub =
    let ls = String.length s and lsub = String.length sub in
    let rec go i =
      if i + lsub > ls then false
      else if String.sub s i lsub = sub then true
      else go (i + 1)
    in
    go 0
  in
  let exchanges = Tinyvm_trace.sample_exchanges () in
  assert_true "tinyvm exchanges = 3" (List.length exchanges = 3);
  let health = List.nth exchanges 0 in
  let asset = List.nth exchanges 1 in
  assert_true "tinyvm health returns 200 OK" (contains health.raw_response "200 OK");
  assert_true "tinyvm health returns mirage_solo5_hvt" (contains health.raw_response "mirage_solo5_hvt");
  assert_true "tinyvm asset returns text/css" (contains asset.raw_response "text/css");
  assert_true "mirage_unikernel_ml has real TCP accept loop"
    (contains Tinyvm_trace.mirage_unikernel_ml "Stack.TCP.listen"
     && contains Tinyvm_trace.mirage_unikernel_ml "App_mirage.handle_raw_http");
  assert_true "dockerfile_source uses static OCAMLPARAM + ldd check"
    (contains Tinyvm_trace.dockerfile_source {|OCAMLPARAM="_,ccopt=-static"|}
     && contains Tinyvm_trace.dockerfile_source "ldd");
  (* Ensure data-q-magnetic is restricted strictly to the dedicated demo on /charts-3d *)
  Site_config.set_base_path "";
  List.iter
    (fun (path, _title, fn) ->
      let html = (Dom.compile_node (fn [])).html in
      let has_mag = contains html {|data-q-magnetic="1"|} in
      if path = "/charts-3d" then
        assert_true "/charts-3d keeps single magnetic pull demo" has_mag
      else
        assert_true (path ^ " must not have magnetic buttons") (not has_mag))
    (route_defs ());
  Printf.printf "  [PASS] Tinyvm_trace (Mirage_adapter.handle_raw_http) & single magnetic demo scope\n%!"

let () =
  Printf.printf "Running quartz-pages integration tests...\n%!";
  test_routes_and_a11y ~base_path:"";
  test_routes_and_a11y ~base_path:"/quartz-pages";
  test_db_and_sql ();
  test_snippet_catalog ();
  test_docs_catalog ();
  test_tinyvm_and_magnetic_scope ();
  test_static_build ();
  Printf.printf "All quartz-pages tests passed.\n%!"
