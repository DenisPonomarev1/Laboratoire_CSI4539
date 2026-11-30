#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 buggy|fixed" >&2
  exit 2
fi

MODE="$1"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

case "$MODE" in
  buggy)
    RULES_FILE="$ROOT_DIR/firewall/rules_buggy.sh"
    ;;
  fixed)
    RULES_FILE="$ROOT_DIR/firewall/rules_fixed.sh"
    ;;
  *)
    echo "Unknown mode: $MODE (expected buggy or fixed)" >&2
    exit 2
    ;;
esac

if ! docker ps --format '{{.Names}}' | grep -q '^seed-router$'; then
  echo "seed-router container is not running. Start lab4/Labsetup first." >&2
  exit 1
fi

echo "Applying $MODE rules from $RULES_FILE to seed-router..."
docker cp "$RULES_FILE" seed-router:/tmp/rules.sh
docker exec seed-router bash -lc 'chmod +x /tmp/rules.sh && /tmp/rules.sh'
docker exec seed-router iptables -S FORWARD

echo "Done."
