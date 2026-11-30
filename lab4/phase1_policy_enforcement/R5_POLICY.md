# R5 - Filtering Policy (L4-A)

This policy is defined before any firewall rule and uses explicit numbered
properties.

## Context

- Segment A: `10.9.0.0/24`
- Segment B: `192.168.60.0/24`
- Router/firewall: `seed-router` (FORWARD chain)
- Principal hosts used in tests:
  - HostA: `10.9.0.5`
  - Host1: `192.168.60.5`
  - Host2: `192.168.60.6`
  - Host3: `192.168.60.7`

## Numbered policy properties

- P1 (default deny): Any forwarded packet that is not explicitly authorized is
  denied.
- P2 (stateful return): Packets in `ESTABLISHED` or `RELATED` state are allowed
  to return for already-opened authorized sessions.
- P3 (single authorized service): New traffic is allowed only from `10.9.0.5`
  to `192.168.60.5` for ICMP `echo-request`.
- P4 (deny all other NEW): Any other `NEW` forwarded flow is denied.
- P5 (traceability): Every denied packet is logged with a clear prefix.

## Organization choices compared

### Option A: blacklist + stateless

- Start permissive, then deny known bad patterns.
- Weakness: easy to miss unknown/edge traffic.
- Weakness: no connection tracking semantics for return traffic.

### Option B: whitelist + stateful (chosen)

- Start from deny-by-default and open only explicit required traffic.
- Uses `conntrack` states (`NEW`, `ESTABLISHED`, `RELATED`) for robust behavior.
- Easier to reason about and map to proof obligations.

## Justification of choice

Option B is chosen because it directly satisfies course requirements for
stateful filtering, default deny, and explicit traceability. It also aligns with
R7 (proof of whitelist + default deny) and simplifies R8 conformity checking.
