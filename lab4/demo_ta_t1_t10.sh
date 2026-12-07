#!/usr/bin/env bash
set -euo pipefail

LAB4_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
P1_DIR="$LAB4_DIR/phase1_policy_enforcement"
P2_DIR="$LAB4_DIR/phase2_policy_monitor"

section() {
  local title="$1"
  echo
  echo "============================================================"
  echo "$title"
  echo "============================================================"
}

subsection() {
  local title="$1"
  echo
  echo "------------------------------------------------------------"
  echo "$title"
  echo "------------------------------------------------------------"
}

say_test_context() {
  local test_id="$1"
  local label="$2"
  local phase="$3"
  local procedure="$4"
  local expected="$5"
  local evidence="$6"

  echo "[$phase][$test_id] $label"
  echo "Procedure: $procedure"
  echo "Expected: $expected"
  echo "Evidence: $evidence"
}

run_cmd() {
  local cmd="$1"
  echo
  echo "+ $cmd"
  eval "$cmd"
}

show_file() {
  local file="$1"
  local mode="$2"

  if [[ ! -f "$file" ]]; then
    echo "[missing] $file"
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
    head20)
      sed -n '1,20p' "$file"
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

show_pcap_preview() {
  local file="$1"
  if [[ ! -f "$file" ]]; then
    echo "[missing] $file"
    return 0
  fi

  ls -lh "$file"
  if command -v tcpdump >/dev/null 2>&1; then
    echo "Preview packets:"
    tcpdump -nn -r "$file" -c 3 2>/dev/null || true
  else
    echo "tcpdump not available; file presence shown above."
  fi
}

if [[ -z "${GNATPROVE_BIN:-}" ]]; then
  DEFAULT_GNATPROVE="$LAB4_DIR/../gnatprove_13.2.1_28fc3583/bin/gnatprove"
  if [[ -x "$DEFAULT_GNATPROVE" ]]; then
    export GNATPROVE_BIN="$DEFAULT_GNATPROVE"
  fi
fi

section "TA Final Demo Script - T1 to T10"
echo "Lab4 root: $LAB4_DIR"
if [[ -n "${GNATPROVE_BIN:-}" ]]; then
  echo "GNATPROVE_BIN=$GNATPROVE_BIN"
else
  echo "GNATPROVE_BIN is not set; proof sections may fail."
fi

section "Phase 1 - T1 to T7"

subsection "T1 Capture et filtrage"
say_test_context \
  "T1" \
  "Capture et filtrage BPF" \
  "Phase 1" \
  "Verifier les trois captures BPF et montrer un extrait lisible" \
  "Chaque capture contient seulement le trafic vise" \
  "Fichiers pcap + extrait de lecture"

show_pcap_preview "$LAB4_DIR/Labsetup/volumes/t1_protocol_icmp.pcap"
show_pcap_preview "$LAB4_DIR/Labsetup/volumes/t1_host_10.9.0.5.pcap"
show_pcap_preview "$LAB4_DIR/Labsetup/volumes/t1_subnet_192.168.60.0.pcap"

subsection "T2 Anomalie"
say_test_context \
  "T2" \
  "Investigation anomaly reseau" \
  "Phase 1" \
  "Montrer les captures retenues pour l'hypothese et l'essai discriminant" \
  "Hypothese confirmee ou infirmee avec limites explicites" \
  "pcap R2/R3 + note d'investigation"

show_pcap_preview "$LAB4_DIR/Labsetup_TCP/volumes/r2_rst.pcap"
show_pcap_preview "$LAB4_DIR/Labsetup_TCP/volumes/r2_hijack.pcap"
show_pcap_preview "$LAB4_DIR/Labsetup_TCP/volumes/r3_rst_valid.pcap"
show_pcap_preview "$LAB4_DIR/Labsetup_TCP/volumes/r3_rst_in_window.pcap"
show_pcap_preview "$LAB4_DIR/Labsetup_TCP/volumes/r3_rst_out_window.pcap"

subsection "T3 Detection"
say_test_context \
  "T3" \
  "Regle de detection et rejeu" \
  "Phase 1" \
  "Montrer la regle et les sorties faulty/normal" \
  "Alerte sur capture fautive, pas d'alerte sur capture normale" \
  "Regle locale + sorties detection"

show_file "$LAB4_DIR/Labsetup_TCP/local.rules" cat
show_file "$LAB4_DIR/Labsetup_TCP/r4_snort_faulty.txt" cat
show_file "$LAB4_DIR/Labsetup_TCP/r4_snort_normal.txt" cat

subsection "T4 + T5 Refus par defaut et suivi de connexions"
say_test_context \
  "T4/T5" \
  "Politique R5-R6 en execution" \
  "Phase 1" \
  "Executer le test comportemental et lire compteurs/regles" \
  "Refus par defaut, retour etabli autorise, retour non sollicite refuse" \
  "Sortie test + compteurs iptables"

run_cmd "cd '$P1_DIR' && ./tests/run_t4_t5.sh"
show_file "$P1_DIR/tests/output/t4_t5_results.txt" cat
show_file "$P1_DIR/tests/output/t4_t5_forward_counters.txt" head40

subsection "T6 Preuve de la decision"
say_test_context \
  "T6" \
  "GNATprove de la decision R7" \
  "Phase 1" \
  "Executer prove_decision.sh et montrer les rapports" \
  "Absence d'erreur d'execution et refus par defaut prouve" \
  "Rapports GNATprove"

run_cmd "cd '$P1_DIR/spark' && ./prove_decision.sh"
show_file "$P1_DIR/spark/reports/gnatprove_flow.txt" head20
show_file "$P1_DIR/spark/reports/gnatprove_prove_level2.txt" head40

subsection "T7 Conformite politique/config"
say_test_context \
  "T7" \
  "Contre-exemple puis correction" \
  "Phase 1" \
  "Rejouer les 10 cas avant/apres correction" \
  "Ecart visible avant, puis disparu apres correction" \
  "CSV avant/apres + compteurs finaux"

run_cmd "cd '$P1_DIR' && ./tests/run_t7_conformity.sh"
show_file "$P1_DIR/tests/output/t7_conformity_before_fix.csv" head12
show_file "$P1_DIR/tests/output/t7_conformity_after_fix.csv" head12
show_file "$P1_DIR/tests/output/t7_final_forward_counters.txt" head40

section "Phase 2 - T8 to T10"

subsection "T8 Preuve du moniteur (M1 a M5)"
say_test_context \
  "T8" \
  "GNATprove niveau 2 du moniteur" \
  "Phase 2" \
  "Executer les checks M5 et montrer resume + preuves" \
  "Obligations de preuve dechargees, hypotheses documentees" \
  "evidence/m5 + gnatprove summary"

run_cmd "cd '$P2_DIR' && ./run_m5_checks.sh"
show_file "$P2_DIR/evidence/m5/m5_summary.txt" cat
show_file "$P2_DIR/evidence/m5/tests.log" tail30
show_file "$P2_DIR/evidence/m5/gnatprove-summary.txt" head40

subsection "T9 Corpus et saturation"
say_test_context \
  "T9" \
  "Rejeu corpus dangereux + saturation audit/rate" \
  "Phase 2" \
  "Executer harnais M7 et verifier mismatch/error/saturation" \
  "Toutes les entrees refusees; saturation signee sans perte silencieuse" \
  "CSV replay + statut saturation + resume requirement"

run_cmd "cd '$P2_DIR' && ./m7_harness/run_m7_checks.sh"
show_file "$P2_DIR/m7_harness/evidence/m7_requirement_status.txt" cat
show_file "$P2_DIR/m7_harness/evidence/m7_python_replay.csv" head12
show_file "$P2_DIR/m7_harness/evidence/m7_c_replay.csv" head12
show_file "$P2_DIR/m7_harness/evidence/m7_saturation_status.txt" cat

subsection "T10 Portage Linux/Windows"
say_test_context \
  "T10" \
  "Comparaison Linux vs Windows" \
  "Phase 2" \
  "Regen baseline Linux puis afficher tableau comparatif" \
  "Meme protocole d'essais/proofs; ecarts documentes" \
  "linux baseline + tableau comparatif"

run_cmd "cd '$P2_DIR' && ./m8_portage/collect_linux_baseline.sh"
show_file "$P2_DIR/m8_portage/evidence/linux_baseline.md" cat
show_file "$P2_DIR/m8_portage/M8_PORTABILITY_TABLE.md" head40

if grep -Eq "PENDING|Pending" "$P2_DIR/m8_portage/M8_PORTABILITY_TABLE.md"; then
  echo
  echo "T10_STATUS=PENDING_WINDOWS_RUN"
  echo "Windows GNAT run must be executed on a Windows host to close T10."
else
  echo
  echo "T10_STATUS=COMPLETE"
fi

section "Demo final status"
echo "Phase 1 traces shown: T1..T7"
echo "Phase 2 traces shown: T8..T10"
echo "One-command TA demo finished."
