(* lib/pages/page_adapters.ml — JS/Node Universal Plugs, Live Translators & Cloud Deploy Targets *)

open Quartz
open Pages_ui.Site_ui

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
      ~pkg:"canvas-confetti"
      ~version:"1.9.3"
      ~export_name:"default"
      ~framework:`Vanilla
      ~props:[ ("particleCount", Json.int 65); ("spread", Json.int 75) ]
      ~fallback:[ badge ~variant:Primary "NPM Plug Mount (esm.sh: canvas-confetti@1.9.3)" ]
      ()
  in
  let gid = "cloud-deploy-tabs" in
  shell ~active_id:"adapters"
    (div ~style:Style.[ flex_col; gap 40 ] [
      page_intro
        ~variant:Primary
        ~tag:"JS / NODE ADAPTERS & CODEGEN"
        ~title:"Universal NPM Plugs, Translators & Cloud Targets"
        ~subtitle:"Mount client ESM packages via Npm_plug, run Node.js packages over NDJSON stdio with Npm_server_plug, or convert HTML and TypeScript declarations into typed OCaml."
        ();

      div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 20 ] [
        accent_card
          ~accent:"cyan"
          ~tag:"IMPORT_HTML"
          ~title:"1. Live HTML + Tailwind -> Quartz OCaml"
          ~subtitle:"Calls Import_html.convert_html_to_ocaml on native server or parses cleanly in browser."
          [
            div ~style:Style.[ flex_col; gap 12 ] [
              Dom.textarea
                ~id:"qp-html-src"
                ~rows:4
                ~value:sample_html
                ~style:Style.[ p 10; rounded_lg; bg Palette.slate_950; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:Palette.slate_700 () ]
                ();
              Dom.button
                ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-convert-html" "1"; Dom.attr "data-q-magnetic" "1" ]
                ~style:Style.[ px 14; py 9; rounded_lg; bg Palette.sky_400; color Palette.slate_950; border ~width:0 (); bold; text_xs; cursor_pointer ]
                [ text "Translate HTML -> Quartz OCaml" ];
              pre
                ~attrs:[ Dom.attr "data-qp-html-out" "1" ]
                ~style:Style.[ p 12; rounded_lg; bg Palette.slate_950; color Palette.emerald_400; text_xs; font_mono; m 0; border ~width:1 ~color:Palette.slate_800 () ]
                [ text initial_ocaml ];
            ];
          ];

        accent_card
          ~accent:"emerald"
          ~tag:"IMPORT_DTS"
          ~title:"2. TypeScript .d.ts -> OCaml Plug Codegen"
          ~subtitle:"Specify any npm package name to generate typed Npm_plug bindings."
          [
            div ~style:Style.[ flex_col; gap 12 ] [
              Dom.input
                ~id:"qp-dts-pkg"
                ~type_:"text"
                ~value:"acme-crypto"
                ~placeholder:"npm package name (e.g. stripe, zod, acme-crypto)"
                ~style:Style.[ p 9; rounded_lg; bg Palette.slate_950; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:Palette.slate_700 () ]
                ();
              Dom.textarea
                ~id:"qp-dts-src"
                ~rows:4
                ~value:sample_dts
                ~style:Style.[ p 10; rounded_lg; bg Palette.slate_950; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:Palette.slate_700 () ]
                ();
              Dom.button
                ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-convert-dts" "1"; Dom.attr "data-q-magnetic" "1" ]
                ~style:Style.[ px 14; py 9; rounded_lg; bg Palette.emerald_500; color Palette.slate_950; border ~width:0 (); bold; text_xs; cursor_pointer ]
                [ text "Generate Typed OCaml Plug" ];
              pre
                ~attrs:[ Dom.attr "data-qp-dts-out" "1" ]
                ~style:Style.[ p 12; rounded_lg; bg Palette.slate_950; color Palette.sky_400; text_xs; font_mono; m 0; border ~width:1 ~color:Palette.slate_800 () ]
                [ text initial_plug ];
            ];
          ];
      ];

      div ~attrs:[ Dom.attr "data-qp-grid-2" "1" ] ~style:Style.[ grid_cols 2; gap 20 ] [
        accent_card
          ~accent:"violet"
          ~tag:"ESM ISLAND"
          ~title:"3. Client ESM Widget (Quartz.Npm_plug)"
          ~subtitle:"Mounted declaratively from esm.sh with zero local node_modules."
          [
            div ~style:Style.[ flex_col; gap 12 ] [
              confetti_plug;
              expressive_code ~title:"confetti.ml" ~lang:"ocaml"
{|Npm_plug.component ~pkg:"canvas-confetti" ~version:"1.9.3"
  ~export_name:"default" ~framework:`Vanilla
  ~props:[ ("particleCount", Json.int 65) ] ()|};
            ];
          ];

        accent_card
          ~accent:"blue"
          ~tag:"NDJSON WORKER"
          ~title:"4. Server Node Worker (Npm_server_plug)"
          ~subtitle:"Runs Node crypto.createHash('sha256') via /sandbox-api/node-plug or WebCrypto on static Pages."
          [
            div ~style:Style.[ flex_col; gap 12 ] [
              Dom.input
                ~id:"qp-node-input"
                ~type_:"text"
                ~value:"quartz-v4.3.0"
                ~placeholder:"Payload to hash via Node / WebCrypto..."
                ~style:Style.[ p 9; rounded_lg; bg Palette.slate_950; color Palette.slate_100; font_mono; text_xs; border ~width:1 ~color:Palette.slate_700 () ]
                ();
              Dom.button
                ~attrs:[ Dom.attr "type" "button"; Dom.attr "data-qp-run-node" "1"; Dom.attr "data-q-magnetic" "1" ]
                ~style:Style.[ px 14; py 9; rounded_lg; bg Palette.indigo_600; color Palette.white; border ~width:0 (); bold; text_xs; cursor_pointer ]
                [ text "Execute Worker Call (SHA-256)" ];
              pre
                ~attrs:[ Dom.attr "data-qp-node-out" "1" ]
                ~style:Style.[ p 12; rounded_lg; bg Palette.slate_950; color Palette.amber_400; text_xs; font_mono; m 0; border ~width:1 ~color:Palette.slate_800 () ]
                [ text "Ready to send NDJSON worker RPC frame." ];
            ];
          ];
      ];

      accent_card
        ~accent:"indigo"
        ~tag:"DEPLOY EMITTERS"
        ~title:"Multi-Cloud Deploy Targets (quartz deploy)"
        ~subtitle:"One OCaml codebase emits configs across GitHub Pages, Cloudflare Workers, Vercel v3, Docker/Fly, and MirageOS 4."
        [
          Dom.div ~attrs:[ Dom.attr "data-qp-tabs-root" gid ] ~style:Style.[ flex_col; gap 14 ] [
            div ~style:Style.[ flex_row; flex_wrap; gap 8 ] [
              tab_button ~group:gid ~tab_id:"ghpages" ~active:true "GitHub Pages";
              tab_button ~group:gid ~tab_id:"cf" ~active:false "Cloudflare Workers";
              tab_button ~group:gid ~tab_id:"vercel" ~active:false "Vercel v3";
              tab_button ~group:gid ~tab_id:"docker" ~active:false "Docker + Fly.io";
              tab_button ~group:gid ~tab_id:"mirage" ~active:false "MirageOS 4";
            ];
            code_panel ~group:gid ~tab_id:"ghpages" ~visible:true ~lang:"bash"
              "dune exec quartz -- deploy pages .\n# Emits .github/workflows/pages.yml + dist_site/.nojekyll + 404.html";
            code_panel ~group:gid ~tab_id:"cf" ~visible:false ~lang:"toml"
              "dune exec quartz -- deploy cloudflare ./cf\n# Emits wrangler.toml, worker.js, and standalone quartz_edge.bc.js";
            code_panel ~group:gid ~tab_id:"vercel" ~visible:false ~lang:"json"
              "dune exec quartz -- deploy vercel ./vc\n# Emits .vercel/output/config.json, Edge/Node/Native functions & quartz_app.bc.js";
            code_panel ~group:gid ~tab_id:"docker" ~visible:false ~lang:"dockerfile"
              "dune exec quartz -- deploy docker .\n# Emits Alpine/musl multi-stage Dockerfile + fly.toml";
            code_panel ~group:gid ~tab_id:"mirage" ~visible:false ~lang:"ocaml"
              "dune exec quartz -- deploy mirage ./mirage\n# Emits MirageOS 4 unikernel.ml + config.ml over Mirage_adapter.Make";
          ];
        ];
    ])
