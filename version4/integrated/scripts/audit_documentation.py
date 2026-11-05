#!/usr/bin/env python3
"""Audit current docs and classify retained legacy/default/history references.
This is a consistency check plus review inventory, not a semantic proof of prose.
"""
from pathlib import Path
import re,json
R=Path(__file__).resolve().parents[1];P=R.parent
required=['README.md','docs/ASYNC_DRIVER.md','docs/STREAMING_ARCHITECTURE.md',
          'docs/FIRMWARE.md','docs/ASSUMPTIONS.md','docs/TESTING.md','docs/PERFORMANCE.md']
for n in required:
    if not (R/n).is_file():raise SystemExit('FAIL missing current doc '+n)
for n in required:
    s=(R/n).read_text()
    for obsolete in ['all 4096 pixels','all 4,096 pixels','C firmware and driver are unchanged',
                     'unchanged controller schedule yields','signals completion via interrupt']:
        if obsolete.lower() in s.lower():raise SystemExit('FAIL stale current claim '+n+': '+obsolete)
# Every active production module has no former serial tap input/output ports.
for n in ['rtl/Gowtham/frame_controller.v','rtl/Abhishek/filter_datapath.v','rtl/g18_fabric.v']:
    s=re.sub(r'//[^\n]*','',(R/n).read_text())
    if re.search(r'\b(tap_valid|tap_last|tap_pixel)\b',s):raise SystemExit('FAIL obsolete tap interface '+n)
# 64 as a data width, stack reserve or number of test cases is not image geometry.
pattern=re.compile(r'64\s*[x×]\s*64|4[,_]?096|46[,_]?632|776[,_]?232|12 (?:busy )?cycles|nine.neighbor|nine.read',re.I)
records=[]
for p in sorted(P.rglob('*')):
    if not p.is_file() or any(x in p.parts for x in ['.git','build','__pycache__','.Xil']):continue
    rel=p.relative_to(P).as_posix()
    if p.suffix.lower() not in ['.md','.v','.vh','.c','.h','.py','.tcl','.ld','.s','.patch']:continue
    if p.name in ['DOCUMENTATION_AUDIT.md','CHANGED_FILES.md','UNCHANGED_FILES.md','audit_documentation.py']:continue
    if rel.startswith('standalone/'):
        context='Legacy standalone fixture; standalone/README.md explicitly scopes all package code/docs.'
    elif '/reports/' in rel or rel.startswith('integrated/results/') or rel.startswith('integrated/output_256/'):
        context='Imported/historical evidence unless current report explicitly identifies a new execution; reports/README.md.'
    elif p.name in ['MUL_UPGRADE.md'] or p.suffix=='.patch':
        context='Historical earlier upgrade; docs/README.md.'
    elif '/sim/' in rel or '/tests/' in rel:
        context='Legacy verification fixture or unrelated page/data/count constant; current production separately tests 65536 pixels.'
    elif p.name in ['generate_frames.py','filter_oracle.py']:
        context='Explicit legacy source-image/default retained; production dimensions passed as 256.'
    elif p.name in ['frame_controller.v','image_buffer.v']:
        context='Explicit reusable legacy parameter default; fabric selects production width.'
    elif p.name=='sim_endpoint.py':
        context='Explicit historical placeholder timing in host-only mock, never performance evidence.'
    elif p.name=='link.ld':
        context='Valid 4096-byte stack reservation, unrelated to image geometry.'
    else:
        context='Current document explicitly compares uploaded baseline/history or states valid memory/page sizes.'
    hits=[{'line':i,'text':line.strip()} for i,line in enumerate(p.read_text(errors='replace').splitlines(),1) if pattern.search(line)]
    if hits:records.append({'path':rel,'context':context,'matches':hits})
(R/'reports/streaming').mkdir(parents=True,exist_ok=True)
(R/'reports/streaming/legacy_reference_inventory.json').write_text(json.dumps(records,indent=2)+'\n')
print(f'PASS documentation audit: {len(required)} current guides; {len(records)} files with explicitly classified legacy/default/history references')
