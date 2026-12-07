# uc3m_tfg_typst_template_en

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow)](LICENSE)
[![Latest release](https://img.shields.io/github/v/release/lpgonzalez/uc3m_tfg_typst_template_en)](https://github.com/lpgonzalez/uc3m_tfg_typst_template_en/releases)
[![Made with Typst](https://img.shields.io/badge/Made%20with-Typst-239DAD)](https://typst.app/)

[Typst](https://typst.app/) template for the **Bachelor's Theses (TFG)** of
Universidad Carlos III de Madrid (UC3M). English version. The Spanish version is
available at
[uc3m_tfg_typst_template_es](https://github.com/lpgonzalez/uc3m_tfg_typst_template_es).

It is a **faithful replica** of the
[LaTeX template](https://github.com/lpgonzalez/uc3m_tfg_latex_template_en): same
formatting (A4 paper, 2.5 cm top/bottom and 3 cm left/right margins, ~1.15 line
spacing), same official cover, same chapters and examples, Generative AI use
declaration, and **PDF/A-2b** output ready for deposit in e-Archivo. If you
prefer LaTeX, use the linked repository; if you want a simpler syntax and instant
compilation, this is your option.

---

## Requirements

- **[Typst](https://github.com/typst/typst) 0.15.1**, the version it is checked
  with. It may work with others, but that is not checked: with 0.15.1, for
  instance, version 1.0.0 of the template stopped compiling. A single tool;
  nothing else to install.
- The **fonts are bundled** in `fonts/` (TeX Gyre Heros, TeX Gyre Cursor, New
  Computer Modern Math and OpenMoji), so you do not have to install them on your
  system.
- The packages it uses (`mitex`, `glossarium`, `subpar`) are downloaded
  automatically from [Typst Universe](https://typst.app/universe/) the first time
  you compile (with an internet connection); afterwards they stay in the local
  cache.
- Nothing else: Typst and `fonts/` are enough to compile. The optional
  `tools/polish.py` touch-up also needs [pipx](https://pipx.pypa.io/) (see
  below), but it is not needed to compile.

---

## How to compile

### Locally (recommended)

With Typst installed, from the project folder:

```bash
# Normal PDF while you work
typst compile --font-path fonts --ignore-system-fonts --ignore-embedded-fonts main.typ

# Recompile on save (live preview)
typst watch --font-path fonts --ignore-system-fonts --ignore-embedded-fonts main.typ

# PDF/A-2b for the final submission (see the PDF/A section)
typst compile --pdf-standard a-2b --font-path fonts --ignore-system-fonts --ignore-embedded-fonts main.typ
```

`--font-path fonts` tells Typst to use the template's fonts, and
`--ignore-system-fonts` and `--ignore-embedded-fonts` tell it to use no others:
neither your system's nor the ones built into Typst. That way the PDF comes out
with the same fonts on any machine. The result is `main.pdf`.

### In VS Code (Tinymist extension)

Install the **Tinymist Typst** extension and open the folder. The
`.vscode/settings.json` file already includes `"tinymist.fontPaths": ["fonts"]`
and `"tinymist.systemFonts": false`, so the preview uses the template's fonts and
not your system's, with no setup. Open `main.typ` and click the preview button.

Even so, Tinymist still uses the fonts built into Typst, and there is no setting
to remove them: the preview looks like the final PDF, but it is not identical.
**The PDF that counts is the one from the compile command above.**

### On typst.app (web)

Create a project and **upload the whole folder, including `fonts/`**. The app
detects the project fonts automatically. PDF/A export from the web interface is
limited; for the final file use the local command line.

**Without `fonts/`, typst.app only warns about some of them.** The service has
its own fonts and cannot be told not to use them: if `fonts/` is missing, it
warns ("unknown font family") about the ones it does not have, such as
OpenMoji, and silently uses its own copy of the ones it does have, such as
Heros and Cursor. To check the downloaded PDF, look at its fonts with
`pdffonts`, from the `poppler-utils` package (on Linux or WSL):

```bash
pdffonts main.pdf
```

Ignoring the six letters and the "+" at the start of each name, none may
appear other than TeXGyreHeros, TeXGyreCursor, NewCMMath or OpenMojiColor; if
another one appears (another emoji font, for instance), something has been
substituted.

**typst.app's Typst version may not be yours**: the service updates on its
own, and a document that compiles in one may fail or change in the other. The
version it was compiled with goes inside the PDF, in the *Creator* field, which
`pdfinfo main.pdf` shows.

---

## Project structure

```
main.typ                Main document (orchestration only)
config.typ              Your data: title, author, advisor, license, AI, etc.

lib/
  tfg-uc3m.typ          Style: layout, fonts, cover page, landscape page
  ai-declaration.typ    Generative AI use declaration annex

others/
  acks.typ              Acknowledgments / dedication
  abstract.typ          Abstract (English) - primary summary
  resumen.typ           Summary (Spanish) - often required by UC3M
  glossary.typ          Glossary and acronym entries

chapters/
  00_examples.typ       Demo chapter (hidden via show-demo)
  01_introduction.typ
  02_soa.typ            State of the art
  03_method.typ
  04_validation.typ
  05_resultsanddiscussion.typ
  06_projectmanagement.typ
  07_conclusions.typ
  08_futurelines.typ
  09_annexes.typ

bibliography/
  bibliography.bib      Your references (BibTeX format)

fonts/                  Bundled fonts (Heros, Cursor, NCM Math, OpenMoji)
images/
  coverpage/            UC3M and license logos
  examples/             Images used by the demo chapter

tools/
  check.sh              Template check (for maintainers)
  polish.py             Optional PDF touch-up (bookmarks + metadata)
  template_info.json    Template metadata (version/provenance)
```

---

## How to customise it

Almost everything you edit as a student is in **`config.typ`**:

1. **Your data:** the `info` dictionary (title, author, advisor, degree, academic
   year, place and date, keywords). They also feed the cover and the PDF
   metadata.
2. **License:** the `license` field accepts `"cc"` (Creative Commons,
   recommended) or `"reserved"` (all rights reserved).
3. **AI declaration:** the `ai` dictionary (whether you used GenAI, Part 1
   answers, your technical declaration and your reflection). Set
   `show-explanations` to `false` to hide the hints in the final version.
4. **Demo chapter:** set `show-demo` to `false` before submitting (it is just
   example content); you may also delete `chapters/00_examples.typ`.

The rest:

5. **Content:** write each chapter in `chapters/` (they come with a section
   skeleton and guidance comments typical of a thesis) and the summaries in
   `others/`.
6. **Glossary and acronyms:** define the entries in `others/glossary.typ` and use
   them with `#gls("key")`.
7. **Bibliography:** add your references to `bibliography/bibliography.bib`. The
   citation style (IEEE by default) is changed in `main.typ`, in the call to
   `bibliography(..., style: "ieee")` (it also accepts `"apa"`, etc.).
8. **Fonts and colours:** defined once in `lib/tfg-uc3m.typ`.

---

## PDF/A output for deposit (e-Archivo)

The UC3M repository (e-Archivo) asks for a PDF/A file, a long-term preservation
format with embedded fonts and metadata. To generate it:

1. Set `show-demo` to `false` and `ai.show-explanations` to `false` in
   `config.typ`, and write your real content.
2. Compile with the PDF/A standard enabled:

   ```bash
   typst compile --pdf-standard a-2b --font-path fonts --ignore-system-fonts --ignore-embedded-fonts main.typ
   ```

3. *(Optional)* Run the bookmark and metadata touch-up:

   ```bash
   pipx run --path tools/polish.py
   ```

4. Validate the result with [veraPDF](https://verapdf.org) or Adobe Preflight
   before submitting.

We use level **A-2b** (not the stricter A-1b) because it allows the transparency
present in the SVG logos. All fonts (emojis included) are embedded, so the PDF is
portable and looks the same in any viewer.

### Optional touch-up with `tools/polish.py`

Typst produces a valid PDF/A-2b on its own. The `tools/polish.py` script (which
uses PyMuPDF) adds, via an **incremental update that preserves PDF/A validity**,
three details that Typst does not yet control natively and that the LaTeX version
does offer:

- **(a)** open the document showing the bookmarks panel (`PageMode`);
- **(b)** bookmarks **without** the leading chapter/section number;
- **(c)** custom **`Template.*`** properties in the PDF metadata (URL, Author,
  Contributors, Version, Date, Comments), visible in Adobe → Document properties →
  *Custom*.

It is entirely **optional**: if you do not run it, the PDF is still valid, but the
bookmarks will carry numbers and the document will not open the panel
automatically. The `Template.*` values are edited in `tools/template_info.json`
(maintained by whoever maintains the template, not by students for each thesis).

**It is a maintainer's tool, not a requirement to compile**: compiling only
needs Typst and `fonts/`. It needs Python 3.10 or later and PyMuPDF, which are
declared inside the script itself, in its `# /// script` block (the PEP 723
standard). [pipx](https://pipx.pypa.io/), which Debian and Ubuntu package
(`sudo apt install pipx`), reads that block and prepares a separate environment
with the dependency, so nothing is installed by hand:

```bash
pipx run --path tools/polish.py
```

It ends with "Touched up -> main.pdf". If you have [uv](https://docs.astral.sh/uv/),
`uv run tools/polish.py` does the same; and any other tool that understands PEP
723 works too.

---

## Checking the template (for maintainers)

`tools/check.sh` compiles the template and checks what Typst does not say:
Typst finishes fine even if it swaps one font for another or leaves an index
empty. It checks the PDF as it is published: PDF/A-2b and touched up with
`tools/polish.py`. It needs Typst, the `pdffonts`, `pdfinfo` and `pdftotext`
commands (from the `poppler-utils` package), `pipx` and pypdf (from the
`python3-pypdf` package). On Debian and Ubuntu:

```bash
sudo apt install poppler-utils pipx python3-pypdf
```

From the project folder:

```bash
bash tools/check.sh
```

With a path after it (`bash tools/check.sh template.pdf`), if everything is
fine it leaves the checked PDF there; that way, the one published is the same
one that passed the check.

If everything is fine, it ends with "All good." and exits with 0; if not, it
marks every failing check with "FAIL" (in red, in a terminal) and exits with 1.
It checks:

- that Typst exits with 0 and no warnings;
- that `tools/polish.py` touches up the PDF without failing;
- that two compilations, with their touch-up, give the same PDF, byte for byte;
- the number of pages;
- that the fonts in the PDF are exactly the expected ones from `fonts/`, and
  that all of them are embedded;
- that every generated section (the three indexes, the abstract, the resumen,
  the acronyms, the glossary, the bibliography and the AI declaration) contains
  a text that only appears if it was generated;
- and, read back with pypdf, what the touch-up writes: each `Template.*`
  metadata field with the value in `tools/template_info.json`, that the document
  opens with the bookmarks panel (`PageMode /UseOutlines`), that there are
  bookmarks and none carries the numbering in front, and that the PDF still
  declares PDF/A-2b.

**The PDF/A part checks that the declaration survives the touch-up, not that
the PDF conforms**: a PDF can declare itself PDF/A-2b and not be it. To validate
it for real, [veraPDF](https://verapdf.org).

It checks the template as published, with the demo chapter: with a real thesis
inside, it fails, and that is expected.

### A reproducible PDF

Typst stores the compilation date in the PDF, so two compilations of the same
document give different files. With the `SOURCE_DATE_EPOCH` variable (a fixed
date, in seconds since 1970) they give the same one, byte for byte:

```bash
SOURCE_DATE_EPOCH=1764547200 typst compile --font-path fonts --ignore-system-fonts --ignore-embedded-fonts main.typ
```

If you compile twice and `sha256sum main.pdf` gives the same sum, it is
reproducible. **The Typst version also goes inside the PDF** (in the *Creator*
field, which `pdfinfo main.pdf` shows): when Typst is updated, the sum changes
even though the document has not.

---

## Notes

- Reference figures, tables, equations, chapters, etc. with `@label` (e.g.
  `@fig:vector`); labels are set with `<fig:vector>`.
- **Code highlighting:** indicate the language after the triple backticks
  (`` ```python ``); Typst knows many languages and applies the colour for you.
- **Wide tables:** you have a flexible column (`1fr`, automatic line wrapping,
  equivalent to `tabularx`), `scale(..., reflow: true)` (scaling, equivalent to
  `\resizebox`) and `rotate(-90deg, reflow: true, ...)` (rotate a table in
  place). For a **landscape page** (horizontal), wrap the content in
  `#landscape[ ... ]`. There are examples of everything in the demo chapter.
- **Maths:** you can write with Typst's native syntax (`$ ... $`) or, if you
  prefer LaTeX, with `#mitex(`\frac{...}{...}`)` thanks to the *mitex* package.
- **Emojis** in colour with the OpenMoji vector font (bundled in `fonts/`); just
  type the emoji directly.
- The demo chapter shows text, lists, images (raster and SVG), subfigures, tables
  (all variants), a landscape page, footnotes, code, equations, emojis, glossary
  terms and citations.

---

## Credits and acknowledgments

Template based on the official Bachelor's Thesis template of Universidad Carlos
III de Madrid, ported to Typst from the LaTeX version, with influences from other
templates, own developments, and suggestions and improvements contributed by
former students, plus various optimisations.

To all the students —past, present and future— who trusted, trust and will trust
me as a TFG/TFM advisor, and who inspired me to rescue, refactor and improve this
template to its current state, in order to make their final-stage work easier.
Thanks also to the Typst community for their support and to those who created
Typst.

---

## Licenses

**The template** (the `.typ` files, `tools/`, this README and the rest of its
own files) is distributed under the **MIT** license (see [LICENSE](LICENSE)):
you may use, modify and redistribute it freely, including your own thesis.

**The MIT license does not cover the fonts** in `fonts/`. Each has its own
license, whose text sits next to it:

| Font | File | Authors | License |
| --- | --- | --- | --- |
| TeX Gyre Heros and TeX Gyre Cursor | `texgyreheros-*.otf`, `texgyrecursor-*.otf` | B. Jackowski and J. M. Nowacki (GUST e-foundry) | GUST Font License, in [`fonts/GUST-FONT-LICENSE.txt`](fonts/GUST-FONT-LICENSE.txt) |
| New Computer Modern Math | `NewCMMath-Book.otf` | Antonis Tsolomitis | GUST Font License, in [`fonts/GUST-FONT-LICENSE.txt`](fonts/GUST-FONT-LICENSE.txt) |
| OpenMoji | `OpenMoji-color-glyf_colr_0.ttf` | HfG Schwäbisch Gmünd, [openmoji.org](https://openmoji.org) | CC BY-SA 4.0, in [`fonts/OpenMoji-LICENSE.txt`](fonts/OpenMoji-LICENSE.txt) |

OpenMoji's license asks for attribution: if your thesis uses emojis, read it.
The fonts are taken unmodified from [CTAN](https://ctan.org/) and from the
[OpenMoji](https://openmoji.org) project.

**Nor does the MIT license cover the logos** in `images/` (UC3M's, Creative
Commons' and GUL's), which belong to their owners.
