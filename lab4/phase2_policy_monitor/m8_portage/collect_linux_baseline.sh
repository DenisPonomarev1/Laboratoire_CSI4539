#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
M8_DIR="$ROOT_DIR/m8_portage"
EVIDENCE_DIR="$M8_DIR/evidence"
mkdir -p "$EVIDENCE_DIR"

if [[ -z "${GNATPROVE_BIN:-}" ]]; then
  GNATPROVE_BIN="/home/seed/Documents/Laboratoire/lab1_v2/gnatprove_13.2.1_28fc3583/bin/gnatprove"
  if [[ ! -x "$GNATPROVE_BIN" ]]; then
    GNATPROVE_BIN="$(command -v gnatprove || true)"
  fi
fi

if [[ -z "$GNATPROVE_BIN" || ! -x "$GNATPROVE_BIN" ]]; then
  echo "gnatprove not found; set GNATPROVE_BIN." >&2
  exit 1
fi

cd "$ROOT_DIR"

/usr/bin/time -f "%e" -o "$EVIDENCE_DIR/linux_build_time.txt" \
  gprbuild -P phase2_policy_monitor.gpr > "$EVIDENCE_DIR/linux_build.log" 2>&1

/usr/bin/time -f "%e" -o "$EVIDENCE_DIR/linux_test_time.txt" \
  ./bin/policy_monitor_test > "$EVIDENCE_DIR/linux_tests.log" 2>&1

/usr/bin/time -f "%e" -o "$EVIDENCE_DIR/linux_flow_time.txt" \
  "$GNATPROVE_BIN" -P phase2_policy_monitor.gpr --mode=flow --output-msg-only \
  > "$EVIDENCE_DIR/linux_gnatprove_flow.log" 2>&1

/usr/bin/time -f "%e" -o "$EVIDENCE_DIR/linux_prove_time.txt" \
  "$GNATPROVE_BIN" -P phase2_policy_monitor.gpr --mode=prove --level=2 --report=all \
  > "$EVIDENCE_DIR/linux_gnatprove_prove_level2.log" 2>&1

cp "$ROOT_DIR/obj/gnatprove/gnatprove.out" "$EVIDENCE_DIR/linux_gnatprove_summary.txt"

build_time="$(cat "$EVIDENCE_DIR/linux_build_time.txt")"
test_time="$(cat "$EVIDENCE_DIR/linux_test_time.txt")"
flow_time="$(cat "$EVIDENCE_DIR/linux_flow_time.txt")"
prove_time="$(cat "$EVIDENCE_DIR/linux_prove_time.txt")"

cat > "$EVIDENCE_DIR/linux_baseline.md" <<EOF
# Linux Baseline (M8)

- Build time (s): $build_time
- Test time (s): $test_time
- Flow proof time (s): $flow_time
- Level-2 proof time (s): $prove_time

## Files

- linux_build.log
- linux_tests.log
- linux_gnatprove_flow.log
- linux_gnatprove_prove_level2.log
- linux_gnatprove_summary.txt
EOF

echo "Linux baseline collected. Evidence in: $EVIDENCE_DIR"
