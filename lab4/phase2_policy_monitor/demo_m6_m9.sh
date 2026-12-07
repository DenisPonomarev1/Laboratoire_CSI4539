#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[info] demo_m6_m9.sh is deprecated; redirecting to demo_phase2_full.sh"
exec "$ROOT_DIR/demo_phase2_full.sh"