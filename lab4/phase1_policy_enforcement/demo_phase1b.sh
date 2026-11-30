#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="$ROOT_DIR/tests/output"
mkdir -p "$OUT_DIR"

SUMMARY="$OUT_DIR/demo_phase1b_summary.txt"
: > "$SUMMARY"

log() {
  echo "$1" | tee -a "$SUMMARY"
}

log "=== Phase 1-B Demo (R5-R8) ==="
log "Workspace: $ROOT_DIR"

log ""
log "[R5] Policy properties (P1..P5)"
grep -E '^- P[1-5]' "$ROOT_DIR/R5_POLICY.md" | tee -a "$SUMMARY"

log ""
log "[R6] Apply fixed firewall rules"
"$ROOT_DIR/firewall/apply_rules.sh" fixed | tee -a "$SUMMARY"

log ""
log "[T4/T5] Run behavior tests"
"$ROOT_DIR/tests/run_t4_t5.sh" | tee -a "$SUMMARY"

log ""
log "[R7/T6] Run GNATprove (flow + level 2)"
"$ROOT_DIR/spark/prove_decision.sh" | tee -a "$SUMMARY"

log "--- gnatprove_flow.txt ---"
sed -n '1,40p' "$ROOT_DIR/spark/reports/gnatprove_flow.txt" | tee -a "$SUMMARY"

log "--- gnatprove_prove_level2.txt ---"
sed -n '1,60p' "$ROOT_DIR/spark/reports/gnatprove_prove_level2.txt" | tee -a "$SUMMARY"

if grep -Eiq 'might fail|unproved|warning|error' "$ROOT_DIR/spark/reports/gnatprove_prove_level2.txt"; then
  log "R7_STATUS=ATTENTION_NEEDED"
else
  log "R7_STATUS=CLEAN_REPORT"
fi

log ""
log "[R8/T7] Run conformity before/after fix"
"$ROOT_DIR/tests/run_t7_conformity.sh" | tee -a "$SUMMARY"

log "--- before fix (first 12 lines) ---"
sed -n '1,12p' "$ROOT_DIR/tests/output/t7_conformity_before_fix.csv" | tee -a "$SUMMARY"

log "--- after fix (first 12 lines) ---"
sed -n '1,12p' "$ROOT_DIR/tests/output/t7_conformity_after_fix.csv" | tee -a "$SUMMARY"

before_no=$(awk -F, 'NR>1 && $4=="NO" {c++} END {print c+0}' "$ROOT_DIR/tests/output/t7_conformity_before_fix.csv")
after_no=$(awk -F, 'NR>1 && $4=="NO" {c++} END {print c+0}' "$ROOT_DIR/tests/output/t7_conformity_after_fix.csv")
log "T7_MISMATCHES_BEFORE=$before_no"
log "T7_MISMATCHES_AFTER=$after_no"

log ""
log "Demo summary saved to: $SUMMARY"
