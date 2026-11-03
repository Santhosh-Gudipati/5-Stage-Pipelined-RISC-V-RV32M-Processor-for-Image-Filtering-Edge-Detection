#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Recompute supplied golden data with the included independent ISA/math models.
Never reads simulation output. Cases file describes INPUT configurations only.
"""
from pathlib import Path
import json,sys
R=Path(__file__).resolve().parents[1];sys.path.insert(0,str(R/'reference'))
from rv32im_iss import Machine,rv32m
from filter_oracle import window_result,postprocess,filter_frame
sys.path.insert(0,str(R/'contracts'))
import g18_contract as C
G=R/'sim/golden'
def words(name):return [int(x,16) for x in (G/name).read_text().split()]
def signed(x):return x-(1<<32) if x&(1<<31) else x
def require(ok,what):
    if not ok:raise SystemExit('FAIL golden reproduction: '+what)
checks=0
v=words('muldiv.mem')
for i in range(0,len(v),4):require(rv32m(*v[i:i+3])==v[i+3],f'M vector {i//4}')
checks+=len(v)//4
v=words('datapath.mem')
for i in range(0,len(v),25):
    out=window_result(*v[i:i+3],[signed(x) for x in v[i+3:i+12]],v[i+12:i+21])
    require(tuple(x&0xffffffff for x in out)==tuple(v[i+21:i+24]),f'datapath {i//25}')
checks+=len(v)//25
v=words('postproc.mem')
for i in range(0,len(v),6):require(postprocess(*v[i:i+3],signed(v[i+3]),signed(v[i+4]))==v[i+5],f'postproc {i//6}')
checks+=len(v)//6
for l in (R/'sim/frame_cases.txt').read_text().splitlines():
    name,image,*params=l.split();mode,shift,threshold,*coeff=map(int,params)
    out=filter_frame(words(image+'_in.mem'),mode,shift,threshold,coeff,width=C.IMG_WIDTH,height=C.IMG_HEIGHT)
    require(list(out)==words(name+'_out.mem'),name);checks+=C.IMG_PIXELS
for image in ['stored','noise']:
    out=filter_frame(words(image+'_in.mem'),3,3,128,[-1,2,-1,2,5,2,-1,2,-1],width=C.IMG_WIDTH,height=C.IMG_HEIGHT)
    require(list(out)==words(image+'_custom_out.mem'),image+' custom');checks+=C.IMG_PIXELS
for name in json.loads((R/'sim/cases.json').read_text())['programs']:
    m=Machine(words('cpu_'+name+'.mem'));fault=m.run()
    require([*fault,len(m.trace)]==words('cpu_'+name+'_end.mem'),name+' stop')
    require([x for row in m.trace for x in row]==words('cpu_'+name+'_trace.mem'),name+' trace')
    require([int.from_bytes(m.ram[i:i+4],'little') for i in range(0,len(m.ram),4)]==words('cpu_'+name+'_data.mem'),name+' final RAM')
    checks+=len(m.trace)+len(m.ram)//4
for name in ['fetch','data']:
    m=Machine(words('soc_'+name+'.mem'));m.RAM_SIZE=32768;m.ram=bytearray(32768)
    fault=m.run()
    require([*fault,len(m.trace),0]==words('soc_'+name+'_end.mem'),'SoC '+name+' boundary fault')
    checks+=4
print(f'PASS: golden reproduction ({checks} values/records checked, no RTL output used)')
