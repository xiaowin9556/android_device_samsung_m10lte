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

# vendor: the given folder must contain vendor/ from the M105MUBSACWB1 firmware
( cd device/samsung/m10lte && ./extract-files.sh ~/fw )

source build/envsetup.sh          # applies the patches of the common tree
breakfast m10lte                  # same as lunch lineage_m10lte-bp1a-userdebug
mka bacon
```

Output in `out/target/product/m10lte/`. Separate steps: `mka bootimage`, `mka vendorimage`,
`mka recoveryimage`. **Start with `mka vendorimage`:** that is where a lack of space would show up.

## TWRP

See the [TWRP repository](https://github.com/zanfss0/android_device_samsung_m10lte-recovery/tree/twrp-12.1).

## After building

```bash
PATH=$PATH:$PWD/device/samsung/m10lte/tools
O=out/target/product/m10lte
validate_m105m.py boot     $O/boot.img
validate_m105m.py recovery $O/recovery.img
simg2img $O/vendor.img vendor.raw && validate_m105m.py vendor vendor.raw
simg2img $O/system.img system.raw && validate_m105m.py system system.raw
```

Then run `elfdeps.py` on the blobs (section 4.4 of [04-validation.md](04-validation.md)).
