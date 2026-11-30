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

For each required scenario, follow its corresponding SEED handout and use that
handout's isolated setup. Save a PCAP and document the expected property, the
observed event, and a countermeasure.

- [ ] ARP cache poisoning observation (`Labsetup_ARP/`)
- [ ] ICMP redirect observation (`Labsetup_ICMP/`)
- [ ] TCP reset observation (`Labsetup_TCP/`)
- [ ] TCP session-hijacking observation; confirm with the instructor whether
  the Mitnick variant is required (`Labsetup_Mitnick/`)
- [ ] Verify which exact tasks the instructor expects from each SEED handout;
  the project requires the scenarios, not automatically every task in each
  handout.

## R3 / T2 — Investigate one anomaly

Complete after collecting R2 captures. T2 is the evidence/test for this R3
investigation; it is not a separate attack or a remediation task.

- [ ] Select one anomaly from an R2 capture (or a provided capture).
- [ ] State the symptom and a testable hypothesis for its cause.
- [ ] Perform a discriminating test that can confirm or refute the hypothesis.
- [ ] Record addresses, timestamps, counters, interpretation, and conclusion.
- [ ] Explain the limits of what the capture can establish.
- [ ] Save the capture, measurements, and investigation note in the repository.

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
