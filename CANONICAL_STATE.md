# Canonical state — 2026-12-08

## Fixed-r12 theorem

**STATUS: PROVED** in the frozen integrated proof snapshot, as a conventional informal mathematical proof with finite computational verification and an independent AI-assisted audit.

The theorem is:

> Every 12-edge-coloring of $K_{145}$ has a 13-vertex set whose induced edges omit at least one of the 12 colors.

Equivalently, no 12-coloring makes every 13-set contain all 12 colors.

## Frozen proof and certification

- Integrated proof: `c5f05f5868ed4d1347dc6d16f9d5b5be230ac7e2`
- Independent certification: `09a88cc4fe1e2cf1f3a87475d6484f681910b23e`
- Independent certification verdict: `CERTIFICATION = PASS`
- Q30 independent adversarial report: `a0f922ad09af99575bae581864b673aa4d41f00d`

Read `PUBLICATION/PROOF_STATUS.md` and `PUBLICATION/WORKSTREAM_INDEX.md` for exact domains, caveats and branch map.

## Canonical proof chain

1. Original $K_{145}$ coloring reduction and exact extraction ledger.
2. Contextual $R(4,49)$ impossibility in the original full-color setting.
3. Lower-order graph bounds and the 47-point low-edge/equality obstruction, yielding the 287-edge floor.
4. The 48-point 310-edge floor and h12 terminal exclusion.
5. The 61-point h13 repivot/charge argument and COVER terminal inequalities.
6. The 1,752-node recurrence replay and all 144 outer-stop comparisons.
7. Elimination of the unique T61 residual and contradiction to the assumed coloring.

The complete proof is in the pinned integration branch, not reconstructed by reading the historical local workstreams in isolation.

## Lean 4 formalization update — 2026-12-07

The fixed-r12 root theorem is now formalized in Lean 4. The audited theorem is EG617.eg617_r12 at proof-source commit 144a197af947420a0ef57d2bfe0866abe2d67d0f. The root theorem's audited transitive axioms are propext, Classical.choice, and Quot.sound. Two clean Linux validations cover a fixed source export and the final ZIP; an independent replay recomputed all 1,752 recurrence entries and 144 outer-stop comparisons. See audit-final/FINAL_AUDIT.md at delivery commit 81ca1023751a3961f2abf69d100e4b7d03162522.

## Certification boundary

The earlier independent audit is AI-assisted and informal. It includes analytic derivations, finite replay, provenance checks and a 58-obligation matrix. It is not itself a proof-assistant certificate or external human peer review. The separate Lean formalization certifies the fixed-r12 root theorem only; the full manuscript is not claimed to be line-by-line formalized. Journal peer review and acceptance remain pending.

## Open items outside the fixed-r12 theorem

- Abstract uncolored high-energy $R(4,49)$ layers E333–E340 remain outside the scope of this theorem and are not claimed solved.
- The general Erdős–Gyárfás conjecture for all $r$ remains open.
- Full manuscript line-by-line formalization is not claimed; the fixed-r12 Lean root theorem is formalized and audited.
- External human specialist review and journal peer review remain future work.
- Zenodo v1 was published on 2026-11-01 (version DOI 10.5281/zenodo.23856032); v2 is being prepared but is not yet published. No arXiv identifier or journal acceptance is claimed.

## Repository state

The repository is Public. The final independent Lean/audit delivery is preserved at commit 81ca1023751a3961f2abf69d100e4b7d03162522 on workstream/r12-final-independent-audit-144a197a-20261207. The v2 publication-preparation work is isolated on workstream/r12-v2-release-prep-20261208 and PR #3; it has not been merged or published to Zenodo. Historical branches remain preserved for provenance.
