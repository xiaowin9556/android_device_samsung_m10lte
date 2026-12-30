#!/usr/bin/env python3
# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
"""Tell which product of this tree fits a stock Galaxy M10 firmware.

  identify_firmware.py BOOT_IMG [DIR]

BOOT_IMG is the boot.img of the firmware, already unpacked with lz4. DIR is the
folder that contains its vendor/. Meant for firmware that was not examined yet,
such as the one of the SM-M105Y. It only reads files.
"""
import hashlib
import os
import struct
import sys

# dt.img and sensors HAL: M105MUBSACWB1, M105GDXSACWA1 and M105GPUSACVJ1 have the
# first value, M105FDDS5CWA1 has the second one.
DT = {
    "16145244c4b42031dca6377528eb0b51846063c49980704eb4d4297d34bc3227": "lineage_m10lte",
    "14713a029fdd20443cbd0088c45d1aef1f4b7f14824c2db720fd2c646a6551f2": "lineage_m10ltedd",
}
SENSORS_PATH = "vendor/lib/hw/sensors.universal7870.so"
SENSORS = {
    "3b59ebc7b7bfc7b7f5fb35f28f471edb6de733315e0a2e71e4ec989838532bc0": "lineage_m10lte",
    "7b0b3010cdc863a5ceca63b1d1d18d628be655a97dcea5e6b10cd431c2eb6cf6": "lineage_m10ltedd",
}
# The same in the four firmwares
COMMON = {
    "vendor/etc/mixer_gains.xml":
        "07f037a54ee3af9770faf9ea5ea6305cb18358f3c0572afdbb6e31862c62b344",
    "vendor/etc/mixer_paths.xml":
        "6896803bd6cc3a6d3603921f05c3ef5c948142e2b4fed5a58d99e50ace280c2a",
    "vendor/firmware/bcm43436B0.hcd":
        "4c7d7a14dfefcba4095ef55afc0ec191570bb6f3c9d15a59be0eb3cd3432e643",
    "vendor/firmware/fimc_is_lib.bin":
        "b885296eaa1e8c9bafff747ede25b46025e0f6e9d5536c082dffb7a2cb185bb6",
    "vendor/firmware/setfile_3l2.bin":
        "128cbec06462aead7341227ab9f7d69a7be8182d215de7eefe288b3634b3b54b",
    "vendor/firmware/setfile_5e9.bin":
        "9260e3711bc0b9c19c7b72fdecefccb142a06a7c6aa4a19304fc820c7ddd4df2",
    "vendor/firmware/setfile_5e9_front.bin":
        "ac85a5492ac21b3ffe2d7b6e06e4a4a31c7e9021412543ad44e026cca371a13d",
    "vendor/lib/hw/camera.exynos7870.so":
        "613fee9372882a3f9c03e4e3446b48d98a5729d51232c815cf5cf8b540c0e0a7",
    "vendor/lib/libexynoscamera.so":
        "36c0078af3b5634a9ed9177cf282744b4bb5c5e6353e63e4da115ca288979f01",
    "vendor/lib/libexynoscamera3.so":
        "6d2c4f00bd1715e8993715bea87a450c41f8359ce6c2c215eb8d299c762ee9fa",
    "vendor/lib/libhwjpeg.so":
        "41a683130eb1023da167920e7dd549aac8557d894676827d255aea004980ed4c",
    "vendor/lib/libstainkiller.so":
        "20b42c3ab4182ea0860066f1581622322ff93bb58db256b54c2db45894fd58f1",
    "vendor/lib/libuniplugin.so":
        "0008639bb431b95280bf43419e85adc5dbac148f0a0da034b51eb739a9a0bc63",
    "vendor/etc/wifi/bcmdhd_apsta.bin_36":
        "050e6e92bf69d54b789bb46bfd1eec173841ba2b99d3565d0a22c29fae7d345a",
    "vendor/etc/wifi/bcmdhd_clm.blob":
        "558db7afc92afa9862460c85320f0d9c7722adfadee031909994c6a1ec0e1c3f",
    "vendor/etc/wifi/bcmdhd_mfg.bin_36":
        "df8c2abaa7015c63a3256fcc0e302588a81c130c6d1303be0cf105f88a306228",
    "vendor/etc/wifi/bcmdhd_sta.bin_36":
        "3d52672f99e37a6c8b69502710b7f07ddd4ffa4a923c5fd52db2c6e4b76a657e",
    "vendor/etc/wifi/indoorchannel.info":
        "4188d4ca3e6b892e3c67360fb9ee921211dcb7d3515c6434e641d6c2d90a7731",
    "vendor/etc/wifi/nvram.txt_36":
        "baedd868810b346bd2342fb3075ce6bcd70ae9210687614dd9bf0d0ab03b7738",
}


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
    found = [DT.get(sha256(read_dt(sys.argv[1])))]
    print("device tree:", found[0] or "UNKNOWN")
    if len(sys.argv) == 3:
        for path, known in [(SENSORS_PATH, SENSORS)] + [
                (p, {h: "same"}) for p, h in COMMON.items()]:
            full = os.path.join(sys.argv[2], path)
            if os.path.isfile(full):
                with open(full, "rb") as f:
                    result = known.get(sha256(f.read()))
            else:
                result = None
            print(f"{path}: {result or 'UNKNOWN OR MISSING'}")
            found.append(result)
    products = set(found) - {"same"}
    if None in products or len(products) != 1:
        print("\nRESULT: this firmware differs from the examined ones. Do not assume "
              "that this tree supports it.")
        sys.exit(1)
    print(f"\nRESULT: use {products.pop()}")
    if len(sys.argv) == 2:
        print("Only the device tree was compared: pass DIR to compare the blobs too.")
    print("Modem and GPS files are not compared.")


if __name__ == "__main__":
    main()
