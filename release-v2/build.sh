#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$ROOT/.." && pwd)"
PAPER="$ROOT/paper"
AUDIT="$REPO/audit-final"
DIST="$ROOT/dist"
WORK="$ROOT/.build-work"

rm -rf "$DIST" "$WORK"
mkdir -p "$DIST" "$WORK/source" "$WORK/bundle/audit-baseline"

cp -a "$PAPER/." "$WORK/source/"
cd "$WORK/source"

export SOURCE_DATE_EPOCH=1796601600
export FORCE_SOURCE_DATE=1
find . -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +

pdflatex -interaction=nonstopmode -halt-on-error main.tex
bibtex main
pdflatex -interaction=nonstopmode -halt-on-error main.tex
pdflatex -interaction=nonstopmode -halt-on-error main.tex
pdflatex -interaction=nonstopmode -halt-on-error main.tex

test -s main.pdf
if command -v pdfinfo >/dev/null 2>&1; then
  pages="$(pdfinfo main.pdf | awk '/^Pages:/ {print $2}')"
  test "$pages" -ge 38
  test "$pages" -le 39
  author="$(pdfinfo main.pdf | sed -n 's/^Author:[[:space:]]*//p' | head -1)"
  test "$author" = "Qiankai Tong"
fi
if command -v pdftotext >/dev/null 2>&1; then
  pdftotext main.pdf "$WORK/paper.txt"
  grep -q 'Qiankai Tong' "$WORK/paper.txt"
  grep -q '0009-0000-7558-3296' "$WORK/paper.txt"
  ! grep -qi 'Affiliation and contact details to be finalized' "$WORK/paper.txt"
  ! grep -qi 'Peiking University' "$WORK/paper.txt"
fi
! grep -E 'LaTeX Warning: Reference .* undefined|Citation .* undefined|There were undefined references|There were multiply-defined labels|Overfull \\\\hbox' main.log

cp main.pdf "$DIST/PAPER.pdf"

# Produce a clean, checksummed source archive without build by-products.
rm -f main.aux main.bbl main.blg main.fdb_latexmk main.fls main.log main.out main.toc main.pdf
find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
find . -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
find . -type f -print | LC_ALL=C sort | zip -X -q "$DIST/EG617_r12_Paper_Source_v2.zip" -@

# Include the exact audited Lean archive and preserve the complete 7 Dec audit baseline.
cp "$AUDIT/EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip" "$DIST/"
cp -a "$AUDIT/." "$WORK/bundle/audit-baseline/"
cp "$DIST/PAPER.pdf" "$WORK/bundle/PAPER.pdf"
cp "$DIST/EG617_r12_Paper_Source_v2.zip" "$WORK/bundle/"
cp "$DIST/EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip" "$WORK/bundle/"
cp "$ROOT/ZENODO_V2_METADATA_DRAFT.md" "$WORK/bundle/"

cat > "$WORK/bundle/RELEASE_NOTE_v2.md" <<'EOF'
# EG617-r12 Zenodo v2 candidate

Author: Qiankai Tong. ORCID: 0009-0000-7558-3296. No institutional affiliation is listed.

This candidate updates the manuscript author metadata and rebuilds the PDF and paper-source archive. The fixed-r12 Lean root theorem and its audited Lean ZIP are unchanged. The complete 7 December audit baseline is preserved under audit-baseline/; its historical PAPER.pdf checksum refers to that baseline PDF, not the corrected v2 PDF.

The result is the fixed r=12 case only. The Lean formalization scope is the root theorem, not every sentence in the manuscript. External human specialist review remains pending. This candidate has not been published to Zenodo.
EOF

(
  cd "$WORK/bundle"
  find . -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
  find . -type f ! -name SHA256SUMS_v2.txt -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS_v2.txt
  find . -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
  find . -type f -print | LC_ALL=C sort | zip -X -q "$DIST/EG617_r12_Zenodo_v2_bundle.zip" -@
)

(
  cd "$DIST"
  sha256sum PAPER.pdf EG617_r12_Paper_Source_v2.zip EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip EG617_r12_Zenodo_v2_bundle.zip > SHA256SUMS_v2.txt
)
find "$DIST" -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +

echo "EG617_V2_BUILD_PASS"
cat "$DIST/SHA256SUMS_v2.txt"
