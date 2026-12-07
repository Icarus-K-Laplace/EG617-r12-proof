# Open frontiers — current status as of 2026-12-08

## Fixed $r=12$, original $K_{145}$ theorem

**No load-bearing mathematical obligation remains open in the pinned integrated proof chain.**

- Integrated proof commit: `c5f05f5868ed4d1347dc6d16f9d5b5be230ac7e2`.
- Independent certification commit: `09a88cc4fe1e2cf1f3a87475d6484f681910b23e`.
- Certification verdict: `PASS`, for the exact pinned proof snapshot.

The fixed-r12 root theorem is now formalized in Lean 4 at proof-source commit 144a197af947420a0ef57d2bfe0866abe2d67d0f. The final independent audit records the transitive axioms and two clean Linux validations. External human specialist review remains pending; the full manuscript is not claimed to be line-by-line formalized.

## Open questions outside the fixed-r12 dependency path

1. **General Erdős–Gyárfás conjecture:** cases for general $r$ remain open.
2. **Abstract uncolored high-energy $R(4,49)$:** layers E333–E340 are not claimed empty by this proof. They are not needed because the original full-color setting rules out a contextual $R(4,49)$ earlier.
3. **Full manuscript formalization:** not claimed; the fixed-r12 Lean root theorem is formalized and audited.
4. **External human specialist review:** not complete.
5. **Journal peer review and acceptance:** not yet submitted/obtained.
6. **Zenodo versioning:** v1 is published at 10.5281/zenodo.23856032; v2 is not yet published. No arXiv identifier has been assigned.

## Publication and release tasks

- Review the v2 manuscript PDF, bibliography, and reproducible build artifact produced by PR #3.
- Verify every external theorem and bibliographic attribution before arXiv/journal submission.
- Author metadata is confirmed as Qiankai Tong, ORCID 0009-0000-7558-3296, with no institutional affiliation.
- Complete full-history secret, privacy, contributor-consent, and licensing checks; the repository is already public, so this is a current remediation/release gate, not a future visibility step.
- Review PR #3; do not merge until the exact build artifact and public metadata are approved.
- Publish Zenodo v2 and a versioned GitHub Release only after explicit approval of the exact package.

Historical E407/E408, Q32/Q33, support-promotion and general-r workstreams remain preserved as provenance. Their historical OPEN/CLOSED labels do not override the pinned final proof dependency graph.
