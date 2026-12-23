#!/usr/bin/env bash
# Diagnose whether the GB/T 7714-2025 candidate comparison can run here.
set -u

fail=0
check_bin() {
  local name="$1"
  if command -v "$name" >/dev/null 2>&1; then
    printf '[OK] %-12s %s\n' "$name" "$(command -v "$name")"
  else
    printf '[MISSING] %s\n' "$name"
    fail=1
  fi
}
check_tex_file() {
  local name="$1"
  local path
  path="$(kpsewhich "$name" 2>/dev/null || true)"
  if [[ -n "$path" ]]; then
    printf '[OK] %-34s %s\n' "$name" "$path"
  else
    printf '[MISSING] %s\n' "$name"
    fail=1
  fi
}

for bin in xelatex latexmk biber kpsewhich; do check_bin "$bin"; done
if command -v bibtex >/dev/null 2>&1; then
  printf '[OK] %-12s %s\n' "bibtex" "$(command -v bibtex)"
elif [[ -x /usr/bin/bibtex.original ]]; then
  printf '[WARN] bibtex is not on PATH; usable fallback: /usr/bin/bibtex.original\n'
else
  printf '[MISSING] bibtex (and no /usr/bin/bibtex.original fallback)\n'
  fail=1
fi
printf '\nTeX package resolution:\n'
for f in gbt7714.sty gbt7714-2025-numeric.bst gb7714-2025.bbx gb7714-2025.cbx; do
  check_tex_file "$f"
done
printf '\nDetected package versions:\n'
if command -v kpsewhich >/dev/null 2>&1; then
  sty="$(kpsewhich gbt7714.sty 2>/dev/null || true)"
  [[ -n "$sty" ]] && grep -m1 -E 'ProvidesExplPackage|ProvidesPackage' "$sty" || true
  bbx="$(kpsewhich gb7714-2025.bbx 2>/dev/null || true)"
  [[ -n "$bbx" ]] && grep -m1 -E 'ProvidesFile|versionofgbtstyle' "$bbx" || true
fi

if (( fail )); then
  printf '\nEnvironment is not ready for the dedicated-style comparison.\n' >&2
  exit 2
fi
printf '\nEnvironment preflight passed.\n'
