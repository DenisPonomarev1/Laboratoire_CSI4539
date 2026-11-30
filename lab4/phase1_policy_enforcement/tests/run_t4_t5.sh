#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT_DIR/tests/output"
mkdir -p "$OUT_DIR"

LABSETUP_DIR="$ROOT_DIR/../Labsetup"

compose_up() {
  if docker compose version >/dev/null 2>&1; then
    docker compose up -d >/dev/null
  else
    docker-compose up -d >/dev/null
  fi
}

if [[ ! -d "$LABSETUP_DIR" ]]; then
  echo "Labsetup folder not found at: $LABSETUP_DIR" >&2
  exit 1
fi

cd "$LABSETUP_DIR"
compose_up

cd "$ROOT_DIR"
./firewall/apply_rules.sh fixed >/dev/null

{
  echo "=== T4: default deny test ==="
  if docker exec host2-192.168.60.6 bash -lc "ping -c 1 -W 1 10.9.0.5 >/dev/null"; then
    echo "T4_RESULT=UNEXPECTED_ALLOW"
  else
    echo "T4_RESULT=EXPECTED_DENY"
  fi

  echo
  echo "=== T5: stateful behavior test ==="
  if docker exec hostA-10.9.0.5 bash -lc "ping -c 1 -W 1 192.168.60.5 >/dev/null"; then
    echo "T5_ALLOWED_FLOW=PASS"
  else
    echo "T5_ALLOWED_FLOW=FAIL"
  fi

  if docker exec host3-192.168.60.7 bash -lc "ping -c 1 -W 1 10.9.0.5 >/dev/null"; then
    echo "T5_UNSOLICITED_REVERSE=UNEXPECTED_ALLOW"
  else
    echo "T5_UNSOLICITED_REVERSE=EXPECTED_DENY"
  fi
} | tee "$OUT_DIR/t4_t5_results.txt"

docker exec seed-router iptables -L FORWARD -n -v --line-numbers \
  > "$OUT_DIR/t4_t5_forward_counters.txt"

echo "Saved:"
echo "  $OUT_DIR/t4_t5_results.txt"
echo "  $OUT_DIR/t4_t5_forward_counters.txt"
