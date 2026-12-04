#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT_DIR/tests/output"
mkdir -p "$OUT_DIR"

LABSETUP_DIR="$ROOT_DIR/../Labsetup"

compose_up() {
  if docker compose version >/dev/null 2>&1; then
    docker compose up -d --no-recreate >/dev/null
  else
    docker-compose up -d --no-recreate >/dev/null
  fi
}

if [[ ! -d "$LABSETUP_DIR" ]]; then
  echo "Labsetup folder not found at: $LABSETUP_DIR" >&2
  exit 1
fi

run_case_table() {
  local mode="$1"
  local out_csv="$2"

  ./firewall/apply_rules.sh "$mode" >/dev/null

  echo "case_id,expect_policy,observed_firewall,match" > "$out_csv"

  tail -n +2 "$ROOT_DIR/tests/conformity_cases.csv" | while IFS=, read -r case_id src_container dst_ip expect; do
    if docker exec "$src_container" bash -lc "ping -c 1 -W 1 $dst_ip >/dev/null" >/dev/null 2>&1; then
      observed="ALLOW"
    else
      observed="DENY"
    fi

    if [[ "$expect" == "$observed" ]]; then
      match="YES"
    else
      match="NO"
    fi

    echo "$case_id,$expect,$observed,$match" >> "$out_csv"
  done
}

cd "$LABSETUP_DIR"
compose_up

cd "$ROOT_DIR"
run_case_table buggy "$OUT_DIR/t7_conformity_before_fix.csv"
run_case_table fixed "$OUT_DIR/t7_conformity_after_fix.csv"

docker exec seed-router iptables -L FORWARD -n -v --line-numbers \
  > "$OUT_DIR/t7_final_forward_counters.txt"

echo "Saved:"
echo "  $OUT_DIR/t7_conformity_before_fix.csv"
echo "  $OUT_DIR/t7_conformity_after_fix.csv"
echo "  $OUT_DIR/t7_final_forward_counters.txt"
