"""Independent integer RGB model, used only by tests, never by the host demo."""
from filter_oracle import filter_frame


def filter_rgb(planar, mode, shift=0, threshold=128, coeffs=None):
    if len(planar) != 12288:
        raise ValueError("expected three 4096-byte planes")
    planes = [planar[ch*4096:(ch+1)*4096] for ch in range(3)]
    if mode != 2:
        return b"".join(filter_frame(plane, mode, shift, threshold, coeffs)
                        for plane in planes)
    # Arbitrary-precision integers, independently from the Verilog/C execution.
    y = [(77*r+150*g+29*b+128)//256 for r,g,b in zip(*planes)]
    mask = filter_frame(y, 2, shift, threshold, coeffs)
    output = [bytearray(mask) for _ in range(3)]
    for ch in range(3):
        for row in range(64):
            for col in range(64):
                if row in (0,63) or col in (0,63):
                    pos=row*64+col
                    output[ch][pos] = planes[ch][pos]
    return b"".join(output)
