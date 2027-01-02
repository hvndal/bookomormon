#!/usr/bin/env python3
"""Exits 1 if a screenshot (saved as BMP) is not fit to use, so the build takes it again.

Two faults have happened: the simulator drew solid black blocks over a screen, and a stalled
simulator held a half-drawn map (no river, names or place card) long enough to look finished.

Usage: check_shot.py shot.bmp screen-name
"""
import struct
import sys

# The River Sidon draws itself last, so its colour shows the map is complete. Per screen: the colour
# (darker on "place", which is shaded behind the card) and the smallest share of the middle it covers.
RIVER = {"atlas": ((76, 148, 168), 0.012), "place": ((60, 116, 132), 0.0035)}


def black_blocks(data):
    start = struct.unpack_from("<I", data, 10)[0]
    bits = struct.unpack_from("<H", data, 28)[0]
    alphas = [b"\x00", b"\xff"] if bits == 32 else [b""]
    runs = max(data[start:].count((bytes(3) + alpha) * 200) for alpha in alphas)
    # The Dynamic Island alone gives about 110 runs of 200 black pixels; a glitch gives thousands.
    return runs > 300


def share_of(data, colour):
    """The share of the middle of the picture that has this colour, give or take a little."""
    start = struct.unpack_from("<I", data, 10)[0]
    width, height = struct.unpack_from("<ii", data, 18)
    bits = struct.unpack_from("<H", data, 28)[0]
    compression = struct.unpack_from("<I", data, 30)[0]
    masks = struct.unpack_from("<III", data, 54) if compression == 3 else (0xFF0000, 0xFF00, 0xFF)
    shifts = [(mask & -mask).bit_length() - 1 for mask in masks]
    stride = (width * bits + 31) // 32 * 4
    rows = abs(height)
    found = total = 0
    for y in range(rows // 4, rows * 3 // 4, 3):
        row = start + (y if height < 0 else rows - 1 - y) * stride
        for x in range(width * 40 // 100, width * 65 // 100, 3):
            offset = row + x * bits // 8
            if bits == 32:
                value = struct.unpack_from("<I", data, offset)[0]
                pixel = [(value & mask) >> shift for mask, shift in zip(masks, shifts)]
            else:
                pixel = data[offset:offset + 3][::-1]
            total += 1
            found += all(abs(a - b) <= 10 for a, b in zip(pixel, colour))
    return found / total


def main(path, screen):
    data = open(path, "rb").read()
    if black_blocks(data):
        print(f"{screen}: black blocks")
        return 1
    if screen in RIVER:
        colour, least = RIVER[screen]
        share = share_of(data, colour)
        if share < least:
            print(f"{screen}: map not fully drawn (river covers {share:.2%}, expected at least {least:.2%})")
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1], sys.argv[2]))
