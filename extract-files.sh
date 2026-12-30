#!/bin/bash
#
# Copyright (C) 2016 The CyanogenMod Project
# Copyright (C) 2017-2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# Usage: ./extract-files.sh [--m105f <dir with vendor/ of the SM-M105F firmware>]
#                           <dir with vendor/ of the SM-M105M or SM-M105G firmware>
# Without the last directory the files are pulled from a device over adb. The
# device must then be an SM-M105M or SM-M105G with the stock firmware.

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
M105F_SRC=
SECTION=
SRC=

while [ "${#}" -gt 0 ]; do
    case "${1}" in
        -n | --no-cleanup )
            CLEAN_VENDOR=false
            ;;
        -k | --kang )
            KANG="--kang"
            ;;
        --m105f )
            M105F_SRC="${2}"
            shift
            ;;
        -s | --section )
            SECTION="${2}"
            shift
            CLEAN_VENDOR=false
            ;;
        * )
            SRC="${1}"
            ;;
    esac
    shift
done

if [ -z "${SRC}" ]; then
    SRC="adb"
fi

# Initialize the helper
setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}" false "${CLEAN_VENDOR}"

extract "${MY_DIR}/proprietary-files.txt" "${SRC}" "${KANG}" --section "${SECTION}"
if [ -n "${M105F_SRC}" ]; then
    # extract_utils.sh keeps using the first source otherwise
    # shellcheck disable=SC2034
    EXTRACT_STATE=-1
    extract "${MY_DIR}/proprietary-files_m10ltedd.txt" "${M105F_SRC}" "${KANG}" --section "${SECTION}"
fi

"${MY_DIR}/setup-makefiles.sh"
