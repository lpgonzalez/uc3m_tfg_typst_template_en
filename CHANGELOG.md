# Changelog

All notable changes to this template are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this template adheres to [Semantic Versioning](https://semver.org/).

## [1.1.0] - 2026-12-07

### Added
- **`tools/check.sh`**, for maintainers: compiles and checks what Typst does
  not say (the exact fonts in the PDF, the pages, that the PDF is reproducible
  and that every generated section has content). It checks the PDF as it is
  published, PDF/A-2b and touched up, and reads back with pypdf the
  `Template.*` metadata, the bookmarks panel and the PDF/A declaration; with a
  path after it, it leaves the checked PDF there.
- The README explains how to get a reproducible PDF with `SOURCE_DATE_EPOCH`,
  and that the Typst version goes inside the PDF.

### Changed
- **All fonts come from `fonts/`**, and compilation uses no others: neither
  the system's nor the ones built into Typst (`--ignore-system-fonts` and
  `--ignore-embedded-fonts`). Before, the ✓ and the second-level bullet came
  from whatever each machine had, and the PDF changed depending on where it
  was compiled.
- **New Computer Modern Math is added to `fonts/`**: it is the maths font,
  which used to be taken from inside Typst.
- **The ✓ comes from New Computer Modern Math**, as a text sign, and no longer
  goes through OpenMoji.
- **List bullets are LaTeX's** (•, –, ∗, ·), which are in TeX Gyre Heros,
  instead of Typst's defaults.
- **The README asks for Typst 0.15.1**, the version it is checked with,
  instead of "0.13 or later"; and for typst.app it explains what happens if
  `fonts/` is not uploaded, how to check the fonts of the downloaded PDF and
  that its Typst version may not be the local one.
- **`tools/polish.py` declares its dependency inside the script itself**, with
  the PEP 723 standard, and runs with `pipx run --path tools/polish.py`, from
  Debian and Ubuntu, or with uv. `tools/requirements.txt` is gone. Compiling the template still needs nothing
  but Typst and `fonts/`.
- **The VS Code preview does not use system fonts**
  (`"tinymist.systemFonts": false`), and the README warns that it is not
  identical to the final PDF.

### Fixed
- The AI-use declaration now links the personal data guide published by
  UC3M, as the LaTeX template does.
- The template compiles again with Typst 0.15.1: the *mitex* package moves
  from version 0.2.4, which fails with it, to 0.2.7.
- **Font licenses**: the README said the whole template was MIT, and the fonts
  in `fonts/` have their own. It now has a licenses section, each font carries
  its license text in `fonts/`, and the demo chapter credits OpenMoji, as its
  CC BY-SA 4.0 license asks.
- **`tools/polish.py` no longer changes the PDF identifier** (`/ID`) when
  touching it up, so two touched-up compilations of the same document give the
  same PDF. And it uses `import pymupdf`, because the `fitz` name is
  deprecated.

## [1.0.0] - 2026-05-24

First release: **port to [Typst](https://typst.app/)** of the
[LaTeX template](https://github.com/lpgonzalez/uc3m_tfg_latex_template_en) for
UC3M Bachelor's Theses (v2.0.0), as a faithful replica of its appearance,
structure and functionality.

### Added
- Layout equivalent to the LaTeX version: A4 paper with the UC3M margins, ~1.15
  line spacing, chapter titles with a large right-aligned number, two-sided
  header (even/odd) and roman numbering for the front matter and arabic for the
  body.
- **Official UC3M cover** (`lib/tfg-uc3m.typ`) with logo, degree, academic year,
  type of work, title, author, advisor and license notice.
- **PDF/A-2b output** for deposit in e-Archivo with
  `typst compile --pdf-standard a-2b`. Validated with veraPDF.
- **Bundled fonts** in `fonts/` (TeX Gyre Heros, TeX Gyre Cursor and OpenMoji),
  so the PDF is portable and no fonts need to be installed.
- **Colour emojis** (vector) with OpenMoji, valid in PDF/A.
- Real **landscape page** (A4 horizontal) with the `#landscape[ ... ]` function.
- **Generative AI use declaration** (`lib/ai-declaration.typ`) as a replica of
  the official form, with check boxes, highlighted values and toggleable hints;
  the data is filled in from the `ai` dictionary in `config.typ`.
- **Centralised configuration in `config.typ`** (work data, license, the
  `show-demo` switch and the AI declaration), equivalent to `tfg_vars.tex`.
- **Acronyms and glossary** as two separate sections (the *glossarium* package),
  with cross-references and return page numbers.
- **Code highlighting** by language, with a box and line numbers.
- **Hybrid maths:** Typst's native syntax and, if preferred, LaTeX syntax via the
  *mitex* package.
- A broad demo chapter (`chapters/00_examples.typ`): text, formatting and
  colours, page and line breaks, spacing, footnotes, nested and custom lists,
  raster and SVG images, subfigures with sub-references (*subpar*), tables
  (flexible column, scaling and a rotated table), a landscape page, code,
  equations, emojis, glossary/acronyms and citations.
- **Section skeleton and guidance comments** in every chapter
  (`chapters/01`–`09`), typical of a thesis.
- Example references in `bibliography/bibliography.bib`: an article, a book and an
  online resource (IEEE style by default).
- **`tools/polish.py`** (optional, with PyMuPDF): a PDF touch-up that preserves
  PDF/A validity and adds, via an incremental update, the open bookmarks panel
  (`PageMode`), bookmarks without numbering and the custom `Template.*`
  properties (editable in `tools/template_info.json`).
- **`.vscode/settings.json`** with `tinymist.fontPaths` so the preview uses the
  bundled fonts.
- Bilingual documentation and comments (English in this repository, Spanish in
  `uc3m_tfg_typst_template_es`).

### Notes
- Some details that LaTeX handles via `hyperref` (open bookmarks panel, bookmarks
  without numbering and `Template.*` properties) are not yet natively
  configurable in Typst; they are applied with the optional `tools/polish.py`
  touch-up. Without it, the PDF is still a valid PDF/A-2b.
