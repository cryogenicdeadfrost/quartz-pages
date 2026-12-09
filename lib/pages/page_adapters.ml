(* lib/pages/page_adapters.ml — JS/Node Universal Plugs, Live Translators & Cloud Deploy Targets *)

open Quartz
open Pages_core
open Pages_ui.Site_ui

let render_profile_card (p : Tinyvm_trace.target_profile) : Dom.node =
  let bar_pct =
    if p.image_mb >= 200.0 then 100.0
    else Float.max 4.0 (p.image_mb /. 280.0 *. 100.0)
  in
  let bar_hex = if p.highlight then "#14b8a6" else "#475569" in
  let accent_fg = if p.highlight then sea_green else Palette.slate_400 in
  let chip_border = if p.highlight then indigo_border else Palette.slate_700 in
  div
    ~style:
      Style.[
        p 16;
        rounded_xl;
        bg deep_canvas;
        border ~width:1 ~color:chip_border ();
        flex_col;
        gap 10;
      ]
    [
      div ~style:Style.[ flex_row; justify_between; items_center; gap 8 ] [
        span ~style:Style.[ text_sm; bold; color Palette.slate_50 ] [ text p.name ];
        span ~style:Style.[ text_xs; font_mono; bold; color accent_fg ] [ text p.size_label ];
      ];
      Dom.div ~class_:"qp-vm-bar-track" [
        Dom.div
          ~attrs:[ Dom.attr "style" (Printf.sprintf "width:%.1f%%;height:8px;border-radius:9999px;background:%s" bar_pct bar_hex) ]
          [];
      ];
      div ~style:Style.[ flex_row; flex_wrap; gap 14; text_xs; font_mono; color Palette.slate_300 ] [
        span [ text ("Cold start: " ^ p.cold_start) ];
        span [ text ("Idle RAM: " ^ p.idle_ram) ];
      ];
      div ~style:Style.[ flex_col; gap 6; pt 2 ]
        (List.map
           (fun layer ->
             Dom.div ~class_:"qp-vm-layer" [ text layer ])
           p.layers);
    ]

let render _params =
  let sample_html =
    {|<section class="p-6 bg-slate-900 rounded-xl">
  <h2 class="text-xl font-bold text-white">Hello Tailwind</h2>
  <button class="px-4 py-2 bg-sky-500 rounded-lg">Deploy</button>
</section>|}
  in
  let sample_dts =
    {|export function hashPayload(input: string, rounds: number): string;
export function verifySignature(payload: string, sig: string): boolean;|}
  in
  let initial_ocaml = Import_html.convert_html_to_ocaml sample_html in
  let initial_plug = Import_dts.generate_ocaml_plug ~pkg:"acme-crypto" sample_dts in
  let confetti_plug =
    Npm_plug.component
      ~pkg:(Site_config.href "/confetti-plug.js")
      ~export_name:"mount"
      ~framework:`Vanilla
      ~props:[ ("particleCount", Json.int 65); ("spread", Json.int 75) ]
      ~fallback:[ badge ~variant:Primary "ESM Plug Ready (confetti-plug.js)" ]
      ()
  in
  let exchanges = Tinyvm_trace.sample_exchanges () in
  let health_ex = List.nth exchanges 0 in
  let asset_ex = List.nth exchanges 1 in
  let vm_gid = "tinyvm-wire-tabs" in
  let gid = "cloud-deploy-tabs" in
  shell ~active_id:"adapters"
    (div ~style:Style.[ flex_col; gap 40 ] [
      page_intro
        ~variant:Primary
        ~tag:"TINYVM, MICRO-CONTAINERS & JS PLUGS"
        ~title:"3.36 MB Containers, MirageOS TinyVMs & NPM Plugs"
        ~subtitle:"Compile the entire Quartz server into a CI-verified static musl `FROM scratch` container or MirageOS Solo5 TCP unikernel with zero OS packages, or bridge client ESM and Node workers cleanly."
        ();

      accent_card
        ~accent:"seagreen"
        ~tag:"OCAML ADVANTAGE"
        ~title:"TinyVM & Micro-Container Footprint (CI-Measured vs. Reference Estimates)"
        ~subtitle:"Quartz `FROM scratch` (`3.36 MB` total image, `2.3 MB` static musl ELF, zero dynamic libs) is built and curled live on `/healthz` in GitHub Actions; MirageOS and Node columns are reference estimates."
        [
          div ~attrs:[ Dom.attr "data-qp-grid-3" "1" ] ~style:Style.[ grid_cols 3; gap 14 ]
            (List.map render_profile_card Tinyvm_trace.profiles);

          Dom.div ~attrs:[ Dom.attr "data-qp-tabs-root" vm_gid ] ~style:Style.[ flex_col; gap 12; pt 6 ] [
            div ~style:Style.[ flex_row; justify_between; items_center; flex_wrap; gap 8 ] [
              span ~style:Style.[ text_xs; font_mono; color Palette.slate_300 ]
                [ text "Live Mirage_adapter.handle_raw_http wire traces + runnable repo configs:" ];
              badge ~variant:Success "ZERO UNIX DEPS";
            ];
            div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
              tab_button ~group:vm_gid ~tab_id:"wire-health" ~active:true "Raw HTTP -> JSON";
              tab_button ~group:vm_gid ~tab_id:"wire-kv" ~active:false "Crunched KV_RO";
              tab_button ~group:vm_gid ~tab_id:"dockerfile" ~active:false "Dockerfile (scratch)";
              tab_button ~group:vm_gid ~tab_id:"mirage-cfg" ~active:false "mirage/config.ml";
              tab_button ~group:vm_gid ~tab_id:"mirage-uni" ~active:false "mirage/unikernel.ml";
            ];
            code_panel ~group:vm_gid ~tab_id:"wire-health" ~visible:true
              ~title:"Mirage_adapter.handle_raw_http (/api/health)" ~lang:"text"
              ("# Incoming TCP bytes:\n" ^ health_ex.raw_request ^ "# Emitted HTTP/1.1 wire response:\n" ^ health_ex.raw_response);
            code_panel ~group:vm_gid ~tab_id:"wire-kv" ~visible:false
              ~title:"Mirage_adapter.handle_raw_http (/assets/app.css)" ~lang:"text"
              ("# Incoming TCP bytes:\n" ^ asset_ex.raw_request ^ "# Served from in-memory crunch KV_RO:\n" ^ asset_ex.raw_response);
            code_panel ~group:vm_gid ~tab_id:"dockerfile" ~visible:false
              ~title:"Dockerfile" ~lang:"dockerfile" Tinyvm_trace.dockerfile_source;
            code_panel ~group:vm_gid ~tab_id:"mirage-cfg" ~visible:false
              ~title:"mirage/config.ml" ~lang:"ocaml" Tinyvm_trace.mirage_config_ml;
            code_panel ~group:vm_gid ~tab_id:"mirage-uni" ~visible:false
              ~title:"mirage/unikernel.ml" ~lang:"ocaml" Tinyvm_trace.mirage_unikernel_preview;
          ];
        ];

      div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 20 ] [
        accent_card
          ~accent:"blue"
          ~tag:"IMPORT_HTML"
          ~title:"1. Live HTML + Tailwind -> Quartz OCaml"
          ~subtitle:"Calls `Import_html.convert_html_to_ocaml` on native server or parses cleanly in browser."
          [
            div ~style:Style.[ flex_col; gap 12; flex_1 ] [
              Dom.textarea
                ~id:"qp-html-src"
                ~rows:4
                ~value:sample_html
                ~style:Style.[ p 10; rounded_lg; bg deep_canvas; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:indigo_border () ]
                ();
              div ~style:Style.[ flex_row; items_center; gap 10 ] [
                Dom.button
                  ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-convert-html" "1" ]
                  ~style:Style.[ px 16; py 9; rounded_lg; bg sea_green_solid; color Palette.slate_950; border ~width:0 (); bold; text_xs; cursor_pointer ]
                  [ text "Translate HTML -> OCaml" ];
              ];
              pre
                ~attrs:[ Dom.attr "data-qp-html-out" "1" ]
                ~style:Style.[ p 12; rounded_lg; bg deep_canvas; color sea_green; text_xs; font_mono; m 0; flex_1; border ~width:1 ~color:indigo_border () ]
                [ text initial_ocaml ];
            ];
          ];

        accent_card
          ~accent:"seagreen"
          ~tag:"IMPORT_DTS"
          ~title:"2. TypeScript .d.ts -> OCaml Plug Codegen"
          ~subtitle:"Specify any npm package name to generate typed `Npm_plug` bindings."
          [
            div ~style:Style.[ flex_col; gap 12; flex_1 ] [
              Dom.input
                ~id:"qp-dts-pkg"
                ~type_:"text"
                ~value:"acme-crypto"
                ~placeholder:"npm package name (e.g. stripe, zod, acme-crypto)"
                ~style:Style.[ p 9; rounded_lg; bg deep_canvas; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:indigo_border () ]
                ();
              Dom.textarea
                ~id:"qp-dts-src"
                ~rows:4
                ~value:sample_dts
                ~style:Style.[ p 10; rounded_lg; bg deep_canvas; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:indigo_border () ]
                ();
              div ~style:Style.[ flex_row; items_center; gap 10 ] [
                Dom.button
                  ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-convert-dts" "1" ]
                  ~style:Style.[ px 16; py 9; rounded_lg; bg sea_green_solid; color Palette.slate_950; border ~width:0 (); bold; text_xs; cursor_pointer ]
                  [ text "Generate OCaml Plug" ];
              ];
              pre
                ~attrs:[ Dom.attr "data-qp-dts-out" "1" ]
                ~style:Style.[ p 12; rounded_lg; bg deep_canvas; color cobalt_blue; text_xs; font_mono; m 0; flex_1; border ~width:1 ~color:indigo_border () ]
                [ text initial_plug ];
            ];
          ];
      ];

      div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 20 ] [
        accent_card
          ~accent:"violet"
          ~tag:"ESM ISLAND"
          ~title:"3. Client ESM Widget (Quartz.Npm_plug)"
          ~subtitle:"Hydrates a live Vanilla ESM island with zero `node_modules` and interactive `esm.sh` loading."
          [
            div ~style:Style.[ flex_col; gap 12 ] [
              confetti_plug;
              expressive_code ~title:"confetti.ml" ~lang:"ocaml"
{|Npm_plug.component ~pkg:"/confetti-plug.js"
  ~export_name:"mount" ~framework:`Vanilla
  ~props:[ ("particleCount", Json.int 65) ] ()|};
            ];
          ];

        accent_card
          ~accent:"blue"
          ~tag:"NDJSON WORKER"
          ~title:"4. Server Node Worker (Npm_server_plug)"
          ~subtitle:"Runs Node `crypto.createHash('sha256')` via `/sandbox-api/node-plug` or WebCrypto on static Pages."
          [
            div ~style:Style.[ flex_col; gap 12; flex_1 ] [
              Dom.input
                ~id:"qp-node-input"
                ~type_:"text"
                ~value:("quartz-" ^ Site_config.quartz_version)
                ~placeholder:"Payload to hash via Node / WebCrypto..."
                ~style:Style.[ p 9; rounded_lg; bg deep_canvas; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:indigo_border () ]
                ();
              div ~style:Style.[ flex_row; items_center; gap 10 ] [
                Dom.button
                  ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-run-node" "1" ]
                  ~style:Style.[ px 16; py 9; rounded_lg; bg Palette.indigo_600; color Palette.white; border ~width:0 (); bold; text_xs; cursor_pointer ]
                  [ text "Execute Worker Call (SHA-256)" ];
              ];
              pre
                ~attrs:[ Dom.attr "data-qp-node-out" "1" ]
                ~style:Style.[ p 12; rounded_lg; bg deep_canvas; color soft_violet; text_xs; font_mono; m 0; flex_1; border ~width:1 ~color:indigo_border () ]
                [ text "Ready to send NDJSON worker RPC frame." ];
            ];
          ];
      ];

      accent_card
        ~accent:"indigo"
        ~tag:"DEPLOY EMITTERS"
        ~title:"Multi-Cloud, Desktop & Mobile Targets (quartz deploy)"
        ~subtitle:"One OCaml codebase emits native Desktop hosts, Mobile PWA/Capacitor apps, GitHub Pages, Cloudflare, Vercel, Docker scratch, and MirageOS 4."
        [
          Dom.div ~attrs:[ Dom.attr "data-qp-tabs-root" gid ] ~style:Style.[ flex_col; gap 14 ] [
            div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
              tab_button ~group:gid ~tab_id:"desktop" ~active:true "Desktop (Win/Mac)";
              tab_button ~group:gid ~tab_id:"mobile" ~active:false "Mobile (iOS/Android)";
              tab_button ~group:gid ~tab_id:"ghpages" ~active:false "GitHub Pages";
              tab_button ~group:gid ~tab_id:"cf" ~active:false "Cloudflare Workers";
              tab_button ~group:gid ~tab_id:"docker" ~active:false "Docker scratch";
              tab_button ~group:gid ~tab_id:"mirage" ~active:false "MirageOS 4";
            ];
            code_panel ~group:gid ~tab_id:"desktop" ~visible:true ~title:"QuartzHost.cs + --bundle" ~lang:"bash"
              "dune exec quartz -- desktop\n# Or pack public/ into embedded_assets.ml for a single-.exe desktop app:\ndune exec quartz -- desktop --bundle\n# Or emit Windows WebView2 .csproj/.cs, macOS WKWebView Swift & Tauri v2:\ndune exec quartz -- deploy desktop ./desktop";
            code_panel ~group:gid ~tab_id:"mobile" ~visible:false ~title:"capacitor.config.json + manifest.webmanifest" ~lang:"bash"
              "dune exec quartz -- deploy mobile ./mobile\n# Emits offline PWA (manifest + sw.js + safe-area CSS) & Capacitor 6 iOS/Android";
            code_panel ~group:gid ~tab_id:"ghpages" ~visible:false ~title:"pages.yml" ~lang:"bash"
              "dune exec quartz -- deploy pages .\n# Emits .github/workflows/pages.yml + dist_site/.nojekyll + 404.html";
            code_panel ~group:gid ~tab_id:"cf" ~visible:false ~title:"wrangler.toml" ~lang:"toml"
              "dune exec quartz -- deploy cloudflare ./cf\n# Emits wrangler.toml, worker.js, and standalone quartz_edge.bc.js";
            code_panel ~group:gid ~tab_id:"docker" ~visible:false ~title:"Dockerfile" ~lang:"dockerfile"
              "dune exec quartz -- deploy docker .\n# Emits stripped Alpine/musl -> FROM scratch Dockerfile + fly.toml";
            code_panel ~group:gid ~tab_id:"mirage" ~visible:false ~title:"unikernel.ml" ~lang:"ocaml"
              "dune exec quartz -- deploy mirage ./mirage\n# Emits MirageOS 4 unikernel.ml + config.ml over Mirage_adapter.Make";
          ];
        ];
    ])
