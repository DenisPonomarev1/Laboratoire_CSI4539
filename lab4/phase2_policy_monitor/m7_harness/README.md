# M7 Harness (Independent Portion)

This harness replays a 30+ dangerous-input corpus through the monitor request
path and verifies that each replayed input is denied and has a matching audit
entry.

## Included assets

- Ada CLI adapter: `src/monitor_cli.adb`
- Python replay harness: `src/replay_corpus.py`
- C replay harness: `src/replay_corpus_c.c`
- Corpus: `corpus/m7_dangerous_inputs.txt`

## Run

```bash
cd lab4/phase2_policy_monitor/m7_harness
./run_m7_checks.sh
```

Outputs are written to `evidence/`.

The replay CSVs include an `audit_logged` result for each case. The run fails
if a case is not denied, its audit entry is missing, or the audit decision does
not match the monitor decision.

## Saturation note

When M3/M4 modules are present (`src/audit_log.ads` and
`src/rate_limiter.ads`), the script runs saturation validation through
`policy_monitor_test` and records results in:

- `evidence/m7_saturation_status.txt`
- `evidence/m7_saturation_checks.log`

If the modules are not present, the script writes an explicit `BLOCKED` status
to keep requirement tracking accurate.
