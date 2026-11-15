(* lib/core/site_config.ml — Shared Navigation, Subpath Prefixing & Release Metadata *)

let repo_url = "https://github.com/cryogenicdeadfrost/quartz"
let site_repo_url = "https://github.com/cryogenicdeadfrost/quartz-pages"
let quartz_version = "v4.2.2"

let base_path_ref : string ref = ref ""

let normalize_base_path (p : string) : string =
  let trimmed = String.trim p in
  if trimmed = "" || trimmed = "/" then ""
  else
    let with_lead = if trimmed.[0] = '/' then trimmed else "/" ^ trimmed in
    let n = String.length with_lead in
    if n > 1 && with_lead.[n - 1] = '/' then String.sub with_lead 0 (n - 1)
    else with_lead

let set_base_path (p : string) : unit =
  base_path_ref := normalize_base_path p

let get_base_path () : string = !base_path_ref

let href (route_path : string) : string =
  let clean =
    if route_path = "" || route_path = "/" then "/"
    else if route_path.[0] = '/' then route_path
    else "/" ^ route_path
  in
  let bp = !base_path_ref in
  if bp = "" then clean
  else if clean = "/" then bp ^ "/"
  else bp ^ clean

type nav_item = {
  id : string;
  label : string;
  path : string;
  static_file : string;
  title : string;
}

let nav_items : nav_item list = [
  { id = "home"; label = "Overview"; path = "/"; static_file = "index.html"; title = "Quartz — Full-Stack OCaml Web Framework" };
  { id = "docs"; label = "Docs"; path = "/docs"; static_file = "docs.html"; title = "Documentation — Quartz" };
  { id = "components"; label = "Components"; path = "/components"; static_file = "components.html"; title = "UI & WAI-ARIA Components — Quartz" };
  { id = "graphics"; label = "Charts & 3D"; path = "/charts-3d"; static_file = "charts-3d.html"; title = "SVG Charts, Springs & 3D — Quartz" };
  { id = "backend"; label = "Backend & DB"; path = "/backend"; static_file = "backend.html"; title = "Middleware, APIs & SQLite Workbench — Quartz" };
  { id = "adapters"; label = "JS Adapters"; path = "/adapters"; static_file = "adapters.html"; title = "JS/Node Plugs & Cloud Deploy — Quartz" };
  { id = "playground"; label = "Templates & Playground"; path = "/playground"; static_file = "playground.html"; title = "Templates & Snippet Playground — Quartz" };
]
