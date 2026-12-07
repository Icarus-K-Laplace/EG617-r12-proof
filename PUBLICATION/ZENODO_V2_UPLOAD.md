# Zenodo v2 upload procedure

**Current state:** the v2 release package is built and checksum-verified, but has not been uploaded or published to Zenodo. This procedure prepares an unpublished v2 draft and deliberately does not publish it.

## 1. Create the correct version draft

1. Sign in to Zenodo.
2. Open the existing v1 record: https://zenodo.org/records/23856032.
3. Choose **New version** on that record. Do not choose **New upload**; the v2 must remain linked to the existing Concept DOI 10.5281/zenodo.23856031.
4. Open the newly created draft and copy its numeric deposition ID from the draft page / URL. Do not use the published v1 record ID unless Zenodo explicitly shows that as the draft ID.

Zenodo's versioning workflow creates a separate version record linked to prior versions. The v1 remains intact. See the official [Manage versions guide](https://help.zenodo.org/docs/deposit/manage-versions/).

## 2. Download and extract the build artifact

Use the successful workflow run for the current release branch:
https://github.com/Icarus-K-Laplace/EG617-r12-proof/actions

Download the artifact named **EG617-r12-Zenodo-v2-candidate** from the latest successful run and extract it into a directory. It should contain exactly these six deposit files, plus the optional convenience bundle:

- PAPER.pdf
- EG617_r12_Paper_Source_v2.zip
- EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip
- EG617_r12_Audit_Baseline_20261207.zip
- RELEASE_NOTE_v2.md
- SHA256SUMS_v2.txt
- EG617_r12_Zenodo_v2_bundle.zip (optional convenience copy; do not upload this duplicate bundle)

The manifest verifies the five primary files and intentionally does not hash itself. The script also verifies the manifest before any API write.

## 3. Populate the unpublished draft

Create a Zenodo personal access token with **deposit:write** scope. Do not paste the token into ChatGPT or commit it to the repository. The script prompts for the token with hidden input if the environment variable is absent.

From the repository checkout containing PUBLICATION/zenodo_v2_upload_draft.py, run:

    python PUBLICATION/zenodo_v2_upload_draft.py --draft-id YOUR_NEW_VERSION_DRAFT_ID --artifact-dir PATH_TO_EXTRACTED_ARTIFACT --confirm-replace-files

The script:

- confirms the public v1 DOI and Concept DOI;
- confirms that the v2 draft shares the exact same Zenodo `conceptrecid` and `conceptdoi` as v1, so an unrelated standalone upload is rejected before any write;
- requires an editable, unpublished draft (Zenodo may report its state as `unsubmitted` or `inprogress`);
- preserves inherited upload_type, publication_type, license, access_right, publication_date, and other metadata;
- sets the creator to Qiankai Tong / ORCID 0009-0000-7558-3296 with no affiliation;
- updates the title, description, and keywords;
- replaces files only inside the unpublished v2 draft;
- uploads the six named files and checks their remote sizes and MD5 checksums against the local files;
- exits with **DRAFT_UPLOADED_NOT_PUBLISHED**.

The script does not call Zenodo's publish endpoint.

## 4. Final review and publication

Open the v2 draft in Zenodo and inspect its preview. Confirm:

- title and abstract/description;
- exactly one creator: Qiankai Tong;
- ORCID 0009-0000-7558-3296;
- no affiliation;
- inherited resource type, publication subtype, access rights, and license;
- all six files are present and downloadable;
- v1 remains unchanged and the Concept DOI is preserved.

Only then click **Publish** in Zenodo. Zenodo publication assigns the version DOI. Do not claim v2 is published until the public landing page and DOI resolve successfully.

The fixed r=12 theorem is the only theorem claim. The Lean package formalizes the root theorem, not every sentence of the manuscript. External human specialist review remains pending.

## API scopes and irreversible action

The upload script requires only deposit:write. Zenodo documents deposit:actions as the additional scope for programmatic publication. Publication is intentionally left to the authenticated human author in the Zenodo UI after preview approval. See the official [REST API documentation](https://developers.zenodo.org/) and [Create new upload guide](https://help.zenodo.org/docs/deposit/create-new-upload/).
