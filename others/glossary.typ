// =====================================================================
//  ACRONYMS AND GLOSSARY
//  ---------------------------------------------------------------------
//  Two independent lists:
//   - acronyms       : abbreviations. key, short (acronym), long (expansion).
//   - glossary-terms : defined terms. key, short (term), description.
//
//  An acronym may also have its own glossary entry (e.g. GUL/UC3M): just add a
//  glossary term whose `short` matches the acronym's `long`; then, in the
//  "Acronyms" list, the note "(see glossary)" appears automatically.
//
//  In the text, cite them with #gls("key") (or #glspl for the plural).
// =====================================================================

#let acronyms = (
  (key: "gul", short: "GUL", long: "Grupo de Usuarios de Linux"),
  (key: "os", short: "OS", long: "Operating System"),
  (key: "uc3m", short: "UC3M", long: "Universidad Carlos III de Madrid"),
)

#let glossary-terms = (
  (
    key: "gul-g",
    short: "Grupo de Usuarios de Linux",
    description: "(Linux Users Group) A student association interested in computers and computing, sharing the common goal of using and promoting free software.",
  ),
  (
    key: "uc3m-g",
    short: "Universidad Carlos III de Madrid",
    description: "Spanish public university located in the Region of Madrid.",
  ),
  (
    key: "swlibre",
    short: "Free software",
    description: "Software that respects users' freedom to run, copy, study, modify and redistribute it.",
  ),
)
