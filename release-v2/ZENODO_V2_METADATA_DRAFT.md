# Zenodo v2 metadata draft — not yet published

This file is a review draft. It is not a Zenodo API payload and does not create or publish a record.

## Record lineage

- Existing v1 record: https://zenodo.org/records/23856032
- Existing v1 version DOI: 10.5281/zenodo.23856032
- Concept DOI: 10.5281/zenodo.23856031
- v2 version DOI: not assigned until Zenodo creates and publishes the new version.

**Create v2 from the existing v1 record's New version action. Do not create an unrelated new record. Preserve v1 unchanged and retain the Concept DOI.**

## Proposed metadata

**Title**

The Twelve-Color Case of the Erdős–Gyárfás Balanced-Coloring Conjecture: Lean 4 Formalization and Reproducible Proof Package

**Resource type and license**

Retain the exact v1 upload_type, publication_type, and license unless the author explicitly decides otherwise. Confirm the live v1 values in Zenodo before saving the draft; do not infer a different resource type or license from the manuscript. Earlier repository notes report CC-BY-4.0 for v1, but that value must be checked against the live record before publication.

**Creator**

- Qiankai Tong
- ORCID: https://orcid.org/0009-0000-7558-3296
- No affiliation

Do not add an institutional affiliation, funder, grant, or additional creator.

**Description**

We establish the fixed twelve-color case of the Erdős–Gyárfás balanced-coloring conjecture: every edge-coloring of K145 with twelve colors contains a 13-vertex subset whose induced edges omit at least one color. The fixed-parameter root theorem is formalized in Lean 4. The proof package has passed two clean Linux build validations, including a rebuild from the final source archive. An independent computation recomputed all 1,752 recurrence entries and 144 outer-stop comparisons.

The formalization claim is scoped to the root theorem EG617.eg617_r12; it does not assert that every sentence or alternative argument in the manuscript is formalized. The audited root theorem's transitive axioms are propext, Classical.choice, and Quot.sound. The result concerns r=12 only and does not solve the full conjecture for all r>=3. External human specialist review remains pending.

**Keywords**

- Erdős–Gyárfás conjecture
- balanced edge-coloring
- extremal graph theory
- Ramsey theory
- Lean 4
- formalized mathematics
- reproducible proof

## Exact files to upload to the v2 version

Upload these six files from the successful EG617-r12-Zenodo-v2-candidate artifact:

1. PAPER.pdf
2. EG617_r12_Paper_Source_v2.zip
3. EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip
4. EG617_r12_Audit_Baseline_20261207.zip
5. RELEASE_NOTE_v2.md
6. SHA256SUMS_v2.txt

SHA256SUMS_v2.txt verifies the five primary files above; it intentionally does not hash itself. The optional EG617_r12_Zenodo_v2_bundle.zip is a convenience download containing the same release assets and metadata draft. It is not part of the six-file deposit, to avoid duplicating the files already attached individually.

Before publishing, inspect the Zenodo preview and confirm that the creator, ORCID, empty affiliation, inherited resource type, license, title, and description are correct. Publishing is irreversible at the version level; v1 must remain intact.
