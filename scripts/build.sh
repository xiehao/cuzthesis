#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

OUT_DIR="cache"
PREVIEW=0
NO_BIB=0
TEX_FILE=""
usage() {
  cat <<'USAGE'
Usage: scripts/build.sh [options] <main.tex>

Options:
  --outdir DIR   Output directory (default: cache)
  --preview      Open the generated PDF after a successful build
  --no-bib       Disable BibTeX (use only for documents without citations)
  -h, --help     Show this help

The script builds with XeLaTeX through latexmk. BibTeX is enabled by default.
USAGE
}
while (($#)); do
  case "$1" in
    --outdir) (($# >= 2)) || { echo "Missing value for --outdir" >&2; exit 2; }; OUT_DIR="$2"; shift 2 ;;
    --preview) PREVIEW=1; shift ;;
    --no-bib) NO_BIB=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) [[ -z "$TEX_FILE" ]] || { echo "Only one TeX entry file may be specified." >&2; exit 2; }; TEX_FILE="$1"; shift ;;
  esac
done
[[ -n "$TEX_FILE" ]] || { usage >&2; exit 2; }
[[ -f "$TEX_FILE" ]] || { echo "Entry file not found: $TEX_FILE" >&2; exit 2; }
command -v latexmk >/dev/null 2>&1 || { echo "Error: latexmk is required (install TeX Live latexmk)." >&2; exit 127; }
command -v xelatex >/dev/null 2>&1 || { echo "Error: xelatex is required." >&2; exit 127; }
if ((NO_BIB == 0)); then
  command -v bibtex >/dev/null 2>&1 || { echo "Error: BibTeX is required. Install the TeX Live BibTeX package, or use --no-bib only when the document has no citations/bibliography." >&2; exit 127; }
else
  echo "Notice: --no-bib disables BibTeX; unresolved citations will make the build fail."

fi

mkdir -p "$OUT_DIR"
export TEXINPUTS=".:./src//:./styles//:${TEXINPUTS:-}"
export BIBINPUTS="./bibliography//:${BIBINPUTS:-}"
export BSTINPUTS="./bibliography//:${BSTINPUTS:-}"

args=(-xelatex -interaction=nonstopmode -file-line-error -synctex=1 -outdir="$OUT_DIR")
if ((NO_BIB)); then args+=(-bibtex-); else args+=(-bibtex); fi
latexmk "${args[@]}" "$TEX_FILE"

if ((NO_BIB)); then
  LOG_PATH="$OUT_DIR/$(basename "${TEX_FILE%.tex}").log"
  if [[ -f "$LOG_PATH" ]] && grep -Eqi 'Citation .* undefined|There were undefined citations' "$LOG_PATH"; then
    echo "Error: unresolved citations remain while --no-bib is active." >&2
    exit 1
  fi
fi

PDF_PATH="$OUT_DIR/$(basename "${TEX_FILE%.tex}").pdf"
[[ -s "$PDF_PATH" ]] || { echo "Build finished without producing $PDF_PATH" >&2; exit 1; }
echo "Build successful: $PDF_PATH"
if ((PREVIEW)); then
  if command -v xdg-open >/dev/null 2>&1; then xdg-open "$PDF_PATH" >/dev/null 2>&1 &
  elif command -v open >/dev/null 2>&1; then open "$PDF_PATH"
  else echo "No PDF viewer found; open $PDF_PATH manually." >&2
  fi
fi
