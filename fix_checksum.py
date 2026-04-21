#!/usr/bin/env python3
"""Compute and patch the Amiga bootblock checksum at offset 4."""
import struct, sys

def fix(path):
    with open(path, 'r+b') as f:
        data = bytearray(f.read(1024))

    if len(data) < 1024:
        sys.exit(f"error: {path} is smaller than 1024 bytes")
    if data[:4] != b'DOS\x00':
        sys.exit(f"error: {path} has no 'DOS\\x00' signature at offset 0 — "
                 "bootblock may be at the wrong offset in the source binary")

    # Zero the checksum field before summing
    data[4:8] = b'\x00\x00\x00\x00'

    # 32-bit add-with-carry over all 256 longwords
    total = 0
    for i in range(0, 1024, 4):
        lw = struct.unpack_from('>I', data, i)[0]
        prev = total
        total = (total + lw) & 0xFFFFFFFF
        if total < prev:
            total = (total + 1) & 0xFFFFFFFF

    checksum = (~total) & 0xFFFFFFFF
    with open(path, 'r+b') as f:
        f.seek(4)
        f.write(struct.pack('>I', checksum))
    print(f"checksum: {checksum:#010x}")

if __name__ == '__main__':
    if len(sys.argv) != 2:
        sys.exit(f"usage: {sys.argv[0]} <adf>")
    fix(sys.argv[1])
