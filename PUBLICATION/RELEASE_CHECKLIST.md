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

- [ ] Run the v2 manuscript build and inspect the generated PDF, page count, references, and embedded author metadata.
- [ ] Verify the v2 paper-source ZIP and all v2 bundle SHA-256 values from the actual build artifact.
- [ ] Review the exact v2 Zenodo metadata and uploaded files before creating a new Zenodo version.
- [ ] Complete full-history, all-refs security and privacy review; the earlier scan was preliminary and default-branch-only.
- [ ] Review third-party redistribution rights and all historical branch contents.
- [ ] Decide whether to add a separate software license to GitHub. The Zenodo v1 record's CC-BY-4.0 metadata does not automatically establish a GitHub code license.
- [ ] Obtain any required human-contributor approvals; author list currently confirmed by the user as Qiankai Tong only.
- [ ] Obtain external human specialist review of the mathematical proof.
- [ ] Final human author approval of the complete v2 paper and Zenodo metadata.

## Publication status

- Zenodo v1: published at https://zenodo.org/records/23856032, version DOI 10.5281/zenodo.23856032.
- Zenodo Concept DOI: 10.5281/zenodo.23856031.
- Zenodo v2: candidate preparation only; **not published**.
- GitHub Release: not created by this preparation.
- arXiv: no identifier assigned.
- Journal peer review / acceptance: not yet.

No Zenodo version, GitHub Release, tag, repository visibility change, history rewrite, or PR merge is performed by this checklist.
