"""
g18_protocol.py - laptop side of the Group 18 UART protocol (contract section 8)
Owner: Ambati N Nachekketh

Works with any object that has write(bytes) and read(n) like pyserial:
read(n) returns up to n bytes and returns fewer (or b"") on timeout.
"""
import struct
import time
import sys
from dataclasses import dataclass, field
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "contracts"))
import g18_contract as C  # noqa: E402


class ProtocolError(Exception):
    """The FPGA answered with something the protocol does not allow."""


class DeviceError(Exception):
    """The FPGA answered ERR1 with an error code."""

    def __init__(self, code):
        names = {C.ERR_BAD_CONFIG: "bad configuration", C.ERR_UNKNOWN_COMMAND: "unknown command"}
        super().__init__(f"FPGA reported error {code} ({names.get(code, 'unknown code')})")
        self.code = code


class TruncatedResponse(Exception):
    """The reply stopped before all expected bytes arrived (timeout)."""

    def __init__(self, what, received, expected):
        super().__init__(f"{what}: received {received} of {expected} bytes before the timeout. "
                         "Check the cable, the COM port and that the board is programmed.")
        self.received = received
        self.expected = expected


@dataclass
class RunResult:
    mode: int
    threshold: int
    shift: int
    software_cycles: int
    accelerator_cycles: int
    accelerator_path_cycles: int
    mismatches: int
    software_image: bytes = field(repr=False)
    accelerator_image: bytes = field(repr=False)

    def local_mismatches(self):
        """Pixels where the two returned images differ (checked on the laptop)."""
        return sum(1 for a, b in zip(self.software_image, self.accelerator_image) if a != b)


@dataclass
class RGBRunResult:
    mode: int
    threshold: int
    shift: int
    software_cycles: int
    accelerator_cycles: int
    accelerator_path_cycles: int
    mismatches: int                  # RGB pixels with any differing channel
    channel_mismatches: int
    status: int                     # accel driver status; zero is success
    software_image: bytes = field(repr=False)
    accelerator_image: bytes = field(repr=False)

    def local_channel_mismatches(self):
        return sum(a != b for a, b in zip(self.software_image, self.accelerator_image))

    def local_mismatches(self):
        return sum(any(self.software_image[ch*4096+i] !=
                       self.accelerator_image[ch*4096+i] for ch in range(3))
                   for i in range(4096))


def encode_coefficients(coefficients):
    """Nine signed integers -128..127 -> nine two's-complement bytes."""
    values = list(coefficients)
    if len(values) != 9:
        raise ValueError(f"need exactly 9 coefficients, got {len(values)}")
    for value in values:
        if not isinstance(value, int) or not -128 <= value <= 127:
            raise ValueError(f"coefficient {value!r} is outside -128..127")
    return bytes(value & 0xFF for value in values)


def encode_run(mode, shift, threshold):
    """'R' + mode (u8) + shift (u8) + threshold (u16 little-endian)."""
    if mode not in range(4):
        raise ValueError("mode must be 0..3")
    if not 0 <= shift <= 31:
        raise ValueError("shift must be 0..31")
    if not 0 <= threshold <= 65535:
        raise ValueError("threshold must be 0..65535")
    return C.CMD_RUN + struct.pack("<BBH", mode, shift, threshold)


class G18Link:
    """Request/response client. One command at a time."""

    def __init__(self, port):
        self.port = port
        self.boot_seen = False

    # ---- low level -------------------------------------------------------------
    def read_exact(self, count, what):
        data = bytearray()
        while len(data) < count:
            chunk = self.port.read(count - len(data))
            if not chunk:
                raise TruncatedResponse(what, len(data), count)
            data.extend(chunk)
        return bytes(data)

    def expect_tag(self, tag):
        reply = self.read_exact(4, f"reply to {tag.decode()}")
        if reply == C.REPLY_BOOT:
            # The board was reset; the start-up banner may come first.
            self.boot_seen = True
            reply = self.read_exact(4, f"reply to {tag.decode()}")
        if reply == C.REPLY_ERROR:
            code = struct.unpack("<I", self.read_exact(4, "error code"))[0]
            raise DeviceError(code)
        if reply != tag:
            raise ProtocolError(f"expected {tag!r}, got {reply!r}")

    def read_words(self, count, what):
        return struct.unpack(f"<{count}I", self.read_exact(4 * count, what))

    # ---- commands ----------------------------------------------------------------
    def ping(self):
        self.port.write(C.CMD_PING)
        self.expect_tag(C.REPLY_PING)

    def startup_tests(self):
        self.port.write(C.CMD_TESTS)
        self.expect_tag(C.REPLY_TESTS)
        return dict(zip(C.TEST_FIELDS, self.read_words(6, "TST1 values")))

    def upload(self, pixels):
        pixels = bytes(pixels)
        if len(pixels) != C.IMG_PIXELS:
            raise ValueError(f"image must have {C.IMG_PIXELS} pixels, got {len(pixels)}")
        self.port.write(C.CMD_UPLOAD + pixels)
        self.expect_tag(C.REPLY_UPLOAD)

    def set_coefficients(self, coefficients):
        self.port.write(C.CMD_COEFFS + encode_coefficients(coefficients))
        self.expect_tag(C.REPLY_COEFFS)

    def upload_rgb(self, pixels):
        pixels = bytes(pixels)
        if len(pixels) != C.RGB_BYTES:
            raise ValueError("RGB image must contain 12288 planar bytes")
        self.port.write(C.CMD_UPLOAD_RGB + pixels)
        self.expect_tag(C.REPLY_UPLOAD_RGB)

    def run_rgb(self, mode, shift=0, threshold=128):
        command_start = time.perf_counter()
        packet = encode_run(mode, shift, threshold)
        self.port.write(C.CMD_RUN_RGB + packet[1:])
        self.expect_tag(C.REPLY_RESULT_RGB)
        values = self.read_words(9, "RGB2 values")
        payload_start = time.perf_counter()
        software = self.read_exact(C.RGB_BYTES, "RGB software image")
        accelerator = self.read_exact(C.RGB_BYTES, "RGB accelerator image")
        if values[8] != 0:
            raise ProtocolError(f"RGB accelerator execution failed (driver status {values[8]})")
        result = RGBRunResult(*values, software_image=software, accelerator_image=accelerator)
        result.download_seconds = time.perf_counter()-payload_start
        result.header_wait_seconds = payload_start-command_start
        result.command_seconds = time.perf_counter()-command_start
        return result

    def run(self, mode, shift=0, threshold=128):
        command_start = time.perf_counter()
        self.port.write(encode_run(mode, shift, threshold))
        self.expect_tag(C.REPLY_RESULT)
        values = self.read_words(7, "RES1 values")
        payload_start = time.perf_counter()
        software = self.read_exact(C.IMG_PIXELS, "software image")
        accelerator = self.read_exact(C.IMG_PIXELS, "accelerator image")
        result = RunResult(*values, software_image=software, accelerator_image=accelerator)
        result.download_seconds = time.perf_counter()-payload_start
        result.header_wait_seconds = payload_start-command_start
        result.command_seconds = time.perf_counter()-command_start
        return result
