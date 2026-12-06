# EG617 E286 / COVER isolated formalization

Branch: workstream/r12-lean-e286-h4-shared-leaf-20261125. New results are candidates
until explicitly supported by CI_STATUS.json. Original MainTheorem is absent.

Lean4.35.0, commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc.
Mathlib56a005855ea17e0b0958f73ec801ae140b0a1679; all nine dependencies are pinned
in lean/lake-manifest.json. Standard sources and lakefile.lean are in lean/.

With the exact toolchain, Git, Node.js and bash installed:
```
bash build-linux.sh 2>&1 | tee full-reproduction.log
```
The script fetches the pinned Mathlib cache and performs actual lake builds,
complete statement and axiom inspection and source/config SHA256 checks.
For an ordinary subsequent build: cd lean && lake build.

frozen/ contains unedited mathematical source copies, not trusted proof terms.
Their historical PROVED labels are not Lean evidence. logs/ retains full evidence;
attacks/ contains diagnostic tests only. ci/ copies this branch's unique workflow.
The other workstream and frozen repository originals are not modified.

The kernel-checked results include E286_verified, core47_edge_floor_287,
cover_h13_E407_empty and cover_h13_E408_all_charges_le_28. For the last
theorem see commit dfed36a5 and Linux run 47626268359. The remaining
408-edge graphs have charge at most 28 at every regular pivot. The h12
terminal, full COVER and the original K145 MainTheorem remain open.

Read FORMALIZATION_COVERAGE.md and OPEN_BLOCKERS.md for the exact boundary,
THEOREM_MAPPING.md for frozen-source correspondence, and DECLARATION_STATEMENTS.md
for complete theorem statements. AXIOM_AUDIT.md links the complete per-declaration
audit. No unproved mathematical assumption substitutes for a missing proof.

For the standalone ZIP, verify its files before building with:
```
sha256sum -c SHA256SUMS
bash build-linux.sh 2>&1 | tee full-reproduction.log
```
The release ZIP includes all Lean modules and build configuration, the
frozen references used here, the complete verified Linux run, and a hash
manifest. The independent build evidence comes from the named Linux run.
