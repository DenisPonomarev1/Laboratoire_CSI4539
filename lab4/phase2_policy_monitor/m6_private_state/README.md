# M6 Private-State Component

This module implements the M6 scope without modifying the colleague-owned
`policy_monitor` package.

## What it adds

- `Monitor_Instance` Ada package with private state and explicit initialization.
- Two-instance Ada test demonstrating independent state and refined policy
  behavior (`Baseline` vs `Tightened_Block_Admin_Only`).
- Imperative C reference implementation for side-by-side comparison.

## Run

```bash
cd lab4/phase2_policy_monitor/m6_private_state
./run_m6_checks.sh
```

Evidence is written to `evidence/`.
