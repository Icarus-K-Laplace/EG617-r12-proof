# The Twelve-Color Case

Author: Qiankai Tong. Entry: main.tex. This is a revision of the complete nine-section manuscript at commit 03ba14ecc2bc34c0ae2e0141dedc953755d02521 in Icarus-K-Laplace/EG617-r12-proof. The checked proof snapshot is 144a197af947420a0ef57d2bfe0866abe2d67d0f.

Use TeX Live 2025 with pdfLaTeX, BibTeX, Latin Modern, microtype, natbib and cleveref. From the extracted directory run:

```sh
sha256sum -c SHA256SUMS
export SOURCE_DATE_EPOCH=1796601600 FORCE_SOURCE_DATE=1
pdflatex -interaction=nonstopmode -halt-on-error main.tex
bibtex main
pdflatex -interaction=nonstopmode -halt-on-error main.tex
pdflatex -interaction=nonstopmode -halt-on-error main.tex
pdflatex -interaction=nonstopmode -halt-on-error main.tex
```

The output is main.pdf. The delivered PDF is a copy of that output. No network, custom fonts or extra bibliography files are needed once the TeX distribution and packages are installed. See CHANGELOG.md and PAPER_LEAN_MAP.md for revisions and theorem correspondence.
