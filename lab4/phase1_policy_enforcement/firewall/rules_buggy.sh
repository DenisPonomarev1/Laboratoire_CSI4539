#!/usr/bin/env bash
set -euo pipefail

# Intentionally buggy ruleset for R8/T7: allows too broad NEW traffic.

iptables -F
iptables -X
iptables -Z

iptables -P INPUT ACCEPT
iptables -P OUTPUT ACCEPT
iptables -P FORWARD DROP

# P2 (stateful return)
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# BUG: should allow only 10.9.0.5 -> 192.168.60.5 ICMP echo-request, but this
# allows the entire subnet pair for ICMP NEW traffic.
iptables -A FORWARD -s 10.9.0.0/24 -d 192.168.60.0/24 -p icmp --icmp-type echo-request \
  -m conntrack --ctstate NEW -j ACCEPT

# P5 (traceability for refusals)
iptables -A FORWARD -m limit --limit 20/min --limit-burst 20 -j LOG \
  --log-prefix "FW_DROP_BUGGY " --log-level 4
iptables -A FORWARD -j DROP
