#!/usr/bin/env python3
"""Deterministic stimulus and independent goldens; never consumes RTL output."""
import json, sys
from pathlib import Path
R=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(R/'reference'))
from rgb_oracle import filter_rgb

def generate():
    g=R/'sim/rgb';g.mkdir(exist_ok=True)
    structured=bytes((r*13+c*7)%256 for r in range(64) for c in range(64)) + \
               bytes((r*31+c*3+67)%256 for r in range(64) for c in range(64)) + \
               bytes(((r^c)*11+149)%256 for r in range(64) for c in range(64))
    constant=bytes([37]*4096+[123]*4096+[255]*4096)
    white=bytes([255]*12288)
    identity=[0,0,0,0,1,0,0,0,0]
    signed=[-1,2,-1,2,5,2,-1,2,-1]
    configs=[('gaussian',0,0,128,identity,structured),
             ('sharpen',1,0,128,identity,structured),
             ('sharpen_shift',1,2,128,identity,structured),
             ('sobel',2,0,128,identity,structured),
             ('sobel_zero',2,0,0,identity,structured),
             ('sobel_high',2,0,2040,identity,structured),
             ('identity',3,0,128,identity,structured),
             ('custom_signed',3,3,128,signed,structured),
             ('custom_negative',3,0,128,[-128]*9,structured),
             ('custom_positive',3,0,128,[127]*9,structured),
             ('shift31',3,31,128,[127]*9,structured),
             ('constant',0,0,128,identity,constant)]
    for ch in range(3):
        isolated=bytes(v if i//4096==ch else 0 for i,v in enumerate(structured))
        configs.append((f'isolate{ch}',0,0,128,identity,isolated))
    configs.append(('white_sobel',2,0,128,identity,white))
    rows=[]
    for index,(name,mode,shift,threshold,kernel,source) in enumerate(configs):
        expected=filter_rgb(source,mode,shift,threshold,kernel)
        (g/f'input_{index}.mem').write_text(''.join(f'{v:02x}\n' for v in source))
        (g/f'output_{index}.mem').write_text(''.join(f'{v:02x}\n' for v in expected))
        (g/f'config_{index}.mem').write_text(''.join(f'{v&0xffffffff:08x}\n' for v in [mode,shift,threshold,*kernel]))
        rows.append(dict(index=index,name=name,mode=mode,shift=shift,threshold=threshold,coeffs=kernel))
    (g/'cases.json').write_text(json.dumps(rows,indent=2)+'\n')
    print(f'Prepared {len(rows)} RGB inputs and independent golden frames')

if __name__=='__main__':generate()
