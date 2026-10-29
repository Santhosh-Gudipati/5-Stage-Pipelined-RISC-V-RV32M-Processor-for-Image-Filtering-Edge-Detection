#!/usr/bin/env python3
"""Run actual C RGB arithmetic against independent Python golden bytes.
This is a native C arithmetic test, distinct from the CPU-on-RTL integration.
"""
from pathlib import Path
import ctypes,json,subprocess,sys
R=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(R/'reference'))
from rgb_oracle import filter_rgb

class Config(ctypes.Structure):
    _fields_=[('mode',ctypes.c_uint32),('shift',ctypes.c_uint32),
              ('threshold',ctypes.c_uint32),('coeff',ctypes.c_int8*9)]

def main():
    out=R/'build/native';out.mkdir(parents=True,exist_ok=True)
    lib=out/'rgb_math.so'
    subprocess.run(['gcc','-shared','-fPIC','-O2','-Wall','-Wextra','-Werror',
                    '-DG18_NATIVE','-Ifirmware/include','-Icontracts',
                    'firmware/src/workloads.c','-o',str(lib)],cwd=R,check=True)
    fn=ctypes.CDLL(str(lib)).software_filter_rgb
    ByteArray=ctypes.c_uint8*12288
    fn.argtypes=[ctypes.POINTER(ctypes.c_uint8),ctypes.POINTER(ctypes.c_uint8),ctypes.POINTER(Config)]
    checked=0
    for case in json.loads((R/'sim/rgb/cases.json').read_text()):
        idx=case['index']
        source=bytes(int(v,16) for v in (R/f'sim/rgb/input_{idx}.mem').read_text().split())
        expected=filter_rgb(source,case['mode'],case['shift'],case['threshold'],case['coeffs'])
        saved=bytes(int(v,16) for v in (R/f'sim/rgb/output_{idx}.mem').read_text().split())
        assert saved==expected,case['name']+' stale golden'
        cfg=Config(case['mode'],case['shift'],case['threshold'],(ctypes.c_int8*9)(*case['coeffs']))
        dst=ByteArray();fn(ByteArray.from_buffer_copy(source),dst,ctypes.byref(cfg))
        assert bytes(dst)==expected,case['name']+' C mismatch'
        print('PASS RGB C/oracle:',case['name'])
        checked+=len(expected)
    print(f'PASS RGB native C and golden reproduction: {checked} output samples')
    return 0

if __name__=='__main__':raise SystemExit(main())
