#!/bin/sh
# Typeset the public CV and put it where the website serves it.
#   sh cv-pdf/build.sh        (from the repository root; needs pdflatex from TeX Live 2023 or later)
set -e
cd "$(dirname "$0")"
out="$(mktemp -d)"
# three passes: the tags that make the PDF readable by screen readers need them to settle
for pass in 1 2 3; do
  pdflatex -interaction=nonstopmode -halt-on-error -output-directory "$out" Chaim_Baskin_CV.tex >/dev/null
done
cp "$out/Chaim_Baskin_CV.pdf" ../assets/Chaim_Baskin_CV.pdf
rm -rf "$out"
echo "Wrote assets/Chaim_Baskin_CV.pdf"
