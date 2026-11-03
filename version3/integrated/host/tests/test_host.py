"""
test_host.py - unit tests for the laptop utility        Owner: Ambati N Nachekketh

All tests use the simulated serial endpoint (host/sim_endpoint.py); no
board and no serial port are needed. Expected values are written out by
hand here, not computed with the code under test.
"""
import struct
import sys
import tempfile
import unittest
from pathlib import Path

HOST = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(HOST))

import g18_host                                             # noqa: E402
import g18_contract as C
from g18_image import (load_image, montage, read_pgm, resize_area,  # noqa: E402
                       save_image, write_pgm)
from g18_protocol import (DeviceError, G18Link, ProtocolError,      # noqa: E402
                          TruncatedResponse, encode_coefficients, encode_run)
from sim_endpoint import SimulatedFpga                      # noqa: E402

try:
    import PIL  # noqa: F401
    HAVE_PILLOW = True
except ImportError:
    HAVE_PILLOW = False

IMAGE = bytes((i * 7) % 256 for i in range(C.IMG_PIXELS))


class Encoding(unittest.TestCase):
    def test_signed_coefficients(self):
        self.assertEqual(encode_coefficients([-128, -1, 0, 1, 127, -2, 2, -127, 64]),
                         bytes([0x80, 0xFF, 0x00, 0x01, 0x7F, 0xFE, 0x02, 0x81, 0x40]))

    def test_coefficient_errors(self):
        with self.assertRaises(ValueError):
            encode_coefficients([128] + [0] * 8)
        with self.assertRaises(ValueError):
            encode_coefficients([-129] + [0] * 8)
        with self.assertRaises(ValueError):
            encode_coefficients([0] * 8)
        with self.assertRaises(ValueError):
            encode_coefficients([0.5] + [0] * 8)

    def test_run_packet_little_endian(self):
        self.assertEqual(encode_run(2, 0, 300), b"R\x02\x00\x2c\x01")
        self.assertEqual(encode_run(3, 31, 65535), b"R\x03\x1f\xff\xff")
        for bad in [(4, 0, 0), (0, 32, 0), (0, 0, 65536), (0, 0, -1)]:
            with self.assertRaises(ValueError):
                encode_run(*bad)


class Session(unittest.TestCase):
    def full_session(self, device):
        link = G18Link(device)
        link.ping()
        tests = link.startup_tests()
        self.assertEqual(tests["dot_product"], 41)
        link.upload(IMAGE)
        link.set_coefficients([-1, -1, -1, -1, 8, -1, -1, -1, -1])
        self.assertEqual(device.coefficients, [-1, -1, -1, -1, 8, -1, -1, -1, -1])
        result = link.run(2, 0, 300)
        self.assertEqual((result.mode, result.threshold, result.shift), (2, 300, 0))
        self.assertEqual(result.software_image, bytes(255 - p for p in IMAGE))
        self.assertEqual(len(result.accelerator_image), C.IMG_PIXELS)
        self.assertEqual(result.local_mismatches(), result.mismatches)
        return link, result

    def test_normal_session_with_boot_banner(self):
        link, _ = self.full_session(SimulatedFpga(send_boot=True))
        self.assertTrue(link.boot_seen)

    def test_fragmented_responses(self):
        for seed in range(5):
            self.full_session(SimulatedFpga(fragment=True, seed=seed))

    def test_byte_order_of_upload(self):
        device = SimulatedFpga()
        G18Link(device).upload(IMAGE)
        self.assertEqual(device.image[:4], bytes([0, 7, 14, 21]))
        self.assertEqual(device.image[(C.IMG_PIXELS - 1)], ((C.IMG_PIXELS - 1) * 7) % 256)

    def test_mismatch_detection(self):
        device = SimulatedFpga(hw_errors=5)
        link = G18Link(device)
        link.upload(IMAGE)
        result = link.run(0, 4, 0)
        self.assertEqual(result.mismatches, 5)
        self.assertEqual(result.local_mismatches(), 5)


class Failures(unittest.TestCase):
    def test_truncated_in_payload(self):
        # 'RES1' + 28 bytes + 1000 of 131072 image bytes, then silence.
        device = SimulatedFpga(truncate_after=4 + 28 + 1000 + 4)   # +4 for UOK!
        link = G18Link(device)
        link.upload(IMAGE)
        with self.assertRaises(TruncatedResponse) as caught:
            link.run(0, 4, 0)
        self.assertEqual(caught.exception.received, 1000)
        self.assertEqual(caught.exception.expected, C.IMG_PIXELS)

    def test_no_answer_at_all(self):
        with self.assertRaises(TruncatedResponse):
            G18Link(SimulatedFpga(truncate_after=0)).ping()

    def test_wrong_tag(self):
        with self.assertRaises(ProtocolError):
            G18Link(SimulatedFpga(corrupt_tag=True)).ping()

    def test_device_error_bad_config(self):
        device = SimulatedFpga()
        link = G18Link(device)
        device.write(b"R" + struct.pack("<BBH", 7, 0, 0))     # bypass local checks
        with self.assertRaises(DeviceError) as caught:
            link.expect_tag(b"RES1")
        self.assertEqual(caught.exception.code, 1)

    def test_device_error_unknown_command(self):
        device = SimulatedFpga()
        device.write(b"?")
        with self.assertRaises(DeviceError) as caught:
            G18Link(device).expect_tag(b"P18!")
        self.assertEqual(caught.exception.code, 2)

    def test_upload_wrong_size(self):
        with self.assertRaises(ValueError):
            G18Link(SimulatedFpga()).upload(bytes(100))


class Images(unittest.TestCase):
    def test_pgm_round_trip_binary_and_text(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "a.pgm"
            write_pgm(path, C.IMG_WIDTH, C.IMG_HEIGHT, IMAGE)
            self.assertEqual(read_pgm(path), (C.IMG_WIDTH, C.IMG_HEIGHT, list(IMAGE)))
            text = Path(tmp) / "b.pgm"
            text.write_text("P2\n# comment\n3 2\n15\n0 15 5\n10 0 15\n")
            self.assertEqual(read_pgm(text), (3, 2, [0, 255, 85, 170, 0, 255]))

    def test_resize_area_average(self):
        # 128x128 checkerboard of 0/200 single pixels -> every 2x2 block averages to 100.
        board = [200 if (r + c) % 2 else 0 for r in range(128) for c in range(128)]
        self.assertEqual(set(resize_area(128, 128, board, 64, 64)), {100})
        # 192x64 horizontal blocks of three equal pixels keep their value.
        wide = [(c // 3) * 4 for r in range(64) for c in range(192)]
        self.assertEqual(resize_area(192, 64, wide, 64, 64)[:3], [0, 4, 8])

    def test_load_raw_and_pgm(self):
        with tempfile.TemporaryDirectory() as tmp:
            raw = Path(tmp) / "x.raw"
            raw.write_bytes(IMAGE)
            self.assertEqual(load_image(raw), IMAGE)
            big = Path(tmp) / "big.pgm"
            write_pgm(big, 128, 128, [50] * (128 * 128))
            self.assertEqual(load_image(big), bytes([50] * C.IMG_PIXELS))
            bad = Path(tmp) / "bad.raw"
            bad.write_bytes(bytes(10))
            with self.assertRaises(ValueError):
                load_image(bad)

    @unittest.skipUnless(HAVE_PILLOW, "Pillow not installed")
    def test_png_colour_to_gray(self):
        from PIL import Image
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "red.png"
            Image.new("RGB", (100, 50), (255, 0, 0)).save(path)
            pixels = load_image(path)
            self.assertEqual(len(pixels), C.IMG_PIXELS)
            self.assertEqual(set(pixels), {76})          # ITU-R 601: 0.299 x 255

    def test_montage_size(self):
        width, height, canvas = montage([IMAGE, IMAGE, IMAGE], scale=4, gap=4)
        self.assertEqual((width, height), (3 * C.IMG_WIDTH * 4 + 2 * 4, C.IMG_HEIGHT * 4))
        self.assertEqual(canvas[0], IMAGE[0])
        self.assertEqual(canvas[C.IMG_WIDTH * 4], 255)                # white gap

    def test_save_image_writes_pgm(self):
        with tempfile.TemporaryDirectory() as tmp:
            files = save_image(Path(tmp) / "out", C.IMG_WIDTH, C.IMG_HEIGHT, IMAGE)
            self.assertTrue(files[0].exists())


class CommandLine(unittest.TestCase):
    def test_simulated_run_writes_results(self):
        with tempfile.TemporaryDirectory() as tmp:
            code = g18_host.main(["--simulate", "run", "--mode", "all", "--out", tmp])
            self.assertEqual(code, 0)
            self.assertTrue((Path(tmp) / "results.json").exists())
            self.assertTrue((Path(tmp) / "sobel_comparison.pgm").exists())

    def test_bad_coefficients_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaises(SystemExit):
                g18_host.main(["--simulate", "run", "--coeffs", "1,2,3", "--out", tmp])


if __name__ == "__main__":
    unittest.main()
