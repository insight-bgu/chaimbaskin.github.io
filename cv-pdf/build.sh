#!/bin/sh
# Typeset the public CV and put it where the website serves it.
#   sh cv-pdf/build.sh        (from the repository root; needs pdflatex)
set -e
cd "$(dirname "$0")"
out="$(mktemp -d)"
pdflatex -interaction=nonstopmode -halt-on-error -output-directory "$out" Chaim_Baskin_CV.tex >/dev/null
pdflatex -interaction=nonstopmode -halt-on-error -output-directory "$out" Chaim_Baskin_CV.tex >/dev/null
cp "$out/Chaim_Baskin_CV.pdf" ../assets/Chaim_Baskin_CV.pdf
rm -rf "$out"
echo "Wrote assets/Chaim_Baskin_CV.pdf"
