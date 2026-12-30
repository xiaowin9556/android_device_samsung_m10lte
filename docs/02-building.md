# 2. Building

Nothing here writes to the device.

## Requirements

- Ubuntu 22.04/24.04 x86-64. LineageOS: ~300 GB free and 32 GB of RAM (16 GB + swap is the practical
  minimum). TWRP: ~60 GB and 16 GB of RAM; it took 22 minutes here with 4 cores.
- Packages:

```bash
sudo apt install bc bison build-essential ccache curl flex g++-multilib gcc-multilib git git-lfs \
  gnupg gperf imagemagick lib32readline-dev lib32z1-dev libelf-dev libsdl1.2-dev libssl-dev \
  libxml2 libxml2-utils lz4 lzop pngcrush protobuf-compiler python3 rsync schedtool \
  squashfs-tools unzip xsltproc zip zlib1g-dev android-sdk-libsparse-utils e2fsprogs
```

## LineageOS 22.2

```bash
mkdir -p ~/los22 && cd ~/los22
repo init -u https://github.com/LineageOS/android.git -b lineage-22.2 --git-lfs
git clone -b lineage-22.2 https://github.com/zanfss0/android_device_samsung_m10lte device/samsung/m10lte
mkdir -p .repo/local_manifests
cp device/samsung/m10lte/manifests/m10lte.xml .repo/local_manifests/
repo sync -c -j8 --no-tags
device/samsung/m10lte/patches/apply.sh

# vendor: the folder must contain the vendor/ of the firmware of your model.
# To build for more models, pass more folders.
( cd device/samsung/m10lte && ./extract-files.sh ~/fw-M105M )

source build/envsetup.sh          # applies the patches of the common tree
lunch lineage_m10lte-bp1a-userdebug   # see the table below
mka installclean                  # all the builds share out/target/product/m10lte
mka bacon
```

Output in `out/target/product/m10lte/`. Separate steps: `mka bootimage`, `mka vendorimage`,
`mka recoveryimage`. **Start with `mka vendorimage`:** that is where a lack of space would show up.

### Which build

| Model | Product | Firmware used |
|---|---|---|
| SM-M105M | `lineage_m10lte` | `M105MUBSACWB1` |
| SM-M105F | `lineage_m10ltedd` | `M105FDDS5CWA1` |
| SM-M105G; SM-M105Y (not confirmed) | `lineage_m10ltedx` | `M105GDXSACWA1` |
| SM-M105G from Russia (`M105GPU...`) | `lineage_m10lteser` | `M105GPUSACVJ1` |

The installer refuses the zip of another build. **It cannot stop you if you flash the images one by one.**

### ReSukiSU

It is part of both kernels. Its build reads the git history of `kernel/samsung/exynos7870/KernelSU`, so that project
must be a complete clone: do not add `clone-depth` or `--depth`. To leave it out, remove `CONFIG_KSU=y` and
`CONFIG_KSU_MANUAL_HOOK=y` from the two `exynos7870-m10lte*_defconfig` files.

## TWRP

See the [TWRP repository](https://github.com/zanfss0/android_device_samsung_m10lte-recovery/tree/twrp-12.1).

## After building

```bash
PATH=$PATH:$PWD/device/samsung/m10lte/tools
O=out/target/product/m10lte
M=SM-M105M                        # or SM-M105F, SM-M105G, SM-M105Y
validate_m10.py $M boot     $O/boot.img
validate_m10.py $M recovery $O/recovery.img
simg2img $O/vendor.img vendor.raw && validate_m10.py $M vendor vendor.raw
simg2img $O/system.img system.raw && validate_m10.py $M system system.raw
```

Then run `elfdeps.py` on the blobs (section 4.4 of [04-validation.md](04-validation.md)).
