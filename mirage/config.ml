(* MirageOS 4 Solo5 Unikernel configuration (`mirage configure -t hvt`) *)
open Mirage

let main =
  main "Unikernel.Make"
    ~packages:[ package "quartz" ]
    (stackv4v6 @-> kv_ro @-> job)

let stack = generic_stackv4v6 default_network
let assets = crunch "dist_site"

let () = register "quartz-pages-tinyvm" [ main $ stack $ assets ]
