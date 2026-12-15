# EG617 r=12 — Palomar certification source snapshot

**Author:** Qiankai Tong ([ORCID 0009-0000-7558-3296](https://orcid.org/0009-0000-7558-3296)).

**Status:** submission candidate; not yet registered or independently certified by Palomar. The original fixed-case theorem was reported kernel-checked in December 2026.

## Exact theorem

For every colouring of the unordered distinct edges of the complete graph on 145 vertices with 12 colours, a 13-vertex subset exists whose induced edges omit at least one colour. This is the fixed twelve-colour case of Erdős Problem #617. No result for all r, improved uniform cutoff, first-publication priority, or peer-reviewed acceptance is claimed.

The separate statement surface is `PalomarChallenge.lean`, and `PalomarSolution.lean` invokes the existing premise-free root `EG617.eg617_r12` through the proved missing-colour equivalence. The Challenge contains its deliberate statement-only sorry. It is not imported by the Solution. The historical project reports transitive axioms propext, Classical.choice and Quot.sound; a project-run Comparator check has now passed on the fixed source revision e99d8535dadf847ec9e78f897619726216870a61. Palomar official verification remains required.

The preserved Lean source and dependency manifest were taken from commit ffce42457e7042ad4496809b635b5833e911fee0, with original proof baseline 144a197af947420a0ef57d2bfe0866abe2d67d0f. No original mathematical declarations were edited in preparing this snapshot. See the [original root audit](https://github.com/Icarus-K-Laplace/EG617-r12-proof/blob/d991fbee1bd1541263111f26b3c87ec41e3c45b4/r12_master/workstreams/r12-lean-short-recurrence-20261207/ROOT_REPRODUCTION.md). The [earlier manuscript DOI](https://doi.org/10.5281/zenodo.23856032) has a public landing page displaying 1 November 2026 (v1), describing a preliminary proof architecture. The [v2 landing page](https://zenodo.org/records/23936346) displays 4 November 2026 but describes a Lean audit from December; this discrepancy means the displayed publication field must not be interpreted as the time of upload or release of the final proof. Deposited bytes have not yet been independently audited. The [Sneiderman–Astra fixed-case proof](https://github.com/Robby955/erdos-617-fixed-cases/releases/tag/cutoff-2026-11-25-v3) is acknowledged as separate work.

## Reproduction

Use the exact Lean toolchain and Lake manifest in this root. Build the original library and Solution separately. The isolated CI uses the toolchain's bundled Comparator with NanoDa and con-ron. A passing project-run workflow is not Palomar's own verification. Formal submission: https://submit.palomar-registry.org/.

## Licensing and provenance

Apache-2.0 applies only to the material prepared for certification in this clean repository snapshot, as authorized by Qiankai Tong. It does not apply retroactively to the repository's historical research branches, other manuscripts, cited works, or third-party dependencies, which retain their respective terms. No publication or author endorsement beyond the stated scope is implied.

The legacy `EG617/Audit/` diagnostic modules are retained in the historical preflight branch but deliberately excluded from this root snapshot: they are not intended as dependencies of the mathematical proof, and one uses legacy imports incompatible with Palomar. The certification CI explicitly checks that no retained source imports that directory before running Comparator. This cleanup does not edit the proof modules.

## Three-kernel replay receipt

[GitHub Actions run 49657650745, job 152947369580](https://github.com/Icarus-K-Laplace/EG617-r12-proof/actions/runs/49657650745/job/152947369580), exact commit `e99d8535dadf847ec9e78f897619726216870a61`: SOURCE_LAYOUT_PASS 81; Challenge build (778 jobs); Solution build (1400 jobs); con-ron accepted 15,156 declarations; NanoDa accepted; Lean default kernel accepted; final message: Your solution is okay! The preceding historical diagnostic run 49656781492 failed because its lexical scanner included the intentionally admitted Challenge; it is not used as evidence of success. The separate clean Comparator workflow is the evidence. Neither run constitutes official Palomar registry review.
