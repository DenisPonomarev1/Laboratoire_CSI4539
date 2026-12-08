#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EVIDENCE_DIR="$ROOT_DIR/evidence"
CORPUS="$ROOT_DIR/corpus/m7_dangerous_inputs.txt"
CSV_OUT="$EVIDENCE_DIR/m7_python_replay.csv"
C_REPORT="$EVIDENCE_DIR/m7_c_replay.csv"
REQ_STATUS="$EVIDENCE_DIR/m7_requirement_status.txt"
PHASE2_ROOT="$ROOT_DIR/.."
SATURATION_LOG="$EVIDENCE_DIR/m7_saturation_checks.log"

mkdir -p "$EVIDENCE_DIR" "$ROOT_DIR/obj" "$ROOT_DIR/bin"

cd "$ROOT_DIR"
gprbuild -P m7_harness.gpr 2>&1 | tee "$EVIDENCE_DIR/m7_build.log"

python3 "$ROOT_DIR/src/replay_corpus.py" \
  "$ROOT_DIR/bin/monitor_cli" "$CORPUS" "$CSV_OUT" \
  2>&1 | tee "$EVIDENCE_DIR/m7_python_summary.log"

gcc -std=c11 -Wall -Wextra -Werror "$ROOT_DIR/src/replay_corpus_c.c" \
  -o "$ROOT_DIR/bin/replay_corpus_c"
"$ROOT_DIR/bin/replay_corpus_c" "$ROOT_DIR/bin/monitor_cli" "$CORPUS" "$C_REPORT" \
  2>&1 | tee "$EVIDENCE_DIR/m7_c_summary.log"

readarray -t python_stats < <(python3 - "$CSV_OUT" <<'PY'
import csv
import sys

with open(sys.argv[1], newline="", encoding="utf-8") as report:
    rows = list(csv.DictReader(report))

print(len(rows))
print(sum(row["match"] == "NO" for row in rows))
print(sum(row["observed"] == "ERROR" for row in rows))
print(sum(row["audit_logged"] != "YES" for row in rows))
PY
)
python_case_count="${python_stats[0]}"
python_mismatch_count="${python_stats[1]}"
python_error_count="${python_stats[2]}"
python_audit_missing_count="${python_stats[3]}"

c_mismatch_count="$(awk -F, 'NR > 1 && $3 == "NO" {c++} END {print c+0}' "$C_REPORT")"
c_audit_missing_count="$(awk -F, 'NR > 1 && $5 == "NO" {c++} END {print c+0}' "$C_REPORT")"
c_case_count="$(awk -F, 'NR > 1 {c++} END {print c+0}' "$C_REPORT")"
c_error_count="$(awk -F, 'NR > 1 && $4 == "ERROR" {c++} END {print c+0}' "$C_REPORT")"

overall_status="PASS"
if [[ "$python_case_count" -lt 30 || "$c_case_count" -lt 30 ]]; then
  overall_status="FAIL"
fi
if [[ "$python_mismatch_count" != "0" || "$c_mismatch_count" != "0" ]]; then
  overall_status="FAIL"
fi
if [[ "$python_audit_missing_count" != "0" || "$c_audit_missing_count" != "0" ]]; then
  overall_status="FAIL"
fi
if [[ "$python_error_count" != "0" || "$c_error_count" != "0" ]]; then
  overall_status="FAIL"
fi

echo "PYTHON_MISMATCHES=$python_mismatch_count" | tee "$EVIDENCE_DIR/m7_result_summary.txt"
echo "C_MISMATCHES=$c_mismatch_count" | tee -a "$EVIDENCE_DIR/m7_result_summary.txt"
echo "PYTHON_AUDIT_MISSING=$python_audit_missing_count" | tee -a "$EVIDENCE_DIR/m7_result_summary.txt"
echo "C_AUDIT_MISSING=$c_audit_missing_count" | tee -a "$EVIDENCE_DIR/m7_result_summary.txt"

if [[ -f "$PHASE2_ROOT/src/audit_log.ads" && -f "$PHASE2_ROOT/src/rate_limiter.ads" ]]; then
  mkdir -p "$PHASE2_ROOT/obj" "$PHASE2_ROOT/bin"
  (
    cd "$PHASE2_ROOT"
    gprbuild -P phase2_policy_monitor.gpr
    ./bin/policy_monitor_test
  ) 2>&1 | tee "$SATURATION_LOG"

  if grep -q "Audit queue: 256 entries retained; 257th append signaled overflow." "$SATURATION_LOG" \
    && grep -q "Client A request 11 in the window: DENY (rate-limit reason logged)" "$SATURATION_LOG" \
    && grep -q "Client B request in the same interval: ALLOW (separate quota)" "$SATURATION_LOG" \
    && grep -q "Client A after one-second window: ALLOW (quota reset)" "$SATURATION_LOG"; then
    cat > "$EVIDENCE_DIR/m7_saturation_status.txt" <<'EOF'
SATURATION_TEST=PASS
DETAIL=Audit queue overflow behavior and rate limiter saturation/reset behavior validated.
SOURCE=policy_monitor_test via phase2_policy_monitor.gpr
EOF
    saturation_status="PASS"
  else
    cat > "$EVIDENCE_DIR/m7_saturation_status.txt" <<'EOF'
SATURATION_TEST=FAIL
REASON=Expected saturation markers were not found in policy_monitor_test output.
IMPACT=M7 full requirement is not satisfied until saturation markers are present.
EOF
    saturation_status="FAIL"
  fi
else
  cat > "$EVIDENCE_DIR/m7_saturation_status.txt" <<'EOF'
SATURATION_TEST=BLOCKED
REASON=M3 (audit log queue) and/or M4 (rate limiter) APIs are not implemented yet in src/.
IMPACT=Replay denial checks can run now; queue/rate saturation acceptance checks must be completed after M3/M4 integration.
EOF
  saturation_status="BLOCKED"
fi

{
  echo "M7_CASE_COUNT_PYTHON=$python_case_count"
  echo "M7_CASE_COUNT_C=$c_case_count"
  echo "M7_CASE_COUNT_REQUIREMENT=>=30"
  echo "M7_PYTHON_MISMATCHES=$python_mismatch_count"
  echo "M7_C_MISMATCHES=$c_mismatch_count"
  echo "M7_PYTHON_AUDIT_MISSING=$python_audit_missing_count"
  echo "M7_C_AUDIT_MISSING=$c_audit_missing_count"
  echo "M7_PYTHON_ERRORS=$python_error_count"
  echo "M7_C_ERRORS=$c_error_count"
  echo "M7_SATURATION_STATUS=$saturation_status"
  if [[ "$saturation_status" == "PASS" ]]; then
    echo "M7_OVERALL_REPLAY_STATUS=$overall_status"
    echo "M7_FULL_REQUIREMENT_STATUS=$overall_status"
  elif [[ "$saturation_status" == "FAIL" ]]; then
    echo "M7_OVERALL_REPLAY_STATUS=$overall_status"
    echo "M7_FULL_REQUIREMENT_STATUS=FAIL"
  else
    echo "M7_OVERALL_REPLAY_STATUS=$overall_status"
    echo "M7_FULL_REQUIREMENT_STATUS=BLOCKED_WAITING_M3_M4"
  fi
} > "$REQ_STATUS"

if [[ "$python_mismatch_count" != "0" || "$c_mismatch_count" != "0" \
  || "$python_audit_missing_count" != "0" || "$c_audit_missing_count" != "0" ]]; then
  echo "M7 replay mismatch or missing audit entry detected." >&2
  exit 1
fi

if [[ "$python_case_count" -lt 30 || "$c_case_count" -lt 30 ]]; then
  echo "M7 corpus size requirement not met (need >= 30 cases in both reports)." >&2
  exit 1
fi

if [[ "$python_error_count" != "0" || "$c_error_count" != "0" ]]; then
  echo "M7 replay had ERROR outcomes; expected explicit DENY decisions only." >&2
  exit 1
fi

if [[ "$saturation_status" == "FAIL" ]]; then
  echo "M7 saturation checks failed." >&2
  exit 1
fi

echo "M7 replay checks complete. Evidence in: $EVIDENCE_DIR"
