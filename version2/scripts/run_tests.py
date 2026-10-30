#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Execute Verilog-2005 regressions; every error, missing PASS, or timeout fails."""
from pathlib import Path
import argparse,json,os,re,subprocess,sys,time
R=Path(__file__).resolve().parents[1];os.chdir(R)
p=argparse.ArgumentParser();p.add_argument('tests',nargs='*');p.add_argument('--vcd',action='store_true');a=p.parse_args()
# Missing, truncated or malformed input/golden files must fail before simulation.
for line in (R/'scripts/memory_files.tsv').read_text().splitlines():
    name, size = line.split()
    words=(R/name).read_text().split()
    if len(words)!=int(size) or not all(re.fullmatch(r'[0-9a-fA-F]{1,8}',w) for w in words):
        raise SystemExit('Bad memory file: '+name)
counts=json.loads((R/'sim/cases.json').read_text())
rtl=sorted(str(x.relative_to(R)) for x in (R/'rtl').rglob('*.v'))
incs=['-Irtl/Santhosh','-Icontracts','-Isim']
tests=['muldiv','filter','cpu','neighbors','fabric','system','board','soc_fault','rgb_fabric','rgb_system']
selected=a.tests or tests
if set(selected)-set(tests):raise SystemExit('Unknown test name')
(R/'build').mkdir(exist_ok=True);(R/'reports/executed').mkdir(exist_ok=True)
results=[]
for name in selected:
    command=[sys.executable,'-m','verilator','--binary','--timing','--language','1364-2005',
        '-MAKEFLAGS','CFG_CXXFLAGS_PCH_I=-include','--top-module','tb_'+name,'--Mdir','build/'+name,'-j','2','-Wno-fatal',*incs]
    if a.vcd:command+=['--trace']
    command+=rtl+['sim/tb_'+name+'.v']
    if name=='board':command+=['sim/models/MMCME2_BASE.v','sim/models/BUFG.v']
    out=R/'reports/executed'/('compile_'+name+'.log')
    with out.open('w') as f:build=subprocess.run(command,stdout=f,stderr=subprocess.STDOUT,timeout=300)
    if build.returncode:raise SystemExit('Compilation failed: '+str(out))
    runs=[[]]
    if name=='cpu':runs=[[f'+PROG={n}',f'+WAIT={w}'] for n in counts['programs'] for w in [0,3]]
    if name=='soc_fault':runs=[['+CASE=fetch'],['+CASE=data']]
    for plusargs in runs:
        label=name+('_'+'_'.join(x[1:].replace('=','_') for x in plusargs) if plusargs else '')
        cmd=[str(R/'build'/name/('Vtb_'+name)),*plusargs]+(['+VCD'] if a.vcd else [])
        begin=time.monotonic()
        # Capture before installing the log: no partially written success log,
        # and no long-lived simulator handle to a user-visible report file.
        logfile=R/'reports/executed'/(label+'.log')
        try:
            result=subprocess.run(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,
                                  text=True,timeout=600)
        except subprocess.TimeoutExpired as error:
            partial=error.stdout or b''
            logfile.write_text(partial.decode(errors='replace') if isinstance(partial,bytes) else partial)
            raise SystemExit('Timeout: '+label)
        text=result.stdout
        logfile.write_text(text)
        m=re.findall(r'Total tests: (\d+), Passed: (\d+), Failed: (\d+)',text)
        ok=result.returncode==0 and bool(m) and int(m[-1][2])==0 and int(m[-1][0])>0 and 'FAIL:' not in text
        total,passed,failed=map(int,m[-1]) if m else (0,0,1)
        row={'name':label,'passed':ok,'total_checks':total,'passed_checks':passed,'failed_checks':failed,'seconds':round(time.monotonic()-begin,3)}
        results.append(row)
        print(('PASS' if ok else 'FAIL')+': '+label+f' ({passed}/{total} checks)',flush=True)
        (R/'reports/executed/results.json').write_text(json.dumps(results,indent=2))
        if not ok:raise SystemExit('Failure: inspect reports/executed/'+label+'.log')
print('Total tests: %d, Passed: %d, Failed: %d'%(len(results),sum(x['passed'] for x in results),sum(not x['passed'] for x in results)))
print('Individual checks: %d'%sum(x['total_checks'] for x in results))
