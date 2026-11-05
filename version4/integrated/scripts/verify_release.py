#!/usr/bin/env python3
"""Verify delivered bytes; rebuilding/rerunning legitimately changes generated reports."""
from pathlib import Path
import hashlib
P=Path(__file__).resolve().parents[2]
checks=0
for line in (P/'RELEASE_SHA256SUMS').read_text().splitlines():
    expected,name=line.split(maxsplit=1); path=P/name
    if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest()!=expected:
        raise SystemExit('FAIL release hash: '+name)
    checks+=1
print(f'PASS release integrity: {checks} files')
