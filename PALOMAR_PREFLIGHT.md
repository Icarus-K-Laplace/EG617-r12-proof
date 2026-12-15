# EG617 r=12: Palomar preparation (not submitted; not verified)

This isolated branch starts at archived proof revision `144a197af947420a0ef57d2bfe0866abe2d67d0f`. It does not modify the original Lean proof declarations or original default build target.

## Mathematical claim
Every edge-coloring of K_145 with 12 colors has a 13-vertex subset whose induced edges omit at least one color. This is only P(12), not the uniform cutoff or full conjecture. The independent-facing Challenge spells out the finite vertex, color and unordered-edge types. The Solution candidate invokes the existing equivalence and root theorem. Challenge contains a deliberate statement-only sorry; the Solution must have no admitted proof. Neither the new wrapper nor Comparator has been executed.

## Evidence and credit
- Author: Qiankai Tong, ORCID 0009-0000-7558-3296.
- Integrated informal proof snapshot: c5f05f5868ed4d1347dc6d16f9d5b5be230ac7e2 (commit dated 2026-10-31).
- Root reproduction: d991fbee1bd1541263111f26b3c87ec41e3c45b4, ROOT_REPRODUCTION.md.
- Historical v1 DOI reported by the repository: https://doi.org/10.5281/zenodo.23856032. Repository release preparation documents state 2026-11-01; direct DOI metadata and the deposited v1 files still require independent retrieval and review. Do not equate dates of Git commits with publication dates or assert v1 proof correctness from the date alone.
- Acknowledge the separately published 2026-11-25 Sneiderman–Astra fixed-case claim: https://github.com/Robby955/erdos-617-fixed-cases/releases/tag/cutoff-2026-11-25-v3. No allegation of copying and no priority verdict.
- AI assistance in mathematical exploration, implementation, checking and writing. Human specialist review pending. Existing project-run builds are not Palomar certification.

## Preflight gates
1. Freeze a clean distribution containing the complete audited proof source and its pinned dependency manifest; do not rely on the older historical sources elsewhere in this multi-workstream repository.
2. Run the existing root build and axiom audit, then compile PalomarChallenge and PalomarSolution separately. Run the current Palomar-supported Comparator workflow against comparator.json. Verify exact statement equality and allowed axiom closure; preserve actual logs and artifact hashes.
3. Confirm repository-wide module headers, file-length limits, canonical dependency pin and required project structure against https://palomar-registry.org/how-to-submit. Historical workstreams may not satisfy these requirements. Do not claim compatibility from the wrapper alone.
4. Confirm the author's licensing choice and valid source provenance before any license is added. Prepare formalization.yaml with actual automation details, authorship, source relationships, fixed-case scope, no claim of novelty review, and explicit credit for other work. No invented licence, cost, review or ORCID authentication.
5. The author must review the public claim, provenance and consent/authentication step. Submit only an immutable commit that passes preflight through https://submit.palomar-registry.org/. A successful submission is not registration until confirmed by the registry.

The current state is PREPARATION ONLY. No Palomar registration or third-party verification has been obtained.
