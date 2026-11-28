# Multi-stage static musl build -> FROM scratch micro-container
# Produces a single self-contained OCaml server binary (~3.1 MB stripped)
# with zero Node.js, zero shell, and zero OS packages at runtime.

FROM ocaml/opam:alpine-3.20-ocaml-5.2 AS builder
WORKDIR /app

RUN sudo apk add --no-cache musl-dev
RUN opam pin add quartz git+https://github.com/cryogenicdeadfrost/quartz.git#v4.4.0 -y

COPY dune-project quartz_pages.opam ./
COPY lib ./lib
COPY bin ./bin
COPY public ./public
COPY test ./test

RUN opam exec -- dune build bin/main.exe --profile=release \
 && strip _build/default/bin/main.exe

FROM scratch
WORKDIR /srv
COPY --from=builder /app/_build/default/bin/main.exe /srv/quartz_pages
COPY --from=builder /app/public /srv/public

EXPOSE 8080
ENV PORT=8080
ENTRYPOINT ["/srv/quartz_pages", "serve", "8080"]
