#import "/lib/tfg-uc3m.typ": landscape, azulUC3M
#import "@preview/mitex:0.2.7": mitex
#import "@preview/glossarium:0.5.4": gls, glspl
#import "@preview/subpar:0.2.2"

= Basic elements <ch:basics>

// Demo chapter showing the main features of the template.
// Set `show-demo` to false in config.typ to exclude it from the final version.
//
// Colours such as azulUC3M are defined once in lib/tfg-uc3m.typ, so they are
// available throughout the document.

== Text

=== Plain text

My first document in Typst. A simple example without extra constructs.

=== Formatting plain text

The most *important* thing about this #underline[document] is not the _italics_.
We can also *_chain formats_*.

=== Colours in the text

Hello, I am #text(fill: red)[red text] and I am #text(fill: blue)[blue text]
and #text(fill: green)[green].

== Custom colour and highlighting

We can now set #text(fill: azulUC3M)[UC3M] in the corporate colour and
#highlight[highlight text] in "fluorescent" yellow.

== Page break

The command `pagebreak()` forces the start of a new page (you will see it right
after this line).
#pagebreak()

== Line break

Text \
more text on a new line (with `\` at the end of the line, or `linebreak()`).

== Custom spacing between lines of text

Hello, I am some text.
#v(1cm)
And I am another piece of text, 1 cm apart.
#v(50pt)
And I am yet another piece of text, further away.

== Footnotes

Footnotes are created with `footnote[...]`#footnote[This is a footnote; its
numbering is continuous throughout the document. Useful for clarifications or
incidental references.].

== Simple lists

Bulleted lists are straightforward:
- Entries start with a hyphen (`-`).
- In this kind of list each entry starts with a bullet.
- The length of each entry is arbitrary.
- And so is the number of items.

== Numbered lists

Numbered lists are just as easy:
+ Items are numbered automatically.
+ The numbers are generated on their own (with `+`).
+ Another entry.

=== Numbered sublists

+ First level.
  + Second level.
    + Third level.
    + Third level.
  + Second level.
+ First level.

== More sublists

Another nesting example, now with bullets:
- First level.
  - Second level.
    - Third level.
    - Third level.
  - Second level.
- First level.

== Custom lists

A term list lets you label each entry as you like:
/ Important: an entry labelled with a word.
/ Note: another entry with its own label.
/ Step 1: labels can be any text.

And you can change the bullet of a normal list with the `marker` option:
#list(
  marker: box(baseline: 0.1em, square(size: 0.45em, fill: black)),
  [First item with a square bullet],
  [Second item],
)

== Images

=== Raster

#figure(
  image("/images/examples/gul_logo_raster.png", height: 7cm),
  caption: [LUG logo in raster format (PNG)],
) <fig:raster>

@fig:raster is a bitmap.

=== Vector (SVG)

#figure(
  image("/images/examples/gul_logo_vector.svg", width: 100%),
  caption: [LUG logo in vector format (SVG, native in Typst)],
) <fig:vector>

=== Subfigures

// The subpar package places several figures, each with its own caption (a),
// (b)..., within a single figure, and lets you reference them separately.
#subpar.grid(
  figure(image("/images/examples/gul_logo_raster.png", width: 90%),
    caption: [First subfigure]), <fig:sub-a>,
  figure(image("/images/examples/gul_logo_raster.png", width: 90%),
    caption: [Second subfigure]), <fig:sub-b>,
  columns: (1fr, 1fr),
  caption: [Figure made up of two subfigures],
  label: <fig:subfigures>,
)

You can reference the whole figure (@fig:subfigures) or a specific subfigure
(@fig:sub-a).

== Tables and external links

Recommended resource: #link("https://www.tablesgenerator.com/")[Tables generator].

#figure(
  table(
    columns: 3,
    align: center,
    table.header([*Column A*], [*Column B*], [*Column C*]),
    [1], [3], [5],
    [2], [4], [6],
  ),
  caption: [Example table],
) <tab:example>

Cells can be merged with `colspan` and `rowspan`:

#figure(
  table(
    columns: 3,
    align: center + horizon,
    table.cell(colspan: 2)[Merged columns], [Single],
    table.cell(rowspan: 2)[Merged rows], [A], [B],
    [C], [D],
  ),
  caption: [Example of merged cells],
) <tab:merged>

=== Automatic line wrapping (flexible columns)

// A flexible-width column (1fr) wraps its content automatically, filling the
// available width. Equivalent to LaTeX's tabularx.
#figure(
  table(
    columns: (auto, auto, 1fr),
    align: (center, left, left),
    table.header([*ID*], [*Requirement*], [*Description*]),
    [FR-01], [Registration],
    [The system shall allow users to register using an email address and a
     password, validating the format and uniqueness of the email.],
    [FR-02], [Authentication],
    [The system shall allow signing in and shall keep the session active
     securely for a configurable amount of time.],
  ),
  caption: [Table with a flexible column (`1fr`) that wraps the line],
) <tab:flex>

=== Scaling to fit

// scale(..., reflow: true) shrinks the WHOLE table uniformly until it fits the
// text width. Equivalent to LaTeX's \resizebox: smaller but uniform typography.
// Useful for wide tables with many columns.
#figure(
  scale(78%, reflow: true, table(
    columns: 13,
    align: center,
    table.header([*Metric*], [Jan], [Feb], [Mar], [Apr], [May], [Jun], [Jul],
      [Aug], [Sep], [Oct], [Nov], [Dec]),
    [Revenue], [100], [120], [130], [110], [140], [150], [160], [155], [145], [165], [170], [180],
    [Costs], [80], [90], [95], [85], [100], [105], [110], [108], [102], [112], [115], [120],
    [Balance], [20], [30], [35], [25], [40], [45], [50], [47], [43], [53], [55], [60],
  )),
  caption: [Wide table scaled to fit the text width],
) <tab:resize>

=== Sideways table (rotated content)

// rotate(..., reflow: true) turns the content 90° in place, without rotating the
// whole page (for that, see the "Landscape page" section). Equivalent to
// LaTeX's \rotatebox.
#figure(
  rotate(-90deg, reflow: true, table(
    columns: 6,
    align: (left, center, center, center, center, center),
    table.header([*Criterion*], [*Option A*], [*Option B*], [*Option C*], [*Option D*], [*Option E*]),
    [Cost], [Low], [Medium], [High], [Medium], [Low],
    [Performance], [Medium], [High], [High], [Low], [High],
    [Support], [#sym.checkmark], [#sym.checkmark], [—], [#sym.checkmark], [—],
  )),
  caption: [Table with its content rotated 90° in place],
) <tab:sideways>

== Landscape page

// A truly landscape page (A4 horizontal) with the landscape function (defined in
// lib/tfg-uc3m.typ): handy for very wide tables, figures or text, and valid in
// PDF/A too. The rest of the document stays in portrait.
This section includes a page in landscape orientation (the next one), useful for
very wide content. The rest of the document stays in portrait.

#landscape[
  #figure(
    table(
      columns: 9,
      align: center + horizon,
      table.header([*Criterion*], [*A*], [*B*], [*C*], [*D*], [*E*], [*F*], [*G*], [*H*]),
      [Cost], [Low], [Medium], [High], [Medium], [Low], [High], [Medium], [Low],
      [Performance], [Medium], [High], [High], [Low], [High], [Medium], [High], [Medium],
      [Support],
      [#sym.checkmark], [#sym.checkmark], [—], [#sym.checkmark], [—],
      [#sym.checkmark], [#sym.checkmark], [—],
    ),
    caption: [Wide table on a landscape page, with a bold header and check marks],
  ) <tab:wide>
]

== Source code

// Just indicate the language after the triple backticks; the highlighting is
// applied automatically (Typst knows many languages).
#figure(
  ```python
  def greet(name):
      """Return a greeting message."""
      return f"Hello, {name}!"

  print(greet("UC3M"))
  ```,
  caption: [A simple function in Python],
) <lst:python>

#figure(
  ```cpp
  #include <iostream>

  // Greet a user
  int main() {
      std::cout << "Hello, UC3M!" << std::endl;
      return 0;
  }
  ```,
  caption: [An equivalent function in C++],
) <lst:cpp>

#figure(
  ```html
  <!-- A greeting -->
  <p class="greeting">Hello, <strong>UC3M</strong>!</p>
  ```,
  caption: [An HTML snippet],
) <lst:html>

@lst:python shows a Python snippet; the same scheme highlights any language you
specify (here also C++ and HTML).

== Equations

Euler's identity (block equations are numbered automatically):
$ e^(i pi) + 1 = 0 $ <eq:euler>

@eq:euler is Euler's identity. You can also write inline formulas, for example
$a^2 + b^2 = c^2$.

Several equations aligned at the equals sign:
$ (a+b)^2 &= a^2 + 2 a b + b^2 \
  (a-b)^2 &= a^2 - 2 a b + b^2 $

You can also write maths with LaTeX syntax thanks to #emph[mitex]:
#mitex(`\frac{\partial f}{\partial x} = 2x`)

== Emojis

Colour emojis (automatic with OpenMoji): 🌹 🍃 🚀 ✅

The emojis are by #link("https://openmoji.org")[OpenMoji], licensed under CC BY-SA 4.0.

// Any emoji is composed from its Unicode character; OpenMoji (embedded in the
// template) draws it in colour. Full list of codes:
// https://www.unicode.org/emoji/charts/full-emoji-list.html

== Acronyms and glossary

The #gls("gul") has promoted #gls("swlibre") at #gls("uc3m") for years. On its
first appearance the expanded form and the acronym are shown; afterwards,
acronyms appear abbreviated, for example #gls("gul") or #gls("uc3m") later on.
Acronyms are collected under "Acronyms" and defined terms under "Glossary".

== Bibliography and citations

A single citation @prieto2014applications and a multiple citation
@knuth1984texbook @uc3m_earchivo. This is how the three example references appear
in the bibliography.
