#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EVIDENCE_DIR="$ROOT_DIR/evidence"
CORPUS="$ROOT_DIR/corpus/m7_dangerous_inputs.txt"
CSV_OUT="$EVIDENCE_DIR/m7_python_replay.csv"
C_REPORT="$EVIDENCE_DIR/m7_c_replay.csv"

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

python_mismatch_count="$(awk -F, 'NR > 1 && $5 == "NO" {c++} END {print c+0}' "$CSV_OUT")"
c_mismatch_count="$(awk -F, 'NR > 1 && $3 == "NO" {c++} END {print c+0}' "$C_REPORT")"

echo "PYTHON_MISMATCHES=$python_mismatch_count" | tee "$EVIDENCE_DIR/m7_result_summary.txt"
echo "C_MISMATCHES=$c_mismatch_count" | tee -a "$EVIDENCE_DIR/m7_result_summary.txt"

if [[ -f "$ROOT_DIR/../src/audit_queue.ads" && -f "$ROOT_DIR/../src/rate_limiter.ads" ]]; then
  echo "SATURATION_TEST=READY" > "$EVIDENCE_DIR/m7_saturation_status.txt"
else
  cat > "$EVIDENCE_DIR/m7_saturation_status.txt" <<'EOF'
SATURATION_TEST=BLOCKED
REASON=M3 (audit circular queue) and/or M4 (rate limiter) APIs are not implemented yet in src/.
IMPACT=Replay denial checks can run now; queue/rate saturation acceptance checks must be completed after M3/M4 integration.
EOF
fi

if [[ "$python_mismatch_count" != "0" || "$c_mismatch_count" != "0" ]]; then
  echo "M7 replay mismatch detected." >&2
  exit 1
fi

echo "M7 replay checks complete. Evidence in: $EVIDENCE_DIR"
