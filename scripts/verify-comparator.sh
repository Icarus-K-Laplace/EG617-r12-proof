#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for t in bwrap lake lean python3; do command -v "$t"; done
prefix=$(lean --print-prefix)
for t in lake leanexport leanchecker nanoda_bin con-ron; do test -x "$prefix/bin/$t"; done
config=$(mktemp)
trap 'rm -f "$config"' EXIT
python3 - "$config" "$prefix" <<'PY'
import json, pathlib, sys
c = json.loads(pathlib.Path("comparator.json").read_text())
assert "external_kernels" not in c
c.pop("enable_nanoda", None)
c["external_kernels"] = {"nanoda": [sys.argv[2] + "/bin/nanoda_bin"], "con-ron": [sys.argv[2] + "/bin/con-ron"]}
pathlib.Path(sys.argv[1]).write_text(json.dumps(c))
PY
lake exe cache get
lake comparator --config "$config"
