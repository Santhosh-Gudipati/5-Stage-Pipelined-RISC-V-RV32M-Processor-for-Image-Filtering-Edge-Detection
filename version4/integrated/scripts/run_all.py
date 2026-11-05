#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Execute HDL, native C, host, and independent golden reproduction tests."""
from pathlib import Path
import json,re,subprocess,sys
R=Path(__file__).resolve().parents[1]
commands=[('hdl',['scripts/run_tests.py'],'all_tests_actual.log'),
          ('native',['scripts/native_tests.py'],'native_actual.log'),
          ('host',['host/tests/run_host_tests.py'],'host_actual.log'),
          ('golden',['scripts/verify_goldens.py'],'golden_reproduction_actual.log'),
          ('tcl_paths',['scripts/test_vivado_paths.py'],'tcl_paths_actual.log'),
          ('documentation',['scripts/audit_documentation.py'],'documentation_actual.log')]
runs=0;good=0;bad=0
for name,arguments,log in commands:
    with (R/'reports'/log).open('w') as out:
        result=subprocess.run([sys.executable,*arguments],cwd=R,stdout=out,stderr=subprocess.STDOUT)
    text=(R/'reports'/log).read_text()
    if name=='hdl':
        m=re.findall(r'Total tests: (\d+), Passed: (\d+), Failed: (\d+)',text)
        if not m:raise SystemExit('FAIL: HDL summary missing; inspect '+log)
        a,b,c=map(int,m[-1]);runs+=a;good+=b;bad+=c
    else:runs+=1;good+=int(result.returncode==0);bad+=int(result.returncode!=0)
    print(('PASS: ' if result.returncode==0 else 'FAIL: ')+name+'; '+log,flush=True)
    if result.returncode:raise SystemExit('Verification failed; inspect reports/'+log)
subprocess.run([sys.executable,'scripts/audit_sources.py'],cwd=R,check=True)
subprocess.run([sys.executable,'scripts/check_upgrade.py'],cwd=R,check=True)
summary=f'Total tests: {runs}, Passed: {good}, Failed: {bad}'
(R/'reports/FINAL_RESULTS.txt').write_text(summary+'\n')
print(summary)
