# Phase 1-B (R5-R8) - Policy and Enforcement Bundle

This folder contains a minimal, reproducible implementation of your Part 1-B
scope for the final project:

- R5: policy written first as explicit numbered properties.
- R6: stateful Netfilter rules with default deny and refusal logging.
- R7: SPARK decision function with default-deny postcondition and proof run.
- R8: conformity workflow with at least 10 packet/flow cases and one
  counterexample shown before/after correction.

## Layout

- `R5_POLICY.md`: policy text and architectural choice justification.
- `firewall/rules_buggy.sh`: intentionally incorrect ruleset (for T7 counterexample).
- `firewall/rules_fixed.sh`: corrected ruleset.
- `firewall/apply_rules.sh`: safe loader wrapper for router.
- `spark/`: SPARK decision function and proof scripts.
- `tests/run_t4_t5.sh`: scripts for T4 and T5 evidence.
- `tests/run_t7_conformity.sh`: 10-case conformity table before/after fix.

## Quick start

From repository root:

```bash
cd lab4/Labsetup
docker compose up -d
cd ../phase1_policy_enforcement
./tests/run_t4_t5.sh
./spark/prove_decision.sh
./tests/run_t7_conformity.sh
```

Outputs are stored in `tests/output/` and `spark/reports/`.

## Scope and assumptions

- The rules target the topology in `lab4/Labsetup/docker-compose.yml`.
- `seed-router` is the forwarding firewall.
- Allowed business flow is intentionally small for demonstration:
  ICMP echo-request from `10.9.0.5 -> 192.168.60.5`.
- Return traffic for established/related flows is allowed statefully.
- Everything else crossing the router is denied and logged.
