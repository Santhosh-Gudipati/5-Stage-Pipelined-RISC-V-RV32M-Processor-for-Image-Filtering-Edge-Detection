#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Compile the RV32IM C firmware and serialize ELF32 load segments to memory.
GCC is preferred; --zig permits the actual alternative compiler used here.
"""
from pathlib import Path
import argparse, hashlib, json, os, shutil, struct, subprocess, sys
R = Path(__file__).resolve().parents[1]
p = argparse.ArgumentParser()
p.add_argument('--zig', action='store_true')
p.add_argument('--example', choices=['async'])
a = p.parse_args()
os.chdir(R)
sources = ['firmware/start.S'] + ['firmware/src/'+n+'.c' for n in
    ['main','startup','protocol','measure','accel_driver','workloads','uart','m_check']]
if a.example:
    sources[sources.index('firmware/src/main.c')] = 'firmware/examples/async_main.c'
output = R / ('firmware/examples/async' if a.example else 'firmware')
output.mkdir(parents=True, exist_ok=True)
elf_path = str(output.relative_to(R) / 'firmware.elf')
report_prefix = 'async_' if a.example else ''
flags = ['-mabi=ilp32','-O2','-ffreestanding','-fno-builtin','-nostdlib',
         '-msmall-data-limit=0','-mno-relax','-std=c11','-Wall','-Wextra','-Werror',
         '-Ifirmware/include','-Icontracts']
if a.zig:
    command = [sys.executable,'-m','ziglang','cc','-target','riscv32-freestanding-none',
               '-mcpu=generic_rv32+m',*flags,'-Wl,-T,firmware/link.ld',*sources,
               '-o',elf_path]
else:
    compiler = os.environ.get('RISCV_GCC') or shutil.which('riscv64-unknown-elf-gcc') or shutil.which('riscv32-unknown-elf-gcc')
    if not compiler: raise SystemExit('ERROR: RISC-V GCC missing. Install it or explicitly use --zig. No fake output generated.')
    command = [compiler,'-march=rv32im',*flags,'-fno-tree-loop-distribute-patterns',
               '-nostartfiles','-Tfirmware/link.ld',*sources,'-o',elf_path]
result = subprocess.run(command, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
(R/('reports/'+report_prefix+'firmware_build.log')).write_text('COMMAND: '+ ' '.join(command)+'\n'+result.stdout)
print(result.stdout,end='')
if result.returncode:raise SystemExit(result.returncode)
b = (output/'firmware.elf').read_bytes()
assert b[:6] == b'\x7fELF\x01\x01', 'Expected ELF32 little-endian'
h = struct.unpack_from('<HHIIIIIHHHHHH',b,16)
assert h[1] == 243 and h[3] == 0
imem=bytearray(32768);dmem=bytearray(32768);text_end=0
for i in range(h[9]):
    typ,off,va,pa,fs,ms,fl,al=struct.unpack_from('<IIIIIIII',b,h[4]+i*h[8])
    if typ!=1:continue
    if va<32768:
        assert va+ms<=32768
        imem[va:va+fs]=b[off:off+fs];text_end=max(text_end,va+fs)
    else:
        assert 0x10000<=va and va+ms<=0x18000
        dmem[va-0x10000:va-0x10000+fs]=b[off:off+fs]
words=[int.from_bytes(imem[i:i+4],'little') for i in range(0,text_end,4)]
assert all(w&3==3 for w in words),'Non-RV32 32-bit instruction found'
mops={((w>>12)&7) for w in words if (w&0x7f)==0x33 and w>>25==1}
assert mops <= set(range(8)),mops
if not a.example: assert mops==set(range(8)),mops
for name,data in [('imem',imem),('dmem',dmem)]:
    (output/f'{name}.mem').write_text(''.join(f'{int.from_bytes(data[i:i+4],"little"):08x}\n' for i in range(0,len(data),4)))
# Decode every executable word against the supported RV32I/M encodings.
# This rejects compressed, floating-point, CSR and custom instructions even
# if an unexecuted function were accidentally compiled with extra extensions.
def supported(w):
    op=w&127; f3=(w>>12)&7; f7=w>>25
    if op in (0x17,0x37,0x6f): return True
    if op==0x67: return f3==0
    if op==0x03: return f3 in (0,1,2,4,5)
    if op==0x23: return f3 in (0,1,2)
    if op==0x63: return f3 in (0,1,4,5,6,7)
    if op==0x13: return (f7==0 if f3==1 else f7 in (0,32) if f3==5 else True)
    if op==0x33: return f7 in (0,1) or (f7==32 and f3 in (0,5))
    if op==0x0f: return f3==0  # base FENCE (no FENCE.I)
    if op==0x73: return w in (0x73,0x100073)  # existing ECALL/EBREAK fault behaviour
    return False
assert all(supported(w) for w in words), 'Unsupported instruction extension in .text'
# Resolve the driver's private timing object for simulation-only observation;
# this does not add a CPU-visible peripheral or change the UART protocol.
sections=[struct.unpack_from('<IIIIIIIIII',b,h[5]+i*h[10]) for i in range(h[11])]
symbols={}
for sh in sections:
    if sh[1]!=2: continue
    strings=sections[sh[6]]; names=b[strings[4]:strings[4]+strings[5]]
    for off in range(sh[4],sh[4]+sh[5],sh[9]):
        name,va,size,info,other,index=struct.unpack_from('<IIIBBH',b,off)
        symbol=names[name:].split(b'\0',1)[0].decode()
        if symbol: symbols[symbol]=(va,size)
assert symbols['elapsed'][1]==20
(output/'driver_timing_addr.mem').write_text(f"{symbols['elapsed'][0]:08x}\n")
source_paths=[R/name for name in sources]+list((R/'firmware/include').glob('*.h'))+[R/'firmware/link.ld',R/'contracts/g18_contract.h']
provenance={'command':command,'compiler':'Zig 0.13.0 Clang' if a.zig else command[0],
    'elf_sha256':hashlib.sha256(b).hexdigest(),'text_bytes':text_end,'m_operations':sorted(mops),'entry':h[3],
    'data_bss_end':symbols['__bss_end'][0], 'stack_top':symbols['__stack_top'][0],
    'source_sha256':{str(p.relative_to(R)):hashlib.sha256(p.read_bytes()).hexdigest() for p in source_paths},
    'memory_sha256':{name:hashlib.sha256((output/name).read_bytes()).hexdigest() for name in ('imem.mem','dmem.mem')},
    'driver_timing_address':symbols['elapsed'][0]}
(R/('reports/'+report_prefix+'firmware_provenance.json')).write_text(json.dumps(provenance,indent=2)+'\n')
print(f'PASS: firmware build, {text_end} text bytes, supported RV32IM encodings only, {len(mops)} distinct M encodings, ELF32 entry zero')
