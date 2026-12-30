# 3. Incompatibilities and risks

Severity: 🔴 prevents use, 🟠 lost feature, 🟡 caution.

## Models

| | Problem | Handling |
|---|---|---|
| 🔴 | The SM-M105F has another board description and no grip sensor | Separate build, `lineage_m10ltedd`. Do not flash the boot image of one build on the other |
| 🔴 | The installer cannot tell the two builds apart: the device is always `m10lte` | Check with `tools/validate_m10.py` before flashing |
| 🟠 | The SM-M105Y firmware could not be examined | Treated like the SM-M105G (**hypothesis**). Check with `tools/identify_firmware.py` |

## Partitions

| | Problem | Handling |
|---|---|---|
| 🔴 | VENDOR is 240 MiB. The a6lte vendor takes ~299 MB | The recovery copy is left out (`build/make` patch). 9.8 MB were left in the simulation |
| 🟡 | SYSTEM is 2.57 GB. The a6lte system takes ~2.10 GB | Fits with ~460 MB free. **Full GApps do not fit**; only a minimal package |
| 🟡 | If the vendor overflows | Untested options: an EROFS vendor (the kernel has the driver, but the DT must change) or the Repartitioner, which wipes everything |
| 🟡 | No dynamic partitions and no A/B | Supported by LOS as a legacy device |

## Kernel and init

| | Problem | Handling |
|---|---|---|
| 🔴 | Android 15 requires eBPF; the stock 3.18 does not have it | Community kernel with a backport + the `common-patches`. The stock kernel does **not** work |
| 🟡 | Kernel 3.18 has had no security fixes since 2023 | No solution. The Android patch level does not reflect the kernel's |
| 🟡 | `fsmgr_flags = "wait,verify"` in the DT | Same as the a6lte |
| 🟡 | The stock ODM is mounted at `/odm` with Samsung apps | Same as the a6lte. Its `init.rc` only mounts the OMR partition and calls Samsung services that do not exist in LOS; it should not prevent booting (**hypothesis**) |

## HALs, Binder and VNDK

| | Problem | Handling |
|---|---|---|
| 🟡 | The stock vendor is 32-bit; LOS uses 64-bit | Rebuilt HALs or 64-bit blobs from the family |
| 🟡 | Old HIDL HALs (keymaster 3.0, radio 1.4, camera 2.x) | Level 5 manifest and the common tree's own matrix |
| 🟡 | The inherited manifest declares `tetheroffload` with no implementation | Kept as in the a6lte build. Investigate it if tethering hangs |
| 🟡 | Software gatekeeper and keymaster | Keys have no hardware protection |

## Features

| | Area | Status |
|---|---|---|
| 🔴/🟠 | **Modem** | 64-bit RIL from the SM-J720F. Its symbols resolve, but it was **never tested with an M10 modem**. This is the biggest functional risk. The SM-M105M's own RIL (32-bit) has 7 symbols missing in LOS and would need adapting |
| 🟠 | VoLTE / VoWiFi | Samsung's IMS does not exist in AOSP. **Do not expect it to work.** Calls depend on 2G/3G, which some carriers are shutting down |
| 🟠 | Camera | M105M HAL with replaced dependencies. The symbols resolve; that it works is not proven |
| 🟠 | Ultrawide camera | The stock device tree declares it with camera ID 52, not a consecutive number. Its driver config and tuning file are included, but AOSP camera apps may not list it (**hypothesis**) |
| 🟠 | FM radio | Published specifications list it. Not included in this tree |
| 🟠 | Single SIM | The device is always treated as dual SIM. The kernel does not report the count |
| 🟡 | GPU | Mali r28 driver from the family, against the stock r29 |
| 🟡 | Audio | M105M HAL. `libaudior7870` and `libalsa7870` are rebuilt from source |
| 🟡 | GPS | A600F binaries; the M10 `gpsd` is different, also between models |
| 🟡 | Bluetooth | SCO over I2S follows the A6 (**hypothesis**). Affects voice on Bluetooth headsets |
| 🟠 | Netflix HD, banking apps, Google Pay | Probably Widevine L3, and an unlocked bootloader (**hypothesis**) |

## SELinux

The stock kernel gets `androidboot.selinux=permissive` in the header. The policy comes from the common tree,
plus two local rules. A round of collecting `avc: denied` on the device is still needed.

## Boot, AVB and Knox

- Unlocking the bootloader **wipes the data** and permanently trips Knox (0x1).
- The boot image is header v0 + Samsung DTBH. A plain `mkbootimg` makes an image that does not boot.
- One UI's `/data` uses FDE: it must be formatted when changing ROMs. On LOS, **`/data` is not encrypted**.
