#!/usr/bin/env python3
# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
"""Tell which product of this tree fits a stock Galaxy M10 firmware.

  identify_firmware.py BOOT_IMG [DIR]

BOOT_IMG is the boot.img of the firmware, already unpacked with lz4. DIR is the
folder that contains its vendor/. Meant for firmware that was not examined yet,
such as the one of the SM-M105Y. It only reads files.

The hashes of the examined firmwares are in firmware_hashes.json.
"""
import hashlib
import json
import os
import struct
import sys

HASHES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "firmware_hashes.json")


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def read_dt(path):
    """Return the Samsung dt section of a boot image, header v0."""
    with open(path, "rb") as f:
        img = f.read()
    if img[:8] != b"ANDROID!":
        sys.exit(f"{path}: not an Android boot image")
    ksize, _, rsize, _, ssize, _, _, page, dtsize = struct.unpack_from("<9I", img, 8)
    if page not in (2048, 4096):
        sys.exit(f"{path}: unexpected page size {page}")
    start = page + sum((s + page - 1) // page * page for s in (ksize, rsize, ssize))
    return img[start:start + dtsize]


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    with open(HASHES, encoding="utf-8") as f:
        known = json.load(f)
    every = set(known["products"])

    fits = set(known["dt"].get(sha256(read_dt(sys.argv[1])), []))
    print("device tree:", ", ".join(sorted(fits)) or "UNKNOWN")
    if not fits:
        sys.exit("\nRESULT: unknown hardware description. Do not use this tree.")
    if len(sys.argv) == 2:
        print("Only the device tree was compared: pass DIR to compare the blobs too.")
        return

    same = {product: 0 for product in every}
    for path, hashes in known["files"].items():
        full = os.path.join(sys.argv[2], path)
        match = []
        if os.path.isfile(full):
            with open(full, "rb") as f:
                match = hashes.get(sha256(f.read()), [])
        for product in match:
            same[product] += 1
        if set(match) != every:
            print(f"{path}: {', '.join(match) or 'UNKNOWN OR MISSING'}")
    total = len(known["files"])
    print(f"\nFiles equal to the ones of each product, of {total}:")
    for product in sorted(every, key=lambda p: -same[p]):
        note = "" if product in fits else " (other device tree)"
        print(f"  {product}: {same[product]}{note}")

    exact = [p for p in fits if same[p] == total]
    if len(exact) != 1:
        sys.exit("\nRESULT: this firmware differs from the examined ones. Do not assume "
                 "that this tree supports it.")
    print(f"\nRESULT: use {exact[0]}")


if __name__ == "__main__":
    main()
