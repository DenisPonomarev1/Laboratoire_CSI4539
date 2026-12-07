#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

print_section() {
  local title="$1"
  echo
  echo "============================================================"
  echo "$title"
  echo "============================================================"
}

run_cmd() {
  local cmd="$1"
  echo
  echo "+ $cmd"
  eval "$cmd"
}

show_if_exists() {
  local file="$1"
  local mode="$2"

  if [[ ! -f "$file" ]]; then
    echo "[skip] Missing file: $file"
    return 0
  fi

  echo
  echo "--- $file ---"
  case "$mode" in
    cat)
      cat "$file"
      ;;
    head12)
      sed -n '1,12p' "$file"
      ;;
    head30)
      sed -n '1,30p' "$file"
      ;;
    head40)
      sed -n '1,40p' "$file"
      ;;
    tail20)
      tail -n 20 "$file"
      ;;
    tail30)
      tail -n 30 "$file"
      ;;
    *)
      cat "$file"
      ;;
  esac
}

print_requirement_narration() {
  local req="$1"
  case "$req" in
    M2)
      cat <<'EOF'
M2 demonstrates baseline command hardening: the monitor validates raw input,
checks command/option mapping, enforces whitelist and RBAC, then applies policy.
In the demo, we show runtime tests and proof logs to confirm deny-by-default behavior.
EOF
      ;;
    M3)
      cat <<'EOF'
M3 demonstrates audit queue correctness using a fixed circular buffer and overflow signaling.
The demo shows that the queue retains newest entries and explicitly reports when older
entries are overwritten.
EOF
      ;;
    M4)
      cat <<'EOF'
M4 demonstrates per-client one-second rate limiting with deterministic outcomes.
The key demo markers show request 11 denied for one client, independent quota for another,
and proper quota reset after one second.
EOF
      ;;
    M5)
      cat <<'EOF'
M5 demonstrates integrated secure processing: rate-limit, validation, mapping,
whitelist, role checks, policy decision, and audit append in one fail-closed path.
The demo verifies required integration markers and proof summaries in one script.
EOF
      ;;
    M6)
      cat <<'EOF'
M6 demonstrates private monitor instance state with profile-specific behavior.
The demo compares baseline vs tightened profiles and confirms independent state,
counters, and last-decision tracking in both Ada and C reference tests.
EOF
      ;;
    M7)
      cat <<'EOF'
M7 demonstrates dangerous-input corpus replay using independent Python and C harnesses.
The demo requires >=30 cases, zero mismatches, and explicit deny outcomes, then
confirms saturation behavior through integrated M3/M4 markers.
EOF
      ;;
    M8)
      cat <<'EOF'
M8 demonstrates portability evidence collection and cross-OS comparison structure.
Linux build/test/proof baselines are regenerated and logged here; Windows values must
be collected on a Windows GNAT host and inserted into the same comparison table.
EOF
      ;;
    M9)
      cat <<'EOF'
M9 demonstrates dossier completeness: requirement sheets, matrix traceability,
team coordination records, and treated disagreement documentation.
The demo shows artifacts that map each milestone to reproducible evidence files.
EOF
      ;;
  esac
}

print_section "Phase 2 Full Demo Runner (M2-M9)"
echo "Root: $ROOT_DIR"

if [[ -z "${GNATPROVE_BIN:-}" ]]; then
  DEFAULT_GNATPROVE="$ROOT_DIR/../../gnatprove_13.2.1_28fc3583/bin/gnatprove"
  if [[ -x "$DEFAULT_GNATPROVE" ]]; then
    export GNATPROVE_BIN="$DEFAULT_GNATPROVE"
    echo "Using GNATPROVE_BIN=$GNATPROVE_BIN"
  else
    echo "GNATPROVE_BIN not preset and default binary not found."
    echo "Proof sections may fail until GNATPROVE_BIN is configured."
  fi
else
  echo "Using existing GNATPROVE_BIN=$GNATPROVE_BIN"
fi

cd "$ROOT_DIR"

print_section "M2 - Baseline Monitor Validation"
print_requirement_narration M2
run_cmd "./run_m2_checks.sh"
show_if_exists "$ROOT_DIR/evidence/m2/tests.log" tail30
show_if_exists "$ROOT_DIR/evidence/m2/gnatprove-summary.txt" head30

print_section "M3 - Audit Queue"
print_requirement_narration M3
run_cmd "./run_m3_checks.sh"
show_if_exists "$ROOT_DIR/evidence/m3/tests.log" tail30
show_if_exists "$ROOT_DIR/evidence/m3/gnatprove-summary.txt" head30

print_section "M4 - Rate Limiter"
print_requirement_narration M4
run_cmd "./run_m4_checks.sh"
show_if_exists "$ROOT_DIR/evidence/m4/tests.log" tail30
show_if_exists "$ROOT_DIR/evidence/m4/gnatprove-summary.txt" head30

print_section "M5 - Integrated Secure Processing"
print_requirement_narration M5
run_cmd "./run_m5_checks.sh"
show_if_exists "$ROOT_DIR/evidence/m5/m5_summary.txt" cat
show_if_exists "$ROOT_DIR/evidence/m5/tests.log" tail30
show_if_exists "$ROOT_DIR/evidence/m5/gnatprove-summary.txt" head30

print_section "M6 - Private State + Ada/C Comparison"
print_requirement_narration M6
run_cmd "./m6_private_state/run_m6_checks.sh"
show_if_exists "$ROOT_DIR/m6_private_state/evidence/m6_ada_test.log" tail30
show_if_exists "$ROOT_DIR/m6_private_state/evidence/m6_c_test.log" tail20
show_if_exists "$ROOT_DIR/m6_private_state/evidence/m6_gnatprove_summary.txt" head30

print_section "M7 - Dangerous Corpus Replay + Saturation"
print_requirement_narration M7
run_cmd "./m7_harness/run_m7_checks.sh"
show_if_exists "$ROOT_DIR/m7_harness/evidence/m7_result_summary.txt" cat
show_if_exists "$ROOT_DIR/m7_harness/evidence/m7_requirement_status.txt" cat
show_if_exists "$ROOT_DIR/m7_harness/evidence/m7_python_replay.csv" head12
show_if_exists "$ROOT_DIR/m7_harness/evidence/m7_c_replay.csv" head12
show_if_exists "$ROOT_DIR/m7_harness/evidence/m7_saturation_status.txt" cat

print_section "M8 - Portability Baseline"
print_requirement_narration M8
run_cmd "./m8_portage/collect_linux_baseline.sh"
show_if_exists "$ROOT_DIR/m8_portage/evidence/linux_baseline.md" cat
show_if_exists "$ROOT_DIR/m8_portage/M8_PORTABILITY_TABLE.md" head40

print_section "M9 - Dossier and Traceability"
print_requirement_narration M9
show_if_exists "$ROOT_DIR/m9_dossier/requirements_proofs_matrix.csv" cat
show_if_exists "$ROOT_DIR/m9_dossier/requirement_sheets/M5.md" head40
show_if_exists "$ROOT_DIR/m9_dossier/requirement_sheets/M7.md" head40
show_if_exists "$ROOT_DIR/m9_dossier/requirement_sheets/M8.md" head40
show_if_exists "$ROOT_DIR/m9_dossier/requirement_sheets/M9.md" head40
show_if_exists "$ROOT_DIR/m9_dossier/team_coordination_template.md" head40
show_if_exists "$ROOT_DIR/m9_dossier/disagreement_record_template.md" head40

print_section "Phase 2 Demo Complete"
echo "M2-M7: implemented and exercised by scripts with generated evidence"
echo "M8: Linux side complete; Windows side requires Windows GNAT host execution"
echo "M9: dossier artifacts updated with requirement-to-evidence traceability"
