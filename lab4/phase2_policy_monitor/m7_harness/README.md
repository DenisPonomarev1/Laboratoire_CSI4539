# M7 Harness (Independent Portion)

This harness replays a 30+ dangerous-input corpus through the monitor request
path and verifies that each replayed input is denied.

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

## Limitation note

Queue/rate saturation acceptance checks require M3/M4 APIs. The script writes
`evidence/m7_saturation_status.txt` with an explicit BLOCKED reason when those
APIs are not yet present.
