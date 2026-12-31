#!/usr/bin/env bash

# Builds the résumé into public/. With --local, also inputs the untracked
# resume/local/header.tex and writes to resume/local/ instead of public/.

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
output="public/kacem-mathlouthi-resume.pdf"
source='\input{main.tex}'

if [[ "${1:-}" == "--local" ]]; then
  output="resume/local/kacem-mathlouthi-resume.pdf"
  source='\def\localbuild{}\input{main.tex}'
fi

resume_build_dir="$(mktemp -d)"

cleanup() {
  rm -rf -- "$resume_build_dir"
}
trap cleanup EXIT

cd "$repo_root/resume"

for _ in 1 2 3; do
  pdflatex \
    -interaction=nonstopmode \
    -halt-on-error \
    -jobname=main \
    -output-directory="$resume_build_dir" \
    "$source"
done

install -m 0644 "$resume_build_dir/main.pdf" "$repo_root/$output"

echo "Updated $output"
