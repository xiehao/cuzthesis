#!/usr/bin/env bash
# Compatibility wrapper. New projects should call scripts/build.sh directly.
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"
if (($# == 1)); then
  exec "$ROOT_DIR/scripts/build.sh" --preview "$1"
elif (($# == 2)); then
  mode="${1#-}"
  engine="${mode:0:1}"
  bibliography="${mode:1:1}"
  [[ "$engine" == "x" ]] || { echo "The compatibility wrapper now supports XeLaTeX only; use scripts/build.sh." >&2; exit 2; }
  if [[ "$bibliography" == "a" ]]; then
    exec "$ROOT_DIR/scripts/build.sh" --preview "$2"
  elif [[ -z "$bibliography" ]]; then
    exec "$ROOT_DIR/scripts/build.sh" --no-bib --preview "$2"
  else
    echo "The compatibility wrapper supports BibTeX ('a') or no bibliography only." >&2
    exit 2
  fi
else
  echo "Usage: scripts/run.sh [-xa| -x] <main.tex>" >&2
  echo "Prefer scripts/build.sh [--preview] <main.tex>." >&2
  exit 2
fi
