# Public-release and Zenodo v2 checklist

Repository visibility was checked through the GitHub API on 8 December 2026 and is **Public**. The Zenodo v1 record is already published. This checklist governs the corrected v2 candidate and any subsequent public release.

## Completed and verified

- [x] Repository visibility confirmed Public.
- [x] Fixed \(r=12\) theorem stated with exact quantifiers.
- [x] Lean 4 root theorem formalization audited at the pinned source.
- [x] Root transitive axiom set recorded: propext, Classical.choice, Quot.sound.
- [x] Two clean Linux validations recorded for source export and final ZIP.
- [x] Independent replay of 1,752 recurrence entries and 144 outer-stop comparisons recorded.
- [x] Final 7 December audit package and SHA-256 manifest preserved in audit-final/ on the final-audit snapshot.
- [x] Author metadata confirmed: Qiankai Tong, ORCID 0009-0000-7558-3296, no institutional affiliation.
- [x] Zenodo v1 and Concept DOI identified: 10.5281/zenodo.23856032 and 10.5281/zenodo.23856031.

## Remaining gates before v2 publication

- [x] V2 manuscript build passed in GitHub Actions run 47877789145 at commit 9ecbe970d2af1b48561907a3ee02436e46b266e2; PDF is 38 pages, PDF metadata author is Qiankai Tong, and the ORCID line is present with no affiliation placeholder.
- [x] Exact release artifact downloaded and independently checked: artifact SHA-256 71ff81d33d97a277d3600b260412230ae8fd7a235fc9b9dd96776a620039f2ed.
- [x] Deposit manifest verifies all five primary files; paper-source manifest 17/17, Lean package manifest 126/126, and audit-baseline manifest 34/34. The audit-baseline ZIP contains 56 files.
- [x] Optional convenience bundle contains the primary files, metadata draft, upload instructions, and draft-upload helper; its internal manifest verifies all five primary files.
- [x] Zenodo upload helper passes Python syntax compilation and local-package validation in the same Actions run.
- [ ] Create a New version draft from v1 in Zenodo, upload the six deposit files, inspect the live preview, and publish only after author approval. The helper deliberately does not publish.
- [ ] Verify the exact live v1 resource type, publication subtype, access rights, and license in Zenodo; the upload helper preserves inherited values rather than guessing them.
- [ ] Complete full-history, all-refs security and privacy review; the earlier scan was preliminary and default-branch-only.
- [ ] Review third-party redistribution rights and all historical branch contents.
- [ ] Decide whether to add a separate software license to GitHub. The Zenodo v1 record's CC-BY-4.0 metadata does not automatically establish a GitHub code license.
- [ ] Obtain any required human-contributor approvals; author list currently confirmed by the user as Qiankai Tong only.
- [ ] Obtain external human specialist review of the mathematical proof.
- [ ] Final human author approval of the complete v2 paper and Zenodo metadata.

## Publication status

- Zenodo v1: published at https://zenodo.org/records/23856032, version DOI 10.5281/zenodo.23856032.
- Zenodo Concept DOI: 10.5281/zenodo.23856031.
- Zenodo v2: release candidate is build-verified; **not yet uploaded or published**. No v2 DOI has been assigned.
- GitHub Release: not created by this preparation.
- arXiv: no identifier assigned.
- Journal peer review / acceptance: not yet.

No Zenodo version has been published, no GitHub Release or tag has been created, and PR #3 remains a draft. The v1 record is unchanged.
