#!/usr/bin/env python3
"""
g18_host.py - Group 18 laptop utility (upload an image, run the filters,
show and save the results).                         Owner: Ambati N Nachekketh

Examples (Windows: use COM5 etc., Linux: /dev/ttyUSB1):

    python host/g18_host.py --port COM5 ping
    python host/g18_host.py --port COM5 tests
    python host/g18_host.py --port COM5 run --image photo.png --mode all
    python host/g18_host.py --port COM5 run --image photo.png --mode sobel --threshold 200
    python host/g18_host.py --port COM5 run --mode custom --coeffs "0,-1,0,-1,5,-1,0,-1,0"
    python host/g18_host.py --simulate run --image photo.pgm --mode all

--simulate uses a SIMULATED endpoint instead of a board (it returns the
inverted image, not real filtering) so you can try the tool without an FPGA.
"""
import argparse
import json
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent / "contracts"))

import g18_contract as C                                    # noqa: E402
from g18_image import (ascii_preview, load_image, montage, save_image,
                       load_rgb_image, montage_rgb, save_rgb_image)   # noqa: E402
from g18_protocol import DeviceError, G18Link, ProtocolError, TruncatedResponse  # noqa: E402

MODES = {name: number for number, name in enumerate(C.MODE_NAMES)}


def open_link(args):
    if args.simulate:
        from sim_endpoint import SimulatedFpga
        print("NOTE: using the SIMULATED endpoint - results are placeholders, not filtering.")
        return G18Link(SimulatedFpga(send_boot=True))
    if not args.port:
        raise SystemExit("Give --port (for example COM5 or /dev/ttyUSB1) or --simulate")
    try:
        import serial
    except ImportError:
        raise SystemExit("pyserial is needed: python -m pip install pyserial")
    port = serial.Serial(args.port, C.BAUD_RATE, bytesize=8, parity="N", stopbits=1,
                         timeout=args.timeout, write_timeout=args.timeout)
    time.sleep(0.1)
    port.reset_input_buffer()
    return G18Link(port)


def parse_coefficients(text):
    try:
        values = [int(part) for part in text.split(",")]
    except ValueError:
        raise SystemExit("--coeffs must be nine integers separated by commas")
    if len(values) != 9 or any(not -128 <= v <= 127 for v in values):
        raise SystemExit("--coeffs needs nine values in -128..127")
    return values


def command_run(link, args):
    rgb = args.color == "rgb"
    loader = load_rgb_image if rgb else load_image
    save = save_rgb_image if rgb else save_image
    assemble = montage_rgb if rgb else montage
    if args.image:
        pixels = loader(args.image)
        print(f"Loaded {args.image} as 64x64 {args.color}")
    else:
        pixels = bytes(((r * 3 + c * 2) % 256) for r in range(64) for c in range(64))
        if rgb:
            pixels += bytes((i*5+37)%256 for i in range(4096)) + bytes((i*11+91)%256 for i in range(4096))
        print("No --image given: using a built-in test gradient")

    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    save(out / "input", 64, 64, pixels)

    job_start = time.perf_counter()
    start = job_start
    (link.upload_rgb if rgb else link.upload)(pixels)
    upload_seconds = time.perf_counter() - start
    if args.coeffs:
        link.set_coefficients(parse_coefficients(args.coeffs))

    modes = ["gaussian", "sharpen", "sobel"] if args.mode == "all" else [args.mode]
    label = " [SIMULATED placeholder numbers]" if args.simulate else ""
    summary = {"simulated": bool(args.simulate),
               "color": args.color, "clock_hz": C.CLOCK_HZ, "baud": C.BAUD_RATE,
               "upload_seconds": round(upload_seconds, 3), "runs": []}
    all_good = True
    for name in modes:
        mode = MODES[name]
        shift = 4 if mode == C.MODE_GAUSSIAN else args.shift
        start = time.perf_counter()
        result = (link.run_rgb if rgb else link.run)(mode, shift, args.threshold)
        seconds = time.perf_counter() - start

        local = result.local_mismatches()
        speedup = (result.software_cycles / result.accelerator_path_cycles
                   if result.accelerator_path_cycles else 0.0)
        print(f"\n[{name}] software {result.software_cycles} cycles, accelerator "
              f"{result.accelerator_cycles} cycles (path {result.accelerator_path_cycles}), "
              f"speed-up {speedup:.2f}x{label}")
        print(f"[{name}] mismatches reported by FPGA: {result.mismatches}, "
              f"checked on laptop: {local}")
        if rgb:
            channels = result.local_channel_mismatches()
            print(f"[{name}] differing channel samples: {channels} (FPGA: {result.channel_mismatches})")
            if channels != result.channel_mismatches or result.status != 0:
                all_good = False
        if local != result.mismatches or local != 0:
            all_good = False

        save(out / f"{name}_software", 64, 64, result.software_image)
        save(out / f"{name}_accelerator", 64, 64, result.accelerator_image)
        width, height, canvas = assemble([pixels, result.software_image, result.accelerator_image])
        files = save(out / f"{name}_comparison", width, height, canvas)
        if args.preview:
            print(ascii_preview(result.accelerator_image[:4096]))
        if args.show and files[-1].suffix == ".png":
            from PIL import Image
            Image.open(files[-1]).show()

        summary["runs"].append({
            "filter": name, "mode": result.mode, "shift": result.shift,
            "threshold": result.threshold, "software_cycles": result.software_cycles,
            "accelerator_cycles": result.accelerator_cycles,
            "accelerator_path_cycles": result.accelerator_path_cycles,
            "fpga_mismatches": result.mismatches, "laptop_mismatches": local,
            "accelerator_control_overhead_cycles": result.accelerator_path_cycles-result.accelerator_cycles,
            "filtering_seconds_from_cycles": (result.software_cycles+result.accelerator_path_cycles)/C.CLOCK_HZ,
            "uart_download_min_seconds": (2*len(result.software_image)+4+(36 if rgb else 28))*10/C.BAUD_RATE,
            "transfer_and_run_seconds": round(seconds, 3),
            "uart_image_download_seconds": result.download_seconds,
            "header_wait_seconds": result.header_wait_seconds,
            "command_seconds": result.command_seconds,
            "fpga_channel_mismatches": result.channel_mismatches if rgb else result.mismatches,
            "laptop_channel_mismatches": result.local_channel_mismatches() if rgb else local})

    summary["job_seconds_from_upload_start"] = time.perf_counter()-job_start
    (out / "results.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(f"\nSaved images (input | software | accelerator) and results.json in {out}")
    return 0 if all_good else 3


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--port", help="serial port, e.g. COM5 or /dev/ttyUSB1")
    parser.add_argument("--simulate", action="store_true", help="use the simulated endpoint")
    parser.add_argument("--timeout", type=float, default=10.0, help="seconds per read")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("ping", help="check that the board answers")
    sub.add_parser("tests", help="show the start-up self-test results")
    run = sub.add_parser("run", help="upload an image and run filters")
    run.add_argument("--color", choices=["grayscale", "rgb"], default="grayscale",
                     help="grayscale (legacy) or FPGA-resident planar RGB")
    run.add_argument("--image", help="PNG/JPG/BMP (needs Pillow), PGM or 4096-byte .raw")
    run.add_argument("--mode", default="all", choices=["all", *C.MODE_NAMES])
    run.add_argument("--shift", type=int, default=0, help="0..31 (sharpen/custom)")
    run.add_argument("--threshold", type=int, default=128, help="0..65535 (Sobel)")
    run.add_argument("--coeffs", help="custom kernel: nine values -128..127, row by row")
    run.add_argument("--out", default="results", help="output folder")
    run.add_argument("--preview", action="store_true", help="print a text preview")
    run.add_argument("--show", action="store_true", help="open the comparison picture")
    args = parser.parse_args(argv)

    try:
        link = open_link(args)
        if args.command == "ping":
            link.ping()
            print("Board answered P18!")
            return 0
        if args.command == "tests":
            results = link.startup_tests()
            for key, value in results.items():
                print(f"{key:22s} {value}")
            return 0
        return command_run(link, args)
    except (ProtocolError, DeviceError, TruncatedResponse, ValueError) as error:
        print(f"ERROR: {error}")
        return 2


if __name__ == "__main__":
    sys.exit(main())
