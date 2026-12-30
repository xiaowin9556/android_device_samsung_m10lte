# 1. Technical report

Research date: 2026-12-28, SM-M105F/G/Y added on 2026-12-30. **[C]** = confirmed by me in the files. **[F]** = claimed by third
parties, not tested. **[H]** = hypothesis.

## 1.1 Conclusions

- **[C]** The codename of the four models (SM-M105F, G, M and Y) is **`m10lte`**, not `m10`: the firmware says so,
  and so does Google's [list of supported devices](https://storage.googleapis.com/play_public/supported_devices.csv). That is why the
  directories are `device/samsung/m10lte` and `vendor/samsung/m10lte`. The Android build uses this
  name, and OTA packages check it on the device.
- **[C]** Every firmware variant has its own modem library, so each one has its own build. The SM-M105F also needs
  its own kernel and sensors HAL.
- **[H]** The SM-M105Y is treated like the SM-M105G. No firmware of it could be examined.
- **[C]** I found no official LineageOS and no public tree specific to the SM-M105M.
- **[C]** Unofficial LineageOS 22.2 exists for siblings with the same SoC (A6, A3 2017, J5 2017).
  I used the A6 one (`a6lte`) as the model.
- **[C]** The biggest blocker is the size of the VENDOR partition (240 MiB). It is solved on paper, with
  about 19 MB to spare.

## 1.2 Official firmware

### SM-M105M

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

### SM-M105F, SM-M105G and SM-M105Y

All are Android 10 (QP1A.190711.020). The SHA-1 of every downloaded file was verified.

| Model | AP / CSC / CP | Product | Link | SHA-1 of the zip |
|---|---|---|---|---|
| SM-M105F | M105FDDS5CWA1 / M105FODM5CWA1 / M105FDDS5CWA1 | `m10ltedd` | [archive.org](https://archive.org/details/fwatlas-samsung-sm-m105f-m105fdds5cwa1) | `928dc37ec1fe13492a0f8a942790b9e5ed5a5b39` |
| SM-M105G | M105GDXSACWA1 / M105GOLEACWA1 / M105GDXSACWA1 | `m10ltedx` | [archive.org](https://archive.org/details/fwatlas-samsung-sm-m105g-m105gdxsacwa1) | `241370ad2aa7d7bc50574d8a9157a42333a11715` |
| SM-M105G, Russia | M105GPUSACVJ1 / M105GSERACVJ1 / M105GXXSACVJ1 | `m10lteser` | [archive.org](https://archive.org/details/fwatlas-samsung-sm-m105g-m105gpusacvj1) | `225b8a14379f4faa4d455d0defa983c593ab3563` |
| SM-M105Y | M105YDXSACWA1 / M105YOLOACWA1 / M105YDXSACWA1 | Unknown | Not obtained | - |

**[F]** They are the latest builds according to [fwcheck2](https://github.com/JeyKul/fwcheck2), a public tracker, for the
markets checked: INS, SLI, BKD, NPB (F); XID, XME, XXV, SER (G); XTC (Y).

**SM-M105Y:** it is not on archive.org nor in any public dump I found. The sites that list it
([samfw](https://samfw.com/firmware/SM-M105Y), [samdb](https://samdb.org/model/SM-M105Y)) block automated downloads.
To check a copy of your own, use `tools/identify_firmware.py`.

## 1.3 Partitions (PIT `M10LTE_SWA_OPEN`) [C]

| Partition | Bytes | Partition | Bytes |
|---|---|---|---|
| BOOT | 33,554,432 | SYSTEM | 2,566,914,048 |
| RECOVERY | 39,845,888 | VENDOR | 251,658,240 |
| CACHE | 92,274,688 | ODM | 218,103,808 |
| HIDDEN | 53,477,376 | USERDATA | the rest |

No dynamic partitions, no A/B, no separate VBMETA.

This is the PIT of the SM-M105M, and the SM-M105F one is identical. The SM-M105G ones only differ in the sizes below
and in the position of what follows ODM. This tree builds none of these partitions.

| Firmware | PIT | ODM | HIDDEN |
|---|---|---|---|
| M105GDXSACWA1 | `M10LTE_MEA_OPEN` | 176,160,768 | 10,485,760 |
| M105GPUSACVJ1 | `M10LTE_CIS_SER` | 134,217,728 | 53,477,376 |

## 1.4 Are the models the same?

I did not assume so: I compared the latest firmware of each one with the SM-M105M. [C]

| Item | SM-M105G (both builds) | SM-M105F |
|---|---|---|
| Device tree (`dt.img`) | byte-identical | revisions 0-2 identical, **3 and up different** |
| Kernel configuration (4,879 lines) | identical | 2 options differ |
| Boot ramdisk | identical | identical |
| 42 shared blobs of the vendor tree (camera, Wi-Fi, `rild`, `cbd`, `libril`, GNSS service...) | identical | identical |
| Sensors HAL | identical | **different** |
| `libsec-ril.so`, `libsec-ril-dsds.so` | **different**, also between its two builds | **different** |
| `gpsd`, GNSS HAL implementations | **different** | **different**, same as the SM-M105G |
| `floating_feature.xml`, `mtu-conf.xml` | **different** | **different** |
| `ca.pem` (GNSS), `plmn_se13.bin` | only Russia is different | identical |

The SM-M105F has no TC3XXK grip sensor: neither its device tree nor its sensors HAL mention it, and its kernel has
`CONFIG_SENSORS_TC3XXK_M10` off. `CONFIG_TYPEB_WATERPROOF_MODEL`, used by the USB detection driver, is off too.

Its device trees declare the same chip, platform, subtype and revisions as the others, so one `dt.img` cannot hold
both. That is why there is a separate kernel for the SM-M105F.

The modem and GPS files of the common tree, compared with the SM-M105M [C]:

| Files | Origin in the common tree | Compared with the SM-M105M |
|---|---|---|
| RIL (64-bit) | SM-J720F, `J720FDDS7CUL1` | the M10 one is 32-bit, another build |
| `gpsd`, GNSS HALs and service | SM-A600FN | **byte-identical**. The SM-M105F and SM-M105G have an older `gpsd` |

The first version of this tree said that the GPS files did not match any M10. That was wrong for the SM-M105M. Now
every build uses the files of its own firmware.

Hardware of the M, F and G: no fingerprint reader, NFC, gyroscope, compass, light sensor or step counter. Wi-Fi is
2.4 GHz only (BCM43436L). Cameras: S5K3L2 (rear main), S5K5E9 (rear
ultrawide) and S5K5E9 (front), as declared in the stock device tree (`supported_cameraId = <0 1 52>`). Audio: COD3026 + TFA9896. Touch:
`sec_incell_ts`.

## 1.5 Repositories

| Repository | Licence | What is useful | What is not |
|---|---|---|---|
| [samsungexynos7870/…universal7870-common](https://github.com/samsungexynos7870/android_device_samsung_universal7870-common) `lineage-22.2` | Apache-2.0 | base of the ROM | partition sizes |
| [samsungexynos7870/…a6lte](https://github.com/samsungexynos7870/android_device_samsung_a6lte) | Apache-2.0 / BSD | model for this tree | fingerprint, NFC, FM, 5 GHz Wi-Fi, cs35l40 amplifier |
| [samsungexynos7870/…kernel](https://github.com/samsungexynos7870/android_kernel_samsung_exynos7870) `lineage-22.2` | GPL-2.0 | kernel with eBPF; has the M10 DTS | M10 defconfig (redone in a patch) |
| [samsungexynos7870/…vendor-common](https://github.com/samsungexynos7870/android_vendor_samsung_universal7870-common) | proprietary | GPU, DRM, `sec_tfa` audio (the one the M105M uses) | the RIL is from the SM-J720F: not used here |
| [Baka-SU/BakaSU](https://github.com/Baka-SU/BakaSU) (formerly ReSukiSU) | GPL-2.0 (`kernel/`) | root in both kernels | does not build on this kernel without a patch |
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
