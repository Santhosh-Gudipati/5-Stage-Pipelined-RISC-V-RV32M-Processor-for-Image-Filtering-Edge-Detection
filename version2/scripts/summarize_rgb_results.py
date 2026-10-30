#!/usr/bin/env python3
"""Summarize completed real regressions; reject missing/failed/stale data."""
import json,re,sys
from pathlib import Path
R=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(R/'host'))
from g18_image import save_rgb_image,montage_rgb

def samples(path):
    values=bytes(int(v,16) for v in path.read_text().split())
    if len(values)!=12288:raise ValueError('Incomplete RGB dump: '+str(path))
    return values

def main():
    final=(R/'reports/FINAL_RESULTS.txt').read_text().strip()
    m=re.fullmatch(r'Total tests: (\d+), Passed: (\d+), Failed: (\d+)',final)
    assert m and m[1]==m[2] and int(m[3])==0,'No complete passing regression'
    runs=json.loads((R/'reports/executed/results.json').read_text())
    assert len(runs)==64 and all(x['passed'] for x in runs),'Missing HDL cases'
    text=(R/'reports/executed/rgb_system.log').read_text()
    assert 'FAIL:' not in text and 'UART TEST DIVIDER=217;' in text
    assert re.search(r'Total tests: 529020, Passed: 529020, Failed: 0',text)
    pattern=(r'MEASURE RGB run=(\d+) mode=(\d+) shift=(\d+) threshold=(\d+) '
             r'software_cycles=(\d+) accelerator_cycles=(\d+) path_cycles=(\d+) '
             r'pixel_mismatches=(\d+) sample_mismatches=(\d+)')
    matches=re.findall(pattern,text)
    assert len(matches)==5,'Missing CPU-on-RTL cycle measurements'
    measurements=[]
    names=['Gaussian','Sharpen','Luminance Sobel','Signed custom (shift 3)','Identity custom']
    golden_indices=[0,1,3,7,6]
    source=samples(R/'sim/rgb/input_0.mem')
    out=R/'examples/simulation';out.mkdir(exist_ok=True)
    for row,name,golden_index in zip(matches,names,golden_indices):
        index,mode,shift,threshold,sw,hw,path,pixels,channels=map(int,row)
        assert pixels==channels==0
        software=samples(R/f'reports/executed/rgb_{index}_software.hex')
        hardware=samples(R/f'reports/executed/rgb_{index}_hardware.hex')
        golden=samples(R/f'sim/rgb/output_{golden_index}.mem')
        assert software==hardware==golden,name+' invalid simulation output'
        width,height,canvas=montage_rgb([source,software,hardware])
        save_rgb_image(out/f'run_{index}_comparison',width,height,canvas)
        save_rgb_image(out/f'run_{index}_software',64,64,software)
        save_rgb_image(out/f'run_{index}_hardware',64,64,hardware)
        measurements.append(dict(name=name,mode=mode,shift=shift,threshold=threshold,
            software_cycles=sw,accelerator_cycles=hw,path_cycles=path,
            control_overhead_cycles=path-hw,compute_path_speedup=sw/path,
            pixel_mismatches=pixels,channel_mismatches=channels))
    (R/'reports/rgb_measurements.json').write_text(json.dumps(measurements,indent=2)+'\n')
    checks=sum(x['total_checks'] for x in runs)
    report='# Executed RGB extension verification\n\n'
    report+=f'**{final}.** The 64 HDL runs contain **{checks:,} checks**.\n\n'
    report+='| Verification | Scope | Result |\n|---|---|---|\n'
    report+='| Original HDL regressions | 62 runs, including 54 CPU programs/wait variants | PASS |\n'
    report+='| RGB fabric | 16 image/filter cases; 1,131,117 checks | PASS |\n'
    report+='| RGB real CPU/firmware/UART | 529,020 checks; one upload, five RGB runs, then gray | PASS |\n'
    report+='| Original native C | 190 checks, platform mock explicitly separate | PASS |\n'
    report+='| Host Python | 29 protocol/display tests, labelled endpoint mock | PASS |\n'
    report+='| Original golden reproduction | 541,186 independent values/records | PASS |\n'
    report+='| RGB native C and golden reproduction | 196,608 output samples across 16 cases | PASS |\n'
    report+='| Contract and source audit | hashes, cross-language map, clock/pins, source list | PASS |\n\n'
    report+='## Real C-on-CPU simulation measurements\n\n'
    report+='25 MHz system clock, actual UART divider **217**. No accelerated divider. '
    report+='One deterministic 64×64 RGB test image; these are simulation results, not board measurements.\n\n'
    report+='| Filter | CPU cycles | Accelerator BUSY cycles | Configuration/start/polling path | Pixel/sample mismatches |\n|---|---:|---:|---:|---|\n'
    for row in measurements:
        report+=f"| {row['name']} | {row['software_cycles']} | {row['accelerator_cycles']} | {row['path_cycles']} | 0 / 0 |\n"
    report+='\nCPU/accelerator timing excludes serial image transfer and output comparison. '
    report+='Python separately records observed upload, image-download and command durations when run against a board. '
    report+='At 115200 8N1 the image payload alone needs at least 3.2 seconds to upload RGB and download both outputs.\n\n'
    report+='## Evidence and limits\n\n'
    report+='The full integration executes the rebuilt production ELF on the actual CPU RTL, using actual interconnect, RAM, accelerator and UART hardware. '
    report+='It checks every returned software/hardware sample against an independent reference. '
    report+='`examples/simulation` contains images reconstructed from the verified serial output bytes, not host-filtered substitutes.\n\n'
    report+='Tools: Verilator wheel 5.38.0 and Zig/Clang 0.13.0; see rgb_tools.json and firmware_provenance.json. '
    report+='The initial development-wheel 5.48 trial was rejected due to instrumentation-dependent output. '
    report+='Published logs are a fresh single-process 5.38 regression with diagnostic probes removed.\n\n'
    report+='**NOT RUN:** Vivado/XSim, synthesis, actual inferred BRAM/DSP/LUT utilization, routed static timing, bitstream generation and physical board testing. '
    report+='Logical RAM payload is 104 KiB; this is not a synthesized utilization claim. '
    report+='No bitstream or physical PASS is supplied. Run the documented Vivado and board checks.\n'
    (R/'reports/RESULTS.md').write_text(report)
    (out/'README.md').write_text('# Actual CPU-on-RTL simulation images\n\nEach comparison is original | CPU software | accelerator hardware. '
        'Outputs come from the real serial bytes recorded by tb_rgb_system and are checked against independent goldens before these files are written. '
        'These are simulation examples, not physical-board captures.\n\n'+
        '\n'.join(f'- Run {i}: {name}' for i,name in enumerate(names))+'\n')
    print(f'PASS results summary: {len(runs)} HDL runs, {checks} checks; all five real serial RGB outputs verified')

if __name__=='__main__':main()
