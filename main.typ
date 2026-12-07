// =====================================================================
//  UC3M BACHELOR'S THESIS (TFG) — MAIN DOCUMENT (Typst)
//  ---------------------------------------------------------------------
//  Compile (normal PDF):  typst compile --font-path fonts --ignore-system-fonts --ignore-embedded-fonts main.typ
//  Compile (PDF/A-2b):    typst compile --pdf-standard a-2b --font-path fonts --ignore-system-fonts --ignore-embedded-fonts main.typ
//  (The three font options are explained in the README.)
// =====================================================================

// YOUR DATA lives in config.typ (edit it there).
#import "config.typ": info, show-demo, ai
#import "lib/tfg-uc3m.typ": tfg-uc3m, cover, landscape
#import "@preview/glossarium:0.5.4": make-glossary, register-glossary, print-glossary, get-entry-back-references
#import "others/glossary.typ": acronyms, glossary-terms
#import "lib/ai-declaration.typ": ai-declaration

// --- Apply the layout ------------------------------------------------
#show: tfg-uc3m.with(info: info, lang: "en")
#show: make-glossary
#register-glossary(acronyms + glossary-terms)

// =====================================================================
//  FRONT MATTER (roman numbering)
// =====================================================================
// Each front-matter block opens on an odd page (recto), with its intentional
// blank page —like \cleardoublepage—; the outlines follow one another, with no
// blank pages between them.
#cover(info)
#set page(numbering: "i")

#pagebreak(to: "odd", weak: true)
#include "others/acks.typ"

#pagebreak(to: "odd", weak: true)
#include "others/abstract.typ"

#pagebreak(to: "odd", weak: true)
#include "others/resumen.typ"

#pagebreak(to: "odd", weak: true)
#outline(title: [Table of contents], indent: auto)
#pagebreak(weak: true)
#outline(title: [List of figures], target: figure.where(kind: image))
#pagebreak(weak: true)
#outline(title: [List of tables], target: figure.where(kind: table))

// =====================================================================
//  BODY (arabic numbering from 1; chapters start on an odd page)
// =====================================================================
#pagebreak(to: "odd", weak: true)   // recto where the body starts
#set page(numbering: "1")
#counter(page).update(1)
#counter(heading).update(0)

#if show-demo { include "chapters/00_examples.typ" }

#include "chapters/01_introduction.typ"
#include "chapters/02_soa.typ"
#include "chapters/03_method.typ"
#include "chapters/04_validation.typ"
#include "chapters/05_resultsanddiscussion.typ"
#include "chapters/06_projectmanagement.typ"
#include "chapters/07_conclusions.typ"
#include "chapters/08_futurelines.typ"

// =====================================================================
//  BACK MATTER (acronyms/glossary and bibliography)
// =====================================================================
#pagebreak(to: "odd", weak: true)
#heading(numbering: none)[Acronyms]
// Acronym: bold short form + ":" + expanded form in normal weight; if the
// expanded form matches a glossary term, "(see glossary)" is appended.
#print-glossary(
  acronyms,
  show-all: true,
  user-print-title: entry => {
    strong(entry.short)
    ": "
    entry.long
    // If the acronym has a glossary entry, link to it.
    let g = glossary-terms.find(g => g.short == entry.long)
    if g != none {
      [ #emph[(#link(label(g.key))[see glossary])]]
    }
  },
)

#pagebreak(weak: true)
#heading(numbering: none)[Glossary]
#print-glossary(
  glossary-terms,
  show-all: true,
  user-print-title: entry => strong(entry.short),
  user-print-back-references: entry => {
    // The glossary term inherits the back-references of its acronym (if any).
    let a = acronyms.find(a => a.long == entry.short)
    let k = if a != none { a.key } else { entry.key }
    get-entry-back-references((key: k)).join(", ")
  },
)

#pagebreak(to: "odd", weak: true)
#bibliography("bibliography/bibliography.bib", style: "ieee", title: [Bibliography])

// --- Annexes ---------------------------------------------------------
#include "chapters/09_annexes.typ"

// --- Mandatory annex: GenAI use declaration -------------------------
#pagebreak(to: "odd", weak: true)
#ai-declaration(..ai)
