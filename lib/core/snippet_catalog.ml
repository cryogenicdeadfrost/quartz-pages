(* lib/core/snippet_catalog.ml — Curated OCaml Snippets + Live Multi-Renderer Compilation *)

open Quartz

type snippet = {
  id : string;
  title : string;
  category : string;
  summary : string;
  ocaml_code : string;
  html_output : string;
  tui_output : string;
  markdown_output : string;
  scene_json_output : string;
}

let compile_outputs (node : Dom.node) : string * string * string * string =
  let html = Dom.render_to_string node in
  let tui = Tui.render_tui ~width:62 ~height:10 node in
  let md = Custom_renderer.render_markdown node in
  let scene = Custom_renderer.render_json_scene node in
  (html, tui, md, scene)

let hero_sample_node ~count ~replicas () : Dom.node =
  let rps = count * 1200 + replicas * 4500 in
  card
    ~title:"Cluster Edge Control Plane"
    ~subtitle:(Printf.sprintf "Active replicas: %d | Throughput: %d req/s" replicas rps)
    [
      div ~style:Style.[ flex_row; gap 8; items_center ] [
        badge ~variant:Success "ONLINE";
        span [ textf "Handled requests: %d" count ];
      ];
    ]

let catalog : snippet list =
  let s1_html, s1_tui, s1_md, s1_json =
    compile_outputs (hero_sample_node ~count:42 ~replicas:3 ())
  in
  let s2_node =
    div ~style:Style.[ flex_col; gap 10; p 16 ] [
      h2 [ text "Typed GADT Route Match" ];
      p [ text "Matched /cluster/eu-central/7 safely without string casting." ];
    ]
  in
  let s2_html, s2_tui, s2_md, s2_json = compile_outputs s2_node in
  let s3_node =
    div ~style:Style.[ flex_col; gap 10; p 16 ] [
      h2 [ text "Parameterized SQL Query" ];
      p [ text "SELECT * FROM tasks WHERE status = ? ORDER BY priority ASC" ];
    ]
  in
  let s3_html, s3_tui, s3_md, s3_json = compile_outputs s3_node in
  let s4_node =
    div ~style:Style.[ flex_col; gap 10; p 16 ] [
      h2 [ text "Composable Middleware Stack" ];
      p [ text "cors -> rate_cop (12 req/10s) -> csrf_shield -> etag -> req_timer" ];
    ]
  in
  let s4_html, s4_tui, s4_md, s4_json = compile_outputs s4_node in
  let s5_node =
    div ~style:Style.[ flex_col; gap 10; p 16 ] [
      h2 [ text "Universal NPM Plug Adapter" ];
      p [ text "Client ESM (esm.sh) + Server Node NDJSON Worker (Io.PLUG_TRANSPORT)" ];
    ]
  in
  let s5_html, s5_tui, s5_md, s5_json = compile_outputs s5_node in
  [
    {
      id = "signals";
      title = "Reactive Signals & Derived Memos";
      category = "Reactivity";
      summary = "Fine-grained Signals drive UI DOM, TUI ASCII boxes, Markdown, and Scene JSON from one component.";
      ocaml_code =
{|open Quartz

let replicas = use_signal 3
let throughput = use_memo (fun () -> !~replicas * 4500)

let cluster_card () =
  let sub =
    Printf.sprintf "Replicas: %d (%d req/s)"
      !~replicas !~throughput
  in
  card ~title:"Cluster Edge Control Plane"
    ~subtitle:sub [
    btn ~variant:Primary
      ~on_click:(fun () -> Signal.update replicas succ)
      "+ Scale Replica";
  ]|};
      html_output = s1_html;
      tui_output = s1_tui;
      markdown_output = s1_md;
      scene_json_output = s1_json;
    };
    {
      id = "gadt_routing";
      title = "Type-Safe GADT Path Routing";
      category = "Routing";
      summary = "Incorrect parameter types fail at compile time with zero runtime string parsing bugs.";
      ocaml_code =
{|open Quartz

let cluster_route =
  Router.gadt_route ~title:"Cluster Node"
    Router.Path.(s "cluster" @@ str @@ int nil)
    (fun region shard_id ->
      card ~title:("Region: " ^ region)
        [ textf "Shard #%d healthy" shard_id ])|};
      html_output = s2_html;
      tui_output = s2_tui;
      markdown_output = s2_md;
      scene_json_output = s2_json;
    };
    {
      id = "sql_db";
      title = "Parameterized SQL & Migrations";
      category = "Database";
      summary = "Write ? or $1..$n once; compile safely for SQLite, PostgreSQL, or LibSQL Hrana HTTP.";
      ocaml_code =
{|open Quartz

let db = Db_driver.connect (Db_driver.Node_sqlite "app.db")

let active_tasks () =
  Db_driver.query db
    (Sql.q "SELECT * FROM tasks WHERE status = ? ORDER BY priority ASC"
      [ Sql.Text "active" ])|};
      html_output = s3_html;
      tui_output = s3_tui;
      markdown_output = s3_md;
      scene_json_output = s3_json;
    };
    {
      id = "middleware";
      title = "Middleware Pipeline & Rate Limiter";
      category = "Backend";
      summary = "Chain CORS, token-bucket rate limiting, CSRF, ETag 304, request IDs, and JSON logging.";
      ocaml_code =
{code|open Quartz

let () =
  use_middleware (Middleware.request_id ());
  use_middleware (Middleware.cors ());
  use_middleware (Middleware.rate_cop ~capacity:20 ~refill_per_sec:2.0 ());
  use_middleware (Middleware.req_timer ());
  api_get "/api/health" (fun _ -> {|{"status":"ok"}|})|code};
      html_output = s4_html;
      tui_output = s4_tui;
      markdown_output = s4_md;
      scene_json_output = s4_json;
    };
    {
      id = "npm_plug";
      title = "Zero-Porting JS & Node Plugs";
      category = "Adapters";
      summary = "Mount React/Vanilla ESM browser packages or call Node.js packages synchronously over NDJSON stdio.";
      ocaml_code =
{|open Quartz

let chart_widget =
  Npm_plug.component ~pkg:"chart.js" ~version:"4.4.1"
    ~export_name:"Chart" ~framework:`Vanilla
    ~props:[ ("type", Json.string "bar") ] ()

let server_digest input =
  Npm_server_plug.eval_js
    ~expr_fn:"(s, req) => req('crypto').createHash('sha256').update(s).digest('hex')"
    ~args_json:(Json.to_string (Json.string input))|};
      html_output = s5_html;
      tui_output = s5_tui;
      markdown_output = s5_md;
      scene_json_output = s5_json;
    };
  ]

let catalog_json () : Json.t =
  Json.array
    (List.map
       (fun s ->
         Json.obj
           [
             ("id", Json.string s.id);
             ("title", Json.string s.title);
             ("category", Json.string s.category);
             ("summary", Json.string s.summary);
             ("ocaml", Json.string s.ocaml_code);
             ("html", Json.string s.html_output);
             ("tui", Json.string s.tui_output);
             ("markdown", Json.string s.markdown_output);
             ("jsonScene", Json.string s.scene_json_output);
           ])
       catalog)
