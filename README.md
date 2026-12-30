# LineageOS 22.2 for the Samsung Galaxy M10 (SM-M105M)

Device tree to build LineageOS 22.2 (Android 15) for the **Samsung Galaxy M10, model SM-M105M**, codename
**`m10lte`**. This is the Latin American model, sold in Brazil.

> ⚠️ **Work in progress. Never booted on a device, and the full ROM was never built.**
> The parts were checked one by one against the stock firmware and a published LineageOS 22.2 build for
> the Galaxy A6. There is no ROM to download here. See [docs/04-validation.md](docs/04-validation.md).

**Contents:** [Specifications](#device-specifications) · [Status](#status) ·
[What a device tree is](#what-is-in-this-repository) · [Usage](#usage) ·
[Risks](#main-known-risks) · [Documentation](#documentation) · [Licence](#origin-and-licence)

## Device specifications

**Src** tells where each value comes from: **F** = read from the SM-M105M firmware or its kernel,
**P** = published specifications [1][2], not checked by me on a device.

### General

| Feature | Specification | Src |
|---|---|---|
| Model / codename | SM-M105M / `m10lte` (product `m10lteub`) | F |
| Announced | 28 January 2019 (India) [1] | P |
| Dimensions / weight | 155.6 × 75.6 × 7.7 mm / 163 g | P |
| Launch Android version | 8.1 Oreo | F, P |
| Last stock Android version | 10 (One UI) | F |
| Firmware used here | `M105MUBSACWB1`, February 2023 patch level | F |

### Hardware

| Feature | Specification | Src |
|---|---|---|
| Chipset | Samsung Exynos 7870 (14 nm) | F, P |
| CPU | 8 × Arm Cortex-A53, up to 1.6 GHz | F, P |
| GPU | Arm Mali-T830 MP1 | P |
| RAM / storage | 2 GB / 16 GB or 3 GB / 32 GB, eMMC | P |
| microSD | Dedicated slot. 512 GB [1] or 1 TB [2] maximum: the sources disagree | P |
| Display | 6.22", 720 × 1520 (19:9), 60 Hz, LCD, waterdrop notch | F (resolution, rate), P |
| Density | 320 dpi | F |
| Battery | 3400 mAh typical, not removable | F, P |
| Charging / port | 5 W, micro USB 2.0 with OTG | P |
| Audio | Codec COD3026, speaker amplifier TFA9896, 3.5 mm jack | F, P (jack) |
| Sensors | Accelerometer, proximity, grip | F |
| Not present | Fingerprint reader, NFC, gyroscope, compass, light sensor | F |

### Cameras

| Camera | Specification | Src |
|---|---|---|
| Rear, main | 13 MP, f/1.9, autofocus, LED flash. Sensor S5K3L2 | F (sensor), P |
| Rear, ultrawide | 5 MP, f/2.2, 120°. Sensor S5K5E9 | F (sensor), P |
| Front | 5 MP, f/2.0. Sensor S5K5E9 | F (sensor), P |
| Video | Up to 1080p at 30 fps | P |

### Connectivity

| Feature | Specification | Src |
|---|---|---|
| SIM | Dual nano-SIM (SM-M105M/DS) | P |
| 2G | GSM 850 / 900 / 1800 / 1900 | P |
| 3G | UMTS 850 / 900 / 1700 / 1900 / 2100 | P |
| 4G | LTE bands 1, 2, 3, 4, 5, 7, 8, 12, 17, 28 | P |
| Wi-Fi | 802.11 b/g/n, 2.4 GHz only (BCM43436) | F, P |
| Bluetooth | 4.2 | P |
| Location | GPS, GLONASS, BeiDou | P |
| FM radio | Yes on the stock ROM. Not included in this tree | P |

### Partitions that limit the ROM

| Partition | Size | Effect |
|---|---|---|
| SYSTEM | 2.57 GB | ~460 MB free without Google apps, so only a minimal package fits |
| VENDOR | 240 MiB | Very tight: about 9.8 MB free in the simulation |
| BOOT / RECOVERY | 32 MiB / 38 MiB | Enough |

The device has no dynamic partitions and no A/B slots.

Sources: [1] [Samsung Newsroom India](https://news.samsung.com/in/samsung-india-launches-galaxy-m-smartphones-inspired-by-millennials),
[2] [Mais Celular, SM-M105M/DS](https://www.maiscelular.com.br/fichas-tecnicas/samsung/galaxy-m10/sm-m105mds-32gb/).

## Status

Nothing has been tested on hardware, so **no feature is claimed to work**.

| Part | What was checked | What is missing |
|---|---|---|
| Kernel (3.18.140, arm64) | Builds. Its device trees match the stock ones | Booting |
| Device and vendor trees | Makefiles, overlays and blob libraries checked against LineageOS 22.2 | A full build (~300 GB of disk) |
| Partition sizes | Measured or simulated | Real images |
| Calls, mobile data | Library symbols resolve | A test with the SM-M105M modem |
| Cameras | Library symbols resolve | Everything else, including access to the ultrawide |
| Display, touch, audio, Wi-Fi, Bluetooth, GPS | Configured from the firmware or the common tree | Testing on a device |

## What is in this repository

A device tree tells the Android build system what a phone looks like: its partitions, drivers, features and
settings. It is source code, **not a ROM you can flash**. Three more pieces are needed:

| Piece | Where it comes from |
|---|---|
| Code shared by Exynos 7870 devices, and the kernel | Downloaded by [`manifests/m10lte.xml`](manifests/m10lte.xml) |
| Vendor files (proprietary) | You extract them from the firmware with `extract-files.sh` |
| TWRP recovery | [Separate repository](https://github.com/zanfss0/android_device_samsung_m10lte-recovery/tree/twrp-12.1) |

Main files:

| Path | Purpose |
|---|---|
| `BoardConfig.mk` | Partition sizes, kernel, Wi-Fi, camera and audio options |
| `device.mk`, `lineage_m10lte.mk` | Packages, features and product identity |
| `proprietary-files.txt` | List of files taken from the firmware |
| `configs/`, `overlay/`, `rootdir/`, `sepolicy/` | HAL manifest, framework settings, init scripts, SELinux rules |
| `patches/` | Required changes to other projects |

### Supported models

**SM-M105M only.** Kernel hardware description, sensors and cameras are identical on the SM-M105G, but its
modem and GPS files differ. The SM-M105F and SM-M105Y were not compared. Other models log a warning from init.

## Usage

You need Ubuntu, about 300 GB of free disk and 32 GB of RAM. The complete steps are in
[docs/02-building.md](docs/02-building.md).

1. `repo init -u https://github.com/LineageOS/android.git -b lineage-22.2 --git-lfs`
2. Clone this tree:
   `git clone -b lineage-22.2 https://github.com/zanfss0/android_device_samsung_m10lte device/samsung/m10lte`
3. Copy `manifests/m10lte.xml` to `.repo/local_manifests/` and run `repo sync`.
4. Run `device/samsung/m10lte/patches/apply.sh` from the Android root. **Required.**
5. Generate the vendor tree: in `device/samsung/m10lte`, run
   `./extract-files.sh <folder that contains vendor/ from the SM-M105M firmware>`.
6. `source build/envsetup.sh && breakfast m10lte && mka bacon`

## Patches to other projects

| Project | Why |
|---|---|
| `build/make` | LineageOS puts a copy of the recovery (~33 MB) in the vendor image. With it, the image does not fit the 240 MiB partition of the SM-M105M |
| `kernel` 0001 | The touch firmware (`.ihex`) does not build with `O=`, which the Android build uses |
| `kernel` 0002 | The original M10 defconfig builds no M10 DTB and has no eBPF |
| `kernel` 0003 | Restores the stock minimum CPU frequency (546 MHz) |

## Main known risks

- **Modem:** the RIL comes from the SM-J720F and was never tested with the SM-M105M modem.
- **VoLTE** is not expected to work.
- Every device is treated as **dual SIM**, so single-SIM units may misbehave.
- `/data` is **not encrypted**.
- Unlocking the bootloader wipes the device and permanently trips Knox.

## Documentation

| File | Contents |
|---|---|
| [docs/01-technical-report.md](docs/01-technical-report.md) | Firmware, hardware, repositories and licences |
| [docs/02-building.md](docs/02-building.md) | Build guide |
| [docs/03-incompatibilities.md](docs/03-incompatibilities.md) | Known problems and risks |
| [docs/04-validation.md](docs/04-validation.md) | Tests done, what is missing, on-device checklist |

## Tools

| File | Use |
|---|---|
| `tools/validate_m105m.py` | Checks offline whether an image has the right format, size and hardware IDs. It never flashes anything, and it cannot tell the SM-M105M from the SM-M105G/F |
| `tools/elfdeps.py` | Finds missing libraries and symbols of vendor blobs |

## Origin and licence

Based on
[`android_device_samsung_a6lte`](https://github.com/samsungexynos7870/android_device_samsung_a6lte)
(Apache-2.0; `init/` is BSD-3-Clause), with the values of the SM-M105M firmware. The Wi-Fi `.conf`
files come from the firmware. The kernel patches are GPL-2.0.

## AI disclosure

This repository was created with AI assistance: **Anthropic Claude Opus 5.6**, through
[Claude Code](https://claude.com/claude-code). It has not been tested on a device. Review it
before you use it.
