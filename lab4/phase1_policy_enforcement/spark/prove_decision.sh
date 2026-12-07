#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPORT_DIR="$ROOT_DIR/reports"
mkdir -p "$REPORT_DIR"

GNATPROVE_BIN="/home/seed/Documents/Laboratoire/lab1_v2/gnatprove_13.2.1_28fc3583/bin/gnatprove"
if [[ ! -x "$GNATPROVE_BIN" ]]; then
  GNATPROVE_BIN="gnatprove"
fi

cd "$ROOT_DIR"

# First run flow analysis.
"$GNATPROVE_BIN" -P phase1_decision.gpr --mode=flow \
  --output-msg-only > "$REPORT_DIR/gnatprove_flow.txt" 2>&1

# Then run proof at level 2.
"$GNATPROVE_BIN" -P phase1_decision.gpr --level=2 \
  --prover=cvc5,z3,altergo \
  --output-msg-only > "$REPORT_DIR/gnatprove_prove_level2.txt" 2>&1

echo "Proof reports written to:"
echo "  $REPORT_DIR/gnatprove_flow.txt"
echo "  $REPORT_DIR/gnatprove_prove_level2.txt"
