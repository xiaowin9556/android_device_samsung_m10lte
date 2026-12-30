# 1. Technical report

Research date: 2026-12-28. **[C]** = confirmed by me in the files. **[F]** = claimed by third
parties, not tested. **[H]** = hypothesis.

## 1.1 Conclusions

- **[C]** The codename of the SM-M105M is **`m10lte`** (product `m10lteub`), not `m10`. That is why the
  directories are `device/samsung/m10lte` and `vendor/samsung/m10lte`. The Android build uses this
  name, and OTA packages check it on the device.
- **[C]** I found no official LineageOS and no public tree specific to the SM-M105M.
- **[C]** Unofficial LineageOS 22.2 exists for siblings with the same SoC (A6, A3 2017, J5 2017).
  I used the A6 one (`a6lte`) as the model.
- **[C]** The biggest blocker is the size of the VENDOR partition (240 MiB). It is solved on paper, with
  about 10 MB to spare.

## 1.2 Official firmware

| Field | Value (read from the firmware itself) |
|---|---|
| Model / codename | SM-M105M / m10lte (m10lteub) |
| Build (AP) | **M105MUBSACWB1** |
| CSC | M105MOWOACWB1 (OWO; contains ARO, CHO, GTO, MXO, ZTO) |
| Modem (CP) | M105MUBSACWB1 |
| Bootloader | M105MUBSACWB1, binary 10 (letter "A") |
| Android / patch level | 10 (QP1A.190711.020) / February 2023 |
| Built on | 2023-02-09 |
| Fingerprint | `samsung/m10lteub/m10lte:10/QP1A.190711.020/M105MUBSACWB1:user/release-keys` |
| File | `SM-M105M_M105MUBSACWB1_M105MOWOACWB1.zip`, 2,502,684,066 bytes |
| SHA-1 | `d78f6577313692c83607a0ac6a9d61a6410ef4e0` (verified) |
| MD5 | `a859499f3bc8d3363eb1c4635113555e` (verified) |
| Link | https://archive.org/details/fwatlas-samsung-sm-m105m-m105mubsacwb1 |

It is the newest version I found for Brazil (ZTO). **[F]** Firmware sites list a newer one for Mexico
only: **M105MUBUACWC2** (MXO, March 2023):
[firmwarefile](https://firmwarefile.com/samsung-sm-m105m-ds),
[samfw](https://samfw.com/firmware/SM-M105M),
[samfrew](https://samfrew.com/firmware/model/SM-M105M/upload/Desc/0/10). I could not download it: samfw
and the Samsung server answered 403.

**Rollback:** with binary 10 on the device, the bootloader refuses firmware with a lower binary.

To extract: unzip the file, `tar xf AP_*.tar.md5`, `lz4 -d vendor.img.lz4`,
`simg2img vendor.img vendor.raw`, and mount `vendor.raw` read-only.

## 1.3 Partitions (PIT `M10LTE_SWA_OPEN`) [C]

| Partition | Bytes | Partition | Bytes |
|---|---|---|---|
| BOOT | 33,554,432 | SYSTEM | 2,566,914,048 |
| RECOVERY | 39,845,888 | VENDOR | 251,658,240 |
| CACHE | 92,274,688 | ODM | 218,103,808 |
| HIDDEN | 53,477,376 | USERDATA | the rest |

No dynamic partitions, no A/B, no separate VBMETA.

## 1.4 Is the SM-M105M the same as the other variants?

I did not assume so: I compared it with the SM-M105G firmware (M105GDXSACWA1).

| Item | Result |
|---|---|
| Device tree (`dt.img`) | byte-identical |
| Kernel configuration (4,879 lines) | identical |
| Boot ramdisk | identical |
| Sensors, camera, Wi-Fi, Bluetooth, audio | identical |
| **RIL, GPS (`gpsd`, HAL), `mtu-conf.xml`, `libmyspace`/`libswdap` effects** | **different** |

So the M105G kernel and recovery are valid for the M105M; the **modem and GPS files are not**. I did not
compare the M105F or M105Y file by file.

SM-M105M hardware: no fingerprint reader, NFC, gyroscope, compass, light sensor or step counter. Wi-Fi is
2.4 GHz only (BCM43436L). Cameras: S5K3L2 (rear main), S5K5E9 (rear
ultrawide) and S5K5E9 (front), as declared in the stock device tree (`supported_cameraId = <0 1 52>`). Audio: COD3026 + TFA9896. Touch:
`sec_incell_ts`.

## 1.5 Repositories

| Repository | Licence | What is useful | What is not |
|---|---|---|---|
| [samsungexynos7870/…universal7870-common](https://github.com/samsungexynos7870/android_device_samsung_universal7870-common) `lineage-22.2` | Apache-2.0 | base of the ROM | partition sizes |
| [samsungexynos7870/…a6lte](https://github.com/samsungexynos7870/android_device_samsung_a6lte) | Apache-2.0 / BSD | model for this tree | fingerprint, NFC, FM, 5 GHz Wi-Fi, cs35l40 amplifier |
| [samsungexynos7870/…kernel](https://github.com/samsungexynos7870/android_kernel_samsung_exynos7870) `lineage-22.2` | GPL-2.0 | kernel with eBPF; has the M10 DTS | M10 defconfig (redone in a patch) |
| [samsungexynos7870/…vendor-common](https://github.com/samsungexynos7870/android_vendor_samsung_universal7870-common) | proprietary | GPU, DRM, `sec_tfa` audio (the one the M105M uses) | the RIL is from the SM-J720F |
| [slsi-linaro_exynos7870](https://github.com/samsungexynos7870/android_hardware_samsung_slsi-linaro_exynos7870) | Apache-2.0 | open source HALs | camera: does not know the S5K5E9 |
| [Exynos7870-Revived-Beta/…m10lte](https://github.com/Exynos7870-Revived-Beta/android_device_samsung_m10lte) | Apache-2.0 | reference; TWRP kernel | see below |
| [Repartitioner](https://github.com/Exynos7870-Revived-Beta/Exynos7870-Repartitioner) | Apache-2.0 | alternative partition plan | wipes all data |
| [a6lte LOS 22.2 (OTA)](https://github.com/Exynos7870-labs/lineage_release/releases/tag/a6lte-22_R1) | mixed | real image used in the validation | do not install it on the M10 |

The Revived-Beta `m10lte` tree is the closest one, but it carries J6 data: it only recognises `J600*`
bootloaders, density 280 (correct: 320), a display cutout, a 3000 mAh battery (correct: 3300 rated, 3400
typical), and a sensors blob that differs from stock and lacks the grip sensor.

Older trees, only consulted: AndVer2 (18.1), AndVer9 and youssefnone (17.1), JamalNiga, batuhantrkgl,
physwizz (TWRP 11). Several have wrong partition sizes. XDA:
[crDroid Q for M105G/F](https://xdaforums.com/t/crdroid-q-10-for-sm-m105g-sm-m105f.4548889/),
[untested m10lte TWRP](https://xdaforums.com/t/recovery-3-7-0-teamwin-recovery-project-twrp-for-m10lte-untested.4622165/).
