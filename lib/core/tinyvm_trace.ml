(* lib/core/tinyvm_trace.ml — Real Quartz.Mirage_adapter HTTP/1.1 wire execution
   and measured footprint data for the TinyVM / Micro-Container showcase. *)

open Quartz

module Static_kv = Mirage_adapter.List_kv_ro (struct
  let files =
    [
      ( "/assets/app.css",
        "body{background:#090b14;color:#f8fafc;font-family:Inter,sans-serif}" );
    ]
end)

module Wal = Store.Wal_store (Io.Hook_clock)
module Vm_app = Mirage_adapter.Make (Io.Hook_clock) (Static_kv) (Wal) (Pubsub.Bus)

type wire_exchange = {
  id : string;
  label : string;
  raw_request : string;
  raw_response : string;
}

type target_profile = {
  id : string;
  name : string;
  image_mb : float;
  size_label : string;
  cold_start : string;
  idle_ram : string;
  layers : string list;
  highlight : bool;
}

let measured_binary_raw_mb = 4.2
let measured_binary_stripped_mb = 3.1

let profiles : target_profile list =
  [
    {
      id = "mirage";
      name = "MirageOS 4 Solo5 TinyVM";
      image_mb = 6.0;
      size_label = "~6 MB VM";
      cold_start = "~20 ms";
      idle_ram = "~10 MB";
      layers = [ "Solo5 Hypervisor"; "OCaml Runtime + Mirage_adapter"; "Crunched Assets" ];
      highlight = true;
    };
    {
      id = "scratch";
      name = "Quartz FROM scratch Container";
      image_mb = 3.8;
      size_label = "~3.8 MB (3.1 MB bin)";
      cold_start = "~5 ms";
      idle_ram = "~12 MB";
      layers = [ "FROM scratch (0 OS pkgs)"; "Stripped OCaml Binary (3.1 MB)"; "public/ Static Assets" ];
      highlight = true;
    };
    {
      id = "node";
      name = "Typical Node / Next / Nuxt Container";
      image_mb = 280.0;
      size_label = "~280 MB";
      cold_start = "~320 ms";
      idle_ram = "~95 MB";
      layers = [ "Debian / Alpine Base OS + Shell"; "libc + OpenSSL + Node.js Runtime"; "node_modules + JS Server Bundle" ];
      highlight = false;
    };
  ]

let vm_instance : Vm_app.t =
  let health_handler _req =
    Middleware.json_res
      (Json.obj
         [
           ("status", Json.string "ok");
           ("target", Json.string "mirage_solo5_hvt");
           ("unix_deps", Json.int 0);
           ("binary_stripped_mb", Json.float measured_binary_stripped_mb);
         ])
  in
  let render_for_session _sess _req =
    Dom.div [ Dom.h1 [ Dom.text "Quartz TinyVM Unikernel" ] ]
  in
  Vm_app.create
    {
      title = "Quartz TinyVM";
      session_secret = "tinyvm-demo-key";
      session_ttl_s = 3600;
      secure_cookies = true;
      client_script = "";
      routes = [];
      redirects = [];
      middlewares = [ Middleware.security_headers () ];
      rpcs = [];
      get_apis = [ ("/api/health", health_handler) ];
      post_apis = [];
      static_assets = [];
      render_for_session;
    }

let format_wire (raw : string) : string =
  let parts = String.split_on_char '\r' raw in
  String.concat "" parts

let run_raw_http ~(id : string) ~(label : string) (raw_request : string) : wire_exchange =
  let _state, resp_opt = Vm_app.handle_raw_http vm_instance ~peer_ip:"10.0.0.2" raw_request in
  let raw_response =
    match resp_opt with
    | Some wire -> format_wire wire
    | None -> "(incomplete HTTP/1.1 frame)"
  in
  { id; label; raw_request = format_wire raw_request; raw_response }

let sample_exchanges () : wire_exchange list =
  [
    run_raw_http ~id:"health" ~label:"GET /api/health (JSON API)"
      "GET /api/health HTTP/1.1\r\nHost: tinyvm.local\r\nConnection: keep-alive\r\n\r\n";
    run_raw_http ~id:"asset" ~label:"GET /assets/app.css (Crunched KV_RO)"
      "GET /assets/app.css HTTP/1.1\r\nHost: tinyvm.local\r\n\r\n";
    run_raw_http ~id:"ssr" ~label:"GET / (SSR HTML Document)"
      "GET / HTTP/1.1\r\nHost: tinyvm.local\r\nAccept: text/html\r\n\r\n";
  ]

let dockerfile_source =
{|FROM ocaml/opam:alpine-3.20-ocaml-5.2 AS builder
WORKDIR /app
RUN sudo apk add --no-cache musl-dev
RUN opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.3.0 -y
COPY . .
RUN opam exec -- dune build bin/main.exe --profile=release \
 && strip _build/default/bin/main.exe

FROM scratch
WORKDIR /srv
COPY --from=builder /app/_build/default/bin/main.exe /srv/quartz_pages
COPY --from=builder /app/public /srv/public
EXPOSE 8080
ENTRYPOINT ["/srv/quartz_pages", "serve", "8080"]|}

let mirage_config_ml =
  Mirage_adapter.generate_config_ml ~app_name:"quartz-pages-tinyvm" ~static_dir:"dist_site"

let mirage_unikernel_ml =
  Mirage_adapter.generate_unikernel_ml ()
