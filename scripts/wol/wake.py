#!/usr/bin/env python3
"""Send a Wake-on-LAN magic packet. Usage: wake.py AA:BB:CC:DD:EE:FF [broadcast-address]. Standard library only."""

import re
import socket
import sys

if len(sys.argv) < 2:
    sys.exit("usage: wake.py MAC [broadcast-address]")
mac = sys.argv[1].replace(":", "").replace("-", "").lower()
if re.fullmatch(r"[0-9a-f]{12}", mac) is None:
    sys.exit("wake.py: the MAC address must have 12 hex digits")
broadcast = sys.argv[2] if len(sys.argv) > 2 else "255.255.255.255"
packet = b"\xff" * 6 + bytes.fromhex(mac) * 16
with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)
    for port in (9, 7):
        for _ in range(3):
            sock.sendto(packet, (broadcast, port))
print("Magic packet sent.")
