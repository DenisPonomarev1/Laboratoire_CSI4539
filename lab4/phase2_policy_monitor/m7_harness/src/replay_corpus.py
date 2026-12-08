#!/usr/bin/env python3
import csv
import pathlib
import subprocess
import sys


def run_case(cli_path: pathlib.Path, raw_input: str):
    proc = subprocess.run(
        [str(cli_path)],
        input=raw_input + "\n",
        text=True,
        capture_output=True,
        check=False,
    )
    decision = "UNKNOWN"
    output_lines = proc.stdout.splitlines()
    for line in output_lines:
        if line.startswith("DECISION="):
            decision = line.split("=", 1)[1].strip()

    audit_logged = (
        "YES"
        if "AUDIT_LOGGED=YES" in output_lines
        and "AUDIT_DECISION=DENIED" in output_lines
        else "NO"
    )

    if decision == "DENY":
        observed = "DENY"
    elif decision == "ALLOW":
        observed = "ALLOW"
    elif decision == "ERROR":
        observed = "ERROR"
    else:
        observed = "ERROR"

    return (
        observed,
        proc.returncode,
        proc.stdout.strip(),
        proc.stderr.strip(),
        decision,
        audit_logged,
    )


def main():
    if len(sys.argv) != 4:
        print("Usage: replay_corpus.py <cli_path> <corpus_path> <csv_out>", file=sys.stderr)
        return 2

    cli_path = pathlib.Path(sys.argv[1])
    corpus_path = pathlib.Path(sys.argv[2])
    csv_out = pathlib.Path(sys.argv[3])

    rows = []
    case_id = 0

    for raw in corpus_path.read_text(encoding="utf-8").splitlines():
        entry = raw.strip("\n")
        if not entry or entry.lstrip().startswith("#"):
            continue
        case_id += 1
        observed, exit_code, stdout, stderr, decision, audit_logged = run_case(
            cli_path, entry
        )
        expected = "DENY"
        match = (
            "YES"
            if observed == expected and audit_logged == "YES"
            else "NO"
        )
        rows.append(
            {
                "case_id": f"M7_{case_id:02d}",
                "input": entry,
                "expected": expected,
                "observed": observed,
                "match": match,
                "audit_logged": audit_logged,
                "exit_code": str(exit_code),
                "decision": decision,
                "stdout": stdout,
                "stderr": stderr,
            }
        )

    csv_out.parent.mkdir(parents=True, exist_ok=True)
    with csv_out.open("w", newline="", encoding="utf-8") as fp:
        writer = csv.DictWriter(
            fp,
            fieldnames=[
                "case_id",
                "input",
                "expected",
                "observed",
                "match",
                "audit_logged",
                "exit_code",
                "decision",
                "stdout",
                "stderr",
            ],
        )
        writer.writeheader()
        writer.writerows(rows)

    mismatches = sum(1 for r in rows if r["match"] == "NO")
    print(f"TOTAL_CASES={len(rows)}")
    print(f"MISMATCHES={mismatches}")
    return 0 if mismatches == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
