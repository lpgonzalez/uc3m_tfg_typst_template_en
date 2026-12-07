#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["pymupdf>=1.27,<2"]
# ///
# =====================================================================
#  polish.py  —  PDF/A-safe touch-ups for the PDF produced by Typst
#  ---------------------------------------------------------------------
#  Typst produces a valid PDF/A-2b, but it does not yet control three
#  details that the LaTeX template does offer:
#
#    (a) open the document showing the bookmarks panel        -> PageMode
#    (b) bookmarks WITHOUT the leading chapter/section number
#    (c) custom "Template.*" properties in the PDF metadata
#
#  This script applies them as a post-process, via an INCREMENTAL update
#  (it does not rewrite the existing objects), so PDF/A-2b validity is
#  preserved (custom Info keys have no analogous XMP property, so they are
#  allowed in PDF/A-2). The short title of the AI annex is already handled
#  natively in lib/ai-declaration.typ, so there is nothing to do here for it.
#
#  Usage:
#      pipx run --path tools/polish.py                 # touch up main.pdf in place
#      pipx run --path tools/polish.py input.pdf       # touch up that PDF in place
#      pipx run --path tools/polish.py in.pdf out.pdf
#
#  Requirement: PyMuPDF, declared in the "script" block above (PEP 723). pipx
#  reads it and installs the dependency in a separate environment. So does uv
#  (uv run tools/polish.py), and any tool that understands PEP 723.
#  Recompile main.pdf before running it (the update is incremental).
#  The Template.* values are edited in tools/template_info.json.
# =====================================================================

import json
import os
import re
import sys
import shutil

try:
    import pymupdf as fitz  # PyMuPDF (the "fitz" name is deprecated)
except ImportError:
    sys.exit("PyMuPDF is missing. Run the script with:  pipx run --path tools/polish.py")

# File with the template metadata (next to this script).
_INFO_JSON = os.path.join(os.path.dirname(os.path.abspath(__file__)), "template_info.json")


def _pdf_text_string(s: str) -> str:
    """Encode a string as a UTF-16BE hex literal with BOM: <FEFF...>.
    This is the safe form in PDF/A for text with accents."""
    return "<FEFF" + s.encode("utf-16-be").hex().upper() + ">"


def _add_template_metadata(doc) -> int:
    """Add the Template.* keys to the /Info dictionary. Returns how many
    were written (0 if there is no metadata file)."""
    if not os.path.exists(_INFO_JSON):
        print(f"  (no {os.path.basename(_INFO_JSON)}: skipping Template.* metadata)")
        return 0
    with open(_INFO_JSON, encoding="utf-8") as fh:
        data = json.load(fh)

    # Locate (or create) the /Info dictionary referenced from the trailer.
    info = doc.xref_get_key(-1, "Info")
    if info[0] == "xref":
        info_xref = int(info[1].split()[0])
    else:
        info_xref = doc.get_new_xref()
        doc.update_object(info_xref, "<<>>")
        doc.xref_set_key(-1, "Info", f"{info_xref} 0 R")

    n = 0
    for key, value in data.items():
        if key.startswith("_") or not str(value):
            continue  # _comment and similar are ignored
        doc.xref_set_key(info_xref, key, _pdf_text_string(str(value)))
        n += 1
    return n


# Strip the leading numbering from a bookmark title:
#   "1 Basic elements" -> "Basic elements"
#   "1.2 Lists"        -> "Lists"
#   "10.1 Annex A: ..."-> "Annex A: ..."
_NUM = re.compile(r"^\d+(\.\d+)*\s+")


def polish(src: str, dst: str) -> None:
    if src != dst:
        shutil.copyfile(src, dst)
    doc = fitz.open(dst)

    # (a) Open showing the bookmarks panel.
    doc.xref_set_key(doc.pdf_catalog(), "PageMode", "/UseOutlines")

    # (b) Bookmarks without the leading numbering.
    toc = doc.get_toc()
    for entry in toc:
        entry[1] = _NUM.sub("", entry[1])
    doc.set_toc(toc)

    # (c) Custom Template.* properties in /Info.
    n_meta = _add_template_metadata(doc)

    # INCREMENTAL save: keeps the original objects and, with them, PDF/A-2b
    # validity (OutputIntent, XMP, etc.).
    # no_new_id: keeps the /ID Typst set. Without it, PyMuPDF generates a new
    # one on every save and two PDFs of the same document are no longer equal.
    doc.save(dst, incremental=True, encryption=fitz.PDF_ENCRYPT_KEEP, no_new_id=True)
    doc.close()
    print(f"Touched up -> {dst}  (PageMode=UseOutlines, bookmarks without numbering, "
          f"{n_meta} Template.* fields)")


if __name__ == "__main__":
    args = sys.argv[1:]
    src = args[0] if len(args) >= 1 else "main.pdf"
    dst = args[1] if len(args) >= 2 else src
    polish(src, dst)
