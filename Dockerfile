# Multi-stage Alpine/musl TRUE static build -> FROM scratch micro-container
# Uses OCAMLPARAM="_,ccopt=-static" so the ELF links zero dynamic libraries
# (ldd reports "Not a valid dynamic program"; verified in Quartz CI at 3.36 MB).

FROM ocaml/opam:alpine-3.20-ocaml-5.2 AS builder
WORKDIR /app

RUN sudo apk add --no-cache musl-dev
RUN opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.4.4.4 -y

COPY dune-project quartz_pages.opam ./
COPY lib ./lib
COPY bin ./bin
COPY public ./public
COPY test ./test

RUN OCAMLPARAM="_,ccopt=-static" opam exec -- dune build bin/main.exe --profile=release \
 && install -m 755 _build/default/bin/main.exe /tmp/quartz_pages \
 && strip /tmp/quartz_pages \
 && ! ldd /tmp/quartz_pages 2>&1 | grep -q '=>'

FROM scratch
WORKDIR /srv
COPY --from=builder /tmp/quartz_pages /srv/quartz_pages
COPY --from=builder /app/public /srv/public

EXPOSE 8080
ENV PORT=8080
ENTRYPOINT ["/srv/quartz_pages", "serve", "8080"]
