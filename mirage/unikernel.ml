open Lwt.Infix
open Quartz

(* MirageOS 4 Solo5 Unikernel wired through Quartz.Mirage_adapter.
   - Preloads crunched static files from Mirage_kv.RO into memory at boot
   - Listens on TCP :8080 and feeds raw HTTP/1.1 bytes into handle_raw_http
   - Zero Unix, zero Linux kernel, zero filesystem syscalls *)
module Make (Stack : Tcpip.Stack.V4V6) (Assets : Mirage_kv.RO) = struct
  let loaded_assets : (string, string) Hashtbl.t = Hashtbl.create 32

  module Crunched_kv : Mirage_adapter.KV_RO = struct
    let get_static path = Hashtbl.find_opt loaded_assets path
  end

  module Store = Store.Wal_store (Io.Hook_clock)
  module App_mirage =
    Mirage_adapter.Make (Io.Hook_clock) (Crunched_kv) (Store) (Pubsub.Bus)

  let preload_kv assets =
    let rec walk key =
      Assets.list assets key >>= function
      | Error _ -> Lwt.return_unit
      | Ok entries ->
        Lwt_list.iter_s
          (fun (name, kind) ->
            let child = Mirage_kv.Key.add key (Mirage_kv.Key.basename name) in
            match kind with
            | `Dictionary -> walk child
            | `Value ->
              Assets.get assets child >|= function
              | Ok data ->
                let path = "/" ^ Mirage_kv.Key.to_string child in
                Hashtbl.replace loaded_assets path data
              | Error _ -> ())
          entries
    in
    walk Mirage_kv.Key.empty

  let make_app () =
    App_mirage.create
      {
        title = "Quartz MirageOS Unikernel";
        session_secret = Crypto_util.random_hex 32;
        session_ttl_s = 86400;
        secure_cookies = true;
        client_script = "";
        routes = [];
        redirects = [];
        middlewares = [ Middleware.security_headers () ];
        rpcs = [];
        get_apis =
          [
            ( "/healthz",
              fun _ ->
                Middleware.json_res
                  (Json.obj [ ("ok", Json.bool true); ("runtime", Json.string "mirage-solo5") ]) );
          ];
        post_apis = [];
        static_assets = [];
        render_for_session =
          (fun _sess _req ->
            Dom.div [ Dom.h1 [ Dom.text "Quartz MirageOS Unikernel" ] ]);
      }

  let handle_flow app flow =
    let peer_ip =
      let ip, _port = Stack.TCP.dst flow in
      Ipaddr.to_string ip
    in
    let rec read_loop acc =
      Stack.TCP.read flow >>= function
      | Ok (`Data chunk) ->
        let buf = acc ^ Cstruct.to_string chunk in
        (match App_mirage.handle_raw_http app ~peer_ip buf with
         | Http.Need_more_bytes, _ -> read_loop buf
         | Http.Malformed _, Some wire ->
           Stack.TCP.write flow (Cstruct.of_string wire) >>= fun _ ->
           Stack.TCP.close flow
         | Http.Complete (parsed, rem), Some wire ->
           Stack.TCP.write flow (Cstruct.of_string wire) >>= (function
             | Ok () when Http.should_keep_alive parsed -> read_loop rem
             | _ -> Stack.TCP.close flow)
         | _ -> Stack.TCP.close flow)
      | Ok `Eof | Error _ -> Stack.TCP.close flow
    in
    read_loop ""

  let start stack assets =
    preload_kv assets >>= fun () ->
    let app = make_app () in
    Stack.TCP.listen (Stack.tcp stack) ~port:8080 (handle_flow app);
    Printf.printf "[quartz.mirage] Solo5 unikernel listening on :8080 (%d crunched assets)\n%!"
      (Hashtbl.length loaded_assets);
    Stack.listen stack
end
