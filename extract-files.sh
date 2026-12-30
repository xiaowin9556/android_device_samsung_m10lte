#!/bin/bash
#
# Copyright (C) 2016 The CyanogenMod Project
# Copyright (C) 2017-2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# Usage: ./extract-files.sh <dir with vendor/ of a stock firmware> [<dir> ...]
#
# Give the firmware of each model you want to build for. The files shared by all
# the models come from the first one. The model is read from vendor/build.prop.

set -e

DEVICE=m10lte
VENDOR=samsung

# Load extract_utils and do some sanity checks
MY_DIR="${BASH_SOURCE%/*}"
if [[ ! -d "${MY_DIR}" ]]; then MY_DIR="${PWD}"; fi

ANDROID_ROOT="${MY_DIR}/../../.."

HELPER="${ANDROID_ROOT}/tools/extract-utils/extract_utils.sh"
if [ ! -f "${HELPER}" ]; then
    echo "Unable to find helper script at ${HELPER}"
    exit 1
fi
# shellcheck source=/dev/null
source "${HELPER}"

# Replace a byte sequence that must be in the file exactly once
function patch_once() {
    python3 -I - "$@" <<'EOF'
import sys
path, old, new = sys.argv[1], *(bytes.fromhex(x) for x in sys.argv[2:4])
data = open(path, "rb").read()
if data.count(old) != 1 or len(old) != len(new):
    sys.exit(f"{path}: expected the original code once, found {data.count(old)}")
open(path, "wb").write(data.replace(old, new))
EOF
}

function blob_fixup() {
    case "${1}" in
        vendor/lib/hw/camera.vendor.exynos7870.so | vendor/lib/libexynoscamera.so | vendor/lib/libexynoscamera3.so)
            [ "$2" = "" ] && return 0
            # libcamera_client and libgui are not available to vendor
            "${PATCHELF}" --replace-needed "libcamera_client.so" "libcamera_metadata_helper.so" "${2}"
            "${PATCHELF}" --replace-needed "libgui.so" "libgui_vendor.so" "${2}"
            # The libhwjpeg built by universal7870-common has no
            # ExynosJpegEncoder::setOutBuf(int, int, int), use the stock one
            "${PATCHELF}" --replace-needed "libhwjpeg.so" "libhwjpeg_m10lte.so" "${2}"
            # Listed as needed, but none of its symbols is used
            "${PATCHELF}" --remove-needed "libpower.so" "${2}"
            ;;
        vendor/bin/hw/rild_m10lte | vendor/bin/hw/rild)
            [ "$2" = "" ] && return 0
            "${PATCHELF}" --replace-needed "libril.so" "libril-samsung.so" "${2}"
            ;;
        vendor/lib/libsec-ril.so | vendor/lib/libsec-ril-dsds.so)
            [ "$2" = "" ] && return 0
            "${PATCHELF}" --replace-needed "libril.so" "libril-samsung.so" "${2}"
            # strdup8to16() is no longer in libcutils
            "${PATCHELF}" --add-needed "libcutils_shim_vendor.so" "${2}"
            # SmsManager::OnGetSmscAddressDone(): return no SMSC to the framework,
            # so that the RIL uses its own one when it sends an SMS. The framework
            # encodes the digits with TON 0x81 and the network rejects it. The same
            # fix as universal7870-common for the 64-bit RIL of the J7 Duo:
            # "mov r3, r8" becomes "movs r3, #0"
            patch_once "${2}" "20690121009131466422 4346" "20690121009131466422 0023"
            ;;
        vendor/etc/gnss/gps.cfg)
            [ "$2" = "" ] && return 0
            # 0 is not a valid value, as in universal7870-common
            sed -i 's/^Agnss_ShaVariant=0$/Agnss_ShaVariant=256/' "${2}"
            ;;
        *)
            return 1
            ;;
    esac

    return 0
}

function blob_fixup_dry() {
    blob_fixup "$1" ""
}

# Default to sanitizing the vendor folder before extraction
CLEAN_VENDOR=true

KANG=
SRCS=()

while [ "${#}" -gt 0 ]; do
    case "${1}" in
        -n | --no-cleanup )
            CLEAN_VENDOR=false
            ;;
        -k | --kang )
            KANG="--kang"
            ;;
        * )
            SRCS+=("$(realpath "${1}")")
            ;;
    esac
    shift
done

if [ "${#SRCS[@]}" -eq 0 ]; then
    echo "Usage: ${0} <dir with vendor/ of a stock firmware> [<dir> ...]" >&2
    exit 1
fi

# Print the product name of a stock firmware, m10lteub for example
function variant_of() {
    local NAME
    NAME="$(sed -n 's|^ro.vendor.build.fingerprint=samsung/\([a-z0-9]*\)/m10lte:.*|\1|p' "${1}/vendor/build.prop")"
    case "${NAME}" in
        m10ltedd | m10ltedx | m10lteser | m10lteub )
            echo "${NAME}"
            ;;
        * )
            echo "${1}: '${NAME}' is not a firmware that was examined" >&2
            return 1
            ;;
    esac
}

for SRC in "${SRCS[@]}"; do
    variant_of "${SRC}" > /dev/null
done

# Files shared by all the models
setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}" false "${CLEAN_VENDOR}"
extract "${MY_DIR}/proprietary-files.txt" "${SRCS[0]}" "${KANG}"

# Files of each model
for SRC in "${SRCS[@]}"; do
    VARIANT="$(variant_of "${SRC}")"
    setup_vendor "${DEVICE}/${VARIANT}" "${VENDOR}" "${ANDROID_ROOT}" false "${CLEAN_VENDOR}" "${VARIANT}"
    # extract_utils.sh keeps using the first source otherwise
    # shellcheck disable=SC2034
    EXTRACT_STATE=-1
    extract "${MY_DIR}/proprietary-files-variant.txt" "${SRC}" "${KANG}"
done

"${MY_DIR}/setup-makefiles.sh"
