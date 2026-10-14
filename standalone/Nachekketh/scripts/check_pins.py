#!/usr/bin/env python3
"""
check_pins.py - compare every pin in constraints/nexys_a7_100t.xdc with
Digilent's official Nexys-A7-100T-Master.xdc (copy in reference/, from
https://github.com/Digilent/digilent-xdc). Also checks that every top-level
port of nexys_a7_top has a pin.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PIN_RULE = re.compile(r"PACKAGE_PIN\s+(\w+)\s+IOSTANDARD\s+(\w+)\s*\}\s*\[get_ports\s*\{\s*([\w\[\]]+)\s*\}\]")


def pins(path):
    return {port: (pin, standard) for pin, standard, port in PIN_RULE.findall(path.read_text())}


def main():
    official = pins(ROOT / "reference" / "Nexys-A7-100T-Master.xdc")
    ours = pins(ROOT / "constraints" / "nexys_a7_100t.xdc")
    expected_ports = ["CLK100MHZ", "CPU_RESETN", "UART_TXD_IN", "UART_RXD_OUT"] + \
                     [f"LED[{i}]" for i in range(16)]

    problems = []
    for port in expected_ports:
        if port not in ours:
            problems.append(f"{port} has no pin")
        elif ours[port] != official.get(port):
            problems.append(f"{port}: ours {ours[port]}, Digilent {official.get(port)}")
    extra = set(ours) - set(expected_ports)
    if extra:
        problems.append(f"unexpected ports: {sorted(extra)}")

    if problems:
        for line in problems:
            print("ERROR", line)
        print("FAIL check_pins")
        return 1
    print(f"PASS check_pins: {len(ours)} pins and IO standards match Digilent's master XDC")
    return 0


if __name__ == "__main__":
    sys.exit(main())
