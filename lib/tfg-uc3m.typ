// =====================================================================
//  TFG UC3M STYLE FOR TYPST  (replica of tfg_uc3m.sty + tfg_coverpage.sty)
//  ---------------------------------------------------------------------
//  Exports:
//    - tfg-uc3m(info, lang, body): applies the global layout.
//    - cover(info): builds the official cover page.
//    - landscape(body): landscape page(s).
//  Used from main.typ.
// =====================================================================

#let azulUC3M = rgb("#000066")   // UC3M corporate blue

// ---------------------------------------------------------------------
//  Main template: #show: tfg-uc3m.with(info: ..., lang: "en")
// ---------------------------------------------------------------------
#let tfg-uc3m(info: (:), lang: "en", body) = {
  set document(
    title: info.at("title", default: ""),
    author: info.at("author", default: ""),
    // PDF subject (= type of work and degree) and keywords, as in the LaTeX template.
    description: info.at("thesis-type", default: "") + " -- " + info.at("degree", default: ""),
    keywords: (info.at("thesis-type", default: ""), info.at("university", default: ""))
      + info.at("keywords", default: ()),
  )

  // --- Typography: TeX Gyre Heros (body) and Cursor (monospace) ---
  set text(font: "TeX Gyre Heros", size: 12pt, lang: lang)
  set par(justify: true, leading: 0.78em)   // line spacing ~1.15 (adjustable)

  // Colour emojis, automatically with OpenMoji. The range leaves out the ✓
  // (U+2713): in a table or in the AI declaration it is a text sign, not an
  // emoji, and it comes from New Computer Modern Math, the maths font.
  show regex("[\u{1F000}-\u{1FAFF}\u{2600}-\u{2712}\u{2714}-\u{27BF}\u{2B00}-\u{2BFF}]"): set text(font: "OpenMoji")
  show "✓": set text(font: "New Computer Modern Math")

  // List bullets: LaTeX's (•, –, ∗, ·), which are in Heros. Typst's default
  // ones use ‣, which Heros does not have.
  set list(marker: ([•], [–], [∗], [·]))

  // --- A4 page, UC3M margins; two-sided header (even/odd) ---
  set page(
    paper: "a4",
    margin: (top: 2.5cm, bottom: 2.5cm, left: 3cm, right: 3cm),
    numbering: "1",
    number-align: center,
    header: context {
      // No header on pages where a level-1 heading begins (chapter, glossary,
      // bibliography, front matter…), like LaTeX's 'plain' style.
      let here-page = here().page()
      if query(heading.where(level: 1)).any(h => h.location().page() == here-page) { return }
      // Current chapter (numbered level 1) and current section (level 2).
      let chap = query(heading.where(level: 1).before(here())).at(-1, default: none)
      if chap == none or chap.numbering == none { return }
      set text(size: 12pt, weight: "bold")
      let chap-no = numbering(chap.numbering, ..counter(heading).at(chap.location()))
      if calc.even(here().page()) {
        // Even page (verso): CHAPTER mark on the left.
        align(left)[#chap-no#h(1em)#chap.body]
      } else {
        // Odd page (recto): SECTION mark on the right.
        let sec = query(heading.where(level: 2).before(here())).at(-1, default: none)
        if sec != none and sec.location().page() >= chap.location().page() {
          let sec-no = numbering(sec.numbering, ..counter(heading).at(sec.location()))
          align(right)[#sec-no#h(1em)#sec.body]
        }
      }
    },
  )

  // --- Headings (replica of LaTeX's titleformat) ---------------------
  set heading(numbering: "1.1")
  // Chapter: large number (64 pt) + title (32 pt), RIGHT-aligned; numbered
  // chapters open on an odd page (recto), with a blank page if needed.
  show heading.where(level: 1): it => {
    if it.numbering != none { pagebreak(to: "odd", weak: true) }
    set par(justify: false)
    block(width: 100%, above: 0pt, below: 2cm, {
      set align(right)
      v(4cm)   // the chapter title starts ~1/4 down the page, as in LaTeX
      if it.numbering != none {
        // Large number, spaced from the title (as in LaTeX).
        block(below: 0.65cm, text(size: 64pt, weight: "bold")[#context counter(heading).display("1")])
      }
      text(size: 32pt, weight: "bold", it.body)
    })
  }
  show heading.where(level: 2): set text(size: 18pt)
  show heading.where(level: 2): set block(above: 2.2em, below: 1em)
  show heading.where(level: 3): set text(size: 16pt)
  show heading.where(level: 3): set block(above: 1.6em, below: 0.8em)
  show heading.where(level: 4): set text(size: 14pt)
  show heading.where(level: 4): set block(above: 1.4em, below: 0.7em)

  // --- Figures and tables: breathing room; small captions with a period ---
  show figure: set block(above: 1.6em, below: 1.8em)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: raw): set figure(supplement: [Code])
  set figure.caption(separator: [. ])        // "Table 1. ..." (like labelsep=period)
  show figure.caption: set text(size: 10pt)

  // --- Numbered equations: (1), (2), ... ------------------------------
  set math.equation(numbering: "(1)")

  // --- Source code: box, border and line numbering; caption on the left ---
  show raw: set text(font: "TeX Gyre Cursor")
  show raw.where(block: true): it => block(
    width: 100%,
    fill: luma(248),
    stroke: 0.5pt + luma(210),
    radius: 3pt,
    inset: (x: 8pt, y: 8pt),
    breakable: true,
    grid(
      columns: (auto, 1fr),
      column-gutter: 10pt,
      align(right, text(fill: luma(150))[#for l in it.lines [#l.number\ ]]),
      it,
    ),
  )
  show figure.where(kind: raw): set align(left)

  // --- Links shown in blue --------------------------------------------
  show link: set text(fill: rgb("#0000ee"))

  body
}

// ---------------------------------------------------------------------
//  License notice printed at the bottom of the cover.
// ---------------------------------------------------------------------
#let license-block(license) = align(left, {
  set text(size: 10pt)   // discreet, should not stand out
  if license == "cc" {
    grid(
      columns: (auto, 1fr),
      column-gutter: 10pt,
      align: horizon,
      image("/images/coverpage/creativecommons_by-nc-nd.eu.svg", height: 0.95cm),
      [This work is licensed under the Creative Commons #strong[Attribution - Non Commercial - No Derivatives] license.],
    )
  } else if license == "reserved" {
    [All rights reserved.]
  }
})

// ---------------------------------------------------------------------
//  Cover page (replica of \makecover).
// ---------------------------------------------------------------------
#let cover(info) = page(
  numbering: none, header: none, footer: none,
  margin: (x: 2.5cm, top: 2cm, bottom: 1.5cm),
  {
    set align(center)
    {
      set text(fill: azulUC3M)
      image("/images/coverpage/UC3M_logo.svg", width: 16cm)
      v(2.5cm)
      set text(size: 14pt)
      [#info.degree \ Academic year #info.at("academic-year")]
      v(2cm)
      emph(info.at("thesis-type", default: "Bachelor's Thesis"))
      v(1em)
      text(size: 24pt, weight: "bold", info.title)
      v(0.5cm)
      line(length: 10.5cm, stroke: 0.1mm)
      v(0.9cm)
      text(size: 18pt, info.author)
      v(1cm)
      set text(size: 14pt)
      [Supervisor/Advisor \ #info.advisor \ #info.at("place-and-date")]
    }
    v(1fr)
    license-block(info.at("license", default: "cc"))
  },
)

// ---------------------------------------------------------------------
//  Landscape page(s). Usage:  #landscape[ ...wide content... ]
// ---------------------------------------------------------------------
#let landscape(body) = page(flipped: true, body)
