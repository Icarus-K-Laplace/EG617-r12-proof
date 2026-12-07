# EG617-r12 — v2 release candidate

**Status: preparation branch; no v2 Zenodo record or GitHub Release has been published.**

This directory stages a corrected publication package based on the audited proof delivery. The Zenodo v1 record remains unchanged.

## Author metadata

- **Author:** Qiankai Tong
- **ORCID:** [0009-0000-7558-3296](https://orcid.org/0009-0000-7558-3296)
- **Affiliation:** none listed

This is the author's confirmed metadata. No institution, laboratory, employer, funding source, email address, or corresponding-author detail is inferred.

## Mathematical scope

The result is the fixed \(r=12\) case only: every 12-edge-coloring of \(K_{145}\) has a 13-vertex subset whose induced edges omit at least one color. The full conjecture for all \(r\geq3\) is not claimed solved.

The Lean package formalizes the root theorem **EG617.eg617_r12**; the manuscript is not claimed to be line-by-line formalized. The audited transitive axiom set is **propext**, **Classical.choice**, and **Quot.sound**. The final audit reports two clean Linux builds and an independent recomputation of 1,752 recurrence entries and 144 outer-stop comparisons.

External human specialist review remains pending. No journal acceptance is claimed.

## Build

Run:

    bash release-v2/build.sh

The build creates **release-v2/dist/** with:

- **PAPER.pdf** — regenerated v2 manuscript with the confirmed author/ORCID line and no affiliation;
- **EG617_r12_Paper_Source_v2.zip** — complete paper source and a generated internal SHA-256 manifest;
- **EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip** — the exact audited Lean archive;
- **EG617_r12_Audit_Baseline_20261207.zip** — immutable 7 December audit snapshot, including its original PDF and evidence;
- **RELEASE_NOTE_v2.md** and **SHA256SUMS_v2.txt**.

The original 7 December audit snapshot is preserved as a baseline. Its **PAPER.pdf** checksum refers to that baseline PDF, not the corrected v2 PDF. The v2 PDF has its own hash in **SHA256SUMS_v2.txt**.

The GitHub Actions workflow runs this build in a pinned TeX Live 2025 container and uploads the output as **EG617-r12-Zenodo-v2-candidate**. The workflow artifact is a build candidate, not a Zenodo publication.

## Zenodo version lineage

- v1 version DOI: [10.5281/zenodo.23856032](https://zenodo.org/records/23856032), published 1 November 2026.
- Concept DOI: [10.5281/zenodo.23856031](https://doi.org/10.5281/zenodo.23856031).
- v2 DOI: not assigned; v2 is not yet published.

See **ZENODO_V2_METADATA_DRAFT.md** for the proposed metadata and [PUBLICATION/ZENODO_V2_UPLOAD.md](../PUBLICATION/ZENODO_V2_UPLOAD.md) for the guarded draft-upload procedure. The helper never publishes; final publication remains an explicit Zenodo UI action after preview review. Preserve v1 unchanged and create a new version only after the user approves the exact built files and metadata.
