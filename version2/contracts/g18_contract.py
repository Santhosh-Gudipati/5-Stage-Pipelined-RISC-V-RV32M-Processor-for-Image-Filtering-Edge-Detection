"""
g18_contract.py  -  Group 18 shared constants, contract G18-IF v2.0
Do not edit alone: see G18_INTERFACE_CONTRACT.md and SHA256SUMS.
"""

CONTRACT_VERSION = "2.0"

# Image
IMG_WIDTH = 64
IMG_HEIGHT = 64
IMG_PIXELS = 4096
RGB_BYTES = 12288
IMG_IN_BASE = 0x00020000
IMG_HW_BASE = 0x00024000
IMG_SW_BASE = 0x00028000
IMG_SIZE = RGB_BYTES
ACC_FORMAT = 0x20
FORMAT_GRAY, FORMAT_RGB = 0, 1
GAUSS_SHIFT = 4

# Filter modes
MODE_GAUSSIAN = 0
MODE_SHARPEN = 1
MODE_SOBEL = 2
MODE_CUSTOM = 3
MODE_NAMES = ("gaussian", "sharpen", "sobel", "custom")

# UART link
BAUD_RATE = 115200
CLOCK_HZ = 25_000_000
CLKS_PER_BIT = 217

# Laptop <-> firmware protocol
CMD_PING = b"P"
CMD_UPLOAD = b"U"
CMD_COEFFS = b"F"
CMD_RUN = b"R"
CMD_TESTS = b"T"
CMD_UPLOAD_RGB = b"V"
CMD_RUN_RGB = b"C"
REPLY_UPLOAD_RGB = b"VOK2"
REPLY_RESULT_RGB = b"RGB2"
RGB_RESULT_FIELDS = ("mode", "threshold", "shift", "software_cycles",
                     "accelerator_cycles", "accelerator_path_cycles",
                     "mismatches", "channel_mismatches", "status")

REPLY_BOOT = b"OK18"
REPLY_PING = b"P18!"
REPLY_UPLOAD = b"UOK!"
REPLY_COEFFS = b"FOK!"
REPLY_RESULT = b"RES1"
REPLY_TESTS = b"TST1"
REPLY_ERROR = b"ERR1"

RESULT_FIELDS = ("mode", "threshold", "shift", "software_cycles",
                 "accelerator_cycles", "accelerator_path_cycles", "mismatches")
TEST_FIELDS = ("dot_product", "image_mean", "m_error_mask",
               "gaussian_mismatches", "sharpen_mismatches", "sobel_mismatches")

ERR_BAD_CONFIG = 1
ERR_UNKNOWN_COMMAND = 2
