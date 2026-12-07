# Reproducibility and verification

## A. Lean 4 root theorem — audited release package

The final audited delivery is pinned at commit **81ca1023751a3961f2abf69d100e4b7d03162522**; the Lean proof source is pinned at **144a197af947420a0ef57d2bfe0866abe2d67d0f**.

Download the exact archive:

**audit-final/EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip**

Verify its SHA-256 before extraction:

    cd audit-final
    sha256sum -c EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip.sha256
    mkdir -p /tmp/eg617-r12-lean
    unzip EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip -d /tmp/eg617-r12-lean
    cd /tmp/eg617-r12-lean
    bash verify.sh

The audited environment used Lean 4.35.0, compiler commit **eb6cafb7290e8bd5f2937522d8d804f58f02bafc**, and Mathlib commit **56a005855ea17e0b0958f73ec801ae140b0a1679**. The archive contains its own verification entry point and dependency lock.

The root theorem is **EG617.eg617_r12**. The audited transitive axioms are exactly **propext**, **Classical.choice**, and **Quot.sound**.

The final audit records two clean Linux validations: one from a fixed source export and one after extracting the final ZIP into a new temporary directory. It independently recomputes all 1,752 recurrence entries and 144 outer-stop comparisons.

## B. Paper source and v2 build

The v2 manuscript source is in **release-v2/paper/**. It differs from the 7 December audited manuscript only in publication metadata (author name and ORCID; no affiliation is listed). The mathematical text, references, sections, and paper-to-Lean map are copied from the audited source snapshot.

Build with TeX Live 2025:

    bash release-v2/build.sh

The script creates **release-v2/dist/** with the rebuilt PDF, paper source ZIP, Lean proof archive, audit baseline archive, release note, and SHA-256 manifest. The corresponding GitHub Actions workflow runs this build in a pinned TeX Live 2025 container and uploads the candidate bundle as a workflow artifact.

A successful manuscript build verifies document generation and metadata only; it does not certify the mathematics, replace the Lean proof, or constitute external peer review.

## C. Historical informal-proof replay

The earlier independent certification package can be replayed separately. It records Python 3.12.14 and the standard library only.

From a full repository clone, after fetching the certification branch:

    git fetch origin workstream/r12-final-certification-chat-20261031
    git checkout 09a88cc4fe1e2cf1f3a87475d6484f681910b23e
    python -B r12_master/workstreams/r12-final-certification-chat-20261031/INDEPENDENT_REPLAY.py

The script recomputes its finite tables and checks the recorded certificates. It records the finite arrays, all 1,752 recurrence entries and all 144 outer stops. Runtime/environment fields may vary; compare mathematical arrays and state keys.

The replay scope is not an exhaustive search over all 61-vertex graphs. It checks bounded finite obligations after the analytic reductions and completeness mappings documented in the certification report.

## D. Trust boundary and interpretation

A successful Lean build checks the formalized root theorem under the Lean kernel and pinned dependencies. The audit used the official Mathlib precompiled cache; it did not rebuild every dependency from source. The finite replay checks specified arithmetic/state obligations and provenance; it does not independently prove the analytic reductions. Read the fixed proof, audit report, and paper-to-Lean map for exact scope.

External human specialist review and journal peer review remain pending.
