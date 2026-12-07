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
test -s "$AUDIT/FINAL_AUDIT.md"
test -s "$AUDIT/SHA256SUMS"
test -s "$AUDIT/EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip"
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
rm -f main.aux main.bbl main.blg main.fdb_latexmk main.fls main.log main.out main.toc main.pdf
find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
find . -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
find . -type f -print | LC_ALL=C sort | zip -X -q "$DIST/EG617_r12_Paper_Source_v2.zip" -@
cp -a "$AUDIT/." "$WORK/bundle/audit-baseline/"
cp "$AUDIT/EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip" "$DIST/"
(
  cd "$WORK/bundle"
  find audit-baseline -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
  find audit-baseline -type f -print | LC_ALL=C sort | zip -X -q "$DIST/EG617_r12_Audit_Baseline_20261207.zip" -@
)
cp "$DIST/EG617_r12_Audit_Baseline_20261207.zip" "$WORK/bundle/"
cp "$DIST/PAPER.pdf" "$WORK/bundle/"
cp "$DIST/EG617_r12_Paper_Source_v2.zip" "$WORK/bundle/"
cp "$DIST/EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip" "$WORK/bundle/"
rm -rf "$WORK/bundle/audit-baseline"
cat > "$WORK/bundle/RELEASE_NOTE_v2.md" <<'EOF'
# EG617-r12 Zenodo v2 candidate

Author: Qiankai Tong. ORCID: 0009-0000-7558-3296. No institutional affiliation is listed.

This v2 candidate updates the manuscript author metadata and rebuilds the PDF and paper-source archive. The fixed-r12 Lean root theorem and its audited Lean ZIP are unchanged. The standalone audit-baseline archive preserves the complete 7 December independent-audit delivery, including its historical PDF and evidence; its historical PAPER.pdf checksum refers to that baseline PDF, not the corrected v2 PDF.

The result is the fixed r=12 case only. The Lean formalization scope is the root theorem, not every sentence in the manuscript. External human specialist review remains pending. This candidate has not been published to Zenodo.
EOF
cp "$WORK/bundle/RELEASE_NOTE_v2.md" "$DIST/"
cp "$ROOT/ZENODO_V2_METADATA_DRAFT.md" "$WORK/bundle/"
cp "$REPO/PUBLICATION/ZENODO_V2_UPLOAD.md" "$WORK/bundle/"
cp "$REPO/PUBLICATION/zenodo_v2_upload_draft.py" "$WORK/bundle/"
(
  cd "$DIST"
  sha256sum PAPER.pdf EG617_r12_Paper_Source_v2.zip EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip EG617_r12_Audit_Baseline_20261207.zip RELEASE_NOTE_v2.md > SHA256SUMS_v2.txt
)
cp "$DIST/SHA256SUMS_v2.txt" "$WORK/bundle/"
(
  cd "$WORK/bundle"
  find . -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
  find . -type f -print | LC_ALL=C sort | zip -X -q "$DIST/EG617_r12_Zenodo_v2_bundle.zip" -@
)
find "$DIST" -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
echo "EG617_V2_BUILD_PASS"
echo "Zenodo upload files: PAPER.pdf, EG617_r12_Paper_Source_v2.zip, EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip, EG617_r12_Audit_Baseline_20261207.zip, RELEASE_NOTE_v2.md, SHA256SUMS_v2.txt"
cat "$DIST/SHA256SUMS_v2.txt"
