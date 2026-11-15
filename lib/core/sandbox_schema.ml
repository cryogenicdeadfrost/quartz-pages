(* lib/core/sandbox_schema.ml — Parameterized SQL Schema, Seed Data & Dialect Compiler Showcase *)

open Quartz

let tasks_table : Sql.table_schema =
  Sql.table
    ~indexes:[ ("idx_tasks_status", [ "status" ], false) ]
    "tasks"
    [
      Sql.col ~primary_key:true ~autoincrement:true "id" Sql.Col_integer;
      Sql.col ~not_null:true "title" Sql.Col_text;
      Sql.col ~not_null:true "subsystem" Sql.Col_text;
      Sql.col ~not_null:true "status" Sql.Col_text;
      Sql.col ~not_null:true "priority" Sql.Col_integer;
    ]

let migrations : (int * string * string) list =
  [
    ( 1,
      "create_tasks",
      "CREATE TABLE IF NOT EXISTS tasks (id INTEGER PRIMARY KEY, title TEXT NOT NULL, subsystem TEXT NOT NULL, status TEXT NOT NULL, priority INTEGER NOT NULL);"
    );
    ( 2,
      "create_audit_log",
      "CREATE TABLE IF NOT EXISTS audit_log (id INTEGER PRIMARY KEY, action TEXT NOT NULL, actor TEXT NOT NULL, created_at TEXT NOT NULL);"
    );
  ]

let default_seed_tasks =
  [
    ("Verify WCAG AA + APCA luminance matrix", "Contrast", "done", 1);
    ("Benchmark HTTP/1.1 keep-alive pool", "Server", "done", 2);
    ("Test Node 22 node:sqlite bridge", "Db_driver", "active", 1);
    ("Wire Service Worker /sandbox-api router", "Middleware", "active", 2);
    ("Compile WebGPU WGSL torus pipeline", "Scene3d", "queued", 3);
  ]

let bootstrap_db (db : Db_driver.t) : unit =
  ignore (Db_driver.migrate db migrations);
  match Db_driver.query db (Sql.q "SELECT * FROM tasks" []) with
  | Ok [] ->
    List.iter
      (fun (title, sub, status, prio) ->
        ignore
          (Db_driver.exec db
             (Sql.q
                "INSERT INTO tasks (title, subsystem, status, priority) VALUES (?, ?, ?, ?)"
                [ Sql.Text title; Sql.Text sub; Sql.Text status; Sql.Int prio ])))
      default_seed_tasks;
    ignore
      (Db_driver.exec db
         (Sql.q
            "INSERT INTO audit_log (action, actor, created_at) VALUES (?, ?, ?)"
            [ Sql.Text "seed_database"; Sql.Text "quartz_pages"; Sql.Text "2026-11-15T00:00:00Z" ]))
  | _ -> ()

let seed_json_payload () : Json.t =
  Json.obj
    [
      ("tasksDdlPostgres", Json.array (List.map Json.string (Sql.create_table_ddl Sql.Postgres tasks_table)));
      ("tasksDdlSqlite", Json.array (List.map Json.string (Sql.create_table_ddl Sql.Sqlite tasks_table)));
      ( "initialTasks",
        Json.array
          (List.mapi
             (fun i (title, sub, status, prio) ->
               Json.obj
                 [
                   ("id", Json.int (i + 1));
                   ("title", Json.string title);
                   ("subsystem", Json.string sub);
                   ("status", Json.string status);
                   ("priority", Json.int prio);
                 ])
             default_seed_tasks) );
    ]
