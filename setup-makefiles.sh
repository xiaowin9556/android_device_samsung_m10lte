#!/bin/bash
#
# Copyright (C) 2016 The CyanogenMod Project
# Copyright (C) 2017-2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

set -e

DEVICE=m10lte
VENDOR=samsung

export INITIAL_COPYRIGHT_YEAR=2026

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

# Files shared by all the models
setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}"
write_headers
write_makefiles "${MY_DIR}/proprietary-files.txt" true
write_footers

# Files of each model that was extracted. The headers use DEVICE as the path
for DIR in "${ANDROID_ROOT}/vendor/${VENDOR}/m10lte"/*/proprietary; do
    [ -d "${DIR}" ] || continue
    VARIANT="$(basename "$(dirname "${DIR}")")"
    DEVICE="m10lte/${VARIANT}"
    setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}" false false "${VARIANT}"
    write_headers m10lte
    write_makefiles "${MY_DIR}/proprietary-files-variant.txt" true
    write_footers
    # The product device is m10lte for all of them, and there is one script
    sed -i -e "s|(TARGET_DEVICE),m10lte/${VARIANT})|(TARGET_DEVICE),m10lte)|" \
        -e "s|m10lte/${VARIANT}/setup-makefiles.sh|m10lte/setup-makefiles.sh|" \
        "${ANDROIDMK}" "${ANDROIDBP}" "${BOARDMK}" "${PRODUCTMK}"
done
