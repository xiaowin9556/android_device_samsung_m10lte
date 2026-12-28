# LineageOS 22.2 device tree — Samsung Galaxy M10 SM-M105M (`m10lte`)

> **Status: never booted on a device, and the full ROM was never built.** It was checked part by
> part against the M105MUBSACWB1 firmware and a published LineageOS 22.2 build for the a6lte. See
> [docs/04-validacao.md](docs/04-validacao.md).

| | |
|---|---|
| Codename | `m10lte` (`ro.product.vendor.device` in the firmware; product `m10lteub`) |
| SoC / kernel | Exynos 7870, 3.18.140 arm64 |
| Base | `device/samsung/universal7870-common`, branch `lineage-22.2` |
| Supported model | SM-M105M only. Other variants log a warning from init |

## Usage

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
- Every device is treated as **dual SIM**.
- `/data` is **not encrypted**.
- Unlocking the bootloader wipes the device and permanently trips Knox.

## Documentation (in Brazilian Portuguese)

| File | Contents |
|---|---|
| [docs/01-relatorio-tecnico.md](docs/01-relatorio-tecnico.md) | Firmware, hardware, repositories and licences |
| [docs/02-compilacao.md](docs/02-compilacao.md) | Build guide |
| [docs/03-incompatibilidades.md](docs/03-incompatibilidades.md) | Known problems and risks |
| [docs/04-validacao.md](docs/04-validacao.md) | Tests done, what is missing, on-device checklist |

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
