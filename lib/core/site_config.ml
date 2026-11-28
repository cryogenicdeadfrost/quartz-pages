(* lib/core/site_config.ml — Shared Navigation & Native Quartz v4.3.0 Router Base-Path *)

open Quartz

let repo_url = "https://github.com/cryogenicdeadfrost/quartz"
let site_repo_url = "https://github.com/cryogenicdeadfrost/quartz-pages"
let quartz_version = "v4.4.0"

let set_base_path (p : string) : unit = Router.set_base_path p
let get_base_path () : string = Router.base_path ()
let href (route_path : string) : string = Router.href route_path

type nav_item = {
  id : string;
  label : string;
  path : string;
  static_file : string;
  title : string;
  accent : string;
}

let nav_items : nav_item list = [
  { id = "home"; label = "Overview"; path = "/"; static_file = "index.html"; title = "Quartz — Full-Stack OCaml Web Framework"; accent = "cyan" };
  { id = "docs"; label = "Docs"; path = "/docs"; static_file = "docs.html"; title = "Documentation — Quartz"; accent = "violet" };
  { id = "components"; label = "Components"; path = "/components"; static_file = "components.html"; title = "UI & Motion Studio — Quartz"; accent = "rose" };
  { id = "graphics"; label = "Charts & 3D"; path = "/charts-3d"; static_file = "charts-3d.html"; title = "SVG Charts, Springs & 3D — Quartz"; accent = "amber" };
  { id = "backend"; label = "Backend & DB"; path = "/backend"; static_file = "backend.html"; title = "Express APIs & SQLite Workbench — Quartz"; accent = "emerald" };
  { id = "adapters"; label = "JS Adapters"; path = "/adapters"; static_file = "adapters.html"; title = "JS/Node Plugs & Translators — Quartz"; accent = "cyan" };
  { id = "playground"; label = "Templates"; path = "/playground"; static_file = "playground.html"; title = "Templates & Code Studio — Quartz"; accent = "violet" };
]
