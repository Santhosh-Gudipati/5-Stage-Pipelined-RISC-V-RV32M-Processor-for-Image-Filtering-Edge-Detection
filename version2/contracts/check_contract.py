#!/usr/bin/env python3
"""Hash and semantic consistency checks for G18-IF v2.0."""
import hashlib,re,sys
from pathlib import Path
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE))
import g18_contract as C

def main():
    failures=[]
    for line in (HERE/'SHA256SUMS').read_text().splitlines():
        expected,name=line.split()
        p=HERE/name
        actual=hashlib.sha256(p.read_bytes().replace(b'\r\n',b'\n')).hexdigest()
        if actual!=expected:failures.append('checksum '+name)
    vh=(HERE/'g18_contract.vh').read_text()
    header=(HERE/'g18_contract.h').read_text()
    for name,want in [('IMG_IN_BASE',0x20000),('IMG_HW_BASE',0x24000),
                      ('IMG_SW_BASE',0x28000),('IMG_SIZE',12288)]:
        v=re.search(r'G18_'+name+r"\s*=\s*32'h([\da-fA-F_]+)",vh)
        c=re.search(r'#define\s+G18_'+name+r'\s+(0x[\da-fA-F]+|\d+)u',header)
        if not v or int(v[1].replace('_',''),16)!=want:failures.append('Verilog '+name)
        if not c or int(c[1],0)!=want:failures.append('C '+name)
        if getattr(C,name)!=want:failures.append('Python '+name)
    for name,want in [('DMEM_BASE',0x10000),('DMEM_SIZE',0x8000),
                      ('IMEM_BASE',0),('IMEM_SIZE',0x8000)]:
        v=re.search(r'G18_'+name+r"\s*=\s*32'h([\da-fA-F_]+)",vh)
        if not v or int(v[1].replace('_',''),16)!=want:failures.append(name)
    if C.RGB_BYTES!=3*C.IMG_PIXELS or C.ACC_FORMAT!=0x20:failures.append('RGB layout')
    commands=[C.CMD_PING,C.CMD_UPLOAD,C.CMD_COEFFS,C.CMD_RUN,C.CMD_TESTS,
              C.CMD_UPLOAD_RGB,C.CMD_RUN_RGB]
    if len(set(commands))!=len(commands):failures.append('command collision')
    if failures:
        print('FAIL contract:',', '.join(failures));return 1
    print('PASS contract: G18-IF v2.0 hashes, cross-language map and protocol commands')
    return 0

if __name__=='__main__':raise SystemExit(main())
