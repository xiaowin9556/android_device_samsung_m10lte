#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# SM-M105M, SM-M105G and, not verified, SM-M105Y

$(call inherit-product, device/samsung/m10lte/lineage_common.mk)

# Device identifier. This must come after all inclusions.
PRODUCT_NAME := lineage_m10lte
PRODUCT_DEVICE := m10lte
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-M105M
PRODUCT_MANUFACTURER := samsung

# Values of the stock firmware M105MUBSACWB1. init_m10lte.cpp replaces them at
# boot when the bootloader is the one of another model.
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="m10lteub-user 10 QP1A.190711.020 M105MUBSACWB1 release-keys" \
    BuildFingerprint=samsung/m10lteub/m10lte:10/QP1A.190711.020/M105MUBSACWB1:user/release-keys \
    DeviceProduct=m10lteub
