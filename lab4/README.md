# Lab 4 — Phase 1 checklist

This checklist tracks the Phase 1 network work. The assignment PDF and the
instructor-provided SEED handouts remain the source of truth for procedures.
Run scenario exercises only in their supplied, isolated lab environments.

## R1 / T1 — Capture and filtering

- [x] Start the project network in `Labsetup/`.
- [x] Capture ICMP traffic with a protocol BPF filter.
- [x] Capture traffic involving `10.9.0.5` with a host BPF filter.
- [x] Capture traffic for `192.168.60.0/24` with a subnet BPF filter.
- [ ] Open each PCAP in Wireshark and annotate it in the report: layer,
  relevant header fields, and what the capture shows.
- [ ] Keep the three PCAP files in the repository and prepare to show one
  filtered capture in Wireshark for the Phase 1 demo.

Confirmed capture files:

- `Labsetup/volumes/t1_protocol_icmp.pcap`
- `Labsetup/volumes/t1_host_10.9.0.5.pcap`
- `Labsetup/volumes/t1_subnet_192.168.60.0.pcap`

## R2 — Required network observations

The TA confirmed that one relevant successful experiment per listed scenario
is sufficient; completing every variation in each SEED handout is not required.
For each scenario, retain a PCAP and add a report-table row with the assumed
property, observed event, and countermeasure.

| Scenario | Experiment / capture status | Evidence still to include |
|---|---|---|
| ARP cache poisoning | Experiment performed. `Labsetup_ARP/volumes/arp_poisoning.pcap` exists and was inspected: it contains forged replies claiming `10.9.0.6` is at M's MAC (`02:42:0a:09:00:69`), as well as a later reply with B's real MAC. | Add the report row and explain the result accurately. If claiming A accepted/retained the false mapping, include the host neighbor-cache observation; the PCAP alone proves the forged replies were sent, not which mapping A retained. |
| ICMP redirect | Not assessed in this progress update. `Labsetup_ICMP/icmp_redirect.pcap` exists, but its relevant behavior has not been verified here. | Verify a successful redirect observation and that the capture demonstrates it; add the report row. |
| TCP reset | Experiment reported complete. `Labsetup_TCP/volumes/r2_rst.pcap` exists and was inspected: it contains RST packets from `10.9.0.6:40292` to `10.9.0.7:23`, followed by RST packets in the reverse direction. `Labsetup_TCP/volumes/tcp_reset.py` is present. | Add the report row. Include the TCP screenshots in the report/repository if they are not already saved there. |
| TCP session hijacking | Experiment reported complete. `Labsetup_TCP/volumes/r2_hijack.pcap` and `Labsetup_TCP/volumes/tcp_hijack.py` exist. The PCAP contains the injected `whoami > /tmp/hijack_result.txt` command in the Telnet stream. | Add the report row. Include the TCP screenshots and the reported server-side result (`seed`) in the report/repository; the result file itself was not independently checked during this review. |

The evidence files currently present in the repository are the PCAPs and TCP
scripts listed above. No screenshot/image files or completed R2 report table
were found under `lab4/` during this check.

## R3 / T2 — Investigate one anomaly

Selected anomaly: how a TCP server responds to forged RSTs with sequence
numbers that are valid, slightly ahead, or far outside the receive window.
The experimental work and script are reported complete; the captures and
script are present in the repository.

Environment: isolated SEED TCP lab; client `10.9.0.6`, server
`10.9.0.7:23` (Telnet); captures taken on Docker bridge
`br-b5557503fd2f`.

| Test | Capture | Forged RST sequence | Observed result |
|---|---|---:|---|
| Expected sequence | `Labsetup_TCP/volumes/r3_rst_valid.pcap` | `3121399314`; client source port `46970`, injected at `2026-12-03 22:20:58.028420` | The client RST is present. A later client data segment is followed by a server RST at `22:21:57.743403`; document the timing and avoid implying the server RST was immediate. |
| Expected + 400 | `Labsetup_TCP/volumes/r3_rst_in_window.pcap` | `649043296`; expected `649042896`; client source port `55676`, injected at `22:29:14.903718` | Server ACK at `22:29:14.903748` (30 microseconds later), consistent with the reported challenge ACK; subsequent Telnet data reportedly succeeded. |
| Far outside window | `Labsetup_TCP/volumes/r3_rst_out_window.pcap` | `1401778216`; expected `1301778216`; client source port `33090`, injected at `22:35:01.228963` | No server RST is reported for the injected packet; subsequent Telnet data reportedly succeeded. |

Script: `Labsetup_TCP/volumes/r3_tcp_reset.py`. It accepts a client port and
expected sequence number, then sends one of the three test cases.

### Remaining R3 work

- [ ] Write the report investigation: symptom, hypothesis, why the three tests
  discriminate among behaviors, interpretation, and evidence-based conclusion.
- [ ] Include a concise comparison table and selected packet excerpts with
  addresses, ports, sequence numbers, ACKs, and timestamps.
- [ ] Explain limits: the PCAP demonstrates packets and observed responses in
  this lab run, not general behavior for every OS/configuration or all TCP
  implementations.
- [ ] Save any screenshots/report evidence that are currently outside the repo.
- [ ] Reconcile the report's claimed outcomes with each PCAP, particularly the
  delay between the valid RST and the server RST in that capture.

T2 is the test evidence for this R3 investigation, not a separate attack or a
remediation task.

## R4 / T3 — Detection rule

- [ ] Write a Snort detection rule for the anomaly investigated in R3.
- [ ] Replay the faulty capture and a normal capture through the detector.
- [ ] Confirm an alert on the faulty capture and no alert on the normal capture.
- [ ] Identify signature-based or anomaly-based detection and discuss possible
  false positives.
- [ ] Save the rule and reproducible test output.
- [ ] Prepare to demonstrate the rule replay for the Phase 1 demo.

## Phase 1 handoff and demo

- [ ] Coordinate the shared network topology and test windows with the teammate
  working on R5–R8.
- [ ] Ensure both teammates can explain the complete Phase 1 work for the
  individual demo questions.
- [ ] Confirm the Phase 1 artifacts are in the repository before the
  `phase1` tag is created.
