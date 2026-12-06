#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EVIDENCE_DIR="$ROOT_DIR/evidence/m2"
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

if [[ -z "$GNATPROVE_BIN" || ! -x "$GNATPROVE_BIN" ]]; then
  echo "gnatprove is required for the monitor proof checks; configure GNATPROVE_BIN or add it to PATH." >&2
  exit 1
fi

"$GNATPROVE_BIN" -P phase2_policy_monitor.gpr --mode=flow --output-msg-only \
  2>&1 | tee "$EVIDENCE_DIR/gnatprove-flow.log"
"$GNATPROVE_BIN" -P phase2_policy_monitor.gpr --mode=prove --level=2 --report=all \
  2>&1 | tee "$EVIDENCE_DIR/gnatprove-prove-level2.log"
cp "$ROOT_DIR/obj/gnatprove/gnatprove.out" \
  "$EVIDENCE_DIR/gnatprove-summary.txt"

if grep -Eiq 'unproved|might fail|warning:|error:' \
  "$EVIDENCE_DIR/gnatprove-prove-level2.log"; then
  echo "GNATprove reported a warning or unproved check; inspect the saved report." >&2
  exit 1
fi
