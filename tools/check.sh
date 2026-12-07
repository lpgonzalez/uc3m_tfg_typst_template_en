#!/usr/bin/env bash
# Compiles the template and checks what the compiler's output does not say.
# Usage, from any folder:
#
#     bash tools/check.sh
#
# Exits with 0 if everything is fine and with 1 if something fails, and says what.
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
T_FALTA="The %s command is missing. typst is installed from https://github.com/typst/typst; pdffonts, pdfinfo and pdftotext come with poppler-utils."
T_VERSION="%s (the template is checked with Typst %s)"
T_SALIDA="typst compile exited with %s"
T_AVISOS_NO="no warnings"
T_AVISOS_SI="typst warned:"
T_SIN_PDF="No PDF: nothing else can be checked."
T_REPRO_SI="two compilations give the same PDF, byte for byte"
T_REPRO_NO="two compilations give different PDFs"
T_PAGINAS="%s pages, expected %s"
T_TIPOS_SI="the fonts are exactly the expected ones: %s"
T_TIPOS_NO="the fonts are not the expected ones. Expected: %s. In the PDF: %s"
T_INCRUSTADAS_SI="all fonts are embedded"
T_INCRUSTADAS_NO="not embedded: %s"
T_SECCION_SI="%s: present"
T_SECCION_NO="%s: missing (\"%s\" does not appear)"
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

# A fixed date, so that two compilations give the same PDF.
export SOURCE_DATE_EPOCH=1764547200

cd "$(dirname "$0")/.." || exit 1

if [ -t 1 ]; then ROJO=$'\e[31m'; VERDE=$'\e[32m'; FIN=$'\e[0m'; else ROJO=""; VERDE=""; FIN=""; fi
fallos=0
mal()  { echo "${ROJO}${T_MAL}:${FIN} $*"; fallos=$((fallos + 1)); }
bien() { echo "${VERDE}${T_BIEN}:${FIN} $*"; }

for orden in typst pdffonts pdfinfo pdftotext cmp; do
  command -v "$orden" >/dev/null 2>&1 || { printf "$T_FALTA\n" "$orden"; exit 1; }
done
printf "$T_VERSION\n" "$(typst --version)" "$TYPST_PROBADA"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
pdf="$tmp/main.pdf"

# 1. The exit code and the warnings. A warning is a failure.
avisos="$(typst compile "${OPCIONES[@]}" main.typ "$pdf" 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && bien "$(printf "$T_SALIDA" "$rc")" || mal "$(printf "$T_SALIDA" "$rc")"
[ -z "$avisos" ] && bien "$T_AVISOS_NO" || { mal "$T_AVISOS_SI"; echo "$avisos"; }
[ -f "$pdf" ] || { mal "$T_SIN_PDF"; printf "$T_FALLOS\n" "$fallos"; exit 1; }

# 2. Reproducibility: another compilation, the same PDF.
typst compile "${OPCIONES[@]}" main.typ "$tmp/otra.pdf" >/dev/null 2>&1
cmp -s "$pdf" "$tmp/otra.pdf" && bien "$T_REPRO_SI" || mal "$T_REPRO_NO"

# 3. The pages.
paginas="$(pdfinfo "$pdf" 2>/dev/null | awk '/^Pages:/ {print $2}')"
[ "$paginas" = "$PAGINAS" ] && bien "$(printf "$T_PAGINAS" "$paginas" "$PAGINAS")" \
  || mal "$(printf "$T_PAGINAS" "${paginas:-?}" "$PAGINAS")"

# 4. The fonts: exactly the expected ones, and all embedded.
# pdffonts writes to standard error a warning of its own about Typst's PDFs
# ("Suspects object is wrong type"), which is not ours: it is discarded.
vistas="$(pdffonts "$pdf" 2>/dev/null | awk 'NR > 2 {print $1}' \
  | sed -E 's/^[A-Z]{6}\+//; s/-Identity-H$//' | sort -u | tr '\n' ' ')"
esperadas="$(printf '%s\n' "${TIPOGRAFIAS[@]}" | sort -u | tr '\n' ' ')"
[ "$vistas" = "$esperadas" ] && bien "$(printf "$T_TIPOS_SI" "$vistas")" \
  || mal "$(printf "$T_TIPOS_NO" "$esperadas" "$vistas")"
sin_incrustar="$(pdffonts "$pdf" 2>/dev/null | awk 'NR > 2 && $(NF-4) != "yes" {print $1}' | tr '\n' ' ')"
[ -z "$sin_incrustar" ] && bien "$T_INCRUSTADAS_SI" || mal "$(printf "$T_INCRUSTADAS_NO" "$sin_incrustar")"

# 5. The generated sections. The text is put on a single line and the
# hyphenation marks (U+00AD followed by a space) are removed.
texto="$(pdftotext "$pdf" - 2>/dev/null | tr '\n' ' ' | sed 's/\xc2\xad //g' | tr -s ' ')"
for s in "${SECCIONES[@]}"; do
  nombre="${s%%|*}"; patron="${s#*|}"
  grep -q -E "$patron" <<<"$texto" && bien "$(printf "$T_SECCION_SI" "$nombre")" \
    || mal "$(printf "$T_SECCION_NO" "$nombre" "$patron")"
done

echo
if [ "$fallos" -eq 0 ]; then
  echo "${VERDE}${T_TODO_BIEN}${FIN}"; exit 0
else
  echo "${ROJO}$(printf "$T_FALLOS" "$fallos")${FIN}"; exit 1
fi
