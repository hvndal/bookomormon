#!/usr/bin/env python3
"""Exits 1 if a screenshot (saved as BMP) has solid black blocks, which the simulator sometimes draws.

Usage: black_blocks.py shot.bmp
"""
import struct
import sys

data = open(sys.argv[1], "rb").read()
start = struct.unpack_from("<I", data, 10)[0]
bits = struct.unpack_from("<H", data, 28)[0]
pixels = data[start:]
alphas = [b"\x00", b"\xff"] if bits == 32 else [b""]
runs = max(pixels.count((bytes(3) + alpha) * 200) for alpha in alphas)
# The Dynamic Island alone gives about 110 runs of 200 black pixels; a glitch gives thousands.
sys.exit(1 if runs > 300 else 0)
