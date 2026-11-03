#!/usr/bin/env python3
"""Check preserved modules, geometry, contract agreement and boot-image identity."""
from pathlib import Path
import hashlib
import json
import re
import struct
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent
sys.path.insert(0, str(ROOT / "contracts"))
import g18_contract as C


def require(condition, message):
    if not condition:
        raise SystemExit("FAIL upgrade consistency: " + message)


manifest = json.loads((ROOT / "docs/upgrade_preserved_sources.json").read_text())
for name, expected in manifest["files"].items():
    require(hashlib.sha256((REPO / name).read_bytes().replace(b'\r\n', b'\n')).hexdigest() == expected,
            "protected source changed: " + name)
mul = (ROOT / "rtl/Santhosh/cpu_muldiv.v").read_text()
divider = mul[mul.index("                S_DIV: begin"):]
require(hashlib.sha256(divider.encode()).hexdigest() == manifest["divider_state_logic_sha256"],
        "divider state logic changed")
require(mul == (REPO / "standalone/Santhosh/rtl/cpu_muldiv.v").read_text(),
        "integrated and standalone multipliers differ")
require((C.IMG_WIDTH, C.IMG_HEIGHT, C.IMG_PIXELS) == (256, 256, 65536), "Python geometry")
expected = {"G18_IMG_WIDTH": 256, "G18_IMG_HEIGHT": 256, "G18_IMG_PIXELS": 65536,
            "G18_IMG_IN_BASE": 0x20000, "G18_IMG_HW_BASE": 0x30000, "G18_IMG_SW_BASE": 0x40000}
for extension in ("h", "vh"):
    text = (ROOT / ("contracts/g18_contract." + extension)).read_text()
    for name, value in expected.items():
        pattern = (rf"#define\s+{name}\s+(0x[0-9a-fA-F]+|[0-9]+)u" if extension == "h"
                   else rf"\b{name}\s*=\s*(32'h[0-9a-fA-F_]+|[0-9]+)")
        match = re.search(pattern, text)
        require(match is not None, "missing constant " + name)
        token = match[1].replace("_", "").replace("32'h", "0x")
        require(int(token, 0) == value, extension + " " + name)
subprocess.run([sys.executable, str(ROOT / "contracts/check_contract.py")], check=True)

# Ensure the supplied ELF and synthesis/simulation memory images are the same
# firmware, including initialized data. This detects accidentally stale images.
elf = (ROOT / "firmware/firmware.elf").read_bytes()
require(elf[:6] == b"\x7fELF\x01\x01", "ELF32 little-endian required")
header = struct.unpack_from("<HHIIIIIHHHHHH", elf, 16)
require(header[1] == 243 and header[3] == 0, "RISC-V machine and reset entry")
for name, base in (("imem", 0), ("dmem", 0x10000)):
    expected_bytes = bytearray(32768)
    for i in range(header[9]):
        kind, offset, address, _, size, memory_size, _, _ = struct.unpack_from(
            "<IIIIIIII", elf, header[4] + i * header[8])
        if kind == 1 and base <= address < base + len(expected_bytes):
            require(address + memory_size <= base + len(expected_bytes), "ELF region overflow")
            expected_bytes[address-base:address-base+size] = elf[offset:offset+size]
    words = (ROOT / f"firmware/{name}.mem").read_text().split()
    actual = b"".join(int(w, 16).to_bytes(4, "little") for w in words)
    require(actual == expected_bytes, name + " differs from ELF")
require(len((ROOT / "firmware/stored_image.mem").read_text().split()) == 16384,
        "256x256 image initialization length")
print(f"PASS: upgrade consistency ({len(manifest['files'])} protected source files, "
      "unchanged divider, synchronized contracts, ELF and memory images)")
