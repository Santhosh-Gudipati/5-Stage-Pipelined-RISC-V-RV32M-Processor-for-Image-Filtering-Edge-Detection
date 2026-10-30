#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Compile the RGB-capable production C firmware and serialize ELF32 load segments to memory.
GCC is preferred; --zig permits the actual alternative compiler used here.
"""
from pathlib import Path
import argparse, hashlib, json, os, shutil, struct, subprocess, sys
R = Path(__file__).resolve().parents[1]
p = argparse.ArgumentParser()
p.add_argument('--zig', action='store_true')
a = p.parse_args()
os.chdir(R)
sources = ['firmware/start.S'] + ['firmware/src/'+n+'.c' for n in
    ['main','startup','protocol','measure','accel_driver','workloads','uart','m_check']]
flags = ['-mabi=ilp32','-O2','-ffreestanding','-fno-builtin','-nostdlib',
         '-msmall-data-limit=0','-mno-relax','-std=c11','-Wall','-Wextra','-Werror',
         '-Ifirmware/include','-Icontracts']
if a.zig:
    command = [sys.executable,'-m','ziglang','cc','-target','riscv32-freestanding-none',
               '-mcpu=generic_rv32+m',*flags,'-Wl,-T,firmware/link.ld',*sources,
               '-o','firmware/firmware.elf']
else:
    compiler = os.environ.get('RISCV_GCC') or shutil.which('riscv64-unknown-elf-gcc') or shutil.which('riscv32-unknown-elf-gcc')
    if not compiler: raise SystemExit('ERROR: RISC-V GCC missing. Install it or explicitly use --zig. No fake output generated.')
    command = [compiler,'-march=rv32im',*flags,'-fno-tree-loop-distribute-patterns',
               '-nostartfiles','-Tfirmware/link.ld',*sources,'-o','firmware/firmware.elf']
result = subprocess.run(command, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
(R/'reports/firmware_build.log').write_text('COMMAND: '+ ' '.join(command)+'\n'+result.stdout)
print(result.stdout,end='')
if result.returncode:raise SystemExit(result.returncode)
b = (R/'firmware/firmware.elf').read_bytes()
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
assert mops==set(range(8)),mops
for name,data in [('imem',imem),('dmem',dmem)]:
    (R/'firmware'/f'{name}.mem').write_text(''.join(f'{int.from_bytes(data[i:i+4],"little"):08x}\n' for i in range(0,len(data),4)))
(R/'reports/firmware_provenance.json').write_text(json.dumps({'command':command,'compiler':'Zig 0.13.0 Clang' if a.zig else command[0],
    'elf_sha256':hashlib.sha256(b).hexdigest(),'text_bytes':text_end,'m_operations':sorted(mops),'entry':h[3]},indent=2))
print(f'PASS: firmware build, {text_end} text bytes, RV32IM, eight M encodings, ELF32 entry zero')
