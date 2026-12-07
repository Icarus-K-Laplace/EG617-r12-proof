#!/usr/bin/env python3
"""Populate an existing EG617-r12 Zenodo v2 draft. This script NEVER publishes."""

from __future__ import annotations
import argparse
import getpass
import hashlib
import json
import os
import sys
import urllib.error
import urllib.request
import uuid
from pathlib import Path

API = "https://zenodo.org/api"
V1_RECORD_ID = 23856032
V1_DOI = "10.5281/zenodo.23856032"
CONCEPT_DOI = "10.5281/zenodo.23856031"
ORCID = "0009-0000-7558-3296"
TITLE = "The Twelve-Color Case of the Erdős–Gyárfás Balanced-Coloring Conjecture: Lean 4 Formalization and Reproducible Proof Package"
DESCRIPTION = """We establish the fixed twelve-color case of the Erdős–Gyárfás balanced-coloring conjecture: every edge-coloring of K145 with twelve colors contains a 13-vertex subset whose induced edges omit at least one color. The fixed-parameter root theorem is formalized in Lean 4. The proof package has passed two clean Linux build validations, including a rebuild from the final source archive. An independent computation recomputed all 1,752 recurrence entries and 144 outer-stop comparisons.

The formalization claim is scoped to the root theorem EG617.eg617_r12; it does not assert that every sentence or alternative argument in the manuscript is formalized. The audited root theorem's transitive axioms are propext, Classical.choice, and Quot.sound. The result concerns r=12 only and does not solve the full conjecture for all r>=3. External human specialist review remains pending."""
KEYWORDS = [
    "Erdős–Gyárfás conjecture",
    "balanced edge-coloring",
    "extremal graph theory",
    "Ramsey theory",
    "Lean 4",
    "formalized mathematics",
    "reproducible proof",
]
UPLOAD_FILES = [
    "PAPER.pdf",
    "EG617_r12_Paper_Source_v2.zip",
    "EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip",
    "EG617_r12_Audit_Baseline_20261207.zip",
    "RELEASE_NOTE_v2.md",
    "SHA256SUMS_v2.txt",
]


def request_bytes(method: str, url: str, token: str | None = None,
                  data: bytes | None = None, content_type: str | None = None) -> bytes:
    headers = {"User-Agent": "EG617-r12-Zenodo-v2-release/1.0 (+https://github.com/Icarus-K-Laplace/EG617-r12-proof)"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    if content_type:
        headers["Content-Type"] = content_type
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=180) as response:
            return response.read()
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"Zenodo API {method} {url} returned HTTP {exc.code}: {detail}") from exc
    except urllib.error.URLError as exc:
        raise RuntimeError(f"Zenodo API connection failed: {exc}") from exc


def api_json(method: str, path: str, token: str | None = None, payload=None):
    data = None if payload is None else json.dumps(payload, ensure_ascii=False).encode("utf-8")
    content_type = "application/json" if data is not None else None
    raw = request_bytes(method, API + path, token, data, content_type)
    return json.loads(raw.decode("utf-8")) if raw else None


def multipart_upload(url: str, token: str, filename: str, content: bytes):
    boundary = uuid.uuid4().hex
    chunks = [
        f"--{boundary}\r\nContent-Disposition: form-data; name=\"name\"\r\n\r\n{filename}\r\n".encode(),
        f"--{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"{filename}\"\r\nContent-Type: application/octet-stream\r\n\r\n".encode(),
        content,
        f"\r\n--{boundary}--\r\n".encode(),
    ]
    raw = request_bytes("POST", url, token, b"".join(chunks), f"multipart/form-data; boundary={boundary}")
    return json.loads(raw.decode("utf-8")) if raw else None


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def md5(path: Path) -> str:
    h = hashlib.md5()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def verify_local_package(root: Path):
    manifest = root / "SHA256SUMS_v2.txt"
    if not manifest.is_file():
        raise RuntimeError(f"Missing {manifest}")
    listed = {}
    for line in manifest.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        digest, name = line.split("  ", 1)
        listed[name] = digest
    expected_primary = set(UPLOAD_FILES) - {"SHA256SUMS_v2.txt"}
    if set(listed) != expected_primary:
        raise RuntimeError(f"Manifest file set mismatch. Expected {sorted(expected_primary)}, got {sorted(listed)}")
    for name, digest in listed.items():
        path = root / name
        if not path.is_file():
            raise RuntimeError(f"Missing release file: {path}")
        actual = sha256(path)
        if actual != digest:
            raise RuntimeError(f"SHA-256 mismatch for {name}: expected {digest}, got {actual}")
    for name in UPLOAD_FILES:
        if not (root / name).is_file():
            raise RuntimeError(f"Missing Zenodo upload file: {name}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--draft-id", help="Numeric ID of the unpublished v2 draft created from v1's New version action.")
    parser.add_argument("--artifact-dir", required=True, help="Directory containing the six files from the successful v2 build artifact.")
    parser.add_argument("--confirm-replace-files", action="store_true",
                        help="Required for upload: confirms that files currently in this unpublished v2 draft may be replaced.")
    parser.add_argument("--validate-only", action="store_true", help="Validate local release files and SHA-256 manifest without contacting Zenodo.")
    args = parser.parse_args()

    root = Path(args.artifact_dir).expanduser().resolve()
    verify_local_package(root)
    if args.validate_only:
        print("ZENODO_V2_LOCAL_PACKAGE_VALIDATION_PASS")
        return
    if not args.draft_id:
        parser.error("--draft-id is required unless --validate-only is used.")
    if not args.confirm_replace_files:
        parser.error("Pass --confirm-replace-files after confirming that --draft-id is the unpublished v2 draft, not the published v1 record.")

    token = os.environ.get("ZENODO_ACCESS_TOKEN") or getpass.getpass("Zenodo personal access token (deposit:write scope; input hidden): ").strip()
    if not token:
        raise RuntimeError("No Zenodo access token supplied.")

    # Confirm the public v1 record and Concept DOI before touching any draft.
    v1 = json.loads(request_bytes("GET", f"{API}/records/{V1_RECORD_ID}").decode("utf-8"))
    if v1.get("doi") != V1_DOI or v1.get("conceptdoi") != CONCEPT_DOI:
        raise RuntimeError(
            "The public v1 record/Concept DOI did not match the expected lineage. "
            f"Observed DOI={v1.get('doi')!r}, conceptdoi={v1.get('conceptdoi')!r}; no draft was changed."
        )

    draft_id = int(args.draft_id)
    draft = api_json("GET", f"/deposit/depositions/{draft_id}", token)
    if draft.get("state") not in {"inprogress", "unsubmitted"} or draft.get("submitted") is not False:
        raise RuntimeError(
            "The supplied deposition is not an editable unpublished draft "
            "(expected state=inprogress/unsubmitted and submitted=false); no changes made."
        )

    # A true Zenodo New version draft must share both conceptrecid and conceptdoi with v1.
    # This prevents accidentally replacing files in an unrelated standalone upload.
    v1_conceptrecid = v1.get("conceptrecid")
    draft_conceptrecid = draft.get("conceptrecid")
    draft_conceptdoi = draft.get("conceptdoi")
    if v1_conceptrecid is None or draft_conceptrecid is None or draft_conceptdoi is None:
        raise RuntimeError(
            "Zenodo did not expose conceptrecid/conceptdoi for both v1 and the draft. "
            "Cannot prove version lineage safely; no draft was changed."
        )
    if str(draft_conceptrecid) != str(v1_conceptrecid) or draft_conceptdoi != CONCEPT_DOI:
        raise RuntimeError(
            "The supplied draft is not linked to the v1 Concept Record: "
            f"v1 conceptrecid={v1_conceptrecid}, draft conceptrecid={draft_conceptrecid}, "
            f"draft conceptdoi={draft_conceptdoi!r}. No draft was changed."
        )

    metadata = draft.get("metadata") or {}
    if metadata.get("title") not in {v1.get("metadata", {}).get("title"), TITLE}:
        raise RuntimeError("Draft title does not match the v1 record or this v2 title. Confirm the draft was created from the correct v1 record.")
    for required in ("upload_type", "access_right", "license", "publication_date", "creators"):
        if not metadata.get(required):
            raise RuntimeError(f"Draft is missing inherited metadata field {required!r}; review the live Zenodo record before proceeding.")
    if metadata.get("upload_type") == "publication" and not metadata.get("publication_type"):
        raise RuntimeError("The inherited publication_type is missing; no changes made.")

    # Preserve the inherited resource type, publication subtype, license, access rights,
    # publication date, and all other metadata fields. Replace only the agreed fields.
    metadata["title"] = TITLE
    metadata["description"] = DESCRIPTION
    metadata["creators"] = [{"name": "Tong, Qiankai", "orcid": ORCID}]
    metadata["keywords"] = KEYWORDS
    api_json("PUT", f"/deposit/depositions/{draft_id}", token, {"metadata": metadata})
    updated_draft = api_json("GET", f"/deposit/depositions/{draft_id}", token)
    updated_metadata = updated_draft.get("metadata") or {}
    updated_creators = updated_metadata.get("creators") or []
    if updated_metadata.get("title") != TITLE or len(updated_creators) != 1:
        raise RuntimeError("Zenodo did not retain the requested title / single-creator metadata.")
    if updated_creators[0].get("orcid") != ORCID or updated_creators[0].get("affiliation"):
        raise RuntimeError("Zenodo creator ORCID or no-affiliation metadata did not round-trip correctly.")
    metadata = updated_metadata

    # Delete only files attached to this unpublished v2 draft, never files from v1.
    existing = api_json("GET", f"/deposit/depositions/{draft_id}/files", token) or []
    for item in existing:
        file_id = item.get("id")
        if file_id:
            request_bytes("DELETE", f"{API}/deposit/depositions/{draft_id}/files/{file_id}", token)

    # Upload the six release files.
    for name in UPLOAD_FILES:
        path = root / name
        content = path.read_bytes()
        result = multipart_upload(
            f"{API}/deposit/depositions/{draft_id}/files",
            token,
            name,
            content,
        )
        print(f"UPLOADED {name} size={len(content)} sha256={sha256(path)} zenodo_checksum={result.get('checksum') if result else 'n/a'}")

    # Re-read the draft and verify exact filenames, sizes, and Zenodo-computed MD5 checksums.
    remote = api_json("GET", f"/deposit/depositions/{draft_id}/files", token) or []
    remote_by_name = {x.get("filename") or x.get("name"): x for x in remote}
    if set(remote_by_name) != set(UPLOAD_FILES):
        raise RuntimeError(f"Remote file set mismatch: expected {sorted(UPLOAD_FILES)}, got {sorted(remote_by_name)}")
    for name in UPLOAD_FILES:
        path = root / name
        item = remote_by_name[name]
        remote_size = int(item.get("filesize", -1))
        remote_md5 = str(item.get("checksum", "")).removeprefix("md5:")
        if remote_size != path.stat().st_size or remote_md5 != md5(path):
            raise RuntimeError(f"Remote integrity check failed for {name}: size={remote_size}, checksum={remote_md5}")

    print(json.dumps({
        "status": "DRAFT_UPLOADED_NOT_PUBLISHED",
        "draft_id": draft_id,
        "draft_url": f"https://zenodo.org/deposit/{draft_id}",
        "v1_doi": V1_DOI,
        "concept_doi": CONCEPT_DOI,
        "title": TITLE,
        "creator": "Tong, Qiankai",
        "orcid": ORCID,
        "affiliation": None,
        "preserved_metadata": {
            "upload_type": metadata.get("upload_type"),
            "publication_type": metadata.get("publication_type"),
            "license": metadata.get("license"),
            "access_right": metadata.get("access_right"),
            "publication_date": metadata.get("publication_date"),
        },
        "uploaded_files": [
            {"name": name, "size": (root / name).stat().st_size, "sha256": sha256(root / name)}
            for name in UPLOAD_FILES
        ],
        "published": False,
    }, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        sys.exit(1)
