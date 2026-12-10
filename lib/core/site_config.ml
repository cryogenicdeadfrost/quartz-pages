(* lib/core/site_config.ml — Shared Navigation & Native Quartz Router Base-Path *)

open Quartz

let repo_url = "https://github.com/cryogenicdeadfrost/quartz"
let site_repo_url = "https://github.com/cryogenicdeadfrost/quartz-pages"
let quartz_version = Version.tag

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
  { id = "ocaml"; label = "OCaml 101"; path = "/ocaml-for-web"; static_file = "ocaml-for-web.html"; title = "OCaml for Web Devs — Quartz"; accent = "emerald" };
  { id = "docs"; label = "Docs"; path = "/docs"; static_file = "docs.html"; title = "Documentation — Quartz"; accent = "violet" };
  { id = "components"; label = "UI"; path = "/components"; static_file = "components.html"; title = "UI & Motion Studio — Quartz"; accent = "rose" };
  { id = "graphics"; label = "3D"; path = "/charts-3d"; static_file = "charts-3d.html"; title = "SVG Charts, Springs & 3D — Quartz"; accent = "amber" };
  { id = "backend"; label = "Backend"; path = "/backend"; static_file = "backend.html"; title = "Express APIs & SQLite Workbench — Quartz"; accent = "emerald" };
  { id = "adapters"; label = "TinyVM"; path = "/adapters"; static_file = "adapters.html"; title = "TinyVM, Micro-Containers & JS Plugs — Quartz"; accent = "cyan" };
  { id = "playground"; label = "Templates"; path = "/playground"; static_file = "playground.html"; title = "Templates & Code Studio — Quartz"; accent = "violet" };
  { id = "contribute"; label = "Contribute"; path = "/contribute"; static_file = "contribute.html"; title = "Contribute & Report Bugs — Quartz"; accent = "cyan" };
]
