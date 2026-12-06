#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EVIDENCE_DIR="$ROOT_DIR/evidence"
mkdir -p "$EVIDENCE_DIR"
mkdir -p "$ROOT_DIR/obj" "$ROOT_DIR/bin"

if [[ -z "${GNATPROVE_BIN:-}" ]]; then
  GNATPROVE_BIN="/home/seed/Documents/Laboratoire/lab1_v2/gnatprove_13.2.1_28fc3583/bin/gnatprove"
  if [[ ! -x "$GNATPROVE_BIN" ]]; then
    GNATPROVE_BIN="$(command -v gnatprove || true)"
  fi
fi

cd "$ROOT_DIR"
gprbuild -P m6_private_state.gpr 2>&1 | tee "$EVIDENCE_DIR/m6_ada_build.log"
./bin/m6_two_instances_test 2>&1 | tee "$EVIDENCE_DIR/m6_ada_test.log"

gcc -std=c11 -Wall -Wextra -Werror \
  c_reference/monitor_instance_c.c c_reference/m6_two_instances_test.c \
  -o c_reference/m6_two_instances_test
./c_reference/m6_two_instances_test 2>&1 | tee "$EVIDENCE_DIR/m6_c_test.log"

if [[ -n "$GNATPROVE_BIN" && -x "$GNATPROVE_BIN" ]]; then
  "$GNATPROVE_BIN" -P m6_private_state.gpr --mode=flow --output-msg-only \
    2>&1 | tee "$EVIDENCE_DIR/m6_gnatprove_flow.log"
  "$GNATPROVE_BIN" -P m6_private_state.gpr --mode=prove --level=2 --report=all \
    2>&1 | tee "$EVIDENCE_DIR/m6_gnatprove_prove_level2.log"
  cp "$ROOT_DIR/obj/gnatprove/gnatprove.out" "$EVIDENCE_DIR/m6_gnatprove_summary.txt"
fi

echo "M6 checks complete. Evidence in: $EVIDENCE_DIR"
