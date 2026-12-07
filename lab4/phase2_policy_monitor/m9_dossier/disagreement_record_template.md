# Disagreement Record Template (M9)

## Context

- Date: 2026-12-07
- Requirement(s) involved: M7 replay denial validation and acceptance criteria quality.
- Participants: Member A (harness owner), Member B (core monitor owner).

## Positions

- Position A: A non-zero process exit in replay is enough to classify a test as denied.
- Position B: Denial must be explicit (`DECISION=DENY`) to avoid counting runtime faults as valid security denials.

## Resolution process

- Criteria used:
	- Requirement wording: verify dangerous inputs are denied and logged.
	- Reproducibility and traceability of evidence.
	- Preference for fail-closed behavior with explicit semantic output.
- Evidence reviewed:
	- `m7_harness/evidence/m7_python_replay.csv` (decision/exit/stderr fields).
	- `m7_harness/evidence/m7_c_replay.csv`.
	- `m7_harness/evidence/m7_requirement_status.txt`.
- Chosen resolution:
	- Update CLI and harnesses so replay acceptance requires explicit `DECISION=DENY`.
	- Track `ERROR` outcomes separately and fail the run if any appear.

## Outcome

- Implementation change:
	- `m7_harness/src/monitor_cli.adb` updated to emit explicit decision/error markers.
	- `m7_harness/src/replay_corpus.py` and `m7_harness/src/replay_corpus_c.c` updated to classify outcomes strictly.
	- `m7_harness/run_m7_checks.sh` updated to enforce >=30 cases, zero mismatches, and zero errors.
- Proof/test impact:
	- Replay evidence now shows explicit `DECISION=DENY` without crash-based classification.
	- `M7_FULL_REQUIREMENT_STATUS=PASS` in `m7_harness/evidence/m7_requirement_status.txt`.
- Follow-up task(s):
	- Complete M8 Windows column on a Windows GNAT host and update matrix status.
