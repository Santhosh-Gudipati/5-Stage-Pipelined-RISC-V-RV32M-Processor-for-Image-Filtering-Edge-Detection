"""
sim_endpoint.py - SIMULATED serial endpoint (no FPGA)    *** TEST MODEL ONLY ***
Owner: Ambati N Nachekketh

Behaves like the future firmware at the protocol level (contract section 8)
so the laptop tool can be tested without a board. It does NOT filter
images: as a recognisable placeholder both returned images are the
uploaded image inverted (255 - p). Test options:

    fragment=True        replies arrive in random small pieces
    truncate_after=N     stop sending after N reply bytes (like a cable pull)
    send_boot=True       start with the "OK18" banner
    corrupt_tag=True     answer with a wrong tag
    hw_errors=N          make N accelerator pixels differ (mismatch count N)
"""
import random
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "contracts"))
import g18_contract as C  # noqa: E402


class SimulatedFpga:
    def __init__(self, fragment=False, truncate_after=None, send_boot=False,
                 corrupt_tag=False, hw_errors=0, seed=1):
        self.rng = random.Random(seed)
        self.fragment = fragment
        self.truncate_after = truncate_after
        self.corrupt_tag = corrupt_tag
        self.hw_errors = hw_errors
        self.incoming = bytearray()
        self.outgoing = bytearray(C.REPLY_BOOT if send_boot else b"")
        self.sent_total = 0
        self.image = bytes(C.IMG_PIXELS)
        self.image_rgb = bytes(C.RGB_BYTES)
        self.coefficients = [1, 2, 1, 2, 4, 2, 1, 2, 1]
        self.commands = []

    # ---- serial-port interface -------------------------------------------------
    def write(self, data):
        self.incoming.extend(data)
        self._process()
        return len(data)

    def read(self, count):
        if self.truncate_after is not None:
            count = min(count, self.truncate_after - self.sent_total)
        if self.fragment:
            count = min(count, self.rng.randint(1, 7))
        chunk = bytes(self.outgoing[:max(0, count)])
        del self.outgoing[:len(chunk)]
        self.sent_total += len(chunk)
        return chunk                    # b"" means "timeout"

    # ---- firmware behaviour ---------------------------------------------------------
    def _reply(self, tag, payload=b""):
        if self.corrupt_tag:
            tag = b"XXXX"
        self.outgoing.extend(tag + payload)

    def _process(self):
        while self.incoming:
            command = bytes(self.incoming[:1])
            needed = {b"U": 1 + C.IMG_PIXELS, b"F": 10, b"R": 5, b"V": 1+C.RGB_BYTES, b"C": 5}.get(command, 1)
            if len(self.incoming) < needed:
                return
            packet = bytes(self.incoming[:needed])
            del self.incoming[:needed]
            self.commands.append(command)

            if command == C.CMD_PING:
                self._reply(C.REPLY_PING)
            elif command == C.CMD_TESTS:
                self._reply(C.REPLY_TESTS, struct.pack("<6I", 41, 128, 0, 0, 0, 0))
            elif command == C.CMD_UPLOAD:
                self.image = packet[1:]
                self._reply(C.REPLY_UPLOAD)
            elif command == C.CMD_UPLOAD_RGB:
                self.image_rgb = packet[1:]
                self._reply(C.REPLY_UPLOAD_RGB)
            elif command == C.CMD_COEFFS:
                self.coefficients = [b - 256 if b > 127 else b for b in packet[1:]]
                self._reply(C.REPLY_COEFFS)
            elif command in (C.CMD_RUN, C.CMD_RUN_RGB):
                mode, shift, threshold = struct.unpack("<BBH", packet[1:])
                if mode > 3 or shift > 31:
                    self._reply(C.REPLY_ERROR, struct.pack("<I", C.ERR_BAD_CONFIG))
                    continue
                rgb = command == C.CMD_RUN_RGB
                software = bytes(255 - p for p in (self.image_rgb if rgb else self.image))
                hardware = bytearray(software)
                for index in range(self.hw_errors):
                    hardware[index] ^= 0x01
                values = (mode, threshold, shift, 1_900_000, 46_632, 46_700, self.hw_errors)
                if rgb:
                    values = values[:6] + (self.hw_errors, self.hw_errors, 0)
                    self._reply(C.REPLY_RESULT_RGB, struct.pack("<9I", *values) + software + bytes(hardware))
                else:
                    self._reply(C.REPLY_RESULT, struct.pack("<7I", *values) + software + bytes(hardware))
            else:
                self._reply(C.REPLY_ERROR, struct.pack("<I", C.ERR_UNKNOWN_COMMAND))
