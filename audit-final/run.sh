#!/usr/bin/env bash
set -euo pipefail
exec > >(tee "$RUNNER_TEMP/rebuild.log") 2>&1
trap 'rc=$?; echo "AUDIT_EXIT_CODE=$rc"' EXIT
set -x
sha=144a197af947420a0ef57d2bfe0866abe2d67d0f
src=r12_master/workstreams/r12-lean-e286-cover-chat-20261118
out=$(mktemp -d "$RUNNER_TEMP/eg617-clean-XXXXXXXX")
uname -a
cat /etc/os-release
lean --version
lake --version
git --version
node --version
python3 --version
if test -f audit-final/input.sha256; then
  (cd audit-final && sha256sum -c input.sha256)
  zip=$(awk '{print $2}' audit-final/input.sha256)
  unzip -q "audit-final/$zip" -d "$out"
  cd "$out"
  bash verify.sh
  exit 0
else
  git archive "$sha:$src" lean/EG617 lean/EG617.lean lean/lean-toolchain lean/lakefile.lean lean/lake-manifest.json lean/scripts build-linux.sh | tar -xf - -C "$out"
  cd "$out"
fi
test ! -e lean/.lake
test ! -e .git
test -z "$(find lean -name '*.olean' -print -quit)"
bash build-linux.sh
cd lean
printf '%s\n' 'import EG617' '#check EG617.eg617_r12' '#print axioms EG617.eg617_r12' '#check EG617.originalProblem_iff_missingColor.mp EG617.eg617_r12' > "$RUNNER_TEMP/RootInspect.lean"
lake env lean "$RUNNER_TEMP/RootInspect.lean"
python3 - <<'PY'
import json,pathlib
s=json.loads(pathlib.Path('logs/source-scan.json').read_text())
a=json.loads(pathlib.Path('logs/axiom-check.json').read_text())
r=[x for x in a['reports'] if x['name']=='EG617.eg617_r12']
assert s['status']==a['status']=='PASS' and not s['hits'] and a['finalTheoremProved']
assert len(r)==1 and set(r[0]['axioms'])=={'propext','Classical.choice','Quot.sound'}
print('INDEPENDENT_ROOT_AUDIT_PASS',len(a['reports']),r)
PY
