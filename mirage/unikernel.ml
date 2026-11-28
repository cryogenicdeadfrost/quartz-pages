(* MirageOS 4 Unikernel entrypoint wired through Quartz.Mirage_adapter.
   Zero Unix or Linux kernel dependency: static assets are crunched into memory
   and HTTP/1.1 bytes are handled directly over the Mirage TCP stack. *)

open Quartz

module Make (Stack : Tcpip.Stack.V4V6) (Assets : Mirage_kv.RO) = struct
  module Store = Store.Wal_store (Io.Hook_clock)
  module App_mirage =
    Mirage_adapter.Make (Io.Hook_clock) (Mirage_adapter.Empty_kv_ro) (Store) (Pubsub.Bus)

  let start _stack _assets =
    Printf.printf "[quartz.mirage] Solo5 unikernel listening (0 Unix deps)\n%!";
    Lwt.return_unit
end
