# 2. Compilação

Nada aqui grava no aparelho.

## Requisitos

- Ubuntu 22.04/24.04 x86-64. LineageOS: ~300 GB livres e 32 GB de RAM (16 GB + swap é o mínimo
  prático). TWRP: ~60 GB e 16 GB de RAM; aqui levou 22 minutos com 4 núcleos.
- Pacotes:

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

# vendor: a pasta indicada deve conter vendor/ do firmware M105MUBSACWB1
( cd device/samsung/m10lte && ./extract-files.sh ~/fw )

source build/envsetup.sh          # aplica os patches da árvore comum
breakfast m10lte                  # equivale a lunch lineage_m10lte-bp1a-userdebug
mka bacon
```

Saída em `out/target/product/m10lte/`. Etapas isoladas: `mka bootimage`, `mka vendorimage`,
`mka recoveryimage`. **Comece por `mka vendorimage`:** é onde a falta de espaço apareceria.

## TWRP

Veja o [repositório do TWRP](https://github.com/zanfss0/android_device_samsung_m10lte-recovery/tree/twrp-12.1).

## Depois de compilar

```bash
PATH=$PATH:$PWD/device/samsung/m10lte/tools
validate_m105m.py boot     out/target/product/m10lte/boot.img
validate_m105m.py recovery out/target/product/m10lte/recovery.img
simg2img vendor.img vendor.raw && validate_m105m.py vendor vendor.raw
simg2img system.img system.raw && validate_m105m.py system system.raw
```

Depois rode `elfdeps.py` nos blobs (item 4.4 de `04-validacao.md`).
