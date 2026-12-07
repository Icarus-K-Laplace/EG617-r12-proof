# EG617-R12 — The Twelve-Color Case of Erdős Problem 617

> **Status: the fixed \(r=12\) theorem is proved in the pinned mathematical argument and the root theorem is formalized in Lean 4.** The final independent build and archive audit passed. External human specialist review remains pending.

## Main theorem

There is no edge-coloring
\[
c:E(K_{145})\longrightarrow\{1,2,\ldots,12\}
\]
such that every 13-vertex subset of \(K_{145}\) contains an edge of every one of the 12 colors.

Equivalently, every 12-edge-coloring of \(K_{145}\) has a 13-vertex subset whose induced edges omit at least one color.

This establishes the fixed \(r=12\) case of the Erdős–Gyárfás balanced-coloring conjecture. **It does not solve the conjecture for all \(r\geq3\).**

## Current verified proof package

The final audit snapshot is pinned at commit [81ca1023751a3961f2abf69d100e4b7d03162522](https://github.com/Icarus-K-Laplace/EG617-r12-proof/tree/81ca1023751a3961f2abf69d100e4b7d03162522).

- Lean root theorem: **EG617.eg617_r12**.
- The root theorem has no additional hypotheses; the original positive formulation is checked separately through the equivalence recorded in the audit.
- The audited transitive axioms are exactly **propext**, **Classical.choice**, and **Quot.sound**.
- Two clean Linux validations cover the fixed source export and the final Lean ZIP; the final ZIP was extracted and rebuilt independently.
- An independent Python replay recomputed all 1,752 recurrence entries and 144 outer-stop comparisons with zero discrepancies.
- The 7 December audit manuscript was 38 pages. The v2 preparation branch corrects the author line and rebuilds the manuscript; its new PDF is a release candidate until its build workflow passes.

### Start here

1. [V2 release-preparation notes](release-v2/README.md)
2. [Zenodo v2 upload and draft-verification procedure](PUBLICATION/ZENODO_V2_UPLOAD.md)
2. [Final independent audit report](audit-final/FINAL_AUDIT.md)
3. [Paper-to-Lean correspondence map](audit-final/PAPER_LEAN_MAP.md)
4. [Reproducible Lean source ZIP](audit-final/EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip)
5. [Audit evidence and checksums](audit-final/SHA256SUMS)
6. [Exact proof source commit](https://github.com/Icarus-K-Laplace/EG617-r12-proof/tree/144a197af947420a0ef57d2bfe0866abe2d67d0f)

## Formalization scope and trust boundary

The Lean 4 package formalizes the fixed-\(r=12\) root theorem. It does **not** mean that every sentence, alternative argument, or expository claim in the 38-page manuscript has been formalized. The audit records the correspondence and marks declarations outside the root-only dependency closure.

The proof uses the Lean kernel and pinned Mathlib dependencies; the recorded clean builds use the locked Mathlib precompiled cache. See the final audit for the precise environment and trust boundary.

## Publication and version history

- Zenodo initial record (v1, 1 November 2026): [10.5281/zenodo.23856032](https://zenodo.org/records/23856032).
- Zenodo Concept DOI: [10.5281/zenodo.23856031](https://doi.org/10.5281/zenodo.23856031).
- The v1 record predates the final Lean audit. A corrected v2 candidate is being prepared; **v2 has not yet been published**. Cite a version DOI for a fixed release and use the Concept DOI for the evolving project.

## Author

Qiankai Tong — [ORCID 0009-0000-7558-3296](https://orcid.org/0009-0000-7558-3296).

No institutional affiliation is listed.

## What is not claimed

- The full conjecture for all \(r\geq3\) is not solved.
- The abstract uncolored high-energy \(R(4,49)\) problem is not claimed solved.
- The Lean root theorem audit does not certify every manuscript sentence or every alternative proof route.
- The automated/AI-assisted audit is not external human peer review.
- No journal acceptance or external specialist endorsement is claimed.

AI systems assisted with mathematical exploration, proof development, computational implementation, auditing, and manuscript preparation. AI systems are not authors. The human author remains responsible for the mathematics, attribution, reproducibility, and submitted text.
