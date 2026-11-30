#!/usr/bin/env bash
set -euo pipefail

# Correct ruleset aligned to R5 policy properties P1..P5.

iptables -F
iptables -X
iptables -Z

iptables -P INPUT ACCEPT
iptables -P OUTPUT ACCEPT
iptables -P FORWARD DROP

# P2: allow stateful return traffic only.
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# P3: only authorized NEW ICMP flow.
iptables -A FORWARD -s 10.9.0.5 -d 192.168.60.5 -p icmp --icmp-type echo-request \
  -m conntrack --ctstate NEW -j ACCEPT

# P5: log all refused forwarded traffic.
iptables -A FORWARD -m limit --limit 20/min --limit-burst 20 -j LOG \
  --log-prefix "FW_DROP_FIXED " --log-level 4

# P1 + P4: deny everything else.
iptables -A FORWARD -j DROP
