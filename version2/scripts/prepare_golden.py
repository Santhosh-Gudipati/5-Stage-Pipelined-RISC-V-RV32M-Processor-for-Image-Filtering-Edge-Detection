#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Formatting adapter for supplied independent golden data, never RTL outputs.
Run once during assembly with ../originals available. Delivered golden files do
not need regeneration to test. New frame goldens use direct 2D convolution.
"""
from pathlib import Path
import json, shutil
R=Path(__file__).resolve().parents[1];O=R.parent/'originals';G=R/'sim/golden'
def write(name,values):
    (G/name).write_text(''.join(f'{int(v)&0xffffffff:08x}\n' for v in values))
def original(person,package):return O/person/package
S=original('Santhosh','Santhosh_CPU');A=original('Abhishek','Abhishek_Filter_Datapath')
F=original('Srinivas','Srinivas_MMIO_Firmware')
counts={}
for dest,src in [('muldiv',S/'sim/vectors/muldiv_vectors.txt'),('datapath',A/'sim/vectors/datapath_vectors.txt'),('postproc',A/'sim/vectors/postproc_vectors.txt')]:
    rows=[l.split() for l in src.read_text().splitlines() if l.strip() and not l.startswith('#')]
    if dest=='muldiv':vals=[int(v,10 if i==0 else 16) for row in rows for i,v in enumerate(row)]
    else:vals=[int(v) for row in rows for v in row]
    write(dest+'.mem',vals);counts[dest]=len(rows);counts[dest+'_fields']=len(rows[0])
# Preserve provided decimal pixel values exactly, formatting them as hex for readmemh.
for f in (F/'firmware/tests/data').glob('*.txt'):
    if f.name in ['cases.txt','scalars.txt']:continue
    tokens=f.read_text().split()
    assert len(tokens)==4096 and all(0<=int(t)<=255 for t in tokens)
    write(f.stem+'.mem',[int(t) for t in tokens])
image=[int(x,16) for x in (G/'stored_in.mem').read_text().split()]
(R/'firmware/stored_image.mem').write_text(''.join(f'{sum(image[i+j]<<(8*j) for j in range(4)):08x}\n' for i in range(0,4096,4))+"00000000\n"*2048)
# Reuse CPU architectural reference output; convert row fields to one word/line.
programs=[]
for f in sorted((S/'sim/programs').glob('*_end.txt')):
    n=f.stem[:-4];programs.append(n)
    shutil.copy2(S/'sim/programs'/f'{n}.hex',G/f'cpu_{n}.mem')
    row=f.read_text().split();end=[int(row[0]),int(row[1],16),int(row[2])]
    write(f'cpu_{n}_end.mem',end)
    trace=[]
    for l in (S/'sim/programs'/f'{n}_trace.txt').read_text().splitlines():
        t=l.split();trace.extend([int(t[0],16),int(t[1],16),int(t[2]),int(t[3]),int(t[4],16)])
    write(f'cpu_{n}_trace.mem',trace)
    mem=[0]*16384
    for l in (S/'sim/programs'/f'{n}_mem.txt').read_text().splitlines():
        t=l.split();mem[int(t[0])]=int(t[1],16)
    write(f'cpu_{n}_data.mem',mem)
counts['programs']=programs
write('addresses.mem',range(4096))
write('coefficients.mem',[1,2,1,2,4,2,1,2,1])
write('uart.mem',[0,255,0x55,0xaa,1,0x80,0x18,0x7e]+list(range(16)))
# Static register/memory/control expected values used by the bus-master checks.
write('controls.mem',[0,1,2,3,4,5,6,64,128,255,0xffffffff,0xffffff80,0x11223344,0x11bb33dd,0x12345678,0xa5a5a5a5,102,4096,16,17,8,217])
write('boot.mem',[ord(c) for c in 'OK18'])
write('ping.mem',[ord(c) for c in 'P18!'])
write('startup.mem',[(-132)&0xffffffff,sum(image)//4096,0,0,0,0])
write('startup_bytes.mem',[x for w in [(-132)&0xffffffff,sum(image)//4096,0,0,0,0] for x in w.to_bytes(4,'little')])
write('tag_tests.mem',b'TST1');write('tag_result.mem',b'RES1');write('tag_upload.mem',b'UOK!');write('tag_coeff.mem',b'FOK!');write('tag_error.mem',b'ERR1')
# Explicit expected error responses in the firmware protocol.
write('error_unknown.mem',[2,0,0,0]);write('error_config.mem',[1,0,0,0])
# New custom frame: direct independent 2D implementation, including copied border.
k=[-1,2,-1,2,5,2,-1,2,-1];out=image.copy()
for row in range(1,63):
    for col in range(1,63):
        v=sum(image[(row+dr)*64+col+dc]*k[(dr+1)*3+dc+1] for dr in [-1,0,1] for dc in [-1,0,1])
        out[row*64+col]=min(255,max(0,v>>3))
write('stored_custom_out.mem',out);write('custom_coefficients.mem',k)
(R/'sim/cases.json').write_text(json.dumps(counts,indent=2))
(R/'sim/vector_counts.vh').write_text(''.join('localparam integer '+n.upper()+'_COUNT = '+str(counts[n])+';\n' for n in ['muldiv','datapath','postproc'])+ 'localparam integer DATAPATH_FIELDS = '+str(counts['datapath_fields'])+';\n'+ 'localparam integer POSTPROC_FIELDS = '+str(counts['postproc_fields'])+';\n')
print(counts)
