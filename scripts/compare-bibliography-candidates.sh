#!/usr/bin/env bash
# Build the two GB/T 7714-2025 candidate fixtures in isolated output files.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
OUT="cache/phase8-3-candidate-comparison"
mkdir -p "$OUT"

scripts/check-bibliography-env.sh

build_one() {
  local tex="$1"
  echo "==> Building ${tex}"
  latexmk -xelatex -interaction=nonstopmode -halt-on-error \
    -outdir="$OUT" "$tex"
}

build_one tests/bibliography-bibtex-2025-superscript.tex
build_one tests/bibliography-gb7714-2025-superscript.tex

if command -v pdftotext >/dev/null 2>&1; then
  for name in bibliography-bibtex-2025-superscript bibliography-gb7714-2025-superscript; do
    pdftotext -layout "$OUT/$name.pdf" "$OUT/$name.txt"
  done
fi

echo "Candidate builds completed. Compare PDFs and extracted text under $OUT."
