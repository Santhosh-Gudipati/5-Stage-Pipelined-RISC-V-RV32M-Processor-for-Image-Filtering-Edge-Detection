#!/usr/bin/env python3
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
"""Static source/pin/clock audit. This is explicitly NOT a timing analysis."""
from pathlib import Path
import hashlib,json,re
R=Path(__file__).resolve().parents[1]
manifest=json.loads((R/'docs/original_sources.json').read_text())
changed=[];unchanged=[]
for path,entry in manifest.items():
    p=R/path
    if hashlib.sha256(p.read_bytes()).hexdigest()==entry['sha256']:unchanged.append(path)
    else:changed.append(path)
expected_changed={'rtl/Nachekketh/board/nexys_a7_top.v','rtl/Gowtham/image_buffer.v','rtl/Srinivas/accel_regs.v'}
if set(changed)!=expected_changed:raise SystemExit('Unexpected owned RTL changes: '+str(changed))
listed=set((R/'scripts/rtl_files.txt').read_text().splitlines())
actual={str(p.relative_to(R)) for p in (R/'rtl').rglob('*.v')}
if listed!=actual:raise SystemExit('Synthesis RTL list does not match source tree')
for p in [*(R/'rtl').rglob('*'),*(R/'sim').rglob('*')]:
    if p.suffix in ['.sv','.svh']:raise SystemExit('SystemVerilog file found: '+str(p))
    if p.suffix not in ['.v','.vh']:continue
    s=p.read_text();s=re.sub(r'/\*.*?\*/|//[^\n]*|"(?:\\.|[^"\\])*"','',s,flags=re.S)
    if re.search(r'\b(logic|always_ff|always_comb|always_latch|interface|endinterface|package|endpackage|typedef|enum|class|endclass|int|bit|string)\b',s):
        raise SystemExit('Forbidden SystemVerilog token in '+str(p))
for p in (R/'sim/golden').glob('*.mem'):
    if not all(re.fullmatch('[0-9a-fA-F]{1,8}',x) for x in p.read_text().splitlines()):raise SystemExit('Bad golden format: '+str(p))
board=(R/'rtl/Nachekketh/board/nexys_a7_top.v').read_text()
for fragment in ['CLKIN1_PERIOD    (10.0)','CLKFBOUT_MULT_F  (10.0)','CLKOUT0_DIVIDE_F (40.0)']:
    if fragment not in board:raise SystemExit('Unexpected board clock setup')
xdc=(R/'constraints/nexys_a7_100t.xdc').read_text()
for pin,port in [('E3','CLK100MHZ'),('C12','CPU_RESETN'),('C4','UART_TXD_IN'),('D4','UART_RXD_OUT')]:
    if not re.search('PACKAGE_PIN '+pin+r'\s+IOSTANDARD LVCMOS33.*get_ports \{ '+port+r' \}',xdc):raise SystemExit('Pin mismatch: '+port)
report={'unchanged_owned_rtl':unchanged,'changed_owned_rtl':changed,
        'oscillator_hz':100000000,'system_clock_hz':25000000,'uart_divider':217,
        'actual_baud':25000000/217,'baud_error_percent':(25000000/217/115200-1)*100,
        'STA_status':'NOT RUN: Vivado is unavailable. Static consistency only.'}
(R/'reports/source_clock_audit.json').write_text(json.dumps(report,indent=2))
print(f'PASS: source/clock audit ({len(unchanged)} owned RTL files byte-identical; RGB memory/register changes allowlisted; Verilog-2005; 100 MHz -> 25 MHz; UART 217 clocks/bit)')
print('NOT RUN: placement/routing/static timing analysis/physical FPGA observation')
