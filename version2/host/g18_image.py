"""
g18_image.py - image conversion and visualisation for the Group 18 laptop tool
Owner: Ambati N Nachekketh

- PGM (P5 binary and P2 text) and raw 4096-byte files work without extra
  packages. PNG/JPG/BMP need Pillow (python -m pip install pillow).
- Any size is converted to 64x64 grayscale by area averaging (box filter).
- Results are saved as PGM, and also as PNG when Pillow is installed.
"""
from pathlib import Path

SIZE = 64


def load_rgb_image(path):
    """Return 12,288 planar R/G/B bytes; .raw input is already planar."""
    path = Path(path)
    if path.suffix.lower() == ".raw":
        data = path.read_bytes()
        if len(data) != 3 * SIZE * SIZE:
            raise ValueError("RGB .raw requires exactly 12288 planar bytes")
        return data
    try:
        from PIL import Image
    except ImportError:
        raise SystemExit("RGB PNG/JPG/PPM needs Pillow: python -m pip install pillow")
    with Image.open(path) as picture:
        picture = picture.convert("RGB")
        width, height = picture.size
        planes = [list(channel.tobytes()) for channel in picture.split()]
    if (width, height) != (SIZE, SIZE):
        planes = [resize_area(width, height, plane) for plane in planes]
    return b"".join(bytes(plane) for plane in planes)


def rgb_interleaved(width, height, planar):
    count = width * height
    if len(planar) != 3 * count:
        raise ValueError("wrong planar RGB image length")
    return bytes(value for pixel in zip(planar[:count], planar[count:2*count],
                                        planar[2*count:]) for value in pixel)


def save_rgb_image(path_without_suffix, width, height, planar):
    base = Path(path_without_suffix)
    data = rgb_interleaved(width, height, planar)
    ppm = base.with_suffix(".ppm")
    ppm.write_bytes(f"P6\n{width} {height}\n255\n".encode() + data)
    written = [ppm]
    try:
        from PIL import Image
        png = base.with_suffix(".png")
        Image.frombytes("RGB", (width, height), data).save(png)
        written.append(png)
    except ImportError:
        pass
    return written


def montage_rgb(images, scale=4, gap=4):
    """Display only: assemble enlarged planar images, without filtering."""
    planes = []
    for channel in range(3):
        samples = [picture[channel*4096:(channel+1)*4096] for picture in images]
        width, height, canvas = montage(samples, scale, gap)
        planes.append(bytes(canvas))
    return width, height, b"".join(planes)


# ---- PGM ---------------------------------------------------------------------------
def read_pgm(path):
    """Return (width, height, list of gray values 0..255)."""
    data = Path(path).read_bytes()
    position = 0

    def next_token():
        nonlocal position
        while True:
            while position < len(data) and data[position:position + 1].isspace():
                position += 1
            if data[position:position + 1] == b"#":
                while position < len(data) and data[position:position + 1] not in (b"\n", b"\r"):
                    position += 1
                continue
            break
        start = position
        while position < len(data) and not data[position:position + 1].isspace():
            position += 1
        return data[start:position]

    magic = next_token()
    if magic not in (b"P5", b"P2"):
        raise ValueError(f"{path}: not a PGM file (P5 or P2)")
    width, height, maximum = int(next_token()), int(next_token()), int(next_token())
    if not 0 < maximum < 256:
        raise ValueError(f"{path}: only 8-bit PGM files are supported")

    if magic == b"P5":
        position += 1                      # one whitespace byte after the header
        pixels = list(data[position:position + width * height])
    else:
        pixels = [int(next_token()) for _ in range(width * height)]
    if len(pixels) != width * height:
        raise ValueError(f"{path}: file is shorter than its header says")
    if maximum != 255:
        pixels = [round(p * 255 / maximum) for p in pixels]
    return width, height, pixels


def write_pgm(path, width, height, pixels):
    header = f"P5\n{width} {height}\n255\n".encode()
    Path(path).write_bytes(header + bytes(pixels))


# ---- Conversion ----------------------------------------------------------------------
def resize_area(width, height, pixels, new_width=SIZE, new_height=SIZE):
    """Area-average resize (each output pixel = mean of the input area it covers)."""
    out = []
    for out_row in range(new_height):
        top = out_row * height / new_height
        bottom = (out_row + 1) * height / new_height
        for out_col in range(new_width):
            left = out_col * width / new_width
            right = (out_col + 1) * width / new_width
            total = 0.0
            area = 0.0
            for row in range(int(top), min(height, int(-(-bottom // 1)))):
                cover_y = min(bottom, row + 1) - max(top, row)
                if cover_y <= 0:
                    continue
                for col in range(int(left), min(width, int(-(-right // 1)))):
                    cover_x = min(right, col + 1) - max(left, col)
                    if cover_x <= 0:
                        continue
                    weight = cover_x * cover_y
                    total += pixels[row * width + col] * weight
                    area += weight
            out.append(min(255, max(0, int(total / area + 0.5))))
    return out


def load_image(path):
    """Any supported file -> 4096 bytes (64x64 grayscale, row-major)."""
    path = Path(path)
    suffix = path.suffix.lower()
    if suffix == ".raw":
        data = path.read_bytes()
        if len(data) != SIZE * SIZE:
            raise ValueError(f"{path}: a .raw image must have exactly 4096 bytes")
        return data
    if suffix in (".pgm", ".pnm"):
        width, height, pixels = read_pgm(path)
    else:
        try:
            from PIL import Image
        except ImportError:
            raise SystemExit("Reading PNG/JPG needs Pillow: python -m pip install pillow "
                             "(or convert the image to .pgm first)")
        with Image.open(path) as picture:
            gray = picture.convert("L")
            width, height = gray.size
            pixels = list(gray.tobytes())
    if (width, height) == (SIZE, SIZE):
        return bytes(pixels)
    return bytes(resize_area(width, height, pixels))


# ---- Visualisation ---------------------------------------------------------------------
def montage(images, scale=4, gap=4):
    """Put several 64x64 images side by side (scaled up) with a white gap."""
    width = len(images) * SIZE * scale + (len(images) - 1) * gap
    height = SIZE * scale
    canvas = [255] * (width * height)
    for index, image in enumerate(images):
        x0 = index * (SIZE * scale + gap)
        for y in range(height):
            source_row = (y // scale) * SIZE
            for x in range(SIZE * scale):
                canvas[y * width + x0 + x] = image[source_row + x // scale]
    return width, height, canvas


def save_image(path_without_suffix, width, height, pixels):
    """Write .pgm always and .png when Pillow is available. Returns the paths."""
    base = Path(path_without_suffix)
    written = [base.with_suffix(".pgm")]
    write_pgm(written[0], width, height, pixels)
    try:
        from PIL import Image
        picture = Image.frombytes("L", (width, height), bytes(pixels))
        picture.save(base.with_suffix(".png"))
        written.append(base.with_suffix(".png"))
    except ImportError:
        pass
    return written


def ascii_preview(image, columns=32):
    """Small text picture for the terminal (dark = ' ', bright = '@')."""
    shades = " .:-=+*#%@"
    step = SIZE // columns
    lines = []
    for row in range(0, SIZE, step * 2):
        line = ""
        for col in range(0, SIZE, step):
            value = image[row * SIZE + col]
            line += shades[value * (len(shades) - 1) // 255]
        lines.append(line)
    return "\n".join(lines)
