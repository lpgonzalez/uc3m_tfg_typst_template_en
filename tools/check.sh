#!/usr/bin/env bash
# Compiles the template and checks what the compiler's output does not say.
# Usage, from any folder:
#
#     bash tools/check.sh                    # only checks
#     bash tools/check.sh target.pdf         # and, if all is fine, leaves the PDF there
#
# Exits with 0 if everything is fine and with 1 if something fails, and says what.
# The PDF it checks is the one that is published: PDF/A-2b and touched up with
# tools/polish.py.
#
# It is for whoever maintains the template: it checks the template as it is
# published, with the demo chapter and the example texts. With a real thesis
# inside, the pages and the texts are no longer these, and it fails.
#
# Why each check: Typst exits with 0 and no warnings even if it swaps one font
# for another or a character is never drawn, and a section that is generated
# (an index, the glossary, the bibliography) can end up empty without anything
# failing. So, besides the exit code and the warnings, it looks at the pages,
# the exact fonts in the PDF and, for each section, a text that only exists if
# it was generated. Finding a symbol in the PDF's text does not prove it was
# drawn; what proves it is that the fonts are exactly the expected ones.
#
# After the touch-up, the Template.* metadata, the bookmarks panel and the
# PDF/A declaration are read back with pypdf: a different library from the one
# that writes them (PyMuPDF), so as not to trust whoever wrote them. **The PDF/A
# part checks that the declaration survives the touch-up, not that the PDF
# conforms**: a PDF can declare itself PDF/A-2b and not be it. Validating it for
# real is veraPDF's job.
#
# It needs typst, poppler-utils (pdffonts, pdfinfo, pdftotext), pipx and
# python3-pypdf.

set -uo pipefail

# =====================================================================
#  What changes between the Spanish and the English version
# =====================================================================

# The pages of the template's PDF.
PAGINAS=49

# Each generated section, with a text that only appears if it was generated.
# They are extended regular expressions (grep -E) over the PDF's text on a
# single line. "( \.){3}" are the dot leaders of an index entry.
SECCIONES=(
  "Table of contents|Numbered sublists( \.){3}"
  "List of figures|Figure 1 LUG logo in raster format \(PNG\)( \.){3}"
  "List of tables|Table 1 Example table( \.){3}"
  "Abstract|Keywords: Keyword 1"
  "Resumen|Palabras clave: Palabra clave 1"
  "Acronyms|GUL: Grupo de Usuarios de Linux \(see glossary\)"
  "Glossary|A student association interested in computers"
  "Bibliography|Applications of ontologies in knowledge representation of human perception"
  "GenAI use declaration|Declaration on the use of Generative Artificial Intelligence \(GenAI\)"
)

# The messages.
T_BIEN="ok"
T_MAL="FAIL"
T_FALTA="The %s command is missing. typst is installed from https://github.com/typst/typst; pdffonts, pdfinfo and pdftotext come with poppler-utils; pipx is the pipx package."
T_FALTA_PYPDF="pypdf for Python 3 is missing: it is the python3-pypdf package."
T_VERSION="%s (the template is checked with Typst %s)"
T_SALIDA="typst compile exited with %s"
T_AVISOS_NO="no warnings"
T_AVISOS_SI="typst warned:"
T_SIN_PDF="No PDF: nothing else can be checked."
T_POLISH_SI="tools/polish.py touched up the PDF"
T_POLISH_NO="tools/polish.py failed:"
T_REPRO_SI="two compilations give the same PDF, byte for byte"
T_REPRO_NO="two compilations give different PDFs"
T_PAGINAS="%s pages, expected %s"
T_TIPOS_SI="the fonts are exactly the expected ones: %s"
T_TIPOS_NO="the fonts are not the expected ones. Expected: %s. In the PDF: %s"
T_INCRUSTADAS_SI="all fonts are embedded"
T_INCRUSTADAS_NO="not embedded: %s"
T_SECCION_SI="%s: present"
T_SECCION_NO="%s: missing (\"%s\" does not appear)"
T_META_SI="%s: \"%s\""
T_META_NO="%s: is \"%s\", and \"%s\" was expected, the one in tools/template_info.json"
T_PANEL_SI="opens with the bookmarks panel (PageMode %s)"
T_PANEL_NO="does not open with the bookmarks panel (PageMode %s, /UseOutlines was expected)"
T_MARCADORES_SI="%s bookmarks, none with the numbering in front"
T_MARCADORES_VACIO="the bookmark tree is empty"
T_MARCADORES_NUM="%s bookmarks carry the numbering in front"
T_PDFA_SI="declares PDF/A-%s%s after the touch-up (the declaration, not conformance)"
T_PDFA_NO="does not declare PDF/A-2b after the touch-up: part \"%s\", conformance \"%s\""
T_GUARDADO="Checked PDF, in %s"
T_NO_GUARDADO="With failures, the PDF is not saved."
T_TODO_BIEN="All good."
T_FALLOS="Failed checks: %s."

# =====================================================================
#  From here down, the same in both versions
# =====================================================================

# The Typst version PAGINAS and the fonts were fixed with.
TYPST_PROBADA="0.15.1"

# The fonts the PDF must have, as pdffonts names them, without the subset
# prefix (ABCDEF+) or the -Identity-H suffix.
TIPOGRAFIAS=(
  NewCMMath-Book
  OpenMojiColor
  TeXGyreCursor-Regular
  TeXGyreHeros-Bold
  TeXGyreHeros-BoldItalic
  TeXGyreHeros-Italic
  TeXGyreHeros-Regular
)

# Only the fonts in fonts/: neither the system's nor the ones built into
# Typst, so that a fallback cannot slip in silently.
OPCIONES=(--font-path fonts --ignore-system-fonts --ignore-embedded-fonts)

# PDF/A-2b, as published. Typst applies its PDF/A rules on export.
ESTANDAR=(--pdf-standard a-2b)

# A fixed date, so that two compilations give the same PDF.
export SOURCE_DATE_EPOCH=1764547200

# The target path, if any, is resolved before changing folder.
destino="${1:-}"
[ -n "$destino" ] && destino="$(realpath -m "$destino")"

cd "$(dirname "$0")/.." || exit 1

if [ -t 1 ]; then ROJO=$'\e[31m'; VERDE=$'\e[32m'; FIN=$'\e[0m'; else ROJO=""; VERDE=""; FIN=""; fi
fallos=0
mal()  { echo "${ROJO}${T_MAL}:${FIN} $*"; fallos=$((fallos + 1)); }
bien() { echo "${VERDE}${T_BIEN}:${FIN} $*"; }

for orden in typst pdffonts pdfinfo pdftotext cmp pipx python3; do
  command -v "$orden" >/dev/null 2>&1 || { printf "$T_FALTA\n" "$orden"; exit 1; }
done
python3 -I -c 'import pypdf' 2>/dev/null || { echo "$T_FALTA_PYPDF"; exit 1; }
printf "$T_VERSION\n" "$(typst --version)" "$TYPST_PROBADA"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
pdf="$tmp/main.pdf"

# 1. The exit code and the warnings. A warning is a failure.
avisos="$(typst compile "${OPCIONES[@]}" "${ESTANDAR[@]}" main.typ "$pdf" 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && bien "$(printf "$T_SALIDA" "$rc")" || mal "$(printf "$T_SALIDA" "$rc")"
[ -z "$avisos" ] && bien "$T_AVISOS_NO" || { mal "$T_AVISOS_SI"; echo "$avisos"; }
[ -f "$pdf" ] || { mal "$T_SIN_PDF"; printf "$T_FALLOS\n" "$fallos"; exit 1; }

# 2. The touch-up: bookmarks, panel and Template.* metadata.
salida_polish="$(pipx run --path tools/polish.py "$pdf" 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && bien "$T_POLISH_SI" || { mal "$T_POLISH_NO"; echo "$salida_polish"; }

# 3. Reproducibility: another compilation with its touch-up, the same PDF.
typst compile "${OPCIONES[@]}" "${ESTANDAR[@]}" main.typ "$tmp/otra.pdf" >/dev/null 2>&1
pipx run --path tools/polish.py "$tmp/otra.pdf" >/dev/null 2>&1
cmp -s "$pdf" "$tmp/otra.pdf" && bien "$T_REPRO_SI" || mal "$T_REPRO_NO"

# 4. The pages.
paginas="$(pdfinfo "$pdf" 2>/dev/null | awk '/^Pages:/ {print $2}')"
[ "$paginas" = "$PAGINAS" ] && bien "$(printf "$T_PAGINAS" "$paginas" "$PAGINAS")" \
  || mal "$(printf "$T_PAGINAS" "${paginas:-?}" "$PAGINAS")"

# 5. The fonts: exactly the expected ones, and all embedded.
# pdffonts writes to standard error a warning of its own about Typst's PDFs
# ("Suspects object is wrong type"), which is not ours: it is discarded.
vistas="$(pdffonts "$pdf" 2>/dev/null | awk 'NR > 2 {print $1}' \
  | sed -E 's/^[A-Z]{6}\+//; s/-Identity-H$//' | sort -u | tr '\n' ' ')"
esperadas="$(printf '%s\n' "${TIPOGRAFIAS[@]}" | sort -u | tr '\n' ' ')"
[ "$vistas" = "$esperadas" ] && bien "$(printf "$T_TIPOS_SI" "$vistas")" \
  || mal "$(printf "$T_TIPOS_NO" "$esperadas" "$vistas")"
sin_incrustar="$(pdffonts "$pdf" 2>/dev/null | awk 'NR > 2 && $(NF-4) != "yes" {print $1}' | tr '\n' ' ')"
[ -z "$sin_incrustar" ] && bien "$T_INCRUSTADAS_SI" || mal "$(printf "$T_INCRUSTADAS_NO" "$sin_incrustar")"

# 6. The generated sections. The text is put on a single line and the
# hyphenation marks (U+00AD followed by a space) are removed.
texto="$(pdftotext "$pdf" - 2>/dev/null | tr '\n' ' ' | sed 's/\xc2\xad //g' | tr -s ' ')"
for s in "${SECCIONES[@]}"; do
  nombre="${s%%|*}"; patron="${s#*|}"
  grep -q -E "$patron" <<<"$texto" && bien "$(printf "$T_SECCION_SI" "$nombre")" \
    || mal "$(printf "$T_SECCION_NO" "$nombre" "$patron")"
done

# 7. What the touch-up writes, read back with pypdf: the Template.* metadata
# against tools/template_info.json, the bookmarks panel, bookmarks without
# numbering, and the PDF/A declaration in the XMP.
leido="$(python3 -I - "$pdf" tools/template_info.json <<'PY'
import json, re, sys
from pypdf import PdfReader

pdf = PdfReader(sys.argv[1])
info = pdf.trailer["/Info"].get_object() if "/Info" in pdf.trailer else {}
for clave, valor in json.load(open(sys.argv[2], encoding="utf-8")).items():
    if clave.startswith("_") or not str(valor):
        continue  # the same that polish.py skips
    print("meta", clave, str(info.get("/" + clave, "")), str(valor), sep="\x1f")

catalogo = pdf.trailer["/Root"].get_object()
print("panel", str(catalogo.get("/PageMode", "-")), sep="\x1f")

def titulos(arbol):
    for e in arbol:
        if isinstance(e, list):
            yield from titulos(e)
        else:
            yield e.title

todos = list(titulos(pdf.outline))
numerados = sum(1 for t in todos if re.match(r"\d+(\.\d+)*\s", t))
print("marcadores", len(todos), numerados, sep="\x1f")

xmp = ""
if "/Metadata" in catalogo:
    xmp = catalogo["/Metadata"].get_object().get_data().decode("utf-8", "replace")
def campo(nombre):
    m = re.search(r'pdfaid:%s(?:="|>)([^"<]*)' % nombre, xmp)
    return m.group(1) if m else "-"
print("pdfa", campo("part"), campo("conformance"), sep="\x1f")
PY
)" || mal "pypdf: $leido"
while IFS=$'\x1f' read -r tipo a b c; do
  case "$tipo" in
    meta) [ "$b" = "$c" ] && bien "$(printf "$T_META_SI" "$a" "$b")" || mal "$(printf "$T_META_NO" "$a" "$b" "$c")" ;;
    panel) [ "$a" = "/UseOutlines" ] && bien "$(printf "$T_PANEL_SI" "$a")" || mal "$(printf "$T_PANEL_NO" "$a")" ;;
    marcadores)
      if [ "$a" -eq 0 ]; then mal "$T_MARCADORES_VACIO"
      elif [ "$b" -ne 0 ]; then mal "$(printf "$T_MARCADORES_NUM" "$b")"
      else bien "$(printf "$T_MARCADORES_SI" "$a")"; fi ;;
    pdfa) [ "$a" = "2" ] && [ "$b" = "B" ] && bien "$(printf "$T_PDFA_SI" "$a" "$b")" || mal "$(printf "$T_PDFA_NO" "$a" "$b")" ;;
  esac
done <<<"$leido"

echo
if [ "$fallos" -eq 0 ]; then
  if [ -n "$destino" ]; then cp "$pdf" "$destino" && printf "$T_GUARDADO\n" "$destino"; fi
  echo "${VERDE}${T_TODO_BIEN}${FIN}"; exit 0
else
  [ -n "$destino" ] && echo "$T_NO_GUARDADO"
  echo "${ROJO}$(printf "$T_FALLOS" "$fallos")${FIN}"; exit 1
fi
