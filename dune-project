(lang dune 3.0)
(name quartz_pages)
(version 1.0.0)
(generate_opam_files true)

(authors "Abhradeep Basak <abhradeepbasak07@gmail.com>")
(maintainers "Abhradeep Basak <abhradeepbasak07@gmail.com>")
(license MIT)
(homepage "https://github.com/cryogenicdeadfrost/quartz-pages")
(source (github cryogenicdeadfrost/quartz-pages))

(package
 (name quartz_pages)
 (synopsis "Interactive documentation, UI playground, and full-stack sandbox website built with Quartz")
 (depends
  (ocaml (>= 4.14.0))
  (dune (>= 3.0))
  (quartz (>= 4.4.4.4))))
