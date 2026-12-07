#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EVIDENCE_DIR="$ROOT_DIR/evidence/m5"
mkdir -p "$EVIDENCE_DIR"
mkdir -p "$ROOT_DIR/obj" "$ROOT_DIR/bin"

if [[ -z "${GNATPROVE_BIN:-}" ]]; then
  GNATPROVE_BIN="/home/seed/Documents/Laboratoire/lab1_v2/gnatprove_13.2.1_28fc3583/bin/gnatprove"
  if [[ ! -x "$GNATPROVE_BIN" ]]; then
    GNATPROVE_BIN="$(command -v gnatprove || true)"
  fi
fi

cd "$ROOT_DIR"
gprbuild -P phase2_policy_monitor.gpr 2>&1 | tee "$EVIDENCE_DIR/build.log"
./bin/policy_monitor_test 2>&1 | tee "$EVIDENCE_DIR/tests.log"

required_markers=(
  "Invalid characters denied first: DENY"
  "Overlong request denied first: DENY"
  "Unknown command denied: DENY"
  "Viewer block IP denied: DENY"
  "R7 denial remains effective: DENY"
  "Audit queue: 256 entries retained; 257th append signaled overflow."
  "Client A request 11 in the window: DENY (rate-limit reason logged)"
  "Client B request in the same interval: ALLOW (separate quota)"
  "Client A after one-second window: ALLOW (quota reset)"
  "M1-M4 monitor tests passed."
)

for marker in "${required_markers[@]}"; do
  if ! grep -Fq "$marker" "$EVIDENCE_DIR/tests.log"; then
    echo "Missing required M5 marker: $marker" >&2
    exit 1
  fi
done

if [[ -z "$GNATPROVE_BIN" || ! -x "$GNATPROVE_BIN" ]]; then
  echo "gnatprove is required; set GNATPROVE_BIN or add it to PATH." >&2
  exit 1
fi

"$GNATPROVE_BIN" -P phase2_policy_monitor.gpr --mode=flow --output-msg-only \
  2>&1 | tee "$EVIDENCE_DIR/gnatprove-flow.log"
"$GNATPROVE_BIN" -P phase2_policy_monitor.gpr --mode=prove --level=2 --report=all \
  2>&1 | tee "$EVIDENCE_DIR/gnatprove-prove-level2.log"
cp "$ROOT_DIR/obj/gnatprove/gnatprove.out" "$EVIDENCE_DIR/gnatprove-summary.txt"

if grep -Eiq 'unproved|might fail|warning:|error:|medium:|incorrect dependency' \
  "$EVIDENCE_DIR/gnatprove-prove-level2.log"; then
  echo "GNATprove reported a warning or unproved check; inspect the saved report." >&2
  exit 1
fi

cat > "$EVIDENCE_DIR/m5_summary.txt" <<'EOF'
M5_INTEGRATION_STATUS=PASS
M5_GATES=RATE_LIMIT+INPUT_VALIDATION+MAPPING+WHITELIST+RBAC+POLICY_DECISION+AUDIT
M5_REQUIRED_MARKERS=PASS
M5_PROOF_STATUS=PASS
EOF

echo "M5 checks complete. Evidence in: $EVIDENCE_DIR"
