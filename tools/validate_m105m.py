#!/usr/bin/env python3
# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
"""Check offline whether an image can belong to a Samsung Galaxy M10 SM-M105M.

  validate_m105m.py boot|recovery|system|vendor IMAGE

A PASS only means that the image has the right format, size and hardware IDs.
It does not prove that the image boots. Nothing is ever flashed.
"""
import struct
import subprocess
import sys

# M10LTE_SWA_OPEN.pit of M105MUBSACWB1
PIT = {"boot": 33554432, "recovery": 39845888,
       "system": 2566914048, "vendor": 251658240}
CHIP, PLATFORM, SUBTYPE = 7870, 0x50A6, 0x217584DA
FDT_MAGIC = b"\xd0\x0d\xfe\xed"
results = []


def check(ok, text, warn=False):
    results.append(ok or warn)
    print(("PASS" if ok else "WARN" if warn else "FAIL"), text)
    return ok


def fdt_root_props(blob):
    """Return the properties of the root node of a flattened device tree."""
    off_struct, off_strings = struct.unpack_from(">II", blob, 8)
    pos, depth, props = off_struct, 0, {}
    while pos + 4 <= len(blob):
        tag = struct.unpack_from(">I", blob, pos)[0]
        pos += 4
        if tag == 1:
            depth += 1
            if depth > 1:
                break
            pos = (blob.index(b"\0", pos) + 4) & ~3
        elif tag == 3:
            length, name = struct.unpack_from(">II", blob, pos)
            pos += 8
            start = off_strings + name
            key = blob[start:blob.index(b"\0", start)].decode()
            props[key] = blob[pos:pos + length]
            pos = (pos + length + 3) & ~3
        elif tag != 4:
            break
    return props


def check_boot(path):
    with open(path, "rb") as f:
        img = f.read()
    if not check(img[:8] == b"ANDROID!", "Android boot image magic"):
        return
    (ksize, kaddr, rsize, raddr, ssize, _, taddr, page,
     dtsize) = struct.unpack_from("<9I", img, 8)
    check(page == 2048, f"page size {page} (stock 2048)")
    check(kaddr == 0x10008000, f"kernel address {kaddr:#x} (stock 0x10008000)")
    check(raddr == 0x11000000, f"ramdisk address {raddr:#x} (stock 0x11000000)")
    check(taddr == 0x10000100, f"tags address {taddr:#x} (stock 0x10000100)")
    if page not in (2048, 4096):
        return

    def pages(size):
        return (size + page - 1) // page * page
    kernel = img[page:page + ksize]
    check(kernel[56:60] == b"ARM\x64", "arm64 kernel Image")
    dt = img[page + pages(ksize) + pages(rsize) + pages(ssize):][:dtsize]
    check(b"SEANDROIDENFORCE" in img[-1024:], "SEANDROIDENFORCE trailer", True)
    if not check(dt[:4] == b"DTBH", f"Samsung DTBH container ({dtsize} bytes)"):
        return
    version, count = struct.unpack_from("<II", dt, 4)
    check(version == 2, f"DTBH version {version} (stock 2)")
    covered, ids_ok, model_ok, models = set(), True, True, set()
    for i in range(count):
        chip, plat, sub, rev, rev_end, off, size, _ = struct.unpack_from(
            "<8I", dt, 12 + 32 * i)
        blob = dt[off:off + size]
        ids_ok &= (chip, plat, sub) == (CHIP, PLATFORM, SUBTYPE)
        covered |= set(range(rev, min(rev_end, 255) + 1))
        if blob[:4] != FDT_MAGIC:
            model_ok = False
            continue
        model = fdt_root_props(blob).get("model", b"").rstrip(b"\0").decode()
        models.add(model)
        model_ok &= " M10 " in model
    check(ids_ok, f"{count} DTBs with chip/platform/subtype of the M10")
    check(covered == set(range(256)), "every board revision (0-255) has a DTB")
    check(model_ok, f"device tree model: {sorted(models)}")


def check_fs(kind, path):
    with open(path, "rb") as f:
        head = f.read(2048)
    if head[:4] == b"\x3a\xff\x26\xed":
        check(False, "sparse image: convert it with simg2img first")
        return
    if not check(head[1080:1082] == b"\x53\xef", "raw ext4 image"):
        return
    blocks, = struct.unpack_from("<I", head, 1024 + 4)
    log_bs, = struct.unpack_from("<I", head, 1024 + 24)
    size = blocks * (1024 << log_bs)
    check(size <= PIT[kind], f"filesystem of {size} bytes fits {PIT[kind]}")
    prop = "/system/build.prop" if kind == "system" else "/build.prop"
    text = subprocess.run(["debugfs", "-R", f"cat {prop}", path],
                          capture_output=True, check=False).stdout.decode(
                              errors="replace")
    key = f"ro.product.{kind}.device="
    dev = [ln[len(key):] for ln in text.splitlines() if ln.startswith(key)]
    check(dev == ["m10lte"], f"{key[:-1]} is {dev} (needs m10lte)",
          warn=kind == "system")


def main():
    if len(sys.argv) != 3 or sys.argv[1] not in PIT:
        sys.exit(__doc__)
    kind, path = sys.argv[1:]
    with open(path, "rb") as f:
        size = f.seek(0, 2)
    check(size <= PIT[kind], f"file of {size} bytes fits {PIT[kind]}")
    if kind in ("boot", "recovery"):
        check_boot(path)
    else:
        check_fs(kind, path)
    ok = all(results)
    print("\nRESULT:", "format compatible with SM-M105M (boot not proven)"
          if ok else "DO NOT FLASH on an SM-M105M")
    sys.exit(not ok)


if __name__ == "__main__":
    main()
